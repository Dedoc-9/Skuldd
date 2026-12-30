(* DotEnd.v: the end of dot32: the one carry, the comparison, the difference and the one rounding, on whole numbers. If
   the words hold the columns of the numbers P and N, then the pattern that comes out is the sign of P - N and the size
   |P - N| rounded once, to nearest with ties to even (end_is). The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFA_Pairs SFA_Round.
From MKF.every32 Require Import DOT_Model Dot16 DotTerm.
Import ListNotations.
Open Scope Z_scope.

(* ---- the parts of d32_round ---- *)

Definition cmp (a b : list Z) : bool * bool :=
  fold_left (fun (st : bool * bool) i =>
        if at_word a i =? at_word b i then st else (true, at_word a i <? at_word b i)) (places 37) (false, false).
Definition subd (big sml : list Z) : Z * Z * list Z :=
  fold_left (fun (st : Z * Z * list Z) i =>
          let '(out, top, z) := st in
          let t := wcut (wcut (65536 + at_word big i) - wcut (at_word sml i + out)) in
          (wcut (1 - Z.shiftr t 16), (if low16 t =? 0 then top else i), z ++ [low16 t])) (places 37) (0, 0, []).
Definition m_of (z : list Z) (low : Z) : Z :=
  let j := Z.shiftr low 4 in
  let n := Z.land low 15 in
  let m0 := Z.lor (Z.shiftr (at_word z j) n) (wcut (Z.shiftl (at_word z (j + 1)) (16 - n))) in
  if 8 <? n then Z.lor m0 (wcut (Z.shiftl (at_word z (j + 2)) (32 - n))) else m0.
Definition lost_of (z : list Z) (low : Z) : Z :=
  let hj := Z.shiftr (low - 1) 4 in
  let hn := Z.land (low - 1) 15 in
  fold_left (fun l i => if i <? hj then Z.lor l (at_word z i) else l) (places 37) (Z.land (at_word z hj) (2 ^ hn - 1)).
Definition up_of (z : list Z) (low : Z) : Z :=
  let hj := Z.shiftr (low - 1) 4 in
  let hn := Z.land (low - 1) 15 in
  Z.land (Z.land (Z.shiftr (at_word z hj) hn) 1) (Z.lor (if lost_of z low =? 0 then 0 else 1) (Z.land (m_of z low) 1)).
Definition fin (neg : bool) (top : Z) (z : list Z) : Z :=
  let sign := if neg then 2147483648 else 0 in
  let len := 16 * top + d32_bits (at_word z top) in
  if 426 <? len then Z.lor sign 2139095040
  else let low := if 173 <? len then len - 24 else 149 in
       Z.lor sign (wcut (wcut (Z.shiftl (low - 149) 23) + (m_of z low + up_of z low))).

Lemma round_form (s : list Z) : d32_round s =
  if negb (at_word s 74 =? 0) then 2143289344
  else let '(diff, neg) := cmp (d32_carry s 0) (d32_carry s 37) in
       if negb diff then 0
       else let '(_, top, z0) := subd (if neg then d32_carry s 37 else d32_carry s 0)
                                      (if neg then d32_carry s 0 else d32_carry s 37) in
            fin neg top (z0 ++ [0; 0]).
Proof.
  unfold d32_round, cmp, subd, fin, up_of, lost_of, m_of. cbv zeta. match goal with |- ?x = ?x => reflexivity end.
Qed.

(* ---- the one carry ---- *)

(* a list of n digits, grown by one at its end *)
Lemma grown (z : list Z) (d : Z) (n : nat) : length z = n -> digits (at_word z) n -> digit d ->
  length (z ++ [d]) = S n /\ digits (at_word (z ++ [d])) (S n) /\
  ds (at_word (z ++ [d])) (S n) = ds (at_word z) n + d * U n.
Proof.
  intros L D H. rewrite length_app. cbn [length]. split; [lia |]. split.
  - intros j Hj. destruct (Z.eq_dec j (Z.of_nat n)) as [-> | N].
    + rewrite <- L at 1. rewrite at_new. exact H.
    + rewrite at_old by lia. apply D. lia.
  - rewrite ds_S. assert (N : at_word (z ++ [d]) (Z.of_nat n) = d) by (rewrite <- L; apply at_new). rewrite N.
    f_equal. apply ds_ext. intros j Hj. apply at_old. lia.
Qed.

Lemma split16 (t : Z) : t = 65536 * (t / 65536) + low16 t.
Proof. rewrite low16_is. apply Z.div_mod. lia. Qed.

(* what is below the next place carries nothing into it *)
Lemma no_carry (r c u v : Z) : 0 < u -> 0 <= r < u -> 0 <= c -> r + c * u = v -> v < u -> c = 0.
Proof.
  intros P R C E B. destruct (Z.eq_dec c 0) as [Z0 | N]; [exact Z0 | exfalso].
  pose proof (Z.mul_le_mono_nonneg_r 1 c u ltac:(lia) ltac:(lia)). lia.
Qed.

(* a word that holds at most 65535 digits *)
Definition column (w : Z) : Prop := 0 <= w <= 4294836225.

Lemma carry_is (s : list Z) (k : Z) : (forall i : Z, 0 <= i < 37 -> column (at_word s (k + i))) ->
  ds (fun i => at_word s (k + i)) 37 < U 37 ->
  digits (at_word (d32_carry s k)) 37 /\ ds (at_word (d32_carry s k)) 37 = ds (fun i => at_word s (k + i)) 37.
Proof.
  intros C B. unfold d32_carry.
  match goal with |- context [fold_left ?f (places 37) (0, [])] =>
    pose proof (walk (Z * list Z) f (0, [])
      (fun n st => length (snd st) = n /\ digits (at_word (snd st)) n /\ 0 <= fst st < 65536 /\
         ds (at_word (snd st)) n + fst st * U n = ds (fun i => at_word s (k + i)) n) 37) as W end.
  destruct W as (L & D & O & E).
  - cbn [fst snd]. split; [reflexivity | split; [intros j Hj; lia | split; [lia | reflexivity]]].
  - intros n [c z] Hn (L & D & O & E). cbn [fst snd] in *. pose proof (C (Z.of_nat n) ltac:(lia)) as Cn.
    unfold column in Cn.
    set (w := at_word s (k + Z.of_nat n)) in *. rewrite (cut_small (w + c)) by lia. rewrite shr_is by lia.
      change (2 ^ 16) with 65536.
    destruct (grown z (low16 (w + c)) n L D (low16_digit _)) as (L1 & D1 & E1).
    rewrite E1, ds_S. fold w. rewrite <- E, U_S.
    split; [exact L1 | split; [exact D1 |]]. pose proof (split16 (w + c)) as Sp. pose proof (low16_digit (w + c)) as Dg.
    unfold digit in Dg. split; [lia |]. set (q := (w + c) / 65536) in *. set (r := low16 (w + c)) in *. clearbody q r.
    replace (ds (at_word z) n + c * U n + w * U n) with (ds (at_word z) n + (w + c) * U n) by ring. rewrite Sp. ring.
  - match goal with |- context [fold_left ?f (places 37) (0, [])] =>
      set (st := fold_left f (places 37) (0, [])) in * end. clearbody st. destruct st as [c z]. cbn [fst snd] in *.
    pose proof (ds_range _ _ D) as R. pose proof (U_pos 37) as P.
    assert (O0 : c = 0) by (exact (no_carry _ _ _ _ P R (proj1 O) E B)). rewrite O0, Z.mul_0_l, Z.add_0_r in E.
    assert (G : forall j : Z, 0 <= j < Z.of_nat 37 -> at_word (z ++ [0; 0]) j = at_word z j)
      by (intros j Hj; apply at_old; lia).
    split; [intros j Hj; rewrite G by exact Hj; apply D; exact Hj |]. rewrite (ds_ext _ _ _ G). exact E.
Qed.

(* ---- the comparison ---- *)

Lemma cmp_is (a b : list Z) : digits (at_word a) 37 -> digits (at_word b) 37 ->
  cmp a b = (negb (ds (at_word a) 37 =? ds (at_word b) 37), ds (at_word a) 37 <? ds (at_word b) 37).
Proof.
  intros Da Db. unfold cmp.
  apply (walk (bool * bool) _ (false, false)
    (fun n st => st = (negb (ds (at_word a) n =? ds (at_word b) n), ds (at_word a) n <? ds (at_word b) n)) 37);
      [reflexivity |].
  intros n st Hn ->. rewrite !ds_S.
  pose proof (ds_range _ n (digits_less _ n 37 ltac:(lia) Da)) as Ra.
  pose proof (ds_range _ n (digits_less _ n 37 ltac:(lia) Db)) as Rb.
  pose proof (Da (Z.of_nat n) ltac:(lia)) as Ha. pose proof (Db (Z.of_nat n) ltac:(lia)) as Hb. unfold digit in Ha, Hb.
  set (A := ds (at_word a) n) in *. set (B := ds (at_word b) n) in *. set (x := at_word a (Z.of_nat n)) in *.
  set (y := at_word b (Z.of_nat n)) in *. set (u := U n) in *. clearbody A B x y u.
  destruct (Z.eqb_spec x y) as [-> | N].
  - f_equal; [f_equal |].
    + destruct (Z.eqb_spec A B); destruct (Z.eqb_spec (A + y * u) (B + y * u)); try reflexivity; exfalso; lia.
    + destruct (Z.ltb_spec A B); destruct (Z.ltb_spec (A + y * u) (B + y * u)); try reflexivity; exfalso; lia.
  - assert (L : x < y -> A + x * u < B + y * u) by (intro L; nia). assert (G : y < x ->
    B + y * u < A + x * u) by (intro G; nia).
    f_equal; [symmetry; apply negb_true_iff, Z.eqb_neq; lia |].
    destruct (Z.ltb_spec x y); destruct (Z.ltb_spec (A + x * u) (B + y * u)); try reflexivity; exfalso; lia.
Qed.

(* ---- the difference ---- *)

Definition high (z : list Z) (top : Z) (n : nat) : Prop :=
  (top = 0 /\ forall j : Z, 0 <= j < Z.of_nat n -> at_word z j = 0) \/
  (0 <= top < Z.of_nat n /\ at_word z top <> 0 /\ forall j : Z, top < j < Z.of_nat n -> at_word z j = 0).

Lemma subd_is (a b : list Z) : digits (at_word a) 37 -> digits (at_word b) 37 ->
  ds (at_word b) 37 <= ds (at_word a) 37 ->
  exists (top : Z) (z : list Z), subd a b = (0, top, z) /\ length z = 37%nat /\ digits (at_word z) 37 /\
    ds (at_word z) 37 = ds (at_word a) 37 - ds (at_word b) 37 /\ high z top 37.
Proof.
  intros Da Db B. unfold subd.
  match goal with |- context [fold_left ?f (places 37) (0, 0, [])] =>
    pose proof (walk (Z * Z * list Z) f (0, 0, [])
      (fun n st => let '(out, top, z) := st in length z = n /\ digits (at_word z) n /\ 0 <= out <= 1 /\
         ds (at_word z) n = ds (at_word a) n - ds (at_word b) n + out * U n /\ high z top n) 37) as W;
    set (st := fold_left f (places 37) (0, 0, [])) in * end.
  assert (G : let '(out, top, z) := st in length z = 37%nat /\ digits (at_word z) 37 /\ 0 <= out <= 1 /\
     ds (at_word z) 37 = ds (at_word a) 37 - ds (at_word b) 37 + out * U 37 /\ high z top 37).
  - apply W; clear W st.
    + split; [reflexivity | split; [intros j Hj; lia | split; [lia | split; [reflexivity |]]]]. left. split;
      [reflexivity |].
      intros j Hj. lia.
    + intros n [[o t] z] Hn (L & D & O & E & H). pose proof (Da (Z.of_nat n) ltac:(lia)) as Ha.
      pose proof (Db (Z.of_nat n) ltac:(lia)) as Hb. unfold digit in Ha, Hb. set (x := at_word a (Z.of_nat n)) in *.
      set (y := at_word b (Z.of_nat n)) in *. rewrite (cut_small (65536 + x)), (cut_small (y + o)) by lia.
      rewrite (cut_small (65536 + x - (y + o))) by lia. set (v := 65536 + x - (y + o)) in *. rewrite shr_is by lia.
      change (2 ^ 16) with 65536. pose proof (split16 v) as Sp. pose proof (low16_digit v) as Dg.
      destruct (grown z (low16 v) n L D Dg) as (L1 & D1 & E1). unfold digit in Dg.
      assert (Q : 0 <= v / 65536 <= 1) by (unfold v in *; lia). rewrite cut_small by lia.
      split; [exact L1 | split; [exact D1 | split; [lia | split]]].
      * rewrite E1, !ds_S. fold x. fold y. rewrite E, U_S. unfold v in Sp at 1. set (q := v / 65536) in *.
        set (r := low16 v) in *. replace r with (65536 + x - (y + o) - 65536 * q) by lia. ring.
      * destruct (Z.eqb_spec (low16 v) 0) as [Z0 | N0].
        -- destruct H as [(T & A) | (T & N & A)]; [left | right].
           ++ split; [exact T |]. intros j Hj. destruct (Z.eq_dec j (Z.of_nat n)) as [-> | N].
              ** rewrite <- L at 1. rewrite at_new. exact Z0.
              ** rewrite at_old by lia. apply A. lia.
           ++ split; [lia | split; [rewrite at_old by lia; exact N |]]. intros j Hj.
              destruct (Z.eq_dec j (Z.of_nat n)) as [-> | M].
              ** rewrite <- L at 1. rewrite at_new. exact Z0.
              ** rewrite at_old by lia. apply A. lia.
        -- right. split; [lia | split; [rewrite <- L at 1; rewrite at_new; exact N0 | intros j Hj; lia]].
  - destruct st as [[o t] z]. destruct G as (L & D & O & E & H). pose proof (ds_range _ _ D) as R.
    pose proof (ds_range _ _ Da) as Ra. pose proof (ds_range _ _ Db) as Rb.
    assert (O0 : o = 0).
    { apply (no_carry (ds (at_word a) 37 - ds (at_word b) 37) o (U 37) (ds (at_word z) 37) (U_pos 37)); lia. }
    subst o.
    exists t, z. split; [reflexivity | split; [exact L | split; [exact D | split; [lia | exact H]]]].
Qed.

(* ---- how many bits ---- *)

(* v is the number w without its last n - 1 bits, and has not more than b bits' worth *)
Definition cutoff (w n v b : Z) : Prop := 1 <= n /\ 1 <= v < b /\ 2 ^ (n - 1) * v <= w < 2 ^ (n - 1) * (v + 1).
Lemma bit_step (w n v e : Z) : 0 < e -> cutoff w n v (2 ^ e * 2 ^ e) ->
  let '(n1, v1) := if 2 ^ e <=? v then (n + e, Z.shiftr v e) else (n, v) in cutoff w n1 v1 (2 ^ e) /\ n <= n1 <= n + e.
Proof.
  unfold cutoff. intros E (N & V & B). destruct (Z.leb_spec (2 ^ e) v) as [L | L]; [| lia].
  rewrite shr_is by lia. replace (n + e - 1) with (n - 1 + e) by ring. rewrite Z.pow_add_r by lia.
  pose proof (Z.pow_pos_nonneg 2 e ltac:(lia) ltac:(lia)) as K0.
  pose proof (Z.pow_pos_nonneg 2 (n - 1) ltac:(lia) ltac:(lia)) as P0.
  set (K := 2 ^ e) in *. set (P := 2 ^ (n - 1)) in *. clearbody K P.
  pose proof (Z.div_mod v K ltac:(lia)) as D. pose proof (Z.mod_pos_bound v K K0) as R.
  set (q := v / K) in *. set (r := v mod K) in *. clearbody q r.
  assert (Q1 : 1 <= q) by nia. assert (Q2 : q < K) by nia. split; [| lia]. split; [lia | split; [lia |]].
  assert (H1 : P * (K * q) <= P * v) by (apply Z.mul_le_mono_nonneg_l; lia).
  assert (H2 : P * (v + 1) <= P * (K * (q + 1))) by (apply Z.mul_le_mono_nonneg_l; lia).
  replace (P * K * q) with (P * (K * q)) by ring. replace (P * K * (q + 1)) with (P * (K * (q + 1))) by ring. lia.
Qed.
Lemma bits_are (v : Z) : 1 <= v < 65536 -> 1 <= d32_bits v <= 16 /\ 2 ^ (d32_bits v - 1) <= v < 2 ^ d32_bits v.
Proof.
  intro H. unfold d32_bits. assert (C : cutoff v 1 v (2 ^ 8 * 2 ^ 8)).
  { unfold cutoff. change (2 ^ (1 - 1)) with 1. change (2 ^ 8 * 2 ^ 8) with 65536. lia. }
  pose proof (bit_step v 1 v 8 ltac:(lia) C) as S1. change (2 ^ 8) with 256 in S1. change (1 + 8) with 9 in S1.
  destruct (if 256 <=? v then (9, Z.shiftr v 8) else (1, v)) as [n1 v1]. destruct S1 as [C1 N1].
  change 256 with (2 ^ 4 * 2 ^ 4) in C1. pose proof (bit_step v n1 v1 4 ltac:(lia) C1) as S2.
    change (2 ^ 4) with 16 in S2.
  destruct (if 16 <=? v1 then (n1 + 4, Z.shiftr v1 4) else (n1, v1)) as [n2 v2]. destruct S2 as [C2 N2].
  change 16 with (2 ^ 2 * 2 ^ 2) in C2. pose proof (bit_step v n2 v2 2 ltac:(lia) C2) as S3.
    change (2 ^ 2) with 4 in S3.
  destruct (if 4 <=? v2 then (n2 + 2, Z.shiftr v2 2) else (n2, v2)) as [n3 v3]. destruct S3 as [(M3 & V3 & B3) N3].
  assert (D : 2 ^ n3 = 2 ^ (n3 - 1) * 2) by (replace n3 with (n3 - 1 + 1) at 1 by ring; rewrite Z.pow_add_r by lia;
    reflexivity).
  assert (D1 : 2 ^ (n3 + 1) = 2 ^ (n3 - 1) * 4) by (rewrite Z.pow_add_r, D by lia; ring).
  destruct (Z.leb_spec 2 v3) as [L | L].
  - split; [lia |]. replace (n3 + 1 - 1) with n3 by ring. rewrite D1, D. nia.
  - split; [lia |]. rewrite D. replace v3 with 1 in B3 by lia. lia.
Qed.

Lemma top_bits (z : list Z) (top : Z) : digits (at_word z) 37 -> high z top 37 -> ds (at_word z) 37 <> 0 ->
  0 <= top < 37 /\ 1 <= d32_bits (at_word z top) <= 16 /\
  2 ^ (16 * top + d32_bits (at_word z top) - 1) <= ds (at_word z) 37 < 2 ^ (16 * top + d32_bits (at_word z top)).
Proof.
  intros D H N. destruct H as [(_ & A) | (T & X & A)].
  - exfalso. apply N. apply (proj2 (ds_zero _ _ D)). exact A.
  - change (Z.of_nat 37) with 37 in *. split; [exact T |]. pose proof (D top T) as Dt. unfold digit in Dt.
    destruct (bits_are (at_word z top) ltac:(lia)) as [B1 B2]. split; [exact B1 |].
    destruct (Z_of_nat_complete top ltac:(lia)) as [i ->].
    rewrite (ds_top _ (S i) 37) by (try lia; intros j Hj; apply A; lia). rewrite ds_S.
    pose proof (ds_range _ i (digits_less _ i 37 ltac:(lia) D)) as R. set (v := at_word z (Z.of_nat i)) in *.
    set (b := d32_bits v) in *. replace (16 * Z.of_nat i + b - 1) with (b - 1 + 16 * Z.of_nat i) by ring.
    rewrite (Z.add_comm (16 * Z.of_nat i) b). rewrite !Z.pow_add_r by lia. fold (U i). pose proof (U_pos i) as P. nia.
Qed.

(* ---- the mantissa ---- *)

Lemma land15 (x : Z) : Z.land x 15 = x mod 16.
Proof. change 15 with (Z.ones 4). apply Z.land_ones. lia. Qed.
Lemma land1 (x : Z) : Z.land x 1 = x mod 2.
Proof. change 1 with (Z.ones 1). rewrite Z.land_ones by lia. reflexivity. Qed.

Lemma m_is (z : list Z) (low : Z) : digits (at_word z) 37 -> 0 <= low <= 402 -> ds (at_word z) 37 < 2 ^ (low + 24) ->
  m_of z low = ds (at_word z) 37 / 2 ^ low.
Proof.
  intros D L B. unfold m_of. rewrite land15, (shr_is low 4) by lia. cbv zeta. change (2 ^ 4) with 16.
  pose proof (Z.div_mod low 16 ltac:(lia)) as E. pose proof (Z.mod_pos_bound low 16 ltac:(lia)) as R.
  destruct (Z_of_nat_complete (low / 16) ltac:(Z.to_euclidean_division_equations; lia)) as [i Hi].
  set (n := low mod 16) in *. rewrite Hi in *. clearbody n. subst low.
  replace (Z.of_nat i + 1) with (Z.of_nat (S i)) by lia. replace (Z.of_nat i + 2) with (Z.of_nat (S (S i))) by lia.
  destruct (ds_high _ 37 (S (S (S i))) D ltac:(lia)) as (q & Q0 & Q). set (V := ds (at_word z) 37) in *.
  rewrite !ds_S, !U_S in Q. pose proof (ds_range _ i (digits_less _ i 37 ltac:(lia) D)) as Rl.
  pose proof (D (Z.of_nat i) ltac:(lia)) as D0. pose proof (D (Z.of_nat (S i)) ltac:(lia)) as D1.
  pose proof (D (Z.of_nat (S (S i))) ltac:(lia)) as D2. unfold digit in D0, D1, D2.
  set (d0 := at_word z (Z.of_nat i)) in *. set (d1 := at_word z (Z.of_nat (S i))) in *.
  set (d2 := at_word z (Z.of_nat (S (S i)))) in *. set (lo := ds (at_word z) i) in *.
  pose proof (U_pos i) as Pu. replace (16 * Z.of_nat i + n + 24) with (n + (24 + 16 * Z.of_nat i)) in B by ring.
  rewrite !Z.pow_add_r in B by lia. fold (U i) in B. change (2 ^ 24) with 16777216 in B.
  rewrite Z.pow_add_r by lia. fold (U i).
  set (T := d0 + d1 * 65536 + d2 * 4294967296 + q * 281474976710656).
  assert (VT : V = lo + T * U i) by (rewrite Q; unfold T; ring).
  assert (W : V / U i = T) by (rewrite VT, Z.div_add, Z.div_small by lia; reflexivity).
  rewrite <- Z.div_div, W by (try lia; apply pow_pos; lia).
  assert (BT : T < 2 ^ n * 16777216) by nia. unfold T in *. clear Q VT W B Rl.
  assert (Eu : 2 ^ (16 - n) * 2 ^ n = 65536) by (rewrite <- Z.pow_add_r by lia; replace (16 - n + n) with 16 by lia;
    reflexivity).
  rewrite !(shl_is _ (16 - n)), shr_is by lia.
  assert (Un : 1 <= 2 ^ n) by (apply (Z.pow_le_mono_r 2 0 n); lia). assert (Vn : 1 <= 2 ^ (16 - n)) by (apply
    (Z.pow_le_mono_r 2 0 (16 - n)); lia).
  destruct (Z.ltb_spec 8 n) as [N | N].
  - assert (Eh : 2 ^ (32 - n) = 65536 * 2 ^ (16 - n)) by (replace (32 - n) with (16 + (16 - n)) by lia;
    rewrite Z.pow_add_r by lia; reflexivity).
    assert (U1 : 2 ^ n <= 32768) by (apply (Z.pow_le_mono_r 2 n 15); lia).
    assert (V1 : 2 ^ (16 - n) <= 128) by (apply (Z.pow_le_mono_r 2 (16 - n) 7); lia).
    rewrite shl_is, Eh by lia. set (u := 2 ^ n) in *. remember (2 ^ (16 - n)) as v eqn:Pv. clearbody u d0 d1 d2.
    assert (Qz : q = 0) by nia. subst q.
    assert (D2u : d2 * 256 < u) by nia. assert (C2 : d2 * (65536 * v) < 16777216) by nia.
    rewrite (cut_small (d1 * v)), (cut_small (d2 * (65536 * v))) by nia.
    assert (A0 : 0 <= d0 / u < v).
    { split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; [lia | nia]]. }
    replace (d0 + d1 * 65536 + d2 * 4294967296 + 0 * 281474976710656) with ((d1 * v + d2 * (65536 * v)) * u + d0)
      by (transitivity (d1 * (v * u) + d2 * 65536 * (v * u) + d0); [ring | rewrite Eu; ring]).
    rewrite Z.div_add_l by lia. rewrite Pv, lor_low, <- Pv by lia.
    replace (65536 * v) with (2 ^ (32 - n)) by exact Eh. rewrite lor_low; [ring | lia | rewrite Eh; nia].
  - assert (U1 : 2 ^ n <= 256) by (apply (Z.pow_le_mono_r 2 n 8); lia).
    assert (V1 : 2 ^ (16 - n) <= 65536) by (apply (Z.pow_le_mono_r 2 (16 - n) 16); lia).
    set (u := 2 ^ n) in *. set (v := 2 ^ (16 - n)) in *. clearbody d0 d1 d2.
    assert (Qz : q = 0) by lia. assert (Q2 : d2 = 0) by lia. subst q d2. rewrite (cut_small (d1 * v)) by nia.
    assert (A0 : 0 <= d0 / u < v).
    { split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; [lia | nia]]. }
    replace (d0 + d1 * 65536 + 0 * 4294967296 + 0 * 281474976710656) with (d1 * v * u + d0)
      by (transitivity (d1 * (v * u) + d0); [ring | rewrite Eu; ring]).
    rewrite Z.div_add_l by lia. unfold v in *. rewrite lor_low by lia. ring.
Qed.

(* ---- the bit below, and whether anything is lost below it ---- *)

Lemma lost_is (z : list Z) (hj : nat) (w : Z) : digits (at_word z) 37 -> (hj < 37)%nat ->
  (fold_left (fun l i => if i <? Z.of_nat hj then Z.lor l (at_word z i) else l) (places 37) w = 0 <->
   w = 0 /\ ds (at_word z) hj = 0).
Proof.
  intros D H. rewrite (ds_zero _ _ (digits_less _ hj 37 ltac:(lia) D)).
  pose proof (walk Z (fun l i => if i <? Z.of_nat hj then Z.lor l (at_word z i) else l) w
    (fun n l => l = 0 <-> w = 0 /\ forall j : Z, 0 <= j < Z.of_nat n -> j < Z.of_nat hj -> at_word z j = 0) 37) as W.
  assert (G : fold_left (fun l i => if i <? Z.of_nat hj then Z.lor l (at_word z i) else l) (places 37) w = 0 <->
    w = 0 /\ forall j : Z, 0 <= j < Z.of_nat 37 -> j < Z.of_nat hj -> at_word z j = 0).
  - apply W; clear W.
    + split; [intros ->; split; [reflexivity | intros; lia] | intros [-> _]; reflexivity].
    + intros n l Hn I. destruct (Z.ltb_spec (Z.of_nat n) (Z.of_nat hj)) as [L | L].
      * rewrite Z.lor_eq_0_iff, I. split.
        -- intros [[W0 A] B]. split; [exact W0 |]. intros j Hj Lj. destruct (Z.eq_dec j (Z.of_nat n)) as [-> | N];
          [exact B |].
           apply A; lia.
        -- intros [W0 A]. split; [split; [exact W0 | intros j Hj Lj; apply A; lia] | apply A; lia].
      * rewrite I. split; intros [W0 A]; (split; [exact W0 | intros j Hj Lj; apply A; lia]).
  - rewrite G. split; intros [W0 A]; (split; [exact W0 | intros j Hj; try intro Lj; apply A; lia]).
Qed.

Lemma up_is (z : list Z) (low : Z) : digits (at_word z) 37 -> 1 <= low <= 402 -> ds (at_word z) 37 < 2 ^ (low + 24) ->
  m_of z low + up_of z low = ne (ds (at_word z) 37) low.
Proof.
  intros D L B. unfold up_of. rewrite (m_is z low D ltac:(lia) B). unfold lost_of.
  rewrite !land15, !(shr_is _ 4) by lia.
  change (2 ^ 4) with 16. pose proof (Z.div_mod (low - 1) 16 ltac:(lia)) as E.
  pose proof (Z.mod_pos_bound (low - 1) 16 ltac:(lia)) as R.
  destruct (Z_of_nat_complete ((low - 1) / 16) ltac:(Z.to_euclidean_division_equations; lia)) as [i Hi].
  set (n := (low - 1) mod 16) in *. rewrite Hi in *. clearbody n.
  destruct (ds_div _ 37 i D ltac:(lia)) as (q & Q0 & Q).
  pose proof (ds_range _ i (digits_less _ i 37 ltac:(lia) D)) as Rl. pose proof (lost_is z i) as LO.
  pose proof (D (Z.of_nat i) ltac:(lia)) as D0. unfold digit in D0. set (d0 := at_word z (Z.of_nat i)) in *.
  specialize (LO (Z.land d0 (2 ^ n - 1)) D ltac:(lia)).
  match type of LO with ?l = 0 <-> _ => set (lost := l) in * end.
  match goal with |- context [fold_left] => fail 1 | _ => clearbody lost end.
  set (V := ds (at_word z) 37) in *. set (lo := ds (at_word z) i) in *. clearbody V lo d0. clear D B.
  replace (2 ^ n - 1) with (Z.ones n) in LO by (rewrite Z.ones_equiv; lia). rewrite Z.land_ones in LO by lia.
  rewrite !land1, shr_is by lia. pose proof (U_pos i) as Pu.
  (* V = (2 m + h) H + t *)
  assert (Pn : 0 < 2 ^ n) by (apply pow_pos; lia). set (H := U i * 2 ^ n).
  assert (EH : 2 ^ (low - 1) = H) by (unfold H, U; rewrite <- Z.pow_add_r by lia; f_equal; lia).
  assert (E2 : 2 ^ low = 2 * H) by (rewrite <- EH, <- Z.pow_succ_r by lia; f_equal; lia).
  assert (Ev : exists c : Z, 65536 = 2 * c * 2 ^ n).
  { exists (2 ^ (15 - n)). replace (2 * 2 ^ (15 - n)) with (2 ^ (16 - n)) by (rewrite <- Z.pow_succ_r by lia;
    f_equal; lia).
    rewrite <- Z.pow_add_r by lia. replace (16 - n + n) with 16 by lia. reflexivity. }
  destruct Ev as [c Ec]. pose proof (Z.div_mod d0 (2 ^ n) ltac:(lia)) as Dd.
    pose proof (Z.mod_pos_bound d0 (2 ^ n) Pn) as Rd.
  set (e := d0 / 2 ^ n) in *. set (f := d0 mod 2 ^ n) in *. set (u := 2 ^ n) in *. clearbody e f u.
  set (t := lo + U i * f). assert (Rt : 0 <= t < H) by (unfold t, H; nia).
  assert (LT : lost = 0 <-> t = 0) by (rewrite LO; unfold t; split; [intros [-> ->]; ring | intro T; split; nia]).
  assert (VE : V = (e + 2 * c * q) * H + t) by (rewrite Q, Dd, Ec; unfold t, H; ring).
  pose proof (Z.div_mod e 2 ltac:(lia)) as De. pose proof (Z.mod_pos_bound e 2 ltac:(lia)) as Re.
  set (h := e mod 2) in *. set (g := e / 2) in *. clearbody h g t H. clear Q Dd Ec LO.
  assert (HP : 0 < H) by lia. set (m := g + c * q).
  assert (VM : V = m * (2 * H) + (h * H + t)) by (rewrite VE, De; unfold m; ring).
  assert (Rr : 0 <= h * H + t < 2 * H) by nia.
  assert (Mq : V / 2 ^ low = m) by (rewrite E2, VM, Z.div_add_l, (Z.div_small (h * H + t)) by lia; ring).
  assert (Mr : V mod 2 ^ low = h * H + t) by (rewrite E2, VM, Z.add_comm, Z_mod_plus_full; apply Z.mod_small; exact Rr).
  unfold ne. rewrite Mq, Mr, E2. clearbody m.
  assert (O : m mod 2 = if Z.odd m then 1 else 0) by apply Zmod_odd. rewrite O.
  assert (Ch : h = 0 \/ h = 1) by lia. destruct Ch as [-> | ->].
  - rewrite Z.land_0_l. destruct (Z.ltb_spec (2 * H) (2 * (0 * H + t))); [exfalso; lia |].
    destruct (Z.eqb_spec (2 * (0 * H + t)) (2 * H)); [exfalso; lia |]. cbn [orb andb]. ring.
  - destruct (Z.eqb_spec lost 0) as [L0 | L0].
    + apply LT in L0. subst t. destruct (Z.ltb_spec (2 * H) (2 * (1 * H + 0))); [exfalso; lia |].
      destruct (Z.eqb_spec (2 * (1 * H + 0)) (2 * H)); [| exfalso; lia]. cbn [orb andb].
      destruct (Z.odd m); cbn [Z.lor Z.land Pos.land Pos.lor Z.of_N]; ring.
    + assert (T : 0 < t) by (assert (t <> 0) by tauto; lia).
      destruct (Z.ltb_spec (2 * H) (2 * (1 * H + t))); [| exfalso; lia]. cbn [orb].
      destruct (Z.odd m); cbn [Z.lor Z.land Pos.land Pos.lor Z.of_N]; ring.
Qed.

(* ---- all of the end ---- *)

(* the pattern without its sign for the size D in units of 2^-298 *)
Definition low_of (D : Z) : Z := Z.max (Z.log2 D + 1 - 24) 149.
Definition tail_pat (D : Z) : Z :=
  if 426 <=? Z.log2 D then 2139095040 else (low_of D - 149) * 8388608 + ne D (low_of D).

Lemma tail_range (D : Z) : 0 < D -> Z.log2 D < 426 -> 0 <= ne D (low_of D) <= 16777216 /\
  (149 < low_of D -> 8388608 <= ne D (low_of D)) /\ 149 <= low_of D <= 402.
Proof.
  intros P L. unfold low_of. destruct (Z.log2_spec D P) as [A B]. pose proof (Z.log2_nonneg D) as N.
  set (g := Z.log2 D) in *. clearbody g. set (k := Z.max (g + 1 - 24) 149).
  assert (K : 149 <= k <= 402) by (unfold k; lia). pose proof (pow_pos k ltac:(lia)) as Pk.
  assert (C : D <= 16777216 * 2 ^ k).
  { change 16777216 with (2 ^ 24). rewrite <- Z.pow_add_r by lia. apply Z.lt_le_incl. apply Z.lt_le_trans with (1 := B).
    apply Z.pow_le_mono_r; unfold k; lia. }
  split; [apply (ne_bounds D k 0 16777216); lia | split; [| exact K]]. intro G.
  assert (E : 8388608 * 2 ^ k <= D).
  { change 8388608 with (2 ^ 23). rewrite <- Z.pow_add_r by lia. replace (23 + k) with g by (unfold k in *; lia).
    exact A. }
  apply (ne_bounds D k 8388608 16777216); lia.
Qed.
Lemma tail_small (D : Z) : 0 < D -> 0 <= tail_pat D <= 2139095040.
Proof.
  intro P. unfold tail_pat. destruct (Z.leb_spec 426 (Z.log2 D)) as [L | L]; [lia |].
  destruct (tail_range D P L) as (A & _ & B). lia.
Qed.

Lemma fin_is (neg : bool) (top : Z) (z : list Z) : digits (at_word z) 37 -> high z top 37 -> ds (at_word z) 37 <> 0 ->
  fin neg top z = (if neg then 2147483648 else 0) + tail_pat (ds (at_word z) 37).
Proof.
  intros D H N. destruct (top_bits z top D H N) as (T & B1 & B2). pose proof (ds_range _ _ D) as R. unfold fin.
  set (V := ds (at_word z) 37) in *. set (len := 16 * top + d32_bits (at_word z top)) in *.
  assert (G : Z.log2 V = len - 1).
  { apply Z.log2_unique; [unfold len; lia |]. replace (Z.succ (len - 1)) with len by lia. exact B2. }
  assert (P : 0 < V) by lia. pose proof (tail_small V P) as S. revert S. unfold tail_pat. rewrite G.
  assert (LS : forall e : Z, 0 <= e <= 2139095040 -> Z.lor (if neg then 2147483648 else 0) e = (if neg then 2147483648
    else 0) + e).
  { intros e He. destruct neg; [| reflexivity]. change 2147483648 with (1 * 2 ^ 31). apply lor_disj; [lia |].
    change (2 ^ 31) with 2147483648. lia. }
  destruct (Z.ltb_spec 426 len) as [L | L]; destruct (Z.leb_spec 426 (len - 1)) as [M | M]; try (exfalso; lia); intro S.
  - apply LS. exact S.
  - assert (Lo : (if 173 <? len then len - 24 else 149) = low_of V).
    { unfold low_of. rewrite G. destruct (Z.ltb_spec 173 len); lia. }
    rewrite Lo. destruct (tail_range V P ltac:(lia)) as (A & _ & K).
    assert (BV : V < 2 ^ (low_of V + 24)).
    { apply Z.lt_le_trans with (1 := proj2 B2). apply Z.pow_le_mono_r; [lia |]. unfold low_of. rewrite G. lia. }
    unfold V in BV at 1. rewrite (up_is z (low_of V) D ltac:(lia) BV). fold V.
    rewrite shl_is by lia. change (2 ^ 23) with 8388608. rewrite (cut_small ((low_of V - 149) * 8388608)) by lia.
    rewrite cut_small by lia. apply LS. exact S.
Qed.

Theorem end_is (s : list Z) (P N : Z) : at_word s 74 = 0 ->
  (forall i : Z, 0 <= i < 74 -> column (at_word s i)) ->
  P = ds (fun i => at_word s (0 + i)) 37 -> N = ds (fun i => at_word s (37 + i)) 37 -> P < U 37 -> N < U 37 ->
  d32_round s = if P =? N then 0 else (if P <? N then 2147483648 else 0) + tail_pat (Z.abs (P - N)).
Proof.
  intros B C EP EN HP HN. rewrite round_form, B. cbn [Z.eqb negb].
  destruct (carry_is s 0) as [Da Ea]; [intros i Hi; apply C; lia | rewrite <- EP; exact HP |].
  destruct (carry_is s 37) as [Db Eb]; [intros i Hi; apply C; lia | rewrite <- EN; exact HN |].
  rewrite <- EP in Ea. rewrite <- EN in Eb. rewrite (cmp_is _ _ Da Db), Ea, Eb.
  destruct (Z.eqb_spec P N) as [E | E]; cbn [negb]; [reflexivity |].
  assert (K : forall (a b : list Z) (g : bool), digits (at_word a) 37 -> digits (at_word b) 37 ->
    ds (at_word b) 37 < ds (at_word a) 37 -> (let '(_, top, z0) := subd a b in fin g top (z0 ++ [0; 0])) =
      (if g then 2147483648 else 0) + tail_pat (ds (at_word a) 37 - ds (at_word b) 37)).
  { intros a b g A1 B1 L. destruct (subd_is a b A1 B1 ltac:(lia)) as (top & z & -> & Lz & Dz & Ez & Hz).
    assert (G : forall j : Z, 0 <= j < Z.of_nat 37 -> at_word (z ++ [0; 0]) j = at_word z j) by (intros j Hj;
      apply at_old; lia).
    rewrite <- Ez, <- (ds_ext _ _ _ G). apply fin_is.
    - intros j Hj. rewrite G by exact Hj. apply Dz. exact Hj.
    - destruct Hz as [(T & A) | (T & X & A)]; [left | right].
      + split; [exact T |]. intros j Hj. rewrite G by exact Hj. apply A. exact Hj.
      + split; [exact T | split; [rewrite G by exact T; exact X |]]. intros j Hj. rewrite G by lia. apply A. exact Hj.
    - rewrite (ds_ext _ _ _ G), Ez. lia. }
  destruct (Z.ltb_spec P N) as [L | L].
  - rewrite K by (try assumption; lia). rewrite Ea, Eb. do 2 f_equal. lia.
  - rewrite K by (try assumption; lia). rewrite Ea, Eb. do 2 f_equal. lia.
Qed.

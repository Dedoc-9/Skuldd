(* CRQL_Words.v: the first part of lemma L11 (statement CRQL_Limb_Statement.v). A limb word and its value; the
   columns of a product; the high product, the difference and the 24-bit product on limb lists, each returning the
   limbs of the value the 128-bit operation has, with every 32-bit guard passed. Integers and lists only.
   Written by the assistant, 2026-11-28 (UTC). A proof file in scratch. *)
(* ADAPTED TO VERSION 2 of the statements by the assistant, 2026-11-29 (UTC), by port/port_v1.py. Against version 1
   (sha256 69d1d37ffe46f899d856ddf061b653c1cf28e8cfb6469db888fd0cfac5589f95): the imports (the guards are
   CRQ_Guard.v's; the unfolding equations of the eight list_rect definitions are CRQL_Unfold.v's); limbsn is a
   nat_rect term with its two unfolding equations limbsn_0 and limbsn_S; every "cbn [f]" on limbsn or on one of the
   eight definitions is a rewrite with the unfolding equation of the case. Every other line is version 1's. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_NoWrap_Statement CRQ_NoWrap CRQL_Limb_Statement.
From MKF.sincos32c Require Import CRQL_Unfold.
Import ListNotations.
Local Open Scope Z_scope.

Local Notation T32 := 4294967296.

Ltac dlia := Z.div_mod_to_equations; lia.

(* the value of a limb list, least significant first; n limbs of a value; a limb *)
Definition val (l : list Z) : Z := fold_right (fun x acc => x + 65536 * acc) 0 l.
(* limbsn, by nat_rect (version 1 wrote it as a recursive definition of its own): no limb for n = 0; at S n',
   go y stands for limbsn n' y *)
Definition limbsn (n : nat) (x : Z) : list Z :=
  @nat_rect (fun _ : nat => Z -> list Z) (fun _ : Z => @nil Z)
    (fun (_ : nat) (go : Z -> list Z) (y : Z) => y mod 65536 :: go (y / 65536)) n x.
Definition lim (x : Z) : Prop := 0 <= x < 65536.
Definition colb (B : Z) (col : list Z) : Prop := Forall (fun c => 0 <= c <= B) col.

Lemma land16 : forall x : Z, Z.land x 65535 = x mod 65536.
Proof. intro x. change 65535 with (Z.ones 16). rewrite Z.land_ones by lia. reflexivity. Qed.

Lemma shr16 : forall x : Z, Z.shiftr x 16 = x / 65536.
Proof. intro x. rewrite Z.shiftr_div_pow2 by lia. reflexivity. Qed.

Lemma val_cons : forall (x : Z) (l : list Z), val (x :: l) = x + 65536 * val l.
Proof. reflexivity. Qed.

Lemma limbsn_0 : forall x : Z, limbsn 0 x = [].
Proof. intro x. reflexivity. Qed.

Lemma limbsn_S : forall (n : nat) (x : Z), limbsn (S n) x = x mod 65536 :: limbsn n (x / 65536).
Proof. intros n x. reflexivity. Qed.

Lemma limbsn_length : forall (n : nat) (x : Z), length (limbsn n x) = n.
Proof.
  induction n; intro x; [reflexivity | rewrite limbsn_S; cbn [length]; rewrite IHn; reflexivity].
Qed.

Lemma limbsn_lim : forall (n : nat) (x : Z), Forall lim (limbsn n x).
Proof.
  induction n; intro x; [rewrite limbsn_0 | rewrite limbsn_S]; constructor.
  - unfold lim. apply Z.mod_pos_bound. lia.
  - apply IHn.
Qed.

Lemma val_limbsn : forall (n : nat) (x : Z), val (limbsn n x) = x mod 65536 ^ Z.of_nat n.
Proof.
  induction n; intro x.
  - change (0 = x mod 1). rewrite Z.mod_1_r. reflexivity.
  - rewrite limbsn_S, val_cons, IHn, Nat2Z.inj_succ, Z.pow_succ_r by lia.
    rewrite Z.rem_mul_r; [reflexivity | lia | apply Z.pow_pos_nonneg; lia].
Qed.

Lemma limbsn_val : forall l : list Z, Forall lim l -> limbsn (length l) (val l) = l.
Proof.
  induction l as [|x l IH]; intro H; [reflexivity|].
  inversion H as [|? ? Hx Hl]; subst. unfold lim in Hx.
  cbn [length]. rewrite limbsn_S, val_cons.
  replace ((x + 65536 * val l) mod 65536) with x by dlia.
  replace ((x + 65536 * val l) / 65536) with (val l) by dlia.
  rewrite (IH Hl). reflexivity.
Qed.

Lemma val_app : forall l1 l2 : list Z, val (l1 ++ l2) = val l1 + 65536 ^ Z.of_nat (length l1) * val l2.
Proof.
  induction l1 as [|x l1 IH]; intro l2.
  - change (val l2 = 0 + 1 * val l2). lia.
  - change (val (x :: (l1 ++ l2)) = val (x :: l1) + 65536 ^ Z.of_nat (S (length l1)) * val l2).
    rewrite !val_cons, IH, Nat2Z.inj_succ, Z.pow_succ_r by lia. ring.
Qed.

Lemma limbsn_add : forall (n : nat) (a b : Z), limbsn n (a + 65536 ^ Z.of_nat n * b) = limbsn n a.
Proof.
  induction n; intros a b; [reflexivity|].
  rewrite !limbsn_S. rewrite Nat2Z.inj_succ, Z.pow_succ_r by lia.
  replace (a + 65536 * 65536 ^ Z.of_nat n * b) with (a + (65536 ^ Z.of_nat n * b) * 65536) by ring.
  rewrite Z.mod_add by lia. rewrite Z.div_add by lia. rewrite IHn. reflexivity.
Qed.

(* limbs8 of the statement is limbsn 8 *)
Lemma limb_at : forall c k : Z, 0 <= k -> Z.land (Z.shiftr c (16 * k)) 65535 = (c / 2 ^ (16 * k)) mod 65536.
Proof. intros c k Hk. rewrite Z.shiftr_div_pow2 by lia. apply land16. Qed.

Lemma limbs8_n : forall c : Z, limbs8 c = limbsn 8 c.
Proof.
  intro c. unfold limbs8, L8. cbn [map]. rewrite !limb_at by lia. rewrite !limbsn_S, limbsn_0.
  rewrite !Z.div_div by lia.
  change (c / 2 ^ (16 * 0)) with (c / 1). rewrite Z.div_1_r. reflexivity.
Qed.

Lemma limbs8_lim : forall c : Z, Forall lim (limbs8 c).
Proof. intro c. rewrite limbs8_n. apply limbsn_lim. Qed.

Lemma limbs8_length : forall c : Z, length (limbs8 c) = 8%nat.
Proof. intro c. reflexivity. Qed.

Lemma val_limbs8 : forall c : Z, 0 <= c < 2 ^ 128 -> val (limbs8 c) = c.
Proof.
  intros c H. rewrite limbs8_n, val_limbsn. change (65536 ^ Z.of_nat 8) with (2 ^ 128).
  apply Z.mod_small. exact H.
Qed.

(* ---- col[j] += v, and the columns of a product ---- *)

Lemma addat_ok : forall (col : list Z) (j : nat) (v B : Z),
  (j < length col)%nat -> 0 <= v -> colb B col -> B + v < T32 ->
  exists col', addat j v col = Some col' /\ length col' = length col /\
               val col' = val col + v * 65536 ^ Z.of_nat j /\ colb (B + v) col'.
Proof.
  unfold colb. induction col as [|c rest IH]; intros j v B Hj Hv Hb Hlt; [cbn in Hj; lia|].
  inversion Hb as [|? ? Hc Hr]; subst. cbn in Hc. destruct j as [|j'].
  - rewrite addat_cons_O. unfold add32. rewrite word32_some by lia. cbn [bind].
    exists ((c + v) :: rest). split; [reflexivity|]. split; [reflexivity|]. split.
    + rewrite !val_cons. change (65536 ^ Z.of_nat 0) with 1. lia.
    + constructor; [cbn; lia|]. eapply Forall_impl; [|exact Hr]. cbn. intros a Ha. lia.
  - rewrite addat_cons_S. cbn [length] in Hj.
    destruct (IH j' v B ltac:(lia) Hv Hr Hlt) as (r & Er & Lr & Vr & Br).
    rewrite Er. cbn [bind]. exists (c :: r). split; [reflexivity|]. split; [|split].
    + cbn [length]. rewrite Lr. reflexivity.
    + rewrite !val_cons, Vr, Nat2Z.inj_succ, Z.pow_succ_r by lia. ring.
    + constructor; [cbn; lia|exact Br].
Qed.

Lemma mul_step_ok : forall (ai bk : Z) (j : nat) (col : list Z) (B : Z),
  lim ai -> lim bk -> (S j < length col)%nat -> colb B col -> 0 <= B -> B + 131070 < T32 ->
  exists col', mul_step ai bk j col = Some col' /\ length col' = length col /\
               val col' = val col + ai * bk * 65536 ^ Z.of_nat j /\ colb (B + 131070) col'.
Proof.
  intros ai bk j col B Ha Hb Hj Hc HB Hlt. unfold lim in *. unfold mul_step, mul32.
  assert (Hp : 0 <= ai * bk <= 4294836225).
  { split; [apply Z.mul_nonneg_nonneg; lia|].
    change 4294836225 with (65535 * 65535). apply Z.mul_le_mono_nonneg; lia. }
  rewrite word32_some by lia. cbn [bind]. rewrite land16, shr16.
  remember (ai * bk) as p eqn:Ep.
  assert (H1 : 0 <= p mod 65536 <= 65535) by dlia.
  assert (H2 : 0 <= p / 65536 <= 65535) by dlia.
  destruct (addat_ok col j (p mod 65536) B ltac:(lia) ltac:(lia) Hc ltac:(lia)) as (c1 & E1 & L1 & V1 & B1).
  rewrite E1. cbn [bind].
  destruct (addat_ok c1 (S j) (p / 65536) (B + p mod 65536) ltac:(lia) ltac:(lia) B1 ltac:(lia))
    as (c2 & E2 & L2 & V2 & B2).
  rewrite E2. exists c2. split; [reflexivity|]. split; [lia|]. split.
  - rewrite V2, V1, Nat2Z.inj_succ, Z.pow_succ_r by lia.
    pose proof (Z.div_mod p 65536 ltac:(lia)) as D.
    remember (p / 65536) as q. remember (p mod 65536) as r. rewrite D. ring.
  - unfold colb in *. eapply Forall_impl; [|exact B2]. cbn. intros a Ha'. lia.
Qed.

Lemma mul_row_ok : forall (bs : list Z) (ai : Z) (j : nat) (col : list Z) (B : Z),
  lim ai -> Forall lim bs -> (j + length bs < length col)%nat -> colb B col -> 0 <= B ->
  B + 131070 * Z.of_nat (length bs) < T32 ->
  exists col', mul_row ai bs j col = Some col' /\ length col' = length col /\
               val col' = val col + ai * val bs * 65536 ^ Z.of_nat j /\
               colb (B + 131070 * Z.of_nat (length bs)) col'.
Proof.
  induction bs as [|bk rest IH]; intros ai j col B Ha Hbs Hj Hc HB Hlt.
  - exists col. split; [reflexivity|]. split; [reflexivity|]. split.
    + change (val []) with 0. ring.
    + replace (B + 131070 * Z.of_nat (length (@nil Z))) with B by (cbn [length]; lia). exact Hc.
  - inversion Hbs as [|? ? Hbk Hrest]; subst. cbn [length] in Hj, Hlt.
    destruct (mul_step_ok ai bk j col B Ha Hbk ltac:(lia) Hc HB ltac:(lia)) as (c1 & E1 & L1 & V1 & B1).
    rewrite mul_row_cons. rewrite E1. cbn [bind].
    destruct (IH ai (S j) c1 (B + 131070) Ha Hrest ltac:(lia) B1 ltac:(lia) ltac:(lia))
      as (c2 & E2 & L2 & V2 & B2).
    rewrite E2. exists c2. split; [reflexivity|]. split; [lia|]. split.
    + rewrite V2, V1, val_cons, Nat2Z.inj_succ, Z.pow_succ_r by lia. ring.
    + replace (B + 131070 * Z.of_nat (length (bk :: rest)))
        with (B + 131070 + 131070 * Z.of_nat (length rest)) by (cbn [length]; lia).
      exact B2.
Qed.

Lemma mul_cols_ok : forall (az bs : list Z) (i : nat) (col : list Z) (B : Z),
  Forall lim az -> Forall lim bs -> length bs = 8%nat -> (i + length az + 8 <= length col)%nat ->
  colb B col -> 0 <= B -> B + 1048560 * Z.of_nat (length az) < T32 ->
  exists col', mul_cols az bs i col = Some col' /\ length col' = length col /\
               val col' = val col + val az * val bs * 65536 ^ Z.of_nat i /\
               colb (B + 1048560 * Z.of_nat (length az)) col'.
Proof.
  induction az as [|ai rest IH]; intros bs i col B Haz Hbs Lb Hi Hc HB Hlt.
  - exists col. split; [reflexivity|]. split; [reflexivity|]. split.
    + change (val []) with 0. ring.
    + replace (B + 1048560 * Z.of_nat (length (@nil Z))) with B by (cbn [length]; lia). exact Hc.
  - inversion Haz as [|? ? Hai Hrest]; subst. cbn [length] in Hi, Hlt.
    destruct (mul_row_ok bs ai i col B Hai Hbs ltac:(lia) Hc HB ltac:(lia)) as (c1 & E1 & L1 & V1 & B1).
    replace (B + 131070 * Z.of_nat (length bs)) with (B + 1048560) in B1 by lia.
    rewrite mul_cols_cons. rewrite E1. cbn [bind].
    destruct (IH bs (S i) c1 (B + 1048560) Hrest Hbs Lb ltac:(lia) B1 ltac:(lia) ltac:(lia))
      as (c2 & E2 & L2 & V2 & B2).
    rewrite E2. exists c2. split; [reflexivity|]. split; [lia|]. split.
    + rewrite V2, V1, val_cons, Nat2Z.inj_succ, Z.pow_succ_r by lia. ring.
    + replace (B + 1048560 * Z.of_nat (length (ai :: rest)))
        with (B + 1048560 + 1048560 * Z.of_nat (length rest)) by (cbn [length]; lia).
      exact B2.
Qed.

(* ---- the carry along a list of columns, and the limbs of the columns ---- *)

Lemma carry_of_ok : forall (cols : list Z) (carry M : Z), colb M cols -> 0 <= carry <= M -> 2 * M < T32 ->
  exists c, carry_of cols carry = Some c /\ c = (val cols + carry) / 65536 ^ Z.of_nat (length cols) /\
            0 <= c <= M.
Proof.
  unfold colb. induction cols as [|x rest IH]; intros carry M Hc Hk HM.
  - exists carry. split; [reflexivity|]. split; [|lia].
    change (carry = (0 + carry) / 1). rewrite Z.div_1_r. lia.
  - inversion Hc as [|? ? Hx Hr]; subst. cbn in Hx. rewrite carry_of_cons. unfold add32. rewrite word32_some by lia.
    cbn [bind]. rewrite shr16.
    destruct (IH ((x + carry) / 65536) M Hr ltac:(dlia) HM) as (c & E & V & Bc).
    exists c. split; [exact E|]. split; [|exact Bc].
    rewrite V, val_cons. cbn [length]. rewrite Nat2Z.inj_succ, Z.pow_succ_r by lia.
    rewrite <- Z.div_div by (try lia; apply Z.pow_pos_nonneg; lia).
    f_equal. dlia.
Qed.

Lemma limbs_of_ok : forall (cols : list Z) (carry M : Z), colb M cols -> 0 <= carry <= M -> 2 * M < T32 ->
  limbs_of cols carry = Some (limbsn (length cols) (val cols + carry)).
Proof.
  unfold colb. induction cols as [|x rest IH]; intros carry M Hc Hk HM; [reflexivity|].
  inversion Hc as [|? ? Hx Hr]; subst. cbn in Hx. rewrite limbs_of_cons. unfold add32. rewrite word32_some by lia.
  cbn [bind]. rewrite shr16, land16.
  rewrite (IH ((x + carry) / 65536) M Hr ltac:(dlia) HM). cbn [bind length]. rewrite limbsn_S, val_cons.
  replace ((x + 65536 * val rest + carry) mod 65536) with ((x + carry) mod 65536) by dlia.
  replace ((x + 65536 * val rest + carry) / 65536) with (val rest + (x + carry) / 65536) by dlia.
  reflexivity.
Qed.

(* splitting a list of columns at 8 *)
Lemma split8 : forall (col : list Z) (M : Z), (8 <= length col)%nat -> colb M col ->
  length (firstn 8 col) = 8%nat /\ colb M (firstn 8 col) /\ colb M (skipn 8 col) /\
  val col = val (firstn 8 col) + 2 ^ 128 * val (skipn 8 col).
Proof.
  intros col M L Hc. unfold colb in *.
  assert (Lf : length (firstn 8 col) = 8%nat) by (apply firstn_length_le; exact L).
  pose proof Hc as Hc'. rewrite <- (firstn_skipn 8 col) in Hc'. apply Forall_app in Hc'.
  destruct Hc' as [Bf Bs].
  pose proof (val_app (firstn 8 col) (skipn 8 col)) as V. rewrite firstn_skipn, Lf in V.
  change (65536 ^ Z.of_nat 8) with (2 ^ 128) in V.
  repeat split; assumption.
Qed.

(* ---- crql_mulhi ---- *)

Theorem mulhi_l_val : forall a b : list Z, Forall lim a -> Forall lim b -> length a = 8%nat ->
  length b = 8%nat -> mulhi_l a b = Some (limbsn 8 (val a * val b / 2 ^ 128)).
Proof.
  intros a b Ha Hb La Lb. unfold mulhi_l.
  assert (H1 : (0 + length a + 8 <= length (repeat 0 16))%nat) by (rewrite La; cbn; lia).
  assert (H2 : colb 0 (repeat 0 16)).
  { unfold colb. apply Forall_forall. intros x Hx. apply repeat_spec in Hx. lia. }
  assert (H3 : 0 + 1048560 * Z.of_nat (length a) < T32) by (rewrite La; lia).
  destruct (mul_cols_ok a b 0 (repeat 0 16) 0 Ha Hb Lb H1 H2 ltac:(lia) H3) as (col & E & L & V & Bc).
  rewrite E. cbn [bind].
  replace (0 + 1048560 * Z.of_nat (length a)) with 8388480 in Bc by (rewrite La; lia).
  change (val (repeat 0 16)) with 0 in V. change (65536 ^ Z.of_nat 0) with 1 in V.
  assert (L16 : (8 <= length col)%nat) by (rewrite L; cbn; lia).
  destruct (split8 col 8388480 L16 Bc) as (Lf & Bf & Bs & Vs).
  destruct (carry_of_ok (firstn 8 col) 0 8388480 Bf ltac:(lia) ltac:(lia)) as (c & Ec & Vc & Bcc).
  rewrite Ec. cbn [bind].
  rewrite (limbs_of_ok (skipn 8 col) c 8388480 Bs Bcc ltac:(lia)).
  assert (Ls : length (skipn 8 col) = 8%nat) by (rewrite length_skipn, L; reflexivity).
  rewrite Ls. do 2 f_equal.
  rewrite Vc, Lf, Z.add_0_r. change (65536 ^ Z.of_nat 8) with (2 ^ 128).
  replace (val a * val b) with (val (firstn 8 col) + val (skipn 8 col) * 2 ^ 128) by lia.
  rewrite Z.div_add by lia. lia.
Qed.

Theorem mulhi_l_ok : forall a b : Z, 0 <= a < 2 ^ 128 -> 0 <= b < 2 ^ 128 ->
  mulhi_l (limbs8 a) (limbs8 b) = Some (limbs8 (mulhi a b)).
Proof.
  intros a b Ha Hb.
  rewrite (mulhi_l_val (limbs8 a) (limbs8 b) (limbs8_lim a) (limbs8_lim b) eq_refl eq_refl).
  rewrite !val_limbs8 by assumption. rewrite limbs8_n. unfold mulhi.
  rewrite Z.shiftr_div_pow2 by lia. reflexivity.
Qed.

(* ---- crql_sub ---- *)

Lemma sub_l_val : forall (a b : list Z) (bo : Z), Forall lim a -> Forall lim b -> length a = length b ->
  0 <= bo <= 1 -> sub_l a b bo = Some (limbsn (length a) (val a - val b - bo)).
Proof.
  induction a as [|x a IH]; intros b bo Ha Hb L Hbo.
  - destruct b; reflexivity.
  - destruct b as [|y b]; [cbn in L; lia|].
    inversion Ha as [|? ? Hx Ha']; inversion Hb as [|? ? Hy Hb']; subst. unfold lim in Hx, Hy.
    rewrite sub_l_cons. unfold add32, sub32. rewrite word32_some by lia. cbn [bind].
    rewrite (sub_some 32 (x + 65536) y) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
    rewrite (sub_some 32 (x + 65536 - y) bo) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
    rewrite shr16, land16.
    rewrite (sub_some 32 1 ((x + 65536 - y - bo) / 65536)) by (change (Z.shiftl 1 32) with T32; dlia).
    cbn [bind]. cbn [length] in L.
    rewrite (IH b (1 - (x + 65536 - y - bo) / 65536) Ha' Hb' ltac:(lia) ltac:(dlia)).
    cbn [bind length]. rewrite limbsn_S, !val_cons.
    replace ((x + 65536 * val a - (y + 65536 * val b) - bo) mod 65536)
      with ((x + 65536 - y - bo) mod 65536) by dlia.
    replace ((x + 65536 * val a - (y + 65536 * val b) - bo) / 65536)
      with (val a - val b - (1 - (x + 65536 - y - bo) / 65536)) by dlia.
    reflexivity.
Qed.

Theorem sub_l_ok : forall a b : Z, 0 <= b <= a -> a < 2 ^ 128 ->
  sub_l (limbs8 a) (limbs8 b) 0 = Some (limbs8 (a - b)).
Proof.
  intros a b Hab Ha.
  rewrite (sub_l_val (limbs8 a) (limbs8 b) 0 (limbs8_lim a) (limbs8_lim b) eq_refl ltac:(lia)).
  rewrite !val_limbs8 by lia. rewrite limbs8_length, limbs8_n. do 2 f_equal. lia.
Qed.

(* ---- crql_mul24 ---- *)

Lemma mul24_step_ok : forall (u0 u1 tj : Z) (j : nat) (col : list Z) (B : Z),
  lim u0 -> lim u1 -> lim tj -> (S (S j) < length col)%nat -> colb B col -> 0 <= B -> B + 262140 < T32 ->
  exists col', mul24_step u0 u1 tj j col = Some col' /\ length col' = length col /\
               val col' = val col + (u0 + 65536 * u1) * tj * 65536 ^ Z.of_nat j /\ colb (B + 262140) col'.
Proof.
  intros u0 u1 tj j col B H0 H1 Ht Hj Hc HB Hlt. unfold lim in *. unfold mul24_step, mul32, add32.
  assert (Hp0 : 0 <= u0 * tj <= 4294836225).
  { split; [apply Z.mul_nonneg_nonneg; lia|].
    change 4294836225 with (65535 * 65535). apply Z.mul_le_mono_nonneg; lia. }
  assert (Hp1 : 0 <= u1 * tj <= 4294836225).
  { split; [apply Z.mul_nonneg_nonneg; lia|].
    change 4294836225 with (65535 * 65535). apply Z.mul_le_mono_nonneg; lia. }
  rewrite (word32_some (u0 * tj)) by lia. cbn [bind].
  rewrite (word32_some (u1 * tj)) by lia. cbn [bind].
  rewrite !land16, !shr16.
  remember (u0 * tj) as p0 eqn:Ep0. remember (u1 * tj) as p1 eqn:Ep1.
  assert (A0 : 0 <= p0 mod 65536 <= 65535) by dlia.
  assert (A1 : 0 <= p0 / 65536 <= 65535) by dlia.
  assert (A2 : 0 <= p1 mod 65536 <= 65535) by dlia.
  assert (A3 : 0 <= p1 / 65536 <= 65535) by dlia.
  destruct (addat_ok col j (p0 mod 65536) B ltac:(lia) ltac:(lia) Hc ltac:(lia)) as (c0 & E0 & L0 & V0 & B0).
  rewrite E0. cbn [bind].
  rewrite (word32_some (p0 / 65536 + p1 mod 65536)) by lia. cbn [bind].
  destruct (addat_ok c0 (S j) (p0 / 65536 + p1 mod 65536) (B + p0 mod 65536) ltac:(lia) ltac:(lia) B0
              ltac:(lia)) as (c1 & E1 & L1 & V1 & B1).
  rewrite E1. cbn [bind].
  destruct (addat_ok c1 (S (S j)) (p1 / 65536) (B + p0 mod 65536 + (p0 / 65536 + p1 mod 65536)) ltac:(lia)
              ltac:(lia) B1 ltac:(lia)) as (c2 & E2 & L2 & V2 & B2).
  rewrite E2. exists c2. split; [reflexivity|]. split; [lia|]. split.
  - rewrite V2, V1, V0, !Nat2Z.inj_succ, !Z.pow_succ_r by lia.
    pose proof (Z.div_mod p0 65536 ltac:(lia)) as D0. pose proof (Z.div_mod p1 65536 ltac:(lia)) as D1.
    replace ((u0 + 65536 * u1) * tj) with (p0 + 65536 * p1) by (subst p0 p1; ring).
    remember (p0 / 65536) as q0. remember (p0 mod 65536) as r0.
    remember (p1 / 65536) as q1. remember (p1 mod 65536) as r1.
    rewrite D0, D1. ring.
  - unfold colb in *. eapply Forall_impl; [|exact B2]. cbn. intros a Ha'. lia.
Qed.

Lemma mul24_cols_ok : forall (ts : list Z) (u0 u1 : Z) (j : nat) (col : list Z) (B : Z),
  lim u0 -> lim u1 -> Forall lim ts -> (j + length ts + 1 < length col)%nat -> colb B col -> 0 <= B ->
  B + 262140 * Z.of_nat (length ts) < T32 ->
  exists col', mul24_cols u0 u1 ts j col = Some col' /\ length col' = length col /\
               val col' = val col + (u0 + 65536 * u1) * val ts * 65536 ^ Z.of_nat j /\
               colb (B + 262140 * Z.of_nat (length ts)) col'.
Proof.
  induction ts as [|tj rest IH]; intros u0 u1 j col B H0 H1 Hts Hj Hc HB Hlt.
  - exists col. split; [reflexivity|]. split; [reflexivity|]. split.
    + change (val []) with 0. ring.
    + replace (B + 262140 * Z.of_nat (length (@nil Z))) with B by (cbn [length]; lia). exact Hc.
  - inversion Hts as [|? ? Htj Hrest]; subst. cbn [length] in Hj, Hlt.
    destruct (mul24_step_ok u0 u1 tj j col B H0 H1 Htj ltac:(lia) Hc HB ltac:(lia))
      as (c1 & E1 & L1 & V1 & B1).
    rewrite mul24_cols_cons. rewrite E1. cbn [bind].
    destruct (IH u0 u1 (S j) c1 (B + 262140) H0 H1 Hrest ltac:(lia) B1 ltac:(lia) ltac:(lia))
      as (c2 & E2 & L2 & V2 & B2).
    rewrite E2. exists c2. split; [reflexivity|]. split; [lia|]. split.
    + rewrite V2, V1, val_cons, Nat2Z.inj_succ, Z.pow_succ_r by lia. ring.
    + replace (B + 262140 * Z.of_nat (length (tj :: rest)))
        with (B + 262140 + 262140 * Z.of_nat (length rest)) by (cbn [length]; lia).
      exact B2.
Qed.

Theorem mul24_l_ok : forall un t : Z, 0 <= un < T32 -> 0 <= t < 2 ^ 112 ->
  mul24_l un (limbs8 t) = Some (limbs8 (un * t)).
Proof.
  intros un t Hun Ht. unfold mul24_l. rewrite land16, shr16.
  assert (U0 : lim (un mod 65536)) by (unfold lim; dlia).
  assert (U1 : lim (un / 65536)) by (unfold lim; dlia).
  assert (Ets : firstn 7 (limbs8 t) = limbsn 7 t) by (rewrite limbs8_n; reflexivity).
  rewrite Ets.
  assert (H2 : colb 0 (repeat 0 9)).
  { unfold colb. apply Forall_forall. intros x Hx. apply repeat_spec in Hx. lia. }
  destruct (mul24_cols_ok (limbsn 7 t) (un mod 65536) (un / 65536) 0 (repeat 0 9) 0 U0 U1 (limbsn_lim 7 t)
              ltac:(rewrite limbsn_length; cbn; lia) H2 ltac:(lia) ltac:(rewrite limbsn_length; lia))
    as (col & E & L & V & Bc).
  rewrite E. cbn [bind].
  replace (0 + 262140 * Z.of_nat (length (limbsn 7 t))) with 1834980 in Bc by (rewrite limbsn_length; lia).
  change (val (repeat 0 9)) with 0 in V. change (65536 ^ Z.of_nat 0) with 1 in V.
  assert (L9 : (8 <= length col)%nat) by (rewrite L; cbn; lia).
  destruct (split8 col 1834980 L9 Bc) as (Lf & Bf & Bs & Vs).
  rewrite (limbs_of_ok (firstn 8 col) 0 1834980 Bf ltac:(lia) ltac:(lia)).
  rewrite Lf, limbs8_n. f_equal.
  rewrite val_limbsn in V. change (65536 ^ Z.of_nat 7) with (2 ^ 112) in V.
  rewrite (Z.mod_small t (2 ^ 112)) in V by exact Ht.
  assert (Eun : un mod 65536 + 65536 * (un / 65536) = un) by dlia.
  rewrite Eun in V.
  replace (un * t) with (val (firstn 8 col) + 0 + 65536 ^ Z.of_nat 8 * val (skipn 8 col)).
  - symmetry. apply limbsn_add.
  - change (65536 ^ Z.of_nat 8) with (2 ^ 128). lia.
Qed.

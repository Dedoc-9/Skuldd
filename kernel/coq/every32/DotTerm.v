(* DotTerm.v: one term of dot32. The four pieces of a finite term, put at the place 16 j, are the product of the two
   sizes: size x * size y in units of 2^-298, where size counts units of 2^-149 (term_fin). Each piece is a digit.
     A term
   with an infinity or a NaN gives a one to the last word (term_bad). The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFA_Pairs.
From MKF.every32 Require Import DOT_Model Number Dot16.
Import ListNotations.
Open Scope Z_scope.

(* ---- cutting out bits ---- *)

Lemma low16_is (z : Z) : low16 z = z mod 65536.
Proof. unfold low16. change 65535 with (Z.ones 16). rewrite Z.land_ones by lia. reflexivity. Qed.
Lemma low16_digit (z : Z) : digit (low16 z).
Proof. rewrite low16_is. apply Z.mod_pos_bound. lia. Qed.
Lemma cut_small (z : Z) : 0 <= z < 4294967296 -> wcut z = z.
Proof. intro H. unfold wcut. apply Z.mod_small. exact H. Qed.
Lemma shr_is (z k : Z) : 0 <= k -> Z.shiftr z k = z / 2 ^ k.
Proof. apply Z.shiftr_div_pow2. Qed.
Lemma shl_is (z k : Z) : 0 <= k -> Z.shiftl z k = z * 2 ^ k.
Proof. apply Z.shiftl_mul_pow2. Qed.
Lemma lor_low (a b k : Z) : 0 <= k -> 0 <= b < 2 ^ k -> Z.lor b (a * 2 ^ k) = b + a * 2 ^ k.
Proof. intros K B. rewrite Z.lor_comm, lor_disj by assumption. ring. Qed.

(* ---- the exponent field and the mantissa of a pattern ---- *)

Definition field (x : Z) : Z := Z.land (Z.shiftr x 23) 255.
Definition lead (x : Z) : Z := if field x =? 0 then 0 else 1.
Definition mant (x : Z) : Z := Z.lor (Z.land x 8388607) (wcut (Z.shiftl (lead x) 23)).

Lemma field_is (x : Z) : field x = (x / 8388608) mod 256.
Proof.
  unfold field. change 255 with (Z.ones 8). rewrite Z.land_ones, shr_is by lia. reflexivity.
Qed.
Lemma low31 (x : Z) : 0 <= x < 4294967296 ->
  (x mod 2147483648) / 8388608 = (x / 8388608) mod 256 /\ (x mod 2147483648) mod 8388608 = x mod 8388608.
Proof. intro H. split; Z.to_euclidean_division_equations; lia. Qed.
Lemma mant_is (x : Z) : 0 <= x < 4294967296 -> field x <> 255 ->
  0 <= mant x < 16777216 /\ 0 <= field x - lead x <= 253 /\
  size (x mod 2147483648) = mant x * 2 ^ (field x - lead x).
Proof.
  intros H F. destruct (low31 x H) as [L1 L2]. unfold size. rewrite L1, L2, <- field_is.
  assert (R : 0 <= field x < 256) by (rewrite field_is; apply Z.mod_pos_bound; lia).
  assert (B : Z.land x 8388607 = x mod 8388608) by (change 8388607 with (Z.ones 23); apply Z.land_ones; lia).
  pose proof (Z.mod_pos_bound x 8388608 ltac:(lia)) as B0. unfold mant, lead. rewrite B.
  destruct (Z.eqb_spec (field x) 0) as [E | E].
  - rewrite E. change (wcut (Z.shiftl 0 23)) with 0. rewrite Z.lor_0_r. change (2 ^ (0 - 0)) with 1. lia.
  - change (wcut (Z.shiftl 1 23)) with (1 * 2 ^ 23). rewrite lor_low by (change (2 ^ 23) with 8388608; lia).
    change (1 * 2 ^ 23) with 8388608. split; [lia | split; [lia |]]. rewrite (Z.add_comm (x mod 8388608)). reflexivity.
Qed.

(* ---- the pieces ---- *)

(* one digit moved n places up: what stays below 2^16 and what goes over *)
Lemma moved (l n : Z) : digit l -> 0 <= n <= 15 -> exists h r : Z,
  Z.shiftr l (16 - n) = h /\ low16 (wcut (Z.shiftl l n)) = r * 2 ^ n /\ 0 <= h < 2 ^ n /\
  0 <= r * 2 ^ n <= 65536 - 2 ^ n /\ l * 2 ^ n = h * 65536 + r * 2 ^ n.
Proof.
  unfold digit. intros L N. rewrite shr_is, shl_is, low16_is by lia.
  assert (E : 2 ^ (16 - n) * 2 ^ n = 65536) by (rewrite <- Z.pow_add_r by lia; replace (16 - n + n) with 16 by lia;
    reflexivity).
  assert (B : 1 <= 2 ^ n <= 32768).
  { split; [apply (Z.pow_le_mono_r 2 0 n); lia | apply (Z.pow_le_mono_r 2 n 15); lia]. }
  set (u := 2 ^ n) in *. set (v := 2 ^ (16 - n)) in *. clearbody u v. assert (V : 0 < v) by nia.
  pose proof (Z.div_mod l v ltac:(lia)) as D. pose proof (Z.mod_pos_bound l v V) as R.
  exists (l / v), (l mod v). set (h := l / v) in *. set (r := l mod v) in *. clearbody h r.
  assert (H0 : 0 <= h) by nia. assert (H1 : h < u) by nia. assert (R1 : 0 <= r * u <= 65536 - u) by nia.
  assert (S : l * u = h * 65536 + r * u) by (rewrite D, <- E; ring).
  split; [reflexivity | split; [| split; [lia | split; [exact R1 | exact S]]]].
  rewrite cut_small by nia. rewrite S. rewrite Z.add_comm, Z_mod_plus_full. apply Z.mod_small. lia.
Qed.

Definition pieces (mx my n : Z) : Z * Z * Z * Z :=
  let a := wcut (low16 mx * low16 my) in
  let b := wcut (Z.shiftr a 16 + wcut (wcut (low16 mx * Z.shiftr my 16) + wcut (Z.shiftr mx 16 * low16 my))) in
  let l2 := wcut (Z.shiftr b 16 + wcut (Z.shiftr mx 16 * Z.shiftr my 16)) in
  (low16 (wcut (Z.shiftl (low16 a) n)),
   Z.lor (low16 (wcut (Z.shiftl (low16 b) n))) (Z.shiftr (low16 a) (16 - n)),
   Z.lor (low16 (wcut (Z.shiftl l2 n))) (Z.shiftr (low16 b) (16 - n)),
   Z.shiftr l2 (16 - n)).

Lemma pieces_are (mx my n : Z) : 0 <= mx < 16777216 -> 0 <= my < 16777216 -> 0 <= n <= 15 ->
  exists p0 p1 p2 p3 : Z, pieces mx my n = (p0, p1, p2, p3) /\ digit p0 /\ digit p1 /\ digit p2 /\ digit p3 /\
  p0 + p1 * 65536 + p2 * 4294967296 + p3 * 281474976710656 = mx * my * 2 ^ n.
Proof.
  intros X Y N. unfold pieces. rewrite !(shr_is _ 16) by lia. change (2 ^ 16) with 65536.
  rewrite (low16_is mx), (low16_is my).
  pose proof (Z.div_mod mx 65536 ltac:(lia)) as Dx. pose proof (Z.mod_pos_bound mx 65536 ltac:(lia)) as Rx.
  pose proof (Z.div_mod my 65536 ltac:(lia)) as Dy. pose proof (Z.mod_pos_bound my 65536 ltac:(lia)) as Ry.
  set (xl := mx mod 65536) in *. set (xh := mx / 65536) in *. set (yl := my mod 65536) in *.
    set (yh := my / 65536) in *.
  clearbody xl xh yl yh. assert (Hx : 0 <= xh <= 255) by lia. assert (Hy : 0 <= yh <= 255) by lia.
  assert (A0 : 0 <= xl * yl <= 65535 * 65535) by nia. assert (A1 : 0 <= xl * yh <= 65535 * 255) by nia.
  assert (A2 : 0 <= xh * yl <= 255 * 65535) by nia. assert (A3 : 0 <= xh * yh <= 255 * 255) by nia.
  assert (P : mx * my = xl * yl + (xl * yh + xh * yl) * 65536 + xh * yh * 4294967296) by (rewrite Dx, Dy; ring).
  assert (PB : mx * my < 281474976710656) by nia.
  rewrite (cut_small (xl * yl)), (cut_small (xl * yh)), (cut_small (xh * yl)), (cut_small (xh * yh)) by lia.
  rewrite (cut_small (xl * yh + xh * yl)) by lia.
  set (a := xl * yl) in *. set (c := xl * yh + xh * yl) in *. set (d := xh * yh) in *.
  assert (Cb : 0 <= c <= 2 * (65535 * 255)) by (unfold c; lia). clearbody a c d.
  pose proof (Z.div_mod a 65536 ltac:(lia)) as Da. pose proof (Z.mod_pos_bound a 65536 ltac:(lia)) as Ra.
  rewrite (low16_is a). set (l0 := a mod 65536) in *. set (a1 := a / 65536) in *. clearbody l0 a1.
  rewrite (cut_small (a1 + c)) by lia. set (b := a1 + c) in *.
  pose proof (Z.div_mod b 65536 ltac:(lia)) as Db. pose proof (Z.mod_pos_bound b 65536 ltac:(lia)) as Rb.
  rewrite (low16_is b). set (l1 := b mod 65536) in *. set (b1 := b / 65536) in *. unfold b in Db. clearbody l1 b1.
    clear b.
  rewrite (cut_small (b1 + d)) by lia. set (l2 := b1 + d) in *.
  assert (S : l0 + l1 * 65536 + l2 * 4294967296 = mx * my) by (unfold l2; lia).
  assert (L2 : 0 <= l2 < 65536) by lia. clearbody l2.
  destruct (moved l0 n Ra N) as (h0 & r0 & H0 & Q0 & B0 & C0 & E0). destruct (moved l1 n Rb N) as (h1 & r1 & H1 & Q1 &
    B1 & C1 & E1).
  destruct (moved l2 n L2 N) as (h2 & r2 & H2 & Q2 & B2 & C2 & E2). rewrite H0, H1, H2, Q0, Q1, Q2.
  rewrite (lor_disj r1 h0 n), (lor_disj r2 h1 n) by lia.
  assert (V : 1 <= 2 ^ n <= 32768).
  { split; [apply (Z.pow_le_mono_r 2 0 n); lia | apply (Z.pow_le_mono_r 2 n 15); lia]. }
  exists (r0 * 2 ^ n), (r1 * 2 ^ n + h0), (r2 * 2 ^ n + h1), h2. unfold digit.
  split; [reflexivity | repeat (split; [lia |])]. rewrite <- S. rewrite !Z.mul_add_distr_r.
  replace (l1 * 65536 * 2 ^ n) with (l1 * 2 ^ n * 65536) by ring.
  replace (l2 * 4294967296 * 2 ^ n) with (l2 * 2 ^ n * 4294967296) by ring. rewrite E0, E1, E2. ring.
Qed.

(* ---- the term ---- *)

Definition sg (x : Z) : Z := x / 2147483648.
Definition apart (x y : Z) : Z := if sg x =? sg y then 0 else 1.
Lemma sign_is (x y : Z) : 0 <= x < 4294967296 -> 0 <= y < 4294967296 -> Z.shiftr (Z.lxor x y) 31 = apart x y.
Proof.
  intros X Y. rewrite Z.shiftr_lxor, !shr_is by lia. change (2 ^ 31) with 2147483648. fold (sg x). fold (sg y).
    unfold apart.
  assert (Sx : sg x = 0 \/ sg x = 1) by (unfold sg; Z.to_euclidean_division_equations; lia).
  assert (Sy : sg y = 0 \/ sg y = 1) by (unfold sg; Z.to_euclidean_division_equations; lia).
  destruct Sx as [-> | ->]; destruct Sy as [-> | ->]; reflexivity.
Qed.
Lemma apart_01 (x y : Z) : apart x y = 0 \/ apart x y = 1.
Proof. unfold apart. destruct (sg x =? sg y); [left | right]; reflexivity. Qed.

Lemma term_form (x y : Z) : d32_term x y =
  if (field x =? 255) || (field y =? 255) then (1, wcut (Z.shiftr (Z.lxor x y) 31 * 37), (0, 0, 0, 0))
  else let s := wcut ((field x - lead x) + (field y - lead y)) in
       (0, wcut (Z.shiftr (Z.lxor x y) 31 * 37 + Z.shiftr s 4), pieces (mant x) (mant y) (Z.land s 15)).
Proof. reflexivity. Qed.

Lemma term_bad (x y : Z) : 0 <= x < 4294967296 -> 0 <= y < 4294967296 -> field x = 255 \/ field y = 255 ->
  d32_term x y = (1, apart x y * 37, (0, 0, 0, 0)).
Proof.
  intros X Y H. rewrite term_form, sign_is by assumption.
  assert (E : (field x =? 255) || (field y =? 255) = true) by (apply orb_true_iff; destruct H; [left | right];
    apply Z.eqb_eq; assumption).
  rewrite E. rewrite cut_small; [reflexivity |]. destruct (apart_01 x y) as [-> | ->]; lia.
Qed.
Lemma term_fin (x y : Z) : 0 <= x < 4294967296 -> 0 <= y < 4294967296 -> field x <> 255 -> field y <> 255 ->
  exists (j : nat) (p0 p1 p2 p3 : Z), (j + 3 < 37)%nat /\
  d32_term x y = (0, apart x y * 37 + Z.of_nat j, (p0, p1, p2, p3)) /\ digit p0 /\ digit p1 /\ digit p2 /\ digit p3 /\
  (p0 + p1 * 65536 + p2 * 4294967296 + p3 * 281474976710656) * U j =
    size (x mod 2147483648) * size (y mod 2147483648).
Proof.
  intros X Y Fx Fy. destruct (mant_is x X Fx) as (Mx & Ex & Sx). destruct (mant_is y Y Fy) as (My & Ey & Sy).
  rewrite term_form, sign_is by assumption.
  assert (E : (field x =? 255) || (field y =? 255) = false) by (apply orb_false_iff; split; apply Z.eqb_neq;
    assumption).
  rewrite E. cbv zeta. rewrite Sx, Sy. set (e := field x - lead x) in *. set (f := field y - lead y) in *.
    clearbody e f.
  rewrite (cut_small (e + f)) by lia. rewrite shr_is by lia. change (2 ^ 4) with 16.
  assert (N : Z.land (e + f) 15 = (e + f) mod 16) by (change 15 with (Z.ones 4); apply Z.land_ones; lia). rewrite N.
  pose proof (Z.div_mod (e + f) 16 ltac:(lia)) as D. pose proof (Z.mod_pos_bound (e + f) 16 ltac:(lia)) as R.
  destruct (pieces_are (mant x) (mant y) ((e + f) mod 16) Mx My ltac:(lia)) as (p0 & p1 & p2 & p3 & P & D0 & D1 & D2 &
    D3 & V).
  exists (Z.to_nat ((e + f) / 16)), p0, p1, p2, p3. split; [lia |]. split.
  { rewrite P, cut_small by (destruct (apart_01 x y) as [-> | ->]; lia). rewrite Z2Nat.id by lia. reflexivity. }
  repeat (split; [assumption |]). rewrite V. unfold U. rewrite Z2Nat.id by lia.
  rewrite <- Z.mul_assoc, <- Z.pow_add_r by lia. replace ((e + f) mod 16 + 16 * ((e + f) / 16)) with (e + f) by lia.
  rewrite Z.pow_add_r by lia. ring.
Qed.

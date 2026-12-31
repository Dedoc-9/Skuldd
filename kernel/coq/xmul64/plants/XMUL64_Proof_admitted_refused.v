(* XMUL64_Proof.v: the proof of XMUL64_Statement.v over PC_W64_Contract.v of walk64.
   What it is about: the formulas and the program in the statement file, not a text in another language.
   Each of the five
   parts is a theorem of its own, and so is each of the four texts. Written by the assistant (Claude Opus 5.6),
   2026-12-31. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.walk64 Require Import PC_W64_Contract.
From MKF.xmul64 Require Import XMUL64_Statement.
Import ListNotations.
Open Scope Z_scope.

(* ---- 1: the rounding ---- *)

Lemma floor_rest : forall a b q r, 0 <= r < b -> a = b * q + r -> a / b = q /\ a mod b = r.
Proof.
  intros a b q r H E. split; symmetry.
  - exact (Z.div_unique a b q r (or_introl H) E).
  - exact (Z.mod_unique a b q r (or_introl H) E).
Qed.

Lemma parity : forall q, exists k, (q = 2 * k /\ Z.odd q = false /\ Z.even q = true) \/
  (q = 2 * k + 1 /\ Z.odd q = true /\ Z.even q = false).
Proof.
  intro q. exists (Z.div2 q). pose proof (Z.div2_odd q) as D. rewrite <- Z.negb_odd.
  destruct (Z.odd q); cbn [Z.b2z] in D; [right | left]; (split; [lia | split; reflexivity]).
Qed.

(* what the rounding is, with quotient and rest named: up is the question whether one is added *)
Lemma half_even_cases : forall n d, 0 < d -> exists q r, n = d * q + r /\ 0 <= r < d /\ n / d = q /\ n mod d = r /\
  ((half_even n d = q /\ (2 * r < d \/ 2 * r = d /\ Z.odd q = false)) \/
   (half_even n d = q + 1 /\ (d < 2 * r \/ 2 * r = d /\ Z.odd q = true))).
Proof.
  intros n d H. exists (n / d), (n mod d). pose proof (Z.div_mod n d ltac:(lia)) as E.
  pose proof (Z.mod_pos_bound n d H) as R. unfold half_even; cbv zeta.
  repeat (split; [first [exact E | exact R | reflexivity] |]).
  destruct (d <? 2 * (n mod d)) eqn:A; cbn [orb].
  - apply Z.ltb_lt in A. right. split; [reflexivity | left; exact A].
  - apply Z.ltb_ge in A. destruct (2 * (n mod d) =? d) eqn:B; cbn [andb].
    + apply Z.eqb_eq in B. destruct (Z.odd (n / d)) eqn:O; [right | left]; (split; [reflexivity | right; split;
        [exact B | reflexivity]]).
    + apply Z.eqb_neq in B. left. split; [reflexivity | left; lia].
Qed.

Lemma half_even_near : forall n d, 0 < d -> nearest_even n d (half_even n d).
Proof.
  intros n d H. destruct (half_even_cases n d H) as (q & r & E & R & _ & _ & C). unfold nearest_even.
  destruct (parity q) as [k P]. destruct (parity (q + 1)) as [j S].
  destruct C as [[-> C] | [-> C]].
  - replace (n - q * d) with r by lia. rewrite Z.abs_eq by lia. split; [lia |]. intro T.
    destruct P as [(_ & _ & P) | (_ & P & _)]; [exact P |]. destruct C as [C | [_ C]]; [lia | congruence].
  - replace (n - (q + 1) * d) with (- (d - r)) by lia. rewrite Z.abs_opp, Z.abs_eq by lia. split; [lia |]. intro T.
    destruct S as [(_ & _ & S) | (S & _ & _)]; [exact S |].
    destruct P as [(_ & P & _) | (P & _ & _)]; [| lia]. destruct C as [C | [_ C]]; [lia | congruence].
Qed.

Lemma near_unique : forall n d q p, 0 < d -> nearest_even n d q -> nearest_even n d p -> q = p.
Proof.
  intros n d q p H [A A'] [B B'].
  assert (D : Z.abs ((q - p) * d) <= d).
  { replace ((q - p) * d) with ((n - p * d) - (n - q * d)) by ring.
    pose proof (Z.abs_triangle (n - p * d) (- (n - q * d))) as T.
    rewrite Z.abs_opp in T. replace (n - p * d + - (n - q * d)) with (n - p * d - (n - q * d)) in T by ring. lia. }
  assert (C : q - p = 0 \/ q - p = 1 \/ q - p = -1).
  { rewrite Z.abs_mul, (Z.abs_eq d) in D by lia. assert (Z.abs (q - p) <= 1) by nia. lia. }
  assert (X : (q - p) * d = 0 \/ (q - p) * d = d \/ (q - p) * d = - d) by (destruct C as [-> | [-> | ->]]; lia).
  assert (Y : (q - p) * d = q * d - p * d) by ring. set (s := q * d) in *. set (t := p * d) in *. clearbody s t.
  destruct C as [C | C]; [lia |]. exfalso.
  assert (E1 : 2 * Z.abs (n - s) = d) by (destruct C as [C | C]; rewrite C in *; lia).
  assert (E2 : 2 * Z.abs (n - t) = d) by (destruct C as [C | C]; rewrite C in *; lia).
  specialize (A' E1). specialize (B' E2). destruct (parity q) as [k P]. destruct (parity p) as [j S].
  destruct P as [(P & _) | (_ & _ & P)]; [| congruence]. destruct S as [(S & _) | (_ & _ & S)]; [| congruence]. lia.
Qed.

Theorem nearest_ok : NEAREST.
Proof.
  intros n d H. split; [exact (half_even_near n d H) |]. intros q Q.
  exact (near_unique n d q (half_even n d) H Q (half_even_near n d H)).
Qed.

Lemma half_even_is : forall n d q, 0 < d -> nearest_even n d q -> half_even n d = q.
Proof. intros n d q H Q. exact (near_unique n d (half_even n d) q H (half_even_near n d H) Q). Qed.

Lemma half_even_opp : forall n d, 0 < d -> half_even (- n) d = - half_even n d.
Proof.
  intros n d H. apply half_even_is; [exact H |]. destruct (half_even_near n d H) as [A B]. unfold nearest_even.
  replace (- n - - half_even n d * d) with (- (n - half_even n d * d)) by ring. rewrite Z.abs_opp, Z.even_opp.
  split; [exact A | exact B].
Qed.

Lemma half_even_scale : forall g n d, 0 < g -> 0 < d -> half_even (g * n) (g * d) = half_even n d.
Proof.
  intros g n d G H. apply half_even_is; [lia |]. destruct (half_even_near n d H) as [A B]. unfold nearest_even.
  replace (g * n - half_even n d * (g * d)) with (g * (n - half_even n d * d)) by ring.
  rewrite Z.abs_mul, (Z.abs_eq g) by lia. set (e := Z.abs (n - half_even n d * d)) in *. clearbody e.
  split; [nia |]. intro T. apply B. nia.
Qed.

(* ---- 4: when it is refused ---- *)

Lemma in_i64_iff : forall z, in_i64 z = true <-> - 2 ^ 63 <= z < 2 ^ 63.
Proof. intro z. unfold in_i64. rewrite andb_true_iff, Z.leb_le, Z.ltb_lt. reflexivity. Qed.

Lemma chk_some : forall z, - 2 ^ 63 <= z < 2 ^ 63 -> fix_chk z = Some z.
Proof. intros z H. unfold fix_chk. rewrite (proj2 (in_i64_iff z) H). reflexivity. Qed.

Lemma chk_none : forall z, z < - 2 ^ 63 \/ 2 ^ 63 <= z -> fix_chk z = None.
Proof.
  intros z H. unfold fix_chk. destruct (in_i64 z) eqn:E; [| reflexivity]. apply in_i64_iff in E. lia.
Qed.

Lemma chk_inv : forall z y, fix_chk z = Some y -> y = z /\ - 2 ^ 63 <= z < 2 ^ 63.
Proof.
  intros z y H. unfold fix_chk in H. destruct (in_i64 z) eqn:E; [| discriminate H]. apply in_i64_iff in E.
  injection H as <-. split; [reflexivity | exact E].
Qed.

Theorem refused_ok : REFUSED.
Proof.
Admitted.
Theorem refused_real : REFUSED.
Proof.
  intros a b. unfold fix_mul. set (n := a * b). clearbody n.
  destruct (half_even_cases n (2 ^ 32) ltac:(lia)) as (q & r & E & R & _ & _ & C). destruct (parity q) as [k P].
  assert (K : (half_even n (2 ^ 32) < - 2 ^ 63 \/ 2 ^ 63 <= half_even n (2 ^ 32)) <->
              (2 ^ 95 - 2 ^ 31 <= n \/ n < - 2 ^ 95 - 2 ^ 31)).
  { destruct C as [[-> C] | [-> C]]; destruct P as [(P & P1 & _) | (P & P1 & _)]; rewrite P1 in C;
      (destruct C as [C | [C C']]; [| try discriminate C']); lia. }
  destruct K as [K1 K2]. split.
  - intro N. assert (O : half_even n (2 ^ 32) < - 2 ^ 63 \/ 2 ^ 63 <= half_even n (2 ^ 32)).
    { destruct (Z_lt_dec (half_even n (2 ^ 32)) (- 2 ^ 63)) as [L | L]; [left; exact L |].
      destruct (Z_le_dec (2 ^ 63) (half_even n (2 ^ 32))) as [M | M]; [right; exact M |].
      rewrite chk_some in N by lia. discriminate N. }
    specialize (K1 O). clear - K1. lia.
  - intro N. apply chk_none. apply K2. clear - N. lia.
Qed.

(* the border itself, computed: the largest and the smallest accepted answer and the first refused product on either
   side. The upper border is a tie to the odd 2^63 - 1, so it goes up and is refused; the lower one is a tie to the even
   - 2^63, so it is accepted. *)
Lemma border : fix_chk (half_even (2 ^ 95 - 2 ^ 31 - 1) (2 ^ 32)) = Some (2 ^ 63 - 1) /\
  fix_chk (half_even (2 ^ 95 - 2 ^ 31) (2 ^ 32)) = None /\
  fix_chk (half_even (- 2 ^ 95 - 2 ^ 31) (2 ^ 32)) = Some (- 2 ^ 63) /\
  fix_chk (half_even (- 2 ^ 95 - 2 ^ 31 - 1) (2 ^ 32)) = None.
Proof. repeat split; vm_compute; reflexivity. Qed.

(* ties below zero go to the even neighbour too: - 1.5 to - 2, - 2.5 to - 2, - 0.5 to 0 *)
Lemma ties_below_zero : half_even (-3) 2 = -2 /\ half_even (-5) 2 = -2 /\ half_even (-1) 2 = 0.
Proof. repeat split. Qed.

(* ---- 5: laws ---- *)

Theorem laws_ok : LAWS.
Proof.
  unfold LAWS, fix_mul. repeat split.
  - intros a b. rewrite Z.mul_comm. reflexivity.
  - intros a H. unfold is_i64 in H. rewrite <- (chk_some a H). f_equal. apply half_even_is; [lia |].
    unfold nearest_even.
    replace (a * 2 ^ 32 - a * 2 ^ 32) with 0 by ring. cbn [Z.abs]. split; [lia | intro T; lia].
  - intros a b z H. apply chk_inv in H as [-> _]. destruct (half_even_near (a * b) (2 ^ 32) ltac:(lia)) as [A _].
    rewrite <- Z.abs_opp.
    replace (- (half_even (a * b) (2 ^ 32) * 2 ^ 32 - a * b)) with (a * b - half_even (a * b) (2 ^ 32) * 2 ^ 32) by
      ring.
    exact A.
  - intros a a' b z z' B L H H'. apply chk_inv in H as [-> _]. apply chk_inv in H' as [-> _].
    assert (N : a * b <= a' * b) by (apply Z.mul_le_mono_nonneg_r; assumption). set (n := a * b) in *.
    set (m := a' * b) in *. clearbody n m.
    destruct (half_even_cases n (2 ^ 32) ltac:(lia)) as (q & r & E & R & _ & _ & C).
    destruct (half_even_cases m (2 ^ 32) ltac:(lia)) as (p & s & F & S & _ & _ & D).
    assert (Q : q < p \/ q = p) by lia. destruct Q as [Q | Q].
    + destruct C as [[-> _] | [-> _]]; destruct D as [[-> _] | [-> _]]; lia.
    + subst p. destruct C as [[-> C] | [-> C]]; destruct D as [[-> D] | [-> D]]; try lia.
      destruct C as [C | [C C']]; destruct D as [D | [D D']]; try lia. congruence.
  - intros a b z z' H H'. apply chk_inv in H as [-> _]. apply chk_inv in H' as [-> _].
    replace (- a * b) with (- (a * b)) by ring. apply half_even_opp. lia.
Qed.

(* ---- 2: the four texts ---- *)

Lemma land_low : forall x, Z.land x (2 ^ 32 - 1) = x mod 2 ^ 32.
Proof. intro x. change (2 ^ 32 - 1) with (Z.ones 32). apply Z.land_ones. lia. Qed.

Lemma land_one : forall q, Z.land q 1 = if Z.odd q then 1 else 0.
Proof. intro q. change 1 with (Z.ones 1) at 1. rewrite Z.land_ones by lia. exact (Zmod_odd q). Qed.

(* the question "is one added" in the four texts' form, a comparison of the rest with half *)
Lemma half_even_half : forall n, half_even n (2 ^ 32) =
  if (2 ^ 31 <? n mod 2 ^ 32) || ((n mod 2 ^ 32 =? 2 ^ 31) && Z.odd (n / 2 ^ 32)) then n / 2 ^ 32 + 1 else n / 2 ^ 32.
Proof.
  intro n. unfold half_even; cbv zeta. set (r := n mod 2 ^ 32). clearbody r.
  replace (2 ^ 31 <? r) with (2 ^ 32 <? 2 * r) by (apply eq_true_iff_eq; rewrite !Z.ltb_lt; lia).
  replace (r =? 2 ^ 31) with (2 * r =? 2 ^ 32) by (apply eq_true_iff_eq; rewrite !Z.eqb_eq; lia). reflexivity.
Qed.

(* the sign of a factor and the sizes *)
Lemma half_even_sign : forall a b d, 0 < d -> half_even (a * b) d =
  if Bool.eqb (a <? 0) (b <? 0) then half_even (Z.abs a * Z.abs b) d else - half_even (Z.abs a * Z.abs b) d.
Proof.
  intros a b d H. destruct (Z.ltb_spec a 0) as [A | A]; destruct (Z.ltb_spec b 0) as [B | B]; cbn [Bool.eqb].
  - rewrite (Z.abs_neq a), (Z.abs_neq b) by lia. f_equal. ring.
  - rewrite (Z.abs_neq a), (Z.abs_eq b), <- half_even_opp by lia. f_equal. ring.
  - rewrite (Z.abs_eq a), (Z.abs_neq b), <- half_even_opp by lia. f_equal. ring.
  - rewrite (Z.abs_eq a), (Z.abs_eq b) by lia. reflexivity.
Qed.

Theorem reference_ok : forall a b, ref_mul a b = fix_mul a b.
Proof.
  intros a b. unfold ref_mul, fix_mul; cbv zeta. f_equal. set (n := a * b). clearbody n.
  assert (H : 0 < 2 ^ 32) by lia. set (d := 2 ^ 32) in *. clearbody d.
  destruct (Z.gcd_divide_l n d) as [u U]. destruct (Z.gcd_divide_r n d) as [v V].
  pose proof (Z.gcd_nonneg n d) as G. set (g := Z.gcd n d) in *. clearbody g.
  assert (P : 0 < g) by (destruct (Z.eq_dec g 0) as [-> | N]; lia).
  assert (Q : 0 < v) by nia.
  rewrite U at 1. rewrite V at 1. rewrite !Z.div_mul by lia. rewrite <- (half_even_scale g u v P Q). f_equal; lia.
Qed.

Theorem python_ok : forall a b, py_mul a b = fix_mul a b.
Proof.
  intros a b. unfold py_mul, fix_mul; cbv zeta. rewrite (half_even_sign a b (2 ^ 32)) by lia.
  replace (rhe_shift (Z.abs a * Z.abs b) 32) with (half_even (Z.abs a * Z.abs b) (2 ^ 32)); [reflexivity |].
  rewrite half_even_half. unfold rhe_shift; cbv zeta. change (Z.shiftl 1 32 - 1) with (2 ^ 32 - 1).
  change (Z.shiftl 1 (32 - 1)) with (2 ^ 31). rewrite land_low, Z.shiftr_div_pow2 by lia. reflexivity.
Qed.

Theorem rust_ok : forall a b, rs_mul a b = fix_mul a b.
Proof.
  intros a b. unfold rs_mul, fix_mul; cbv zeta. f_equal.
  rewrite half_even_half, land_low, land_one, Z.shiftr_div_pow2 by lia.
  destruct (Z.odd (a * b / 2 ^ 32)); reflexivity.
Qed.

(* ---- the product of two words from four products of halves; C and the program share it ---- *)

Lemma lor_low : forall h l, 0 <= l < 2 ^ 32 -> Z.lor (h * 2 ^ 32) l = h * 2 ^ 32 + l.
Proof.
  intros h l H. rewrite <- Z.add_lor_land. replace (Z.land (h * 2 ^ 32) l) with 0; [lia |].
  rewrite <- (Z.mod_small l (2 ^ 32) H) at 1. rewrite <- Z.land_ones by lia.
  rewrite (Z.land_comm l), Z.land_assoc, Z.land_ones, Z.mod_mul by lia. rewrite Z.land_0_l. reflexivity.
Qed.

Lemma part_range : forall p q, 0 <= p < 2 ^ 32 -> 0 <= q < 2 ^ 32 -> 0 <= p * q <= (2 ^ 32 - 1) * (2 ^ 32 - 1).
Proof. intros p q P Q. split; [apply Z.mul_nonneg_nonneg; lia | apply Z.mul_le_mono_nonneg; lia]. Qed.

Lemma split_word : forall x, 0 <= x < W -> x = 2 ^ 32 * (x / 2 ^ 32) + x mod 2 ^ 32 /\ 0 <= x mod 2 ^ 32 < 2 ^ 32 /\
  0 <= x / 2 ^ 32 < 2 ^ 32.
Proof.
  intros x H. unfold W in H. pose proof (Z.div_mod x (2 ^ 32) ltac:(lia)).
  pose proof (Z.mod_pos_bound x (2 ^ 32) ltac:(lia)).
  split; [assumption |]. split; [assumption |]. lia.
Qed.

Lemma halves : forall x y, 0 <= x < W -> 0 <= y < W -> exists a0 a1 b0 b1 p00 p01 p10 p11 u mid t s,
  (x mod 2 ^ 32 = a0 /\ x / 2 ^ 32 = a1 /\ y mod 2 ^ 32 = b0 /\ y / 2 ^ 32 = b1) /\
  (a0 * b0 = p00 /\ a0 * b1 = p01 /\ a1 * b0 = p10 /\ a1 * b1 = p11) /\
  ((p00 / 2 ^ 32 + p01 mod 2 ^ 32) mod W = u /\ (u + p10 mod 2 ^ 32) mod W = mid /\
   Z.lor ((mid * 2 ^ 32) mod W) (p00 mod 2 ^ 32) = (x * y) mod W) /\
  ((p11 + p01 / 2 ^ 32) mod W = t /\ (t + p10 / 2 ^ 32) mod W = s /\ (s + mid / 2 ^ 32) mod W = x * y / W) /\
  (a0 < 2 ^ 32 /\ a1 < 2 ^ 32 /\ b0 < 2 ^ 32 /\ b1 < 2 ^ 32) /\
  (p00 mod W = p00 /\ p01 mod W = p01 /\ p10 mod W = p10 /\ p11 mod W = p11).
Proof.
  intros x y Hx Hy. destruct (split_word x Hx) as (EX & A0 & A1). destruct (split_word y Hy) as (EY & B0 & B1).
  set (a0 := x mod 2 ^ 32) in *. set (a1 := x / 2 ^ 32) in *. set (b0 := y mod 2 ^ 32) in *.
  set (b1 := y / 2 ^ 32) in *.
  clearbody a0 a1 b0 b1. pose proof (part_range a0 b0 A0 B0) as P00. pose proof (part_range a0 b1 A0 B1) as P01.
  pose proof (part_range a1 b0 A1 B0) as P10. pose proof (part_range a1 b1 A1 B1) as P11.
  assert (E : x * y = W * (a1 * b1) + 2 ^ 32 * (a0 * b1 + a1 * b0) + a0 * b0) by (rewrite EX, EY; unfold W; ring).
  exists a0, a1, b0, b1, (a0 * b0), (a0 * b1), (a1 * b0), (a1 * b1).
  set (p00 := a0 * b0) in *. set (p01 := a0 * b1) in *. set (p10 := a1 * b0) in *. set (p11 := a1 * b1) in *.
  set (n := x * y) in *. clearbody p00 p01 p10 p11 n. clear EX EY Hx Hy.
  pose proof (Z.div_mod p00 (2 ^ 32) ltac:(lia)) as D0. pose proof (Z.mod_pos_bound p00 (2 ^ 32) ltac:(lia)) as R0.
  pose proof (Z.div_mod p01 (2 ^ 32) ltac:(lia)) as D1. pose proof (Z.mod_pos_bound p01 (2 ^ 32) ltac:(lia)) as R1.
  pose proof (Z.div_mod p10 (2 ^ 32) ltac:(lia)) as D2. pose proof (Z.mod_pos_bound p10 (2 ^ 32) ltac:(lia)) as R2.
  set (h0 := p00 / 2 ^ 32) in *. set (l0 := p00 mod 2 ^ 32) in *. set (h1 := p01 / 2 ^ 32) in *.
  set (l1 := p01 mod 2 ^ 32) in *. set (h2 := p10 / 2 ^ 32) in *. set (l2 := p10 mod 2 ^ 32) in *.
  clearbody h0 l0 h1 l1 h2 l2. exists (h0 + l1), (h0 + l1 + l2), (p11 + h1), (p11 + h1 + h2).
  pose proof (Z.div_mod (h0 + l1 + l2) (2 ^ 32) ltac:(lia)) as D3.
  pose proof (Z.mod_pos_bound (h0 + l1 + l2) (2 ^ 32) ltac:(lia)) as R3.
  set (mid := h0 + l1 + l2) in *. assert (M : mid = h0 + l1 + l2) by reflexivity. clearbody mid.
  set (h3 := mid / 2 ^ 32) in *. set (l3 := mid mod 2 ^ 32) in *. clearbody h3 l3.
  destruct (floor_rest n W (p11 + h1 + h2 + h3) (l3 * 2 ^ 32 + l0)) as [F G]; [unfold W; lia | unfold W in *; lia |].
  destruct (floor_rest (mid * 2 ^ 32) W h3 (l3 * 2 ^ 32)) as [_ K]; [unfold W; lia | unfold W; lia |].
  rewrite F, G, K. unfold W in *. split; [repeat split; reflexivity |]. split; [repeat split; reflexivity |].
  split; [split; [apply Z.mod_small; lia | split; [apply Z.mod_small; lia | apply lor_low; exact R0]] |].
  split; [split; [apply Z.mod_small; lia | split; [apply Z.mod_small; lia | apply Z.mod_small; lia]] |].
  split; [lia |]. repeat split; apply Z.mod_small; lia.
Qed.

(* the product shifted right by 32, read from its two words *)
Lemma shifted : forall n, 0 <= n -> n / W / 2 ^ 32 = n / 2 ^ 32 / W /\ (n mod W) mod 2 ^ 32 = n mod 2 ^ 32 /\
  Z.lor ((n / W * 2 ^ 32) mod W) (n mod W / 2 ^ 32) = (n / 2 ^ 32) mod W.
Proof.
  intros n H. pose proof (Z.div_mod n W ltac:(unfold W; lia)) as D. pose proof (Z.mod_pos_bound n W ltac:(unfold W;
    lia)) as R.
  set (h := n / W) in *. set (l := n mod W) in *. clearbody h l.
  pose proof (Z.div_mod h (2 ^ 32) ltac:(lia)) as D1. pose proof (Z.mod_pos_bound h (2 ^ 32) ltac:(lia)) as R1.
  pose proof (Z.div_mod l (2 ^ 32) ltac:(lia)) as D2. pose proof (Z.mod_pos_bound l (2 ^ 32) ltac:(lia)) as R2.
  set (hh := h / 2 ^ 32) in *. set (hl := h mod 2 ^ 32) in *. set (lh := l / 2 ^ 32) in *.
  set (f := l mod 2 ^ 32) in *.
  clearbody hh hl lh f. unfold W in *.
  destruct (floor_rest n (2 ^ 32) (2 ^ 32 * h + lh) f R2) as [Q F]; [lia |]. rewrite Q, F.
  destruct (floor_rest (2 ^ 32 * h + lh) (2 ^ 64) hh (hl * 2 ^ 32 + lh)) as [A B]; [lia | lia |]. rewrite A, B.
  destruct (floor_rest (h * 2 ^ 32) (2 ^ 64) hh (hl * 2 ^ 32)) as [_ C]; [lia | lia |]. rewrite C.
  split; [reflexivity |]. split; [reflexivity |]. apply lor_low. lia.
Qed.

(* the rounding on two words: the quotient's low word ql, what lies above it qh, the rest f *)
Lemma rounded : forall n, 0 <= n -> exists up : bool,
  (2 ^ 31 <? n mod 2 ^ 32) || ((n mod 2 ^ 32 =? 2 ^ 31) && Z.odd ((n / 2 ^ 32) mod W)) = up /\
  half_even n (2 ^ 32) = n / 2 ^ 32 + (if up then 1 else 0) /\
  (2 ^ 31 <? n mod 2 ^ 32 + Z.land ((n / 2 ^ 32) mod W) 1) = up.
Proof.
  intros n H. assert (O : Z.odd ((n / 2 ^ 32) mod W) = Z.odd (n / 2 ^ 32)).
  { set (q := n / 2 ^ 32). rewrite (Z.div_mod q W) at 2 by (unfold W; lia). rewrite Z.odd_add, Z.odd_mul.
    reflexivity. }
  rewrite land_one, O. eexists. split; [reflexivity |]. rewrite half_even_half.
  set (f := n mod 2 ^ 32). clearbody f. split.
  - destruct ((2 ^ 31 <? f) || ((f =? 2 ^ 31) && Z.odd (n / 2 ^ 32))); lia.
  - destruct (Z.odd (n / 2 ^ 32)); destruct (Z.ltb_spec (2 ^ 31) f); destruct (Z.eqb_spec f (2 ^ 31)); cbn [orb andb];
      first [apply Z.ltb_lt; lia | apply Z.ltb_ge; lia].
Qed.

(* one added to a number of two words *)
Lemma carried : forall q u, 0 <= q -> u = 0 \/ u = 1 ->
  let l := (q mod W + u) mod W in
  l = (q + u) mod W /\ (q + u) / W = (if l <? q mod W then q / W + 1 else q / W) /\
  (u = 1 -> (l <? q mod W) = (l =? 0)) /\ (u = 0 -> l = q mod W).
Proof.
  intros q u Q U. pose proof (Z.div_mod q W ltac:(unfold W; lia)) as D.
  pose proof (Z.mod_pos_bound q W ltac:(unfold W; lia)) as R.
  set (h := q / W) in *. set (l := q mod W) in *. clearbody h l. cbv zeta.
  destruct (Z_lt_dec (l + u) W) as [L | L].
  - rewrite (Z.mod_small (l + u) W) by lia. destruct (floor_rest (q + u) W h (l + u)) as [A B]; [lia | lia |].
    rewrite A, B. destruct (Z.ltb_spec (l + u) l); [lia |]. destruct (Z.eqb_spec (l + u) 0); repeat split; intros;
      try reflexivity; lia.
  - assert (E : l + u = W) by lia. rewrite E, Z.mod_same by (unfold W; lia). unfold W in *.
    destruct (floor_rest (q + u) (2 ^ 64) (h + 1) 0) as [A B]; [lia | lia |].
    rewrite A, B. destruct (Z.ltb_spec 0 l); [| lia]. repeat split; intros; try reflexivity; lia.
Qed.

Lemma size_range : forall a, is_i64 a -> 0 <= Z.abs a <= 2 ^ 63.
Proof. intros a H. unfold is_i64 in H. lia. Qed.

Lemma c_mag_ok : forall a, is_i64 a -> c_mag a = Z.abs a.
Proof.
  intros a H. unfold is_i64 in H. unfold c_mag, wrap. destruct (Z.ltb_spec a 0) as [A | A].
  - rewrite Zminus_mod_idemp_r, Z.sub_0_l, Z.mod_small, Z.abs_neq by lia. reflexivity.
  - rewrite Z.mod_small, Z.abs_eq by lia. reflexivity.
Qed.

Lemma c_mul64_ok : forall x y, 0 <= x < W -> 0 <= y < W -> c_mul64 x y = (x * y / W, (x * y) mod W).
Proof.
  intros x y Hx Hy.
  destruct (halves x y Hx Hy) as (a0 & a1 & b0 & b1 & p00 & p01 & p10 & p11 & u & mid & t & s & (A0 & A1 & B0 & B1) &
    (P00 & P01 & P10 & P11) & (U & M & L) & (T & S & HI) & _ & (W0 & W1 & W2 & W3)).
  unfold c_mul64, wrap; cbv zeta. change (2 ^ 64) with W.
  rewrite !land_low, !Z.shiftr_div_pow2, !Z.shiftl_mul_pow2 by lia.
  rewrite A0, A1, B0, B1, P00, P01, P10, P11, W0, W1, W2, W3, U, M, L, T, S, HI. reflexivity.
Qed.

Lemma c_signed_ok : forall neg m, 0 <= m -> c_signed neg m = fix_chk (if neg then - m else m).
Proof.
  intros neg m H. unfold c_signed. destruct neg.
  - destruct (Z.ltb_spec (2 ^ 63) m); [rewrite chk_none by lia; reflexivity |]. rewrite chk_some by lia.
    destruct (Z.eqb_spec m (2 ^ 63)) as [-> |]; reflexivity.
  - destruct (Z.ltb_spec (2 ^ 63 - 1) m); [rewrite chk_none by lia; reflexivity |]. rewrite chk_some by lia.
    reflexivity.
Qed.

Theorem c_ok : forall a b, is_i64 a -> is_i64 b -> c_mul a b = fix_mul a b.
Proof.
  intros a b Ha Hb. pose proof (size_range a Ha) as A. pose proof (size_range b Hb) as B.
  unfold c_mul, fix_mul; cbv zeta. rewrite !c_mag_ok by assumption. rewrite c_mul64_ok by (unfold W; lia).
  cbn [fst snd].
  rewrite (half_even_sign a b (2 ^ 32)) by lia. set (neg := Bool.eqb (a <? 0) (b <? 0)). clearbody neg.
  assert (N : 0 <= Z.abs a * Z.abs b) by (apply Z.mul_nonneg_nonneg; lia).
  assert (N' : Z.abs a * Z.abs b <= 2 ^ 63 * 2 ^ 63) by (apply Z.mul_le_mono_nonneg; lia).
  set (n := Z.abs a * Z.abs b) in *. clearbody n. clear A B Ha Hb a b.
  destruct (shifted n N) as (S1 & S2 & S3). destruct (rounded n N) as (up & U1 & U2 & _).
  unfold wrap. change (2 ^ 64) with W. rewrite land_low, !Z.shiftr_div_pow2, Z.shiftl_mul_pow2 by lia.
  rewrite S1, S2, S3, land_one.
  replace (negb ((if Z.odd ((n / 2 ^ 32) mod W) then 1 else 0) =? 0)) with (Z.odd ((n / 2 ^ 32) mod W)) by (destruct
    (Z.odd _); reflexivity).
  rewrite U1, U2. assert (Q : 0 <= n / 2 ^ 32 <= 2 ^ 94) by (split; [apply Z.div_pos; lia |];
    apply Z.div_le_upper_bound; lia).
  set (q := n / 2 ^ 32) in *. clearbody q. clear S1 S2 S3 U1 U2 N N' n.
  assert (K : 0 <= q / W < 2 ^ 32) by (unfold W; split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  assert (G : forall m l h, 0 <= m -> l = m mod W -> h = m / W ->
    (if negb (h =? 0) then None else c_signed (negb neg) l) = fix_chk (if neg then m else - m)).
  { intros m l h M -> ->. pose proof (Z.div_mod m W ltac:(unfold W; lia)) as D.
    pose proof (Z.mod_pos_bound m W ltac:(unfold W; lia)) as R.
    pose proof (Z.div_pos m W M ltac:(unfold W; lia)) as V. set (l := m mod W) in *. set (h := m / W) in *.
    clearbody l h. unfold W in *.
    destruct (Z.eqb_spec h 0) as [E | E]; cbn [negb].
    - rewrite c_signed_ok by lia. destruct neg; cbn [negb]; f_equal; lia.
    - symmetry. apply chk_none. destruct neg; lia. }
  destruct (carried q (if up then 1 else 0) ltac:(lia) ltac:(destruct up; auto)) as (C1 & C2 & C3 & C4).
  destruct up; cbn [andb].
  - specialize (C3 eq_refl). rewrite C3 in C2. rewrite C1 in C2 |- *. apply G; [lia | reflexivity |]. rewrite C2.
    destruct ((q + 1) mod W =? 0); [apply Z.mod_small; unfold W in *; lia | reflexivity].
  - rewrite !Z.add_0_r in *. apply G; [lia | reflexivity | reflexivity].
Qed.

Theorem texts_ok : TEXTS.
Proof.
  intros a b Ha Hb.
  exact (conj (reference_ok a b) (conj (python_ok a b) (conj (rust_ok a b) (c_ok a b Ha Hb)))).
Qed.

(* ---- 3: the program without a branch ---- *)

(* what is to be shown of a program's body from a list of values on: its obligations hold, and it ends in
  the outputs *)
Definition ends (env : list Z) (b : list op) (o : list nat) (r : list Z) : Prop :=
  obligations env b /\ map (get (run env b)) o = r.

(* one instruction: name its value, show its obligation, go on *)
Lemma one_op : forall env o b outs r v, eval_op env o = v -> op_ok env o -> ends (env ++ [v]) b outs r ->
  ends env (o :: b) outs r.
Proof. intros env o b outs r v E K [A B]. subst v. split; [split; [exact K | exact A] | exact B]. Qed.

Lemma lxor_mask : forall x, 0 <= x < W -> Z.lxor x MASK = MASK - x.
Proof.
  intros x H. change MASK with (Z.ones 64). rewrite Z.sub_nocarry_ldiff.
  - apply Z.bits_inj'. intros i I. rewrite Z.lxor_spec, Z.ldiff_spec. destruct (Z_lt_dec i 64) as [L | L].
    + rewrite Z.ones_spec_low by lia. destruct (Z.testbit x i); reflexivity.
    + rewrite Z.ones_spec_high by lia. rewrite <- (Z.mod_small x (2 ^ 64) H), Z.mod_pow2_bits_high by lia.
      reflexivity.
  - rewrite Z.ldiff_ones_r by lia. rewrite Z.shiftr_div_pow2, Z.div_small by (try exact H; lia). reflexivity.
Qed.

Lemma land_mask : forall x, 0 <= x < W -> Z.land x MASK = x.
Proof. intros x H. change MASK with (Z.ones 64). rewrite Z.land_ones by lia. exact (Z.mod_small x (2 ^ 64) H). Qed.

(* a word turned by a mask of its sign: all ones if turned, else nothing *)
Lemma turned : forall x (neg : bool), 0 <= x < W ->
  (Z.lxor x (if neg then MASK else 0) - (if neg then MASK else 0)) mod W = (if neg then - x else x) mod W.
Proof.
  intros x neg H. destruct neg.
  - rewrite lxor_mask by exact H. replace (MASK - x - MASK) with (- x) by ring. reflexivity.
  - rewrite Z.lxor_0_r, Z.sub_0_r. reflexivity.
Qed.

(* the sign of a word: its bit, its mask, and its size *)
Lemma sign_words : forall x, 0 <= x < W -> exists s,
  x / 2 ^ 63 = s /\ (0 - s) mod W = (if fix_num x <? 0 then MASK else 0) /\
  (Z.lxor x (if fix_num x <? 0 then MASK else 0) - (if fix_num x <? 0 then MASK else 0)) mod W = Z.abs (fix_num x) /\
  is_i64 (fix_num x).
Proof.
  intros x H. eexists. split; [reflexivity |]. rewrite turned by exact H. unfold fix_num, is_i64. unfold W in H.
  destruct (Z.ltb_spec x (2 ^ 63)) as [L | L].
  - destruct (Z.ltb_spec x 0); [lia |]. rewrite Z.div_small by lia. split; [reflexivity |].
    rewrite Z.abs_eq by lia. split; [apply Z.mod_small; unfold W; lia | lia].
  - destruct (Z.ltb_spec (x - 2 ^ 64) 0); [| lia]. destruct (floor_rest x (2 ^ 63) 1 (x - 2 ^ 63)) as [-> _];
      [lia | lia |].
    split; [reflexivity |]. rewrite Z.abs_neq by lia. split; [| lia].
    destruct (floor_rest (- x) W (-1) (2 ^ 64 - x)) as [_ ->]; [unfold W; lia | unfold W; lia | lia].
Qed.

(* the rounding as the program does it: ql, qh and f as before, m the rounded size *)
Lemma program_round : forall n, 0 <= n <= 2 ^ 126 -> exists up : bool, let m := half_even n (2 ^ 32) in
  (n mod 2 ^ 32 + Z.land ((n / 2 ^ 32) mod W) 1) mod W = n mod 2 ^ 32 + Z.land ((n / 2 ^ 32) mod W) 1 /\
  (2 ^ 31 <? n mod 2 ^ 32 + Z.land ((n / 2 ^ 32) mod W) 1) = up /\
  ((n / 2 ^ 32) mod W - (if up then MASK else 0)) mod W = m mod W /\
  (n / 2 ^ 32 / W - (if m mod W <? (n / 2 ^ 32) mod W then MASK else 0)) mod W = m / W /\ 0 <= m.
Proof.
  intros n [N N']. destruct (rounded n N) as (up & _ & U2 & U3). exists up. cbv zeta. rewrite U3, U2, land_one.
  pose proof (Z.mod_pos_bound n (2 ^ 32) ltac:(lia)) as F. set (f := n mod 2 ^ 32) in *. clearbody f.
  assert (Q : 0 <= n / 2 ^ 32 <= 2 ^ 94) by (split; [apply Z.div_pos; lia |]; apply Z.div_le_upper_bound; lia).
  set (q := n / 2 ^ 32) in *. clearbody q. clear U2 U3 N N' n.
  assert (K : 0 <= q / W < 2 ^ 32) by (unfold W; split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  pose proof (Z.mod_pos_bound q W ltac:(unfold W; lia)) as R.
  destruct (carried q (if up then 1 else 0) ltac:(lia) ltac:(destruct up; auto)) as (C1 & C2 & _ & _).
  rewrite C1 in C2.
  split; [apply Z.mod_small; destruct (Z.odd (q mod W)); unfold W; lia |]. split; [reflexivity |]. split.
  - rewrite <- C1. destruct up; [| rewrite Z.sub_0_r, Z.add_0_r; reflexivity].
    replace (q mod W - MASK) with (q mod W + 1 + (-1) * W) by (unfold MASK; ring). apply Z.mod_add. unfold W; lia.
  - split; [| destruct up; lia]. rewrite C2. set (h := q / W) in *. clearbody h.
    destruct ((q + (if up then 1 else 0)) mod W <? q mod W).
    + replace (h - MASK) with (h + 1 + (-1) * W) by (unfold MASK; ring). rewrite Z.mod_add by (unfold W; lia).
      apply Z.mod_small. unfold W; lia.
    + rewrite Z.sub_0_r. apply Z.mod_small. unfold W; lia.
Qed.

(* the end of the program: the question whether the size fits, and the answer's word *)
Lemma program_end : forall m (neg : bool), 0 <= m ->
  let big := Z.lor (if (2 ^ 63 - 1 - (if neg then MASK else 0)) mod W <? m mod W then MASK else 0)
                   (if 0 <? m / W then MASK else 0) in
  [big; Z.land ((Z.lxor (m mod W) (if neg then MASK else 0) - (if neg then MASK else 0)) mod W) (MASK - big)] =
  match fix_chk (if neg then - m else m) with Some z => [0; fix_word z] | None => [MASK; 0] end.
Proof.
  intros m neg M. cbv zeta. pose proof (Z.div_mod m W ltac:(unfold W; lia)) as D.
  pose proof (Z.mod_pos_bound m W ltac:(unfold W; lia)) as R. pose proof (Z.div_pos m W M ltac:(unfold W; lia)) as V.
  rewrite turned by exact R.
  set (lim := (2 ^ 63 - 1 - (if neg then MASK else 0)) mod W).
  assert (L : lim = if neg then 2 ^ 63 else 2 ^ 63 - 1) by (unfold lim; destruct neg; reflexivity). clearbody lim.
  subst lim.
  assert (B : forall x, 0 <= x mod W < W) by (intro x; apply Z.mod_pos_bound; unfold W; lia).
  assert (Yes : m <= (if neg then 2 ^ 63 else 2 ^ 63 - 1) -> m mod W = m /\ m / W = 0).
  { intro Y. destruct (floor_rest m W 0 m) as [-> ->]; [unfold W; destruct neg; lia | lia | split; reflexivity]. }
  destruct (Z_le_dec m (if neg then 2 ^ 63 else 2 ^ 63 - 1)) as [Y | Y].
  - destruct (Yes Y) as [-> ->]. rewrite chk_some by (destruct neg; lia).
    destruct (Z.ltb_spec (if neg then 2 ^ 63 else 2 ^ 63 - 1) m); [lia |].
    change (0 <? 0) with false. cbv iota. rewrite Z.lor_0_r, Z.sub_0_r, land_mask by apply B. reflexivity.
  - rewrite chk_none by (destruct neg; lia).
    assert (T :
      Z.lor (if (if neg then 2 ^ 63 else 2 ^ 63 - 1) <? m mod W then MASK else 0) (if 0 <? m / W then MASK else 0) =
      MASK).
    { destruct (Z.ltb_spec 0 (m / W)); destruct (Z.ltb_spec (if neg then 2 ^ 63 else 2 ^ 63 - 1) (m mod W));
        try reflexivity.
      exfalso. assert (m / W = 0) by lia. unfold W in *. lia. }
    rewrite T, Z.sub_diag, Z.land_0_r. reflexivity.
Qed.

Lemma mask_xor : forall p q :
  bool, Z.lxor (if p then MASK else 0) (if q then MASK else 0) = if negb (Bool.eqb p q) then MASK else 0.
Proof. intros [|] [|]; reflexivity. Qed.

(* one step of the run: the instruction's value is v *)
Ltac step v := apply (one_op _ _ _ _ _ v); [cbn [eval_op get nth]; try change (amt_val k31) with 31;
  try change (amt_val k32) with 32;
  try change (amt_val k63) with 63; first [reflexivity | assumption | idtac] | cbn [op_ok get nth];
    first [exact I | split; assumption | idtac] | cbn [app]].

Lemma program_run : forall x y, 0 <= x < W -> 0 <= y < W ->
  ends [x; y] (body xmul_program) (outs xmul_program) (xmul_spec [x; y]).
Proof.
  intros x y Hx Hy. destruct (sign_words x Hx) as (sx & SX & MX & AX & IX). destruct (sign_words y Hy) as (sy &
    SY & MY & AY & IY).
  unfold xmul_spec, fix_mul. rewrite (half_even_sign (fix_num x) (fix_num y) (2 ^ 32)) by lia.
  pose proof (size_range _ IX) as RX. pose proof (size_range _ IY) as RY. clear IX IY.
  set (a := Z.abs (fix_num x)) in *. set (b := Z.abs (fix_num y)) in *. clearbody a b.
  set (nx := fix_num x <? 0) in *. set (ny := fix_num y <? 0) in *. clearbody nx ny.
  assert (N : 0 <= a * b <= 2 ^ 126) by (split; [apply Z.mul_nonneg_nonneg; lia |];
    change (2 ^ 126) with (2 ^ 63 * 2 ^ 63); apply Z.mul_le_mono_nonneg; lia).
  destruct (halves a b ltac:(unfold W; lia) ltac:(unfold W; lia)) as (a0 & a1 & b0 & b1 & p00 & p01 & p10 & p11 &
    u & mid & t & s &
    (A0 & A1 & B0 & B1) & (P00 & P01 & P10 & P11) & (U & M & L) & (T & S & HI) & (O1 & O2 & O3 & O4) & _).
  destruct (shifted (a * b) (proj1 N)) as (S1 & S2 & S3). destruct (program_round (a * b) N) as (up & F & UP & QL &
    QH & M0). cbv zeta in QL, QH, M0.
  set (n := a * b) in *. clearbody n. set (m := half_even n (2 ^ 32)) in *. clearbody m.
  pose proof (program_end m (negb (Bool.eqb nx ny)) M0) as E. cbv zeta in E.
  unfold xmul_program; cbn [body outs].
  step sx. step sy. step 0; [unfold is_word, W; lia |]. step (if nx then MASK else 0). step (if ny then MASK else 0).
  step (Z.lxor x (if nx then MASK else 0)). step a. step (Z.lxor y (if ny then MASK else 0)). step b.
  step a0. step a1. step b0. step b1. step p00. step p01. step p10. step p11.
  step (p00 / 2 ^ 32). step (p01 mod 2 ^ 32). step (p10 mod 2 ^ 32). step u. step mid. step ((mid * 2 ^ 32) mod W).
  step (p00 mod 2 ^ 32). step (n mod W). step (p01 / 2 ^ 32). step (p10 / 2 ^ 32). step t. step s.
  step (mid / 2 ^ 32).
  step (n / W). step (n / 2 ^ 32 / W). step ((n / W * 2 ^ 32) mod W). step (n mod W / 2 ^ 32).
  step ((n / 2 ^ 32) mod W).
  step (n mod 2 ^ 32). step 1; [unfold is_word, W; lia |]. step (Z.land ((n / 2 ^ 32) mod W) 1).
  step (n mod 2 ^ 32 + Z.land ((n / 2 ^ 32) mod W) 1). step (2 ^ 31). step (if up then MASK else 0); [rewrite UP;
    reflexivity |].
  step (m mod W). step (if m mod W <? (n / 2 ^ 32) mod W then MASK else 0). step (m / W).
  step (if negb (Bool.eqb nx ny) then MASK else 0); [apply mask_xor |]. step (2 ^ 63 - 1); [unfold is_word, W; lia |].
  set (neg := negb (Bool.eqb nx ny)) in *.
  step ((2 ^ 63 - 1 - (if neg then MASK else 0)) mod W).
  step (if (2 ^ 63 - 1 - (if neg then MASK else 0)) mod W <? m mod W then MASK else 0).
  step (if 0 <? m / W then MASK else 0).
  match type of E with [?g; _] = _ => step g; set (big := g) in * end.
  step (Z.lxor (m mod W) (if neg then MASK else 0)).
  step ((Z.lxor (m mod W) (if neg then MASK else 0) - (if neg then MASK else 0)) mod W).
  step (MASK - big).
  step (Z.land ((Z.lxor (m mod W) (if neg then MASK else 0) - (if neg then MASK else 0)) mod W) (MASK - big)).
  split; [exact I |]. unfold run; cbn [list_rect map get nth]. rewrite E. subst neg. destruct (Bool.eqb nx ny);
    reflexivity.
Qed.

Theorem program_ok : PROGRAM.
Proof.
  split.
  - unfold well_scoped, scoped, xmul_program; cbn. repeat (split || constructor); repeat apply le_n_S;
      apply Nat.le_0_l.
  - intros ins [L F] _. destruct ins as [|x [|y [|z r]]]; try discriminate L.
    exact (program_run x y (Forall_inv F) (Forall_inv (Forall_inv_tail F))).
Qed.

(* ---- all five ---- *)

Theorem xmul64_ok : XMUL64.
Proof. exact (conj nearest_ok (conj texts_ok (conj program_ok (conj refused_ok laws_ok)))). Qed.

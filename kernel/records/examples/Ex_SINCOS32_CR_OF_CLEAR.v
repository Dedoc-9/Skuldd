(* Ex_SINCOS32_CR_OF_CLEAR.v: plain examples of what the statement SINCOS32_CR_OF_CLEAR says
   (kernel/coq/sincos32c/SINCOS32_CR_Statement.v).

   Each fact of EX_SINCOS32_CR_OF_CLEAR is about numbers that are written out, and one condition is left: CRQ_CLEAR,
   the condition of the statement itself. Coq derives each fact from the statement and CRQ_CLEAR alone: not from the
   proof of the statement, and not by running the kernel. If no input met another condition of the statement, or if a
   part of it said nothing, this file would not compile.

   What it is about. crq_sin and crq_cos are the sincos32c kernel: from the 32 bits of a number x they compute the 32
   bits of an answer, the computed sine and cosine of x turns (1 is a full turn). The statement says: if the condition
   CRQ_CLEAR holds, the answer is the binary32 number nearest to the exact sine or cosine.

   The condition. CRQ_CLEAR is not about the input. It is one fixed claim about a finite list of angles: that their
   exact sines and cosines are not too close to the middle of two neighbouring binary32 numbers. It is not proved here.

   How to read the facts. value32 p is the number that the 32 bits p stand for. *)
From Coq Require Import Reals ZArith Lia Lra Bool Machin.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Clear SINCOS32_CR_Statement.
Local Open Scope Z_scope.

(* 1. The numbers. Each is given by its 32 bits, in base 16; its value stands beside it. *)
(* The inputs, in turns: 0.25 is a quarter of a turn, 90 degrees. *)
Definition quarter_turn : Z := 0x3E800000.       (* 0.25 *)
Definition eighth_turn : Z := 0x3E000000.        (* 0.125 *)
Definition half_turn : Z := 0x3F000000.          (* 0.5 *)
Definition minus_half_turn : Z := 0xBF000000.    (* -0.5 *)
Definition minus_quarter_turn : Z := 0xBE800000.  (* -0.25 *)
Definition minus_zero : Z := 0x80000000.         (* -0 *)
Definition smallest : Z := 0x00000001.           (* about 1.4E-45: 2^-149, the smallest above 0 *)
Definition two_smallest : Z := 0x00000002.       (* about 2.8E-45: 2 * 2^-149, the next one *)
Definition largest : Z := 0x7F7FFFFF.            (* about 3.4028235E+38: (2^24 - 1) * 2^104, the largest one *)
Definition plus_infinity : Z := 0x7F800000.      (* +infinity *)
Definition minus_infinity : Z := 0xFF800000.     (* -infinity *)
Definition a_nan : Z := 0x7F800001.              (* a NaN (not a number) *)
Definition last_pattern : Z := 0xFFFFFFFF.       (* a NaN too: all bits are 1 *)
(* The answers. *)
Definition plus_zero : Z := 0x00000000.          (* +0 *)
Definition one : Z := 0x3F800000.                (* 1 *)
Definition minus_one : Z := 0xBF800000.          (* -1 *)
Definition root_half : Z := 0x3F3504F3.          (* 0.707106769084930419921875; half of sqrt 2 is 0.70710678... *)
Definition root_half_next : Z := 0x3F3504F4.     (* 0.7071068286895751953125, the next number above it *)
Definition six_smallest : Z := 0x00000006.       (* about 8.4E-45: 6 * 2^-149; 2 pi is 6.28... *)
Definition thirteen_smallest : Z := 0x0000000D.  (* about 1.8E-44: 13 * 2^-149; 4 pi is 12.566... *)
Definition the_nan : Z := 0x7FC00000.            (* the NaN that the kernel returns *)

(* 2. The facts, part by part of the statement. *)
Definition EX_SINCOS32_CR_OF_CLEAR : Prop := SINCOS32_CR_OF_CLEAR -> CRQ_CLEAR ->
  (* CRQ_RANGE: at the last of the 2^32 patterns, both answers are patterns of 32 bits. *)
  (0 <= crq_sin last_pattern < 4294967296 /\ 0 <= crq_cos last_pattern < 4294967296) /\
  (* CRQ_NEAREST, exact answers: the computed sine of 90 degrees is 1, the computed cosine of 180 degrees is -1. *)
  (crq_sin quarter_turn = one /\ crq_cos half_turn = minus_one) /\
  (* CRQ_NEAREST, a negative input: the computed sine of -90 degrees is -1. *)
  crq_sin minus_quarter_turn = minus_one /\
  (* CRQ_NEAREST, a rounded answer: the exact sine and cosine of 45 degrees are half the square root of 2. Both
     answers are the binary32 number just below it; the next number, just above it, is farther away. *)
  (crq_sin eighth_turn = root_half /\ crq_cos eighth_turn = root_half /\
   (Rabs (value32 (crq_sin eighth_turn) - sqrt 2 / 2) < Rabs (value32 root_half_next - sqrt 2 / 2))%R) /\
  (* CRQ_NEAREST, the smallest number above 0: the exact sine is 6.28... * 2^-149, a little above the answer; the
     computed cosine is 1. *)
  (crq_sin smallest = six_smallest /\ crq_cos smallest = one) /\
  (* CRQ_NEAREST, twice the smallest number: the exact sine is 12.566... * 2^-149, a little below the answer. *)
  crq_sin two_smallest = thirteen_smallest /\
  (* CRQ_ZERO with CRQ_NEAREST: a computed sine that is 0 has the input's sign, a computed cosine that is 0 is +0. *)
  (crq_sin half_turn = plus_zero /\ crq_sin minus_half_turn = minus_zero /\ crq_cos quarter_turn = plus_zero) /\
  (crq_sin plus_zero = plus_zero /\ crq_cos plus_zero = one /\
   crq_sin minus_zero = minus_zero /\ crq_cos minus_zero = one) /\
  (* The largest number is a whole number of turns: the computed sine is +0 and the computed cosine is 1. *)
  (crq_sin largest = plus_zero /\ crq_cos largest = one) /\
  (* CRQ_NONFINITE: both infinities and a NaN give the same NaN twice. *)
  (crq_sin plus_infinity = the_nan /\ crq_cos plus_infinity = the_nan /\
   crq_sin minus_infinity = the_nan /\ crq_cos minus_infinity = the_nan /\
   crq_sin a_nan = the_nan /\ crq_cos a_nan = the_nan).

(* 3. What the derivation needs. First: how a pattern is read (sign, whole number, exponent) and written again. *)
Lemma fields (p : Z) : pattern32 p ->
  p = (if negative32 p then 2147483648 else 0) + (biased32 p * 8388608 + trailing32 p) /\
  0 <= biased32 p < 256 /\ 0 <= trailing32 p < 8388608.
Proof.
  intros [P0 P1]. unfold negative32, biased32, trailing32.
  pose proof (Z.testbit_spec' p 31 ltac:(lia)) as T. change (2 ^ 31) with 2147483648 in T.
  pose proof (Z.div_mod p 8388608 ltac:(lia)) as A. pose proof (Z.mod_pos_bound p 8388608 ltac:(lia)) as A1.
  pose proof (Z.div_mod (p / 8388608) 256 ltac:(lia)) as B.
  pose proof (Z.mod_pos_bound (p / 8388608) 256 ltac:(lia)) as B1.
  rewrite Z.div_div in B by lia. change (8388608 * 256) with 2147483648 in B.
  assert (C : 0 <= p / 2147483648 < 2) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  rewrite Z.mod_small in T by exact C. destruct (Z.testbit p 31); simpl Z.b2z in T; lia.
Qed.

Definition num (p : Z) : Z := (if negative32 p then -1 else 1) * mant32 p.
Lemma value_is (p : Z) : value32 p = (IZR (num p) * bpow radix2 (expo32 p))%R.
Proof. unfold value32, num. rewrite mult_IZR. destruct (negative32 p); ring. Qed.
Lemma value_at (p n e : Z) : num p = n -> expo32 p = e -> value32 p = (IZR n * bpow radix2 e)%R.
Proof. intros <- <-. apply value_is. Qed.
Lemma pattern_at (p : Z) : (0 <=? p) && (p <? 4294967296) = true -> pattern32 p.
Proof.
  intro H. apply andb_true_iff in H. destruct H as [H1 H2].
  split; [apply Z.leb_le; exact H1 | apply Z.ltb_lt; exact H2].
Qed.
Lemma finite_at (p : Z) :
  (0 <=? p) && (p <? 4294967296) && negb (biased32 p =? 255) = true -> finite_pattern32 p.
Proof.
  intro H. apply andb_true_iff in H. destruct H as [H1 H2].
  split; [exact (pattern_at p H1) |]. apply negb_true_iff in H2. apply Z.eqb_neq. exact H2.
Qed.

Lemma size (p : Z) : finite_pattern32 p ->
  0 <= mant32 p < 16777216 /\ -149 <= expo32 p /\ (8388608 <= mant32 p \/ expo32 p = -149) /\
  p = (if negative32 p then 2147483648 else 0) +
      (if mant32 p <? 8388608 then mant32 p else (expo32 p + 150) * 8388608 + (mant32 p - 8388608)).
Proof.
  intros [P _]. destruct (fields p P) as [E [B T]]. unfold mant32, expo32.
  destruct (Z.eqb_spec (biased32 p) 0) as [Z0 | Z0].
  - destruct (Z.ltb_spec (trailing32 p) 8388608); destruct (negative32 p); lia.
  - destruct (Z.ltb_spec (trailing32 p + 8388608) 8388608); destruct (negative32 p); lia.
Qed.

(* The numbers of the format: how far apart they are, and that a number other than 0 has one pattern. *)
Lemma shift_up (n e g : Z) : g <= e ->
  (IZR n * bpow radix2 e = IZR (n * 2 ^ (e - g)) * bpow radix2 g)%R.
Proof.
  intro G. rewrite mult_IZR. change (2 ^ (e - g)) with (Zpower radix2 (e - g)). rewrite IZR_Zpower by lia.
  rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. lia.
Qed.
Lemma grid (q k g : Z) : finite_pattern32 q -> (8388608 < Z.abs k \/ g = -149) ->
  (value32 q <> IZR k * bpow radix2 g)%R ->
  (bpow radix2 g <= Rabs (value32 q - IZR k * bpow radix2 g))%R.
Proof.
  intros F K N. destruct (size q F) as [M [E _]]. rewrite value_is in *.
  assert (A : Z.abs (num q) < 16777216) by (unfold num; destruct (negative32 q); lia).
  pose proof (bpow_ge_0 radix2 g) as G0. destruct (Z.le_gt_cases g (expo32 q)) as [G | G].
  - rewrite (shift_up _ _ g G) in *. set (m := num q * 2 ^ (expo32 q - g)) in *. clearbody m.
    replace (IZR m * bpow radix2 g - IZR k * bpow radix2 g)%R with (IZR (m - k) * bpow radix2 g)%R
      by (rewrite minus_IZR; ring).
    assert (D : m - k <> 0) by (intro D; apply N; replace m with k by lia; reflexivity).
    rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 g)), <- abs_IZR by exact G0.
    rewrite <- (Rmult_1_l (bpow radix2 g)) at 1. apply Rmult_le_compat_r; [exact G0 |]. apply IZR_le. lia.
  - destruct K as [K | K]; [| lia].
    assert (S : (Rabs (IZR (num q) * bpow radix2 (expo32 q)) <= 8388608 * bpow radix2 g)%R).
    { rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 (expo32 q))), <- abs_IZR by apply bpow_ge_0.
      replace (8388608 * bpow radix2 g)%R with (16777216 * bpow radix2 (g - 1))%R
        by (unfold Zminus; rewrite bpow_plus; simpl (bpow radix2 (-(1))); lra).
      apply Rmult_le_compat; [apply IZR_le; lia | apply bpow_ge_0 | apply IZR_le; lia | apply bpow_le; lia]. }
    assert (T : (8388609 * bpow radix2 g <= Rabs (IZR k * bpow radix2 g))%R).
    { rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 g)), <- abs_IZR by exact G0.
      apply Rmult_le_compat_r; [exact G0 | apply IZR_le; lia]. }
    rewrite Rabs_minus_sym.
    pose proof (Rabs_triang_inv (IZR k * bpow radix2 g) (IZR (num q) * bpow radix2 (expo32 q))) as V. lra.
Qed.

Lemma one_form (m1 e1 m2 e2 : Z) : e1 <= e2 -> 0 <= m1 < 16777216 -> (8388608 <= m2 \/ e2 = -149) -> -149 <= e1 ->
  (IZR m1 * bpow radix2 e1 = IZR m2 * bpow radix2 e2)%R -> m1 = m2 /\ e1 = e2.
Proof.
  intros L M1 M2 E1 V. rewrite (shift_up m2 e2 e1 L) in V. apply Rmult_eq_reg_r in V;
    [| apply Rgt_not_eq; apply bpow_gt_0]. apply eq_IZR in V.
  destruct (Z.eq_dec e1 e2) as [D | D].
  - split; [| exact D]. rewrite V, D, Z.sub_diag. lia.
  - exfalso. assert (P : 2 ^ 1 <= 2 ^ (e2 - e1)) by (apply Z.pow_le_mono_r; lia). change (2 ^ 1) with 2 in P. nia.
Qed.
Lemma same (p q : Z) : finite_pattern32 p -> finite_pattern32 q -> value32 p = value32 q -> value32 q <> 0%R -> p = q.
Proof.
  intros Fp Fq V N. destruct (size p Fp) as [Mp [Ep [Cp Hp]]]. destruct (size q Fq) as [Mq [Eq [Cq Hq]]].
  rewrite !value_is in V. rewrite value_is in N. unfold num in V, N.
  pose proof (bpow_gt_0 radix2 (expo32 p)) as Bp. pose proof (bpow_gt_0 radix2 (expo32 q)) as Bq.
  assert (Rp : (0 <= IZR (mant32 p) * bpow radix2 (expo32 p))%R)
    by (apply Rmult_le_pos; [apply IZR_le; lia | lra]).
  assert (Rq : (0 <= IZR (mant32 q) * bpow radix2 (expo32 q))%R)
    by (apply Rmult_le_pos; [apply IZR_le; lia | lra]).
  rewrite mult_IZR in V, N. rewrite (mult_IZR _ (mant32 q)) in V. rewrite !Rmult_assoc in V. rewrite Rmult_assoc in N.
  assert (S : negative32 p = negative32 q /\
              (IZR (mant32 p) * bpow radix2 (expo32 p) = IZR (mant32 q) * bpow radix2 (expo32 q))%R).
  { destruct (negative32 p); destruct (negative32 q); (split; [try reflexivity |]); try lra; exfalso; lra. }
  destruct S as [S W]. rewrite Hp, Hq, S.
  assert (X : mant32 p = mant32 q /\ expo32 p = expo32 q).
  { destruct (Z.le_ge_cases (expo32 p) (expo32 q)) as [L | L].
    - apply one_form; assumption.
    - destruct (one_form (mant32 q) (expo32 q) (mant32 p) (expo32 p) L Mq Cp Eq (eq_sym W)) as [A B].
      split; symmetry; assumption. }
  destruct X as [-> ->]. reflexivity.
Qed.
Lemma zero_is (p : Z) : finite_pattern32 p -> value32 p = 0%R -> p = zero32 (negative32 p).
Proof.
  intros F V. destruct (size p F) as [M [E [_ P]]]. rewrite value_is in V. apply Rmult_integral in V.
  destruct V as [V | V]; [| pose proof (bpow_gt_0 radix2 (expo32 p)); lra].
  apply eq_IZR in V. assert (M0 : mant32 p = 0) by (unfold num in V; destruct (negative32 p); lia).
  rewrite M0 in P. unfold zero32. destruct (negative32 p); simpl in P; lia.
Qed.

(* From "nearest" to an answer: a number of the format within half a step of the exact number is the result. *)
Lemma answer_value (out p0 k g : Z) (exact : R) : nearest_rounding32 out exact -> finite_pattern32 p0 ->
  value32 p0 = (IZR k * bpow radix2 g)%R -> (8388608 < Z.abs k \/ g = -149) ->
  (Rabs (IZR k * bpow radix2 g - exact) < bpow radix2 g / 2)%R -> value32 out = value32 p0.
Proof.
  intros [F N] P V K D. destruct (Req_dec (value32 out) (value32 p0)) as [E | E]; [exact E | exfalso].
  pose proof (N p0 P (not_eq_sym E)) as M. rewrite V in M, E. pose proof (grid out k g F K E) as G.
  pose proof (Rabs_triang (value32 out - exact) (exact - IZR k * bpow radix2 g)) as T.
  replace (value32 out - exact + (exact - IZR k * bpow radix2 g))%R with (value32 out - IZR k * bpow radix2 g)%R in T
    by ring.
  rewrite (Rabs_minus_sym exact) in T. lra.
Qed.
Lemma answer (out p0 k g : Z) (exact : R) : nearest_rounding32 out exact -> finite_pattern32 p0 ->
  value32 p0 = (IZR k * bpow radix2 g)%R -> (8388608 < Z.abs k \/ g = -149) -> k <> 0 ->
  (Rabs (IZR k * bpow radix2 g - exact) < bpow radix2 g / 2)%R -> out = p0.
Proof.
  intros N P V K Z0 D. apply same; [exact (proj1 N) | exact P | apply (answer_value out p0 k g exact); assumption |].
  rewrite V. apply Rmult_integral_contrapositive_currified; [apply eq_IZR_contrapositive; exact Z0 |].
  apply Rgt_not_eq. apply bpow_gt_0.
Qed.
Lemma answer_zero (out : Z) (exact : R) : exact = 0%R -> nearest_rounding32 out exact ->
  out = zero32 (negative32 out).
Proof.
  intros -> N. apply zero_is; [exact (proj1 N) |].
  pose proof (finite_at plus_zero eq_refl) as F0.
  assert (V0 : value32 plus_zero = (IZR 0 * bpow radix2 (-149))%R) by (apply value_at; vm_compute; reflexivity).
  rewrite (answer_value out plus_zero 0 (-149) 0 N F0 V0); [rewrite V0; ring | right; reflexivity |].
  rewrite Rmult_0_l, Rminus_0_r, Rabs_R0. pose proof (bpow_gt_0 radix2 (-149)). lra.
Qed.

(* The exact values at the inputs. *)
Lemma v_quarter : value32 quarter_turn = (/ 4)%R.
Proof. rewrite (value_at quarter_turn 8388608 (-25)) by (vm_compute; reflexivity). simpl. lra. Qed.
Lemma v_eighth : value32 eighth_turn = (/ 8)%R.
Proof. rewrite (value_at eighth_turn 8388608 (-26)) by (vm_compute; reflexivity). simpl. lra. Qed.
Lemma v_half : value32 half_turn = (/ 2)%R.
Proof. rewrite (value_at half_turn 8388608 (-24)) by (vm_compute; reflexivity). simpl. lra. Qed.
Lemma v_minus_half : value32 minus_half_turn = (- / 2)%R.
Proof. rewrite (value_at minus_half_turn (-8388608) (-24)) by (vm_compute; reflexivity). simpl. lra. Qed.
Lemma v_minus_quarter : value32 minus_quarter_turn = (- / 4)%R.
Proof. rewrite (value_at minus_quarter_turn (-8388608) (-25)) by (vm_compute; reflexivity). simpl. lra. Qed.
Lemma v_smallest : value32 smallest = bpow radix2 (-149).
Proof. rewrite (value_at smallest 1 (-149)) by (vm_compute; reflexivity). ring. Qed.
Lemma v_largest : value32 largest = IZR (16777215 * 2 ^ 104).
Proof.
  rewrite (value_at largest 16777215 104) by (vm_compute; reflexivity). rewrite mult_IZR.
  change (2 ^ 104) with (Zpower radix2 104). rewrite IZR_Zpower by lia. reflexivity.
Qed.
Lemma v_plus_zero : value32 plus_zero = 0%R.
Proof. rewrite (value_at plus_zero 0 (-149)) by (vm_compute; reflexivity). ring. Qed.
Lemma v_minus_zero : value32 minus_zero = 0%R.
Proof. rewrite (value_at minus_zero 0 (-149)) by (vm_compute; reflexivity). ring. Qed.
Lemma v_one : value32 one = (IZR 16777216 * bpow radix2 (-24))%R.
Proof. rewrite (value_at one 8388608 (-23)) by (vm_compute; reflexivity). simpl. lra. Qed.
Lemma v_minus_one : value32 minus_one = (IZR (-16777216) * bpow radix2 (-24))%R.
Proof. rewrite (value_at minus_one (-8388608) (-23)) by (vm_compute; reflexivity). simpl. lra. Qed.

Lemma turns (n : Z) : 0 <= n -> sin (2 * PI * IZR n) = 0%R /\ cos (2 * PI * IZR n) = 1%R.
Proof.
  intro N. replace (2 * PI * IZR n)%R with (0 + 2 * INR (Z.to_nat n) * PI)%R
    by (rewrite INR_IZR_INZ, Z2Nat.id by exact N; ring).
  rewrite sin_period, cos_period. split; [exact sin_0 | exact cos_0].
Qed.
Lemma root2 : (141421348 / 100000000 < sqrt 2 < 141421359 / 100000000)%R.
Proof.
  split.
  - apply Rsqr_incrst_0; [rewrite Rsqr_sqrt by lra; unfold Rsqr; lra | lra | apply sqrt_pos].
  - apply Rsqr_incrst_0; [rewrite Rsqr_sqrt by lra; unfold Rsqr; lra | apply sqrt_pos | lra].
Qed.
Lemma half_root2 : (1 / sqrt 2 = sqrt 2 / 2)%R.
Proof.
  pose proof root2 as [B _]. pose proof (sqrt_sqrt 2 ltac:(lra)) as S.
  apply (Rmult_eq_reg_r (sqrt 2)); [| lra]. field_simplify; [| lra]. simpl. rewrite Rmult_1_r, S. lra.
Qed.
Lemma pi_bounds : (3 < PI < 13 / 4)%R.
Proof.
  split; [pose proof PI2_3_2; lra |]. destruct (PI_ineq 5) as [_ H]. unfold tg_alt, PI_tg in H. simpl in H. lra.
Qed.
Lemma tiny : let a := (2 * PI * bpow radix2 (-149))%R in
  (Rabs (IZR 6 * bpow radix2 (-149) - sin a) < bpow radix2 (-149) / 2)%R /\
  (Rabs (IZR 16777216 * bpow radix2 (-24) - cos a) < bpow radix2 (-24) / 2)%R.
Proof.
  destruct pi_bounds as [P0 P1]. set (u := bpow radix2 (-149)). intro a.
  assert (U0 : (0 < u)%R) by apply bpow_gt_0.
  assert (U1 : (u <= bpow radix2 (-20))%R) by (apply bpow_le; lia).
  replace (bpow radix2 (-20)) with (/ 1048576)%R in U1 by (simpl; lra).
  assert (A0 : (6 * u < a < 13 / 2 * u)%R) by (unfold a; split; nra).
  assert (A1 : (a * a <= / 1000000000)%R) by nra.
  split.
  - pose proof (sin_lt_x a ltac:(lra)) as H1. destruct (sin_bound a 0 ltac:(lra) ltac:(lra)) as [H2 _].
    unfold sin_approx, sin_term in H2. simpl in H2.
    assert (H3 : (a - a * (a * a) / 6 <= sin a)%R) by lra.
    apply Rabs_def1; nra.
  - replace (IZR 16777216 * bpow radix2 (-24))%R with 1%R by (simpl; lra).
    replace (bpow radix2 (-24)) with (/ 16777216)%R by (simpl; lra).
    pose proof (COS_bound a) as [_ H1]. pose proof (cos_2a_sin (a / 2)) as H2.
    replace (2 * (a / 2))%R with a in H2 by lra.
    pose proof (sin_lt_x (a / 2) ltac:(lra)) as H3. pose proof (sin_ge_0 (a / 2) ltac:(lra) ltac:(lra)) as H4.
    assert (H5 : (sin (a / 2) * sin (a / 2) <= a / 2 * (a / 2))%R) by (apply Rmult_le_compat; lra).
    rewrite Rabs_pos_eq by lra. lra.
Qed.

Lemma tiny_two : let a := (2 * PI * (IZR 2 * bpow radix2 (-149)))%R in
  (Rabs (IZR 13 * bpow radix2 (-149) - sin a) < bpow radix2 (-149) / 2)%R.
Proof.
  pose proof (proj2 pi_bounds) as P1. pose proof (proj1 (PI_2_3_7_ineq 0)) as P0.
  unfold tg_alt, PI_2_3_7_tg, Ratan_seq in P0. simpl in P0. assert (P2 : (627 / 200 < PI)%R) by lra. clear P0.
  set (u := bpow radix2 (-149)). intro a.
  assert (U0 : (0 < u)%R) by apply bpow_gt_0.
  assert (U1 : (u <= bpow radix2 (-20))%R) by (apply bpow_le; lia).
  replace (bpow radix2 (-20)) with (/ 1048576)%R in U1 by (simpl; lra).
  assert (A0 : (627 / 50 * u < a < 13 * u)%R) by (unfold a; split; nra).
  assert (A1 : (a * a <= / 1000000000)%R) by nra.
  pose proof (sin_lt_x a ltac:(lra)) as H1. destruct (sin_bound a 0 ltac:(lra) ltac:(lra)) as [H2 _].
  unfold sin_approx, sin_term in H2. simpl in H2.
  assert (H3 : (a - a * (a * a) / 6 <= sin a)%R) by lra.
  apply Rabs_def1; nra.
Qed.

(* Answers that several facts share. *)
Lemma exact_answer (r : R) : (Rabs (r - r) < bpow radix2 (-24) / 2)%R.
Proof. rewrite Rminus_diag, Rabs_R0. pose proof (bpow_gt_0 radix2 (-24)). lra. Qed.
Lemma answer_one (out : Z) : nearest_rounding32 out 1 -> out = one.
Proof.
  intro N. apply (answer out one 16777216 (-24) 1 N);
    [exact (finite_at one eq_refl) | exact v_one | left; lia | lia |].
  replace (IZR 16777216 * bpow radix2 (-24))%R with 1%R by (simpl; lra). apply exact_answer.
Qed.
Lemma answer_minus_one (out : Z) : nearest_rounding32 out (-1) -> out = minus_one.
Proof.
  intro N. apply (answer out minus_one (-16777216) (-24) (-1) N);
    [exact (finite_at minus_one eq_refl) | exact v_minus_one | left; lia | lia |].
  replace (IZR (-16777216) * bpow radix2 (-24))%R with (-1)%R by (simpl; lra). apply exact_answer.
Qed.
Lemma answer_root_half (out : Z) : nearest_rounding32 out (sqrt 2 / 2) -> out = root_half.
Proof.
  intro N. pose proof root2 as [B0 B1]. apply (answer out root_half 11863283 (-24) (sqrt 2 / 2) N);
    [exact (finite_at root_half eq_refl) | apply value_at; vm_compute; reflexivity | left; lia | lia |].
  apply Rabs_def1; simpl; lra.
Qed.
(* zero_sine, zero_cosine: where the exact number is 0, CRQ_NEAREST leaves the two zeros and CRQ_ZERO names the sign. *)
Lemma zero_sine (p : Z) : CRQ_ZERO -> pattern32 p -> nearest_rounding32 (crq_sin p) 0 ->
  crq_sin p = zero32 (negative32 p).
Proof.
  intros Zero P N. pose proof (answer_zero _ _ eq_refl N) as E. pose proof (proj1 (Zero p _ P) E) as S.
  rewrite S in E. exact E.
Qed.
Lemma zero_cosine (p : Z) : CRQ_ZERO -> pattern32 p -> nearest_rounding32 (crq_cos p) 0 -> crq_cos p = 0.
Proof.
  intros Zero P N. pose proof (answer_zero _ _ eq_refl N) as E. pose proof (proj2 (Zero p _ P) E) as S.
  rewrite S in E. exact E.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_SINCOS32_CR_OF_CLEAR : EX_SINCOS32_CR_OF_CLEAR.
Proof.
  intros H C. destruct (H C) as [Range [Near [Zero Special]]].
  destruct (Near quarter_turn (finite_at quarter_turn eq_refl)) as [Sq Cq].
  destruct (Near half_turn (finite_at half_turn eq_refl)) as [Sh Ch].
  destruct (Near eighth_turn (finite_at eighth_turn eq_refl)) as [Se Ce].
  destruct (Near minus_half_turn (finite_at minus_half_turn eq_refl)) as [Sm _].
  destruct (Near smallest (finite_at smallest eq_refl)) as [Ss Cs].
  destruct (Near two_smallest (finite_at two_smallest eq_refl)) as [St _].
  rewrite (value_at two_smallest 2 (-149)) in St by (vm_compute; reflexivity).
  destruct (Near minus_quarter_turn (finite_at minus_quarter_turn eq_refl)) as [Sn _].
  rewrite v_minus_quarter in Sn. replace (2 * PI * (- / 4))%R with (- (PI / 2))%R in Sn by lra.
  rewrite sin_neg, sin_PI2 in Sn.
  destruct (Near largest (finite_at largest eq_refl)) as [Sl Cl].
  destruct (Near plus_zero (finite_at plus_zero eq_refl)) as [S0 C0].
  destruct (Near minus_zero (finite_at minus_zero eq_refl)) as [S1 C1].
  (* The angles in radians, and their exact sines and cosines. *)
  rewrite v_quarter in Sq, Cq. replace (2 * PI * / 4)%R with (PI / 2)%R in Sq, Cq by lra.
  rewrite v_half in Sh, Ch. replace (2 * PI * / 2)%R with PI in Sh, Ch by lra.
  rewrite v_eighth in Se, Ce. replace (2 * PI * / 8)%R with (PI / 4)%R in Se, Ce by lra.
  rewrite v_minus_half in Sm. replace (2 * PI * (- / 2))%R with (- PI)%R in Sm by lra.
  rewrite v_smallest in Ss, Cs. rewrite v_largest in Sl, Cl.
  rewrite v_plus_zero, Rmult_0_r in S0, C0. rewrite v_minus_zero, Rmult_0_r in S1, C1.
  rewrite sin_PI2 in Sq. rewrite cos_PI2 in Cq. rewrite sin_PI in Sh. rewrite cos_PI in Ch.
  rewrite sin_PI4, half_root2 in Se. rewrite cos_PI4, half_root2 in Ce.
  rewrite sin_neg, sin_PI, Ropp_0 in Sm. rewrite sin_0 in S0, S1. rewrite cos_0 in C0, C1.
  destruct (turns (16777215 * 2 ^ 104) ltac:(lia)) as [T1 T2]. rewrite T1 in Sl. rewrite T2 in Cl. clear T1 T2.
  destruct tiny as [T1 T2].
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _))))))))).
  - apply Range. exact (pattern_at last_pattern eq_refl).
  - exact (conj (answer_one _ Sq) (answer_minus_one _ Ch)).
  - exact (answer_minus_one _ Sn).
  - refine (conj (answer_root_half _ Se) (conj (answer_root_half _ Ce) _)).
    apply (proj2 Se); [exact (finite_at root_half_next eq_refl) |]. rewrite (answer_root_half _ Se).
    rewrite (value_at root_half_next 11863284 (-24)) by (vm_compute; reflexivity).
    rewrite (value_at root_half 11863283 (-24)) by (vm_compute; reflexivity).
    intro E. apply Rmult_eq_reg_r in E; [apply eq_IZR in E; discriminate E |].
    apply Rgt_not_eq. apply bpow_gt_0.
  - split.
    + apply (answer (crq_sin smallest) six_smallest 6 (-149) _ Ss); [exact (finite_at six_smallest eq_refl) |
        apply value_at; vm_compute; reflexivity | right; reflexivity | lia | exact T1].
    + apply (answer (crq_cos smallest) one 16777216 (-24) _ Cs);
        [exact (finite_at one eq_refl) | exact v_one | left; lia | lia | exact T2].
  - apply (answer (crq_sin two_smallest) thirteen_smallest 13 (-149) _ St);
      [exact (finite_at thirteen_smallest eq_refl) | apply value_at; vm_compute; reflexivity | right; reflexivity |
       lia | exact tiny_two].
  - exact (conj (zero_sine half_turn Zero (pattern_at half_turn eq_refl) Sh)
      (conj (zero_sine minus_half_turn Zero (pattern_at minus_half_turn eq_refl) Sm)
        (zero_cosine quarter_turn Zero (pattern_at quarter_turn eq_refl) Cq))).
  - exact (conj (zero_sine plus_zero Zero (pattern_at plus_zero eq_refl) S0) (conj (answer_one _ C0)
      (conj (zero_sine minus_zero Zero (pattern_at minus_zero eq_refl) S1) (answer_one _ C1)))).
  - exact (conj (zero_sine largest Zero (pattern_at largest eq_refl) Sl) (answer_one _ Cl)).
  - destruct (Special plus_infinity (pattern_at plus_infinity eq_refl) eq_refl) as [I1 I2].
    destruct (Special minus_infinity (pattern_at minus_infinity eq_refl) eq_refl) as [I3 I4].
    destruct (Special a_nan (pattern_at a_nan eq_refl) eq_refl) as [I5 I6].
    exact (conj I1 (conj I2 (conj I3 (conj I4 (conj I5 I6))))).
Qed.
Print Assumptions ex_SINCOS32_CR_OF_CLEAR.

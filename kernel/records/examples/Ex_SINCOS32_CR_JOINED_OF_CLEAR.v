(* Ex_SINCOS32_CR_JOINED_OF_CLEAR.v: plain examples of what the statement SINCOS32_CR_JOINED_OF_CLEAR says
   (kernel/coq/sincos32j/SINCOS32_CR_Joined_Statement.v).

   Each fact of EX_SINCOS32_CR_JOINED_OF_CLEAR is about numbers that are written out, and one condition is left:
   CRQ_CLEAR, the condition of the statement itself. Coq derives each fact from the statement and CRQ_CLEAR alone: not
   from the proof of the statement, and not by running the kernel. If no input met another condition of the statement,
   or if a part of it said nothing, this file would not compile.

   What it is about. The kernel sincos32c again, now on the binary32 numbers of Flocq, the Coq library for
   floating-point numbers: sinturn_cr x and costurn_cr x are the computed sine and cosine of x turns (1 is a full
   turn). The statement says: if the condition CRQ_CLEAR holds, the answer is the binary32 number nearest to the exact
   sine or cosine.

   The condition. CRQ_CLEAR is not about the input. It is one fixed claim about a finite list of angles: that their
   exact sines and cosines are not too close to the middle of two neighbouring binary32 numbers. It is not proved here
   for the whole list; section 5 proves it at two angles.

   How to read the facts. They compare 32 bits with 32 bits, so the sign of a zero counts. *)
From Coq Require Import ZArith Reals Lia Lra Machin.
From Flocq Require Import Core.
From Flocq Require Binary Bits.
From MKF.f32 Require Import F32_Statement.
From MKF.sincos32c Require Import CRQ_Clear.
From MKF.sincos32j Require Import SINCOS32_CR_Joined_Statement.
Local Open Scope R_scope.

(* 1. The numbers. Each is given by its 32 bits, in base 16; its value stands beside it. *)
Definition plus_zero : Z := 0x00000000.         (* +0 *)
Definition minus_zero : Z := 0x80000000.        (* -0 *)
Definition smallest : Z := 0x00000001.          (* about 1.4E-45: 2^-149, the smallest above 0 *)
Definition two_smallest : Z := 0x00000002.      (* about 2.8E-45: 2 * 2^-149, the next one *)
Definition six_smallest : Z := 0x00000006.      (* about 8.4E-45: 6 * 2^-149; 2 pi is 6.28... *)
Definition thirteen_smallest : Z := 0x0000000D.  (* about 1.8E-44: 13 * 2^-149; 4 pi is 12.566... *)
Definition eighth : Z := 0x3E000000.            (* 0.125 *)
Definition quarter : Z := 0x3E800000.           (* 0.25 *)
Definition minus_quarter : Z := 0xBE800000.     (* -0.25 *)
Definition half : Z := 0x3F000000.              (* 0.5 *)
Definition minus_half : Z := 0xBF000000.        (* -0.5 *)
Definition root_half : Z := 0x3F3504F3.         (* 0.707106769084930419921875; half of sqrt 2 is 0.70710678... *)
Definition three_quarters : Z := 0x3F400000.    (* 0.75 *)
Definition one : Z := 0x3F800000.               (* 1 *)
Definition minus_one : Z := 0xBF800000.         (* -1 *)
Definition largest : Z := 0x7F7FFFFF.           (* about 3.4028235E+38: (2^24 - 1) * 2^104, the largest one *)
Definition infinity : Z := 0x7F800000.          (* +infinity *)
Definition minus_infinity : Z := 0xFF800000.    (* -infinity *)
Definition some_nan : Z := 0xFFC12345.          (* a NaN (not a number), with a minus sign and other bits of its own *)
Definition the_nan : Z := 0x7FC00000.           (* the NaN that the statement names *)

(* 2. The facts, part by part of the statement. *)
(* on_bits F p is the 32 bits of F's answer at the input with the 32 bits p. finite_at F p: that answer is finite. *)
Definition on_bits (F : Bits.binary32 -> Bits.binary32) (p : Z) : Z := Bits.bits_of_b32 (F (Bits.b32_of_bits p)).
Definition finite_at (F : Bits.binary32 -> Bits.binary32) (p : Z) : Prop :=
  @Binary.is_finite 24 128 (F (Bits.b32_of_bits p)) = true.
Definition EX_SINCOS32_CR_JOINED_OF_CLEAR : Prop := SINCOS32_CR_JOINED_OF_CLEAR -> CRQ_CLEAR ->
  (* J_VALUE, the computed sine of a quarter turn, an eighth, three quarters and a quarter turn backwards: 1, the
     binary32 number nearest to half of sqrt 2, -1 and -1. *)
  on_bits sinturn_cr quarter = one /\
  on_bits sinturn_cr eighth = root_half /\
  on_bits sinturn_cr three_quarters = minus_one /\
  on_bits sinturn_cr minus_quarter = minus_one /\
  (* J_VALUE at the two smallest numbers: the exact sines are 6.283... * 2^-149, above the answer, and
     12.566... * 2^-149, below the answer. *)
  on_bits sinturn_cr smallest = six_smallest /\
  on_bits sinturn_cr two_smallest = thirteen_smallest /\
  (* The largest number still has a finite answer. *)
  finite_at sinturn_cr largest /\
  (* J_VALUE, the computed cosine. At the smallest number the exact cosine is a little below 1. *)
  on_bits costurn_cr plus_zero = one /\
  on_bits costurn_cr eighth = root_half /\
  on_bits costurn_cr smallest = one /\
  on_bits costurn_cr half = minus_one /\
  on_bits costurn_cr largest = one /\
  finite_at costurn_cr quarter /\
  (* J_ZERO: a computed sine that is 0 has the sign of the input, a computed cosine that is 0 is +0. *)
  on_bits sinturn_cr plus_zero = plus_zero /\
  on_bits sinturn_cr minus_zero = minus_zero /\
  on_bits sinturn_cr half = plus_zero /\
  on_bits sinturn_cr minus_half = minus_zero /\
  on_bits sinturn_cr largest = plus_zero /\
  on_bits costurn_cr quarter = plus_zero /\
  on_bits costurn_cr minus_quarter = plus_zero /\
  (* J_NONFINITE: an infinity or a NaN gives one NaN, always the same. *)
  (on_bits sinturn_cr infinity = the_nan /\ on_bits costurn_cr infinity = the_nan) /\
  (on_bits sinturn_cr minus_infinity = the_nan /\ on_bits costurn_cr minus_infinity = the_nan) /\
  (on_bits sinturn_cr some_nan = the_nan /\ on_bits costurn_cr some_nan = the_nan).

(* 3. What the derivation needs. First: the binary32 number nearest to x is m * 2^e if x is less than half a step of 2^e
   away from it. *)
Lemma RN32_at (x : R) (m e : Z) : cexp radix2 fexp32 x = e -> Rabs (x * bpow radix2 (- e) - IZR m) < / 2 ->
  RN32 x = IZR m * bpow radix2 e.
Proof.
  intros C N. unfold round, F2R, scaled_mantissa; simpl. rewrite C. f_equal. f_equal. apply Znearest_imp. exact N.
Qed.
Lemma RN32_own (m : Z) : (Z.abs m < 2 ^ 24)%Z -> RN32 (IZR m) = IZR m.
Proof.
  intro M. apply round_generic; [auto with typeclass_instances |]. apply generic_format_FLT.
  exists (Float radix2 m 0); [unfold F2R; simpl; ring | exact M | simpl; lia].
Qed.

(* The exact sine and cosine at the inputs. *)
Lemma root_bounds : 23726565 / 33554432 + / 1000000000 < 1 / sqrt 2 < 23726567 / 33554432 - / 1000000000.
Proof.
  assert (P : 0 < sqrt 2) by (apply sqrt_lt_R0; lra).
  assert (S : sqrt 2 * sqrt 2 = 2) by (apply sqrt_sqrt; lra).
  replace (1 / sqrt 2) with (sqrt 2 / 2) by (apply Rmult_eq_reg_r with (sqrt 2); [field_simplify; lra | lra]).
  split; nra.
Qed.
Lemma RN32_root : RN32 (1 / sqrt 2) = 11863283 / 16777216.
Proof.
  pose proof root_bounds as [L H].
  replace (11863283 / 16777216) with (IZR 11863283 * bpow radix2 (-24)) by (simpl; lra). apply RN32_at.
  - rewrite (cexp_fexp radix2 fexp32 _ 0); [reflexivity |]. simpl. rewrite Rabs_pos_eq; lra.
  - simpl. apply Rabs_def1; lra.
Qed.
Lemma pi_bounds : 3 < PI < 81 / 25.
Proof.
  split; [pose proof PI2_3_2; lra |]. pose proof (proj2 (PI_2_3_7_ineq 0)) as H.
  unfold tg_alt, PI_2_3_7_tg, Ratan_seq in H. simpl in H. lra.
Qed.
Lemma tiny_sine (u : R) : 0 < u <= bpow radix2 (-20) -> 23 / 4 * u < sin (2 * PI * u) < 162 / 25 * u.
Proof.
  simpl. intros [U0 U1]. pose proof pi_bounds as [P0 P1]. set (t := 2 * PI * u).
  assert (T0 : 6 * u < t) by (unfold t; nra). assert (T1 : t < 162 / 25 * u) by (unfold t; nra).
  split; [| apply Rlt_trans with t; [apply sin_lt_x; lra | exact T1]].
  destruct (pre_sin_bound t 0) as [L _]; [lra | lra |]. apply Rlt_le_trans with (2 := L).
  unfold sin_approx, sin_term. simpl. field_simplify. nra.
Qed.
Lemma tiny_cosine (u : R) : 0 < u <= bpow radix2 (-20) -> 1 - / 1000000000 < cos (2 * PI * u) <= 1.
Proof.
  simpl. intros [U0 U1]. pose proof pi_bounds as [P0 P1]. split; [| apply COS_bound].
  set (t := PI * u). assert (T0 : 0 < t) by (unfold t; nra). assert (T1 : t < 81 / 25 * u) by (unfold t; nra).
  replace (2 * PI * u) with (2 * t) by (unfold t; ring). rewrite cos_2a_sin.
  pose proof (sin_lt_x t T0). pose proof (sin_gt_0 t T0 ltac:(lra)). nra.
Qed.
Lemma u149 : 0 < bpow radix2 (-149) <= bpow radix2 (-20).
Proof. split; [apply bpow_gt_0 | apply bpow_le; lia]. Qed.
Lemma RN32_tiny : RN32 (sin (2 * PI * bpow radix2 (-149))) = 6 * bpow radix2 (-149).
Proof.
  pose proof (tiny_sine _ u149) as [L H]. pose proof (bpow_gt_0 radix2 (-149)) as P.
  set (x := sin (2 * PI * bpow radix2 (-149))) in *. apply (RN32_at x 6 (-149)).
  - rewrite (cexp_fexp radix2 fexp32 _ (-146)); [reflexivity |]. rewrite Rabs_pos_eq by lra.
    change (-146 - 1)%Z with (2 + -149)%Z. change (-146)%Z with (3 + -149)%Z. rewrite 2!bpow_plus.
    simpl (bpow radix2 2). simpl (bpow radix2 3). lra.
  - assert (E : bpow radix2 (-149) * bpow radix2 (- -149) = 1) by (rewrite <- bpow_plus; reflexivity).
    pose proof (bpow_gt_0 radix2 (- -149)). apply Rabs_def1; nra.
Qed.
(* The two inputs whose answer lies above the exact value. *)
Lemma tiny_sine_low (u : R) : 0 < u <= bpow radix2 (-20) -> 25 / 4 * u < sin (2 * PI * u).
Proof.
  simpl. intros [U0 U1]. pose proof (proj1 (PI_2_3_7_ineq 0)) as P0. pose proof (proj2 pi_bounds) as P1.
  unfold tg_alt, PI_2_3_7_tg, Ratan_seq in P0. simpl in P0. set (t := 2 * PI * u).
  assert (P2 : 627 / 200 < PI) by lra. clear P0.
  assert (T0 : 627 / 100 * u < t) by (unfold t; nra). assert (T1 : t < 162 / 25 * u) by (unfold t; nra).
  destruct (pre_sin_bound t 0) as [L _]; [lra | lra |]. apply Rlt_le_trans with (2 := L).
  assert (E : sin_approx t (2 * 0 + 1) = t - t * (t * t) / 6) by (unfold sin_approx, sin_term; simpl; field).
  rewrite E. assert (T2 : t * t <= / 1000) by nra. assert (T3 : t * (t * t) <= t * / 1000) by nra. lra.
Qed.
Lemma u148 : 0 < 2 * bpow radix2 (-149) <= bpow radix2 (-20).
Proof.
  change 2 with (bpow radix2 1). rewrite <- bpow_plus. split; [apply bpow_gt_0 | apply bpow_le; lia].
Qed.
Lemma RN32_thirteen : RN32 (sin (2 * PI * (2 * bpow radix2 (-149)))) = 13 * bpow radix2 (-149).
Proof.
  pose proof (tiny_sine_low _ u148) as L. pose proof (tiny_sine _ u148) as [_ H].
  pose proof (bpow_gt_0 radix2 (-149)) as P. set (x := sin (2 * PI * (2 * bpow radix2 (-149)))) in *.
  apply (RN32_at x 13 (-149)).
  - rewrite (cexp_fexp radix2 fexp32 _ (-145)); [reflexivity |]. rewrite Rabs_pos_eq by lra.
    change (-145 - 1)%Z with (3 + -149)%Z. change (-145)%Z with (4 + -149)%Z. rewrite 2!bpow_plus.
    simpl (bpow radix2 3). simpl (bpow radix2 4). lra.
  - assert (E : bpow radix2 (-149) * bpow radix2 (- -149) = 1) by (rewrite <- bpow_plus; reflexivity).
    pose proof (bpow_gt_0 radix2 (- -149)). apply Rabs_def1; nra.
Qed.
Lemma RN32_near_one : RN32 (cos (2 * PI * bpow radix2 (-149))) = 1.
Proof.
  pose proof (tiny_cosine _ u149) as [L H]. set (x := cos (2 * PI * bpow radix2 (-149))) in *. clearbody x.
  destruct H as [H | H].
  - transitivity (IZR 16777216 * bpow radix2 (-24)); [| simpl; lra]. apply RN32_at.
    + rewrite (cexp_fexp radix2 fexp32 _ 0); [reflexivity |]. simpl. rewrite Rabs_pos_eq; lra.
    + simpl. apply Rabs_def1; lra.
  - rewrite H. apply (RN32_own 1). reflexivity.
Qed.
Lemma whole_turns (n : Z) : sin (2 * PI * IZR n) = 0 /\ cos (2 * PI * IZR n) = 1.
Proof.
  split; [apply sin_eq_0_1; exists (2 * n)%Z; rewrite mult_IZR; ring |].
  replace (2 * PI * IZR n) with (2 * (IZR n * PI)) by ring. rewrite cos_2a_sin.
  rewrite sin_eq_0_1 by (exists n; reflexivity). ring.
Qed.

(* num p is the number whose 32 bits are p. *)
Definition num (p : Z) : R := @Binary.B2R 24 128 (Bits.b32_of_bits p).
Lemma num_is (p : Z) (s : bool) (m : positive) (e : Z) :
  Bits.binary_float_of_bits_aux 23 8 p = Binary.F754_finite s m e -> num p = IZR (cond_Zopp s (Zpos m)) * bpow radix2 e.
Proof.
  intro H. unfold num, Bits.b32_of_bits, Bits.binary_float_of_bits. rewrite Binary.B2R_FF2B, H. reflexivity.
Qed.
Ltac bits := vm_compute; reflexivity.
Ltac read_off s m e := rewrite (num_is _ s m e) by bits; simpl; lra.
Lemma num_eighth : num eighth = / 8. Proof. read_off false 8388608%positive (-26)%Z. Qed.
Lemma num_quarter : num quarter = / 4. Proof. read_off false 8388608%positive (-25)%Z. Qed.
Lemma num_minus_quarter : num minus_quarter = - / 4. Proof. read_off true 8388608%positive (-25)%Z. Qed.
Lemma num_half : num half = / 2. Proof. read_off false 8388608%positive (-24)%Z. Qed.
Lemma num_minus_half : num minus_half = - / 2. Proof. read_off true 8388608%positive (-24)%Z. Qed.
Lemma num_root : num root_half = 11863283 / 16777216. Proof. read_off false 11863283%positive (-24)%Z. Qed.
Lemma num_three_quarters : num three_quarters = 3 / 4. Proof. read_off false 12582912%positive (-24)%Z. Qed.
Lemma num_one : num one = 1. Proof. read_off false 8388608%positive (-23)%Z. Qed.
Lemma num_minus_one : num minus_one = -1. Proof. read_off true 8388608%positive (-23)%Z. Qed.
Lemma num_smallest : num smallest = bpow radix2 (-149).
Proof. rewrite (num_is _ false 1%positive (-149)) by bits. apply Rmult_1_l. Qed.
Lemma num_two : num two_smallest = 2 * bpow radix2 (-149).
Proof. rewrite (num_is _ false 2%positive (-149)) by bits. reflexivity. Qed.
Lemma num_thirteen : num thirteen_smallest = 13 * bpow radix2 (-149).
Proof. rewrite (num_is _ false 13%positive (-149)) by bits. reflexivity. Qed.
Lemma num_six : num six_smallest = 6 * bpow radix2 (-149).
Proof. rewrite (num_is _ false 6%positive (-149)) by bits. reflexivity. Qed.
Lemma num_largest : num largest = IZR (16777215 * 2 ^ 104).
Proof.
  rewrite (num_is _ false 16777215%positive 104) by bits. rewrite mult_IZR.
  rewrite <- (IZR_Zpower radix2 104) by lia. reflexivity.
Qed.

(* From a part of the statement to a fact. The input has the 32 bits p, the answer the 32 bits q. *)
Lemma answer (F : Bits.binary32 -> Bits.binary32) (p q : Z) :
  finite_at F p -> @Binary.B2R 24 128 (F (Bits.b32_of_bits p)) = num q ->
  @Binary.is_finite_strict 24 128 (Bits.b32_of_bits q) = true -> Bits.bits_of_b32 (Bits.b32_of_bits q) = q ->
  on_bits F p = q.
Proof.
  unfold finite_at, num, on_bits. set (y := F (Bits.b32_of_bits p)). intros Y V Q B. rewrite <- B. f_equal.
  apply Binary.B2R_inj; [| exact Q | exact V]. revert Y V. destruct y as [s | s | s pl H | s m e H]; intros Y V.
  - exfalso. revert V Q. destruct (Bits.b32_of_bits q) as [t | t | t pl H | t m e H]; try discriminate.
    intros V _. symmetry in V. apply eq_0_F2R in V. destruct t; discriminate V.
  - discriminate Y.
  - discriminate Y.
  - reflexivity.
Qed.
Lemma sine (p q : Z) : J_VALUE -> @Binary.is_finite 24 128 (Bits.b32_of_bits p) = true ->
  @Binary.is_finite_strict 24 128 (Bits.b32_of_bits q) = true -> Bits.bits_of_b32 (Bits.b32_of_bits q) = q ->
  RN32 (sin (2 * PI * num p)) = num q -> on_bits sinturn_cr p = q.
Proof. intros J P Q B A. destruct (J _ P) as [F [E _]]. exact (answer _ p q F (eq_trans E A) Q B). Qed.
Lemma cosine (p q : Z) : J_VALUE -> @Binary.is_finite 24 128 (Bits.b32_of_bits p) = true ->
  @Binary.is_finite_strict 24 128 (Bits.b32_of_bits q) = true -> Bits.bits_of_b32 (Bits.b32_of_bits q) = q ->
  RN32 (cos (2 * PI * num p)) = num q -> on_bits costurn_cr p = q.
Proof. intros J P Q B A. destruct (J _ P) as [_ [_ [F E]]]. exact (answer _ p q F (eq_trans E A) Q B). Qed.
Lemma zero_sine (p : Z) (s : bool) : J_VALUE -> J_ZERO -> @Binary.is_finite 24 128 (Bits.b32_of_bits p) = true ->
  @Binary.Bsign 24 128 (Bits.b32_of_bits p) = s -> sin (2 * PI * num p) = 0 ->
  on_bits sinturn_cr p = if s then minus_zero else plus_zero.
Proof.
  intros J O P <- A. destruct (J _ P) as [_ [E _]]. unfold num in A. rewrite A, (RN32_own 0) in E by lia.
  unfold on_bits. rewrite (proj1 (O _ P) E). destruct (Binary.Bsign _ _ _); reflexivity.
Qed.
Lemma zero_cosine (p : Z) : J_VALUE -> J_ZERO -> @Binary.is_finite 24 128 (Bits.b32_of_bits p) = true ->
  cos (2 * PI * num p) = 0 -> on_bits costurn_cr p = plus_zero.
Proof.
  intros J O P A. destruct (J _ P) as [_ [_ [_ E]]]. unfold num in A. rewrite A, (RN32_own 0) in E by lia.
  unfold on_bits. rewrite (proj2 (O _ P) E). reflexivity.
Qed.
Lemma not_finite (p : Z) : J_NONFINITE -> @Binary.is_finite 24 128 (Bits.b32_of_bits p) = false ->
  on_bits sinturn_cr p = the_nan /\ on_bits costurn_cr p = the_nan.
Proof. intros J P. destruct (J _ P) as [A B]. unfold on_bits. rewrite A, B. split; bits. Qed.

(* 4. All of them, from the statement. *)
Theorem ex_SINCOS32_CR_JOINED_OF_CLEAR : EX_SINCOS32_CR_JOINED_OF_CLEAR.
Proof.
  intros J C. destruct (J C) as [V [O N]]. clear J C.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))))))))))))))))))).
  - apply (sine _ _ V); [bits | bits | bits |]. rewrite num_quarter, num_one.
    replace (2 * PI * / 4) with (PI / 2) by field. rewrite sin_PI2. apply RN32_own. reflexivity.
  - apply (sine _ _ V); [bits | bits | bits |]. rewrite num_eighth, num_root.
    replace (2 * PI * / 8) with (PI / 4) by field. rewrite sin_PI4. exact RN32_root.
  - apply (sine _ _ V); [bits | bits | bits |]. rewrite num_three_quarters, num_minus_one.
    replace (2 * PI * (3 / 4)) with (3 * (PI / 2)) by field. rewrite sin_3PI2. apply (RN32_own (-1)). reflexivity.
  - apply (sine _ _ V); [bits | bits | bits |]. rewrite num_minus_quarter, num_minus_one.
    replace (2 * PI * - / 4) with (- (PI / 2)) by field. rewrite sin_neg, sin_PI2.
    change (- (1)) with (IZR (-1)). apply (RN32_own (-1)). reflexivity.
  - apply (sine _ _ V); [bits | bits | bits |]. rewrite num_smallest, num_six. exact RN32_tiny.
  - apply (sine _ _ V); [bits | bits | bits |]. rewrite num_two, num_thirteen. exact RN32_thirteen.
  - exact (proj1 (V (Bits.b32_of_bits largest) ltac:(bits))).
  - apply (cosine _ _ V); [bits | bits | bits |]. change (num plus_zero) with 0. rewrite num_one, Rmult_0_r, cos_0.
    apply RN32_own. reflexivity.
  - apply (cosine _ _ V); [bits | bits | bits |]. rewrite num_eighth, num_root.
    replace (2 * PI * / 8) with (PI / 4) by field. rewrite cos_PI4. exact RN32_root.
  - apply (cosine _ _ V); [bits | bits | bits |]. rewrite num_smallest, num_one. exact RN32_near_one.
  - apply (cosine _ _ V); [bits | bits | bits |]. rewrite num_half, num_minus_one.
    replace (2 * PI * / 2) with PI by field. rewrite cos_PI. apply (RN32_own (-1)). reflexivity.
  - apply (cosine _ _ V); [bits | bits | bits |]. rewrite num_largest, num_one, (proj2 (whole_turns _)).
    apply RN32_own. reflexivity.
  - exact (proj1 (proj2 (proj2 (V (Bits.b32_of_bits quarter) ltac:(bits))))).
  - apply (zero_sine _ false V O); [bits | bits |]. change (num plus_zero) with 0. rewrite Rmult_0_r. exact sin_0.
  - apply (zero_sine _ true V O); [bits | bits |]. change (num minus_zero) with 0. rewrite Rmult_0_r. exact sin_0.
  - apply (zero_sine _ false V O); [bits | bits |]. rewrite num_half.
    replace (2 * PI * / 2) with PI by field. exact sin_PI.
  - apply (zero_sine _ true V O); [bits | bits |]. rewrite num_minus_half.
    replace (2 * PI * - / 2) with (- PI) by field. rewrite sin_neg, sin_PI. ring.
  - apply (zero_sine _ false V O); [bits | bits |]. rewrite num_largest. apply whole_turns.
  - apply (zero_cosine _ V O); [bits |]. rewrite num_quarter.
    replace (2 * PI * / 4) with (PI / 2) by field. exact cos_PI2.
  - apply (zero_cosine _ V O); [bits |]. rewrite num_minus_quarter.
    replace (2 * PI * - / 4) with (- (PI / 2)) by field. rewrite cos_neg. exact cos_PI2.
  - apply (not_finite _ N). bits.
  - apply (not_finite _ N). bits.
  - apply (not_finite _ N). bits.
Qed.
Print Assumptions ex_SINCOS32_CR_JOINED_OF_CLEAR.

(* 5. The condition CRQ_CLEAR itself. For each angle un / 2^k of a turn in its list it says clear_at un k: the sine and
   the cosine lie strictly between the two midpoints around one binary32 number, with a margin to spare. Proved here,
   with no condition, at two angles: an eighth of a turn (1 / 2^3) and 1 / 2^149, the smallest number. This is a
   sample, not the whole list. *)
Definition clear_at (un k : Z) : Prop :=
  tie_clear (sin (turn un k)) (IZR un * b2 (- k) * b2 (-95)) /\ tie_clear (cos (turn un k)) (b2 (-106)).
Lemma clear_eighth : clear_at 1 3.
Proof.
  unfold clear_at. replace (turn 1 3) with (PI / 4) by (unfold turn; change (b2 (- (3))) with (/ 8); field).
  rewrite sin_PI4, cos_PI4.
  pose proof root_bounds as [L H].
  assert (B : bpow radix2 (-30) <= / 1000000000) by (simpl; lra).
  assert (E : forall err : R, err <= bpow radix2 (-30) -> tie_clear (1 / sqrt 2) err).
  { intros err R. exists 11863283%Z, (-24)%Z. unfold norm32, tie_lo, tie_hi. simpl. split; [lia | lra]. }
  split; apply E.
  - rewrite Rmult_1_l, <- bpow_plus. apply bpow_le. lia.
  - apply bpow_le. lia.
Qed.
Lemma clear_smallest : clear_at 1 149.
Proof.
  unfold clear_at, turn. rewrite Rmult_1_l. change (- (149))%Z with (-149)%Z.
  pose proof (tiny_sine _ u149) as [L H]. pose proof (tiny_cosine _ u149) as [L2 H2].
  pose proof (bpow_gt_0 radix2 (-149)) as P. split.
  - exists 6%Z, (-149)%Z. split; [right; lia |]. unfold tie_lo, tie_hi. cbn [Z.eqb Pos.eqb andb].
    replace (bpow radix2 (-149 - 1)) with (bpow radix2 (-149) * / 2) by
      (change (-149 - 1)%Z with (-149 + -1)%Z; rewrite bpow_plus; reflexivity).
    assert (B : bpow radix2 (-149) * bpow radix2 (-95) <= bpow radix2 (-149) * / 1000).
    { apply Rmult_le_compat_l; [lra |]. apply Rle_trans with (bpow radix2 (-10)); [apply bpow_le; lia | simpl; lra]. }
    change (IZR (2 * 6 - 1)) with 11. change (IZR (2 * 6 + 1)) with 13. lra.
  - assert (B : bpow radix2 (-106) <= / 1000000000).
    { apply Rle_trans with (bpow radix2 (-30)); [apply bpow_le; lia | simpl; lra]. }
    exists 8388608%Z, (-23)%Z. split; [left; lia |].
    replace (tie_lo 8388608 (-23)) with (1 - / 33554432) by (unfold tie_lo; simpl; lra).
    replace (tie_hi 8388608 (-23)) with (1 + / 16777216) by (unfold tie_hi; simpl; lra). lra.
Qed.
Theorem CRQ_CLEAR_sample : (CRQ_CLEAR <-> forall un k : Z, crq_class un k -> clear_at un k) /\
  (crq_class 1 3 /\ clear_at 1 3) /\ (crq_class 1 149 /\ clear_at 1 149).
Proof.
  split; [split; exact (fun H => H) |].
  split; [split; [left; simpl; lia | exact clear_eighth] | split; [right; right; lia | exact clear_smallest]].
Qed.
Print Assumptions CRQ_CLEAR_sample.

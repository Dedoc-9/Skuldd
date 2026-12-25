(* Ex_BITS32.v: plain examples of what the statement BITS32 says (kernel/coq/bits32/BITS32_Statement.v).

   Each fact of EX_BITS32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running SPEC32, floor32, ceil32 or widen32. If no input met
   a condition of the statement, or if a part of it said nothing, this file would not compile.

   What it is about. The 32 bits of a binary32 number, and what the floor and the ceiling do to them. SPEC32 false u is
   the pattern that the floor gives for the pattern u, and SPEC32 true u the one that the ceiling gives. (For a NaN
   this is said of SPEC32 only: which NaN the two computations give is not stated.) The facts below use neither of the
   statements FLOOR32 and CEIL32.

   How to read the facts. Patterns are written in base 16: 0x40200000 is 2.5. dec32 u is the binary32 number (or
   infinity, or NaN) with the bits u; widen32 takes it to binary64; is_finite32, val32 and sign32 give whether it is
   finite, its value, and whether it has a minus sign. floor32 and ceil32 stand for T_floor32 b64 tieee_ops and
   T_ceil32 b64 tieee_ops, the computations with IEEE binary64 operations. <> means "is not". *)
From Coq Require Import ZArith Reals Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From Flocq Require Binary Bits.
From MKF.f32 Require Import F32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.bits32 Require Import BITS32_Statement.
From Examples Require Import Numbers.
Open Scope Z_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16. The other patterns stand in the facts,
   each with its number beside it. *)
Definition minus_zero : b64 := @B754_zero 53 1024 true.     (* -0, bits 80000000 *)
Definition two_and_half : b64 := @B754_finite 53 1024 false 5629499534213120 (-51) eq_refl.  (* 2.5, bits 40200000 *)
Definition smallest : b64 := @B754_finite 53 1024 false 4503599627370496 (-201) eq_refl.
  (* 2^-149, about 1.4E-45, bits 00000001, the smallest binary32 number above 0 *)
Definition minus_inf : b64 := @B754_infinity 53 1024 true.  (* -infinity, bits FF800000 *)

(* 2. The facts, part by part of the statement. *)
Definition EX_BITS32 : Prop := BITS32 ->
  let floor32 := T_floor32 b64 tieee_ops in
  let ceil32 := T_ceil32 b64 tieee_ops in
  (* B32_WIDEN: taking a binary32 number to binary64 changes nothing. *)
  (widen32 (dec32 0x40200000) = two_and_half /\       (* 2.5 stays 2.5 *)
   widen32 (dec32 0x80000000) = minus_zero /\         (* -0 stays -0 *)
   widen32 (dec32 0x00000001) = smallest /\           (* 2^-149, the smallest number above 0, is kept exactly *)
   widen32 (dec32 0xFF800000) = minus_inf /\          (* -infinity stays -infinity *)
   format32 (B2R (widen32 (dec32 0x40200000)))) /\    (* and 2.5 is still a binary32 number *)
  (* SPEC32_RANGE: for the last pattern, FFFFFFFF, the answer is again a pattern of 32 bits. *)
  0 <= SPEC32 false 0xFFFFFFFF < 2 ^ 32 /\
  (* SPEC32_VALUE: the floor of 2.5 is a finite number, it is 2, and it has no minus sign. *)
  (is_finite32 (dec32 (SPEC32 false 0x40200000)) = true /\ val32 (dec32 (SPEC32 false 0x40200000)) = 2%R /\
   sign32 (dec32 (SPEC32 false 0x40200000)) = false) /\
  (* SPEC32_RANGE and SPEC32_VALUE together give all 32 bits of an answer. *)
  (SPEC32 false 0x40200000 = 0x40000000 /\            (* the floor of 2.5 is 2 *)
   SPEC32 true 0x40200000 = 0x40400000 /\             (* the ceiling of 2.5 is 3 *)
   SPEC32 false 0xBF000000 = 0xBF800000 /\            (* the floor of -0.5 is -1 *)
   SPEC32 true 0xBF000000 = 0x80000000 /\             (* the ceiling of -0.5 is -0 *)
   SPEC32 false 0x80000000 = 0x80000000 /\            (* the floor of -0 is -0 *)
   SPEC32 false 0x00000001 = 0x00000000 /\            (* the floor of 2^-149 is +0 *)
   SPEC32 true 0x00000001 = 0x3F800000 /\             (* the ceiling of 2^-149 is 1 *)
   SPEC32 true 0x4AFFFFFF = 0x4B000000 /\             (* the ceiling of 8388607.5 is 8388608 *)
   SPEC32 false 0x7F7FFFFF = 0x7F7FFFFF) /\           (* the largest finite number is its own floor *)
  (* SPEC32_INF: +infinity and -infinity are given back. *)
  (SPEC32 false 0x7F800000 = 0x7F800000 /\ SPEC32 true 0xFF800000 = 0xFF800000) /\
  (* SPEC32_NAN: a signalling NaN comes back quiet, with its sign and its other bits; a quiet NaN comes back as it
     is. *)
  (SPEC32 false 0x7F800001 = 0x7FC00001 /\ SPEC32 true 0xFF800001 = 0xFFC00001 /\
   SPEC32 false 0x7FC00000 = 0x7FC00000) /\
  (* SPEC32_NAN31: the same for the 31 bits below the sign bit. *)
  SPEC32 true 0xFF800001 mod 2 ^ 31 = 0x7FC00001 /\
  (* SPEC32_PROGRAM: the computation itself, given a binary32 number, gives the number with SPEC32's bits. (Which bits
     those are is known from SPEC32_RANGE and SPEC32_VALUE, and at -infinity from SPEC32_INF.) *)
  (floor32 (widen32 (dec32 0x40200000)) = widen32 (dec32 0x40000000) /\     (* the floor of 2.5 is 2 *)
   ceil32 (widen32 (dec32 0x40200000)) = widen32 (dec32 0x40400000) /\      (* the ceiling of 2.5 is 3 *)
   ceil32 (widen32 (dec32 0xBF000000)) = widen32 (dec32 0x80000000) /\      (* the ceiling of -0.5 is -0 *)
   floor32 (widen32 (dec32 0xFF800000)) = widen32 (dec32 0xFF800000)) /\    (* the floor of -infinity is -infinity *)
  (* SPEC32_STORE: the binary32 number that is the computed answer has SPEC32's bits. The computed floor of 2.5 is 2
     (above), so the bits of 2 are those that SPEC32 gives for 2.5. A number with other bits is not the answer: by
     SPEC32_RANGE and SPEC32_VALUE the floor of 2^-149 is +0 (above), so it is not -0, and the ceiling of -0.5 is -0
     (above), so it is not +0. *)
  (Bits.bits_of_b32 (dec32 0x40000000) = SPEC32 false 0x40200000 /\
   widen32 (dec32 0x80000000) <> floor32 (widen32 (dec32 0x00000001)) /\
   widen32 (dec32 0x00000000) <> ceil32 (widen32 (dec32 0xBF000000))).

(* 3. What the derivation needs. Flocq's reading of a pattern: reads u s v says that the pattern u is a finite number
   with the sign s and the value v. *)
Definition reads (u : Z) (s : bool) (v : R) : Prop :=
  is_finite32 (dec32 u) = true /\ sign32 (dec32 u) = s /\ val32 (dec32 u) = v.

Lemma value_of (u : Z) (s : bool) (m : positive) (e : Z) :
  Binary.B2FF 24 128 (dec32 u) = Binary.F754_finite s m e ->
  val32 (dec32 u) = (IZR (cond_Zopp s (Zpos m)) * bpow radix2 e)%R.
Proof. intro H. unfold val32. rewrite <- Binary.FF2R_B2FF, H. reflexivity. Qed.
Lemma reads_finite (u : Z) (s : bool) (m : positive) (e : Z) (v : R) :
  Binary.B2FF 24 128 (dec32 u) = Binary.F754_finite s m e -> is_finite32 (dec32 u) = true -> sign32 (dec32 u) = s ->
  (IZR (cond_Zopp s (Zpos m)) * bpow radix2 e)%R = v -> reads u s v.
Proof. intros H F S V. refine (conj F (conj S _)). rewrite <- V. exact (value_of u s m e H). Qed.

Lemma r_two_and_half : reads 0x40200000 false (5 / 2).
Proof. apply (reads_finite _ _ 10485760 (-22)); [vm_compute; reflexivity .. | simpl; lra]. Qed.
Lemma r_two : reads 0x40000000 false 2.
Proof. apply (reads_finite _ _ 8388608 (-22)); [vm_compute; reflexivity .. | simpl; lra]. Qed.
Lemma r_three : reads 0x40400000 false 3.
Proof. apply (reads_finite _ _ 12582912 (-22)); [vm_compute; reflexivity .. | simpl; lra]. Qed.
Lemma r_minus_half : reads 0xBF000000 true (- / 2).
Proof. apply (reads_finite _ _ 8388608 (-24)); [vm_compute; reflexivity .. | simpl; lra]. Qed.
Lemma r_minus_one : reads 0xBF800000 true (-1).
Proof. apply (reads_finite _ _ 8388608 (-23)); [vm_compute; reflexivity .. | simpl; lra]. Qed.
Lemma r_one : reads 0x3F800000 false 1.
Proof. apply (reads_finite _ _ 8388608 (-23)); [vm_compute; reflexivity .. | simpl; lra]. Qed.
Lemma r_smallest : reads 0x00000001 false (bpow radix2 (-149)).
Proof. apply (reads_finite _ _ 1 (-149)); [vm_compute; reflexivity .. | apply Rmult_1_l]. Qed.
Lemma r_last_fraction : reads 0x4AFFFFFF false (16777215 / 2).
Proof. apply (reads_finite _ _ 16777215 (-1)); [vm_compute; reflexivity .. | simpl; lra]. Qed.
Lemma r_its_ceiling : reads 0x4B000000 false 8388608.
Proof. apply (reads_finite _ _ 8388608 0); [vm_compute; reflexivity .. | simpl; lra]. Qed.
Lemma r_largest : reads 0x7F7FFFFF false (IZR ((2 ^ 24 - 1) * 2 ^ 104)).
Proof.
  apply (reads_finite _ _ 16777215 104); [vm_compute; reflexivity .. |]. rewrite mult_IZR.
  change (IZR (2 ^ 104)) with (bpow radix2 104). reflexivity.
Qed.
Lemma reads_zero (u : Z) (s : bool) : Binary.B2FF 24 128 (dec32 u) = Binary.F754_zero s ->
  is_finite32 (dec32 u) = true -> sign32 (dec32 u) = s -> reads u s 0.
Proof. intros H F S. refine (conj F (conj S _)). unfold val32. rewrite <- Binary.FF2R_B2FF, H. reflexivity. Qed.
Lemma r_plus_zero : reads 0x00000000 false 0.
Proof. apply reads_zero; vm_compute; reflexivity. Qed.
Lemma r_minus_zero : reads 0x80000000 true 0.
Proof. apply reads_zero; vm_compute; reflexivity. Qed.

Lemma bits_back (u : Z) : 0 <= u < 2 ^ 32 -> Bits.bits_of_b32 (dec32 u) = u.
Proof. exact (Bits.bits_of_binary_float_of_bits 23 8 eq_refl eq_refl eq_refl u). Qed.
Lemma same_pattern (u w : Z) (s : bool) (v : R) : 0 <= u < 2 ^ 32 -> 0 <= w < 2 ^ 32 -> reads u s v -> reads w s v ->
  u = w.
Proof.
  intros U W [Fu [Su Vu]] [Fw [Sw Vw]]. rewrite <- (bits_back u U), <- (bits_back w W). f_equal.
  apply Binary.B2R_Bsign_inj; [exact Fu | exact Fw | exact (eq_trans Vu (eq_sym Vw)) | exact (eq_trans Su (eq_sym Sw))].
Qed.

(* SPEC32_RANGE and SPEC32_VALUE together: if u is a number x of sign s, and w a whole number n of the same sign that
   is the floor (or the ceiling) of x, then w is the answer. *)
Lemma floor_bits : SPEC32_RANGE -> SPEC32_VALUE -> forall (u w n : Z) (s : bool) (x : R), 0 <= u < 2 ^ 32 ->
  0 <= w < 2 ^ 32 -> reads u s x -> reads w s (IZR n) -> (IZR n <= x < IZR n + 1)%R -> SPEC32 false u = w.
Proof.
  intros A V u w n s x U W [Fu [Su Vu]] Rw N. pose proof (V false u U Fu) as H. cbv zeta in H.
  destruct H as [F [B S]]. apply (same_pattern _ _ s (IZR n) (A false u U) W); [| exact Rw].
  refine (conj F (conj (eq_trans S Su) _)). rewrite B, Vu. f_equal. apply Zfloor_imp. rewrite plus_IZR. exact N.
Qed.
Lemma ceiling_bits : SPEC32_RANGE -> SPEC32_VALUE -> forall (u w n : Z) (s : bool) (x : R), 0 <= u < 2 ^ 32 ->
  0 <= w < 2 ^ 32 -> reads u s x -> reads w s (IZR n) -> (IZR n - 1 < x <= IZR n)%R -> SPEC32 true u = w.
Proof.
  intros A V u w n s x U W [Fu [Su Vu]] Rw N. pose proof (V true u U Fu) as H. cbv zeta in H.
  destruct H as [F [B S]]. apply (same_pattern _ _ s (IZR n) (A true u U) W); [| exact Rw].
  refine (conj F (conj (eq_trans S Su) _)). rewrite B, Vu. f_equal. apply Zceil_imp. rewrite minus_IZR. exact N.
Qed.

(* 4. Each part of the statement, at its patterns. *)
Lemma widen_finite : B32_WIDEN -> forall (u : Z) (s : bool) (v : R) (r : b64), is_nan32 (dec32 u) = false ->
  reads u s v -> is_finite r = true -> B2R r = v -> Bsign r = s -> widen32 (dec32 u) = r.
Proof.
  intros W u s v r N [F [S V]] Fr Vr Sr. destruct (W (dec32 u) N) as [_ [A [B [C _]]]].
  apply B2R_Bsign_inj; [rewrite A; exact F | exact Fr | rewrite B, V, Vr; reflexivity | rewrite C, S, Sr; reflexivity].
Qed.
Lemma two_and_half_is : B2R two_and_half = (5 / 2)%R.
Proof. unfold two_and_half, B2R, F2R. simpl. lra. Qed.
Lemma smallest_is : B2R smallest = bpow radix2 (-149).
Proof.
  unfold smallest, B2R, F2R. simpl (Fnum _). simpl (Fexp _). simpl (cond_Zopp _ _).
  change (IZR 4503599627370496) with (bpow radix2 52). rewrite <- bpow_plus. reflexivity.
Qed.
Lemma widen_says : B32_WIDEN ->
  widen32 (dec32 0x40200000) = two_and_half /\ widen32 (dec32 0x80000000) = minus_zero /\
  widen32 (dec32 0x00000001) = smallest /\ widen32 (dec32 0xFF800000) = minus_inf /\
  format32 (B2R (widen32 (dec32 0x40200000))).
Proof.
  intro W. refine (conj _ (conj _ (conj _ (conj _ _)))).
  - refine (widen_finite W 0x40200000 false (5 / 2) two_and_half _ r_two_and_half eq_refl two_and_half_is eq_refl).
    vm_compute. reflexivity.
  - refine (widen_finite W 0x80000000 true 0 minus_zero _ r_minus_zero eq_refl eq_refl eq_refl).
    vm_compute. reflexivity.
  - refine (widen_finite W 0x00000001 false (bpow radix2 (-149)) smallest _ r_smallest eq_refl smallest_is eq_refl).
    vm_compute. reflexivity.
  - destruct (W (dec32 0xFF800000) ltac:(vm_compute; reflexivity)) as [N [F [_ [S _]]]].
    replace (is_finite32 (dec32 0xFF800000)) with false in F by (vm_compute; reflexivity).
    replace (sign32 (dec32 0xFF800000)) with true in S by (vm_compute; reflexivity).
    revert N F S. generalize (widen32 (dec32 0xFF800000)). intro r.
    destruct r as [t | t | | t m e h]; intros N F S; try discriminate N; try discriminate F.
    simpl in S. rewrite S. reflexivity.
  - exact (proj2 (proj2 (proj2 (proj2 (W (dec32 0x40200000) ltac:(vm_compute; reflexivity)))))).
Qed.

Lemma value_says : SPEC32_VALUE ->
  is_finite32 (dec32 (SPEC32 false 0x40200000)) = true /\ val32 (dec32 (SPEC32 false 0x40200000)) = 2%R /\
  sign32 (dec32 (SPEC32 false 0x40200000)) = false.
Proof.
  intro V. destruct r_two_and_half as [F [S X]]. pose proof (V false 0x40200000 ltac:(lia) F) as H. cbv zeta in H.
  destruct H as [A [B C]]. rewrite S in C. refine (conj A (conj _ C)). rewrite B, X. f_equal. apply Zfloor_imp.
  simpl. lra.
Qed.

Lemma answers : SPEC32_RANGE -> SPEC32_VALUE ->
  SPEC32 false 0x40200000 = 0x40000000 /\ SPEC32 true 0x40200000 = 0x40400000 /\
  SPEC32 false 0xBF000000 = 0xBF800000 /\ SPEC32 true 0xBF000000 = 0x80000000 /\
  SPEC32 false 0x80000000 = 0x80000000 /\ SPEC32 false 0x00000001 = 0x00000000 /\
  SPEC32 true 0x00000001 = 0x3F800000 /\ SPEC32 true 0x4AFFFFFF = 0x4B000000 /\
  SPEC32 false 0x7F7FFFFF = 0x7F7FFFFF.
Proof.
  intros A V. pose proof (floor_bits A V) as F. pose proof (ceiling_bits A V) as C. pose proof below_one as T.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))))).
  - refine (F 0x40200000 0x40000000 2 _ _ ltac:(lia) ltac:(lia) r_two_and_half r_two _). lra.
  - refine (C 0x40200000 0x40400000 3 _ _ ltac:(lia) ltac:(lia) r_two_and_half r_three _). lra.
  - refine (F 0xBF000000 0xBF800000 (-1) _ _ ltac:(lia) ltac:(lia) r_minus_half r_minus_one _). lra.
  - refine (C 0xBF000000 0x80000000 0 _ _ ltac:(lia) ltac:(lia) r_minus_half r_minus_zero _). lra.
  - refine (F 0x80000000 0x80000000 0 _ _ ltac:(lia) ltac:(lia) r_minus_zero r_minus_zero _). lra.
  - refine (F 0x00000001 0x00000000 0 _ _ ltac:(lia) ltac:(lia) r_smallest r_plus_zero _). lra.
  - refine (C 0x00000001 0x3F800000 1 _ _ ltac:(lia) ltac:(lia) r_smallest r_one _). lra.
  - refine (C 0x4AFFFFFF 0x4B000000 8388608 _ _ ltac:(lia) ltac:(lia) r_last_fraction r_its_ceiling _). lra.
  - refine (F 0x7F7FFFFF 0x7F7FFFFF ((2 ^ 24 - 1) * 2 ^ 104) _ _ ltac:(lia) ltac:(lia) r_largest r_largest _).
    lra.
Qed.

Lemma inf_says : SPEC32_INF -> SPEC32 false 0x7F800000 = 0x7F800000 /\ SPEC32 true 0xFF800000 = 0xFF800000.
Proof.
  intro I.
  refine (conj (I false 0x7F800000 ltac:(lia) _ _) (I true 0xFF800000 ltac:(lia) _ _)); vm_compute; reflexivity.
Qed.

(* Only the right sides are run here: a bitwise or of two closed numbers. *)
Lemma nan_says : SPEC32_NAN ->
  SPEC32 false 0x7F800001 = 0x7FC00001 /\ SPEC32 true 0xFF800001 = 0xFFC00001 /\ SPEC32 false 0x7FC00000 = 0x7FC00000.
Proof.
  intro N. refine (conj _ (conj _ _)).
  - rewrite (N false 0x7F800001 ltac:(lia) ltac:(vm_compute; reflexivity)). vm_compute. reflexivity.
  - rewrite (N true 0xFF800001 ltac:(lia) ltac:(vm_compute; reflexivity)). vm_compute. reflexivity.
  - rewrite (N false 0x7FC00000 ltac:(lia) ltac:(vm_compute; reflexivity)). vm_compute. reflexivity.
Qed.
Lemma nan31_says : SPEC32_NAN31 -> SPEC32 true 0xFF800001 mod 2 ^ 31 = 0x7FC00001.
Proof.
  intro N. rewrite (N true 0xFF800001 ltac:(lia) ltac:(vm_compute; reflexivity)). vm_compute. reflexivity.
Qed.

Lemma program_says : SPEC32_RANGE -> SPEC32_VALUE -> SPEC32_INF -> SPEC32_PROGRAM ->
  let floor32 := T_floor32 b64 tieee_ops in
  let ceil32 := T_ceil32 b64 tieee_ops in
  floor32 (widen32 (dec32 0x40200000)) = widen32 (dec32 0x40000000) /\
  ceil32 (widen32 (dec32 0x40200000)) = widen32 (dec32 0x40400000) /\
  ceil32 (widen32 (dec32 0xBF000000)) = widen32 (dec32 0x80000000) /\
  floor32 (widen32 (dec32 0xFF800000)) = widen32 (dec32 0xFF800000).
Proof.
  intros A V I P. cbv zeta. destruct (answers A V) as [S1 [S2 [_ [S4 _]]]].
  destruct (P 0x40200000 ltac:(lia) ltac:(vm_compute; reflexivity)) as [F1 C1].
  destruct (P 0xBF000000 ltac:(lia) ltac:(vm_compute; reflexivity)) as [_ C2].
  destruct (P 0xFF800000 ltac:(lia) ltac:(vm_compute; reflexivity)) as [F3 _].
  rewrite S1 in F1. rewrite S2 in C1. rewrite S4 in C2.
  rewrite (I false 0xFF800000 ltac:(lia) ltac:(vm_compute; reflexivity) ltac:(vm_compute; reflexivity)) in F3.
  exact (conj F1 (conj C1 (conj C2 F3))).
Qed.

Lemma store_says : SPEC32_RANGE -> SPEC32_VALUE -> SPEC32_INF -> SPEC32_PROGRAM -> SPEC32_STORE ->
  Bits.bits_of_b32 (dec32 0x40000000) = SPEC32 false 0x40200000 /\
  widen32 (dec32 0x80000000) <> T_floor32 b64 tieee_ops (widen32 (dec32 0x00000001)) /\
  widen32 (dec32 0x00000000) <> T_ceil32 b64 tieee_ops (widen32 (dec32 0xBF000000)).
Proof.
  intros A V I P T. destruct (answers A V) as [_ [_ [_ [S4 [_ [S6 _]]]]]]. refine (conj _ (conj _ _)); [| intro K ..].
  - refine (proj1 (T 0x40200000 (dec32 0x40000000) ltac:(lia) ltac:(vm_compute; reflexivity)) _). symmetry.
    exact (proj1 (program_says A V I P)).
  - pose proof (proj1 (T 0x00000001 (dec32 0x80000000) ltac:(lia) ltac:(vm_compute; reflexivity)) K) as B.
    rewrite S6, bits_back in B by lia. discriminate B.
  - pose proof (proj2 (T 0xBF000000 (dec32 0x00000000) ltac:(lia) ltac:(vm_compute; reflexivity)) K) as B.
    rewrite S4, bits_back in B by lia. discriminate B.
Qed.

(* 5. All of them, from the statement. *)
Theorem ex_BITS32 : EX_BITS32.
Proof.
  intros [W [A [V [I [N [M [P T]]]]]]]. cbv zeta.
  refine (conj (widen_says W) (conj (A false 0xFFFFFFFF ltac:(lia)) (conj (value_says V) (conj (answers A V) _)))).
  refine (conj (inf_says I) (conj (nan_says N) (conj (nan31_says M) (conj (program_says A V I P) _)))).
  exact (store_says A V I P T).
Qed.
Print Assumptions ex_BITS32.

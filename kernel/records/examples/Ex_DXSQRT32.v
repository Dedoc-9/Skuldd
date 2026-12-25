(* Ex_DXSQRT32.v: plain examples of what the statement DXSQRT32 says (kernel/coq/dxsqrt32/DXSQRT32_Statement.v).

   Each fact of EX_DXSQRT32 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the models. If no input met a condition of the
   statement, or if a part of it said nothing, this file would not compile.

   What it is about. The Coq model of two Direct3D kernels, K1b and K2b, that compute the square root of a binary32
   number in 32-bit integer arithmetic. sqrt32_k1b b and sqrt32_k2b b h are the two models: b is the 32 bits of the
   input, h the 32 bits that the device's own square root returned (the "proposal"), and the result is the 32 bits of
   the answer. Nothing here is about a device or about the text of a kernel.

   How to read the facts. dx_val p is the number that the 32 bits p stand for. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From Flocq Require Binary Bits.
From MKF.f32 Require Import F32_Statement.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel DXSQRT32_Statement.
From Examples Require Import Numbers.
Open Scope Z_scope.

(* 1. The numbers. They stand in the facts as 32-bit words in base 16. Inputs and answers:
     0x40800000   4                              0x40000000   2
     0x3F800000   1                              0x3FB504F3   1.41421353816986083984375, the nearest to sqrt 2
     0x40A00000   5                              0x400F1BBD   2.2360680103302001953125, the nearest to sqrt 5
     0x00000001   about 1.4E-45, the smallest positive number        0x1A3504F3   about 3.7433921E-23
     0x7F7FFFFF   about 3.4028235E+38, the largest number             0x5F7FFFFF   18446742974197923840
     0x007FFFFF   about 1.1754942E-38, the largest subnormal number  0x1FFFFFFF   about 1.0842021E-19
     0x00000000   +0       0x80000000   -0       0x7F800000   +infinity      0xFF800000   -infinity
     0xBF800000   -1       0x7F800001   a NaN    0x7FC00000   the one NaN that the models return
   Proposals. A proposal stands for the square root of a number scaled to lie between 2^46 and 2^48, so that a
   good proposal is a whole number between 2^23 and 2^24. For the input 2 the scaled number is 2^47 and its square root
   is 11863283.2...; the proposals used are
     0x4B3504F3   11863283, the best one         0x4B3504F2, 0x4B3504F4   one step below, one step above
     0x4B3504F1, 0x4B3504F5   two steps below, two steps above
   and for the input 4 (scaled: 2^46) the best one is 0x4B000000, the number 8388608. *)

(* 2. The facts, part by part of the statement. *)
(* verdict b h: K2b's integer test at the input b on the proposal h, 1 when h is accepted, 0 when it is refused. *)
Definition verdict (b h : Z) : Z := snd (k2b_decide (fst (norm3 b)) h).
(* joined b h: the word that K2b puts together from an accepted proposal. *)
Definition joined (b h : Z) : Z := add (shl (snd (norm3 b)) 23) (fst (k2b_decide (fst (norm3 b)) h)).

Definition EX_DXSQRT32 : Prop := DXSQRT32 ->
  (* DX_K1B_CORRECT: K1b at 4 returns the bits of a positive finite number, and that number is 2 *)
  (0 < sqrt32_k1b 0x40800000 < 0x7F800000 /\ dx_val (sqrt32_k1b 0x40800000) = 2%R) /\
  (* DX_ANSWER_UNIQUE: so its result is the bits of 2 and no others; the same at 2, at 5, at the smallest and at the
     largest number *)
  sqrt32_k1b 0x40800000 = 0x40000000 /\
  sqrt32_k1b 0x40000000 = 0x3FB504F3 /\
  sqrt32_k1b 0x40A00000 = 0x400F1BBD /\
  sqrt32_k1b 0x00000001 = 0x1A3504F3 /\
  sqrt32_k1b 0x7F7FFFFF = 0x5F7FFFFF /\
  (* DX_K2B_ANY_PROPOSAL: even when the device answers with a NaN, K2b at 4 gives 2 *)
  dx_val (sqrt32_k2b 0x40800000 0x7FC00000) = 2%R /\
  (* DX_INDEPENDENT: with the useless proposal 0, K2b at 2 returns the word that K1b returns; the same at a NaN input *)
  sqrt32_k2b 0x40000000 0x00000000 = sqrt32_k1b 0x40000000 /\
  sqrt32_k2b 0x7F800001 0x00000000 = sqrt32_k1b 0x7F800001 /\
  (* DX_K2B_DECIDE_ACCEPTS_IN_WINDOW, and DX_DECIDE_OK_BIT for the two refusals: at the input 2 the best proposal and
     its two neighbours are accepted, and the proposals two steps away are refused *)
  verdict 0x40000000 0x4B3504F3 = 1 /\
  verdict 0x40000000 0x4B3504F2 = 1 /\
  verdict 0x40000000 0x4B3504F4 = 1 /\
  verdict 0x40000000 0x4B3504F1 = 0 /\
  verdict 0x40000000 0x4B3504F5 = 0 /\
  (* DX_K2B_DECIDE_ACCEPTS (any word as proposal): at the input 4 the best proposal is accepted and a NaN refused *)
  verdict 0x40800000 0x4B000000 = 1 /\
  verdict 0x40800000 0x7FC00000 = 0 /\
  (* DX_K2B_DECIDE_SOUND: a proposal one step too low or one step too high is corrected to the right answer *)
  joined 0x40000000 0x4B3504F2 = 0x3FB504F3 /\
  joined 0x40000000 0x4B3504F4 = 0x3FB504F3 /\
  (* DX_K2B_CLAMP_DISCLOSED: two proposals far from the best one that the test accepts all the same; the words put
     together from them are still the right answers *)
  verdict 0x007FFFFF 0x00000000 = 1 /\
  verdict 0x3F800000 0x4A800000 = 1 /\
  joined 0x007FFFFF 0x00000000 = 0x1FFFFFFF /\
  joined 0x3F800000 0x4A800000 = 0x3F800000 /\
  (* DX_NORM3_PARTS: the input 2 is taken apart as P = 2^25 and E = 126 *)
  norm3 0x40000000 = (33554432, 126) /\
  (* DX_CANON_EXACT: at the input 2 the number whose square root is proposed (canon) is exactly 2^47 *)
  dx_val (canon (fst (norm3 0x40000000))) = 140737488355328%R /\
  (* DX_CORE_IN_DEFINED_SUBSET at the smallest number: the word that stands for the argument of firstbithigh is
     not 0, and the three that stand for shift amounts are in range (that they stand for these is read, not stated) *)
  dx_n3_m0 0x00000001 <> 0 /\
  0 <= dx_n3_z 0x00000001 <= 31 /\
  1 <= sub 2 (band (dx_n3_Eb 0x00000001) 1) <= 2 /\
  1 <= add 1 (shr (fst (norm3 0x00000001)) 25) <= 2 /\
  (* DX_POLICY_SPEC: +0, -0 and +infinity come back as they are; -infinity, -1 and a NaN give the one NaN *)
  sqrt32_k1b 0x00000000 = 0x00000000 /\
  sqrt32_k1b 0x80000000 = 0x80000000 /\
  sqrt32_k1b 0x7F800000 = 0x7F800000 /\
  sqrt32_k1b 0xFF800000 = 0x7FC00000 /\
  sqrt32_k1b 0xBF800000 = 0x7FC00000 /\
  sqrt32_k1b 0x7F800001 = 0x7FC00000 /\
  sqrt32_k2b 0x80000000 0x3F800000 = 0x80000000 /\
  sqrt32_k2b 0xBF800000 0x3F800000 = 0x7FC00000.

(* 3. What the derivation needs. First: the number of a pattern, read off its sign, significand and exponent. *)
Lemma val_of (p : Z) : dx_val p = Binary.FF2R radix2 (Bits.binary_float_of_bits_aux 23 8 p).
Proof. unfold dx_val, Bits.b32_of_bits, Bits.binary_float_of_bits. apply Binary.B2R_FF2B. Qed.
Lemma val_is (p : Z) (m : positive) (e : Z) :
  Bits.binary_float_of_bits_aux 23 8 p = Binary.F754_finite false m e -> dx_val p = (IZR (Zpos m) * bpow radix2 e)%R.
Proof. intro E. rewrite val_of, E. reflexivity. Qed.

(* "r is the answer at b", from the significands and exponents of the two patterns. *)
Lemma answer_is (b r : Z) (mb mr : positive) (eb er k : Z) :
  Bits.binary_float_of_bits_aux 23 8 b = Binary.F754_finite false mb eb ->
  Bits.binary_float_of_bits_aux 23 8 r = Binary.F754_finite false mr er ->
  0 < r < 2139095040 -> 0 <= k -> 2 * er + k = eb -> -149 <= er -> 2 ^ 46 <= Zpos mb * 2 ^ k < 2 ^ 48 ->
  (2 * Zpos mr - 1) * (2 * Zpos mr - 1) < 4 * (Zpos mb * 2 ^ k) < (2 * Zpos mr + 1) * (2 * Zpos mr + 1) ->
  dx_answer b r.
Proof.
  intros B R F K X M N C. split; [exact F |].
  rewrite (val_is _ _ _ B), (val_is _ _ _ R), (shift (Zpos mb) k eb (2 * er)) by assumption.
  symmetry. apply nearest_root; [exact N | exact M | reflexivity | exact C].
Qed.
Ltac answer mb mr eb er k :=
  apply (answer_is _ _ mb mr eb er k); [vm_compute; reflexivity | vm_compute; reflexivity | lia ..].
Lemma root_of_4 : dx_answer 0x40800000 0x40000000.
Proof. answer 8388608%positive 8388608%positive (-21) (-22) 23. Qed.
Lemma root_of_2 : dx_answer 0x40000000 0x3FB504F3.
Proof. answer 8388608%positive 11863283%positive (-22) (-23) 24. Qed.
Lemma root_of_5 : dx_answer 0x40A00000 0x400F1BBD.
Proof. answer 10485760%positive 9378749%positive (-21) (-22) 23. Qed.
Lemma root_of_smallest : dx_answer 0x00000001 0x1A3504F3.
Proof. answer 1%positive 11863283%positive (-149) (-98) 47. Qed.
Lemma root_of_largest : dx_answer 0x7F7FFFFF 0x5F7FFFFF.
Proof. answer 16777215%positive 16777215%positive 104 40 24. Qed.
Lemma root_of_1 : dx_answer 0x3F800000 0x3F800000.
Proof. answer 8388608%positive 8388608%positive (-23) (-23) 23. Qed.
Lemma root_of_largest_subnormal : dx_answer 0x007FFFFF 0x1FFFFFFF.
Proof. answer 8388607%positive 16777215%positive (-149) (-87) 25. Qed.
Lemma same_number (b r w : Z) : dx_answer b w -> dx_answer b r -> dx_val w = dx_val r.
Proof. intros [_ W] [_ R]. rewrite W, R. reflexivity. Qed.
Lemma two_is : dx_val 0x40000000 = 2%R.
Proof. rewrite (val_is _ 8388608 (-22)) by (vm_compute; reflexivity). simpl. lra. Qed.
Ltac word := unfold W; lia.
Ltac core := unfold dx_core; lia.

(* 4. All of them, from the statement. What the proof knows of the kernels and of their parts is what the statement
   says. Opaque keeps the tactics from unfolding them, but not Coq's comparison of two closed terms from computing; so
   each step names the hypothesis that it uses. check_examples.py (row f) compiles this file with nothing but the types
   of the kernels and of their parts. *)
Local Opaque sqrt32_k1b sqrt32_k2b k2b_decide norm3 canon.
Theorem ex_DXSQRT32 : EX_DXSQRT32.
Proof.
  intros [IND [[K1B [SOUND [ANY OK]]] [UNIQ [N3 [SUB [CAN [ACC [WIN [CLAMP POL]]]]]]]]].
  assert (C2 : dx_core 0x40000000) by core. assert (C4 : dx_core 0x40800000) by core.
  assert (P2 : norm3 0x40000000 = (33554432, 126)) by (rewrite (N3 0x40000000); vm_compute; reflexivity).
  assert (P4 : norm3 0x40800000 = (16777216, 127)) by (rewrite (N3 0x40800000); vm_compute; reflexivity).
  assert (BITS : forall b r, dx_core b -> dx_answer b r -> sqrt32_k1b b = r).
  { intros b r C R. exact (UNIQ b _ _ C (K1B b C) R). }
  assert (YES : forall h, 0x4B000000 <= h <= 0x4B7FFFFF -> Z.abs (h - 0x4B3504F3) <= 1 -> verdict 0x40000000 h = 1).
  { intros h Hh Near. unfold verdict. destruct (WIN 0x40000000 h 0x3FB504F3 C2 Hh root_of_2) as [_ A]. apply A.
    rewrite P2. cbn [snd]. lia. }
  assert (NO : forall h, 0x4B000000 <= h <= 0x4B7FFFFF -> 2 <= Z.abs (h - 0x4B3504F3) -> verdict 0x40000000 h = 0).
  { intros h Hh Far. unfold verdict. destruct (OK (fst (norm3 0x40000000)) h) as [Z | O]; [exact Z | exfalso].
    apply (proj1 (WIN 0x40000000 h 0x3FB504F3 C2 Hh root_of_2)) in O.
    rewrite P2 in O. cbn [snd] in O. lia. }
  assert (FIX : forall h, 0 <= h < W -> verdict 0x40000000 h = 1 -> joined 0x40000000 h = 0x3FB504F3).
  { unfold joined, verdict. intros h Hh V. exact (UNIQ 0x40000000 _ _ C2 (SOUND 0x40000000 h C2 Hh V) root_of_2). }
  destruct CLAMP as [CL1 CL2]. destruct (SUB 1 ltac:(core)) as [S1 [S2 [S3 S4]]].
  assert (OUT : forall b h, 0 <= b < W -> ~ dx_core b ->
    let out := if orb (b =? 0) (orb (b =? 2147483648) (b =? 2139095040)) then b else 2143289344 in
    sqrt32_k1b b = out /\ sqrt32_k2b b h = out) by exact POL.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _))))))))))))))))))))))))))))))))))).
  - (* DX_K1B_CORRECT *)
    pose proof (K1B 0x40800000 C4) as A. split; [exact (proj1 A) |].
    rewrite (same_number _ _ _ A root_of_4). exact two_is.
  - (* DX_ANSWER_UNIQUE *) exact (BITS _ _ C4 root_of_4).
  - exact (BITS _ _ C2 root_of_2).
  - apply BITS; [core | exact root_of_5].
  - apply BITS; [core | exact root_of_smallest].
  - apply BITS; [core | exact root_of_largest].
  - (* DX_K2B_ANY_PROPOSAL *)
    rewrite (same_number _ _ _ (ANY 0x40800000 0x7FC00000 C4 ltac:(word)) root_of_4). exact two_is.
  - (* DX_INDEPENDENT *) apply IND; word.
  - apply IND; word.
  - (* DX_K2B_DECIDE_ACCEPTS_IN_WINDOW *) apply YES; lia.
  - apply YES; lia.
  - apply YES; lia.
  - (* with DX_DECIDE_OK_BIT *) apply NO; lia.
  - apply NO; lia.
  - (* DX_K2B_DECIDE_ACCEPTS *) unfold verdict.
    destruct (ACC 0x40800000 0x4B000000 0x40000000 C4 ltac:(word) root_of_4) as [_ A]. apply A.
    rewrite P4. vm_compute. discriminate.
  - unfold verdict. destruct (OK (fst (norm3 0x40800000)) 0x7FC00000) as [Z | O]; [exact Z | exfalso].
    apply (proj1 (ACC 0x40800000 0x7FC00000 0x40000000 C4 ltac:(word) root_of_4)) in O.
    rewrite P4 in O. vm_compute in O. exact (O eq_refl).
  - (* DX_K2B_DECIDE_SOUND *) apply FIX; [word | apply YES; lia].
  - apply FIX; [word | apply YES; lia].
  - (* DX_K2B_CLAMP_DISCLOSED *) exact CL1.
  - exact CL2.
  - unfold joined.
    refine (UNIQ 0x007FFFFF _ _ _ (SOUND 0x007FFFFF 0 _ _ CL1) root_of_largest_subnormal); [core | core | word].
  - unfold joined. refine (UNIQ 0x3F800000 _ _ _ (SOUND 0x3F800000 0x4A800000 _ _ CL2) root_of_1); [core | core | word].
  - (* DX_NORM3_PARTS *) exact P2.
  - (* DX_CANON_EXACT *)
    rewrite (CAN 0x40000000 C2), P2. cbn [fst].
    rewrite <- (IZR_Zpower radix2 22) by lia. rewrite <- mult_IZR. apply f_equal. vm_compute. reflexivity.
  - (* DX_CORE_IN_DEFINED_SUBSET *) exact S1.
  - exact S2.
  - exact S3.
  - exact S4.
  - (* DX_POLICY_SPEC *) destruct (OUT 0 0) as [A _]; [word | core | rewrite A; reflexivity].
  - destruct (OUT 0x80000000 0) as [A _]; [word | core | rewrite A; reflexivity].
  - destruct (OUT 0x7F800000 0) as [A _]; [word | core | rewrite A; reflexivity].
  - destruct (OUT 0xFF800000 0) as [A _]; [word | core | rewrite A; reflexivity].
  - destruct (OUT 0xBF800000 0) as [A _]; [word | core | rewrite A; reflexivity].
  - destruct (OUT 0x7F800001 0) as [A _]; [word | core | rewrite A; reflexivity].
  - destruct (OUT 0x80000000 0x3F800000) as [_ B]; [word | core | rewrite B; reflexivity].
  - destruct (OUT 0xBF800000 0x3F800000) as [_ B]; [word | core | rewrite B; reflexivity].
Qed.
Print Assumptions ex_DXSQRT32.

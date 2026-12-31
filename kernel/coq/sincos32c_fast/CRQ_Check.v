(* A copy of kernel/longgate/sincos32c/CRQ_Check.v (sha256
   9484309a2e64976693fc2217114185acdd49c6bb600f7f90894be794f0f68add): only this comment is new. *)
(* CRQ_Check.v, for version 2 of the statements (folder sincos32c_clear, logical path MKF.sincos32c_clear, a
   working name): the first piece of lemma L7 of the proof plan for SINCOS32_CR. A check on whole numbers alone,
   chk, that the kernel's own number P * 2^Q lies between the two ties around one binary32 value with twice an
   allowance to spare, and its soundness: where the check says yes and the kernel's number is within the allowance
   of the true value, the true value is clear of the ties by the allowance (tie_clear). With the kernel's proved
   error bounds this turns the property CRQ_CLEAR into CRQ_CHECKS, a statement about a boolean function at every
   class, and SINCOS32_CR_of_checks : CRQ_CHECKS -> SINCOS32_CR. CRQ_CHECKS itself is NOT proved here: only a
   sample of 22 classes is computed (checks_sample), which shows the check accepts real classes, not that it
   accepts them all. The value the check names (cand) needs no proof: any pair it returns is judged by the
   comparisons.
   Ported from version 1's CRQ_Check.v (sha256 828450098d0bc8220197b0c29e7711ceea317fe7c906baa99378da9e582aa292).
   What changed: the import lines (no file of the outside reviewer: its import, which opened Z_scope and then
   R_scope beneath this file's own scopes, is replaced by those two scope lines; CRQ_Clear.v gives b2, norm32,
   tie_hi, tie_lo, tie_clear, crq_class, turn and CRQ_CLEAR); the proof of SINCOS32_CR_of_checks, which applies
   CRQ_Main.SINCOS32_CR_OF_CLEAR_proved (version 2's name of version 1's SINCOS32_CR_of_clear). Every other line
   is version 1's.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool List.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement CRQ_Format CRQ_KErr.
From MKF.sincos32c Require Import CRQ_Fold CRQ_Main.
Import ListNotations.
Local Open Scope Z_scope.
Local Open Scope R_scope.
Local Open Scope Z_scope.

(* ---- the check, on integers ---- *)

Definition norm32b (N e : Z) : bool :=
  ((8388608 <=? N) && (N <? 16777216) && (-149 <=? e) && (e <=? 104)) ||
  ((0 <? N) && (N <? 8388608) && (e =? -149)).

(* the two ties around N * 2^e, in units of 2^Q *)
Definition thi (N e Q : Z) : Z := Z.shiftl (2 * N + 1) (e - 1 - Q).
Definition tlo (N e Q : Z) : Z :=
  if andb (Z.eqb N 8388608) (Z.ltb (-149) e)
  then Z.shiftl (4 * N - 1) (e - 2 - Q) else Z.shiftl (2 * N - 1) (e - 1 - Q).

(* the binary32 value the kernel's rounding would name for P * 2^Q: mantissa and exponent *)
Definition cand (P Q : Z) : Z * Z :=
  let L := Z.log2 P in
  if L + Q >=? -126 then
    let N0 := cut P (L - 23) in
    if N0 =? 16777216 then (8388608, L - 22 + Q) else (N0, L - 23 + Q)
  else (cut P (-149 - Q), -149).

(* P * 2^Q is more than E * 2^Q inside the two ties around the named value *)
Definition chk (P Q E : Z) : bool :=
  let c := cand P Q in
  let N := fst c in
  let e := snd c in
  norm32b N e && (Q <=? e - 2) && (tlo N e Q + E <? P) && (P + E <? thi N e Q).

(* the kernel's two numbers, with twice the proved error bounds: 2 un * 2^(-96-k) and 2^14 * 2^-120 *)
Definition chk_sin (un k : Z) : bool :=
  chk (un * Z.shiftr (horner CRQ_A (kernW un k)) 24) (-96 - k) (2 * (2 * un)).
Definition chk_cos (un k : Z) : bool := chk (horner CRQ_B (kernW un k)) (-120) (2 * 16384).

Lemma norm32b_sound : forall N e : Z, norm32b N e = true -> norm32 N e.
Proof.
  intros N e. unfold norm32b, norm32.
  destruct (Z.leb_spec 8388608 N), (Z.ltb_spec N 16777216), (Z.leb_spec (-149) e), (Z.leb_spec e 104),
    (Z.ltb_spec 0 N), (Z.ltb_spec N 8388608), (Z.eqb_spec e (-149));
    cbn [andb orb]; intro Hyes; try discriminate Hyes; lia.
Qed.

Local Open Scope R_scope.

Lemma thi_real : forall N e Q : Z, (Q <= e - 1)%Z -> tie_hi N e = IZR (thi N e Q) * b2 Q.
Proof.
  intros N e Q H. unfold tie_hi, thi. rewrite Z.shiftl_mul_pow2 by lia.
  rewrite mult_IZR, IZR_pow2 by lia. rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. lia.
Qed.

Lemma tlo_real : forall N e Q : Z, (Q <= e - 2)%Z -> tie_lo N e = IZR (tlo N e Q) * b2 Q.
Proof.
  intros N e Q H. unfold tie_lo, tlo.
  destruct (andb (Z.eqb N 8388608) (Z.ltb (-149) e)); cbv beta iota; rewrite Z.shiftl_mul_pow2 by lia;
    rewrite mult_IZR, IZR_pow2 by lia; rewrite Rmult_assoc, <- bpow_plus; f_equal; f_equal; lia.
Qed.

(* ---- soundness: a yes, and the kernel's number within F * 2^Q of V, clear V by F * 2^Q ---- *)

Theorem chk_sound : forall (P Q F : Z) (V : R), chk P Q (2 * F) = true ->
  Rabs (IZR P * b2 Q - V) <= IZR F * b2 Q -> tie_clear V (IZR F * b2 Q).
Proof.
  intros P Q F V H Herr. unfold chk in H. cbv zeta in H.
  set (N := fst (cand P Q)) in *. set (e := snd (cand P Q)) in *.
  apply andb_prop in H. destruct H as [H H4]. apply andb_prop in H. destruct H as [H H3].
  apply andb_prop in H. destruct H as [H1 H2].
  apply norm32b_sound in H1. apply Z.leb_le in H2. apply Z.ltb_lt in H3. apply Z.ltb_lt in H4.
  exists N, e. split; [exact H1|].
  apply IZR_lt in H3. apply IZR_lt in H4. rewrite plus_IZR, mult_IZR in H3, H4.
  assert (Hb : 0 < b2 Q) by apply bpow_gt_0.
  apply (Rmult_lt_compat_r (b2 Q) _ _ Hb) in H3. apply (Rmult_lt_compat_r (b2 Q) _ _ Hb) in H4.
  rewrite (tlo_real N e Q ltac:(lia)), (thi_real N e Q ltac:(lia)).
  apply Rabs_le_inv in Herr. lra.
Qed.

Theorem chk_sin_sound : forall un k : Z, crq_class un k -> chk_sin un k = true ->
  tie_clear (sin (turn un k)) (IZR un * b2 (- k) * b2 (-95)).
Proof.
  intros un k Hc H.
  destruct (class_small un k Hc) as (Hk & Hun & Hcase & Hu0 & Hu8).
  pose proof (kernel_sin_err un k Hk Hun Hcase Hu8) as Herr.
  replace (IZR un * b2 (- k) * b2 (-95)) with (IZR (2 * un) * b2 (-96 - k)) in Herr |- *.
  - unfold turn. exact (chk_sound _ _ _ _ H Herr).
  - assert (E : b2 (- k) * b2 (-95) = 2 * b2 (-96 - k)).
    { rewrite <- bpow_plus. rewrite (b2_step (- k + -95)). f_equal. f_equal. lia. }
    rewrite mult_IZR. transitivity (IZR un * (b2 (- k) * b2 (-95))); [rewrite E; ring | ring].
Qed.

Theorem chk_cos_sound : forall un k : Z, crq_class un k -> chk_cos un k = true ->
  tie_clear (cos (turn un k)) (b2 (-106)).
Proof.
  intros un k Hc H.
  destruct (class_small un k Hc) as (Hk & Hun & Hcase & Hu0 & Hu8).
  pose proof (kernel_cos_err un k Hk Hun Hcase Hu8) as Herr.
  replace (b2 (-106)) with (IZR 16384 * b2 (-120)) in Herr |- *.
  - unfold turn. exact (chk_sound _ _ _ _ H Herr).
  - symmetry. exact b2_106.
Qed.

(* ---- the statement, from the check's yes at every class ---- *)

Definition CRQ_CHECKS : Prop :=
  forall un k : Z, crq_class un k -> chk_sin un k = true /\ chk_cos un k = true.

Theorem clear_of_checks : CRQ_CHECKS -> CRQ_CLEAR.
Proof.
  intros H un k Hc. destruct (H un k Hc) as [Hs Hcc].
  split; [apply chk_sin_sound | apply chk_cos_sound]; assumption.
Qed.

Theorem SINCOS32_CR_of_checks : CRQ_CHECKS -> SINCOS32_CR.
Proof. intro H. exact (SINCOS32_CR_OF_CLEAR_proved (clear_of_checks H)). Qed.

(* ---- a sample: the check says yes at 22 classes (both ends of each range of crq_class among them) ---- *)

Definition both (c : Z * Z) : bool := chk_sin (fst c) (snd c) && chk_cos (fst c) (snd c).

Lemma checks_sample :
  forallb both
    [(1, 3); (1, 26); (3, 20); (4194304, 26); (8388608, 26); (5000001, 26); (8388609, 27); (16777215, 27);
     (12345679, 38); (8400000, 47); (16000001, 60); (9999999, 87); (9999999, 88); (11111111, 128);
     (11111111, 129); (8388608, 149); (16777215, 149); (1, 149); (2, 149); (3, 149); (4194305, 149);
     (8388607, 149)]%Z = true.
Proof. vm_compute. reflexivity. Qed.

Print Assumptions SINCOS32_CR_of_checks.

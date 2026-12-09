(* CRQ_Transfer.v, for version 2 of the statements: lemma L2 of the proof plan for SINCOS32_CR, with one piece
   of L8. If the kernel's P * 2^Q and the true value V both lie strictly between the two ties around N * 2^e, then
   round32 P Q has the value N * 2^e and is nearest to V in the statement's strict sense (nearest_rounding32); the
   sign bit carries that to -V. Nothing here says that such N and e exist for an input: that is the error bound
   and the finite check CRQ_CLEAR.
   Ported from version 1's CRQ_Transfer.v (sha256
   1e362aaa7fbc572fab87cbbe1b1ff80dd2e9a98667231d2434506ac51ec0d5e1) by gen/port.py. What changed: the import
   lines; the outside reviewer's words, which are the statement's; and version 1's last lemma nearest_faithful
   (the strict nearest clause gives the reviewer's faithful rounding) is gone with its Print Assumptions line:
   version 2 has no such clause to prove. Every other line is version 1's.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement CRQ_Format CRQ_Round.
Local Open Scope Z_scope.
Local Open Scope R_scope.

(* a pattern at least as near to x as any other, x and V between the same two ties: nearest to V, strictly *)
Theorem transfer32 : forall (w N e : Z) (x V : R),
  norm32 N e -> finite_pattern32 w ->
  (forall q : Z, Rabs (value32 w - x) <= Rabs (value32 q - x)) ->
  tie_lo N e < x < tie_hi N e -> tie_lo N e < V < tie_hi N e ->
  value32 w = IZR N * b2 e /\ nearest_rounding32 w V.
Proof.
  intros w N e x V Hn Hf Hw [Hx1 Hx2] [HV1 HV2].
  assert (Hval : value32 w = IZR N * b2 e).
  { destruct (Req_dec (value32 w) (IZR N * b2 e)) as [H|H]; [exact H|]. exfalso.
    destruct (norm32_word N e Hn) as (wv & _ & Hwv).
    specialize (Hw wv). rewrite Hwv in Hw.
    assert (Hlt := clear_nearest N e 1 x w Hn (or_introl eq_refl) Hx1 Hx2).
    rewrite Rmult_1_l in Hlt. specialize (Hlt H). lra. }
  split; [exact Hval|]. split; [exact Hf|].
  intros q Hq Hne. rewrite Hval in Hne |- *.
  assert (Hlt := clear_nearest N e 1 V q Hn (or_introl eq_refl) HV1 HV2).
  rewrite Rmult_1_l in Hlt. apply Hlt. exact Hne.
Qed.

(* the same pattern with the sign bit flipped is nearest to -V *)
Lemma nearest_neg : forall (w : Z) (V : R),
  finite_pattern32 w -> nearest_rounding32 w V -> nearest_rounding32 (flip32 w) (- V).
Proof.
  intros w V Hf [_ Hn].
  destruct (flip32_value w Hf) as [Hf' Hv'].
  split; [exact Hf'|].
  intros q Hq Hne. rewrite Hv' in Hne |- *.
  destruct (flip32_value q Hq) as [Hfq Hvq].
  assert (Hne' : value32 (flip32 q) <> value32 w).
  { rewrite Hvq. intro Heq. apply Hne. lra. }
  specialize (Hn (flip32 q) Hfq Hne'). rewrite Hvq in Hn.
  replace (- value32 w - - V) with (- (value32 w - V)) by ring.
  replace (value32 q - - V) with (- (- value32 q - V)) by ring.
  rewrite !Rabs_Ropp. exact Hn.
Qed.

Lemma signbit_flip : forall (w : Z) (b : bool), finite_pattern32 w -> Z.testbit w 31 = false ->
  (w + signbit b)%Z = if b then flip32 w else w.
Proof.
  intros w b [[H0 H1] _] Ht.
  rewrite testbit31 in Ht by lia. apply Z.leb_gt in Ht.
  unfold signbit, flip32. destruct b; [|lia].
  destruct (Z.ltb_spec w 2147483648); lia.
Qed.

(* L1 and L2 together, as the kernel uses round32: magnitude, then the sign bit *)
Theorem round32_transfer : forall (P Q N e : Z) (V : R) (b : bool),
  (0 < P)%Z ->
  ((24 <= Z.log2 P)%Z /\ (-126 <= Z.log2 P + Q <= 126)%Z) \/
  ((Z.log2 P + Q < -126)%Z /\ (Q <= -150)%Z) ->
  norm32 N e ->
  tie_lo N e < IZR P * b2 Q < tie_hi N e -> tie_lo N e < V < tie_hi N e ->
  nearest_rounding32 (round32 P Q + signbit b) (if b then - V else V).
Proof.
  intros P Q N e V b HP Hcase Hn Hx HV.
  destruct (round32_nearest P Q HP Hcase) as (Hf & Hs & Hw).
  destruct (transfer32 (round32 P Q) N e (IZR P * b2 Q) V Hn Hf Hw Hx HV) as [_ Hnear].
  rewrite (signbit_flip (round32 P Q) b Hf Hs).
  destruct b; [apply nearest_neg; assumption | exact Hnear].
Qed.

Print Assumptions clear_nearest.
Print Assumptions round32_nearest.
Print Assumptions round32_transfer.

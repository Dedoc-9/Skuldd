(* SFC_Round.v: the pattern of a number, read again, is that number: dec (enc f) = f in every format within the limits.
   For SFC_Statement.v (the owner's sha256 f37c57ee...). Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6),
   2026-12-23. *)
From Coq Require Import ZArith List Bool Lia Reals SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Fin SFA_Unp SFA_Flocq.
From MKF.sf64 Require Import SFS_Norm.
Open Scope Z_scope.

(* the three fields of a pattern that is put together from three *)
Lemma three (w eb fb : Z) (L : limits w eb fb) (s : bool) (e f : Z) : 0 <= e < 2 ^ eb -> 0 <= f < 2 ^ fb -> let x :=
  (SFA_Flocq.sgp eb fb) s + e * 2 ^ fb + f in
  sb eb fb x = s /\ exf eb fb x = e /\ frf fb x = f.
Proof.
  intros He Hf x. destruct (facts w eb fb L) as (Feb & Few & Ffb & _).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb ltac:(lia)) as PE.
  assert (D : 2 ^ (eb + fb) = 2 ^ eb * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring).
  assert (X : x = (if s then 1 else 0) * 2 ^ (eb + fb) + e * 2 ^ fb + f) by (unfold x, SFA_Flocq.sgp; destruct s; ring).
  assert (Q : x / 2 ^ fb = (if s then 1 else 0) * 2 ^ eb + e).
  { symmetry. apply (Z.div_unique _ _ _ f); [left; exact Hf |]. rewrite X, D. ring. }
  split; [| split].
  - unfold sb, sgf. assert (T : x / 2 ^ (eb + fb) = if s then 1 else 0).
    { symmetry. apply (Z.div_unique _ _ _ (e * 2 ^ fb + f)); [left; rewrite D; apply digits; assumption |]. rewrite X.
      ring. }
    rewrite T. destruct s; reflexivity.
  - unfold exf. rewrite Q. symmetry. apply (Z.mod_unique _ _ (if s then 1 else 0)); [left; exact He | ring].
  - unfold frf. symmetry. apply (Z.mod_unique _ _ ((if s then 1 else 0) * 2 ^ eb + e)); [left; exact Hf |]. rewrite X,
      D. ring.
Qed.

Theorem dec_enc (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (f :
  (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) : dec eb fb Hfb Heb Hmax (enc eb fb f) = f.
Proof.
  apply BinarySingleNaN.B2SF_inj. rewrite (dec_sf w eb fb L Hfb Heb Hmax) by exact (enc_range w eb fb L Hfb Heb Hmax f).
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb ltac:(lia)) as PE. assert (E2 : 2 < 2 ^ eb) by lia.
  destruct f as [s | s | | s m e H].
  - unfold enc. rewrite (join_eq w eb fb L Hfb Heb). destruct (three w eb fb L s 0 0 ltac:(lia) ltac:(lia)) as (S1 & S2
      & S3). cbv zeta in S1, S2, S3.
    rewrite S1, S2, S3. rewrite (proj2 (Z.eqb_neq 0 (2 ^ eb - 1))) by lia. reflexivity.
  - unfold enc. rewrite (join_eq w eb fb L Hfb Heb). destruct (three w eb fb L s (2 ^ eb - 1) 0 ltac:(lia) ltac:(lia))
      as (S1 & S2 & S3).
    cbv zeta in S1, S2, S3. rewrite S1, S2, S3, Z.eqb_refl. reflexivity.
  - unfold enc. rewrite (join_eq w eb fb L Hfb Heb). pose proof (pow_pos (fb - 1) ltac:(lia)) as P1.
    assert (P2 : 2 ^ (fb - 1) < 2 ^ fb) by (apply Z.pow_lt_mono_r; lia).
    destruct (three w eb fb L false (2 ^ eb - 1) (2 ^ (fb - 1)) ltac:(lia) ltac:(lia)) as (S1 & S2 & S3).
    cbv zeta in S1, S2, S3. rewrite S1, S2, S3, Z.eqb_refl. rewrite (proj2 (Z.eqb_neq (2 ^ (fb - 1)) 0)) by lia.
      reflexivity.
  - rewrite (enc_finite w eb fb L Hfb Heb). destruct (fields w eb fb L Heb m e H) as (E & M & C).
    assert (D : 2 ^ (fb + 1) = 2 * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring).
    destruct (Z_lt_le_dec (Z.pos m) (2 ^ fb)) as [Q | Q].
    + assert (E0 : e = (SFA_Flocq.EMN eb fb)) by (destruct C as [C | C]; [exact C | lia]).
      replace ((SFA_Flocq.sgp eb fb) s + (e - (SFA_Flocq.EMN eb fb)) * 2 ^ fb + Z.pos m) with ((SFA_Flocq.sgp eb fb) s +
        0 * 2 ^ fb + Z.pos m) by (rewrite E0; ring).
      destruct (three w eb fb L s 0 (Z.pos m) ltac:(lia) ltac:(lia)) as (S1 & S2 & S3). cbv zeta in S1, S2, S3. rewrite
        S1, S2, S3.
      rewrite (proj2 (Z.eqb_neq 0 (2 ^ eb - 1))) by lia. cbn [Z.eqb Z.to_pos BinarySingleNaN.B2SF]. rewrite E0.
        reflexivity.
    + replace ((SFA_Flocq.sgp eb fb) s + (e - (SFA_Flocq.EMN eb fb)) * 2 ^ fb + Z.pos m) with ((SFA_Flocq.sgp eb fb) s +
        (e - (SFA_Flocq.EMN eb fb) + 1) * 2 ^ fb + (Z.pos m - 2 ^ fb)) by ring.
      assert (E1 : 1 <= e - (SFA_Flocq.EMN eb fb) + 1 <= 2 ^ eb - 2) by (unfold SFA_Flocq.EMN in *; lia).
      destruct (three w eb fb L s (e - (SFA_Flocq.EMN eb fb) + 1) (Z.pos m - 2 ^ fb) ltac:(lia) ltac:(lia)) as (S1 & S2
        & S3). cbv zeta in S1, S2, S3.
      rewrite S1, S2, S3. rewrite (proj2 (Z.eqb_neq _ (2 ^ eb - 1))) by lia. rewrite (proj2 (Z.eqb_neq _ 0)) by lia.
      replace (2 ^ fb + (Z.pos m - 2 ^ fb)) with (Z.pos m) by ring. cbn [Z.to_pos BinarySingleNaN.B2SF]. f_equal. ring.
Qed.

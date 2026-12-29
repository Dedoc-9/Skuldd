(* SFQ_Out.v: the way out of both loops. A pair that holds q steps of 2^m, with the rest only marked in the last bit,
    goes
   through the core; the answer is the pattern of the rounded true number. For SFQ_Statement.v (the owner's sha256
   8f4d0dd4...). Ruling PO-3 (a). About the model and not about the C text. Scratch, private; the lead (Claude Opus
     5.6),
   2026-12-23. *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFP_Proof SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq SFA_Main.
From MKF.sf64 Require Import SFR_Real SFR_Two.
From MKF.sf64 Require Import SFQ_Model.
From MKF.sf64 Require Import SFQ_Steps.
Open Scope Z_scope.

(* the mark of what is left *)
Lemma stick_mark (w eb fb : Z) (L : limits w eb fb) (lo sh sl : Z) : word w sh -> word w sl ->
  stick fair_q lo sh sl = Z.lor lo (b2z (negb (val w (sh, sl) =? 0))).
Proof.
  intros H1 H2. destruct (facts w eb fb L) as (Feb & Few & Ffb & _). unfold stick, fair_q. cbn [rem_off].
  rewrite lor_zero, <- (val_zero w) by (assumption || lia). reflexivity.
Qed.

Lemma mark_out (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g : cfg)
  (G : fair w g) (z : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (sg : bool) (s xe hi lo q m : Z) (t :
  bool) (y : R) :
  s = bit sg -> 0 <= xe -> word w hi -> word w lo -> 1 <= m <= 2 * w - 2 - fb -> val w (hi, lo) = q * 2 ^ m ->
  2 ^ (2 * w - 1) <= val w (hi, lo) ->
  (IZR (q * 2 ^ m) * bpow radix2 (xe - BASE w) <= y < IZR ((q + 1) * 2 ^ m) * bpow radix2 (xe - BASE w))%R ->
  (t = false <-> y = (IZR (q * 2 ^ m) * bpow radix2 (xe - BASE w))%R) -> result eb fb z sg y ->
  let r := fst (round_pack g w eb fb s xe hi (Z.lor lo (b2z t))) in pair w r /\ val w r = (enc eb fb) z.
Proof.
  intros Es Hxe Hh Hl Hm V T Y Yt HR. destruct (facts w eb fb L) as (Feb & Few & Ffb & _).
  assert (EV : lo mod 2 = 0) by (rewrite <- (low_of w ltac:(lia) hi lo Hh Hl), V; apply even_low; lia).
  destruct (add_last w ltac:(lia) lo (b2z t) Hl EV (b2z_01 t)) as [OR OW]. rewrite OR.
  assert (E2 : val w (hi, lo + b2z t) = q * 2 ^ m + b2z t) by (rewrite <- V; unfold val; cbn [fst snd]; ring).
  pose proof (b2z_01 t) as B.
  apply (core_right w eb fb L Hfb Heb Hmax g G z sg s y m); try assumption; [lia | rewrite E2; lia |].
  rewrite E2. apply rsits_rest; [lia | exact Y | exact Yt].
Qed.

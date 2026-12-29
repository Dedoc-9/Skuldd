(* SFR_Two.v: what the steps with two operands share: the patterns of zero, infinity and NaN, the sign of a product, and
   the size of a finite operand. Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. About the
   model and not about the C text. *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq SFA_Main.
From MKF.sf64 Require Import SFS_Vals SFS_Conv SFS_Norm.
From MKF.sf64 Require Import SFR_Real.
Open Scope Z_scope.

Definition bit (b : bool) : Z := if b then 1 else 0.

Lemma bit_xor (a b : bool) : Z.lxor (bit a) (bit b) = bit (xorb a b).
Proof. destruct a, b; reflexivity. Qed.

Lemma zero_pat (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (b : bool) : let r := fst (pack_zero w
  eb fb (bit b)) in
  pair w r /\ val w r = (enc eb fb) (BinarySingleNaN.B754_zero b).
Proof.
  intro r. assert (S1 : 0 <= bit b <= 1) by (destruct b; cbn [bit]; lia).
  split; [apply (pack_zero_pair w eb fb L); exact S1 |]. unfold r. rewrite (pack_zero_val w eb fb L) by exact S1.
  unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). unfold sgp. destruct b; cbn [bit]; ring.
Qed.

Lemma inf_pat (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (b : bool) : let r := fst (pack_inf w eb
  fb (bit b)) in
  pair w r /\ val w r = (enc eb fb) (BinarySingleNaN.B754_infinity b).
Proof.
  intro r. assert (S1 : 0 <= bit b <= 1) by (destruct b; cbn [bit]; lia).
  split; [apply (pack_inf_pair w eb fb L); exact S1 |]. unfold r. rewrite (pack_inf_val w eb fb L) by exact S1.
  unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). unfold sgp, inf_mag. destruct b; cbn [bit]; ring.
Qed.

Lemma nan_pat (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) : let r := fst (pack_qnan w eb fb) in
  pair w r /\ val w r = (enc eb fb) BinarySingleNaN.B754_nan.
Proof.
  intro r. split; [apply (pack_qnan_pair w eb fb L) |]. unfold r. rewrite (pack_qnan_val w eb fb L).
  unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). unfold sgp, inf_mag. ring.
Qed.

(* the size of a finite pattern, by its unpacked words *)
Lemma operand (w eb fb : Z) (L : limits w eb fb) (g : cfg) (G : fair w g) (x : Z) : pattern eb fb x -> let u := fst
  (unpack g w eb fb (x / 2 ^ w) (x mod 2 ^ w)) in
  u_k u = KFin -> 0 < mag eb fb x -> finite_as w eb fb u (mag eb fb x) ->
  (IZR (mag eb fb x) * bpow radix2 (SFA_Flocq.EMN eb fb) = IZR (val w (u_hi u, u_lo u)) * bpow radix2 (u_xe u - BASE
    w))%R
  /\ 16388 - 2 * (2 ^ (eb - 1)) <= u_xe u <= 16383 + (2 ^ (eb - 1))
  /\ word w (u_hi u) /\ word w (u_lo u) /\ 2 ^ (2 * w - 1) <= val w (u_hi u, u_lo u) < 2 ^ (2 * w).
Proof.
  intros Hx u Ku Pm Fu. destruct (unpack_val w eb fb L g G x Hx) as [_ K]. fold u in K.
  destruct (Z.eqb_spec (exf eb fb x) (2 ^ eb - 1)) as [E | E].
  - rewrite K in Ku. destruct (frf fb x =? 0); discriminate Ku.
  - pose proof (mag_top w eb fb L x Hx E) as T.
    destruct (unpacked w eb fb L u (mag eb fb x) Pm T Fu) as [A C]. split; [exact A |]. split; [exact C |].
    destruct Fu as (W1 & W2 & V1 & _). split; [exact W1 |]. split; [exact W2 |]. split; [exact V1 |].
    destruct (facts w eb fb L) as (Feb & Few & _). apply pair_val; [lia | split; assumption].
Qed.

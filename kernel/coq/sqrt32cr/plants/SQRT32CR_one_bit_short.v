(* The proof of SQRT32_CR (SQRT32CR_Statement.v), by Flocq's double rounding theorem for the square root
   (Flocq.Prop.Double_rounding, round_round_sqrt_FLT). For formats FLT(emin, p) and FLT(emin', p') with p > 0 and
   p' > 0, it asks emin <= 0, 2p + 2 <= p', and emin' <= emin - p - 2 or 2 emin' <= emin - 4p - 2; then, for a number
   x of FLT(emin, p) and any tie-breaking rule of each rounding, sqrt x rounded to nearest in FLT(emin', p') and then
   to nearest in FLT(emin, p) is sqrt x rounded to nearest in FLT(emin, p). Here p = 24, emin = -149, p' = 53 and
   emin' = -1074 (53 >= 50, -1074 <= -175). T32 (p32) says narrow is that second rounding on every binary64 value. *)
From Coq Require Import Reals ZArith Lia.
From Flocq Require Import Core Double_rounding.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement T32.
From MKF.sqrt32cr Require Import SQRT32CR_Statement.
Open Scope R_scope.

#[local] Instance s24 : Prec_gt_0 24 := ltac:(unfold Prec_gt_0; lia).
#[local] Instance s53 : Prec_gt_0 53 := ltac:(unfold Prec_gt_0; lia). #[local] Instance s49 : Prec_gt_0 49 := ltac:(unfold Prec_gt_0; lia).

(* rounding the square root of a binary32 value to binary64 first does not change its nearest binary32 value *)
Lemma sqrt_double_rounding (x : R) : format32 x -> RN32 (round radix2 (FLT_exp (-1074) 49) ZnearestE (sqrt x)) = RN32 (sqrt x).
Proof.
  intros Fx.
  pose proof (round_round_sqrt_FLT radix2 (-149) 24 (-1074) 49) as P. unfold round_round_eq in P.
  apply P; first [ exact (FLT_format_generic radix2 (-149) 24 x Fx)
                 | left; lia
                 | lia
                 | (unfold Prec_gt_0; reflexivity) ].
Qed.

Theorem sqrt32_cr : SQRT32_CR.
Proof.
  intros x Fx _. unfold g_sqrt32.
  assert (F64 : format64 (RN64 (sqrt x))) by (apply generic_format_round; auto with typeclass_instances).
  rewrite (T32_proof (RN64 (sqrt x)) F64). exact (sqrt_double_rounding x Fx).
Qed.

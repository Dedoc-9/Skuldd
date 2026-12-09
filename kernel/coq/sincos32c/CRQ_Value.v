(* CRQ_Value.v: the proof of CRQ_VALUE_FLOCQ (stated in CRQ_Value_Statement.v, which this file does not change).
   Written by the assistant, 2026-11-29 (UTC). Flocq and the standard library only; every lemma ends with Qed and
   nothing is assumed.

   WHAT IS PROVED. CRQ_VALUE_FLOCQ_proved: at every finite pattern p, value32 p (version 2's reading of a pattern,
   SINCOS32_CR_Statement.v) is the real number Flocq's Binary.B2R, at precision 24 and exponent bound 128, gives the
   float that Flocq's Bits.b32_of_bits decodes from p.

   HOW. Section 1 is a copy of the lemmas of the tier's bits32 folder (its file Bits32Dec.v) that say how Flocq
   decodes a pattern from its three fields. Each copy is marked with the lemma of Bits32Dec.v it repeats. The
   names carry the prefix cv_, and where Bits32Dec.v reads the bits32 statement's words split32, dec32 and val32
   the copy has what those words stand for (Bits.split_bits 23 8, Bits.b32_of_bits and Binary.B2R at 24 and 128):
   this folder does not depend on the bits32 folder. Section 2 is this file's own: the three fields Flocq splits a
   pattern into are version 2's negative32, trailing32 and biased32, the mantissa and the exponent of section 1
   are version 2's mant32 and expo32, and the theorem.

   WHAT IS NOT PROVED. What CRQ_Value_Statement.v lists under WHAT IS NOT STATED: nothing at a pattern that is not
   finite, nothing at an integer outside [0, 2^32), nothing about the sign bit, the infinities or the NaNs, nothing
   about the kernel crq. *)
From Coq Require Import ZArith Reals Lia.
From Flocq Require Import Core.
From Flocq Require Binary Bits.
From MKF.sincos32c Require Import SINCOS32_CR_Statement CRQ_Value_Statement.
Local Open Scope Z_scope.

(* 1. Copies from Bits32Dec.v of the tier's bits32 folder. *)

(* cv_p8 repeats b32_p8 of Bits32Dec.v *)
Lemma cv_p8 : 2 ^ 8 = 256. Proof. reflexivity. Qed.
(* cv_p23 repeats b32_p23 of Bits32Dec.v *)
Lemma cv_p23 : 2 ^ 23 = 8388608. Proof. reflexivity. Qed.

(* cv_zeqb_false repeats b32_zeqb_false of Bits32Dec.v *)
Lemma cv_zeqb_false (x y : Z) : x <> y -> Zeq_bool x y = false.
Proof.
  intros H. unfold Zeq_bool. destruct (Z.compare_spec x y); [contradiction | reflexivity | reflexivity].
Qed.

(* cv_bfa repeats the definition bfa of Bits32Dec.v: Flocq's decoding of a pattern, before its validity proof *)
Definition cv_bfa (u : Z) : Binary.full_float := Bits.binary_float_of_bits_aux 23 8 u.

(* cv_dec_body repeats the definition dec_body of Bits32Dec.v: Bits.binary_float_of_bits_aux 23 8 written with the
   fields given (emin of binary32 is -149) *)
Definition cv_dec_body (s : bool) (mf ef : Z) : Binary.full_float :=
  if Zeq_bool ef 0 then
    match mf with
    | Z0 => Binary.F754_zero s
    | Zpos px => Binary.F754_finite s px (-149)
    | Zneg _ => Binary.F754_nan false xH
    end
  else if Zeq_bool ef 255 then
    match mf with
    | Z0 => Binary.F754_infinity s
    | Zpos plx => Binary.F754_nan s plx
    | Zneg _ => Binary.F754_nan false xH
    end
  else
    match (mf + 2 ^ 23)%Z with
    | Zpos px => Binary.F754_finite s px (ef + -149 - 1)
    | _ => Binary.F754_nan false xH
    end.

(* cv_mant repeats the definition mant of Bits32Dec.v *)
Definition cv_mant (mf ef : Z) : Z := if ef =? 0 then mf else mf + 2 ^ 23.

(* cv_split_info repeats b32_split_info of Bits32Dec.v, with Bits.split_bits 23 8 where that lemma has split32 *)
Lemma cv_split_info (u : Z) (s : bool) (mf ef : Z) : Bits.split_bits 23 8 u = (s, mf, ef) ->
  0 <= mf < 2 ^ 23 /\ 0 <= ef < 2 ^ 8 /\ cv_bfa u = cv_dec_body s mf ef.
Proof.
  intros E.
  assert (Hm : mf = u mod 2 ^ 23).
  { change (snd (fst (s, mf, ef)) = u mod 2 ^ 23). rewrite <- E. reflexivity. }
  assert (He : ef = (u / 2 ^ 23) mod 2 ^ 8).
  { change (snd (s, mf, ef) = (u / 2 ^ 23) mod 2 ^ 8). rewrite <- E. reflexivity. }
  split; [| split].
  - rewrite Hm. apply Z.mod_pos_bound. rewrite cv_p23. lia.
  - rewrite He. apply Z.mod_pos_bound. rewrite cv_p8. lia.
  - unfold cv_bfa, Bits.binary_float_of_bits_aux. cbv beta.
    rewrite E. reflexivity.
Qed.

(* cv_dec_FF repeats b32_dec_FF of Bits32Dec.v, with Bits.b32_of_bits where that lemma has dec32 *)
Lemma cv_dec_FF (u : Z) : exists H, Bits.b32_of_bits u = @Binary.FF2B 24 128 (cv_bfa u) H.
Proof.
  eexists. reflexivity.
Qed.

(* cv_val repeats b32_val of Bits32Dec.v, with Binary.B2R at 24 and 128 where that lemma has val32 *)
Lemma cv_val (u : Z) : @Binary.B2R 24 128 (Bits.b32_of_bits u) = Binary.FF2R radix2 (cv_bfa u).
Proof.
  destruct (cv_dec_FF u) as [P E]. rewrite E. clear E. revert P.
  destruct (cv_bfa u); intros P; reflexivity.
Qed.

(* cv_dec_fin repeats b32_dec_fin of Bits32Dec.v *)
Lemma cv_dec_fin (s : bool) (mf ef : Z) : 0 <= mf < 2 ^ 23 -> 0 <= ef < 255 ->
  Binary.is_finite_FF (cv_dec_body s mf ef) = true /\ Binary.is_nan_FF (cv_dec_body s mf ef) = false /\
  Binary.sign_FF (cv_dec_body s mf ef) = s /\
  Binary.FF2R radix2 (cv_dec_body s mf ef) =
    (IZR (cond_Zopp s (cv_mant mf ef)) * bpow radix2 (Z.max ef 1 - 150))%R.
Proof.
  intros Hm He. unfold cv_dec_body.
  destruct (Z.eq_dec ef 0) as [E0 | E0].
  - subst ef. destruct mf as [| p | p].
    + refine (conj eq_refl (conj eq_refl (conj eq_refl _))).
      replace (cond_Zopp s (cv_mant 0 0)) with 0 by (destruct s; reflexivity).
      transitivity 0%R; [reflexivity | ring].
    + refine (conj eq_refl (conj eq_refl (conj eq_refl _))). reflexivity.
    + exfalso. lia.
  - rewrite (cv_zeqb_false ef 0 E0). rewrite (cv_zeqb_false ef 255) by lia.
    unfold cv_mant. rewrite (proj2 (Z.eqb_neq ef 0) E0).
    destruct (mf + 2 ^ 23) as [| p | p] eqn:Ep.
    + exfalso. rewrite cv_p23 in Ep. lia.
    + refine (conj eq_refl (conj eq_refl (conj eq_refl _))).
      rewrite Z.max_l by lia.
      replace (ef + -149 - 1) with (ef - 150) by ring. reflexivity.
    + exfalso. rewrite cv_p23 in Ep. lia.
Qed.

(* 2. Version 2's words for a pattern are the fields, the mantissa and the exponent of section 1. *)

(* cv_sign: on a pattern, bit 31 is set exactly from 2^31 on, which is how Flocq reads the sign *)
Lemma cv_sign (p : Z) : pattern32 p -> negative32 p = (2147483648 <=? p).
Proof.
  unfold pattern32, negative32. intros H.
  rewrite Z.testbit_odd, Z.shiftr_div_pow2 by lia.
  change (2 ^ 31) with 2147483648.
  destruct (Z.leb_spec 2147483648 p) as [L | L].
  - replace (p / 2147483648) with 1; [reflexivity |].
    apply (Z.div_unique_pos p 2147483648 1 (p - 2147483648)); lia.
  - rewrite (Z.div_small p 2147483648) by lia. reflexivity.
Qed.

(* cv_fields: the three fields Flocq splits a pattern into are version 2's sign bit, trailing field and biased
   exponent *)
Lemma cv_fields (p : Z) : pattern32 p -> Bits.split_bits 23 8 p = (negative32 p, trailing32 p, biased32 p).
Proof.
  intros Hp. rewrite (cv_sign p Hp). unfold trailing32, biased32, Bits.split_bits. reflexivity.
Qed.

(* cv_mant_eq: version 2's mantissa is the mantissa of section 1 *)
Lemma cv_mant_eq (p : Z) : mant32 p = cv_mant (trailing32 p) (biased32 p).
Proof.
  unfold mant32, cv_mant. rewrite cv_p23. reflexivity.
Qed.

(* cv_expo: version 2's exponent is the exponent of cv_dec_fin. Both of its cases are closed by lia, so a changed
   number in expo32 is refused here by lia and not by a conversion that has to fail *)
Lemma cv_expo (p : Z) : 0 <= biased32 p -> expo32 p = Z.max (biased32 p) 1 - 150.
Proof.
  intros H. unfold expo32.
  destruct (Z.eqb_spec (biased32 p) 0) as [Ez | Nz]; cbv iota; lia.
Qed.

(* cv_cond: the sign as a factor -1 or 1 is the sign Flocq puts on the mantissa *)
Lemma cv_cond (s : bool) (m : Z) (x : R) :
  ((if s then -1 else 1) * (IZR m * x) = IZR (cond_Zopp s m) * x)%R.
Proof.
  destruct s; cbn [cond_Zopp]; [rewrite opp_IZR |]; ring.
Qed.

(* The theorem: the statement of CRQ_Value_Statement.v, by its own name. *)
Theorem CRQ_VALUE_FLOCQ_proved : CRQ_VALUE_FLOCQ.
Proof.
  unfold CRQ_VALUE_FLOCQ. intros p [Hp Hf].
  destruct (cv_split_info p _ _ _ (cv_fields p Hp)) as (Hm & He & Hb).
  assert (Hlt : 0 <= biased32 p < 255) by (rewrite cv_p8 in He; lia).
  destruct (cv_dec_fin (negative32 p) (trailing32 p) (biased32 p) Hm Hlt) as (_ & _ & _ & V).
  rewrite cv_val, Hb, V.
  unfold value32. rewrite (cv_mant_eq p), (cv_expo p (proj1 Hlt)).
  apply cv_cond.
Qed.

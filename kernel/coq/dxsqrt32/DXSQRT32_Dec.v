(* DXSQRT32_Dec.v, the marked copy. Part of the proof only once the owner's sha256 of
   DXSQRT32_Statement.v is recorded (R1). Under the owner's ruling DX-2 (a), the DirectX proofs carry their own copy
   of the binary32 decoding lemmas they need, each marked with the lemma of bits32/Bits32Dec.v it repeats, so that
   dxsqrt32's gate depends on f32 only. Written by the assistant, 2026-11-29 (UTC). The first draft
   is kept outside this tree; this one drops its one new
   lemma and its import of the DirectX statement (the review of 2026-11-29: a new lemma about the statement's dx_val,
   written before the owner's hash, is proof work on the statement, which R1 does not allow yet).

   WHAT IS COPIED, and from where (Skuldd's checkout at ebea7372):
     kernel/coq/bits32/BITS32_Statement.v   c3e65cb7285ddf438145e6fc7284e7749013472b3d4b06f8fc211d345b043e53
       lines 87-90: split32, join32, dec32, val32 (four definitions, renamed dxd_...). The ruling's words name the
       lemmas of Bits32Dec.v; these four definitions of bits32's statement are copied too, because those lemmas are
       stated with them. That is an addition to the ruling's words, put to the owner with the push's sheet.
     kernel/coq/bits32/Bits32Dec.v          see the mark before each lemma; its sha256 is in the check script's
       console, which compares every copied sentence with its source, token for token, after the renaming below.
   The renaming, and nothing else: the prefix b32_ becomes dxd_; bfa, dec_body, mant, split32, join32, dec32 and
   val32 become dxd_bfa, dxd_dec_body, dxd_mant, dxd_split32, dxd_join32, dxd_dec32 and dxd_val32. The imports are
   Bits32Dec.v's, without its last line (bits32's statement): this file reads no MKF library at all.

   WHY THESE. The proof plan's lemmas VAL_IN (the value of a core pattern) and VAL_OUT (the value of the result
   pattern E * 2^23 + Q) read a pattern through its fields: dxd_split_info gives the fields and Flocq's decoding
   over them, dxd_val turns val32 of dec32 into FF2R of that decoding, dxd_dec_fin gives the value of a finite
   decoding as a signed integer times a power of two, and dxd_bfa_join with dxd_join_range go back from fields to a
   pattern. The link to the statement's dx_val (dx_val u is dxd_val32 (dxd_dec32 u), by unfolding) is written after
   the owner's hash, as the first lemma of the proof file that uses it. Not copied: the lemmas of bits32 about signs,
   NaNs, infinities, encodings of whole numbers and the floor and ceiling (the DirectX statement does not read them).

   WHAT THIS FILE DOES NOT DO. It states nothing of the DirectX kernels and proves nothing about
   DXSQRT32_Statement.v. That the copied proofs still go through outside bits32 is NOT MEASURED until it is
   compiled, after the owner's hash. *)
From Coq Require Import ZArith Reals Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From Flocq Require Binary Bits.
Open Scope Z_scope.

(* repeats BITS32_Statement.v lines 87-90: split32, join32, dec32, val32 *)
Definition dxd_split32 (u : Z) : bool * Z * Z := Bits.split_bits 23 8 u.
Definition dxd_join32 (s : bool) (m e : Z) : Z := Bits.join_bits 23 8 s m e.
Definition dxd_dec32 (u : Z) : Bits.binary32 := Bits.b32_of_bits u.
Definition dxd_val32 (v : Bits.binary32) : R := @Binary.B2R 24 128 v.

(* repeats Bits32Dec.v: b32_p8 *)
Lemma dxd_p8 : 2 ^ 8 = 256. Proof. reflexivity. Qed.
(* repeats Bits32Dec.v: b32_p23 *)
Lemma dxd_p23 : 2 ^ 23 = 8388608. Proof. reflexivity. Qed.

(* repeats Bits32Dec.v: b32_zeqb_false *)
Lemma dxd_zeqb_false (x y : Z) : x <> y -> Zeq_bool x y = false.
Proof.
  intros H. unfold Zeq_bool. destruct (Z.compare_spec x y); [contradiction | reflexivity | reflexivity].
Qed.

(* repeats Bits32Dec.v: bfa *)
Definition dxd_bfa (u : Z) : Binary.full_float := Bits.binary_float_of_bits_aux 23 8 u.

(* repeats Bits32Dec.v: dec_body *)
Definition dxd_dec_body (s : bool) (mf ef : Z) : Binary.full_float :=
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

(* repeats Bits32Dec.v: mant *)
Definition dxd_mant (mf ef : Z) : Z := if ef =? 0 then mf else mf + 2 ^ 23.

(* repeats Bits32Dec.v: b32_split_info *)
Lemma dxd_split_info (u : Z) (s : bool) (mf ef : Z) : dxd_split32 u = (s, mf, ef) ->
  0 <= mf < 2 ^ 23 /\ 0 <= ef < 2 ^ 8 /\ dxd_bfa u = dxd_dec_body s mf ef.
Proof.
  intros E.
  assert (Hm : mf = u mod 2 ^ 23).
  { change (snd (fst (s, mf, ef)) = u mod 2 ^ 23). rewrite <- E. reflexivity. }
  assert (He : ef = (u / 2 ^ 23) mod 2 ^ 8).
  { change (snd (s, mf, ef) = (u / 2 ^ 23) mod 2 ^ 8). rewrite <- E. reflexivity. }
  split; [| split].
  - rewrite Hm. apply Z.mod_pos_bound. rewrite dxd_p23. lia.
  - rewrite He. apply Z.mod_pos_bound. rewrite dxd_p8. lia.
  - unfold dxd_split32 in E. unfold dxd_bfa, Bits.binary_float_of_bits_aux. cbv beta.
    rewrite E. reflexivity.
Qed.

(* repeats Bits32Dec.v: b32_dec_FF *)
Lemma dxd_dec_FF (u : Z) : exists H, dxd_dec32 u = @Binary.FF2B 24 128 (dxd_bfa u) H.
Proof.
  eexists. reflexivity.
Qed.

(* repeats Bits32Dec.v: b32_val *)
Lemma dxd_val (u : Z) : dxd_val32 (dxd_dec32 u) = Binary.FF2R radix2 (dxd_bfa u).
Proof.
  destruct (dxd_dec_FF u) as [P E]. rewrite E. clear E. revert P.
  destruct (dxd_bfa u); intros P; reflexivity.
Qed.

(* repeats Bits32Dec.v: b32_dec_fin *)
Lemma dxd_dec_fin (s : bool) (mf ef : Z) : 0 <= mf < 2 ^ 23 -> 0 <= ef < 255 ->
  Binary.is_finite_FF (dxd_dec_body s mf ef) = true /\ Binary.is_nan_FF (dxd_dec_body s mf ef) = false /\
  Binary.sign_FF (dxd_dec_body s mf ef) = s /\
  Binary.FF2R radix2 (dxd_dec_body s mf ef) = (IZR (cond_Zopp s (dxd_mant mf ef)) * bpow radix2 (Z.max ef 1 - 150))%R.
Proof.
  intros Hm He. unfold dxd_dec_body.
  destruct (Z.eq_dec ef 0) as [E0 | E0].
  - subst ef. destruct mf as [| p | p].
    + refine (conj eq_refl (conj eq_refl (conj eq_refl _))).
      replace (cond_Zopp s (dxd_mant 0 0)) with 0 by (destruct s; reflexivity).
      transitivity 0%R; [reflexivity | ring].
    + refine (conj eq_refl (conj eq_refl (conj eq_refl _))). reflexivity.
    + exfalso. lia.
  - rewrite (dxd_zeqb_false ef 0 E0). rewrite (dxd_zeqb_false ef 255) by lia.
    unfold dxd_mant. rewrite (proj2 (Z.eqb_neq ef 0) E0).
    destruct (mf + 2 ^ 23) as [| p | p] eqn:Ep.
    + exfalso. rewrite dxd_p23 in Ep. lia.
    + refine (conj eq_refl (conj eq_refl (conj eq_refl _))).
      rewrite Z.max_l by lia.
      replace (ef + -149 - 1) with (ef - 150) by ring. reflexivity.
    + exfalso. rewrite dxd_p23 in Ep. lia.
Qed.

(* repeats Bits32Dec.v: b32_bfa_join *)
Lemma dxd_bfa_join (s : bool) (m e : Z) : 0 <= m < 2 ^ 23 -> 0 <= e < 2 ^ 8 ->
  dxd_bfa (dxd_join32 s m e) = dxd_dec_body s m e.
Proof.
  intros Hm He.
  assert (E : dxd_split32 (dxd_join32 s m e) = (s, m, e)) by exact (Bits.split_join_bits 23 8 s m e Hm He).
  destruct (dxd_split_info _ _ _ _ E) as (_ & _ & H). exact H.
Qed.

(* repeats Bits32Dec.v: b32_join_range *)
Lemma dxd_join_range (s : bool) (m e : Z) : 0 <= m < 2 ^ 23 -> 0 <= e < 2 ^ 8 -> 0 <= dxd_join32 s m e < 2 ^ 32.
Proof. intros Hm He. exact (Bits.join_bits_range 23 8 s m e Hm He). Qed.

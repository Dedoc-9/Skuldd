(* The HYPOT32C statement, written before its proof (2026-11-29). Author: the assistant. Definitions only: no proof
   script, nothing assumed. An earlier copy of this file (sha256
   6174865d83722f9781815223e51bfc729f77ece408be9e3b715a11292da5a67a) differs from it in this first paragraph only.

   THE CORRECTED FUNCTION (G_hypot32c). The kernel's path, then one exact correction. With xx = x*x, yy = y*y,
   hi = xx + yy, R = sqrt hi and k = narrow R (all as the kernel computes them), k2 = R + (R - k) is 2R - k exactly;
   narrow k2 = k2 exactly when R is a binary32 number (then k2 = k) or a binary32 midpoint (then k and k2 are its two
   neighbours). Only then is the correction taken: TwoSum gives lo with hi + lo = xx + yy exactly, and
   w = (hi - R*R) + lo has the sign of x^2 + y^2 - R^2; the result is the neighbour above R when w > 0, the one below
   when w < 0, and k when w = 0. Infinities and NaN are decided first by comparisons: x * 0 <= 0 exactly when x is
   finite. Every operation is a field of the record OPS and every constant is one of gconst's, so G_hypot32c needs
   nothing that IEEE64_Statement.v does not already define.

   HYPOT32C_CR says, on the IEEE layer, for every pair of IEEE binary64 values that are binary32 numbers:
   - finite inputs (finite32: a binary32 number of magnitude at most FMAX32): the result is a finite binary64 value
     with a positive sign (so a zero result is +0), its real value is RN32 (sqrt (x^2 + y^2)) in binary32's format
     without an upper exponent bound, it is a finite binary32 number when sqrt (x^2 + y^2) < OVF32, and it is at least
     2^128 (so its IEEE conversion to binary32 is +infinity, as IEEE 754's overflow under roundTiesToEven requires)
     when sqrt (x^2 + y^2) >= OVF32;
   - an infinite input (either sign, the other input anything, NaN included): the result is +infinity;
   - otherwise, a NaN input: the result is a NaN.
   HYPOT32C_MODEL (optional) is the same finite clause in the FLT model, where a proof would likely start.

   WHAT THEY DO NOT SAY. Nothing about a compiler, a processor or an Orlog backend computing these operations;
   nothing about a NaN's payload or sign (BinarySingleNaN has one NaN); nothing about inputs that are finite binary64
   values but not binary32 numbers. The overflow clause is about the binary64 value the function returns; that
   reading it as binary32 is IEEE conversion is the tier's convention (p32r/P32R_Statement.v). *)
From Coq Require Import Reals.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
Open Scope R_scope.

(* 1. The shape of hypot32c over any type of values, for finite inputs and then for all inputs. *)
Definition G_hypot32c_fin (T : Type) (o : OPS T) (x y : T) : T :=
  let xx := o_mul o x x in
  let yy := o_mul o y y in
  let hi := o_add o xx yy in
  let rr := o_sqrt o hi in
  let k := G_narrow T o rr in
  let k2 := o_add o rr (o_sub o rr k) in
  let n2 := G_narrow T o k2 in
  let bb := o_sub o hi xx in
  let lo := o_add o (o_sub o xx (o_sub o hi bb)) (o_sub o yy bb) in
  let w := o_add o (o_sub o hi (o_mul o rr rr)) lo in
  let up := o_sel_lt o k k2 k k2 in
  let dn := o_sel_lt o k k2 k k2 in
  let cor := o_sel_lt o (o_cst o C_0) w up (o_sel_lt o w (o_cst o C_0) dn k) in
  o_sel_le o n2 k2 (o_sel_le o k2 n2 cor k) k.

Definition G_hypot32c (T : Type) (o : OPS T) (x y : T) : T :=
  let fx := o_mul o x (o_cst o C_0) in
  let fy := o_mul o y (o_cst o C_0) in
  let ax := o_abs o x in
  let ay := o_abs o y in
  let nn := o_add o x y in
  o_sel_le o fx (o_cst o C_0)
    (o_sel_le o fy (o_cst o C_0) (G_hypot32c_fin T o x y) (o_sel_le o ay ay ay nn))
    (o_sel_le o ax ax ax (o_sel_le o ay ay (o_sel_le o fy (o_cst o C_0) nn ay) nn)).

(* 2. An infinity, of either sign. *)
Definition is_inf64 (b : b64) : bool :=
  match b with
  | B754_infinity _ => true
  | _ => false
  end.

(* 4. hypot32c is correctly rounded, with its overflow and special-value clauses. *)
Definition HYPOT32C_FINITE : Prop :=
  forall b1 b2 : b64, is_finite b1 = true -> is_finite b2 = true -> finite32 (B2R b1) -> finite32 (B2R b2) ->
  let h := G_hypot32c b64 ieee_ops b1 b2 in
  let r := sqrt (B2R b1 * B2R b1 + B2R b2 * B2R b2) in
  is_finite h = true /\ Bsign h = false /\ B2R h = RN32 r /\
  (r < OVF32 -> finite32 (B2R h)) /\ (OVF32 <= r -> bpow radix2 128 <= B2R h).

Definition HYPOT32C_INF : Prop :=
  forall b1 b2 : b64, is_inf64 b1 = true \/ is_inf64 b2 = true ->
  G_hypot32c b64 ieee_ops b1 b2 = B754_infinity false.

Definition HYPOT32C_NAN : Prop :=
  forall b1 b2 : b64, is_inf64 b1 = false -> is_inf64 b2 = false -> is_nan b1 = true \/ is_nan b2 = true ->
  is_nan (G_hypot32c b64 ieee_ops b1 b2) = true.

Definition HYPOT32C_CR : Prop := HYPOT32C_FINITE /\ HYPOT32C_INF /\ HYPOT32C_NAN.

(* Optional: the finite clause in the FLT model of binary64 (no overflow, no sign of zero, no NaN). *)
Definition HYPOT32C_MODEL : Prop :=
  forall x y : R, finite32 x -> finite32 y -> G_hypot32c_fin R model_ops x y = RN32 (sqrt (x * x + y * y)).

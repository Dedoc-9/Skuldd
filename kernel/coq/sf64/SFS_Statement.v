(* SFS_Statement.v: what is claimed of the model's six small steps, written before any proof of it. Ruling PO-3 (a) of
   2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). Definitions only.

   NOTHING HERE IS PROVED. Each statement is a proposition with a name. It is a statement only under the owner's sha256
   of this file and of SFS_Model.v; without that it is a draft.

   WHAT IS STATED, at every word size and format within the limits of SFW_Statement.v, for every pattern:
     SFS_SUB      the model's subtraction gives the pattern of the difference that Flocq's Bminus gives, rounded to
                  nearest with ties to even, and the one quiet NaN of sf64.h where there is no such number.
     SFS_NEG      the flipped pattern is a pattern, and stands for the number with the other sign (a NaN stays a NaN).
     SFS_ABS      the pattern with its sign bit cleared is a pattern, and stands for the absolute value.
     SFS_CMP      the answer is 0, 1, 2 or 3 as Flocq's Bcompare says less, equal, greater or no order.
     SFS_ASK      so the four questions are Flocq's Beqb, Bltb and Bleb, and whether one of the two is a NaN.
     SFS_WIDEN    from one format to another, both words handed back: the pattern of the number rounded to the second
                  format, zeros and infinities with their sign, the one quiet NaN for a NaN.
     SFS_NARROW   the same with the low word alone, where the second format fits one word.
     SFS_64       all of these at 32-bit words, the five-step count, and the formats of 64 and of 32 bits.
     SFS_RANGE    with 32-bit words, each exponent or count expression that the six steps reach has a value from 0 to
                  2^32 - 1, and each shift that they reach moves a word by 0 to 31 places.

   WHAT IS NOT STATED. Nothing about the C text itself: that sf64.h does what the model does is a reading and tests.
   That a widening is exact is not said apart: it follows from SFS_WIDEN by Flocq, and is left for the last statement
   file of PO-3 (a). Nothing about multiply, divide, square root, the whole-number conversions, a compiler, a processor
   or a GPU. *)
From Coq Require Import ZArith List Bool.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFS_Model.
Open Scope Z_scope.

Definition number (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  : Z -> BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)) := dec eb fb Hfb Heb Hmax.

Definition flocq_sub (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (a b : Z) : Z :=
  enc eb fb (@BinarySingleNaN.Bminus (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE
               (number eb fb Hfb Heb Hmax a) (number eb fb Hfb Heb Hmax b)).

(* the number x of another format, rounded to this one *)
Definition rounded (eb fb : Z) (Hfb : 0 < fb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (prec emax : Z) (x : BinarySingleNaN.binary_float prec emax)
  : BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)) :=
  match x with
  | BinarySingleNaN.B754_zero s => BinarySingleNaN.B754_zero s
  | BinarySingleNaN.B754_infinity s => BinarySingleNaN.B754_infinity s
  | BinarySingleNaN.B754_nan => BinarySingleNaN.B754_nan
  | BinarySingleNaN.B754_finite s m e _ =>
      @BinarySingleNaN.binary_normalize (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE
        (cond_Zopp s (Z.pos m)) e s
  end.

Definition SUB_AT (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (g : cfg) (w : Z) : Prop := forall a b : Z, pattern eb fb a -> pattern eb fb b ->
  fst (sub_run g w eb fb a b) = flocq_sub eb fb Hfb Heb Hmax a b.

Definition NEG_AT (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (w : Z) : Prop := forall a : Z, pattern eb fb a ->
  pattern eb fb (fst (neg_run w eb fb a)) /\
  number eb fb Hfb Heb Hmax (fst (neg_run w eb fb a)) = BinarySingleNaN.Bopp (number eb fb Hfb Heb Hmax a).

Definition ABS_AT (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (w : Z) : Prop := forall a : Z, pattern eb fb a ->
  pattern eb fb (fst (abs_run w eb fb a)) /\
  number eb fb Hfb Heb Hmax (fst (abs_run w eb fb a)) = BinarySingleNaN.Babs (number eb fb Hfb Heb Hmax a).

Definition code (c : option comparison) : Z :=
  match c with Some Lt => 0 | Some Eq => 1 | Some Gt => 2 | None => 3 end.

Definition CMP_AT (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (w : Z) : Prop := forall a b : Z, pattern eb fb a -> pattern eb fb b ->
  fst (cmp_run w eb fb a b) = code (BinarySingleNaN.Bcompare (number eb fb Hfb Heb Hmax a)
                                   (number eb fb Hfb Heb Hmax b)).

Definition ASK_AT (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (w : Z) : Prop := forall a b : Z, pattern eb fb a -> pattern eb fb b ->
  let c := fst (cmp_run w eb fb a b) in
  ask_eq c = BinarySingleNaN.Beqb (number eb fb Hfb Heb Hmax a) (number eb fb Hfb Heb Hmax b) /\
  ask_lt c = BinarySingleNaN.Bltb (number eb fb Hfb Heb Hmax a) (number eb fb Hfb Heb Hmax b) /\
  ask_le c = BinarySingleNaN.Bleb (number eb fb Hfb Heb Hmax a) (number eb fb Hfb Heb Hmax b) /\
  ask_unord c = BinarySingleNaN.is_nan (number eb fb Hfb Heb Hmax a) ||
                BinarySingleNaN.is_nan (number eb fb Hfb Heb Hmax b).

(* from the format (eb1, fb1) to the format (eb2, fb2) *)
Definition CONV_AT (run : Z -> Z) (eb1 fb1 : Z) (H1 : 0 < fb1) (H2 : 0 < eb1) (H3 : fb1 + 1 < 2 ^ (eb1 - 1))
  (eb2 fb2 : Z) (K1 : 0 < fb2) (K3 : fb2 + 1 < 2 ^ (eb2 - 1)) : Prop :=
  forall a : Z, pattern eb1 fb1 a ->
  run a = enc eb2 fb2 (rounded eb2 fb2 K1 K3 _ _ (number eb1 fb1 H1 H2 H3 a)).

(* ---- at every word size and format within the limits ---- *)

Definition every (P : forall (w eb fb : Z), 0 < fb -> 0 < eb -> fb + 1 < 2 ^ (eb - 1) -> Prop) : Prop :=
  forall (w eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)), limits w eb fb ->
  P w eb fb Hfb Heb Hmax.

Definition SFS_SUB : Prop := every (fun w eb fb H1 H2 H3 => SUB_AT eb fb H1 H2 H3 (honest w) w).
Definition SFS_NEG : Prop := every (fun w eb fb H1 H2 H3 => NEG_AT eb fb H1 H2 H3 w).
Definition SFS_ABS : Prop := every (fun w eb fb H1 H2 H3 => ABS_AT eb fb H1 H2 H3 w).
Definition SFS_CMP : Prop := every (fun w eb fb H1 H2 H3 => CMP_AT eb fb H1 H2 H3 w).
Definition SFS_ASK : Prop := every (fun w eb fb H1 H2 H3 => ASK_AT eb fb H1 H2 H3 w).

Definition SFS_WIDEN : Prop := every (fun w eb1 fb1 H1 H2 H3 =>
  forall (eb2 fb2 : Z) (K1 : 0 < fb2) (K3 : fb2 + 1 < 2 ^ (eb2 - 1)), limits w eb2 fb2 ->
  CONV_AT (fun a => fst (widen_run (honest w) w eb1 fb1 eb2 fb2 a)) eb1 fb1 H1 H2 H3 eb2 fb2 K1 K3).

Definition SFS_NARROW : Prop := every (fun w eb1 fb1 H1 H2 H3 =>
  forall (eb2 fb2 : Z) (K1 : 0 < fb2) (K3 : fb2 + 1 < 2 ^ (eb2 - 1)), limits w eb2 fb2 -> 1 + eb2 + fb2 <= w ->
  CONV_AT (fun a => fst (narrow_run (honest w) w eb1 fb1 eb2 fb2 a)) eb1 fb1 H1 H2 H3 eb2 fb2 K1 K3).

(* ---- the steps as sf64.h runs them: 32-bit words, the five-step count, 64-bit and 32-bit numbers ---- *)

Definition SFS_64 : Prop :=
  forall (H1 : 0 < 52) (H2 : 0 < 11) (H3 : 52 + 1 < 2 ^ (11 - 1))
         (K1 : 0 < 23) (K2 : 0 < 8) (K3 : 23 + 1 < 2 ^ (8 - 1)),
  SUB_AT 11 52 H1 H2 H3 honest32 32 /\ NEG_AT 11 52 H1 H2 H3 32 /\ ABS_AT 11 52 H1 H2 H3 32 /\
  CMP_AT 11 52 H1 H2 H3 32 /\ ASK_AT 11 52 H1 H2 H3 32 /\
  CONV_AT (fun a => fst (widen_run honest32 32 8 23 11 52 a)) 8 23 K1 K2 K3 11 52 H1 H3 /\
  CONV_AT (fun a => fst (narrow_run honest32 32 11 52 8 23 a)) 11 52 H1 H2 H3 8 23 K1 K3.

(* ---- word and shift ranges ---- *)

Definition SFS_RANGE : Prop :=
  forall eb fb a b : Z, limits 32 eb fb -> pattern eb fb a -> pattern eb fb b ->
  Forall in_range (snd (sub_run honest32 32 eb fb a b)) /\ Forall in_range (snd (neg_run 32 eb fb a)) /\
  Forall in_range (snd (abs_run 32 eb fb a)) /\ Forall in_range (snd (cmp_run 32 eb fb a b)) /\
  (forall eb2 fb2 : Z, limits 32 eb2 fb2 ->
   Forall in_range (snd (widen_run honest32 32 eb fb eb2 fb2 a)) /\
   Forall in_range (snd (narrow_run honest32 32 eb fb eb2 fb2 a))).

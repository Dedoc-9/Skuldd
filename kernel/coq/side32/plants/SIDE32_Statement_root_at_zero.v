(* SIDE32_Statement.v: what the second word of SD_Model.v says. Definitions only, no proof. Written by the assistant
   (Claude Opus 5.6) on 2026-12-29, before any proof of it. A proof is written against this file and SD_Model.v only
   after the owner has given the sha256 of both.

   WHY. A result in 32 bits can be right and still not be the true value. Which of the two, and on which side the true
   value lies, is lost when only the 32 bits come back. With one more word nothing is lost silently: a caller knows
   whether the answer is exact; has the two neighbouring numbers that the true value lies between; and gets rounding
   down and rounding up without a second function.

   IN WORDS. For each function f, each input and the pair (q, s) that comes out:
   SAME:     q is the answer of EV_Model.v, with every bit.
   NONE:     s is 3 exactly where there is no real true value: for a NaN or an infinity, at a pole, outside the range.
   SIDED:    elsewhere s says how q lies to the true value r: 0, q is r; 1, q is below r; 2, q is above r. Then
             round_down (q, s) is the greatest binary32 number that is not above r, and round_up (q, s) the least one
             that is not below r, or +infinity if there is none.
   ROOTS:    sqrt, 1/sqrt and hypot are SIDED on every input that has a true value, without a condition.
   APART:    exp, ln, and sine and cosine in their ranges, are SIDED wherever the answer is a plain one, or the true
             value is apart from it: farther from q than a stated part of its own size. That part is 73 * 2^-64 for ln,
             9 * 2^-59 for sine and cosine, and the smaller of 2^-57 and 2^-50 |x| for exp: for a small x, e^x can come
             very close to an answer that is not 1, for example at x = 2^-23 - 2^-47. A plain answer is 1 for exp and
             cosine, the input itself for the sine. There the sign of the input decides. ln has one exact answer,
             ln 1 = 0.
   ALL:      if every input is apart or plain (SIDE32_APART), the four are SIDED on every input that has a true value.
             It is measured on every input, and is not proved, that this holds.

   WHAT IS NOT STATED. That every input is apart. That a C text, a compiler, a processor or a graphics card does what
   the models do. Exception flags. The two other rounding directions of IEEE 754: toward zero follows from the two here;
   ties away from zero does not. Anything about time. *)
From Coq Require Import Reals ZArith.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.raise32 Require Import RAISE32_Statement.
From MKF.every32 Require Import EV_Model EVERY32_Statement.
From MKF.side32 Require Import SD_Model.
Open Scope R_scope.

(* ---- the side of a number, and the two numbers beside it ---- *)

(* the number of the pattern q lies below r, or above it; an infinity lies past every real number *)
Definition lies_below (q : Z) (r : R) : Prop := (fin32 q /\ real32 q < r) \/ q = NINF32.
Definition lies_above (q : Z) (r : R) : Prop := (fin32 q /\ r < real32 q) \/ q = PINF32.
Definition right_side (r : R) (q s : Z) : Prop :=
  (s = EXACT /\ fin32 q /\ real32 q = r) \/ (s = BELOW /\ lies_below q r) \/ (s = ABOVE /\ lies_above q r).

Definition greatest_not_above (r : R) (p : Z) : Prop :=
  fin32 p /\ real32 p <= r /\ forall t : Z, fin32 t -> real32 t <= r -> real32 t <= real32 p.
Definition least_not_below (r : R) (p : Z) : Prop :=
  (fin32 p /\ r <= real32 p /\ forall t : Z, fin32 t -> r <= real32 t -> real32 p <= real32 t) \/
  (p = PINF32 /\ forall t : Z, fin32 t -> real32 t < r).

Definition sided (r : R) (p : Z * Z) : Prop :=
  right_side r (fst p) (snd p) /\ greatest_not_above r (round_down p) /\ least_not_below r (round_up p).

(* ---- the answers are the old ones; where there is no side ---- *)

Definition SD_SAME : Prop :=
  forall u : Z, fst (S_sqrt32 u) = W_sqrt32 u /\ fst (S_rsqrt32 u) = W_rsqrt32 u /\ fst (S_exp32d u) = W_exp32d u /\
  fst (S_log32c u) = W_log32c u /\ fst (S_sin32c u) = W_sin32c u /\ fst (S_cos32c u) = W_cos32c u /\
  forall v : Z, fst (S_hypot32c u v) = W_hypot32c u v.

(* the side is one of the first three exactly on the numbers of dom *)
Definition none_outside (dom : R -> Prop) (F : Z -> Z * Z) : Prop :=
  forall u : Z, word32 u -> 0 <= IZR (snd (F u)) <= 3 /\ (snd (F u) <> NONE <-> fin32 u /\ dom (real32 u)).
Definition SD_NONE : Prop :=
  none_outside (fun x => 0 <= x) S_sqrt32 /\ none_outside (fun x => 0 < x) S_rsqrt32 /\
  none_outside (fun _ => True) S_exp32d /\ none_outside (fun x => 0 < x) S_log32c /\
  none_outside sine_range S_sin32c /\ none_outside cosine_range S_cos32c /\
  forall u v : Z, word32 u -> word32 v -> (snd (S_hypot32c u v) <> NONE <-> fin32 u /\ fin32 v).

(* ---- the roots, without a condition ---- *)

Definition SD_SQRT : Prop :=
  forall u : Z, fin32 u -> 0 <= real32 u -> sided (sqrt (real32 u)) (S_sqrt32 u).
Definition SD_RSQRT : Prop :=
  forall u : Z, fin32 u -> 0 <= real32 u -> sided (/ sqrt (real32 u)) (S_rsqrt32 u).
Definition SD_HYPOT : Prop :=
  forall u v : Z, fin32 u -> fin32 v ->
  sided (sqrt (real32 u * real32 u + real32 v * real32 v)) (S_hypot32c u v).

(* ---- the four others, where the true value is apart from the answer ---- *)

(* the true value r is farther from the number of q than the part e of its own size *)
Definition apart (e r : R) (q : Z) : Prop := e * Rabs r < Rabs (real32 q - r).

(* on the numbers of dom: sided where the answer is plain, or the input lies past range, or the true value is apart *)
Definition sided_where_apart (dom range : R -> Prop) (plain : Z -> Z -> Prop) (e f : R -> R) (W : Z -> Z)
    (F : Z -> Z * Z) : Prop :=
  forall u : Z, fin32 u -> dom (real32 u) ->
  (range (real32 u) -> ~ plain u (W u) -> apart (e (real32 u)) (f (real32 u)) (W u)) -> sided (f (real32 u)) (F u).

Definition plain_one (u q : Z) : Prop := q = ONE32.
Definition plain_self (u q : Z) : Prop := q = u.
Definition plain_ln (u q : Z) : Prop := u = ONE32.
(* how far apart is far enough, as a part of the true value's size, for the input x *)
Definition exp_apart (x : R) : R := Rmin (bpow radix2 (-57)) (bpow radix2 (-50) * Rabs x).
Definition ln_apart (x : R) : R := log_clear.
Definition wave_apart (x : R) : R := wave_clear.

Definition SD_EXP : Prop := sided_where_apart (fun _ => True) exp_range plain_one exp_apart exp W_exp32d S_exp32d.
Definition SD_LOG : Prop := sided_where_apart (fun x => 0 < x) ln_range plain_ln ln_apart ln W_log32c S_log32c.
Definition SD_SIN : Prop := sided_where_apart sine_range sine_range plain_self wave_apart sin W_sin32c S_sin32c.
Definition SD_COS : Prop := sided_where_apart cosine_range cosine_range plain_one wave_apart cos W_cos32c S_cos32c.

(* ---- if every input is apart or plain, the four are sided on all of them ---- *)

Definition all_apart (range : R -> Prop) (plain : Z -> Z -> Prop) (e f : R -> R) (W : Z -> Z) : Prop :=
  forall u : Z, fin32 u -> range (real32 u) -> plain u (W u) \/ apart (e (real32 u)) (f (real32 u)) (W u).
Definition SIDE32_APART : Prop :=
  all_apart exp_range plain_one exp_apart exp W_exp32d /\ all_apart ln_range plain_ln ln_apart ln W_log32c /\
  all_apart sine_range plain_self wave_apart sin W_sin32c /\ all_apart cosine_range plain_one wave_apart cos W_cos32c.
Definition sided_on (dom : R -> Prop) (f : R -> R) (F : Z -> Z * Z) : Prop :=
  forall u : Z, fin32 u -> dom (real32 u) -> sided (f (real32 u)) (F u).
Definition SD_ALL : Prop := SIDE32_APART ->
  sided_on (fun _ => True) exp S_exp32d /\ sided_on (fun x => 0 < x) ln S_log32c /\
  sided_on sine_range sin S_sin32c /\ sided_on cosine_range cos S_cos32c.

Definition SIDE32 : Prop :=
  SD_SAME /\ SD_NONE /\ SD_SQRT /\ SD_RSQRT /\ SD_HYPOT /\ SD_EXP /\ SD_LOG /\ SD_SIN /\ SD_COS /\ SD_ALL.

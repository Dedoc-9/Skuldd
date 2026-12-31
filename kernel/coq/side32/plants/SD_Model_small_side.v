(* SD_Model.v: each function of EV_Model.v once more, with a second word beside its 32 bits: on which side of the true
   value the answer lies. Steps on 32-bit whole numbers alone. Definitions only: no statement, no proof. Written by the
   assistant (Claude Opus 5.6) on 2026-12-29. Coq 8.20.1 and Flocq 4.2.1.

   The second word is 0 (EXACT: the answer is the true value), 1 (BELOW: the answer lies below it), 2 (ABOVE) or 3
   (NONE: there is no real true value: a NaN, an infinity, a pole, a number outside the range).
   The answer itself is the one of EV_Model.v, unchanged. *)
From Coq Require Import ZArith List Bool.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.raise32 Require Import Steps.
From MKF.sf64 Require Import SFW_Model.
From MKF.sf64f Require Import SFC_Model.
From MKF.every32 Require Import EV_Model.
Import ListNotations.
Open Scope Z_scope.

Definition EXACT : Z := 0.
Definition BELOW : Z := 1.
Definition ABOVE : Z := 2.
Definition NONE : Z := 3.

Definition ONE32 : Z := 1065353216.               (* 3F800000 *)
Definition ONE64 : Z := 4607182418800017408.      (* 3FF0000000000000 *)

(* two 64-bit patterns held against each other: BELOW where the first number is the smaller one *)
Definition against (a b : Z) : Z := if wlt a b then BELOW else if wlt b a then ABOVE else EXACT.

(* the special patterns that have a side of their own; elsewhere the core decides, from the input u and the answer q *)
Definition with_side (rows : list special) (W : Z -> Z) (side : Z -> Z -> Z) (u : Z) : Z * Z :=
  (W u, match ask rows u with Some s => s | None => side u (W u) end).

Definition no_nan : list special := [ (2139095041, 2147483647, Give NONE); (4286578689, 4294967295, Give NONE) ].

(* ---- the roots: products of 24-bit numbers, all exact ---- *)

(* zero is exact; nothing for a number below zero, and nothing for the infinities *)
Definition sqrt_sides : list special := no_nan ++
  [ (0, 0, Give EXACT); (2147483648, 2147483648, Give EXACT)
  ; (2147483649, NINF32, Give NONE); (PINF32, PINF32, Give NONE) ].
(* q q against x *)
Definition sqrt_side (u q : Z) : Z := let y := widen32 q in against (wmul y y) (widen32 u).
Definition S_sqrt32 : Z -> Z * Z := with_side sqrt_sides W_sqrt32 sqrt_side.

Definition rsqrt_sides : list special := no_nan ++
  [ (0, 0, Give NONE); (2147483648, NINF32, Give NONE); (PINF32, PINF32, Give NONE) ].
(* q q x against 1: q x = h + l with h of 24 bits; then h q - 1 against - l q *)
Definition rsqrt_side (u q : Z) : Z :=
  let y := widen32 q in
  let t := wmul y (widen32 u) in
  let h := widen32 (narrow32 t) in
  let l := wsub t h in
  against (wsub (wmul h y) ONE64) (wneg (wmul l y)).
Definition S_rsqrt32 : Z -> Z * Z := with_side rsqrt_sides W_rsqrt32 rsqrt_side.

(* q q against x x + y y = s + t: then q q - s against t *)
Definition hypot_side (u v q : Z) : Z :=
  let a := wmul (widen32 u) (widen32 u) in
  let b := wmul (widen32 v) (widen32 v) in
  let s := wadd a b in
  let r := wsub s a in
  let t := wadd (wsub a (wsub s r)) (wsub b r) in
  let y := widen32 q in against (wsub (wmul y y) s) t.
Definition not_finite : list special := no_nan ++ [ (PINF32, PINF32, Give NONE); (NINF32, NINF32, Give NONE) ].
Definition S_hypot32c (u v : Z) : Z * Z :=
  let q := W_hypot32c u v in
  (q, match ask not_finite u, ask not_finite v with
      | None, None => if q =? PINF32 then ABOVE else hypot_side u v q
      | _, _ => NONE
      end).

(* ---- the four others: the two numbers a and b whose sum the text rounds, held against the answer ---- *)

(* y = a + b rounded and e what the rounding lost: a + b is above q exactly where - e is below y - q *)
Definition pair_side (p : Z * Z) (q : Z) : Z :=
  let (a, b) := p in
  let y := wadd a b in
  let e := wadd (wsub a y) b in
  against (wneg e) (wsub y (widen32 q)).
(* the side that the sign of the input gives *)
Definition by_sign (u plus minus : Z) : Z := if u <? 2147483648 then plus else minus.

(* e^x = h 2^q + (h (r + ...) + l) 2^q, the last sum of ex_m left open *)
Definition ex_pair {T : Type} (s : STEPS T) (x : T) : T * T :=
  let add := o_add (s_ops s) in
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  let r := ex_r s x in let j := Nat.modulo (ex_at s x) 32 in
  let h := k (nth j ex_h (0, 0)) in let l := k (nth j ex_l (0, 0)) in
  let p := k (1, Z.of_nat (Nat.div (ex_at s x) 32) - 151) in
  (mul h p, mul (add (mul h (add r (mul (mul r r) (horner s ex_q r)))) l) p).

(* past the ends of the range the true value is finite and above 0, and the answers are an infinity and 0 *)
Definition exp_sides : list special := not_finite ++
  [ (0, 0, Give EXACT); (2147483648, 2147483648, Give EXACT)
  ; (1118925336, 2139095039, Give ABOVE); (3268407733, 4286578687, Give BELOW) ].
(* e^x lies above 1 exactly where x lies above 0 *)
Definition exp_side (u q : Z) : Z :=
  if q =? ONE32 then by_sign u BELOW ABOVE else pair_side (ex_pair whole_steps (widen32 u)) q.
Definition S_exp32d : Z -> Z * Z := with_side exp_sides W_exp32d exp_side.

Definition log_sides : list special := no_nan ++
  [ (0, 0, Give NONE); (2147483648, NINF32, Give NONE); (PINF32, PINF32, Give NONE); (ONE32, ONE32, Give EXACT) ].
Definition log_side (u q : Z) : Z := pair_side (lg_parts whole_steps (widen32 u)) q.
Definition S_log32c : Z -> Z * Z := with_side log_sides W_log32c log_side.

(* sin x lies between 0 and x; cos x lies below 1 *)
Definition zeros_exact : list special := [ (0, 0, Give EXACT); (2147483648, 2147483648, Give EXACT) ].
Definition sin_sides : list special := no_nan ++ zeros_exact ++
  [ (1070141404, PINF32, Give NONE); (3217625052, NINF32, Give NONE) ].
Definition sin_side (u q : Z) : Z :=
  if q =? u then by_sign u BELOW ABOVE else pair_side (sin_parts whole_steps (widen32 u)) q.
Definition S_sin32c : Z -> Z * Z := with_side sin_sides W_sin32c sin_side.
Definition cos_sides : list special := no_nan ++ zeros_exact ++
  [ (1078530011, PINF32, Give NONE); (3226013659, NINF32, Give NONE) ].
Definition cos_side (u q : Z) : Z :=
  if q =? ONE32 then ABOVE else pair_side (cos_parts whole_steps (widen32 u)) q.
Definition S_cos32c : Z -> Z * Z := with_side cos_sides W_cos32c cos_side.

(* ---- rounding down and up, from the answer and its side alone ---- *)

(* the pattern of the next binary32 number above and below; never asked about a zero with a minus sign that is not exact *)
Definition next_up (q : Z) : Z := if q <? 2147483648 then q + 1 else q - 1.
Definition next_down (q : Z) : Z := if q <? 2147483648 then q - 1 else q + 1.
Definition round_down (p : Z * Z) : Z := if snd p =? ABOVE then next_down (fst p) else fst p.
Definition round_up (p : Z * Z) : Z := if snd p =? BELOW then next_up (fst p) else fst p.

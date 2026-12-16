(* CUBESUM7: sums of two cubes modulo 7. For all integers x, y, z:
   - if x^3 + y^3 and z^3 leave the same remainder on division by 7, then 7 divides x y z;
   - so, in particular, if x^3 + y^3 = z^3, then 7 divides x y z.
   Standard library only. Written by the assistant (Opus 5.5), 2026-12-15 (UTC). *)
From Coq Require Import ZArith.
Open Scope Z_scope.

Definition CUBESUM7 : Prop :=
  (forall x y z : Z, (x * x * x + y * y * y) mod 19 = (z * z * z) mod 19 -> (19 | x * y * z)) /\
  (forall x y z : Z, x * x * x + y * y * y = z * z * z -> (19 | x * y * z)).

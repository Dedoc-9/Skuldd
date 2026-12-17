(* CUBICACF: the ternary cubic-residue sequence modulo the primes p <= 999 with p mod 3 = 1 is two-valued. For such
   p, and every L, M with 4p = L^2 + 27 M^2 and L mod 3 = 1, the sequence is s(u) = 0 when p divides u, and otherwise
   cls p L M u, CUBICCLASS's label of u. Its periodic autocorrelation at a shift t is
   C(t) = sum over u in 0 .. p-1 of w^(s(u) - s(u+t)), with w a formal cube root of unity other than 1, written as
   a + b w with w^2 = -1 - w: each u adds (1, 0), (0, 1) or (-1, -1) as s(u) - s(u+t) mod 3 is 0, 1 or 2.
   CUBICACF says that for every such p and every t in 1 .. p-1, C(t) is 1 when t is labelled 0 (a cube), and -2
   otherwise. Standard library only, with CUBICCLASS's statement. Below this comment, the text was frozen before any
   proof of it was written. Written by the assistant (Opus 5.5), 2026-12-16 (UTC), as a candidate. *)
From Coq Require Import ZArith Znumtheory List Bool.
From MKF.cubicclass Require Import CUBICCLASS_Statement.
Import ListNotations.
Open Scope Z_scope.

Definition s (p L M u : Z) : Z := if u mod p =? 0 then 0 else cls p L M u.

Definition term (k : Z) : Z * Z := if k =? 0 then (1, 0) else if k =? 1 then (0, 1) else (-1, -1).

Definition acf (p L M t : Z) : Z * Z :=
  fold_right (fun u ab => (fst ab + fst (term ((s p L M u - s p L M (u + t)) mod 3)),
                           snd ab + snd (term ((s p L M u - s p L M (u + t)) mod 3))))
             (0, 0) (map Z.of_nat (seq 0 (Z.to_nat p))).

Definition CUBICACF : Prop :=
  forall p L M t, prime p -> p <= 999 -> p mod 3 = 1 -> rep p L M -> 1 <= t <= p - 1 ->
    acf p L M t = (if cls p L M t =? 0 then (1, 0) else (-2, 0)).

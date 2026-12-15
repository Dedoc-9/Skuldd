(* PLANT, not the frozen statement: RL7_NINE claiming no table passes on eight things. One phrase differs from RAYLINE7_Statement.v. *)
(* RAYLINE7_Statement.v: the ray line over H_7 = F_7 / cubes. A CANDIDATE STATEMENT, scratch.

   Written by the assistant (Fable 5.2), 2026-12-13, in a side session, before any proof file existed. Its sha256
   and the time are in FROZEN.txt beside it. Nobody but the assistant has read it. It defines; it proves nothing
   and assumes nothing (no Axiom, no Parameter, no Admitted). A change to it is a new file with a new name.

   THE MODEL
     ray            three rays: Rp (+, the cubes 1 and 6 of F_7), Rm (-, the class of 3 and 4), Rb (|, 2 and 5).
     rmul           rays multiply as the classes do: a rotation by thirds, Rp the unit.
     ray7 x         the ray of an integer x that is not 0 mod 7, read off x * x mod 7 (1, 2 or 4); None at 0 mod 7.
     zero3 a b c    true when three numbers among 1..6, of rays a, b and c, sum to 0 mod 7: "0 is in a + b + c"
                    in the quotient hyperfield H_7. Computed from F_7 itself; no table is trusted.
     chi            a table of rays: chi a b for a < b is the ray written on the pair. Other values are not read.
     GP n chi       the four-point test on the first n things: for all a < b < c < d < n,
                    zero3 (chi a b * chi c d) (chi a c * chi b d) (chi a d * chi b c). In H_7 the sign -1 is a
                    cube, so the three-term Grassmann-Plucker relation carries no signs.
     realized7      n points (x, y) with integer coordinates whose brackets x_a y_b - x_b y_a, read mod 7, have
                    exactly the rays of the table (so no bracket is 0 mod 7).
     F4, add4, mul4 the field with four elements F0, F1, Fw, Fv (0, 1, w, w + 1), by its tables.
     ray4           F1 -> Rp, Fw -> Rm, Fv -> Rb; None at F0.
     realized4      the same with points over F_4.

   WHAT IS STATED
     RL7_LIFT       every table that passes the four-point test on n things comes from n points over F_7 or from
                    n points over F_4. For every n.
     RL7_NINE       no table passes the test on nine things.
     RL7_EIGHT      some table passes it on eight things and comes from F_7.
     RAYLINE7       the three together.

   WHAT IT DOES NOT SAY
     - Nothing about rank 3 or more, about tables with a zero entry (non-uniform), or about another hyperfield.
     - Not that a table from points passes the test (the converse of RL7_LIFT). True, but not stated here.
     - Not that F_4 is needed: that some table on five things comes from F_4 and from no points over F_7.
     - No count of tables or of classes, and nothing about 32-bit words or normal forms.
     - Not that add4 and mul4 are the field F_4: a reader checks the two tables. Not that this is new mathematics.

   WHERE A PROOF OF IT STOPS
     At Coq's kernel and the standard library's definitions of nat, Z, list, nth, existsb and Z.modulo.

   WHAT IT TRUSTS
     That the definitions above say what this header says. That is a reading, and only the author has done it. *)

Require Import Coq.Lists.List Coq.Bool.Bool Coq.Arith.Arith Coq.ZArith.ZArith.
Import ListNotations.

Inductive ray : Type := Rp | Rm | Rb.

Definition ray_eqb (x y : ray) : bool :=
  match x, y with
  | Rp, Rp => true
  | Rm, Rm => true
  | Rb, Rb => true
  | _, _ => false
  end.

Definition rmul (x y : ray) : ray :=
  match x, y with
  | Rp, r => r
  | r, Rp => r
  | Rm, Rm => Rb
  | Rm, Rb => Rp
  | Rb, Rm => Rp
  | Rb, Rb => Rm
  end.

Definition sq7 (s : Z) : option ray :=
  if Z.eqb s 1 then Some Rp
  else if Z.eqb s 2 then Some Rm
  else if Z.eqb s 4 then Some Rb
  else None.

Definition ray7 (x : Z) : option ray := sq7 (Z.modulo (Z.mul x x) 7).

Definition is_ray (o : option ray) (r : ray) : bool :=
  match o with
  | Some x => ray_eqb x r
  | None => false
  end.

Definition units7 : list Z := [1%Z; 2%Z; 3%Z; 4%Z; 5%Z; 6%Z].

Definition zero3 (a b c : ray) : bool :=
  existsb (fun x => existsb (fun y => existsb (fun z =>
    andb (Z.eqb (Z.modulo (Z.add (Z.add x y) z) 7) 0)
      (andb (is_ray (ray7 x) a) (andb (is_ray (ray7 y) b) (is_ray (ray7 z) c))))
    units7) units7) units7.

Definition GP (n : nat) (chi : nat -> nat -> ray) : Prop :=
  forall a b c d : nat, a < b -> b < c -> c < d -> d < n ->
  zero3 (rmul (chi a b) (chi c d)) (rmul (chi a c) (chi b d)) (rmul (chi a d) (chi b c)) = true.

Definition det7 (p q : Z * Z) : Z := Z.sub (Z.mul (fst p) (snd q)) (Z.mul (fst q) (snd p)).

Definition realized7 (n : nat) (chi : nat -> nat -> ray) : Prop :=
  exists ps : list (Z * Z), forall a b : nat, a < b -> b < n ->
  ray7 (det7 (nth a ps (0%Z, 0%Z)) (nth b ps (0%Z, 0%Z))) = Some (chi a b).

Inductive F4 : Type := F0 | F1 | Fw | Fv.

Definition add4 (x y : F4) : F4 :=
  match x, y with
  | F0, z => z
  | z, F0 => z
  | F1, F1 => F0
  | F1, Fw => Fv
  | F1, Fv => Fw
  | Fw, F1 => Fv
  | Fw, Fw => F0
  | Fw, Fv => F1
  | Fv, F1 => Fw
  | Fv, Fw => F1
  | Fv, Fv => F0
  end.

Definition mul4 (x y : F4) : F4 :=
  match x, y with
  | F0, _ => F0
  | _, F0 => F0
  | F1, z => z
  | z, F1 => z
  | Fw, Fw => Fv
  | Fw, Fv => F1
  | Fv, Fw => F1
  | Fv, Fv => Fw
  end.

Definition ray4 (x : F4) : option ray :=
  match x with
  | F0 => None
  | F1 => Some Rp
  | Fw => Some Rm
  | Fv => Some Rb
  end.

Definition det4 (p q : F4 * F4) : F4 := add4 (mul4 (fst p) (snd q)) (mul4 (fst q) (snd p)).

Definition realized4 (n : nat) (chi : nat -> nat -> ray) : Prop :=
  exists ps : list (F4 * F4), forall a b : nat, a < b -> b < n ->
  ray4 (det4 (nth a ps (F0, F0)) (nth b ps (F0, F0))) = Some (chi a b).

Definition RL7_LIFT : Prop :=
  forall (n : nat) (chi : nat -> nat -> ray), GP n chi -> realized7 n chi \/ realized4 n chi.

Definition RL7_NINE : Prop :=
  forall chi : nat -> nat -> ray, ~ GP 8 chi.

Definition RL7_EIGHT : Prop :=
  exists chi : nat -> nat -> ray, GP 8 chi /\ realized7 8 chi.

Definition RAYLINE7 : Prop := RL7_LIFT /\ RL7_NINE /\ RL7_EIGHT.

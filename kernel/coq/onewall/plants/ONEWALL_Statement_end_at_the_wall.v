(* ONEWALL_Statement.v: what one wall does to all the straight lines between two boxes, decided on whole numbers.
   Definitions only, no proof. Written by the assistant (Claude Opus 5.6), 2026-12-26; in this form 2026-12-29.

   IN WORDS. A viewer may stand anywhere in one box, and what is looked for may be anywhere in another. Before a program
   looks at single lines it can ask one wall two questions, each answered with a few products of whole numbers:
     says_hidden   the wall stops every line from the first box to the second;
     says_free     the wall stops none of them, so nobody has to look at it for this pair.
   HIDDEN, FREE    both answers are true for every real point of both boxes, and not only for corners or whole numbers.
   INSIDE          an answer for two boxes holds for the lines between any two smaller boxes in them.
   NOT_BOTH        the two answers never fall together.
   MEETS           the test of one single line between whole points (line_meets) means that the line meets the wall.
   TURNED          that test gives the same from either end.
   LINE_NUMBER     one number (line_number) decides the same: it is above 0 exactly if the line misses the wall.
   SAME_HIDDEN     where an answer is given, that test of a single line gives the same at every pair of whole points of
   SAME_FREE       the two boxes.
   TAKEN           neither answer is empty: each is given for some boxes and a wall that have an inside.

   Everything is closed: boxes, walls and lines hold their ends, and a line that only touches the wall meets it. Boxes
   and walls have sizes of 0 or more.

   WHAT IS NOT STATED. If neither answer is given, nothing is said: the wall then stops some lines and not others, or
   the two questions were too coarse. Nothing about several walls that hide only together (SIGHTLINE_Statement.v has
   the question for a list of walls). Nothing about a width of the numbers: they have no limit here, so a program whose
   sums and products stay in its words uses these very numbers. Nothing about a program in C, Rust or Python. *)
From Coq Require Import ZArith Reals Bool.
Open Scope Z_scope.

(* ---- Boxes and lines ---- *)

(* A box: its centre and its half widths. All four are doubled, so that they are whole numbers. *)
Record box := Box { bx : Z; by_ : Z; ba : Z; bb : Z }.
Definition is_box (B : box) : Prop := 0 <= ba B /\ 0 <= bb B.

(* The real point (p, q), on the doubled scale, lies in the closed box B. *)
Definition inside (B : box) (p q : R) : Prop :=
  (Rabs (p - IZR (bx B)) <= IZR (ba B) /\ Rabs (q - IZR (by_ B)) <= IZR (bb B))%R.

(* The straight line from (p, q) to (u, v), both ends included, meets the closed box W. *)
Definition stops (W : box) (p q u v : R) : Prop :=
  exists t : R, (0 <= t <= 1)%R /\ inside W (p + t * (u - p))%R (q + t * (v - q))%R.

(* The box s lies in the box b. *)
Definition within (s b : box) : Prop := Z.abs (bx s - bx b) + ba s <= ba b /\ Z.abs (by_ s - by_ b) + bb s <= bb b.

(* ---- The two questions, for a viewer's box v, a box e that is looked for, and a wall w ---- *)

Definition gU (v e : box) : Z := bx e - bx v.
Definition gV (v e : box) : Z := by_ e - by_ v.
Definition gB (v e : box) : Z :=
  Z.abs (gU v e) * Z.max (bb v) (bb e) + Z.abs (gV v e) * Z.max (ba v) (ba e).
Definition gK (v e : box) : Z := gU v e * by_ v - gV v e * bx v.
Definition cr (v e w : box) : Z := Z.abs (gU v e * by_ w - gV v e * bx w - gK v e).
Definition al (v e w : box) : Z := Z.abs (gU v e) * bb w + Z.abs (gV v e) * ba w.

(* Along one axis, for a viewer at c with half width h, a box at z with half width r, and a wall from lo to hi. *)
Definition btw (c h z r lo hi : Z) : Z :=
  Z.min (lo - Z.min (c + h) (z + r)) (Z.max (c - h) (z - r) - hi).
Definition off (c h z r lo hi : Z) : Z :=
  Z.max (lo - Z.max (c + h) (z + r)) (Z.min (c - h) (z - r) - hi).
Definition between (v e w : box) : Z :=
  Z.max (btw (bx v) (ba v) (bx e) (ba e) (bx w - ba w) (bx w + ba w))
        (btw (by_ v) (bb v) (by_ e) (bb e) (by_ w - bb w) (by_ w + bb w)).
Definition beyond (v e w : box) : Z :=
  Z.max (off (bx v) (ba v) (bx e) (ba e) (bx w - ba w) (bx w + ba w))
        (off (by_ v) (bb v) (by_ e) (bb e) (by_ w - bb w) (by_ w + bb w)).
Definition says_hidden (v e w : box) : Prop := Z.min (al v e w - gB v e - cr v e w + 1) (between v e w) > 0.
Definition says_free (v e w : box) : Prop := Z.max (cr v e w - al v e w - gB v e) (beyond v e w) > 0.

Definition HIDDEN : Prop := forall v e w, is_box v -> is_box e -> is_box w -> says_hidden v e w ->
  forall p q u z, inside v p q -> inside e u z -> stops w p q u z.
Definition FREE : Prop := forall v e w, is_box v -> is_box e -> is_box w -> says_free v e w ->
  forall p q u z, inside v p q -> inside e u z -> ~ stops w p q u z.

(* This is about the lines. The answer itself need not be given again for the smaller boxes: v (-5,0,3,1), e (4,0,0,1),
   wall (0,5,0,6) is "hidden"; for (-5,0,1,1) and (4,-1,0,0) inside them neither answer is given. *)
Definition INSIDE : Prop := forall v' e' v e w, is_box v -> is_box e -> is_box v' -> is_box e' -> is_box w ->
  within v v' -> within e e' ->
  (says_hidden v' e' w -> forall p q u z, inside v p q -> inside e u z -> stops w p q u z) /\
  (says_free v' e' w -> forall p q u z, inside v p q -> inside e u z -> ~ stops w p q u z).
Definition NOT_BOTH : Prop := forall v e w, is_box v -> is_box e -> is_box w ->
  ~ (says_hidden v e w /\ says_free v e w).

(* ---- One line ---- *)

(* From (px, py) to (qx, qy), against the wall from (x0, y0) to (x1, y1): whole numbers, not doubled. *)
Definition line_meets (px py qx qy x0 y0 x1 y1 : Z) : Prop :=
  let dx := qx - px in let dy := qy - py in let k := dx * py - dy * px in
  ~ (Z.max px qx <= x0 \/ Z.min px qx > x1 \/ Z.max py qy < y0 \/ Z.min py qy > y1) /\
  Z.min (dx * y0) (dx * y1) - Z.max (dy * x0) (dy * x1) - k <= 0 /\
  Z.max (dx * y0) (dx * y1) - Z.min (dy * x0) (dy * x1) - k >= 0.

(* A wall given by its edges, as a box of the doubled scale. *)
Definition wall (x0 y0 x1 y1 : Z) : box := Box (x0 + x1) (y0 + y1) (x1 - x0) (y1 - y0).
Definition MEETS : Prop := forall px py qx qy x0 y0 x1 y1, x0 <= x1 -> y0 <= y1 ->
  (line_meets px py qx qy x0 y0 x1 y1 <->
   stops (wall x0 y0 x1 y1) (IZR (2 * px)) (IZR (2 * py)) (IZR (2 * qx)) (IZR (2 * qy))).
Definition TURNED : Prop := forall px py qx qy x0 y0 x1 y1,
  line_meets px py qx qy x0 y0 x1 y1 <-> line_meets qx qy px py x0 y0 x1 y1.

(* One number for a line; above 0, the line misses the wall. *)
Definition line_number (px py qx qy : Z) (w : box) : Z :=
  let u := qx - px in let v := qy - py in
  Z.max (Z.max (Z.abs (u * (by_ w - 2 * py) - v * (bx w - 2 * px)) - Z.abs u * bb w - Z.abs v * ba w)
               (Z.max (bx w - ba w - Z.max (2 * px) (2 * qx)) (Z.min (2 * px) (2 * qx) - (bx w + ba w))))
        (Z.max (by_ w - bb w - Z.max (2 * py) (2 * qy)) (Z.min (2 * py) (2 * qy) - (by_ w + bb w))).
Definition LINE_NUMBER : Prop := forall px py qx qy x0 y0 x1 y1, x0 <= x1 -> y0 <= y1 ->
  (line_number px py qx qy (wall x0 y0 x1 y1) > 0 <-> ~ line_meets px py qx qy x0 y0 x1 y1).

(* ---- The answers and the test of one line ---- *)

(* A whole point lies in the box B. (On the doubled scale: the points whose two numbers are even.) *)
Definition holds (B : box) (x y : Z) : Prop := Z.abs (2 * x - bx B) <= ba B /\ Z.abs (2 * y - by_ B) <= bb B.
Definition SAME_HIDDEN : Prop := forall v e x0 y0 x1 y1, is_box v -> is_box e -> x0 <= x1 -> y0 <= y1 ->
  says_hidden v e (wall x0 y0 x1 y1) ->
  forall px py qx qy, holds v px py -> holds e qx qy -> line_meets px py qx qy x0 y0 x1 y1.
Definition SAME_FREE : Prop := forall v e x0 y0 x1 y1, is_box v -> is_box e -> x0 <= x1 -> y0 <= y1 ->
  says_free v e (wall x0 y0 x1 y1) ->
  forall px py qx qy, holds v px py -> holds e qx qy -> ~ line_meets px py qx qy x0 y0 x1 y1.

(* Neither answer is empty: a wall with an inside hides two boxes with an inside that do not lie on one level line, and
   a wall is out of the way by the crossing number alone. *)
Definition TAKEN : Prop :=
  (exists v e w, 0 < ba v /\ 0 < bb v /\ 0 < ba e /\ 0 < bb e /\ 0 < ba w /\ 0 < bb w /\
                 gU v e <> 0 /\ gV v e <> 0 /\ says_hidden v e w) /\
  (exists v e w, 0 < ba v /\ 0 < bb v /\ 0 < ba e /\ 0 < bb e /\ 0 < ba w /\ 0 < bb w /\
                 beyond v e w <= 0 /\ says_free v e w).

Definition ONEWALL : Prop :=
  HIDDEN /\ FREE /\ INSIDE /\ NOT_BOTH /\ MEETS /\ TURNED /\ LINE_NUMBER /\ SAME_HIDDEN /\ SAME_FREE /\ TAKEN.

(* SIGHTLINE_Statement.v: is there a straight line between two boxes that no wall touches? One question about real
   points, one program on whole numbers, one sentence that joins them. Definitions only, no proof. Written by the
   assistant (Claude Opus 5.6), 2026-12-27; in this form 2026-12-29.

   IN WORDS. P and Q are two boxes in the plane, their sides parallel to the axes and on whole numbers; a single point
   is such a box too. The walls are a list of such boxes, of any length. SIGHTLINE: the program [sees] says yes exactly
   if some point of P and some point of Q can be joined by a straight line that no wall touches. The points are any real
   points, not only whole ones. The walls may touch, overlap, have no width or be empty.

   WHAT IS NOT STATED. Nothing about a program in C, Rust or Python. Nothing about walls that end at a height. Nothing
   about time: the program tries every line through two corners, and so it is a definition to hold a fast program
   against, and not a fast one. *)

From Coq Require Import ZArith List Bool Reals.
Import ListNotations.
Open Scope Z_scope.

(** * The question *)

(** A box, or a wall. The border belongs to it. If xmax < xmin or ymax < ymin, it holds no point. *)
Record rect := Rect { xmin : Z; ymin : Z; xmax : Z; ymax : Z }.
Definition in_rect (w : rect) (x y : R) : Prop :=
  (IZR (xmin w) <= x <= IZR (xmax w) /\ IZR (ymin w) <= y <= IZR (ymax w))%R.

(** Some point p of P and some point q of Q: no point of the straight way from p to q, both ends included, is in a
    wall. *)
Definition free_line (P Q : rect) (walls : list rect) : Prop :=
  exists px py qx qy : R, in_rect P px py /\ in_rect Q qx qy /\
    forall s : R, (0 <= s <= 1)%R -> forall w, In w walls -> ~ in_rect w (px + s * (qx - px))%R (py + s * (qy - py))%R.

(** * The program *)

(** The idea. Make every wall larger by a hair, and let a line touch a larger wall but not enter it. A line that is
    free of the walls as they are is still free of these. Now it can be moved until it runs through two corners, where
    a corner is any side in x of a box or wall together with any side in y of a box or wall. So it is enough to try
    every line through two corners, and, for boxes P and Q that share a place, every corner by itself. *)

(** A number with a hair: (a, b) stands for a + b e, where e is positive and smaller than every positive fraction. *)
Definition hair : Set := (Z * Z)%type.
Definition hsub (a b : hair) : hair := (fst a - fst b, snd a - snd b).
Definition hlt (a b : hair) : bool := (fst a <? fst b) || ((fst a =? fst b) && (snd a <? snd b)).
Definition hle (a b : hair) : bool := negb (hlt b a).

(** A product of two of them: (a, b, c) stands for a + b e + c e^2. Nothing is cut off. *)
Definition hair2 : Set := (Z * Z * Z)%type.
Definition hmul (a b : hair) : hair2 := (fst a * fst b, fst a * snd b + snd a * fst b, snd a * snd b).
Definition lt2 (a b : hair2) : bool :=
  let '(a0, a1, a2) := a in let '(b0, b1, b2) := b in
  (a0 <? b0) || ((a0 =? b0) && ((a1 <? b1) || ((a1 =? b1) && (a2 <? b2)))).

(** A box whose sides are such numbers: P and Q as they are, a wall made larger by one hair on every side. *)
Record hbox := HBox { hxmin : hair; hymin : hair; hxmax : hair; hymax : hair }.
Definition as_it_is (r : rect) : hbox := HBox (xmin r, 0) (ymin r, 0) (xmax r, 0) (ymax r, 0).
Definition larger (r : rect) : hbox := HBox (xmin r, -1) (ymin r, -1) (xmax r, 1) (ymax r, 1).

(** The part of a line that lies in a box: nothing, the whole line, or from one place to another. A line is given by
    two corners u and v. A place on it is counted from u in the direction of v, and one measure serves both axes: the
    step from u to v is |dx| * |dy| long (if dx or dy is 0, the other one alone: that is what [measure] is for). *)
Inductive part := Nothing | All | FromTo (a b : hair2).
Definition measure (d : hair) : hair := if hlt (0, 0) d then d else if hlt d (0, 0) then hsub (0, 0) d else (1, 0).

(** One axis alone. lo and hi are the two sides, u the line's corner, d its direction on this axis, m the measure of
    its direction on the other axis. Only a line that does not move on this axis can be on a side all along; for a
    wall ([strict]) that is outside, for P and Q it is inside. *)
Definition on_axis (strict : bool) (lo hi u d m : hair) : part :=
  let before := if strict then hlt else hle in
  if hlt (0, 0) d then FromTo (hmul (hsub lo u) m) (hmul (hsub hi u) m)
  else if hlt d (0, 0) then FromTo (hmul (hsub u hi) m) (hmul (hsub u lo) m)
  else if before lo u && before u hi then All else Nothing.

(** What two parts have in common: from the later beginning to the earlier end. *)
Definition overlap (a b : part) : part :=
  match a, b with
  | Nothing, _ | _, Nothing => Nothing
  | All, s | s, All => s
  | FromTo a0 a1, FromTo b0 b1 => FromTo (if lt2 a0 b0 then b0 else a0) (if lt2 a1 b1 then a1 else b1)
  end.

Definition along (strict : bool) (k : hbox) (ux uy vx vy : hair) : part :=
  let dx := hsub vx ux in let dy := hsub vy uy in
  overlap (on_axis strict (hxmin k) (hxmax k) ux dx (measure dy))
          (on_axis strict (hymin k) (hymax k) uy dy (measure dx)).

(** No wall lies on the way from the place a to the place b, a <= b. A wall's part c, d is on the way if it is more
    than one place (c < d) and begins before b and ends after a. Touching a larger wall's side is allowed. *)
Definition way_open (a b : hair2) (walls : list hbox) (ux uy vx vy : hair) : bool :=
  forallb (fun w => match along true w ux uy vx vy with
                    | FromTo c d => negb (lt2 c d && lt2 c b && lt2 a d)
                    | _ => true
                    end) walls.

(** The line from u through v meets P, then Q, and the way from the end of P's part to the beginning of Q's part is
    open. The other order, first Q and then P, is tried when u and v change places. For u = v no part is a FromTo: the
    answer is no. *)
Definition line_sees (P Q : hbox) (walls : list hbox) (ux uy vx vy : hair) : bool :=
  match along false P ux uy vx vy, along false Q ux uy vx vy with
  | FromTo a b, FromTo c d => negb (lt2 b a) && negb (lt2 d c) && negb (lt2 c b) && way_open b c walls ux uy vx vy
  | _, _ => false
  end.

(** The corner (x, y) lies in P and in Q and in no wall. *)
Definition corner_sees (P Q : hbox) (walls : list hbox) (x y : hair) : bool :=
  let inside (k : hbox) := hle (hxmin k) x && hle x (hxmax k) && hle (hymin k) y && hle y (hymax k) in
  let within (k : hbox) := hlt (hxmin k) x && hlt x (hxmax k) && hlt (hymin k) y && hlt y (hymax k) in
  inside P && inside Q && forallb (fun w => negb (within w)) walls.

Definition sees (P Q : rect) (walls : list rect) : bool :=
  let P' := as_it_is P in let Q' := as_it_is Q in let W := map larger walls in
  let xs := flat_map (fun k => [hxmin k; hxmax k]) (P' :: Q' :: nil) in
  let ys := flat_map (fun k => [hymin k; hymax k]) (P' :: Q' :: W) in
  let corners := list_prod xs ys in
  existsb (fun u => corner_sees P' Q' W (fst u) (snd u)) corners ||
  existsb (fun u => existsb (fun v => line_sees P' Q' W (fst u) (snd u) (fst v) (snd v)) corners) corners.

(** * The sentence *)

(** For any two boxes and any list of walls, apart, touching, overlapping, without width or empty: the program says
    yes just when there is such a line. *)
Definition SIGHTLINE : Prop := forall (P Q : rect) (walls : list rect), sees P Q walls = true <-> free_line P Q walls.

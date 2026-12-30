(* WALK64_Statement.v: what is stated of the exact walker, and of the fast camera of Verdandi that stands on it.
   Definitions only, no proof. Written by the assistant (Claude Opus 5.6) on 2026-12-29; the words of this head were
   narrowed on 2026-12-30, after an outside review. No definition changed.

   The two texts it speaks of are kernel/bearing.rs (the reference, sha256 93fb9083...) and kernel/bearingfast.rs (the
   fast camera, sha256 97ab3bf3...) of Verdandi at commit 5dead7f3. Their formulas are copied here by hand.

   IN WORDS.
   1. WALK_EXACT. A walker is set up once by a division, and then makes steps of two additions, a comparison and a
      carry. After any number of steps it holds exactly what the division would give there: the floor and the rest. So
      it also does not matter where it was set up: a walker set up further along is the one that walked there.
   2. WALK_WORDS. One step is a program of eight instructions on 64-bit words. For every positive divisor up to 2^63 it
      gives the words of the step; run as often as wanted, from the words of the set-up, it gives the words of what 1
      names.
   3. FLOOR_PIXEL, WALL_PIXEL. For every camera that the fast text accepts, every row and every column: the floor's cell
      and its place in the tile, and the wall's row in its tile, read from the walker's words as the fast text reads
      them, are the ones that the reference works out by division.
   4. FLOOR_FITS, WALL_FITS. The numbers of a walker's set-up and of its steps, as setup_fits and step_fits list them,
      stay in 64 bits, or in 128 bits where the fast text uses 128.

   WHAT IS NOT STATED. That the Rust text does what the formulas here do: that is a reading. That the other numbers of
   the fast text stay in their width, such as the products from which a walker's first number is made. Nothing about the
   ray that finds the wall, which both texts share, about the column in a wall's tile, about colours and edge lines,
   about the order of writing or about threads, except that a band may begin at any row. Nothing about the time a step
   takes. *)
From Coq Require Import ZArith List.
From MKF.walk64 Require Import PC_W64_Contract.
Import ListNotations.
Open Scope Z_scope.

(* ---- 1: the walker over the integers ---- *)

(* what the walker is to hold for the number n: the floor of n * t / den, and the rest *)
Definition held (t den n : Z) : Z * Z := (n * t / den, (n * t) mod den).

(* one step: add the step's whole part and its rest; if the rests reach den, take den off and carry one *)
Definition walk_step (dm de den : Z) (me : Z * Z) : Z * Z :=
  if snd me + de <? den then (fst me + dm, snd me + de) else (fst me + dm + 1, snd me + de - den).

(* set up at n0, then j steps, each of which adds s to the number *)
Definition walk (t den n0 s : Z) (j : nat) : Z * Z :=
  Nat.iter j (walk_step (s * t / den) ((s * t) mod den) den) (held t den n0).

Definition WALK_EXACT : Prop :=
  forall t den n0 s j, 0 < den -> walk t den n0 s j = held t den (n0 + Z.of_nat j * s).

(* ---- 2: the step as a program on 64-bit words ---- *)

(* the word that stands for a number, and a word read as a signed number, both in two's complement *)
Definition word_of (z : Z) : Z := z mod 2 ^ 64.
Definition signed (x : Z) : Z := if x <? 2 ^ 63 then x else x - 2 ^ 64.

(* inputs: v0 = M, v1 = e, v2 = dM, v3 = de, v4 = den; outputs: the new M and the new e *)
Definition walk_program : program :=
  mk_program 5
    [ Add 1 3        (* v5: the rests added *)
    ; LtuMask 5 4    (* v6: all ones if they stay below den *)
    ; Sub 5 4        (* v7 *)
    ; Sel 6 5 7      (* v8: the new rest *)
    ; Add 0 2        (* v9 *)
    ; Const 1        (* v10 *)
    ; Add 6 10       (* v11: 0 if they stay below den, else 1 *)
    ; Add 9 11 ]     (* v12: the new M *)
    [12; 8]%nat.

(* den may be as large as 2^63: then the two rests, each below den, add up to less than 2^64 *)
Definition walk_pre (ins : list Z) : Prop :=
  match ins with
  | [m; e; dm; de; den] => e < den /\ de < den /\ den <= 2 ^ 63
  | _ => False
  end.

Definition walk_spec (ins : list Z) : list Z :=
  match ins with
  | [m; e; dm; de; den] => let r := walk_step dm de den (m, e) in [word_of (fst r); snd r]
  | _ => []
  end.

Definition words_of (me : Z * Z) : list Z := [word_of (fst me); word_of (snd me)].

(* the program run j times: what it gives is handed to it again, with the same dM, de and den *)
Definition walk_words (t den n0 s : Z) (j : nat) : list Z :=
  let rest := [word_of (s * t / den); word_of ((s * t) mod den); word_of den] in
  Nat.iter j (fun me : list Z => eval walk_program (app me rest)) (words_of (held t den n0)).

Definition WALK_WORDS : Prop :=
  implements walk_program walk_pre walk_spec /\
  forall t den n0 s j, 0 < den <= 2 ^ 63 -> walk_words t den n0 s j = words_of (held t den (n0 + Z.of_nat j * s)).

(* ---- 3: the camera ---- *)

(* the constants of the two texts: 1920 columns, 1080 rows, the horizon at row 540, the eye 128 above the floor, a cell
   and a tile of 256 each *)

(* the place of the eye along x or z, inside a level of at most 48 by 48 cells *)
Definition eye_ok (p : Z) : Prop := 0 <= p <= 47 * 256 + 128.
(* the heading (A, B) with its length C, as the fast text checks it; the scene's reader refuses a C below 1 *)
Definition heading_ok (A B C : Z) : Prop := 0 < C < 2 ^ 33 /\ Z.abs A <= C /\ Z.abs B <= C.
(* the depth tn / td of a wall, as the fast text checks it *)
Definition depth_ok (tn td : Z) : Prop := 0 <= tn < 2 ^ 14 /\ 1 <= td < 2 ^ 45.

(* the ray of column c *)
Definition ray_x (A B c : Z) : Z := A * 1920 - B * (2 * c + 1 - 1920).
Definition ray_z (A B c : Z) : Z := B * 1920 + A * (2 * c + 1 - 1920).

(* the reference's texel: floor (num * 256 / den), held between 0 and 255 *)
Definition texel (num den : Z) : Z :=
  let i := num * 256 / den in if 256 <=? i then 255 else if i <? 0 then 0 else i.

(* row r of the floor: k = (2 (r - 540) + 1) * C; the floor point of a ray d seen from p is (p k + d 128) / (k 256) *)
Definition row_k (C r : Z) : Z := (2 * (r - 540) + 1) * C.
Definition floor_num (p d k : Z) : Z := p * k + d * 128.
Definition ref_cell (p d k : Z) : Z := floor_num p d k / (k * 256).
Definition ref_tile (p d k : Z) : Z := texel (floor_num p d k mod (k * 256)) (k * 256).

(* the fast text: a walker for the row, set up at column 0, one step for each column; its cell and its texel are
   m >> 8 and m & 255, with m read from the walker's word *)
Definition floor_m (p d0 s k : Z) (c : nat) : Z := signed (nth 0 (walk_words 256 (k * 256) (floor_num p d0 k) s c) 0).
Definition fast_cell (m : Z) : Z := Z.shiftr m 8.
Definition fast_tile (m : Z) : Z := Z.land m 255.
(* the fast text asks whether a cell is in the level by one comparison of the unsigned word *)
Definition ref_inside (x w : Z) : bool := (-1 <=? x) && (x <? w).
Definition fast_inside (x w : Z) : bool := word_of x <? w.

Definition same_floor (p d0 s d k : Z) (c : nat) : Prop :=
  let m := floor_m p d0 s k c in
  fast_cell m = ref_cell p d k /\ fast_tile m = ref_tile p d k /\
  forall w, 0 <= w <= 48 -> fast_inside (fast_cell m) w = ref_inside (ref_cell p d k) w.

Definition FLOOR_PIXEL : Prop :=
  forall ex ez A B C r c, eye_ok ex -> eye_ok ez -> heading_ok A B C -> 540 <= r < 1080 -> (c < 1920)%nat ->
  same_floor ex (ray_x A B 0) (- 2 * B * 128) (ray_x A B (Z.of_nat c)) (row_k C r) c /\
  same_floor ez (ray_z A B 0) (2 * A * 128) (ray_z A B (Z.of_nat c)) (row_k C r) c.

(* the wall of one column: row r of the screen is row wall_num / (256 td) of the tile, times 256 *)
Definition wall_num (C tn td r : Z) : Z := 256 * td - 128 * td - (2 * 540 - 1) * C * tn + 2 * r * C * tn.
Definition clamp_tile (m : Z) : Z := if m <? 0 then 0 else if 255 <? m then 255 else m.

(* a band of rows may begin at any row r1: the walker is set up there and makes one step for each row after it *)
Definition WALL_PIXEL : Prop :=
  forall C tn td r1 n, 0 < C < 2 ^ 33 -> depth_ok tn td -> 0 <= r1 -> r1 + Z.of_nat n < 1080 ->
  clamp_tile (signed (nth 0 (walk_words 256 (256 * td) (wall_num C tn td r1) (2 * C * tn) n) 0)) =
  texel (wall_num C tn td (r1 + Z.of_nat n)) (256 * td).

(* ---- 4: the walker's numbers stay in their width ---- *)

Definition fits (z : Z) : Prop := - 2 ^ 63 <= z < 2 ^ 63.
Definition fits128 (z : Z) : Prop := - 2 ^ 127 <= z < 2 ^ 127.

(* the set-up: n0 * 256 and floor * den in 128 bits; the step, the divisor and what is kept in 64 *)
Definition setup_fits (den n0 s : Z) : Prop :=
  fits128 n0 /\ fits128 (n0 * 256) /\ fits128 (n0 * 256 / den * den) /\
  fits (n0 * 256 / den) /\ fits ((n0 * 256) mod den) /\ fits den /\ fits s /\ fits (s * 256) /\
  fits (s * 256 / den) /\ fits (s * 256 / den * den) /\ fits ((s * 256) mod den).

(* one step from what the walker holds after j steps, with every number on the way *)
Definition step_fits (den n0 s : Z) (j : nat) : Prop :=
  let me := walk 256 den n0 s j in let dm := s * 256 / den in let de := (s * 256) mod den in
  fits (fst me) /\ fits (snd me) /\ fits (snd me + de) /\ fits (fst me + dm) /\ fits (fst me + dm + 1) /\
  fits (snd me + de - den).

Definition FLOOR_FITS : Prop :=
  forall ex ez A B C r c, eye_ok ex -> eye_ok ez -> heading_ok A B C -> 540 <= r < 1080 -> (c < 1920)%nat ->
  let k := row_k C r in
  setup_fits (k * 256) (floor_num ex (ray_x A B 0) k) (- 2 * B * 128) /\
  step_fits (k * 256) (floor_num ex (ray_x A B 0) k) (- 2 * B * 128) c /\
  setup_fits (k * 256) (floor_num ez (ray_z A B 0) k) (2 * A * 128) /\
  step_fits (k * 256) (floor_num ez (ray_z A B 0) k) (2 * A * 128) c.

Definition WALL_FITS : Prop :=
  forall C tn td r1 n, 0 < C < 2 ^ 33 -> depth_ok tn td -> 0 <= r1 -> r1 + Z.of_nat n < 1080 ->
  setup_fits (256 * td) (wall_num C tn td r1) (2 * C * tn) /\ step_fits (256 * td) (wall_num C tn td r1) (2 * C * tn) n.

(* ---- all of it ---- *)

Definition WALK64 : Prop :=
  WALK_EXACT /\ WALK_WORDS /\ FLOOR_PIXEL /\ WALL_PIXEL /\ FLOOR_FITS /\ WALL_FITS.

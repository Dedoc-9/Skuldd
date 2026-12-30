(* Plane.v: the plane, over real numbers only. If a straight way from P to Q is free of the open walls and P and Q share
   no free point, then some line through two different corners has such a way too. A corner is any x-side with any
   y-side. The proof slides the line to the nearest corner and turns it to the next one (Keep.v, Move.v).
     Written by the assistant (Claude Opus 5.6),
   2026-12-27; in this form 2026-12-29. *)
From Coq Require Import Reals Lra List.
Import ListNotations.
Open Scope R_scope.

Record rbox := RB { bx0 : R; by0 : R; bx1 : R; by1 : R }.
Definition cin (b : rbox) (x y : R) : Prop := bx0 b <= x <= bx1 b /\ by0 b <= y <= by1 b.
Definition oin (b : rbox) (x y : R) : Prop := bx0 b < x < bx1 b /\ by0 b < y < by1 b.

(** ** A line whose direction has no negative part: x + y counts the place on it *)
Definition lx (k t s : R) : R := k + (1 - t) * s.
Definition ly (k t s : R) : R := t * s - k.
(** On which side of the line the corner (X, Y) lies. *)
Definition sd (k t X Y : R) : R := k + (1 - t) * Y - t * X.

Lemma sd_at k t s X Y : sd k t X Y = (1 - t) * (Y - ly k t s) + t * (lx k t s - X).
Proof. unfold sd, lx, ly; ring. Qed.

Lemma two_pos t a b : 0 <= t <= 1 -> 0 < a -> 0 < b -> 0 < (1 - t) * a + t * b.
Proof.
  intros T A B. destruct (Rlt_dec 0 t) as [t0|t0].
  - pose proof (Rmult_lt_0_compat _ _ t0 B). pose proof (Rmult_le_pos (1 - t) a ltac:(lra) ltac:(lra)). lra.
  - replace t with 0 by lra. lra.
Qed.
Lemma two_nn t a b : 0 <= t <= 1 -> 0 <= a -> 0 <= b -> 0 <= (1 - t) * a + t * b.
Proof.
  intros T A B. pose proof (Rmult_le_pos t b ltac:(lra) B). pose proof (Rmult_le_pos (1 - t) a ltac:(lra) A). lra.
Qed.

Lemma sd_le (k t s X Y : R) (T : 0 <= t <= 1) : lx k t s <= X -> Y <= ly k t s -> sd k t X Y <= 0.
Proof. intros A B. rewrite (sd_at k t s). pose proof (two_nn t (ly k t s - Y) (X - lx k t s) T ltac:(lra) ltac:(lra)).
  lra. Qed.
Lemma sd_ge (k t s X Y : R) (T : 0 <= t <= 1) : X <= lx k t s -> ly k t s <= Y -> 0 <= sd k t X Y.
Proof. intros A B. rewrite (sd_at k t s). apply two_nn; lra. Qed.
Lemma sd_lt (k t s X Y : R) (T : 0 <= t <= 1) : lx k t s < X -> Y < ly k t s -> sd k t X Y < 0.
Proof. intros A B. rewrite (sd_at k t s). pose proof (two_pos t (ly k t s - Y) (X - lx k t s) T ltac:(lra) ltac:(lra)).
  lra. Qed.
Lemma sd_gt (k t s X Y : R) (T : 0 <= t <= 1) : X < lx k t s -> ly k t s < Y -> 0 < sd k t X Y.
Proof. intros A B. rewrite (sd_at k t s). apply two_pos; lra. Qed.

Lemma mono k t s s' : 0 <= t <= 1 -> s <= s' -> lx k t s <= lx k t s' /\ ly k t s <= ly k t s'.
Proof.
  intros T H. unfold lx, ly. pose proof (Rmult_le_compat_l (1 - t) _ _ ltac:(lra) H).
  pose proof (Rmult_le_compat_l t _ _ ltac:(lra) H). lra.
Qed.
Lemma sum k t s : lx k t s + ly k t s = s. Proof. unfold lx, ly; ring. Qed.
Lemma at_corner k t X Y : lx k t (X + Y) = X + sd k t X Y /\ ly k t (X + Y) = Y - sd k t X Y.
Proof. unfold lx, ly, sd; split; ring. Qed.

(** The last place in a box, and the first one. *)
Lemma leave k t b s : 0 <= t <= 1 -> cin b (lx k t s) (ly k t s) ->
  exists s1, s <= s1 /\ cin b (lx k t s1) (ly k t s1) /\ ((lx k t s1 = bx1 b /\ t < 1) \/ (ly k t s1 = by1 b /\ 0 < t)).
Proof.
  unfold cin, lx, ly; intros T [[a1 a2] [a3 a4]].
  destruct (Req_dec t 0) as [->|n0]; [exists (bx1 b - k); lra|].
  destruct (Req_dec t 1) as [->|n1]; [exists (by1 b + k); lra|].
  assert (E1 : (1 - t) * ((bx1 b - k) / (1 - t)) = bx1 b - k) by (field; lra).
  assert (E2 : t * ((by1 b + k) / t) = by1 b + k) by (field; lra).
  set (p := (bx1 b - k) / (1 - t)) in *. set (q := (by1 b + k) / t) in *. clearbody p q.
  assert (s <= p) by (apply (Rmult_le_reg_l (1 - t)); lra). assert (s <= q) by (apply (Rmult_le_reg_l t); lra).
  destruct (Rle_dec p q) as [L|L].
  - exists p. pose proof (Rmult_le_compat_l t _ _ ltac:(lra) L). pose proof (Rmult_le_compat_l t _ _ ltac:(lra) H). lra.
  - exists q. pose proof (Rmult_le_compat_l (1 - t) q p ltac:(lra) ltac:(lra)).
    pose proof (Rmult_le_compat_l (1 - t) _ _ ltac:(lra) H0). lra.
Qed.
Lemma enter k t b s : 0 <= t <= 1 -> cin b (lx k t s) (ly k t s) ->
  exists s1, s1 <= s /\ cin b (lx k t s1) (ly k t s1) /\ ((lx k t s1 = bx0 b /\ t < 1) \/ (ly k t s1 = by0 b /\ 0 < t)).
Proof.
  unfold cin, lx, ly; intros T [[a1 a2] [a3 a4]].
  destruct (Req_dec t 0) as [->|n0]; [exists (bx0 b - k); lra|].
  destruct (Req_dec t 1) as [->|n1]; [exists (by0 b + k); lra|].
  assert (E1 : (1 - t) * ((bx0 b - k) / (1 - t)) = bx0 b - k) by (field; lra).
  assert (E2 : t * ((by0 b + k) / t) = by0 b + k) by (field; lra).
  set (p := (bx0 b - k) / (1 - t)) in *. set (q := (by0 b + k) / t) in *. clearbody p q.
  assert (p <= s) by (apply (Rmult_le_reg_l (1 - t)); lra). assert (q <= s) by (apply (Rmult_le_reg_l t); lra).
  destruct (Rle_dec p q) as [L|L].
  - exists q. pose proof (Rmult_le_compat_l (1 - t) _ _ ltac:(lra) L).
    pose proof (Rmult_le_compat_l (1 - t) _ _ ltac:(lra) H0). lra.
  - exists p. pose proof (Rmult_le_compat_l t q p ltac:(lra) ltac:(lra)).
    pose proof (Rmult_le_compat_l t _ _ ltac:(lra) H). lra.
Qed.

(** A line meets a box when the upper left corner is not below it and the lower right one not above it. *)
Lemma meets k t b : 0 <= t <= 1 -> bx0 b <= bx1 b -> by0 b <= by1 b -> 0 <= sd k t (bx0 b) (by1 b) ->
  sd k t (bx1 b) (by0 b) <= 0 ->
  exists s, cin b (lx k t s) (ly k t s).
Proof.
  unfold cin, lx, ly, sd; intros T B1 B2 S1 S2.
  destruct (Req_dec t 0) as [->|n0]; [exists (bx0 b - k); lra|].
  destruct (Req_dec t 1) as [->|n1]; [exists (by0 b + k); lra|].
  assert (E1 : (1 - t) * ((bx0 b - k) / (1 - t)) = bx0 b - k) by (field; lra).
  assert (E2 : t * ((by0 b + k) / t) = by0 b + k) by (field; lra).
  set (p := (bx0 b - k) / (1 - t)) in *. set (q := (by0 b + k) / t) in *. clearbody p q.
  destruct (Rle_dec p q) as [L|L].
  - exists q. pose proof (Rmult_le_compat_l (1 - t) _ _ ltac:(lra) L). repeat split; try lra.
    apply (Rmult_le_reg_l t); [lra|]. replace (t * (k + (1 - t) * q)) with (t * k + (1 - t) * (t * q)) by ring.
      rewrite E2. lra.
  - exists p. pose proof (Rmult_le_compat_l t q p ltac:(lra) ltac:(lra)). repeat split; try lra.
    apply (Rmult_le_reg_l (1 - t)); [lra|]. replace ((1 - t) * (t * p - k)) with (t * ((1 - t) * p) - (1 - t) * k) by
      ring. rewrite E1. lra.
Qed.
Lemma meets_open k t b : 0 <= t <= 1 -> bx0 b < bx1 b -> by0 b < by1 b -> 0 < sd k t (bx0 b) (by1 b) ->
  sd k t (bx1 b) (by0 b) < 0 ->
  exists s, oin b (lx k t s) (ly k t s).
Proof.
  intros T B1 B2 S1 S2.
  assert (D : exists d, 0 < d /\ d <= sd k t (bx0 b) (by1 b) /\ d <= - sd k t (bx1 b) (by0 b) /\
    2 * d <= bx1 b - bx0 b /\ 2 * d <= by1 b - by0 b).
  { exists (Rmin (Rmin (sd k t (bx0 b) (by1 b)) (- sd k t (bx1 b) (by0 b))) (Rmin ((bx1 b - bx0 b) / 2) ((by1 b - by0
    b) / 2))).
    unfold Rmin. repeat destruct (Rle_dec _ _); lra. }
  destruct D as (d & D0 & D1 & D2 & D3 & D4).
  destruct (meets k t (RB (bx0 b + d) (by0 b + d) (bx1 b - d) (by1 b - d)) T) as [s H]; cbn [bx0 by0 bx1 by1]; try lra.
  - unfold sd in *. lra.
  - unfold sd in *. lra.
  - exists s. unfold cin in H; cbn [bx0 by0 bx1 by1] in H. unfold oin. lra.
Qed.

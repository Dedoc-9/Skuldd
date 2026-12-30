(* Line.v: one line between whole points against the wall: MEETS, TURNED, LINE_NUMBER, SAME_HIDDEN, SAME_FREE of
   ONEWALL_Statement.v. Written by the
   assistant (Claude Opus 5.6), 2026-12-26; in this form 2026-12-29. *)
From Coq Require Import ZArith Reals Lra Lia Psatz.
From MKF.onewall Require Import ONEWALL_Statement Plane Words.
Open Scope Z_scope.

(* which corner is the smaller one is settled by a sign *)
Lemma corner c a b : a <= b ->
  (0 <= c /\ Z.min (c * a) (c * b) = c * a /\ Z.max (c * a) (c * b) = c * b) \/ (c < 0 /\
    Z.min (c * a) (c * b) = c * b /\ Z.max (c * a) (c * b) = c * a).
Proof. intro H. destruct (Z_le_gt_dec 0 c); [left|right]; assert (c * a <= c * b \/ c * b <= c * a) by lia; split;
  try lia; split; nia. Qed.

(* the test with its two corners named by the signs *)
Lemma line_meets_iff px py qx qy x0 y0 x1 y1 : x0 <= x1 -> y0 <= y1 ->
  (line_meets px py qx qy x0 y0 x1 y1 <->
   (x0 <= px \/ x0 <= qx) /\ (px <= x1 \/ qx <= x1) /\ (y0 <= py \/ y0 <= qy) /\ (py <= y1 \/ qy <= y1) /\
   exists xa ya xb yb, (0 <= qx - px /\ ya = y0 /\ yb = y1 \/ qx - px < 0 /\ ya = y1 /\ yb = y0) /\ (0 <= qy - py /\
     xa = x1 /\ xb = x0 \/ qy - py < 0 /\ xa = x0 /\ xb = x1) /\
     (qx - px) * (ya - py) - (qy - py) * (xa - px) <= 0 /\ (qx - px) * (yb - py) - (qy - py) * (xb - px) >= 0).
Proof.
  intros X Y. unfold line_meets. cbv zeta.
  destruct (corner (qx - px) y0 y1 Y) as [(S1 & -> & ->)|(S1 & -> & ->)];
    destruct (corner (qy - py) x0 x1 X) as [(S2 & -> & ->)|(S2 & -> & ->)];
  (split; [ intros (B & C1 & C2); repeat (split; [lia|]) | intros (B1 & B2 & B3 & B4 & xa & ya & xb & yb & D1 & D2 & C1
    & C2); split; [lia|] ]).
  - exists x1, y0, x0, y1. split; [lia|]. split; [lia|]. split; lia.
  - destruct D1 as [(? & -> & ->)|(? & ? & ?)]; [|lia]. destruct D2 as [(? & -> & ->)|(? & ? & ?)]; [|lia]. split; lia.
  - exists x0, y0, x1, y1. split; [lia|]. split; [lia|]. split; lia.
  - destruct D1 as [(? & -> & ->)|(? & ? & ?)]; [|lia]. destruct D2 as [(? & ? & ?)|(? & -> & ->)]; [lia|]. split; lia.
  - exists x1, y1, x0, y0. split; [lia|]. split; [lia|]. split; lia.
  - destruct D1 as [(? & ? & ?)|(? & -> & ->)]; [lia|]. destruct D2 as [(? & -> & ->)|(? & ? & ?)]; [|lia]. split; lia.
  - exists x0, y1, x1, y0. split; [lia|]. split; [lia|]. split; lia.
  - destruct D1 as [(? & ? & ?)|(? & -> & ->)]; [lia|]. destruct D2 as [(? & ? & ?)|(? & -> & ->)]; [lia|]. split; lia.
Qed.

(* on the scale that is not doubled, over the reals *)
Definition met (px py qx qy x0 y0 x1 y1 : Z) : Prop := exists t : R, (0 <= t <= 1 /\
  IZR x0 <= IZR px + t * (IZR qx - IZR px) <= IZR x1 /\ IZR y0 <= IZR py + t * (IZR qy - IZR py) <= IZR y1)%R.
Lemma met_stops px py qx qy x0 y0 x1 y1 : met px py qx qy x0 y0 x1 y1 <->
  stops (wall x0 y0 x1 y1) (IZR (2 * px)) (IZR (2 * py)) (IZR (2 * qx)) (IZR (2 * qy)).
Proof.
  unfold met, stops. split; intros (t & T & H); exists t; (split; [exact T|]); [apply inside_iff |
    apply inside_iff in H];
  unfold wall, bx, by_, ba, bb in *; rewrite ?mult_IZR, ?plus_IZR, ?minus_IZR in *; lra.
Qed.

Lemma cross_R a b c d e f : (a - b) * (c - d) - (e - d) * (f - b) <= 0 ->
  ((IZR a - IZR b) * (IZR c - IZR d) - (IZR e - IZR d) * (IZR f - IZR b) <= 0)%R.
Proof. intro H. rewrite <- !minus_IZR, <- !mult_IZR, <- minus_IZR. now apply IZR_le. Qed.
Lemma cross_R' a b c d e f : (a - b) * (c - d) - (e - d) * (f - b) >= 0 ->
  (0 <= (IZR a - IZR b) * (IZR c - IZR d) - (IZR e - IZR d) * (IZR f - IZR b))%R.
Proof. intro H. rewrite <- !minus_IZR, <- !mult_IZR, <- minus_IZR. apply IZR_le. lia. Qed.
Lemma cross_Z a b c d e f : ((IZR a - IZR b) * (IZR c - IZR d) - (IZR e - IZR d) * (IZR f - IZR b) <= 0)%R ->
  (a - b) * (c - d) - (e - d) * (f - b) <= 0.
Proof. intro H. rewrite <- !minus_IZR, <- !mult_IZR, <- minus_IZR in H. now apply le_IZR. Qed.
Lemma cross_Z' a b c d e f : (0 <= (IZR a - IZR b) * (IZR c - IZR d) - (IZR e - IZR d) * (IZR f - IZR b))%R ->
  (a - b) * (c - d) - (e - d) * (f - b) >= 0.
Proof. intro H. rewrite <- !minus_IZR, <- !mult_IZR, <- minus_IZR in H. apply le_IZR in H. lia. Qed.

Lemma meets_met px py qx qy x0 y0 x1 y1 : x0 <= x1 -> y0 <= y1 -> line_meets px py qx qy x0 y0 x1 y1 ->
  met px py qx qy x0 y0 x1 y1.
Proof.
  intros X Y H. apply (line_meets_iff _ _ _ _ _ _ _ _ X Y) in H.
  destruct H as (B1 & B2 & B3 & B4 & xa & ya & xb & yb & D1 & D2 & C1 & C2). apply cross_R in C1. apply cross_R' in C2.
  pose proof (IZR_le _ _ X). pose proof (IZR_le _ _ Y).
  destruct D1 as [(S1 & -> & ->)|(S1 & -> & ->)]; destruct D2 as [(S2 & -> & ->)|(S2 & -> & ->)].
  - destruct (meets_up (IZR px) (IZR py) (IZR qx) (IZR qy) (IZR x0) (IZR y0) (IZR x1) (IZR y1)) as (t & T & P & Q);
    try lra; try (apply IZR_le; lia). exists t; repeat split; lra.
  - destruct (meets_up (IZR px) (- IZR py) (IZR qx) (- IZR qy) (IZR x0) (- IZR y1) (IZR x1) (- IZR y0)) as (t & T & P &
    Q); try lra; try (rewrite <- ?opp_IZR; apply IZR_le; lia). exists t; repeat split; lra.
  - destruct (meets_up (- IZR px) (IZR py) (- IZR qx) (IZR qy) (- IZR x1) (IZR y0) (- IZR x0) (IZR y1)) as (t & T & P &
    Q); try lra; try (rewrite <- ?opp_IZR; apply IZR_le; lia). exists t; repeat split; lra.
  - destruct (meets_up (- IZR px) (- IZR py) (- IZR qx) (- IZR qy) (- IZR x1) (- IZR y1) (- IZR x0) (- IZR y0)) as (t &
    T & P & Q); try lra; try (rewrite <- ?opp_IZR; apply IZR_le; lia). exists t; repeat split; lra.
Qed.

Lemma sign_le c a b : (0 <= c -> a <= b -> c * a <= c * b)%R. Proof. intros; nra. Qed.
Lemma sign_ge c a b : (c < 0 -> a <= b -> c * b <= c * a)%R. Proof. intros; nra. Qed.
Lemma met_meets px py qx qy x0 y0 x1 y1 : x0 <= x1 -> y0 <= y1 -> met px py qx qy x0 y0 x1 y1 ->
  line_meets px py qx qy x0 y0 x1 y1.
Proof.
  intros X Y (t & T & [P1 P2] & [Q1 Q2]). apply (line_meets_iff _ _ _ _ _ _ _ _ X Y).
  assert (N : forall a b c, (IZR a <= IZR b + t * (IZR c - IZR b))%R -> a <= b \/ a <= c).
  { intros a b c H. destruct (Z_le_gt_dec a b); [now left|]. destruct (Z_le_gt_dec a c); [now right|]. exfalso.
    pose proof (mix_lt (IZR b) (IZR c) (IZR a) t T (IZR_lt _ _ (Z.gt_lt _ _ g)) (IZR_lt _ _ (Z.gt_lt _ _ g0))). lra. }
  assert (M : forall a b c, (IZR b + t * (IZR c - IZR b) <= IZR a)%R -> b <= a \/ c <= a).
  { intros a b c H. destruct (Z_le_gt_dec b a); [now left|]. destruct (Z_le_gt_dec c a); [now right|]. exfalso.
    pose proof (mix_gt (IZR b) (IZR c) (IZR a) t T (IZR_lt _ _ (Z.gt_lt _ _ g)) (IZR_lt _ _ (Z.gt_lt _ _ g0))). lra. }
  split; [now apply N|]. split; [now apply M|]. split; [now apply N|]. split; [now apply M|].
  set (a := (IZR px + t * (IZR qx - IZR px))%R) in *. set (b := (IZR py + t * (IZR qy - IZR py))%R) in *.
  assert (Z : ((IZR qx - IZR px) * (b - IZR py) - (IZR qy - IZR py) * (a - IZR px) = 0)%R) by (unfold a, b; ring).
  assert (S : forall c, 0 <= c \/ c < 0) by lia.
  destruct (S (qx - px)) as [s1|s1]; destruct (S (qy - py)) as [s2|s2]; pose proof s1 as r1; pose proof s2 as r2;
    (apply IZR_le in r1 || apply IZR_lt in r1); (apply IZR_le in r2 || apply IZR_lt in r2); rewrite minus_IZR in r1, r2.
  - exists x1, y0, x0, y1. split; [lia|]. split; [lia|].
    pose proof (sign_le _ _ _ r1 Q1). pose proof (sign_le _ _ _ r1 Q2). pose proof (sign_le _ _ _ r2 P1).
      pose proof (sign_le _ _ _ r2 P2).
    split; [apply cross_Z | apply cross_Z']; lra.
  - exists x0, y0, x1, y1. split; [lia|]. split; [lia|].
    pose proof (sign_le _ _ _ r1 Q1). pose proof (sign_le _ _ _ r1 Q2). pose proof (sign_ge _ _ _ r2 P1).
      pose proof (sign_ge _ _ _ r2 P2).
    split; [apply cross_Z | apply cross_Z']; lra.
  - exists x1, y1, x0, y0. split; [lia|]. split; [lia|].
    pose proof (sign_ge _ _ _ r1 Q1). pose proof (sign_ge _ _ _ r1 Q2). pose proof (sign_le _ _ _ r2 P1).
      pose proof (sign_le _ _ _ r2 P2).
    split; [apply cross_Z | apply cross_Z']; lra.
  - exists x0, y1, x1, y0. split; [lia|]. split; [lia|].
    pose proof (sign_ge _ _ _ r1 Q1). pose proof (sign_ge _ _ _ r1 Q2). pose proof (sign_ge _ _ _ r2 P1).
      pose proof (sign_ge _ _ _ r2 P2).
    split; [apply cross_Z | apply cross_Z']; lra.
Qed.

Theorem meets_ok : MEETS.
Proof. intros px py qx qy x0 y0 x1 y1 X Y. rewrite <- met_stops. split; [now apply meets_met | now apply met_meets].
  Qed.

(* the same line from the other end *)
Lemma min_opp a b : Z.min (- a) (- b) = - Z.max a b. Proof. lia. Qed.
Lemma max_opp a b : Z.max (- a) (- b) = - Z.min a b. Proof. lia. Qed.
Theorem turned_ok : TURNED.
Proof.
Admitted.
Theorem turned_real : TURNED.
Proof.
  intros px py qx qy x0 y0 x1 y1. unfold line_meets. cbv zeta.
  replace ((px - qx) * y0) with (- ((qx - px) * y0)) by ring. replace ((px - qx) * y1) with (- ((qx - px) * y1)) by
    ring.
  replace ((py - qy) * x0) with (- ((qy - py) * x0)) by ring. replace ((py - qy) * x1) with (- ((qy - py) * x1)) by
    ring.
  rewrite !min_opp, !max_opp. replace ((px - qx) * qy - (py - qy) * qx) with (- ((qx - px) * py - (qy - py) * px)) by
    ring.
  generalize ((qx - px) * py - (qy - py) * px) (Z.min ((qx - px) * y0) ((qx - px) * y1)) (Z.max ((qx - px) * y0) ((qx -
    px) * y1)) (Z.min ((qy - py) * x0) ((qy - py) * x1)) (Z.max ((qy - py) * x0) ((qy - py) * x1)).
  intros. rewrite (Z.max_comm qx px), (Z.min_comm qx px), (Z.max_comm qy py), (Z.min_comm qy py). split;
    intros (A & B & C); (split; [exact A|]; lia).
Qed.
(* the five numbers under line_number one by one *)
Lemma five n a b c d : Z.max (Z.max n (Z.max a b)) (Z.max c d) > 0 <-> n > 0 \/ a > 0 \/ b > 0 \/ c > 0 \/ d > 0.
  Proof. lia. Qed.
Lemma low a b p q : a + b - (b - a) - Z.max (2 * p) (2 * q) > 0 <-> Z.max p q < a. Proof. lia. Qed.
Lemma high a b p q : Z.min (2 * p) (2 * q) - (a + b + (b - a)) > 0 <-> Z.min p q > b. Proof. lia. Qed.
Lemma one_of (N D C : Prop) : D \/ ~ D -> (N <-> ~ C) -> (N \/ D <-> ~ (~ D /\ C)). Proof. tauto. Qed.
Theorem line_number_ok : LINE_NUMBER.
Proof.
  intros px py qx qy x0 y0 x1 y1 X Y. unfold line_number, line_meets, wall, bx, by_, ba, bb. cbv zeta.
  set (u := qx - px). set (v := qy - py). rewrite five, !low, !high. apply one_of.
  { generalize (Z.max px qx) (Z.min px qx) (Z.max py qy) (Z.min py qy). clear. intros. lia. }
  replace (u * (y0 + y1 - 2 * py) - v * (x0 + x1 - 2 * px)) with (u * y0 + u * y1 - (v * x0 + v * x1) - 2 * (u * py - v
    * px)) by ring.
  assert (A : forall c a b, a <= b -> (Z.min (c * a) (c * b) = c * a /\ Z.max (c * a) (c * b) = c * b /\
    Z.abs c * (b - a) = c * b - c * a) \/
                                    (Z.min (c * a) (c * b) = c * b /\ Z.max (c * a) (c * b) = c * a /\
                                      Z.abs c * (b - a) = c * a - c * b)).
  { intros c a b L. destruct (corner c a b L) as [(S & E1 & E2)|(S & E1 & E2)]; [left; rewrite Z.abs_eq by lia |
    right; rewrite Z.abs_neq by lia]; (split; [exact E1|split; [exact E2|ring]]). }
  destruct (A u y0 y1 Y) as [(-> & -> & ->)|(-> & -> & ->)]; destruct (A v x0 x1 X) as [(-> & -> & ->)|(-> & -> & ->)];
    generalize (u * y0) (u * y1) (v * x0) (v * x1) (u * py - v * px); clear; intros; lia.
Qed.

Lemma holds_inside B x y : holds B x y -> inside B (IZR (2 * x)) (IZR (2 * y)).
Proof.
  intros [H1 H2]. apply inside_iff. rewrite <- !minus_IZR, <- !opp_IZR. repeat split; apply IZR_le; lia.
Qed.
Lemma wall_box x0 y0 x1 y1 : x0 <= x1 -> y0 <= y1 -> is_box (wall x0 y0 x1 y1).
Proof. unfold is_box, wall, ba, bb. lia. Qed.
Theorem same_hidden_ok : SAME_HIDDEN.
Proof.
  intros v e x0 y0 x1 y1 Bv Be X Y H px py qx qy Hv He. apply meets_ok; [exact X | exact Y |].
  apply (hidden_ok v e); auto using wall_box, holds_inside.
Qed.
Theorem same_free_ok : SAME_FREE.
Proof.
  intros v e x0 y0 x1 y1 Bv Be X Y H px py qx qy Hv He M. apply (meets_ok _ _ _ _ _ _ _ _ X Y) in M. revert M.
  apply (free_ok v e); auto using wall_box, holds_inside.
Qed.

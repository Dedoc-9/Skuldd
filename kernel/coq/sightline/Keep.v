(* Keep.v: a line that moves without passing over a corner stays free. Written by the assistant (Claude Opus 5.6),
   2026-12-27; in this form 2026-12-29. *)
From Coq Require Import Reals Lra List.
From MKF.sightline Require Import Plane.
Import ListNotations.
Open Scope R_scope.

Definition sides (xs ys : list R) (b : rbox) : Prop := In (bx0 b) xs /\ In (bx1 b) xs /\ In (by0 b) ys /\ In (by1 b) ys.
Definition kept (xs ys : list R) (k t k' t' : R) : Prop := forall X Y, In X xs -> In Y ys ->
  (0 <= sd k t X Y -> 0 <= sd k' t' X Y) /\ (sd k t X Y <= 0 -> sd k' t' X Y <= 0).
Definition free_on (P Q : rbox) (W : list rbox) (k t a b : R) : Prop := a <= b /\ cin P (lx k t a) (ly k t a) /\
  cin Q (lx k t b) (ly k t b) /\
  forall s, a <= s <= b -> forall w, In w W -> ~ oin w (lx k t s) (ly k t s).

Lemma neg (xs ys : list R) (k t k' t' : R) (K : kept xs ys k t k' t') X Y : In X xs -> In Y ys -> sd k' t' X Y < 0 ->
  sd k t X Y < 0.
Proof. intros A B C. destruct (K X Y A B) as [D _]. destruct (Rlt_dec (sd k t X Y) 0); [assumption|].
  specialize (D ltac:(lra)). lra. Qed.
Lemma pos (xs ys : list R) (k t k' t' : R) (K : kept xs ys k t k' t') X Y : In X xs -> In Y ys -> 0 < sd k' t' X Y ->
  0 < sd k t X Y.
Proof. intros A B C. destruct (K X Y A B) as [_ D]. destruct (Rlt_dec 0 (sd k t X Y)); [assumption|].
  specialize (D ltac:(lra)). lra. Qed.

Lemma still_meets (xs ys : list R) (k t k' t' : R) (T : 0 <= t <= 1) (T' : 0 <= t' <= 1) (K : kept xs ys k t k' t') B s
  : sides xs ys B -> cin B (lx k t s) (ly k t s) -> exists s', cin B (lx k' t' s') (ly k' t' s').
Proof.
  intros (A1 & A2 & A3 & A4) C. unfold cin in C. apply meets; try lra.
  - apply K; auto. apply (sd_ge k t s); lra.
  - apply K; auto. apply (sd_le k t s); lra.
Qed.

(** The way from P to Q on the new line runs in the same direction, if every point that P and Q share lies in an open
    wall (N). *)
Lemma same_order (P Q : rbox) (W : list rbox) (xs ys : list R) (HP : sides xs ys P) (HQ : sides xs ys Q) (HW : forall
  w, In w W -> sides xs ys w) (N : forall x y, cin P x y -> cin Q x y -> exists w, In w W /\
  oin w x y) (k t k' t' a b : R) (T : 0 <= t <= 1) (T' : 0 <= t' <= 1) (K : kept xs ys k t k' t') (F : free_on P Q W k
  t a b) p q : cin P (lx k' t' p) (ly k' t' p) -> cin Q (lx k' t' q) (ly k' t' q) -> p <= q.
Proof.
  intros CP CQ. destruct (Rle_dec p q) as [|G]; [assumption|exfalso]. destruct (mono k' t' q p T' ltac:(lra)) as [G1
    G2].
  destruct (F) as (ab & FP & FQ & FW). destruct (HP) as (P1 & P2 & P3 & P4). destruct (HQ) as (Q1 & Q2 & Q3 & Q4).
  destruct (leave k t P a T FP) as (u & U1 & U2 & U3). destruct (enter k t Q b T FQ) as (v & V1 & V2 & V3).
  assert (O : u < v).
  { destruct (Rlt_dec u v) as [|O]; [assumption|exfalso]. set (m := Rmax a v).
    assert (M : a <= m <= b /\ v <= m <= u) by (unfold m, Rmax; destruct (Rle_dec a v); lra). clearbody m.
    destruct (mono k t a m T ltac:(lra)), (mono k t m u T ltac:(lra)), (mono k t v m T ltac:(lra)), (mono k t m b T
      ltac:(lra)).
    destruct (N (lx k t m) (ly k t m)) as (w & I & J); [unfold cin in *; lra|unfold cin in *; lra|].
      exact (FW m ltac:(lra) w I J). }
  assert (Fu := FW u ltac:(lra)). assert (Fv := FW v ltac:(lra)).
  destruct (mono k t u v T ltac:(lra)) as [M1 M2]. unfold cin in *.
  destruct (Rlt_dec (bx1 P) (bx0 Q)) as [|X]; [lra|]. destruct (Rlt_dec (by1 P) (by0 Q)) as [|Y]; [lra|].
  destruct U3 as [[U3 u3]|[U3 u3]], V3 as [[V3 v3]|[V3 v3]].
  - pose proof (Rmult_lt_compat_l (1 - t) u v ltac:(lra) O). unfold lx in U3, V3. lra.
  - assert (ly k t u < ly k t v) by (pose proof (Rmult_lt_compat_l t u v ltac:(lra) O); unfold ly; lra).
    destruct (N (bx1 P) (by0 Q)) as (w & I & J); [lra|lra|]. destruct (HW w I) as (W1 & W2 & W3 & W4).
    specialize (Fu w I). specialize (Fv w I). unfold oin in *.
    assert (A : ly k t u <= by0 w) by (destruct (Rle_dec (ly k t u) (by0 w)); [assumption|exfalso; apply Fu; lra]).
    assert (B : bx1 w <= lx k t v) by (destruct (Rle_dec (bx1 w) (lx k t v)); [assumption|exfalso; apply Fv; lra]).
    assert (C : 0 <= sd k t (bx1 w) (by0 w)).
    { destruct (Rle_dec 0 (sd k t (bx1 w) (by0 w))) as [|C]; [assumption|exfalso].
      destruct (at_corner k t (bx1 w) (by0 w)) as [C1 C2].
      set (m := bx1 w + by0 w) in *. assert (u < m) by (destruct (Rlt_dec u m);
        [assumption|destruct (mono k t m u T ltac:(lra)); lra]).
      assert (m < v) by (destruct (Rlt_dec m v); [assumption|destruct (mono k t v m T ltac:(lra)); lra]).
      destruct (mono k t u m T ltac:(lra)), (mono k t m v T ltac:(lra)). apply (FW m ltac:(lra) w I). unfold oin. lra. }
    apply K in C; auto. destruct (Rle_dec (ly k' t' p) (by0 w)); [lra|].
      pose proof (sd_lt k' t' p (bx1 w) (by0 w) T' ltac:(lra) ltac:(lra)). lra.
  - assert (lx k t u < lx k t v) by (pose proof (Rmult_lt_compat_l (1 - t) u v ltac:(lra) O); unfold lx; lra).
    destruct (N (bx0 Q) (by1 P)) as (w & I & J); [lra|lra|]. destruct (HW w I) as (W1 & W2 & W3 & W4).
    specialize (Fu w I). specialize (Fv w I). unfold oin in *.
    assert (A : lx k t u <= bx0 w) by (destruct (Rle_dec (lx k t u) (bx0 w)); [assumption|exfalso; apply Fu; lra]).
    assert (B : by1 w <= ly k t v) by (destruct (Rle_dec (by1 w) (ly k t v)); [assumption|exfalso; apply Fv; lra]).
    assert (C : sd k t (bx0 w) (by1 w) <= 0).
    { destruct (Rle_dec (sd k t (bx0 w) (by1 w)) 0) as [|C]; [assumption|exfalso].
      destruct (at_corner k t (bx0 w) (by1 w)) as [C1 C2].
      set (m := bx0 w + by1 w) in *. assert (u < m) by (destruct (Rlt_dec u m);
        [assumption|destruct (mono k t m u T ltac:(lra)); lra]).
      assert (m < v) by (destruct (Rlt_dec m v); [assumption|destruct (mono k t v m T ltac:(lra)); lra]).
      destruct (mono k t u m T ltac:(lra)), (mono k t m v T ltac:(lra)). apply (FW m ltac:(lra) w I). unfold oin. lra. }
    apply K in C; auto. destruct (Rle_dec (lx k' t' p) (bx0 w)); [lra|].
      pose proof (sd_gt k' t' p (bx0 w) (by1 w) T' ltac:(lra) ltac:(lra)). lra.
  - pose proof (Rmult_lt_compat_l t u v ltac:(lra) O). unfold ly in U3, V3. lra.
Qed.

Theorem stays_free (P Q : rbox) (W : list rbox) (xs ys : list R) (HP : sides xs ys P) (HQ : sides xs ys Q) (HW : forall
  w, In w W -> sides xs ys w) (N : forall x y, cin P x y -> cin Q x y -> exists w, In w W /\
  oin w x y) (k t k' t' a b : R) (T : 0 <= t <= 1) (T' : 0 <= t' <= 1) (K : kept xs ys k t k' t') (F : free_on P Q W k
  t a b) : exists a' b', free_on P Q W k' t' a' b'.
Proof.
  destruct (F) as (ab & FP & FQ & FW). destruct (HP) as (P1 & P2 & P3 & P4). destruct (HQ) as (Q1 & Q2 & Q3 & Q4).
  destruct ((still_meets xs ys k t k' t' T T' K) P a HP FP) as [p0 C].
    destruct (leave k' t' P p0 T' C) as (p & _ & Cp & Lp). clear C p0.
  destruct ((still_meets xs ys k t k' t' T T' K) Q b HQ FQ) as [q0 C].
    destruct (enter k' t' Q q0 T' C) as (q & _ & Cq & Lq). clear C q0.
  exists p, q. pose proof ((same_order P Q W xs ys HP HQ HW N k t k' t' a b T T' K F) p q Cp Cq) as pq. split;
    [exact pq|split; [exact Cp|split; [exact Cq|]]].
  intros s S w I J. destruct (HW w I) as (W1 & W2 & W3 & W4).
  destruct (mono k' t' p s T' ltac:(lra)) as [M1 M2]. destruct (mono k' t' s q T' ltac:(lra)) as [M3 M4].
    unfold oin in J.
  (* the old line passes through this wall as well *)
  assert (E : exists z, oin w (lx k t z) (ly k t z)).
  { apply meets_open; try lra.
    - apply (pos xs ys k t k' t' K); auto. apply (sd_gt k' t' s); lra.
    - apply (neg xs ys k t k' t' K); auto. apply (sd_lt k' t' s); lra. }
  destruct E as [z Z]. destruct (Rle_dec a z) as [az|az]; [destruct (Rle_dec z b) as [zb|zb]|].
  - exact (FW z ltac:(lra) w I Z).
  - (* the old line meets the wall behind its point in Q *)
    destruct (mono k t b z T ltac:(lra)) as [M5 M6]. apply (FW b ltac:(lra) w I). unfold cin, oin in *.
    destruct Lq as [[Lq lq]|[Lq lq]].
    + assert (S1 : sd k' t' (bx0 Q) (by0 w) < 0).
      { rewrite (sd_at k' t' q). rewrite Lq. pose proof (Rmult_lt_0_compat (1 - t') (ly k' t' q - by0 w) ltac:(lra)
        ltac:(lra)). lra. }
      apply (neg xs ys k t k' t' K) in S1; auto. destruct (Rlt_dec (by0 w) (ly k t b)); [lra|].
        pose proof (sd_ge k t b (bx0 Q) (by0 w) T ltac:(lra) ltac:(lra)). lra.
    + assert (S1 : 0 < sd k' t' (bx0 w) (by0 Q)).
      { rewrite (sd_at k' t' q). rewrite Lq. pose proof (Rmult_lt_0_compat t' (lx k' t' q - bx0 w) ltac:(lra)
        ltac:(lra)). lra. }
      apply (pos xs ys k t k' t' K) in S1; auto. destruct (Rlt_dec (bx0 w) (lx k t b)); [lra|].
        pose proof (sd_le k t b (bx0 w) (by0 Q) T ltac:(lra) ltac:(lra)). lra.
  - (* the old line meets the wall before its point in P *)
    destruct (mono k t z a T ltac:(lra)) as [M5 M6]. apply (FW a ltac:(lra) w I). unfold cin, oin in *.
    destruct Lp as [[Lp lp]|[Lp lp]].
    + assert (S1 : 0 < sd k' t' (bx1 P) (by1 w)).
      { rewrite (sd_at k' t' p). rewrite Lp. pose proof (Rmult_lt_0_compat (1 - t') (by1 w - ly k' t' p) ltac:(lra)
        ltac:(lra)). lra. }
      apply (pos xs ys k t k' t' K) in S1; auto. destruct (Rlt_dec (ly k t a) (by1 w)); [lra|].
        pose proof (sd_le k t a (bx1 P) (by1 w) T ltac:(lra) ltac:(lra)). lra.
    + assert (S1 : sd k' t' (bx1 w) (by1 P) < 0).
      { rewrite (sd_at k' t' p). rewrite Lp. pose proof (Rmult_lt_0_compat t' (bx1 w - lx k' t' p) ltac:(lra)
        ltac:(lra)). lra. }
      apply (neg xs ys k t k' t' K) in S1; auto. destruct (Rlt_dec (lx k t a) (bx1 w)); [lra|].
        pose proof (sd_ge k t a (bx1 w) (by1 P) T ltac:(lra) ltac:(lra)). lra.
Qed.


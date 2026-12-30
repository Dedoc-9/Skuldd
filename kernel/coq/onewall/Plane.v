(* Plane.v: plain geometry over the real numbers for ONEWALL_Statement.v, whose words do not occur here. Written by the
   assistant (Claude Opus 5.6), 2026-12-26; in this form 2026-12-29. *)
From Coq Require Import Reals Lra Psatz.
Open Scope R_scope.

Lemma rabs_le a m : Rabs a <= m <-> - m <= a <= m.
Proof. unfold Rabs; destruct (Rcase_abs a); split; lra. Qed.

(* a point on the way from a to b that lies between lo and hi *)
Lemma on_the_way a b lo hi : lo <= hi -> (a <= hi /\ lo <= b) \/ (b <= hi /\ lo <= a) ->
  exists s, 0 <= s <= 1 /\ lo <= a + s * (b - a) <= hi.
Proof.
  intros L D.
  destruct (Rle_dec lo a) as [la|la]; destruct (Rle_dec a hi) as [ah|ah];
  [ exists 0; lra | | | exfalso; lra ];
  (destruct (Rle_dec lo b) as [lb|lb]; destruct (Rle_dec b hi) as [bh|bh]; [ exists 1; lra | | | ]); try (exfalso; lra).
  - assert (N : b - a < 0) by lra. exists ((hi - a) / (b - a)).
    assert (E : a + (hi - a) / (b - a) * (b - a) = hi) by (field; lra). rewrite E.
    split; [split | lra].
    + apply Rmult_le_reg_r with (a - b); [lra|]. replace ((hi - a) / (b - a) * (a - b)) with (a - hi) by (field;
      lra). lra.
    + apply Rmult_le_reg_r with (a - b); [lra|]. replace ((hi - a) / (b - a) * (a - b)) with (a - hi) by (field;
      lra). lra.
  - assert (N : 0 < b - a) by lra. exists ((lo - a) / (b - a)).
    assert (E : a + (lo - a) / (b - a) * (b - a) = lo) by (field; lra). rewrite E.
    split; [split | lra].
    + apply Rmult_le_reg_r with (b - a); [lra|]. replace ((lo - a) / (b - a) * (b - a)) with (lo - a) by (field;
      lra). lra.
    + apply Rmult_le_reg_r with (b - a); [lra|]. replace ((lo - a) / (b - a) * (b - a)) with (lo - a) by (field;
      lra). lra.
Qed.

Lemma mix a b m t : 0 <= t <= 1 -> - m <= a <= m -> - m <= b <= m -> - m <= (1 - t) * a + t * b <= m.
Proof. intros; split; nra. Qed.
Lemma prod_le c w m : 0 <= c -> - m <= w <= m -> - (c * m) <= c * w <= c * m.
Proof. intros; split; nra. Qed.

(* The wall's centre is the origin, its half widths are dx and dy. The boxes' centres are (X, Y) and (X+U, Y+V);
   one half width bounds both boxes.
   The line comes from below and ends above. One wall that the middle line meets by a wide enough margin is met by
     every line. *)
Lemma hidden_up X Y U V p q u z mx my dx dy :
  0 <= dx -> 0 <= dy -> 0 <= U -> 0 < V ->
  - (U * (dy - my) + V * (dx - mx)) <= V * X - U * Y <= U * (dy - my) + V * (dx - mx) ->
  - mx <= p - X <= mx -> - my <= q - Y <= my -> - mx <= u - (X + U) <= mx -> - my <= z - (Y + V) <= my ->
  q < - dy -> dy < z ->
  exists t, 0 <= t <= 1 /\ - dx <= p + t * (u - p) <= dx /\ - dy <= q + t * (z - q) <= dy.
Proof.
  intros Dx Dy HU HV C Hp Hq Hu Hz L H.
  assert (W : forall t, 0 <= t <= 1 -> exists w1 w2, - mx <= w1 <= mx /\ - my <= w2 <= my /\
              V * (p + t * (u - p)) = (V * X - U * Y) + U * (q + t * (z - q)) - U * w2 + V * w1).
  { intros t T. exists ((1 - t) * (p - X) + t * (u - (X + U))), ((1 - t) * (q - Y) + t * (z - (Y + V))).
    split; [now apply mix|]. split; [now apply mix|]. ring. }
  assert (N : 0 < z - q) by lra.
  set (t1 := (- dy - q) / (z - q)). set (t2 := (dy - q) / (z - q)).
  assert (E1 : t1 * (z - q) = - dy - q) by (unfold t1; field; lra).
  assert (E2 : t2 * (z - q) = dy - q) by (unfold t2; field; lra).
  assert (T1 : 0 <= t1 <= 1) by (split; nra). assert (T2 : 0 <= t2 <= 1) by (split; nra).
  assert (A1 : p + t1 * (u - p) <= dx).
  { destruct (W t1 T1) as (w1 & w2 & B1 & B2 & E). rewrite E1 in E.
    pose proof (prod_le U w2 my HU B2). pose proof (prod_le V w1 mx (Rlt_le _ _ HV) B1).
    apply Rmult_le_reg_l with V; [exact HV|]. rewrite E. lra. }
  assert (A2 : - dx <= p + t2 * (u - p)).
  { destruct (W t2 T2) as (w1 & w2 & B1 & B2 & E). rewrite E2 in E.
    pose proof (prod_le U w2 my HU B2). pose proof (prod_le V w1 mx (Rlt_le _ _ HV) B1).
    apply Rmult_le_reg_l with V; [exact HV|]. rewrite E. lra. }
  destruct (on_the_way (p + t1 * (u - p)) (p + t2 * (u - p)) (- dx) dx) as (s & S & P); [lra | left; lra |].
  exists (t1 + s * (t2 - t1)). split; [split; nra|]. split.
  - replace (p + (t1 + s * (t2 - t1)) * (u - p)) with (p + t1 * (u - p) + s * (p + t2 * (u - p) - (p + t1 * (u - p))))
    by ring. exact P.
  - replace (q + (t1 + s * (t2 - t1)) * (z - q)) with (q + (1 - s) * (t1 * (z - q)) + s * (t2 * (z - q))) by ring.
    rewrite E1, E2. split; nra.
Qed.

(* the same without a sign for U, and from either side *)
Lemma hidden_axis X Y U V p q u z mx my dx dy :
  0 <= dx -> 0 <= dy ->
  Rabs (V * X - U * Y) <= Rabs U * (dy - my) + Rabs V * (dx - mx) ->
  - mx <= p - X <= mx -> - my <= q - Y <= my -> - mx <= u - (X + U) <= mx -> - my <= z - (Y + V) <= my ->
  (q < - dy /\ dy < z /\ 0 < V) \/ (z < - dy /\ dy < q /\ V < 0) ->
  exists t, 0 <= t <= 1 /\ - dx <= p + t * (u - p) <= dx /\ - dy <= q + t * (z - q) <= dy.
Proof.
  intros Dx Dy C Hp Hq Hu Hz D. apply rabs_le in C.
  destruct D as [(L & H & HV)|(L & H & HV)]; destruct (Rle_dec 0 U) as [HU|HU].
  - rewrite (Rabs_right U), (Rabs_right V) in C by lra.
    apply (hidden_up X Y U V p q u z mx my dx dy); assumption || lra.
  - rewrite (Rabs_left U), (Rabs_right V) in C by lra.
    destruct (hidden_up (- X) Y (- U) V (- p) q (- u) z mx my dx dy) as (t & T & P & Q); try lra. exists t;
      repeat split; lra.
  - rewrite (Rabs_right U), (Rabs_left V) in C by lra.
    destruct (hidden_up X (- Y) U (- V) p (- q) u (- z) mx my dx dy) as (t & T & P & Q); try lra. exists t;
      repeat split; lra.
  - rewrite (Rabs_left U), (Rabs_left V) in C by lra.
    destruct (hidden_up (- X) (- Y) (- U) (- V) (- p) (- q) (- u) (- z) mx my dx dy) as (t & T & P & Q); try lra.
      exists t; repeat split; lra.
Qed.

(* a line that rises to the right against a box: four comparisons and the signs at two corners decide *)
Lemma meets_up p q u z x0 y0 x1 y1 : x0 <= x1 -> y0 <= y1 -> p <= u -> q <= z ->
  p <= x1 -> x0 <= u -> q <= y1 -> y0 <= z ->
  (u - p) * (y0 - q) - (z - q) * (x1 - p) <= 0 -> 0 <= (u - p) * (y1 - q) - (z - q) * (x0 - p) ->
  exists t, 0 <= t <= 1 /\ x0 <= p + t * (u - p) <= x1 /\ y0 <= q + t * (z - q) <= y1.
Proof.
  intros X Y PU QZ A1 A2 A3 A4 C1 C2.
  assert (F : forall a b lo, a <= b -> lo <= b -> exists s, 0 <= s <= 1 /\ lo <= a + s * (b - a) /\
    (s = 0 \/ (0 < b - a /\ s * (b - a) = lo - a))).
  { intros a b lo AB LB. destruct (Rle_dec lo a) as [l|l]; [exists 0; repeat split; try lra; now left|].
    assert (N : 0 < b - a) by lra. exists ((lo - a) / (b - a)). assert (E : (lo - a) / (b - a) * (b - a) = lo - a) by
      (field; lra).
    repeat split; [ | | rewrite E; lra | right; now split]; apply Rmult_le_reg_r with (b - a); try exact N;
      rewrite ?E; lra. }
  destruct (F p u x0 PU A2) as (s & S & Ls & Es). destruct (F q z y0 QZ A4) as (r & R & Lr & Er).
  destruct (Rle_dec s r) as [SR|SR].
  - exists r. split; [exact R|]. assert (0 <= (r - s) * (u - p)) by (apply Rmult_le_pos; lra). split; [split;
    [lra|]|split; [lra|]].
    + destruct Er as [->|(N & E)]; [lra|]. apply Rmult_le_reg_r with (z - q); [exact N|].
      replace ((p + r * (u - p)) * (z - q)) with (p * (z - q) + (u - p) * (r * (z - q))) by ring. rewrite E. lra.
    + destruct Er as [->|(N & E)]; [lra|]. rewrite E. lra.
  - exists s. split; [exact S|]. assert (0 <= (s - r) * (z - q)) by (apply Rmult_le_pos; lra). split; [split;
    [lra|]|split; [lra|]].
    + destruct Es as [->|(N & E)]; [lra|]. rewrite E. lra.
    + destruct Es as [->|(N & E)]; [lra|]. apply Rmult_le_reg_r with (u - p); [exact N|].
      replace ((q + s * (z - q)) * (u - p)) with (q * (u - p) + (z - q) * (s * (u - p))) by ring. rewrite E. lra.
Qed.

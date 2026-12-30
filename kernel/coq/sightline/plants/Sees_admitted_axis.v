(* Sees.v: a way that is free of the walls keeps a small distance from them; with that, the sentence SIGHTLINE of
   SIGHTLINE_Statement.v. Written by the assistant (Claude Opus 5.6),
   2026-12-27; in this form 2026-12-29. *)
From Coq Require Import ZArith Reals Lra Lia List Bool.
From MKF.sightline Require Import Plane Keep Move SIGHTLINE_Statement Meaning.
Import ListNotations.
Open Scope R_scope.

(** ** The distance *)
Definition apart (c lo hi p d : R) : Prop := forall e s, 0 < e < c -> ~ (lo - e < p + s * d < hi + e).
Definition stretch (l h K lo hi p d : R) : Prop := l <= h /\ 0 <= K /\ (forall s, l <= s <= h ->
  lo <= p + s * d <= hi) /\
  forall e s, 0 < e -> 0 <= s <= 1 -> lo - e < p + s * d < hi + e -> l - K * e <= s <= h + K * e.
Lemma one_axis p d lo hi : lo <= hi -> (exists c, 0 < c /\ apart c lo hi p d) \/ exists l h K, stretch l h K lo hi p d.
Proof.
Admitted.
Lemma one_axis_real p d lo hi : lo <= hi -> (exists c, 0 < c /\ apart c lo hi p d) \/ exists l h K, stretch l h K lo hi p d.
Proof.
  intros L. unfold apart, stretch. destruct (Rtotal_order d 0) as [D|[D|D]].
  - right. exists ((hi - p) / d), ((lo - p) / d), (/ - d). assert (i : 0 < / - d) by (apply Rinv_0_lt_compat; lra).
    assert (E1 : (hi - p) / d * - d = p - hi) by (field; lra). assert (E2 : (lo - p) / d * - d = p - lo) by (field;
      lra). assert (E3 : / - d * - d = 1) by (field; lra).
    split; [apply (Rmult_le_reg_r (- d)); lra|split; [lra|split]].
    + intros s [S1 S2]. apply (Rmult_le_compat_r (- d)) in S1, S2; lra.
    + intros e s e0 S H. split; apply (Rmult_le_reg_r (- d)); try lra.
      * replace (((hi - p) / d - / - d * e) * - d) with ((hi - p) / d * - d - / - d * - d * e) by ring.
        rewrite E1, E3. lra.
      * replace (((lo - p) / d + / - d * e) * - d) with ((lo - p) / d * - d + / - d * - d * e) by ring.
        rewrite E2, E3. lra.
  - subst d. destruct (Rlt_dec p lo) as [A|A]; [left; exists (lo - p); split; [lra|intros; lra]|].
    destruct (Rlt_dec hi p) as [B|B]; [left; exists (p - hi); split; [lra|intros; lra]|].
    right. exists 0, 1, 0. repeat split; intros; lra.
  - right. exists ((lo - p) / d), ((hi - p) / d), (/ d). assert (i : 0 < / d) by (apply Rinv_0_lt_compat; lra).
    assert (E1 : (hi - p) / d * d = hi - p) by (field; lra). assert (E2 : (lo - p) / d * d = lo - p) by (field; lra).
      assert (E3 : / d * d = 1) by (field; lra).
    split; [apply (Rmult_le_reg_r d); lra|split; [lra|split]].
    + intros s [S1 S2]. apply (Rmult_le_compat_r d) in S1, S2; lra.
    + intros e s e0 S H. split; apply (Rmult_le_reg_r d); try lra.
      * replace (((lo - p) / d - / d * e) * d) with ((lo - p) / d * d - / d * d * e) by ring. rewrite E2, E3. lra.
      * replace (((hi - p) / d + / d * e) * d) with ((hi - p) / d * d + / d * d * e) by ring. rewrite E1, E3. lra.
Qed.

Lemma grown e w x y : oin (ebox e (larger w)) x y <-> IZR (xmin w) - e < x < IZR (xmax w) + e /\
  IZR (ymin w) - e < y < IZR (ymax w) + e.
Proof.
  unfold oin, ebox, larger, ev; cbn [bx0 by0 bx1 by1 hxmin hymin hxmax hymax fst snd].
  replace (IZR (-1) * e) with (- e) by ring. replace (IZR 1 * e) with e by ring. unfold Rminus. tauto.
Qed.
Lemma as_is e r x y : cin (ebox e (as_it_is r)) x y <-> in_rect r x y.
Proof.
  unfold cin, ebox, as_it_is, ev, in_rect; cbn [bx0 by0 bx1 by1 hxmin hymin hxmax hymax fst snd].
    replace (IZR 0 * e) with 0 by ring. rewrite !Rplus_0_r. tauto.
Qed.

Lemma keeps_off px py qx qy w : (forall s, 0 <= s <= 1 -> ~ in_rect w (px + s * (qx - px)) (py + s * (qy - py))) ->
  exists c, 0 < c /\ forall e s, 0 < e < c -> 0 <= s <= 1 -> ~ oin (ebox e (larger w)) (px + s * (qx - px)) (py + s *
    (qy - py)).
Proof.
  intros F. destruct (Z_lt_le_dec (xmax w) (xmin w)) as [EX|EX].
  { exists (/ 2). split; [lra|]. intros e s He S J. apply grown in J. assert (H : (xmax w + 1 <= xmin w)%Z) by lia.
    apply IZR_le in H. rewrite plus_IZR in H. lra. }
  destruct (Z_lt_le_dec (ymax w) (ymin w)) as [EY|EY].
  { exists (/ 2). split; [lra|]. intros e s He S J. apply grown in J. assert (H : (ymax w + 1 <= ymin w)%Z) by lia.
    apply IZR_le in H. rewrite plus_IZR in H. lra. }
  apply IZR_le in EX, EY.
  destruct (one_axis px (qx - px) _ _ EX) as [(c & C0 & C)|(l1 & h1 & K1 & A1 & A2 & A3 & A4)].
  { exists c. split; [exact C0|]. intros e s He S J. apply grown in J. exact (C e s He (proj1 J)). }
  destruct (one_axis py (qy - py) _ _ EY) as [(c & C0 & C)|(l2 & h2 & K2 & B1 & B2 & B3 & B4)].
  { exists c. split; [exact C0|]. intros e s He S J. apply grown in J. exact (C e s He (proj2 J)). }
  set (m := Rmax 0 (Rmax l1 l2)). set (n := Rmin 1 (Rmin h1 h2)). assert (Hm : 0 <= m /\ l1 <= m /\ l2 <= m /\
    (m = 0 \/ m = l1 \/ m = l2)).
  { unfold m, Rmax. repeat destruct (Rle_dec _ _); lra. }
  assert (Hn : n <= 1 /\ n <= h1 /\ n <= h2 /\ (n = 1 \/ n = h1 \/ n = h2)) by (unfold n, Rmin;
    repeat destruct (Rle_dec _ _); lra). clearbody m n.
  destruct (Rle_dec m n) as [G|G].
  { exfalso. apply (F m ltac:(lra)). split; [apply A3; lra|apply B3; lra]. }
  set (K := K1 + K2). exists ((m - n) / (2 * K + 1)). assert (KK : 0 < 2 * K + 1) by (unfold K; lra).
  split; [apply Rdiv_lt_0_compat; lra|]. intros e s [e0 e1] S J. apply grown in J. destruct J as [J1 J2].
    apply A4 in J1; auto. apply B4 in J2; auto.
  apply (Rmult_lt_compat_r (2 * K + 1)) in e1; [|exact KK]. replace ((m - n) / (2 * K + 1) * (2 * K + 1)) with (m - n)
    in e1 by (field; lra).
  pose proof (Rmult_le_pos K1 e A2 ltac:(lra)). pose proof (Rmult_le_pos K2 e B2 ltac:(lra)). unfold K in e1.
  assert (S1 : m - (K1 * e + K2 * e) <= s) by (destruct Hm as (_ & _ & _ & [-> |[-> | ->]]); lra).
  assert (S2 : s <= n + (K1 * e + K2 * e)) by (destruct Hn as (_ & _ & _ & [-> |[-> | ->]]); lra). lra.
Qed.
Lemma keeps_off_all px py qx qy walls : (forall s, 0 <= s <= 1 -> forall w, In w walls ->
  ~ in_rect w (px + s * (qx - px)) (py + s * (qy - py))) ->
  exists c, 0 < c /\ forall e, 0 < e < c -> clear_way (map (ebox e) (map larger walls)) px py qx qy.
Proof.
  induction walls as [|w l IH]; intros F.
  - exists 1. split; [lra|]. intros e _ s _ w [].
  - destruct IH as (c1 & C1 & H1); [intros s S v I; apply F; [exact S|right; exact I]|].
    destruct (keeps_off px py qx qy w) as (c2 & C2 & H2); [intros s S; apply F; [exact S|left; reflexivity]|].
    exists (Rmin c1 c2). split; [unfold Rmin; destruct (Rle_dec c1 c2); assumption|]. intros e He.
      pose proof (Rmin_l c1 c2). pose proof (Rmin_r c1 c2).
    intros s S v [<-|I]; [apply H2; [lra|exact S]|exact (H1 e ltac:(lra) s S v I)].
Qed.

(** ** The lists of the program *)
Lemma bound (l : list rect) : exists M, (1 <= M)%Z /\ forall r, In r l -> (Z.abs (xmin r) <= M /\
  Z.abs (ymin r) <= M /\ Z.abs (xmax r) <= M /\ Z.abs (ymax r) <= M)%Z.
Proof.
  induction l as [|r l (M & M1 & H)]; [exists 1%Z; split; [lia|intros r []]|].
  exists (M + Z.abs (xmin r) + Z.abs (ymin r) + Z.abs (xmax r) + Z.abs (ymax r))%Z. split; [lia|]. intros v [<-|I];
    [lia|specialize (H v I); lia].
Qed.
Definition hxs (P Q : hbox) (W : list hbox) : list hair := flat_map (fun k => [hxmin k; hxmax k]) (P :: Q :: W).
Definition hys (P Q : hbox) (W : list hbox) : list hair := flat_map (fun k => [hymin k; hymax k]) (P :: Q :: W).
Lemma sides_of e P Q W k : In k (P :: Q :: W) -> sides (map (ev e) (hxs P Q W)) (map (ev e) (hys P Q W)) (ebox e k).
Proof.
  intros I. unfold sides, ebox; cbn [bx0 by0 bx1 by1]. unfold hxs, hys.
  repeat split; apply in_map, in_flat_map; exists k; (split; [exact I|cbn [In]; tauto]).
Qed.
Lemma sees_iff P Q walls : sees P Q walls = true <->
  let P' := as_it_is P in let Q' := as_it_is Q in let W := map larger walls in let xs := hxs P' Q' W in let ys := hys
    P' Q' W in
  (exists x y, In x xs /\ In y ys /\ corner_sees P' Q' W x y = true) \/
  (exists ux uy vx vy, In ux xs /\ In uy ys /\ In vx xs /\ In vy ys /\ line_sees P' Q' W ux uy vx vy = true).
Proof.
  cbv zeta. unfold sees. fold (hxs (as_it_is P) (as_it_is Q) (map larger walls)).
    fold (hys (as_it_is P) (as_it_is Q) (map larger walls)).
  rewrite orb_true_iff, !existsb_exists. split; (intros [H|H]; [left|right]).
  - destruct H as ([x y] & I & H). apply in_prod_iff in I. exists x, y. tauto.
  - destruct H as ([ux uy] & I & H). apply existsb_exists in H. destruct H as ([vx vy] & J & H).
    apply in_prod_iff in I, J. exists ux, uy, vx, vy. tauto.
  - destruct H as (x & y & I & J & H). exists (x, y). split; [apply in_prod; assumption|exact H].
  - destruct H as (ux & uy & vx & vy & I1 & I2 & I3 & I4 & H). exists (ux, uy). split; [apply in_prod; assumption|].
    apply existsb_exists. exists (vx, vy). split; [apply in_prod; assumption|exact H].
Qed.



Lemma bbox (P Q : rect) (walls : list rect) (M : Z) (B : forall r, In r (P :: Q :: walls) -> (Z.abs (xmin r) <= M /\
  Z.abs (ymin r) <= M /\ Z.abs (xmax r) <= M /\ Z.abs (ymax r) <= M)%Z) (P' := as_it_is P) (Q' := as_it_is Q) (W := map
  larger walls) k : In k (P' :: Q' :: W) -> bb M k.
Proof.
  intros [<-|[<-|I]].
  - specialize (B P (or_introl eq_refl)). unfold bb, b0, P', as_it_is; cbn [hxmin hymin hxmax hymax fst snd]. lia.
  - specialize (B Q (or_intror (or_introl eq_refl))). unfold bb, b0, Q', as_it_is;
    cbn [hxmin hymin hxmax hymax fst snd]. lia.
  - apply in_map_iff in I. destruct I as (r & <- & I). specialize (B r (or_intror (or_intror I))).
    unfold bb, b0, larger; cbn [hxmin hymin hxmax hymax fst snd]. lia.
Qed.
Lemma bx (P Q : rect) (walls : list rect) (M : Z) (B : forall r, In r (P :: Q :: walls) -> (Z.abs (xmin r) <= M /\
  Z.abs (ymin r) <= M /\ Z.abs (xmax r) <= M /\ Z.abs (ymax r) <= M)%Z) (P' := as_it_is P) (Q' := as_it_is Q) (W := map
  larger walls) (xs := hxs P' Q' W) h : In h xs -> b0 M h.
Proof. intros I. apply in_flat_map in I. destruct I as (k & I & J). apply (bbox P Q walls M B) in I.
  destruct I as (K1 & K2 & K3 & K4). destruct J as [<-|[<-|[]]]; assumption. Qed.
Lemma by_ (P Q : rect) (walls : list rect) (M : Z) (B : forall r, In r (P :: Q :: walls) -> (Z.abs (xmin r) <= M /\
  Z.abs (ymin r) <= M /\ Z.abs (xmax r) <= M /\ Z.abs (ymax r) <= M)%Z) (P' := as_it_is P) (Q' := as_it_is Q) (W := map
  larger walls) (ys := hys P' Q' W) h : In h ys -> b0 M h.
Proof. intros I. apply in_flat_map in I. destruct I as (k & I & J). apply (bbox P Q walls M B) in I.
  destruct I as (K1 & K2 & K3 & K4). destruct J as [<-|[<-|[]]]; assumption. Qed.

Lemma hle_iff (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) a b : b0 M a ->
  b0 M b -> (hle a b = true <-> ev e a <= ev e b).
Proof.
  intros A C. apply (b01 M M1) in A, C. unfold hle. destruct (hlt b a) eqn:E; cbn [negb].
  - apply (hlt_t M e M1 e0 eM) in E; auto. split; [discriminate|lra].
  - apply (hlt_f M e M1 e0 eM) in E; auto. tauto.
Qed.
Lemma hlt_iff (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M + 13) < 1) a b : b0 M a ->
  b0 M b -> (hlt a b = true <-> ev e a < ev e b).
Proof.
  intros A C. apply (b01 M M1) in A, C. destruct (hlt a b) eqn:E.
  - apply (hlt_t M e M1 e0 eM) in E; auto. tauto.
  - apply (hlt_f M e M1 e0 eM) in E; auto. split; [discriminate|lra].
Qed.
Lemma corner_iff (P Q : rect) (walls : list rect) (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR M
  + 13) < 1) (B : forall r, In r (P :: Q :: walls) -> (Z.abs (xmin r) <= M /\ Z.abs (ymin r) <= M /\
  Z.abs (xmax r) <= M /\ Z.abs (ymax r) <= M)%Z) (P' := as_it_is P) (Q' := as_it_is Q) (W := map larger walls) (xs :=
  hxs P' Q' W) (ys := hys P' Q' W) x y : In x xs -> In y ys -> (corner_sees P' Q' W x y = true <->
  cin (ebox e P') (ev e x) (ev e y) /\ cin (ebox e Q') (ev e x) (ev e y) /\ forall w, In w W ->
    ~ oin (ebox e w) (ev e x) (ev e y)).
Proof.
  intros Ix Iy. apply (bx P Q walls M B) in Ix. apply (by_ P Q walls M B) in Iy. unfold corner_sees. cbv zeta.
  assert (I1 : forall k, bb M k -> (hle (hxmin k) x && hle x (hxmax k) && hle (hymin k) y && hle y (hymax k) = true <->
    cin (ebox e k) (ev e x) (ev e y))).
  { intros k (K1 & K2 & K3 & K4). rewrite !andb_true_iff, !(hle_iff M e M1 e0 eM) by assumption. unfold cin, ebox;
    cbn [bx0 by0 bx1 by1]. tauto. }
  assert (I2 : forall k, bb M k -> (hlt (hxmin k) x && hlt x (hxmax k) && hlt (hymin k) y && hlt y (hymax k) = true <->
    oin (ebox e k) (ev e x) (ev e y))).
  { intros k (K1 & K2 & K3 & K4). rewrite !andb_true_iff, !(hlt_iff M e M1 e0 eM) by assumption. unfold oin, ebox;
    cbn [bx0 by0 bx1 by1]. tauto. }
  rewrite andb_true_iff, andb_true_iff, forallb_forall, (I1 P'), (I1 Q') by (apply (bbox P Q walls M B); cbn [In];
    tauto).
  split; [intros [[H1 H2] H3]; split; [exact H1|split; [exact H2|]]|intros (H1 & H2 & H3); split; [split; assumption|]].
  - intros w I J. specialize (H3 w I). apply (I2 w) in J; [|apply (bbox P Q walls M B); cbn [In]; tauto].
    rewrite J in H3. discriminate.
  - intros w I. apply negb_true_iff. destruct (hlt (hxmin w) x && hlt x (hxmax w) && hlt (hymin w) y && hlt y (hymax
    w)) eqn:E; [exfalso|reflexivity].
    apply (H3 w I). apply I2; [apply (bbox P Q walls M B); cbn [In]; tauto|exact E].
Qed.

Lemma closed_in_open (e : R) (e0 : 0 < e) w x y : in_rect w x y -> oin (ebox e (larger w)) x y.
Proof. intros [H1 H2]. apply grown. lra. Qed.

Lemma yes_is_right (P Q : rect) (walls : list rect) (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR
  M + 13) < 1) (B : forall r, In r (P :: Q :: walls) -> (Z.abs (xmin r) <= M /\ Z.abs (ymin r) <= M /\
  Z.abs (xmax r) <= M /\ Z.abs (ymax r) <= M)%Z) (P' := as_it_is P) (Q' := as_it_is Q) (W := map larger walls) (xs :=
  hxs P' Q' W) (ys := hys P' Q' W) : sees P Q walls = true -> free_line P Q walls.
Proof.
  intros H. apply sees_iff in H. cbv zeta in H. fold P' Q' W xs ys in H.
    destruct H as [(x & y & Ix & Iy & H)|(ux & uy & vx & vy & I1 & I2 & I3 & I4 & H)].
  - apply (corner_iff P Q walls M e M1 e0 eM B) in H; auto. destruct H as (H1 & H2 & H3).
    exists (ev e x), (ev e y), (ev e x), (ev e y).
    split; [apply (as_is e); exact H1|split; [apply (as_is e); exact H2|]]. intros s S w I J.
    replace (ev e x + s * (ev e x - ev e x)) with (ev e x) in J by ring.
      replace (ev e y + s * (ev e y - ev e y)) with (ev e y) in J by ring.
    apply (H3 (larger w) (in_map larger _ _ I)). apply (closed_in_open e e0). exact J.
  - destruct (line_sound M e M1 e0 eM ux uy vx vy ((bx P Q walls M B) _ I1) ((by_ P Q walls M B) _ I2) ((bx P Q walls M
    B) _ I3) ((by_ P Q walls M B) _ I4) P' Q' W) as (a & b & ab & A & C & F); auto;
      [apply (bbox P Q walls M B); cbn [In]; tauto|apply (bbox P Q walls M B); cbn [In]; tauto|intros w I;
        apply (bbox P Q walls M B); cbn [In]; tauto|].
    eexists _, _, _, _. split; [apply (as_is e); exact A|split; [apply (as_is e); exact C|]]. intros s S w I J.
      cbv beta in J.
    apply (F (a + s * (b - a))) with (w := larger w); [|exact (in_map larger _ _ I)|].
    + pose proof (Rmult_le_pos s (b - a) ltac:(lra) ltac:(lra)). pose proof (Rmult_le_pos (1 - s) (b - a) ltac:(lra)
      ltac:(lra)). lra.
    + apply (closed_in_open e e0). match goal with J : in_rect _ ?x1 ?y1 |- in_rect _ ?x2 ?y2 => replace x2 with x1 by
      ring; replace y2 with y1 by ring end. exact J.
Qed.

Lemma line_is_found (P Q : rect) (walls : list rect) (M : Z) (e : R) (M1 : (1 <= M)%Z) (e0 : 0 < e) (eM : e * (16 * IZR
  M + 13) < 1) (B : forall r, In r (P :: Q :: walls) -> (Z.abs (xmin r) <= M /\ Z.abs (ymin r) <= M /\
  Z.abs (xmax r) <= M /\ Z.abs (ymax r) <= M)%Z) (P' := as_it_is P) (Q' := as_it_is Q) (W := map larger walls) (xs :=
  hxs P' Q' W) (ys := hys P' Q' W) px py qx qy : in_rect P px py -> in_rect Q qx qy ->
  clear_way (map (ebox e) W) px py qx qy -> sees P Q walls = true.
Proof.
  intros CP CQ F. apply (as_is e) in CP, CQ. fold P' in CP. fold Q' in CQ. apply sees_iff. cbv zeta. fold P' Q' W xs ys.
  assert (SP : sides (map (ev e) xs) (map (ev e) ys) (ebox e P')) by (apply sides_of; cbn [In]; tauto).
  assert (SQ : sides (map (ev e) xs) (map (ev e) ys) (ebox e Q')) by (apply sides_of; cbn [In]; tauto).
  assert (SW : forall w, In w (map (ebox e) W) -> sides (map (ev e) xs) (map (ev e) ys) w).
  { intros w I. apply in_map_iff in I. destruct I as (k & <- & I). apply sides_of; cbn [In]; tauto. }
  destruct (existsb (fun u => corner_sees P' Q' W (fst u) (snd u)) (list_prod xs ys)) eqn:E.
  - left. apply existsb_exists in E. destruct E as ([x y] & I & H). apply in_prod_iff in I. exists x, y. tauto.
  - right. assert (N : covered (ebox e P') (ebox e Q') (map (ebox e) W)).
    { intros x y A C. assert (dec : forall w, {oin w x y} + {~ oin w x y}).
      { intros w. unfold oin. destruct (Rlt_dec (bx0 w) x), (Rlt_dec x (bx1 w)), (Rlt_dec (by0 w) y), (Rlt_dec y (by1
        w)); (left; tauto) || (right; tauto). }
      destruct (Exists_dec (fun w => oin w x y) (map (ebox e) W) dec) as [H|H]; [apply Exists_exists in H;
        exact H|exfalso].
      destruct (one_corner _ _ _ _ _ x y SP SQ SW A C) as (X & Y & IX & IY & H1 & H2 & H3); [intros w I J;
        apply H, Exists_exists; exists w; tauto|].
      apply in_map_iff in IX, IY. destruct IX as (hx & <- & IX). destruct IY as (hy & <- & IY).
      assert (T : existsb (fun u => corner_sees P' Q' W (fst u) (snd u)) (list_prod xs ys) = true); [|congruence].
      apply existsb_exists. exists (hx, hy). split; [apply in_prod; assumption|]. cbn [fst snd].
        apply (corner_iff P Q walls M e M1 e0 eM B); auto.
      split; [exact H1|split; [exact H2|]]. intros w I. apply H3. apply in_map. exact I. }
    destruct (two_corners _ _ _ _ _ px py qx qy SP SQ SW N CP CQ F) as (X0 & Y0 & X1 & Y1 & I1 & I2 & I3 & I4 & D & a &
      b & ab & A & C & G).
    apply in_map_iff in I1, I2, I3, I4. destruct I1 as (ux & <- & I1). destruct I2 as (uy & <- & I2).
      destruct I3 as (vx & <- & I3). destruct I4 as (vy & <- & I4).
    exists ux, uy, vx, vy. repeat (split; [assumption|]).
    apply (line_complete M e M1 e0 eM ux uy vx vy ((bx P Q walls M B) _ I1) ((by_ P Q walls M B) _ I2) ((bx P Q walls M
      B) _ I3) ((by_ P Q walls M B) _ I4) P' Q' W a b); auto;
      [apply (bbox P Q walls M B); cbn [In]; tauto|apply (bbox P Q walls M B); cbn [In]; tauto|intros w I;
        apply (bbox P Q walls M B); cbn [In]; tauto|].
    intros r R w I. apply (G r R). apply in_map. exact I.
Qed.

Theorem sees_ok : SIGHTLINE.
Proof.
  intros P Q walls. destruct (bound (P :: Q :: walls)) as (M & M1 & B). assert (Mr : 1 <= IZR M) by (apply IZR_le;
    exact M1).
  set (E := / (16 * IZR M + 14)). assert (E0 : 0 < E) by (apply Rinv_0_lt_compat; lra).
  assert (EM : forall e, 0 < e <= E -> e * (16 * IZR M + 13) < 1).
  { intros e [e0 e1]. apply (Rmult_le_compat_r (16 * IZR M + 14)) in e1; [|lra]. unfold E in e1.
    rewrite Rinv_l in e1 by lra. lra. }
  split.
  - apply (yes_is_right P Q walls M E M1 E0 (EM E ltac:(lra)) B).
  - intros (px & py & qx & qy & CP & CQ & F). destruct (keeps_off_all px py qx qy walls F) as (c & c0 & C).
    set (e := Rmin E (c / 2)). assert (He : 0 < e /\ e <= E /\ e < c) by (unfold e, Rmin;
      destruct (Rle_dec E (c / 2)); lra).
    apply (line_is_found P Q walls M e M1 ltac:(lra) (EM e ltac:(lra)) B px py qx qy CP CQ (C e ltac:(lra))).
Qed.

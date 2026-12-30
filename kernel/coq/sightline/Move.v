(* Move.v: slide a free line to the nearest corner, turn it to the next one; then the three other directions by
   mirrors. Written by the assistant (Claude Opus 5.6),
   2026-12-27; in this form 2026-12-29. *)
From Coq Require Import Reals Lra List.
From MKF.sightline Require Import Plane Keep.
Import ListNotations.
Open Scope R_scope.

(** The smallest element of a finite list, among those with a property that can be decided. *)
Lemma least {A} (D : A -> Prop) (dec : forall a, {D a} + {~ D a}) (f : A -> R) l :
  (forall b, In b l -> ~ D b) \/ exists a, In a l /\ D a /\ forall b, In b l -> D b -> f a <= f b.
Proof.
  induction l as [|c l IH]; [left; intros b []|].
  destruct (dec c) as [Dc|Dc].
  - right. destruct IH as [IH|(a & I & Da & M)].
    + exists c. split; [left; reflexivity|split; [exact Dc|]]. intros b [->|B] Db; [lra|exfalso; exact (IH b B Db)].
    + destruct (Rle_dec (f c) (f a)) as [L|L].
      * exists c. split; [left; reflexivity|split; [exact Dc|]]. intros b [->|B] Db; [lra|specialize (M b B Db); lra].
      * exists a. split; [right; exact I|split; [exact Da|]]. intros b [<-|B] Db; [lra|exact (M b B Db)].
  - destruct IH as [IH|(a & I & Da & M)].
    + left. intros b [<-|B]; [exact Dc|exact (IH b B)].
    + right. exists a. split; [right; exact I|split; [exact Da|]]. intros b [<-|B] Db; [contradiction|exact (M b B Db)].
Qed.

Lemma slide (xs ys : list R) k t : (exists X Y, In X xs /\ In Y ys) ->
  exists k' X Y, In X xs /\ In Y ys /\ kept xs ys k t k' t /\ sd k' t X Y = 0.
Proof.
  intros (X & Y & IX & IY).
  destruct (least (fun _ : R * R => True) (fun _ => left I) (fun c => Rabs (sd k t (fst c) (snd c))) (list_prod xs ys))
    as [E|(c & Ic & _ & M)].
  { exfalso. apply (E (X, Y)); [apply in_prod; assumption|exact I]. }
  destruct c as [X0 Y0]. apply in_prod_iff in Ic. cbn [fst snd] in M. exists (k - sd k t X0 Y0), X0, Y0.
  split; [tauto|split; [tauto|]]. assert (E : forall A B, sd (k - sd k t X0 Y0) t A B = sd k t A B - sd k t X0 Y0) by
    (intros; unfold sd; ring).
  split; [|rewrite E; ring]. intros A B IA IB. rewrite E. specialize (M (A, B) ltac:(apply in_prod; assumption) I).
    cbn [fst snd] in M.
  unfold Rabs in M. destruct (Rcase_abs (sd k t X0 Y0)), (Rcase_abs (sd k t A B)); lra.
Qed.

(** A second corner that a line through (X0, Y0) can reach without leaving its quarter. *)
Definition reach (X0 Y0 X Y : R) : Prop := (X <> X0 \/ Y <> Y0) /\ 0 <= (X - X0) * (Y - Y0).
Lemma reach_dec X0 Y0 X Y : {reach X0 Y0 X Y} + {~ reach X0 Y0 X Y}.
Proof.
  unfold reach. destruct (Req_EM_T X X0) as [x|x], (Req_EM_T Y Y0) as [y|y], (Rle_dec 0 ((X - X0) * (Y - Y0))) as
    [p|p]; (left; tauto) || (right; tauto).
Qed.
Lemma through k t X0 Y0 X Y : sd k t X0 Y0 = 0 -> sd k t X Y = (1 - t) * (Y - Y0) - t * (X - X0).
Proof. unfold sd; intros. lra. Qed.
Definition len X0 Y0 X Y := Rabs (X - X0) + Rabs (Y - Y0).
Lemma way X0 Y0 X Y : reach X0 Y0 X Y -> exists g h, (g = 1 \/ g = -1) /\ 0 < len X0 Y0 X Y /\ 0 <= h <= 1 /\
  h = Rabs (Y - Y0) / len X0 Y0 X Y /\
  forall k t, sd k t X0 Y0 = 0 -> sd k t X Y = g * (len X0 Y0 X Y * (h - t)).
Proof.
  intros [D S]. set (n := len X0 Y0 X Y). assert (n0 : 0 < n).
  { unfold n, len, Rabs. destruct (Rcase_abs _), (Rcase_abs _); destruct D; lra. }
  assert (E : n * (Rabs (Y - Y0) / n) = Rabs (Y - Y0)) by (field; lra).
  assert (G : exists g, (g = 1 \/ g = -1) /\ X - X0 = g * Rabs (X - X0) /\ Y - Y0 = g * Rabs (Y - Y0)).
  { unfold Rabs. destruct (Rcase_abs (X - X0)) as [x|x], (Rcase_abs (Y - Y0)) as [y|y].
    - exists (-1). lra.
    - exists (-1). assert (Y - Y0 = 0); [|lra]. destruct (Req_dec (Y - Y0) 0) as [|z]; [assumption|exfalso].
      pose proof (Rmult_lt_0_compat (- (X - X0)) (Y - Y0) ltac:(lra) ltac:(lra)). lra.
    - destruct (Req_dec (X - X0) 0) as [z|z]; [exists (-1); lra|exfalso].
      pose proof (Rmult_lt_0_compat (X - X0) (- (Y - Y0)) ltac:(lra) ltac:(lra)). lra.
    - exists 1. lra. }
  destruct G as (g & G1 & G2 & G3). exists g, (Rabs (Y - Y0) / n). split; [exact G1|split; [exact n0|]].
  pose proof (Rabs_pos (X - X0)). pose proof (Rabs_pos (Y - Y0)). assert (nn : n = Rabs (X - X0) + Rabs (Y - Y0)) by
    reflexivity.
  split; [split; apply (Rmult_le_reg_l n); lra|split; [reflexivity|]].
  intros k t Z. rewrite (through k t X0 Y0 X Y Z), G2, G3 at 1.
  replace (g * (n * (Rabs (Y - Y0) / n - t))) with (g * (n * (Rabs (Y - Y0) / n) - n * t)) by ring. rewrite E, nn. ring.
Qed.

Lemma turn (xs ys : list R) k t X0 Y0 : 0 <= t <= 1 -> sd k t X0 Y0 = 0 -> (exists X Y, In X xs /\ In Y ys /\
  reach X0 Y0 X Y) ->
  exists k' t' X1 Y1, 0 <= t' <= 1 /\ In X1 xs /\ In Y1 ys /\ (X1 <> X0 \/ Y1 <> Y0) /\ kept xs ys k t k' t' /\
    sd k' t' X0 Y0 = 0 /\ sd k' t' X1 Y1 = 0.
Proof.
  intros T Z (X & Y & IX & IY & RXY).
  destruct (least (fun c => reach X0 Y0 (fst c) (snd c)) (fun c => reach_dec X0 Y0 (fst c) (snd c))
    (fun c => Rabs (Rabs (snd c - Y0) / len X0 Y0 (fst c) (snd c) - t)) (list_prod xs ys)) as [E|(c & Ic & Dc & M)].
  { exfalso. apply (E (X, Y)); [apply in_prod; assumption|exact RXY]. }
  destruct c as [X1 Y1]. apply in_prod_iff in Ic. cbn [fst snd] in *. destruct (way _ _ _ _ Dc) as (g & h & _ & n0 & H
    & Eh & S). rewrite <- Eh in M.
  set (k' := h * X0 - (1 - h) * Y0). assert (Z' : sd k' h X0 Y0 = 0) by (unfold sd, k'; ring).
  exists k', h, X1, Y1. split; [exact H|split; [tauto|split; [tauto|split; [exact (proj1 Dc)|split; [|split;
    [exact Z'|rewrite (S _ _ Z'); ring]]]]]].
  intros A B IA IB. destruct (reach_dec X0 Y0 A B) as [RA|RA].
  - specialize (M (A, B) ltac:(apply in_prod; assumption) RA). cbn [fst snd] in M.
    destruct (way _ _ _ _ RA) as (g2 & h2 & G2 & n2 & H2 & E2 & S2). rewrite <- E2 in M.
      rewrite (S2 _ _ Z), (S2 _ _ Z').
    set (n := len X0 Y0 A B) in *. clearbody n k'.
    assert (U : 0 <= n * (h2 - t) -> 0 <= n * (h2 - h)).
    { intros V. assert (0 <= h2 - t) by (apply (Rmult_le_reg_l n); lra). apply Rmult_le_pos; [lra|].
      unfold Rabs in M. destruct (Rcase_abs (h - t)), (Rcase_abs (h2 - t)); lra. }
    assert (L : n * (h2 - t) <= 0 -> n * (h2 - h) <= 0).
    { intros V. assert (h2 - t <= 0) by (apply (Rmult_le_reg_l n); lra). assert (0 <= n * (h - h2)); [|lra].
      apply Rmult_le_pos; [lra|]. unfold Rabs in M. destruct (Rcase_abs (h - t)), (Rcase_abs (h2 - t)); lra. }
    destruct G2 as [-> | ->]; split; intros; lra.
  - rewrite (through _ _ _ _ A B Z), (through _ _ _ _ A B Z'). unfold reach in RA.
    destruct (Req_dec A X0) as [->|a], (Req_dec B Y0) as [->|b]; try (split; intros; lra); try (exfalso; apply RA;
      split; [tauto|]; lra).
    assert (V : (A - X0) * (B - Y0) < 0) by (destruct (Rlt_dec ((A - X0) * (B - Y0)) 0); [assumption|exfalso;
      apply RA; split; [tauto|lra]]).
    destruct (Rlt_dec (A - X0) 0) as [x|x], (Rlt_dec (B - Y0) 0) as [y|y].
    + pose proof (Rmult_lt_0_compat (- (A - X0)) (- (B - Y0)) ltac:(lra) ltac:(lra)). lra.
    + pose proof (two_pos t (B - Y0) (- (A - X0)) T ltac:(lra) ltac:(lra)).
      pose proof (two_pos h (B - Y0) (- (A - X0)) H ltac:(lra) ltac:(lra)). split; intros; lra.
    + pose proof (two_pos t (- (B - Y0)) (A - X0) T ltac:(lra) ltac:(lra)).
      pose proof (two_pos h (- (B - Y0)) (A - X0) H ltac:(lra) ltac:(lra)). split; intros; lra.
    + pose proof (Rmult_lt_0_compat (A - X0) (B - Y0) ltac:(lra) ltac:(lra)). lra.
Qed.

Lemma kept_trans (xs ys : list R) k t k1 t1 k2 t2 : kept xs ys k t k1 t1 -> kept xs ys k1 t1 k2 t2 ->
  kept xs ys k t k2 t2.
Proof. intros A B X Y IX IY. destruct (A X Y IX IY), (B X Y IX IY). tauto. Qed.

(** ** What the program looks for *)
Definition seen (P Q : rbox) (W : list rbox) (xs ys : list R) : Prop := exists X0 Y0 X1 Y1, In X0 xs /\ In Y0 ys /\
  In X1 xs /\ In Y1 ys /\
  (X0 <> X1 \/ Y0 <> Y1) /\ exists a b, a <= b /\ cin P (X0 + a * (X1 - X0)) (Y0 + a * (Y1 - Y0)) /\
    cin Q (X0 + b * (X1 - X0)) (Y0 + b * (Y1 - Y0)) /\
  forall r, a <= r <= b -> forall w, In w W -> ~ oin w (X0 + r * (X1 - X0)) (Y0 + r * (Y1 - Y0)).
Definition covered (P Q : rbox) (W : list rbox) : Prop := forall x y, cin P x y -> cin Q x y -> exists w, In w W /\
  oin w x y.
Definition clear_way (W : list rbox) (px py qx qy : R) : Prop :=
  forall s, 0 <= s <= 1 -> forall w, In w W -> ~ oin w (px + s * (qx - px)) (py + s * (qy - py)).

Lemma on_line P Q W xs ys k t X0 Y0 X1 Y1 a b : In X0 xs -> In Y0 ys -> In X1 xs -> In Y1 ys -> X0 + Y0 < X1 + Y1 ->
  sd k t X0 Y0 = 0 -> sd k t X1 Y1 = 0 -> free_on P Q W k t a b -> seen P Q W xs ys.
Proof.
  intros I1 I2 I3 I4 L Z0 Z1 (ab & FP & FQ & FW). set (n := X1 + Y1 - (X0 + Y0)). assert (n0 : 0 < n) by (unfold n;
    lra).
  assert (E : forall s, lx k t s = X0 + (s - (X0 + Y0)) / n * (X1 - X0) /\
    ly k t s = Y0 + (s - (X0 + Y0)) / n * (Y1 - Y0)).
  { assert (H1 : X1 - X0 = (1 - t) * n) by (unfold sd, n in *; lra). assert (H2 : Y1 - Y0 = t * n) by (unfold sd, n in
    *; lra).
    intros s. rewrite H1, H2. replace ((s - (X0 + Y0)) / n * ((1 - t) * n)) with ((s - (X0 + Y0)) * (1 - t)) by (field;
      lra).
    replace ((s - (X0 + Y0)) / n * (t * n)) with ((s - (X0 + Y0)) * t) by (field; lra). unfold lx, ly, sd in *. lra. }
  exists X0, Y0, X1, Y1. repeat (split; [assumption|]). split; [destruct (Req_dec X0 X1); [right; lra|left;
    assumption]|].
  exists ((a - (X0 + Y0)) / n), ((b - (X0 + Y0)) / n). split.
  { apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; exact n0|lra]. }
  destruct (E a) as [<- <-]. destruct (E b) as [<- <-]. split; [exact FP|split; [exact FQ|]].
  intros r [R1 R2] w I. replace r with ((r * n + (X0 + Y0) - (X0 + Y0)) / n) by (field; lra).
    destruct (E (r * n + (X0 + Y0))) as [<- <-]. apply (FW _); [|exact I].
  pose proof (Rmult_le_compat_r n _ _ ltac:(lra) R1) as H1. pose proof (Rmult_le_compat_r n _ _ ltac:(lra) R2) as H2.
  replace ((a - (X0 + Y0)) / n * n) with (a - (X0 + Y0)) in H1 by (field; lra).
    replace ((b - (X0 + Y0)) / n * n) with (b - (X0 + Y0)) in H2 by (field; lra). lra.
Qed.

Lemma one_quarter P Q W xs ys px py qx qy : sides xs ys P -> sides xs ys Q -> (forall w, In w W -> sides xs ys w) ->
  covered P Q W ->
  cin P px py -> cin Q qx qy -> px <= qx -> py <= qy -> clear_way W px py qx qy -> seen P Q W xs ys.
Proof.
  intros HP HQ HW N CP CQ Lx Ly F. set (n := (qx - px) + (qy - py)). assert (n0 : 0 < n).
  { destruct (Rlt_dec 0 n) as [|G]; [assumption|exfalso]. assert (qx = px /\ qy = py) as [-> ->] by (unfold n in G;
    lra).
    destruct (N px py CP CQ) as (w & I & J). apply (F 0 ltac:(lra) w I).
      replace (px + 0 * (px - px)) with px by ring. replace (py + 0 * (py - py)) with py by ring. exact J. }
  set (t := (qy - py) / n). assert (E : n * t = qy - py) by (unfold t; field; lra).
  assert (T : 0 <= t <= 1) by (split; apply (Rmult_le_reg_l n); unfold n in *; lra).
    set (k := px - (1 - t) * (px + py)). clearbody t.
  assert (A : forall s, lx k t (px + py + s * n) = px + s * (qx - px) /\ ly k t (px + py + s * n) = py + s * (qy - py)).
  { intros s. unfold lx, ly, k. rewrite <- E. replace (qx - px) with (n - n * t) by (unfold n in *; lra). split; ring. }
  assert (F0 : free_on P Q W k t (px + py) (qx + qy)).
  { split; [lra|]. destruct (A 0) as [A1 A2]. destruct (A 1) as [A3 A4].
    replace (px + py + 0 * n) with (px + py) in * by ring. replace (px + py + 1 * n) with (qx + qy) in * by (unfold n;
      ring). rewrite A1, A2, A3, A4.
    split; [replace (px + 0 * (qx - px)) with px by ring; replace (py + 0 * (qy - py)) with py by ring; exact CP|].
    split; [replace (px + 1 * (qx - px)) with qx by ring; replace (py + 1 * (qy - py)) with qy by ring; exact CQ|].
    intros s S w I. replace s with (px + py + (s - (px + py)) / n * n) by (field; lra).
      destruct (A ((s - (px + py)) / n)) as [-> ->]. apply (F _); [|exact I].
    assert (n * ((s - (px + py)) / n) = s - (px + py)) by (field; lra). split; apply (Rmult_le_reg_l n);
      unfold n in *; lra. }
  destruct (slide xs ys k t) as (k1 & X0 & Y0 & IX & IY & K1 & Z1); [exists (bx0 P), (by0 P); unfold sides in HP;
    tauto|].
  destruct (Exists_dec (fun c => reach X0 Y0 (fst c) (snd c)) (list_prod xs ys) (fun c => reach_dec X0 Y0 (fst c) (snd
    c))) as [S|S].
  - apply Exists_exists in S. destruct S as ([X Y] & I & RR). apply in_prod_iff in I.
    destruct (turn xs ys k1 t X0 Y0 T Z1) as (k2 & t2 & X1 & Y1 & T2 & J1 & J2 & D & K2 & Z2 & Z3); [exists X, Y;
      tauto|].
    destruct (stays_free P Q W xs ys HP HQ HW N k t k2 t2 _ _ T T2 (kept_trans _ _ _ _ _ _ _ _ K1 K2) F0) as (a & b &
      G).
    destruct (at_corner k2 t2 X0 Y0) as [C1 C2]. destruct (at_corner k2 t2 X1 Y1) as [C3 C4]. rewrite Z2 in C1, C2.
      rewrite Z3 in C3, C4.
    destruct (Rtotal_order (X0 + Y0) (X1 + Y1)) as [L|[L|L]].
    + apply (on_line P Q W xs ys k2 t2 X0 Y0 X1 Y1 a b); tauto.
    + exfalso. rewrite L in C1, C2. destruct D; lra.
    + apply (on_line P Q W xs ys k2 t2 X1 Y1 X0 Y0 a b); tauto.
  - (* every side lies on one point: then P and Q are that point, and no wall is open there *)
    exfalso. assert (AX : forall X, In X xs -> X = X0).
    { intros X I. destruct (Req_dec X X0) as [|D]; [assumption|exfalso]. apply S, Exists_exists. exists (X, Y0).
      split; [apply in_prod; assumption|]. split; cbn [fst snd]; [tauto|lra]. }
    assert (AY : forall Y, In Y ys -> Y = Y0).
    { intros Y I. destruct (Req_dec Y Y0) as [|D]; [assumption|exfalso]. apply S, Exists_exists. exists (X0, Y).
      split; [apply in_prod; assumption|]. split; cbn [fst snd]; [tauto|lra]. }
    destruct HP as (P1 & P2 & P3 & P4). destruct HQ as (Q1 & Q2 & Q3 & Q4).
    apply AX in P1, P2, Q1, Q2. apply AY in P3, P4, Q3, Q4. unfold cin in CP, CQ. unfold n in n0. lra.
Qed.

(** ** The other directions, by mirrors *)
Definition mx (b : rbox) : rbox := RB (- bx1 b) (by0 b) (- bx0 b) (by1 b).
Definition my (b : rbox) : rbox := RB (bx0 b) (- by1 b) (bx1 b) (- by0 b).
Lemma mirror_x P Q W xs ys px py qx qy :
  (forall P' Q' W' xs' ys' px' qx', sides xs' ys' P' -> sides xs' ys' Q' -> (forall w, In w W' -> sides xs' ys' w) ->
    covered P' Q' W' ->
     cin P' px' py -> cin Q' qx' qy -> px' <= qx' -> clear_way W' px' py qx' qy -> seen P' Q' W' xs' ys') ->
  sides xs ys P -> sides xs ys Q -> (forall w, In w W -> sides xs ys w) -> covered P Q W -> cin P px py ->
    cin Q qx qy -> clear_way W px py qx qy -> seen P Q W xs ys.
Proof.
  intros H HP HQ HW N CP CQ F. destruct (Rle_dec px qx) as [L|L]; [apply (H P Q W xs ys px qx); assumption|].
  assert (SI : forall b, sides xs ys b -> sides (map Ropp xs) ys (mx b)).
  { intros b (A1 & A2 & A3 & A4). unfold sides, mx; cbn [bx0 by0 bx1 by1]. repeat split; try assumption;
    apply (in_map Ropp); assumption. }
  destruct (H (mx P) (mx Q) (map mx W) (map Ropp xs) ys (- px) (- qx)) as (X0 & Y0 & X1 & Y1 & I1 & I2 & I3 & I4 & D &
    a & b & ab & A & B & C); auto.
  - intros w I. apply in_map_iff in I. destruct I as (v & <- & I). auto.
  - intros x y A B. destruct (N (- x) y) as (w & I & J); [unfold cin, mx in *; cbn [bx0 by0 bx1 by1] in *; lra..|].
    exists (mx w). split; [apply in_map; exact I|unfold oin, mx in *; cbn [bx0 by0 bx1 by1]; lra].
  - unfold cin, mx in *; cbn [bx0 by0 bx1 by1]; lra.
  - unfold cin, mx in *; cbn [bx0 by0 bx1 by1]; lra.
  - lra.
  - intros s S w I J. apply in_map_iff in I. destruct I as (v & <- & I). apply (F s S v I). unfold oin, mx in *;
    cbn [bx0 by0 bx1 by1] in *; lra.
  - apply in_map_iff in I1, I3. destruct I1 as (U0 & <- & I1). destruct I3 as (U1 & <- & I3).
    exists U0, Y0, U1, Y1. repeat (split; [assumption|]). split; [destruct D as [D|D]; [left; lra|right; exact D]|].
    exists a, b. split; [exact ab|]. unfold cin, mx in A, B; cbn [bx0 by0 bx1 by1] in A, B. split; [unfold cin;
      lra|split; [unfold cin; lra|]].
    intros r R1 w I J. apply (C r R1 (mx w) ltac:(apply in_map; exact I)). unfold oin, mx in *;
      cbn [bx0 by0 bx1 by1]; lra.
Qed.
Lemma mirror_y P Q W xs ys px py qx qy :
  (forall P' Q' W' xs' ys' py' qy', sides xs' ys' P' -> sides xs' ys' Q' -> (forall w, In w W' -> sides xs' ys' w) ->
    covered P' Q' W' ->
     cin P' px py' -> cin Q' qx qy' -> py' <= qy' -> clear_way W' px py' qx qy' -> seen P' Q' W' xs' ys') ->
  sides xs ys P -> sides xs ys Q -> (forall w, In w W -> sides xs ys w) -> covered P Q W -> cin P px py ->
    cin Q qx qy -> clear_way W px py qx qy -> seen P Q W xs ys.
Proof.
  intros H HP HQ HW N CP CQ F. destruct (Rle_dec py qy) as [L|L]; [apply (H P Q W xs ys py qy); assumption|].
  assert (SI : forall b, sides xs ys b -> sides xs (map Ropp ys) (my b)).
  { intros b (A1 & A2 & A3 & A4). unfold sides, my; cbn [bx0 by0 bx1 by1]. repeat split; try assumption;
    apply (in_map Ropp); assumption. }
  destruct (H (my P) (my Q) (map my W) xs (map Ropp ys) (- py) (- qy)) as (X0 & Y0 & X1 & Y1 & I1 & I2 & I3 & I4 & D &
    a & b & ab & A & B & C); auto.
  - intros w I. apply in_map_iff in I. destruct I as (v & <- & I). auto.
  - intros x y A B. destruct (N x (- y)) as (w & I & J); [unfold cin, my in *; cbn [bx0 by0 bx1 by1] in *; lra..|].
    exists (my w). split; [apply in_map; exact I|unfold oin, my in *; cbn [bx0 by0 bx1 by1]; lra].
  - unfold cin, my in *; cbn [bx0 by0 bx1 by1]; lra.
  - unfold cin, my in *; cbn [bx0 by0 bx1 by1]; lra.
  - lra.
  - intros s S w I J. apply in_map_iff in I. destruct I as (v & <- & I). apply (F s S v I). unfold oin, my in *;
    cbn [bx0 by0 bx1 by1] in *; lra.
  - apply in_map_iff in I2, I4. destruct I2 as (U0 & <- & I2). destruct I4 as (U1 & <- & I4).
    exists X0, U0, X1, U1. repeat (split; [assumption|]). split; [destruct D as [D|D]; [left; exact D|right; lra]|].
    exists a, b. split; [exact ab|]. unfold cin, my in A, B; cbn [bx0 by0 bx1 by1] in A, B. split; [unfold cin;
      lra|split; [unfold cin; lra|]].
    intros r R1 w I J. apply (C r R1 (my w) ltac:(apply in_map; exact I)). unfold oin, my in *;
      cbn [bx0 by0 bx1 by1]; lra.
Qed.

(** ** The plane *)
Theorem two_corners P Q W xs ys px py qx qy : sides xs ys P -> sides xs ys Q -> (forall w, In w W ->
  sides xs ys w) -> covered P Q W ->
  cin P px py -> cin Q qx qy -> clear_way W px py qx qy -> seen P Q W xs ys.
Proof.
  intros. apply (mirror_x P Q W xs ys px py qx qy); try assumption. clear.
    intros P Q W xs ys px qx HP HQ HW N CP CQ L F.
  apply (mirror_y P Q W xs ys px py qx qy); try assumption. clear - L. intros P Q W xs ys py qy HP HQ HW N CP CQ L2 F.
  apply (one_quarter P Q W xs ys px py qx qy); assumption.
Qed.

(** ** One corner is enough where P and Q share a free point *)
Lemma below (l : list R) z : (exists a, In a l /\ a <= z) -> exists a, In a l /\ a <= z /\ forall b, In b l ->
  b <= z -> b <= a.
Proof.
  intros (c & I & C). destruct (least (fun a => a <= z) (fun a => Rle_dec a z) (fun a => - a) l) as [E|(a & Ia & A &
    M)]; [exfalso; exact (E c I C)|].
  exists a. split; [exact Ia|split; [exact A|]]. intros b B D. specialize (M b B D). lra.
Qed.
Theorem one_corner P Q W xs ys x y : sides xs ys P -> sides xs ys Q -> (forall w, In w W -> sides xs ys w) ->
  cin P x y -> cin Q x y ->
  (forall w, In w W -> ~ oin w x y) -> exists X Y, In X xs /\ In Y ys /\ cin P X Y /\ cin Q X Y /\
    forall w, In w W -> ~ oin w X Y.
Proof.
  intros (P1 & P2 & P3 & P4) (Q1 & Q2 & Q3 & Q4) HW CP CQ F. unfold cin in *.
  destruct (below xs x) as (X & IX & X1 & X2); [exists (bx0 P); split; [assumption|lra]|].
    destruct (below ys y) as (Y & IY & Y1 & Y2); [exists (by0 P); split; [assumption|lra]|].
  exists X, Y. split; [exact IX|split; [exact IY|]]. pose proof (X2 _ P1 ltac:(lra)).
    pose proof (X2 _ Q1 ltac:(lra)). pose proof (Y2 _ P3 ltac:(lra)). pose proof (Y2 _ Q3 ltac:(lra)).
  split; [lra|split; [lra|]]. intros w I J. destruct (HW w I) as (W1 & W2 & W3 & W4). apply (F w I). unfold oin in *.
  assert (x < bx1 w) by (destruct (Rlt_dec x (bx1 w)); [assumption|specialize (X2 _ W2 ltac:(lra)); lra]).
  assert (y < by1 w) by (destruct (Rlt_dec y (by1 w)); [assumption|specialize (Y2 _ W4 ltac:(lra)); lra]). lra.
Qed.

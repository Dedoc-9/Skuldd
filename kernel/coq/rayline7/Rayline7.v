(* Rayline7.v: proofs of the three parts of RAYLINE7 (stated in RAYLINE7_Statement.v, which this file does not
   change). A CANDIDATE, scratch. Written by the assistant (Fable 5.2), 2026-12-13, after the statement was frozen.

   The route. A table is rescaled to a normal form (chi 0 j = +, chi 1 2 = +); the test survives rescaling. Normal
   forms on k + 3 points are lists of rows; "level k" lists every one that passes, grown one point at a time, and
   level_complete shows no passing normal form is missed. Coq computes: every row list in levels 0 to 5 is the
   exact bracket table of one of 120 fixed point lists over F_7 or of 2 over F_4 (wit_levels), and level 6 is empty
   (level6). Scaling the points back gives the table that was asked about. No axiom is used.

   VERSION 2 (ext-work/rl/coq2, the builder, the assistant, Opus 5.5, 2026-12-14). Version 1 (sha256
   a590d63ae19b429924c7d8a5a82d32af31cfe8ec84f44080d27e7f317f5f38da, pioneer1's) stays as it is. Its five recursive
   definitions of their own (cfg_of, all_rows, level, ins, perms), which the kernel's feature rows refuse (ruling
   Q4), are written here with the standard library's recursors, nat_rect and list_rect: same names, types, cases and
   steps; in each step, go stands for the value of the same definition one case down. Nothing else changed. That each
   equals version 1's on every argument is proved in a probe outside the gated folders (ext-work/rl/probe7). *)

From MKF.rayline7 Require Import RAYLINE7_Statement.
Require Import Coq.Lists.List Coq.Bool.Bool Coq.Arith.Arith Coq.ZArith.ZArith Coq.micromega.Lia.
Import ListNotations.

(* ---- rays ---- *)

Definition rinv (x : ray) : ray := match x with Rp => Rp | Rm => Rb | Rb => Rm end.

Definition z3 (a b c : ray) : bool :=
  match a, b, c with
  | Rp, Rp, Rb | Rp, Rb, Rp | Rb, Rp, Rp => true
  | Rp, Rm, Rm | Rm, Rp, Rm | Rm, Rm, Rp => true
  | Rm, Rb, Rb | Rb, Rm, Rb | Rb, Rb, Rm => true
  | Rp, Rm, Rb | Rp, Rb, Rm | Rm, Rp, Rb | Rm, Rb, Rp | Rb, Rp, Rm | Rb, Rm, Rp => true
  | _, _, _ => false
  end.

Lemma zero3_tab a b c : zero3 a b c = z3 a b c.
Proof. destruct a, b, c; vm_compute; reflexivity. Qed.

Lemma rmul_assoc x y z : rmul x (rmul y z) = rmul (rmul x y) z.
Proof. destruct x, y, z; reflexivity. Qed.

Lemma rmul4 a b c d : rmul (rmul a b) (rmul c d) = rmul (rmul a c) (rmul b d).
Proof. destruct a, b, c, d; reflexivity. Qed.

Lemma coef3 a b c d : rmul (rmul a d) (rmul b c) = rmul (rmul a b) (rmul c d).
Proof. destruct a, b, c, d; reflexivity. Qed.

Lemma z3_scale t x y z : z3 (rmul t x) (rmul t y) (rmul t z) = z3 x y z.
Proof. destruct t, x, y, z; reflexivity. Qed.

Lemma unscale sa sb x : rmul (rmul (rinv sa) (rinv sb)) (rmul (rmul sa sb) x) = x.
Proof. destruct sa, sb, x; reflexivity. Qed.

Lemma is_ray_true o r : is_ray o r = true -> o = Some r.
Proof.
  intros H. destruct o as [x|]; simpl in H; [|discriminate H].
  destruct x, r; simpl in H; (reflexivity || discriminate H).
Qed.

(* ---- lists ---- *)

Lemma nth_map_seq {A : Type} (g : nat -> A) (d : A) :
  forall len s i, i < len -> nth i (map g (seq s len)) d = g (s + i).
Proof.
  induction len as [|len IH]; intros s i H.
  - lia.
  - destruct i as [|i]; simpl.
    + f_equal. lia.
    + rewrite IH by lia. f_equal. lia.
Qed.

Lemma len_map_seq {A : Type} (g : nat -> A) : forall len s, length (map g (seq s len)) = len.
Proof. induction len as [|len IH]; intros s; simpl; [reflexivity | f_equal; apply IH]. Qed.

Lemma nth_snoc_lt {A : Type} (l : list A) (x d : A) :
  forall i, i < length l -> nth i (l ++ [x]) d = nth i l d.
Proof.
  induction l as [|y l IH]; simpl; intros i H.
  - lia.
  - destruct i as [|i]; [reflexivity | apply IH; lia].
Qed.

Lemma nth_snoc_eq {A : Type} (l : list A) (x d : A) : nth (length l) (l ++ [x]) d = x.
Proof. induction l as [|y l IH]; simpl; [reflexivity | exact IH]. Qed.

Lemma len_snoc {A : Type} (l : list A) (x : A) : length (l ++ [x]) = S (length l).
Proof. induction l as [|y l IH]; simpl; [reflexivity | f_equal; exact IH]. Qed.

(* ---- normal forms as lists of rows ---- *)

Definition cfg : Type := list (list ray).

Definition fn_of (c : cfg) (a b : nat) : ray :=
  if a =? 0 then Rp else if b <? 3 then Rp else nth (a - 1) (nth (b - 3) c []) Rp.

Definition row_of (f : nat -> nat -> ray) (b : nat) : list ray := map (fun a => f a b) (seq 1 (b - 1)).

(* cfg_of, by nat_rect on k: no row for 0; at S j, go stands for cfg_of f j *)
Definition cfg_of (f : nat -> nat -> ray) (k : nat) : cfg :=
  nat_rect (fun _ : nat => cfg)
    []
    (fun j go => go ++ [row_of f (j + 3)]) k.

Definition normal (f : nat -> nat -> ray) : Prop := (forall j, 0 < j -> f 0 j = Rp) /\ f 1 2 = Rp.

Lemma row_of_length f b : length (row_of f b) = b - 1.
Proof. unfold row_of. apply len_map_seq. Qed.

Lemma cfg_of_length f : forall k, length (cfg_of f k) = k.
Proof.
  induction k as [|k IH]; [reflexivity|].
  change (cfg_of f (S k)) with (cfg_of f k ++ [row_of f (k + 3)]).
  rewrite len_snoc, IH. reflexivity.
Qed.

Lemma cfg_of_nth f : forall k i, i < k -> nth i (cfg_of f k) [] = row_of f (i + 3).
Proof.
  induction k as [|k IH]; intros i H.
  - lia.
  - change (cfg_of f (S k)) with (cfg_of f k ++ [row_of f (k + 3)]).
    destruct (Nat.eq_dec i k) as [E|E].
    + subst i. pose proof (nth_snoc_eq (cfg_of f k) (row_of f (k + 3)) []) as Q.
      rewrite cfg_of_length in Q. exact Q.
    + rewrite nth_snoc_lt by (rewrite cfg_of_length; lia). apply IH. lia.
Qed.

Lemma fn_agree f k : normal f -> forall a b, a < b -> b < k + 3 -> fn_of (cfg_of f k) a b = f a b.
Proof.
  intros [N0 N12] a b Hab Hb. unfold fn_of.
  destruct (Nat.eqb_spec a 0) as [E|E]; cbv iota.
  - subst a. symmetry. apply N0. exact Hab.
  - destruct (Nat.ltb_spec b 3) as [L|L]; cbv iota.
    + assert (Ea : a = 1) by lia. assert (Eb : b = 2) by lia. subst a b. symmetry. exact N12.
    + rewrite cfg_of_nth by lia. replace (b - 3 + 3) with b by lia.
      unfold row_of. rewrite nth_map_seq by lia. cbv beta. f_equal. lia.
Qed.

(* ---- the four-point test on lists ---- *)

Definition pairs (n : nat) : list (nat * nat) :=
  flat_map (fun b => map (fun a => (a, b)) (seq 0 b)) (seq 0 n).

Definition quads (n : nat) : list (nat * nat * nat * nat) :=
  flat_map (fun d => flat_map (fun c => flat_map (fun b =>
    map (fun a => (a, b, c, d)) (seq 0 b)) (seq 0 c)) (seq 0 d)) (seq 0 n).

Definition newquads (p : nat) : list (nat * nat * nat * nat) :=
  flat_map (fun c => flat_map (fun b => map (fun a => (a, b, c, p)) (seq 0 b)) (seq 0 c)) (seq 0 p).

Definition chk (g : nat -> nat -> ray) (q : nat * nat * nat * nat) : bool :=
  match q with
  | (a, b, c, d) => z3 (rmul (g a b) (g c d)) (rmul (g a c) (g b d)) (rmul (g a d) (g b c))
  end.

Definition ext_ok (p : nat) (g : nat -> nat -> ray) : bool := forallb (chk g) (newquads p).

Lemma pairs_in n a b : a < b -> b < n -> In (a, b) (pairs n).
Proof.
  intros Hab Hb. unfold pairs. apply in_flat_map. exists b. split; [apply in_seq; lia|]. cbv beta.
  apply in_map_iff. exists a. split; [reflexivity | apply in_seq; lia].
Qed.

Lemma quads_in n a b c d : a < b -> b < c -> c < d -> d < n -> In (a, b, c, d) (quads n).
Proof.
  intros Hab Hbc Hcd Hd. unfold quads.
  apply in_flat_map. exists d. split; [apply in_seq; lia|]. cbv beta.
  apply in_flat_map. exists c. split; [apply in_seq; lia|]. cbv beta.
  apply in_flat_map. exists b. split; [apply in_seq; lia|]. cbv beta.
  apply in_map_iff. exists a. split; [reflexivity | apply in_seq; lia].
Qed.

Lemma newquads_ord p a b c d : In (a, b, c, d) (newquads p) -> a < b /\ b < c /\ c < p /\ d = p.
Proof.
  unfold newquads. intros H.
  apply in_flat_map in H. destruct H as [c' [Hc H]]. cbv beta in H.
  apply in_flat_map in H. destruct H as [b' [Hb H]]. cbv beta in H.
  apply in_map_iff in H. destruct H as [a' [E Ha]].
  inversion E. subst. apply in_seq in Hc. apply in_seq in Hb. apply in_seq in Ha. lia.
Qed.

Lemma GP_mono n m f : m <= n -> GP n f -> GP m f.
Proof. intros L H a b c d Hab Hbc Hcd Hd. apply H; lia. Qed.

Lemma ext_ok_GP p g f :
  (forall a b, a < b -> b <= p -> g a b = f a b) -> GP (p + 1) f -> ext_ok p g = true.
Proof.
  intros E G. unfold ext_ok. apply forallb_forall. intros [[[a b] c] d] Hin.
  apply newquads_ord in Hin. destruct Hin as (Hab & Hbc & Hcp & Hd). subst d.
  unfold chk.
  rewrite (E a b), (E c p), (E a c), (E b p), (E a p), (E b c) by lia.
  rewrite <- zero3_tab. apply G; lia.
Qed.

(* ---- every passing normal form, grown one point at a time ---- *)

(* all_rows, by nat_rect on m: the empty row for 0; at S k, go stands for all_rows k *)
Definition all_rows (m : nat) : list (list ray) :=
  nat_rect (fun _ : nat => list (list ray))
    [[]]
    (fun k go => flat_map (fun r => [Rp :: r; Rm :: r; Rb :: r]) go) m.

Lemma all_rows_in : forall m r, length r = m -> In r (all_rows m).
Proof.
  induction m as [|m IH]; intros r H.
  - destruct r; simpl in H; [left; reflexivity | discriminate H].
  - destruct r as [|x r]; simpl in H; [discriminate H|]. injection H as H.
    change (all_rows (S m)) with (flat_map (fun r => [Rp :: r; Rm :: r; Rb :: r]) (all_rows m)).
    apply in_flat_map. exists r. split; [apply IH; exact H|].
    destruct x; simpl; auto.
Qed.

Definition step (k : nat) (lv : list cfg) : list cfg :=
  flat_map (fun c => map (fun r => c ++ [r])
    (filter (fun r => ext_ok (k + 3) (fn_of (c ++ [r]))) (all_rows (k + 2)))) lv.

(* level, by nat_rect on k: the empty row list for 0; at S j, go stands for level j *)
Definition level (k : nat) : list cfg :=
  nat_rect (fun _ : nat => list cfg)
    [[]]
    (fun j go => step j go) k.

Lemma level_complete f : normal f -> forall k, GP (k + 3) f -> In (cfg_of f k) (level k).
Proof.
  intros Nf. induction k as [|k IH]; intros G.
  - left. reflexivity.
  - assert (G0 : GP (k + 3) f) by (apply (GP_mono (S k + 3)); [lia | exact G]).
    specialize (IH G0).
    change (level (S k)) with (step k (level k)). unfold step.
    apply in_flat_map. exists (cfg_of f k). split; [exact IH|]. cbv beta.
    apply in_map_iff. exists (row_of f (k + 3)). split; [reflexivity|].
    apply filter_In. split.
    + apply all_rows_in. rewrite row_of_length. lia.
    + cbv beta. apply (ext_ok_GP (k + 3) _ f).
      * intros a b Hab Hb. exact (fn_agree f (S k) Nf a b Hab ltac:(lia)).
      * apply (GP_mono (S k + 3)); [lia | exact G].
Qed.

(* ---- rescaling to the normal form ---- *)

Definition usc (chi : nat -> nat -> ray) : ray := rmul (chi 1 2) (rmul (rinv (chi 0 1)) (rinv (chi 0 2))).
Definition tsc (chi : nat -> nat -> ray) : ray := rmul (usc chi) (usc chi).
Definition nsc (chi : nat -> nat -> ray) (j : nat) : ray :=
  if j =? 0 then tsc chi else rmul (rinv (chi 0 j)) (rinv (tsc chi)).
Definition scl (s : nat -> ray) (chi : nat -> nat -> ray) (a b : nat) : ray :=
  rmul (rmul (s a) (s b)) (chi a b).
Definition norm (chi : nat -> nat -> ray) : nat -> nat -> ray := scl (nsc chi) chi.

Lemma nsc_pos chi j : 0 < j -> nsc chi j = rmul (rinv (chi 0 j)) (rinv (tsc chi)).
Proof. intros H. unfold nsc. destruct (Nat.eqb_spec j 0) as [E|E]; [lia | reflexivity]. Qed.

Lemma norm_normal chi : normal (norm chi).
Proof.
  split.
  - intros j Hj. unfold norm, scl. rewrite (nsc_pos chi j Hj). change (nsc chi 0) with (tsc chi).
    destruct (tsc chi), (chi 0 j); reflexivity.
  - unfold norm, scl. rewrite (nsc_pos chi 1) by lia. rewrite (nsc_pos chi 2) by lia.
    unfold tsc, usc. destruct (chi 0 1), (chi 0 2), (chi 1 2); reflexivity.
Qed.

Lemma GP_scl n s chi : GP n chi -> GP n (scl s chi).
Proof.
  intros H a b c d Hab Hbc Hcd Hd. specialize (H a b c d Hab Hbc Hcd Hd).
  rewrite zero3_tab in H. rewrite zero3_tab. unfold scl.
  rewrite (rmul4 (rmul (s a) (s b)) (chi a b) (rmul (s c) (s d)) (chi c d)).
  rewrite (rmul4 (rmul (s a) (s c)) (chi a c) (rmul (s b) (s d)) (chi b d)).
  rewrite (rmul4 (rmul (s a) (s d)) (chi a d) (rmul (s b) (s c)) (chi b c)).
  rewrite <- (rmul4 (s a) (s b) (s c) (s d)).
  rewrite (coef3 (s a) (s b) (s c) (s d)).
  rewrite z3_scale. exact H.
Qed.

(* ---- scaling points: F_7 ---- *)

Definition rep7 (k : ray) : Z := match k with Rp => 1%Z | Rm => 3%Z | Rb => 2%Z end.
Definition sc7 (k : ray) (p : Z * Z) : Z * Z := (Z.mul (rep7 k) (fst p), Z.mul (rep7 k) (snd p)).

Lemma det7_sc k1 k2 p q : det7 (sc7 k1 p) (sc7 k2 q) = (rep7 k1 * rep7 k2 * det7 p q)%Z.
Proof. destruct p as [x y], q as [z w]. unfold det7, sc7. cbn [fst snd]. ring. Qed.

Lemma ray7_mod x : ray7 x = ray7 (x mod 7)%Z.
Proof. unfold ray7. rewrite (Z.mul_mod x x 7) by lia. reflexivity. Qed.

Lemma ray7_scale k d r : ray7 d = Some r -> ray7 (rep7 k * d)%Z = Some (rmul k r).
Proof.
  rewrite (ray7_mod d). rewrite (ray7_mod (rep7 k * d)%Z).
  rewrite (Z.mul_mod (rep7 k) d 7) by lia.
  remember (d mod 7)%Z as m eqn:Em.
  assert (B : (0 <= m < 7)%Z) by (subst m; apply Z.mod_pos_bound; lia).
  clear Em. intros H.
  assert (C : (m = 0 \/ m = 1 \/ m = 2 \/ m = 3 \/ m = 4 \/ m = 5 \/ m = 6)%Z) by lia.
  destruct C as [C|[C|[C|[C|[C|[C|C]]]]]]; subst m; destruct k; vm_compute in H;
    try discriminate H; injection H as H; subst r; reflexivity.
Qed.

Lemma ray7_scale2 k1 k2 d r :
  ray7 d = Some r -> ray7 (rep7 k1 * rep7 k2 * d)%Z = Some (rmul (rmul k1 k2) r).
Proof.
  intros H. replace (rep7 k1 * rep7 k2 * d)%Z with (rep7 k1 * (rep7 k2 * d))%Z by ring.
  rewrite <- rmul_assoc. apply ray7_scale. apply ray7_scale. exact H.
Qed.

Lemma lift7 n chi ps :
  (forall a b, a < b -> b < n ->
     ray7 (det7 (nth a ps (0%Z, 0%Z)) (nth b ps (0%Z, 0%Z))) = Some (norm chi a b)) ->
  realized7 n chi.
Proof.
  intros H. pose (g := fun a => sc7 (rinv (nsc chi a)) (nth a ps (0%Z, 0%Z))).
  exists (map g (seq 0 n)). intros a b Hab Hb.
  rewrite (nth_map_seq g (0%Z, 0%Z) n 0 a) by lia.
  rewrite (nth_map_seq g (0%Z, 0%Z) n 0 b) by lia.
  subst g. cbv beta. change (0 + a) with a. change (0 + b) with b.
  rewrite det7_sc.
  rewrite (ray7_scale2 _ _ _ _ (H a b Hab Hb)).
  f_equal. unfold norm, scl. apply unscale.
Qed.

(* ---- scaling points: F_4 ---- *)

Definition rep4 (k : ray) : F4 := match k with Rp => F1 | Rm => Fw | Rb => Fv end.
Definition sc4 (k : ray) (p : F4 * F4) : F4 * F4 := (mul4 (rep4 k) (fst p), mul4 (rep4 k) (snd p)).

Lemma ray4_sc k1 k2 p q r :
  ray4 (det4 p q) = Some r -> ray4 (det4 (sc4 k1 p) (sc4 k2 q)) = Some (rmul (rmul k1 k2) r).
Proof.
  destruct p as [x y], q as [z w]. intros H.
  destruct k1, k2, x, y, z, w; vm_compute in H; try discriminate H; injection H as H; subst r; reflexivity.
Qed.

Lemma lift4 n chi ps :
  (forall a b, a < b -> b < n ->
     ray4 (det4 (nth a ps (F0, F0)) (nth b ps (F0, F0))) = Some (norm chi a b)) ->
  realized4 n chi.
Proof.
  intros H. pose (g := fun a => sc4 (rinv (nsc chi a)) (nth a ps (F0, F0))).
  exists (map g (seq 0 n)). intros a b Hab Hb.
  rewrite (nth_map_seq g (F0, F0) n 0 a) by lia.
  rewrite (nth_map_seq g (F0, F0) n 0 b) by lia.
  subst g. cbv beta. change (0 + a) with a. change (0 + b) with b.
  rewrite (ray4_sc _ _ _ _ _ (H a b Hab Hb)).
  f_equal. unfold norm, scl. apply unscale.
Qed.

(* ---- the point lists Coq tries ---- *)

(* ins, by list_rect on l: [[x]] for []; at y :: t, go stands for ins x t (and l is y :: t) *)
Definition ins (x : Z) (l : list Z) : list (list Z) :=
  @list_rect Z (fun _ : list Z => list (list Z))
    [[x]]
    (fun y t go => (x :: y :: t) :: map (cons y) go) l.

(* perms, by list_rect on l: [[]] for []; at x :: t, go stands for perms t *)
Definition perms (l : list Z) : list (list Z) :=
  @list_rect Z (fun _ : list Z => list (list Z))
    [[]]
    (fun x t go => flat_map (ins x) go) l.

Definition cands7 : list (list (Z * Z)) :=
  map (fun p => (1%Z, 0%Z) :: (0%Z, 1%Z) :: (1%Z, 1%Z) :: map (fun x => (x, 1%Z)) p)
      (perms [2%Z; 3%Z; 4%Z; 5%Z; 6%Z]).

Definition cands4 : list (list (F4 * F4)) :=
  [ [(F1, F0); (F0, F1); (F1, F1); (Fw, F1); (Fv, F1)];
    [(F1, F0); (F0, F1); (F1, F1); (Fv, F1); (Fw, F1)] ].

Definition m7 (n : nat) (c : cfg) (ps : list (Z * Z)) : bool :=
  forallb (fun ab => is_ray (ray7 (det7 (nth (fst ab) ps (0%Z, 0%Z)) (nth (snd ab) ps (0%Z, 0%Z))))
                            (fn_of c (fst ab) (snd ab))) (pairs n).

Definition m4 (n : nat) (c : cfg) (ps : list (F4 * F4)) : bool :=
  forallb (fun ab => is_ray (ray4 (det4 (nth (fst ab) ps (F0, F0)) (nth (snd ab) ps (F0, F0))))
                            (fn_of c (fst ab) (snd ab))) (pairs n).

Definition wit (n : nat) (c : cfg) : bool := orb (existsb (m7 n c) cands7) (existsb (m4 n c) cands4).

(* ---- what Coq computes ---- *)

Lemma wit_levels : forall k, k <= 5 -> forallb (wit (k + 3)) (level k) = true.
Proof.
  intros k H.
  do 6 (destruct k as [|k]; [vm_compute; reflexivity|]).
  lia.
Qed.

Lemma level6 : level 6 = [].
Proof. vm_compute. reflexivity. Qed.

(* ---- the parts ---- *)

Lemma core k chi : k <= 5 -> GP (k + 3) chi -> realized7 (k + 3) chi \/ realized4 (k + 3) chi.
Proof.
  intros Hk H.
  assert (Nf : normal (norm chi)) by apply norm_normal.
  assert (Gf : GP (k + 3) (norm chi)) by (unfold norm; apply GP_scl; exact H).
  pose proof (level_complete (norm chi) Nf k Gf) as Hin.
  pose proof (proj1 (forallb_forall _ _) (wit_levels k Hk) _ Hin) as W.
  unfold wit in W. apply orb_true_iff in W. destruct W as [W|W].
  - left. apply existsb_exists in W. destruct W as [ps [_ M]].
    apply (lift7 (k + 3) chi ps). intros a b Hab Hb. unfold m7 in M.
    pose proof (proj1 (forallb_forall _ _) M (a, b) (pairs_in _ _ _ Hab Hb)) as Q.
    cbv beta in Q. cbn [fst snd] in Q. apply is_ray_true in Q. rewrite Q. f_equal.
    apply fn_agree; assumption.
  - right. apply existsb_exists in W. destruct W as [ps [_ M]].
    apply (lift4 (k + 3) chi ps). intros a b Hab Hb. unfold m4 in M.
    pose proof (proj1 (forallb_forall _ _) M (a, b) (pairs_in _ _ _ Hab Hb)) as Q.
    cbv beta in Q. cbn [fst snd] in Q. apply is_ray_true in Q. rewrite Q. f_equal.
    apply fn_agree; assumption.
Qed.

Theorem RL7_NINE_proof : RL7_NINE.
Proof.
  unfold RL7_NINE. intros chi H.
  assert (Gf : GP (6 + 3) (norm chi)) by (unfold norm; apply GP_scl; exact H).
  pose proof (level_complete (norm chi) (norm_normal chi) 6 Gf) as Hin.
  rewrite level6 in Hin. exact Hin.
Qed.

Theorem RL7_LIFT_proof : RL7_LIFT.
Proof.
  unfold RL7_LIFT. intros n chi H.
  destruct (le_lt_dec n 2) as [L|L].
  - assert (G3 : GP (0 + 3) chi) by (intros a b c d Hab Hbc Hcd Hd; exfalso; lia).
    destruct (core 0 chi (Nat.le_0_l 5) G3) as [[ps R]|[ps R]].
    + left. exists ps. intros a b Hab Hb. apply R; [exact Hab | lia].
    + right. exists ps. intros a b Hab Hb. apply R; [exact Hab | lia].
  - destruct (le_lt_dec n 8) as [U|U].
    + assert (E : n = (n - 3) + 3) by lia.
      rewrite E in H. destruct (core (n - 3) chi ltac:(lia) H) as [R|R].
      * left. rewrite E. exact R.
      * right. rewrite E. exact R.
    + exfalso. apply (RL7_NINE_proof chi). apply (GP_mono n 9); [lia | exact H].
Qed.

Definition P8 : list (Z * Z) :=
  [(1%Z, 0%Z); (0%Z, 1%Z); (1%Z, 1%Z); (2%Z, 1%Z); (3%Z, 1%Z); (4%Z, 1%Z); (5%Z, 1%Z); (6%Z, 1%Z)].

Definition chi8 (a b : nat) : ray :=
  match ray7 (det7 (nth a P8 (0%Z, 0%Z)) (nth b P8 (0%Z, 0%Z))) with
  | Some r => r
  | None => Rp
  end.

Theorem RL7_EIGHT_proof : RL7_EIGHT.
Proof.
  unfold RL7_EIGHT. exists chi8. split.
  - assert (C : forallb (chk chi8) (quads 8) = true) by (vm_compute; reflexivity).
    intros a b c d Hab Hbc Hcd Hd.
    pose proof (proj1 (forallb_forall _ _) C (a, b, c, d) (quads_in 8 a b c d Hab Hbc Hcd Hd)) as Q.
    unfold chk in Q. rewrite <- zero3_tab in Q. exact Q.
  - exists P8.
    assert (C : forallb (fun ab => is_ray (ray7 (det7 (nth (fst ab) P8 (0%Z, 0%Z)) (nth (snd ab) P8 (0%Z, 0%Z))))
                                         (chi8 (fst ab) (snd ab))) (pairs 8) = true) by (vm_compute; reflexivity).
    intros a b Hab Hb.
    pose proof (proj1 (forallb_forall _ _) C (a, b) (pairs_in 8 a b Hab Hb)) as Q.
    cbv beta in Q. cbn [fst snd] in Q. apply is_ray_true in Q. exact Q.
Qed.

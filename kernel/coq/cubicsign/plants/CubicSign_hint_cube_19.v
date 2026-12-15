(* CubicSign.v: a proof of CUBICSIGN_Statement.T 999. Written by the assistant (Opus 5.5), 2026-12-15 (UTC).
   Method: a checker run by vm_compute, and a proof that the checker is sound.
   - The class table is filled from all c in 1 .. p-1 at the three places c^3, r c^3, r^2 c^3 (mod p) with the
     labels 0, 1, 2; a place that would get a second, different label makes the check fail, every place 1 .. p-1
     must get a label, and place 0 must get none. So the labels are the cubic classes, checked, not assumed: no
     group theory and no Euler criterion. r is a hint computed below that nothing needs to trust.
   - Primality is the statement's own hypothesis; it is used for p | c d -> p | c or p | d and for inverses mod p
     (Bezout, from the standard library). Trial division is trusted only in the direction it is proved:
     a divisor found means not prime.
   - Gauss's L is checked for every L in [-sqrt(4p), sqrt(4p)], so the statement's "for every L, M" is covered.
   - The table is a function from places to labels, wrapped once per place set; ranges, the fill, trial division
     and the hint are folds and searches of the standard library's lists: no recursive definition in this file
     (the owner's ruling Q4), no primitive integers or arrays, and no library beyond the statement's and Lia. *)
From Coq Require Import ZArith Znumtheory List Bool Lia.
From MKF.cubicsign Require Import CUBICSIGN_Statement.
Import ListNotations.
Open Scope Z_scope.

(* ---------------------------------------------------------------- ranges *)

Definition zrange (a b : Z) : list Z := map (fun n => a + Z.of_nat n) (seq 0 (Z.to_nat (b - a + 1))).

Lemma in_zrange : forall a b x, In x (zrange a b) <-> a <= x <= b.
Proof.
  intros a b x. unfold zrange. rewrite in_map_iff. split.
  - intros [n [<- Hn]]. apply in_seq in Hn. lia.
  - intro H. exists (Z.to_nat (x - a)). split; [lia|]. apply in_seq. lia.
Qed.

Lemma range1_zrange : forall n, range1 n = zrange 1 n.
Proof.
  intro n. unfold range1, zrange. replace (n - 1 + 1) with n by ring.
  rewrite <- seq_shift, map_map. apply map_ext. intro k. lia.
Qed.

Lemma filter_len0 : forall (A : Type) (f : A -> bool) l,
  List.length (filter f l) = 0%nat <-> (forall x, In x l -> f x = false).
Proof.
  intros A f l. induction l as [|a l IH]; simpl.
  - split; [intros _ x []|reflexivity].
  - destruct (f a) eqn:E; simpl.
    + split; [discriminate|]. intro H. specialize (H a (or_introl eq_refl)). congruence.
    + rewrite IH. split.
      * intros H x [<-|Hx]; auto.
      * intros H x Hx. apply H. auto.
Qed.

(* ---------------------------------------------------------------- arithmetic mod p *)

Lemma mod_sub_div : forall a p, p <> 0 -> (p | a mod p - a).
Proof. intros a p Hp. rewrite (Z.mod_eq a p Hp). exists (- (a / p)). ring. Qed.

Lemma cong_mod_eq : forall p a b, 0 < p -> (p | a - b) -> a mod p = b mod p.
Proof.
  intros p a b Hp [q Hq]. replace a with (b + q * p) by (rewrite <- Hq; ring).
  apply Z.mod_add. lia.
Qed.

Lemma not_div_range : forall p c, 1 <= c <= p - 1 -> ~ (p | c).
Proof.
  intros p c Hc [q Hq]. subst c. assert (Hp : 2 <= p) by lia.
  destruct (Z.le_gt_cases q 0) as [Hq|Hq]; nia.
Qed.

Lemma prime_nz_mul : forall p a b, prime p -> ~ (p | a) -> ~ (p | b) -> ~ (p | a * b).
Proof. intros p a b Hp Ha Hb H. destruct (prime_mult p Hp a b H); contradiction. Qed.

Lemma prime_inverse : forall p d, prime p -> ~ (p | d) -> exists t, ~ (p | t) /\ (p | d * t - 1).
Proof.
  intros p d Hp Hd.
  destruct (rel_prime_bezout _ _ (prime_rel_prime p Hp d Hd)) as [s t Hst].
  pose proof (prime_ge_2 p Hp) as H2.
  exists t. split.
  - intros [q Hq]. subst t.
    assert (Hm : (s + q * d) * p = 1) by (rewrite <- Hst; ring).
    destruct (Z.le_gt_cases (s + q * d) 0) as [Hl|Hl]; nia.
  - exists (- s). lia.
Qed.

(* ---------------------------------------------------------------- the table *)

(* A table is a length and a function from places to labels: setting place x wraps the function, and a place never
   set reads 3. No inductive type of its own, no primitive integers or arrays (whose specifications Print Assumptions
   lists as axioms), and no library beyond the statement's and Lia. *)
Definition array (A : Type) : Type := (Z * (Z -> A))%type.
Definition tget (t : array Z) (x : Z) : Z := snd t x.
Definition tset (t : array Z) (x v : Z) : array Z :=
  (fst t, fun y => if Z.eqb x y then v else snd t y).
Definition tlen (t : array Z) : Z := fst t.
Definition tmake (p : Z) : array Z := (p, fun _ => 3).

Lemma tget_tset : forall t x y v, 0 <= x < tlen t -> 0 <= y < tlen t -> tlen t <= 4194304 ->
  tget (tset t x v) y = if Z.eqb x y then v else tget t y.
Proof. intros t x y v _ _ _. reflexivity. Qed.

Lemma tlen_tset : forall t x v, tlen (tset t x v) = tlen t.
Proof. reflexivity. Qed.

Lemma tlen_make : forall p, 0 <= p <= 4194303 -> tlen (tmake p) = p.
Proof. reflexivity. Qed.

Lemma tget_make : forall p y, tget (tmake p) y = 3.
Proof. intros. reflexivity. Qed.

(* A place already holding the label k is left as it is, so the table is wrapped once per place, not once per put;
   the place is read once. *)
Definition put (t : array Z) (x k : Z) : option (array Z) :=
  let v := tget t x in
  if Z.eqb v 3 then Some (tset t x k) else if Z.eqb v k then Some t else None.

Lemma put_inv : forall t x k t', put t x k = Some t' ->
  (t' = tset t x k /\ tget t x = 3) \/ (t' = t /\ tget t x = k).
Proof.
  intros t x k t'. unfold put. cbv zeta.
  destruct (Z.eqb_spec (tget t x) 3) as [E|E]; [intro H; inversion H; subst; left; auto|].
  destruct (Z.eqb_spec (tget t x) k) as [F|F]; intro H; inversion H; subst; right; auto.
Qed.

Lemma put_len : forall t x k t', put t x k = Some t' -> tlen t' = tlen t.
Proof.
  intros t x k t' H. destruct (put_inv _ _ _ _ H) as [[-> _]|[-> _]]; [apply tlen_tset|reflexivity].
Qed.

Lemma put_get : forall t x k t' y, put t x k = Some t' ->
  0 <= x < tlen t -> 0 <= y < tlen t -> tlen t <= 4194304 ->
  tget t' y = if Z.eqb x y then k else tget t y.
Proof.
  intros t x k t' y H Hx Hy Hl. destruct (put_inv _ _ _ _ H) as [[-> _]|[-> F]]; [now apply tget_tset|].
  destruct (Z.eqb_spec x y) as [<-|_]; [exact F|reflexivity].
Qed.

Lemma put_here : forall t x k t', put t x k = Some t' -> 0 <= x < tlen t -> tlen t <= 4194304 ->
  tget t' x = k.
Proof. intros. rewrite (put_get t x k t' x) by auto. now rewrite Z.eqb_refl. Qed.

Lemma put_stable : forall t x k t' y, put t x k = Some t' ->
  0 <= x < tlen t -> 0 <= y < tlen t -> tlen t <= 4194304 ->
  tget t y <> 3 -> tget t' y = tget t y.
Proof.
  intros t x k t' y H Hx Hy Hl Hn. rewrite (put_get _ _ _ _ _ H Hx Hy Hl).
  destruct (Z.eqb_spec x y) as [<-|_]; [|reflexivity].
  destruct (put_inv _ _ _ _ H) as [[_ E]|[_ E]]; congruence.
Qed.

(* ---------------------------------------------------------------- the fill *)

Definition rk (r k : Z) : Z := if Z.eqb k 0 then 1 else if Z.eqb k 1 then r else r * r.
Definition pos (p r k c : Z) : Z := (rk r k * ((c * c * c) mod p)) mod p.

Lemma pos_bound : forall p r k c, 0 < p -> 0 <= pos p r k c < p.
Proof. intros. unfold pos. apply Z.mod_pos_bound. exact H. Qed.

Lemma pos_cong : forall p r k c, 0 < p -> (p | pos p r k c - rk r k * (c * c * c)).
Proof.
  intros p r k c Hp. unfold pos.
  assert (H1 := mod_sub_div (rk r k * ((c * c * c) mod p)) p ltac:(lia)).
  assert (H2 := mod_sub_div (c * c * c) p ltac:(lia)).
  replace ((rk r k * ((c * c * c) mod p)) mod p - rk r k * (c * c * c)) with
    (((rk r k * ((c * c * c) mod p)) mod p - rk r k * ((c * c * c) mod p))
     + rk r k * ((c * c * c) mod p - c * c * c)) by ring.
  apply Z.divide_add_r; [exact H1|]. apply Z.divide_mul_r. exact H2.
Qed.

Definition put3 (p r : Z) (t : array Z) (c : Z) : option (array Z) :=
  match put t (pos p r 0 c) 0 with
  | None => None
  | Some t1 =>
    match put t1 (pos p r 1 c) 1 with
    | None => None
    | Some t2 => put t2 (pos p r 2 c) 2
    end
  end.

Definition fill_step (p r : Z) (acc : option (array Z)) (c : Z) : option (array Z) :=
  match acc with None => None | Some t => put3 p r t c end.

Definition fill (p r : Z) (cs : list Z) (t : array Z) : option (array Z) :=
  fold_left (fill_step p r) cs (Some t).

Lemma fill_none : forall p r cs, fold_left (fill_step p r) cs None = None.
Proof. intros p r cs. induction cs as [|c cs IH]; [reflexivity|exact IH]. Qed.

Lemma fill_cons : forall p r c cs t,
  fill p r (c :: cs) t = match put3 p r t c with None => None | Some t' => fill p r cs t' end.
Proof.
  intros p r c cs t. unfold fill. cbn [fold_left]. unfold fill_step at 2.
  destruct (put3 p r t c) as [t'|]; [reflexivity|apply fill_none].
Qed.

(* every label in the table is justified by a c *)
Definition Just (p r : Z) (t : array Z) : Prop :=
  forall y, 0 <= y < p -> tget t y = 3 \/
    exists c, 1 <= c <= p - 1 /\ (tget t y = 0 \/ tget t y = 1 \/ tget t y = 2) /\ y = pos p r (tget t y) c.

Lemma put_Just : forall p r t t' k c, 0 < p <= 4194303 -> tlen t = p -> Just p r t ->
  (k = 0 \/ k = 1 \/ k = 2) -> 1 <= c <= p - 1 -> put t (pos p r k c) k = Some t' -> Just p r t'.
Proof.
  intros p r t t' k c Hp Hl HJ Hk Hc H y Hy.
  pose proof (pos_bound p r k c ltac:(lia)) as Hb.
  rewrite (put_get _ _ _ _ y H) by lia.
  destruct (Z.eqb_spec (pos p r k c) y) as [<-|Hne].
  - right. exists c. split; [lia|]. split; [exact Hk|reflexivity].
  - apply HJ. exact Hy.
Qed.

Lemma put3_spec : forall p r t t' c, 0 < p <= 4194303 -> tlen t = p -> 1 <= c <= p - 1 ->
  put3 p r t c = Some t' ->
  tlen t' = p /\ (Just p r t -> Just p r t') /\
  (forall y, 0 <= y < p -> tget t y <> 3 -> tget t' y = tget t y) /\
  (forall k, k = 0 \/ k = 1 \/ k = 2 -> tget t' (pos p r k c) = k).
Proof.
  intros p r t t' c Hp Hl Hc H. unfold put3 in H.
  destruct (put t (pos p r 0 c) 0) as [t1|] eqn:E1; [|discriminate].
  destruct (put t1 (pos p r 1 c) 1) as [t2|] eqn:E2; [|discriminate].
  pose proof (pos_bound p r 0 c ltac:(lia)) as B0.
  pose proof (pos_bound p r 1 c ltac:(lia)) as B1.
  pose proof (pos_bound p r 2 c ltac:(lia)) as B2.
  assert (L1 : tlen t1 = p) by (rewrite (put_len _ _ _ _ E1); exact Hl).
  assert (L2 : tlen t2 = p) by (rewrite (put_len _ _ _ _ E2); exact L1).
  assert (L3 : tlen t' = p) by (rewrite (put_len _ _ _ _ H); exact L2).
  assert (S1 : forall y, 0 <= y < p -> tget t y <> 3 -> tget t1 y = tget t y)
    by (intros; apply (put_stable _ _ _ _ _ E1); lia).
  assert (S2 : forall y, 0 <= y < p -> tget t1 y <> 3 -> tget t2 y = tget t1 y)
    by (intros; apply (put_stable _ _ _ _ _ E2); lia).
  assert (S3 : forall y, 0 <= y < p -> tget t2 y <> 3 -> tget t' y = tget t2 y)
    by (intros; apply (put_stable _ _ _ _ _ H); lia).
  split; [exact L3|]. split; [|split].
  - intro HJ.
    apply (put_Just p r t2 t' 2 c Hp L2); [|lia|exact Hc|exact H].
    apply (put_Just p r t1 t2 1 c Hp L1); [|lia|exact Hc|exact E2].
    apply (put_Just p r t t1 0 c Hp Hl HJ); [lia|exact Hc|exact E1].
  - intros y Hy Hn.
    assert (E1' : tget t1 y = tget t y) by (apply S1; auto).
    assert (E2' : tget t2 y = tget t1 y) by (apply S2; [exact Hy|rewrite E1'; exact Hn]).
    rewrite S3; [|exact Hy|rewrite E2', E1'; exact Hn]. rewrite E2'. exact E1'.
  - assert (K0 : tget t1 (pos p r 0 c) = 0) by (apply (put_here _ _ _ _ E1); lia).
    assert (K1 : tget t2 (pos p r 1 c) = 1) by (apply (put_here _ _ _ _ E2); lia).
    assert (K2 : tget t' (pos p r 2 c) = 2) by (apply (put_here _ _ _ _ H); lia).
    intros k [-> | [-> | ->]].
    + rewrite S3; [|exact B0|rewrite S2; [rewrite K0; discriminate|exact B0|rewrite K0; discriminate]].
      rewrite S2; [exact K0|exact B0|rewrite K0; discriminate].
    + rewrite S3; [exact K1|exact B1|rewrite K1; discriminate].
    + exact K2.
Qed.

Lemma fill_spec : forall p r cs t T, 0 < p <= 4194303 -> tlen t = p ->
  (forall c, In c cs -> 1 <= c <= p - 1) -> fill p r cs t = Some T ->
  tlen T = p /\ (Just p r t -> Just p r T) /\
  (forall y, 0 <= y < p -> tget t y <> 3 -> tget T y = tget t y) /\
  (forall c k, In c cs -> k = 0 \/ k = 1 \/ k = 2 -> tget T (pos p r k c) = k).
Proof.
  intros p r cs. induction cs as [|c cs IH]; intros t T Hp Hl Hcs H.
  - unfold fill in H. cbn [fold_left] in H. injection H as <-. split; [exact Hl|]. split; [auto|]. split; [auto|]. intros c k [].
  - rewrite fill_cons in H. destruct (put3 p r t c) as [t1|] eqn:E; [|discriminate].
    destruct (put3_spec p r t t1 c Hp Hl (Hcs c (or_introl eq_refl)) E) as [L1 [J1 [S1 K1]]].
    destruct (IH t1 T Hp L1 (fun c' H' => Hcs c' (or_intror H')) H) as [L2 [J2 [S2 K2]]].
    split; [exact L2|]. split; [|split].
    + intro HJ. apply J2, J1, HJ.
    + intros y Hy Hn. assert (E1 : tget t1 y = tget t y) by (apply S1; auto).
      rewrite S2; [exact E1|exact Hy|rewrite E1; exact Hn].
    + intros c' k [<-|Hin] Hk.
      * assert (Hb : 0 <= pos p r k c < p) by (apply pos_bound; lia).
        rewrite S2; [apply K1, Hk|exact Hb|rewrite K1 by exact Hk; lia].
      * apply K2; auto.
Qed.

(* ---------------------------------------------------------------- a checked table *)

Definition Good (p r : Z) (T : array Z) : Prop :=
  2 <= p <= 4194303 /\ tlen T = p /\ Just p r T /\
  (forall c k, 1 <= c <= p - 1 -> k = 0 \/ k = 1 \/ k = 2 -> tget T (pos p r k c) = k) /\
  tget T 0 = 3 /\
  (forall x, 1 <= x <= p - 1 -> tget T x <> 3).

Lemma label_range : forall p r T x, Good p r T -> 1 <= x <= p - 1 ->
  (tget T x = 0 \/ tget T x = 1 \/ tget T x = 2) /\
  exists c, 1 <= c <= p - 1 /\ x = pos p r (tget T x) c.
Proof.
  intros p r T x [Hp [Hl [HJ [HK [H0 Hcov]]]]] Hx.
  destruct (HJ x ltac:(lia)) as [E|[c [Hc [Hk Hy]]]].
  - exfalso. exact (Hcov x Hx E).
  - split; [exact Hk|]. exists c. auto.
Qed.

Lemma label_sound : forall p r T x, Good p r T -> 1 <= x <= p - 1 ->
  exists c, 1 <= c <= p - 1 /\ (p | x - rk r (tget T x) * (c * c * c)).
Proof.
  intros p r T x HG Hx. destruct (label_range p r T x HG Hx) as [_ [c [Hc Hy]]].
  exists c. split; [exact Hc|]. pattern x at 1. rewrite Hy. apply pos_cong.
  destruct HG. lia.
Qed.

Lemma label_complete : forall p r T x k c, Good p r T -> (k = 0 \/ k = 1 \/ k = 2) -> 1 <= x <= p - 1 ->
  ~ (p | c) -> (p | x - rk r k * (c * c * c)) -> tget T x = k.
Proof.
  intros p r T x k c HG Hk Hx Hc Hd.
  destruct HG as [Hp [Hl [HJ [HK [H0 Hcov]]]]].
  set (c' := c mod p).
  assert (Hc' : 1 <= c' <= p - 1).
  { assert (0 <= c' < p) by (apply Z.mod_pos_bound; lia).
    assert (c' <> 0) by (intro E; apply Hc; apply Z.mod_divide; [lia|exact E]). lia. }
  rewrite <- (HK c' k Hc' Hk). f_equal.
  unfold pos.
  assert (Ecube : (c' * c' * c') mod p = (c * c * c) mod p).
  { apply cong_mod_eq; [lia|].
    destruct (mod_sub_div c p ltac:(lia)) as [q Hq]. fold c' in Hq.
    exists (q * (c' * c' + c' * c + c * c)).
    replace (c' * c' * c' - c * c * c) with ((c' - c) * (c' * c' + c' * c + c * c)) by ring.
    rewrite Hq. ring. }
  rewrite Ecube, Z.mul_mod_idemp_r by lia.
  rewrite <- (Z.mod_small x p) at 1 by lia.
  apply cong_mod_eq; [lia|]. exact Hd.
Qed.

Lemma rel_inv : forall p r T u a, prime p -> Good p r T -> 1 <= u <= p - 1 -> 1 <= a <= p - 1 ->
  cubic_rel p u a -> tget T u = tget T a.
Proof.
  intros p r T u a Hpr HG Hu Ha [c [Hc Hd]].
  destruct (label_sound p r T a HG Ha) as [d [Hdr Hdd]].
  destruct (label_range p r T a HG Ha) as [Hk _].
  apply (label_complete p r T u (tget T a) (c * d) HG Hk Hu).
  - apply prime_nz_mul; auto. apply not_div_range. exact Hdr.
  - replace (u - rk r (tget T a) * (c * d * (c * d) * (c * d))) with
      ((u - c * c * c * a) + c * c * c * (a - rk r (tget T a) * (d * d * d))) by ring.
    apply Z.divide_add_r; [exact Hd|]. apply Z.divide_mul_r. exact Hdd.
Qed.

Lemma rel_conv : forall p r T u a, prime p -> Good p r T -> 1 <= u <= p - 1 -> 1 <= a <= p - 1 ->
  tget T u = tget T a -> cubic_rel p u a.
Proof.
  intros p r T u a Hpr HG Hu Ha E.
  destruct (label_sound p r T u HG Hu) as [e [Her Hed]].
  destruct (label_sound p r T a HG Ha) as [d [Hdr Hdd]].
  rewrite E in Hed.
  set (k := rk r (tget T a)) in *.
  destruct (prime_inverse p d Hpr (not_div_range p d Hdr)) as [t [Ht Hdt]].
  exists (e * t). split.
  - apply prime_nz_mul; auto. apply not_div_range. exact Her.
  - replace (u - e * t * (e * t) * (e * t) * a) with
      ((u - k * (e * e * e)) - (e * t * (e * t) * (e * t)) * (a - k * (d * d * d))
       - k * (e * e * e) * ((d * t - 1) * (d * t * (d * t) + d * t + 1))) by ring.
    apply Z.divide_sub_r; [apply Z.divide_sub_r|].
    + exact Hed.
    + apply Z.divide_mul_r. exact Hdd.
    + apply Z.divide_mul_r. apply Z.divide_mul_l. exact Hdt.
Qed.

(* ---------------------------------------------------------------- thin and N00 *)

Definition cnt (T : array Z) (p i j : Z) : nat :=
  List.length (filter (fun u => Z.eqb (tget T u) i && Z.eqb (tget T (u + 1)) j) (zrange 1 (p - 2))).

(* The label pairs read once; the counts the checker uses are taken from them, and equal cnt (cntl_cnt). *)
Definition lpairs (T : array Z) (p : Z) : list (Z * Z) :=
  map (fun u => (tget T u, tget T (u + 1))) (zrange 1 (p - 2)).

Definition cntl (PL : list (Z * Z)) (i j : Z) : nat :=
  List.length (filter (fun ab => Z.eqb (fst ab) i && Z.eqb (snd ab) j) PL).

Lemma len_filter_map : forall (A B : Type) (f : B -> bool) (g : A -> B) l,
  List.length (filter f (map g l)) = List.length (filter (fun x => f (g x)) l).
Proof.
  intros A B f g l. induction l as [|a l IH]; [reflexivity|].
  cbn [map filter]. destruct (f (g a)); cbn [List.length]; [f_equal|]; exact IH.
Qed.

Lemma cntl_cnt : forall T p i j, cntl (lpairs T p) i j = cnt T p i j.
Proof. intros T p i j. unfold cntl, lpairs, cnt. rewrite len_filter_map. reflexivity. Qed.

Definition pairs9 : list (Z * Z) :=
  [(0,0); (0,1); (0,2); (1,0); (1,1); (1,2); (2,0); (2,1); (2,2)].

Definition thin_l (PL : list (Z * Z)) : bool :=
  existsb (fun ij => Nat.eqb (cntl PL (fst ij) (snd ij)) 0) pairs9.

Definition thin_b (T : array Z) (p : Z) : bool := thin_l (lpairs T p).

Lemma in_pairs9 : forall i j, In (i, j) pairs9 -> (i = 0 \/ i = 1 \/ i = 2) /\ (j = 0 \/ j = 1 \/ j = 2).
Proof.
  intros i j H. simpl in H.
  repeat (destruct H as [H|H]; [injection H as <- <-; lia|]). destruct H.
Qed.

Lemma pairs9_in : forall i j, (i = 0 \/ i = 1 \/ i = 2) -> (j = 0 \/ j = 1 \/ j = 2) -> In (i, j) pairs9.
Proof. intros i j [-> | [-> | ->]] [-> | [-> | ->]]; simpl; tauto. Qed.

Lemma thin_equiv : forall p r T, prime p -> Good p r T -> (thin_b T p = true <-> thin p).
Proof.
  intros p r T Hpr HG. pose proof HG as [Hp [Hl [HJ [HK [H0 Hcov]]]]].
  unfold thin_b, thin_l. rewrite existsb_exists. split.
  - intros [[i j] [Hin Hz]]. cbn [fst snd] in Hz. rewrite cntl_cnt in Hz. apply Nat.eqb_eq in Hz.
    destruct (in_pairs9 i j Hin) as [Hi Hj].
    unfold cnt in Hz. rewrite filter_len0 in Hz.
    assert (Wit : forall k, (k = 0 \/ k = 1 \/ k = 2) -> 1 <= pos p r k 1 <= p - 1 /\ tget T (pos p r k 1) = k).
    { intros k Hk. assert (Hb := pos_bound p r k 1 ltac:(lia)).
      assert (Ek := HK 1 k ltac:(lia) Hk).
      split; [|exact Ek]. split; [|lia].
      destruct (Z.eq_dec (pos p r k 1) 0) as [E|E]; [|lia].
      exfalso. rewrite E in Ek. rewrite H0 in Ek. destruct Hk as [-> | [-> | ->]]; discriminate. }
    destruct (Wit i Hi) as [Ha Ea]. destruct (Wit j Hj) as [Hb Eb].
    exists (pos p r i 1), (pos p r j 1). split; [exact Ha|]. split; [exact Hb|].
    intros u Hu [R1 R2].
    assert (F := Hz u ltac:(apply in_zrange; lia)). simpl in F.
    rewrite (rel_inv p r T u (pos p r i 1) Hpr HG ltac:(lia) Ha R1) in F.
    rewrite (rel_inv p r T (u + 1) (pos p r j 1) Hpr HG ltac:(lia) Hb R2) in F.
    rewrite Ea, Eb, !Z.eqb_refl in F. discriminate F.
  - intros [a [b [Ha [Hb Hall]]]].
    destruct (label_range p r T a HG Ha) as [Hi _].
    destruct (label_range p r T b HG Hb) as [Hj _].
    exists (tget T a, tget T b). split; [apply pairs9_in; auto|].
    cbn [fst snd]. rewrite cntl_cnt. apply Nat.eqb_eq. unfold cnt. apply filter_len0. intros u Hu. apply in_zrange in Hu.
    destruct (Z.eqb_spec (tget T u) (tget T a)) as [E1|E1]; [|reflexivity].
    destruct (Z.eqb_spec (tget T (u + 1)) (tget T b)) as [E2|E2]; [|reflexivity].
    exfalso. apply (Hall u ltac:(lia)). split.
    + apply (rel_conv p r T); auto; lia.
    + apply (rel_conv p r T); auto; lia.
Qed.

Lemma cube_label : forall p r T x, Good p r T -> 1 <= x <= p - 1 -> Z.eqb (tget T x) 0 = is_cube p x.
Proof.
  intros p r T x HG Hx. apply Bool.eq_true_iff_eq. rewrite Z.eqb_eq. unfold is_cube.
  rewrite existsb_exists. pose proof HG as [Hp _]. split.
  - intro E. destruct (label_sound p r T x HG Hx) as [c [Hc Hd]].
    rewrite E in Hd. cbn [rk Z.eqb] in Hd.
    exists c. split; [rewrite range1_zrange; apply in_zrange; lia|].
    apply Z.eqb_eq. apply Z.mod_divide; [lia|].
    replace (c * c * c - x) with (- (x - 1 * (c * c * c))) by ring. apply Z.divide_opp_r. exact Hd.
  - intros [c [Hin Hc]]. rewrite range1_zrange, in_zrange in Hin.
    apply Z.eqb_eq, Z.mod_divide in Hc; [|lia].
    apply (label_complete p r T x 0 c HG ltac:(lia) Hx (not_div_range p c ltac:(lia))).
    cbn [rk Z.eqb]. replace (x - 1 * (c * c * c)) with (- (c * c * c - x)) by ring.
    apply Z.divide_opp_r. exact Hc.
Qed.

Lemma cnt00_N00 : forall p r T, Good p r T -> cnt T p 0 0 = N00 p.
Proof.
  intros p r T HG. pose proof HG as [Hp _]. unfold cnt, N00. rewrite range1_zrange. f_equal.
  apply filter_ext_in. intros u Hu. apply in_zrange in Hu.
  rewrite (cube_label p r T u HG ltac:(lia)), (cube_label p r T (u + 1) HG ltac:(lia)). reflexivity.
Qed.

(* ---------------------------------------------------------------- Gauss's L *)

Definition cond (p L : Z) : bool :=
  Z.eqb (L mod 3) 1 && Z.leb 0 (4 * p - L * L) && Z.eqb ((4 * p - L * L) mod 27) 0 &&
  Z.eqb (Z.sqrt ((4 * p - L * L) / 27) * Z.sqrt ((4 * p - L * L) / 27)) ((4 * p - L * L) / 27).

Definition gauss_ok (p c00 : Z) : bool :=
  forallb (fun L => negb (cond p L) || Z.eqb (9 * c00) (p - 8 + L)) (zrange (- Z.sqrt (4 * p)) (Z.sqrt (4 * p)))
  && existsb (cond p) (zrange (- Z.sqrt (4 * p)) (Z.sqrt (4 * p))).

Lemma sqrt_sq_abs : forall M, Z.sqrt (M * M) = Z.abs M.
Proof.
  intro M. replace (M * M) with (Z.abs M * Z.abs M)
    by (destruct (Z.abs_spec M) as [[_ E]|[_ E]]; rewrite E; ring).
  apply Z.sqrt_square. lia.
Qed.

Lemma cond_true : forall p L M, 4 * p = L * L + 27 * (M * M) -> L mod 3 = 1 -> cond p L = true.
Proof.
  intros p L M H H3. unfold cond.
  replace (4 * p - L * L) with (M * M * 27) by (rewrite H; ring).
  rewrite Z.mod_mul, Z.div_mul by lia. rewrite sqrt_sq_abs.
  replace (Z.abs M * Z.abs M) with (M * M) by (destruct (Z.abs_spec M) as [[_ E]|[_ E]]; rewrite E; ring).
  rewrite H3, !Z.eqb_refl.
  replace (Z.leb 0 (M * M * 27)) with true by (symmetry; apply Z.leb_le; nia). reflexivity.
Qed.

Lemma L_in_range : forall p L M, 4 * p = L * L + 27 * (M * M) -> - Z.sqrt (4 * p) <= L <= Z.sqrt (4 * p).
Proof.
  intros p L M H. assert (H1 : L * L <= 4 * p) by nia.
  apply Z.sqrt_le_mono in H1. rewrite sqrt_sq_abs in H1. lia.
Qed.

Lemma gauss_sound : forall p c, gauss_ok p c = true ->
  (forall L M, 4 * p = L * L + 27 * (M * M) -> L mod 3 = 1 -> 9 * c = p - 8 + L) /\
  (exists L M, 4 * p = L * L + 27 * (M * M) /\ L mod 3 = 1).
Proof.
  intros p c H. unfold gauss_ok in H. apply andb_true_iff in H as [Hall Hex]. split.
  - intros L M HL H3. rewrite forallb_forall in Hall.
    specialize (Hall L ltac:(apply in_zrange; apply (L_in_range p L M HL))).
    rewrite (cond_true p L M HL H3) in Hall. simpl in Hall. apply Z.eqb_eq. exact Hall.
  - rewrite existsb_exists in Hex. destruct Hex as [L [_ Hc]]. unfold cond in Hc.
    repeat rewrite andb_true_iff in Hc. destruct Hc as [[[H3 H0] H27] Hsq].
    apply Z.eqb_eq in H3. apply Z.leb_le in H0. apply Z.eqb_eq in H27. apply Z.eqb_eq in Hsq.
    exists L, (Z.sqrt ((4 * p - L * L) / 27)). split; [|exact H3].
    rewrite Hsq. apply Z.div_exact in H27; [|lia]. lia.
Qed.

(* ---------------------------------------------------------------- primes *)

Definition is_prime_b (p : Z) : bool :=
  Z.leb 2 p && forallb (fun d => negb (Z.eqb (p mod d) 0)) (zrange 2 (Z.sqrt p)).

Lemma prime_is_prime_b : forall p, prime p -> is_prime_b p = true.
Proof.
  intros p Hp. pose proof (prime_ge_2 p Hp) as H2. unfold is_prime_b.
  apply andb_true_iff. split; [apply Z.leb_le; exact H2|].
  apply forallb_forall. intros e He. apply in_zrange in He.
  destruct (Z.eqb_spec (p mod e) 0) as [Hm|Hm]; [exfalso|reflexivity].
  pose proof (Z.sqrt_lt_lin p ltac:(lia)) as Hs.
  apply Z.mod_divide in Hm; [|lia].
  destruct (prime_divisors p Hp e Hm) as [Ed|[Ed|[Ed|Ed]]]; subst; lia.
Qed.

(* ---------------------------------------------------------------- the checker *)

(* the hint r: the least non-cube; nothing below depends on it being right *)
Definition cube_set (cs : list Z) (p : Z) : Z -> bool :=
  fold_left (fun m c => let y := (c * c * c) mod p in fun x => if Z.eqb x y then true else m x) cs (fun _ => false).

Definition first_out (xs : list Z) (m : Z -> bool) : Z :=
  match find (fun x => negb (m x)) xs with Some x => x | None => 0 end.

Definition hint_r (p : Z) : Z :=
  if Z.eqb p 19 then 1 else first_out (zrange 1 (p - 1)) (cube_set (zrange 1 (p - 1)) p).

Definition check_counts (p : Z) (PL : list (Z * Z)) : bool :=
  Bool.eqb (thin_l PL) (Z.eqb p 7 || Z.eqb p 13) && gauss_ok p (Z.of_nat (cntl PL 0 0)).

Definition check_p (p : Z) : bool :=
  match fill p (hint_r p) (zrange 1 (p - 1)) (tmake p) with
  | None => false
  | Some T =>
      Z.eqb (tget T 0) 3
      && forallb (fun x => negb (Z.eqb (tget T x) 3)) (zrange 1 (p - 1))
      && check_counts p (lpairs T p)
  end.

Definition allp (N : Z) : bool :=
  Z.leb N 4194303 &&
  forallb (fun p => negb (Z.eqb (p mod 3) 1 && is_prime_b p) || check_p p) (zrange 2 N).

Lemma check_p_sound : forall p, prime p -> p <= 4194303 -> check_p p = true ->
  (thin p <-> p = 7 \/ p = 13) /\
  (forall L M, 4 * p = L * L + 27 * (M * M) -> L mod 3 = 1 -> 9 * Z.of_nat (N00 p) = p - 8 + L) /\
  (exists L M, 4 * p = L * L + 27 * (M * M) /\ L mod 3 = 1).
Proof.
  intros p Hpr Hmax H. pose proof (prime_ge_2 p Hpr) as H2. unfold check_p in H.
  set (r := hint_r p) in H.
  destruct (fill p r (zrange 1 (p - 1)) (tmake p)) as [T|] eqn:E; [|discriminate].
  repeat rewrite andb_true_iff in H. destruct H as [[H0 Hcov] Hcc].
  unfold check_counts in Hcc. apply andb_true_iff in Hcc as [Hthin Hg].
  change (thin_l (lpairs T p)) with (thin_b T p) in Hthin. rewrite cntl_cnt in Hg.
  apply Z.eqb_eq in H0. rewrite forallb_forall in Hcov. apply Bool.eqb_prop in Hthin.
  destruct (fill_spec p r _ _ T ltac:(lia) (tlen_make p ltac:(lia))
              (fun c Hc => proj1 (in_zrange 1 (p - 1) c) Hc) E) as [Hl [HJ [_ HK]]].
  assert (HG : Good p r T).
  { split; [lia|]. split; [exact Hl|]. split.
    { apply HJ. intros y _. left. apply tget_make. }
    split; [intros c k Hc Hk; apply HK; [apply in_zrange; lia|exact Hk]|].
    split; [exact H0|].
    intros x Hx E3. specialize (Hcov x ltac:(apply in_zrange; lia)). rewrite E3 in Hcov. discriminate. }
  split; [|rewrite <- (cnt00_N00 p r T HG); exact (gauss_sound p _ Hg)].
  rewrite <- (thin_equiv p r T Hpr HG), Hthin, orb_true_iff, !Z.eqb_eq. tauto.
Qed.

Theorem allp_sound : forall N, allp N = true -> T N.
Proof.
  intros N H. unfold allp in H. apply andb_true_iff in H as [HN Hall].
  apply Z.leb_le in HN. rewrite forallb_forall in Hall.
  assert (Hc : forall p, prime p -> p <= N -> p mod 3 = 1 -> check_p p = true).
  { intros p Hp HpN H3. pose proof (prime_ge_2 p Hp).
    specialize (Hall p ltac:(apply in_zrange; lia)).
    rewrite (proj2 (Z.eqb_eq _ _) H3), (prime_is_prime_b p Hp) in Hall. exact Hall. }
  split; [|split].
  - intros p Hp HpN H3. exact (proj1 (check_p_sound p Hp ltac:(lia) (Hc p Hp HpN H3))).
  - intros p L M Hp HpN H3. exact (proj1 (proj2 (check_p_sound p Hp ltac:(lia) (Hc p Hp HpN H3))) L M).
  - intros p Hp HpN H3. exact (proj2 (proj2 (check_p_sound p Hp ltac:(lia) (Hc p Hp HpN H3)))).
Qed.

Theorem T999 : T 999.
Proof. apply allp_sound. vm_compute. reflexivity. Qed.

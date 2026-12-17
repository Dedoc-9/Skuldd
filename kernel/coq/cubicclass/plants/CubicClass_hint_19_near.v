(* CubicClass.v: a proof of CUBICCLASS_Statement.CUBICCLASS. Written by the assistant (Opus 5.5), 2026-12-16 (UTC).
   Method.
   - CENSUS: two booleans run by vm_compute. Each entry of A80 passes trial division by every d in 2 .. n-1, proved
     to give primality (prime_alt of the standard library); and every n in 1 .. 999 that passes trial division by the
     d in 2 .. sqrt n with n mod 3 = 1 is in A80, where trial division is used only in the direction it is proved:
     a prime passes (prime_divisors).
   - TB 999: a checker run by vm_compute, as cubicsign's. For each prime p <= 999 with p mod 3 = 1, every M with
     27 M^2 <= 4p and both square roots L of 4p - 27 M^2 are tried, which covers every pair with
     4p = L^2 + 27 M^2; a pair that satisfies rep has its ten conjuncts checked. The labels are computed with a fast
     modular power (Pos.iter_op of the standard library), proved equal to cls. A hint pair, which nothing needs to
     trust, witnesses that a pair exists.
   - COVER and SHIFT, for every prime p with p mod 3 = 1, by elementary proofs. Fermat's little theorem: the product
     of 1 .. p-1 is unchanged when each factor is multiplied by a unit d mod p, since two lists with no repeats and
     the same members have the same product. With a = L + 9M and b = L - 9M: p divides neither 2, 3 nor M, so a, b
     and a - b are units; b^3 = a^3 mod p; for r = u^((p-1)/3), r^3 = 1 and
     (r - 1)(a r - b)(b r - a) = 4p (r - 1)^3 - 108 M^2 (r^3 - 1), so one of cls's three tests holds (COVER); at
     most one holds, and labels add mod 3 under multiplication. SHIFT follows by the substitution u = d v, which
     reorders 1 .. p-1.
   No recursive definition in this file, no primitive integers or arrays, and no library beyond the statement's and
   Lia. *)
From Coq Require Import ZArith Znumtheory List Bool Lia.
From MKF.cubicclass Require Import CUBICCLASS_Statement.
Import ListNotations.
Open Scope Z_scope.

(* ---------------------------------------------------------------- lists *)

Definition zrange (a b : Z) : list Z := map (fun n => a + Z.of_nat n) (seq 0 (Z.to_nat (b - a + 1))).

Lemma in_zrange : forall a b x, In x (zrange a b) <-> a <= x <= b.
Proof.
  intros a b x. unfold zrange. rewrite in_map_iff. split.
  - intros [n [<- Hn]]. apply in_seq in Hn. lia.
  - intro H. exists (Z.to_nat (x - a)). split; [lia|]. apply in_seq. lia.
Qed.

Lemma zrange1_zrange : forall n, zrange1 n = zrange 1 n.
Proof.
  intro n. unfold zrange1, zrange. replace (n - 1 + 1) with n by ring.
  rewrite <- seq_shift, map_map. apply map_ext. intro k. lia.
Qed.

Lemma NoDup_map_on : forall (A B : Type) (f : A -> B) (l : list A),
  (forall x y, In x l -> In y l -> f x = f y -> x = y) -> NoDup l -> NoDup (map f l).
Proof.
  intros A B f l. induction l as [|a l IH]; intros Hinj Hnd; cbn [map]; [constructor|].
  apply NoDup_cons_iff in Hnd as [Hna Hnd]. constructor.
  - intro Hin. apply in_map_iff in Hin as [y [Hy Hyl]].
    assert (E : y = a) by (apply Hinj; [right; exact Hyl|left; reflexivity|exact Hy]).
    subst y. contradiction.
  - apply IH; [|exact Hnd]. intros x y Hx Hy Hf. apply Hinj; [right; exact Hx|right; exact Hy|exact Hf].
Qed.

Lemma NoDup_zrange : forall a b, NoDup (zrange a b).
Proof.
  intros a b. unfold zrange. apply NoDup_map_on; [|apply seq_NoDup]. intros x y _ _ H. cbv beta in H. lia.
Qed.

Lemma nodup_filter : forall (f : Z -> bool) (l : list Z), NoDup l -> NoDup (filter f l).
Proof.
  intros f l. induction l as [|x l IH]; intro H; [constructor|].
  apply NoDup_cons_iff in H as [Hx Hl]. cbn [filter]. destruct (f x).
  - constructor; [|exact (IH Hl)]. intro Hin. apply filter_In in Hin as [Hin _]. contradiction.
  - exact (IH Hl).
Qed.

Lemma len_filter_map : forall (A B : Type) (f : B -> bool) (g : A -> B) (l : list A),
  length (filter f (map g l)) = length (filter (fun x => f (g x)) l).
Proof.
  intros A B f g l. induction l as [|a l IH]; [reflexivity|].
  cbn [map filter]. destruct (f (g a)); cbn [length]; [f_equal|]; exact IH.
Qed.

(* Two lists with no repeats and the same members give the same fold, for an operation that commutes on the left. *)
Lemma fold_mid : forall (op : Z -> Z -> Z) (e : Z), (forall x y z, op x (op y z) = op y (op x z)) ->
  forall (l1 l2 : list Z) (a : Z), fold_right op e (l1 ++ a :: l2) = op a (fold_right op e (l1 ++ l2)).
Proof.
  intros op e Hc l1 l2 a. induction l1 as [|x l1 IH]; [reflexivity|].
  cbn [app fold_right]. rewrite IH. apply Hc.
Qed.

Lemma same_fold : forall (op : Z -> Z -> Z) (e : Z), (forall x y z, op x (op y z) = op y (op x z)) ->
  forall l l' : list Z, NoDup l -> NoDup l' -> (forall x, In x l <-> In x l') ->
  fold_right op e l = fold_right op e l'.
Proof.
  intros op e Hc l. induction l as [|a l IH]; intros l' Hn Hn' Hs.
  - destruct l' as [|b l']; [reflexivity|].
    exfalso. exact (proj2 (Hs b) (or_introl eq_refl)).
  - assert (Ha : In a l') by (apply Hs; left; reflexivity).
    destruct (in_split a l' Ha) as [l1 [l2 E]]. subst l'.
    apply NoDup_cons_iff in Hn as [Hna Hn].
    rewrite (fold_mid op e Hc l1 l2 a). cbn [fold_right]. f_equal.
    apply IH; [exact Hn| |].
    + eapply NoDup_remove_1. exact Hn'.
    + intro x. split.
      * intro Hx. assert (Hx' : In x (l1 ++ a :: l2)) by (apply Hs; right; exact Hx).
        apply in_app_or in Hx'. apply in_or_app.
        destruct Hx' as [Hx1|[Hx2|Hx2]]; [left; exact Hx1| |right; exact Hx2].
        subst x. contradiction.
      * intro Hx. assert (Hxa : x <> a).
        { intro E. subst x. eapply NoDup_remove_2; [exact Hn'|exact Hx]. }
        assert (Hx' : In x (l1 ++ a :: l2)).
        { apply in_app_or in Hx. apply in_or_app.
          destruct Hx as [Hx1|Hx2]; [left; exact Hx1|right; right; exact Hx2]. }
        apply Hs in Hx'. destruct Hx' as [E|E]; [congruence|exact E].
Qed.

Lemma len_fold : forall (f : Z -> bool) (l : list Z),
  Z.of_nat (length (filter f l)) = fold_right (fun x acc => (if f x then 1 else 0) + acc) 0 l.
Proof.
  intros f l. induction l as [|x l IH]; [reflexivity|].
  cbn [filter fold_right]. destruct (f x); cbn [length]; lia.
Qed.

Lemma same_len : forall (f : Z -> bool) (l l' : list Z), NoDup l -> NoDup l' -> (forall x, In x l <-> In x l') ->
  length (filter f l) = length (filter f l').
Proof.
  intros f l l' Hn Hn' Hs. apply Nat2Z.inj. rewrite !len_fold.
  apply same_fold; [intros x y z; cbv beta; ring|exact Hn|exact Hn'|exact Hs].
Qed.

Definition prodl (l : list Z) : Z := fold_right Z.mul 1 l.

(* ---------------------------------------------------------------- arithmetic mod p *)

Lemma mod_sub_div : forall a p, p <> 0 -> (p | a mod p - a).
Proof. intros a p Hp. rewrite (Z.mod_eq a p Hp). exists (- (a / p)). ring. Qed.

Lemma cong_mod_eq : forall p a b, 0 < p -> (p | a - b) -> a mod p = b mod p.
Proof.
  intros p a b Hp [q Hq]. replace a with (b + q * p) by (rewrite <- Hq; ring).
  apply Z.mod_add. lia.
Qed.

Lemma mod_eq_div : forall p a b, 0 < p -> a mod p = b mod p -> (p | a - b).
Proof.
  intros p a b Hp E. apply Z.mod_divide; [lia|].
  rewrite Zminus_mod, E, Z.sub_diag. apply Z.mod_0_l. lia.
Qed.

Lemma not_div_range : forall p c, 1 <= c <= p - 1 -> ~ (p | c).
Proof.
  intros p c Hc [q Hq]. subst c. assert (Hp : 2 <= p) by lia.
  destruct (Z.le_gt_cases q 0) as [Hq|Hq]; nia.
Qed.

Lemma prime_nz_mul : forall p a b, prime p -> ~ (p | a) -> ~ (p | b) -> ~ (p | a * b).
Proof. intros p a b Hp Ha Hb H. destruct (prime_mult p Hp a b H); contradiction. Qed.

Lemma cancel : forall p x y, prime p -> ~ (p | x) -> (p | x * y) -> (p | y).
Proof. intros p x y Hp Hx H. destruct (prime_mult p Hp x y H) as [H1|H1]; [contradiction|exact H1]. Qed.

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

(* ---------------------------------------------------------------- Fermat's little theorem *)

Definition mulr (p d : Z) (l : list Z) : list Z := map (fun v => (d * v) mod p) l.

Lemma prodl_nz : forall p l, prime p -> (forall x, In x l -> ~ (p | x)) -> ~ (p | prodl l).
Proof.
  intros p l Hp H. induction l as [|x l IH].
  - change (~ (p | 1)). intro D. pose proof (prime_ge_2 p Hp). apply Z.divide_pos_le in D; lia.
  - change (~ (p | x * prodl l)). apply prime_nz_mul; [exact Hp|apply H; left; reflexivity|].
    apply IH. intros y Hy. apply H. right. exact Hy.
Qed.

Lemma prodl_mulr_cong : forall p d l, 0 < p ->
  (p | prodl (mulr p d l) - d ^ Z.of_nat (length l) * prodl l).
Proof.
  intros p d l Hp. induction l as [|v l IH].
  - exists 0. reflexivity.
  - change (prodl (mulr p d (v :: l))) with ((d * v) mod p * prodl (mulr p d l)).
    change (prodl (v :: l)) with (v * prodl l). cbn [length].
    rewrite Nat2Z.inj_succ, Z.pow_succ_r by lia.
    replace ((d * v) mod p * prodl (mulr p d l) - d * d ^ Z.of_nat (length l) * (v * prodl l)) with
      (((d * v) mod p - d * v) * prodl (mulr p d l) +
       d * v * (prodl (mulr p d l) - d ^ Z.of_nat (length l) * prodl l)) by ring.
    apply Z.divide_add_r.
    + apply Z.divide_mul_l. apply mod_sub_div. lia.
    + apply Z.divide_mul_r. exact IH.
Qed.

Lemma mulr_same : forall p d, prime p -> ~ (p | d) ->
  NoDup (mulr p d (zrange 1 (p - 1))) /\
  (forall x, In x (mulr p d (zrange 1 (p - 1))) <-> In x (zrange 1 (p - 1))).
Proof.
  intros p d Hp Hd. pose proof (prime_ge_2 p Hp) as H2. split.
  - unfold mulr. apply NoDup_map_on; [|apply NoDup_zrange].
    intros x y Hx Hy E. cbv beta in E. apply in_zrange in Hx. apply in_zrange in Hy.
    assert (Hdiv : (p | d * (x - y))).
    { replace (d * (x - y)) with (d * x - d * y) by ring. apply mod_eq_div; [lia|exact E]. }
    destruct (prime_mult p Hp d (x - y) Hdiv) as [Hdd|Hxy]; [contradiction|].
    destruct (Z.lt_total x y) as [Hlt|[Heq|Hgt]]; [exfalso| exact Heq |exfalso].
    + apply (not_div_range p (y - x)); [lia|].
      replace (y - x) with (- (x - y)) by ring. apply (proj2 (Z.divide_opp_r p (x - y))). exact Hxy.
    + apply (not_div_range p (x - y)); [lia|exact Hxy].
  - intro x. unfold mulr. rewrite in_map_iff. split.
    + intros [v [<- Hv]]. cbv beta. apply in_zrange in Hv. apply in_zrange.
      assert (B : 0 <= (d * v) mod p < p) by (apply Z.mod_pos_bound; lia).
      assert ((d * v) mod p <> 0).
      { intro E. assert (D : (p | d * v)) by (apply Z.mod_divide; [lia|exact E]).
        destruct (prime_mult p Hp d v D) as [D'|D']; [contradiction|].
        apply (not_div_range p v); [lia|exact D']. }
      lia.
    + intro Hx. apply in_zrange in Hx.
      destruct (prime_inverse p d Hp Hd) as [t [Ht Hdt]].
      exists ((t * x) mod p). split.
      * cbv beta. rewrite Z.mul_mod_idemp_r by lia.
        transitivity (x mod p); [|apply Z.mod_small; lia].
        apply cong_mod_eq; [lia|].
        replace (d * (t * x) - x) with ((d * t - 1) * x) by ring. apply Z.divide_mul_l. exact Hdt.
      * apply in_zrange.
        assert (B : 0 <= (t * x) mod p < p) by (apply Z.mod_pos_bound; lia).
        assert ((t * x) mod p <> 0).
        { intro E. assert (D : (p | t * x)) by (apply Z.mod_divide; [lia|exact E]).
          destruct (prime_mult p Hp t x D) as [D'|D']; [contradiction|].
          apply (not_div_range p x); [lia|exact D']. }
        lia.
Qed.

Lemma fermat : forall p d, prime p -> ~ (p | d) -> (p | d ^ (p - 1) - 1).
Proof.
  intros p d Hp Hd. pose proof (prime_ge_2 p Hp) as H2.
  destruct (mulr_same p d Hp Hd) as [Hn Hs].
  assert (E : prodl (mulr p d (zrange 1 (p - 1))) = prodl (zrange 1 (p - 1))).
  { unfold prodl. apply (same_fold Z.mul 1); [intros; ring|exact Hn|apply NoDup_zrange|exact Hs]. }
  assert (HL : Z.of_nat (length (zrange 1 (p - 1))) = p - 1).
  { unfold zrange. rewrite length_map, length_seq. lia. }
  pose proof (prodl_mulr_cong p d (zrange 1 (p - 1)) ltac:(lia)) as C. rewrite E, HL in C.
  assert (NP : ~ (p | prodl (zrange 1 (p - 1)))).
  { apply prodl_nz; [exact Hp|]. intros x Hx. apply in_zrange in Hx. apply not_div_range. lia. }
  replace (prodl (zrange 1 (p - 1)) - d ^ (p - 1) * prodl (zrange 1 (p - 1))) with
    (- ((d ^ (p - 1) - 1) * prodl (zrange 1 (p - 1)))) in C by ring.
  apply (proj1 (Z.divide_opp_r _ _)) in C.
  destruct (prime_mult p Hp _ _ C) as [H|H]; [exact H|contradiction].
Qed.

Lemma count_perm : forall p d (P : Z -> bool), prime p -> ~ (p | d) ->
  length (filter P (zrange 1 (p - 1))) = length (filter (fun v => P ((d * v) mod p)) (zrange 1 (p - 1))).
Proof.
  intros p d P Hp Hd. destruct (mulr_same p d Hp Hd) as [Hn Hs].
  rewrite (same_len P (zrange 1 (p - 1)) (mulr p d (zrange 1 (p - 1))) (NoDup_zrange 1 (p - 1)) Hn).
  - unfold mulr. apply len_filter_map.
  - intro x. split; intro H; apply Hs; exact H.
Qed.

(* ---------------------------------------------------------------- the label *)

Lemma pow_cong_nat : forall p x y n, (p | x - y) -> (p | x ^ Z.of_nat n - y ^ Z.of_nat n).
Proof.
  intros p x y n H. induction n as [|n IH].
  - exists 0. reflexivity.
  - rewrite Nat2Z.inj_succ, !Z.pow_succ_r by lia.
    replace (x * x ^ Z.of_nat n - y * y ^ Z.of_nat n)
      with ((x - y) * x ^ Z.of_nat n + y * (x ^ Z.of_nat n - y ^ Z.of_nat n)) by ring.
    apply Z.divide_add_r; [apply Z.divide_mul_l; exact H|apply Z.divide_mul_r; exact IH].
Qed.

Lemma pow_cong : forall p x y e, 0 <= e -> (p | x - y) -> (p | x ^ e - y ^ e).
Proof. intros p x y e He H. rewrite <- (Z2Nat.id e He). apply pow_cong_nat. exact H. Qed.

Definition lab (p L M r : Z) : Z :=
  if (r - 1) mod p =? 0 then 0
  else if ((L + 9 * M) * r - (L - 9 * M)) mod p =? 0 then 1
  else if ((L - 9 * M) * r - (L + 9 * M)) mod p =? 0 then 2
  else 3.

Lemma cls_lab : forall p L M u, cls p L M u = lab p L M (u ^ ((p - 1) / 3)).
Proof. intros p L M u. reflexivity. Qed.

Lemma lab_cong : forall p L M r r', 0 < p -> (p | r - r') -> lab p L M r = lab p L M r'.
Proof.
  intros p L M r r' Hp H. unfold lab.
  assert (E0 : (r - 1) mod p = (r' - 1) mod p).
  { apply cong_mod_eq; [exact Hp|]. replace (r - 1 - (r' - 1)) with (r - r') by ring. exact H. }
  assert (E1 : ((L + 9 * M) * r - (L - 9 * M)) mod p = ((L + 9 * M) * r' - (L - 9 * M)) mod p).
  { apply cong_mod_eq; [exact Hp|].
    replace ((L + 9 * M) * r - (L - 9 * M) - ((L + 9 * M) * r' - (L - 9 * M))) with ((L + 9 * M) * (r - r'))
      by ring.
    apply Z.divide_mul_r. exact H. }
  assert (E2 : ((L - 9 * M) * r - (L + 9 * M)) mod p = ((L - 9 * M) * r' - (L + 9 * M)) mod p).
  { apply cong_mod_eq; [exact Hp|].
    replace ((L - 9 * M) * r - (L + 9 * M) - ((L - 9 * M) * r' - (L + 9 * M))) with ((L - 9 * M) * (r - r'))
      by ring.
    apply Z.divide_mul_r. exact H. }
  rewrite E0, E1, E2. reflexivity.
Qed.

Lemma cls_cong : forall p L M x y, 0 < p -> (p | x - y) -> cls p L M x = cls p L M y.
Proof.
  intros p L M x y Hp H. rewrite !cls_lab. apply lab_cong; [exact Hp|].
  apply pow_cong; [apply Z.div_pos; lia|exact H].
Qed.

(* The fast modular power: Pos.iter_op of the standard library, square and multiply. *)
Definition mulm (m x y : Z) : Z := (x * y) mod m.
Definition mp (b e m : Z) : Z := match e with Zpos q => Pos.iter_op (mulm m) q (b mod m) | _ => 1 mod m end.

Lemma mulm_assoc : forall m x y z, m <> 0 -> mulm m x (mulm m y z) = mulm m (mulm m x y) z.
Proof.
  intros m x y z Hm. unfold mulm. rewrite Z.mul_mod_idemp_r, Z.mul_mod_idemp_l by exact Hm. f_equal. ring.
Qed.

Lemma iter_mulm : forall m b q, 0 < m -> Pos.iter_op (mulm m) q (b mod m) = (b ^ Z.pos q) mod m.
Proof.
  intros m b q Hm. induction q as [|q IH] using Pos.peano_ind.
  - cbn [Pos.iter_op]. rewrite Z.pow_1_r. reflexivity.
  - rewrite Pos.iter_op_succ by (intros x y z; apply mulm_assoc; lia).
    rewrite IH. unfold mulm.
    rewrite Z.mul_mod_idemp_l, Z.mul_mod_idemp_r by lia.
    rewrite Pos2Z.inj_succ, Z.pow_succ_r by lia. reflexivity.
Qed.

Lemma mp_correct : forall b e m, 0 < m -> 0 <= e -> mp b e m = (b ^ e) mod m.
Proof.
  intros b e m Hm He. destruct e as [|q|q].
  - reflexivity.
  - unfold mp. apply iter_mulm. exact Hm.
  - lia.
Qed.

Definition clsf (p L M u : Z) : Z := lab p L M (mp u ((p - 1) / 3) p).

Lemma clsf_cls : forall p L M u, 1 <= p -> clsf p L M u = cls p L M u.
Proof.
  intros p L M u Hp. unfold clsf. rewrite cls_lab.
  assert (He : 0 <= (p - 1) / 3) by (apply Z.div_pos; lia).
  rewrite (mp_correct u _ p ltac:(lia) He).
  apply lab_cong; [lia|]. apply mod_sub_div. lia.
Qed.

(* ---------------------------------------------------------------- primes and the census *)

(* trial division by every d in 2 .. n-1: sound (a pass means prime) *)
Definition is_prime_f (n : Z) : bool :=
  Z.ltb 1 n && forallb (fun d => negb (Z.eqb (n mod d) 0)) (zrange 2 (n - 1)).

Lemma is_prime_f_sound : forall n, is_prime_f n = true -> prime n.
Proof.
  intros n H. unfold is_prime_f in H. apply andb_true_iff in H as [H1 H2].
  apply Z.ltb_lt in H1. rewrite forallb_forall in H2.
  apply prime_alt. unfold prime'. split; [exact H1|].
  intros d Hd Hdiv. specialize (H2 d ltac:(apply in_zrange; lia)). cbv beta in H2.
  assert (E : n mod d = 0) by (apply Z.mod_divide; [lia|exact Hdiv]).
  rewrite E in H2. cbn in H2. discriminate H2.
Qed.

(* trial division by every d in 2 .. sqrt n: complete (a prime passes) *)
Definition is_prime_b (p : Z) : bool :=
  Z.leb 2 p && forallb (fun d => negb (Z.eqb (p mod d) 0)) (zrange 2 (Z.sqrt p)).

Lemma prime_is_prime_b : forall p, prime p -> is_prime_b p = true.
Proof.
  intros p Hp. pose proof (prime_ge_2 p Hp) as H2. unfold is_prime_b.
  apply andb_true_iff. split; [apply Z.leb_le; exact H2|].
  apply forallb_forall. intros e He. apply in_zrange in He.
  destruct (Z.eqb_spec (p mod e) 0) as [Hm|Hm]; [exfalso|reflexivity].
  pose proof (Z.sqrt_lt_lin p ltac:(lia)) as Hs.
  assert (Hd : (e | p)) by (apply Z.mod_divide; [lia|exact Hm]).
  destruct (prime_divisors p Hp e Hd) as [Ed|[Ed|[Ed|Ed]]]; subst; lia.
Qed.

(* Stated for any list A, so that no conversion in the proof can compute the census itself: only vm_compute does,
   in census_holds. *)
Lemma census_sound : forall A : list Z,
  Nat.eqb (length A) 80%nat &&
  forallb (fun n => is_prime_f n && Z.eqb (n mod 3) 1) A &&
  forallb (fun n => negb (is_prime_b n && Z.eqb (n mod 3) 1) || existsb (Z.eqb n) A) (zrange 1 999) = true ->
  length A = 80%nat /\ (forall n, 1 <= n <= 999 -> (In n A <-> prime n /\ n mod 3 = 1)).
Proof.
  intros A H. apply andb_true_iff in H as [H H2]. apply andb_true_iff in H as [Hl H1].
  split; [apply Nat.eqb_eq; exact Hl|].
  intros n Hn. split.
  - intro Hin. rewrite forallb_forall in H1. specialize (H1 n Hin). cbv beta in H1.
    apply andb_true_iff in H1 as [Hp H3]. split; [apply is_prime_f_sound; exact Hp|apply Z.eqb_eq; exact H3].
  - intros [Hp H3]. rewrite forallb_forall in H2. specialize (H2 n ltac:(apply in_zrange; lia)). cbv beta in H2.
    rewrite (prime_is_prime_b n Hp), (proj2 (Z.eqb_eq _ _) H3) in H2. cbn [andb negb orb] in H2.
    apply existsb_exists in H2 as [x [Hx Ex]]. apply Z.eqb_eq in Ex. subst x. exact Hx.
Qed.

Theorem census_holds : CENSUS.
Proof. unfold CENSUS. apply census_sound. vm_compute. reflexivity. Qed.

(* ---------------------------------------------------------------- the bounded part: TB 999 *)

Definition rep_b (p L M : Z) : bool := Z.eqb (4 * p) (L * L + 27 * (M * M)) && Z.eqb (L mod 3) 1.

Lemma rep_b_rep : forall p L M, rep_b p L M = true -> rep p L M.
Proof.
  intros p L M H. unfold rep_b in H. apply andb_true_iff in H as [H1 H2].
  split; apply Z.eqb_eq; assumption.
Qed.

Lemma rep_rep_b : forall p L M, rep p L M -> rep_b p L M = true.
Proof. intros p L M [H1 H2]. unfold rep_b. rewrite H1, H2, !Z.eqb_refl. reflexivity. Qed.

(* the labels at u and u + 1, read once per u *)
Definition trip (p L M u : Z) : bool * Z * Z := (negb ((u + 1) mod p =? 0), clsf p L M u, clsf p L M (u + 1)).
Definition trips (p L M : Z) : list (bool * Z * Z) := map (trip p L M) (zrange 1 (p - 1)).
Definition cntt (TL : list (bool * Z * Z)) (i j : Z) : Z :=
  Z.of_nat (length (filter (fun t => fst (fst t) && Z.eqb (snd (fst t)) i && Z.eqb (snd t) j) TL)).

Lemma cntt_cnt : forall p L M i j, 1 <= p -> cntt (trips p L M) i j = cnt p L M 1 i j.
Proof.
  intros p L M i j Hp. unfold cntt, trips, cnt. rewrite len_filter_map, zrange1_zrange. f_equal. f_equal.
  apply filter_ext. intro u. unfold trip. cbn [fst snd]. rewrite !clsf_cls by exact Hp. reflexivity.
Qed.

Definition G10 (p L M : Z) : Prop :=
     9 * cnt p L M 1 0 0 = p - 8 + L /\
     18 * cnt p L M 1 0 1 = 2 * p - 4 - L - 9 * M /\
     18 * cnt p L M 1 1 0 = 2 * p - 4 - L - 9 * M /\
     18 * cnt p L M 1 2 2 = 2 * p - 4 - L - 9 * M /\
     18 * cnt p L M 1 0 2 = 2 * p - 4 - L + 9 * M /\
     18 * cnt p L M 1 2 0 = 2 * p - 4 - L + 9 * M /\
     18 * cnt p L M 1 1 1 = 2 * p - 4 - L + 9 * M /\
     9 * cnt p L M 1 1 2 = p + 1 + L /\
     9 * cnt p L M 1 2 1 = p + 1 + L /\
     (cls p L M 2 = 0 <-> Z.even M = true).

Definition check_rep (p L M : Z) : bool :=
  let TL := trips p L M in
  Z.eqb (9 * cntt TL 0 0) (p - 8 + L) &&
  Z.eqb (18 * cntt TL 0 1) (2 * p - 4 - L - 9 * M) &&
  Z.eqb (18 * cntt TL 1 0) (2 * p - 4 - L - 9 * M) &&
  Z.eqb (18 * cntt TL 2 2) (2 * p - 4 - L - 9 * M) &&
  Z.eqb (18 * cntt TL 0 2) (2 * p - 4 - L + 9 * M) &&
  Z.eqb (18 * cntt TL 2 0) (2 * p - 4 - L + 9 * M) &&
  Z.eqb (18 * cntt TL 1 1) (2 * p - 4 - L + 9 * M) &&
  Z.eqb (9 * cntt TL 1 2) (p + 1 + L) &&
  Z.eqb (9 * cntt TL 2 1) (p + 1 + L) &&
  Bool.eqb (Z.eqb (clsf p L M 2) 0) (Z.even M).

Lemma check_rep_sound : forall p L M, 1 <= p -> check_rep p L M = true -> G10 p L M.
Proof.
  intros p L M Hp H. unfold check_rep in H. cbv zeta in H. rewrite !cntt_cnt in H by exact Hp.
  repeat rewrite andb_true_iff in H.
  destruct H as [[[[[[[[[H1 H2] H3] H4] H5] H6] H7] H8] H9] H10].
  apply Z.eqb_eq in H1. apply Z.eqb_eq in H2. apply Z.eqb_eq in H3. apply Z.eqb_eq in H4.
  apply Z.eqb_eq in H5. apply Z.eqb_eq in H6. apply Z.eqb_eq in H7. apply Z.eqb_eq in H8. apply Z.eqb_eq in H9.
  apply Bool.eqb_prop in H10. rewrite clsf_cls in H10 by exact Hp.
  unfold G10. repeat (split; [assumption|]).
  split; intro E.
  - rewrite <- H10. apply Z.eqb_eq. exact E.
  - apply Z.eqb_eq. rewrite H10. exact E.
Qed.

Lemma sqrt_sq_abs : forall M, Z.sqrt (M * M) = Z.abs M.
Proof.
  intro M. replace (M * M) with (Z.abs M * Z.abs M)
    by (destruct (Z.abs_spec M) as [[_ E]|[_ E]]; rewrite E; ring).
  apply Z.sqrt_square. lia.
Qed.

(* every M with 27 M^2 <= 4p *)
Definition mb (p : Z) : list Z := zrange (- Z.sqrt (4 * p / 27)) (Z.sqrt (4 * p / 27)).

Lemma in_mb : forall p L M, 4 * p = L * L + 27 * (M * M) -> In M (mb p).
Proof.
  intros p L M H. unfold mb. apply in_zrange.
  assert (H1 : M * M <= 4 * p / 27) by (apply Z.div_le_lower_bound; nia).
  apply Z.sqrt_le_mono in H1. rewrite sqrt_sq_abs in H1. lia.
Qed.

Lemma L_cases : forall p L M, 4 * p = L * L + 27 * (M * M) ->
  L = Z.sqrt (4 * p - 27 * (M * M)) \/ L = - Z.sqrt (4 * p - 27 * (M * M)).
Proof.
  intros p L M H. replace (4 * p - 27 * (M * M)) with (L * L) by lia. rewrite sqrt_sq_abs.
  destruct (Z.abs_spec L) as [[_ E]|[_ E]]; rewrite E; [left|right]; ring.
Qed.

(* the hint: a pair found by search; nothing below depends on it being right *)
Definition hint_lm (p : Z) : Z * Z :=
  match find (fun lm => rep_b p (fst lm) (snd lm))
             (flat_map (fun M => [(Z.sqrt (4 * p - 27 * (M * M)), M); (- Z.sqrt (4 * p - 27 * (M * M)), M)]) (mb p))
  with Some lm => if Z.eqb p 19 then (-7, 1) else lm | None => (0, 0) end.

(* "if" rather than orb, here and in allp: vm_compute evaluates every argument of a function such as orb, so only a
   match skips the checks a candidate does not need. *)
Definition check_p (p : Z) : bool :=
  rep_b p (fst (hint_lm p)) (snd (hint_lm p)) &&
  forallb (fun M => let sq := Z.sqrt (4 * p - 27 * (M * M)) in
                    (if rep_b p sq M then check_rep p sq M else true) &&
                    (if rep_b p (- sq) M then check_rep p (- sq) M else true))
          (mb p).

Lemma check_p_sound : forall p, 1 <= p -> check_p p = true ->
  (forall L M, rep p L M -> G10 p L M) /\ (exists L M, rep p L M).
Proof.
  intros p Hp H. unfold check_p in H. apply andb_true_iff in H as [Hh Hall]. split.
  - intros L M HR. pose proof HR as [HR4 _].
    rewrite forallb_forall in Hall. specialize (Hall M (in_mb p L M HR4)). cbv beta zeta in Hall.
    apply andb_true_iff in Hall as [Hpos Hneg].
    destruct (L_cases p L M HR4) as [EL|EL].
    + rewrite <- EL, (rep_rep_b p L M HR) in Hpos. apply check_rep_sound; [exact Hp|exact Hpos].
    + rewrite <- EL, (rep_rep_b p L M HR) in Hneg. apply check_rep_sound; [exact Hp|exact Hneg].
  - exists (fst (hint_lm p)), (snd (hint_lm p)). apply rep_b_rep. exact Hh.
Qed.

Definition allp (N : Z) : bool :=
  forallb (fun p => if Z.eqb (p mod 3) 1 && is_prime_b p then check_p p else true) (zrange 2 N).

Theorem allp_sound : forall N, allp N = true -> TB N.
Proof.
  intros N H. unfold allp in H. rewrite forallb_forall in H.
  assert (Hc : forall p, prime p -> p <= N -> p mod 3 = 1 -> check_p p = true).
  { intros p Hp HpN H3. pose proof (prime_ge_2 p Hp).
    specialize (H p ltac:(apply in_zrange; lia)). cbv beta in H.
    rewrite (proj2 (Z.eqb_eq _ _) H3), (prime_is_prime_b p Hp) in H. exact H. }
  unfold TB. split.
  - intros p L M Hp HpN H3 HR. pose proof (prime_ge_2 p Hp).
    exact (proj1 (check_p_sound p ltac:(lia) (Hc p Hp HpN H3)) L M HR).
  - intros p Hp HpN H3. pose proof (prime_ge_2 p Hp).
    exact (proj2 (check_p_sound p ltac:(lia) (Hc p Hp HpN H3))).
Qed.

Theorem TB999 : TB 999.
Proof. apply allp_sound. vm_compute. reflexivity. Qed.

(* ---------------------------------------------------------------- labels, for every prime p = 1 mod 3 *)

Lemma m00 : forall p r s, (p | r - 1) -> (p | s - 1) -> (p | r * s - 1).
Proof.
  intros p r s Hr Hs. replace (r * s - 1) with (s * (r - 1) + (s - 1)) by ring.
  apply Z.divide_add_r; [apply Z.divide_mul_r; exact Hr|exact Hs].
Qed.

Lemma m0x : forall p a b r s, (p | r - 1) -> (p | a * s - b) -> (p | a * (r * s) - b).
Proof.
  intros p a b r s Hr Hs. replace (a * (r * s) - b) with (a * s * (r - 1) + (a * s - b)) by ring.
  apply Z.divide_add_r; [apply Z.divide_mul_r; exact Hr|exact Hs].
Qed.

Lemma m11 : forall p a b r s, prime p -> ~ (p | a) -> (p | b * b * b - a * a * a) ->
  (p | a * r - b) -> (p | a * s - b) -> (p | b * (r * s) - a).
Proof.
  intros p a b r s Hp Ha Hab Hr Hs. apply (cancel p (a * a)); [exact Hp|apply prime_nz_mul; assumption|].
  replace (a * a * (b * (r * s) - a)) with
    (b * (a * s) * (a * r - b) + b * b * (a * s - b) + (b * b * b - a * a * a)) by ring.
  apply Z.divide_add_r; [apply Z.divide_add_r|exact Hab].
  - apply Z.divide_mul_r. exact Hr.
  - apply Z.divide_mul_r. exact Hs.
Qed.

Lemma m12 : forall p a b r s, prime p -> ~ (p | a) -> ~ (p | b) ->
  (p | a * r - b) -> (p | b * s - a) -> (p | r * s - 1).
Proof.
  intros p a b r s Hp Ha Hb Hr Hs. apply (cancel p (a * b)); [exact Hp|apply prime_nz_mul; assumption|].
  replace (a * b * (r * s - 1)) with (b * s * (a * r - b) + b * (b * s - a)) by ring.
  apply Z.divide_add_r; apply Z.divide_mul_r; assumption.
Qed.

Lemma xAB : forall p a b r, ~ (p | a - b) -> (p | r - 1) -> (p | a * r - b) -> False.
Proof.
  intros p a b r Hab Hr Hb. apply Hab.
  replace (a - b) with ((a * r - b) - a * (r - 1)) by ring.
  apply Z.divide_sub_r; [exact Hb|apply Z.divide_mul_r; exact Hr].
Qed.

Lemma xBC : forall p a b r, prime p -> ~ (p | a) -> ~ (p | b) -> ~ (p | a - b) -> (p | r * r * r - 1) ->
  (p | a * r - b) -> (p | b * r - a) -> False.
Proof.
  intros p a b r Hp Ha Hb Hab H3 HB HC.
  assert (H2 : (p | r * r - 1)) by (apply (m12 p a b r r); assumption).
  apply (xAB p a b r Hab); [|exact HB].
  replace (r - 1) with ((r * r * r - 1) - r * (r * r - 1)) by ring.
  apply Z.divide_sub_r; [exact H3|apply Z.divide_mul_r; exact H2].
Qed.

(* K p a b k r: r passes the k-th test of cls, k in 0 .. 2 *)
Definition K (p a b k r : Z) : Prop :=
  (k = 0 /\ (p | r - 1)) \/ (k = 1 /\ (p | a * r - b)) \/ (k = 2 /\ (p | b * r - a)).

Lemma K_range : forall p a b k r, K p a b k r -> 0 <= k <= 2.
Proof. intros p a b k r [[-> _]|[[-> _]|[-> _]]]; lia. Qed.

Lemma K_unique : forall p a b k k' r, prime p -> ~ (p | a) -> ~ (p | b) -> ~ (p | a - b) ->
  (p | r * r * r - 1) -> K p a b k r -> K p a b k' r -> k = k'.
Proof.
  intros p a b k k' r Hp Ha Hb Hab H3 HK HK'.
  assert (Hba : ~ (p | b - a)).
  { intro D. apply Hab. replace (a - b) with (- (b - a)) by ring. apply (proj2 (Z.divide_opp_r _ _)). exact D. }
  destruct HK as [[-> A]|[[-> B]|[-> C]]]; destruct HK' as [[-> A']|[[-> B']|[-> C']]];
    try reflexivity; exfalso.
  - exact (xAB p a b r Hab A B').
  - exact (xAB p b a r Hba A C').
  - exact (xAB p a b r Hab A' B).
  - exact (xBC p a b r Hp Ha Hb Hab H3 B C').
  - exact (xAB p b a r Hba A' C).
  - exact (xBC p a b r Hp Ha Hb Hab H3 B' C).
Qed.

Lemma K_mult : forall p a b i j r s, prime p -> ~ (p | a) -> ~ (p | b) -> (p | b * b * b - a * a * a) ->
  K p a b i r -> K p a b j s -> K p a b ((i + j) mod 3) (r * s).
Proof.
  intros p a b i j r s Hp Ha Hb Hab HK HK'.
  assert (Hba : (p | a * a * a - b * b * b)).
  { replace (a * a * a - b * b * b) with (- (b * b * b - a * a * a)) by ring.
    apply (proj2 (Z.divide_opp_r _ _)). exact Hab. }
  unfold K.
  destruct HK as [[-> A]|[[-> B]|[-> C]]]; destruct HK' as [[-> A']|[[-> B']|[-> C']]].
  - left. split; [reflexivity|]. apply m00; assumption.
  - right; left. split; [reflexivity|]. apply m0x; assumption.
  - right; right. split; [reflexivity|]. apply m0x; assumption.
  - right; left. split; [reflexivity|]. rewrite (Z.mul_comm r s). apply m0x; assumption.
  - right; right. split; [reflexivity|]. apply (m11 p a b r s); assumption.
  - left. split; [reflexivity|]. apply (m12 p a b r s); assumption.
  - right; right. split; [reflexivity|]. rewrite (Z.mul_comm r s). apply m0x; assumption.
  - left. split; [reflexivity|]. rewrite (Z.mul_comm r s). apply (m12 p a b s r); assumption.
  - right; left. split; [reflexivity|]. apply (m11 p b a r s); assumption.
Qed.

Lemma mod3_1 : forall p, p mod 3 = 1 -> p = 3 * (p / 3) + 1.
Proof. intros p H. pose proof (Z.div_mod p 3 ltac:(lia)) as D. rewrite H in D. exact D. Qed.

Lemma not_div_small : forall p k, prime p -> p mod 3 = 1 -> 1 <= k <= 3 -> ~ (p | k).
Proof.
  intros p k Hp H3 Hk D. pose proof (prime_ge_2 p Hp) as H2. pose proof (mod3_1 p H3) as E.
  apply Z.divide_pos_le in D; lia.
Qed.

Lemma rep_M : forall p L M, prime p -> p mod 3 = 1 -> rep p L M -> ~ (p | M).
Proof.
  intros p L M Hp H3 [HR _] [q Hq]. pose proof (prime_ge_2 p Hp) as H2. subst M.
  destruct (Z.eq_dec q 0) as [Hq0|Hq0].
  - subst q.
    assert (DL : (p | L * L)) by (exists 4; nia).
    destruct (prime_mult p Hp L L DL) as [[k Hk]|[k Hk]]; subst L;
      (assert (E4 : p * (k * k * p - 4) = 0) by nia;
       apply Z.mul_eq_0 in E4 as [E4|E4]; [lia|];
       apply (not_div_small p 2 Hp H3 ltac:(lia));
       destruct (prime_mult p Hp 2 2 ltac:(exists (k * k); nia)) as [D|D]; exact D).
  - assert (Q1 : 1 <= q * q) by (destruct (Z.lt_total q 0) as [Hl|[Hl|Hl]]; nia).
    assert (P0 : 0 <= p * p) by nia.
    assert (P2 : p * p <= q * q * (p * p)) by nia.
    assert (L0 : 0 <= L * L) by nia.
    assert (P1 : 27 * (p * p) <= 4 * p) by nia.
    assert (P3 : 2 * p <= p * p) by nia.
    lia.
Qed.

Lemma rep_units : forall p L M, prime p -> p mod 3 = 1 -> rep p L M ->
  ~ (p | L + 9 * M) /\ ~ (p | L - 9 * M) /\ ~ (p | (L + 9 * M) - (L - 9 * M)).
Proof.
  intros p L M Hp H3 HR. pose proof (rep_M p L M Hp H3 HR) as HM. destruct HR as [HR _].
  assert (N2 : ~ (p | 2)) by (apply not_div_small; [exact Hp|exact H3|lia]).
  assert (N3 : ~ (p | 3)) by (apply not_div_small; [exact Hp|exact H3|lia]).
  assert (N : ~ (p | 108 * (M * M))).
  { replace (108 * (M * M)) with (2 * (2 * (3 * (3 * (3 * (M * M)))))) by ring.
    apply prime_nz_mul; [exact Hp|exact N2|]. apply prime_nz_mul; [exact Hp|exact N2|].
    apply prime_nz_mul; [exact Hp|exact N3|]. apply prime_nz_mul; [exact Hp|exact N3|].
    apply prime_nz_mul; [exact Hp|exact N3|]. apply prime_nz_mul; [exact Hp|exact HM|exact HM]. }
  assert (E : 108 * (M * M) = 4 * p - (L + 9 * M) * (L - 9 * M)) by (rewrite HR; ring).
  split; [|split].
  - intro D. apply N. rewrite E. apply Z.divide_sub_r; [exists 4; ring|apply Z.divide_mul_l; exact D].
  - intro D. apply N. rewrite E. apply Z.divide_sub_r; [exists 4; ring|apply Z.divide_mul_r; exact D].
  - replace ((L + 9 * M) - (L - 9 * M)) with (2 * (3 * (3 * M))) by ring.
    apply prime_nz_mul; [exact Hp|exact N2|]. apply prime_nz_mul; [exact Hp|exact N3|].
    apply prime_nz_mul; [exact Hp|exact N3|exact HM].
Qed.

Lemma rep_cube : forall p L M, rep p L M ->
  (p | (L - 9 * M) * (L - 9 * M) * (L - 9 * M) - (L + 9 * M) * (L + 9 * M) * (L + 9 * M)).
Proof.
  intros p L M [HR _]. exists (-216 * M).
  replace ((L - 9 * M) * (L - 9 * M) * (L - 9 * M) - (L + 9 * M) * (L + 9 * M) * (L + 9 * M))
    with (-54 * M * (L * L + 27 * (M * M))) by ring.
  rewrite <- HR. ring.
Qed.

Lemma e3 : forall p, p mod 3 = 1 -> 3 * ((p - 1) / 3) = p - 1.
Proof.
  intros p H. pose proof (mod3_1 p H) as E.
  replace (p - 1) with (p / 3 * 3) by lia. rewrite Z.div_mul by lia. ring.
Qed.

Lemma e_even : forall p, prime p -> p mod 3 = 1 -> exists j, 0 <= j /\ (p - 1) / 3 = 2 * j.
Proof.
  intros p Hp H3. pose proof (prime_ge_2 p Hp) as H2. pose proof (mod3_1 p H3) as E.
  pose proof (Z.div_mod p 2 ltac:(lia)) as D2. pose proof (Z.mod_pos_bound p 2 ltac:(lia)) as B2.
  assert (Odd : p mod 2 = 1).
  { destruct (Z.eq_dec (p mod 2) 0) as [W0|W0]; [|lia]. exfalso.
    assert (D : (2 | p)) by (exists (p / 2); lia).
    destruct (prime_divisors p Hp 2 D) as [F|[F|[F|F]]]; lia. }
  pose proof (e3 p H3) as E3. rewrite Odd in D2.
  exists (p / 2 - p / 3). lia.
Qed.

Lemma cls_m1 : forall p L M, prime p -> p mod 3 = 1 -> cls p L M (-1) = 0.
Proof.
  intros p L M Hp H3. pose proof (prime_ge_2 p Hp).
  destruct (e_even p Hp H3) as [j [Hj E]].
  rewrite cls_lab, E, Z.pow_mul_r by lia.
  replace ((-1) ^ 2) with 1 by reflexivity. rewrite Z.pow_1_l by exact Hj.
  unfold lab. rewrite Z.sub_diag, Z.mod_0_l by lia. reflexivity.
Qed.

Lemma r_cube : forall p u, prime p -> p mod 3 = 1 -> ~ (p | u) ->
  (p | u ^ ((p - 1) / 3) * u ^ ((p - 1) / 3) * u ^ ((p - 1) / 3) - 1).
Proof.
  intros p u Hp H3 Hu. pose proof (prime_ge_2 p Hp). pose proof (e3 p H3) as E.
  set (e := (p - 1) / 3) in *.
  replace (u ^ e * u ^ e * u ^ e) with (u ^ (p - 1)); [apply fermat; assumption|].
  rewrite <- E, (Z.mul_comm 3 e), Z.pow_mul_r by lia. ring.
Qed.

Lemma cover_K : forall p L M u, prime p -> p mod 3 = 1 -> rep p L M -> ~ (p | u) ->
  K p (L + 9 * M) (L - 9 * M) (cls p L M u) (u ^ ((p - 1) / 3)).
Proof.
  intros p L M u Hp H3 HR Hu. pose proof (prime_ge_2 p Hp) as H2.
  pose proof (r_cube p u Hp H3 Hu) as Hr.
  rewrite cls_lab.
  set (r := u ^ ((p - 1) / 3)) in *.
  assert (Hprod : (p | (r - 1) * (((L + 9 * M) * r - (L - 9 * M)) * ((L - 9 * M) * r - (L + 9 * M))))).
  { destruct HR as [HR _].
    replace ((r - 1) * (((L + 9 * M) * r - (L - 9 * M)) * ((L - 9 * M) * r - (L + 9 * M))))
      with (4 * p * ((r - 1) * (r - 1) * (r - 1)) - 108 * (M * M) * (r * r * r - 1)) by (rewrite HR; ring).
    apply Z.divide_sub_r; [apply Z.divide_mul_l; exists 4; ring|apply Z.divide_mul_r; exact Hr]. }
  unfold lab, K.
  destruct (Z.eqb_spec ((r - 1) mod p) 0) as [E0|E0].
  - left. split; [reflexivity|]. apply Z.mod_divide; [lia|exact E0].
  - destruct (Z.eqb_spec (((L + 9 * M) * r - (L - 9 * M)) mod p) 0) as [E1|E1].
    + right; left. split; [reflexivity|]. apply Z.mod_divide; [lia|exact E1].
    + destruct (Z.eqb_spec (((L - 9 * M) * r - (L + 9 * M)) mod p) 0) as [E2|E2].
      * right; right. split; [reflexivity|]. apply Z.mod_divide; [lia|exact E2].
      * exfalso.
        destruct (prime_mult p Hp _ _ Hprod) as [D|D].
        { apply E0. apply Z.mod_divide; [lia|exact D]. }
        destruct (prime_mult p Hp _ _ D) as [D'|D'].
        { apply E1. apply Z.mod_divide; [lia|exact D']. }
        { apply E2. apply Z.mod_divide; [lia|exact D']. }
Qed.

Theorem cover_holds : COVER.
Proof.
  intros p L M u Hp H3 HR Hu.
  exact (K_range _ _ _ _ _ (cover_K p L M u Hp H3 HR (not_div_range p u Hu))).
Qed.

Lemma cls_mul : forall p L M x y, prime p -> p mod 3 = 1 -> rep p L M -> ~ (p | x) -> ~ (p | y) ->
  cls p L M (x * y) = (cls p L M x + cls p L M y) mod 3.
Proof.
  intros p L M x y Hp H3 HR Hx Hy.
  destruct (rep_units p L M Hp H3 HR) as [Ha [Hb Hab]].
  pose proof (rep_cube p L M HR) as Hc.
  pose proof (cover_K p L M x Hp H3 HR Hx) as Kx.
  pose proof (cover_K p L M y Hp H3 HR Hy) as Ky.
  pose proof (cover_K p L M (x * y) Hp H3 HR (prime_nz_mul p x y Hp Hx Hy)) as Kxy.
  pose proof (K_mult _ _ _ _ _ _ _ Hp Ha Hb Hc Kx Ky) as Km.
  rewrite <- Z.pow_mul_l in Km.
  apply (K_unique p (L + 9 * M) (L - 9 * M) _ _ ((x * y) ^ ((p - 1) / 3)) Hp Ha Hb Hab); [|exact Kxy|exact Km].
  apply r_cube; [exact Hp|exact H3|apply prime_nz_mul; assumption].
Qed.

(* ---------------------------------------------------------------- SHIFT *)

Lemma shift3 : forall c v i, 0 <= c <= 2 -> 0 <= v <= 2 -> 0 <= i <= 2 ->
  ((c + v) mod 3 =? i) = (v =? (i - c) mod 3).
Proof.
  intros c v i Hc Hv Hi.
  assert (C : c = 0 \/ c = 1 \/ c = 2) by lia. assert (V : v = 0 \/ v = 1 \/ v = 2) by lia.
  assert (I : i = 0 \/ i = 1 \/ i = 2) by lia.
  destruct C as [-> | [-> | ->]]; destruct V as [-> | [-> | ->]]; destruct I as [-> | [-> | ->]]; reflexivity.
Qed.

Lemma shift_point : forall p L M d i j v, prime p -> p mod 3 = 1 -> rep p L M -> 1 <= d <= p - 1 ->
  0 <= i <= 2 -> 0 <= j <= 2 -> 1 <= v <= p - 1 ->
  negb (((d * v) mod p + d) mod p =? 0) && (cls p L M ((d * v) mod p) =? i) &&
    (cls p L M ((d * v) mod p + d) =? j)
  = negb ((v + 1) mod p =? 0) && (cls p L M v =? (i - cls p L M d) mod 3) &&
    (cls p L M (v + 1) =? (j - cls p L M d) mod 3).
Proof.
  intros p L M d i j v Hp H3 HR Hd Hi Hj Hv. pose proof (prime_ge_2 p Hp) as H2.
  assert (Ud : ~ (p | d)) by (apply not_div_range; exact Hd).
  assert (Uv : ~ (p | v)) by (apply not_div_range; exact Hv).
  pose proof (cover_holds p L M d Hp H3 HR Hd) as Hcd.
  pose proof (cover_holds p L M v Hp H3 HR Hv) as Cv.
  assert (E1 : cls p L M ((d * v) mod p) = (cls p L M d + cls p L M v) mod 3).
  { rewrite (cls_cong p L M ((d * v) mod p) (d * v)) by first [lia | apply mod_sub_div; lia].
    apply cls_mul; assumption. }
  assert (Ew : ((d * v) mod p + d) mod p = (d * (v + 1)) mod p).
  { apply cong_mod_eq; [lia|].
    replace ((d * v) mod p + d - d * (v + 1)) with ((d * v) mod p - d * v) by ring.
    apply mod_sub_div. lia. }
  rewrite Ew, E1, shift3 by lia.
  destruct (Z.eqb_spec ((v + 1) mod p) 0) as [Z1|Z1].
  - assert (Z2 : (d * (v + 1)) mod p = 0).
    { apply Z.mod_divide; [lia|]. apply Z.divide_mul_r. apply Z.mod_divide; [lia|exact Z1]. }
    rewrite Z2. reflexivity.
  - assert (Uw : ~ (p | v + 1)) by (intro D; apply Z1; apply Z.mod_divide; [lia|exact D]).
    assert (Z2 : ((d * (v + 1)) mod p =? 0) = false).
    { apply Z.eqb_neq. intro E. assert (D : (p | d * (v + 1))) by (apply Z.mod_divide; [lia|exact E]).
      destruct (prime_mult p Hp d (v + 1) D) as [D'|D']; contradiction. }
    rewrite Z2. cbn [negb andb].
    assert (E2 : cls p L M ((d * v) mod p + d) = (cls p L M d + cls p L M (v + 1)) mod 3).
    { rewrite (cls_cong p L M ((d * v) mod p + d) (d * (v + 1))).
      - apply cls_mul; assumption.
      - lia.
      - replace ((d * v) mod p + d - d * (v + 1)) with ((d * v) mod p - d * v) by ring.
        apply mod_sub_div. lia. }
    assert (Cw : 0 <= cls p L M (v + 1) <= 2).
    { exact (K_range _ _ _ _ _ (cover_K p L M (v + 1) Hp H3 HR Uw)). }
    rewrite E2, shift3 by lia. reflexivity.
Qed.

Theorem shift_holds : SHIFT.
Proof.
  intros p L M d i j Hp H3 HR Hd Hi Hj.
  unfold cnt. rewrite zrange1_zrange. f_equal.
  rewrite (count_perm p d _ Hp (not_div_range p d Hd)).
  f_equal. apply filter_ext_in. intros v Hv. apply in_zrange in Hv. cbv beta.
  apply shift_point; assumption.
Qed.

(* ---------------------------------------------------------------- CUBICCLASS *)

Theorem cubicclass_all : CUBICCLASS.
Proof.
  unfold CUBICCLASS. split; [exact census_holds|]. split; [exact cover_holds|].
  split; [exact shift_holds|exact TB999].
Qed.

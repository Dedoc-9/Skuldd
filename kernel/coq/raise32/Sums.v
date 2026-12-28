(* Sums.v: e^x at a fraction A / D, held between two fractions by whole-number sums that Coq computes; ln 2 to 120
   bits from it; and the root of a power of two by powers alone. What the series leaves out is exp32's Taylor.v
   (exp_tail). *)
From Coq Require Import Reals ZArith Bool Lia Lra.
From Flocq Require Import Core.
From MKF.exp32 Require Import Taylor.
Open Scope R_scope.

(* ---- the series from the inside out: y goes to 1 + (x / k) y for k = n, ..., 1 ---- *)

Definition hor (x : R) (n : nat) (y : R) : R :=
  nat_rect (fun _ : nat => R -> R) (fun y => y) (fun (m : nat) (f : R -> R) (y : R) => f (1 + x / INR (S m) * y)) n y.
Lemma hor_S (x : R) (m : nat) (y : R) : hor x (S m) y = hor x m (1 + x / INR (S m) * y).
Proof. reflexivity. Qed.
Lemma hor_is (x : R) (n : nat) : forall y : R, hor x (S n) y = sum_f_R0 (tm x) n + y * tm x (S n).
Proof.
  induction n as [| n IH]; intro y.
  - rewrite hor_S. unfold hor. cbn [nat_rect sum_f_R0]. rewrite (tm_S x 0). unfold tm. cbn. field.
  - rewrite hor_S, IH. cbn [sum_f_R0]. rewrite (tm_S x (S n)). unfold Rdiv. ring.
Qed.
Lemma hor_mono (x : R) (n : nat) : 0 <= x -> forall y z : R, y <= z -> hor x n y <= hor x n z.
Proof.
  intro H. induction n as [| n IH]; intros y z L; [exact L |]. rewrite !hor_S. apply IH, Rplus_le_compat_l,
    Rmult_le_compat_l.
  - apply Rmult_le_pos; [exact H | left; apply Rinv_0_lt_compat, lt_0_INR; lia].
  - exact L.
Qed.
Lemma exp_hor (x : R) (n : nat) : 0 <= x <= 1 -> hor x (S n) 0 <= exp x <= hor x (S n) 2.
Proof.
  intro H. rewrite !hor_is. pose proof (exp_tail x (S n) ltac:(rewrite Rabs_pos_eq; lra)) as T1.
  pose proof (exp_tail x n ltac:(rewrite Rabs_pos_eq; lra)) as T0. rewrite (Rabs_pos_eq x) in T0, T1 by lra.
  apply Rabs_le_inv in T0, T1. split; [| lra]. cbn [sum_f_R0] in T1. rewrite (tm_S x (S n)) in T1.
  pose proof (tm_pos x (S n) (proj1 H)) as P.
  assert (D : 2 <= INR (S (S n))) by (rewrite !S_INR; pose proof (pos_INR n); lra).
  assert (Q : x / INR (S (S n)) <= / 2).
  { unfold Rdiv. rewrite <- (Rmult_1_l (/ 2)). apply Rmult_le_compat; [lra | left; apply Rinv_0_lt_compat; lra | lra |].
    apply Rinv_le_contravar; lra. }
  pose proof (Rmult_le_compat_l _ _ _ P Q). lra.
Qed.

(* the same in whole numbers with the unit 1 / D, each division rounded down, or up *)
Definition hd (A D : Z) (n : nat) (s : Z) : Z :=
  nat_rect (fun _ : nat => Z -> Z) (fun s => s) (fun (m : nat) (f : Z -> Z) (s : Z) => f (D + A * s / (D * Z.of_nat (S
    m)))%Z) n s.
Definition hu (A D : Z) (n : nat) (s : Z) : Z :=
  nat_rect (fun _ : nat => Z -> Z) (fun s => s) (fun (m : nat) (f : Z -> Z) (s : Z) => f (D + A * s / (D * Z.of_nat (S
    m)) + 1)%Z) n s.
Lemma quot (a b : Z) : (0 < b)%Z -> IZR (a / b) <= IZR a / IZR b < IZR (a / b) + 1.
Proof.
  intro H. assert (B : 0 < IZR b) by (apply IZR_lt; exact H). pose proof (Z.mul_div_le a b H) as L.
  pose proof (Z.mul_succ_div_gt a b H) as U. apply IZR_le in L. apply IZR_lt in U. rewrite mult_IZR in L, U.
  unfold Z.succ in U. rewrite plus_IZR in U.
  split; [apply Rmult_le_reg_r with (IZR b) | apply Rmult_lt_reg_r with (IZR b)]; try exact B; unfold Rdiv;
    rewrite Rmult_assoc, Rinv_l by lra; lra.
Qed.
Lemma hd_ok (A D : Z) (n : nat) : (0 < D)%Z -> (0 <= A)%Z -> forall (s : Z) (y : R), (0 <= s)%Z -> IZR s <= IZR D * y ->
  IZR (hd A D n s) <= IZR D * hor (IZR A / IZR D) n y.
Proof.
  intros HD HA. assert (Dp : 0 < IZR D) by (apply IZR_lt; exact HD). assert (Ap : 0 <= IZR A) by (apply IZR_le; exact
    HA).
  induction n as [| n IH]; intros s y S0 S1; [exact S1 |].
  assert (Np : 0 < INR (S n)) by (apply lt_0_INR; lia). assert (Q : (0 < D * Z.of_nat (S n))%Z) by nia.
  change (hd A D (S n) s) with (hd A D n (D + A * s / (D * Z.of_nat (S n)))%Z). rewrite hor_S. apply IH.
  - pose proof (Z.div_pos (A * s) _ ltac:(nia) Q). lia.
  - destruct (quot (A * s) _ Q) as [L _]. rewrite plus_IZR. rewrite !mult_IZR, <- INR_IZR_INZ in L.
    assert (K : IZR A * IZR s / (IZR D * INR (S n)) <= IZR D * (IZR A / IZR D / INR (S n) * y)).
    { replace (IZR D * (IZR A / IZR D / INR (S n) * y)) with (IZR A * (IZR D * y) / (IZR D * INR (S n))) by (field;
      lra).
      apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; apply Rmult_lt_0_compat; lra |].
      apply Rmult_le_compat_l; [exact Ap | exact S1]. }
    lra.
Qed.
Lemma hu_ok (A D : Z) (n : nat) : (0 < D)%Z -> (0 <= A)%Z -> forall (s : Z) (y : R), IZR D * y <= IZR s ->
  IZR D * hor (IZR A / IZR D) n y <= IZR (hu A D n s).
Proof.
  intros HD HA. assert (Dp : 0 < IZR D) by (apply IZR_lt; exact HD). assert (Ap : 0 <= IZR A) by (apply IZR_le; exact
    HA).
  induction n as [| n IH]; intros s y S1; [exact S1 |].
  assert (Np : 0 < INR (S n)) by (apply lt_0_INR; lia). assert (Q : (0 < D * Z.of_nat (S n))%Z) by nia.
  change (hu A D (S n) s) with (hu A D n (D + A * s / (D * Z.of_nat (S n)) + 1)%Z). rewrite hor_S. apply IH.
  destruct (quot (A * s) _ Q) as [_ L]. rewrite !plus_IZR. rewrite !mult_IZR, <- INR_IZR_INZ in L.
  assert (K : IZR D * (IZR A / IZR D / INR (S n) * y) <= IZR A * IZR s / (IZR D * INR (S n))).
  { replace (IZR D * (IZR A / IZR D / INR (S n) * y)) with (IZR A * (IZR D * y) / (IZR D * INR (S n))) by (field; lra).
    apply Rmult_le_compat_r; [left; apply Rinv_0_lt_compat; apply Rmult_lt_0_compat; lra |].
    apply Rmult_le_compat_l; [exact Ap | exact S1]. }
  lra.
Qed.
Lemma exp_two_sides (A D : Z) (n : nat) : (0 < D)%Z -> (0 <= A <= D)%Z ->
  IZR (hd A D (S n) 0) <= exp (IZR A / IZR D) * IZR D <= IZR (hu A D (S n) (2 * D)).
Proof.
  intros HD [A0 A1]. assert (Dp : 0 < IZR D) by (apply IZR_lt; exact HD). apply IZR_le in A1. pose proof (IZR_le _ _
    A0) as A0'.
  assert (X : 0 <= IZR A / IZR D <= 1).
  { split; apply Rmult_le_reg_r with (IZR D); try exact Dp; unfold Rdiv; rewrite Rmult_assoc, Rinv_l by lra; lra. }
  destruct (exp_hor _ n X) as [L U]. rewrite (Rmult_comm (exp _)). split.
  - apply Rle_trans with (1 := hd_ok A D (S n) HD A0 0 0 ltac:(lia) ltac:(lra)). apply Rmult_le_compat_l; lra.
  - apply Rle_trans with (2 := hu_ok A D (S n) HD A0 (2 * D) 2 ltac:(rewrite mult_IZR; lra)). apply Rmult_le_compat_l;
    lra.
Qed.

Lemma cross (x p q w u : R) : 0 < q -> 0 < w -> p * w <= u * q -> u <= x * w -> p / q <= x.
Proof.
  intros Q W H K. apply Rmult_le_reg_r with (q * w); [apply Rmult_lt_0_compat; assumption |].
  replace (p / q * (q * w)) with (p * w) by (field; lra). apply Rle_trans with (1 := H).
  replace (x * (q * w)) with (x * w * q) by ring. apply Rmult_le_compat_r; [lra | exact K].
Qed.
Lemma cross' (x p q w u : R) : 0 < q -> 0 < w -> u * q <= p * w -> x * w <= u -> x <= p / q.
Proof.
  intros Q W H K. apply Rmult_le_reg_r with (q * w); [apply Rmult_lt_0_compat; assumption |].
  replace (p / q * (q * w)) with (p * w) by (field; lra). apply Rle_trans with (2 := H).
  replace (x * (q * w)) with (x * w * q) by ring. apply Rmult_le_compat_r; [lra | exact K].
Qed.

(* P / Q is not above e^(A / D); and not below. For a negative A the other bound of e^(- A / D) is used *)
Definition below (A D : Z) (n : nat) (P Q : Z) : bool := ((0 <? D) && (Z.abs A <=? D) && (0 <? P) && (0 <? Q) &&
  (if 0 <=? A then P * D <=? hd A D (S n) 0 * Q else hu (- A) D (S n) (2 * D) * P <=? Q * D))%Z.
Definition above (A D : Z) (n : nat) (P Q : Z) : bool := ((0 <? D) && (Z.abs A <=? D) && (0 <? P) && (0 <? Q) &&
  (if 0 <=? A then hu A D (S n) (2 * D) * Q <=? P * D else Q * D <=? hd (- A) D (S n) 0 * P))%Z.

Lemma flip_le (x p q : R) : 0 < p -> 0 < q -> exp (- x) <= q / p -> p / q <= exp x.
Proof.
  intros P Q H. rewrite <- (Ropp_involutive x), exp_Ropp, <- (Rinv_inv (p / q)).
  apply Rinv_le_contravar; [apply exp_pos |]. apply Rle_trans with (1 := H). right. field. lra.
Qed.
Lemma flip_ge (x p q : R) : 0 < p -> 0 < q -> q / p <= exp (- x) -> exp x <= p / q.
Proof.
  intros P Q H. rewrite <- (Ropp_involutive x) at 1. rewrite exp_Ropp, <- (Rinv_inv (p / q)).
  apply Rinv_le_contravar; [apply Rinv_0_lt_compat, Rdiv_lt_0_compat; assumption |].
  apply Rle_trans with (2 := H). right. field. lra.
Qed.
Lemma below_ok (A D : Z) (n : nat) (P Q : Z) : below A D n P Q = true -> IZR P / IZR Q <= exp (IZR A / IZR D).
Proof.
  unfold below. rewrite !andb_true_iff. intros [[[[H1 H2] H3] H4] H5]. apply Z.ltb_lt in H1, H3, H4. apply Z.leb_le in
    H2.
  pose proof (IZR_lt _ _ H1) as D'. pose proof (IZR_lt _ _ H3) as P'. pose proof (IZR_lt _ _ H4) as Q'.
  destruct (Z.leb_spec 0 A) as [S | S]; apply Z.leb_le in H5; apply IZR_le in H5; rewrite !mult_IZR in H5.
  - destruct (exp_two_sides A D n H1 ltac:(lia)) as [L _]. exact (cross _ _ _ _ _ Q' D' H5 L).
  - destruct (exp_two_sides (- A) D n H1 ltac:(lia)) as [_ U]. apply flip_le; [exact P' | exact Q' |].
    replace (- (IZR A / IZR D)) with (IZR (- A) / IZR D) by (rewrite opp_IZR; field; lra). exact (cross' _ _ _ _ _ P'
      D' H5 U).
Qed.
Lemma above_ok (A D : Z) (n : nat) (P Q : Z) : above A D n P Q = true -> exp (IZR A / IZR D) <= IZR P / IZR Q.
Proof.
  unfold above. rewrite !andb_true_iff. intros [[[[H1 H2] H3] H4] H5]. apply Z.ltb_lt in H1, H3, H4. apply Z.leb_le in
    H2.
  pose proof (IZR_lt _ _ H1) as D'. pose proof (IZR_lt _ _ H3) as P'. pose proof (IZR_lt _ _ H4) as Q'.
  destruct (Z.leb_spec 0 A) as [S | S]; apply Z.leb_le in H5; apply IZR_le in H5; rewrite !mult_IZR in H5.
  - destruct (exp_two_sides A D n H1 ltac:(lia)) as [_ U]. exact (cross' _ _ _ _ _ Q' D' H5 U).
  - destruct (exp_two_sides (- A) D n H1 ltac:(lia)) as [L _]. apply flip_ge; [exact P' | exact Q' |].
    replace (- (IZR A / IZR D)) with (IZR (- A) / IZR D) by (rewrite opp_IZR; field; lra). exact (cross _ _ _ _ _ P'
      D' H5 L).
Qed.

(* ---- ln 2, to 120 bits ---- *)

Lemma ln_ge (a b : R) : 0 < b -> exp a <= b -> a <= ln b.
Proof. intros B H. apply Rnot_lt_le. intro L. apply exp_increasing in L. rewrite exp_ln in L by exact B. lra. Qed.
Lemma ln_le' (a b : R) : 0 < b -> b <= exp a -> ln b <= a.
Proof. intros B H. apply Rnot_lt_le. intro L. apply exp_increasing in L. rewrite exp_ln in L by exact B. lra. Qed.

Lemma unit20 (n d : Z) : d <> 0%Z -> IZR (n * 2 ^ 20) / IZR (d * 2 ^ 20) = IZR n / IZR d.
Proof.
  intro H. apply not_0_IZR in H. rewrite !mult_IZR. assert (U : IZR (2 ^ 20) <> 0) by (apply not_0_IZR; discriminate).
  field. split; assumption.
Qed.
Lemma ln2_box : 921350637599661305226344307672478454 / 1329227995784915872903807060280344576 <= ln 2 <=
  921350637599661305226344307672478455 / 1329227995784915872903807060280344576.
Proof.
  rewrite <- (unit20 921350637599661305226344307672478454 1329227995784915872903807060280344576 ltac:(discriminate)).
  rewrite <- (unit20 921350637599661305226344307672478455 1329227995784915872903807060280344576 ltac:(discriminate)).
  split.
  - apply ln_ge; [lra |]. apply Rle_trans with (2 / 1); [| lra]. apply (above_ok _ _ 36 2 1). vm_compute. reflexivity.
  - apply ln_le'; [lra |]. apply Rle_trans with (2 / 1); [lra |]. apply (below_ok _ _ 36 2 1). vm_compute. reflexivity.
Qed.

(* ---- small x ---- *)

Lemma exp_1 (x : R) : Rabs x <= 1 -> Rabs (exp x - (1 + x)) <= x * x.
Proof.
  intro H. pose proof (exp_tail x 1 H) as T. unfold tm in T. cbn [sum_f_R0 pow] in T.
  rewrite (fact_IZR 0 1 eq_refl), (fact_IZR 1 1 eq_refl), (fact_IZR 2 2 eq_refl) in T.
  replace (/ 1 * 1 + / 1 * (x * 1)) with (1 + x) in T by field.
  apply Rle_trans with (1 := T). right. rewrite <- (Rabs_pos_eq (x * x)) by apply Rle_0_sqr. rewrite Rabs_mult. field.
Qed.
Lemma exp_2 (x : R) : Rabs x <= 1 -> Rabs (exp x - (1 + x + x * x / 2)) <= Rabs x * Rabs x * Rabs x / 3.
Proof.
  intro H. pose proof (exp_tail x 2 H) as T. unfold tm in T. cbn [sum_f_R0 pow] in T.
  rewrite (fact_IZR 0 1 eq_refl), (fact_IZR 1 1 eq_refl), (fact_IZR 2 2 eq_refl), (fact_IZR 3 6 eq_refl) in T.
  replace (/ 1 * 1 + / 1 * (x * 1) + / 2 * (x * (x * 1))) with (1 + x + x * x / 2) in T by field.
  apply Rle_trans with (1 := T). right. field.
Qed.

(* ---- the 32nd root of a power of two, by powers alone ---- *)

Lemma pow_lt_mono (a b : R) (n : nat) : 0 <= a < b -> a ^ S n < b ^ S n.
Proof.
  intros [H0 H1]. induction n as [| n IH]; [rewrite !pow_1; exact H1 |].
  rewrite <- (tech_pow_Rmult a), <- (tech_pow_Rmult b). apply Rmult_le_0_lt_compat; try assumption. apply pow_le;
    exact H0.
Qed.
Lemma pow_le_inv (a b : R) (n : nat) : 0 <= b -> a ^ S n <= b ^ S n -> a <= b.
Proof. intros B H. apply Rnot_lt_le. intro L. apply (Rlt_not_le _ _ (pow_lt_mono b a n (conj B L))). exact H. Qed.
Lemma exp_pow (x : R) (n : nat) : exp x ^ n = exp (INR n * x).
Proof.
  induction n as [| n IH]; [cbn; rewrite Rmult_0_l, exp_0; reflexivity |].
  rewrite <- tech_pow_Rmult, IH, <- exp_plus, S_INR. f_equal. ring.
Qed.
Lemma exp_ln2 (j : nat) : exp (INR j * ln 2) = 2 ^ j.
Proof. rewrite <- exp_pow, exp_ln by lra. reflexivity. Qed.

(* five squarings with the unit 1 / D, each rounded down, or up *)
Definition sd (D v : Z) : Z := (v * v / D)%Z.
Definition su (D v : Z) : Z := (v * v / D + 1)%Z.
Lemma sd_ok (D v : Z) (x : R) : (0 < D)%Z -> (0 <= v)%Z -> IZR v <= x * IZR D -> (0 <= sd D v)%Z /\ IZR (sd D v) <= x
  * x * IZR D.
Proof.
  intros HD V H. assert (Dp : 0 < IZR D) by (apply IZR_lt; exact HD). pose proof (IZR_le _ _ V) as V'.
  split; [apply Z.div_pos; [nia | exact HD] |]. destruct (quot (v * v) D HD) as [L _]. apply Rle_trans with (1 := L).
  rewrite mult_IZR. apply Rmult_le_reg_r with (IZR D); [exact Dp |]. unfold Rdiv. rewrite Rmult_assoc, Rinv_l,
    Rmult_1_r by lra.
  replace (x * x * IZR D * IZR D) with ((x * IZR D) * (x * IZR D)) by ring. apply Rmult_le_compat; assumption.
Qed.
Lemma su_ok (D v : Z) (x : R) : (0 < D)%Z -> 0 <= x -> x * IZR D <= IZR v -> 0 <= x * x /\ x * x * IZR D <= IZR (su D
  v).
Proof.
  intros HD X H. assert (Dp : 0 < IZR D) by (apply IZR_lt; exact HD). split; [apply Rmult_le_pos; assumption |].
  destruct (quot (v * v) D HD) as [_ L]. unfold su. rewrite plus_IZR. apply Rlt_le, Rle_lt_trans with (2 := L).
  rewrite mult_IZR. apply Rmult_le_reg_r with (IZR D); [exact Dp |]. unfold Rdiv. rewrite (Rmult_assoc _ (/ _)),
    Rinv_l, Rmult_1_r by lra.
  replace (x * x * IZR D * IZR D) with ((x * IZR D) * (x * IZR D)) by ring.
  assert (0 <= x * IZR D) by (apply Rmult_le_pos; lra). apply Rmult_le_compat; assumption.
Qed.

(* V / 2^120 is within 2^k / 2^120 of 2^(j / 32) *)
Definition root_ok (V : Z) (k : Z) (j : nat) : bool := let D := (2 ^ 120)%Z in
  ((0 <=? 2 ^ k) && (0 <=? V - 2 ^ k) && (su D (su D (su D (su D (su D (V - 2 ^ k))))) <=? 2 ^ Z.of_nat j * D) &&
  (2 ^ Z.of_nat j * D <=? sd D (sd D (sd D (sd D (sd D (V + 2 ^ k)))))))%Z.
Lemma root_is (V k : Z) (j : nat) : root_ok V k j = true ->
  Rabs (IZR V / IZR (2 ^ 120) - exp (IZR (Z.of_nat j) * (ln 2 / 32))) <= IZR (2 ^ k) / IZR (2 ^ 120).
Proof.
  unfold root_ok. cbv zeta. rewrite !andb_true_iff. intros [[[H1 H2] H3] H4]. apply Z.leb_le in H1, H2, H3, H4.
  assert (HD : (0 < 2 ^ 120)%Z) by reflexivity. set (D := (2 ^ 120)%Z) in *.
  assert (K : 0 < IZR D) by (apply IZR_lt; exact HD). apply IZR_le in H3, H4. rewrite mult_IZR in H3, H4.
  assert (P : IZR (2 ^ Z.of_nat j) = exp (IZR (Z.of_nat j) * (ln 2 / 32)) ^ 32).
  { rewrite exp_pow, <- INR_IZR_INZ. replace (INR 32 * (INR j * (ln 2 / 32))) with (INR j * ln 2).
    - rewrite exp_ln2, <- pow_IZR. reflexivity.
    - replace (INR 32) with 32 by (rewrite INR_IZR_INZ; reflexivity). field. }
  rewrite P in H3, H4. set (x := exp _) in *. assert (X : 0 < x) by apply exp_pos.
  assert (F : forall y : R, y * y * (y * y) * (y * y * (y * y)) * (y * y * (y * y) * (y * y * (y * y))) *
    (y * y * (y * y) * (y * y * (y * y)) * (y * y * (y * y) * (y * y * (y * y)))) = y ^ 32) by (intro; ring).
  assert (N : forall v : Z, IZR v = IZR v / IZR D * IZR D) by (intro; field; lra).
  assert (L : IZR (V - 2 ^ k) / IZR D <= x).
  { assert (Y : 0 <= IZR (V - 2 ^ k) / IZR D) by (apply Rmult_le_pos; [apply IZR_le; exact H2 | left; apply
    Rinv_0_lt_compat; exact K]).
    apply pow_le_inv with 31%nat; [lra |]. set (y := IZR (V - 2 ^ k) / IZR D) in *. rewrite <- F.
    destruct (su_ok D _ y HD Y (Req_le_sym _ _ (N _))) as [Y1 U1]. destruct (su_ok D _ _ HD Y1 U1) as [Y2 U2].
    destruct (su_ok D _ _ HD Y2 U2) as [Y3 U3]. destruct (su_ok D _ _ HD Y3 U3) as [Y4 U4]. destruct (su_ok D _ _ HD
      Y4 U4) as [Y5 U5].
    apply Rmult_le_reg_r with (IZR D); [exact K |]. exact (Rle_trans _ _ _ U5 H3). }
  assert (U : x <= IZR (V + 2 ^ k) / IZR D).
  { assert (W : (0 <= V + 2 ^ k)%Z) by lia. set (y := IZR (V + 2 ^ k) / IZR D) in *.
    assert (Y : 0 <= y) by (apply Rmult_le_pos; [apply IZR_le; exact W | left; apply Rinv_0_lt_compat; exact K]).
    apply pow_le_inv with 31%nat; [exact Y |]. rewrite <- (F y).
    destruct (sd_ok D _ y HD W (Req_le _ _ (N _))) as [Y1 U1]. destruct (sd_ok D _ _ HD Y1 U1) as [Y2 U2].
    destruct (sd_ok D _ _ HD Y2 U2) as [Y3 U3]. destruct (sd_ok D _ _ HD Y3 U3) as [Y4 U4]. destruct (sd_ok D _ _ HD
      Y4 U4) as [Y5 U5].
    apply Rmult_le_reg_r with (IZR D); [exact K |]. exact (Rle_trans _ _ _ H4 U5). }
  rewrite minus_IZR in L. rewrite plus_IZR in U. unfold Rdiv in *. rewrite Rmult_minus_distr_r in L. rewrite
    Rmult_plus_distr_r in U.
  apply Rabs_le. lra.
Qed.

(* TrigSums.v: sine and cosine at a fraction A / D, held between two fractions by whole-number sums, from the standard
   library's alternating bounds (pre_sin_bound, pre_cos_bound); pi/2 from the sign of the cosine; and what the short
   polynomials of sin32c and cos32c leave out. *)
From Coq Require Import Reals ZArith List Bool Lia Lra Psatz.
From Flocq Require Import Core.
From MKF.raise32 Require Import Steps Round64 Sums LogSums.
Open Scope R_scope.

(* o = 0: the cosine; o = 1: the sine. The sum up to n times D^(2n+o) (2n+o)!, that factor, and the last power with
  its sign *)
Definition fac (D : Z) (o m : nat) : Z := (D * D * Z.of_nat (2 * m + 1 + o) * Z.of_nat (2 * m + 2 + o))%Z.
Definition tS (A D : Z) (o n : nat) : Z * Z * Z :=
  nat_rect (fun _ : nat => (Z * Z * Z)%type) (match o with O => (1, 1, 1) | _ => (A, D, A) end)%Z
    (fun (m : nat) (t : Z * Z * Z) => match t with (e, w, a) =>
       (e * fac D o m + - (a * (A * A)), w * fac D o m, - (a * (A * A)))%Z end) n.
Lemma tS_S (A D : Z) (o m : nat) : tS A D o (S m) = match tS A D o m with (e, w, a) =>
  (e * fac D o m + - (a * (A * A)), w * fac D o m, - (a * (A * A)))%Z end.
Proof. reflexivity. Qed.
Definition term (x : R) (o i : nat) : R := (-1) ^ i * (x ^ (2 * i + o) / INR (fact (2 * i + o))).

Lemma tS_spec (A D : Z) (o n : nat) : (0 < D)%Z -> (o <= 1)%nat -> match tS A D o n with (e, w, a) =>
  IZR w = IZR D ^ (2 * n + o) * INR (fact (2 * n + o)) /\ IZR a = (-1) ^ n * IZR A ^ (2 * n + o) /\
  sum_f_R0 (term (IZR A / IZR D) o) n * IZR w = IZR e end.
Proof.
  intros HD Ho. assert (Dn : IZR D <> 0) by (apply not_0_IZR; lia). induction n as [| n IH].
  - destruct o as [| [| o]]; [| | lia]; unfold term; cbn; (split; [ring | split; [ring | field; exact Dn || lra]]).
  - rewrite tS_S. destruct (tS A D o n) as [[e w] a]. destruct IH as (W & P & E).
    set (k := (2 * n + o)%nat) in *. assert (K : (2 * S n + o)%nat = S (S k)) by (unfold k; lia).
    assert (F : IZR (fac D o n) = IZR D * IZR D * INR (S k) * INR (S (S k))).
    { unfold fac. rewrite !mult_IZR, <- !INR_IZR_INZ. replace (2 * n + 1 + o)%nat with (S k) by (unfold k; lia).
      replace (2 * n + 2 + o)%nat with (S (S k)) by (unfold k; lia). reflexivity. }
    assert (W' : IZR (w * fac D o n) = IZR D ^ (2 * S n + o) * INR (fact (2 * S n + o))).
    { rewrite K, mult_IZR, W, F, (fact_simpl (S k)), (fact_simpl k), !mult_INR, <- !tech_pow_Rmult. ring. }
    assert (P' : IZR (- (a * (A * A))) = (-1) ^ S n * IZR A ^ (2 * S n + o)).
    { rewrite K, opp_IZR, !mult_IZR, P, <- !tech_pow_Rmult. ring. }
    split; [exact W' | split; [exact P' |]]. cbn [sum_f_R0]. rewrite Rmult_plus_distr_r, plus_IZR. f_equal.
    + rewrite !mult_IZR, <- E. ring.
    + rewrite W', P'. unfold term, Rdiv. rewrite Rpow_mult_distr, pow_inv.
      field. repeat split; try apply INR_fact_neq_0; try apply pow_nonzero; exact Dn.
Qed.
Lemma cos_sum (x : R) (n : nat) : cos_approx x n = sum_f_R0 (term x 0) n.
Proof. unfold cos_approx. apply sum_eq. intros i _. unfold cos_term, term. rewrite Nat.add_0_r. reflexivity. Qed.
Lemma sin_sum (x : R) (n : nat) : sin_approx x n = sum_f_R0 (term x 1) n.
Proof. unfold sin_approx. apply sum_eq. intros i _. reflexivity. Qed.

(* P / Q <= the sum of an odd number of steps; the sum of an even number <= P / Q *)
Definition t_lo (A D : Z) (o n : nat) (P Q : Z) : bool := match tS A D o (2 * n + 1) with (e, w, _) =>
  (0 <? D) && (0 <=? A) && (A <=? 2 * D) && (0 <? Q) && (P * w <=? e * Q) end%Z.
Definition t_hi (A D : Z) (o n : nat) (P Q : Z) : bool := match tS A D o (2 * (n + 1)) with (e, w, _) =>
  (0 <? D) && (0 <=? A) && (A <=? 2 * D) && (0 <? Q) && (e * Q <=? P * w) end%Z.
Lemma frac_in (A D : Z) : (0 < D)%Z -> (0 <= A)%Z -> (A <= 2 * D)%Z -> 0 <= IZR A / IZR D <= 2.
Proof.
  intros D0 A0 A2. assert (H : 0 < IZR D) by (apply IZR_lt; exact D0). apply IZR_le in A0, A2. rewrite mult_IZR in A2.
  split; apply Rmult_le_reg_r with (IZR D); try exact H; unfold Rdiv; rewrite Rmult_assoc, Rinv_l by lra; lra.
Qed.
Lemma t_w (A D : Z) (o n : nat) : (0 < D)%Z -> (o <= 1)%nat -> match tS A D o n with (e, w, a) => 0 < IZR w end.
Proof.
  intros H Ho. pose proof (tS_spec A D o n H Ho) as S. destruct (tS A D o n) as [[e w] a]. destruct S as (-> & _).
  apply Rmult_lt_0_compat; [apply pow_lt, IZR_lt; exact H | apply INR_fact_lt_0].
Qed.
Lemma t_lo_ok (A D : Z) (o n : nat) (P Q : Z) : (o <= 1)%nat -> t_lo A D o n P Q = true ->
  0 <= IZR A / IZR D <= 2 /\ IZR P / IZR Q <= sum_f_R0 (term (IZR A / IZR D) o) (2 * n + 1).
Proof.
  intro Ho. unfold t_lo. intro H. pose proof (tS_spec A D o (2 * n + 1)) as S. pose proof (t_w A D o (2 * n + 1)) as W.
  destruct (tS A D o (2 * n + 1)) as [[e w] a]. rewrite !andb_true_iff in H. destruct H as [[[[H1 H2] H3] H4] H5].
  apply Z.ltb_lt in H1, H4. apply Z.leb_le in H2, H3, H5. destruct (S H1 Ho) as (_ & _ & E). specialize (W H1 Ho).
  split; [apply frac_in; assumption |]. apply (cross _ _ _ (IZR w) (IZR e)).
  - apply IZR_lt; exact H4.
  - exact W.
  - rewrite <- !mult_IZR. apply IZR_le; exact H5.
  - right. symmetry. exact E.
Qed.
Lemma t_hi_ok (A D : Z) (o n : nat) (P Q : Z) : (o <= 1)%nat -> t_hi A D o n P Q = true ->
  0 <= IZR A / IZR D <= 2 /\ sum_f_R0 (term (IZR A / IZR D) o) (2 * (n + 1)) <= IZR P / IZR Q.
Proof.
  intro Ho. unfold t_hi. intro H. pose proof (tS_spec A D o (2 * (n + 1))) as S. pose proof (t_w A D o (2 * (n + 1)))
    as W.
  destruct (tS A D o (2 * (n + 1))) as [[e w] a]. rewrite !andb_true_iff in H. destruct H as [[[[H1 H2] H3] H4] H5].
  apply Z.ltb_lt in H1, H4. apply Z.leb_le in H2, H3, H5. destruct (S H1 Ho) as (_ & _ & E). specialize (W H1 Ho).
  split; [apply frac_in; assumption |]. apply (cross' _ _ _ (IZR w) (IZR e)).
  - apply IZR_lt; exact H4.
  - exact W.
  - rewrite <- !mult_IZR. apply IZR_le; exact H5.
  - right. exact E.
Qed.
Lemma cos_lo (A D : Z) (n : nat) (P Q : Z) : t_lo A D 0 n P Q = true -> IZR P / IZR Q <= cos (IZR A / IZR D).
Proof.
  intro H. apply t_lo_ok in H; [| lia]. destruct H as [B H]. rewrite <- cos_sum in H.
  apply Rle_trans with (1 := H). apply (pre_cos_bound _ n); lra.
Qed.
Lemma cos_hi (A D : Z) (n : nat) (P Q : Z) : t_hi A D 0 n P Q = true -> cos (IZR A / IZR D) <= IZR P / IZR Q.
Proof.
  intro H. apply t_hi_ok in H; [| lia]. destruct H as [B H]. rewrite <- cos_sum in H.
  apply Rle_trans with (2 := H). apply (pre_cos_bound _ n); lra.
Qed.
Lemma sin_lo (A D : Z) (n : nat) (P Q : Z) : t_lo A D 1 n P Q = true -> IZR P / IZR Q <= sin (IZR A / IZR D).
Proof.
  intro H. apply t_lo_ok in H; [| lia]. destruct H as [B H]. rewrite <- sin_sum in H.
  apply Rle_trans with (1 := H). apply (pre_sin_bound _ n); lra.
Qed.
Lemma sin_hi (A D : Z) (n : nat) (P Q : Z) : t_hi A D 1 n P Q = true -> sin (IZR A / IZR D) <= IZR P / IZR Q.
Proof.
  intro H. apply t_hi_ok in H; [| lia]. destruct H as [B H]. rewrite <- sin_sum in H.
  apply Rle_trans with (2 := H). apply (pre_sin_bound _ n); lra.
Qed.

(* ---- pi / 2, to 85 bits ---- *)

Lemma pi_gt (A D : Z) (n : nat) (P Q : Z) : t_lo A D 0 n P Q = true -> (0 < P)%Z -> (0 < Q)%Z -> IZR A / IZR D < PI / 2.
Proof.
  intros H P0 Q0. pose proof (cos_lo _ _ _ _ _ H) as C. apply t_lo_ok in H; [| lia]. destruct H as [B _].
  assert (0 < IZR P / IZR Q) by (apply Rdiv_lt_0_compat; apply IZR_lt; [exact P0 | exact Q0]).
  apply Rnot_le_lt. intro G. pose proof PI2_1 as PP. pose proof (cos_le_0 (IZR A / IZR D) G ltac:(lra)). lra.
Qed.
Lemma pi_lt (A D : Z) (n : nat) (P Q : Z) : t_hi A D 0 n (- P) Q = true -> (0 < P)%Z -> (0 < Q)%Z -> PI / 2 < IZR A /
  IZR D.
Proof.
  intros H P0 Q0. pose proof (cos_hi _ _ _ _ _ H) as C. apply t_hi_ok in H; [| lia]. destruct H as [B _].
  assert (0 < IZR P / IZR Q) by (apply Rdiv_lt_0_compat; apply IZR_lt; [exact P0 | exact Q0]).
  rewrite opp_IZR in C. unfold Rdiv in C. rewrite Ropp_mult_distr_l_reverse in C. fold (IZR P / IZR Q) in C.
  apply Rnot_le_lt. intro G. pose proof PI_RGT_0 as PP. pose proof (cos_ge_0 (IZR A / IZR D) ltac:(lra) G). lra.
Qed.
Definition HP : R := IZR 105414357 * b2 (-26).
Definition LP : R := IZR 4797470175798835 * b2 (-82).
Definition VP : Z := (105414357 * 2 ^ 62 + 4797470175798835 * 2 ^ 6)%Z.
Lemma half_pi : Rabs (PI / 2 - (HP + LP)) <= b2 (-85).
Proof.
  assert (L : IZR (VP - 8) / IZR (2 ^ 88) < PI / 2) by (apply (pi_gt _ _ 14 1 (2 ^ 90)); vm_compute; reflexivity).
  assert (U : PI / 2 < IZR (VP + 8) / IZR (2 ^ 88)) by (apply (pi_lt _ _ 14 1 (2 ^ 90)); vm_compute; reflexivity).
  assert (E : IZR VP / IZR (2 ^ 88) = HP + LP).
  { unfold HP, LP. pw. change VP with 486137916625451338340863168%Z. change (2 ^ 88)%Z with
    309485009821345068724781056%Z. lra. }
  rewrite minus_IZR in L. rewrite plus_IZR in U. unfold Rdiv in L, U, E. rewrite Rmult_minus_distr_r, E in L.
  rewrite Rmult_plus_distr_r, E in U. change (2 ^ 88)%Z with 309485009821345068724781056%Z in *.
  apply Rabs_le. pw. lra.
Qed.

(* ---- the lists: the sine to 100 bits and the cosine to 76 bits at i / 8 ---- *)

Definition whole111 (p : Z * Z) : Z := (fst p * 2 ^ (snd p + 111))%Z.
Definition sc_list_ok (i : nat) : bool := let A := Z.of_nat i in
  let a := nth i sc_sh (0, 0)%Z in let b := nth i sc_sl (0, 0)%Z in
  let c := nth i sc_ch (0, 0)%Z in let d := nth i sc_cl (0, 0)%Z in
  let s := (whole111 a + whole111 b)%Z in let k := (whole111 c + whole111 d)%Z in
  ((0 <=? snd a + 111) && (0 <=? snd b + 111) && (0 <=? snd c + 111) && (0 <=? snd d + 111) &&
  t_lo A 8 1 9 (s - 2 ^ 11) (2 ^ 111) && t_hi A 8 1 9 (s + 2 ^ 11) (2 ^ 111) &&
  t_lo A 8 0 9 (k - 2 ^ 35) (2 ^ 111) && t_hi A 8 0 9 (k + 2 ^ 35) (2 ^ 111))%Z.
Lemma whole111_is (p : Z * Z) : (0 <= snd p + 111)%Z -> IZR (whole111 p) / IZR (2 ^ 111) = IZR (fst p) * b2 (snd p).
Proof.
  intro H. unfold whole111. rewrite mult_IZR. change (2 ^ (snd p + 111))%Z with (Zpower radix2 (snd p + 111)).
  change (2 ^ 111)%Z with (Zpower radix2 111). rewrite !IZR_Zpower by lia. rewrite bpow_plus. field. apply Rgt_not_eq,
    bpow_gt_0.
Qed.
Lemma sc_lists_ok : forallb sc_list_ok (seq 1 13) = true. Proof. vm_compute. reflexivity. Qed.
Lemma sc_lists_near (i : nat) : (1 <= i <= 13)%nat ->
  Rabs (lk sc_sh i + lk sc_sl i - sin (IZR (Z.of_nat i) / 8)) <= b2 (-100) /\
  Rabs (lk sc_ch i + lk sc_cl i - cos (IZR (Z.of_nat i) / 8)) <= b2 (-76).
Proof.
  intro Hi. pose proof (proj1 (forallb_forall _ _) sc_lists_ok i ltac:(apply in_seq; lia)) as O. unfold sc_list_ok in O.
  cbv zeta in O. rewrite !andb_true_iff in O. destruct O as [[[[[[[O1 O2] O3] O4] O5] O6] O7] O8]. apply Z.leb_le in
    O1, O2, O3, O4.
  apply sin_lo in O5. apply sin_hi in O6. apply cos_lo in O7. apply cos_hi in O8.
  rewrite minus_IZR, plus_IZR in O5, O7. rewrite !plus_IZR in O6, O8.
  pose proof (whole111_is _ O1) as E1. pose proof (whole111_is _ O2) as E2. pose proof (whole111_is _ O3) as E3.
  pose proof (whole111_is _ O4) as E4. unfold lk. rewrite <- E1, <- E2, <- E3, <- E4. clear E1 E2 E3 E4.
  assert (D1 : IZR (2 ^ 11) / IZR (2 ^ 111) = b2 (-100)) by (pw; change (IZR (2 ^ 11)) with 2048;
    change (IZR (2 ^ 111)) with 2596148429267413814265248164610048; lra).
  assert (D2 : IZR (2 ^ 35) / IZR (2 ^ 111) = b2 (-76)) by (pw; change (IZR (2 ^ 35)) with 34359738368;
    change (IZR (2 ^ 111)) with 2596148429267413814265248164610048; lra).
  rewrite <- D1, <- D2. unfold Rdiv in *. rewrite ?Rmult_plus_distr_r, ?Rmult_minus_distr_r in O5, O6, O7, O8.
  split; apply Rabs_le; lra.
Qed.

(* ---- the short polynomials (the definitions of TrigPoly.v) ---- *)

Definition A0 : R := IZR (-6004799503160661) * b2 (-55).
Definition A1 : R := IZR 4803839602528529 * b2 (-59).
Definition A2 : R := IZR (-3660068268593165) * b2 (-64).
Definition A3 : R := IZR 1626697008263629 * b2 (-69).
Definition B0 : R := IZR (-1) * b2 (-1).
Definition B1 : R := IZR 6004799503160661 * b2 (-57).
Definition B2 : R := IZR (-6405119470038039) * b2 (-62).
Definition B3 : R := IZR 3660068268593165 * b2 (-67).
Ltac ks := unfold A0, A1, A2, A3, B0, B1, B2, B3.
Definition PA (z : R) : R := A0 + z * (A1 + z * (A2 + z * A3)).
Definition PB (z : R) : R := B0 + z * (B1 + z * (B2 + z * B3)).
Definition gs (t : R) : R := sin t - (t + t * (t * t) * PA (t * t)).
Definition gc (t : R) : R := cos t - (1 + t * t * PB (t * t)).

(* a polynomial of nested steps on 0 <= z <= 4 / 1000 *)
Lemma nest (a b z M N : R) : 0 <= z <= 4 / 1000 -> Rabs a <= M -> Rabs b <= N -> Rabs (a + z * b) <= M + 4 / 1000 * N.
Proof.
  intros Z HA HB. apply Rle_trans with (1 := Rabs_triang _ _). apply Rplus_le_compat; [exact HA |].
  apply pb; [rewrite Rabs_pos_eq; lra | exact HB].
Qed.
Ltac num := ks; pw; apply Rabs_le; lra.
Lemma pa_range (z : R) : 0 <= z <= 4 / 1000 -> Rabs (PA z) <= 1667 / 10000.
Proof.
  intro H. assert (Y : Rabs (A2 + z * A3) <= 1 / 1000) by (eapply Rle_trans; [apply (nest _ _ _ (2 / 10000) (1 / 1000)
    H); num | lra]).
  assert (X : Rabs (z * (A2 + z * A3)) <= 4 / 1000 * (1 / 1000)) by (apply pb; [rewrite Rabs_pos_eq; lra | exact Y]).
  apply Rabs_le_inv in X. unfold PA. set (y := z * (A2 + z * A3)) in *. clearbody y.
  assert (B : 0 <= A1 + y <= 9 / 1000) by (ks; pw; lra). set (x := A1 + y) in *. clearbody x.
  assert (0 <= z * x <= 4 / 1000 * (9 / 1000)) by (split; [apply Rmult_le_pos | apply Rmult_le_compat]; lra).
  apply Rabs_le. ks. pw. lra.
Qed.
Lemma pb_range (z : R) : 0 <= z <= 4 / 1000 -> Rabs (PB z) <= 5001 / 10000.
Proof.
  intro H. unfold PB. replace (B0 + z * (B1 + z * (B2 + z * B3))) with ((B0 + z * B1) + z * (z * (B2 + z * B3))) by
    ring.
  assert (X : Rabs (B2 + z * B3) <= 2 / 1000) by (eapply Rle_trans; [apply (nest _ _ _ (15 / 10000) (1 / 1000) H); num
    | lra]).
  assert (Y : Rabs (z * (B2 + z * B3)) <= 4 / 1000 * (2 / 1000)) by (apply pb; [rewrite Rabs_pos_eq; lra | exact X]).
  eapply Rle_trans; [apply (nest _ _ _ (/ 2) (4 / 1000 * (2 / 1000)) H); [| exact Y] | lra]. ks. pw. apply Rabs_le. lra.
Qed.
Lemma pa_diff (u v : R) : 0 <= u <= 4 / 1000 -> 0 <= v <= 4 / 1000 -> Rabs (PA u - PA v) <= / 100 * Rabs (u - v).
Proof.
  intros U V. replace (PA u - PA v) with ((A1 + A2 * (u + v) + A3 * (u * u + u * v + v * v)) * (u - v))
    by (unfold PA; ring).
  rewrite Rabs_mult. apply Rmult_le_compat_r; [apply Rabs_pos |].
  assert (0 <= u * u <= / 1000) by nra. assert (0 <= u * v <= / 1000) by nra. assert (0 <= v * v <= / 1000) by nra.
  generalize dependent (u * u). generalize dependent (u * v). generalize dependent (v * v). intros a Ha b Hb c Hc.
  ks. pw. apply Rabs_le. lra.
Qed.
Lemma pb_diff (u v : R) : 0 <= u <= 4 / 1000 -> 0 <= v <= 4 / 1000 ->
  Rabs (u * PB u - v * PB v) <= 51 / 100 * Rabs (u - v).
Proof.
  intros U V. replace (u * PB u - v * PB v) with ((B0 + B1 * (u + v) + B2 * (u * u + u * v + v * v) +
    B3 * ((u + v) * (u * u + v * v))) * (u - v)) by (unfold PB; ring).
  rewrite Rabs_mult. apply Rmult_le_compat_r; [apply Rabs_pos |].
  assert (0 <= u * u <= / 1000) by nra. assert (0 <= u * v <= / 1000) by nra. assert (0 <= v * v <= / 1000) by nra.
  assert (0 <= (u + v) * (u * u + v * v) <= / 1000) by nra.
  generalize dependent ((u + v) * (u * u + v * v)). generalize dependent (u * u). generalize dependent (u * v).
  generalize dependent (v * v). intros a Ha b Hb c Hc d Hd. ks. pw. apply Rabs_le. lra.
Qed.

(* the sums of the standard library, written out *)
Lemma sums (t : R) : let z := t * t in
  cos_approx t 4 = 1 - z / 2 + z * z / 24 - z * z * z / 720 + z * z * z * z / 40320 /\
  cos_approx t 5 = 1 - z / 2 + z * z / 24 - z * z * z / 720 + z * z * z * z / 40320 - z * z * z * z * z / 3628800 /\
  sin_approx t 4 = t * (1 - z / 6 + z * z / 120 - z * z * z / 5040 + z * z * z * z / 362880) /\
  sin_approx t 5 = t * (1 - z / 6 + z * z / 120 - z * z * z / 5040 + z * z * z * z / 362880 - z * z * z * z * z /
    39916800).
Proof.
  cbv zeta. unfold cos_approx, cos_term, sin_approx, sin_term. cbn [sum_f_R0 Nat.mul Nat.add].
  assert (F : forall (n : nat) (v w : Z), INR (fact n) = IZR v -> (Z.of_nat (S n) * v = w)%Z -> INR (fact (S n)) = IZR
    w).
  { intros n v w H <-. rewrite fact_simpl, mult_INR, mult_IZR, H, <- INR_IZR_INZ. reflexivity. }
  assert (F0 : INR (fact 0) = 1) by reflexivity.
  pose proof (F 0%nat _ 1%Z F0 eq_refl) as F1.
  pose proof (F 1%nat _ 2%Z F1 eq_refl) as F2.
  pose proof (F 2%nat _ 6%Z F2 eq_refl) as F3.
  pose proof (F 3%nat _ 24%Z F3 eq_refl) as F4.
  pose proof (F 4%nat _ 120%Z F4 eq_refl) as F5.
  pose proof (F 5%nat _ 720%Z F5 eq_refl) as F6.
  pose proof (F 6%nat _ 5040%Z F6 eq_refl) as F7.
  pose proof (F 7%nat _ 40320%Z F7 eq_refl) as F8.
  pose proof (F 8%nat _ 362880%Z F8 eq_refl) as F9.
  pose proof (F 9%nat _ 3628800%Z F9 eq_refl) as F10.
  pose proof (F 10%nat _ 39916800%Z F10 eq_refl) as F11.
  rewrite F0, F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11. clear.
  repeat split; field.
Qed.
Lemma sq_small (t : R) : Rabs t <= 6251 / 100000 -> 0 <= t * t <= 390751 / 100000000.
Proof. intro H. pose proof (pb _ _ _ _ H H) as K. apply Rabs_le_inv in K. pose proof (Rle_0_sqr t) as S. unfold Rsqr
  in S. lra. Qed.
Lemma pow5 (z a : R) : 0 <= z <= a -> 0 <= z * z * z * z * z <= a * a * a * a * a.
Proof. intros H. assert (M : forall u v b c, 0 <= u <= b -> 0 <= v <= c -> 0 <= u * v <= b * c)
  by (intros; split; [apply Rmult_le_pos | apply Rmult_le_compat]; lra). repeat apply M; exact H. Qed.
Lemma gc_small (t : R) : Rabs t <= 6251 / 100000 -> Rabs (gc t) <= 20 * b2 (-66).
Proof.
  intro H. pose proof (sq_small t H) as Z. apply Rabs_le_inv in H. destruct (sums t) as (C4 & C5 & _).
  destruct (pre_cos_bound t 1 ltac:(lra) ltac:(lra)) as [_ U]. destruct (pre_cos_bound t 2 ltac:(lra) ltac:(lra)) as
    [L _].
  change (2 * (1 + 1))%nat with 4%nat in U. change (2 * 2 + 1)%nat with 5%nat in L. rewrite C4 in U. rewrite C5 in L.
  unfold gc. set (z := t * t) in *. pose proof (pow5 _ _ Z) as P5. set (z5 := z * z * z * z * z) in *.
  set (d := (B1 - / 24) + z * ((B2 + / 720) + z * (B3 - / 40320))).
  assert (Z' : 0 <= z <= 4 / 1000) by lra.
  assert (D : Rabs d <= b2 (-57)).
  { unfold d. eapply Rle_trans; [apply (nest _ _ _ (/ 2 * b2 (-57)) (b2 (-57)) Z'); [num |] | pw; lra].
    eapply Rle_trans; [apply (nest _ _ _ (/ 2 * b2 (-57)) (b2 (-57)) Z'); num | pw; lra]. }
  assert (Q : 0 <= z * z <= 16 / 1000000) by nra.
  pose proof (pb (z * z) d (16 / 1000000) _ ltac:(rewrite Rabs_pos_eq; lra) D) as G.
  replace (1 + z * PB z) with ((1 - z / 2 + z * z / 24 - z * z * z / 720 + z * z * z * z / 40320) + z * z * d)
    by (unfold d, PB, B0; pw; field).
  set (w := z * z * d) in *. set (c4 := 1 - z / 2 + z * z / 24 - z * z * z / 720 + z * z * z * z / 40320) in *.
  clearbody z5 w c4. apply Rabs_le_inv in G. apply Rabs_le. pw. lra.
Qed.
Lemma gs_pos (t : R) : 0 <= t <= 6251 / 100000 -> Rabs (gs t) <= 32 * b2 (-66) * t.
Proof.
  intro H. pose proof (sq_small t ltac:(rewrite Rabs_pos_eq; lra)) as Z. destruct (sums t) as (_ & _ & S4 & S5).
  destruct (pre_sin_bound t 1 ltac:(lra) ltac:(lra)) as [_ U]. destruct (pre_sin_bound t 2 ltac:(lra) ltac:(lra)) as
    [L _].
  change (2 * (1 + 1))%nat with 4%nat in U. change (2 * 2 + 1)%nat with 5%nat in L. rewrite S4 in U. rewrite S5 in L.
  unfold gs. set (z := t * t) in *. pose proof (pow5 _ _ Z) as P5. set (z5 := z * z * z * z * z) in *.
  set (d := (A0 + / 6) + z * ((A1 - / 120) + z * ((A2 + / 5040) + z * (A3 - / 362880)))).
  assert (Z' : 0 <= z <= 4 / 1000) by lra.
  assert (D : Rabs d <= b2 (-55)).
  { unfold d. eapply Rle_trans; [apply (nest _ _ _ (/ 2 * b2 (-55)) (b2 (-55)) Z'); [num |] | pw; lra].
    eapply Rle_trans; [apply (nest _ _ _ (/ 2 * b2 (-55)) (b2 (-55)) Z'); [num |] | pw; lra].
    eapply Rle_trans; [apply (nest _ _ _ (/ 2 * b2 (-55)) (b2 (-55)) Z'); num | pw; lra]. }
  pose proof (pb z d (4 / 1000) _ ltac:(rewrite Rabs_pos_eq; lra) D) as G.
  set (s4 := 1 - z / 6 + z * z / 120 - z * z * z / 5040 + z * z * z * z / 362880) in *.
  replace (t + t * z * PA z) with (t * (s4 + z * d)) by (unfold s4, d, PA; field).
  set (w := z * d) in *. clearbody z5 w s4. apply Rabs_le_inv in G.
  assert (X : Rabs (sin t - t * (s4 + w)) <= t * (z5 / 39916800 + 4 / 1000 * b2 (-55))).
  { assert (t * w <= t * (4 / 1000 * b2 (-55))) by (apply Rmult_le_compat_l; lra).
    assert (t * - w <= t * (4 / 1000 * b2 (-55))) by (apply Rmult_le_compat_l; lra).
    assert (0 <= t * (z5 / 39916800)) by (apply Rmult_le_pos; lra). apply Rabs_le. split; lra. }
  apply Rle_trans with (1 := X). rewrite (Rmult_comm t). apply Rmult_le_compat_r; [lra |]. pw. lra.
Qed.
Lemma gs_small (t : R) : Rabs t <= 6251 / 100000 -> Rabs (gs t) <= 32 * b2 (-66) * Rabs t.
Proof.
  intro H. destruct (Rle_lt_dec 0 t) as [T | T].
  - rewrite (Rabs_pos_eq t) in H by exact T. rewrite (Rabs_pos_eq t) by exact T. apply gs_pos. lra.
  - rewrite (Rabs_left t) in H by exact T. rewrite (Rabs_left t) by exact T. replace (gs t) with (- gs (- t)).
    + rewrite Rabs_Ropp. apply gs_pos. lra.
    + unfold gs. rewrite sin_neg. replace (- t * - t) with (t * t) by ring. ring.
Qed.

(* ---- the sine is not small ---- *)

Lemma sin_cube (x : R) : 0 <= x <= 4 -> x - x * x * x / 6 <= sin x.
Proof.
  intro H. destruct (pre_sin_bound x 0 ltac:(lra) ltac:(lra)) as [L _]. unfold sin_approx, sin_term in L.
  cbn [sum_f_R0 Nat.mul Nat.add pow] in L.
  replace (INR (fact 1)) with 1 in L by reflexivity. replace (INR (fact 3)) with 6 in L by (rewrite INR_IZR_INZ;
    reflexivity). lra.
Qed.
Lemma sin_floor (a x : R) : 0 <= a <= x -> x <= 17 / 10 -> a - a * a * a / 6 <= sin x \/ 88 / 100 <= sin x.
Proof.
  intros [A X] H. pose proof (sin_cube x ltac:(lra)) as S. destruct (Rle_lt_dec x (14 / 10)) as [K | K].
  - left. apply Rle_trans with (2 := S). assert (0 <= (x - a) * (6 - (x * x + x * a + a * a))) by (apply Rmult_le_pos;
    nra). lra.
  - right. apply Rle_trans with (2 := S).
    assert (0 <= (17 / 10 - x) * (x * x + 17 / 10 * x + 289 / 100 - 6)) by (apply Rmult_le_pos; nra). lra.
Qed.
Print Assumptions half_pi.
Print Assumptions gs_small.

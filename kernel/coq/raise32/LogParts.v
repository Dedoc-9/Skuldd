(* LogParts.v: the two numbers that log32c keeps: the search for the power of two, the piece of the list, what is
   left, and that the first number is exact. *)
From Coq Require Import Reals ZArith List Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.raise32 Require Import Steps Round64.
From MKF.raise32 Require Sums LogSums TrigSums.
From MKF.raise32 Require Import LogGoals OneRound.
Import ListNotations.
Open Scope R_scope.

(* ---- the search ---- *)

Definition th2 (n : Z) : R := IZR 181 * b2 (n - 157).
Definition idx (v : R) : nat := Z.to_nat (Ztrunc v).
Definition fs (x : R) (v : R) (d : Z) : R :=
  if Rle_dec (IZR 181 * b2 (Z.of_nat (idx (RN64 (v + IZR d * b2 0))) - 157)) x then RN64 (v + IZR d * b2 0) else v.
Lemma find_shape (x : R) :
  lg_find model_steps x = fold_left (fs x) [256; 128; 64; 32; 16; 8; 4; 2; 1]%Z (IZR 0 * b2 0).
Proof. reflexivity. Qed.
Lemma idx_ok (n : Z) : (0 <= n)%Z -> Z.of_nat (idx (IZR n)) = n.
Proof. intro H. unfold idx. rewrite Ztrunc_IZR. apply Z2Nat.id. exact H. Qed.
Lemma times_one (d : Z) : IZR d * b2 0 = IZR d. Proof. cbn [bpow]. ring. Qed.
Lemma find_step (x : R) (n d : Z) : (0 <= n)%Z -> (0 < d)%Z -> (n + 2 * d <= 512)%Z -> th2 n <= x < th2 (n + 2 * d) ->
  exists k : Z, fs x (IZR n) d = IZR k /\ (0 <= k)%Z /\ (k + d <= 512)%Z /\ th2 k <= x < th2 (k + d).
Proof.
  intros H1 H2 H3 [H4 H5]. unfold fs. rewrite times_one, <- plus_IZR, same by (apply whole_fmt; lia).
  rewrite idx_ok by lia. fold (th2 (n + d)). destruct (Rle_dec (th2 (n + d)) x) as [Y | N].
  - exists (n + d)%Z. repeat split; try lia; [exact Y |]. replace (n + d + d)%Z with (n + 2 * d)%Z by lia. exact H5.
  - exists n. repeat split; try lia; lra.
Qed.
Lemma pos_low (x : R) : format32 x -> 0 < x -> b2 (-149) <= x.
Proof.
  intros F P. apply FLT_format_generic in F; [| reflexivity]. destruct F as [f Fx Fm Fe]. rewrite Fx in P |- *.
  apply gt_0_F2R in P. unfold F2R. rewrite <- (Rmult_1_l (b2 (-149))).
  apply Rmult_le_compat; [lra | apply bpow_ge_0 | apply IZR_le; lia | apply bpow_le; exact Fe].
Qed.
Lemma find_ok (x : R) : pos32 x -> exists n : Z, lg_find model_steps x = IZR n /\ (0 <= n <= 511)%Z /\
  th2 n <= x < th2 (n + 1).
Proof.
  intros (F & P0 & P1). pose proof (pos_low x F P0) as Q. rewrite find_shape, times_one.
  assert (S : th2 0 <= x < th2 (0 + 2 * 256)).
  { split.
    - apply Rle_trans with (2 := Q). unfold th2. change (b2 (-149)) with (b2 (8 + -157)). rewrite bpow_plus.
      apply Rmult_le_compat_r; [apply bpow_ge_0 | change (b2 8) with 256; lra].
    - apply Rlt_trans with (1 := P1). unfold th2.
      apply Rlt_le_trans with (b2 (0 + 2 * 256 - 157)); [apply bpow_lt; lia |].
      rewrite <- (Rmult_1_l (b2 _)) at 1. apply Rmult_le_compat_r; [apply bpow_ge_0 | lra]. }
  cbn [fold_left].
  destruct (find_step x 0 256 ltac:(lia) ltac:(lia) ltac:(lia) S) as (n1 & -> & A1 & B1 & C1).
  destruct (find_step x n1 128 A1 ltac:(lia) ltac:(lia) C1) as (n2 & -> & A2 & B2 & C2).
  destruct (find_step x n2 64 A2 ltac:(lia) ltac:(lia) C2) as (n3 & -> & A3 & B3 & C3).
  destruct (find_step x n3 32 A3 ltac:(lia) ltac:(lia) C3) as (n4 & -> & A4 & B4 & C4).
  destruct (find_step x n4 16 A4 ltac:(lia) ltac:(lia) C4) as (n5 & -> & A5 & B5 & C5).
  destruct (find_step x n5 8 A5 ltac:(lia) ltac:(lia) C5) as (n6 & -> & A6 & B6 & C6).
  destruct (find_step x n6 4 A6 ltac:(lia) ltac:(lia) C6) as (n7 & -> & A7 & B7 & C7).
  destruct (find_step x n7 2 A7 ltac:(lia) ltac:(lia) C7) as (n8 & -> & A8 & B8 & C8).
  destruct (find_step x n8 1 A8 ltac:(lia) ltac:(lia) C8) as (n9 & -> & A9 & B9 & C9).
  exists n9. split; [reflexivity | split; [lia | exact C9]].
Qed.

(* ---- x = m 2^(n - 149) ---- *)

Lemma m_ok (x : R) (n : Z) : pos32 x -> (0 <= n <= 511)%Z -> th2 n <= x < th2 (n + 1) ->
  let m := x * b2 (149 - n) in RN64 (x * (IZR 1 * b2 (149 - n))) = m /\ 181 / 256 <= m < 181 / 128 /\ mu (-24) m /\
  (n <= 277)%Z /\ ln x = IZR (n - 149) * ln 2 + ln m.
Proof.
  intros (F & P0 & P1) Hn [H1 H2] m. pose proof (bpow_gt_0 radix2 (149 - n)) as B.
  assert (M : 181 / 256 <= m < 181 / 128).
  { assert (E : forall k : Z, th2 k * b2 (149 - n) = 181 * b2 (k - n - 8)).
    { intro k. unfold th2. rewrite Rmult_assoc, <- bpow_plus. do 2 f_equal. lia. }
    split.
    - apply Rle_trans with (th2 n * b2 (149 - n)); [rewrite E; replace (n - n - 8)%Z with (-8)%Z by lia; pw; lra |].
      apply Rmult_le_compat_r; lra.
    - apply Rlt_le_trans with (th2 (n + 1) * b2 (149 - n)); [apply Rmult_lt_compat_r; lra |].
      rewrite E. replace (n + 1 - n - 8)%Z with (-7)%Z by lia. pw. lra. }
  apply FLT_format_generic in F; [| reflexivity]. destruct F as [f Fx Fm Fe].
  change (Zpower radix2 24) with (2 ^ 24)%Z in Fm.
  assert (E : m = IZR (Fnum f) * b2 (Fexp f + (149 - n))).
  { unfold m. rewrite Fx. unfold F2R. rewrite bpow_plus. ring. }
  assert (G : (-24 <= Fexp f + (149 - n))%Z).
  { assert (Q : (-1 < 24 + (Fexp f + (149 - n)))%Z); [| lia]. apply (lt_bpow radix2). rewrite bpow_plus.
    apply Rle_lt_trans with m; [change (b2 (-1)) with (/ 2); lra |]. rewrite E.
    apply Rmult_lt_compat_r; [apply bpow_gt_0 |].
    change (b2 24) with (IZR (2 ^ 24)). apply IZR_lt. lia. }
  split; [| split; [exact M | split; [| split]]].
  - rewrite Rmult_1_l. fold m. apply same. rewrite E. apply fmt; lia.
  - apply (mu_down (Fexp f + (149 - n))); [exact G | exists (Fnum f); exact E].
  - assert (Q : (7 + (n - 157) < 128)%Z); [| lia]. apply (lt_bpow radix2). apply Rle_lt_trans with (2 := P1).
    apply Rle_trans with (2 := H1). unfold th2. rewrite bpow_plus. apply Rmult_le_compat_r; [apply bpow_ge_0 |].
    change (b2 7) with 128. lra.
  - assert (Ex : x = b2 (n - 149) * m).
    { unfold m. rewrite (Rmult_comm x), <- Rmult_assoc, <- bpow_plus. replace (n - 149 + (149 - n))%Z with 0%Z by lia.
      cbn [bpow]. ring. }
    rewrite Ex at 1. rewrite ln_mult by (try apply bpow_gt_0; lra). f_equal. rewrite (bpow_exp radix2). apply ln_exp.
Qed.

(* ---- the lists ---- *)

Definition look (l : list (Z * Z)) (i : nat) : R := IZR (fst (nth i l (0, 0)%Z)) * b2 (snd (nth i l (0, 0)%Z)).
Lemma mu_pair (l : list (Z * Z)) (i : nat) (g : Z) : (g <= snd (nth i l (0, 0)%Z))%Z -> mu g (look l i).
Proof. intro H. apply (mu_down (snd (nth i l (0, 0)%Z))); [exact H |]. exists (fst (nth i l (0, 0)%Z)). reflexivity.
Qed.
Lemma lists (i : nat) (m : R) : (i <= 22)%nat -> 181 / 256 <= m <= 181 / 128 ->
  Rabs (m * 32 - IZR (Z.of_nat i + 23)) <= / 2 ->
  mu (-9) (look lg_c i) /\ mu (-45) (look lg_th i) /\ mu (-110) (look lg_tl i) /\
  1 / 2 <= look lg_c i <= 3 / 2 /\ Rabs (look lg_th i) <= 35 / 100 /\ Rabs (look lg_tl i) <= b2 (-46) /\
  Rabs (look lg_th i + look lg_tl i + ln (look lg_c i)) <= b2 (-97) /\
  Rabs (m * look lg_c i - 1) <= 217 / 10000.
Proof.
  intros Hi Hm H. pose proof (LogSums.ln_lists i Hi : Rabs (look lg_th i + look lg_tl i + ln (look lg_c i)) <= b2
    (-97)) as N.
  cut (mu (-9) (look lg_c i) /\ mu (-45) (look lg_th i) /\ mu (-110) (look lg_tl i) /\
    1 / 2 <= look lg_c i <= 3 / 2 /\ Rabs (look lg_th i) <= 35 / 100 /\ Rabs (look lg_tl i) <= b2 (-46) /\
    Rabs (m * look lg_c i - 1) <= 217 / 10000).
  { intros (Q1 & Q2 & Q3 & Q4 & Q5 & Q6 & Q7). exact (conj Q1 (conj Q2 (conj Q3 (conj Q4 (conj Q5 (conj Q6 (conj N
    Q7))))))). }
  clear N. apply Rabs_le_inv in H.
  do 23 (destruct i as [| i];
    [ split; [apply mu_pair; cbn; lia | split; [apply mu_pair; cbn; lia | split; [apply mu_pair; cbn; lia |]]];
      unfold look; cbn [nth lg_c lg_th lg_tl fst snd];
        cbn [Z.of_nat Pos.of_succ_nat Pos.succ Z.add Pos.add Pos.add_carry] in H;
      pw; split; [lra | split; [apply Rabs_le; lra | split; apply Rabs_le; lra]] |]).
  lia.
Qed.

(* ---- the two parts ---- *)

Definition LH : R := IZR 12193974156573 * b2 (-44).
Definition LL : R := IZR (-18462030399885) * b2 (-93).
Definition whole (v : R) : R := RN64 (RN64 (v + IZR 3 * b2 51) - IZR 3 * b2 51).
Definition second (e r : R) (i : nat) : R :=
  RN64 (RN64 (RN64 (r * r) * horner model_steps lg_q r) + RN64 (RN64 (e * LL) + look lg_tl i)).
Lemma parts_shape (x : R) : lg_parts model_steps x =
  let n := lg_find model_steps x in let m := RN64 (x * (IZR 1 * b2 (149 - Z.of_nat (idx n)))) in
  let e := RN64 (n - IZR 149 * b2 0) in let j := RN64 (whole (RN64 (m * (IZR 32 * b2 0))) - IZR 23 * b2 0) in
  let r := RN64 (RN64 (m * look lg_c (idx j)) - IZR 1 * b2 0) in
  (RN64 (RN64 (RN64 (e * LH) + look lg_th (idx j)) + r), second e r (idx j)).
Proof. reflexivity. Qed.

Lemma parts_ok (x : R) : pos32 x -> exists (e : Z) (i : nat) (m : R), let r := m * look lg_c i - 1 in
  lg_parts model_steps x = (IZR e * LH + look lg_th i + r, second (IZR e) r i) /\
  (-149 <= e <= 128)%Z /\ (i <= 22)%nat /\ 181 / 256 <= m <= 181 / 128 /\
  Rabs (m * 32 - IZR (Z.of_nat i + 23)) <= / 2 /\ mu (-33) r /\ ln x = IZR e * ln 2 + ln m /\
  format64 (IZR e * LH + look lg_th i + r).
Proof.
  intro Hx. destruct (find_ok x Hx) as (n & En & Hn & Tn). destruct (m_ok x n Hx Hn Tn) as (Em & Rm & Mm & Nn & Lx).
  set (m := x * b2 (149 - n)) in *. rewrite parts_shape, En. cbv zeta. rewrite idx_ok by lia. rewrite Em, !times_one.
  rewrite <- minus_IZR, (same (IZR (n - 149))) by (apply whole_fmt; lia).
  assert (M32 : mu (-24) (m * 32)) by (change (-24)%Z with (-24 + 0)%Z; apply mu_mult; [exact Mm | exists 32%Z;
    cbn [bpow]; ring]).
  rewrite (same (m * 32)) by (apply (mu_64 (-24)); [lia | exact M32 | apply Rabs_le;
    change (-24 + 53)%Z with 29%Z; pw; lra]).
  destruct (whole_ok (m * 32) ltac:(apply Rabs_le; lra)) as (N & EN & DN). unfold whole. rewrite EN.
  apply Rabs_le_inv in DN. assert (HN : (23 <= N <= 45)%Z).
  { split; [assert (22 < N)%Z; [| lia] | assert (N < 46)%Z; [| lia]]; apply lt_IZR; lra. }
  rewrite <- minus_IZR, (same (IZR (N - 23))) by (apply whole_fmt; lia).
  set (i := idx (IZR (N - 23))). assert (Ei : Z.of_nat i = (N - 23)%Z) by (apply idx_ok; lia).
  assert (Hi : (i <= 22)%nat) by lia. assert (Dm : Rabs (m * 32 - IZR (Z.of_nat i + 23)) <= / 2).
  { rewrite Ei. replace (N - 23 + 23)%Z with N by lia. apply Rabs_le. lra. }
  destruct (lists i m Hi ltac:(lra) Dm) as (C1 & C2 & C3 & C4 & C5 & C6 & C7 & C8).
  set (c := look lg_c i) in *. apply Rabs_le_inv in C8. apply Rabs_le_inv in C5.
  assert (R1 : mu (-33) (m * c)) by (exact (mu_mult (-24) (-9) m c Mm C1)).
  rewrite (same (m * c)) by (apply (mu_64 (-33)); [lia | exact R1 | apply Rabs_le; change (-33 + 53)%Z with 20%Z; pw;
    lra]).
  assert (R2 : mu (-33) (m * c - 1)) by (apply mu_minus; [exact R1 | exists 8589934592%Z; pw; lra]).
  rewrite (same (m * c - 1)) by (apply (mu_64 (-33)); [lia | exact R2 | apply Rabs_le; change (-33 + 53)%Z with 20%Z;
    pw; lra]).
  set (e := (n - 149)%Z) in *. assert (He : (-149 <= e <= 128)%Z) by lia.
  assert (Be : -149 <= IZR e <= 128) by (split; apply IZR_le; lia).
  assert (A1 : mu (-44) (IZR e * LH)).
  { change (-44)%Z with (0 + -44)%Z.
    apply mu_mult; [exists e; cbn [bpow]; ring | exists 12193974156573%Z; reflexivity]. }
  assert (V1 : -104 <= IZR e * LH <= 89) by (unfold LH; pw; lra).
  assert (A2 : mu (-45) (IZR e * LH + look lg_th i)) by (apply mu_plus; [apply (mu_down (-44));
    [lia | exact A1] | exact C2]).
  assert (A3 : mu (-45) (IZR e * LH + look lg_th i + (m * c - 1))).
  { apply mu_plus; [exact A2 | apply (mu_down (-33)); [lia | exact R2]]. }
  assert (F3 : format64 (IZR e * LH + look lg_th i + (m * c - 1))).
  { apply (mu_64 (-45)); [lia | exact A3 | apply Rabs_le; change (-45 + 53)%Z with 8%Z; pw; lra]. }
  rewrite (same (IZR e * LH)) by (apply (mu_64 (-44)); [lia | exact A1 | apply Rabs_le; change (-44 + 53)%Z with 9%Z;
    pw; lra]).
  rewrite (same (IZR e * LH + look lg_th i)) by
    (apply (mu_64 (-45)); [lia | exact A2 | apply Rabs_le; change (-45 + 53)%Z with 8%Z; pw; lra]).
  exists e, i, m. cbv zeta. fold c. rewrite (same _ F3).
  split; [reflexivity | split; [exact He | split; [exact Hi | split; [lra | split; [exact Dm |
    split; [exact R2 | split; [exact Lx | exact F3]]]]]]].
Qed.

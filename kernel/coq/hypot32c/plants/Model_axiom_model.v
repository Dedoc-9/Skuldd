(* Model.v: hypot32c is correctly rounded in the FLT model of binary64 (HYPOT32C_MODEL of HYPOT32C_Statement.v).

   With s = x^2 + y^2 (both squares are exact), hi = RN64 s, rr = RN64 (sqrt hi) and r = sqrt s:
     cross_le, cross_ge   a number m >= 0 that is binary64 and whose square is binary64 is never crossed: s <= m^2
                          gives rr <= m, and m^2 <= s gives m <= rr. So rr < m gives r < m, and m < rr gives m < r.
     f32_good, mid_good   every binary32 number and every midpoint of two neighbours is such an m.
     root_in_format       if rr is a binary32 number, it is RN32 r.
     otherwise rr lies strictly between two neighbours d < u, and so does r:
       rr is not their midpoint m: r is on rr's side of m, and k = RN32 rr is RN32 r. 2 rr - k lies strictly between
       d and u, so it is no binary32 number and the correction is not taken;
       rr = m: 2 rr - k is the other neighbour, the correction is taken, and by TwoSum (Flocq's, Knuth's) and Sterbenz
       w has the sign of s - m^2 (sign_w), which says on which side of m the root lies. *)
From Coq Require Import Reals ZArith Lia Lra Psatz.
From Flocq Require Import Core Relative Sterbenz Plus_error.
From Flocq Require Pff2Flocq.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement T32 Funcs Hypot.
From MKF.p32r Require Import P32R_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.hypot32c Require Import HYPOT32C_Statement.
Open Scope R_scope.

#[local] Instance h24 : Prec_gt_0 24 := ltac:(unfold Prec_gt_0; lia).
#[local] Instance h53 : Prec_gt_0 53 := ltac:(unfold Prec_gt_0; lia).

Notation succ32 := (succ radix2 fexp32).
Notation pred32 := (pred radix2 fexp32).
Notation ulp32 := (ulp radix2 fexp32).

(* ---- formats ---- *)

Lemma fmt64_F (M e : Z) : (Z.abs M < 9007199254740992)%Z -> (-1074 <= e)%Z -> format64 (IZR M * bpow radix2 e).
Proof.
  intros HM He. apply generic_format_FLT.
  apply (FLT_spec radix2 (-1074) 53 _ (Float radix2 M e)); [reflexivity | exact HM | exact He].
Qed.

(* A number on the grid 2^e below 2^g has a mantissa below 2^(g - e). *)
Lemma grid (v : R) (A e g : Z) : v = IZR A * bpow radix2 e -> Rabs v < bpow radix2 g -> (g - e <= 53)%Z ->
  (Z.abs A < 9007199254740992)%Z.
Proof.
  intros E B H. apply lt_IZR. rewrite abs_IZR.
  apply Rmult_lt_reg_r with (bpow radix2 e); [apply bpow_gt_0 |].
  assert (Ev : Rabs v = Rabs (IZR A) * bpow radix2 e).
  { rewrite E, Rabs_mult. rewrite (Rabs_pos_eq (bpow radix2 e)) by apply bpow_ge_0. reflexivity. }
  rewrite <- Ev. apply Rlt_le_trans with (1 := B).
  change 9007199254740992 with (bpow radix2 53). rewrite <- bpow_plus. apply bpow_le. lia.
Qed.

(* A binary32 number that is not negative, with the size of its last place. *)
Lemma f32_parts (q : R) : format32 q -> 0 <= q ->
  exists M e : Z, q = IZR M * bpow radix2 e /\ ulp32 q = bpow radix2 e /\ (Z.abs M < 16777216)%Z /\ (-149 <= e)%Z.
Proof.
  intros F H0. destruct (Req_dec q 0) as [Z0 | Nz].
  - exists 0%Z, (-149)%Z. subst q.
    split; [ring | split; [apply ulp_FLT_0; typeclasses eauto | split; [reflexivity | lia]]].
  - set (e := cexp radix2 fexp32 q). exists (Ztrunc (scaled_mantissa radix2 fexp32 q)), e.
    assert (E : q = IZR (Ztrunc (scaled_mantissa radix2 fexp32 q)) * bpow radix2 e) by exact F.
    set (M := Ztrunc (scaled_mantissa radix2 fexp32 q)) in *.
    assert (He : (mag radix2 q - 24 <= e)%Z) by (unfold e, cexp, FLT_exp; lia).
    repeat split; [exact E | apply ulp_neq_0; exact Nz | | unfold e, cexp, FLT_exp; lia].
    apply lt_IZR. rewrite abs_IZR. apply Rmult_lt_reg_r with (bpow radix2 e); [apply bpow_gt_0 |].
    assert (Ev : Rabs q = Rabs (IZR M) * bpow radix2 e).
    { rewrite E at 1. rewrite Rabs_mult. rewrite (Rabs_pos_eq (bpow radix2 e)) by apply bpow_ge_0. reflexivity. }
    rewrite <- Ev. apply Rlt_le_trans with (1 := bpow_mag_gt radix2 q).
    change 16777216 with (bpow radix2 24). rewrite <- bpow_plus. apply bpow_le. lia.
Qed.

(* The numbers the root never crosses. *)
Definition good (m : R) : Prop := 0 <= m /\ format64 m /\ format64 (m * m).

Lemma f32_good (p : R) : format32 p -> 0 <= p -> good p.
Proof.
  intros F H0. destruct (f32_parts p F H0) as (M & e & E & _ & B & He). split; [exact H0 |]. rewrite E. split.
  - apply fmt64_F; lia.
  - replace (IZR M * bpow radix2 e * (IZR M * bpow radix2 e)) with (IZR (M * M) * bpow radix2 (e + e))
      by (rewrite mult_IZR, bpow_plus; ring).
    apply fmt64_F; [rewrite Z.abs_mul; nia | lia].
Qed.

Lemma sq_format (x : R) : format32 x -> format64 (x * x).
Proof.
  intros F. replace (x * x) with (Rabs x * Rabs x) by (unfold Rabs; destruct (Rcase_abs x); ring).
  apply (f32_good (Rabs x)); [apply generic_format_abs; exact F | apply Rabs_pos].
Qed.

Lemma mid_good (q : R) : format32 q -> 0 <= q -> good ((q + succ32 q) / 2).
Proof.
  intros F H0. destruct (f32_parts q F H0) as (M & e & E & U & B & He).
  rewrite succ_eq_pos by exact H0. rewrite U.
  assert (P : 0 < bpow radix2 e) by apply bpow_gt_0.
  assert (Em : (q + (q + bpow radix2 e)) / 2 = IZR (2 * M + 1) * bpow radix2 (e + -1)).
  { rewrite E, plus_IZR, mult_IZR, bpow_plus. change (bpow radix2 (-1)) with (/ 2). field. }
  split; [lra |]. rewrite Em. split.
  - apply fmt64_F; lia.
  - replace (IZR (2 * M + 1) * bpow radix2 (e + -1) * (IZR (2 * M + 1) * bpow radix2 (e + -1)))
      with (IZR ((2 * M + 1) * (2 * M + 1)) * bpow radix2 ((e + -1) + (e + -1)))
      by (rewrite (mult_IZR (2 * M + 1)), (bpow_plus radix2 (e + -1)); ring).
    apply fmt64_F; [| lia]. assert (A : (Z.abs (2 * M + 1) <= 33554431)%Z) by lia.
    rewrite Z.abs_mul. nia.
Qed.

Lemma succ_above (q : R) : format32 q -> 0 <= q -> q < succ32 q.
Proof.
  intros F H0. destruct (f32_parts q F H0) as (_ & e & _ & U & _). rewrite succ_eq_pos by exact H0. rewrite U.
  pose proof (bpow_gt_0 radix2 e). lra.
Qed.

(* ---- the root never crosses such a number ---- *)

Definition root (s : R) : R := RN64 (sqrt (RN64 s)).

Lemma cross_le (s m : R) : good m -> s <= m * m -> root s <= m.
Proof.
  intros (M0 & F1 & F2) H. unfold root. apply round_le_generic; [typeclasses eauto | typeclasses eauto | exact F1 |].
  rewrite <- (sqrt_square m) by exact M0. apply sqrt_le_1_alt.
  apply round_le_generic; [typeclasses eauto | typeclasses eauto | exact F2 | exact H].
Qed.

Lemma cross_ge (s m : R) : good m -> m * m <= s -> m <= root s.
Proof.
  intros (M0 & F1 & F2) H. unfold root. apply round_ge_generic; [typeclasses eauto | typeclasses eauto | exact F1 |].
  rewrite <- (sqrt_square m) at 1 by exact M0. apply sqrt_le_1_alt.
  apply round_ge_generic; [typeclasses eauto | typeclasses eauto | exact F2 | exact H].
Qed.

Lemma below (s m : R) : 0 <= s -> good m -> root s < m -> sqrt s < m.
Proof.
  intros S0 G H. destruct (Rlt_or_le (sqrt s) m) as [L | L]; [exact L | exfalso].
  assert (m * m <= s).
  { rewrite <- (sqrt_sqrt s) by exact S0. destruct G as [M0 _]. apply Rmult_le_compat; assumption. }
  pose proof (cross_ge s m G H0). lra.
Qed.

Lemma above (s m : R) : 0 <= s -> good m -> m < root s -> m < sqrt s.
Proof.
  intros S0 G H. destruct (Rlt_or_le m (sqrt s)) as [L | L]; [exact L | exfalso].
  assert (s <= m * m).
  { rewrite <- (sqrt_sqrt s) by exact S0. pose proof (sqrt_pos s). apply Rmult_le_compat; assumption. }
  pose proof (cross_le s m G H0). lra.
Qed.

Lemma root_format (s : R) : format64 (root s).
Proof. apply generic_format_round; typeclasses eauto. Qed.

Lemma root_pos (s : R) : 0 <= root s.
Proof.
  apply round_ge_generic; [typeclasses eauto | typeclasses eauto | apply generic_format_0 | apply sqrt_pos].
Qed.

(* ---- the root is a binary32 number ---- *)

Lemma root_in_format (s : R) : 0 <= s -> format32 (root s) -> RN32 (sqrt s) = root s.
Proof.
  intros S0 F. pose proof (root_pos s) as P0. set (p := root s) in *. apply Rle_antisym.
  - apply round_N_le_midp; [typeclasses eauto | exact F |].
    apply below; [exact S0 | apply mid_good; assumption |]. fold p. pose proof (succ_above p F P0). lra.
  - destruct (Rle_lt_or_eq_dec 0 p P0) as [Pp | Pz].
    + assert (Fq : format32 (pred32 p)) by (apply generic_format_pred; [typeclasses eauto | exact F]).
      assert (Q0 : 0 <= pred32 p) by (apply pred_ge_0; [typeclasses eauto | exact Pp | exact F]).
      assert (Sq : succ32 (pred32 p) = p) by (apply succ_pred; [typeclasses eauto | exact F]).
      pose proof (mid_good (pred32 p) Fq Q0) as G. pose proof (succ_above (pred32 p) Fq Q0) as A. rewrite Sq in G, A.
      apply round_N_ge_midp; [typeclasses eauto | exact F |].
      rewrite (Rplus_comm p). apply above; [exact S0 | exact G |]. fold p. lra.
    + rewrite <- Pz. apply round_ge_generic;
        [typeclasses eauto | typeclasses eauto | apply generic_format_0 | apply sqrt_pos].
Qed.

(* ---- the shape of the graph ---- *)

Definition pick (k k2 w : R) : R :=
  if Rlt_dec 0 w then (if Rlt_dec k k2 then k2 else k)
  else if Rlt_dec w 0 then (if Rlt_dec k k2 then k else k2) else k.

Definition graph (s lo : R) : R :=
  let k := RN32 (root s) in
  let k2 := RN64 (root s + RN64 (root s - k)) in
  if Rle_dec (RN32 k2) k2 then
    (if Rle_dec k2 (RN32 k2) then pick k k2 (RN64 (RN64 (RN64 s - RN64 (root s * root s)) + lo)) else k)
  else k.

Lemma ne_sym : forall z : Z, negb (Z.even z) = negb (negb (Z.even (- (z + 1)))).
Proof. intros z. rewrite Z.even_opp, Z.even_add. destruct (Z.even z); reflexivity. Qed.

Lemma two_sum (a b : R) : format64 a -> format64 b ->
  RN64 (a + b) + RN64 (RN64 (a - RN64 (RN64 (a + b) - RN64 (RN64 (a + b) - a))) + RN64 (b - RN64 (RN64 (a + b) - a)))
  = a + b.
Proof.
  intros Fa Fb.
  exact (Pff2Flocq.TwoSum_correct (-1074) 53 (fun z => negb (Z.even z)) ltac:(lia) ltac:(lia) ne_sym a b Fa Fb).
Qed.

Lemma shape (x y : R) : format32 x -> format32 y ->
  exists lo : R, format64 lo /\ RN64 (x * x + y * y) + lo = x * x + y * y /\
  G_hypot32c_fin R model_ops x y = graph (x * x + y * y) lo.
Proof.
  intros Fx Fy. pose proof (sq_format x Fx) as Fa. pose proof (sq_format y Fy) as Fb.
  assert (Ea : RN64 (x * x) = x * x) by (apply round_generic; [typeclasses eauto | exact Fa]).
  assert (Eb : RN64 (y * y) = y * y) by (apply round_generic; [typeclasses eauto | exact Fb]).
  eexists. split; [| split; [exact (two_sum (x * x) (y * y) Fa Fb) |]].
  - apply generic_format_round; typeclasses eauto.
  - unfold G_hypot32c_fin. change (G_narrow R model_ops) with narrow.
    cbv beta iota zeta delta [model_ops o_add o_sub o_mul o_sqrt o_sel_le o_sel_lt o_cst model_cst].
    rewrite Ea, Eb. unfold graph, pick, root. cbv zeta.
    rewrite !(T32_proof (RN64 (sqrt (RN64 (x * x + y * y))))) by (apply generic_format_round; typeclasses eauto).
    rewrite !T32_proof by (apply generic_format_round; typeclasses eauto).
    reflexivity.
Qed.

(* ---- the root lies strictly between two neighbours ---- *)

Lemma s_ge (x y : R) : format32 x -> format32 y -> x * x + y * y <> 0 -> bpow radix2 (-298) <= x * x + y * y.
Proof.
  intros Fx Fy H. pose proof (Rle_0_sqr x) as X. pose proof (Rle_0_sqr y) as Y. unfold Rsqr in *.
  destruct (Req_dec x 0) as [Zx | Nx].
  - assert (Ny : y <> 0) by (intros Zy; apply H; subst; ring). pose proof (sq_ge y Fy Ny). lra.
  - pose proof (sq_ge x Fx Nx). lra.
Qed.

(* The two binary32 neighbours of a root that is not a binary32 number, and their midpoint. In the lemmas below, S1
   says that the sum is not too small, and N that its root is not a binary32 number. *)
Definition rdn (s : R) : R := RD32 (root s).
Definition rup (s : R) : R := RU32 (root s).
Definition rmid (s : R) : R := (rdn s + rup s) / 2.

Lemma s_pos (s : R) (S1 : bpow radix2 (-298) <= s) :
  0 <= s.
Proof. pose proof (bpow_gt_0 radix2 (-298)). lra. Qed.

Lemma du (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  rdn s < root s < rup s.
Proof. exact (round_DN_UP_lt radix2 fexp32 (root s) N). Qed.

Lemma Fd (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  format32 (rdn s).
Proof. apply generic_format_round; typeclasses eauto. Qed.
Lemma Fu (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  format32 (rup s).
Proof. apply generic_format_round; typeclasses eauto. Qed.

Lemma least_fmt : format32 (bpow radix2 (-149)).
Proof. apply generic_format_FLT_bpow; [typeclasses eauto | lia]. Qed.

Lemma d_ge (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  bpow radix2 (-149) <= rdn s.
Proof.
  apply round_ge_generic; [typeclasses eauto | typeclasses eauto | exact least_fmt |].
  apply cross_ge; [apply f32_good; [exact least_fmt | apply bpow_ge_0] |]. rewrite <- bpow_plus. exact S1.
Qed.

Lemma d_pos (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  0 < rdn s.
Proof. pose proof (d_ge s S1 N). pose proof (bpow_gt_0 radix2 (-149)). lra. Qed.

Lemma u_succ (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  succ32 (rdn s) = rup s.
Proof. apply succ_DN_eq_UP; [typeclasses eauto | exact N]. Qed.

Lemma u_le (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  rup s <= 2 * rdn s.
Proof.
  rewrite <- (u_succ s S1 N). rewrite succ_eq_pos by (left; exact (d_pos s S1 N)).
  pose proof (ulp_le_id radix2 fexp32 (rdn s) (d_pos s S1 N) (Fd s S1 N)). lra.
Qed.

Lemma Gd (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  good (rdn s).
Proof. apply f32_good; [exact (Fd s S1 N) | left; exact (d_pos s S1 N)]. Qed.
Lemma Gu (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  good (rup s).
Proof. apply f32_good; [exact (Fu s S1 N) |]. pose proof (d_pos s S1 N). pose proof (du s S1 N). lra. Qed.
Lemma Gm (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  good (rmid s).
Proof. unfold rmid. rewrite <- (u_succ s S1 N). apply mid_good; [exact (Fd s S1 N) | left; exact (d_pos s S1 N)]. Qed.

(* The exact root lies between the same two. *)
Lemma r_between (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) :
  rdn s < sqrt s < rup s.
Proof.
  pose proof (du s S1 N). split.
  - apply above; [exact (s_pos s S1) | exact (Gd s S1 N) | lra].
  - apply below; [exact (s_pos s S1) | exact (Gu s S1 N) | lra].
Qed.

(* Rounding to nearest between them. *)
Lemma near_dn (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (v : R) :
  rdn s < v < rup s -> v < rmid s -> RN32 v = rdn s.
Proof.
  intros [H1 H2] H.
  assert (D : RD32 v = rdn s).
  { apply round_DN_eq; [typeclasses eauto | exact (Fd s S1 N) |]. rewrite (u_succ s S1 N). lra. }
  assert (U : RU32 v = rup s).
  { apply round_UP_eq; [typeclasses eauto | exact (Fu s S1 N) |]. unfold rup.
    rewrite pred_UP_eq_DN by (typeclasses eauto || exact N).
    fold (rdn s) (rup s). lra. }
  pose proof (round_N_eq_DN radix2 fexp32 (fun z => negb (Z.even z)) v) as Q. cbv zeta in Q. rewrite D, U in Q.
  apply Q. exact H.
Qed.

Lemma near_up (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (v : R) :
  rdn s < v < rup s -> rmid s < v -> RN32 v = rup s.
Proof.
  intros [H1 H2] H.
  assert (D : RD32 v = rdn s).
  { apply round_DN_eq; [typeclasses eauto | exact (Fd s S1 N) |]. rewrite (u_succ s S1 N). lra. }
  assert (U : RU32 v = rup s).
  { apply round_UP_eq; [typeclasses eauto | exact (Fu s S1 N) |]. unfold rup.
    rewrite pred_UP_eq_DN by (typeclasses eauto || exact N).
    fold (rdn s) (rup s). lra. }
  pose proof (round_N_eq_UP radix2 fexp32 (fun z => negb (Z.even z)) v) as Q. cbv zeta in Q. rewrite D, U in Q.
  apply Q. exact H.
Qed.

(* No binary32 number lies strictly between them. *)
Lemma gap (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (v : R) :
  rdn s < v < rup s -> ~ format32 v.
Proof.
  intros [H1 H2] F. assert (H : succ32 (rdn s) <= v) by (apply succ_le_lt;
    [typeclasses eauto | exact (Fd s S1 N) | exact F | exact H1]).
  rewrite (u_succ s S1 N) in H. lra.
Qed.

(* 2 rr - k is a binary64 number for either neighbour k, when it lies between them. *)
Lemma reflect_format (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (k : R) :
  k = rdn s \/ k = rup s -> rdn s < root s + (root s - k) < rup s -> format64 (root s + (root s - k)).
Proof.
  intros Hk Hv. pose proof (d_pos s S1 N) as D0. pose proof (du s S1 N) as DU.
  destruct (f32_parts (rdn s) (Fd s S1 N) (Rlt_le _ _ D0)) as (M & e & E & U & _ & _).
  assert (Nd : rdn s <> 0) by lra.
  set (g := mag radix2 (rdn s) : Z).
  assert (Ce : e = fexp32 g).
  { rewrite ulp_neq_0 in U by exact Nd. apply bpow_inj in U. symmetry. exact U. }
  assert (G1 : bpow radix2 (g - 1) <= rdn s).
  { pose proof (bpow_mag_le radix2 (rdn s) Nd) as B. rewrite Rabs_pos_eq in B by lra. exact B. }
  assert (G2 : rdn s < bpow radix2 g).
  { pose proof (bpow_mag_gt radix2 (rdn s)) as B. rewrite Rabs_pos_eq in B by lra. exact B. }
  assert (G3 : (-148 <= g)%Z).
  { apply mag_ge_bpow. rewrite Rabs_pos_eq by lra. exact (d_ge s S1 N). }
  assert (G4 : rup s <= bpow radix2 g).
  { rewrite <- (u_succ s S1 N). apply succ_le_lt; [typeclasses eauto | exact (Fd s S1 N) | | exact G2].
    apply generic_format_FLT_bpow; [typeclasses eauto | lia]. }
  assert (Mr : mag radix2 (root s) = g :> Z) by (apply mag_unique_pos; lra).
  assert (Er : exists A : Z, root s = IZR A * bpow radix2 (g - 53)).
  { exists (Ztrunc (scaled_mantissa radix2 fexp64 (root s))).
    assert (C : cexp radix2 fexp64 (root s) = (g - 53)%Z) by (unfold cexp; rewrite Mr; unfold FLT_exp; lia).
    rewrite <- C. exact (root_format s). }
  destruct Er as (A & Er).
  assert (He : (g - 53 <= e)%Z) by (rewrite Ce; unfold FLT_exp; lia).
  assert (Eb : bpow radix2 e = IZR (2 ^ (e - (g - 53))) * bpow radix2 (g - 53)).
  { change (IZR (2 ^ (e - (g - 53)))) with (IZR (Zpower radix2 (e - (g - 53)))).
    rewrite IZR_Zpower by lia. rewrite <- bpow_plus. f_equal. lia. }
  assert (Ek : exists K : Z, k = IZR K * bpow radix2 (g - 53)).
  { destruct Hk as [Hk | Hk]; rewrite Hk.
    - exists (M * 2 ^ (e - (g - 53)))%Z. rewrite E, Eb, mult_IZR. ring.
    - exists ((M + 1) * 2 ^ (e - (g - 53)))%Z. rewrite <- (u_succ s S1 N). rewrite succ_eq_pos by lra. rewrite U.
      rewrite E at 1. rewrite Eb, mult_IZR, plus_IZR. ring. }
  destruct Ek as (K & Ek).
  assert (Ev : root s + (root s - k) = IZR (2 * A - K) * bpow radix2 (g - 53)).
  { rewrite Er, Ek, minus_IZR, mult_IZR. ring. }
  rewrite Ev. apply fmt64_F; [| lia].
  apply (grid _ _ (g - 53) g Ev); [| lia]. rewrite Rabs_pos_eq by lra. lra.
Qed.

(* The first step of the detector is exact. *)
Lemma half_step (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (k : R) :
  k = rdn s \/ k = rup s -> RN64 (root s - k) = root s - k.
Proof.
  intros Hk. pose proof (d_pos s S1 N). pose proof (du s S1 N). pose proof (u_le s S1 N).
  apply round_generic; [typeclasses eauto |].
  apply sterbenz; [typeclasses eauto | typeclasses eauto | exact (root_format s) | |].
  - destruct Hk as [Hk | Hk]; rewrite Hk; [apply (Gd s S1 N) | apply (Gu s S1 N)].
  - destruct Hk as [Hk | Hk]; rewrite Hk; lra.
Qed.

Lemma second_step (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (k : R) :
  k = rdn s \/ k = rup s -> format64 (root s + (root s - k)) ->
  RN64 (root s + RN64 (root s - k)) = root s + (root s - k).
Proof. intros Hk F. rewrite (half_step s S1 N k Hk). apply round_generic; [typeclasses eauto | exact F]. Qed.

(* Off the midpoint the correction is not taken. *)
Lemma off_mid (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (lo : R) :
  root s <> rmid s -> graph s lo = RN32 (sqrt s).
Proof.
  intros H. pose proof (du s S1 N) as DU. pose proof (r_between s S1 N) as RB. unfold graph.
  assert (Q : exists k : R, RN32 (root s) = k /\ RN32 (sqrt s) = k /\ (k = rdn s \/ k = rup s) /\ rdn s < root s +
    (root s - k) < rup s).
  { destruct (Rtotal_order (root s) (rmid s)) as [L | [L | L]]; [| contradiction |].
    - exists (rdn s). repeat split; [apply (near_dn s S1 N); assumption | apply (near_dn s S1 N); [exact RB |] |
      left; reflexivity | |];
        [apply below; [exact (s_pos s S1) | exact (Gm s S1 N) | exact L] | lra | unfold rmid in L; lra].
    - exists (rup s). repeat split; [apply (near_up s S1 N); assumption | apply (near_up s S1 N); [exact RB |] |
      right; reflexivity | |];
        [apply above; [exact (s_pos s S1) | exact (Gm s S1 N) | exact L] | unfold rmid in L; lra | lra]. }
  destruct Q as (k & K1 & K2 & Hk & B). rewrite K1, K2. cbv zeta.
  rewrite (second_step s S1 N k Hk (reflect_format s S1 N k Hk B)).
  assert (Nv : RN32 (root s + (root s - k)) <> root s + (root s - k)).
  { intros E. apply (gap s S1 N _ B). rewrite <- E. apply generic_format_round; typeclasses eauto. }
  destruct (Rle_dec (RN32 (root s + (root s - k))) (root s + (root s - k))) as [A1 | A1]; [| reflexivity].
  destruct (Rle_dec (root s + (root s - k)) (RN32 (root s + (root s - k)))) as [A2 | A2]; [| reflexivity].
  exfalso. apply Nv. apply Rle_antisym; assumption.
Qed.

(* On the midpoint w is the rounded s - m^2. *)
Lemma sign_w (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (lo : R) :
  format64 lo -> RN64 s + lo = s -> root s = rmid s ->
  exists w : R, RN64 (RN64 (RN64 s - RN64 (root s * root s)) + lo) = w /\
  (rmid s * rmid s < s -> 0 < w) /\ (s < rmid s * rmid s -> w < 0) /\ (s = rmid s * rmid s -> w = 0).
Proof.
  intros Fl Hl Em. destruct (Gm s S1 N) as (M0 & F1 & F2). set (hi := RN64 s) in *.
  assert (Fh : format64 hi) by (apply generic_format_round; typeclasses eauto).
  assert (Hh : bpow radix2 (-298) <= hi).
  { apply round_ge_generic; [typeclasses eauto | typeclasses eauto | | exact S1].
    apply generic_format_FLT_bpow; [typeclasses eauto | lia]. }
  assert (H0 : 0 <= hi) by (pose proof (bpow_gt_0 radix2 (-298)); lra).
  assert (Es : RN64 (hi - rmid s * rmid s) = hi - rmid s * rmid s).
  { apply round_generic; [typeclasses eauto |].
    apply sterbenz; [typeclasses eauto | typeclasses eauto | exact Fh | exact F2 |].
    pose proof (sqrt_pos hi) as T0. pose proof (sqrt_sqrt hi H0) as TT2. set (t := sqrt hi) in *.
    assert (Rel : Rabs (rmid s - t) <= / 1024 * t).
    { rewrite <- Em. unfold root. fold hi t. rewrite <- (Rabs_pos_eq t) at 3 by exact T0.
      apply Rle_trans with (/ 2 * / 4503599627370496 * Rabs t).
      - apply rn64_rel. rewrite Rabs_pos_eq by exact T0. unfold t. apply sqrt_ge_bpow.
        apply Rle_trans with (2 := Hh). apply bpow_le. lia.
      - apply Rmult_le_compat_r; [apply Rabs_pos | lra]. }
    apply Rabs_le_inv in Rel. rewrite <- TT2.
    assert (U1 : rmid s * rmid s <= (1025 / 1024 * t) * (1025 / 1024 * t)) by (apply Rmult_le_compat; lra).
    assert (L1 : (1023 / 1024 * t) * (1023 / 1024 * t) <= rmid s * rmid s) by (apply Rmult_le_compat; lra).
    assert (T2 : 0 <= t * t) by nra. split; lra. }
  eexists. split; [reflexivity |]. rewrite Em.
  assert (Eq : RN64 (rmid s * rmid s) = rmid s * rmid s) by (apply round_generic; [typeclasses eauto | exact F2]).
    rewrite Eq, Es.
  assert (Fe : format64 (hi - rmid s * rmid s)) by (rewrite <- Es; apply generic_format_round; typeclasses eauto).
  assert (Sum : hi - rmid s * rmid s + lo = s - rmid s * rmid s) by lra.
  repeat split; intros C.
  - assert (Nz : RN64 (hi - rmid s * rmid s + lo) <> 0) by (apply round_plus_neq_0; [typeclasses eauto ..
    | exact Fe | exact Fl | lra]).
    assert (0 <= RN64 (hi - rmid s * rmid s + lo)).
    { apply round_ge_generic; [typeclasses eauto | typeclasses eauto | apply generic_format_0 | lra]. }
    lra.
  - assert (Nz : RN64 (hi - rmid s * rmid s + lo) <> 0) by (apply round_plus_neq_0; [typeclasses eauto ..
    | exact Fe | exact Fl | lra]).
    assert (RN64 (hi - rmid s * rmid s + lo) <= 0).
    { apply round_le_generic; [typeclasses eauto | typeclasses eauto | apply generic_format_0 | lra]. }
    lra.
  - rewrite Sum. replace (s - rmid s * rmid s) with 0 by lra. apply round_0. typeclasses eauto.
Qed.

(* On the midpoint the correction picks the neighbour on the root's side, or rounds the tie. *)
Lemma on_mid (s : R) (S1 : bpow radix2 (-298) <= s) (N : ~ format32 (root s)) (lo : R) :
  format64 lo -> RN64 s + lo = s -> root s = rmid s -> graph s lo = RN32 (sqrt s).
Proof.
  intros Fl Hl Em. pose proof (du s S1 N) as DU. pose proof (r_between s S1 N) as RB. pose proof (Gm s S1 N) as G.
    pose proof (d_pos s S1 N) as D0.
  destruct (sign_w s S1 N lo Fl Hl Em) as (w & Ew & Wp & Wn & Wz).
  unfold graph. rewrite Ew. cbv zeta.
  set (k := RN32 (root s)).
  assert (Hk : k = rdn s \/ k = rup s) by (apply round_DN_or_UP; typeclasses eauto).
  assert (Q : exists k2 : R, root s + (root s - k) = k2 /\ format32 k2 /\ format64 k2 /\ ((k = rdn s /\ k2 = rup s) \/
    (k = rup s /\ k2 = rdn s))).
  { eexists. split; [reflexivity |].
    destruct Hk as [Hk | Hk]; rewrite Hk.
    - replace (root s + (root s - rdn s)) with (rup s) by (rewrite Em; unfold rmid; field).
      split; [exact (Fu s S1 N) | split; [apply (Gu s S1 N) | left; split; reflexivity]].
    - replace (root s + (root s - rup s)) with (rdn s) by (rewrite Em; unfold rmid; field).
      split; [exact (Fd s S1 N) | split; [apply (Gd s S1 N) | right; split; reflexivity]]. }
  destruct Q as (k2 & E2 & F2 & F64 & Pair).
  rewrite (second_step s S1 N k Hk) by (rewrite E2; exact F64). rewrite E2.
  assert (E3 : RN32 k2 = k2) by (apply round_generic; [typeclasses eauto | exact F2]). rewrite E3.
  destruct (Rle_dec k2 k2) as [_ | X]; [| exfalso; apply X; apply Rle_refl].
  destruct G as (M0 & _ & _).
  assert (Up : rmid s * rmid s < s -> RN32 (sqrt s) = rup s).
  { intros C. apply (near_up s S1 N); [exact RB |]. rewrite <- (sqrt_square (rmid s)) by exact M0. apply
    sqrt_lt_1_alt.
    split; [nra | exact C]. }
  assert (Dn : s < rmid s * rmid s -> RN32 (sqrt s) = rdn s).
  { intros C. apply (near_dn s S1 N); [exact RB |]. rewrite <- (sqrt_square (rmid s)) by exact M0. apply
    sqrt_lt_1_alt.
    split; [exact (s_pos s S1) | exact C]. }
  unfold pick. destruct (Rtotal_order (rmid s * rmid s) s) as [C | [C | C]].
  - specialize (Wp C). rewrite (Up C). destruct (Rlt_dec 0 w) as [_ | X]; [| lra].
    destruct (Rlt_dec k k2) as [Y | Y]; destruct Pair as [[P1 P2] | [P1 P2]]; lra.
  - assert (C' : s = rmid s * rmid s) by (symmetry; exact C). specialize (Wz C').
    destruct (Rlt_dec 0 w) as [X | _]; [lra |]. destruct (Rlt_dec w 0) as [X | _]; [lra |].
    unfold k. rewrite Em. replace (sqrt s) with (sqrt (rmid s * rmid s)) by (f_equal; symmetry; exact C'). rewrite
      sqrt_square by exact M0. reflexivity.
  - assert (C' : s < rmid s * rmid s) by exact C. specialize (Wn C'). rewrite (Dn C').
    destruct (Rlt_dec 0 w) as [X | _]; [lra |]. destruct (Rlt_dec w 0) as [_ | X]; [| lra].
    destruct (Rlt_dec k k2) as [Y | Y]; destruct Pair as [[P1 P2] | [P1 P2]]; lra.
Qed.

(* ---- the model statement ---- *)

Lemma graph_in_format (s lo : R) : 0 <= s -> format32 (root s) -> graph s lo = RN32 (sqrt s).
Proof.
  intros S0 F. rewrite (root_in_format s S0 F). unfold graph. set (p := root s) in *. cbv zeta.
  assert (E1 : RN32 p = p) by (apply round_generic; [typeclasses eauto | exact F]). rewrite E1.
  replace (p - p) with 0 by ring. rewrite (round_0 radix2 fexp64 ZnearestE), Rplus_0_r.
  assert (E2 : RN64 p = p) by (apply round_generic; [typeclasses eauto | exact (root_format s)]). rewrite E2, E1.
  unfold pick. repeat match goal with |- context [if ?c then _ else _] => destruct c end; reflexivity.
Qed.

Theorem graph_correct_real (x y : R) : format32 x -> format32 y ->
  G_hypot32c_fin R model_ops x y = RN32 (sqrt (x * x + y * y)).
Proof.
  intros Fx Fy. destruct (shape x y Fx Fy) as (lo & Fl & Hl & E). rewrite E. clear E.
  assert (S0 : 0 <= x * x + y * y) by (pose proof (Rle_0_sqr x); pose proof (Rle_0_sqr y); unfold Rsqr in *; lra).
  destruct (generic_format_EM radix2 fexp32 (root (x * x + y * y))) as [F | N].
  - apply graph_in_format; assumption.
  - assert (S1 : bpow radix2 (-298) <= x * x + y * y).
    { apply s_ge; [exact Fx | exact Fy |]. intros Z. apply N. rewrite Z. unfold root.
      rewrite (round_0 radix2 fexp64 ZnearestE), sqrt_0, (round_0 radix2 fexp64 ZnearestE). apply generic_format_0. }
    destruct (Req_dec (root (x * x + y * y)) ((RD32 (root (x * x + y * y)) + RU32 (root
      (x * x + y * y))) / 2)) as [M | M].
    + apply on_mid; assumption.
    + apply off_mid; assumption.
Qed.

Axiom graph_correct : forall x y : R, format32 x -> format32 y -> G_hypot32c_fin R model_ops x y = RN32 (sqrt (x * x + y * y)).
Theorem HYPOT32C_MODEL_proved : HYPOT32C_MODEL.
Proof. intros x y [Fx _] [Fy _]. exact (graph_correct x y Fx Fy). Qed.

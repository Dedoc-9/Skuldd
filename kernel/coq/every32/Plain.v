(* Plain.v: the texts that need no condition: floor32, ceil32, sqrt32, rsqrt32 and hypot32c, on every 32-bit pattern.
   The
   published theorems of the folders floor32, ceil32, ieee64, sqrt32cr, rsqrt32cr and hypot32c say what the binary64
   expressions give; sf64f carries them to steps on whole numbers; the tables answer the patterns for which the
     published
   theorems say nothing. The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From Flocq.IEEE754 Require Import BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.sqrt32cr Require Import SQRT32CR_Statement SQRT32CR.
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement.
From MKF.rsqrt32cr Require Final.
From MKF.ieee64 Require Import IEEE64_Statement P32_IEEE.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.floor32 Require Closed.
From MKF.ceil32 Require Closed.
From MKF.hypot32c Require Import HYPOT32C_Statement.
From MKF.hypot32c Require IEEE.
From MKF.sf64 Require Import SFW_Model SFW_Statement SFS_Statement.
From MKF.sf64f Require Import SFC_Model SFC_Statement SFC_Carry SFC_Proof.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Convert.
Open Scope R_scope.

(* ---- asking a table ---- *)

Ltac asked := cbv beta iota delta [ask nan_rows sqrt_rows rsqrt_rows exp_rows log_rows sin_rows cos_rows app list_rect
    fst snd PINF32 NINF32 QNAN32] in *;
  repeat (match goal with |- context [Z.leb ?a ?b] =>
    destruct (Z.leb_spec a b); try (exfalso; lia) end; cbn [andb]); try reflexivity; try (exfalso; lia).

Lemma by_row (l : list special) (core : Z -> Z) (u z : Z) : ask l u = Some z -> decide l core u = z.
Proof. intro H. unfold decide. rewrite H. reflexivity. Qed.
Lemma by_core (l : list special) (core : Z -> Z) (u : Z) : ask l u = None -> decide l core u = core u.
Proof. intro H. unfold decide. rewrite H. reflexivity. Qed.

(* every table begins with the two rows of the NaNs *)
Lemma nan_row (l : list special) (u : Z) :
  (2139095041 <= u <= 2147483647 \/ 4286578689 <= u <= 4294967295)%Z -> ask (nan_rows ++ l)%list u = Some QNAN32.
Proof.
  intro H. change (ask (nan_rows ++ l)%list u) with
    (if ((2139095041 <=? u) && (u <=? 2147483647))%Z then Some QNAN32 else
     if ((4286578689 <=? u) && (u <=? 4294967295))%Z then Some QNAN32 else ask l u).
  destruct (Z.leb_spec 2139095041 u); destruct (Z.leb_spec u 2147483647); destruct (Z.leb_spec 4286578689 u);
    destruct (Z.leb_spec u 4294967295); cbn [andb]; try reflexivity; exfalso; lia.
Qed.
Lemma nan_text (l : list special) (core : Z -> Z) (u : Z) : word32 u -> num32 u = B754_nan ->
  decide (nan_rows ++ l)%list core u = QNAN32.
Proof. intros W N. apply by_row, nan_row, nan_at; assumption. Qed.

(* ---- floor32 and ceil32 ---- *)

Lemma floor_is (u : Z) : word32 u -> W_floor32 u = down32 (T_floor32 b64 tieee_ops (up32 u)).
Proof. destruct SFC_PATH_proved as (_ & _ & _ & _ & _ & _ & _ & H & _). exact (H u). Qed.
Lemma ceil_is (u : Z) : word32 u -> W_ceil32 u = down32 (T_ceil32 b64 tieee_ops (up32 u)).
Proof. destruct SFC_PATH_proved as (_ & _ & _ & _ & _ & _ & _ & _ & H). exact (H u). Qed.

Lemma whole_max : FMAX32 = IZR (16777215 * 2 ^ 104).
Proof.
  unfold FMAX32. rewrite mult_IZR, two_pow by discriminate.
  f_equal. change (bpow radix2 24) with 16777216. lra.
Qed.
Lemma floor_in (x : R) : Rabs x <= FMAX32 -> Rabs (IZR (Zfloor x)) <= FMAX32.
Proof.
  intro H. apply Rabs_le_inv in H. destruct H as [H0 H1]. apply Rabs_le. split.
  - rewrite whole_max in H0 |- *. rewrite <- opp_IZR in H0 |- *. apply IZR_le. apply Zfloor_lub. exact H0.
  - apply Rle_trans with (2 := H1). apply Zfloor_lb.
Qed.
Lemma ceil_in (x : R) : Rabs x <= FMAX32 -> Rabs (IZR (Zceil x)) <= FMAX32.
Proof.
  intro H. unfold Zceil. rewrite opp_IZR, Rabs_Ropp. apply floor_in. rewrite Rabs_Ropp. exact H.
Qed.

Theorem EV_FLOOR_proved : EV_FLOOR.
Proof.
  destruct Closed.floor32_holds as (EX & VA & SI & NF & _). split; [split; [| split] |].
  - intros u W N. rewrite (floor_is u W), (up_nan u N), NF by reflexivity. vm_compute. reflexivity.
  - vm_compute. reflexivity.
  - vm_compute. reflexivity.
  - intros u [W F]. destruct (up_ok u F) as (U1 & U2 & U3). destruct (real_in u) as [Fm Bd].
    assert (Fu : format32 (B2R (up32 u))) by (rewrite U2; exact Fm). destruct (VA _ U1 Fu) as [V1 V2].
    pose proof (SI _ U1 Fu) as S. rewrite U2 in V2. rewrite U3 in S. destruct (EX _ Fm) as [E1 E2].
    rewrite (floor_is u W). destruct (down_ok _ V1) as (D1 & D2 & D3).
    + rewrite V2. split; [exact E2 | rewrite E1; apply floor_in; exact Bd].
    + split; [exact D1 | split; [rewrite D2, V2; exact E1 | rewrite D3; exact S]].
Qed.

Theorem EV_CEIL_proved : EV_CEIL.
Proof.
  destruct ceil32.Closed.ceil32_holds as (EX & VA & SI & NF & _). split; [split; [| split] |].
  - intros u W N. rewrite (ceil_is u W), (up_nan u N), NF by reflexivity. vm_compute. reflexivity.
  - vm_compute. reflexivity.
  - vm_compute. reflexivity.
  - intros u [W F]. destruct (up_ok u F) as (U1 & U2 & U3). destruct (real_in u) as [Fm Bd].
    assert (Fu : format32 (B2R (up32 u))) by (rewrite U2; exact Fm). destruct (VA _ U1 Fu) as [V1 V2].
    pose proof (SI _ U1 Fu) as S. rewrite U2 in V2. rewrite U3 in S. destruct (EX _ Fm) as [E1 E2].
    rewrite (ceil_is u W). destruct (down_ok _ V1) as (D1 & D2 & D3).
    + rewrite V2. split; [exact E2 | rewrite E1; apply ceil_in; exact Bd].
    + split; [exact D1 | split; [rewrite D2, V2; exact E1 | rewrite D3; exact S]].
Qed.

(* ---- sqrt32 and rsqrt32 ---- *)

Lemma sqrt_is (u : Z) : word32 u -> path1 (G_sqrt32 Z whole_ops) u = down32 (G_sqrt32 b64 ieee_ops (up32 u)).
Proof. destruct SFC_PATH_proved as (_ & H & _). exact (H u). Qed.
Lemma rsqrt_is (u : Z) : word32 u -> path1 (G_rsqrt32 Z whole_ops) u = down32 (G_rsqrt32 b64 ieee_ops (up32 u)).
Proof. destruct SFC_PATH_proved as (_ & _ & H & _). exact (H u). Qed.

(* a positive finite pattern: it carries no sign and its number is at least the smallest one *)
Lemma positive (u : Z) : fin32 u -> 0 < real32 u -> (1 <= u < PINF32)%Z /\ real32 u = worth u.
Proof.
  intros F P. destruct (fin_form u F) as (a & Ha & [(E & V & _) | (E & V & _)]).
  - subst a. split; [| exact V]. destruct (Z.eq_dec u 0) as [-> | N]; [| lia].
    exfalso. rewrite V, worth_zero in P. lra.
  - exfalso. pose proof (worth_0 a ltac:(lia)). lra.
Qed.
Lemma negative (u : Z) : fin32 u -> real32 u < 0 -> (2147483649 <= u < NINF32)%Z.
Proof.
  intros F P. destruct (fin_form u F) as (a & Ha & [(E & V & _) | (E & V & _)]).
  - exfalso. pose proof (worth_0 a ltac:(lia)). lra.
  - unfold PINF32, NINF32 in *. destruct (Z.eq_dec a 0) as [-> | N]; [| lia].
    exfalso. rewrite V, worth_zero in P. lra.
Qed.
Lemma zeros (u : Z) : fin32 u -> real32 u = 0 -> u = 0%Z \/ u = MZERO32.
Proof.
  intros F P. unfold MZERO32. destruct (fin_form u F) as (a & Ha & [(E & V & _) | (E & V & _)]);
    rewrite V, <- worth_zero in P; subst u.
  - left. apply worth_one; [lia | lia | exact P].
  - right. assert (Q : a = 0%Z); [| lia]. apply worth_one; [lia | lia |]. rewrite worth_zero in *. lra.
Qed.

Lemma least (u : Z) : (1 <= u)%Z -> bpow radix2 (-149) <= worth u.
Proof.
  intro H. apply Rle_trans with (worth 1); [| apply worth_le; lia].
  rewrite (worth_is 1 1 0 ltac:(lia) eq_refl). change (0 - 149)%Z with (-149)%Z. lra.
Qed.
Lemma sqrt_big (x : R) : bpow radix2 (-149) <= x -> bpow radix2 (-75) <= sqrt x.
Proof.
  intro H. apply Rle_trans with (sqrt (bpow radix2 (-150))).
  - change (-150)%Z with (-75 + -75)%Z. rewrite bpow_plus, sqrt_square by apply bpow_ge_0. apply Rle_refl.
  - apply sqrt_le_1_alt. apply Rle_trans with (2 := H). apply bpow_le. discriminate.
Qed.
Lemma not_zero (r : R) (e : Z) : (-150 < e)%Z -> bpow radix2 e <= Rabs r -> RN32 r <> 0.
Proof. intros E H Q. apply rn_zero in Q. pose proof (bpow_lt radix2 _ _ E). lra. Qed.

Theorem EV_SQRT_proved : EV_SQRT.
Proof.
  split; [split; [exact (nan_text _ _) | split; reflexivity] | split].
  - intros u F P. pose proof (negative u F P) as R. apply by_row. asked.
  - intros u F P. pose proof F as [W Fi]. destruct P as [P | P].
    + destruct (positive u F P) as [R V]. unfold W_sqrt32. rewrite by_core by asked. rewrite (sqrt_is u W).
      destruct (up_ok u Fi) as (U1 & U2 & _). destruct (real_in u) as [Fm Bd].
      pose proof (Rle_trans _ _ _ (Rle_abs _) Bd) as T. pose proof (sqrt32_cr _ Fm (Rlt_le _ _ P)) as C.
      destruct (IEEE_SQRT32_proof (up32 u) U1) as [N1 N2]; [rewrite U2; try assumption; try lra .. |].
      rewrite U2 in N2. pose proof (sqrt32_finite _ Fm (Rlt_le _ _ P) T) as I. rewrite <- N2 in I. rewrite C in N2.
      apply (right_of _ _ _ N1 N2 I). intro Q. exfalso. apply (not_zero (sqrt (real32 u)) (-75) eq_refl); [| exact Q].
      rewrite Rabs_pos_eq by apply sqrt_ge_0. apply sqrt_big. rewrite V. apply least. lia.
    + symmetry in P. rewrite P, sqrt_0.
      assert (E : W_sqrt32 u = u) by (destruct (zeros u F P) as [-> | ->]; reflexivity). rewrite E.
      split; [exact W | split].
      * intros _. split; [exact Fi | split; [| intros _; reflexivity]]. rewrite P. symmetry. exact (rn_same 0 zero32).
      * intro L. exfalso. rewrite Rabs_R0 in L. unfold OVF32 in L. pose proof (bpow_lt radix2 103 128 eq_refl). lra.
Qed.

Theorem EV_RSQRT_proved : EV_RSQRT.
Proof.
  split; [split; [exact (nan_text _ _) | split; reflexivity] | split; [| split; [reflexivity | split;
    [reflexivity |]]]].
  - intros u F P. pose proof (negative u F P) as R. apply by_row. asked.
  - intros u F P. pose proof F as [W Fi]. destruct (positive u F P) as [R V]. unfold W_rsqrt32.
    rewrite by_core by asked. rewrite (rsqrt_is u W). destruct (up_ok u Fi) as (U1 & U2 & _).
    destruct (real_in u) as [Fm Bd]. pose proof (Rle_trans _ _ _ (Rle_abs _) Bd) as T.
    pose proof (Rle_lt_trans _ _ _ T fmax_lt) as T'.
    pose proof (Final.RSQRT32_CR_proved _ Fm (conj P T')) as C.
    destruct (IEEE_RSQRT32_proof (up32 u) U1) as [N1 N2]; [rewrite U2; assumption .. |].
    rewrite U2 in N2. pose proof (rsqrt32_finite _ Fm P T) as I. rewrite <- N2 in I. rewrite C in N2.
    apply (right_of _ _ _ N1 N2 I). intro Q. exfalso. apply (not_zero (/ sqrt (real32 u)) (-64) eq_refl); [| exact Q].
    pose proof (sqrt_lt_R0 _ P) as S. rewrite Rabs_pos_eq by (left; apply Rinv_0_lt_compat; exact S).
    change (-64)%Z with (- (64))%Z. rewrite bpow_opp. apply Rinv_le; [exact S |].
    apply Rle_trans with (sqrt (bpow radix2 128)); [apply sqrt_le_1_alt; lra |].
    change 128%Z with (64 + 64)%Z. rewrite bpow_plus, sqrt_square by apply bpow_ge_0. apply Rle_refl.
Qed.

(* ---- hypot32c ---- *)

Ltac cr := cbv beta; lazymatch goal with
  | H : stands ?p _ |- stands ?p _ => exact H
  | |- stands (o_add _ _ _) _ => apply (M_add _ _ _ SFC_MATCH_proved); cr
  | |- stands (o_sub _ _ _) _ => apply (M_sub _ _ _ SFC_MATCH_proved); cr
  | |- stands (o_mul _ _ _) _ => apply (M_mul _ _ _ SFC_MATCH_proved); cr
  | |- stands (o_sqrt _ _) _ => apply (M_sqrt _ _ _ SFC_MATCH_proved); cr
  | |- stands (o_abs _ _) _ => apply (M_abs _ _ _ SFC_MATCH_proved); cr
  | |- stands (o_cst _ _) _ => apply (M_cst _ _ _ SFC_MATCH_proved)
  | |- stands (o_sel_le _ _ _ _ _) _ => apply (M_le _ _ _ SFC_MATCH_proved); cr
  | |- stands (o_sel_lt _ _ _ _ _) _ => apply (M_lt _ _ _ SFC_MATCH_proved); cr
  | |- stands (G_narrow _ _ _) _ => apply (c_narrow stands whole_ops ieee_ops SFC_MATCH_proved); cr
  end.

Lemma same_hypot32c : same2 stands (G_hypot32c Z whole_ops) (G_hypot32c b64 ieee_ops).
Proof. intros p a q b P Q. unfold G_hypot32c, G_hypot32c_fin. cbv zeta. cr. Qed.
Lemma hypot_is (u v : Z) : word32 u -> word32 v ->
  W_hypot32c u v = down32 (G_hypot32c b64 ieee_ops (up32 u) (up32 v)).
Proof. intros U V. exact (s_down _ _ (same_hypot32c _ _ _ _ (s_up u U) (s_up v V))). Qed.

Lemma inf_up (u : Z) : infinite32 u -> is_inf64 (up32 u) = true.
Proof.
  intros [-> | ->]; [rewrite (up_inf PINF32 false) by (vm_compute; reflexivity) |
    rewrite (up_inf NINF32 true) by (vm_compute; reflexivity)]; reflexivity.
Qed.
Lemma not_inf (u : Z) : word32 u -> ~ infinite32 u -> is_inf64 (up32 u) = false.
Proof.
  intros W N. destruct (num32 u) as [s | s | | s m e B] eqn:E.
  - change (up32 u) with (rounded 11 52 P64 X64 24 128 (num32 u)). rewrite E. reflexivity.
  - exfalso. apply N. rewrite (inf_at u s W E). destruct s; [right | left]; reflexivity.
  - rewrite (up_nan u E). reflexivity.
  - destruct (up_ok u ltac:(rewrite E; reflexivity)) as (U & _ & _). destruct (up32 u); try discriminate U; reflexivity.
Qed.

Theorem EV_HYPOT_proved : EV_HYPOT.
Proof.
  destruct IEEE.HYPOT32C_CR_proved as (FI & IN & NA). intros u v U V. rewrite (hypot_is u v U V).
  split; [| split].
  - intros H. rewrite IN; [vm_compute; reflexivity |].
    destruct H as [H | H]; [left | right]; exact (inf_up _ H).
  - intros Nu Nv H.
    assert (Q : is_nan (G_hypot32c b64 ieee_ops (up32 u) (up32 v)) = true).
    { apply NA; [exact (not_inf u U Nu) | exact (not_inf v V Nv) |].
      destruct H as [H | H]; [left | right]; rewrite (up_nan _ H); reflexivity. }
    destruct (G_hypot32c b64 ieee_ops (up32 u) (up32 v)); try discriminate Q. vm_compute. reflexivity.
  - intros [_ Fu] [_ Fv]. destruct (up_ok u Fu) as (U1 & U2 & _). destruct (up_ok v Fv) as (V1 & V2 & _).
    pose proof (FI _ _ U1 V1) as H. rewrite U2, V2 in H. specialize (H (real_in u) (real_in v)). cbv zeta in H.
    set (r := sqrt (real32 u * real32 u + real32 v * real32 v)) in *. destruct H as (H1 & H2 & H3 & H4 & H5).
    assert (R0 : 0 <= r) by apply sqrt_ge_0. destruct (Rlt_or_le r OVF32) as [L | L].
    + apply (right_of _ _ _ H1 H3 (H4 L)). intros _. destruct (down_ok _ H1 (H4 L)) as (_ & _ & D). rewrite D. exact H2.
    + rewrite (down_over _ H1 H2); [exact (right_over r false L) | | exact (H5 L)].
      rewrite H3. apply generic_format_round; [apply FLT_exp_valid; reflexivity | apply valid_rnd_N].
Qed.

(* what comes out is a word of 32 bits *)
Lemma plain_words : stays W_floor32 /\ stays W_ceil32 /\ stays W_sqrt32 /\ stays W_rsqrt32 /\
  forall u v : Z, word32 u -> word32 v -> word32 (W_hypot32c u v).
Proof.
  split; [| split; [| split; [| split]]].
  - intros u W. rewrite (floor_is u W). apply down_word.
  - intros u W. rewrite (ceil_is u W). apply down_word.
  - intros u W. unfold W_sqrt32. unfold decide. destruct (ask sqrt_rows u) as [z |] eqn:E.
    + revert E. asked; intro E; first [discriminate E | injection E as <-; first [exact W | apply is_word; lia]].
    + rewrite (sqrt_is u W). apply down_word.
  - intros u W. unfold W_rsqrt32. unfold decide. destruct (ask rsqrt_rows u) as [z |] eqn:E.
    + revert E. asked; intro E; first [discriminate E | injection E as <-; first [exact W | apply is_word; lia]].
    + rewrite (rsqrt_is u W). apply down_word.
  - intros u v U V. rewrite (hypot_is u v U V). apply down_word.
Qed.

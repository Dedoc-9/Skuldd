(* IEEE.v: hypot32c is correctly rounded on the IEEE layer (HYPOT32C_CR of HYPOT32C_Statement.v: finite inputs with the
   overflow clause, infinities, NaN).

   at_ b v e: the binary64 value b is finite, its real number is v, and |v| <= 2^e.
   Each operation of ieee_ops takes such
   values to such a value of the model's operation (at_add ... at_sel_lt), with a bound that is far too large and still
   far below 2^1024; so every value of the graph is finite and is the model's, those of the branches not taken included
   (fin_at). The model's theorem (Model.v) then gives the value.
   The sign of a zero result: the result is 0 only when
   both inputs are zeros, and those four cases are computed. Infinities and NaN are decided by the graph's own
   comparisons, which compute on them. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs P32_Statement T32 Funcs.
From MKF.p32r Require Import P32R_Statement Range.
From MKF.ieee64 Require Import IEEE64_Statement Ops.
From MKF.hypot32c Require Import HYPOT32C_Statement Model.
Open Scope R_scope.

#[local] Instance j24 : Prec_gt_0 24 := ltac:(unfold Prec_gt_0; lia).
#[local] Instance j53 : Prec_gt_0 53 := prec64_gt_0.

(* ---- every value of the graph is finite and is the model's ---- *)

Definition at_ (b : b64) (v : R) (e : Z) : Prop := is_finite b = true /\ B2R b = v /\ Rabs v <= bpow radix2 e.

Lemma at_up (b : b64) (v : R) (e f : Z) : at_ b v e -> (e <= f)%Z -> at_ b v f.
Proof. intros (F & V & B) H. repeat split; trivial. apply Rle_trans with (1 := B). apply bpow_le. exact H. Qed.

(* The largest constant is KK = 2^29 + 1. *)
Lemma at_cst (c : gconst) : at_ (o_cst ieee_ops c) (o_cst model_ops c) 30.
Proof.
  split; [exact (cst_fin c) | split; [exact (cst_val c) |]].
  assert (T : forall v : R, -1073741824 <= v <= 1073741824 -> Rabs v <= bpow radix2 30)
    by (intros v H; apply Rabs_le; exact H).
  apply T. destruct c; cbv [o_cst model_ops model_cst]; try lra; unfold KK, MM, TT, HH; bnum; lra.
Qed.

Lemma at_add (a b : b64) (u v : R) (e : Z) : at_ a u e -> at_ b v e -> (0 <= e <= 900)%Z ->
  at_ (o_add ieee_ops a b) (o_add model_ops u v) (e + 1).
Proof.
  intros (Fa & Va & Ba) (Fb & Vb & Bb) E.
  assert (S : Rabs (u + v) <= bpow radix2 (e + 1)).
  { rewrite bpow_plus. change (bpow radix2 1) with 2. apply Rle_trans with (1 := Rabs_triang u v). lra. }
  destruct (op_add_at a b u v Fa Fb Va Vb) as [F V]; [apply (rn64_lt_emax _ (e + 1)); [lia | exact S] |].
  repeat split; [exact F | exact V |]. apply (rn64_abs_le (u + v) (e + 1)); [lia | exact S].
Qed.

Lemma at_sub (a b : b64) (u v : R) (e : Z) : at_ a u e -> at_ b v e -> (0 <= e <= 900)%Z ->
  at_ (o_sub ieee_ops a b) (o_sub model_ops u v) (e + 1).
Proof.
  intros (Fa & Va & Ba) (Fb & Vb & Bb) E.
  assert (S : Rabs (u - v) <= bpow radix2 (e + 1)).
  { rewrite bpow_plus. change (bpow radix2 1) with 2. apply Rle_trans with (1 := Rabs_triang u (- v)).
    rewrite Rabs_Ropp. lra. }
  destruct (op_sub_at a b u v Fa Fb Va Vb) as [F V]; [apply (rn64_lt_emax _ (e + 1)); [lia | exact S] |].
  repeat split; [exact F | exact V |]. apply (rn64_abs_le (u - v) (e + 1)); [lia | exact S].
Qed.

Lemma at_sel_le (a b : b64) (u v : R) (e : Z) : at_ a u e -> at_ b v e ->
  forall (c d : b64) (w z : R) (f : Z), at_ c w f -> at_ d z f ->
  at_ (o_sel_le ieee_ops a b c d) (o_sel_le model_ops u v w z) f.
Proof.
  intros (Fa & Va & _) (Fb & Vb & _) c d w z f C D.
  rewrite (op_sel_le_at a b c d u v Fa Fb Va Vb). cbv [o_sel_le model_ops]. destruct (Rle_dec u v); assumption.
Qed.

Lemma at_sel_lt (a b : b64) (u v : R) (e : Z) : at_ a u e -> at_ b v e ->
  forall (c d : b64) (w z : R) (f : Z), at_ c w f -> at_ d z f ->
  at_ (o_sel_lt ieee_ops a b c d) (o_sel_lt model_ops u v w z) f.
Proof.
  intros (Fa & Va & _) (Fb & Vb & _) c d w z f C D.
  rewrite (op_sel_lt_at a b c d u v Fa Fb Va Vb). cbv [o_sel_lt model_ops]. destruct (Rlt_dec u v); assumption.
Qed.

Lemma at_mul (a b : b64) (u v : R) (e f : Z) : at_ a u e -> at_ b v f -> (0 <= e <= 500)%Z -> (0 <= f <= 500)%Z ->
  at_ (o_mul ieee_ops a b) (o_mul model_ops u v) (e + f).
Proof.
  intros (Fa & Va & Ba) (Fb & Vb & Bb) He Hf.
  assert (S : Rabs (u * v) <= bpow radix2 (e + f)).
  { rewrite bpow_plus, Rabs_mult. apply Rmult_le_compat; [apply Rabs_pos | apply Rabs_pos | exact Ba | exact Bb]. }
  destruct (op_mul_at a b u v Fa Fb Va Vb) as [F V]; [apply (rn64_lt_emax _ (e + f)); [lia | exact S] |].
  repeat split; [exact F | exact V |]. apply (rn64_abs_le (u * v) (e + f)); [lia | exact S].
Qed.

Lemma at_sqrt (a : b64) (u : R) (e : Z) : at_ a u e -> 0 <= u -> (0 <= e <= 500)%Z ->
  at_ (o_sqrt ieee_ops a) (o_sqrt model_ops u) e.
Proof.
  intros (Fa & Va & Ba) U0 He. destruct (op_sqrt_at a u Fa Va U0) as [F V].
  repeat split; [exact F | exact V |]. apply (rn64_abs_le (sqrt u) e); [lia |].
  rewrite Rabs_pos_eq by apply sqrt_pos. rewrite Rabs_pos_eq in Ba by exact U0.
  rewrite <- (sqrt_square (bpow radix2 e)) by apply bpow_ge_0. apply sqrt_le_1_alt.
  apply Rle_trans with (1 := Ba). rewrite <- bpow_plus. apply bpow_le. lia.
Qed.

Lemma at_abs (a : b64) (u : R) (e : Z) : at_ a u e -> at_ (o_abs ieee_ops a) (o_abs model_ops u) e.
Proof.
  intros (Fa & Va & Ba). repeat split.
  - rewrite op_abs_fin. exact Fa.
  - rewrite op_abs_val, Va. reflexivity.
  - cbv [o_abs model_ops]. rewrite Rabs_Rabsolu. exact Ba.
Qed.

Lemma at_narrow (a : b64) (u : R) (e : Z) : at_ a u e -> (30 <= e <= 400)%Z ->
  at_ (G_narrow b64 ieee_ops a) (G_narrow R model_ops u) (e + 32).
Proof.
  intros A He. unfold G_narrow.
  assert (C : forall c, at_ (o_cst ieee_ops c) (o_cst model_ops c) e) by (intros c; apply (at_up _ _ 30);
    [apply at_cst | lia]).
  pose proof (at_abs a u e A) as Ab.
  pose proof (at_mul _ _ _ _ 30 e (at_cst C_KK) A ltac:(lia) ltac:(lia)) as P.
  assert (A' : at_ a u (30 + e)) by (apply (at_up _ _ e); [exact A | lia]).
  pose proof (at_sub _ _ _ _ (30 + e) P A' ltac:(lia)) as Q.
  assert (P' := at_up _ _ _ (30 + e + 1) P ltac:(lia)).
  pose proof (at_sub _ _ _ _ (30 + e + 1) P' Q ltac:(lia)) as S.
  pose proof (at_add _ _ _ _ e A (C C_MM) ltac:(lia)) as V.
  assert (M' := at_up _ _ _ (e + 1) (C C_MM) ltac:(lia)).
  pose proof (at_sub _ _ _ _ (e + 1) V M' ltac:(lia)) as W.
  apply (at_sel_le _ _ _ _ e Ab (C C_HH)).
  - apply (at_up _ _ (e + 30)); [| lia]. apply at_mul; [exact A | apply at_cst | lia | lia].
  - apply (at_sel_lt _ _ _ _ e Ab (C C_TT)).
    + apply (at_up _ _ (e + 1 + 1)); [exact W | lia].
    + apply (at_up _ _ (30 + e + 1 + 1)); [exact S | lia].
Qed.

Lemma at_fin (b1 b2 : b64) (x y : R) : at_ b1 x 128 -> at_ b2 y 128 ->
  at_ (G_hypot32c_fin b64 ieee_ops b1 b2) (G_hypot32c_fin R model_ops x y) 400.
Proof.
  intros X Y. unfold G_hypot32c_fin. cbv zeta.
  pose proof (at_mul _ _ _ _ 128 128 X X ltac:(lia) ltac:(lia)) as XX.
  pose proof (at_mul _ _ _ _ 128 128 Y Y ltac:(lia) ltac:(lia)) as YY.
  set (xb := o_mul ieee_ops b1 b1) in *. set (xr := o_mul model_ops x x) in *.
  set (yb := o_mul ieee_ops b2 b2) in *. set (yr := o_mul model_ops y y) in *.
  pose proof (at_add _ _ _ _ (128 + 128) XX YY ltac:(lia)) as H.
  assert (H0 : 0 <= o_add model_ops xr yr).
  { apply rn64_ge_0. unfold xr, yr. pose proof (rn64_ge_0 (x * x) (Rle_0_sqr x)) as P1.
    pose proof (rn64_ge_0 (y * y) (Rle_0_sqr y)) as P2. cbv [o_mul model_ops]. lra. }
  set (hb := o_add ieee_ops xb yb) in *. set (hr := o_add model_ops xr yr) in *.
  pose proof (at_sqrt _ _ _ H H0 ltac:(lia)) as S.
  set (sb := o_sqrt ieee_ops hb) in *. set (sr := o_sqrt model_ops hr) in *.
  pose proof (at_narrow _ _ _ S ltac:(lia)) as K.
  set (kb := G_narrow b64 ieee_ops sb) in *. set (kr := G_narrow R model_ops sr) in *.
  assert (S1 := at_up _ _ _ 300 S ltac:(lia)). assert (K1 := at_up _ _ _ 300 K ltac:(lia)).
  pose proof (at_sub _ _ _ _ 300 S1 K1 ltac:(lia)) as D.
  assert (S2 := at_up _ _ _ 301 S ltac:(lia)).
  pose proof (at_add _ _ _ _ 301 S2 D ltac:(lia)) as K2.
  set (qb := o_add ieee_ops sb (o_sub ieee_ops sb kb)) in *.
  set (qr := o_add model_ops sr (o_sub model_ops sr kr)) in *.
  pose proof (at_narrow _ _ _ K2 ltac:(lia)) as N.
  set (nb := G_narrow b64 ieee_ops qb) in *. set (nr := G_narrow R model_ops qr) in *.
  assert (H1 := at_up _ _ _ 300 H ltac:(lia)). assert (X1 := at_up _ _ _ 300 XX ltac:(lia)).
  pose proof (at_sub _ _ _ _ 300 H1 X1 ltac:(lia)) as BB.
  set (bb := o_sub ieee_ops hb xb) in *. set (br := o_sub model_ops hr xr) in *.
  assert (H2 := at_up _ _ _ 301 H ltac:(lia)). assert (X2 := at_up _ _ _ 302 XX ltac:(lia)).
  assert (Y2 := at_up _ _ _ 301 YY ltac:(lia)).
  pose proof (at_sub _ _ _ _ 302 X2 (at_sub _ _ _ _ 301 H2 BB ltac:(lia)) ltac:(lia)) as D1.
  pose proof (at_sub _ _ _ _ 301 Y2 BB ltac:(lia)) as D2.
  pose proof (at_add _ _ _ _ 303 D1 (at_up _ _ _ 303 D2 ltac:(lia)) ltac:(lia)) as LO.
  set (lb := o_add ieee_ops (o_sub ieee_ops xb (o_sub ieee_ops hb bb)) (o_sub ieee_ops yb bb)) in *.
  set (lr := o_add model_ops (o_sub model_ops xr (o_sub model_ops hr br)) (o_sub model_ops yr br)) in *.
  pose proof (at_mul _ _ _ _ _ _ S S ltac:(lia) ltac:(lia)) as RR.
  assert (H3 := at_up _ _ _ 514 H ltac:(lia)). assert (R3 := at_up _ _ _ 514 RR ltac:(lia)).
  pose proof (at_sub _ _ _ _ 514 H3 R3 ltac:(lia)) as EE.
  pose proof (at_add _ _ _ _ 515 EE (at_up _ _ _ 515 LO ltac:(lia)) ltac:(lia)) as WW.
  set (wb := o_add ieee_ops (o_sub ieee_ops hb (o_mul ieee_ops sb sb)) lb) in *.
  set (wr := o_add model_ops (o_sub model_ops hr (o_mul model_ops sr sr)) lr) in *.
  assert (KU := at_up _ _ _ 400 K ltac:(lia)). assert (QU := at_up _ _ _ 400 K2 ltac:(lia)).
  assert (NU := at_up _ _ _ 400 N ltac:(lia)). assert (WU := at_up _ _ _ 516 WW ltac:(lia)).
  assert (C0 := at_up _ _ _ 516 (at_cst C_0) ltac:(lia)).
  apply (at_sel_le _ _ _ _ 400 NU QU); [| exact KU].
  apply (at_sel_le _ _ _ _ 400 QU NU); [| exact KU].
  apply (at_sel_lt _ _ _ _ 516 C0 WU); [apply (at_sel_lt _ _ _ _ 400 KU QU); assumption |].
  apply (at_sel_lt _ _ _ _ 516 WU C0); [apply (at_sel_lt _ _ _ _ 400 KU QU); assumption | exact KU].
Qed.

(* ---- finite inputs ---- *)

Lemma times_0 (b : b64) : is_finite b = true ->
  is_finite (o_mul ieee_ops b (o_cst ieee_ops C_0)) = true /\ B2R (o_mul ieee_ops b (o_cst ieee_ops C_0)) = 0.
Proof.
  intros F. destruct (op_mul_at b (o_cst ieee_ops C_0) (B2R b) 0 F (cst_fin C_0) eq_refl (cst_val C_0)) as [G V].
  - rewrite Rmult_0_r, (round_0 radix2 fexp64 ZnearestE), Rabs_R0. apply bpow_gt_0.
  - split; [exact G |]. rewrite V, Rmult_0_r. apply round_0. typeclasses eauto.
Qed.

Lemma keeps (b c d : b64) : is_finite b = true ->
  o_sel_le ieee_ops (o_mul ieee_ops b (o_cst ieee_ops C_0)) (o_cst ieee_ops C_0) c d = c.
Proof.
  intros F. destruct (times_0 b F) as [G V].
  rewrite (op_sel_le_at _ _ c d 0 0 G (cst_fin C_0) V (cst_val C_0)).
  destruct (Rle_dec 0 0) as [_ | X]; [reflexivity | exfalso; apply X; apply Rle_refl].
Qed.

Lemma front (b1 b2 : b64) : is_finite b1 = true -> is_finite b2 = true ->
  G_hypot32c b64 ieee_ops b1 b2 = G_hypot32c_fin b64 ieee_ops b1 b2.
Proof. intros F1 F2. unfold G_hypot32c. cbv zeta. rewrite (keeps b1 _ _ F1), (keeps b2 _ _ F2). reflexivity. Qed.

Lemma at_input (b : b64) : is_finite b = true -> finite32 (B2R b) -> at_ b (B2R b) 128.
Proof. intros F [_ B]. repeat split; [exact F |]. pose proof fmax_lt. lra. Qed.

Lemma is_zero (b : b64) : is_finite b = true -> B2R b = 0 -> exists s : bool, b = B754_zero s.
Proof.
  intros F V. destruct b as [s | s | | s m e H]; try discriminate F; [exists s; reflexivity | exfalso].
  apply eq_0_F2R in V. destruct s; discriminate V.
Qed.

Lemma pos_sign (b : b64) : is_finite b = true -> 0 < B2R b -> Bsign b = false.
Proof.
  intros F V. destruct b as [s | s | | s m e H]; try discriminate F; [exfalso; exact (Rlt_irrefl 0 V) |].
  destruct s; [exfalso | reflexivity]. apply gt_0_F2R in V. discriminate V.
Qed.

Lemma ovf_up : RN32 OVF32 = bpow radix2 128.
Proof. rewrite <- (T32_proof OVF32 ovf_format64). exact narrow_sharp. Qed.

Theorem HYPOT32C_FINITE_proved : HYPOT32C_FINITE.
Proof.
  intros b1 b2 F1 F2 G1 G2. cbv zeta. rewrite (front b1 b2 F1 F2).
  destruct (at_fin b1 b2 _ _ (at_input b1 F1 G1) (at_input b2 F2 G2)) as (Fh & Vh & _).
  destruct G1 as [G1 _]. destruct G2 as [G2 _]. rewrite (graph_correct _ _ G1 G2) in Vh.
  set (s := B2R b1 * B2R b1 + B2R b2 * B2R b2) in *.
  split; [exact Fh | split; [| split; [exact Vh | split]]].
  - destruct (Req_dec s 0) as [Z | N].
    + pose proof (Rle_0_sqr (B2R b1)) as P1. pose proof (Rle_0_sqr (B2R b2)) as P2. unfold Rsqr in P1, P2.
      assert (Z1 : B2R b1 = 0) by (unfold s in Z; nra).
      assert (Z2 : B2R b2 = 0) by (unfold s in Z; nra).
      destruct (is_zero b1 F1 Z1) as [s1 E1]. destruct (is_zero b2 F2 Z2) as [s2 E2]. rewrite E1, E2.
      destruct s1, s2; vm_compute; reflexivity.
    + apply pos_sign; [exact Fh |]. rewrite Vh. apply Rlt_le_trans with (bpow radix2 (-149)); [apply bpow_gt_0 |].
      apply round_ge_generic; [typeclasses eauto | typeclasses eauto | exact least_fmt |].
      rewrite <- (sqrt_square (bpow radix2 (-149))) by apply bpow_ge_0. apply sqrt_le_1_alt.
      rewrite <- bpow_plus. exact (s_ge _ _ G1 G2 N).
  - intros H. rewrite Vh. split; [apply generic_format_round; typeclasses eauto |].
    rewrite Rabs_pos_eq; [apply rn32_below; exact H |].
    apply round_ge_generic; [typeclasses eauto | typeclasses eauto | apply generic_format_0 | apply sqrt_pos].
  - intros H. rewrite Vh, <- ovf_up. apply round_le; [typeclasses eauto | typeclasses eauto | exact H].
Qed.

(* ---- infinities and NaN ---- *)

Theorem HYPOT32C_INF_proved : HYPOT32C_INF.
Proof.
  intros b1 b2 [H | H].
  - destruct b1 as [s | s | | s m e B]; try discriminate H. destruct s; reflexivity.
  - destruct b2 as [t | t | | t n f C]; try discriminate H.
    destruct b1 as [s | s | | s m e B]; destruct t; try (destruct s); reflexivity.
Qed.

Lemma abs_le_abs (b c d : b64) : is_finite b = true -> o_sel_le ieee_ops (o_abs ieee_ops b) (o_abs ieee_ops b) c d = c.
Proof.
  intros F. rewrite (op_sel_le_at _ _ c d (B2R (o_abs ieee_ops b)) (B2R (o_abs ieee_ops b)));
    try reflexivity; try (rewrite op_abs_fin; exact F).
  destruct (Rle_dec _ _) as [_ | X]; [reflexivity | exfalso; apply X; apply Rle_refl].
Qed.

Lemma nan_l (b : b64) : o_add ieee_ops B754_nan b = B754_nan.
Proof. reflexivity. Qed.

Lemma nan_r (b : b64) : is_nan (o_add ieee_ops b B754_nan) = true.
Proof. destruct b; reflexivity. Qed.

Lemma finite_or (b : b64) : is_inf64 b = false -> is_finite b = true \/ b = B754_nan.
Proof. destruct b; intros H; try discriminate H; [left | right | left]; reflexivity. Qed.

Theorem HYPOT32C_NAN_proved : HYPOT32C_NAN.
Proof.
  intros b1 b2 I1 I2 H. destruct (finite_or b1 I1) as [F1 | E1].
  - destruct (finite_or b2 I2) as [F2 | E2].
    + exfalso. destruct H as [H | H]; [destruct b1 | destruct b2]; discriminate.
    + subst b2. unfold G_hypot32c. cbv zeta. rewrite (keeps b1 _ _ F1). exact (nan_r b1).
  - subst b1. destruct (finite_or b2 I2) as [F2 | E2].
    + change (is_nan (o_sel_le ieee_ops (o_abs ieee_ops b2) (o_abs ieee_ops b2)
        (o_sel_le ieee_ops (o_mul ieee_ops b2 (o_cst ieee_ops C_0)) (o_cst ieee_ops C_0) (o_add ieee_ops B754_nan b2)
           (o_abs ieee_ops b2)) (o_add ieee_ops B754_nan b2)) = true).
      rewrite (abs_le_abs b2 _ _ F2), (keeps b2 _ _ F2). reflexivity.
    + subst b2. reflexivity.
Qed.

Theorem HYPOT32C_CR_proved : HYPOT32C_CR.
Proof. exact (conj HYPOT32C_FINITE_proved (conj HYPOT32C_INF_proved HYPOT32C_NAN_proved)). Admitted.

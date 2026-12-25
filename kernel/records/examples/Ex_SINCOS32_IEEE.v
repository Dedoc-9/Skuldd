(* Ex_SINCOS32_IEEE.v: plain examples of what the statement SINCOS32_IEEE says
   (kernel/coq/sincos32i/SINCOS32_IEEE_Statement.v).

   Each fact of EX_SINCOS32_IEEE is about numbers that are written out, and no condition is left in it. Coq derives
   each one from the statement alone: not from its proof, and not by running the binary64 operations. If no input met a
   condition of the statement, or if a part of it said nothing, this file would not compile.

   What it is about. The sine and the cosine of an angle in turns (1 is a full turn), computed with IEEE binary64
   operations: T_sinturn32 b64 tieee_ops and T_costurn32 b64 tieee_ops. The statement says that at every finite binary32
   number they return a finite number, and that its value is the one that a model on real numbers gives (g_sinturn32 and
   g_costurn32, with every step rounded).

   How the facts are derived. The value of the model is worked out in whole numbers in section 3. Only the statement
   carries it over to the binary64 operations. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.cos32 Require Import Graph.
From MKF.sincos32 Require Import Graph.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
Open Scope R_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition plus_zero : b64 := @B754_zero 53 1024 false.                                      (* +0, bits 00000000 *)
Definition minus_zero : b64 := @B754_zero 53 1024 true.                                      (* -0, bits 80000000 *)
Definition smallest : b64 := @B754_finite 53 1024 false 4503599627370496 (-201) eq_refl.
  (* 2^-149, about 1.4E-45, bits 00000001, the smallest above 0 *)
Definition eighth : b64 := @B754_finite 53 1024 false 4503599627370496 (-55) eq_refl.        (* 0.125, bits 3E000000 *)
Definition quarter : b64 := @B754_finite 53 1024 false 4503599627370496 (-54) eq_refl.       (* 0.25, bits 3E800000 *)
Definition minus_quarter : b64 := @B754_finite 53 1024 true 4503599627370496 (-54) eq_refl.  (* -0.25, bits BE800000 *)
Definition half : b64 := @B754_finite 53 1024 false 4503599627370496 (-53) eq_refl.          (* 0.5, bits 3F000000 *)
Definition three_quarters : b64 := @B754_finite 53 1024 false 6755399441055744 (-53) eq_refl.  (* 0.75, bits 3F400000 *)
Definition largest : b64 := @B754_finite 53 1024 false 9007198717870080 75 eq_refl.
  (* (2^24 - 1) * 2^104, about 3.4028235E+38, bits 7F7FFFFF, the largest one *)

(* 2. The facts, part by part of the statement. *)
(* gives r v: the binary64 result r is a finite number (no infinity and no NaN), and its value is v. This says nothing
   about the sign of a zero, because the statement does not. *)
Definition gives (r : b64) (v : R) : Prop := is_finite r = true /\ B2R r = v.

Definition EX_SINCOS32_IEEE : Prop := SINCOS32_IEEE ->
  (* IEEE_SINTURN32, the computed sine: of a quarter turn 1, of a quarter turn backwards -1, of an eighth of a turn
     0.707106769084930419921875 (half of sqrt 2 is 0.70710678...), of half a turn 0, of three quarters -1. *)
  gives (T_sinturn32 b64 tieee_ops quarter) 1 /\
  gives (T_sinturn32 b64 tieee_ops minus_quarter) (-1) /\
  gives (T_sinturn32 b64 tieee_ops eighth) (11863283 / 16777216) /\
  gives (T_sinturn32 b64 tieee_ops half) 0 /\
  gives (T_sinturn32 b64 tieee_ops three_quarters) (-1) /\
  (* The computed sine of both zeros is 0; of the smallest number 6 * 2^-149 (2 pi is 6.28...); of the largest number,
     a whole number of turns, 0. *)
  gives (T_sinturn32 b64 tieee_ops plus_zero) 0 /\
  gives (T_sinturn32 b64 tieee_ops minus_zero) 0 /\
  gives (T_sinturn32 b64 tieee_ops smallest) (6 * bpow radix2 (-149)) /\
  gives (T_sinturn32 b64 tieee_ops largest) 0 /\
  (* IEEE_COSTURN32, the computed cosine at the same inputs. *)
  gives (T_costurn32 b64 tieee_ops plus_zero) 1 /\
  gives (T_costurn32 b64 tieee_ops eighth) (11863283 / 16777216) /\
  gives (T_costurn32 b64 tieee_ops quarter) 0 /\
  gives (T_costurn32 b64 tieee_ops half) (-1) /\
  gives (T_costurn32 b64 tieee_ops smallest) 1 /\
  gives (T_costurn32 b64 tieee_ops largest) 1 /\
  (* IEEE_TCST: the constants of the computation have the values of the model. K_PH is the binary64 number nearest
     to a quarter turn in radians, 1.57079632679489655...; K_210 is 210. *)
  gives (t_cst tieee_ops K_PH) (7074237752028440 / 4503599627370496) /\
  gives (t_cst tieee_ops K_210) 210.

(* 3. What the derivation needs. The model is a chain of roundings; each is worked out here in whole numbers. First:
   rounding a fraction. V (m, e) is the number m * 2^e. near n d is the whole number nearest to n / d, a tie going to
   the even one. rnd n d e is n / d * 2^e rounded to a binary64 number, or None if its exponent was not found. *)
Definition dy : Set := (Z * Z)%type.
Definition V (x : dy) : R := IZR (fst x) * bpow radix2 (snd x).
Definition near (n d : Z) : Z :=
  let q := (n / d)%Z in
  match (2 * (n - q * d) ?= d)%Z with
  | Lt => q
  | Eq => if Z.even q then q else (q + 1)%Z
  | Gt => (q + 1)%Z
  end.
Definition rnd_at (n d e E : Z) : option dy :=
  let N := if (E <=? e)%Z then (n * 2 ^ (e - E))%Z else n in
  let D := if (E <=? e)%Z then d else (d * 2 ^ (E - e))%Z in
  if ((Z.abs N <? 2 ^ 53 * D) && ((2 ^ 52 * D <=? Z.abs N) || (E =? -1074)) && (-1074 <=? E))%Z%bool
  then Some (near N D, E) else None.
Definition rnd (n d e : Z) : option dy :=
  if (n =? 0)%Z then Some (0, 0)%Z else
  let g := (Z.log2 (Z.abs n) - Z.log2 d + e - 52)%Z in
  match rnd_at n d e (Z.max (-1074) (g - 1)) with Some r => Some r | None => rnd_at n d e (Z.max (-1074) g) end.

Lemma near_ok (n d : Z) : (0 < d)%Z -> ZnearestE (IZR n / IZR d) = near n d.
Proof.
  intro D. unfold near, Znearest. rewrite Zfloor_div by lia. set (q := (n / d)%Z).
  assert (P : 0 < IZR d) by (apply IZR_lt; exact D).
  assert (E : IZR n / IZR d - IZR q = IZR (2 * (n - q * d)) / (2 * IZR d)).
  { rewrite mult_IZR, minus_IZR, mult_IZR. field. lra. }
  assert (H : / 2 = IZR d / (2 * IZR d)) by (field; lra).
  assert (C : Rcompare (IZR n / IZR d - IZR q) (/ 2) = (2 * (n - q * d) ?= d)%Z).
  { rewrite E, H. unfold Rdiv. rewrite Rcompare_mult_r by (apply Rinv_0_lt_compat; lra). apply Rcompare_IZR. }
  assert (U : (n - q * d)%Z <> 0%Z -> Zceil (IZR n / IZR d) = (q + 1)%Z).
  { intro NZ. rewrite Zceil_floor_neq; rewrite Zfloor_div by lia; [reflexivity |]. fold q. intro K.
    assert (K2 : IZR (2 * (n - q * d)) / (2 * IZR d) = 0) by (rewrite <- E, <- K; ring).
    apply Rmult_integral in K2. destruct K2 as [K2 | K2].
    - apply eq_IZR in K2. lia.
    - revert K2. apply Rinv_neq_0_compat. lra. }
  rewrite C. destruct (Z.compare_spec (2 * (n - q * d)) d) as [K | K | K].
  - rewrite U by lia. destruct (Z.even q); reflexivity.
  - reflexivity.
  - apply U. lia.
Qed.
Lemma pow_IZR (k : Z) : (0 <= k)%Z -> IZR (2 ^ k) = bpow radix2 k.
Proof. intro K. exact (IZR_Zpower radix2 k K). Qed.
Lemma rnd_at_ok (n d e E : Z) (r : dy) : (0 < d)%Z -> n <> 0%Z -> rnd_at n d e E = Some r ->
  RN64 (IZR n / IZR d * bpow radix2 e) = V r.
Proof.
  intros D NZ. unfold rnd_at. set (N := if (E <=? e)%Z then _ else _). set (M := if (E <=? e)%Z then d else _).
  assert (F : (0 < M)%Z /\ N <> 0%Z /\ IZR n / IZR d * bpow radix2 e = IZR N / IZR M * bpow radix2 E).
  { assert (Pd : 0 < IZR d) by (apply IZR_lt; exact D). unfold N, M. destruct (Z.leb_spec E e) as [L | L].
    - pose proof (Z.pow_pos_nonneg 2 (e - E) ltac:(lia) ltac:(lia)). split; [exact D | split; [nia |]].
      rewrite mult_IZR, pow_IZR by lia. replace e with ((e - E) + E)%Z at 1 by ring. rewrite bpow_plus. field. lra.
    - pose proof (Z.pow_pos_nonneg 2 (E - e) ltac:(lia) ltac:(lia)). split; [nia | split; [exact NZ |]].
      rewrite mult_IZR, pow_IZR by lia. replace E with ((E - e) + e)%Z at 2 by ring. rewrite bpow_plus.
      pose proof (bpow_gt_0 radix2 (E - e)). field. split; lra. }
  destruct F as [PM [NN EQ]]. rewrite EQ. clearbody N M. clear EQ D NZ n d e.
  destruct ((Z.abs N <? 2 ^ 53 * M)%Z) eqn:A; [| discriminate].
  destruct ((-1074 <=? E)%Z) eqn:G; [| rewrite Bool.andb_false_r; discriminate].
  apply Z.ltb_lt in A. apply Z.leb_le in G. rewrite Bool.andb_true_r. cbn [andb].
  destruct ((2 ^ 52 * M <=? Z.abs N) || (E =? -1074))%Z%bool eqn:O; [| discriminate]. intro R. injection R as <-.
  assert (PR : 0 < IZR M) by (apply IZR_lt; exact PM).
  assert (S : Rabs (IZR N / IZR M * bpow radix2 E) = IZR (Z.abs N) / IZR M * bpow radix2 E).
  { rewrite Rabs_mult, (Rabs_pos_eq (bpow radix2 E)) by apply bpow_ge_0. f_equal. unfold Rdiv. rewrite Rabs_mult.
    rewrite <- abs_IZR. f_equal. apply Rabs_pos_eq. apply Rlt_le, Rinv_0_lt_compat, PR. }
  assert (UP : Rabs (IZR N / IZR M * bpow radix2 E) < bpow radix2 (E + 53)).
  { rewrite S, Z.add_comm, bpow_plus. apply Rmult_lt_compat_r; [apply bpow_gt_0 |].
    apply Rmult_lt_reg_r with (IZR M); [exact PR |]. unfold Rdiv. rewrite Rmult_assoc, Rinv_l, Rmult_1_r by lra.
    rewrite <- (pow_IZR 53) by lia. rewrite <- mult_IZR. apply IZR_lt. exact A. }
  assert (CE : cexp radix2 fexp64 (IZR N / IZR M * bpow radix2 E) = E).
  { apply Bool.orb_true_iff in O. destruct O as [O | O].
    - apply Z.leb_le in O. rewrite (cexp_fexp radix2 fexp64 _ (E + 53)); [unfold FLT_exp; lia |].
      split; [| exact UP]. rewrite S. replace (E + 53 - 1)%Z with (52 + E)%Z by ring. rewrite bpow_plus.
      apply Rmult_le_compat_r; [apply bpow_ge_0 |]. apply Rmult_le_reg_r with (IZR M); [exact PR |].
      unfold Rdiv. rewrite Rmult_assoc, Rinv_l, Rmult_1_r by lra. rewrite <- (pow_IZR 52) by lia.
      rewrite <- mult_IZR. apply IZR_le. exact O.
    - apply Z.eqb_eq in O. subst E. unfold cexp, FLT_exp. apply Z.max_r.
      assert (mag radix2 (IZR N / IZR M * bpow radix2 (-1074)) <= -1074 + 53)%Z; [| lia].
      apply mag_le_bpow; [| exact UP]. pose proof (bpow_gt_0 radix2 (-1074)).
      apply Rmult_integral_contrapositive. split; [| lra]. apply Rmult_integral_contrapositive.
      split; [intro K; apply eq_IZR in K; exact (NN K) | apply Rinv_neq_0_compat; lra]. }
  unfold round, F2R, scaled_mantissa. rewrite CE. unfold V. cbn [Fnum Fexp fst snd]. f_equal. f_equal.
  rewrite Rmult_assoc, <- bpow_plus. replace (E + - E)%Z with 0%Z by ring. rewrite Rmult_1_r.
  apply near_ok. exact PM.
Qed.
Lemma rnd_ok (n d e : Z) (r : dy) : (0 < d)%Z -> rnd n d e = Some r -> RN64 (IZR n / IZR d * bpow radix2 e) = V r.
Proof.
  intros D. unfold rnd. destruct (Z.eqb_spec n 0) as [-> | NZ].
  - intro H. injection H as <-. unfold V. cbn [fst snd].
    replace (0 / IZR d * bpow radix2 e) with 0 by (unfold Rdiv; ring). rewrite Rmult_0_l. apply round_0.
    auto with typeclass_instances.
  - destruct (rnd_at n d e (Z.max (-1074) _)) as [q |] eqn:A; intro H.
    + injection H as <-. exact (rnd_at_ok _ _ _ _ _ D NZ A).
    + exact (rnd_at_ok _ _ _ _ _ D NZ H).
Qed.

(* The model in whole numbers: the statement's own shapes T_... at the operations calc. rel a x says that the pair a,
   if there is one, is the real number x. Each operation keeps rel, so each shape does. *)
Definition c_add (a b : option dy) : option dy :=
  match a, b with
  | Some (m, e), Some (n, f) => let g := Z.min e f in rnd (m * 2 ^ (e - g) + n * 2 ^ (f - g)) 1 g
  | _, _ => None
  end.
Definition c_neg (a : option dy) : option dy := match a with Some (m, e) => Some (- m, e)%Z | None => None end.
Definition c_abs (a : option dy) : option dy := match a with Some (m, e) => Some (Z.abs m, e) | None => None end.
Definition c_mul (a b : option dy) : option dy :=
  match a, b with Some (m, e), Some (n, f) => rnd (m * n) 1 (e + f) | _, _ => None end.
Definition c_div (a b : option dy) : option dy :=
  match a, b with Some (m, e), Some (n, f) => if (0 <? n)%Z then rnd m n (e - f) else None | _, _ => None end.
Definition c_sel (strict : bool) (a b c d : option dy) : option dy :=
  match a, b with
  | Some (m, e), Some (n, f) => let g := Z.min e f in
      let x := (m * 2 ^ (e - g))%Z in let y := (n * 2 ^ (f - g))%Z in
      if (if strict then x <? y else x <=? y)%Z then c else d
  | _, _ => None
  end.
Definition c_cst (c : tconst) : option dy :=
  Some match c with
  | K_KK => (536870913, 0) | K_MM => (3, -98) | K_TT => (1, -126) | K_HH => (1, -150) | K_0 => (0, 0)
  | K_1 => (1, 0) | K_4 => (4, 0) | K_CN => (6755399441055744, 0) | K_BIG => (8388608, 0)
  | K_PH => (7074237752028440, -52) | K_6 => (6, 0) | K_20 => (20, 0) | K_42 => (42, 0) | K_72 => (72, 0)
  | K_110 => (110, 0) | K_156 => (156, 0) | K_210 => (210, 0)
  end%Z.
Definition calc : TOPS (option dy) := {|
  t_add := c_add; t_sub := fun a b => c_add a (c_neg b); t_mul := c_mul; t_div := c_div; t_abs := c_abs;
  t_neg := c_neg; t_sel_le := c_sel false; t_sel_lt := c_sel true; t_cst := c_cst |}.
Definition rel (a : option dy) (x : R) : Prop := match a with Some r => x = V r | None => True end.

Lemma lift (m e g : Z) : (g <= e)%Z -> IZR m * bpow radix2 e = IZR (m * 2 ^ (e - g)) * bpow radix2 g.
Proof.
  intro L. rewrite mult_IZR, pow_IZR by lia. rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. ring.
Qed.
Lemma rnd_rel (n d e : Z) (x : R) : (0 < d)%Z -> x = IZR n / IZR d * bpow radix2 e -> rel (rnd n d e) (RN64 x).
Proof. intros D ->. destruct (rnd n d e) as [r |] eqn:A; [exact (rnd_ok n d e r D A) | exact I]. Qed.
Ltac pairs a b := destruct a as [[m e] |]; [| trivial]; destruct b as [[n f] |]; [| trivial];
  unfold rel at 1 2, V; cbn; intros -> ->.
Lemma r_neg a x : rel a x -> rel (t_neg calc a) (t_neg tmodel_ops x).
Proof. destruct a as [[m e] |]; [| trivial]. unfold rel, V. cbn. intros ->. rewrite opp_IZR. ring. Qed.
Lemma r_abs a x : rel a x -> rel (t_abs calc a) (t_abs tmodel_ops x).
Proof.
  destruct a as [[m e] |]; [| trivial]. unfold rel, V. cbn. intros ->. rewrite abs_IZR, Rabs_mult. f_equal.
  apply Rabs_pos_eq, bpow_ge_0.
Qed.
Lemma r_add a b x y : rel a x -> rel b y -> rel (t_add calc a b) (t_add tmodel_ops x y).
Proof.
  pairs a b. apply rnd_rel; [lia |]. rewrite (lift m e (Z.min e f)), (lift n f (Z.min e f)) by lia.
  rewrite plus_IZR. field.
Qed.
Lemma r_sub a b x y : rel a x -> rel b y -> rel (t_sub calc a b) (t_sub tmodel_ops x y).
Proof. intros A B. exact (r_add a (c_neg b) x (- y) A (r_neg b y B)). Qed.
Lemma r_mul a b x y : rel a x -> rel b y -> rel (t_mul calc a b) (t_mul tmodel_ops x y).
Proof. pairs a b. apply rnd_rel; [lia |]. rewrite mult_IZR, bpow_plus. field. Qed.
Lemma r_div a b x y : rel a x -> rel b y -> rel (t_div calc a b) (t_div tmodel_ops x y).
Proof.
  pairs a b. destruct (Z.ltb_spec 0 n) as [L | L]; [| exact I]. apply rnd_rel; [exact L |]. unfold Zminus.
  rewrite bpow_plus, bpow_opp. pose proof (bpow_gt_0 radix2 f). apply IZR_lt in L. field. split; lra.
Qed.
Lemma r_sel_le a b c d x y z w : rel a x -> rel b y -> rel c z -> rel d w ->
  rel (t_sel_le calc a b c d) (t_sel_le tmodel_ops x y z w).
Proof.
  pairs a b. intros C D. rewrite (lift m e (Z.min e f)), (lift n f (Z.min e f)) by lia.
  pose proof (bpow_gt_0 radix2 (Z.min e f)) as P.
  destruct (Z.leb_spec (m * 2 ^ (e - Z.min e f)) (n * 2 ^ (f - Z.min e f))) as [L | L];
    destruct (Rle_dec _ _) as [H | H]; try assumption; exfalso.
  - apply H. apply Rmult_le_compat_r; [lra | apply IZR_le; exact L].
  - apply Rmult_le_reg_r in H; [| exact P]. apply le_IZR in H. lia.
Qed.
Lemma r_sel_lt a b c d x y z w : rel a x -> rel b y -> rel c z -> rel d w ->
  rel (t_sel_lt calc a b c d) (t_sel_lt tmodel_ops x y z w).
Proof.
  pairs a b. intros C D. rewrite (lift m e (Z.min e f)), (lift n f (Z.min e f)) by lia.
  pose proof (bpow_gt_0 radix2 (Z.min e f)) as P.
  destruct (Z.ltb_spec (m * 2 ^ (e - Z.min e f)) (n * 2 ^ (f - Z.min e f))) as [L | L];
    destruct (Rlt_dec _ _) as [H | H]; try assumption; exfalso.
  - apply H. apply Rmult_lt_compat_r; [exact P | apply IZR_lt; exact L].
  - apply Rmult_lt_reg_r in H; [| exact P]. apply lt_IZR in H. lia.
Qed.
Lemma r_cst c : rel (t_cst calc c) (t_cst tmodel_ops c).
Proof. destruct c; unfold rel, V; cbn; unfold KK, MM, TT, HH, turn_CN, turn_BIG, cos32_PH; simpl; lra. Qed.
Ltac steps := repeat first [assumption | apply r_sel_le | apply r_sel_lt | apply r_add | apply r_sub |
  apply r_mul | apply r_div | apply r_abs | apply r_neg | apply r_cst].

Definition keeps (F : forall T : Type, TOPS T -> T -> T) : Prop :=
  forall (a : option dy) (x : R), rel a x -> rel (F (option dy) calc a) (F R tmodel_ops x).
Lemma r_narrow : keeps T_narrow.
Proof. intros a x H. unfold T_narrow. steps. Qed.
Lemma r_N : keeps T_N.
Proof. intros a x H. unfold T_N. steps. Qed.
Lemma r_q : keeps T_q.
Proof. intros a x H. pose proof (r_N a x H). unfold T_q, T_f. steps. Qed.
Lemma r_k : keeps T_k.
Proof. intros a x H. unfold T_k. apply r_N, r_q, H. Qed.
Lemma r_r : keeps T_r.
Proof. intros a x H. pose proof (r_q a x H). pose proof (r_k a x H). unfold T_r. steps. Qed.
Lemma r_arg : keeps T_arg.
Proof. intros a x H. unfold T_arg. steps. Qed.
Lemma r_poly : keeps T_poly.
Proof. intros a x H. unfold T_poly. steps. Qed.
Lemma r_core : keeps T_core.
Proof.
  intros a x H. pose proof (r_arg a x H) as A. unfold T_core. apply r_mul; [exact A |]. apply r_poly.
  unfold T_sq. apply r_mul; exact A.
Qed.
Lemma r_S : keeps T_S.
Proof. intros a x H. unfold T_S. apply r_core, r_r, H. Qed.
Lemma r_C : keeps T_C.
Proof. intros a x H. unfold T_C. apply r_core. pose proof (r_r a x H). steps. Qed.
Lemma r_sinturn32 : keeps T_sinturn32.
Proof.
  intros a x H. pose proof (r_k a x H). pose proof (r_S a x H). pose proof (r_C a x H). unfold T_sinturn32.
  apply r_narrow. unfold T_sinpre. steps.
Qed.
Lemma r_costurn32 : keeps T_costurn32.
Proof.
  intros a x H. pose proof (r_k a x H). pose proof (r_S a x H). pose proof (r_C a x H). unfold T_costurn32.
  apply r_narrow. unfold T_cospre. steps.
Qed.

(* From the statement to a fact. The input b is the number m * 2^k * 2^e, with m of at most 24 bits, so that it is a
   binary32 number; r is what calc gives there, and v is r's value. *)
Lemma fmt (m k e : Z) : (0 <= k)%Z -> (Z.abs m < 2 ^ 24)%Z -> (-149 <= e + k)%Z -> format32 (V (m * 2 ^ k, e)%Z).
Proof.
  intros K M E. apply generic_format_FLT. exists (Float radix2 m (e + k)); [| exact M | exact E].
  unfold V, F2R. cbn [fst snd Fnum Fexp]. rewrite mult_IZR, pow_IZR by exact K. rewrite bpow_plus. ring.
Qed.
Lemma sine (b : b64) (m k e : Z) (r : dy) (v : R) : IEEE_SINTURN32 -> is_finite b = true ->
  B2R b = V (m * 2 ^ k, e)%Z -> (0 <= k)%Z -> (Z.abs m < 2 ^ 24)%Z -> (-149 <= e + k)%Z ->
  T_sinturn32 (option dy) calc (Some (m * 2 ^ k, e)%Z) = Some r -> V r = v -> gives (T_sinturn32 b64 tieee_ops b) v.
Proof.
  intros S F B K M E A <-. destruct (S b F) as [P Q]; [rewrite B; exact (fmt m k e K M E) |]. split; [exact P |].
  rewrite Q, B. assert (H : rel (Some (m * 2 ^ k, e)%Z) (V (m * 2 ^ k, e)%Z)) by reflexivity.
  apply (r_sinturn32 _ _) in H. rewrite A, T_sinturn32_model in H. exact H.
Qed.
Lemma cosine (b : b64) (m k e : Z) (r : dy) (v : R) : IEEE_COSTURN32 -> is_finite b = true ->
  B2R b = V (m * 2 ^ k, e)%Z -> (0 <= k)%Z -> (Z.abs m < 2 ^ 24)%Z -> (-149 <= e + k)%Z ->
  T_costurn32 (option dy) calc (Some (m * 2 ^ k, e)%Z) = Some r -> V r = v -> gives (T_costurn32 b64 tieee_ops b) v.
Proof.
  intros S F B K M E A <-. destruct (S b F) as [P Q]; [rewrite B; exact (fmt m k e K M E) |]. split; [exact P |].
  rewrite Q, B. assert (H : rel (Some (m * 2 ^ k, e)%Z) (V (m * 2 ^ k, e)%Z)) by reflexivity.
  apply (r_costurn32 _ _) in H. rewrite A, T_costurn32_model in H. exact H.
Qed.

(* 4. All of them, from the statement. *)
Ltac value := unfold V; simpl; lra.
Ltac at_input H L m k e r := apply (L _ m k e r _ H);
  [reflexivity | first [reflexivity | value] | lia | lia | lia | vm_compute; reflexivity | value].
Theorem ex_SINCOS32_IEEE : EX_SINCOS32_IEEE.
Proof.
  intros [S [C K]].
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    (conj _ (conj _ (conj _ _)))))))))))))))).
  - at_input S sine 1%Z 52%Z (-54)%Z (4503599627370496, -52)%Z.
  - at_input S sine (-1)%Z 52%Z (-54)%Z (-4503599627370496, -52)%Z.
  - at_input S sine 1%Z 52%Z (-55)%Z (6369051563524096, -53)%Z.
  - at_input S sine 1%Z 52%Z (-53)%Z (0, 0)%Z.
  - at_input S sine 3%Z 51%Z (-53)%Z (-4503599627370496, -52)%Z.
  - at_input S sine 0%Z 0%Z 0%Z (0, 0)%Z.
  - at_input S sine 0%Z 0%Z 0%Z (0, 0)%Z.
  - at_input S sine 1%Z 52%Z (-201)%Z (6755399441055744, -199)%Z.
  - at_input S sine 16777215%Z 29%Z 75%Z (0, 0)%Z.
  - at_input C cosine 0%Z 0%Z 0%Z (4503599627370496, -52)%Z.
  - at_input C cosine 1%Z 52%Z (-55)%Z (6369051563524096, -53)%Z.
  - at_input C cosine 1%Z 52%Z (-54)%Z (0, 0)%Z.
  - at_input C cosine 1%Z 52%Z (-53)%Z (-4503599627370496, -52)%Z.
  - at_input C cosine 1%Z 52%Z (-201)%Z (4503599627370496, -52)%Z.
  - at_input C cosine 16777215%Z 29%Z 75%Z (4503599627370496, -52)%Z.
  - exact (K K_PH).
  - exact (K K_210).
Qed.
Print Assumptions ex_SINCOS32_IEEE.

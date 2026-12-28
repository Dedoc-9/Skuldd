(* SFS_Main.v: the statements of SFS_Statement.v (the owner's sha256 0b3daf56...), proved about the model of SFS_Model.v
   (c0134f3d...). Ruling PO-3 (a). About the model and not about the C text. Scratch, private; the lead (Claude Opus
     5.6),
   2026-12-23. *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq SFA_Main.
From MKF.sf64 Require Import SFS_Model SFS_Statement.
From MKF.sf64 Require Import SFS_Vals SFS_Conv SFS_Norm SFS_Range.
Open Scope Z_scope.

(* ---- a pattern is its sign and the rest ---- *)

Lemma built (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (s m : Z) :
  0 <= s <= 1 -> 0 <= m < 2 ^ (eb + fb) -> let x := s * 2 ^ (eb + fb) + m in
  pattern eb fb x /\ sgf eb fb x = s /\ exf eb fb x = (m / 2 ^ fb) mod 2 ^ eb /\ frf fb x = m mod 2 ^ fb.
Proof.
  intros Hs Hm x. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb ltac:(lia)) as PE.
  assert (D : 2 ^ (eb + fb) = 2 ^ eb * 2 ^ fb) by (rewrite Z.pow_add_r by lia; ring).
  assert (D1 : 2 ^ (1 + eb + fb) = 2 * 2 ^ (eb + fb)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  unfold pattern, sgf, exf, frf, x. rewrite D1. split; [nia |].
  split; [rewrite Z.div_add_l by lia; rewrite Z.div_small by lia; lia |].
  rewrite D. replace (s * (2 ^ eb * 2 ^ fb) + m) with (m + (s * 2 ^ eb) * 2 ^ fb) by ring. split.
  - rewrite Z.div_add by lia. apply Z.mod_add. lia.
  - apply Z.mod_add. lia.
Qed.

Lemma apart (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (x : Z) : pattern eb fb x -> let m := x mod
  2 ^ (eb + fb) in
  0 <= sgf eb fb x <= 1 /\ 0 <= m < 2 ^ (eb + fb) /\ x = sgf eb fb x * 2 ^ (eb + fb) + m
  /\ m = exf eb fb x * 2 ^ fb + frf fb x /\ 0 <= exf eb fb x < 2 ^ eb /\ 0 <= frf fb x < 2 ^ fb.
Proof.
  intros Hx m. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  destruct (parts w eb fb L x Hx) as (Rs & Re & Rf & Dx). pose proof (pow_pos (eb + fb) ltac:(lia)) as PS.
  pose proof (Z.mod_pos_bound x (2 ^ (eb + fb)) PS) as M. pose proof (Z.div_mod x (2 ^ (eb + fb)) ltac:(lia)) as DM.
  fold (sgf eb fb x) in DM. unfold m. repeat split; try lia.
Qed.

Lemma dec_built (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (s m :
  Z) : 0 <= s <= 1 -> 0 <= m < 2 ^ (eb + fb) ->
  BinarySingleNaN.B2SF ((dec eb fb Hfb Heb Hmax) (s * 2 ^ (eb + fb) + m)) =
    let e := (m / 2 ^ fb) mod 2 ^ eb in let f := m mod 2 ^ fb in let b := negb (s =? 0) in
    if e =? 2 ^ eb - 1 then (if f =? 0 then S754_infinity b else S754_nan)
    else if e =? 0 then (if f =? 0 then S754_zero b else S754_finite b (Z.to_pos f) (SFA_Flocq.EMN eb fb))
    else S754_finite b (Z.to_pos (2 ^ fb + f)) (e + (SFA_Flocq.EMN eb fb) - 1).
Proof.
  intros Hs Hm. destruct (built w eb fb L Hfb Heb Hmax s m Hs Hm) as (P & E1 & E2 & E3).
  rewrite (dec_sf w eb fb L Hfb Heb Hmax _ P). unfold SFA_Flocq.sb. rewrite E1, E2, E3. reflexivity.
Qed.

(* ---- change of sign, absolute value ---- *)

Lemma neg_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) : NEG_AT eb
  fb Hfb Heb Hmax w.
Proof.
  intros a Ha. destruct (apart w eb fb L Hfb Heb a Ha) as (Rs & Rm & Da & _). destruct (flip_val w eb fb L a Ha) as [_
    V].
  assert (E : fst (neg_run w eb fb a) = val w (fst (flip w eb fb (a / 2 ^ w) (a mod 2 ^ w)))).
  { unfold neg_run, pat2. rewrite fst_bind. destruct (fst (flip w eb fb (a / 2 ^ w) (a mod 2 ^ w))). reflexivity. }
  set (m := a mod 2 ^ (eb + fb)) in *. set (s := sgf eb fb a) in *.
  assert (E2 : fst (neg_run w eb fb a) = (1 - s) * 2 ^ (eb + fb) + m).
  { rewrite E, V. assert (C : s = 0 \/ s = 1) by lia. destruct C as [C | C]; rewrite C in *; cbn [Z.eqb]; lia. }
  rewrite E2. split; [apply (built w eb fb L Hfb Heb Hmax); [lia | exact Rm] |].
  apply BinarySingleNaN.B2SF_inj. unfold number. rewrite (dec_built w eb fb L Hfb Heb Hmax) by lia. rewrite Da.
  assert (O : forall x : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1))), BinarySingleNaN.B2SF
    (BinarySingleNaN.Bopp x) = SFopp (BinarySingleNaN.B2SF x))
    by (intros [ | | | ]; reflexivity).
  rewrite O, (dec_built w eb fb L Hfb Heb Hmax) by lia. cbv zeta.
  assert (N : negb (1 - s =? 0) = negb (negb (s =? 0))) by (assert (C : s = 0 \/ s = 1) by lia; destruct C as [-> | ->];
    reflexivity).
  rewrite N. clear. generalize (negb (s =? 0)). intro q. destruct (_ =? 2 ^ eb - 1); [destruct (_ =? 0); reflexivity |].
  destruct (_ mod 2 ^ eb =? 0); [destruct (_ =? 0); reflexivity | reflexivity].
Qed.

Lemma abs_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) : ABS_AT eb
  fb Hfb Heb Hmax w.
Proof.
  intros a Ha. destruct (apart w eb fb L Hfb Heb a Ha) as (Rs & Rm & Da & _). destruct (mag_val w eb fb L a Ha) as [_
    V].
  assert (E : fst (abs_run w eb fb a) = val w (fst (mag_words w eb fb (a / 2 ^ w) (a mod 2 ^ w)))).
  { unfold abs_run, pat2. rewrite fst_bind. destruct (fst (mag_words w eb fb (a / 2 ^ w) (a mod 2 ^ w))). reflexivity. }
  set (m := a mod 2 ^ (eb + fb)) in *. set (s := sgf eb fb a) in *.
  assert (E2 : fst (abs_run w eb fb a) = 0 * 2 ^ (eb + fb) + m) by (rewrite E, V; lia).
  rewrite E2. split; [apply (built w eb fb L Hfb Heb Hmax); [lia | exact Rm] |].
  apply BinarySingleNaN.B2SF_inj. unfold number. rewrite (dec_built w eb fb L Hfb Heb Hmax) by lia. rewrite Da.
  assert (O : forall x : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1))), BinarySingleNaN.B2SF
    (BinarySingleNaN.Babs x) = SFabs (BinarySingleNaN.B2SF x))
    by (intros [ | | | ]; reflexivity).
  rewrite O, (dec_built w eb fb L Hfb Heb Hmax) by lia. cbv zeta. change (0 =? 0) with true. cbn [negb].
  clear. generalize (negb (s =? 0)). intro q. destruct (_ =? 2 ^ eb - 1); [destruct (_ =? 0); reflexivity |].
  destruct (_ mod 2 ^ eb =? 0); [destruct (_ =? 0); reflexivity | reflexivity].
Qed.

(* ---- subtract ---- *)

Lemma minus_plus (eb fb : Z) (Hfb : 0 < fb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x y : (BinarySingleNaN.binary_float (fb + 1)
  (2 ^ (eb - 1)))) :
  @BinarySingleNaN.Bminus (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE x y
  = @BinarySingleNaN.Bplus (fb + 1) (2 ^ (eb - 1)) (Z.lt_lt_succ_r 0 fb Hfb) Hmax BinarySingleNaN.mode_NE
      x (BinarySingleNaN.Bopp y).
Proof. destruct x, y; reflexivity. Qed.

Lemma sub_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g : cfg) :
  fair w g -> SUB_AT eb fb Hfb Heb Hmax g w.
Proof.
  intros G a b Ha Hb. destruct (neg_at w eb fb L Hfb Heb Hmax b Hb) as [Pn Vn]. destruct (flip_val w eb fb L b Hb) as
    [Pf _].
  unfold flocq_sub. rewrite (minus_plus eb fb Hfb Hmax), <- Vn. unfold number.
  change (fst (sub_run g w eb fb a b) = flocq_add eb fb Hfb Heb Hmax a (fst (neg_run w eb fb b))).
  rewrite <- (add_right w eb fb L Hfb Heb Hmax g a _ G Ha Pn).
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh). pose proof (pow_pos w ltac:(lia)) as PB.
  unfold sub_run, sub_words, pat2, neg_run, pat2. rewrite !fst_bind.
  destruct (fst (flip w eb fb (b / 2 ^ w) (b mod 2 ^ w))) as [nh nl]. destruct Pf as [_ P2]. cbn [fst snd] in P2.
  unfold ret at 2. cbn [fst].
  unfold add_pat, add_run. rewrite fst_bind. unfold word in P2.
  replace ((nh * 2 ^ w + nl) / 2 ^ w) with nh by (rewrite Z.div_add_l by lia; rewrite Z.div_small by lia; lia).
  replace ((nh * 2 ^ w + nl) mod 2 ^ w) with nl by (rewrite Z.add_comm, Z.mod_add by lia; symmetry; apply Z.mod_small;
    lia).
  reflexivity.
Qed.

(* ---- compare ---- *)

Inductive view (eb : Z) (fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x : Z) : Prop :=
  | v_nan : inf_mag eb fb < x mod 2 ^ (eb + fb) -> BinarySingleNaN.B2SF ((dec eb fb Hfb Heb Hmax) x) = S754_nan -> view
    eb fb Hfb Heb Hmax x
  | v_inf : x mod 2 ^ (eb + fb) = inf_mag eb fb -> BinarySingleNaN.B2SF ((dec eb fb Hfb Heb Hmax) x) = S754_infinity
    ((SFA_Flocq.sb eb fb) x) -> view eb fb Hfb Heb Hmax x
  | v_zero : x mod 2 ^ (eb + fb) = 0 -> BinarySingleNaN.B2SF ((dec eb fb Hfb Heb Hmax) x) = S754_zero ((SFA_Flocq.sb eb
    fb) x) -> view eb fb Hfb Heb Hmax x
  | v_fin (m : positive) (k : Z) : 0 < x mod 2 ^ (eb + fb) < inf_mag eb fb -> x mod 2 ^ (eb + fb) = k * 2 ^ fb + Z.pos m
    ->
      0 <= k -> Z.pos m < 2 * 2 ^ fb -> k = 0 \/ 2 ^ fb <= Z.pos m ->
      BinarySingleNaN.B2SF ((dec eb fb Hfb Heb Hmax) x) = S754_finite ((SFA_Flocq.sb eb fb) x) m (k + (SFA_Flocq.EMN eb
        fb)) -> view eb fb Hfb Heb Hmax x.

Lemma see (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x : Z) :
  pattern eb fb x -> view eb fb Hfb Heb Hmax x.
Proof.
  intro Hx. destruct (apart w eb fb L Hfb Heb x Hx) as (Rs & Rm & Dx & Dm & Re & Rf).
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh). pose proof (pow_pos fb ltac:(lia)) as PF.
  pose proof (dec_sf w eb fb L Hfb Heb Hmax x Hx) as D.
  set (e := exf eb fb x) in *. set (f := frf fb x) in *.
  destruct (Z.eqb_spec e (2 ^ eb - 1)) as [E1 | E1]; [destruct (Z.eqb_spec f 0) as [F0 | F0] |].
  - apply (v_inf eb fb Hfb Heb Hmax); [rewrite Dm, E1, F0; unfold inf_mag; ring | exact D].
  - apply (v_nan eb fb Hfb Heb Hmax); [rewrite Dm, E1; unfold inf_mag; lia | exact D].
  - assert (I : e * 2 ^ fb + f < inf_mag eb fb) by (unfold inf_mag; nia).
    destruct (Z.eqb_spec e 0) as [E0 | E0]; [destruct (Z.eqb_spec f 0) as [F0 | F0] |].
    + apply (v_zero eb fb Hfb Heb Hmax); [rewrite Dm, E0, F0; ring | exact D].
    + apply (v_fin eb fb Hfb Heb Hmax x (Z.to_pos f) 0); try (rewrite ?Dm, ?Z2Pos.id by lia; rewrite ?E0 in *; lia).
        exact D.
    + apply (v_fin eb fb Hfb Heb Hmax x (Z.to_pos (2 ^ fb + f)) (e - 1)); rewrite ?Dm, ?Z2Pos.id by lia; try nia.
      rewrite D. f_equal. lia.
Qed.

(* two finite numbers' sizes stand in the order of their exponents, then of their mantissas *)
Lemma sizes (eb fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (m1 m2 : positive) (k1 k2 : Z) :
  0 <= k1 -> Z.pos m1 < 2 * 2 ^ fb -> k1 = 0 \/ 2 ^ fb <= Z.pos m1 ->
  0 <= k2 -> Z.pos m2 < 2 * 2 ^ fb -> k2 = 0 \/ 2 ^ fb <= Z.pos m2 ->
  Z.compare (k1 * 2 ^ fb + Z.pos m1) (k2 * 2 ^ fb + Z.pos m2)
  = match Z.compare (k1 + (SFA_Flocq.EMN eb fb)) (k2 + (SFA_Flocq.EMN eb fb)) with Eq => Pos.compare_cont Eq m1 m2 | c
    => c end.
Proof.
  intros A1 A2 A3 B1 B2 B3. pose proof (pow_pos fb ltac:(lia)) as PF.
  destruct (Z.compare_spec (k1 + (SFA_Flocq.EMN eb fb)) (k2 + (SFA_Flocq.EMN eb fb))) as [C | C | C].
  - assert (k1 = k2) by lia. subst k2. change (Pos.compare_cont Eq m1 m2) with (Z.compare (Z.pos m1) (Z.pos m2)).
    apply Z.add_compare_mono_l.
  - apply Z.compare_lt_iff. nia.
  - apply Z.compare_gt_iff. nia.
Qed.

Lemma cmp_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) : CMP_AT eb
  fb Hfb Heb Hmax w.
Proof.
  intros a b Ha Hb. rewrite (cmp_val w eb fb L) by assumption.
  unfold number, BinarySingleNaN.Bcompare, cmp_sizes.
  destruct (apart w eb fb L Hfb Heb a Ha) as (Sa & Ra & _). destruct (apart w eb fb L Hfb Heb b Hb) as (Sb & Rb & _).
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh). pose proof (pow_pos fb ltac:(lia)) as PF.
  assert (IP : 0 < inf_mag eb fb) by (unfold inf_mag; nia).
  assert (Ea : negb (sgf eb fb a =? 0) = (SFA_Flocq.sb eb fb) a) by reflexivity.
  assert (EQS : (sgf eb fb a =? sgf eb fb b) = Bool.eqb ((SFA_Flocq.sb eb fb) a) ((SFA_Flocq.sb eb fb) b)).
  { unfold SFA_Flocq.sb. assert (C1 : sgf eb fb a = 0 \/ sgf eb fb a = 1) by lia.
    assert (C2 : sgf eb fb b = 0 \/ sgf eb fb b = 1) by lia.
    destruct C1 as [-> | ->], C2 as [-> | ->]; reflexivity. }
  rewrite Ea, EQS. clear Ea EQS Sa Sb.
  destruct (see w eb fb L Hfb Heb Hmax a Ha) as [Ma Va | Ma Va | Ma Va | ma ka Ra2 Ma Ka1 Ka2 Ka3 Va].
  - rewrite Va. rewrite (proj2 (Z.ltb_lt _ _)) by exact Ma. reflexivity.
  - rewrite Va. rewrite (proj2 (Z.ltb_ge _ (a mod 2 ^ (eb + fb)))) by lia. rewrite (proj2 (Z.eqb_neq (a mod 2 ^ (eb +
      fb)) 0)) by lia.
    destruct (see w eb fb L Hfb Heb Hmax b Hb) as [Mb Vb | Mb Vb | Mb Vb | mb kb Rb2 Mb Kb1 Kb2 Kb3 Vb]; rewrite Vb; cbn
      [orb andb].
    + rewrite (proj2 (Z.ltb_lt _ _)) by exact Mb. reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia. rewrite (proj2 (Z.ltb_ge _ _)) by lia.
      rewrite (proj2 (Z.eqb_eq _ _)) by lia. destruct ((SFA_Flocq.sb eb fb) a), ((SFA_Flocq.sb eb fb) b); reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia. rewrite (proj2 (Z.ltb_ge _ _)) by lia.
      rewrite (proj2 (Z.eqb_neq _ _)) by lia. destruct ((SFA_Flocq.sb eb fb) a), ((SFA_Flocq.sb eb fb) b); reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia. rewrite (proj2 (Z.ltb_ge _ _)) by lia.
      rewrite (proj2 (Z.eqb_neq _ _)) by lia. destruct ((SFA_Flocq.sb eb fb) a), ((SFA_Flocq.sb eb fb) b); reflexivity.
  - rewrite Va. rewrite (proj2 (Z.ltb_ge _ (a mod 2 ^ (eb + fb)))) by lia. rewrite (proj2 (Z.eqb_eq (a mod 2 ^ (eb +
      fb)) 0)) by lia.
    destruct (see w eb fb L Hfb Heb Hmax b Hb) as [Mb Vb | Mb Vb | Mb Vb | mb kb Rb2 Mb Kb1 Kb2 Kb3 Vb]; rewrite Vb; cbn
      [orb andb].
    + rewrite (proj2 (Z.ltb_lt _ _)) by exact Mb. reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia. rewrite (proj2 (Z.eqb_neq _ _)) by lia.
      rewrite (proj2 (Z.ltb_lt _ _)) by lia. destruct ((SFA_Flocq.sb eb fb) a), ((SFA_Flocq.sb eb fb) b); reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia. rewrite (proj2 (Z.eqb_eq _ _)) by lia. reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia. rewrite (proj2 (Z.eqb_neq _ _)) by lia.
      rewrite (proj2 (Z.ltb_lt _ _)) by lia. destruct ((SFA_Flocq.sb eb fb) a), ((SFA_Flocq.sb eb fb) b); reflexivity.
  - rewrite Va. rewrite (proj2 (Z.ltb_ge _ (a mod 2 ^ (eb + fb)))) by lia. rewrite (proj2 (Z.eqb_neq (a mod 2 ^ (eb +
      fb)) 0)) by lia.
    destruct (see w eb fb L Hfb Heb Hmax b Hb) as [Mb Vb | Mb Vb | Mb Vb | mb kb Rb2 Mb Kb1 Kb2 Kb3 Vb]; rewrite Vb; cbn
      [orb andb].
    + rewrite (proj2 (Z.ltb_lt _ _)) by exact Mb. reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia. rewrite (proj2 (Z.ltb_lt _ _)) by lia.
      destruct ((SFA_Flocq.sb eb fb) a), ((SFA_Flocq.sb eb fb) b); reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia. rewrite (proj2 (Z.ltb_ge _ _)) by lia.
      rewrite (proj2 (Z.eqb_neq _ _)) by lia. destruct ((SFA_Flocq.sb eb fb) a), ((SFA_Flocq.sb eb fb) b); reflexivity.
    + rewrite (proj2 (Z.ltb_ge _ _)) by lia.
      pose proof (sizes eb fb Hfb Heb Hmax ma mb ka kb Ka1 Ka2 Ka3 Kb1 Kb2 Kb3) as Z0. rewrite <- Ma, <- Mb in Z0.
      unfold Z.ltb. cbn [SFcompare].
      assert (EE : (a mod 2 ^ (eb + fb) =? b mod 2 ^ (eb + fb)) = match Z.compare (a mod 2 ^ (eb + fb)) (b mod 2 ^ (eb +
        fb)) with Eq => true | _ => false end)
        by apply Z.eqb_compare.
      rewrite EE, Z0. clear EE Z0. unfold SFcompare.
      destruct ((SFA_Flocq.sb eb fb) a), ((SFA_Flocq.sb eb fb) b); cbn [Bool.eqb negb]; try reflexivity;
        destruct (Z.compare (ka + (SFA_Flocq.EMN eb fb)) (kb + (SFA_Flocq.EMN eb fb))); try reflexivity;
        destruct (Pos.compare_cont Eq ma mb); reflexivity.
Qed.

Lemma ask_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) : ASK_AT eb
  fb Hfb Heb Hmax w.
Proof.
  intros a b Ha Hb. cbv zeta. rewrite (cmp_at w eb fb L Hfb Heb Hmax a b Ha Hb).
  unfold BinarySingleNaN.Beqb, BinarySingleNaN.Bltb, BinarySingleNaN.Bleb, SFeqb, SFltb, SFleb,
    BinarySingleNaN.Bcompare.
  set (x := number eb fb Hfb Heb Hmax a). set (y := number eb fb Hfb Heb Hmax b).
  assert (U : ask_unord (code (SFcompare (BinarySingleNaN.B2SF x) (BinarySingleNaN.B2SF y)))
              = BinarySingleNaN.is_nan x || BinarySingleNaN.is_nan y).
  { destruct x as [s | s | | s m e H]; destruct y as [t | t | | t n f K]; cbn; try reflexivity;
      destruct s; try destruct t; try reflexivity; destruct (Z.compare e f); try reflexivity;
      destruct (Pos.compare_cont Eq m n); reflexivity. }
  rewrite U. destruct (SFcompare _ _) as [[ | | ] |]; repeat split; reflexivity.
Qed.

(* ---- the two conversions, from this format to another ---- *)

Lemma conv_right (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (eb2
  fb2 : Z) (L2 : limits w eb2 fb2) (K1 : 0 < fb2) (K3 : fb2 + 1 < 2 ^ (eb2 - 1)) (g : cfg) (a : Z) : fair w g -> pattern
  eb fb a ->
  let r := fst (conv_words g w eb fb eb2 fb2 (a / 2 ^ w) (a mod 2 ^ w)) in
  pair w r /\ val w r = SFW_Statement.enc eb2 fb2 (rounded eb2 fb2 K1 K3 _ _ (number eb fb Hfb Heb Hmax a)).
Proof.
  intros G Ha r. unfold r. clear r. destruct (facts w eb2 fb2 L2) as (Feb2 & Few2 & Ffb2 & Fsum2 & Fpow2 & Fh2).
  assert (K2 : 0 < eb2) by lia.
  unfold conv_words. run. pose proof (read w eb fb L Hfb Heb Hmax g a G Ha) as R.
  set (u := fst (unpack g w eb fb (a / 2 ^ w) (a mod 2 ^ w))) in *. unfold number.
  destruct R as [Ku Du | s Ku Du Su Eu | s Ku Du Su Eu | s m e Bd Ku Du Su Eu Pu Fu Vu]; rewrite Ku; cbv iota; rewrite
    Du;
    cbn [rounded].
  - split; [apply (pack_qnan_pair w eb2 fb2 L2) |]. rewrite (pack_qnan_val w eb2 fb2 L2).
    unfold SFW_Statement.enc. rewrite (join_eq w eb2 fb2 L2 K1 K2). unfold sgp, inf_mag. ring.
  - assert (S1 : 0 <= u_sg u <= 1) by (rewrite Su; destruct s; lia).
    split; [apply (pack_inf_pair w eb2 fb2 L2); exact S1 |]. rewrite (pack_inf_val w eb2 fb2 L2) by exact S1.
    unfold SFW_Statement.enc. rewrite (join_eq w eb2 fb2 L2 K1 K2), Su. unfold sgp, inf_mag. destruct s; ring.
  - assert (S1 : 0 <= u_sg u <= 1) by (rewrite Su; destruct s; lia).
    split; [apply (pack_zero_pair w eb2 fb2 L2); exact S1 |]. rewrite (pack_zero_val w eb2 fb2 L2) by exact S1.
    unfold SFW_Statement.enc. rewrite (join_eq w eb2 fb2 L2 K1 K2), Su. unfold sgp. destruct s; ring.
  - assert (S1 : 0 <= u_sg u <= 1) by (rewrite Su; destruct s; lia).
    destruct Fu as (F1 & F2 & F3 & F4 & F5 & _).
    destruct (round_pack_at w eb2 fb2 L2 g G (u_sg u) (u_xe u) (u_hi u) (u_lo u) S1 F4 F1 F2 F3) as [PP PV].
    split; [exact PP |]. rewrite PV. rewrite F5.
    pose proof (LOW_big w eb2 fb2 L2) as LB2. pose proof (LOW_big w eb fb L) as LB1.
    destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
    assert (SC1 : 0 <= SC w eb fb) by (unfold SC; lia). assert (SC2 : 0 <= SC w eb2 fb2) by (unfold SC; lia).
    pose proof (pow_pos (SC w eb fb) SC1) as PS.
    rewrite (norm_pat w eb2 fb2 L2 K1 K2 K3 s m e (mag eb fb a * 2 ^ SC w eb fb) (SC w eb2 fb2));
      [ | nia | exact SC2 | ].
    + rewrite Su. unfold sgp. destruct s; ring.
    + rewrite mult_IZR, <- bp by exact SC1. rewrite Rmult_assoc, <- bpow_plus.
      replace (SC w eb fb + (SFA_Flocq.EMN eb2 fb2 - SC w eb2 fb2)) with (SFA_Flocq.EMN eb fb)
        by (unfold SC, LOW, SFA_Flocq.EMN; lia).
      rewrite Du in Vu. cbn [BinarySingleNaN.B2R] in Vu. unfold F2R in Vu. cbn [Fnum Fexp] in Vu.
      rewrite Su in Vu. unfold signed in Vu. destruct s; cbn [Z.eqb cond_Zopp] in Vu; [| exact Vu].
      rewrite !opp_IZR in Vu. lra.
Qed.

Lemma widen_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (eb2 fb2
  : Z) (L2 : limits w eb2 fb2) (K1 : 0 < fb2) (K3 : fb2 + 1 < 2 ^ (eb2 - 1)) (g : cfg) : fair w g ->
  CONV_AT (fun a => fst (widen_run g w eb fb eb2 fb2 a)) eb fb Hfb Heb Hmax eb2 fb2 K1 K3.
Proof.
  intros G a Ha. destruct (conv_right w eb fb L Hfb Heb Hmax eb2 fb2 L2 K1 K3 g a G Ha) as [_ V]. rewrite <- V. unfold
    widen_run, pat2. rewrite fst_bind.
  destruct (fst (conv_words g w eb fb eb2 fb2 (a / 2 ^ w) (a mod 2 ^ w))). reflexivity.
Qed.

Lemma narrow_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (eb2 fb2
  : Z) (L2 : limits w eb2 fb2) (K1 : 0 < fb2) (K3 : fb2 + 1 < 2 ^ (eb2 - 1)) (g : cfg) : fair w g -> 1 + eb2 + fb2 <= w
  ->
  CONV_AT (fun a => fst (narrow_run g w eb fb eb2 fb2 a)) eb fb Hfb Heb Hmax eb2 fb2 K1 K3.
Proof.
  intros G F a Ha. destruct (conv_right w eb fb L Hfb Heb Hmax eb2 fb2 L2 K1 K3 g a G Ha) as [P V]. unfold narrow_run.
    rewrite fst_bind.
  destruct (facts w eb2 fb2 L2) as (Feb2 & _).
  pose proof (enc_range w eb2 fb2 L2 K1 ltac:(lia) K3 (rounded eb2 fb2 K1 K3 _ _ (number eb fb Hfb Heb Hmax a))) as R.
  rewrite <- V in *. destruct (fst (conv_words g w eb fb eb2 fb2 (a / 2 ^ w) (a mod 2 ^ w))) as [hh ll].
  destruct P as [P1 P2]. unfold val, word in *. cbn [fst snd] in *. unfold ret. cbn [fst].
  assert (T : 2 ^ (1 + eb2 + fb2) <= 2 ^ w) by (apply Z.pow_le_mono_r; lia).
  assert (hh = 0) by nia. subst hh. lia.
Qed.

(* ---- the statements ---- *)

Theorem SFS_SUB_proved : SFS_SUB.
Proof. intros w eb fb H1 H2 H3 L. exact (sub_at w eb fb L H1 H2 H3 (model w) (fair_model w)). Qed.
Theorem SFS_NEG_proved : SFS_NEG.
Proof. intros w eb fb H1 H2 H3 L. exact (neg_at w eb fb L H1 H2 H3). Qed.
Theorem SFS_ABS_proved : SFS_ABS.
Proof. intros w eb fb H1 H2 H3 L. exact (abs_at w eb fb L H1 H2 H3). Qed.
Theorem SFS_CMP_proved : SFS_CMP.
Proof. intros w eb fb H1 H2 H3 L. exact (cmp_at w eb fb L H1 H2 H3). Qed.
Theorem SFS_ASK_proved : SFS_ASK.
Proof. intros w eb fb H1 H2 H3 L. exact (ask_at w eb fb L H1 H2 H3). Qed.
Theorem SFS_WIDEN_proved : SFS_WIDEN.
Proof. intros w eb fb H1 H2 H3 L eb2 fb2 K1 K3 L2. exact (widen_at w eb fb L H1 H2 H3 eb2 fb2 L2 K1 K3 (model w)
  (fair_model w)). Qed.
Theorem SFS_NARROW_proved : SFS_NARROW.
Proof.
  intros w eb fb H1 H2 H3 L eb2 fb2 K1 K3 L2 F.
  exact (narrow_at w eb fb L H1 H2 H3 eb2 fb2 L2 K1 K3 (model w) (fair_model w) F).
Qed.

Lemma limits64 : limits 32 11 52.
Proof. unfold limits. change (2 ^ (11 - 1)) with 1024. lia. Qed.
Lemma limits32 : limits 32 8 23.
Proof. unfold limits. change (2 ^ (8 - 1)) with 128. lia. Qed.

Theorem SFS_64_proved : SFS_64.
Proof.
  intros H1 H2 H3 K1 K2 K3. pose proof limits64 as L. pose proof limits32 as M. pose proof fair_model32 as F.
  split; [exact (sub_at 32 11 52 L H1 H2 H3 model32 F) |]. split; [exact (neg_at 32 11 52 L H1 H2 H3) |].
  split; [exact (abs_at 32 11 52 L H1 H2 H3) |]. split; [exact (cmp_at 32 11 52 L H1 H2 H3) |].
  split; [exact (ask_at 32 11 52 L H1 H2 H3) |].
  split; [exact (widen_at 32 8 23 M K1 K2 K3 11 52 L H1 H3 model32 F) |].
  apply (narrow_at 32 11 52 L H1 H2 H3 8 23 M K1 K3 model32 F). lia.
Qed.

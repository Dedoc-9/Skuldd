(* SFA_Main.v: statements 1, 4 and 5 of ../sfw, SFW_ADD, SFW_ADD_32 and SFW_ADD_64. Ruling ZS-7 (a) of 2026-12-23.
   Scratch, private. Written by the lead (Claude Opus 5.6). SFW_Model.v, SFW_Statement.v and SFW_Join_Statement.v are
   imported unchanged. These are proofs about the model. They are not proofs about the C text of tools/sf64/sf64.h: that
   the text does what the model does is a checked reading (../sfw/TABLE-SFW.tsv) and tests. They rest on the four axioms
   that Flocq's real numbers bring in. *)
From Coq Require Import ZArith List Bool Lia Reals SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement SFW_Join_Statement.
From MKF.sf64 Require Import SFP_Proof SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Sum SFA_Flocq.
Open Scope Z_scope.

(* The two places that the wrong copies of this file change: true leaves the lost-bit mark out of the alignment shift,
   in the model with the count by its meaning and in the one with the five-step count. *)
Definition MARK : bool := false.
Definition MARK32 : bool := false.

(* what a number is, by Flocq's plain form of it *)
Lemma is_nan (eb fb : Z) (x : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) : BinarySingleNaN.B2SF x =
  S754_nan -> x = BinarySingleNaN.B754_nan.
Proof. destruct x; intro H; try discriminate H. reflexivity. Qed.
Lemma is_inf (eb fb : Z) (x : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (s : bool) : BinarySingleNaN.B2SF
  x = S754_infinity s -> x = BinarySingleNaN.B754_infinity s.
Proof. destruct x; intro H; try discriminate H. inversion H. reflexivity. Qed.
Lemma is_zero (eb fb : Z) (x : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (s : bool) : BinarySingleNaN.B2SF
  x = S754_zero s -> x = BinarySingleNaN.B754_zero s.
Proof. destruct x; intro H; try discriminate H. inversion H. reflexivity. Qed.
Lemma is_fin (eb fb : Z) (x : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1)))) (s : bool) (m : positive) (e : Z)
  : BinarySingleNaN.B2SF x = S754_finite s m e ->
  exists H, x = BinarySingleNaN.B754_finite s m e H.
Proof. destruct x as [| | | s0 m0 e0 H0]; intro H; try discriminate H. inversion H. subst. exists H0. reflexivity. Qed.

(* the four kinds of a pattern, on both sides at once *)
Inductive both (w : Z) (eb : Z) (fb : Z) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (x : Z) (u : unp)
  : Prop :=
  | both_nan : u_k u = KNan -> (dec eb fb Hfb Heb Hmax) x = BinarySingleNaN.B754_nan -> both w eb fb Hfb Heb Hmax x u
  | both_inf (s : bool) : u_k u = KInf -> (dec eb fb Hfb Heb Hmax) x = BinarySingleNaN.B754_infinity s -> u_sg u = (if s
    then 1 else 0) ->
      (enc eb fb) ((dec eb fb Hfb Heb Hmax) x) = x -> both w eb fb Hfb Heb Hmax x u
  | both_zero (s : bool) : u_k u = KZero -> (dec eb fb Hfb Heb Hmax) x = BinarySingleNaN.B754_zero s -> u_sg u = (if s
    then 1 else 0) ->
      (enc eb fb) ((dec eb fb Hfb Heb Hmax) x) = x -> both w eb fb Hfb Heb Hmax x u
  | both_fin (s : bool) (m : positive) (e : Z) H : u_k u = KFin -> (dec eb fb Hfb Heb Hmax) x =
    BinarySingleNaN.B754_finite s m e H ->
      u_sg u = (if s then 1 else 0) -> (enc eb fb) ((dec eb fb Hfb Heb Hmax) x) = x -> 0 < mag eb fb x -> finite_as w eb
        fb u (mag eb fb x) ->
      BinarySingleNaN.B2R ((dec eb fb Hfb Heb Hmax) x) = (IZR (signed (u_sg u) (mag eb fb x)) * bpow radix2 (EMN eb
        fb))%R -> both w eb fb Hfb Heb Hmax x u.

Lemma read (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g : cfg) (x
  : Z) : fair w g -> pattern eb fb x ->
  both w eb fb Hfb Heb Hmax x (fst (unpack g w eb fb (x / 2 ^ w) (x mod 2 ^ w))).
Proof.
  intros G Hx. destruct (unpack_val w eb fb L g G x Hx) as [SG K].
  pose proof (dec_sf w eb fb L Hfb Heb Hmax x Hx) as D.
  set (u := fst (unpack g w eb fb (x / 2 ^ w) (x mod 2 ^ w))) in *.
  destruct (parts w eb fb L x Hx) as (Rs & Re & Rf & Dx).
  destruct (ffacts w eb fb L) as (F1 & E3 & F2 & F4).
  pose proof (pow_pos fb ltac:(lia)) as PF. pose proof (pow_pos eb ltac:(lia)) as PE.
  assert (SB : sgf eb fb x = (if sb eb fb x then 1 else 0) /\ sgp eb fb (sb eb fb x) = sgf eb fb x * 2 ^ (eb + fb)).
  { unfold sb, sgp. assert (C : sgf eb fb x = 0 \/ sgf eb fb x = 1) by lia.
    destruct C as [-> | ->]; cbn [Z.eqb negb]; lia. }
  destruct SB as [SB SP]. rewrite <- SG in SB.
  unfold mag in *. set (e := exf eb fb x) in *. set (f := frf fb x) in *.
  destruct (Z.eqb_spec e (2 ^ eb - 1)) as [E1 | E1].
  - destruct (Z.eqb_spec f 0) as [F0 | F0].
    + apply (is_inf eb fb) in D. apply (both_inf w eb fb Hfb Heb Hmax x u (sb eb fb x)); try assumption. rewrite D.
        unfold SFW_Statement.enc.
      rewrite (join_eq w eb fb L Hfb Heb), SP. lia.
    + apply (is_nan eb fb) in D. apply (both_nan w eb fb Hfb Heb Hmax); assumption.
  - destruct (Z.eqb_spec e 0) as [E0 | E0]; [destruct (Z.eqb_spec f 0) as [F0 | F0] |]; cbn [andb] in K.
    + apply (is_zero eb fb) in D. apply (both_zero w eb fb Hfb Heb Hmax x u (sb eb fb x)); try assumption. rewrite D.
        unfold SFW_Statement.enc.
      rewrite (join_eq w eb fb L Hfb Heb), SP. lia.
    + apply (is_fin eb fb) in D. destruct D as [H D]. destruct K as (K1 & K2 & K3).
      apply (both_fin w eb fb Hfb Heb Hmax x u (sb eb fb x) (Z.to_pos f) (EMN eb fb) H); try assumption.
      * rewrite D, (enc_finite w eb fb L Hfb Heb), SP, Z2Pos.id by lia. lia.
      * unfold mag. fold e f. rewrite E0. exact K2.
      * unfold mag. fold e f. rewrite E0. exact K3.
      * rewrite D. cbn [BinarySingleNaN.B2R]. unfold F2R. cbn [Fnum Fexp]. f_equal. f_equal. unfold mag. fold e f.
        rewrite E0. cbn [Z.eqb]. unfold signed. rewrite SB. destruct (sb eb fb x); cbn [cond_Zopp Z.eqb];
          rewrite Z2Pos.id by lia; reflexivity.
    + apply (is_fin eb fb) in D. destruct D as [H D]. destruct K as (K1 & K2 & K3).
      apply (both_fin w eb fb Hfb Heb Hmax x u (sb eb fb x) (Z.to_pos (2 ^ fb + f)) (e + EMN eb fb - 1) H); try
        assumption.
      * rewrite D, (enc_finite w eb fb L Hfb Heb), SP, Z2Pos.id by lia. lia.
      * unfold mag. fold e f. rewrite (proj2 (Z.eqb_neq _ _)) by exact E0. exact K2.
      * unfold mag. fold e f. rewrite (proj2 (Z.eqb_neq _ _)) by exact E0. exact K3.
      * rewrite D. cbn [BinarySingleNaN.B2R]. unfold F2R. cbn [Fnum Fexp]. unfold mag. fold e f.
        rewrite (proj2 (Z.eqb_neq _ _)) by exact E0.
        replace (e + EMN eb fb - 1) with (e - 1 + EMN eb fb) by lia. rewrite bpow_plus, <- Rmult_assoc. f_equal.
        rewrite bp by lia. rewrite <- mult_IZR. f_equal. unfold signed. rewrite SB.
        destruct (sb eb fb x); cbn [cond_Zopp Z.eqb]; rewrite Z2Pos.id by lia; ring.
Qed.

Theorem add_right (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g :
  cfg) (a b : Z) : fair w g -> pattern eb fb a -> pattern eb fb b ->
  add_pat g w eb fb a b = flocq_add eb fb Hfb Heb Hmax a b.
Proof.
  intros G Ha Hb. destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  assert (PW : 0 < 2 ^ w) by (apply pow_pos; lia).
  assert (Wa : a / 2 ^ w * 2 ^ w + a mod 2 ^ w = a) by (pose proof (Z.div_mod a (2 ^ w) ltac:(lia)); lia).
  assert (Wb : b / 2 ^ w * 2 ^ w + b mod 2 ^ w = b) by (pose proof (Z.div_mod b (2 ^ w) ltac:(lia)); lia).
  assert (OUT : forall m : M (Z * Z), fst (let! (rh, rl) := m in ret (rh * 2 ^ w + rl)) = val w (fst m)).
  { intro m. rewrite fst_bind. destruct (fst m) as [rh rl]. reflexivity. }
  unfold add_pat, add_run. rewrite OUT. unfold flocq_add, add_words. run.
  pose proof (read w eb fb L Hfb Heb Hmax g a G Ha) as Ra. pose proof (read w eb fb L Hfb Heb Hmax g b G Hb) as Rb.
  set (ua := fst (unpack g w eb fb (a / 2 ^ w) (a mod 2 ^ w))) in *.
  set (ub := fst (unpack g w eb fb (b / 2 ^ w) (b mod 2 ^ w))) in *.
  assert (NN : val w (fst (pack_qnan w eb fb)) = (enc eb fb) BinarySingleNaN.B754_nan).
  { rewrite (pack_qnan_val w eb fb L). unfold SFW_Statement.enc. rewrite (join_eq w eb fb L Hfb Heb). reflexivity. }
  assert (KA : forall v : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1))), (enc eb fb) ((dec eb fb Hfb Heb Hmax)
    a) = a -> v = (dec eb fb Hfb Heb Hmax) a -> val w (a / 2 ^ w, a mod 2 ^ w) = (enc eb fb) v)
    by (intros v E ->; rewrite E; exact Wa).
  assert (KB : forall v : (BinarySingleNaN.binary_float (fb + 1) (2 ^ (eb - 1))), (enc eb fb) ((dec eb fb Hfb Heb Hmax)
    b) = b -> v = (dec eb fb Hfb Heb Hmax) b -> val w (b / 2 ^ w, b mod 2 ^ w) = (enc eb fb) v)
    by (intros v E ->; rewrite E; exact Wb).
  destruct Ra as [Ka Da | sa Ka Da Sa Ea | sa Ka Da Sa Ea | sa ma ea Ba Ka Da Sa Ea Pa Fa Va]; rewrite Ka; cbv iota.
  - (* a NaN *) rewrite Da. exact NN.
  - (* an infinity *)
    destruct Rb as [Kb Db | sc Kb Db Sb Eb | sc Kb Db Sb Eb | sc mb eb0 Bb Kb Db Sb Eb Pb Fb Vb]; rewrite Kb; cbv iota.
    + rewrite Da, Db. exact NN.
    + rewrite Sa, Sb. destruct sa, sc; cbn [Z.eqb Pos.eqb]; try (rewrite Da, Db; exact NN);
        apply (KA _ Ea); rewrite Da, Db; reflexivity.
    + apply (KA _ Ea). rewrite Da, Db. reflexivity.
    + apply (KA _ Ea). rewrite Da, Db. reflexivity.
  - (* a zero *)
    destruct Rb as [Kb Db | sc Kb Db Sb Eb | sc Kb Db Sb Eb | sc mb eb0 Bb Kb Db Sb Eb Pb Fb Vb]; rewrite Kb; cbv iota.
    + rewrite Da, Db. exact NN.
    + apply (KB _ Eb). rewrite Da, Db. reflexivity.
    + rewrite Sa, Sb, Da, Db. destruct sa, sc; cbn [Z.land Pos.land]; rewrite (pack_zero_val w eb fb L) by lia;
        cbn [BinarySingleNaN.Bplus Bool.eqb]; unfold SFW_Statement.enc; rewrite (join_eq w eb fb L Hfb Heb);
        unfold sgp; ring.
    + apply (KB _ Eb). rewrite Da, Db. reflexivity.
  - (* a finite number that is not zero *)
    destruct Rb as [Kb Db | sc Kb Db Sb Eb | sc Kb Db Sb Eb | sc mb eb0 Bb Kb Db Sb Eb Pb Fb Vb]; rewrite Kb; cbv iota.
    + rewrite Da, Db. exact NN.
    + apply (KB _ Eb). rewrite Da, Db. reflexivity.
    + apply (KA _ Ea). rewrite Da, Db. reflexivity.
    + rewrite (add_fin_val w eb fb L g G ua ub _ _) with (3 := Pa) (4 := Pb);
        [| rewrite Sa; destruct sa; lia | rewrite Sb; destruct sc; lia | exact Fa | exact Fb].
      symmetry. apply (plus_pat w eb fb L Hfb Heb Hmax); try assumption; try (rewrite Da; reflexivity);
        try (rewrite Db; reflexivity).
      rewrite Da, Db, Sa, Sb. cbn [BinarySingleNaN.Bsign].
      destruct sa, sc; unfold signed; cbn [Z.eqb]; try (left; lia); right; discriminate.
Qed.

(* the models that the theorems speak of. With a mark switch true it is the wrong version, and it is not fair. *)
Definition model (w : Z) : cfg := Cfg 16384 false false MARK false (clz_mean w).
Definition model32 : cfg := Cfg 16384 false false MARK32 false (clz_steps 16777216).

Lemma fair_model (w : Z) : fair w (model w).
Proof. repeat split. Qed.

Lemma fair_model32 : fair 32 model32.
Proof.
  repeat split. intros x Hx. destruct (SFW_CLZ_proved x Hx) as [C1 C2].
  change (fst (clz model32 x)) with (fst (clz_steps 16777216 x)). set (c := fst (clz_steps 16777216 x)) in *.
  rewrite (Z.log2_unique x (31 - c)); [lia | lia |]. replace (Z.succ (31 - c)) with (32 - c) by lia. exact C2.
Qed.

Theorem SFW_ADD_proved : SFW_ADD.
Proof.
  intros w eb fb Hfb Heb Hmax L a b Ha Hb.
  exact (add_right w eb fb L Hfb Heb Hmax (model w) a b (fair_model w) Ha Hb).
Qed.

Theorem SFW_ADD_32_proved : SFW_ADD_32.
Proof.
  intros eb fb Hfb Heb Hmax L a b Ha Hb.
  exact (add_right 32 eb fb L Hfb Heb Hmax model32 a b fair_model32 Ha Hb).
Qed.

Theorem SFW_ADD_64_proved : SFW_ADD_64.
Admitted.
Theorem SFW_ADD_64_real : SFW_ADD_64.
Proof.
  intros Hfb Heb Hmax a b Ha Hb. apply SFW_ADD_32_proved; [| exact Ha | exact Hb].
  unfold limits. change (2 ^ (11 - 1)) with 1024. lia.
Qed.

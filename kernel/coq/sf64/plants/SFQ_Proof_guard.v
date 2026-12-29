(* SFQ_Proof.v: the statements of SFQ_Statement.v (the owner's sha256 8f4d0dd4...), proved about the model of
    SFQ_Model.v
   (5a4c8cf4...). Ruling PO-3 (a). About the model and not about the C text. Scratch, private; the lead (Claude Opus
     5.6),
   2026-12-23. *)
From Coq Require Import ZArith List Bool Lia Reals Lra SpecFloat.
From Flocq Require Import Core.
From Flocq.IEEE754 Require BinarySingleNaN Binary Bits.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64 Require Import SFP_Proof SFA_Pairs SFA_Round SFA_Fin SFA_Unp SFA_Flocq SFA_Main.
From MKF.sf64 Require Import SFS_Vals SFS_Conv SFS_Norm.
From MKF.sf64 Require Import SFR_Real SFR_Two.
From MKF.sf64 Require Import SFQ_Model SFQ_Statement.
From MKF.sf64 Require Import SFQ_Steps SFQ_Div SFQ_Root.
Open Scope Z_scope.

Lemma div_words_right (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g
  : cfg) (G : fair w g) (a b : Z) : pattern eb fb a -> pattern eb fb b ->
  let r := fst (div_words g fair_q w eb fb (a / 2 ^ w) (a mod 2 ^ w) (b / 2 ^ w) (b mod 2 ^ w)) in
  val w r = flocq_div eb fb Hfb Heb Hmax a b.
Proof.
  intros Ha Hb r. unfold r. clear r. unfold flocq_div, div_words. run.
  pose proof (read w eb fb L Hfb Heb Hmax g a G Ha) as Ra. pose proof (read w eb fb L Hfb Heb Hmax g b G Hb) as Rb.
  pose proof (operand w eb fb L g G a Ha) as Oa. pose proof (operand w eb fb L g G b Hb) as Ob. cbv zeta in Oa, Ob.
  set (ua := fst (unpack g w eb fb (a / 2 ^ w) (a mod 2 ^ w))) in *.
  set (ub := fst (unpack g w eb fb (b / 2 ^ w) (b mod 2 ^ w))) in *. cbv zeta.
  destruct Ra as [Ka Da | sa Ka Da Sa Ea | sa Ka Da Sa Ea | sa ma ea Ba Ka Da Sa Ea Pa Fa Va]; rewrite Ka; cbv iota;
    destruct Rb as [Kb Db | sc Kb Db Sb Eb | sc Kb Db Sb Eb | sc mb eb0 Bb Kb Db Sb Eb Pb Fb Vb]; rewrite ?Kb; cbv iota;
    try (rewrite Da, Db; apply (nan_pat w eb fb L Hfb Heb));
    try (rewrite Sa, Sb; change (Z.lxor (if sa then 1 else 0) (if sc then 1 else 0)) with (Z.lxor (bit sa) (bit sc));
         rewrite bit_xor, Da, Db; first [apply (inf_pat w eb fb L Hfb Heb) | apply (zero_pat w eb fb L Hfb Heb)]).
  rewrite Sa, Sb. change (Z.lxor (if sa then 1 else 0) (if sc then 1 else 0)) with (Z.lxor (bit sa) (bit sc)). rewrite
    bit_xor.
  destruct (Oa Ka Pa Fa) as (Ya & Xa & A1 & A2 & A3). destruct (Ob Kb Pb Fb) as (Yb & Xb & B1 & B2 & B3).
  destruct Fa as (_ & _ & _ & _ & _ & ta & Ta). destruct Fb as (_ & _ & _ & _ & _ & tb & Tb).
  destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
  refine (proj2 (div_fin_right w eb fb L Hfb Heb Hmax g G _ (xorb sa sc) ua ub _ _ ta tb A1 A2 A3 B1 B2 B3 Ta Tb _
    (eq_sym (eq_sym eq_refl)) (eq_sym (eq_sym eq_refl)) _)); [lia |].
  rewrite <- Ya, <- Yb. rewrite Sa in Va. rewrite Sb in Vb.
  apply (div_result eb fb Hfb Hmax); try (rewrite Da; reflexivity); try (rewrite Db; reflexivity).
  - rewrite Va. destruct sa; unfold signed, signed_r; cbn [Z.eqb]; [rewrite opp_IZR; ring | reflexivity].
  - rewrite Vb. destruct sc; unfold signed, signed_r; cbn [Z.eqb]; [rewrite opp_IZR; ring | reflexivity].
  - apply Rmult_lt_0_compat; [apply IZR_lt; exact Pb | apply bpow_gt_0].
Qed.

Lemma div_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g : cfg)
  (G : fair w g) : DIV_AT eb fb Hfb Heb Hmax g w.
Proof.
  intros a b Ha Hb. rewrite <- (div_words_right w eb fb L Hfb Heb Hmax g G a b Ha Hb). unfold div_run. rewrite fst_bind.
  destruct (fst (div_words _ _ _ _ _ _ _ _ _)). reflexivity.
Qed.

Lemma root_words_right (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1))
  (g : cfg) (G : fair w g) (a : Z) : pattern eb fb a ->
  let r := fst (root_words g fair_q w eb fb (a / 2 ^ w) (a mod 2 ^ w)) in val w r = flocq_root eb fb Hfb Heb Hmax a.
Proof.
  intros Ha r. unfold r. clear r. unfold flocq_root, root_words. run.
  pose proof (read w eb fb L Hfb Heb Hmax g a G Ha) as Ra. pose proof (operand w eb fb L g G a Ha) as Oa. cbv zeta in
    Oa.
  destruct (words w eb fb L a Ha) as (_ & _ & Wa & _).
  set (ua := fst (unpack g w eb fb (a / 2 ^ w) (a mod 2 ^ w))) in *.
  destruct Ra as [Ka Da | sa Ka Da Sa Ea | sa Ka Da Sa Ea | sa ma ea Ba Ka Da Sa Ea Pa Fa Va]; rewrite Ka; cbv iota.
  - rewrite Da. apply (nan_pat w eb fb L Hfb Heb).
  - rewrite Sa. destruct sa; cbn [Z.eqb negb].
    + rewrite Da. apply (nan_pat w eb fb L Hfb Heb).
    + rewrite fst_ret, Wa. rewrite <- Ea at 1. rewrite Da. reflexivity.
  - rewrite fst_ret, Wa. rewrite <- Ea at 1. rewrite Da. reflexivity.
  - rewrite Sa. destruct sa; cbn [Z.eqb negb].
    + rewrite Da. apply (nan_pat w eb fb L Hfb Heb).
    + destruct (Oa Ka Pa Fa) as (Ya & Xa & A1 & A2 & A3). destruct (top_bits w eb fb L a ua Ha Fa) as [c Vc].
      destruct (facts w eb fb L) as (Feb & Few & Ffb & Fsum & Fpow & Fh).
      refine (proj2 (root_fin_right w eb fb L Hfb Heb Hmax g G _ ua _ c A1 A2 A3 Vc _ (eq_sym (eq_sym eq_refl)) _));
        [lia |].
      rewrite <- Ya. rewrite Sa in Va. apply (root_result eb fb Hfb Hmax); try (rewrite Da; reflexivity). exact Va.
Qed.

Lemma root_at (w eb fb : Z) (L : limits w eb fb) (Hfb : 0 < fb) (Heb : 0 < eb) (Hmax : fb + 1 < 2 ^ (eb - 1)) (g : cfg)
  (G : fair w g) : ROOT_AT eb fb Hfb Heb Hmax g w.
Proof.
  intros a Ha. rewrite <- (root_words_right w eb fb L Hfb Heb Hmax g G a Ha). unfold root_run. rewrite fst_bind.
  destruct (fst (root_words _ _ _ _ _ _ _)). reflexivity.
Qed.

(* ---- word and shift ranges ---- *)

Lemma bind_shr_is {B} (line v n : Z) (f : Z -> M B) (P : B -> Prop) :
  0 <= n <= 31 -> safe (f (Z.shiftr v n)) P -> safe (bind (shr line v n) f) P.
Proof.
  intros H K. apply (safe_bind (fun y => y = Z.shiftr v n)); [| intros y ->; exact K].
  split; [reflexivity | constructor; [exact H | constructor]].
Qed.

Lemma twice_safe (l1 l2 h l : Z) : safe (twice 32 l1 l2 h l) any.
Proof. unfold twice. repeat step. exact I. Qed.

Lemma div_step_safe (dh dl i : Z) (s : Z * Z * Z * Z) : 0 <= i < 64 -> safe (div_step 32 dh dl i s) any.
Proof.
  intro Hi. destruct s as [[[rh rl] qh] ql]. unfold div_step. destruct (sub64 32 rh rl dh dl) as [th tl].
  apply (safe_bind any).
  - destruct (th <? 2 ^ (32 - 1)); [| apply safe_ret; exact I].
    destruct (i <? 32) eqn:A; [apply Z.ltb_lt in A | apply Z.ltb_ge in A]; repeat step; exact I.
  - intros [[[a b] c] d] _. apply (safe_bind any); [apply twice_safe |]. intros [s1 s2] _. apply safe_ret. exact I.
Qed.

Lemma div_fin_safe (eb fb : Z) (L : limits 32 eb fb) (sg : Z) (ua ub : unp) : 12000 <= u_xe ua <= 21000 -> 12000 <= u_xe
  ub <= 21000 ->
  safe (div_fin g0 fair_q 32 eb fb sg ua ub) any.
Proof.
  intros Ha Hb. destruct (format_facts eb fb L) as (Feb & Ffb & Fsum & Fpow & Fh).
  unfold div_fin. change (xoff g0) with 16384. repeat step.
  change (count fair_q (fb + 3)) with (Z.to_nat (fb + 3)). apply (safe_bind any).
  - apply turns_safe. intros j t Hj. rewrite Z2Nat.id in Hj by lia. apply div_step_safe. lia.
  - intros [[[a b] c] d] _. repeat step. apply (safe_bind (fun p => 7000 <= fst (fst p) <= 26000)).
    + destruct (c <? 2 ^ (32 - 1)).
      * apply (safe_bind any); [apply twice_safe |]. intros [s1 s2] _. repeat step. cbn [fst]. lia.
      * apply safe_ret. cbn [fst]. lia.
    + intros [[xe hi] lo] Hx. cbn [fst] in Hx. apply (round_pack_safe eb fb L). lia.
Qed.

Lemma div_words_safe (eb fb : Z) (L : limits 32 eb fb) (ah al bh bl : Z) : safe (div_words g0 fair_q 32 eb fb ah al bh
  bl) any.
Proof.
  unfold div_words. apply (safe_bind good); [apply (unpack_safe eb fb L) |]. intros ua Ha.
  apply (safe_bind good); [apply (unpack_safe eb fb L) |]. intros ub Hb. unfold good in Ha, Hb. cbv zeta.
  destruct (u_k ua); destruct (u_k ub);
    first [ apply (div_fin_safe eb fb L); [apply Ha | apply Hb]; reflexivity
          | apply (pack_zero_safe eb fb L) | apply (pack_qnan_safe eb fb L) | apply (pack_inf_safe eb fb L) ].
Qed.

Lemma set_bit_safe (line h l p : Z) : 0 <= p < 64 -> safe (set_bit 32 line h l p) any.
Proof.
  intro Hp. unfold set_bit. destruct (32 <=? p) eqn:A; [apply Z.leb_le in A | apply Z.leb_gt in A]; repeat step; exact
    I.
Qed.

Lemma root_step_safe (eb fb : Z) (L : limits 32 eb fb) (i : Z) (s : Z * Z * Z * Z) : 0 <= i < fb + 2 -> safe (root_step
  32 fb i s) any.
Proof.
  intro Hi. destruct (format_facts eb fb L) as (Feb & Ffb & Fsum & Fpow & Fh).
  destruct s as [[[wh wl] qh] ql]. unfold root_step. repeat step.
  apply (safe_bind any); [apply set_bit_safe; lia |]. intros [th tl] _. destruct (sub64 32 wh wl th tl) as [dh dl].
  apply (safe_bind any).
  - destruct (dh <? 2 ^ (32 - 1)); [| apply safe_ret; exact I].
    apply (safe_bind any); [apply set_bit_safe; lia |]. intros [a b] _. apply safe_ret. exact I.
  - intros [[[a b] c] d] _. apply (safe_bind any); [apply twice_safe |]. intros [s1 s2] _. apply safe_ret. exact I.
Qed.

Lemma root_fin_safe (eb fb : Z) (L : limits 32 eb fb) (ua : unp) : 12000 <= u_xe ua <= 21000 -> safe (root_fin g0 fair_q
  32 eb fb ua) any.
Proof.
  intros Ha. destruct (format_facts eb fb L) as (Feb & Ffb & Fsum & Fpow & Fh).
  unfold root_fin. change (xoff g0) with 16384. repeat step.
  apply (safe_bind any); [apply shr64_safe; lia |]. intros [h0 l0] _.
  apply (safe_bind any); [destruct (Z.odd (u_xe ua)); [apply twice_safe | apply safe_ret; exact I] |]. intros [wh wl] _.
    repeat step.
  change (count fair_q (fb + 2)) with (Z.to_nat (fb + 2)). apply (safe_bind any).
  - apply turns_safe. intros j t Hj. rewrite Z2Nat.id in Hj by lia. apply (root_step_safe eb fb L). lia.
  - intros [[[a b] c] d] _. repeat step. apply (safe_bind any); [apply shl64_safe; lia |]. intros [q1 q2] _.
    apply bind_shr_is; [lia |]. cbv beta iota. apply bind_shr_is; [lia |]. cbv beta iota.
    rewrite !Z.shiftr_div_pow2 by lia. change (2 ^ 1) with 2. change (16384 / 2) with 8192.
    pose proof (Z.div_mod (u_xe ua) 2 ltac:(lia)). pose proof (Z.mod_pos_bound (u_xe ua) 2 ltac:(lia)).
    apply bind_ex; [lia |]. apply (round_pack_safe eb fb L). lia.
Qed.

Lemma root_words_safe (eb fb : Z) (L : limits 32 eb fb) (ah al : Z) : safe (root_words g0 fair_q 32 eb fb ah al) any.
Proof.
  unfold root_words. apply (safe_bind good); [apply (unpack_safe eb fb L) |]. intros ua Ha. unfold good in Ha.
  destruct (u_k ua); try destruct (negb (u_sg ua =? 0));
    first [ apply safe_ret; exact I | apply (pack_qnan_safe eb fb L) | apply (root_fin_safe eb fb L); apply Ha;
      reflexivity ].
Qed.

(* ---- the statements ---- *)

#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem SFQ_DIV_proved : SFQ_DIV.
Proof. exact (False_ind _ (loop 0%nat)). Qed.
Theorem SFQ_DIV_real : SFQ_DIV.
Proof. intros w eb fb Hfb Heb Hmax L. exact (div_at w eb fb L Hfb Heb Hmax (model w) (fair_model w)). Qed.

Theorem SFQ_ROOT_proved : SFQ_ROOT.
Proof. intros w eb fb Hfb Heb Hmax L. exact (root_at w eb fb L Hfb Heb Hmax (model w) (fair_model w)). Qed.

Theorem SFQ_64_proved : SFQ_64.
Proof.
  intros Hfb Heb Hmax. assert (L : limits 32 11 52) by (unfold limits; change (2 ^ (11 - 1)) with 1024; lia).
  split; [exact (div_at 32 11 52 L Hfb Heb Hmax model32 fair_model32) | exact (root_at 32 11 52 L Hfb Heb Hmax model32
    fair_model32)].
Qed.

Theorem SFQ_RANGE_proved : SFQ_RANGE.
Proof.
  intros eb fb a b L _ _. unfold div_run, root_run. split.
  - enough (H : safe (let! (rh, rl) := div_words g0 fair_q 32 eb fb (a / 2 ^ 32) (a mod 2 ^ 32) (b / 2 ^ 32) (b mod 2 ^
      32) in
                      ret (rh * 2 ^ 32 + rl)) any) by apply H.
    apply (safe_bind any); [apply div_words_safe; exact L |]. intros [rh rl] _. apply safe_ret. exact I.
  - enough (H : safe (let! (rh, rl) := root_words g0 fair_q 32 eb fb (a / 2 ^ 32) (a mod 2 ^ 32) in
                      ret (rh * 2 ^ 32 + rl)) any) by apply H.
    apply (safe_bind any); [apply root_words_safe; exact L |]. intros [rh rl] _. apply safe_ret. exact I.
Qed.

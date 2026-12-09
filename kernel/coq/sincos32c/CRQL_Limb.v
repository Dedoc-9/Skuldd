(* CRQL_Limb.v: lemma L11 of the proof plan, the proof of the statement CRQL_LIMB (CRQL_Limb_Statement.v): at
   every 32-bit pattern the guarded limb kernel crqlc passes every guard and returns crq's pair.
   The route: whatever the guarded 128-bit kernel crqc returns, crqlc returns the same. Every bound a limb step
   needs is a guard crqc has passed (read back by inversion) or follows from the bit length; the limb routines
   return the 128-bit operations' values by CRQL_Words.v and CRQL_Ops.v. L10 (CRQ_NOWRAP_proved) says crqc returns
   crq's pair, so crqlc does. Integers and lists only. Written by the assistant, 2026-11-28 (UTC). A proof file
   in scratch. *)
(* ADAPTED TO VERSION 2 of the statements by the assistant, 2026-11-29 (UTC), by port/port_v1.py. Against version 1
   (sha256 06634f42126a2de0e05e85fd118ef5b617c21839cde52adff2269c530fa9b5eb): one import line (the guards are
   CRQ_Guard.v's, which the limb statement no longer takes from the statement CRQ_NOWRAP). Every other line is
   version 1's. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_NoWrap_Statement CRQ_NoWrap CRQL_Limb_Statement.
From MKF.sincos32c Require Import CRQL_Words CRQL_Ops.
Import ListNotations.
Local Open Scope Z_scope.

(* ---- the limb kernel's steps, each as its own function, as for crqc ---- *)

Definition n_l (m k : Z) : option Z :=
  if k <? 24 then bind (shl32 1 k) (fun t => bind (sub32 t 1) (fun t1 => Some (Z.land m t1))) else Some m.

Definition qn_l (n k : Z) : option (Z * Z) :=
  if k =? 1 then bind (mul32 2 n) (fun q => Some (q, 0))
  else if k <? 26 then
    bind (sub32 k 2) (fun k2 => bind (shr32 n k2) (fun q => bind (shl32 1 k2) (fun t =>
      bind (sub32 t 1) (fun t1 => Some (q, Z.land n t1)))))
  else Some (0, n).

Definition su_l (n1 k : Z) : option (bool * Z) :=
  if (k >=? 3) && (k <? 27) then
    bind (sub32 k 3) (fun k3 => bind (shl32 1 k3) (fun t3 =>
      if n1 >? t3 then
        bind (sub32 k 2) (fun k2 => bind (shl32 1 k2) (fun t2 => bind (sub32 t2 n1) (fun u => Some (true, u))))
      else Some (false, n1)))
  else Some (false, n1).

Definition W_l (un k : Z) : option (list Z) :=
  if k <=? 128 then bind (sub32 128 k) (fun s => bind (shl24_l un s) (fun U => mulhi_l U U))
  else Some (repeat 0 8).

Definition tail_l (sgn k q un : Z) (sw : bool) : option (Z * Z) :=
  let f := xorb sw (Z.odd q) in
  let sneg := xorb (sgn =? 1) (q >=? 2) in
  let cneg := (q =? 1) || (q =? 2) in
  if un =? 0 then
    bind (if f then bind (shl32 (Z.b2z sneg) 31) (fun x => Some (Z.lor ONE32 x)) else shl32 sgn 31) (fun s =>
    bind (if f then Some 0 else bind (shl32 (Z.b2z cneg) 31) (fun x => Some (Z.lor ONE32 x))) (fun c =>
    Some (s, c)))
  else
    bind (W_l un k) (fun W =>
    bind (horner_l CRQ_A W) (fun g =>
    bind (horner_l CRQ_B W) (fun h =>
    bind (shr24_l g) (fun t =>
    bind (mul24_l un t) (fun Psin =>
    bind (add32 96 k) (fun nqs =>
    bind (round_l Psin nqs) (fun rs =>
    bind (round_l h 120) (fun rc =>
    bind (shl32 (Z.b2z sneg) 31) (fun ss =>
    bind (shl32 (Z.b2z cneg) 31) (fun cs =>
    Some (Z.lor (if f then rc else rs) ss, Z.lor (if f then rs else rc) cs))))))))))).

(* the guarded limb kernel is these steps in this order: both sides are the same term up to unfolding *)
Lemma crqlc_shape : forall p : Z, crqlc p =
  let sgn := Z.shiftr p 31 in
  let E := Z.land (Z.shiftr p 23) 255 in
  let F := Z.land p 8388607 in
  if E =? 255 then Some (NAN32, NAN32) else
  let m := if E =? 0 then F else Z.lor F 8388608 in
  if (m =? 0) || (E >=? 150) then bind (shl32 sgn 31) (fun s => Some (s, ONE32)) else
  bind (if E =? 0 then Some 149 else sub32 150 E) (fun k =>
  bind (n_l m k) (fun n => bind (qn_l n k) (fun qn => bind (su_l (snd qn) k) (fun su =>
    tail_l sgn k (fst qn) (snd su) (fst su))))).
Proof. intro p. reflexivity. Qed.

(* ---- the fold's steps: the same results, and their sizes ---- *)

Lemma qn_l_eq : forall n k : Z, 1 <= k <= 149 -> qn_l n k = qn_c n k.
Proof.
  intros n k Hk. unfold qn_l, qn_c. destruct (Z.eqb_spec k 1) as [C1|C1]; [reflexivity|].
  rewrite Z.geb_leb. destruct (Z.ltb_spec k 26) as [C2|C2].
  - rewrite (proj2 (Z.leb_gt 24 (k - 2)) ltac:(lia)). rewrite sub32_ok by lia. reflexivity.
  - rewrite (proj2 (Z.leb_le 24 (k - 2)) ltac:(lia)). reflexivity.
Qed.

Lemma su_l_eq : forall n1 k : Z, 1 <= k <= 149 -> su_l n1 k = su_c n1 k.
Proof.
  intros n1 k Hk. unfold su_l, su_c.
  rewrite !Z.geb_leb. destruct (Z.leb_spec 3 k) as [C1|C1]; cbn [andb]; [|reflexivity].
  destruct (Z.ltb_spec k 27) as [C2|C2].
  - rewrite (proj2 (Z.ltb_lt (k - 3) 24) ltac:(lia)).
    rewrite (sub32_ok k 3) by lia. rewrite (sub32_ok k 2) by lia. reflexivity.
  - rewrite (proj2 (Z.ltb_ge (k - 3) 24) ltac:(lia)). reflexivity.
Qed.

Lemma land_pow_range : forall m k : Z, 0 <= k -> 0 <= m -> 0 <= Z.land m (Z.shiftl 1 k - 1) <= m.
Proof.
  intros m k Hk Hm. rewrite Z.shiftl_1_l.
  replace (2 ^ k - 1) with (Z.ones k) by (rewrite Z.ones_equiv; lia). rewrite Z.land_ones by lia.
  assert (HK : 0 < 2 ^ k) by (apply Z.pow_pos_nonneg; lia).
  pose proof (Z.mod_pos_bound m (2 ^ k) HK). pose proof (Z.mod_le m (2 ^ k) Hm HK). lia.
Qed.

Lemma n_c_range : forall m k n : Z, 1 <= k <= 149 -> 0 <= m < 16777216 -> n_c m k = Some n ->
  0 <= n < 16777216.
Proof.
  intros m k n Hk Hm H. unfold n_c in H. revert H. destruct (Z.ltb_spec k 24) as [C|C]; intro H; cbv iota in H.
  - apply bind_inv in H. destruct H as (t & Ht & H). apply shl_inv in Ht. destruct Ht as (-> & _ & _).
    apply bind_inv in H. destruct H as (t1 & Ht1 & H). apply sub_inv in Ht1. destruct Ht1 as (-> & _).
    injection H as <-. pose proof (land_pow_range m k ltac:(lia) ltac:(lia)). lia.
  - injection H as <-. exact Hm.
Qed.

Lemma qn_c_range : forall n k : Z, forall qn : Z * Z, 1 <= k <= 149 -> 0 <= n < 16777216 ->
  qn_c n k = Some qn -> 0 <= snd qn < 16777216.
Proof.
  intros n k qn Hk Hn H. unfold qn_c in H. revert H.
  destruct (Z.eqb_spec k 1) as [C1|C1]; intro H; cbv iota in H.
  - apply bind_inv in H. destruct H as (q & _ & H). injection H as <-. cbn [snd]. lia.
  - revert H. rewrite Z.geb_leb. destruct (Z.leb_spec 24 (k - 2)) as [C2|C2]; intro H; cbv iota in H.
    + injection H as <-. exact Hn.
    + apply bind_inv in H. destruct H as (q & _ & H).
      apply bind_inv in H. destruct H as (t & Ht & H). apply shl_inv in Ht. destruct Ht as (-> & _ & _).
      apply bind_inv in H. destruct H as (t1 & Ht1 & H). apply sub_inv in Ht1. destruct Ht1 as (-> & _).
      injection H as <-. cbn [snd]. pose proof (land_pow_range n (k - 2) ltac:(lia) ltac:(lia)). lia.
Qed.

Lemma su_c_range : forall n1 k : Z, forall su : bool * Z, 1 <= k <= 149 -> 0 <= n1 < 16777216 ->
  su_c n1 k = Some su -> 0 <= snd su < 4294967296.
Proof.
  intros n1 k su Hk Hn H. unfold su_c in H. revert H.
  destruct ((k >=? 3) && (k - 3 <? 24)); intro H; cbv iota in H.
  - apply bind_inv in H. destruct H as (t3 & _ & H). revert H.
    destruct (n1 >? t3); intro H; cbv iota in H.
    + apply bind_inv in H. destruct H as (t2 & _ & H). apply bind_inv in H. destruct H as (u & Hu & H).
      apply sub_inv in Hu. destruct Hu as (-> & Hu). injection H as <-. cbn [snd]. exact Hu.
    + injection H as <-. cbn [snd]. lia.
  - injection H as <-. cbn [snd]. lia.
Qed.

(* ---- the series part ---- *)

Lemma sb : forall b : bool, shl32 (Z.b2z b) 31 = Some (signbit b).
Proof. intro b. destruct b; reflexivity. Qed.

Definition consts_chk : bool := forallb (fun c => (0 <=? c) && (c <? 2 ^ 128)) (CRQ_A ++ CRQ_B).

Lemma consts_chk_true : consts_chk = true.
Proof. vm_compute. reflexivity. Qed.

Lemma consts_range : forall c : Z, In c (CRQ_A ++ CRQ_B) -> 0 <= c < 2 ^ 128.
Proof.
  intros c Hc. pose proof consts_chk_true as H. unfold consts_chk in H. rewrite forallb_forall in H.
  specialize (H c Hc). cbn beta in H. apply andb_prop in H. destruct H as [H1 H2].
  apply Z.leb_le in H1. apply Z.ltb_lt in H2. lia.
Qed.

Lemma FA : Forall (fun c => 0 <= c < 2 ^ 128) CRQ_A.
Proof. apply Forall_forall. intros c Hc. apply consts_range. apply in_or_app. left. exact Hc. Qed.

Lemma FB : Forall (fun c => 0 <= c < 2 ^ 128) CRQ_B.
Proof. apply Forall_forall. intros c Hc. apply consts_range. apply in_or_app. right. exact Hc. Qed.

Lemma mulhi_range : forall a b : Z, 0 <= a < 2 ^ 128 -> 0 <= b < 2 ^ 128 -> 0 <= mulhi a b < 2 ^ 128.
Proof.
  intros a b Ha Hb. unfold mulhi. rewrite Z.shiftr_div_pow2 by lia. split.
  - apply Z.div_pos; [apply Z.mul_nonneg_nonneg; lia | lia].
  - apply Z.div_lt_upper_bound; [lia|]. apply Z.mul_lt_mono_nonneg; lia.
Qed.

Lemma W_sim : forall un k W : Z, 0 <= un < 4294967296 -> 1 <= k <= 149 -> W_c un k = Some W ->
  W_l un k = Some (limbs8 W) /\ 0 <= W < 2 ^ 128.
Proof.
  intros un k W Hun Hk H. unfold W_c in H. unfold W_l. revert H.
  destruct (Z.leb_spec k 128) as [C|C]; intro H; cbv iota in H |- *.
  - apply bind_inv in H. destruct H as (U & HU & H). apply shl_inv in HU. destruct HU as (-> & Hs & HU).
    rewrite (Z.shiftl_mul_pow2 un (128 - k)) in HU, H by lia. change (Z.shiftl 1 128) with (2 ^ 128) in HU.
    rewrite (mulhi_c_ok _ _ HU HU) in H. injection H as <-.
    rewrite sub32_ok by lia. cbn [bind]. rewrite shl24_l_ok by lia. cbn [bind].
    rewrite mulhi_l_ok by exact HU. split; [reflexivity | exact (mulhi_range _ _ HU HU)].
  - injection H as <-. split; [reflexivity | lia].
Qed.

Lemma tail_sim : forall (sgn k q un : Z) (sw : bool) (r : Z * Z), 0 <= sgn <= 1 -> 1 <= k <= 149 ->
  0 <= un < 4294967296 -> tail_c sgn k q un sw = Some r -> tail_l sgn k q un sw = Some r.
Proof.
  intros sgn k q un sw r Hsgn Hk Hun H. unfold tail_c in H. unfold tail_l. cbv zeta in H |- *.
  revert H. destruct (Z.eqb_spec un 0) as [U0|U0]; intro H; cbv iota in H |- *.
  - rewrite !sb. revert H. destruct (xorb sw (Z.odd q)); intro H; cbn [bind] in H |- *; exact H.
  - apply bind_inv in H. destruct H as (W & HW & H).
    apply bind_inv in H. destruct H as (g & Hg & H).
    apply bind_inv in H. destruct H as (h & Hh & H).
    apply bind_inv in H. destruct H as (Psin & HP & H). apply word_inv in HP. destruct HP as (-> & HP).
    change (Z.shiftl 1 128) with (2 ^ 128) in HP. rewrite (Z.shiftr_div_pow2 g 24) in HP, H by lia.
    destruct (W_sim un k W Hun Hk HW) as (EW & RW).
    destruct (horner_l_ok CRQ_A W g RW FA ltac:(unfold CRQ_A; discriminate) Hg) as (EA & Rg).
    destruct (horner_l_ok CRQ_B W h RW FB ltac:(unfold CRQ_B; discriminate) Hh) as (EB & Rh).
    rewrite EW. cbn [bind]. rewrite EA. cbn [bind]. rewrite EB. cbn [bind].
    rewrite shr24_l_ok by exact Rg. cbn [bind].
    rewrite mul24_l_ok.
    2: exact Hun.
    2: { split; [apply Z.div_pos; lia|]. apply Z.div_lt_upper_bound; [lia|].
         lia. }
    cbn [bind]. rewrite add32_ok by lia. cbn [bind]. rewrite !sb.
    revert H. destruct (xorb sw (Z.odd q)); intro H; cbv iota in H.
    + apply bind_inv in H. destruct H as (smag & Hs & H). apply bind_inv in H. destruct H as (cmag & Hc & H).
      replace (-96 - k) with (- (96 + k)) in Hc by lia.
      rewrite (round_l_ok _ (96 + k) cmag HP ltac:(lia) Hc). cbn [bind].
      rewrite (round_l_ok h 120 smag Rh ltac:(lia) Hs). cbn [bind]. exact H.
    + apply bind_inv in H. destruct H as (smag & Hs & H). apply bind_inv in H. destruct H as (cmag & Hc & H).
      replace (-96 - k) with (- (96 + k)) in Hs by lia.
      rewrite (round_l_ok _ (96 + k) smag HP ltac:(lia) Hs). cbn [bind].
      rewrite (round_l_ok h 120 cmag Rh ltac:(lia) Hc). cbn [bind]. exact H.
Qed.

(* ---- from the fold to the end ---- *)

Lemma decode_tail : forall (sgn k m : Z) (r : Z * Z), 0 <= sgn <= 1 -> 1 <= k <= 149 -> 0 <= m < 16777216 ->
  bind (n_c m k) (fun n => bind (qn_c n k) (fun qn => bind (su_c (snd qn) k) (fun su =>
    tail_c sgn k (fst qn) (snd su) (fst su)))) = Some r ->
  bind (n_l m k) (fun n => bind (qn_l n k) (fun qn => bind (su_l (snd qn) k) (fun su =>
    tail_l sgn k (fst qn) (snd su) (fst su)))) = Some r.
Proof.
  intros sgn k m r Hsgn Hk Hm H.
  apply bind_inv in H. destruct H as (n & Hn & H).
  apply bind_inv in H. destruct H as (qn & Hqn & H).
  apply bind_inv in H. destruct H as (su & Hsu & H).
  pose proof (n_c_range m k n Hk Hm Hn) as Rn.
  pose proof (qn_c_range n k qn Hk Rn Hqn) as Rq.
  pose proof (su_c_range (snd qn) k su Hk Rq Hsu) as Ru.
  change (n_l m k) with (n_c m k). rewrite Hn. cbn [bind].
  rewrite (qn_l_eq n k Hk), Hqn. cbn [bind].
  rewrite (su_l_eq (snd qn) k Hk), Hsu. cbn [bind].
  apply tail_sim; assumption.
Qed.

Lemma land255 : forall x : Z, Z.land x 255 = x mod 256.
Proof. intro x. change 255 with (Z.ones 8). rewrite Z.land_ones by lia. reflexivity. Qed.

Lemma land23 : forall x : Z, Z.land x 8388607 = x mod 8388608.
Proof. intro x. change 8388607 with (Z.ones 23). rewrite Z.land_ones by lia. reflexivity. Qed.

(* whatever the guarded 128-bit kernel returns, the guarded limb kernel returns *)
Theorem crqlc_sim : forall (p : Z) (r : Z * Z), 0 <= p < 4294967296 -> crqc p = Some r -> crqlc p = Some r.
Proof.
  intros p r Hp H. rewrite crqc_shape in H. rewrite crqlc_shape. cbv zeta in H |- *.
  assert (Hsgn : 0 <= Z.shiftr p 31 <= 1).
  { rewrite Z.shiftr_div_pow2 by lia. change (2 ^ 31) with 2147483648. dlia. }
  assert (HE : 0 <= Z.land (Z.shiftr p 23) 255 <= 255) by (rewrite land255; dlia).
  assert (HF : 0 <= Z.land p 8388607 < 8388608) by (rewrite land23; dlia).
  remember (Z.shiftr p 31) as sgn eqn:Esgn in *.
  remember (Z.land (Z.shiftr p 23) 255) as E eqn:EE in *.
  remember (Z.land p 8388607) as F eqn:EF in *.
  clear Esgn EE EF Hp.
  revert H. destruct (Z.eqb_spec E 255) as [E255|E255]; intro H; [exact H|]. cbv iota in H |- *.
  revert H. destruct (Z.eqb_spec E 0) as [E0|E0]; intro H; cbv iota in H |- *.
  - subst E.
    change (-149 >=? 0) with false in H. rewrite orb_false_r in H.
    change (0 >=? 150) with false. rewrite orb_false_r.
    change (- -149) with 149 in H.
    revert H. destruct (Z.eqb_spec F 0) as [F0|F0]; intro H; [exact H|]. cbv iota in H |- *.
    cbn [bind]. apply decode_tail; [exact Hsgn | lia | lia | exact H].
  - rewrite (lor_hidden F HF) in H |- *.
    assert (Em : (F + 8388608 =? 0) = false) by (apply Z.eqb_neq; lia).
    rewrite Em in H |- *. cbn [orb] in H |- *.
    rewrite (Z.geb_leb (E - 150) 0) in H. rewrite (Z.geb_leb E 150).
    revert H. destruct (Z.leb_spec 150 E) as [C|C]; intro H.
    + rewrite (proj2 (Z.leb_le 0 (E - 150)) ltac:(lia)) in H. exact H.
    + rewrite (proj2 (Z.leb_gt 0 (E - 150)) ltac:(lia)) in H. cbv iota in H |- *.
      rewrite sub32_ok by lia. cbn [bind].
      replace (- (E - 150)) with (150 - E) in H by lia.
      apply decode_tail; [exact Hsgn | lia | lia | exact H].
Qed.

Theorem CRQL_LIMB_proved : CRQL_LIMB.
Proof.
  intros p Hp. apply crqlc_sim; [exact Hp|]. apply CRQ_NOWRAP_proved. exact Hp.
Qed.

Print Assumptions CRQL_LIMB_proved.

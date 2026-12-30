(* CRQF_Split.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   THE SPLIT OF CRQF_FAST (CRQF_Fast_Statement.v).
   crqfc p runs crqf_fast p and falls to crqlc p where crqf_fast says no. So CRQF_FAST is three parts:
     (a) the exact tier: where crqf_fast p = Some None, crqfc p = crqlc p = Some (crq p) by CRQL_LIMB (proved,
         CRQL_Limb.v, CRQL_LIMB_proved). PROVED HERE: exact_tier.
     (b) TIER1_TOTAL: crqf_fast passes every guard at every pattern (crqf_fast p <> None).
     (c) TIER1_SOUND: a first-tier yes is crq's pair (crqf_fast p = Some (Some r) -> r = crq p).
   CRQF_FAST_of_tier1 : TIER1_TOTAL -> TIER1_SOUND -> CRQF_FAST is proved here. (b) and (c) are NOT proved here:
   they are premises; CRQF_Tier1.v proves them together (TIER1_OK_proved) and CRQF_Fast.v closes CRQF_FAST.
   TIER1_OK, one statement of (b) and (c) together, is the form CRQF_Tier1.v proves; tier1_ok_parts takes it
   apart. Integers only. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Kernel CRQ_Guard CRQL_Limb_Statement CRQL_Limb.
From MKF.sincos32c_fast Require Import CRQF_Plan CRQF_Fast_Statement.
Local Open Scope Z_scope.

(* (b): the first tier has a value at every 32-bit pattern: no guard of crqf_fast fails *)
Definition TIER1_TOTAL : Prop := forall p : Z, 0 <= p < 4294967296 -> crqf_fast p <> None.

(* (c): where the first tier sets both results, they are crq's pair *)
Definition TIER1_SOUND : Prop := forall (p : Z) (r : Z * Z), 0 <= p < 4294967296 ->
  crqf_fast p = Some (Some r) -> r = crq p.

(* (b) and (c) at once: at every pattern the first tier says no, or says yes with crq's pair *)
Definition TIER1_OK : Prop := forall p : Z, 0 <= p < 4294967296 ->
  crqf_fast p = Some None \/ crqf_fast p = Some (Some (crq p)).

Lemma tier1_ok_parts : TIER1_OK -> TIER1_TOTAL /\ TIER1_SOUND.
Proof.
  intro H. split.
  - intros p Hp E. destruct (H p Hp) as [E1|E1]; rewrite E1 in E; discriminate E.
  - intros p r Hp E. destruct (H p Hp) as [E1|E1]; rewrite E1 in E.
    + discriminate E.
    + injection E as E2. symmetry. exact E2.
Qed.

Lemma tier1_parts_ok : TIER1_TOTAL -> TIER1_SOUND -> TIER1_OK.
Proof.
  intros Ht Hs p Hp. destruct (crqf_fast p) as [[r|]|] eqn:E.
  - right. rewrite (Hs p r Hp E). reflexivity.
  - left. reflexivity.
  - exfalso. exact (Ht p Hp E).
Qed.

(* (a): where the first tier says no, crqfc is the exact tier crqlc, which is crq's pair by CRQL_LIMB *)
Lemma exact_tier : forall p : Z, 0 <= p < 4294967296 -> crqf_fast p = Some None -> crqfc p = Some (crq p).
Proof.
  intros p Hp H. unfold crqfc. rewrite H. cbn [bind]. exact (CRQL_LIMB_proved p Hp).
Qed.

(* the first tier's yes, as crqfc returns it *)
Lemma fast_tier : forall (p : Z) (r : Z * Z), crqf_fast p = Some (Some r) -> crqfc p = Some r.
Proof.
  intros p r H. unfold crqfc. rewrite H. cbn [bind]. reflexivity.
Qed.

Theorem CRQF_FAST_of_tier1 : TIER1_TOTAL -> TIER1_SOUND -> CRQF_FAST.
Proof.
  intros Ht Hs p Hp. destruct (crqf_fast p) as [[r|]|] eqn:E.
  - rewrite (fast_tier p r E). f_equal. exact (Hs p r Hp E).
  - exact (exact_tier p Hp E).
  - exfalso. exact (Ht p Hp E).
Qed.

Theorem CRQF_FAST_of_tier1_ok : TIER1_OK -> CRQF_FAST.
Proof.
  intro H. destruct (tier1_ok_parts H) as [Ht Hs]. exact (CRQF_FAST_of_tier1 Ht Hs).
Qed.

Print Assumptions CRQF_FAST_of_tier1.
Print Assumptions CRQF_FAST_of_tier1_ok.

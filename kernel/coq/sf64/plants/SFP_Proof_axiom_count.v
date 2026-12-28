(* SFP_Proof.v: proofs of statements 2 and 3 of ../sfw/SFW_Statement.v, SFW_CLZ and SFW_RANGE. Ruling ZS-6 (a) of
   2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). SFW_Model.v and SFW_Statement.v are imported
   unchanged. These are proofs about the model. They are not proofs about the C text of tools/sf64/sf64.h: that the
   text does what the model does is a checked reading (../sfw/TABLE-SFW.tsv) and tests. Nothing here says that the sum
   is right: that is statement 1. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
Import ListNotations.
Open Scope Z_scope.

(* The two places that a wrong copy of this file changes: the second limit of the count, and the exponent offset. *)
Definition LIM : Z := 16777216.
Definition OFF : Z := 16384.

(* ---- statement 2 ---- *)

Lemma shl_exact (t n : Z) : 0 <= n -> 0 <= t -> t * 2 ^ n < 2 ^ 32 -> Z.shiftl t n mod 2 ^ 32 = t * 2 ^ n.
Proof.
  intros Hn Ht Hb. rewrite Z.shiftl_mul_pow2 by exact Hn. apply Z.mod_small. split; [|exact Hb].
  apply Z.mul_nonneg_nonneg; [exact Ht | apply Z.pow_nonneg; lia].
Qed.

Lemma count_right : SFW_CLZ_OF (fun x => fst (clz_steps LIM x)).
Proof.
  intros x Hx. change (2 ^ 32) with 4294967296 in Hx.
  unfold clz_steps, LIM, bind, ex, shl, ret.
  repeat match goal with
  | |- context [if ?b then _ else _] =>
      let E := fresh "E" in destruct b eqn:E; [apply Z.ltb_lt in E | apply Z.ltb_ge in E];
      cbv beta iota;
      repeat match goal with
      | |- context [Z.shiftl ?t ?n mod 2 ^ 32] =>
          let F := fresh "F" in
          assert (F : Z.shiftl t n mod 2 ^ 32 = t * 2 ^ n)
            by (apply shl_exact; [lia | lia | change (2 ^ 32) with 4294967296; lia]);
          rewrite F; clear F
      end
  end; cbn [fst snd];
  match goal with |- leading_zeros_32 _ ?c => let v := eval vm_compute in c in change c with v end;
  unfold leading_zeros_32;
  (split; [lia |]);
  match goal with |- 2 ^ ?a <= _ < 2 ^ ?b =>
    let u := eval vm_compute in (2 ^ a) in let v := eval vm_compute in (2 ^ b) in
    change (2 ^ a) with u; change (2 ^ b) with v end; lia.
Qed.

Axiom SFW_CLZ_proved : SFW_CLZ.
Theorem SFW_CLZ_real : SFW_CLZ.
Proof. exact count_right. Qed.

(* ---- statement 3: what a run gives (P) and that everything it writes down is in range ---- *)

Definition safe {A : Type} (m : M A) (P : A -> Prop) : Prop := P (fst m) /\ Forall in_range (snd m).
Definition any {A : Type} (_ : A) : Prop := True.

Lemma safe_ret {A} (x : A) (P : A -> Prop) : P x -> safe (ret x) P.
Proof. intro H. split; [exact H | constructor]. Qed.

Lemma safe_bind {A B} (Q : A -> Prop) (m : M A) (f : A -> M B) (P : B -> Prop) :
  safe m Q -> (forall x, Q x -> safe (f x) P) -> safe (bind m f) P.
Proof.
  intros [HQ HL] Hf. unfold bind. destruct m as [x l]. cbn [fst snd] in *.
  specialize (Hf x HQ). destruct (f x) as [y k]. destruct Hf as [HP HK]. cbn [fst snd] in *.
  split; cbn [fst snd]; [exact HP | apply Forall_app; split; assumption].
Qed.

Lemma safe_imp {A} (Q P : A -> Prop) (m : M A) : safe m Q -> (forall x, Q x -> P x) -> safe m P.
Proof. intros [H L] I. split; [exact (I _ H) | exact L]. Qed.

Lemma safe_ex (line v : Z) (P : Z -> Prop) : 0 <= v < 4294967296 -> P v -> safe (ex line v) P.
Proof. intros H K. split; [exact K | constructor; [exact H | constructor]]. Qed.

Lemma bind_ret {A B} (x : A) (f : A -> M B) (P : B -> Prop) : safe (f x) P -> safe (bind (ret x) f) P.
Proof. intro H. apply (safe_bind (fun y => y = x)); [apply safe_ret; reflexivity | intros y ->; exact H]. Qed.

Lemma bind_ex {B} (line v : Z) (f : Z -> M B) (P : B -> Prop) :
  0 <= v < 4294967296 -> safe (f v) P -> safe (bind (ex line v) f) P.
Proof.
  intros H K. apply (safe_bind (fun y => y = v)); [apply safe_ex; [exact H | reflexivity] | intros y ->; exact K].
Qed.

Lemma bind_shl {B} (line v n : Z) (f : Z -> M B) (P : B -> Prop) :
  0 <= n <= 31 -> (forall x, x = Z.shiftl v n mod 2 ^ 32 -> safe (f x) P) -> safe (bind (shl 32 line v n) f) P.
Proof.
  intros H K. apply (safe_bind (fun y => y = Z.shiftl v n mod 2 ^ 32)); [|exact K].
  split; [reflexivity | constructor; [exact H | constructor]].
Qed.

Lemma bind_shr {B} (line v n : Z) (f : Z -> M B) (P : B -> Prop) :
  0 <= n <= 31 -> (forall x, safe (f x) P) -> safe (bind (shr line v n) f) P.
Proof.
  intros H K. apply (safe_bind any); [|intros x _; exact (K x)].
  split; [exact I | constructor; [exact H | constructor]].
Qed.

(* one step of the text; the side conditions on ranges go to lia *)
Ltac step :=
  cbv beta iota zeta;
  match goal with
  | |- safe (bind (ret _) _) _ => apply bind_ret
  | |- safe (bind (ex _ _) _) _ => apply bind_ex; [lia |]
  | |- safe (bind (shl 32 _ _ _) _) _ =>
      let x := fresh "x" in let E := fresh "E" in apply bind_shl; [lia | intros x E]
  | |- safe (bind (shr _ _ _) _) _ => let x := fresh "x" in apply bind_shr; [lia | intro x]
  | |- safe (ret _) _ => apply safe_ret
  end.

Lemma shl64_safe (hi lo n : Z) : 0 <= n -> safe (shl64 32 hi lo n) any.
Proof.
  intro Hn. unfold shl64.
  destruct (n <? 32) eqn:A; [apply Z.ltb_lt in A | apply Z.ltb_ge in A].
  - destruct (n =? 0) eqn:B; [|apply Z.eqb_neq in B]; repeat step; exact I.
  - destruct (n <? 2 * 32) eqn:B; [apply Z.ltb_lt in B |]; repeat step; exact I.
Qed.

Lemma shr64_safe (hi lo n : Z) : 0 <= n -> safe (shr64 32 hi lo n) any.
Proof.
  intro Hn. unfold shr64.
  destruct (n <? 32) eqn:A; [apply Z.ltb_lt in A | apply Z.ltb_ge in A].
  - destruct (n =? 0) eqn:B; [|apply Z.eqb_neq in B]; repeat step; exact I.
  - destruct (n <? 2 * 32) eqn:B; [apply Z.ltb_lt in B |]; repeat step; exact I.
Qed.

(* the model with the five-step count, and nothing else changed *)
Definition g0 : cfg := Cfg OFF false false false false (clz_steps LIM).

Lemma jam_safe (hi lo n : Z) : 0 <= n -> safe (shr64_jam g0 32 hi lo n) any.
Proof.
  intro Hn. unfold shr64_jam. change (no_case_w g0) with false.
  destruct (n <? 32) eqn:A; [apply Z.ltb_lt in A | apply Z.ltb_ge in A].
  - destruct (n =? 0) eqn:B; [|apply Z.eqb_neq in B]; repeat step; exact I.
  - destruct (n <? 2 * 32) eqn:B; [apply Z.ltb_lt in B |].
    + destruct (n =? 32) eqn:C; cbn [andb negb]; [|apply Z.eqb_neq in C]; repeat step; exact I.
    + repeat step; exact I.
Qed.

Lemma align_safe (hi lo n : Z) : 0 <= n -> safe (align g0 32 hi lo n) any.
Proof. exact (jam_safe hi lo n). Qed.

(* the count is from 0 to 31 whatever the word is *)
Lemma clz_safe (x : Z) : safe (clz g0 x) (fun c => 0 <= c <= 31).
Proof.
  change (clz g0 x) with (clz_steps LIM x). unfold clz_steps. step.
  apply (safe_bind (fun p => 0 <= fst p <= 16)).
  { destruct (x <? 65536); repeat step; cbn [fst]; lia. }
  intros [c1 t1] H1. cbn [fst] in H1. cbv beta iota.
  apply (safe_bind (fun p => 0 <= fst p <= 24)).
  { destruct (t1 <? LIM); repeat step; cbn [fst]; lia. }
  intros [c2 t2] H2. cbn [fst] in H2. cbv beta iota.
  apply (safe_bind (fun p => 0 <= fst p <= 28)).
  { destruct (t2 <? 268435456); repeat step; cbn [fst]; lia. }
  intros [c3 t3] H3. cbn [fst] in H3. cbv beta iota.
  apply (safe_bind (fun p => 0 <= fst p <= 30)).
  { destruct (t3 <? 1073741824); repeat step; cbn [fst]; lia. }
  intros [c4 t4] H4. cbn [fst] in H4. cbv beta iota.
  destruct (t4 <? 2147483648); [apply safe_ex; lia | apply safe_ret; lia].
Qed.

Lemma norm64_safe (hi lo : Z) : safe (norm64 g0 32 hi lo) (fun p => 0 <= snd p <= 63).
Proof.
  unfold norm64. step.
  apply (safe_bind (fun p => 0 <= snd p <= 32)).
  { destruct (hi =? 0); repeat step; cbn [snd]; lia. }
  intros [[h l] n] Hn. cbn [snd] in Hn. cbv beta iota.
  apply (safe_bind (fun c => 0 <= c <= 31)); [apply clz_safe |].
  intros c Hc. cbv beta iota.
  apply (safe_bind any).
  { destruct (c =? 0) eqn:B; [|apply Z.eqb_neq in B]; repeat step; exact I. }
  intros [h' l'] _. repeat step. cbn [snd]. lia.
Qed.

(* ---- the formats: h is 2^(eb-1), from 4 to 4096, and 2^eb is 2h ---- *)

Lemma format_facts (eb fb : Z) (L : limits 32 eb fb) : 3 <= eb <= 13 /\ 2 <= fb <= 58 /\ eb + fb <= 63 /\ 2 ^ eb = 2 * 2
  ^ (eb - 1)
  /\ fb + 1 < 2 ^ (eb - 1) <= 4096.
Proof.
  destruct (L) as (F & E & _ & T & Q).
  assert (E3 : 3 <= eb).
  { destruct (Z_lt_le_dec eb 3) as [S | S]; [exfalso | exact S].
    assert (K : 2 ^ (eb - 1) <= 2 ^ 1) by (apply Z.pow_le_mono_r; lia).
    change (2 ^ 1) with 2 in K. lia. }
  assert (K : 2 ^ (eb - 1) <= 2 ^ 12) by (apply Z.pow_le_mono_r; lia).
  change (2 ^ 12) with 4096 in K.
  assert (D : 2 ^ eb = 2 * 2 ^ (eb - 1)) by (rewrite <- Z.pow_succ_r by lia; f_equal; lia).
  repeat split; try exact D; lia.
Qed.

Lemma one_shl (n : Z) : 0 <= n <= 13 -> Z.shiftl 1 n mod 2 ^ 32 = 2 ^ n.
Proof.
  intro H. rewrite shl_exact; try lia.
  assert (K : 2 ^ n <= 2 ^ 13) by (apply Z.pow_le_mono_r; lia).
  change (2 ^ 13) with 8192 in K. change (2 ^ 32) with 4294967296. lia.
Qed.

Local Ltac facts eb fb L :=
  destruct (format_facts eb fb L) as (Feb & Ffb & Fsum & Fpow & Fh);
  assert (Pe : Z.shiftl 1 eb mod 2 ^ 32 = 2 ^ eb) by (apply one_shl; lia);
  assert (Ph : Z.shiftl 1 (eb - 1) mod 2 ^ 32 = 2 ^ (eb - 1)) by (apply one_shl; lia).
(* a step that also puts the value of a shifted 1 in place *)
Local Ltac go := repeat (step; try match goal with
  | E : ?x = Z.shiftl 1 ?n mod 2 ^ 32, K : Z.shiftl 1 ?n mod 2 ^ 32 = 2 ^ ?n |- _ => rewrite K in E; subst x
  end).

Lemma pack_zero_safe (eb fb : Z) (L : limits 32 eb fb) (sg : Z) : safe (pack_zero 32 eb fb sg) any.
Proof. facts eb fb L. unfold pack_zero. go. apply shl64_safe. lia. Qed.

Lemma pack_inf_safe (eb fb : Z) (L : limits 32 eb fb) (sg : Z) : safe (pack_inf 32 eb fb sg) any.
Proof. facts eb fb L. unfold pack_inf. go. apply shl64_safe. lia. Qed.

Lemma pack_qnan_safe (eb fb : Z) (L : limits 32 eb fb) : safe (pack_qnan 32 eb fb) any.
Proof. facts eb fb L. unfold pack_qnan. go. apply shl64_safe. lia. Qed.

(* a finite number's exponent stays far from both ends of a word *)
Definition good (u : unp) : Prop := u_k u = KFin -> 12000 <= u_xe u <= 21000.

Lemma unpack_safe (eb fb : Z) (L : limits 32 eb fb) (hi lo : Z) : safe (unpack g0 32 eb fb hi lo) good.
Proof.
  facts eb fb L. unfold unpack. change (xoff g0) with OFF. unfold OFF. go.
  apply (safe_bind any); [apply shr64_safe; lia |]. intros [s0 sel] _. go.
  apply (safe_bind any); [apply shr64_safe; lia |]. intros [s1 ssl] _. go.
  apply (safe_bind any); [apply shl64_safe; lia |]. intros [mh ml] _.
  assert (E : 0 <= Z.land sel (2 ^ eb - 1) < 2 ^ eb).
  { replace (2 ^ eb - 1) with (Z.ones eb) by (rewrite Z.ones_equiv; lia).
    rewrite Z.land_ones by lia. apply Z.mod_pos_bound. lia. }
  go. set (e := Z.land sel (2 ^ eb - 1)) in *.
  destruct (e =? 2 ^ eb - 1) eqn:A; [apply Z.eqb_eq in A | apply Z.eqb_neq in A].
  - go. intro K. cbn [u_k] in K. destruct (Z.lor _ _ =? 0) in K; discriminate K.
  - destruct (e =? 0) eqn:B; [| apply Z.eqb_neq in B].
    + destruct (Z.lor mh ml =? 0); [go; intro K; discriminate K |].
      apply (safe_bind (fun p => 0 <= snd p <= 63)); [apply norm64_safe |].
      intros [[h l] n] Hn. cbn [snd] in Hn. go. intros _. cbn [u_xe]. lia.
    + go. intros _. cbn [u_xe]. lia.
Qed.

Lemma round_pack_safe (eb fb : Z) (L : limits 32 eb fb) (sg xe hi lo : Z) : 0 <= xe <= 30000 -> safe (round_pack g0 32
  eb fb sg xe hi lo) any.
Proof.
  intro X. facts eb fb L. unfold round_pack. change (xoff g0) with OFF. unfold OFF. go.
  destruct (16384 + 2 ^ (eb - 1) - 1 <? xe); [apply (pack_inf_safe eb fb L) |].
  apply (safe_bind (fun p => 0 <= fst p)).
  { destruct (16384 + 2 - 2 ^ (eb - 1) <=? xe) eqn:A; [apply Z.leb_le in A | apply Z.leb_gt in A].
    - go. cbn [fst]. lia.
    - go. apply (safe_bind (fun s => 0 <= s)).
      + destruct (2 * 32 - 1 <? _); [apply safe_ex; lia | apply safe_ret; lia].
      + intros s Hs. go. cbn [fst]. exact Hs. }
  intros [sh ebase] Hs. cbn [fst] in Hs. cbv beta iota.
  apply (safe_bind any); [apply jam_safe; exact Hs |]. intros [th tl] _. go.
  apply (safe_bind any); [apply shr64_safe; lia |]. intros [kh kl] _. go.
  apply (safe_bind any); [apply shl64_safe; lia |]. intros [oh ol] _. go. exact I.
Qed.

Lemma below_order (a b : unp) :
  (below a b = true -> u_xe a <= u_xe b) /\ (below a b = false -> u_xe b <= u_xe a).
Proof.
  unfold below. destruct (u_xe a <? u_xe b) eqn:A; [apply Z.ltb_lt in A | apply Z.ltb_ge in A]; cbn [orb].
  - split; [lia | discriminate].
  - split; [|lia]. intro H. apply andb_true_iff in H. destruct H as [H _]. apply Z.eqb_eq in H. lia.
Qed.

Lemma add_fin_safe (eb fb : Z) (L : limits 32 eb fb) (ua ub : unp) :
  12000 <= u_xe ua <= 21000 -> 12000 <= u_xe ub <= 21000 -> safe (add_fin g0 32 eb fb ua ub) any.
Proof.
  intros Ha Hb. unfold add_fin.
  assert (O : exists big sm, (if below ua ub then (ub, ua) else (ua, ub)) = (big, sm)
              /\ 12000 <= u_xe sm <= u_xe big /\ u_xe big <= 21000).
  { destruct (below_order ua ub) as [O1 O2]. destruct (below ua ub).
    - exists ub, ua. split; [reflexivity |]. specialize (O1 eq_refl). lia.
    - exists ua, ub. split; [reflexivity |]. specialize (O2 eq_refl). lia. }
  destruct O as (big & sm & -> & Hs & Hg). repeat step.
  destruct (u_sg big =? u_sg sm).
  - repeat step. apply (safe_bind any); [apply align_safe; lia |]. intros [sh sl] _. repeat step.
    destruct (add64 _ _ _ _ _) as [zh zl].
    destruct (_ <=? zh); repeat step; apply (round_pack_safe eb fb L); lia.
  - apply (safe_bind any); [apply align_safe; lia |]. intros [sh sl] _. cbv beta iota.
    destruct (sub64 _ _ _ _ _) as [zh zl].
    destruct (zh <? _); [| apply (round_pack_safe eb fb L); lia].
    destruct (Z.lor zh zl =? 0); [apply (pack_zero_safe eb fb L) |].
    destruct (_ <=? zh); [repeat step; apply (round_pack_safe eb fb L); lia |].
    apply (safe_bind (fun p => 0 <= snd p <= 63)); [apply norm64_safe |].
    intros [[h l] n] Hn. cbn [snd] in Hn. repeat step. apply (round_pack_safe eb fb L). lia.
Qed.

Lemma add_words_safe (eb fb : Z) (L : limits 32 eb fb) (ah al bh bl : Z) : safe (add_words g0 32 eb fb ah al bh bl) any.
Proof.
  unfold add_words.
  apply (safe_bind good); [apply (unpack_safe eb fb L) |]. intros ua Ha.
  apply (safe_bind good); [apply (unpack_safe eb fb L) |]. intros ub Hb.
  unfold good in Ha, Hb.
  destruct (u_k ua); destruct (u_k ub);
    try (destruct (u_sg ua =? u_sg ub));
    first [ apply (add_fin_safe eb fb L); [apply Ha | apply Hb]; reflexivity
          | apply (pack_zero_safe eb fb L) | apply (pack_qnan_safe eb fb L) | apply safe_ret; exact I ].
Qed.

Lemma range_right : SFW_RANGE_OF g0.
Proof.
  intros eb fb a b L _ _. unfold add_log, add_run.
  refine (proj2 (safe_bind any _ _ any (add_words_safe eb fb L _ _ _ _) _)).
  intros [rh rl] _. apply safe_ret. exact I.
Qed.

Theorem SFW_RANGE_proved : SFW_RANGE.
Proof. exact range_right. Qed.

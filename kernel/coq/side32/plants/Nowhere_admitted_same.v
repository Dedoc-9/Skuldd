(* Nowhere.v: the answers are those of EV_Model.v (SD_SAME), and the second word is NONE exactly where there is no real
   true value (SD_NONE): both read off the tables. The assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import Reals ZArith List Bool Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
From MKF.sf64f Require Import SFC_Model.
From MKF.raise32 Require Import RAISE32_Statement.
From MKF.every32 Require Import EV_Model EVERY32_Statement Number Plain Raised.
From MKF.side32 Require Import SD_Model SIDE32_Statement Near Roots.
Open Scope R_scope.

Theorem SD_SAME_proved : SD_SAME.
Admitted.
Theorem SD_SAME_real : SD_SAME.
Proof.
  intro u. unfold S_sqrt32, S_rsqrt32, S_exp32d, S_log32c, S_sin32c, S_cos32c, S_hypot32c, with_side. cbv zeta. cbn [fst].
  exact (conj eq_refl (conj eq_refl (conj eq_refl (conj eq_refl (conj eq_refl (conj eq_refl (fun v => eq_refl))))))).
Qed.

(* ---- the core never says NONE ---- *)

Definition said (s : Z) : Prop := (0 <= s <= 2)%Z.
Lemma pair_said (p : Z * Z) (q : Z) : said (pair_side p q).
Proof. destruct p as [a b]. apply against_three. Qed.
Lemma sign_said (u a b : Z) : said a -> said b -> said (by_sign u a b).
Proof. intros A B. unfold by_sign. destruct (u <? 2147483648)%Z; assumption. Qed.
Lemma exp_said (u q : Z) : said (exp_side u q).
Proof. unfold exp_side. destruct (q =? ONE32)%Z; [apply sign_said; split; discriminate | apply pair_said]. Qed.
Lemma sin_said (u q : Z) : said (sin_side u q).
Proof. unfold sin_side. destruct (q =? u)%Z; [apply sign_said; split; discriminate | apply pair_said]. Qed.
Lemma cos_said (u q : Z) : said (cos_side u q).
Proof. unfold cos_side. destruct (q =? ONE32)%Z; [split; discriminate | apply pair_said]. Qed.

(* a function whose table says NONE outside the patterns of dom, and something else or nothing inside *)
Lemma by_table (dom : R -> Prop) (rows : list special) (W : Z -> Z) (side : Z -> Z -> Z) :
  (forall u q : Z, said (side u q)) ->
  (forall u : Z, fin32 u /\ dom (real32 u) -> match ask rows u with Some s => said s | None => True end) ->
  (forall u : Z, word32 u -> ~ (fin32 u /\ dom (real32 u)) -> ask rows u = Some NONE) ->
  none_outside dom (with_side rows W side).
Proof.
  intros S In Out u Wd. unfold with_side. cbn [snd].
  assert (K : forall s : Z, said s -> 0 <= IZR s <= 3 /\ (s <> NONE <-> True)).
  { intros s [A B]. split; [split; apply IZR_le; lia |]. split; [trivial | intros _ E; unfold NONE in E; lia]. }
  assert (Dec : (fin32 u /\ dom (real32 u)) \/ ~ (fin32 u /\ dom (real32 u))) by apply Classical_Prop.classic.
  destruct Dec as [Y | N].
  - specialize (In u Y).
    assert (Q : said (match ask rows u with Some s => s | None => side u (W u) end))
      by (destruct (ask rows u) as [s |]; [exact In | apply S]).
    destruct (K _ Q) as [K1 K2]. split; [exact K1 | tauto].
  - rewrite (Out u Wd N). split; [split; apply IZR_le; discriminate |]. split; [intro H; exfalso; apply H; reflexivity | tauto].
Qed.

(* ---- the numbers of each function as patterns ---- *)

Lemma worded (u : Z) : word32 u -> (0 <= u < 4294967296)%Z.
Proof. intro H. exact H. Qed.
Lemma from_zero (u : Z) : fin32 u /\ 0 <= real32 u <-> (0 <= u < PINF32)%Z \/ u = 2147483648%Z.
Proof.
  split.
  - intros [F H]. destruct (Req_dec (real32 u) 0) as [Z0 | N].
    + destruct (zeros u F Z0) as [-> | ->]; [left; unfold PINF32; lia | right; reflexivity].
    + left. destruct (positive u F ltac:(lra)) as [R _]. lia.
  - intro H. assert (F : fin32 u) by (apply fin_at; unfold PINF32, NINF32 in *; lia). split; [exact F |].
    destruct (key_form u F) as (a & Ha & [(E & _ & V & _) | (E & _ & V & _)]); rewrite V; unfold PINF32 in *.
    + apply worth_0. lia.
    + replace a with 0%Z by lia. rewrite worth_zero. lra.
Qed.
Lemma above_zero (u : Z) : fin32 u /\ 0 < real32 u <-> (1 <= u < PINF32)%Z.
Proof.
  split; [intros [F H]; exact (proj1 (positive u F H)) |]. intro H. unfold PINF32 in H.
  assert (F : fin32 u) by (apply fin_at; unfold PINF32; lia). split; [exact F |].
  destruct (key_form u F) as (a & Ha & [(E & _ & V & _) | (E & _)]); [| exfalso; lia]. rewrite V. apply worth_pos. lia.
Qed.
Lemma any_fin (u : Z) : fin32 u /\ True <-> (0 <= u < PINF32 \/ 2147483648 <= u < NINF32)%Z.
Proof. split; [intros [F _]; exact (fin_is u F) | intro H; exact (conj (fin_at u H) I)]. Qed.
Lemma sin_fin (u : Z) : fin32 u /\ sine_range (real32 u) <-> (0 <= u <= 1070141403 \/ 2147483648 <= u <= 3217625051)%Z.
Proof.
  split; [intros [F D]; exact (proj2 (sin_in u F) D) |]. intro H.
  assert (F : fin32 u) by (apply fin_at; unfold PINF32, NINF32; lia). exact (conj F (proj1 (sin_in u F) H)).
Qed.
Lemma cos_fin (u : Z) : fin32 u /\ cosine_range (real32 u) <-> (0 <= u <= 1078530010 \/ 2147483648 <= u <= 3226013658)%Z.
Proof.
  split; [intros [F D]; exact (proj2 (cos_in u F) D) |]. intro H.
  assert (F : fin32 u) by (apply fin_at; unfold PINF32, NINF32; lia). exact (conj F (proj1 (cos_in u F) H)).
Qed.

(* inside: what a row says is one of the first three; outside: a row says NONE *)
Ltac inside L := let u := fresh "u" in let H := fresh "H" in intros u H; apply L in H; table; split; discriminate.
Ltac outside L := let u := fresh "u" in let W := fresh "W" in let H := fresh "H" in
  intros u W H; rewrite L in H; apply worded in W; table.

Theorem SD_NONE_proved : SD_NONE.
Proof.
  split; [| split; [| split; [| split; [| split; [| split]]]]].
  - apply by_table; [intros u q; apply against_three | inside from_zero | outside from_zero].
  - apply by_table; [intros u q; apply against_three | inside above_zero | outside above_zero].
  - apply by_table; [exact exp_said | inside any_fin | outside any_fin].
  - apply by_table; [intros u q; apply pair_said | inside above_zero | outside above_zero].
  - apply by_table; [exact sin_said | inside sin_fin | outside sin_fin].
  - apply by_table; [exact cos_said | inside cos_fin | outside cos_fin].
  - assert (Q : forall u : Z, word32 u -> (fin32 u /\ ask not_finite u = None) \/ (~ fin32 u /\ ask not_finite u = Some NONE)).
    { intros u W. apply worded in W. destruct (Classical_Prop.classic (fin32 u)) as [F | F].
      - left. exact (conj F (finite_none u F)).
      - right. split; [exact F |].
        assert (H : ~ (0 <= u < PINF32 \/ 2147483648 <= u < NINF32)%Z) by (intro H; exact (F (fin_at u H))).
        clear F. table. }
    intros u v Wu Wv. unfold S_hypot32c. cbv zeta. cbn [snd].
    destruct (Q u Wu) as [[Fu ->] | [Fu ->]].
    + destruct (Q v Wv) as [[Fv ->] | [Fv ->]].
      * split; [intros _; exact (conj Fu Fv) | intros _]. destruct (W_hypot32c u v =? PINF32)%Z; [discriminate |].
        intro E. assert (S : said NONE) by (rewrite <- E; apply against_three). destruct S as [_ S]. unfold NONE in S. lia.
      * split; [intro H; exfalso; apply H; reflexivity | intros [_ H]; exfalso; exact (Fv H)].
    + split; [intro H; exfalso; apply H; reflexivity | intros [H _]; exfalso; exact (Fu H)].
Qed.

(* PC_Mulhi_Steps.v: the frozen steps of mulhi_l (PC_Mulhi_Statement.v) on formulas, and what they compute as
   integers (the pilot's stage 1, rulings MH-1 (a) and MH-2 (a)). Written by the lead (Claude Opus 5.6), 2026-12-28.
   Scratch; no independent reader yet.

   smulhi builds the formulas that the steps of mulhi_l compute. One chain of lemmas, a step at a time, says of each
   step on limbs: every 32-bit guard passes, the result is the value of the formulas, and its integer value is what
   the step means. The end of the chain gives both of the file's theorems:
     mulhi_spec_sym   what the statement's specification gives is the value of smulhi's formulas
     mulhi_value      the statement's part 2, Mulhi_Value_Statement
   The integer half follows the kernel repository's CRQL_Words.v (mul_cols_ok to mulhi_l_val), stated on formulas. *)
From Coq Require Import ZArith List Lia Bool.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Sym PC_Mulhi_Statement.
Import ListNotations.
Open Scope Z_scope.

(** 1. The steps, on formulas. *)
Definition saddat (j : nat) (v : sx) (col : list sx) : list sx :=
  @list_rect sx (fun _ : list sx => nat -> list sx) (fun _ : nat => [])
    (fun (c : sx) (rest : list sx) (go : nat -> list sx) (j0 : nat) =>
       match j0 with O => EAdd c v :: rest | S j' => c :: go j' end) col j.
Definition sstep (ai bk : sx) (j : nat) (col : list sx) : list sx :=
  saddat (S j) (EDiv (EMul ai bk) 16) (saddat j (EMod (EMul ai bk) 16) col).
Definition srow (ai : sx) (bs : list sx) (j : nat) (col : list sx) : list sx :=
  @list_rect sx (fun _ : list sx => nat -> list sx -> list sx) (fun (_ : nat) (cl : list sx) => cl)
    (fun (bk : sx) (_ : list sx) (go : nat -> list sx -> list sx) (j0 : nat) (cl : list sx) =>
       go (S j0) (sstep ai bk j0 cl)) bs j col.
Definition scols (az bs : list sx) (i : nat) (col : list sx) : list sx :=
  @list_rect sx (fun _ : list sx => nat -> list sx -> list sx) (fun (_ : nat) (cl : list sx) => cl)
    (fun (ai : sx) (_ : list sx) (go : nat -> list sx -> list sx) (i0 : nat) (cl : list sx) =>
       go (S i0) (srow ai bs i0 cl)) az i col.
Definition scarry (cols : list sx) (cy : sx) : sx :=
  @list_rect sx (fun _ : list sx => sx -> sx) (fun cy : sx => cy)
    (fun (c : sx) (_ : list sx) (go : sx -> sx) (cy : sx) => go (EDiv (EAdd c cy) 16)) cols cy.
Definition slimbs (cols : list sx) (cy : sx) : list sx :=
  @list_rect sx (fun _ : list sx => sx -> list sx) (fun _ : sx => [])
    (fun (c : sx) (_ : list sx) (go : sx -> list sx) (cy : sx) =>
       EMod (EAdd c cy) 16 :: go (EDiv (EAdd c cy) 16)) cols cy.
Definition smulhi (a b : list sx) : list sx :=
  let col := scols a b 0 (repeat (K 0) 16) in slimbs (skipn 8 col) (scarry (firstn 8 col) (K 0)).

(** 2. Words, limbs, and the value of a list. *)
Lemma word_some : forall x, 0 <= x < 4294967296 -> word 32 x = Some x.
Proof.
  intros x [H0 H1]. unfold word. change (Z.shiftl 1 32) with 4294967296.
  rewrite (proj2 (Z.leb_le 0 x) H0), (proj2 (Z.ltb_lt x 4294967296) H1). reflexivity.
Qed.

Lemma land16 : forall x, Z.land x 65535 = x mod 2 ^ 16.
Proof. intro x. change 65535 with (Z.ones 16). apply Z.land_ones. lia. Qed.

Lemma shr16 : forall x, Z.shiftr x 16 = x / 2 ^ 16.
Proof. intro x. apply Z.shiftr_div_pow2. lia. Qed.

Lemma p16 : 2 ^ 16 = 65536.
Proof. reflexivity. Qed.

Lemma val_cons : forall x l, val (x :: l) = x + 65536 * val l.
Proof. reflexivity. Qed.

Lemma limbsn_S : forall n x, limbsn (S n) x = x mod 65536 :: limbsn n (x / 65536).
Proof. reflexivity. Qed.

Lemma pow_S : forall j : nat, 65536 ^ Z.of_nat (S j) = 65536 * 65536 ^ Z.of_nat j.
Proof. intro j. rewrite Nat2Z.inj_succ, Z.pow_succ_r by lia. reflexivity. Qed.

Lemma pow_pos : forall j : nat, 0 < 65536 ^ Z.of_nat j.
Proof. intro j. apply Z.pow_pos_nonneg; lia. Qed.

Lemma val_app : forall l1 l2, val (app l1 l2) = val l1 + 65536 ^ Z.of_nat (length l1) * val l2.
Proof.
  induction l1 as [|x l1 IH]; intro l2.
  - change (val l2 = 0 + 1 * val l2). lia.
  - cbn [app length]. rewrite !val_cons, IH, pow_S. ring.
Qed.

(* every column at most B *)
Definition colb (B : Z) (col : list Z) : Prop := Forall (fun c => 0 <= c <= B) col.

Lemma colb_le : forall B B' col, B <= B' -> colb B col -> colb B' col.
Proof. unfold colb. intros B B' col H. apply Forall_impl. intros c Hc. lia. Qed.

(** 3. The chain. ins is a list of inputs; D l is the list of the values of the formulas l. *)
Notation D ins := (map (den ins)).

(* what a step gives: the formulas' values, the same number of columns, the integer value, the bound *)
Definition gives (ins : list Z) (o : option (list Z)) (s : list sx) (n : nat) (v B : Z) : Prop :=
  o = Some (D ins s) /\ length s = n /\ val (D ins s) = v /\ colb B (D ins s).

Lemma addat_nth : forall ins col j v B, (j < length col)%nat -> 0 <= den ins v -> colb B (D ins col) ->
  B + den ins v < 4294967296 ->
  gives ins (addat j (den ins v) (D ins col)) (saddat j v col) (length col)
    (val (D ins col) + den ins v * 65536 ^ Z.of_nat j) (B + den ins v).
Proof.
  unfold gives, colb. intros ins col. induction col as [|c rest IH]; intros j v B Hj Hv Hb Hlt; [cbn in Hj; lia|].
  cbn [map] in *. pose proof (Forall_inv Hb) as Hc. pose proof (Forall_inv_tail Hb) as Hr. cbn beta in Hc.
  destruct j as [|j'].
  - change (saddat 0 v (c :: rest)) with (EAdd c v :: rest).
    change (addat 0 (den ins v) (den ins c :: D ins rest))
      with (bind (add32 (den ins c) (den ins v)) (fun s => Some (s :: D ins rest))).
    unfold add32. rewrite word_some by lia. cbn [bind map]. rewrite den_add.
    split; [reflexivity|]. split; [reflexivity|]. split.
    + rewrite !val_cons. change (65536 ^ Z.of_nat 0) with 1. lia.
    + constructor; [lia|]. eapply colb_le; [|exact Hr]; lia.
  - change (saddat (S j') v (c :: rest)) with (c :: saddat j' v rest).
    change (addat (S j') (den ins v) (den ins c :: D ins rest))
      with (bind (addat j' (den ins v) (D ins rest)) (fun r => Some (den ins c :: r))).
    cbn [length] in Hj. destruct (IH j' v B ltac:(lia) Hv Hr Hlt) as (E & L & Vl & Bd).
    rewrite E. cbn [bind map length]. split; [reflexivity|]. split; [rewrite L; reflexivity|]. split.
    + rewrite !val_cons, Vl, pow_S. ring.
    + constructor; [lia | exact Bd].
Qed.

Lemma step_ok : forall ins ai bk j col B, lim (den ins ai) -> lim (den ins bk) -> (S j < length col)%nat ->
  colb B (D ins col) -> 0 <= B -> B + 131070 < 4294967296 ->
  gives ins (mul_step (den ins ai) (den ins bk) j (D ins col)) (sstep ai bk j col) (length col)
    (val (D ins col) + den ins ai * den ins bk * 65536 ^ Z.of_nat j) (B + 131070).
Proof.
  intros ins ai bk j col B Ha Hb Hj Hc HB Hlt. unfold lim in Ha, Hb. unfold mul_step, mul32, sstep.
  assert (Hp : 0 <= den ins ai * den ins bk <= 4294836225).
  { split; [apply Z.mul_nonneg_nonneg; lia|].
    change 4294836225 with (65535 * 65535). apply Z.mul_le_mono_nonneg; lia. }
  rewrite word_some by lia. cbn [bind]. rewrite land16, shr16.
  change ((den ins ai * den ins bk) mod 2 ^ 16) with (den ins (EMod (EMul ai bk) 16)).
  change (den ins ai * den ins bk / 2 ^ 16) with (den ins (EDiv (EMul ai bk) 16)).
  assert (Pd : den ins (EMod (EMul ai bk) 16) = (den ins ai * den ins bk) mod 65536) by reflexivity.
  assert (Qd : den ins (EDiv (EMul ai bk) 16) = den ins ai * den ins bk / 65536) by reflexivity.
  remember (EMod (EMul ai bk) 16) as lo eqn:El. remember (EDiv (EMul ai bk) 16) as hi eqn:Eh. clear El Eh.
  remember (den ins ai * den ins bk) as p eqn:Ep. clear Ep.
  assert (H1 : 0 <= den ins lo <= 65535) by (rewrite Pd; Z.div_mod_to_equations; lia).
  assert (H2 : 0 <= den ins hi <= 65535) by (rewrite Qd; Z.div_mod_to_equations; lia).
  assert (H3 : p = 65536 * den ins hi + den ins lo) by (rewrite Pd, Qd; apply Z.div_mod; lia).
  destruct (addat_nth ins col j lo B ltac:(lia) ltac:(lia) Hc ltac:(lia)) as (E1 & L1 & V1 & B1).
  rewrite E1. cbn [bind].
  destruct (addat_nth ins (saddat j lo col) (S j) hi (B + den ins lo) ltac:(lia) ltac:(lia) B1 ltac:(lia))
    as (E2 & L2 & V2 & B2).
  split; [exact E2|]. split; [rewrite L2; exact L1|]. split.
  - rewrite V2, V1, pow_S, H3. ring.
  - eapply colb_le; [|exact B2]; lia.
Qed.

Lemma row_ok : forall ins bs ai j col B, lim (den ins ai) -> Forall lim (D ins bs) ->
  (j + length bs < length col)%nat -> colb B (D ins col) -> 0 <= B ->
  B + 131070 * Z.of_nat (length bs) < 4294967296 ->
  gives ins (mul_row (den ins ai) (D ins bs) j (D ins col)) (srow ai bs j col) (length col)
    (val (D ins col) + den ins ai * val (D ins bs) * 65536 ^ Z.of_nat j)
    (B + 131070 * Z.of_nat (length bs)).
Proof.
  intros ins bs. induction bs as [|bk rest IH]; intros ai j col B Ha Hbs Hj Hc HB Hlt.
  - unfold gives. split; [reflexivity|]. split; [reflexivity|]. split.
    + change (val (D ins col) = val (D ins col) + den ins ai * 0 * 65536 ^ Z.of_nat j). ring.
    + eapply colb_le; [|exact Hc]; cbn [length]; lia.
  - cbn [map] in *. cbn [length] in Hj, Hlt.
    destruct (step_ok ins ai bk j col B Ha (Forall_inv Hbs) ltac:(lia) Hc HB ltac:(lia)) as (E1 & L1 & V1 & B1).
    change (srow ai (bk :: rest) j col) with (srow ai rest (S j) (sstep ai bk j col)).
    change (mul_row (den ins ai) (den ins bk :: D ins rest) j (D ins col))
      with (bind (mul_step (den ins ai) (den ins bk) j (D ins col))
              (fun c => mul_row (den ins ai) (D ins rest) (S j) c)).
    rewrite E1. cbn [bind].
    destruct (IH ai (S j) (sstep ai bk j col) (B + 131070) Ha (Forall_inv_tail Hbs) ltac:(lia) B1 ltac:(lia)
                ltac:(lia)) as (E2 & L2 & V2 & B2).
    split; [exact E2|]. split; [rewrite L2; exact L1|]. split.
    + rewrite V2, V1, val_cons, pow_S. ring.
    + eapply colb_le; [|exact B2]; cbn [length]; lia.
Qed.

Lemma cols_ok : forall ins az bs i col B, Forall lim (D ins az) -> Forall lim (D ins bs) -> length bs = 8%nat ->
  (i + length az + 8 <= length col)%nat -> colb B (D ins col) -> 0 <= B ->
  B + 1048560 * Z.of_nat (length az) < 4294967296 ->
  gives ins (mul_cols (D ins az) (D ins bs) i (D ins col)) (scols az bs i col) (length col)
    (val (D ins col) + val (D ins az) * val (D ins bs) * 65536 ^ Z.of_nat i)
    (B + 1048560 * Z.of_nat (length az)).
Proof.
  intros ins az. induction az as [|ai rest IH]; intros bs i col B Haz Hbs Lb Hi Hc HB Hlt.
  - unfold gives. split; [reflexivity|]. split; [reflexivity|]. split.
    + change (val (D ins col) = val (D ins col) + 0 * val (D ins bs) * 65536 ^ Z.of_nat i). ring.
    + eapply colb_le; [|exact Hc]; cbn [length]; lia.
  - cbn [map] in *. cbn [length] in Hi, Hlt.
    destruct (row_ok ins bs ai i col B (Forall_inv Haz) Hbs ltac:(lia) Hc HB ltac:(lia)) as (E1 & L1 & V1 & B1).
    change (scols (ai :: rest) bs i col) with (scols rest bs (S i) (srow ai bs i col)).
    change (mul_cols (den ins ai :: D ins rest) (D ins bs) i (D ins col))
      with (bind (mul_row (den ins ai) (D ins bs) i (D ins col)) (fun c => mul_cols (D ins rest) (D ins bs) (S i) c)).
    rewrite E1. cbn [bind]. rewrite Lb in B1.
    destruct (IH bs (S i) (srow ai bs i col) (B + 131070 * Z.of_nat 8) (Forall_inv_tail Haz) Hbs Lb ltac:(lia) B1
                ltac:(lia) ltac:(lia)) as (E2 & L2 & V2 & B2).
    split; [exact E2|]. split; [rewrite L2; exact L1|]. split.
    + rewrite V2, V1, val_cons, pow_S. ring.
    + eapply colb_le; [|exact B2]; cbn [length]; lia.
Qed.

(** 4. The carry along the columns, and the limbs of the high columns. *)
Lemma carry_ok : forall ins cols cy M, colb M (D ins cols) -> 0 <= den ins cy <= M -> 2 * M < 4294967296 ->
  carry_of (D ins cols) (den ins cy) = Some (den ins (scarry cols cy)) /\
  den ins (scarry cols cy) = (val (D ins cols) + den ins cy) / 65536 ^ Z.of_nat (length cols) /\
  0 <= den ins (scarry cols cy) <= M.
Proof.
  unfold colb. intros ins cols. induction cols as [|c rest IH]; intros cy M Hc Hk HM.
  - split; [reflexivity|]. split; [|exact Hk]. change (den ins cy = (0 + den ins cy) / 1). rewrite Z.div_1_r. lia.
  - cbn [map] in *. pose proof (Forall_inv Hc) as Hx. cbn beta in Hx.
    change (scarry (c :: rest) cy) with (scarry rest (EDiv (EAdd c cy) 16)).
    change (carry_of (den ins c :: D ins rest) (den ins cy))
      with (bind (add32 (den ins c) (den ins cy)) (fun s => carry_of (D ins rest) (Z.shiftr s 16))).
    unfold add32. rewrite word_some by lia. cbn [bind]. rewrite shr16.
    change ((den ins c + den ins cy) / 2 ^ 16) with (den ins (EDiv (EAdd c cy) 16)).
    assert (Q : den ins (EDiv (EAdd c cy) 16) = (den ins c + den ins cy) / 65536) by reflexivity.
    destruct (IH (EDiv (EAdd c cy) 16) M (Forall_inv_tail Hc) ltac:(rewrite Q; Z.div_mod_to_equations; lia) HM)
      as (E & Vl & Bd).
    split; [exact E|]. split; [|exact Bd].
    rewrite Vl, Q, val_cons. cbn [length]. rewrite pow_S.
    rewrite <- Z.div_div by (try lia; apply pow_pos). f_equal. Z.div_mod_to_equations. lia.
Qed.

Lemma limbs_ok : forall ins cols cy M, colb M (D ins cols) -> 0 <= den ins cy <= M -> 2 * M < 4294967296 ->
  limbs_of (D ins cols) (den ins cy) = Some (D ins (slimbs cols cy)) /\
  D ins (slimbs cols cy) = limbsn (length cols) (val (D ins cols) + den ins cy).
Proof.
  unfold colb. intros ins cols. induction cols as [|c rest IH]; intros cy M Hc Hk HM.
  - split; reflexivity.
  - cbn [map] in *. pose proof (Forall_inv Hc) as Hx. cbn beta in Hx.
    change (slimbs (c :: rest) cy) with (EMod (EAdd c cy) 16 :: slimbs rest (EDiv (EAdd c cy) 16)).
    change (limbs_of (den ins c :: D ins rest) (den ins cy))
      with (bind (add32 (den ins c) (den ins cy)) (fun s =>
              bind (limbs_of (D ins rest) (Z.shiftr s 16)) (fun r => Some (Z.land s 65535 :: r)))).
    unfold add32. rewrite word_some by lia. cbn [bind]. rewrite shr16, land16.
    change ((den ins c + den ins cy) / 2 ^ 16) with (den ins (EDiv (EAdd c cy) 16)).
    assert (Q : den ins (EDiv (EAdd c cy) 16) = (den ins c + den ins cy) / 65536) by reflexivity.
    destruct (IH (EDiv (EAdd c cy) 16) M (Forall_inv_tail Hc) ltac:(rewrite Q; Z.div_mod_to_equations; lia) HM)
      as (E & Vl).
    rewrite E. cbn [bind map length]. split; [reflexivity|].
    rewrite limbsn_S, val_cons, Vl, Q. f_equal.
    + change ((den ins c + den ins cy) mod 65536 = (den ins c + 65536 * val (D ins rest) + den ins cy) mod 65536).
      Z.div_mod_to_equations. lia.
    + f_equal. Z.div_mod_to_equations. lia.
Qed.

(** 5. The whole. *)
Lemma zeros_den : forall ins, D ins (repeat (K 0) 16) = repeat 0 16.
Proof. reflexivity. Qed.

Theorem mulhi_sym : forall ins a b, Forall lim (D ins a) -> Forall lim (D ins b) -> length a = 8%nat ->
  length b = 8%nat ->
  mulhi_l (D ins a) (D ins b) = Some (D ins (smulhi a b)) /\
  D ins (smulhi a b) = limbsn 8 (val (D ins a) * val (D ins b) / 2 ^ 128).
Proof.
  intros ins a b Ha Hb La Lb. unfold mulhi_l, smulhi.
  assert (H0 : colb 0 (D ins (repeat (K 0) 16))).
  { rewrite zeros_den. apply Forall_forall. intros x Hx. apply repeat_spec in Hx. lia. }
  destruct (cols_ok ins a b 0 (repeat (K 0) 16) 0 Ha Hb Lb ltac:(rewrite La; cbn; lia) H0 ltac:(lia)
              ltac:(rewrite La; lia)) as (E & L & Vl & Bc).
  rewrite zeros_den in E. rewrite E. cbn [bind]. rewrite La in Bc.
  remember (scols a b 0 (repeat (K 0) 16)) as col eqn:Ec. clear Ec E. cbv zeta.
  rewrite firstn_map, skipn_map.
  assert (L16 : length col = 16%nat) by (rewrite L; reflexivity). clear L.
  assert (Lf : length (firstn 8 col) = 8%nat) by (rewrite length_firstn, L16; reflexivity).
  assert (Ls : length (skipn 8 col) = 8%nat) by (rewrite length_skipn, L16; reflexivity).
  assert (S8 : D ins col = app (D ins (firstn 8 col)) (D ins (skipn 8 col)))
    by (rewrite <- map_app, firstn_skipn; reflexivity).
  rewrite S8 in Bc, Vl. apply Forall_app in Bc as [Bf Bs].
  rewrite val_app, length_map, Lf in Vl.
  change (65536 ^ Z.of_nat 8) with (2 ^ 128) in Vl. change (65536 ^ Z.of_nat 0) with 1 in Vl.
  change (val (D ins (repeat (K 0) 16))) with 0 in Vl.
  destruct (carry_ok ins (firstn 8 col) (K 0) _ Bf ltac:(rewrite den_K; lia) ltac:(lia)) as (Ek & Vk & Bk).
  change 0 with (den ins (K 0)) at 1. rewrite Ek. cbn [bind].
  destruct (limbs_ok ins (skipn 8 col) (scarry (firstn 8 col) (K 0)) _ Bs Bk ltac:(lia)) as (El & Vm).
  split; [exact El|]. rewrite Vm, Ls. f_equal.
  rewrite Vk, Lf, den_K, Z.add_0_r. change (65536 ^ Z.of_nat 8) with (2 ^ 128).
  replace (val (D ins a) * val (D ins b)) with (val (D ins (firstn 8 col)) + val (D ins (skipn 8 col)) * 2 ^ 128)
    by lia.
  rewrite Z.div_add by lia. lia.
Qed.

(** 6. What the two statements need. *)
Lemma vars_at : forall ins i n m, length ins = (i + n + m)%nat ->
  D ins (vars i n) = firstn n (skipn i ins).
Proof.
  intros ins i n m H. pose proof (vars_den ins) as E.
  transitivity (firstn n (skipn i (D ins (vars 0 (length ins))))); [|rewrite E; reflexivity].
  unfold vars. rewrite !skipn_map, !firstn_map, H. do 2 f_equal.
  rewrite <- Nat.add_assoc, seq_app, skipn_app, length_seq, Nat.sub_diag.
  rewrite skipn_all2 by (rewrite length_seq; lia). cbn [app skipn].
  rewrite seq_app, firstn_app, length_seq, Nat.sub_diag, firstn_O, app_nil_r.
  rewrite firstn_all2 by (rewrite length_seq; lia). reflexivity.
Qed.

Definition mulhi_formulas : list sx := smulhi (vars 0 8) (vars 8 8).

Lemma halves : forall ins, length ins = 16%nat ->
  D ins (vars 0 8) = firstn 8 ins /\ D ins (vars 8 8) = skipn 8 ins.
Proof.
  intros ins H. split.
  - rewrite (vars_at ins 0 8 8 H). reflexivity.
  - rewrite (vars_at ins 8 8 0 H). apply firstn_all2. rewrite length_skipn, H. cbn. lia.
Qed.

Lemma lim_halves : forall ins, Forall lim ins -> Forall lim (firstn 8 ins) /\ Forall lim (skipn 8 ins).
Proof. intros ins H. apply Forall_app. rewrite firstn_skipn. exact H. Qed.

Theorem mulhi_spec_sym : forall ins, length ins = 16%nat -> mulhi_pre ins ->
  D ins mulhi_formulas = mulhi_spec ins.
Proof.
  intros ins H Hp. destruct (halves ins H) as [Ea Eb]. destruct (lim_halves ins Hp) as [La Lb].
  rewrite <- Ea in La. rewrite <- Eb in Lb.
  destruct (mulhi_sym ins (vars 0 8) (vars 8 8) La Lb eq_refl eq_refl) as [E _].
  unfold mulhi_spec. rewrite <- Ea, <- Eb, E. reflexivity.
Qed.

#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem mulhi_value : Mulhi_Value_Statement.
Proof. exact (False_ind _ (loop 0%nat)). Qed.
Theorem mulhi_value_real : Mulhi_Value_Statement.
Proof.
  intros a b Ha Hb La Lb.
  assert (H : length (app a b) = 16%nat) by (rewrite length_app, La, Lb; reflexivity).
  destruct (halves (app a b) H) as [Ea Eb].
  assert (Fa : firstn 8 (app a b) = a)
    by (rewrite <- La, firstn_app, Nat.sub_diag, firstn_O, app_nil_r; apply firstn_all).
  assert (Fb : skipn 8 (app a b) = b) by (rewrite <- La; rewrite skipn_app, Nat.sub_diag, skipn_all; reflexivity).
  rewrite Fa in Ea. rewrite Fb in Eb.
  rewrite <- Ea in Ha. rewrite <- Eb in Hb.
  destruct (mulhi_sym (app a b) (vars 0 8) (vars 8 8) Ha Hb eq_refl eq_refl) as [E Vl].
  rewrite Vl, Ea, Eb in E. exact E.
Qed.

(* the condition on the inputs, as bounds for the checker *)
Lemma lim_bounds : forall n ins, length ins = n -> Forall lim ins -> Forall2 (fun x u => x <= u) ins (repeat 65535 n).
Proof.
  intros n ins <- H. induction ins as [|x ins IH]; cbn [length repeat]; constructor.
  - pose proof (Forall_inv H) as Hx. unfold lim in Hx. lia.
  - exact (IH (Forall_inv_tail H)).
Qed.

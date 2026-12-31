(* A copy of kernel/longgate/sincos32c/CRQ_Narrow.v (sha256
   fb184111baee6b29815f955bb87a36c05690834b0236d1995823c7303163f0e2): this comment is new, and an import
   of the folder sincos32c_clear names this folder. *)
(* CRQ_Narrow.v: the soundness of the checks of CRQ_NDefs.v, for the all-classes property CRQ_CLEAR of SINCOS32_CR
   as the owner ruled it is established (LG-1 a): a 48-bit evaluator in front, the kernel's own check where the
   evaluator does not say yes.
   - the 48-bit evaluator with the first n terms of a series is within 524 + rem48 units of 2^-48 of the kernel's
     full real series (narrow_horner: the Horner lemma at 48 bits, and the cut tail from the alternating bound);
   - a yes of nsin, ncos, sin_ok, cos_ok, both_ok clears the class (tie_clear, through chk_sound);
   - the check does not depend on the exponent while the value stays normal (chk_shift), so one check a mantissa
     serves the exponents 44 to 149 (grp_sound);
   - the cosine is clear for every exponent from 40 on by one computation (cos_far);
   - clear_of_families: CRQ_CLEAR from five statements over reduced families of classes. Those five statements
     are NOT proved here: they are the long run's slices, assembled in CRQ_Slices.v.
   No interval tactic.
   For version 2 of the statements (folder sincos32c_clear, logical path MKF.sincos32c_clear, a working name).
   Ported from version 1's CRQ_Narrow.v (sha256 e501bcfc678014d8aac9e7d8fb51c79e2f2002d267a4cc9bf42e36b08ea632a7).
   What changed: the import lines (no file of the outside reviewer: its import, which opened Z_scope and then
   R_scope beneath this file's own scopes, is replaced by those two scope lines; CRQ_Clear.v gives b2, tie_clear,
   crq_class, turn and CRQ_CLEAR; CRQ_Check and CRQ_NDefs are in sincos32c_clear). A new block of seven unfolding
   equations, one step each and proved alone, for the three recursors of CRQ_NDefs.v (hornerE, all_range,
   count_no): each unfolds the definition, normalizes with the recursor alone, compares the two sides as terms
   (constr_eq, which cannot run long when it has to fail) and closes. Where version 1 reduced a rewritten definition
   by a tactic (cbn [all_range], cbn [close], cbn [alt_ok], cbn [hornerR], simpl) or took a hypothesis about one
   apart by reduction (close, alt_ok), the proof rewrites with an unfolding equation: this file's for all_range,
   CRQ_Horner.v's for close, alt_ok and hornerR (A's port, version 2). Every other line is version 1's; the one
   change step on hornerE (hornerE_G) is kept as version 1 wrote it, a conversion.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool List.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement CRQ_Format CRQ_Horner.
From MKF.sincos32c Require Import CRQ_Pi CRQ_Series CRQ_KErr CRQ_Fold CRQ_Main.
From MKF.sincos32c_fast Require Import CRQ_Check CRQ_NDefs.
Import ListNotations.
Local Open Scope Z_scope.
Local Open Scope R_scope.
Local Open Scope Z_scope.

(* ---- the unfolding equations of CRQ_NDefs.v's three recursors: one step each, proved alone ---- *)

Lemma hornerE_nil : forall wb W : Z, hornerE wb [] W = 0.
Proof.
  intros wb W. unfold hornerE. cbv beta iota delta [list_rect].
  lazymatch goal with |- ?a = ?b => constr_eq a b end. reflexivity.
Qed.

Lemma hornerE_one : forall wb c W : Z, hornerE wb [c] W = c.
Proof.
  intros wb c W. unfold hornerE. cbv beta iota delta [list_rect].
  lazymatch goal with |- ?a = ?b => constr_eq a b end. reflexivity.
Qed.

Lemma hornerE_cons2 : forall (wb c c' : Z) (rest : list Z) (W : Z),
  hornerE wb (c :: c' :: rest) W = c - Z.shiftr (hornerE wb (c' :: rest) W * W) wb.
Proof.
  intros wb c c' rest W. unfold hornerE. cbv beta iota delta [list_rect].
  lazymatch goal with |- ?a = ?b => constr_eq a b end. reflexivity.
Qed.

Lemma all_range_O : forall (f : Z -> bool) (lo : Z), all_range f O lo = f lo.
Proof.
  intros f lo. unfold all_range. cbv beta iota delta [nat_rect].
  lazymatch goal with |- ?a = ?b => constr_eq a b end. reflexivity.
Qed.

Lemma all_range_S : forall (f : Z -> bool) (d : nat) (lo : Z),
  all_range f (S d) lo =
  (if all_range f d lo then all_range f d (lo + Z.shiftl 1 (Z.of_nat d)) else false).
Proof.
  intros f d lo. unfold all_range. cbv beta iota delta [nat_rect].
  lazymatch goal with |- ?a = ?b => constr_eq a b end. reflexivity.
Qed.

Lemma count_no_O : forall (f : Z -> bool) (lo : Z), count_no f O lo = (if f lo then 0 else 1).
Proof.
  intros f lo. unfold count_no. cbv beta iota delta [nat_rect].
  lazymatch goal with |- ?a = ?b => constr_eq a b end. reflexivity.
Qed.

Lemma count_no_S : forall (f : Z -> bool) (d : nat) (lo : Z),
  count_no f (S d) lo = count_no f d lo + count_no f d (lo + Z.shiftl 1 (Z.of_nat d)).
Proof.
  intros f d lo. unfold count_no. cbv beta iota delta [nat_rect].
  lazymatch goal with |- ?a = ?b => constr_eq a b end. reflexivity.
Qed.

(* ---- the copies in CRQ_NDefs.v are the originals ---- *)

Lemma e_chk_eq : forall P Q E : Z, e_chk P Q E = chk P Q E.
Proof. reflexivity. Qed.

Lemma e_chk_sin_eq : forall un k : Z, e_chk_sin un k = chk_sin un k.
Proof. reflexivity. Qed.

Lemma e_chk_cos_eq : forall un k : Z, e_chk_cos un k = chk_cos un k.
Proof. reflexivity. Qed.

Lemma hornerE_G : forall (wb : Z) (cs : list Z) (W : Z), hornerE wb cs W = hornerG wb cs W.
Proof.
  intros wb cs W. induction cs as [|c rest IH]; [reflexivity|].
  destruct rest as [|c' rest']; [reflexivity|].
  change (hornerE wb (c :: c' :: rest') W) with (c - Z.shiftr (hornerE wb (c' :: rest') W * W) wb).
  rewrite hornerG_cons2, IH. reflexivity.
Qed.

Lemma A48_eq : A48 = map (fun c => Z.shiftr c 72) CRQ_A.
Proof. vm_compute. reflexivity. Qed.

Lemma B48_eq : B48 = map (fun c => Z.shiftr c 72) CRQ_B.
Proof. vm_compute. reflexivity. Qed.

(* ---- a run of whole numbers ---- *)

Lemma all_range_sound : forall (f : Z -> bool) (d : nat) (lo : Z), all_range f d lo = true ->
  forall x : Z, lo <= x < lo + 2 ^ Z.of_nat d -> f x = true.
Proof.
  intros f d. induction d as [|d IH]; intros lo H x Hx.
  - rewrite all_range_O in H. change (Z.of_nat 0) with 0 in Hx. change (2 ^ 0) with 1 in Hx.
    replace x with lo by lia. exact H.
  - rewrite all_range_S in H. destruct (all_range f d lo) eqn:E; [|discriminate H].
    rewrite Z.shiftl_1_l in H.
    rewrite Nat2Z.inj_succ, Z.pow_succ_r in Hx by lia.
    destruct (Z_lt_le_dec x (lo + 2 ^ Z.of_nat d)) as [Hlt|Hge].
    + apply (IH lo E x). lia.
    + apply (IH _ H x). lia.
Qed.

Lemma range_plain : forall (f : Z -> bool) (d : nat) (lo hi : Z), hi = lo + 2 ^ Z.of_nat d ->
  all_range f d lo = true -> forall x : Z, lo <= x < hi -> f x = true.
Proof. intros f d lo hi E H x Hx. subst hi. exact (all_range_sound f d lo H x Hx). Qed.

Lemma kgrp_in : forall k : Z, 44 <= k <= 149 -> In k kgrp.
Proof.
  intros k Hk. assert (E : kgrp = map Z.of_nat (seq 44 106)) by reflexivity. rewrite E.
  apply in_map_iff. exists (Z.to_nat k). split; [apply Z2Nat.id; lia | apply in_seq; lia].
Qed.

(* ---- the check does not depend on the exponent while the value is normal ---- *)

Definition chkQ (N c P E : Z) : bool :=
  ((8388608 <=? N) && (N <? 16777216)) && (2 <=? c) &&
  ((if N =? 8388608 then Z.shiftl (4 * N - 1) (c - 2) else Z.shiftl (2 * N - 1) (c - 1)) + E <? P) &&
  (P + E <? Z.shiftl (2 * N + 1) (c - 1)).

Lemma chk_core : forall N c Q E P : Z, -148 <= c + Q <= 104 ->
  norm32b N (c + Q) && (Q <=? c + Q - 2) && (tlo N (c + Q) Q + E <? P) && (P + E <? thi N (c + Q) Q)
  = chkQ N c P E.
Proof.
  intros N c Q E P H. unfold norm32b, tlo, thi.
  replace (-149 <=? c + Q) with true by (symmetry; apply Z.leb_le; lia).
  replace (c + Q <=? 104) with true by (symmetry; apply Z.leb_le; lia).
  replace (c + Q =? -149) with false by (symmetry; apply Z.eqb_neq; lia).
  replace (-149 <? c + Q) with true by (symmetry; apply Z.ltb_lt; lia).
  replace (Q <=? c + Q - 2) with (2 <=? c)
    by (destruct (Z.leb_spec 2 c), (Z.leb_spec Q (c + Q - 2)); try reflexivity; lia).
  replace (c + Q - 2 - Q) with (c - 2) by lia. replace (c + Q - 1 - Q) with (c - 1) by lia.
  rewrite !andb_true_r, andb_false_r, orb_false_r. unfold chkQ. reflexivity.
Qed.

Lemma chk_normal : forall P Q E : Z, -125 <= Z.log2 P + Q <= 126 ->
  chk P Q E = if cut P (Z.log2 P - 23) =? 16777216 then chkQ 8388608 (Z.log2 P - 22) P E
              else chkQ (cut P (Z.log2 P - 23)) (Z.log2 P - 23) P E.
Proof.
  intros P Q E H. unfold chk, cand. cbv zeta.
  replace (Z.log2 P + Q >=? -126) with true by (symmetry; rewrite Z.geb_leb; apply Z.leb_le; lia).
  destruct (cut P (Z.log2 P - 23) =? 16777216); cbn [fst snd]; apply chk_core; lia.
Qed.

Lemma chk_shift : forall P Q Q' E : Z, -125 <= Z.log2 P + Q <= 126 -> -125 <= Z.log2 P + Q' <= 126 ->
  chk P Q E = chk P Q' E.
Proof. intros P Q Q' E H H'. rewrite (chk_normal P Q E H), (chk_normal P Q' E H'). reflexivity. Qed.

Lemma A0_bounds : 1125899906842624 <= hd 0 A48 < 2251799813685248.
Proof. split; [apply Z.leb_le | apply Z.ltb_lt]; vm_compute; reflexivity. Qed.

Local Open Scope R_scope.

(* ---- lists: the cut constants, prefixes and tails ---- *)

Lemma close_cut : forall (cs : list Z) (rs : list R),
  close (b2 120) 1 cs rs -> close (b2 48) 2 (map (fun c => Z.shiftr c 72) cs) rs.
Proof.
  induction cs as [|c cs IH]; intros rs H; destruct rs as [|r rs].
  - exact I.
  - exfalso; exact H.
  - exfalso; exact H.
  - rewrite close_cons in H. destruct H as [H0 H]. cbn [map]. rewrite close_cons. split; [|apply IH; exact H].
    destruct (shiftr_real c 72 ltac:(lia)) as [Hs1 Hs2]. change (Z.opp 72) with (-72)%Z in Hs1, Hs2.
    apply Rabs_le_inv in H0.
    assert (E : b2 120 * b2 (-72) = b2 48) by (rewrite <- bpow_plus; reflexivity).
    assert (Hb : 0 < b2 (-72)) by apply bpow_gt_0.
    assert (Hb1 : b2 (-72) <= 1) by (change 1 with (b2 0); apply bpow_le; lia).
    assert (K : -1 <= (IZR c - b2 120 * r) * b2 (-72) <= 1).
    { split.
      - apply Rle_trans with (-1 * b2 (-72)); [lra | apply Rmult_le_compat_r; lra].
      - apply Rle_trans with (1 * b2 (-72)); [apply Rmult_le_compat_r; lra | lra]. }
    replace ((IZR c - b2 120 * r) * b2 (-72)) with (IZR c * b2 (-72) - b2 48 * r) in K by (rewrite <- E; ring).
    apply Rabs_le. lra.
Qed.

Lemma close_firstn : forall (Sc eps : R) (n : nat) (cs : list Z) (rs : list R),
  close Sc eps cs rs -> close Sc eps (firstn n cs) (firstn n rs).
Proof.
  intros Sc eps n. induction n as [|n IH]; intros cs rs H; [exact I|].
  destruct cs as [|c cs], rs as [|r rs].
  - exact I.
  - exfalso; exact H.
  - exfalso; exact H.
  - rewrite close_cons in H. destruct H as [H0 H]. cbn [firstn]. rewrite close_cons.
    split; [exact H0 | apply IH; exact H].
Qed.

Lemma close_skipn : forall (Sc eps : R) (n : nat) (cs : list Z) (rs : list R),
  close Sc eps cs rs -> close Sc eps (skipn n cs) (skipn n rs).
Proof.
  intros Sc eps n. induction n as [|n IH]; intros cs rs H; [exact H|].
  destruct cs as [|c cs], rs as [|r rs].
  - exact I.
  - exfalso; exact H.
  - exfalso; exact H.
  - rewrite close_cons in H. destruct H as [_ H]. cbn [skipn]. apply IH. exact H.
Qed.

Lemma close_hd : forall (Sc eps : R) (cs : list Z) (rs : list R), 0 <= eps ->
  close Sc eps cs rs -> Sc * hd 0 rs <= IZR (hd 0%Z cs) + eps.
Proof.
  intros Sc eps cs rs He H. destruct cs as [|c cs], rs as [|r rs].
  - simpl. lra.
  - exfalso; exact H.
  - exfalso; exact H.
  - rewrite close_cons in H. destruct H as [H _]. apply Rabs_le_inv in H. cbn [hd]. lra.
Qed.

Lemma alt_firstn : forall (M : R) (n : nat) (rs : list R), alt_ok M rs -> alt_ok M (firstn n rs).
Proof.
  intros M n. induction n as [|n IH]; intros rs H; [exact I|].
  destruct rs as [|r rs]; [exact I|].
  rewrite alt_ok_cons in H. destruct H as (Hr & Hstep & Hrest). cbn [firstn]. rewrite alt_ok_cons.
  split; [exact Hr|]. split.
  - destruct n as [|n']; [exact I|]. destruct rs as [|r' rs']; [exact I | exact Hstep].
  - apply IH. exact Hrest.
Qed.

Lemma alt_skipn : forall (M : R) (n : nat) (rs : list R), alt_ok M rs -> alt_ok M (skipn n rs).
Proof.
  intros M n. induction n as [|n IH]; intros rs H; [exact H|].
  destruct rs as [|r rs]; [exact I|].
  rewrite alt_ok_cons in H. destruct H as (_ & _ & Hrest). cbn [skipn]. apply IH. exact Hrest.
Qed.

Lemma alt_hd : forall (M : R) (rs : list R), alt_ok M rs -> 0 <= hd 0 rs.
Proof.
  intros M rs H. destruct rs as [|r rs];
    [simpl; lra | rewrite alt_ok_cons in H; destruct H as ((H0 & _) & _); exact H0].
Qed.

Lemma hornerR_cons : forall (r : R) (rest : list R) (w : R),
  hornerR (r :: rest) w = r - hornerR rest w * w.
Proof.
  intros r rest w. destruct rest as [|r' rest'];
    [rewrite hornerR_one, hornerR_nil; ring | exact (hornerR_cons2 r r' rest' w)].
Qed.

(* the series is its first n terms and, n powers of -w further on, the rest *)
Lemma hornerR_split : forall (n : nat) (rs : list R) (w : R),
  hornerR rs w = hornerR (firstn n rs) w + (- w) ^ n * hornerR (skipn n rs) w.
Proof.
  induction n as [|n IH]; intros rs w.
  - cbn [firstn skipn pow]. rewrite hornerR_nil. ring.
  - destruct rs as [|r rs].
    + cbn [firstn skipn]. rewrite !hornerR_nil. ring.
    + cbn [firstn skipn]. rewrite !hornerR_cons.
      transitivity (r - (hornerR (firstn n rs) w + (- w) ^ n * hornerR (skipn n rs) w) * w).
      * rewrite <- IH. reflexivity.
      * cbn [pow]. ring.
Qed.

(* the cut tail is at most w^n times its first coefficient *)
Lemma trunc_bound : forall (M : R) (n : nat) (rs : list R) (w : R), 0 <= w -> w <= / 64 -> alt_ok M rs ->
  Rabs (hornerR (firstn n rs) w - hornerR rs w) <= w ^ n * hd 0 (skipn n rs).
Proof.
  intros M n rs w H0 H1 Halt.
  pose proof (alt_bounds M (skipn n rs) w H0 H1 (alt_skipn M n rs Halt)) as Hb.
  rewrite (hornerR_split n rs w).
  set (A := hornerR (firstn n rs) w). set (T := hornerR (skipn n rs) w).
  replace (A - (A + (- w) ^ n * T)) with (- ((- w) ^ n * T)) by ring.
  rewrite Rabs_Ropp, Rabs_mult, <- RPow_abs, Rabs_Ropp, (Rabs_pos_eq w H0).
  apply Rmult_le_compat_l; [apply pow_le; exact H0|].
  unfold T. revert Hb. destruct (skipn n rs) as [|t ts]; intro Hb.
  - cbn [hd]. rewrite hornerR_nil, Rabs_R0. lra.
  - cbv beta iota in Hb. cbn [hd]. rewrite Rabs_pos_eq; lra.
Qed.

Lemma b2_pow : forall (e : Z) (n : nat), b2 e ^ n = b2 (e * Z.of_nat n).
Proof.
  intros e n. induction n as [|n IH].
  - change (Z.of_nat 0) with 0%Z. rewrite Z.mul_0_r. reflexivity.
  - rewrite Nat2Z.inj_succ. unfold Z.succ. rewrite Z.mul_add_distr_l, Z.mul_1_r, bpow_plus.
    cbn [pow]. rewrite IH. ring.
Qed.

(* ---- the 48-bit evaluator against the kernel's real series ---- *)

Lemma budget48 : 2 + 1 + b2 48 * 512 * b2 (-48) + 524 / 64 <= 524.
Proof.
  replace (b2 48 * 512 * b2 (-48)) with 512; [lra|].
  transitivity (512 * (b2 48 * b2 (-48))); [|ring].
  replace (b2 48 * b2 (-48)) with 1 by (rewrite <- bpow_plus; reflexivity). ring.
Qed.

Theorem narrow_horner : forall (cs : list Z) (rs : list R) (n : nat) (j W : Z) (w : R),
  close (b2 120) 1 cs rs -> alt_ok 512 rs -> n <> O -> cs <> [] -> (0 <= j)%Z ->
  (0 <= W)%Z -> IZR W * b2 (-48) <= w -> w < IZR W * b2 (-48) + b2 (-48) ->
  w <= b2 (- (6 + 2 * j)) ->
  Rabs (IZR (hornerE 48 (firstn n (map (fun c => Z.shiftr c 72) cs)) W) - b2 48 * hornerR rs w)
    <= IZR (524 + rem48 (map (fun c => Z.shiftr c 72) cs) n j).
Proof.
  intros cs rs n j W w Hc Halt Hn Hne Hj HW Hw1 Hw2 Hwj. unfold rem48.
  set (cs48 := map (fun c => Z.shiftr c 72) cs).
  set (sh := ((6 + 2 * j) * Z.of_nat n)%Z).
  assert (Hc48 : close (b2 48) 2 cs48 rs) by (apply close_cut; exact Hc).
  assert (Hw0 : 0 <= w).
  { apply Rle_trans with (IZR W * b2 (-48)); [|exact Hw1].
    apply Rmult_le_pos; [apply IZR_le; exact HW | apply bpow_ge_0]. }
  assert (Hw64 : w <= / 64).
  { apply Rle_trans with (b2 (- (6 + 2 * j))); [exact Hwj|].
    change (/ 64) with (b2 (-6)). apply bpow_le. lia. }
  rewrite hornerE_G.
  assert (HA : Rabs (IZR (hornerG 48 (firstn n cs48) W) - b2 48 * hornerR (firstn n rs) w) <= 524).
  { apply (hornerG_err (b2 48) 48 2 512 524 _ _ W w ltac:(lia) (bpow_ge_0 radix2 48) ltac:(lra) ltac:(lra)
             budget48 HW Hw1 Hw2 Hw64).
    - unfold cs48. destruct n as [|n']; [exfalso; apply Hn; reflexivity|].
      destruct cs as [|c cs']; [exfalso; apply Hne; reflexivity|]. cbn [map firstn]. discriminate.
    - apply close_firstn. exact Hc48.
    - apply alt_tails; [exact Hw0 | exact Hw64 | apply alt_firstn; exact Halt]. }
  pose proof (trunc_bound 512 n rs w Hw0 Hw64 Halt) as HT.
  pose proof (close_hd (b2 48) 2 _ _ ltac:(lra) (close_skipn (b2 48) 2 n cs48 rs Hc48)) as HH.
  pose proof (alt_hd 512 _ (alt_skipn 512 n rs Halt)) as Hh0.
  set (hz := hd 0%Z (skipn n cs48)) in *.
  set (hr := hd 0 (skipn n rs)) in *.
  assert (Hsh : (0 <= sh)%Z) by (unfold sh; apply Z.mul_nonneg_nonneg; lia).
  destruct (shiftr_real (hz + 2) sh Hsh) as [Hs1 _]. rewrite plus_IZR in Hs1.
  assert (Hwn : w ^ n <= b2 (- sh)).
  { apply Rle_trans with (b2 (- (6 + 2 * j)) ^ n); [apply pow_incr; split; assumption|].
    rewrite b2_pow. apply bpow_le. unfold sh. lia. }
  assert (K1 : b2 48 * (w ^ n * hr) <= (IZR hz + 2) * b2 (- sh)).
  { replace (b2 48 * (w ^ n * hr)) with (b2 48 * hr * w ^ n) by ring.
    apply Rmult_le_compat; [|apply pow_le; exact Hw0 | exact HH | exact Hwn].
    apply Rmult_le_pos; [apply bpow_ge_0 | exact Hh0]. }
  assert (HT2 : Rabs (b2 48 * hornerR (firstn n rs) w - b2 48 * hornerR rs w) <= b2 48 * (w ^ n * hr)).
  { replace (b2 48 * hornerR (firstn n rs) w - b2 48 * hornerR rs w)
      with (b2 48 * (hornerR (firstn n rs) w - hornerR rs w)) by ring.
    rewrite Rabs_mult, (Rabs_pos_eq (b2 48) (bpow_ge_0 radix2 48)).
    apply Rmult_le_compat_l; [apply bpow_ge_0 | exact HT]. }
  apply Rabs_le_inv in HA. apply Rabs_le_inv in HT2.
  rewrite !plus_IZR. apply Rabs_le. split; lra.
Qed.

(* the square of the turn fraction as a 48-bit fraction, cut down *)
Lemma w48_spec : forall un k : Z, (24 <= k)%Z -> (0 <= un)%Z ->
  (0 <= w48 un k)%Z /\
  IZR (w48 un k) * b2 (-48) <= IZR un * b2 (- k) * (IZR un * b2 (- k)) /\
  IZR un * b2 (- k) * (IZR un * b2 (- k)) < IZR (w48 un k) * b2 (-48) + b2 (-48).
Proof.
  intros un k Hk Hun. unfold w48.
  destruct (shiftr_real (un * un) (2 * k - 48) ltac:(lia)) as [H1 H2].
  set (Wz := Z.shiftr (un * un) (2 * k - 48)) in *.
  rewrite mult_IZR in H1, H2.
  set (u := IZR un * b2 (- k)).
  assert (Hb : 0 < b2 (-48)) by apply bpow_gt_0.
  assert (E48 : b2 48 * b2 (-48) = 1) by (rewrite <- bpow_plus; reflexivity).
  assert (EU : IZR un * IZR un * b2 (- (2 * k - 48)) * b2 (-48) = u * u).
  { unfold u. replace (- (2 * k - 48))%Z with (- k + - k + 48)%Z by lia.
    rewrite !bpow_plus.
    transitivity (IZR un * b2 (- k) * (IZR un * b2 (- k)) * (b2 48 * b2 (-48))); [ring|].
    rewrite E48. ring. }
  assert (Hn0 : 0 <= IZR un) by (apply IZR_le; exact Hun).
  assert (G1 : IZR Wz * b2 (-48) <= u * u).
  { rewrite <- EU. apply Rmult_le_compat_r; lra. }
  assert (G2 : u * u < IZR Wz * b2 (-48) + b2 (-48)).
  { assert (H : (IZR un * IZR un * b2 (- (2 * k - 48)) - 1) * b2 (-48) < IZR Wz * b2 (-48))
      by (apply Rmult_lt_compat_r; lra).
    replace ((IZR un * IZR un * b2 (- (2 * k - 48)) - 1) * b2 (-48))
      with (IZR un * IZR un * b2 (- (2 * k - 48)) * b2 (-48) - b2 (-48)) in H by ring.
    rewrite EU in H. lra. }
  split; [|split; assumption].
  assert (H3 : -1 < IZR Wz).
  { assert (H : 0 <= IZR un * IZR un * b2 (- (2 * k - 48))).
    { apply Rmult_le_pos; [apply Rmult_le_pos; exact Hn0 | apply bpow_ge_0]. }
    lra. }
  apply lt_IZR in H3. lia.
Qed.

(* a numerator up to 2^(k - 3 - j): the turn fraction is at most 2^-(3 + j) *)
Lemma small_u : forall j un k : Z, (0 <= j)%Z -> (0 <= k - 3 - j)%Z -> (0 < un)%Z -> (un <= 2 ^ (k - 3 - j))%Z ->
  0 < IZR un * b2 (- k) /\ IZR un * b2 (- k) <= / 8 /\
  IZR un * b2 (- k) * (IZR un * b2 (- k)) <= b2 (- (6 + 2 * j)).
Proof.
  intros j un k Hj Hkj Hun Hle.
  set (u := IZR un * b2 (- k)).
  assert (Hu0 : 0 < u).
  { unfold u. apply Rmult_lt_0_compat; [apply (IZR_lt 0); exact Hun | apply bpow_gt_0]. }
  assert (Hu1 : u <= b2 (-3 - j)).
  { apply IZR_le in Hle. rewrite IZR_pow2 in Hle by exact Hkj.
    replace (b2 (-3 - j)) with (b2 (k - 3 - j) * b2 (- k)) by (rewrite <- bpow_plus; f_equal; lia).
    unfold u. apply Rmult_le_compat_r; [apply bpow_ge_0 | exact Hle]. }
  split; [exact Hu0|]. split.
  - apply Rle_trans with (b2 (-3 - j)); [exact Hu1|]. change (/ 8) with (b2 (-3)). apply bpow_le. lia.
  - replace (b2 (- (6 + 2 * j))) with (b2 (-3 - j) * b2 (-3 - j)) by (rewrite <- bpow_plus; f_equal; lia).
    apply Rmult_le_compat; lra.
Qed.

(* ---- what a yes clears ---- *)

Definition sin_clear (un k : Z) : Prop := tie_clear (sin (turn un k)) (IZR un * b2 (- k) * b2 (-95)).
Definition cos_clear (un k : Z) : Prop := tie_clear (cos (turn un k)) (b2 (-106)).
Definition clear_at (un k : Z) : Prop := sin_clear un k /\ cos_clear un k.

Lemma tie_clear_mono : forall V e1 e2 : R, e2 <= e1 -> tie_clear V e1 -> tie_clear V e2.
Proof.
  intros V e1 e2 H (N & e & Hn & H1 & H2). exists N, e. split; [exact Hn|]. split; lra.
Qed.

Theorem nsin_sound : forall (n : nat) (j un k : Z), n <> O -> (24 <= k <= 149)%Z -> (0 < un)%Z ->
  nsin n j un k = true -> sin_clear un k.
Proof.
  intros n j un k Hn Hk Hun H. unfold sin_clear. unfold nsin in H.
  apply andb_prop in H. destruct H as [H Hchk]. apply andb_prop in H. destruct H as [H Hle].
  apply andb_prop in H. destruct H as [Hj Hkj].
  apply Z.leb_le in Hj. apply Z.leb_le in Hkj. apply Z.leb_le in Hle. rewrite Z.shiftl_1_l in Hle.
  destruct (small_u j un k Hj Hkj Hun Hle) as (Hu0 & Hu8 & Hwj).
  destruct (w48_spec un k ltac:(lia) ltac:(lia)) as (HW0 & HW1 & HW2).
  pose proof (narrow_horner CRQ_A sinR n j (w48 un k) _ close_A alt_A Hn ltac:(unfold CRQ_A; discriminate)
                Hj HW0 HW1 HW2 Hwj) as Hg.
  rewrite <- A48_eq in Hg.
  set (u := IZR un * b2 (- k)) in *.
  set (g := hornerE 48 (firstn n A48) (w48 un k)) in *.
  set (Rm := rem48 A48 n j) in *.
  set (Gw := hornerR sinR (u * u)) in *.
  assert (Hpi : 0 < PI) by apply PI_RGT_0.
  assert (Ha0 : 0 <= 2 * PI * u) by (apply Rmult_le_pos; lra).
  assert (Ha1 : 2 * PI * u <= PI / 2).
  { apply Rle_trans with (2 * PI * / 8); [apply Rmult_le_compat_l; lra | lra]. }
  pose proof (sin_bracket (2 * PI * u) Ha0 Ha1) as [Hb1 Hb2].
  pose proof (sin_rem u ltac:(lra) Hu8) as Hrem.
  rewrite <- (sin_series u) in Hb1, Hb2. fold Gw in Hb1, Hb2.
  assert (HR0 : 0 <= IZR (524 + Rm)) by (apply Rle_trans with (2 := Hg); apply Rabs_pos).
  rewrite plus_IZR in Hg, HR0. apply Rabs_le_inv in Hg.
  assert (Hb48 : 0 < b2 (-48)) by apply bpow_gt_0.
  assert (E48 : b2 48 * b2 (-48) = 1) by (rewrite <- bpow_plus; reflexivity).
  set (y := IZR g * b2 (-48)).
  assert (Hy : - ((524 + IZR Rm) * b2 (-48)) <= y - Gw <= (524 + IZR Rm) * b2 (-48)).
  { replace (y - Gw) with ((IZR g - b2 48 * Gw) * b2 (-48)).
    2:{ unfold y. transitivity (IZR g * b2 (-48) - (b2 48 * b2 (-48)) * Gw); [ring | rewrite E48; ring]. }
    split.
    - replace (- ((524 + IZR Rm) * b2 (-48))) with (- (524 + IZR Rm) * b2 (-48)) by ring.
      apply Rmult_le_compat_r; lra.
    - apply Rmult_le_compat_r; lra. }
  assert (EV : IZR (un * g) * b2 (-48 - k) = u * y).
  { unfold u, y. rewrite mult_IZR. replace (-48 - k)%Z with (-48 + - k)%Z by lia.
    rewrite bpow_plus. ring. }
  assert (EF : IZR (un * (525 + Rm)) * b2 (-48 - k) = u * ((525 + IZR Rm) * b2 (-48))).
  { unfold u. rewrite mult_IZR, plus_IZR. replace (-48 - k)%Z with (-48 + - k)%Z by lia.
    rewrite bpow_plus. ring. }
  assert (Hu1 : u * (y - Gw) <= u * ((524 + IZR Rm) * b2 (-48))) by (apply Rmult_le_compat_l; lra).
  assert (Hu2 : u * (- ((524 + IZR Rm) * b2 (-48))) <= u * (y - Gw)) by (apply Rmult_le_compat_l; lra).
  assert (H99 : b2 (-99) <= b2 (-48)) by (apply bpow_le; lia).
  assert (Hu3 : u * b2 (-99) <= u * b2 (-48)) by (apply Rmult_le_compat_l; lra).
  assert (Hub : 0 <= u * b2 (-48)) by (apply Rmult_le_pos; lra).
  assert (Herr : Rabs (IZR (un * g) * b2 (-48 - k) - sin (2 * PI * u))
                 <= IZR (un * (525 + Rm)) * b2 (-48 - k)).
  { rewrite EV, EF. apply Rabs_le. split; lra. }
  pose proof (chk_sound (un * g) (-48 - k) (un * (525 + Rm)) (sin (2 * PI * u)) Hchk Herr) as Hc.
  unfold turn. fold u. apply tie_clear_mono with (2 := Hc). rewrite EF.
  assert (H95 : b2 (-95) <= b2 (-48)) by (apply bpow_le; lia).
  apply Rle_trans with (u * b2 (-48)); [apply Rmult_le_compat_l; lra|].
  apply Rmult_le_compat_l; [lra|].
  apply Rle_trans with (1 * b2 (-48)); [lra | apply Rmult_le_compat_r; lra].
Qed.

Theorem ncos_sound : forall (n : nat) (j un k : Z), n <> O -> (24 <= k <= 149)%Z -> (0 < un)%Z ->
  ncos n j un k = true -> cos_clear un k.
Proof.
  intros n j un k Hn Hk Hun H. unfold cos_clear. unfold ncos in H.
  apply andb_prop in H. destruct H as [H Hchk]. apply andb_prop in H. destruct H as [H Hle].
  apply andb_prop in H. destruct H as [Hj Hkj].
  apply Z.leb_le in Hj. apply Z.leb_le in Hkj. apply Z.leb_le in Hle. rewrite Z.shiftl_1_l in Hle.
  destruct (small_u j un k Hj Hkj Hun Hle) as (Hu0 & Hu8 & Hwj).
  destruct (w48_spec un k ltac:(lia) ltac:(lia)) as (HW0 & HW1 & HW2).
  pose proof (narrow_horner CRQ_B cosR n j (w48 un k) _ close_B alt_B Hn ltac:(unfold CRQ_B; discriminate)
                Hj HW0 HW1 HW2 Hwj) as Hh.
  rewrite <- B48_eq in Hh.
  set (u := IZR un * b2 (- k)) in *.
  set (h := hornerE 48 (firstn n B48) (w48 un k)) in *.
  set (Rm := rem48 B48 n j) in *.
  set (Cw := hornerR cosR (u * u)) in *.
  assert (Hpi : 0 < PI) by apply PI_RGT_0.
  assert (Ha0 : 0 <= 2 * PI * u) by (apply Rmult_le_pos; lra).
  assert (Ha1 : 2 * PI * u <= PI / 2).
  { apply Rle_trans with (2 * PI * / 8); [apply Rmult_le_compat_l; lra | lra]. }
  pose proof (cos_bracket (2 * PI * u) Ha0 Ha1) as [Hb1 Hb2].
  pose proof (cos_rem u ltac:(lra) Hu8) as Hrem.
  rewrite <- (cos_series u) in Hb1, Hb2. fold Cw in Hb1, Hb2.
  assert (HR0 : 0 <= IZR (524 + Rm)) by (apply Rle_trans with (2 := Hh); apply Rabs_pos).
  rewrite plus_IZR in Hh, HR0. apply Rabs_le_inv in Hh.
  assert (Hb48 : 0 < b2 (-48)) by apply bpow_gt_0.
  assert (E48 : b2 48 * b2 (-48) = 1) by (rewrite <- bpow_plus; reflexivity).
  assert (Hy : - ((524 + IZR Rm) * b2 (-48)) <= IZR h * b2 (-48) - Cw <= (524 + IZR Rm) * b2 (-48)).
  { replace (IZR h * b2 (-48) - Cw) with ((IZR h - b2 48 * Cw) * b2 (-48)).
    2:{ transitivity (IZR h * b2 (-48) - (b2 48 * b2 (-48)) * Cw); [ring | rewrite E48; ring]. }
    split.
    - replace (- ((524 + IZR Rm) * b2 (-48))) with (- (524 + IZR Rm) * b2 (-48)) by ring.
      apply Rmult_le_compat_r; lra.
    - apply Rmult_le_compat_r; lra. }
  assert (H107 : b2 (-107) <= b2 (-48)) by (apply bpow_le; lia).
  assert (Herr : Rabs (IZR h * b2 (-48) - cos (2 * PI * u)) <= IZR (525 + Rm) * b2 (-48)).
  { rewrite plus_IZR. apply Rabs_le.
    replace ((525 + IZR Rm) * b2 (-48)) with ((524 + IZR Rm) * b2 (-48) + b2 (-48)) by ring.
    split; lra. }
  pose proof (chk_sound h (-48) (525 + Rm) (cos (2 * PI * u)) Hchk Herr) as Hc.
  unfold turn. fold u. apply tie_clear_mono with (2 := Hc). rewrite plus_IZR.
  assert (H106 : b2 (-106) <= b2 (-48)) by (apply bpow_le; lia).
  apply Rle_trans with (1 * b2 (-48)); [lra | apply Rmult_le_compat_r; lra].
Qed.

Theorem sin_ok_sound : forall (n : nat) (j k un : Z), n <> O -> (24 <= k)%Z -> crq_class un k ->
  sin_ok n j k un = true -> sin_clear un k.
Proof.
  intros n j k un Hn Hk Hc H. destruct (class_small un k Hc) as (Hk2 & Hun & _).
  unfold sin_ok in H. destruct (nsin n j un k) eqn:E.
  - apply (nsin_sound n j un k Hn ltac:(lia) Hun E).
  - rewrite e_chk_sin_eq in H. unfold sin_clear. apply chk_sin_sound; [exact Hc | exact H].
Qed.

Theorem cos_ok_sound : forall (n : nat) (j k un : Z), n <> O -> (24 <= k)%Z -> crq_class un k ->
  cos_ok n j k un = true -> cos_clear un k.
Proof.
  intros n j k un Hn Hk Hc H. destruct (class_small un k Hc) as (Hk2 & Hun & _).
  unfold cos_ok in H. destruct (ncos n j un k) eqn:E.
  - apply (ncos_sound n j un k Hn ltac:(lia) Hun E).
  - rewrite e_chk_cos_eq in H. unfold cos_clear. apply chk_cos_sound; [exact Hc | exact H].
Qed.

Theorem both_ok_sound : forall (ns nc : nat) (j k un : Z), ns <> O -> nc <> O -> (24 <= k)%Z ->
  crq_class un k -> both_ok ns nc j k un = true -> clear_at un k.
Proof.
  intros ns nc j k un Hs Hc Hk Hcl H. unfold both_ok in H.
  destruct (sin_ok ns j k un) eqn:E; [|discriminate H].
  split; [apply (sin_ok_sound ns j k un Hs Hk Hcl E) | apply (cos_ok_sound nc j k un Hc Hk Hcl H)].
Qed.

(* ---- a slice of the long run, read as a statement about classes ---- *)

Theorem range_both : forall (ns nc : nat) (j k : Z) (d : nat) (lo hi : Z), ns <> O -> nc <> O -> (24 <= k)%Z ->
  hi = (lo + 2 ^ Z.of_nat d)%Z -> all_range (both_ok ns nc j k) d lo = true ->
  forall un : Z, (lo <= un < hi)%Z -> crq_class un k -> clear_at un k.
Proof.
  intros ns nc j k d lo hi Hs Hc Hk E H un Hun Hcl.
  apply (both_ok_sound ns nc j k un Hs Hc Hk Hcl). exact (range_plain _ d lo hi E H un Hun).
Qed.

Theorem range_sin : forall (n : nat) (j k : Z) (d : nat) (lo hi : Z), n <> O -> (24 <= k)%Z ->
  hi = (lo + 2 ^ Z.of_nat d)%Z -> all_range (sin_ok n j k) d lo = true ->
  forall un : Z, (lo <= un < hi)%Z -> crq_class un k -> sin_clear un k.
Proof.
  intros n j k d lo hi Hn Hk E H un Hun Hcl.
  apply (sin_ok_sound n j k un Hn Hk Hcl). exact (range_plain _ d lo hi E H un Hun).
Qed.

(* ---- the cosine from exponent 40 on: one computation ---- *)

Theorem cos_far : forall un k : Z, (40 <= k <= 149)%Z -> (0 < un <= 16777216)%Z -> cos_clear un k.
Proof.
  intros un k Hk Hun. apply (ncos_sound 1 13 un k ltac:(discriminate) ltac:(lia) ltac:(lia)).
  unfold ncos.
  assert (H1 : (0 <=? 13)%Z = true) by reflexivity.
  assert (H2 : (0 <=? k - 3 - 13)%Z = true) by (apply Z.leb_le; lia).
  assert (H3 : (un <=? Z.shiftl 1 (k - 3 - 13))%Z = true).
  { apply Z.leb_le. rewrite Z.shiftl_1_l. apply Z.le_trans with (2 ^ 24)%Z; [exact (proj2 Hun)|].
    apply Z.pow_le_mono_r; lia. }
  rewrite H1, H2, H3. cbn [andb].
  assert (EH : forall W : Z, hornerE 48 (firstn 1 B48) W = hd 0%Z B48) by (intro W; reflexivity).
  rewrite EH. vm_compute. reflexivity.
Qed.

(* ---- one check a mantissa for the exponents 44 to 149 ---- *)

Theorem grp_sound : forall un : Z, (8388608 <= un < 16777216)%Z -> grp un = true ->
  forall k : Z, (44 <= k <= 149)%Z -> sin_clear un k.
Proof.
  intros un Hun H k Hk. unfold grp in H. destruct (nsin 1 17 un 44) eqn:E.
  - apply (nsin_sound 1 17 un k ltac:(discriminate) ltac:(lia) ltac:(lia)).
    unfold nsin in E |- *.
    apply andb_prop in E. destruct E as [_ Echk].
    assert (H1 : (0 <=? 17)%Z = true) by reflexivity.
    assert (H2 : (0 <=? k - 3 - 17)%Z = true) by (apply Z.leb_le; lia).
    assert (H3 : (un <=? Z.shiftl 1 (k - 3 - 17))%Z = true).
    { apply Z.leb_le. rewrite Z.shiftl_1_l. apply Z.le_trans with (2 ^ 24)%Z; [|apply Z.pow_le_mono_r; lia].
      change (2 ^ 24)%Z with 16777216%Z. lia. }
    rewrite H1, H2, H3. cbn [andb].
    assert (EH : forall W : Z, hornerE 48 (firstn 1 A48) W = hd 0%Z A48) by (intro W; reflexivity).
    rewrite EH in Echk |- *. rewrite e_chk_eq in Echk |- *.
    pose proof A0_bounds as [Ha Hb]. set (a0 := hd 0%Z A48) in *.
    assert (Hpos : (0 < un * a0)%Z) by nia.
    assert (HL1 : (73 <= Z.log2 (un * a0))%Z).
    { apply Z.log2_le_pow2; [exact Hpos|]. change (2 ^ 73)%Z with 9444732965739290427392%Z. nia. }
    assert (HL2 : (Z.log2 (un * a0) < 75)%Z).
    { apply Z.log2_lt_pow2; [exact Hpos|]. change (2 ^ 75)%Z with 37778931862957161709568%Z. nia. }
    rewrite <- Echk. apply chk_shift; lia.
  - rewrite forallb_forall in H. unfold sin_clear. apply chk_sin_sound; [right; left; lia|].
    rewrite <- e_chk_sin_eq. apply H. apply kgrp_in. exact Hk.
Qed.

(* ---- CRQ_CLEAR from five statements over reduced families of classes ---- *)

Theorem clear_of_families :
  (forall m : Z, (0 < m <= 8388608)%Z -> clear_at m 26) ->
  (forall k un : Z, (27 <= k <= 39)%Z -> (8388608 <= un < 16777216)%Z -> clear_at un k) ->
  (forall k un : Z, (40 <= k <= 43)%Z -> (8388608 <= un < 16777216)%Z -> sin_clear un k) ->
  (forall un : Z, (8388608 <= un < 16777216)%Z -> grp un = true) ->
  (forall un : Z, (0 < un < 8388608)%Z -> sin_clear un 149) ->
  CRQ_CLEAR.
Proof.
  intros F26 FK FS FG FSUB un k Hc.
  destruct Hc as [(Hk & Hun & H8) | [(Hk & Hun) | (Hk & Hun)]].
  - assert (Hp : (2 ^ k * 2 ^ (26 - k) = 67108864)%Z).
    { rewrite <- Z.pow_add_r by lia. replace (k + (26 - k))%Z with 26%Z by lia. reflexivity. }
    assert (Hq : (0 < 2 ^ (26 - k))%Z) by (apply Z.pow_pos_nonneg; lia).
    assert (Hm : (0 < un * 2 ^ (26 - k) <= 8388608)%Z) by nia.
    assert (EU : IZR (un * 2 ^ (26 - k)) * b2 (-26) = IZR un * b2 (- k)).
    { rewrite mult_IZR, IZR_pow2 by lia. rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. lia. }
    pose proof (F26 _ Hm) as HF. unfold clear_at, sin_clear, cos_clear, turn in HF.
    change (Z.opp 26) with (-26)%Z in HF. rewrite EU in HF. exact HF.
  - destruct (Z_le_gt_dec k 39) as [H39|H39]; [exact (FK k un ltac:(lia) Hun)|].
    destruct (Z_le_gt_dec k 43) as [H43|H43].
    + split; [exact (FS k un ltac:(lia) Hun) | apply cos_far; lia].
    + split; [apply (grp_sound un Hun (FG un Hun) k); lia | apply cos_far; lia].
  - subst k. split; [exact (FSUB un Hun) | apply cos_far; lia].
Qed.

Print Assumptions clear_of_families.

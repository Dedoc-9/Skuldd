(* CRQF_HornerOk.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   THE FIRST TIER'S HORNER LOOP. crqf_horner cs n W (CRQF_Fast_Statement.v) runs g = cs[n - 1], then for i from
   n - 1 down to 1: t = g * W on two words; no if t's high word reaches 2^48; d = t / 2^48; no if d > cs[i - 1];
   g = cs[i - 1] - d. crqf_horner_ok: on 64-bit constants, 1 <= n <= length cs and a 64-bit W, it passes every
   guard, and it says no or returns hornerE 48 (firstn n cs) W (CRQ_NDefs.v's 48-bit evaluator) as a 64-bit word.
   So a yes of the C loop is the evaluator that nsin and ncos judge. Integers and lists only; nothing assumed. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_FoldInt CRQ_NoWrap_Statement CRQ_NoWrap.
From MKF.sincos32c Require Import CRQL_Limb_Statement.
From MKF.sincos32c_fast Require Import CRQF_Plan CRQF_Fast_Statement.
From MKF.sincos32c_fast Require Import CRQ_NDefs.
From MKF.sincos32c_fast Require Import CRQF_Words.
Import ListNotations.
Local Open Scope Z_scope.

Local Notation T64 := 18446744073709551616.

(* ---- list facts ---- *)

Lemma crqf_at_nth : forall (cs : list Z) (i : nat), (i < length cs)%nat ->
  crqf_at cs (Z.of_nat i) = Some (nth i cs 0).
Proof.
  intros cs i H. unfold crqf_at. destruct (Z.ltb_spec (Z.of_nat i) 0) as [Hn|Hn]; [lia|].
  rewrite Nat2Z.id. apply nth_error_nth'. exact H.
Qed.

Lemma skipn_firstn_S : forall (cs : list Z) (n i : nat), (i < n)%nat -> (n <= length cs)%nat ->
  skipn i (firstn n cs) = nth i cs 0 :: skipn (S i) (firstn n cs).
Proof.
  induction cs as [|c cs IH]; intros n i Hi Hn.
  - cbn [length] in Hn. lia.
  - destruct n as [|n]; [lia|]. destruct i as [|i].
    + reflexivity.
    + cbn [firstn skipn nth]. apply IH; cbn [length] in Hn; lia.
Qed.

Lemma skipn_firstn_end : forall (cs : list Z) (n : nat), (n <= length cs)%nat -> skipn n (firstn n cs) = [].
Proof.
  intros cs n Hn. apply skipn_all2. rewrite firstn_length_le by exact Hn. lia.
Qed.

(* ---- hz: the evaluator over the constants i to n - 1 ---- *)

Definition hz (cs : list Z) (n i : nat) (W : Z) : Z := hornerE 48 (skipn i (firstn n cs)) W.

Lemma hz_last : forall (cs : list Z) (N : nat) (W : Z), (1 <= N)%nat -> (N <= length cs)%nat ->
  hz cs N (N - 1) W = nth (N - 1) cs 0.
Proof.
  intros cs N W H1 H2. unfold hz. rewrite (skipn_firstn_S cs N (N - 1)) by lia.
  replace (S (N - 1)) with N by lia. rewrite skipn_firstn_end by lia. reflexivity.
Qed.

Lemma hz_step : forall (cs : list Z) (N i : nat) (W : Z), (i + 1 < N)%nat -> (N <= length cs)%nat ->
  hz cs N i W = nth i cs 0 - Z.shiftr (hz cs N (S i) W * W) 48.
Proof.
  intros cs N i W Hi HN. unfold hz.
  rewrite (skipn_firstn_S cs N i) by lia. rewrite (skipn_firstn_S cs N (S i)) by lia.
  reflexivity.
Qed.

(* ---- one step of the loop ---- *)

Lemma hstep_none : forall (cs : list Z) (W i : Z), crqf_hstep cs W (Some None) i = Some None.
Proof. intros cs W i. reflexivity. Qed.

Theorem hstep_ok : forall (cs : list Z) (W g i c : Z), 0 <= g < T64 -> 0 <= W < T64 -> 1 <= i < 4294967296 ->
  crqf_at cs (i - 1) = Some c -> 0 <= c < T64 ->
  crqf_hstep cs W (Some (Some g)) i = Some None \/
  (crqf_hstep cs W (Some (Some g)) i = Some (Some (c - Z.shiftr (g * W) 48)) /\
   0 <= c - Z.shiftr (g * W) 48 < T64).
Proof.
  intros cs W g i c Hg HW Hi Hc Hc0. unfold crqf_hstep. cbn [bind].
  rewrite (crqf_mul_ok g W Hg HW). cbn [bind fst snd].
  pose proof (mul_hi_lt g W Hg HW) as Hh.
  assert (Eqr : g * W = T64 * (g * W / T64) + g * W mod T64) by (apply Z.div_mod; lia).
  pose proof (Z.mod_pos_bound (g * W) T64 ltac:(lia)) as Hr.
  assert (Hd0 : 0 <= Z.shiftr (g * W) 48) by (apply Z.shiftr_nonneg; nia).
  set (q := g * W / T64) in *. set (r := g * W mod T64) in *.
  rewrite (shr_div 64 q 48) by lia. cbn [bind].
  destruct (Z.eqb_spec (q / 2 ^ 48) 0) as [H48|H48]; cbn [negb]; [|left; reflexivity].
  assert (Hq48 : q < 281474976710656).
  { destruct (Z.lt_ge_cases q 281474976710656) as [H|H]; [exact H|]. exfalso.
    change (2 ^ 48) with 281474976710656 in H48.
    assert (1 <= q / 281474976710656) by (apply Z.div_le_lower_bound; lia). lia. }
  unfold sub.
  rewrite (shl_mul 64 q 16) by (try lia; change (Z.shiftl 1 64) with T64; change (2 ^ 16) with 65536; lia).
  cbn [bind].
  rewrite (shr_div 64 r 48) by lia. cbn [bind].
  assert (Hr48 : 0 <= r / 2 ^ 48 < 2 ^ 16).
  { change (2 ^ 48) with 281474976710656. change (2 ^ 16) with 65536.
    split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]. }
  assert (Ed : Z.lor (q * 2 ^ 16) (r / 2 ^ 48) = Z.shiftr (g * W) 48).
  { rewrite (lor_high_low q 16 (r / 2 ^ 48) ltac:(lia) Hr48).
    rewrite Z.shiftr_div_pow2 by lia. rewrite Eqr.
    change T64 with (2 ^ 16 * 2 ^ 48).
    replace (2 ^ 16 * 2 ^ 48 * q + r) with (q * 2 ^ 16 * 2 ^ 48 + r) by ring.
    rewrite Z.div_add_l by (apply Z.pow_nonzero; lia). reflexivity. }
  rewrite Ed.
  rewrite (word_some 32 (i - 1)) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
  rewrite Hc. cbn [bind].
  destruct (Z.gtb_spec (Z.shiftr (g * W) 48) c) as [Hgt|Hle]; [left; reflexivity|].
  rewrite (word64_some (c - Z.shiftr (g * W) 48)) by lia. cbn [bind].
  right. split; [reflexivity | lia].
Qed.

(* ---- the loop ---- *)

Definition hloop (cs : list Z) (W : Z) (N m : nat) : option (option Z) :=
  fold_left (crqf_hstep cs W) (map (fun j : nat => Z.of_nat (N - 1) - Z.of_nat j) (seq 0 m))
    (Some (Some (nth (N - 1) cs 0))).

Lemma hloop_S : forall (cs : list Z) (W : Z) (N m : nat),
  hloop cs W N (S m) = crqf_hstep cs W (hloop cs W N m) (Z.of_nat (N - 1) - Z.of_nat m).
Proof.
  intros cs W N m. unfold hloop. rewrite seq_S, map_app, fold_left_app. reflexivity.
Qed.

Lemma horner_loop : forall (cs : list Z) (N : nat) (W : Z),
  (1 <= N)%nat -> (N <= length cs)%nat -> (N <= 1000)%nat -> (forall c, In c cs -> 0 <= c < T64) ->
  0 <= W < T64 -> forall m : nat, (m <= N - 1)%nat ->
  hloop cs W N m = Some None \/
  (exists g, hloop cs W N m = Some (Some g) /\ g = hz cs N (N - 1 - m) W /\ 0 <= g < T64).
Proof.
  intros cs N W HN HL Hb Hcs HW m. induction m as [|m IH]; intro Hm.
  - right. exists (nth (N - 1) cs 0). split; [reflexivity|]. split.
    + replace (N - 1 - 0)%nat with (N - 1)%nat by lia. symmetry. apply hz_last; lia.
    + apply Hcs. apply nth_In. lia.
  - rewrite hloop_S. destruct (IH ltac:(lia)) as [E|(g & E & Eg & Hg)].
    + rewrite E. left. reflexivity.
    + rewrite E.
      assert (Hc : crqf_at cs (Z.of_nat (N - 1) - Z.of_nat m - 1) = Some (nth (N - 1 - S m) cs 0)).
      { replace (Z.of_nat (N - 1) - Z.of_nat m - 1) with (Z.of_nat (N - 1 - S m)) by lia.
        apply crqf_at_nth. lia. }
      assert (Hc0 : 0 <= nth (N - 1 - S m) cs 0 < T64) by (apply Hcs; apply nth_In; lia).
      destruct (hstep_ok cs W g (Z.of_nat (N - 1) - Z.of_nat m) (nth (N - 1 - S m) cs 0) Hg HW
                  ltac:(lia) Hc Hc0) as [E2|[E2 Hb2]].
      * left. exact E2.
      * right. exists (nth (N - 1 - S m) cs 0 - Z.shiftr (g * W) 48). split; [exact E2|]. split; [|exact Hb2].
        rewrite (hz_step cs N (N - 1 - S m) W) by lia.
        replace (S (N - 1 - S m)) with (N - 1 - m)%nat by lia. rewrite <- Eg. reflexivity.
Qed.

Theorem crqf_horner_ok : forall (cs : list Z) (N : nat) (W : Z),
  (1 <= N)%nat -> (N <= length cs)%nat -> (N <= 1000)%nat -> (forall c, In c cs -> 0 <= c < T64) ->
  0 <= W < T64 ->
  crqf_horner cs (Z.of_nat N) W = Some None \/
  (exists g, crqf_horner cs (Z.of_nat N) W = Some (Some g) /\ g = hornerE 48 (firstn N cs) W /\ 0 <= g < T64).
Proof.
  intros cs N W HN HL Hb Hcs HW. unfold crqf_horner. unfold sub.
  rewrite (word_some 32 (Z.of_nat N - 1)) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
  replace (Z.of_nat N - 1) with (Z.of_nat (N - 1)) by lia.
  rewrite (crqf_at_nth cs (N - 1)) by lia. cbn [bind].
  rewrite Nat2Z.id.
  destruct (horner_loop cs N W HN HL Hb Hcs HW (N - 1) (le_n _)) as [E|(g & E & Eg & Hg)];
    unfold hloop in E.
  - left. exact E.
  - right. exists g. split; [exact E|]. split; [|exact Hg].
    replace (N - 1 - (N - 1))%nat with 0%nat in Eg by lia. exact Eg.
Qed.

Print Assumptions hstep_ok.
Print Assumptions crqf_horner_ok.

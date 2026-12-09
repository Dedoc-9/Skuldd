(* CRQ_Format.v, for version 2 of the statements: lemma L0 of the proof plan for SINCOS32_CR. The statement's own
   words for a pattern (SINCOS32_CR_Statement.v: pattern32, finite_pattern32, biased32, trailing32, negative32,
   mant32, expo32, value32) and what follows from them alone: every pattern's value lies on a grid, no value lies
   strictly between two neighbours of the grid, and a number strictly inside the two ties around a value has that
   value strictly nearest. No lemma here mentions the kernel crq.
   Ported from version 1's CRQ_Format.v (sha256 ead77fa5861275483026fd3abfa446e8be9fedeb3a9a3a1263b62d3548c350ff,
   2026-11-27) by gen/port.py. What changed: the outside reviewer's file is not imported, and its words are the
   statement's; value_decode is value32 unfolded once (version 1 proved it of the reviewer's value through two
   lemmas on the reviewer's powers of two, which are gone with them); b2, mant32, expo32, norm32, tie_hi and
   tie_lo are no longer defined here: they are the statement set's (CRQ_Clear.v, SINCOS32_CR_Statement.v); sgn32
   is new, the sign as a real factor in the statement's word negative32. Every other line is version 1's.
   Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch; it is not part of the
   statement. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Clear SINCOS32_CR_Statement.
Local Open Scope Z_scope.
Local Open Scope R_scope.

(* ---- powers of two ---- *)

Lemma IZR_pow2 : forall e : Z, (0 <= e)%Z -> IZR (2 ^ e) = b2 e.
Proof. intros e He. exact (IZR_Zpower radix2 e He). Qed.

Lemma b2_step : forall e : Z, b2 e = 2 * b2 (e - 1).
Proof.
  intro e. replace (b2 e) with (b2 (1 + (e - 1))) by (f_equal; lia).
  rewrite bpow_plus. reflexivity.
Qed.

(* ---- a pattern's value as sign, mantissa and exponent ---- *)

(* the sign of a pattern as a real factor, in the statement's word for the sign bit *)
Definition sgn32 (p : Z) : R := if negative32 p then -1 else 1.

(* value32 is written as sign times mantissa times a power of two: this is its definition, unfolded once *)
Lemma value_decode : forall p : Z,
  value32 p = sgn32 p * (IZR (mant32 p) * b2 (expo32 p)).
Proof. intro p. unfold value32, sgn32. reflexivity. Qed.

Lemma sign_factor_cases : forall p : Z, sgn32 p = 1 \/ sgn32 p = -1.
Proof. intro p. unfold sgn32, negative32. destruct (Z.testbit p 31); auto. Qed.

Lemma mant32_range : forall p : Z, (0 <= mant32 p < 16777216)%Z.
Proof.
  intro p. unfold mant32, trailing32.
  pose proof (Z.mod_pos_bound p 8388608 ltac:(lia)) as H.
  destruct (Z.eqb (biased32 p) 0); lia.
Qed.

Lemma expo32_ge : forall p : Z, (-149 <= expo32 p)%Z.
Proof.
  intro p. unfold expo32. destruct (Z.eqb_spec (biased32 p) 0) as [H|H]; [lia|].
  unfold biased32 in *.
  pose proof (Z.mod_pos_bound (p / 8388608) 256 ltac:(lia)) as Hb. lia.
Qed.

(* ---- the grid ---- *)

Lemma grid_of_expo : forall p e : Z, (e <= expo32 p)%Z ->
  exists z : Z, value32 p = IZR z * b2 e.
Proof.
  intros p e Hle. rewrite value_decode.
  exists ((if Z.testbit p 31 then -1 else 1) * (mant32 p * 2 ^ (expo32 p - e)))%Z.
  unfold sgn32, negative32.
  rewrite !mult_IZR, IZR_pow2 by lia.
  replace (b2 (expo32 p)) with (b2 (expo32 p - e) * b2 e).
  2:{ rewrite <- bpow_plus. f_equal. lia. }
  destruct (Z.testbit p 31); cbv beta iota; ring.
Qed.

Lemma finite_grid : forall p e : Z,
  b2 (e + 23) <= Rabs (value32 p) -> exists z : Z, value32 p = IZR z * b2 e.
Proof.
  intros p e H.
  destruct (Z_le_dec e (expo32 p)) as [Hle|Hgt]; [apply grid_of_expo; exact Hle|].
  exfalso. rewrite value_decode in H.
  pose proof (mant32_range p) as Hm.
  assert (Hb : 0 < b2 (expo32 p)) by apply bpow_gt_0.
  assert (Hm0 : 0 <= IZR (mant32 p)) by (apply IZR_le; lia).
  assert (Hm1 : IZR (mant32 p) < 16777216) by (apply IZR_lt; lia).
  assert (Habs : Rabs (sgn32 p * (IZR (mant32 p) * b2 (expo32 p)))
                 = IZR (mant32 p) * b2 (expo32 p)).
  { destruct (sign_factor_cases p) as [Hs | Hs]; rewrite Hs.
    - rewrite Rmult_1_l. apply Rabs_pos_eq. apply Rmult_le_pos; lra.
    - replace (-1 * (IZR (mant32 p) * b2 (expo32 p))) with (- (IZR (mant32 p) * b2 (expo32 p))) by ring.
      rewrite Rabs_Ropp. apply Rabs_pos_eq. apply Rmult_le_pos; lra. }
  rewrite Habs in H.
  assert (Hle2 : b2 (expo32 p + 24) <= b2 (e + 23)) by (apply bpow_le; lia).
  rewrite bpow_plus in Hle2. change (b2 24) with 16777216 in Hle2.
  assert (Hlt : IZR (mant32 p) * b2 (expo32 p) < 16777216 * b2 (expo32 p))
    by (apply Rmult_lt_compat_r; lra).
  lra.
Qed.

(* ---- patterns built from their fields ---- *)

Definition enc32 (s : bool) (E F : Z) : Z := ((if s then 2147483648 else 0) + E * 8388608 + F)%Z.

Lemma testbit31 : forall p : Z, (0 <= p < 4294967296)%Z -> Z.testbit p 31 = (2147483648 <=? p)%Z.
Proof.
  intros p Hp.
  assert (Ht : Z.b2z (Z.testbit p 31) = ((p / 2 ^ 31) mod 2)%Z) by (apply Z.testbit_spec'; lia).
  change (2 ^ 31)%Z with 2147483648%Z in Ht.
  destruct (Z.leb_spec 2147483648 p); destruct (Z.testbit p 31); simpl Z.b2z in Ht;
    try reflexivity; exfalso; Z.div_mod_to_equations; lia.
Qed.

Lemma enc32_fields : forall (s : bool) (E F : Z), (0 <= E < 256)%Z -> (0 <= F < 8388608)%Z ->
  pattern32 (enc32 s E F) /\ biased32 (enc32 s E F) = E /\
  trailing32 (enc32 s E F) = F /\ Z.testbit (enc32 s E F) 31 = s.
Proof.
  intros s E F HE HF.
  assert (Hw : (0 <= enc32 s E F < 4294967296)%Z) by (unfold enc32; destruct s; lia).
  split; [exact Hw|]. split; [|split].
  - unfold biased32, enc32. destruct s; Z.div_mod_to_equations; lia.
  - unfold trailing32, enc32. destruct s; Z.div_mod_to_equations; lia.
  - rewrite testbit31 by exact Hw. unfold enc32. destruct s; [apply Z.leb_le | apply Z.leb_gt]; lia.
Qed.

Lemma enc32_normal : forall (s : bool) (E F : Z), (1 <= E <= 254)%Z -> (0 <= F < 8388608)%Z ->
  finite_pattern32 (enc32 s E F) /\ Z.testbit (enc32 s E F) 31 = s /\
  value32 (enc32 s E F) = (if s then -1 else 1) * (IZR (F + 8388608) * b2 (E - 150)).
Proof.
  intros s E F HE HF.
  destruct (enc32_fields s E F ltac:(lia) HF) as (Hw & He & Hf & Hs).
  split; [split; [exact Hw | rewrite He; lia] |].
  split; [exact Hs|].
  rewrite value_decode. unfold sgn32, negative32, mant32, expo32. rewrite He, Hf, Hs.
  destruct (Z.eqb_spec E 0); [exfalso; lia | reflexivity].
Qed.

Lemma enc32_sub : forall (s : bool) (F : Z), (0 <= F < 8388608)%Z ->
  finite_pattern32 (enc32 s 0 F) /\ Z.testbit (enc32 s 0 F) 31 = s /\
  value32 (enc32 s 0 F) = (if s then -1 else 1) * (IZR F * b2 (-149)).
Proof.
  intros s F HF.
  destruct (enc32_fields s 0 F ltac:(lia) HF) as (Hw & He & Hf & Hs).
  split; [split; [exact Hw | rewrite He; lia] |].
  split; [exact Hs|].
  rewrite value_decode. unfold sgn32, negative32, mant32, expo32. rewrite He, Hf, Hs.
  reflexivity.
Qed.

Lemma norm32_word : forall N e : Z, norm32 N e ->
  exists w : Z, finite_pattern32 w /\ value32 w = IZR N * b2 e.
Proof.
  intros N e [[HN He] | [HN He]].
  - exists (enc32 false (e + 150) (N - 8388608)).
    destruct (enc32_normal false (e + 150) (N - 8388608) ltac:(lia) ltac:(lia)) as (Hf & _ & Hv).
    split; [exact Hf|]. rewrite Hv. cbv beta iota.
    replace (N - 8388608 + 8388608)%Z with N by lia.
    replace (e + 150 - 150)%Z with e by lia. ring.
  - subst e. exists (enc32 false 0 N).
    destruct (enc32_sub false N ltac:(lia)) as (Hf & _ & Hv).
    split; [exact Hf|]. rewrite Hv. cbv beta iota. ring.
Qed.

(* ---- the other sign ---- *)

Definition flip32 (q : Z) : Z :=
  if (q <? 2147483648)%Z then (q + 2147483648)%Z else (q - 2147483648)%Z.

Lemma flip32_value : forall q : Z, finite_pattern32 q ->
  finite_pattern32 (flip32 q) /\ value32 (flip32 q) = - value32 q.
Proof.
  intros q [[Hq0 Hq1] Hfin].
  assert (Hw : (0 <= flip32 q < 4294967296)%Z)
    by (unfold flip32; destruct (Z.ltb_spec q 2147483648); lia).
  assert (He : biased32 (flip32 q) = biased32 q).
  { unfold biased32, flip32. destruct (Z.ltb_spec q 2147483648); Z.div_mod_to_equations; lia. }
  assert (Hf : trailing32 (flip32 q) = trailing32 q).
  { unfold trailing32, flip32. destruct (Z.ltb_spec q 2147483648); Z.div_mod_to_equations; lia. }
  assert (Hs : Z.testbit (flip32 q) 31 = negb (Z.testbit q 31)).
  { rewrite (testbit31 (flip32 q)) by exact Hw. rewrite (testbit31 q) by lia.
    unfold flip32. destruct (Z.ltb_spec q 2147483648) as [Hlt|Hge].
    - replace (2147483648 <=? q)%Z with false by (symmetry; apply Z.leb_gt; lia).
      simpl negb. apply Z.leb_le. lia.
    - replace (2147483648 <=? q)%Z with true by (symmetry; apply Z.leb_le; lia).
      simpl negb. apply Z.leb_gt. lia. }
  split.
  - split; [exact Hw | rewrite He; exact Hfin].
  - rewrite !value_decode. unfold sgn32, negative32, mant32, expo32. rewrite He, Hf, Hs.
    destruct (Z.testbit q 31); simpl negb; cbv beta iota; ring.
Qed.

(* ---- no value strictly between two neighbours of the grid ---- *)

Lemma no_between : forall (N e : Z) (s : R) (q : Z),
  (s = 1 \/ s = -1) ->
  ((8388608 <= N)%Z \/ e = (-149)%Z) -> (0 <= N)%Z ->
  IZR N * b2 e < s * value32 q -> s * value32 q < IZR (N + 1) * b2 e -> False.
Proof.
  intros N e s q Hs HN HN0 H1 H2.
  assert (Hb : 0 < b2 e) by apply bpow_gt_0.
  assert (HN0' : 0 <= IZR N) by (apply IZR_le; exact HN0).
  assert (Hz : exists z : Z, value32 q = IZR z * b2 e).
  { destruct HN as [HN | HN].
    - apply finite_grid. rewrite bpow_plus. change (b2 23) with 8388608.
      assert (HN' : 8388608 <= IZR N) by (apply IZR_le; exact HN).
      apply Rle_trans with (IZR N * b2 e).
      + rewrite (Rmult_comm (b2 e)). apply Rmult_le_compat_r; lra.
      + destruct Hs as [Hs | Hs]; rewrite Hs in H1.
        * rewrite Rmult_1_l in H1. apply Rle_trans with (value32 q); [lra | apply Rle_abs].
        * apply Rle_trans with (- value32 q); [lra | rewrite <- Rabs_Ropp; apply Rle_abs].
    - rewrite HN. apply grid_of_expo. apply expo32_ge. }
  destruct Hz as [z Hz]. rewrite Hz in H1, H2.
  destruct Hs as [Hs | Hs]; rewrite Hs in H1, H2.
  - assert (Ha : IZR N < IZR z) by (apply (Rmult_lt_reg_r (b2 e)); [exact Hb | lra]).
    assert (Hc : IZR z < IZR (N + 1)) by (apply (Rmult_lt_reg_r (b2 e)); [exact Hb | lra]).
    apply lt_IZR in Ha. apply lt_IZR in Hc. lia.
  - assert (Ha : IZR N < IZR (- z))
      by (rewrite opp_IZR; apply (Rmult_lt_reg_r (b2 e)); [exact Hb | lra]).
    assert (Hc : IZR (- z) < IZR (N + 1))
      by (rewrite opp_IZR; apply (Rmult_lt_reg_r (b2 e)); [exact Hb | lra]).
    apply lt_IZR in Ha. apply lt_IZR in Hc. lia.
Qed.

(* ---- the two ties around a value, and strict nearness between them ---- *)

Lemma between_nearest : forall lo v hi x g : R,
  lo < v -> v < hi -> (lo + v) / 2 < x -> x < (v + hi) / 2 -> (g <= lo \/ hi <= g) ->
  Rabs (v - x) < Rabs (g - x).
Proof.
  intros lo v hi x g H1 H2 H3 H4 [Hg|Hg];
    unfold Rabs; destruct (Rcase_abs (v - x)); destruct (Rcase_abs (g - x)); lra.
Qed.

Lemma lower_neighbour : forall N e : Z, norm32 N e ->
  exists N' e' : Z,
    ((8388608 <= N')%Z \/ e' = (-149)%Z) /\ (0 <= N')%Z /\
    IZR (N' + 1) * b2 e' = IZR N * b2 e /\
    (IZR N' * b2 e' + IZR N * b2 e) / 2 = tie_lo N e.
Proof.
  intros N e Hn. unfold tie_lo.
  destruct (andb (Z.eqb N 8388608) (Z.ltb (-149) e)) eqn:Hbd; cbv beta iota.
  - apply andb_true_iff in Hbd. destruct Hbd as [Hb1 Hb2].
    apply Z.eqb_eq in Hb1. apply Z.ltb_lt in Hb2.
    exists (2 * N - 1)%Z, (e - 1)%Z.
    split; [left; lia|]. split; [lia|]. split.
    + replace (2 * N - 1 + 1)%Z with (2 * N)%Z by lia.
      rewrite mult_IZR, (b2_step e). ring.
    + rewrite !minus_IZR, !mult_IZR, (b2_step e), (b2_step (e - 1)).
      replace (e - 1 - 1)%Z with (e - 2)%Z by lia. field.
  - exists (N - 1)%Z, e.
    apply andb_false_iff in Hbd.
    split; [|split; [|split]].
    + destruct Hn as [[Hn1 Hn2] | [Hn1 Hn2]]; [|right; exact Hn2].
      destruct Hbd as [Hb|Hb].
      * apply Z.eqb_neq in Hb. left; lia.
      * apply Z.ltb_ge in Hb. right; lia.
    + destruct Hn as [[Hn1 Hn2] | [Hn1 Hn2]]; lia.
    + replace (N - 1 + 1)%Z with N by lia. reflexivity.
    + rewrite !minus_IZR, !mult_IZR, (b2_step e). field.
Qed.

(* x strictly between the two ties around N * 2^e: that value is strictly nearer to x than any other pattern's
   value, on either sign (s is 1 or -1) *)
Theorem clear_nearest : forall (N e : Z) (s x : R) (q : Z),
  norm32 N e -> (s = 1 \/ s = -1) ->
  tie_lo N e < x -> x < tie_hi N e ->
  s * value32 q <> IZR N * b2 e ->
  Rabs (IZR N * b2 e - x) < Rabs (s * value32 q - x).
Proof.
  intros N e s x q Hn Hs Hlo Hhi Hne.
  destruct (lower_neighbour N e Hn) as (N' & e' & HN'a & HN'b & Hv & Ht).
  assert (Hpos : 0 < b2 e) by apply bpow_gt_0.
  assert (Hpos' : 0 < b2 e') by apply bpow_gt_0.
  assert (HNe : ((8388608 <= N)%Z \/ e = (-149)%Z) /\ (0 <= N)%Z).
  { destruct Hn as [[Hn1 Hn2] | [Hn1 Hn2]]; split; lia. }
  destruct HNe as [HNa HNb].
  assert (Hlov : IZR N' * b2 e' < IZR N * b2 e).
  { rewrite <- Hv, plus_IZR. lra. }
  assert (Hvhi : IZR N * b2 e < IZR (N + 1) * b2 e).
  { rewrite plus_IZR. lra. }
  assert (Hg : s * value32 q <= IZR N' * b2 e' \/ IZR (N + 1) * b2 e <= s * value32 q).
  { destruct (Rtotal_order (s * value32 q) (IZR N * b2 e)) as [Hlt | [Heq | Hgt]].
    - left. destruct (Rle_or_lt (s * value32 q) (IZR N' * b2 e')) as [Hle|Hlt2]; [exact Hle|].
      exfalso. apply (no_between N' e' s q Hs HN'a HN'b Hlt2). rewrite Hv. exact Hlt.
    - exfalso. exact (Hne Heq).
    - right. destruct (Rle_or_lt (IZR (N + 1) * b2 e) (s * value32 q)) as [Hle|Hlt2]; [exact Hle|].
      exfalso. exact (no_between N e s q Hs HNa HNb Hgt Hlt2). }
  apply (between_nearest (IZR N' * b2 e') (IZR N * b2 e) (IZR (N + 1) * b2 e) x _ Hlov Hvhi).
  - rewrite Ht. exact Hlo.
  - unfold tie_hi in Hhi. rewrite plus_IZR, mult_IZR in Hhi. rewrite plus_IZR, (b2_step e). lra.
  - exact Hg.
Qed.

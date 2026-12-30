(* CRQF_ChkOk.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   THE FIRST TIER'S CHECK. crqf_chk P Q E (CRQF_Fast_Statement.v) is the C text's form of CRQ_NDefs.v's e_chk on
   a number held as two 64-bit words. crqf_chk_ok: for a number X below 2^64 (2^64 - 1) held as (X / 2^64,
   X mod 2^64), an allowance E below 2^64 and -400 <= Q <= 0, crqf_chk passes every guard, and it says no, or says
   yes with the pattern of e_cand X Q (cpat) where e_chk X Q E is true. So a yes of the C check is a yes of the
   check that CRQ_Narrow.v's chk_sound and nsin_sound read, and the pattern it writes is the candidate that check
   judged. Integers only; nothing assumed. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_FoldInt CRQ_NoWrap_Statement CRQ_NoWrap.
From MKF.sincos32c Require Import CRQL_Limb_Statement.
From MKF.sincos32c_fast Require Import CRQF_Plan CRQF_Fast_Statement.
From MKF.sincos32c_fast Require Import CRQ_NDefs.
From MKF.sincos32c_fast Require Import CRQF_Words.
Import ListNotations.
Local Open Scope Z_scope.

Local Notation T64 := 18446744073709551616.
Local Notation T128 := 340282366920938463463374607431768211456.

(* the pattern crqf_ties writes for a candidate (N, e): (e + 149) * 2^23 + N *)
Definition cpat (c : Z * Z) : Z := (snd c + 149) * 8388608 + fst c.

(* e_chk after its candidate: the four tests *)
Definition e_chk_core (N e Q E X : Z) : bool :=
  e_norm32b N e && (Q <=? e - 2) && (e_tlo N e Q + E <? X) && (X + E <? e_thi N e Q).

Lemma e_chk_core_eq : forall X Q E : Z, e_chk X Q E = e_chk_core (fst (e_cand X Q)) (snd (e_cand X Q)) Q E X.
Proof. intros X Q E. reflexivity. Qed.

(* ---- two-word helpers in the form (X / 2^64, X mod 2^64) ---- *)

Lemma shl_small : forall x s : Z, 0 <= x < 67108864 -> 0 <= s <= 100 ->
  0 <= x * 2 ^ s < 85070591730234615865843651857942052864.
Proof.
  intros x s Hx Hs. pose proof (pow2_pos s ltac:(lia)) as P.
  assert (H : 2 ^ s <= 2 ^ 100) by (apply Z.pow_le_mono_r; lia).
  change (2 ^ 100) with 1267650600228229401496703205376 in H. nia.
Qed.

Lemma add_split : forall V e : Z, 0 <= V -> 0 <= e < T64 -> V + e < T128 ->
  crqf_add (V / T64, V mod T64) e = Some ((V + e) / T64, (V + e) mod T64).
Proof.
  intros V e HV He Hv.
  pose proof (Z.div_mod V T64 ltac:(lia)) as D. pose proof (Z.mod_pos_bound V T64 ltac:(lia)) as M.
  assert (Hq : 0 <= V / T64) by (apply Z.div_pos; lia).
  rewrite crqf_add_ok by lia. rewrite <- D. reflexivity.
Qed.

Lemma lt_split : forall A B : Z, crqf_lt (A / T64, A mod T64) (B / T64, B mod T64) = (A <? B).
Proof.
  intros A B. pose proof (Z.div_mod A T64 ltac:(lia)) as DA. pose proof (Z.div_mod B T64 ltac:(lia)) as DB.
  pose proof (Z.mod_pos_bound A T64 ltac:(lia)). pose proof (Z.mod_pos_bound B T64 ltac:(lia)).
  rewrite crqf_lt_ok by lia. rewrite <- DA, <- DB. reflexivity.
Qed.

Lemma shl_split : forall x s : Z, 0 <= x < T64 -> 0 <= s < 128 -> x * 2 ^ s < T128 ->
  crqf_shl x s = Some ((x * 2 ^ s) / T64, (x * 2 ^ s) mod T64).
Proof. intros x s H1 H2 H3. apply crqf_shl_ok; assumption. Qed.

Lemma cut_nonneg : forall X sh : Z, 0 <= X -> 1 <= sh -> 0 <= cut X sh.
Proof.
  intros X sh HX Hs. rewrite cut_shift by lia.
  pose proof (pow2_pos (sh - 1) ltac:(lia)) as P.
  assert (0 <= X / 2 ^ (sh - 1)) by (apply Z.div_pos; lia).
  pose proof (Z.mod_pos_bound (X / 2 ^ (sh - 1)) 2 ltac:(lia)).
  assert (0 <= X / 2 ^ (sh - 1) / 2) by (apply Z.div_pos; lia). lia.
Qed.

Lemma crqf_cut_okX : forall X sh : Z, 0 <= X < T64 * T64 -> 1 <= sh <= 128 -> X / 2 ^ (sh - 1) < T64 ->
  crqf_cut (X / T64, X mod T64) sh = Some (cut X sh).
Proof.
  intros X sh HX Hs Hv. pose proof (Z.div_mod X T64 ltac:(lia)) as D.
  pose proof (Z.mod_pos_bound X T64 ltac:(lia)) as M.
  assert (Hq : 0 <= X / T64 < T64) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  rewrite crqf_cut_ok by (try lia; rewrite <- D; exact Hv). rewrite <- D. reflexivity.
Qed.

(* ---- crqf_log2 on two words ---- *)

Lemma log2_split : forall X : Z, 0 < X < T64 * T64 ->
  (if X / T64 =? 0 then crqf_log2 (X mod T64) else (do l <- crqf_log2 (X / T64); crqf_int (64 + l)))
  = Some (Z.log2 X).
Proof.
  intros X HX. pose proof (Z.div_mod X T64 ltac:(lia)) as D.
  pose proof (Z.mod_pos_bound X T64 ltac:(lia)) as M.
  assert (Hq : 0 <= X / T64 < T64) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  destruct (Z.eqb_spec (X / T64) 0) as [H0|H0].
  - cbn [bind]. rewrite (Z.mod_small X T64) by lia. apply crqf_log2_ok. lia.
  - cbn [bind]. rewrite crqf_log2_ok by lia. cbn [bind].
    set (h := X / T64) in *. set (l := X mod T64) in *.
    pose proof (Z.log2_spec h ltac:(lia)) as [S1 S2].
    assert (Hl : Z.log2 h < 64) by (apply Z.log2_lt_pow2; [lia | change (2 ^ 64) with T64; lia]).
    pose proof (Z.log2_nonneg h) as Hl0.
    rewrite (crqf_int_ok (64 + Z.log2 h)) by lia. f_equal.
    symmetry. apply Z.log2_unique; [lia|].
    rewrite Z.pow_succ_r by lia. rewrite Z.pow_add_r by lia. change (2 ^ 64) with T64.
    rewrite Z.pow_succ_r in S2 by lia. split; nia.
Qed.

(* ---- crqf_ties: the candidate's four tests and its pattern ---- *)

Theorem crqf_ties_ok : forall X Q E N e : Z,
  0 <= X < T64 * (T64 - 1) -> 0 <= E < T64 -> -1000 <= Q <= 1000 -> -1000 <= e <= 1000 -> 0 <= N ->
  crqf_ties (X / T64, X mod T64) Q E N e = Some None \/
  (crqf_ties (X / T64, X mod T64) Q E N e = Some (Some ((e + 149) * 8388608 + N)) /\
   e_chk_core N e Q E X = true).
Proof.
  intros X Q E N e HX HE HQ He HN0.
  unfold crqf_ties. fold (e_norm32b N e).
  destruct (e_norm32b N e) eqn:Hn; cbn [negb]; [|left; reflexivity].
  assert (HN : 0 < N < 16777216 /\ -149 <= e <= 104).
  { revert Hn. unfold e_norm32b.
    destruct (Z.leb_spec 8388608 N); destruct (Z.ltb_spec N 16777216); destruct (Z.leb_spec (-149) e);
    destruct (Z.leb_spec e 104); destruct (Z.ltb_spec 0 N); destruct (Z.ltb_spec N 8388608);
    destruct (Z.eqb_spec e (-149)); cbn [andb orb]; intro Hn; try discriminate Hn; lia. }
  rewrite (crqf_int_ok (e - 2)) by lia. cbn [bind].
  destruct (Z.leb_spec Q (e - 2)) as [Hq|Hq]; cbn [negb]; [|left; reflexivity].
  rewrite (crqf_int_ok (e - 1)) by lia. cbn [bind].
  rewrite (crqf_int_ok (e - 1 - Q)) by lia. cbn [bind].
  destruct (Z.gtb_spec (e - 1 - Q) 100) as [Hs|Hs]; [left; reflexivity|]. cbn [bind].
  rewrite (word64_some (2 * N)) by lia. cbn [bind].
  rewrite (word64_some (2 * N + 1)) by lia. cbn [bind].
  rewrite (word_some 32 (e - 1 - Q)) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
  pose proof (shl_small (2 * N + 1) (e - 1 - Q) ltac:(lia) ltac:(lia)) as Bh.
  rewrite (shl_split (2 * N + 1) (e - 1 - Q)) by lia. cbn [bind].
  assert (Ethi : e_thi N e Q = (2 * N + 1) * 2 ^ (e - 1 - Q))
    by (unfold e_thi; rewrite Z.shiftl_mul_pow2 by lia; reflexivity).
  destruct ((N =? 8388608) && (e >? -149)) eqn:Hb.
  - assert (HN8 : N = 8388608) by (apply andb_true_iff in Hb; destruct Hb as [Hb _]; apply Z.eqb_eq; exact Hb).
    assert (Et : e_tlo N e Q = (4 * N - 1) * 2 ^ (e - 2 - Q)).
    { unfold e_tlo. rewrite <- Z.gtb_ltb. rewrite Hb. rewrite !Z.shiftl_mul_pow2 by lia. reflexivity. }
    rewrite (word64_some (4 * N)) by lia. cbn [bind]. unfold sub.
    rewrite (word64_some (4 * N - 1)) by lia. cbn [bind].
    rewrite (crqf_int_ok (e - 1 - Q - 1)) by lia. cbn [bind].
    rewrite (word_some 32 (e - 1 - Q - 1)) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
    replace (e - 1 - Q - 1) with (e - 2 - Q) by ring.
    pose proof (shl_small (4 * N - 1) (e - 2 - Q) ltac:(lia) ltac:(lia)) as Bl.
    rewrite (shl_split (4 * N - 1) (e - 2 - Q)) by lia. cbn [bind].
    rewrite <- Et. rewrite <- Et in Bl.
    rewrite (add_split (e_tlo N e Q) E) by lia. cbn [bind].
    rewrite lt_split.
    destruct (Z.ltb_spec (e_tlo N e Q + E) X) as [H1|H1]; cbn [negb]; [|left; reflexivity].
    rewrite (add_split X E) by lia. cbn [bind].
    rewrite lt_split.
    destruct (Z.ltb_spec (X + E) ((2 * N + 1) * 2 ^ (e - 1 - Q))) as [H2|H2]; cbn [negb]; [|left; reflexivity].
    rewrite (crqf_int_ok (e + 149)) by lia. cbn [bind].
    rewrite (word_some 32 (e + 149)) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
    rewrite (shl_mul 32 (e + 149) 23) by (try lia; change (Z.shiftl 1 32) with 4294967296;
                                           change (2 ^ 23) with 8388608; lia). cbn [bind].
    rewrite (word_some 32 N) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
    change (2 ^ 23) with 8388608.
    rewrite (word_some 32 ((e + 149) * 8388608 + N)) by (change (Z.shiftl 1 32) with 4294967296; lia).
    right. split; [reflexivity|].
    unfold e_chk_core. rewrite Hn, Ethi.
    replace (Q <=? e - 2) with true by (symmetry; apply Z.leb_le; lia).
    replace (e_tlo N e Q + E <? X) with true by (symmetry; apply Z.ltb_lt; lia).
    replace (X + E <? (2 * N + 1) * 2 ^ (e - 1 - Q)) with true by (symmetry; apply Z.ltb_lt; lia).
    reflexivity.
  - assert (Et : e_tlo N e Q = (2 * N - 1) * 2 ^ (e - 1 - Q)).
    { unfold e_tlo. rewrite <- Z.gtb_ltb. rewrite Hb. rewrite !Z.shiftl_mul_pow2 by lia. reflexivity. }
    unfold sub.
    rewrite (word64_some (2 * N - 1)) by lia. cbn [bind].
    pose proof (shl_small (2 * N - 1) (e - 1 - Q) ltac:(lia) ltac:(lia)) as Bl.
    rewrite (shl_split (2 * N - 1) (e - 1 - Q)) by lia. cbn [bind].
    rewrite <- Et. rewrite <- Et in Bl.
    rewrite (add_split (e_tlo N e Q) E) by lia. cbn [bind].
    rewrite lt_split.
    destruct (Z.ltb_spec (e_tlo N e Q + E) X) as [H1|H1]; cbn [negb]; [|left; reflexivity].
    rewrite (add_split X E) by lia. cbn [bind].
    rewrite lt_split.
    destruct (Z.ltb_spec (X + E) ((2 * N + 1) * 2 ^ (e - 1 - Q))) as [H2|H2]; cbn [negb]; [|left; reflexivity].
    rewrite (crqf_int_ok (e + 149)) by lia. cbn [bind].
    rewrite (word_some 32 (e + 149)) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
    rewrite (shl_mul 32 (e + 149) 23) by (try lia; change (Z.shiftl 1 32) with 4294967296;
                                           change (2 ^ 23) with 8388608; lia). cbn [bind].
    rewrite (word_some 32 N) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
    change (2 ^ 23) with 8388608.
    rewrite (word_some 32 ((e + 149) * 8388608 + N)) by (change (Z.shiftl 1 32) with 4294967296; lia).
    right. split; [reflexivity|].
    unfold e_chk_core. rewrite Hn, Ethi.
    replace (Q <=? e - 2) with true by (symmetry; apply Z.leb_le; lia).
    replace (e_tlo N e Q + E <? X) with true by (symmetry; apply Z.ltb_lt; lia).
    replace (X + E <? (2 * N + 1) * 2 ^ (e - 1 - Q)) with true by (symmetry; apply Z.ltb_lt; lia).
    reflexivity.
Qed.

(* ---- crqf_chk ---- *)

Theorem crqf_chk_ok : forall X Q E : Z, 0 <= X < T64 * (T64 - 1) -> 0 <= E < T64 -> -400 <= Q <= 0 ->
  crqf_chk (X / T64, X mod T64) Q E = Some None \/
  (crqf_chk (X / T64, X mod T64) Q E = Some (Some (cpat (e_cand X Q))) /\ e_chk X Q E = true).
Proof.
  intros X Q E HX HE HQ. unfold crqf_chk. cbn [fst snd].
  destruct (Z.eq_dec X 0) as [Ez|Ez].
  - subst X. left. reflexivity.
  - assert (Ec : ((X / T64 =? 0) && (X mod T64 =? 0)) = false).
    { pose proof (Z.div_mod X T64 ltac:(lia)) as D.
      destruct (Z.eqb_spec (X / T64) 0); destruct (Z.eqb_spec (X mod T64) 0); try reflexivity; lia. }
    rewrite Ec. cbn [bind].
    rewrite (log2_split X) by lia. cbn [bind].
    pose proof (Z.log2_nonneg X) as L0.
    assert (L1 : Z.log2 X < 128) by (apply Z.log2_lt_pow2; [lia | change (2 ^ 128) with T128; lia]).
    pose proof (Z.log2_spec X ltac:(lia)) as [S1 S2].
    rewrite (crqf_int_ok (Z.log2 X + Q)) by lia. cbn [bind].
    rewrite e_chk_core_eq.
    destruct (Z.geb_spec (Z.log2 X + Q) (-126)) as [Hn|Hn].
    + rewrite (crqf_int_ok (Z.log2 X - 23)) by lia. cbn [bind].
      destruct (Z.ltb_spec (Z.log2 X - 23) 1) as [Hs|Hs]; [left; reflexivity|]. cbn [bind].
      assert (Hv : X / 2 ^ (Z.log2 X - 23 - 1) < T64).
      { apply Z.div_lt_upper_bound; [apply pow2_pos; lia|].
        assert (E25 : 2 ^ Z.succ (Z.log2 X) = 2 ^ (Z.log2 X - 23 - 1) * 2 ^ 25).
        { rewrite <- Z.pow_add_r by lia. f_equal. lia. }
        change (2 ^ 25) with 33554432 in E25. pose proof (pow2_pos (Z.log2 X - 23 - 1) ltac:(lia)). nia. }
      rewrite (crqf_cut_okX X (Z.log2 X - 23)) by lia. cbn [bind].
      pose proof (cut_nonneg X (Z.log2 X - 23) ltac:(lia) ltac:(lia)) as Cn.
      destruct (Z.eqb_spec (cut X (Z.log2 X - 23)) 16777216) as [Hc|Hc].
      * rewrite (crqf_int_ok (Z.log2 X - 22)) by lia. cbn [bind].
        rewrite (crqf_int_ok (Z.log2 X - 22 + Q)) by lia. cbn [bind].
        assert (Ecand : e_cand X Q = (8388608, Z.log2 X - 22 + Q)).
        { unfold e_cand. cbv zeta. destruct (Z.geb_spec (Z.log2 X + Q) (-126)); [|lia]. rewrite Hc. reflexivity. }
        rewrite Ecand. cbn [fst snd].
        destruct (crqf_ties_ok X Q E 8388608 (Z.log2 X - 22 + Q) HX HE ltac:(lia) ltac:(lia) ltac:(lia))
          as [Et|[Et Hk]]; [left; exact Et|].
        right. rewrite Et. split; [reflexivity | exact Hk].
      * rewrite (crqf_int_ok (Z.log2 X - 23 + Q)) by lia. cbn [bind].
        assert (Ecand : e_cand X Q = (cut X (Z.log2 X - 23), Z.log2 X - 23 + Q)).
        { unfold e_cand. cbv zeta. destruct (Z.geb_spec (Z.log2 X + Q) (-126)); [|lia].
          destruct (Z.eqb_spec (cut X (Z.log2 X - 23)) 16777216); [lia | reflexivity]. }
        rewrite Ecand. cbn [fst snd].
        destruct (crqf_ties_ok X Q E (cut X (Z.log2 X - 23)) (Z.log2 X - 23 + Q) HX HE ltac:(lia) ltac:(lia) Cn)
          as [Et|[Et Hk]]; [left; exact Et|].
        right. rewrite Et. split; [reflexivity | exact Hk].
    + rewrite (crqf_int_ok (-149 - Q)) by lia. cbn [bind].
      destruct ((-149 - Q <? 1) || (-149 - Q >? 127)) eqn:Hb; [left; reflexivity|].
      apply orb_false_iff in Hb. destruct Hb as [Hb1 Hb2].
      apply Z.ltb_ge in Hb1. rewrite Z.gtb_ltb in Hb2. apply Z.ltb_ge in Hb2.
      assert (Hv : X / 2 ^ (-149 - Q - 1) < T64).
      { apply Z.div_lt_upper_bound; [apply pow2_pos; lia|].
        assert (Hp : 2 ^ Z.succ (Z.log2 X) <= 2 ^ (-149 - Q - 1) * 2 ^ 24).
        { rewrite <- Z.pow_add_r by lia. apply Z.pow_le_mono_r; lia. }
        change (2 ^ 24) with 16777216 in Hp. pose proof (pow2_pos (-149 - Q - 1) ltac:(lia)). nia. }
      rewrite (crqf_cut_okX X (-149 - Q)) by lia. cbn [bind].
      pose proof (cut_nonneg X (-149 - Q) ltac:(lia) ltac:(lia)) as Cn.
      assert (Ecand : e_cand X Q = (cut X (-149 - Q), -149)).
      { unfold e_cand. cbv zeta. destruct (Z.geb_spec (Z.log2 X + Q) (-126)); [lia | reflexivity]. }
      rewrite Ecand. cbn [fst snd].
      destruct (crqf_ties_ok X Q E (cut X (-149 - Q)) (-149) HX HE ltac:(lia) ltac:(lia) Cn)
        as [Et|[Et Hk]]; [left; exact Et|].
      right. rewrite Et. split; [reflexivity | exact Hk].
Qed.

Print Assumptions crqf_ties_ok.
Print Assumptions crqf_chk_ok.

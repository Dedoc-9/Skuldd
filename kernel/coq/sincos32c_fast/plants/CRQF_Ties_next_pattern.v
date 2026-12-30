(* CRQF_Ties.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   ROUNDING BETWEEN TWO TIES, on integers. round32_ties: where a binary32 value N * 2^e (e_norm32b) has its two
   ties e_tlo and e_thi (in units of 2^Q, Q <= e - 2) strictly around P, crq's round32 P Q is that value's pattern
   cpat (N, e) = (e + 149) * 2^23 + N. Every case of the grid is taken: a mantissa inside a binade, the lowest
   mantissa of a binade (whose lower tie is on the finer grid below), the smallest normal value and the subnormal
   values. cut_eq: the rounded quotient is N where P lies within half a unit of N. Integers only; nothing assumed.
   The first tier's pattern is cpat of its candidate (CRQF_ChkOk.v); with round32_ties it is crq's pattern wherever
   crq's own number lies between the same two ties (CRQF_MagOk.v). *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard.
From MKF.sincos32c_fast Require Import CRQF_Plan CRQF_Fast_Statement.
From MKF.sincos32c_fast Require Import CRQ_NDefs.
From MKF.sincos32c_fast Require Import CRQF_Words CRQF_ChkOk.
Local Open Scope Z_scope.

Lemma cut_eq : forall P s N : Z, 1 <= s -> 1 <= N ->
  (2 * N - 1) * 2 ^ (s - 1) < P < (2 * N + 1) * 2 ^ (s - 1) -> cut P s = N.
Proof.
  intros P s N Hs HN [H1 H2].
  pose proof (pow2_pos (s - 1) ltac:(lia)) as T.
  assert (HP : 0 <= P) by nia.
  rewrite cut_shift by lia.
  assert (V1 : 2 * N - 1 <= P / 2 ^ (s - 1)) by (apply Z.div_le_lower_bound; nia).
  assert (V2 : P / 2 ^ (s - 1) < 2 * N + 1) by (apply Z.div_lt_upper_bound; nia).
  destruct (Z.eq_dec (P / 2 ^ (s - 1)) (2 * N)) as [E|E].
  - rewrite E. replace (2 * N) with (N * 2) by ring. rewrite Z.div_mul by lia. rewrite Z.mod_mul by lia. ring.
  - assert (E1 : P / 2 ^ (s - 1) = 2 * N - 1) by lia. rewrite E1.
    assert (D : (2 * N - 1) / 2 = N - 1) by (symmetry; apply Z.div_unique with 1; [left; lia | ring]).
    assert (M : (2 * N - 1) mod 2 = 1) by (symmetry; apply Z.mod_unique with (N - 1); [left; lia | ring]).
    rewrite D, M. ring.
Qed.

Lemma log2_at : forall P a c : Z, 0 <= a -> 0 <= c -> 2 ^ c * 2 ^ a <= P < 2 * 2 ^ c * 2 ^ a ->
  Z.log2 P = c + a.
Proof.
  intros P a c Ha Hc H. apply Z.log2_unique; [lia|].
  rewrite Z.pow_succ_r by lia. rewrite Z.pow_add_r by lia. lia.
Qed.

Theorem round32_ties : forall P Q N e : Z, 0 < P -> e_norm32b N e = true -> Q <= e - 2 ->
  e_tlo N e Q < P < e_thi N e Q -> round32 P Q = cpat (N, e) + 1.
Proof.
  intros P Q N e HP Hn Hq [Hlo Hhi].
  assert (HN : (8388608 <= N < 16777216 /\ -149 <= e <= 104) \/ (0 < N < 8388608 /\ e = -149)).
  { revert Hn. unfold e_norm32b.
    destruct (Z.leb_spec 8388608 N); destruct (Z.ltb_spec N 16777216); destruct (Z.leb_spec (-149) e);
    destruct (Z.leb_spec e 104); destruct (Z.ltb_spec 0 N); destruct (Z.ltb_spec N 8388608);
    destruct (Z.eqb_spec e (-149)); cbn [andb orb]; intro Hn; try discriminate Hn; lia. }
  pose proof (pow2_pos (e - 1 - Q) ltac:(lia)) as PT.
  pose proof (pow2_pos (e - 2 - Q) ltac:(lia)) as PT2.
  assert (ET : 2 ^ (e - 1 - Q) = 2 * 2 ^ (e - 2 - Q)).
  { replace (e - 1 - Q) with (Z.succ (e - 2 - Q)) by lia. apply Z.pow_succ_r. lia. }
  assert (Ethi : e_thi N e Q = (2 * N + 1) * 2 ^ (e - 1 - Q))
    by (unfold e_thi; rewrite Z.shiftl_mul_pow2 by lia; reflexivity).
  rewrite Ethi in Hhi.
  unfold round32, cpat. cbv zeta. cbn [fst snd].
  destruct (Z.eq_dec N 8388608) as [EN|EN].
  - destruct (Z.ltb_spec (-149) e) as [He|He].
    + (* the lowest mantissa of a binade above the smallest: the lower tie is on the finer grid *)
      assert (Etlo : e_tlo N e Q = (4 * N - 1) * 2 ^ (e - 2 - Q)).
      { unfold e_tlo. replace ((N =? 8388608) && (-149 <? e)) with true
          by (symmetry; apply andb_true_iff; split; [apply Z.eqb_eq; exact EN | apply Z.ltb_lt; exact He]).
        rewrite !Z.shiftl_mul_pow2 by lia. reflexivity. }
      rewrite Etlo in Hlo. subst N.
      destruct (Z.lt_ge_cases P (16777216 * 2 ^ (e - 1 - Q))) as [Hp|Hp].
      * (* P below the binade: round32 rounds up to the next power of two *)
        assert (HL : Z.log2 P = 24 + (e - 2 - Q)).
        { apply log2_at; [lia | lia | change (2 ^ 24) with 16777216; lia]. }
        rewrite HL.
        replace (24 + (e - 2 - Q) + 1 - 1 + Q) with (e + 22) by ring.
        replace (24 + (e - 2 - Q) + 1 - 24) with (e - Q - 1) by ring.
        rewrite (cut_eq P (e - Q - 1) 16777216)
          by (try lia; replace (e - Q - 1 - 1) with (e - 2 - Q) by ring; lia).
        destruct (Z.geb_spec (e + 22) (-126)) as [H1|H1]; [|lia].
        rewrite Z.eqb_refl. cbn [bind].
        rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 23) with 8388608. ring.
      * assert (HL : Z.log2 P = 24 + (e - 1 - Q)).
        { apply log2_at; [lia | lia | change (2 ^ 24) with 16777216; lia]. }
        rewrite HL.
        replace (24 + (e - 1 - Q) + 1 - 1 + Q) with (e + 23) by ring.
        replace (24 + (e - 1 - Q) + 1 - 24) with (e - Q) by ring.
        rewrite (cut_eq P (e - Q) 8388608) by (try lia; replace (e - Q - 1) with (e - 1 - Q) by ring; lia).
        destruct (Z.geb_spec (e + 23) (-126)) as [H1|H1]; [|lia].
        destruct (Z.eqb_spec 8388608 16777216) as [H2|H2]; [lia|]. cbn [bind].
        rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 23) with 8388608. ring.
    + (* the smallest normal value *)
      assert (Ee : e = -149) by lia.
      assert (Etlo : e_tlo N e Q = (2 * N - 1) * 2 ^ (e - 1 - Q)).
      { unfold e_tlo. replace ((N =? 8388608) && (-149 <? e)) with false
          by (symmetry; apply andb_false_iff; right; apply Z.ltb_ge; exact He).
        rewrite !Z.shiftl_mul_pow2 by lia. reflexivity. }
      rewrite Etlo in Hlo. subst N.
      destruct (Z.lt_ge_cases P (16777216 * 2 ^ (e - 1 - Q))) as [Hp|Hp].
      * assert (HL : Z.log2 P = 23 + (e - 1 - Q)).
        { apply log2_at; [lia | lia | change (2 ^ 23) with 8388608; lia]. }
        rewrite HL.
        replace (23 + (e - 1 - Q) + 1 - 1 + Q) with (e + 22) by ring.
        destruct (Z.geb_spec (e + 22) (-126)) as [H1|H1]; [lia|]. cbn [bind].
        replace (-149 - Q) with (e - Q) by lia.
        rewrite (cut_eq P (e - Q) 8388608) by (try lia; replace (e - Q - 1) with (e - 1 - Q) by ring; lia).
        lia.
      * assert (HL : Z.log2 P = 24 + (e - 1 - Q)).
        { apply log2_at; [lia | lia | change (2 ^ 24) with 16777216; lia]. }
        rewrite HL.
        replace (24 + (e - 1 - Q) + 1 - 1 + Q) with (e + 23) by ring.
        replace (24 + (e - 1 - Q) + 1 - 24) with (e - Q) by ring.
        rewrite (cut_eq P (e - Q) 8388608) by (try lia; replace (e - Q - 1) with (e - 1 - Q) by ring; lia).
        destruct (Z.geb_spec (e + 23) (-126)) as [H1|H1]; [|lia].
        destruct (Z.eqb_spec 8388608 16777216) as [H2|H2]; [lia|]. cbn [bind].
        rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 23) with 8388608. ring.
  - assert (Etlo : e_tlo N e Q = (2 * N - 1) * 2 ^ (e - 1 - Q)).
    { unfold e_tlo. replace ((N =? 8388608) && (-149 <? e)) with false
        by (symmetry; apply andb_false_iff; left; apply Z.eqb_neq; exact EN).
      rewrite !Z.shiftl_mul_pow2 by lia. reflexivity. }
    rewrite Etlo in Hlo.
    destruct HN as [[HN1 He1] | [HN1 He1]].
    + (* a mantissa inside a binade *)
      assert (HL : Z.log2 P = 24 + (e - 1 - Q)).
      { apply log2_at; [lia | lia | change (2 ^ 24) with 16777216; nia]. }
      rewrite HL.
      replace (24 + (e - 1 - Q) + 1 - 1 + Q) with (e + 23) by ring.
      replace (24 + (e - 1 - Q) + 1 - 24) with (e - Q) by ring.
      rewrite (cut_eq P (e - Q) N) by (try lia; replace (e - Q - 1) with (e - 1 - Q) by ring; lia).
      destruct (Z.geb_spec (e + 23) (-126)) as [H1|H1]; [|lia].
      destruct (Z.eqb_spec N 16777216) as [H2|H2]; [lia|]. cbn [bind].
      rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 23) with 8388608. ring.
    + (* a subnormal value *)
      assert (HLt : Z.log2 P < 24 + (e - 1 - Q)).
      { apply Z.log2_lt_pow2; [lia|]. rewrite Z.pow_add_r by lia. change (2 ^ 24) with 16777216. nia. }
      destruct (Z.geb_spec (Z.log2 P + 1 - 1 + Q) (-126)) as [H1|H1]; [lia|]. cbn [bind].
      replace (-149 - Q) with (e - Q) by lia.
      rewrite (cut_eq P (e - Q) N) by (try lia; replace (e - Q - 1) with (e - 1 - Q) by ring; lia).
      lia.
Qed.

Print Assumptions cut_eq.
Print Assumptions round32_ties.

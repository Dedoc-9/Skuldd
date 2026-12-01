(* DXSQRT32_Norm.v: norm3 on a core input, as integer arithmetic. A proof file of layer I (integers only),
   written by the assistant, 2026-11-29 (UTC). Exports: dxn_parts (DX_NORM3_PARTS),
   dxn_subset (DX_CORE_IN_DEFINED_SUBSET) and dxn_core (P in [2^24, 2^26), E in [51, 189], P even, P a multiple of 4
   from 2^25 on, and the identity m0 2^(max(ex,1) + 126) = P 2^(2E)). *)
From Coq Require Import ZArith Lia.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel DXSQRT32_Statement DXSQRT32_Dec DXSQRT32_Words.
Open Scope Z_scope.

Lemma dxn_p8 : 2 ^ 8 = 256. Proof. reflexivity. Qed.
Lemma dxn_p23 : 2 ^ 23 = 8388608. Proof. reflexivity. Qed.
Lemma dxn_p24 : 2 ^ 24 = 16777216. Proof. reflexivity. Qed.
Lemma dxn_p25 : 2 ^ 25 = 33554432. Proof. reflexivity. Qed.
Lemma dxn_p26 : 2 ^ 26 = 67108864. Proof. reflexivity. Qed.
Lemma dxn_Wv : W = 4294967296. Proof. reflexivity. Qed.

(* ---- DX_NORM3_PARTS: an identity of definitions ---- *)
Theorem dxn_parts : DX_NORM3_PARTS.
Proof.
  unfold DX_NORM3_PARTS. intro b.
  cbv beta zeta delta [norm3 dx_n3_Eb dx_n3_z dx_n3_m0 dx_n3_nz dx_n3_ex].
  match goal with |- ?l = ?r => constr_eq l r end.
  reflexivity.
Qed.

Lemma dxn_P (b : Z) : fst (norm3 b) = shl (shl (dx_n3_m0 b) (dx_n3_z b)) (sub 2 (band (dx_n3_Eb b) 1)).
Proof. rewrite (dxn_parts b). cbn [fst]. reflexivity. Qed.

Lemma dxn_E (b : Z) : snd (norm3 b) = add (sub (shr (dx_n3_Eb b) 1) 13) (band (dx_n3_Eb b) 1).
Proof. rewrite (dxn_parts b). cbn [snd]. reflexivity. Qed.

(* ---- the two cases of the leading bit ---- *)
Lemma dxn_mant0 (fr ex : Z) : ex = 0 -> dxd_mant fr ex = fr.
Proof. intro H. unfold dxd_mant. rewrite H. reflexivity. Qed.

Lemma dxn_mant1 (fr ex : Z) : ex <> 0 -> dxd_mant fr ex = fr + 2 ^ 23.
Proof. intro H. unfold dxd_mant. destruct (Z.eqb_spec ex 0) as [E | E]; [contradiction | reflexivity]. Qed.

Lemma dxn_nz0 (b : Z) : dx_n3_ex b = 0 -> dx_n3_nz b = 0.
Proof. intro H. unfold dx_n3_nz. rewrite H. reflexivity. Qed.

Lemma dxn_nz1 (b : Z) : dx_n3_ex b <> 0 -> dx_n3_nz b = 1.
Proof. intro H. unfold dx_n3_nz. destruct (Z.eqb_spec (dx_n3_ex b) 0) as [E | E]; [contradiction | reflexivity]. Qed.

(* ---- ex, fr, m0 ---- *)
Lemma dxn_ex (b : Z) : dx_core b -> dx_n3_ex b = b / 2 ^ 23 /\ 0 <= b / 2 ^ 23 <= 254.
Proof.
  unfold dx_core. intro Hb. pose proof dxn_p23 as P23.
  assert (Hq : 0 <= b / 2 ^ 23 <= 254).
  { rewrite P23. split.
    - apply Z.div_pos; lia.
    - assert (b / 8388608 < 255) by (apply Z.div_lt_upper_bound; lia). lia. }
  split; [| exact Hq].
  unfold dx_n3_ex. rewrite (dxw_shr b 23) by lia.
  rewrite (dxw_band_mask (b / 2 ^ 23) 8 255) by (lia || reflexivity).
  apply Z.mod_small. rewrite dxn_p8. lia.
Qed.

Lemma dxn_fr (b : Z) : band b 8388607 = b mod 2 ^ 23.
Proof. apply dxw_band_mask; [lia | reflexivity]. Qed.

Lemma dxn_frr (b : Z) : 0 <= b mod 2 ^ 23 < 2 ^ 23.
Proof. apply Z.mod_pos_bound. rewrite dxn_p23. lia. Qed.

Lemma dxn_m0 (b : Z) : dx_core b -> dx_n3_m0 b = dxd_mant (b mod 2 ^ 23) (b / 2 ^ 23).
Proof.
  intro Hb. destruct (dxn_ex b Hb) as [Hex Hq].
  pose proof (dxn_frr b) as Hfr. pose proof dxn_Wv as HW. pose proof dxn_p23 as P23.
  unfold dx_n3_m0. rewrite (dxn_fr b).
  destruct (Z.eq_dec (b / 2 ^ 23) 0) as [H0 | H0].
  - rewrite (dxn_nz0 b) by lia. rewrite (dxn_mant0 _ _ H0).
    rewrite (dxw_shl_id 0 23) by lia.
    unfold bor. rewrite Z.mul_0_l. apply Z.lor_0_r.
  - rewrite (dxn_nz1 b) by lia. rewrite (dxn_mant1 _ _ H0).
    rewrite (dxw_shl_id 1 23) by lia.
    rewrite (dxw_bor_disj (b mod 2 ^ 23) 1 23) by lia. lia.
Qed.

Lemma dxn_m0r (b : Z) : dx_core b ->
  (dx_n3_nz b = 0 /\ b / 2 ^ 23 = 0 /\ 0 < dx_n3_m0 b < 2 ^ 23) \/
  (dx_n3_nz b = 1 /\ 1 <= b / 2 ^ 23 /\ 2 ^ 23 <= dx_n3_m0 b < 2 ^ 24).
Proof.
  intro Hb. pose proof (dxn_m0 b Hb) as Hm. destruct (dxn_ex b Hb) as [Hex Hq].
  pose proof (dxn_frr b) as Hfr. pose proof dxn_p23 as P23. pose proof dxn_p24 as P24.
  assert (Hdm : b = 2 ^ 23 * (b / 2 ^ 23) + b mod 2 ^ 23) by (apply Z.div_mod; lia).
  unfold dx_core in Hb.
  destruct (Z.eq_dec (b / 2 ^ 23) 0) as [H0 | H0].
  - left. rewrite (dxn_mant0 _ _ H0) in Hm. rewrite H0 in Hdm. rewrite (dxn_nz0 b) by lia. lia.
  - right. rewrite (dxn_mant1 _ _ H0) in Hm. rewrite (dxn_nz1 b) by lia. lia.
Qed.

Lemma dxn_m0pos (b : Z) : dx_core b -> 0 < dx_n3_m0 b < 2 ^ 24.
Proof.
  intro Hb. pose proof dxn_p23 as P23. pose proof dxn_p24 as P24.
  destruct (dxn_m0r b Hb) as [[_ [_ Hr]] | [_ [_ Hr]]]; lia.
Qed.

(* ---- fbh, z and M ---- *)
Lemma dxn_log (m : Z) : 0 < m < 2 ^ 24 ->
  0 <= Z.log2 m <= 23 /\ 2 ^ Z.log2 m <= m < 2 ^ (Z.log2 m + 1).
Proof.
  intro Hm.
  assert (Hp : 0 < m) by lia.
  pose proof (Z.log2_nonneg m) as H2.
  destruct (Z.log2_spec m Hp) as [A B].
  rewrite <- Z.add_1_r in B.
  assert (H1 : Z.log2 m <= 23).
  { destruct (Z.lt_ge_cases 23 (Z.log2 m)) as [L | L]; [| exact L].
    assert (H3 : 2 ^ 24 <= 2 ^ Z.log2 m) by (apply Z.pow_le_mono_r; lia).
    lia. }
  refine (conj _ (conj A B)). lia.
Qed.

Lemma dxn_z (b : Z) : dx_core b -> dx_n3_z b = 23 - Z.log2 (dx_n3_m0 b).
Proof.
  intro Hb. pose proof (dxn_m0pos b Hb) as Hm.
  destruct (dxn_log _ Hm) as [HL _].
  unfold dx_n3_z. rewrite (dxw_fbh _ (proj1 Hm)).
  apply dxw_sub. pose proof dxn_Wv. lia.
Qed.

Lemma dxn_M (b : Z) : dx_core b ->
  0 <= dx_n3_z b <= 23 /\ shl (dx_n3_m0 b) (dx_n3_z b) = dx_n3_m0 b * 2 ^ dx_n3_z b /\
  2 ^ 23 <= dx_n3_m0 b * 2 ^ dx_n3_z b < 2 ^ 24.
Proof.
  intro Hb. pose proof (dxn_m0pos b Hb) as Hm.
  destruct (dxn_log _ Hm) as [HL [A B]].
  rewrite (dxn_z b Hb).
  revert HL A B. generalize (Z.log2 (dx_n3_m0 b)) as L. generalize (dx_n3_m0 b) as m.
  intros m L HL A B.
  assert (Hk : 0 < 2 ^ (23 - L)) by (apply Z.pow_pos_nonneg; lia).
  assert (H23 : 2 ^ L * 2 ^ (23 - L) = 2 ^ 23).
  { rewrite <- Z.pow_add_r by lia. replace (L + (23 - L)) with 23 by lia. reflexivity. }
  assert (H24 : 2 ^ (L + 1) * 2 ^ (23 - L) = 2 ^ 24).
  { rewrite <- Z.pow_add_r by lia. replace (L + 1 + (23 - L)) with 24 by lia. reflexivity. }
  assert (Lo : 2 ^ L * 2 ^ (23 - L) <= m * 2 ^ (23 - L)) by (apply Z.mul_le_mono_nonneg_r; lia).
  assert (Hi0 : (m + 1) * 2 ^ (23 - L) <= 2 ^ (L + 1) * 2 ^ (23 - L)) by (apply Z.mul_le_mono_nonneg_r; lia).
  rewrite H23 in Lo. rewrite H24 in Hi0.
  rewrite Z.mul_add_distr_r, Z.mul_1_l in Hi0.
  assert (Hi : m * 2 ^ (23 - L) < 2 ^ 24).
  { revert Hi0. generalize (m * 2 ^ (23 - L)) as X. intros X Hi0. lia. }
  assert (Hlt : 0 <= m * 2 ^ (23 - L) < W).
  { revert Lo Hi. generalize (m * 2 ^ (23 - L)) as X. intros X Lo Hi.
    pose proof dxn_Wv. pose proof dxn_p23. pose proof dxn_p24. lia. }
  refine (conj _ (conj (dxw_shl_id m (23 - L) _ Hlt) (conj Lo Hi))); lia.
Qed.

(* ---- Eb, par, P, E ---- *)
Lemma dxn_Eb (b : Z) : dx_core b -> dx_n3_Eb b = b / 2 ^ 23 + 151 - dx_n3_nz b - dx_n3_z b.
Proof.
  intro Hb. destruct (dxn_ex b Hb) as [Hex Hq].
  destruct (dxn_M b Hb) as [Hz _].
  assert (Hn : 0 <= dx_n3_nz b <= 1 /\ dx_n3_nz b <= b / 2 ^ 23)
    by (destruct (dxn_m0r b Hb) as [[N [Q _]] | [N [Q _]]]; lia).
  pose proof dxn_Wv as HW.
  unfold dx_n3_Eb. rewrite Hex.
  rewrite (dxw_add (b / 2 ^ 23) 151) by lia.
  rewrite (dxw_sub (b / 2 ^ 23 + 151) (dx_n3_nz b)) by lia.
  rewrite (dxw_sub (b / 2 ^ 23 + 151 - dx_n3_nz b) (dx_n3_z b)) by lia.
  reflexivity.
Qed.

Lemma dxn_Ebr (b : Z) : dx_core b -> 128 <= dx_n3_Eb b <= 404.
Proof.
  intro Hb. rewrite (dxn_Eb b Hb).
  destruct (dxn_ex b Hb) as [_ Hq]. destruct (dxn_M b Hb) as [Hz _].
  destruct (dxn_m0r b Hb) as [[N [Q _]] | [N [Q _]]]; lia.
Qed.

Lemma dxn_par (e : Z) : band e 1 = e mod 2.
Proof.
  rewrite (dxw_band_mask e 1 1) by (lia || reflexivity).
  replace (2 ^ 1) with 2 by reflexivity. reflexivity.
Qed.

Lemma dxn_sub2 (e : Z) : sub 2 (band e 1) = 2 - e mod 2.
Proof.
  rewrite dxn_par. apply dxw_sub.
  assert (0 <= e mod 2 < 2) by (apply Z.mod_pos_bound; lia).
  pose proof dxn_Wv. lia.
Qed.

Lemma dxn_Pfacts (M r : Z) : 2 ^ 23 <= M < 2 ^ 24 -> r = 0 \/ r = 1 ->
  2 ^ 24 <= M * 2 ^ (2 - r) < 2 ^ 26 /\ (M * 2 ^ (2 - r)) mod 2 = 0 /\
  (2 ^ 25 <= M * 2 ^ (2 - r) -> (M * 2 ^ (2 - r)) mod 4 = 0).
Proof.
  intros HM Hr. pose proof dxn_p23 as P23. pose proof dxn_p24 as P24.
  pose proof dxn_p25 as P25. pose proof dxn_p26 as P26.
  destruct Hr as [R | R]; subst r.
  - replace (2 ^ (2 - 0)) with 4 by reflexivity.
    refine (conj _ (conj _ _)).
    + lia.
    + replace (M * 4) with (M * 2 * 2) by ring. apply Z.mod_mul. lia.
    + intros _. apply Z.mod_mul. lia.
  - replace (2 ^ (2 - 1)) with 2 by reflexivity.
    refine (conj _ (conj _ _)).
    + lia.
    + apply Z.mod_mul. lia.
    + intro H. lia.
Qed.

Lemma dxn_Pv (b : Z) : dx_core b ->
  fst (norm3 b) = dx_n3_m0 b * 2 ^ dx_n3_z b * 2 ^ (2 - dx_n3_Eb b mod 2).
Proof.
  intro Hb. destruct (dxn_M b Hb) as [Hz [HM HMr]].
  assert (Hr : 0 <= dx_n3_Eb b mod 2 < 2) by (apply Z.mod_pos_bound; lia).
  assert (Hr01 : dx_n3_Eb b mod 2 = 0 \/ dx_n3_Eb b mod 2 = 1) by lia.
  destruct (dxn_Pfacts _ _ HMr Hr01) as [[Lo Hi] _].
  rewrite (dxn_P b), HM, (dxn_sub2 (dx_n3_Eb b)).
  apply dxw_shl_id; [lia |].
  revert Lo Hi. generalize (dx_n3_m0 b * 2 ^ dx_n3_z b * 2 ^ (2 - dx_n3_Eb b mod 2)) as X.
  intros X Lo Hi. pose proof dxn_Wv. pose proof dxn_p24. pose proof dxn_p26. lia.
Qed.

Lemma dxn_Ev (b : Z) : dx_core b -> snd (norm3 b) = dx_n3_Eb b / 2 - 13 + dx_n3_Eb b mod 2.
Proof.
  intro Hb. pose proof (dxn_Ebr b Hb) as HEr.
  assert (Hd : dx_n3_Eb b = 2 * (dx_n3_Eb b / 2) + dx_n3_Eb b mod 2) by (apply Z.div_mod; lia).
  assert (Hr : 0 <= dx_n3_Eb b mod 2 < 2) by (apply Z.mod_pos_bound; lia).
  pose proof dxn_Wv as HW.
  rewrite (dxn_E b), (dxn_par (dx_n3_Eb b)).
  rewrite (dxw_shr (dx_n3_Eb b) 1) by lia.
  replace (2 ^ 1) with 2 by reflexivity.
  rewrite (dxw_sub (dx_n3_Eb b / 2) 13) by lia.
  apply dxw_add. lia.
Qed.

(* ---- the arithmetic of P and E, on integers alone ---- *)
Lemma dxn_arith (m0 z ex nz Eb : Z) :
  2 ^ 23 <= m0 * 2 ^ z < 2 ^ 24 -> 0 <= z <= 23 -> 0 <= ex <= 254 ->
  (nz = 0 /\ ex = 0) \/ (nz = 1 /\ 1 <= ex) ->
  Eb = ex + 151 - nz - z ->
  2 ^ 24 <= m0 * 2 ^ z * 2 ^ (2 - Eb mod 2) < 2 ^ 26 /\
  51 <= Eb / 2 - 13 + Eb mod 2 <= 189 /\
  (m0 * 2 ^ z * 2 ^ (2 - Eb mod 2)) mod 2 = 0 /\
  (2 ^ 25 <= m0 * 2 ^ z * 2 ^ (2 - Eb mod 2) -> (m0 * 2 ^ z * 2 ^ (2 - Eb mod 2)) mod 4 = 0) /\
  m0 * 2 ^ (Z.max ex 1 + 126) = m0 * 2 ^ z * 2 ^ (2 - Eb mod 2) * 2 ^ (2 * (Eb / 2 - 13 + Eb mod 2)).
Proof.
  intros HM Hz Hex Hnz HEb.
  assert (Hmax : Z.max ex 1 = ex + 1 - nz).
  { destruct Hnz as [[N1 N2] | [N1 N2]].
    - rewrite Z.max_r by lia. lia.
    - rewrite Z.max_l by lia. lia. }
  assert (HEbr : 128 <= Eb <= 404) by (destruct Hnz as [[N1 N2] | [N1 N2]]; lia).
  assert (Hd : Eb = 2 * (Eb / 2) + Eb mod 2) by (apply Z.div_mod; lia).
  assert (Hrb : 0 <= Eb mod 2 < 2) by (apply Z.mod_pos_bound; lia).
  assert (Hr01 : Eb mod 2 = 0 \/ Eb mod 2 = 1) by lia.
  destruct (dxn_Pfacts (m0 * 2 ^ z) (Eb mod 2) HM Hr01) as [A [B C]].
  assert (Hp : 2 ^ z * 2 ^ (2 - Eb mod 2) * 2 ^ (2 * (Eb / 2 - 13 + Eb mod 2)) = 2 ^ (Z.max ex 1 + 126)).
  { rewrite <- (Z.pow_add_r 2 z (2 - Eb mod 2)) by lia.
    rewrite <- (Z.pow_add_r 2 (z + (2 - Eb mod 2)) (2 * (Eb / 2 - 13 + Eb mod 2))) by lia.
    rewrite Hmax.
    replace (z + (2 - Eb mod 2) + 2 * (Eb / 2 - 13 + Eb mod 2)) with (ex + 1 - nz + 126) by lia.
    reflexivity. }
  refine (conj A (conj _ (conj B (conj C _)))).
  - lia.
  - rewrite <- Hp. ring.
Qed.

(* ---- the exports ---- *)
Lemma dxn_core (b : Z) : dx_core b ->
  2 ^ 24 <= fst (norm3 b) < 2 ^ 26 /\ 51 <= snd (norm3 b) <= 189 /\ fst (norm3 b) mod 2 = 0 /\
  (2 ^ 25 <= fst (norm3 b) -> fst (norm3 b) mod 4 = 0) /\
  dxd_mant (b mod 2 ^ 23) (b / 2 ^ 23) * 2 ^ (Z.max (b / 2 ^ 23) 1 + 126) =
  fst (norm3 b) * 2 ^ (2 * snd (norm3 b)).
Proof.
  intro Hb.
  rewrite (dxn_Pv b Hb), (dxn_Ev b Hb), <- (dxn_m0 b Hb).
  destruct (dxn_M b Hb) as [Hz [_ HMr]].
  destruct (dxn_ex b Hb) as [_ Hq].
  apply (dxn_arith (dx_n3_m0 b) (dx_n3_z b) (b / 2 ^ 23) (dx_n3_nz b) (dx_n3_Eb b) HMr Hz Hq).
  - destruct (dxn_m0r b Hb) as [[N [Q _]] | [N [Q _]]]; [left | right]; lia.
  - apply (dxn_Eb b Hb).
Qed.

Theorem dxn_subset : DX_CORE_IN_DEFINED_SUBSET.
Proof.
  unfold DX_CORE_IN_DEFINED_SUBSET. intros b Hb.
  destruct (dxn_core b Hb) as [HP _].
  pose proof (dxn_m0pos b Hb) as Hm.
  destruct (dxn_M b Hb) as [Hz _].
  pose proof dxn_Wv as HW. pose proof dxn_p24 as P24. pose proof dxn_p25 as P25. pose proof dxn_p26 as P26.
  refine (conj _ (conj _ (conj _ _))).
  - lia.
  - lia.
  - rewrite dxn_sub2. assert (0 <= dx_n3_Eb b mod 2 < 2) by (apply Z.mod_pos_bound; lia). lia.
  - rewrite (dxw_shr (fst (norm3 b)) 25) by lia.
    assert (Hd : 0 <= fst (norm3 b) / 2 ^ 25 <= 1).
    { rewrite P25. split.
      - apply Z.div_pos; lia.
      - assert (fst (norm3 b) / 33554432 < 2) by (apply Z.div_lt_upper_bound; lia). lia. }
    rewrite (dxw_add 1 (fst (norm3 b) / 2 ^ 25)) by lia. lia.
Qed.

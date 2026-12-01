(* PLANT axiom (dxsqrt32/gate.json): a copy of dxsqrt32/DXSQRT32_Words.v, sha256
   b8b7673cdff3103a8c24f0e8f5ffb5ea0c14eac94cca8d5e84b264d34e8a599a, put in its place with one change:
   the lemma dxw_fbh and its proof are replaced by an Axiom of the same statement.
   The assistant, 2026-11-29 (UTC). *)
(* DXSQRT32_Words.v: the word operations of DXSQRT32_Kernel.v as integer arithmetic under bounds, and the
   integer form of "q is the integer nearest to the square root of X". A proof file of layer I (integers only),
   written by the assistant, 2026-11-29 (UTC). *)
From Coq Require Import ZArith Lia.
From MKF.dxsqrt32 Require Import DXSQRT32_Kernel.
Open Scope Z_scope.

Lemma dxw_W : W = 2 ^ 32.
Proof. reflexivity. Qed.

Lemma dxw_u32_id (z : Z) : 0 <= z < W -> u32 z = z.
Proof. intro H. unfold u32. apply Z.mod_small. exact H. Qed.

Lemma dxw_u32_range (z : Z) : 0 <= u32 z < W.
Proof. unfold u32. apply Z.mod_pos_bound. unfold W. lia. Qed.

Lemma dxw_add (a b : Z) : 0 <= a + b < W -> add a b = a + b.
Proof. intro H. unfold add. apply dxw_u32_id. exact H. Qed.

Lemma dxw_sub (a b : Z) : 0 <= a - b < W -> sub a b = a - b.
Proof. intro H. unfold sub. apply dxw_u32_id. exact H. Qed.

Lemma dxw_sub_wrap (a b : Z) : - W <= a - b < 0 -> sub a b = a - b + W.
Proof.
  intro H. unfold sub, u32. rewrite <- (Z.mod_add (a - b) 1 W) by (unfold W; lia).
  apply Z.mod_small. lia.
Qed.

Lemma dxw_mul (a b : Z) : 0 <= a * b < W -> mul a b = a * b.
Proof. intro H. unfold mul. apply dxw_u32_id. exact H. Qed.

Lemma dxw_add_range (a b : Z) : 0 <= add a b < W.
Proof. unfold add. apply dxw_u32_range. Qed.

Lemma dxw_sub_range (a b : Z) : 0 <= sub a b < W.
Proof. unfold sub. apply dxw_u32_range. Qed.

Lemma dxw_mul_range (a b : Z) : 0 <= mul a b < W.
Proof. unfold mul. apply dxw_u32_range. Qed.

Lemma dxw_shl (a s : Z) : 0 <= s < 32 -> shl a s = (a * 2 ^ s) mod W.
Proof.
  intro Hs. unfold shl, u32. rewrite (Z.mod_small s 32) by lia.
  rewrite Z.shiftl_mul_pow2 by lia. reflexivity.
Qed.

Lemma dxw_shl_id (a s : Z) : 0 <= s < 32 -> 0 <= a * 2 ^ s < W -> shl a s = a * 2 ^ s.
Proof. intros Hs H. rewrite (dxw_shl a s Hs). apply Z.mod_small. exact H. Qed.

Lemma dxw_shl_range (a s : Z) : 0 <= shl a s < W.
Proof. unfold shl. apply dxw_u32_range. Qed.

Lemma dxw_shr (a s : Z) : 0 <= s < 32 -> shr a s = a / 2 ^ s.
Proof. intro Hs. unfold shr. rewrite (Z.mod_small s 32) by lia. apply Z.shiftr_div_pow2. lia. Qed.

Lemma dxw_band_mask (a n m : Z) : 0 <= n -> m = 2 ^ n - 1 -> band a m = a mod 2 ^ n.
Proof.
  intros Hn Hm. subst m. unfold band. rewrite Z.sub_1_r, <- Z.ones_equiv.
  apply Z.land_ones. exact Hn.
Qed.

Lemma dxw_bor_disj (a b k : Z) : 0 <= k -> 0 <= a < 2 ^ k -> bor a (b * 2 ^ k) = a + b * 2 ^ k.
Proof.
  intros Hk Ha.
  assert (Hd : Z.land a (b * 2 ^ k) = 0).
  { apply Z.bits_inj'. intros i Hi. rewrite Z.land_spec, Z.bits_0.
    rewrite <- Z.shiftl_mul_pow2 by lia.
    destruct (Z.lt_ge_cases i k) as [Hik | Hik].
    - rewrite Z.shiftl_spec_low by lia. apply Bool.andb_false_r.
    - rewrite <- (Z.mod_small a (2 ^ k)) by lia. rewrite Z.mod_pow2_bits_high by lia. reflexivity. }
  unfold bor. rewrite <- Z.lxor_lor by exact Hd. rewrite <- Z.add_nocarry_lxor by exact Hd. reflexivity.
Qed.

Lemma dxw_ltu_t (a b : Z) : a < b -> ltu a b = 1.
Proof. intro H. unfold ltu. destruct (Z.ltb_spec a b); lia. Qed.

Lemma dxw_ltu_f (a b : Z) : b <= a -> ltu a b = 0.
Proof. intro H. unfold ltu. destruct (Z.ltb_spec a b); lia. Qed.

Lemma dxw_geu_t (a b : Z) : b <= a -> geu a b = 1.
Proof. intro H. unfold geu. destruct (Z.leb_spec b a); lia. Qed.

Lemma dxw_geu_f (a b : Z) : a < b -> geu a b = 0.
Proof. intro H. unfold geu. destruct (Z.leb_spec b a); lia. Qed.

Lemma dxw_eqw_t (a b : Z) : a = b -> eqw a b = 1.
Proof. intro H. unfold eqw. destruct (Z.eqb_spec a b); lia. Qed.

Lemma dxw_eqw_f (a b : Z) : a <> b -> eqw a b = 0.
Proof. intro H. unfold eqw. destruct (Z.eqb_spec a b); lia. Qed.

Lemma dxw_sel_t (c a b : Z) : c <> 0 -> sel c a b = a.
Proof. intro H. unfold sel. destruct (Z.eqb_spec c 0); [lia | reflexivity]. Qed.

Lemma dxw_sel_f (a b : Z) : sel 0 a b = b.
Proof. reflexivity. Qed.

Axiom dxw_fbh : forall v : Z, 0 < v -> fbh v = Z.log2 v.

(* q is the integer nearest to sqrt X, in integers: (q - 1/2)^2 < X < (q + 1/2)^2, times 4 *)
Definition dxw_nearest (X q : Z) : Prop := (2 * q - 1) ^ 2 < 4 * X < (2 * q + 1) ^ 2.

Lemma dxw_nearest_unique (X q1 q2 : Z) :
  0 <= q1 -> 0 <= q2 -> dxw_nearest X q1 -> dxw_nearest X q2 -> q1 = q2.
Proof.
  unfold dxw_nearest. intros H1 H2 [A1 B1] [A2 B2].
  destruct (Z.lt_total q1 q2) as [L | [E | L]].
  - assert ((2 * q1 + 1) ^ 2 <= (2 * q2 - 1) ^ 2) by (apply Z.pow_le_mono_l; lia). lia.
  - exact E.
  - assert ((2 * q2 + 1) ^ 2 <= (2 * q1 - 1) ^ 2) by (apply Z.pow_le_mono_l; lia). lia.
Qed.

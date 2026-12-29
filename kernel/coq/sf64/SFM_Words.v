(* SFM_Words.v: the product of two words as a pair and of two pairs as four words is exact. For SFM_Statement.v
   (the owner's sha256 e6e6ad27...) and the model SFM_Model.v (d0b9d832...). Ruling PO-3 (a). About the model and not about
   the C text. Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model.
From MKF.sf64 Require Import SFA_Pairs.
From MKF.sf64 Require Import SFS_Vals.
From MKF.sf64 Require Import SFM_Model SFM_Statement.
Open Scope Z_scope.

(* ---- the product of two words ---- *)

Lemma mul32_val (w a b : Z) : even_word w -> word w a -> word w b -> let r := fst (mul32 w a b) in
  word w (fst r) /\ word w (snd r) /\ fst r * 2 ^ w + snd r = a * b.
Proof.
  intros [Hw Ev] Ha Hb r. apply Z.even_spec in Ev. destruct Ev as [H EH].
  assert (H2 : w / 2 = H) by (rewrite EH, Z.mul_comm; apply Z.div_mul; lia).
  unfold r, mul32. cbv zeta. rewrite H2. run. cbn [fst snd]. unfold word in *.
  rewrite !clear_bits by lia. rewrite !Z.shiftr_div_pow2 by lia. rewrite Z.shiftl_mul_pow2 by lia.
  unfold wadd, wmul. assert (EB : 2 ^ w = 2 ^ H * 2 ^ H) by (rewrite <- Z.pow_add_r by lia; f_equal; lia).
  assert (A2 : 2 <= 2 ^ H) by (change 2 with (2 ^ 1) at 1; apply Z.pow_le_mono_r; lia).
  rewrite EB in *. set (A := 2 ^ H) in *. assert (PA : 0 < A) by lia.
  pose proof (Z.div_mod a A ltac:(lia)) as Da. pose proof (Z.mod_pos_bound a A PA) as Ra.
  pose proof (Z.div_mod b A ltac:(lia)) as Db. pose proof (Z.mod_pos_bound b A PA) as Rb.
  assert (Ta : 0 <= a / A < A) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  assert (Tb : 0 <= b / A < A) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  set (a1 := a / A) in *. set (a0 := a mod A) in *. set (b1 := b / A) in *. set (b0 := b mod A) in *.
  clearbody a0 a1 b0 b1.
  assert (SMALL : forall x y, 0 <= x < A -> 0 <= y < A -> 0 <= x * y <= A * A - 2 * A + 1) by (intros; nia).
  pose proof (SMALL a0 b0 Ra Rb) as P00. pose proof (SMALL a0 b1 Ra Tb) as P01.
  pose proof (SMALL a1 b0 Ta Rb) as P10. pose proof (SMALL a1 b1 Ta Tb) as P11.
  rewrite (Z.mod_small (a0 * b0)), (Z.mod_small (a0 * b1)), (Z.mod_small (a1 * b0)), (Z.mod_small (a1 * b1)) by lia.
  assert (PROD : a * b = a1 * b1 * (A * A) + (a0 * b1 + a1 * b0) * A + a0 * b0) by (rewrite Da, Db; ring).
  assert (TOP : a * b < A * A * (A * A)) by (apply Z.mul_lt_mono_nonneg; lia).
  rewrite PROD in *. clear Da Db Ha Hb Ra Rb Ta Tb SMALL PROD.
  set (p00 := a0 * b0) in *. set (p01 := a0 * b1) in *. set (p10 := a1 * b0) in *. set (p11 := a1 * b1) in *.
  clearbody p00 p01 p10 p11. clear a0 a1 b0 b1.
  pose proof (Z.div_mod p00 A ltac:(lia)) as D0. pose proof (Z.mod_pos_bound p00 A PA) as R0.
  assert (T0 : 0 <= p00 / A < A) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
  set (t := p00 / A) in *. set (r0 := p00 mod A) in *. clearbody t r0.
  rewrite (Z.mod_small (p01 + t)) by lia. set (m1 := p01 + t) in *. assert (M1 : 0 <= m1 < A * A) by (unfold m1; lia).
  pose proof (Z.div_mod m1 A ltac:(lia)) as D1. pose proof (Z.mod_pos_bound m1 A PA) as R1.
  assert (U1 : 0 <= m1 / A) by (apply Z.div_pos; lia).
  set (u1 := m1 / A) in *. set (r1 := m1 mod A) in *. clearbody u1 r1.
  rewrite (Z.mod_small (p10 + r1)) by lia. set (m2 := p10 + r1) in *. assert (M2 : 0 <= m2 < A * A) by (unfold m2; lia).
  pose proof (Z.div_mod m2 A ltac:(lia)) as D2. pose proof (Z.mod_pos_bound m2 A PA) as R2.
  assert (U2 : 0 <= m2 / A) by (apply Z.div_pos; lia).
  rewrite Z.mul_mod_distr_r by lia.
  set (u2 := m2 / A) in *. set (r2 := m2 mod A) in *. clearbody u2 r2.
  assert (OR : Z.lor (r2 * A) r0 = r2 * A + r0) by (apply (lor_disj r2 r0 H); [lia | fold A; lia]). rewrite OR.
  pose proof (digits r2 r0 A A R2 R0) as LO.
  assert (EQ : (p11 + u1 + u2) * (A * A) + (r2 * A + r0) = p11 * (A * A) + (p01 + p10) * A + p00).
  { unfold m1 in D1. unfold m2 in D2. rewrite D0. replace p01 with (A * u1 + r1 - t) by lia.
    replace p10 with (A * u2 + r2 - r1) by lia. ring. }
  assert (HI : 0 <= p11 + u1 + u2 < A * A).
  { split; [lia |]. apply Z.mul_lt_mono_pos_r with (A * A); [apply Z.mul_pos_pos; exact PA | lia]. }
  rewrite (Z.mod_small (p11 + u1)) by lia. rewrite (Z.mod_small (p11 + u1 + u2)) by lia.
  split; [exact HI |]. split; [exact LO |]. exact EQ.
Qed.

(* ---- the product of two pairs ---- *)

(* a sum of two words and its carry, read off the sum *)
Lemma carry (w a b : Z) : 1 <= w -> word w a -> word w b ->
  word w (wadd w a b) /\ wadd w a b + b2z (wadd w a b <? b) * 2 ^ w = a + b.
Proof.
  intros Hw Ha Hb. pose proof (pow_pos w ltac:(lia)) as P. unfold word, wadd in *.
  split; [apply Z.mod_pos_bound; exact P |]. destruct (Z_lt_le_dec (a + b) (2 ^ w)) as [C | C].
  - rewrite Z.mod_small by lia. rewrite (proj2 (Z.ltb_ge _ _)) by lia. cbn [b2z]. lia.
  - assert (E : (a + b) mod 2 ^ w = a + b - 2 ^ w) by (symmetry; apply (Z.mod_unique _ _ 1); lia).
    rewrite E. rewrite (proj2 (Z.ltb_lt _ _)) by lia. cbn [b2z]. lia.
Qed.

Lemma b2z_01 (t : bool) : 0 <= b2z t <= 1.
Proof. destruct t; cbn [b2z]; lia. Qed.

Lemma mul64_val (w ah al bh bl : Z) : even_word w -> word w ah -> word w al -> word w bh -> word w bl ->
  exists w3 w2 w1 w0, fst (mul64 fair_mul w ah al bh bl) = (w3, w2, w1, w0)
  /\ word w w3 /\ word w w2 /\ word w w1 /\ word w w0
  /\ ((w3 * 2 ^ w + w2) * 2 ^ w + w1) * 2 ^ w + w0 = (ah * 2 ^ w + al) * (bh * 2 ^ w + bl).
Proof.
  intros E Hah Hal Hbh Hbl. destruct (E) as [Hw _]. pose proof (pow_pos w ltac:(lia)) as P.
  assert (B4 : 4 <= 2 ^ w) by (change 4 with (2 ^ 2); apply Z.pow_le_mono_r; lia).
  unfold mul64. cbn [no_carry fair_mul]. run.
  destruct (mul32_val w al bl E Hal Hbl) as (L1 & L2 & L3). destruct (fst (mul32 w al bl)) as [llh lll]. run.
  destruct (mul32_val w al bh E Hal Hbh) as (M1 & M2 & M3). destruct (fst (mul32 w al bh)) as [lhh lhl]. run.
  destruct (mul32_val w ah bl E Hah Hbl) as (N1 & N2 & N3). destruct (fst (mul32 w ah bl)) as [hlh hll]. run.
  destruct (mul32_val w ah bh E Hah Hbh) as (O1 & O2 & O3). destruct (fst (mul32 w ah bh)) as [hhh hhl].
  cbv beta iota zeta. unfold ret at 1. cbn [fst snd] in *.
  destruct (carry w llh lhl ltac:(lia) L1 M2) as [A1 A2]. pose proof (b2z_01 (wadd w llh lhl <? lhl)) as C1.
  set (t1 := wadd w llh lhl) in *. set (c1 := b2z (t1 <? lhl)) in *.
  destruct (carry w t1 hll ltac:(lia) A1 N2) as [A3 A4]. pose proof (b2z_01 (wadd w t1 hll <? hll)) as C2.
  set (u1 := wadd w t1 hll) in *. set (c2 := b2z (u1 <? hll)) in *.
  destruct (carry w lhh hlh ltac:(lia) M1 N1) as [A5 A6]. pose proof (b2z_01 (wadd w lhh hlh <? hlh)) as C3.
  set (t2 := wadd w lhh hlh) in *. set (c3 := b2z (t2 <? hlh)) in *.
  destruct (carry w t2 hhl ltac:(lia) A5 O2) as [A7 A8]. pose proof (b2z_01 (wadd w t2 hhl <? hhl)) as C4.
  set (u2 := wadd w t2 hhl) in *. set (c4 := b2z (u2 <? hhl)) in *.
  assert (CC : wadd w c1 c2 = c1 + c2) by (unfold wadd; apply Z.mod_small; lia). rewrite CC.
  assert (WC : word w (c1 + c2)) by (unfold word; lia).
  destruct (carry w u2 (c1 + c2) ltac:(lia) A7 WC) as [A9 A10]. pose proof (b2z_01 (wadd w u2 (c1 + c2) <? c1 + c2)) as C5.
  set (v2 := wadd w u2 (c1 + c2)) in *. set (c5 := b2z (v2 <? c1 + c2)) in *.
  clearbody t1 c1 u1 c2 t2 c3 u2 c4 v2 c5.
  exists (hhh + c3 + c4 + c5), v2, u1, lll.
  assert (V : (((hhh + c3 + c4 + c5) * 2 ^ w + v2) * 2 ^ w + u1) * 2 ^ w + lll = (ah * 2 ^ w + al) * (bh * 2 ^ w + bl)).
  { replace ((ah * 2 ^ w + al) * (bh * 2 ^ w + bl))
      with (ah * bh * (2 ^ w * 2 ^ w) + (ah * bl + al * bh) * 2 ^ w + al * bl) by ring.
    rewrite <- L3, <- M3, <- N3, <- O3. set (B := 2 ^ w) in *.
    replace v2 with (u2 + (c1 + c2) - c5 * B) by lia. replace u2 with (t2 + hhl - c4 * B) by lia.
    replace t2 with (lhh + hlh - c3 * B) by lia. replace u1 with (t1 + hll - c2 * B) by lia.
    replace t1 with (llh + lhl - c1 * B) by lia. ring. }
  assert (W3 : word w (hhh + c3 + c4 + c5)).
  { unfold word in *. split; [lia |]. set (B := 2 ^ w) in *.
    pose proof (digits ah al B B Hah Hal) as X1. pose proof (digits bh bl B B Hbh Hbl) as X2.
    assert (X3 : (ah * B + al) * (bh * B + bl) < B * B * (B * B)) by (apply Z.mul_lt_mono_nonneg; lia).
    rewrite <- V in X3. clear - X3 A9 A3 L2 P. set (X := hhh + c3 + c4 + c5) in *. clearbody X.
    assert (BB3 : 0 < B * B * B) by (apply Z.mul_pos_pos; [apply Z.mul_pos_pos |]; exact P).
    apply Z.mul_lt_mono_pos_r with (B * B * B); [exact BB3 |].
    assert (S1 : 0 <= v2 * (B * B)) by (apply Z.mul_nonneg_nonneg; [apply A9 | apply Z.mul_nonneg_nonneg; lia]).
    assert (S2 : 0 <= u1 * B) by (apply Z.mul_nonneg_nonneg; [apply A3 | lia]). lia. }
  split; [| split; [exact W3 | split; [exact A9 | split; [exact A3 | split; [exact L2 | exact V]]]]].
  unfold wadd, word in *.
  rewrite (Z.mod_small (hhh + c3)), (Z.mod_small (hhh + c3 + c4)), (Z.mod_small (hhh + c3 + c4 + c5)) by lia. reflexivity.
Qed.

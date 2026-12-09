(* CRQ_Fold.v, for version 2 of the statements: lemma L3 of the proof plan for SINCOS32_CR. The kernel's steps
   before its two series, by name: the fields of the input pattern, the whole turns dropped, the quadrant, the swap
   about one eighth of a turn, the two signs. For a finite input that is not a whole number of turns, crq p is the
   kernel's last step (tail) on a quadrant q, a folded numerator un and a swap flag, and sin(2 pi x) and
   cos(2 pi x) are, up to the two signs the kernel computes, the sine and the cosine of 2 pi un / 2^k with
   un / 2^k at most one eighth. Nothing here is about rounding.
   Ported from version 1's CRQ_Fold.v (sha256 4434b728db5f00e9fdd689ffeb5a0f8097acf990006ba39aeabcc1590917c4b8) by
   gen/port.py. What changed: the import lines; the outside reviewer's words, which are the statement's;
   crq_class and turn are no longer defined here (they are CRQ_Clear.v's, with the same bodies); and where the
   sign factor is taken apart, the statement's word negative32 is unfolded with it. Every other line is version
   1's. Written by the assistant, 2026-11-27 and 2026-11-29 (UTC). A proof file in scratch. *)
From Coq Require Import ZArith Reals Lia Lra Psatz Bool.
From Flocq Require Import Core.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement CRQ_Format CRQ_KErr.
Local Open Scope R_scope.
Local Open Scope Z_scope.

(* ---- the kernel's steps, each as its own function ---- *)

Definition fold_n (m k : Z) : Z := if k <? 24 then Z.land m (Z.ones k) else m.

Definition fold_qn (n k : Z) : Z * Z :=
  if k =? 1 then (2 * n, 0)
  else if k - 2 >=? 24 then (0, n)
  else (Z.shiftr n (k - 2), Z.land n (Z.ones (k - 2))).

Definition fold_sw (n1 k : Z) : bool := (k >=? 3) && (k - 3 <? 24) && (n1 >? Z.shiftl 1 (k - 3)).

Definition fold_un (n1 k : Z) (sw : bool) : Z := if sw then Z.shiftl 1 (k - 2) - n1 else n1.

Definition tail (sgn k q un : Z) (sw : bool) : Z * Z :=
  let f := xorb sw (Z.odd q) in
  let sneg := xorb (sgn =? 1) (q >=? 2) in
  let cneg := (q =? 1) || (q =? 2) in
  if un =? 0 then
    ((if f then ONE32 + signbit sneg else Z.shiftl sgn 31), (if f then 0 else ONE32 + signbit cneg))
  else
    let g := horner CRQ_A (kernW un k) in
    let h := horner CRQ_B (kernW un k) in
    let Psin := un * Z.shiftr g 24 in
    let Qsin := -96 - k in
    let smag := if f then round32 h (-120) else round32 Psin Qsin in
    let cmag := if f then round32 Psin Qsin else round32 h (-120) in
    (smag + signbit sneg, cmag + signbit cneg).

(* the kernel is these steps in this order: both sides are the same term up to unfolding *)
Lemma crq_shape : forall p : Z, crq p =
  let sgn := Z.shiftr p 31 in
  let E := Z.land (Z.shiftr p 23) 255 in
  let F := Z.land p 8388607 in
  if E =? 255 then (NAN32, NAN32) else
  let m := if E =? 0 then F else F + 8388608 in
  let ex := if E =? 0 then -149 else E - 150 in
  if (m =? 0) || (ex >=? 0) then (Z.shiftl sgn 31, ONE32) else
  let k := - ex in
  let qn := fold_qn (fold_n m k) k in
  let sw := fold_sw (snd qn) k in
  tail sgn k (fst qn) (fold_un (snd qn) k sw) sw.
Proof. intro p. reflexivity. Qed.

(* ---- the kernel's fields are the statement's fields ---- *)

Lemma kernel_fields : forall p : Z, pattern32 p ->
  Z.land (Z.shiftr p 23) 255 = biased32 p /\
  Z.land p 8388607 = trailing32 p /\
  (Z.shiftr p 31 =? 1) = Z.testbit p 31 /\
  Z.shiftl (Z.shiftr p 31) 31 = (if Z.testbit p 31 then 2147483648 else 0).
Proof.
  intros p [H0 H1].
  split; [|split; [|split]].
  - change 255 with (Z.ones 8). rewrite Z.land_ones, Z.shiftr_div_pow2 by lia. reflexivity.
  - change 8388607 with (Z.ones 23). rewrite Z.land_ones by lia. reflexivity.
  - rewrite testbit31 by lia. rewrite Z.shiftr_div_pow2 by lia. change (2 ^ 31) with 2147483648.
    destruct (Z.leb_spec 2147483648 p) as [H|H]; destruct (Z.eqb_spec (p / 2147483648) 1) as [E|E];
      try reflexivity; exfalso; Z.div_mod_to_equations; lia.
  - rewrite testbit31 by lia. rewrite Z.shiftl_mul_pow2, Z.shiftr_div_pow2 by lia.
    change (2 ^ 31) with 2147483648.
    destruct (Z.leb_spec 2147483648 p) as [H|H]; cbv iota; Z.div_mod_to_equations; lia.
Qed.

Lemma crq_nan : forall p : Z, pattern32 p -> biased32 p = 255 -> crq p = (NAN32, NAN32).
Proof.
  intros p Hw H. rewrite crq_shape. cbv zeta.
  destruct (kernel_fields p Hw) as (HE & _). rewrite HE, H. reflexivity.
Qed.

Lemma crq_finite : forall p : Z, finite_pattern32 p ->
  crq p =
    if (mant32 p =? 0) || (expo32 p >=? 0)
    then ((if Z.testbit p 31 then 2147483648 else 0), ONE32)
    else tail (Z.shiftr p 31) (- expo32 p)
           (fst (fold_qn (fold_n (mant32 p) (- expo32 p)) (- expo32 p)))
           (fold_un (snd (fold_qn (fold_n (mant32 p) (- expo32 p)) (- expo32 p))) (- expo32 p)
              (fold_sw (snd (fold_qn (fold_n (mant32 p) (- expo32 p)) (- expo32 p))) (- expo32 p)))
           (fold_sw (snd (fold_qn (fold_n (mant32 p) (- expo32 p)) (- expo32 p))) (- expo32 p)).
Proof.
  intros p [Hw Hfin]. rewrite crq_shape. cbv zeta.
  destruct (kernel_fields p Hw) as (HE & HF & _ & Hz).
  rewrite HE, HF, Hz.
  destruct (Z.eqb_spec (biased32 p) 255) as [H|H]; [contradiction|].
  unfold mant32, expo32. reflexivity.
Qed.

Lemma mant_expo : forall p : Z, 8388608 <= mant32 p \/ expo32 p = -149.
Proof.
  intro p. unfold mant32, expo32. destruct (Z.eqb_spec (biased32 p) 0) as [H|H].
  - right. reflexivity.
  - left. unfold trailing32. pose proof (Z.mod_pos_bound p 8388608 ltac:(lia)). lia.
Qed.

(* ---- the folding on integers ---- *)

Lemma pow2_split : forall k j : Z, 0 <= j <= k -> 2 ^ k = 2 ^ j * 2 ^ (k - j).
Proof. intros k j H. rewrite <- Z.pow_add_r by lia. f_equal. lia. Qed.

Lemma fold_n_mod : forall m k : Z, 0 <= m < 16777216 -> 1 <= k -> fold_n m k = m mod 2 ^ k.
Proof.
  intros m k Hm Hk. unfold fold_n.
  destruct (Z.ltb_spec k 24) as [H|H].
  - apply Z.land_ones. lia.
  - symmetry. apply Z.mod_small. split; [lia|].
    apply Z.lt_le_trans with (2 ^ 24); [change (2 ^ 24) with 16777216; lia|].
    apply Z.pow_le_mono_r; lia.
Qed.

(* m / 2^k = M + q / 4 + n1 / 2^k with n1 / 2^k under a quarter, written without division *)
Lemma fold_qn_spec : forall m k : Z, 0 <= m < 16777216 -> 1 <= k <= 149 ->
  exists M q n1 : Z,
    fold_qn (fold_n m k) k = (q, n1) /\ 0 <= M /\ 0 <= q <= 3 /\ 0 <= n1 /\
    4 * n1 < 2 ^ k /\ 4 * m = M * (4 * 2 ^ k) + q * 2 ^ k + 4 * n1 /\
    (26 <= k -> n1 = m).
Proof.
  intros m k Hm Hk. rewrite fold_n_mod by lia. unfold fold_qn.
  destruct (Z.eqb_spec k 1) as [H1|H1].
  - subst k. change (2 ^ 1) with 2.
    pose proof (Z.div_mod m 2 ltac:(lia)) as Hd.
    pose proof (Z.mod_pos_bound m 2 ltac:(lia)) as Hb.
    assert (Ha : 0 <= m / 2) by (apply Z.div_pos; lia).
    exists (m / 2), (2 * (m mod 2)), 0.
    split; [reflexivity|]. lia.
  - rewrite Z.geb_leb. destruct (Z.leb_spec 24 (k - 2)) as [H2|H2].
    + assert (Hp : 2 ^ 26 <= 2 ^ k) by (apply Z.pow_le_mono_r; lia).
      change (2 ^ 26) with 67108864 in Hp.
      rewrite Z.mod_small by lia.
      exists 0, 0, m. split; [reflexivity|]. lia.
    + assert (Hp : 2 ^ k = 4 * 2 ^ (k - 2)).
      { rewrite (pow2_split k 2) by lia. reflexivity. }
      assert (HT : 0 < 2 ^ (k - 2)) by (apply Z.pow_pos_nonneg; lia).
      rewrite Z.shiftr_div_pow2, Z.land_ones by lia.
      rewrite Hp. set (T := 2 ^ (k - 2)) in *.
      assert (Ha : 0 <= m / (4 * T)) by (apply Z.div_pos; lia).
      pose proof (Z.div_mod m (4 * T) ltac:(lia)) as Hd1.
      pose proof (Z.mod_pos_bound m (4 * T) ltac:(lia)) as Hb1.
      assert (Hq : 0 <= m mod (4 * T) / T < 4).
      { split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]. }
      pose proof (Z.div_mod (m mod (4 * T)) T ltac:(lia)) as Hd2.
      pose proof (Z.mod_pos_bound (m mod (4 * T)) T ltac:(lia)) as Hb2.
      exists (m / (4 * T)), (m mod (4 * T) / T), ((m mod (4 * T)) mod T).
      split; [reflexivity|].
      set (a := m / (4 * T)) in *. set (n := m mod (4 * T)) in *.
      set (b := n / T) in *. set (c := n mod T) in *.
      split; [lia|]. split; [lia|]. split; [lia|]. split; [lia|]. split; [nia | lia].
Qed.

(* the swap about one eighth of a turn *)
Lemma fold_un_spec : forall k n1 : Z, 1 <= k <= 149 -> 0 <= n1 -> 4 * n1 < 2 ^ k ->
  (27 <= k -> n1 < 16777216) ->
  0 <= fold_un n1 k (fold_sw n1 k) /\ 8 * fold_un n1 k (fold_sw n1 k) <= 2 ^ k /\
  (if fold_sw n1 k then 4 * (fold_un n1 k (fold_sw n1 k) + n1) = 2 ^ k
   else fold_un n1 k (fold_sw n1 k) = n1) /\
  (fold_un n1 k (fold_sw n1 k) = 0 \/ (3 <= k <= 26 /\ 0 < fold_un n1 k (fold_sw n1 k)) \/
   (27 <= k /\ fold_un n1 k (fold_sw n1 k) = n1)).
Proof.
  intros k n1 Hk Hn Hn4 Hbig. unfold fold_sw, fold_un.
  assert (Hpos : 0 < 2 ^ k) by (apply Z.pow_pos_nonneg; lia).
  rewrite Z.geb_leb.
  destruct (Z.leb_spec 3 k) as [H3|H3]; cbn [andb]; cbv beta iota.
  2:{ assert (Hp : 2 ^ k <= 2 ^ 2) by (apply Z.pow_le_mono_r; lia).
      change (2 ^ 2) with 4 in Hp. lia. }
  destruct (Z.ltb_spec (k - 3) 24) as [H27|H27]; cbn [andb]; cbv beta iota.
  2:{ assert (Hp : 2 ^ 27 <= 2 ^ k) by (apply Z.pow_le_mono_r; lia).
      change (2 ^ 27) with 134217728 in Hp. specialize (Hbig ltac:(lia)). lia. }
  assert (Hp : 2 ^ k = 8 * 2 ^ (k - 3)).
  { rewrite (pow2_split k 3) by lia. reflexivity. }
  assert (Hp2 : 2 ^ (k - 2) = 2 * 2 ^ (k - 3)).
  { rewrite (pow2_split (k - 2) 1) by lia. replace (k - 2 - 1) with (k - 3) by lia. reflexivity. }
  assert (HT : 0 < 2 ^ (k - 3)) by (apply Z.pow_pos_nonneg; lia).
  rewrite !Z.shiftl_1_l, Hp2. rewrite Hp in Hn4 |- *.
  set (t := 2 ^ (k - 3)) in *.
  rewrite Z.gtb_ltb. destruct (Z.ltb_spec t n1); cbv beta iota; lia.
Qed.

Local Open Scope R_scope.

(* ---- whole turns, quadrants, the swap: on real numbers ---- *)

Definition pick (f : bool) (a b : R) : R := if f then a else b.
Definition sgn_if (b : bool) (V : R) : R := if b then - V else V.

Lemma b2_inv : forall k : Z, b2 k * b2 (- k) = 1.
Proof. intro k. rewrite <- bpow_plus. replace (k + - k)%Z with 0%Z by lia. reflexivity. Qed.

Lemma whole_turns : forall (N : Z) (y : R), (0 <= N)%Z ->
  sin (y + 2 * PI * IZR N) = sin y /\ cos (y + 2 * PI * IZR N) = cos y.
Proof.
  intros N y HN.
  replace (y + 2 * PI * IZR N) with (y + 2 * INR (Z.to_nat N) * PI).
  - split; [apply sin_period | apply cos_period].
  - rewrite INR_IZR_INZ, Z2Nat.id by exact HN. ring.
Qed.

Lemma quadrant : forall (q : Z) (th : R), (0 <= q <= 3)%Z ->
  sin (IZR q * (PI / 2) + th) =
    (if (q >=? 2)%Z then - (if Z.odd q then cos th else sin th) else (if Z.odd q then cos th else sin th)) /\
  cos (IZR q * (PI / 2) + th) =
    (if ((q =? 1)%Z || (q =? 2)%Z)%bool then - (if Z.odd q then sin th else cos th)
     else (if Z.odd q then sin th else cos th)).
Proof.
  intros q th Hq.
  assert (Hc : q = 0%Z \/ q = 1%Z \/ q = 2%Z \/ q = 3%Z) by lia.
  destruct Hc as [H | [H | [H | H]]]; subst q;
    cbv beta iota delta [Z.geb Z.eqb Z.odd Z.compare Pos.compare Pos.compare_cont Pos.eqb orb].
  - replace (0 * (PI / 2) + th) with th by ring. split; reflexivity.
  - replace (1 * (PI / 2) + th) with (PI / 2 + th) by ring. split.
    + symmetry. apply cos_sin.
    + rewrite (sin_cos th). ring.
  - replace (2 * (PI / 2) + th) with (th + PI) by field. split; [apply neg_sin | apply neg_cos].
  - replace (3 * (PI / 2) + th) with (PI / 2 + th + PI) by field. rewrite neg_sin, neg_cos. split.
    + rewrite <- (cos_sin th). reflexivity.
    + rewrite (sin_cos th). reflexivity.
Qed.

Lemma fold_trig : forall (M q : Z) (r u : R) (sw : bool),
  (0 <= M)%Z -> (0 <= q <= 3)%Z ->
  (if sw then r = / 4 - u else r = u) ->
  sin (2 * PI * (IZR M + IZR q / 4 + r)) =
    (if (q >=? 2)%Z
     then - (if xorb sw (Z.odd q) then cos (2 * PI * u) else sin (2 * PI * u))
     else (if xorb sw (Z.odd q) then cos (2 * PI * u) else sin (2 * PI * u))) /\
  cos (2 * PI * (IZR M + IZR q / 4 + r)) =
    (if ((q =? 1)%Z || (q =? 2)%Z)%bool
     then - (if xorb sw (Z.odd q) then sin (2 * PI * u) else cos (2 * PI * u))
     else (if xorb sw (Z.odd q) then sin (2 * PI * u) else cos (2 * PI * u))).
Proof.
  intros M q r u sw HM Hq Hr.
  replace (2 * PI * (IZR M + IZR q / 4 + r)) with (IZR q * (PI / 2) + 2 * PI * r + 2 * PI * IZR M) by field.
  destruct (whole_turns M (IZR q * (PI / 2) + 2 * PI * r) HM) as [Hs Hc]. rewrite Hs, Hc.
  destruct (quadrant q (2 * PI * r) Hq) as [Hs2 Hc2]. rewrite Hs2, Hc2.
  assert (Hsr : sin (2 * PI * r) = if sw then cos (2 * PI * u) else sin (2 * PI * u)).
  { destruct sw; subst r; cbv beta iota; [|reflexivity].
    replace (2 * PI * (/ 4 - u)) with (PI / 2 - 2 * PI * u) by field. apply sin_shift. }
  assert (Hcr : cos (2 * PI * r) = if sw then sin (2 * PI * u) else cos (2 * PI * u)).
  { destruct sw; subst r; cbv beta iota; [|reflexivity].
    replace (2 * PI * (/ 4 - u)) with (PI / 2 - 2 * PI * u) by field. apply cos_shift. }
  rewrite Hsr, Hcr.
  destruct sw, (Z.odd q); cbn [xorb]; split; reflexivity.
Qed.

(* ---- a class is a turn fraction in (0, 1/8] the kernel error lemmas accept ---- *)

Lemma class_small : forall un k : Z, crq_class un k ->
  (1 <= k <= 149)%Z /\ (0 < un)%Z /\ (k <= 128 \/ un <= 16777216)%Z /\
  0 < IZR un * b2 (- k) /\ IZR un * b2 (- k) <= / 8.
Proof.
  intros un k Hc.
  assert (H : (1 <= k <= 149)%Z /\ (0 < un)%Z /\ (k <= 128 \/ un <= 16777216)%Z /\ (8 * un <= 2 ^ k)%Z).
  { destruct Hc as [(H1 & H2 & H3) | [(H1 & H2) | (H1 & H2)]].
    - lia.
    - assert (Hp : (2 ^ 27 <= 2 ^ k)%Z) by (apply Z.pow_le_mono_r; lia).
      change (2 ^ 27)%Z with 134217728%Z in Hp. lia.
    - assert (Hp : (2 ^ 27 <= 2 ^ k)%Z) by (apply Z.pow_le_mono_r; lia).
      change (2 ^ 27)%Z with 134217728%Z in Hp. lia. }
  destruct H as (Hk & Hun & Hcase & H8).
  assert (Hb : 0 < b2 (- k)) by apply bpow_gt_0.
  split; [exact Hk|]. split; [exact Hun|]. split; [exact Hcase|]. split.
  - apply Rmult_lt_0_compat; [apply (IZR_lt 0); exact Hun | exact Hb].
  - apply IZR_le in H8. rewrite mult_IZR, IZR_pow2 in H8 by lia.
    apply (Rmult_le_compat_r (b2 (- k))) in H8; [|lra].
    rewrite b2_inv in H8. lra.
Qed.

(* ---- L3: a finite input that is not a whole number of turns ---- *)

Theorem fold_point : forall p : Z, finite_pattern32 p ->
  ((mant32 p =? 0)%Z || (expo32 p >=? 0)%Z)%bool = false ->
  exists (k q un : Z) (sw : bool),
    crq p = tail (Z.shiftr p 31) k q un sw /\
    (0 <= q <= 3)%Z /\ (un = 0%Z \/ crq_class un k) /\
    sin (2 * PI * value32 p) =
      sgn_if (xorb (Z.testbit p 31) (q >=? 2)%Z)
        (pick (xorb sw (Z.odd q)) (cos (turn un k)) (sin (turn un k))) /\
    cos (2 * PI * value32 p) =
      sgn_if ((q =? 1)%Z || (q =? 2)%Z)%bool
        (pick (xorb sw (Z.odd q)) (sin (turn un k)) (cos (turn un k))).
Proof.
  intros p Hf Hcase.
  pose proof Hcase as Hcase2.
  apply orb_false_elim in Hcase2. destruct Hcase2 as [Hm0 Hex].
  apply Z.eqb_neq in Hm0. rewrite Z.geb_leb in Hex. apply Z.leb_gt in Hex.
  pose proof (mant32_range p) as Hm. pose proof (expo32_ge p) as Hex2.
  pose proof (mant_expo p) as Hme.
  pose proof (value_decode p) as Hval.
  pose proof (crq_finite p Hf) as Hcrq. rewrite Hcase in Hcrq.
  remember (mant32 p) as m eqn:Em. remember (- expo32 p)%Z as k eqn:Ek.
  replace (expo32 p) with (- k)%Z in Hval by lia.
  assert (Hk : (1 <= k <= 149)%Z) by lia.
  destruct (fold_qn_spec m k ltac:(lia) Hk) as (M & q & n1 & Hqn & HM & Hq & Hn1 & Hn1k & Hdec & Hbig).
  assert (Hbig2 : (27 <= k -> n1 < 16777216)%Z) by (intro; rewrite Hbig by lia; lia).
  destruct (fold_un_spec k n1 Hk Hn1 Hn1k Hbig2) as (Hun0 & Hun8 & Hrel & Hcls).
  rewrite Hqn in Hcrq. cbn [fst snd] in Hcrq.
  remember (fold_sw n1 k) as sw eqn:Esw. remember (fold_un n1 k sw) as un eqn:Eun.
  exists k, q, un, sw.
  split; [exact Hcrq|]. split; [exact Hq|]. split.
  { unfold crq_class. destruct Hcls as [H | [(H1 & H2) | (H1 & H2)]]; [left; exact H | right; lia | right].
    assert (Hunm : un = m) by (rewrite H2; apply Hbig; lia). lia. }
  assert (Hb : b2 k * b2 (- k) = 1) by apply b2_inv.
  assert (Hy : IZR m * b2 (- k) = IZR M + IZR q / 4 + IZR n1 * b2 (- k)).
  { apply (f_equal IZR) in Hdec. rewrite !plus_IZR, !mult_IZR, IZR_pow2 in Hdec by lia.
    replace (IZR m) with ((IZR M * (4 * b2 k) + IZR q * b2 k + 4 * IZR n1) / 4) by (rewrite <- Hdec; field).
    transitivity (IZR M * (b2 k * b2 (- k)) + IZR q * (b2 k * b2 (- k)) / 4 + IZR n1 * b2 (- k));
      [field | rewrite Hb; field]. }
  assert (Hr : if sw then IZR n1 * b2 (- k) = / 4 - IZR un * b2 (- k)
               else IZR n1 * b2 (- k) = IZR un * b2 (- k)).
  { destruct sw.
    - apply (f_equal IZR) in Hrel. rewrite mult_IZR, plus_IZR, IZR_pow2 in Hrel by lia.
      assert (E : 4 * (IZR un + IZR n1) * b2 (- k) = 1) by (rewrite Hrel; exact Hb). lra.
    - rewrite Hrel. reflexivity. }
  destruct (fold_trig M q (IZR n1 * b2 (- k)) (IZR un * b2 (- k)) sw HM Hq Hr) as [Hs Hc].
  rewrite <- Hy in Hs, Hc.
  unfold sgn_if, pick, turn. rewrite Hval. unfold sgn32, negative32.
  destruct (Z.testbit p 31); cbv beta iota.
  - replace (2 * PI * (-1 * (IZR m * b2 (- k)))) with (- (2 * PI * (IZR m * b2 (- k)))) by ring.
    rewrite sin_neg, cos_neg, Hs, Hc.
    split; [destruct (q >=? 2)%Z; cbv beta iota delta [xorb]; ring | reflexivity].
  - replace (2 * PI * (1 * (IZR m * b2 (- k)))) with (2 * PI * (IZR m * b2 (- k))) by ring.
    rewrite Hs, Hc.
    split; [destruct (q >=? 2)%Z; cbv beta iota delta [xorb]; reflexivity | reflexivity].
Qed.

Print Assumptions fold_point.

(* CRQ_FoldInt.v: the kernel's steps before and after its two series, each as its own function, and what the
   proof of CRQ_NOWRAP needs of them: all of it on whole numbers. A proof file in scratch, for version 2 of the
   statement set (tag v2b). Written by the assistant, 2026-11-29 (UTC).
   WHERE IT COMES FROM. Below the three lines that follow this comment, every line is a line of version 1's proof
   files, byte for byte, in this order:
     CRQ_Fold.v (sha256 4434b728db5f00e9fdd689ffeb5a0f8097acf990006ba39aeabcc1590917c4b8) lines 12 to 25
     CRQ_KErr.v (sha256 bee87ac49c72e6dc889a3f07c2cdb8fcceb92f6ec79007666933c2db44dfecae) lines 35 to 39
     CRQ_Fold.v lines 26 to 56
     CRQ_Fold.v lines 106 to 187
   mk_foldint.py writes this file and checks it. No definition, statement or proof line was changed.
   WHY IT IS A FILE OF ITS OWN. Version 1's proof of CRQ_NOWRAP imported CRQ_Fold.v and CRQ_KErr.v for these
   definitions and four lemmas only. Those two files cannot stand against version 2 as they are: CRQ_Fold.v defines
   crq_class and turn, which CRQ_Clear.v defines now, and both rest on CRQ_Format.v (b2, norm32, tie_hi, tie_lo,
   mant32, expo32: defined in statement files now), on the outside reviewer's file and on three files that hold
   seven recursive definitions (CRQ_Horner.v, CRQ_Pi.v, CRQ_Series.v). Nothing of that is about whole numbers, and
   the proof of CRQ_NOWRAP needs none of it.
   WHAT IS NOT SHOWN. That the proof files of SINCOS32_CR_OF_CLEAR, once written for version 2, define these names
   here and not a second time: that is for whoever joins the trees. *)
From Coq Require Import ZArith Lia Bool.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel.
Local Open Scope Z_scope.

(* ---- the kernel's steps, each as its own function ---- *)

Definition fold_n (m k : Z) : Z := if k <? 24 then Z.land m (Z.ones k) else m.

Definition fold_qn (n k : Z) : Z * Z :=
  if k =? 1 then (2 * n, 0)
  else if k - 2 >=? 24 then (0, n)
  else (Z.shiftr n (k - 2), Z.land n (Z.ones (k - 2))).

Definition fold_sw (n1 k : Z) : bool := (k >=? 3) && (k - 3 <? 24) && (n1 >? Z.shiftl 1 (k - 3)).

Definition fold_un (n1 k : Z) (sw : bool) : Z := if sw then Z.shiftl 1 (k - 2) - n1 else n1.

(* ---- the kernel's w ---- *)

Definition kernW (un k : Z) : Z :=
  if (k <=? 128)%Z then mulhi (Z.shiftl un (128 - k)) (Z.shiftl un (128 - k)) else 0%Z.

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

(* ---- the kernel's fields are the twin's fields ---- *)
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


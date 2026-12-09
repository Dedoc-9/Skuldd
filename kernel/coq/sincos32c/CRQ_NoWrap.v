(* CRQ_NoWrap.v, for version 2 of the statement set: lemma L10 of the proof plan, the proof of the statement
   CRQ_NOWRAP (CRQ_NoWrap_Statement.v, version 2): at every 32-bit pattern the guarded kernel crqc passes every guard
   and returns crq's pair. In order: the one-step equations of the two Horner recursions; a value inside its word
   passes its guard; OR of two numbers with no common bit is their sum; the high product from 64-bit halves; the
   fold's 32-bit steps; the squared argument is at most 2^122; both Horner loops by one computed check on each
   constant list; the rounding; the kernel's last step; the theorem. Integers only: nothing here is about real
   numbers. A proof file in scratch (tag v2b). Written by the assistant, 2026-11-29 (UTC).
   WHAT IT SUCCEEDS. Version 1 of this file (sha256
   a8e3b470c215e14a12544e085627b7d78ee4a91ee7c6f9ee0fdf19207a3e08ac, written 2026-11-28), which proved version 1's
   CRQ_NOWRAP and stays as it is.
   WHAT CHANGED, and nothing else:
   - the imports: word, count, bind, shl, shr and sub come from CRQ_Guard.v; the kernel's steps on whole numbers
     (fold_n, fold_qn, fold_sw, fold_un, kernW, tail and four lemmas) come from CRQ_FoldInt.v, which holds version
     1's lines of CRQ_Fold.v and CRQ_KErr.v;
   - six equations are new (horner_nil, horner_one, horner_cons, horner_c_nil, horner_c_one, horner_c_cons): horner
     and horner_c are recursions through list_rect now, and each equation is one step of one of them. They are the
     three cases of each of version 1's two recursive definitions (read from their text);
   - chain_ok was a recursive definition of this file; it is a recursion through list_rect, with the same cases and
     the same step, and two equations (chain_ok_nil, chain_ok_cons) say so;
   - chain_hd rewrites with chain_ok_cons where it unfolded chain_ok (one line);
   - horner_ok rewrites with horner_c_one and horner_one where it unfolded horner_c and horner at a list of one
     constant (one line). Its two change steps at a longer list stand as they were.
   Every other line, from word_some to the theorem, is version 1's, byte for byte. Of the eight equations the
   proof uses three (horner_one, horner_c_one, chain_ok_cons); the other five are stated for whoever needs them. *)
From Coq Require Import ZArith Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Guard CRQ_FoldInt CRQ_NoWrap_Statement.
Import ListNotations.
Local Open Scope Z_scope.

Local Notation T32 := 4294967296.
Local Notation T64 := 18446744073709551616.
Local Notation T98 := 316912650057057350374175801344.
Local Notation T99 := 633825300114114700748351602688.
Local Notation T119 := 664613997892457936451903530140172288.
Local Notation T120 := 1329227995784915872903807060280344576.
Local Notation T122 := 5316911983139663491615228241121378304.
Local Notation T123 := 10633823966279326983230456482242756608.
Local Notation T125 := 42535295865117307932921825928971026432.
Local Notation T128 := 340282366920938463463374607431768211456.

(* ---- the one-step equations of the two Horner recursions ---- *)

(* crq's horner (CRQ_Kernel.v): no constant; one constant; a constant with more after it *)
Lemma horner_nil : forall W : Z, horner [] W = 0.
Proof. intro W. reflexivity. Qed.

Lemma horner_one : forall c W : Z, horner [c] W = c.
Proof. intros c W. reflexivity. Qed.

Lemma horner_cons : forall (c d : Z) (r : list Z) (W : Z),
  horner (c :: d :: r) W = c - mulhi (horner (d :: r) W) W.
Proof. intros c d r W. reflexivity. Qed.

(* crqc's horner_c (CRQ_NoWrap_Statement.v): the same three cases *)
Lemma horner_c_nil : forall W : Z, horner_c [] W = Some 0.
Proof. intro W. reflexivity. Qed.

Lemma horner_c_one : forall c W : Z, horner_c [c] W = word 128 c.
Proof. intros c W. reflexivity. Qed.

Lemma horner_c_cons : forall (c d : Z) (r : list Z) (W : Z),
  horner_c (c :: d :: r) W =
  bind (horner_c (d :: r) W) (fun g => bind (mulhi_c g W) (fun t => sub 128 c t)).
Proof. intros c d r W. reflexivity. Qed.

(* ---- a value inside its word passes its guard ---- *)

Lemma word_some : forall w x : Z, 0 <= x < Z.shiftl 1 w -> word w x = Some x.
Proof.
  intros w x H. unfold word.
  destruct (Z.leb_spec 0 x) as [H0|H0]; [|lia].
  destruct (Z.ltb_spec x (Z.shiftl 1 w)) as [H1|H1]; [reflexivity|lia].
Qed.

Lemma word32_some : forall x : Z, 0 <= x < T32 -> word 32 x = Some x.
Proof. intros x H. apply word_some. exact H. Qed.

Lemma word128_some : forall x : Z, 0 <= x < T128 -> word 128 x = Some x.
Proof. intros x H. apply word_some. exact H. Qed.

Lemma count_some : forall w s : Z, 0 <= s < w -> count w s = Some s.
Proof.
  intros w s H. unfold count.
  destruct (Z.leb_spec 0 s) as [H0|H0]; [|lia].
  destruct (Z.ltb_spec s w) as [H1|H1]; [reflexivity|lia].
Qed.

Lemma shr_some : forall w x s : Z, 0 <= s < w -> shr w x s = Some (Z.shiftr x s).
Proof. intros w x s H. unfold shr. rewrite count_some by exact H. reflexivity. Qed.

Lemma shl_some : forall w x s : Z, 0 <= s < w -> 0 <= Z.shiftl x s < Z.shiftl 1 w ->
  shl w x s = Some (Z.shiftl x s).
Proof.
  intros w x s H1 H2. unfold shl. rewrite count_some by exact H1. cbn [bind]. apply word_some. exact H2.
Qed.

Lemma shl1_some : forall w s : Z, 0 <= s < w -> shl w 1 s = Some (2 ^ s).
Proof.
  intros w s H. unfold shl. rewrite count_some by exact H. cbn [bind].
  rewrite Z.shiftl_1_l. apply word_some. rewrite Z.shiftl_1_l.
  split; [apply Z.pow_nonneg; lia | apply Z.pow_lt_mono_r; lia].
Qed.

Lemma sub_some : forall w a b : Z, 0 <= a - b < Z.shiftl 1 w -> sub w a b = Some (a - b).
Proof. intros w a b H. unfold sub. apply word_some. exact H. Qed.

(* ---- OR of two numbers with no common bit is their sum ---- *)

Lemma land_high_low : forall x n b : Z, 0 <= n -> 0 <= b < 2 ^ n -> Z.land (x * 2 ^ n) b = 0.
Proof.
  intros x n b Hn Hb. apply Z.bits_inj'. intros i Hi.
  rewrite Z.land_spec, Z.bits_0.
  destruct (Z.lt_ge_cases i n) as [H|H].
  - rewrite Z.mul_pow2_bits_low by lia. reflexivity.
  - destruct (Z.eq_dec b 0) as [E|E].
    + subst b. rewrite Z.bits_0. apply andb_false_r.
    + assert (Hl : Z.log2 b < i).
      { apply Z.lt_le_trans with n; [|lia]. apply Z.log2_lt_pow2; lia. }
      rewrite (Z.bits_above_log2 b i) by lia. apply andb_false_r.
Qed.

Lemma lor_high_low : forall x n b : Z, 0 <= n -> 0 <= b < 2 ^ n -> Z.lor (x * 2 ^ n) b = x * 2 ^ n + b.
Proof.
  intros x n b Hn Hb. pose proof (Z.add_lor_land (x * 2 ^ n) b) as H.
  rewrite land_high_low in H by assumption. lia.
Qed.

Lemma lor_hidden : forall F : Z, 0 <= F < 8388608 -> Z.lor F 8388608 = F + 8388608.
Proof.
  intros F H.
  pose proof (lor_high_low 1 23 F ltac:(lia) ltac:(change (2 ^ 23) with 8388608; exact H)) as E.
  change (1 * 2 ^ 23) with 8388608 in E. rewrite Z.lor_comm, E. lia.
Qed.

Lemma lor_sign : forall (s : Z) (b : bool), 0 <= s < 2147483648 -> Z.lor s (signbit b) = s + signbit b.
Proof.
  intros s b H. destruct b; unfold signbit.
  - pose proof (lor_high_low 1 31 s ltac:(lia) ltac:(change (2 ^ 31) with 2147483648; exact H)) as E.
    change (1 * 2 ^ 31) with 2147483648 in E. rewrite Z.lor_comm, E. lia.
  - rewrite Z.lor_0_r. lia.
Qed.

(* ---- the high product from four products of 64-bit halves ---- *)

Lemma split64 : forall x : Z, 0 <= x < T128 ->
  x = T64 * hi64 x + lo64 x /\ 0 <= lo64 x < T64 /\ 0 <= hi64 x < T64.
Proof.
  intros x H. unfold hi64, lo64. rewrite Z.land_ones, Z.shiftr_div_pow2 by lia.
  change (2 ^ 64) with T64.
  pose proof (Z.div_mod x T64 ltac:(lia)) as Hd.
  pose proof (Z.mod_pos_bound x T64 ltac:(lia)) as Hb.
  assert (H0 : 0 <= x / T64) by (apply Z.div_pos; lia).
  assert (H1 : x / T64 < T64) by (apply Z.div_lt_upper_bound; lia).
  lia.
Qed.

Lemma mul_lt64 : forall x y : Z, 0 <= x < T64 -> 0 <= y < T64 -> 0 <= x * y < T128.
Proof.
  intros x y Hx Hy. split; [apply Z.mul_nonneg_nonneg; lia|].
  apply Z.le_lt_trans with (x * T64); [apply Z.mul_le_mono_nonneg_l; lia | lia].
Qed.

Theorem mulhi_c_ok : forall a b : Z, 0 <= a < T128 -> 0 <= b < T128 -> mulhi_c a b = Some (mulhi a b).
Proof.
  intros a b Ha Hb. unfold mulhi_c. cbv zeta.
  destruct (split64 a Ha) as (Ea & Ha0 & Ha1). destruct (split64 b Hb) as (Eb & Hb0 & Hb1).
  set (a0 := lo64 a) in *. set (a1 := hi64 a) in *. set (b0 := lo64 b) in *. set (b1 := hi64 b) in *.
  clearbody a0 a1 b0 b1.
  pose proof (mul_lt64 a0 b0 Ha0 Hb0) as H00. pose proof (mul_lt64 a0 b1 Ha0 Hb1) as H01.
  pose proof (mul_lt64 a1 b0 Ha1 Hb0) as H10. pose proof (mul_lt64 a1 b1 Ha1 Hb1) as H11.
  rewrite (word128_some _ H00). cbn [bind]. rewrite (word128_some _ H01). cbn [bind].
  rewrite (word128_some _ H10). cbn [bind]. rewrite (word128_some _ H11). cbn [bind].
  destruct (split64 _ H00) as (E00 & L00 & U00). destruct (split64 _ H01) as (E01 & L01 & U01).
  destruct (split64 _ H10) as (E10 & L10 & U10).
  set (c0 := hi64 (a0 * b0)) in *. set (d0 := lo64 (a0 * b0)) in *.
  set (c1 := hi64 (a0 * b1)) in *. set (d1 := lo64 (a0 * b1)) in *.
  set (c2 := hi64 (a1 * b0)) in *. set (d2 := lo64 (a1 * b0)) in *.
  clearbody c0 d0 c1 d1 c2 d2.
  assert (Hmid : 0 <= c0 + d1 + d2 < T128) by lia.
  rewrite (word128_some _ Hmid). cbn [bind].
  destruct (split64 _ Hmid) as (Em & Lm & Um).
  set (c3 := hi64 (c0 + d1 + d2)) in *. set (d3 := lo64 (c0 + d1 + d2)) in *.
  clearbody c3 d3.
  assert (Hid : a * b = T128 * (a1 * b1 + c1 + c2 + c3) + (T64 * d3 + d0)).
  { rewrite Ea, Eb. lia. }
  assert (Hr : 0 <= T64 * d3 + d0 < T128) by lia.
  assert (HS : a1 * b1 + c1 + c2 + c3 = mulhi a b).
  { unfold mulhi. rewrite Z.shiftr_div_pow2 by lia. change (2 ^ 128) with T128.
    apply Z.div_unique with (T64 * d3 + d0); [left; exact Hr | exact Hid]. }
  assert (Hab : a * b < T128 * T128) by (apply Z.mul_lt_mono_nonneg; lia).
  rewrite <- HS. apply word128_some. lia.
Qed.

Lemma mulhi_mono : forall a b a' b' : Z, 0 <= a <= a' -> 0 <= b <= b' -> 0 <= mulhi a b <= mulhi a' b'.
Proof.
  intros a b a' b' Ha Hb. unfold mulhi. rewrite !Z.shiftr_div_pow2 by lia.
  change (2 ^ 128) with T128.
  assert (H1 : 0 <= a * b) by (apply Z.mul_nonneg_nonneg; lia).
  assert (H2 : a * b <= a' * b') by (apply Z.mul_le_mono_nonneg; lia).
  split; [apply Z.div_pos; lia | apply Z.div_le_mono; lia].
Qed.

(* ---- the fold's 32-bit steps, each as its own function ---- *)

Definition n_c (m k : Z) : option Z :=
  if k <? 24 then bind (shl 32 1 k) (fun t => bind (sub 32 t 1) (fun t1 => Some (Z.land m t1))) else Some m.

Definition qn_c (n k : Z) : option (Z * Z) :=
  if k =? 1 then bind (word 32 (2 * n)) (fun q => Some (q, 0))
  else if k - 2 >=? 24 then Some (0, n)
  else bind (shr 32 n (k - 2)) (fun q => bind (shl 32 1 (k - 2)) (fun t => bind (sub 32 t 1) (fun t1 =>
         Some (q, Z.land n t1)))).

Definition su_c (n1 k : Z) : option (bool * Z) :=
  if (k >=? 3) && (k - 3 <? 24) then
    bind (shl 32 1 (k - 3)) (fun t3 =>
      if n1 >? t3 then bind (shl 32 1 (k - 2)) (fun t2 => bind (sub 32 t2 n1) (fun u => Some (true, u)))
      else Some (false, n1))
  else Some (false, n1).

Definition W_c (un k : Z) : option Z :=
  if k <=? 128 then bind (shl 128 un (128 - k)) (fun U => mulhi_c U U) else Some 0.

Definition tail_c (sgn k q un : Z) (sw : bool) : option (Z * Z) :=
  let f := xorb sw (Z.odd q) in
  let sneg := xorb (sgn =? 1) (q >=? 2) in
  let cneg := (q =? 1) || (q =? 2) in
  if un =? 0 then
    bind (if f then Some (Z.lor ONE32 (signbit sneg)) else shl 32 sgn 31)
      (fun s => Some (s, (if f then 0 else Z.lor ONE32 (signbit cneg))))
  else
    bind (W_c un k) (fun W =>
    bind (horner_c CRQ_A W) (fun g =>
    bind (horner_c CRQ_B W) (fun h =>
    bind (word 128 (un * Z.shiftr g 24)) (fun Psin =>
    let Qsin := -96 - k in
    bind (if f then round32_c h (-120) else round32_c Psin Qsin) (fun smag =>
    bind (if f then round32_c Psin Qsin else round32_c h (-120)) (fun cmag =>
    Some (Z.lor smag (signbit sneg), Z.lor cmag (signbit cneg)))))))).

(* the guarded kernel is these steps in this order: both sides are the same term up to unfolding *)
Lemma crqc_shape : forall p : Z, crqc p =
  let sgn := Z.shiftr p 31 in
  let E := Z.land (Z.shiftr p 23) 255 in
  let F := Z.land p 8388607 in
  if E =? 255 then Some (NAN32, NAN32) else
  let m := if E =? 0 then F else Z.lor F 8388608 in
  let ex := if E =? 0 then -149 else E - 150 in
  if (m =? 0) || (ex >=? 0) then bind (shl 32 sgn 31) (fun s => Some (s, ONE32)) else
  let k := - ex in
  bind (n_c m k) (fun n => bind (qn_c n k) (fun qn => bind (su_c (snd qn) k) (fun su =>
    tail_c sgn k (fst qn) (snd su) (fst su)))).
Proof. intro p. reflexivity. Qed.

Lemma n_c_ok : forall m k : Z, 1 <= k <= 149 -> n_c m k = Some (fold_n m k).
Proof.
  intros m k Hk. unfold n_c, fold_n.
  destruct (Z.ltb_spec k 24) as [H|H]; [|reflexivity].
  rewrite (shl1_some 32 k) by lia. cbn [bind].
  assert (Hp : 0 < 2 ^ k) by (apply Z.pow_pos_nonneg; lia).
  assert (Hq : 2 ^ k <= 2 ^ 23) by (apply Z.pow_le_mono_r; lia).
  change (2 ^ 23) with 8388608 in Hq.
  rewrite (sub_some 32 (2 ^ k) 1) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
  rewrite Z.ones_equiv, <- Z.sub_1_r. reflexivity.
Qed.

Lemma qn_c_ok : forall n k : Z, 1 <= k <= 149 -> 0 <= n < 2147483648 -> qn_c n k = Some (fold_qn n k).
Proof.
  intros n k Hk Hn. unfold qn_c, fold_qn.
  destruct (Z.eqb_spec k 1) as [H1|H1].
  - rewrite (word32_some (2 * n)) by lia. reflexivity.
  - rewrite Z.geb_leb. destruct (Z.leb_spec 24 (k - 2)) as [H2|H2]; [reflexivity|].
    rewrite (shr_some 32 n (k - 2)) by lia. cbn [bind].
    rewrite (shl1_some 32 (k - 2)) by lia. cbn [bind].
    assert (Hp : 0 < 2 ^ (k - 2)) by (apply Z.pow_pos_nonneg; lia).
    assert (Hq : 2 ^ (k - 2) <= 2 ^ 23) by (apply Z.pow_le_mono_r; lia).
    change (2 ^ 23) with 8388608 in Hq.
    rewrite (sub_some 32 (2 ^ (k - 2)) 1) by (change (Z.shiftl 1 32) with T32; lia). cbn [bind].
    rewrite Z.ones_equiv, <- Z.sub_1_r. reflexivity.
Qed.

Lemma su_c_ok : forall n1 k : Z, 1 <= k <= 149 -> 0 <= n1 -> 4 * n1 < 2 ^ k ->
  su_c n1 k = Some (fold_sw n1 k, fold_un n1 k (fold_sw n1 k)).
Proof.
  intros n1 k Hk Hn H4. unfold su_c, fold_sw, fold_un. rewrite !Z.shiftl_1_l.
  rewrite Z.geb_leb.
  destruct (Z.leb_spec 3 k) as [H3|H3]; cbn [andb]; [|reflexivity].
  destruct (Z.ltb_spec (k - 3) 24) as [H27|H27]; cbn [andb]; [|reflexivity].
  rewrite (shl1_some 32 (k - 3)) by lia. cbn [bind].
  rewrite Z.gtb_ltb. destruct (Z.ltb_spec (2 ^ (k - 3)) n1) as [Hs|Hs]; [|reflexivity].
  rewrite (shl1_some 32 (k - 2)) by lia. cbn [bind].
  assert (Hp : 2 ^ k = 2 ^ 2 * 2 ^ (k - 2)) by (apply pow2_split; lia).
  change (2 ^ 2) with 4 in Hp.
  assert (Hq : 2 ^ (k - 2) <= 2 ^ 24) by (apply Z.pow_le_mono_r; lia).
  change (2 ^ 24) with 16777216 in Hq.
  rewrite (sub_some 32 (2 ^ (k - 2)) n1) by (change (Z.shiftl 1 32) with T32; lia).
  reflexivity.
Qed.

(* ---- the squared argument ---- *)

Lemma W_c_ok : forall un k : Z, 1 <= k <= 149 -> 0 <= un -> 8 * un <= 2 ^ k ->
  W_c un k = Some (kernW un k) /\ 0 <= kernW un k <= T122.
Proof.
  intros un k Hk Hu H8. unfold W_c, kernW.
  destruct (Z.leb_spec k 128) as [H|H]; cbv beta iota; [|split; [reflexivity | lia]].
  assert (HU : 0 <= Z.shiftl un (128 - k) <= T125).
  { rewrite Z.shiftl_mul_pow2 by lia.
    assert (Hp : 2 ^ 128 = 2 ^ k * 2 ^ (128 - k)) by (apply pow2_split; lia).
    change (2 ^ 128) with T128 in Hp.
    assert (Ht : 0 < 2 ^ (128 - k)) by (apply Z.pow_pos_nonneg; lia).
    assert (Hm : 8 * un * 2 ^ (128 - k) <= 2 ^ k * 2 ^ (128 - k)) by (apply Z.mul_le_mono_nonneg_r; lia).
    assert (H0 : 0 <= un * 2 ^ (128 - k)) by (apply Z.mul_nonneg_nonneg; lia).
    lia. }
  set (U := Z.shiftl un (128 - k)) in *.
  rewrite (shl_some 128 un (128 - k)) by (try lia; change (Z.shiftl 1 128) with T128; fold U; lia).
  cbn [bind]. fold U. rewrite (mulhi_c_ok U U) by lia.
  split; [reflexivity|].
  pose proof (mulhi_mono U U T125 T125 ltac:(lia) ltac:(lia)) as Hm.
  change (mulhi T125 T125) with T122 in Hm. exact Hm.
Qed.

(* ---- both Horner loops, by one computed check on each constant list ---- *)

(* chain_ok, by list_rect: true for an empty list; at c :: rest, ok stands for chain_ok rest *)
Definition chain_ok (cs : list Z) : bool :=
  @list_rect Z (fun _ : list Z => bool) true
    (fun (c : Z) (rest : list Z) (ok : bool) =>
       (0 <=? c) && (c <? T128) &&
       (match rest with [] => true | d :: _ => mulhi d T122 <=? c end) && ok) cs.

Lemma chain_ok_nil : chain_ok [] = true.
Proof. reflexivity. Qed.

Lemma chain_ok_cons : forall (c : Z) (rest : list Z), chain_ok (c :: rest) =
  (0 <=? c) && (c <? T128) &&
  (match rest with [] => true | d :: _ => mulhi d T122 <=? c end) && chain_ok rest.
Proof. intros c rest. reflexivity. Qed.

Lemma chain_hd : forall (c : Z) (rest : list Z), chain_ok (c :: rest) = true ->
  0 <= c < T128 /\ chain_ok rest = true /\ (match rest with [] => True | d :: _ => mulhi d T122 <= c end).
Proof.
  intros c rest H. rewrite chain_ok_cons in H.
  apply andb_prop in H. destruct H as [H Hr].
  apply andb_prop in H. destruct H as [H Hm].
  apply andb_prop in H. destruct H as [H0 H1].
  apply Z.leb_le in H0. apply Z.ltb_lt in H1.
  split; [lia|]. split; [exact Hr|].
  destruct rest as [|d r]; [exact I | apply Z.leb_le; exact Hm].
Qed.

Theorem horner_ok : forall (cs : list Z) (W : Z), 0 <= W <= T122 -> chain_ok cs = true -> cs <> [] ->
  horner_c cs W = Some (horner cs W) /\
  0 <= horner cs W <= hd 0 cs /\
  hd 0 cs - (match tl cs with [] => 0 | d :: _ => mulhi d T122 end) <= horner cs W.
Proof.
  intros cs W HW. induction cs as [|c rest IH]; intros Hc Hne; [congruence|].
  destruct (chain_hd c rest Hc) as (Hcb & Hr & Hm).
  destruct rest as [|d r].
  - rewrite (horner_c_one c W), (horner_one c W). cbn [hd tl]. split; [apply word128_some; exact Hcb | lia].
  - cbv beta iota in Hm.
    destruct (IH Hr ltac:(discriminate)) as (He & Hb & _).
    destruct (chain_hd d r Hr) as (Hdb & _ & _).
    cbn [hd] in Hb.
    change (horner_c (c :: d :: r) W) with
      (bind (horner_c (d :: r) W) (fun g => bind (mulhi_c g W) (fun t => sub 128 c t))).
    change (horner (c :: d :: r) W) with (c - mulhi (horner (d :: r) W) W).
    set (g := horner (d :: r) W) in *.
    rewrite He. cbn [bind]. rewrite (mulhi_c_ok g W) by lia. cbn [bind hd tl].
    pose proof (mulhi_mono g W d T122 ltac:(lia) ltac:(lia)) as Hmm.
    split; [apply sub_some; change (Z.shiftl 1 128) with T128; lia | lia].
Qed.

Lemma chainA : chain_ok CRQ_A = true.
Proof. vm_compute. reflexivity. Qed.

Lemma chainB : chain_ok CRQ_B = true.
Proof. vm_compute. reflexivity. Qed.

Lemma hornerA_ok : forall W : Z, 0 <= W <= T122 ->
  horner_c CRQ_A W = Some (horner CRQ_A W) /\ T122 <= horner CRQ_A W < T123.
Proof.
  intros W HW.
  destruct (horner_ok CRQ_A W HW chainA ltac:(unfold CRQ_A; discriminate)) as (He & Hb & Hlo).
  split; [exact He|].
  assert (H1 : (T122 <=? hd 0 CRQ_A - match tl CRQ_A with [] => 0 | d :: _ => mulhi d T122 end) = true)
    by (vm_compute; reflexivity).
  assert (H2 : (hd 0 CRQ_A <? T123) = true) by (vm_compute; reflexivity).
  apply Z.leb_le in H1. apply Z.ltb_lt in H2. lia.
Qed.

Lemma hornerB_ok : forall W : Z, 0 <= W <= T122 ->
  horner_c CRQ_B W = Some (horner CRQ_B W) /\ T119 <= horner CRQ_B W <= T120.
Proof.
  intros W HW.
  destruct (horner_ok CRQ_B W HW chainB ltac:(unfold CRQ_B; discriminate)) as (He & Hb & Hlo).
  split; [exact He|].
  assert (H1 : (T119 <=? hd 0 CRQ_B - match tl CRQ_B with [] => 0 | d :: _ => mulhi d T122 end) = true)
    by (vm_compute; reflexivity).
  assert (H2 : (hd 0 CRQ_B <=? T120) = true) by (vm_compute; reflexivity).
  apply Z.leb_le in H1. apply Z.leb_le in H2. lia.
Qed.

(* ---- the rounding ---- *)

Lemma cut_ok : forall P sh : Z, 0 <= P -> 1 <= sh <= 127 -> Z.shiftr P sh + 1 < T32 ->
  cut_c P sh = Some (cut P sh).
Proof.
  intros P sh HP Hsh Hm. unfold cut_c, cut. cbv zeta.
  rewrite (shr_some 128 P sh) by lia. cbn [bind].
  rewrite (shl1_some 128 sh) by lia. cbn [bind].
  assert (Hp : 0 < 2 ^ sh) by (apply Z.pow_pos_nonneg; lia).
  assert (Hq : 2 ^ sh < 2 ^ 128) by (apply Z.pow_lt_mono_r; lia).
  change (2 ^ 128) with T128 in Hq.
  rewrite (sub_some 128 (2 ^ sh) 1) by (change (Z.shiftl 1 128) with T128; lia). cbn [bind].
  rewrite (shl1_some 128 (sh - 1)) by lia. cbn [bind].
  rewrite Z.ones_equiv, <- Z.sub_1_r, Z.shiftl_1_l.
  assert (H0 : 0 <= Z.shiftr P sh) by (apply Z.shiftr_nonneg; exact HP).
  apply word32_some.
  match goal with |- context [if ?c then _ else _] => destruct c end; lia.
Qed.

Lemma cut_range : forall (P sh lo hi : Z), lo <= Z.shiftr P sh < hi -> lo <= cut P sh <= hi.
Proof.
  intros P sh lo hi H. unfold cut. cbv zeta.
  match goal with |- context [if ?c then _ else _] => destruct c end; lia.
Qed.

Definition field_c (e2 m : Z) : option Z :=
  let m' := if m =? 16777216 then 8388608 else m in
  let e2' := if m =? 16777216 then e2 + 1 else e2 in
  bind (word 32 (e2' + 127)) (fun x => bind (shl 32 x 23) (fun y => Some (Z.lor y (Z.land m' 8388607)))).

Lemma round_c_shape : forall P Q : Z, round32_c P Q =
  let L := bitlen P in
  let e2 := L - 1 + Q in
  if e2 >=? -126 then bind (cut_c P (L - 24)) (fun m => field_c e2 m) else cut_c P (-149 - Q).
Proof. intros P Q. reflexivity. Qed.

Lemma field_ok : forall e2 m : Z, -126 <= e2 <= 126 -> 8388608 <= m <= 16777216 ->
  field_c e2 m =
    Some (if m =? 16777216 then Z.shiftl (e2 + 128) 23 else Z.shiftl (e2 + 127) 23 + (m - 8388608)) /\
  0 <= (if m =? 16777216 then Z.shiftl (e2 + 128) 23 else Z.shiftl (e2 + 127) 23 + (m - 8388608))
    < 2147483648.
Proof.
  intros e2 m He Hm. unfold field_c. cbv zeta.
  destruct (Z.eqb_spec m 16777216) as [E|E]; cbv beta iota.
  - rewrite (word32_some (e2 + 1 + 127)) by lia. cbn [bind].
    assert (Hx : Z.shiftl (e2 + 1 + 127) 23 = (e2 + 128) * 8388608).
    { rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 23) with 8388608. lia. }
    rewrite (shl_some 32 (e2 + 1 + 127) 23)
      by (try lia; rewrite Hx; change (Z.shiftl 1 32) with T32; lia).
    cbn [bind]. change (Z.land 8388608 8388607) with 0. rewrite Z.lor_0_r.
    replace (e2 + 1 + 127) with (e2 + 128) by lia.
    split; [reflexivity|]. rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 23) with 8388608. lia.
  - rewrite (word32_some (e2 + 127)) by lia. cbn [bind].
    assert (Hx : Z.shiftl (e2 + 127) 23 = (e2 + 127) * 2 ^ 23) by (apply Z.shiftl_mul_pow2; lia).
    assert (Hx2 : 2 ^ 23 = 8388608) by reflexivity.
    rewrite (shl_some 32 (e2 + 127) 23)
      by (try lia; rewrite Hx, Hx2; change (Z.shiftl 1 32) with T32; lia).
    cbn [bind].
    assert (Hmod : Z.land m 8388607 = m - 8388608).
    { change 8388607 with (Z.ones 23). rewrite Z.land_ones by lia. rewrite Hx2.
      symmetry. apply Z.mod_unique with 1; lia. }
    rewrite Hmod, Hx.
    rewrite lor_high_low by (rewrite ?Hx2; lia).
    split; [reflexivity|]. rewrite Hx2. lia.
Qed.

Theorem round_ok : forall P Q : Z, 16777216 <= P < T128 -> Z.log2 P + Q <= 126 ->
  (Z.log2 P + Q < -126 -> 1 <= -149 - Q <= 127) ->
  round32_c P Q = Some (round32 P Q) /\ 0 <= round32 P Q < 2147483648.
Proof.
  intros P Q HP Hhi Hsub.
  pose proof (Z.log2_spec P ltac:(lia)) as Hl.
  assert (Hl24 : 24 <= Z.log2 P) by (apply Z.log2_le_pow2; [lia | change (2 ^ 24) with 16777216; lia]).
  assert (Hl128 : Z.log2 P < 128) by (apply Z.log2_lt_pow2; [lia | change (2 ^ 128) with T128; lia]).
  rewrite round_c_shape. unfold round32, bitlen.
  destruct (Z.eqb_spec P 0) as [E|_]; [lia|].
  cbv beta iota zeta.
  set (l := Z.log2 P) in *.
  replace (l + 1 - 1 + Q) with (l + Q) by lia.
  replace (l + 1 - 24) with (l - 23) by lia.
  rewrite Z.geb_leb. destruct (Z.leb_spec (-126) (l + Q)) as [He|He]; cbv beta iota.
  - assert (Hs : 2 ^ l = 2 ^ 23 * 2 ^ (l - 23)) by (apply pow2_split; lia).
    assert (Hs1 : 2 ^ Z.succ l = 2 ^ 24 * 2 ^ (l - 23)).
    { replace (Z.succ l) with (24 + (l - 23)) by lia. apply Z.pow_add_r; lia. }
    change (2 ^ 23) with 8388608 in Hs. change (2 ^ 24) with 16777216 in Hs1.
    assert (HT : 0 < 2 ^ (l - 23)) by (apply Z.pow_pos_nonneg; lia).
    assert (Hm : 8388608 <= Z.shiftr P (l - 23) < 16777216).
    { rewrite Z.shiftr_div_pow2 by lia. split.
      - apply Z.div_le_lower_bound; lia.
      - apply Z.div_lt_upper_bound; lia. }
    rewrite (cut_ok P (l - 23)) by lia. cbn [bind].
    pose proof (cut_range P (l - 23) 8388608 16777216 ltac:(lia)) as Hc.
    destruct (field_ok (l + Q) (cut P (l - 23)) ltac:(lia) ltac:(lia)) as [Hf Hr].
    rewrite Hf. split; [reflexivity | exact Hr].
  - specialize (Hsub He).
    assert (HT : 0 < 2 ^ (-149 - Q)) by (apply Z.pow_pos_nonneg; lia).
    assert (Hle : 2 ^ Z.succ l <= 2 ^ (23 + (-149 - Q))) by (apply Z.pow_le_mono_r; lia).
    rewrite Z.pow_add_r in Hle by lia. change (2 ^ 23) with 8388608 in Hle.
    assert (Hm : 0 <= Z.shiftr P (-149 - Q) < 8388608).
    { split; [apply Z.shiftr_nonneg; lia|].
      rewrite Z.shiftr_div_pow2 by lia. apply Z.div_lt_upper_bound; lia. }
    rewrite (cut_ok P (-149 - Q)) by lia.
    split; [reflexivity|].
    pose proof (cut_range P (-149 - Q) 0 8388608 ltac:(lia)) as Hc. lia.
Qed.

(* ---- the kernel's last step ---- *)

Theorem tail_c_ok : forall (sgn k q un : Z) (sw : bool), 0 <= sgn <= 1 -> 1 <= k <= 149 ->
  0 <= un -> 8 * un <= 2 ^ k -> un <= 16777216 -> (un <> 0 -> 3 <= k) ->
  tail_c sgn k q un sw = Some (tail sgn k q un sw).
Proof.
  intros sgn k q un sw Hs Hk Hu H8 H24 H3. unfold tail_c, tail. cbv zeta.
  set (f := xorb sw (Z.odd q)). set (sneg := xorb (sgn =? 1) (q >=? 2)). set (cneg := (q =? 1) || (q =? 2)).
  clearbody f sneg cneg.
  assert (Hsg : shl 32 sgn 31 = Some (Z.shiftl sgn 31)).
  { apply shl_some; [lia|]. rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 31) with 2147483648.
    change (Z.shiftl 1 32) with T32. lia. }
  destruct (Z.eqb_spec un 0) as [E|E]; cbv beta iota.
  - destruct f, sneg, cneg; rewrite ?Hsg; reflexivity.
  - specialize (H3 E).
    destruct (W_c_ok un k Hk Hu H8) as [HW HWb]. rewrite HW. cbn [bind].
    set (W := kernW un k) in *.
    destruct (hornerA_ok W HWb) as [HA HAb]. destruct (hornerB_ok W HWb) as [HB HBb].
    rewrite HA. cbn [bind]. rewrite HB. cbn [bind].
    set (g := horner CRQ_A W) in *. set (h := horner CRQ_B W) in *.
    assert (Hg : T98 <= Z.shiftr g 24 < T99).
    { rewrite Z.shiftr_div_pow2 by lia. change (2 ^ 24) with 16777216. split.
      - apply Z.div_le_lower_bound; lia.
      - apply Z.div_lt_upper_bound; lia. }
    assert (Hp1 : 1 * Z.shiftr g 24 <= un * Z.shiftr g 24) by (apply Z.mul_le_mono_nonneg_r; lia).
    assert (Hp2 : un * Z.shiftr g 24 <= 16777216 * Z.shiftr g 24) by (apply Z.mul_le_mono_nonneg_r; lia).
    rewrite (word128_some (un * Z.shiftr g 24)) by lia. cbn [bind].
    set (Psin := un * Z.shiftr g 24) in *.
    assert (HlP : 98 <= Z.log2 Psin < 123).
    { split; [apply Z.log2_le_pow2; [lia | change (2 ^ 98) with T98; lia] |
              apply Z.log2_lt_pow2; [lia | change (2 ^ 123) with T123; lia]]. }
    assert (Hlh : 119 <= Z.log2 h <= 120).
    { split; [apply Z.log2_le_pow2; [lia | change (2 ^ 119) with T119; lia]|].
      assert (Hx : Z.log2 h <= Z.log2 T120) by (apply Z.log2_le_mono; lia).
      change (Z.log2 T120) with 120 in Hx. exact Hx. }
    destruct (round_ok h (-120) ltac:(lia) ltac:(lia) ltac:(lia)) as [Rh Rhb].
    destruct (round_ok Psin (-96 - k) ltac:(lia) ltac:(lia) ltac:(lia)) as [Rp Rpb].
    destruct f; cbv beta iota; rewrite ?Rh, ?Rp; cbn [bind]; rewrite ?Rh, ?Rp; cbn [bind];
      rewrite !lor_sign by assumption; reflexivity.
Qed.

(* ---- the theorem ---- *)

Lemma core : forall sgn m k : Z, 0 <= sgn <= 1 -> 0 < m < 16777216 -> 1 <= k <= 149 ->
  bind (n_c m k) (fun n => bind (qn_c n k) (fun qn => bind (su_c (snd qn) k) (fun su =>
    tail_c sgn k (fst qn) (snd su) (fst su))))
  = Some (tail sgn k (fst (fold_qn (fold_n m k) k))
            (fold_un (snd (fold_qn (fold_n m k) k)) k (fold_sw (snd (fold_qn (fold_n m k) k)) k))
            (fold_sw (snd (fold_qn (fold_n m k) k)) k)).
Proof.
  intros sgn m k Hs Hm Hk.
  rewrite (n_c_ok m k) by exact Hk. cbn [bind].
  assert (Hpk : 0 < 2 ^ k) by (apply Z.pow_pos_nonneg; lia).
  assert (Hnb : 0 <= fold_n m k < 2147483648).
  { rewrite fold_n_mod by lia. pose proof (Z.mod_pos_bound m (2 ^ k) Hpk) as Hb.
    assert (Hle : m mod 2 ^ k <= m) by (apply Z.mod_le; lia). lia. }
  rewrite (qn_c_ok (fold_n m k) k) by assumption. cbn [bind].
  destruct (fold_qn_spec m k ltac:(lia) Hk) as (M & q & n1 & Hqn & HM & Hq & Hn1 & H4 & Hsum & Hbig).
  rewrite Hqn. cbn [fst snd].
  rewrite (su_c_ok n1 k) by assumption. cbn [bind fst snd].
  assert (Hbig' : 27 <= k -> n1 < 16777216) by (intro H27; rewrite Hbig by lia; lia).
  destruct (fold_un_spec k n1 Hk Hn1 H4 Hbig') as (Hu0 & Hu8 & _ & Hcase).
  apply tail_c_ok; try assumption.
  - destruct Hcase as [Hc|[Hc|Hc]].
    + lia.
    + assert (Hp : 2 ^ k <= 2 ^ 26) by (apply Z.pow_le_mono_r; lia).
      change (2 ^ 26) with 67108864 in Hp. lia.
    + destruct Hc as [Hc1 Hc2]. rewrite Hc2. apply Z.lt_le_incl. apply Hbig'. lia.
  - intro Hne. destruct Hcase as [Hc|[Hc|Hc]]; lia.
Qed.

Lemma body_ok : forall sgn E F : Z, 0 <= sgn <= 1 -> 0 <= E < 256 -> 0 <= F < 8388608 ->
  (if E =? 255 then Some (NAN32, NAN32) else
   let m := if E =? 0 then F else F + 8388608 in
   let ex := if E =? 0 then -149 else E - 150 in
   if (m =? 0) || (ex >=? 0) then bind (shl 32 sgn 31) (fun s => Some (s, ONE32)) else
   let k := - ex in
   bind (n_c m k) (fun n => bind (qn_c n k) (fun qn => bind (su_c (snd qn) k) (fun su =>
     tail_c sgn k (fst qn) (snd su) (fst su)))))
  = Some (if E =? 255 then (NAN32, NAN32) else
          let m := if E =? 0 then F else F + 8388608 in
          let ex := if E =? 0 then -149 else E - 150 in
          if (m =? 0) || (ex >=? 0) then (Z.shiftl sgn 31, ONE32) else
          let k := - ex in
          let qn := fold_qn (fold_n m k) k in
          let sw := fold_sw (snd qn) k in
          tail sgn k (fst qn) (fold_un (snd qn) k sw) sw).
Proof.
  intros sgn E F Hs HE HF.
  assert (Hsg : shl 32 sgn 31 = Some (Z.shiftl sgn 31)).
  { apply shl_some; [lia|]. rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 31) with 2147483648.
    change (Z.shiftl 1 32) with T32. lia. }
  destruct (Z.eqb_spec E 255) as [E255|E255]; [reflexivity|].
  destruct (Z.eqb_spec E 0) as [E0|E0]; cbv beta iota zeta.
  - destruct (Z.eqb_spec F 0) as [F0|F0]; cbn [orb].
    + rewrite Hsg. reflexivity.
    + change (-149 >=? 0) with false. cbv beta iota. apply core; lia.
  - destruct (Z.eqb_spec (F + 8388608) 0) as [Z0|_]; [lia|]. cbn [orb].
    rewrite Z.geb_leb. destruct (Z.leb_spec 0 (E - 150)) as [Hw|Hw]; cbv beta iota.
    + rewrite Hsg. reflexivity.
    + apply core; lia.
Qed.

Theorem CRQ_NOWRAP_proved : CRQ_NOWRAP.
Proof.
  intros p Hp. rewrite crqc_shape, crq_shape. cbv zeta.
  assert (HE : 0 <= Z.land (Z.shiftr p 23) 255 < 256).
  { change 255 with (Z.ones 8). rewrite Z.land_ones by lia. change (2 ^ 8) with 256.
    apply Z.mod_pos_bound. lia. }
  assert (HF : 0 <= Z.land p 8388607 < 8388608).
  { change 8388607 with (Z.ones 23). rewrite Z.land_ones by lia. change (2 ^ 23) with 8388608.
    apply Z.mod_pos_bound. lia. }
  assert (HS : 0 <= Z.shiftr p 31 <= 1).
  { rewrite Z.shiftr_div_pow2 by lia. change (2 ^ 31) with 2147483648.
    assert (H0 : 0 <= p / 2147483648) by (apply Z.div_pos; lia).
    assert (H1 : p / 2147483648 < 2) by (apply Z.div_lt_upper_bound; lia).
    lia. }
  set (E := Z.land (Z.shiftr p 23) 255) in *. set (F := Z.land p 8388607) in *.
  set (sgn := Z.shiftr p 31) in *.
  clearbody E F sgn.
  rewrite (lor_hidden F HF).
  exact (body_ok sgn E F HS HE HF).
Qed.

Print Assumptions CRQ_NOWRAP_proved.

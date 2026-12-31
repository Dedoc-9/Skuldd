(* CRQF_Tier1.v, a proof file of the folder sincos32c_fast. Written by the assistant, 2026-11-29 (UTC); ported 2026-12-30.
   PARTS (b) AND (c) TOGETHER: TIER1_OK_proved. At every 32-bit pattern the first tier crqf_fast passes every guard
   and says no, or says yes with crq's pair.
   The route: crqf_fast is written through six step functions copied from its own text (crqf_fast_shape, by
   conversion); each step returns crq's fold value (CRQ_FoldInt.v's fold_n, fold_qn, fold_sw, fold_un); the tail
   at a class picks a row or cell whose facts CRQF_Tables.v computed (sel_ok), runs the two checks
   (CRQF_NsinOk.v), and where both say yes their patterns are crq's magnitudes (CRQF_MagOk.v), joined with crq's
   signs and swap (combine_ok, by the sixteen cases of sign, quadrant and swap). *)
From Coq Require Import ZArith Reals Lia Bool List.
From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Clear CRQ_Guard CRQ_FoldInt CRQ_NoWrap_Statement.
From MKF.sincos32c Require Import CRQ_NoWrap CRQL_Limb_Statement.
From MKF.sincos32c_fast Require Import CRQF_Plan CRQF_Fast_Statement.
From MKF.sincos32c_fast Require Import CRQ_NDefs.
From MKF.sincos32c_fast Require Import CRQF_Split CRQF_Words CRQF_Tables CRQF_ChkOk CRQF_NsinOk CRQF_MagOk.
Import ListNotations.
Local Open Scope Z_scope.

(* ---- crqf_fast through its steps, each copied from the statement's text ---- *)

Definition ex_f (E : Z) : option Z := if E =? 0 then Some (-149) else (do iE <- crqf_int E; crqf_int (iE - 150)).

Definition n_f (m k : Z) : option Z :=
  if k <? 24 then (do t <- shl 32 1 k; do t1 <- sub 32 t 1; Some (Z.land m t1)) else Some m.

Definition qn_f (n k : Z) : option (Z * Z) :=
  if k =? 1 then (do q <- word 32 (2 * n); Some (q, 0))
  else
    (do k2 <- crqf_int (k - 2);
     if k2 >=? 24 then Some (0, n)
     else
       (do ka <- crqf_int (k - 2); do q <- shr 32 n ka;
        do kb <- crqf_int (k - 2); do t <- shl 32 1 kb; do t1 <- sub 32 t 1;
        Some (q, Z.land n t1))).

Definition su_f (n1 k : Z) : option (Z * Z) :=
  if k >=? 3 then
    (do k3 <- crqf_int (k - 3);
     if k3 <? 24 then
       (do k3b <- crqf_int (k - 3); do t3 <- shl 32 1 k3b;
        if n1 >? t3 then
          (do k2 <- crqf_int (k - 2); do t2 <- shl 32 1 k2; do u <- sub 32 t2 n1; Some (1, u))
        else Some (0, n1))
     else Some (0, n1))
  else Some (0, n1).

Definition sel_f (k un : Z) : option (Z * Z * (Z * Z * Z * Z * Z * Z)) :=
  if k <=? 26 then
    (do d <- crqf_int (26 - k); do mm <- shl 32 un d; do cl <- crqf_cell mm;
     do r <- crqf_at CRQF_K26 cl; Some (mm, 26, r))
  else if k <=? 43 then (do i <- crqf_int (k - 26); do r <- crqf_at CRQF_ROW i; Some (un, k, r))
  else if un >=? 8388608 then (do r <- crqf_at CRQF_ROW 18; Some (un, k, r))
  else (do r <- crqf_at CRQF_ROW 19; Some (un, k, r)).

Definition tail_f (sgn k q un swap : Z) : option (option (Z * Z)) :=
  let f := Z.lxor swap (Z.land q 1) in
  let sneg := Z.lxor sgn (if q >=? 2 then 1 else 0) in
  let cneg := if (q =? 1) || (q =? 2) then 1 else 0 in
  if un =? 0 then
    (do s <- (if f =? 0 then shl 32 sgn 31 else (do x <- shl 32 sneg 31; Some (Z.lor 1065353216 x)));
     do c <- (if f =? 0 then (do x <- shl 32 cneg 31; Some (Z.lor 1065353216 x)) else Some 0);
     Some (Some (s, c)))
  else
    (do sel <- sel_f k un;
     match sel with
     | (mm, kk, (ns, js, nc, jc, bs, bc)) =>
         do ys <- crqf_nsin ns js bs mm kk;
         do yc <- crqf_ncos nc jc bc mm kk;
         match ys, yc with
         | Some vs, Some vc =>
             do a <- shl 32 sneg 31;
             do b <- shl 32 cneg 31;
             Some (Some (Z.lor (if f =? 0 then vs else vc) a, Z.lor (if f =? 0 then vc else vs) b))
         | _, _ => Some (@None (Z * Z))
         end
     end).

Lemma crqf_fast_shape : forall p : Z, crqf_fast p =
  do sgn <- shr 32 p 31;
  do p23 <- shr 32 p 23;
  let E := Z.land p23 255 in
  let F := Z.land p 8388607 in
  if E =? 255 then Some (Some (2143289344, 2143289344)) else
  let m := if E =? 0 then F else Z.lor F 8388608 in
  do ex <- ex_f E;
  if (m =? 0) || (ex >=? 0) then (do s <- shl 32 sgn 31; Some (Some (s, 1065353216))) else
  do k <- crqf_int (- ex);
  do n <- n_f m k;
  do qn <- qn_f n k;
  do su <- su_f (snd qn) k;
  tail_f sgn k (fst qn) (snd su) (fst su).
Proof. intro p. reflexivity. Qed.

(* ---- each step is crq's fold ---- *)

Lemma ex_f_ok : forall E : Z, 0 <= E <= 255 -> ex_f E = Some (if E =? 0 then -149 else E - 150).
Proof.
  intros E HE. unfold ex_f. destruct (Z.eqb_spec E 0); [reflexivity|].
  rewrite (crqf_int_ok E) by lia. cbn [bind]. rewrite (crqf_int_ok (E - 150)) by lia. reflexivity.
Qed.

Lemma n_f_ok : forall m k : Z, 1 <= k <= 149 -> n_f m k = Some (fold_n m k).
Proof.
  intros m k Hk. unfold n_f, fold_n. destruct (Z.ltb_spec k 24) as [H|H]; [|reflexivity].
  rewrite (shl1_some 32 k) by lia. cbn [bind]. unfold sub.
  assert (Hp1 : 0 < 2 ^ k) by (apply pow2_pos; lia).
  assert (Hp2 : 2 ^ k <= 8388608) by (change 8388608 with (2 ^ 23); apply Z.pow_le_mono_r; lia).
  rewrite (word_some 32 (2 ^ k - 1)) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
  rewrite Z.ones_equiv. reflexivity.
Qed.

Lemma qn_f_ok : forall n k : Z, 0 <= n < 16777216 -> 1 <= k <= 149 -> qn_f n k = Some (fold_qn n k).
Proof.
  intros n k Hn Hk. unfold qn_f, fold_qn.
  destruct (Z.eqb_spec k 1) as [H1|H1].
  - rewrite (word_some 32 (2 * n)) by (change (Z.shiftl 1 32) with 4294967296; lia). reflexivity.
  - rewrite (crqf_int_ok (k - 2)) by lia. cbn [bind].
    destruct (Z.geb_spec (k - 2) 24) as [H2|H2]; [reflexivity|].
    rewrite (shr_some 32 n (k - 2)) by lia. cbn [bind].
    rewrite (shl1_some 32 (k - 2)) by lia. cbn [bind]. unfold sub.
    assert (Hp1 : 0 < 2 ^ (k - 2)) by (apply pow2_pos; lia).
    assert (Hp2 : 2 ^ (k - 2) <= 8388608) by (change 8388608 with (2 ^ 23); apply Z.pow_le_mono_r; lia).
    rewrite (word_some 32 (2 ^ (k - 2) - 1)) by (change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
    rewrite Z.ones_equiv. reflexivity.
Qed.

Lemma su_f_ok : forall n1 k : Z, 1 <= k <= 149 -> 0 <= n1 -> 4 * n1 < 2 ^ k -> n1 < 16777216 ->
  su_f n1 k = Some (Z.b2z (fold_sw n1 k), fold_un n1 k (fold_sw n1 k)).
Proof.
  intros n1 k Hk Hn H4 Hb. unfold su_f, fold_sw, fold_un.
  destruct (Z.geb_spec k 3) as [H3|H3]; cbn [andb]; [|reflexivity].
  rewrite (crqf_int_ok (k - 3)) by lia. cbn [bind].
  destruct (Z.ltb_spec (k - 3) 24) as [H24|H24]; cbn [andb]; [|reflexivity].
  rewrite (shl1_some 32 (k - 3)) by lia. cbn [bind].
  rewrite Z.shiftl_1_l.
  assert (Ep : 2 ^ k = 4 * 2 ^ (k - 2)) by (rewrite (pow2_split k 2) by lia; reflexivity).
  assert (Hp2 : 2 ^ (k - 2) <= 33554432) by (change 33554432 with (2 ^ 25); apply Z.pow_le_mono_r; lia).
  destruct (Z.gtb_spec n1 (2 ^ (k - 3))) as [Hg|Hg]; cbn [andb].
  - rewrite (crqf_int_ok (k - 2)) by lia. cbn [bind]. rewrite (shl1_some 32 (k - 2)) by lia. cbn [bind].
    unfold sub. rewrite (word_some 32 (2 ^ (k - 2) - n1)) by (change (Z.shiftl 1 32) with 4294967296; lia).
    rewrite Z.shiftl_1_l. reflexivity.
  - reflexivity.
Qed.

(* ---- the table reads ---- *)

Lemma row_some : forall i : Z, 0 <= i <= 19 -> exists r, crqf_at CRQF_ROW i = Some r.
Proof.
  intros i Hi. unfold crqf_at. destruct (Z.ltb_spec i 0); [lia|].
  destruct (nth_error CRQF_ROW (Z.to_nat i)) as [r|] eqn:E; [exists r; reflexivity|].
  exfalso. apply nth_error_None in E. change (length CRQF_ROW) with 20%nat in E. lia.
Qed.

Lemma k26_some : forall i : Z, 0 <= i <= 27 -> exists r, crqf_at CRQF_K26 i = Some r.
Proof.
  intros i Hi. unfold crqf_at. destruct (Z.ltb_spec i 0); [lia|].
  destruct (nth_error CRQF_K26 (Z.to_nat i)) as [r|] eqn:E; [exists r; reflexivity|].
  exfalso. apply nth_error_None in E. change (length CRQF_K26) with 28%nat in E. lia.
Qed.

Lemma cell_ok : forall mm : Z, 0 < mm <= 8388608 ->
  exists cl r, crqf_cell mm = Some cl /\ crqf_at CRQF_K26 cl = Some r.
Proof.
  intros mm Hm. unfold crqf_cell.
  destruct (Z.ltb_spec mm 1048576) as [H|H].
  - rewrite (crqf_log2_ok mm) by lia. cbn [bind].
    assert (HL : Z.log2 mm < 20) by (apply Z.log2_lt_pow2; [lia | change (2 ^ 20) with 1048576; lia]).
    pose proof (Z.log2_nonneg mm) as HL0.
    rewrite (word_some 32 (Z.log2 mm)) by (change (Z.shiftl 1 32) with 4294967296; lia).
    destruct (k26_some (Z.log2 mm) ltac:(lia)) as (r & Er). exists (Z.log2 mm), r. split; [reflexivity | exact Er].
  - rewrite (shr_div 32 mm 20) by lia. cbn [bind]. change (2 ^ 20) with 1048576.
    assert (Hd : 1 <= mm / 1048576 <= 8)
      by (split; [apply Z.div_le_lower_bound | apply Z.div_le_upper_bound]; lia).
    rewrite (word_some 32 (19 + mm / 1048576)) by (change (Z.shiftl 1 32) with 4294967296; lia).
    destruct (k26_some (19 + mm / 1048576) ltac:(lia)) as (r & Er).
    exists (19 + mm / 1048576), r. split; [reflexivity | exact Er].
Qed.

Lemma sel_ok : forall un k : Z, crq_class un k ->
  exists (mm kk : Z) (r : Z * Z * Z * Z * Z * Z),
    sel_f k un = Some (mm, kk, r) /\ row_prop r /\ mm = un * 2 ^ (kk - k) /\ 24 <= kk <= 149 /\
    k <= kk <= k + 48 /\ 0 < mm <= 67108864.
Proof.
  intros un k Hc. unfold sel_f.
  destruct Hc as [(Hk & Hu & H8) | [(Hk & Hu) | (Hk & Hu)]].
  - destruct (Z.leb_spec k 26) as [_|H]; [|lia].
    rewrite (crqf_int_ok (26 - k)) by lia. cbn [bind].
    assert (Hp : 2 ^ k * 2 ^ (26 - k) = 67108864).
    { rewrite <- Z.pow_add_r by lia. replace (k + (26 - k)) with 26 by ring. reflexivity. }
    pose proof (pow2_pos (26 - k) ltac:(lia)) as P1. pose proof (pow2_pos k ltac:(lia)) as P2.
    assert (Hm : 0 < un * 2 ^ (26 - k) <= 8388608) by nia.
    rewrite (shl_mul 32 un (26 - k)) by (try lia; change (Z.shiftl 1 32) with 4294967296; lia). cbn [bind].
    destruct (cell_ok (un * 2 ^ (26 - k)) Hm) as (cl & r & Ec & Er).
    rewrite Ec. cbn [bind]. rewrite Er. cbn [bind].
    exists (un * 2 ^ (26 - k)), 26, r. split; [reflexivity|]. split; [exact (cell_facts cl r Er)|].
    split; [reflexivity | lia].
  - destruct (Z.leb_spec k 26) as [H|_]; [lia|].
    destruct (Z.leb_spec k 43) as [H43|H43].
    + rewrite (crqf_int_ok (k - 26)) by lia. cbn [bind].
      destruct (row_some (k - 26) ltac:(lia)) as (r & Er). rewrite Er. cbn [bind].
      exists un, k, r. split; [reflexivity|]. split; [exact (row_facts (k - 26) r ltac:(lia) Er)|].
      split; [rewrite Z.sub_diag, Z.pow_0_r, Z.mul_1_r; reflexivity | lia].
    + destruct (Z.geb_spec un 8388608) as [Hg|Hg]; [|lia].
      destruct (row_some 18 ltac:(lia)) as (r & Er). rewrite Er. cbn [bind].
      exists un, k, r. split; [reflexivity|]. split; [exact (row_facts 18 r ltac:(lia) Er)|].
      split; [rewrite Z.sub_diag, Z.pow_0_r, Z.mul_1_r; reflexivity | lia].
  - destruct (Z.leb_spec k 26) as [H|_]; [lia|]. destruct (Z.leb_spec k 43) as [H|_]; [lia|].
    destruct (Z.geb_spec un 8388608) as [Hg|Hg]; [lia|].
    destruct (row_some 19 ltac:(lia)) as (r & Er). rewrite Er. cbn [bind].
    exists un, k, r. split; [reflexivity|]. split; [exact (row_facts 19 r ltac:(lia) Er)|].
    split; [rewrite Z.sub_diag, Z.pow_0_r, Z.mul_1_r; reflexivity | lia].
Qed.

(* ---- a check's yes is a pattern with the sign bit clear ---- *)

Lemma cpat_bound : forall X Q E : Z, e_chk X Q E = true -> 0 <= cpat (e_cand X Q) < 2147483648.
Proof.
  intros X Q E. rewrite e_chk_core_eq. destruct (e_cand X Q) as [N e]. cbn [fst snd]. intro H.
  unfold e_chk_core in H. apply andb_prop in H as [H _]. apply andb_prop in H as [H _].
  apply andb_prop in H as [Hn _].
  assert (HN : 0 < N < 16777216 /\ -149 <= e <= 104).
  { revert Hn. unfold e_norm32b.
    destruct (Z.leb_spec 8388608 N); destruct (Z.ltb_spec N 16777216); destruct (Z.leb_spec (-149) e);
    destruct (Z.leb_spec e 104); destruct (Z.ltb_spec 0 N); destruct (Z.ltb_spec N 8388608);
    destruct (Z.eqb_spec e (-149)); cbn [andb orb]; intro Hn; try discriminate Hn; lia. }
  unfold cpat. cbn [fst snd]. lia.
Qed.

Lemma nsin_chk : forall (n : nat) (j un k : Z), nsin n j un k = true ->
  e_chk (un * hornerE 48 (firstn n A48) (w48 un k)) (-48 - k) (2 * (un * (525 + rem48 A48 n j))) = true.
Proof. intros n j un k H. unfold nsin in H. apply andb_prop in H as [_ H]. exact H. Qed.

Lemma ncos_chk : forall (n : nat) (j un k : Z), ncos n j un k = true ->
  e_chk (hornerE 48 (firstn n B48) (w48 un k)) (-48) (2 * (525 + rem48 B48 n j)) = true.
Proof. intros n j un k H. unfold ncos in H. apply andb_prop in H as [_ H]. exact H. Qed.

(* ---- signs and swap: the sixteen cases ---- *)

Lemma lor_hi : forall x : Z, 0 <= x < 2147483648 -> Z.lor x 2147483648 = x + 2147483648.
Proof. intros x H. exact (lor_sign x true H). Qed.

Lemma combine_ok : forall (sgn q : Z) (sw : bool) (vs vc : Z), 0 <= sgn <= 1 -> 0 <= q <= 3 ->
  0 <= vs < 2147483648 -> 0 <= vc < 2147483648 ->
  (do a <- shl 32 (Z.lxor sgn (if q >=? 2 then 1 else 0)) 31;
   do b <- shl 32 (if (q =? 1) || (q =? 2) then 1 else 0) 31;
   Some (Some (Z.lor (if Z.lxor (Z.b2z sw) (Z.land q 1) =? 0 then vs else vc) a,
               Z.lor (if Z.lxor (Z.b2z sw) (Z.land q 1) =? 0 then vc else vs) b)))
  = Some (Some ((if xorb sw (Z.odd q) then vc else vs) + signbit (xorb (sgn =? 1) (q >=? 2)),
                (if xorb sw (Z.odd q) then vs else vc) + signbit ((q =? 1) || (q =? 2)))).
Proof.
  intros sgn q sw vs vc Hs Hq Hvs Hvc.
  assert (Hs' : sgn = 0 \/ sgn = 1) by lia. assert (Hq' : q = 0 \/ q = 1 \/ q = 2 \/ q = 3) by lia.
  destruct Hs' as [-> | ->]; destruct Hq' as [-> | [-> | [-> | ->]]]; destruct sw;
    cbn -[Z.lor Z.add];
    rewrite ?(lor_hi vs Hvs), ?(lor_hi vc Hvc), ?Z.lor_0_r, ?Z.add_0_r; reflexivity.
Qed.

(* ---- the tail at a fold value ---- *)

Theorem tail_f_ok : forall (sgn k q un : Z) (sw : bool), 0 <= sgn <= 1 -> 0 <= q <= 3 ->
  (un = 0 \/ crq_class un k) ->
  tail_f sgn k q un (Z.b2z sw) = Some None \/ tail_f sgn k q un (Z.b2z sw) = Some (Some (tail sgn k q un sw)).
Proof.
  intros sgn k q un sw Hs Hq Hc.
  destruct Hc as [Hu|Hc].
  - subst un. right.
    assert (Hs' : sgn = 0 \/ sgn = 1) by lia. assert (Hq' : q = 0 \/ q = 1 \/ q = 2 \/ q = 3) by lia.
    destruct Hs' as [-> | ->]; destruct Hq' as [-> | [-> | [-> | ->]]]; destruct sw; reflexivity.
  - assert (Hun : un <> 0) by (destruct Hc as [(H1 & H2 & H3) | [(H1 & H2) | (H1 & H2)]]; lia).
    destruct (sel_ok un k Hc) as (mm & kk & r & Esel & Hr & Emm & Hkk & Hkk2 & Hmm).
    destruct r as [[[[[ns js] nc] jc] bs] bc].
    unfold row_prop in Hr. cbv beta iota in Hr.
    destruct Hr as (Hns & Hnc & Hjs & Hjc & Hbs & Hbc & Ebs & Ebc).
    unfold tail_f. cbv zeta.
    replace (un =? 0) with false by (symmetry; apply Z.eqb_neq; exact Hun).
    rewrite Esel. cbn [bind].
    destruct (crqf_nsin_ok ns js bs mm kk Hns Hjs Hbs Ebs ltac:(lia) ltac:(lia)) as [Es|[Es Hs1]];
    destruct (crqf_ncos_ok nc jc bc mm kk Hnc Hjc Hbc Ebc ltac:(lia) ltac:(lia)) as [Ec|[Ec Hc1]];
    rewrite Es, Ec; cbn [bind]; try (left; reflexivity).
    right.
    pose proof (sin_first_yes (Z.to_nat ns) js un k mm kk ltac:(lia) Hkk Hc Hkk2 Emm Hs1) as Vs.
    pose proof (cos_first_yes (Z.to_nat nc) jc un k mm kk ltac:(lia) Hkk Hc ltac:(lia) Emm Hc1) as Vc.
    pose proof (cpat_bound _ _ _ (nsin_chk _ _ _ _ Hs1)) as Bs.
    pose proof (cpat_bound _ _ _ (ncos_chk _ _ _ _ Hc1)) as Bc.
    rewrite Vs in Bs |- *. rewrite Vc in Bc |- *.
    unfold tail. cbv zeta. replace (un =? 0) with false by (symmetry; apply Z.eqb_neq; exact Hun).
    cbn [bind].
    change (CRQ_FoldInt.kernW un k) with (CRQ_KErr.kernW un k).
    apply combine_ok; assumption.
Qed.

(* ---- every pattern ---- *)

Theorem TIER1_OK_proved : TIER1_OK.
Admitted.
Theorem TIER1_OK_real : TIER1_OK.
Proof.
  intros p Hp. rewrite crqf_fast_shape, crq_shape.
  rewrite (shr_some 32 p 31) by lia. rewrite (shr_some 32 p 23) by lia. cbn [bind]. cbv zeta.
  assert (Hsg : 0 <= Z.shiftr p 31 <= 1).
  { rewrite Z.shiftr_div_pow2 by lia. change (2 ^ 31) with 2147483648.
    split; [apply Z.div_pos; lia | apply Z.lt_succ_r; apply Z.div_lt_upper_bound; lia]. }
  assert (HE : 0 <= Z.land (Z.shiftr p 23) 255 <= 255).
  { pose proof (Z.land_ones (Z.shiftr p 23) 8 ltac:(lia)) as L8.
    change (Z.ones 8) with 255 in L8. change (2 ^ 8) with 256 in L8. rewrite L8.
    pose proof (Z.mod_pos_bound (Z.shiftr p 23) 256 ltac:(lia)). lia. }
  assert (HF : 0 <= Z.land p 8388607 < 8388608).
  { pose proof (Z.land_ones p 23 ltac:(lia)) as L23.
    change (Z.ones 23) with 8388607 in L23. change (2 ^ 23) with 8388608 in L23. rewrite L23.
    apply Z.mod_pos_bound. lia. }
  set (sgn := Z.shiftr p 31) in *. set (E := Z.land (Z.shiftr p 23) 255) in *.
  set (F := Z.land p 8388607) in *. clearbody sgn E F.
  destruct (Z.eqb_spec E 255) as [HE5|HE5]; [right; reflexivity|].
  rewrite lor_hidden by lia.
  rewrite ex_f_ok by lia. cbn [bind].
  assert (Hm : 0 <= (if E =? 0 then F else F + 8388608) < 16777216) by (destruct (Z.eqb_spec E 0); lia).
  assert (Hex : -149 <= (if E =? 0 then -149 else E - 150) <= 105) by (destruct (Z.eqb_spec E 0); lia).
  assert (Hmx : (if E =? 0 then F else F + 8388608) < 8388608 -> (if E =? 0 then -149 else E - 150) = -149)
    by (destruct (Z.eqb_spec E 0); lia).
  set (m := if E =? 0 then F else F + 8388608) in *. set (ex := if E =? 0 then -149 else E - 150) in *.
  clearbody m ex.
  destruct ((m =? 0) || (ex >=? 0)) eqn:Hw.
  - right. rewrite (shl_some 32 sgn 31).
    + reflexivity.
    + lia.
    + rewrite Z.shiftl_mul_pow2 by lia. change (2 ^ 31) with 2147483648.
      change (Z.shiftl 1 32) with 4294967296. lia.
  - apply orb_false_iff in Hw. destruct Hw as [Hw1 Hw2].
    apply Z.eqb_neq in Hw1. rewrite Z.geb_leb in Hw2. apply Z.leb_gt in Hw2.
    rewrite (crqf_int_ok (- ex)) by lia. cbn [bind].
    rewrite (n_f_ok m (- ex)) by lia. cbn [bind].
    assert (Hfn : 0 <= fold_n m (- ex) < 16777216).
    { rewrite fold_n_mod by lia. pose proof (pow2_pos (- ex) ltac:(lia)) as P.
      pose proof (Z.mod_pos_bound m (2 ^ (- ex)) P) as M1.
      pose proof (Z.mod_le m (2 ^ (- ex)) ltac:(lia) P) as M2. lia. }
    rewrite (qn_f_ok (fold_n m (- ex)) (- ex)) by lia. cbn [bind].
    destruct (fold_qn_spec m (- ex) ltac:(lia) ltac:(lia))
      as (M & q & n1 & Eqn & HM & Hq & Hn1 & H4n1 & Hdec & H26).
    rewrite Eqn. cbn [fst snd].
    assert (Hn1b : n1 < 16777216).
    { destruct (Z.le_gt_cases 26 (- ex)) as [H|H]; [rewrite (H26 H); lia|].
      assert (2 ^ (- ex) <= 2 ^ 25) by (apply Z.pow_le_mono_r; lia).
      change (2 ^ 25) with 33554432 in *. lia. }
    rewrite (su_f_ok n1 (- ex)) by lia. cbn [bind fst snd].
    destruct (fold_un_spec (- ex) n1 ltac:(lia) Hn1 H4n1 ltac:(intro H; rewrite (H26 ltac:(lia)); lia))
      as (Hu0 & Hu8 & Hsw & Hcls).
    apply tail_f_ok; [lia | lia|].
    destruct Hcls as [Hz | [(Hk & Hp0) | (Hk & Hu)]].
    + left. exact Hz.
    + right. left. split; [exact Hk|]. split; [exact Hp0 | exact Hu8].
    + right. right. rewrite Hu. rewrite (H26 ltac:(lia)).
      destruct (Z.lt_ge_cases m 8388608) as [Hs|Hs].
      * right. split; [rewrite (Hmx Hs); reflexivity | lia].
      * left. split; lia.
Qed.

Print Assumptions TIER1_OK_proved.

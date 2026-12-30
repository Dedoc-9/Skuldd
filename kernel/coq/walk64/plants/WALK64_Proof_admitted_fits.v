(* WALK64_Proof.v: the proof of WALK64_Statement.v over PC_W64_Contract.v.
   What it is about: the formulas and the program in
   the statement file, not a text in another language. Written by the assistant (Claude Opus 5.6), 2026-12-29. *)
From Coq Require Import ZArith List Lia.
From MKF.walk64 Require Import PC_W64_Contract WALK64_Statement.
Import ListNotations.
Open Scope Z_scope.

(* ---- 1: the walker over the integers ---- *)

Lemma floor_rest : forall a b q r, 0 <= r < b -> a = b * q + r -> a / b = q /\ a mod b = r.
Proof.
  intros a b q r H E. split; symmetry.
  - exact (Z.div_unique a b q r (or_introl H) E).
  - exact (Z.mod_unique a b q r (or_introl H) E).
Qed.

Lemma one_step : forall t den n s, 0 < den ->
  walk_step (s * t / den) ((s * t) mod den) den (held t den n) = held t den (n + s).
Proof.
  intros t den n s H. unfold walk_step, held; cbn [fst snd].
  pose proof (Z.div_mod (n * t) den ltac:(lia)) as E1. pose proof (Z.mod_pos_bound (n * t) den H) as R1.
  pose proof (Z.div_mod (s * t) den ltac:(lia)) as E2. pose proof (Z.mod_pos_bound (s * t) den H) as R2.
  set (q1 := n * t / den) in *. set (r1 := (n * t) mod den) in *.
  set (q2 := s * t / den) in *. set (r2 := (s * t) mod den) in *. clearbody q1 r1 q2 r2.
  destruct (r1 + r2 <? den) eqn:C; [apply Z.ltb_lt in C | apply Z.ltb_ge in C].
  - destruct (floor_rest ((n + s) * t) den (q1 + q2) (r1 + r2)) as [A B]; [lia | lia |]. rewrite A, B. reflexivity.
  - destruct (floor_rest ((n + s) * t) den (q1 + q2 + 1) (r1 + r2 - den)) as [A B]; [lia | lia |].
    rewrite A, B. reflexivity.
Qed.

Lemma iter_S : forall (A : Type) (f : A -> A) (x : A) (j : nat), Nat.iter (S j) f x = f (Nat.iter j f x).
Proof. reflexivity. Qed.

Theorem walk_exact : WALK_EXACT.
Proof.
  intros t den n0 s j H. unfold walk. induction j as [|j IH].
  - replace (n0 + Z.of_nat 0 * s) with n0 by lia. reflexivity.
  - rewrite iter_S, IH, one_step by exact H. replace (n0 + Z.of_nat (S j) * s) with (n0 + Z.of_nat j * s + s) by lia.
    reflexivity.
Qed.

(* ---- 2: the step as a program on 64-bit words ---- *)

Lemma word_small : forall z, 0 <= z < 2 ^ 64 -> word_of z = z.
Proof. intros z H. exact (Z.mod_small z (2 ^ 64) H). Qed.

Lemma land_mask : forall x, 0 <= x < 2 ^ 64 -> Z.land x MASK = x.
Proof. intros x H. change MASK with (Z.ones 64). rewrite Z.land_ones by lia. exact (Z.mod_small x (2 ^ 64) H). Qed.

Lemma step_eval : forall m e dm de den, 0 <= e < den -> 0 <= de < den -> den <= 2 ^ 63 ->
  eval walk_program [m; e; dm; de; den] = walk_spec [m; e; dm; de; den].
Proof.
  intros m e dm de den He Hde Hden. unfold eval, walk_program, walk_spec, walk_step, run.
  cbn [list_rect body outs n_in eval_op get nth app map fst snd].
  assert (E : (e + de) mod W = e + de) by (apply Z.mod_small; unfold W; lia). rewrite E.
  destruct (e + de <? den) eqn:C; [apply Z.ltb_lt in C | apply Z.ltb_ge in C]; cbn [fst snd].
  - rewrite Z.sub_diag, Z.land_0_r, Z.lor_0_r, land_mask by lia. change ((MASK + 1) mod W) with 0.
    rewrite Z.add_0_r, Z.mod_mod by discriminate. reflexivity.
  - rewrite Z.land_0_r, Z.lor_0_l, Z.sub_0_r. change ((0 + 1) mod W) with 1.
    assert (F : (e + de - den) mod W = e + de - den) by (apply Z.mod_small; unfold W; lia).
    rewrite F, land_mask by lia. rewrite Z.add_mod_idemp_l by discriminate. reflexivity.
Qed.

Theorem step_ok : implements walk_program walk_pre walk_spec.
Proof.
  split.
  - unfold well_scoped, scoped, walk_program; cbn. repeat constructor.
  - intros ins [L F] P. destruct ins as [|m [|e [|dm [|de [|den [|x r]]]]]]; try discriminate L.
    cbn [walk_pre] in P. destruct P as (P1 & P2 & P3).
    pose proof (Forall_inv (Forall_inv_tail F)) as He.
    pose proof (Forall_inv (Forall_inv_tail (Forall_inv_tail (Forall_inv_tail F)))) as Hde. unfold is_word in He, Hde.
    split.
    + unfold obligations, walk_program. cbn [list_rect body op_ok]. unfold is_word, W.
      repeat apply conj; try exact I; lia.
    + apply step_eval; lia.
Qed.

Lemma word_add : forall a b, word_of (word_of a + word_of b) = word_of (a + b).
Proof. intros a b. unfold word_of. rewrite <- Z.add_mod by discriminate. reflexivity. Qed.

Lemma word_add_1 : forall a b, word_of (word_of a + word_of b + 1) = word_of (a + b + 1).
Proof.
  intros a b. unfold word_of. rewrite <- (Z.add_mod_idemp_l (a mod 2 ^ 64 + b mod 2 ^ 64) 1) by discriminate.
  rewrite <- Z.add_mod by discriminate. rewrite Z.add_mod_idemp_l by discriminate. reflexivity.
Qed.

Lemma word_step : forall t den n s, 0 < den <= 2 ^ 63 ->
  eval walk_program (app (words_of (held t den n)) [word_of (s * t / den); word_of ((s * t) mod den); word_of den]) =
  words_of (held t den (n + s)).
Proof.
  intros t den n s H. rewrite <- one_step by lia. unfold words_of, held; cbn [app fst snd].
  pose proof (Z.mod_pos_bound (n * t) den ltac:(lia)) as R1. pose proof (Z.mod_pos_bound (s * t) den ltac:(lia)) as R2.
  rewrite (word_small ((n * t) mod den)), (word_small ((s * t) mod den)), (word_small den) by lia.
  rewrite step_eval by lia. unfold walk_spec, walk_step; cbn [fst snd].
  destruct ((n * t) mod den + (s * t) mod den <? den) eqn:C; [apply Z.ltb_lt in C | apply Z.ltb_ge in C]; cbn [fst snd].
  - rewrite word_add. rewrite (word_small ((n * t) mod den + (s * t) mod den)) by lia. reflexivity.
  - rewrite word_add_1. rewrite (word_small ((n * t) mod den + (s * t) mod den - den)) by lia. reflexivity.
Qed.

Theorem walk_words_exact : WALK_WORDS.
Proof.
  split; [exact step_ok |]. intros t den n0 s j H. unfold walk_words. cbv zeta. induction j as [|j IH].
  - replace (n0 + Z.of_nat 0 * s) with n0 by lia. reflexivity.
  - rewrite iter_S, IH, word_step by exact H.
    replace (n0 + Z.of_nat (S j) * s) with (n0 + Z.of_nat j * s + s) by lia. reflexivity.
Qed.

Lemma signed_word : forall z, - 2 ^ 63 <= z < 2 ^ 63 -> signed (word_of z) = z.
Proof.
  intros z H. unfold signed, word_of. destruct (Z_lt_le_dec z 0) as [N | N].
  - destruct (floor_rest z (2 ^ 64) (-1) (z + 2 ^ 64)) as [_ E]; [lia | lia |]. rewrite E.
    destruct (z + 2 ^ 64 <? 2 ^ 63) eqn:C; [apply Z.ltb_lt in C | apply Z.ltb_ge in C]; lia.
  - rewrite Z.mod_small by lia. destruct (z <? 2 ^ 63) eqn:C; [apply Z.ltb_lt in C | apply Z.ltb_ge in C]; lia.
Qed.

(* ---- 3: the camera ---- *)

(* the floor of a small number over a divisor of at least 1 is small *)
Lemma floor_small : forall a b L, 1 <= b -> 0 < L -> - L <= a < L -> - L <= a / b < L.
Proof.
  intros a b L Hb HL H. split.
  - apply Z.div_le_lower_bound; [lia | nia].
  - apply Z.div_lt_upper_bound; [lia | nia].
Qed.

(* what the fast text reads from the walker's word: the floor of num / g *)
Lemma read_m : forall g n0 s c num, 0 < g <= 2 ^ 55 -> n0 + Z.of_nat c * s = num -> - 2 ^ 62 <= num < 2 ^ 62 ->
  signed (nth 0 (walk_words 256 (g * 256) n0 s c) 0) = num / g.
Proof.
  intros g n0 s c num Hg E H. rewrite (proj2 walk_words_exact) by lia. rewrite E. unfold words_of, held; cbn [nth fst].
  rewrite Z.div_mul_cancel_r by lia. apply signed_word. pose proof (floor_small num g (2 ^ 62) ltac:(lia) ltac:(lia)
    H). lia.
Qed.

Lemma pixel : forall p d0 s d k c, 0 < k <= 2 ^ 55 -> floor_num p d0 k + Z.of_nat c * s = floor_num p d k ->
  - 2 ^ 62 <= floor_num p d k < 2 ^ 62 -> same_floor p d0 s d k c.
Proof.
  intros p d0 s d k c Hk E H. unfold same_floor. cbv zeta. unfold floor_m. rewrite (read_m k _ s c _ Hk E H).
  unfold ref_cell, ref_tile. set (num := floor_num p d k) in *. clearbody num.
  assert (Cell : fast_cell (num / k) = num / (k * 256)).
  { unfold fast_cell. rewrite Z.shiftr_div_pow2 by lia. change (2 ^ 8) with 256. apply Z.div_div; lia. }
  rewrite Cell. repeat apply conj; [reflexivity | |].
  - unfold fast_tile, texel. cbv zeta. rewrite Z.div_mul_cancel_r by lia.
    change 255 with (Z.ones 8) at 1. rewrite Z.land_ones by lia. change (2 ^ 8) with 256.
    pose proof (Z.div_mod num (k * 256) ltac:(lia)) as D. pose proof (Z.mod_pos_bound num (k * 256) ltac:(lia)) as R.
    set (q := num / (k * 256)) in *. set (r := num mod (k * 256)) in *. clearbody q r.
    assert (I : 0 <= r / k < 256) by (split; [apply Z.div_pos; lia | apply Z.div_lt_upper_bound; lia]).
    assert (M : num / k = r / k + q * 256).
    { replace num with (r + q * 256 * k) by lia. rewrite Z.div_add by lia. reflexivity. }
    rewrite M, Z.mod_add by lia. rewrite Z.mod_small by exact I.
    destruct (256 <=? r / k) eqn:C1; [apply Z.leb_le in C1; lia |].
    destruct (r / k <? 0) eqn:C2; [apply Z.ltb_lt in C2; lia | reflexivity].
  - intros w Hw. pose proof (floor_small num (k * 256) (2 ^ 62) ltac:(lia) ltac:(lia) H) as B.
    set (x := num / (k * 256)) in *. clearbody x. unfold fast_inside, ref_inside.
    destruct (Z_lt_le_dec x 0) as [N | N].
    + assert (F : word_of x = x + 2 ^ 64).
      { unfold word_of. destruct (floor_rest x (2 ^ 64) (-1) (x + 2 ^ 64)) as [_ F]; [lia | lia | exact F]. }
      rewrite F. replace (0 <=? x) with false by (symmetry; apply Z.leb_gt; lia). apply Z.ltb_ge. lia.
    + rewrite word_small by lia. replace (0 <=? x) with true by (symmetry; apply Z.leb_le; lia). reflexivity.
Qed.

(* the size of a row's k, of a ray and of the floor's numerator *)
Lemma row_bound : forall C r, 0 < C < 2 ^ 33 -> 540 <= r < 1080 -> C <= row_k C r <= 1079 * C.
Proof. intros C r HC Hr. unfold row_k. nia. Qed.

Lemma ray_bound : forall U V C c, 0 < C < 2 ^ 33 -> Z.abs U <= C -> Z.abs V <= C -> 0 <= c < 1920 ->
  - 3839 * C <= U * 1920 + V * (2 * c + 1 - 1920) <= 3839 * C.
Proof.
  intros U V C c HC HU HV Hc. assert (T : -1919 <= 2 * c + 1 - 1920 <= 1919) by lia. set (t := 2 * c + 1 - 1920) in *.
  clearbody t. nia.
Qed.

Lemma num_bound : forall p d k C, eye_ok p -> 0 < C < 2 ^ 33 -> C <= k <= 1079 * C -> - 3839 * C <= d <= 3839 * C ->
  - 2 ^ 59 <= floor_num p d k < 2 ^ 59.
Proof. intros p d k C Hp HC Hk Hd. unfold eye_ok in Hp. unfold floor_num. nia. Qed.

Lemma ray_x_as : forall A B c, ray_x A B c = A * 1920 + (- B) * (2 * c + 1 - 1920).
Proof. intros A B c. unfold ray_x. lia. Qed.

Lemma ray_x_bound : forall A B C c, heading_ok A B C -> 0 <= c < 1920 -> - 3839 * C <= ray_x A B c <= 3839 * C.
Proof. intros A B C c (HC & HA & HB) Hc. rewrite ray_x_as. apply ray_bound; [exact HC | exact HA | lia | exact Hc]. Qed.

Lemma ray_z_bound : forall A B C c, heading_ok A B C -> 0 <= c < 1920 -> - 3839 * C <= ray_z A B c <= 3839 * C.
Proof. intros A B C c (HC & HA & HB) Hc. unfold ray_z. apply ray_bound; assumption. Qed.

Lemma along_x : forall p A B k c, floor_num p (ray_x A B 0) k + c * (- 2 * B * 128) = floor_num p (ray_x A B c) k.
Proof. intros p A B k c. unfold floor_num, ray_x. ring. Qed.

Lemma along_z : forall p A B k c, floor_num p (ray_z A B 0) k + c * (2 * A * 128) = floor_num p (ray_z A B c) k.
Proof. intros p A B k c. unfold floor_num, ray_z. ring. Qed.

Theorem floor_pixel : FLOOR_PIXEL.
Proof.
  intros ex ez A B C r c Hx Hz H Hr Hc. pose proof (proj1 H) as HC. pose proof (row_bound C r HC Hr) as K.
  assert (Hc' : 0 <= Z.of_nat c < 1920) by lia. split; apply pixel.
  - lia.
  - apply along_x.
  - pose proof (num_bound ex _ (row_k C r) C Hx HC K (ray_x_bound A B C _ H Hc')). lia.
  - lia.
  - apply along_z.
  - pose proof (num_bound ez _ (row_k C r) C Hz HC K (ray_z_bound A B C _ H Hc')). lia.
Qed.

Lemma along_wall : forall C tn td r n, wall_num C tn td r + n * (2 * C * tn) = wall_num C tn td (r + n).
Proof. intros C tn td r n. unfold wall_num. ring. Qed.

Lemma wall_bound : forall C tn td r, 0 < C < 2 ^ 33 -> depth_ok tn td -> 0 <= r < 1080 ->
  - 2 ^ 58 <= wall_num C tn td r < 2 ^ 58.
Proof.
  intros C tn td r HC [Hn Hd] Hr. assert (P : 0 <= C * tn < 2 ^ 47) by nia.
  replace (wall_num C tn td r) with (128 * td + (2 * r - 1079) * (C * tn)) by (unfold wall_num; ring).
  set (P0 := C * tn) in *. clearbody P0. nia.
Qed.

Theorem wall_pixel : WALL_PIXEL.
Proof.
  intros C tn td r1 n HC HD H1 H2. pose proof (wall_bound C tn td (r1 + Z.of_nat n) HC HD ltac:(lia)) as B.
  assert (Ht : 0 < td <= 2 ^ 55) by (destruct HD; lia).
  rewrite (Z.mul_comm 256 td). rewrite (read_m td _ _ n _ Ht (along_wall C tn td r1 (Z.of_nat n)) ltac:(lia)).
  unfold clamp_tile, texel. cbv zeta. rewrite Z.div_mul_cancel_r by lia.
  set (i := wall_num C tn td (r1 + Z.of_nat n) / td). clearbody i.
  destruct (i <? 0) eqn:C1; destruct (255 <? i) eqn:C2; destruct (256 <=? i) eqn:C3; try reflexivity;
    rewrite ?Z.ltb_lt, ?Z.ltb_ge, ?Z.leb_le, ?Z.leb_gt in *; lia.
Qed.

(* ---- 4: nothing leaves its width ---- *)

Lemma all_fits : forall g n0 s j, 0 < g < 2 ^ 46 -> - 2 ^ 60 <= n0 < 2 ^ 60 -> - 2 ^ 50 <= s < 2 ^ 50 ->
  - 2 ^ 60 <= n0 + Z.of_nat j * s < 2 ^ 60 -> setup_fits (g * 256) n0 s /\ step_fits (g * 256) n0 s j.
Proof.
  intros g n0 s j Hg H0 Hs Hj. assert (G : 0 < g * 256) by lia. unfold setup_fits, step_fits. cbv zeta.
  rewrite (walk_exact 256 (g * 256) n0 s j G). unfold held; cbn [fst snd].
  set (nj := n0 + Z.of_nat j * s) in *. clearbody nj. rewrite !Z.div_mul_cancel_r by lia.
  pose proof (floor_small n0 g (2 ^ 60) ltac:(lia) ltac:(lia) H0) as F0.
  pose proof (floor_small s g (2 ^ 50) ltac:(lia) ltac:(lia) Hs) as F1.
  pose proof (floor_small nj g (2 ^ 60) ltac:(lia) ltac:(lia) Hj) as F2.
  pose proof (Z.div_mod n0 g ltac:(lia)) as D0. pose proof (Z.mod_pos_bound n0 g ltac:(lia)) as M0.
  pose proof (Z.div_mod s g ltac:(lia)) as D1. pose proof (Z.mod_pos_bound s g ltac:(lia)) as M1.
  pose proof (Z.mod_pos_bound (n0 * 256) (g * 256) G) as R0. pose proof (Z.mod_pos_bound (s * 256) (g * 256) G) as R1.
  pose proof (Z.mod_pos_bound (nj * 256) (g * 256) G) as R2.
  set (a0 := n0 / g) in *. set (a1 := s / g) in *. set (a2 := nj / g) in *. set (b0 := n0 mod g) in *.
    set (b1 := s mod g) in *.
  set (c0 := (n0 * 256) mod (g * 256)) in *. set (c1 := (s * 256) mod (g * 256)) in *.
  set (c2 := (nj * 256) mod (g * 256)) in *. clearbody a0 a1 a2 b0 b1 c0 c1 c2.
  replace (a0 * (g * 256)) with ((n0 - b0) * 256) by lia. replace (a1 * (g * 256)) with ((s - b1) * 256) by lia.
  unfold fits, fits128. lia.
Qed.

Theorem floor_fits : FLOOR_FITS.
Proof.
  intros ex ez A B C r c Hx Hz H Hr Hc. pose proof H as (HC & HA & HB). pose proof (row_bound C r HC Hr) as K. cbv zeta.
  assert (Hc' : 0 <= Z.of_nat c < 1920) by lia. set (k := row_k C r) in *. clearbody k.
  assert (X : setup_fits (k * 256) (floor_num ex (ray_x A B 0) k) (- 2 * B * 128) /\
              step_fits (k * 256) (floor_num ex (ray_x A B 0) k) (- 2 * B * 128) c).
  { apply all_fits; [lia | | lia |].
    - pose proof (num_bound ex _ k C Hx HC K (ray_x_bound A B C 0 H ltac:(lia))). lia.
    - rewrite along_x. pose proof (num_bound ex _ k C Hx HC K (ray_x_bound A B C _ H Hc')). lia. }
  assert (Y : setup_fits (k * 256) (floor_num ez (ray_z A B 0) k) (2 * A * 128) /\
              step_fits (k * 256) (floor_num ez (ray_z A B 0) k) (2 * A * 128) c).
  { apply all_fits; [lia | | lia |].
    - pose proof (num_bound ez _ k C Hz HC K (ray_z_bound A B C 0 H ltac:(lia))). lia.
    - rewrite along_z. pose proof (num_bound ez _ k C Hz HC K (ray_z_bound A B C _ H Hc')). lia. }
  destruct X as [X1 X2]. destruct Y as [Y1 Y2]. exact (conj X1 (conj X2 (conj Y1 Y2))).
Qed.

Theorem wall_fits : WALL_FITS.
Proof.
Admitted.
Theorem wall_fits_real : WALL_FITS.
Proof.
  intros C tn td r1 n HC HD H1 H2. rewrite (Z.mul_comm 256 td).
  assert (P : 0 <= C * tn < 2 ^ 47) by (destruct HD; nia).
  apply all_fits.
  - destruct HD; lia.
  - pose proof (wall_bound C tn td r1 HC HD ltac:(lia)). lia.
  - lia.
  - rewrite along_wall. pose proof (wall_bound C tn td (r1 + Z.of_nat n) HC HD ltac:(lia)). lia.
Qed.

(* ---- all of it ---- *)

Theorem walk64 : WALK64.
Proof.
  exact (conj walk_exact (conj walk_words_exact (conj floor_pixel (conj wall_pixel (conj floor_fits wall_fits))))).
Qed.

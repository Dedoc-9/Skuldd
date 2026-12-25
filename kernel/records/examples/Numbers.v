(* Numbers.v: what the example files share. It names no function of the repository and holds no example. It says which
   numbers are binary32 numbers, and how an answer is read off when a statement puts it beside an exact value.

   The words are those of kernel/coq/f32/F32_Statement.v. format32 x: x is a binary32 number (without the upper limit).
   RN32 x: the binary32 number nearest to x, a tie going to the even one. RD32 x: the largest binary32 number not above
   x. RU32 x: the smallest one not below x. faithful32 f v: v is RD32 f or RU32 f, one of the two around f.
   bpow radix2 e is 2^e, and IZR n is the whole number n as a real number. *)
From Coq Require Import Reals ZArith Lia Lra.
From Flocq Require Import Core.
From MKF.f32 Require Import F32_Statement.
Open Scope R_scope.

(* 1. Which numbers are binary32 numbers: n * 2^e with n below 2^24 in size and e at least -149. *)
Lemma valid32 : Valid_exp fexp32.
Proof. apply FLT_exp_valid. reflexivity. Qed.
Lemma dy32 (n e : Z) : (Z.abs n < 2 ^ 24)%Z -> (-149 <= e)%Z -> format32 (IZR n * bpow radix2 e).
Proof. intros N E. apply generic_format_FLT. exists (Float radix2 n e); [reflexivity | exact N | exact E]. Qed.
Lemma is32 (x : R) (n e : Z) : x = IZR n * bpow radix2 e -> (Z.abs n < 2 ^ 24)%Z -> (-149 <= e)%Z -> format32 x.
Proof. intros X N E. rewrite X. apply dy32; assumption. Qed.
Lemma int32 (n : Z) : (Z.abs n < 2 ^ 24)%Z -> format32 (IZR n).
Proof. intro N. apply (is32 _ n 0); [simpl; ring | exact N | lia]. Qed.
Lemma half32 : format32 (/ 2).
Proof. apply (is32 _ 1 (-1)); [simpl; lra | lia | lia]. Qed.
Lemma opp32 (x : R) : format32 x -> format32 (- x).
Proof. apply generic_format_opp. Qed.
Lemma next32 (n e : Z) : (2 ^ 23 <= n < 2 ^ 24)%Z -> (-149 <= e)%Z -> format32 (IZR (n + 1) * bpow radix2 e).
Proof.
  intros N E. destruct (Z.eq_dec (n + 1) (2 ^ 24)) as [T | T]; [| apply dy32; lia].
  rewrite T. change (IZR (2 ^ 24)) with (bpow radix2 24). rewrite <- bpow_plus.
  apply (is32 _ 1 (24 + e)); [ring | lia | lia].
Qed.
(* The same for binary64: n below 2^53 in size and e at least -1074. *)
Lemma dy64 (n e : Z) : (Z.abs n < 2 ^ 53)%Z -> (-1074 <= e)%Z ->
  generic_format radix2 (FLT_exp (-1074) 53) (IZR n * bpow radix2 e).
Proof. intros N E. apply generic_format_FLT. exists (Float radix2 n e); [reflexivity | exact N | exact E]. Qed.
(* The largest binary32 number is (2^24 - 1) * 2^104; whole numbers below 2^24 are not above it. *)
Lemma small (n : Z) : (0 <= n < 2 ^ 24)%Z -> IZR n <= (bpow radix2 24 - 1) * bpow radix2 104.
Proof.
  intros [N0 N1]. apply Rle_trans with (1 * bpow radix2 104).
  - rewrite Rmult_1_l. apply Rle_trans with (bpow radix2 24); [rewrite <- (IZR_Zpower radix2 24) by lia; apply IZR_le |
    apply bpow_le; lia]. change (Zpower radix2 24) with (2 ^ 24)%Z. lia.
  - apply Rmult_le_compat_r; [apply bpow_ge_0 |]. simpl. lra.
Qed.
Lemma below_one : 0 < bpow radix2 (-149) < 1.
Proof. split; [apply bpow_gt_0 |]. change 1 with (bpow radix2 0). apply bpow_lt. lia. Qed.
Lemma pow_up (k : nat) : 2 ^ k = bpow radix2 (Z.of_nat k).
Proof. rewrite bpow_powerRZ, <- pow_powerRZ. reflexivity. Qed.
Lemma pow_down (k : nat) : / 2 ^ k = bpow radix2 (- Z.of_nat k).
Proof. rewrite bpow_opp, <- pow_up. reflexivity. Qed.

(* 2. One of two neighbours. If the exact value f is itself a binary32 number, a faithful rounding of f is f. *)
Lemma own (f v : R) : format32 f -> faithful32 f v -> v = f.
Proof. intros F [E | E]; rewrite E; apply round_generic; auto using valid32 with typeclass_instances. Qed.
Lemma of_format (f v : R) : faithful32 f v -> format32 v.
Proof. intros [E | E]; rewrite E; apply generic_format_round; auto using valid32 with typeclass_instances. Qed.
Lemma between (a b f v : R) : format32 a -> format32 b -> a <= f <= b -> faithful32 f v -> a <= v <= b.
Proof.
  intros A B [L U] [E | E]; rewrite E; split;
    first [apply round_ge_generic | apply round_le_generic]; auto using valid32 with typeclass_instances.
Qed.

(* No binary32 number lies strictly between n * 2^e and (n + 1) * 2^e, if n has 24 binary digits. *)
Lemma one_of (n e : Z) (v : R) : (2 ^ 23 <= n < 2 ^ 24)%Z -> (-149 <= e)%Z -> format32 v ->
  IZR n * bpow radix2 e <= v <= IZR (n + 1) * bpow radix2 e ->
  v = IZR n * bpow radix2 e \/ v = IZR (n + 1) * bpow radix2 e.
Proof.
  intros [N0 N1] E F [L [U | U]]; [left | right; exact U].
  pose proof (bpow_gt_0 radix2 e) as P.
  assert (M : mag radix2 v = (24 + e)%Z :> Z).
  { apply mag_unique. rewrite Rabs_pos_eq.
    - replace (24 + e - 1)%Z with (23 + e)%Z by lia. rewrite !bpow_plus. split.
      + apply Rle_trans with (2 := L). apply Rmult_le_compat_r; [left; exact P |].
        change (bpow radix2 23) with (IZR (2 ^ 23)). apply IZR_le. exact N0.
      + apply Rlt_le_trans with (1 := U). apply Rmult_le_compat_r; [left; exact P |].
        change (bpow radix2 24) with (IZR (2 ^ 24)). apply IZR_le. lia.
    - apply Rle_trans with (2 := L). apply Rmult_le_pos; [apply IZR_le; lia | left; exact P]. }
  unfold generic_format in F. set (m := Ztrunc (scaled_mantissa radix2 fexp32 v)) in F. clearbody m.
  change (v = IZR m * bpow radix2 (FLT_exp (-149) 24 (mag radix2 v))) in F. rewrite M in F.
  replace (FLT_exp (-149) 24 (24 + e)) with e in F by (unfold FLT_exp; lia).
  assert (A : (n <= m)%Z) by (apply le_IZR, (Rmult_le_reg_r (bpow radix2 e)); [exact P | rewrite <- F; exact L]).
  assert (B : (m < n + 1)%Z) by (apply lt_IZR, (Rmult_lt_reg_r (bpow radix2 e)); [exact P | rewrite <- F; exact U]).
  rewrite F. replace m with n by lia. reflexivity.
Qed.
(* The same with the two ends given as numbers. *)
Lemma either (a b : R) (n e : Z) (v : R) : a = IZR n * bpow radix2 e -> b = IZR (n + 1) * bpow radix2 e ->
  (2 ^ 23 <= n < 2 ^ 24)%Z -> (-149 <= e)%Z -> format32 v -> a <= v <= b -> v = a \/ v = b.
Proof. intros A B N E F I. rewrite A, B in *. exact (one_of n e v N E F I). Qed.
(* So a faithful rounding of f is one of the two, if f lies between them; first above 0, then below 0. *)
Lemma one_of_two (a b : R) (n e : Z) (f v : R) : a = IZR n * bpow radix2 e -> b = IZR (n + 1) * bpow radix2 e ->
  (2 ^ 23 <= n < 2 ^ 24)%Z -> (-149 <= e)%Z -> a <= f <= b -> faithful32 f v -> v = a \/ v = b.
Proof.
  intros A B N E I F. apply (either a b n e v A B N E (of_format f v F)).
  apply (between a b f v); [rewrite A; apply dy32; lia | rewrite B; apply next32; assumption | exact I | exact F].
Qed.
Lemma one_of_two_below (a b : R) (n e : Z) (f v : R) : a = IZR n * bpow radix2 e -> b = IZR (n + 1) * bpow radix2 e ->
  (- 2 ^ 24 <= n < - 2 ^ 23)%Z -> (-149 <= e)%Z -> a <= f <= b -> faithful32 f v -> v = a \/ v = b.
Proof.
  intros A B N E I F.
  assert (B' : - b = IZR (- n - 1) * bpow radix2 e).
  { rewrite B. replace (- n - 1)%Z with (- (n + 1))%Z by ring. rewrite opp_IZR. ring. }
  assert (A' : - a = IZR (- n - 1 + 1) * bpow radix2 e).
  { rewrite A. replace (- n - 1 + 1)%Z with (- n)%Z by ring. rewrite opp_IZR. ring. }
  assert (N' : (2 ^ 23 <= - n - 1 < 2 ^ 24)%Z) by lia.
  assert (V : a <= v <= b).
  { apply (between a b f v); [| | exact I | exact F].
    - rewrite <- (Ropp_involutive a), A'. apply opp32, next32; assumption.
    - rewrite <- (Ropp_involutive b), B'. apply opp32, dy32; lia. }
  destruct (either (- b) (- a) (- n - 1) e (- v) B' A' N' E (opp32 _ (of_format f v F))) as [K | K];
    [lra | right; lra | left; lra].
Qed.
(* Every binary32 number is a whole multiple of 2^-149, so near 0 the neighbours are n * 2^-149 and (n + 1) * 2^-149. *)
Lemma grid32 (v : R) : format32 v -> exists k : Z, v = IZR k * bpow radix2 (-149).
Proof.
  intro F. unfold generic_format in F. set (m := Ztrunc (scaled_mantissa radix2 fexp32 v)) in F. clearbody m.
  assert (E : (-149 <= cexp radix2 fexp32 v)%Z) by (unfold cexp, FLT_exp; lia).
  revert F E. generalize (cexp radix2 fexp32 v). intros e F E. exists (m * 2 ^ (e + 149))%Z.
  rewrite F. unfold F2R. simpl (Fnum _). simpl (Fexp _). rewrite mult_IZR.
  change (2 ^ (e + 149))%Z with (Zpower radix2 (e + 149)). rewrite IZR_Zpower by lia.
  rewrite Rmult_assoc, <- bpow_plus. f_equal. f_equal. lia.
Qed.
Lemma one_of_small (n : Z) (v : R) : format32 v ->
  IZR n * bpow radix2 (-149) <= v <= IZR (n + 1) * bpow radix2 (-149) ->
  v = IZR n * bpow radix2 (-149) \/ v = IZR (n + 1) * bpow radix2 (-149).
Proof.
  intros F [L U]. destruct (grid32 v F) as [k K]. pose proof (bpow_gt_0 radix2 (-149)) as P. rewrite K in L, U |- *.
  apply (Rmult_le_reg_r _ _ _ P) in L. apply (Rmult_le_reg_r _ _ _ P) in U. apply le_IZR in L, U.
  assert (C : k = n \/ k = (n + 1)%Z) by lia. destruct C as [C | C]; rewrite C; [left | right]; reflexivity.
Qed.
Lemma zero_or_smallest (v : R) : format32 v -> 0 <= v <= bpow radix2 (-149) -> v = 0 \/ v = bpow radix2 (-149).
Proof.
  intros F I. destruct (one_of_small 0 v F) as [K | K]; try (change (IZR (0 + 1)) with 1 in K);
    [change (IZR (0 + 1)) with 1; lra | left; rewrite K; ring | right; rewrite K; ring].
Qed.

(* 3. The nearest binary32 number. x lies between 2^(e-1) and 2^e, so its neighbours are whole multiples of 2^k. *)
Lemma rn32 (x : R) (e k n : Z) : bpow radix2 (e - 1) <= Rabs x < bpow radix2 e -> Z.max (e - 24) (-149) = k ->
  ZnearestE (x * bpow radix2 (- k)) = n -> RN32 x = IZR n * bpow radix2 k.
Proof.
  intros B K N. unfold round, scaled_mantissa, cexp. rewrite (mag_unique radix2 x e B).
  change (FLT_exp (-149) 24 e) with (Z.max (e - 24) (-149)). rewrite K, N. reflexivity.
Qed.
Lemma tie_down (n : Z) : Z.even n = true -> ZnearestE (IZR n + / 2) = n.
Proof.
  intro E. unfold Znearest. rewrite (Zfloor_imp n) by (rewrite plus_IZR; lra). rewrite Rcompare_Eq by lra.
  rewrite E. reflexivity.
Qed.
Lemma tie_up (n : Z) : Z.even n = false -> ZnearestE (IZR n + / 2) = (n + 1)%Z.
Proof.
  intro E. unfold Znearest. rewrite (Zfloor_imp n) by (rewrite plus_IZR; lra). rewrite Rcompare_Eq by lra.
  rewrite E. change (Zceil (IZR n + / 2) = (n + 1)%Z). apply Zceil_imp. replace (n + 1 - 1)%Z with n by ring.
  rewrite plus_IZR. lra.
Qed.
Lemma near (m e : Z) (v : R) : (2 ^ 23 <= m < 2 ^ 24)%Z -> (-149 <= e)%Z ->
  Rabs (v * bpow radix2 (- e) - IZR m) < / 2 -> 8388608 <= v * bpow radix2 (- e) -> RN32 v = IZR m * bpow radix2 e.
Proof.
  intros M E H L. assert (B : 0 < bpow radix2 e) by apply bpow_gt_0.
  assert (V : v = (v * bpow radix2 (- e)) * bpow radix2 e).
  { rewrite Rmult_assoc, <- bpow_plus. replace (- e + e)%Z with 0%Z by lia. simpl. ring. }
  assert (M1 : IZR m <= 16777215) by (apply IZR_le; lia). pose proof (Rabs_def2 _ _ H) as [H1 H2].
  apply (rn32 v (e + 24) e m); [| lia | apply Znearest_imp; exact H].
  rewrite Rabs_pos_eq by (rewrite V; apply Rmult_le_pos; lra). split.
  - replace (e + 24 - 1)%Z with (23 + e)%Z by lia. rewrite bpow_plus, V. apply Rmult_le_compat_r; [lra |].
    change (bpow radix2 23) with 8388608. lra.
  - replace (e + 24)%Z with (24 + e)%Z by lia. rewrite bpow_plus. rewrite V at 1. apply Rmult_lt_compat_r; [lra |].
    change (bpow radix2 24) with 16777216. lra.
Qed.
(* Four roundings that several files use. The inputs: 2^24 + 1, 2^24 + 3, the binary64 number nearest to 0.1, and
   2^-150, which lies halfway between 0 and the smallest binary32 number above 0. *)
Lemma round_tie : RN32 16777217 = 16777216.
Proof.
  rewrite (rn32 16777217 25 1 8388608); [simpl; lra | rewrite Rabs_pos_eq by lra; simpl; lra | reflexivity |].
  replace (16777217 * bpow radix2 (- (1))) with (IZR 8388608 + / 2) by (simpl; lra). apply tie_down. reflexivity.
Qed.
Lemma round_tie2 : RN32 16777219 = 16777220.
Proof.
  rewrite (rn32 16777219 25 1 8388610); [simpl; lra | rewrite Rabs_pos_eq by lra; simpl; lra | reflexivity |].
  replace (16777219 * bpow radix2 (- (1))) with (IZR 8388609 + / 2) by (simpl; lra).
  apply (tie_up 8388609). reflexivity.
Qed.
Lemma round_tenth : RN32 (7205759403792794 / 72057594037927936) = 13421773 / 134217728.
Proof.
  rewrite (rn32 _ (-3) (-27) 13421773); [simpl; lra | rewrite Rabs_pos_eq by lra; simpl; lra | reflexivity |].
  apply Znearest_imp. apply Rabs_lt. simpl. lra.
Qed.
Lemma round_halftiny : RN32 (bpow radix2 (-150)) = 0.
Proof.
  rewrite (rn32 _ (-149) (-149) 0); [apply Rmult_0_l | | reflexivity |].
  - rewrite Rabs_pos_eq by apply bpow_ge_0. split; [apply bpow_le; lia | apply bpow_lt; lia].
  - rewrite <- bpow_plus. replace (bpow radix2 (-150 + - -149)) with (IZR 0 + / 2) by (simpl; lra).
    apply tie_down. reflexivity.
Qed.

(* 4. Square roots. *)
Lemma sqrt4 : sqrt 4 = 2.
Proof. replace 4 with (2 * 2) by ring. apply sqrt_square. lra. Qed.
Lemma square_between (s a b c : R) : 0 <= s -> 0 <= b -> s * s = c -> a * a <= c <= b * b -> a <= s <= b.
Proof. intros S B E H. split; apply Rsqr_incr_0_var; unfold Rsqr; lra. Qed.
(* The square root of 2 lies between the binary32 numbers 3FB504F3 and 3FB504F4. *)
Lemma root2_is : 11863283 / 8388608 <= sqrt 2 <= 11863284 / 8388608.
Proof. apply square_between with 2; [apply sqrt_pos | lra | apply sqrt_sqrt; lra | lra]. Qed.
(* 1 / sqrt x scaled by c lies between two numbers when their squares times x lie around c^2. *)
Lemma root_between (x a b c : R) : 0 < x -> 0 < a -> 0 < b -> 0 < c -> a * a * x < c * c -> c * c < b * b * x ->
  a < / sqrt x * c < b.
Proof.
  intros X A B C H K. pose proof (sqrt_lt_R0 x X) as S. pose proof (sqrt_sqrt x (Rlt_le _ _ X)) as Q.
  assert (T : / sqrt x * c * sqrt x = c) by (field; lra). split.
  - apply Rmult_lt_reg_r with (sqrt x); [exact S |]. rewrite T. apply Rsqr_incrst_0; [| nra | lra]. unfold Rsqr.
    replace (a * sqrt x * (a * sqrt x)) with (a * a * (sqrt x * sqrt x)) by ring. rewrite Q. exact H.
  - apply Rmult_lt_reg_r with (sqrt x); [exact S |]. rewrite T. apply Rsqr_incrst_0; [| lra | nra]. unfold Rsqr.
    replace (b * sqrt x * (b * sqrt x)) with (b * b * (sqrt x * sqrt x)) by ring. rewrite Q. exact K.
Qed.
Lemma shift (a k e f : Z) : (0 <= k)%Z -> (f + k)%Z = e -> IZR a * bpow radix2 e = IZR (a * 2 ^ k) * bpow radix2 f.
Proof.
  intros K E. rewrite mult_IZR, <- E, bpow_plus. change (2 ^ k)%Z with (Zpower radix2 k). rewrite IZR_Zpower by exact K.
  ring.
Qed.
(* The binary32 number nearest to the square root of n * 2^(2e), read off comparisons of whole numbers. *)
Lemma nearest_root (n m e : Z) : (2 ^ 46 <= n < 2 ^ 48)%Z -> (-149 <= e)%Z -> (0 < m)%Z ->
  ((2 * m - 1) * (2 * m - 1) < 4 * n < (2 * m + 1) * (2 * m + 1))%Z ->
  RN32 (sqrt (IZR n * bpow radix2 (2 * e))) = IZR m * bpow radix2 e.
Proof.
  intros [N1 N2] E M0 [M1 M2].
  assert (P : 0 <= IZR n) by (apply IZR_le; lia).
  assert (S : sqrt (IZR n * bpow radix2 (2 * e)) = sqrt (IZR n) * bpow radix2 e).
  { rewrite sqrt_mult_alt by exact P. f_equal. replace (2 * e)%Z with (e + e)%Z by ring.
    rewrite bpow_plus. apply sqrt_square, bpow_ge_0. }
  assert (L : bpow radix2 23 <= sqrt (IZR n)).
  { rewrite <- (sqrt_square (bpow radix2 23)) by apply bpow_ge_0. apply sqrt_le_1_alt. rewrite <- bpow_plus.
    rewrite <- IZR_Zpower by lia. apply IZR_le. exact N1. }
  assert (U : sqrt (IZR n) < bpow radix2 24).
  { rewrite <- (sqrt_square (bpow radix2 24)) by apply bpow_ge_0. apply sqrt_lt_1_alt. split; [exact P |].
    rewrite <- bpow_plus. rewrite <- IZR_Zpower by lia. apply IZR_lt. exact N2. }
  assert (C : cexp radix2 fexp32 (sqrt (IZR n) * bpow radix2 e) = e).
  { unfold cexp. rewrite (mag_unique_pos radix2 _ (24 + e)).
    - unfold FLT_exp. lia.
    - replace (24 + e - 1)%Z with (23 + e)%Z by ring. rewrite !bpow_plus.
      split; [apply Rmult_le_compat_r | apply Rmult_lt_compat_r];
        [apply bpow_ge_0 | exact L | apply bpow_gt_0 | exact U]. }
  rewrite S. unfold round, scaled_mantissa. rewrite C, Rmult_assoc, <- bpow_plus, Zplus_opp_r, Rmult_1_r.
  rewrite (Znearest_imp _ _ m); [reflexivity |].
  pose proof (sqrt_sqrt (IZR n) P) as Q. pose proof (sqrt_pos (IZR n)) as Z.
  apply IZR_lt in M0, M1, M2.
  rewrite ?mult_IZR, ?plus_IZR, ?minus_IZR, ?mult_IZR in M1. rewrite ?mult_IZR, ?plus_IZR, ?mult_IZR in M2.
  apply Rabs_def1; nra.
Qed.
(* 1 / sqrt x at 2^-149, the smallest binary32 number above 0; sqrt x and 1 / sqrt x at the largest one; two lengths. *)
Lemma rtiny_is : 26713738449095369949184 <= / sqrt (bpow radix2 (-149)) <= 26713740700895183634432.
Proof.
  pose proof (bpow_gt_0 radix2 (-149)) as P. pose proof (sqrt_lt_R0 _ P) as Q.
  apply square_between with (bpow radix2 149); [left; apply Rinv_0_lt_compat; exact Q | lra | |].
  - rewrite <- Rinv_mult, sqrt_sqrt by lra. rewrite <- bpow_opp. reflexivity.
  - simpl. lra.
Qed.
Lemma root_max_is : 18446742974197923840 <= sqrt 340282346638528859811704183484516925440 <=
  18446744073709551616.
Proof.
  apply square_between with 340282346638528859811704183484516925440;
    [apply sqrt_pos | lra | apply sqrt_sqrt; lra | lra].
Qed.
Lemma inv_max_is : / 18446744073709551616 <= / sqrt 340282346638528859811704183484516925440 <=
  8388609 / 154742504910672534362390528.
Proof.
  assert (P : 0 < 340282346638528859811704183484516925440) by lra. pose proof (sqrt_lt_R0 _ P) as Q.
  apply square_between with (/ 340282346638528859811704183484516925440);
    [left; apply Rinv_0_lt_compat; exact Q | lra | | lra].
  rewrite <- Rinv_mult, sqrt_sqrt by lra. reflexivity.
Qed.
Lemma hypot_345 : sqrt (3 * 3 + 4 * 4) = 5.
Proof. replace (3 * 3 + 4 * 4) with (5 * 5) by ring. apply sqrt_square. lra. Qed.
Lemma hypot_zero (m : R) : 0 <= m -> sqrt (m * m + 0 * 0) = m.
Proof. intro M. replace (m * m + 0 * 0) with (m * m) by ring. apply sqrt_square. exact M. Qed.

(* 5. e^x and the natural logarithm ln. *)
Lemma ln_mono (x y : R) : 0 < x -> x <= y -> ln x <= ln y.
Proof. intros P [L | E]; [left; apply ln_increasing; assumption | rewrite E; apply Rle_refl]. Qed.
Lemma ln_two_pow (n : Z) : (0 <= n)%Z -> ln (bpow radix2 n) = IZR n * ln 2.
Proof.
  intro N. rewrite <- (Z2Nat.id n N), bpow_powerRZ, <- INR_IZR_INZ, <- pow_powerRZ. apply (ln_pow 2). lra.
Qed.
(* e^(-x) for x in 0..1 lies between two neighbouring partial sums of its alternating series. *)
Lemma exp_neg (x : R) (N : nat) : 0 <= x <= 1 ->
  sum_f_R0 (tg_alt (fun i => x ^ i / INR (fact i))) (S (2 * N)) <= exp (- x) <=
  sum_f_R0 (tg_alt (fun i => x ^ i / INR (fact i))) (2 * N).
Proof.
  intros [X0 X1]. apply alternated_series_ineq.
  - intro n. cbv beta. rewrite fact_simpl, mult_INR. change (x ^ S n) with (x * x ^ n).
    assert (P : 0 <= x ^ n * / INR (fact n)).
    { apply Rmult_le_pos; [apply pow_le; exact X0 | left; apply Rinv_0_lt_compat; apply INR_fact_lt_0]. }
    assert (Q : 0 < INR (S n)) by (apply lt_0_INR; lia).
    assert (O : 1 <= INR (S n)) by (change 1 with (INR 1); apply le_INR; lia).
    assert (T : x * / INR (S n) <= 1).
    { apply Rmult_le_reg_r with (INR (S n)); [exact Q |]. rewrite Rmult_assoc, Rinv_l by lra. lra. }
    unfold Rdiv. rewrite Rinv_mult.
    replace (x * x ^ n * (/ INR (S n) * / INR (fact n))) with (x * / INR (S n) * (x ^ n * / INR (fact n))) by ring.
    apply Rle_trans with (1 * (x ^ n * / INR (fact n))); [apply Rmult_le_compat_r; assumption |].
    rewrite Rmult_1_l. apply Rle_refl.
  - apply cv_speed_pow_fact.
  - intros eps E. destruct (E1_cvg (- x) eps E) as [M H]. exists M. intros n L. specialize (H n L).
    cbv beta. replace (sum_f_R0 (tg_alt (fun i => x ^ i / INR (fact i))) n) with (E1 (- x) n); [exact H |].
    unfold E1. apply sum_eq. intros i _. unfold tg_alt. replace (- x) with (-1 * x) by ring.
    rewrite Rpow_mult_distr. unfold Rdiv. ring.
Qed.
Lemma fS (n : nat) (z : Z) : INR (fact n) = IZR z -> INR (fact (S n)) = IZR (Z.of_nat (S n) * z).
Proof. intro H. rewrite fact_simpl, mult_INR, H, (INR_IZR_INZ (S n)), <- mult_IZR. reflexivity. Qed.
Lemma factorials : (INR (fact 0) = 1 /\ INR (fact 1) = 1 /\ INR (fact 2) = 2 /\ INR (fact 3) = 6 /\
    INR (fact 4) = 24 /\ INR (fact 5) = 120) /\ INR (fact 6) = 720 /\ INR (fact 7) = 5040 /\ INR (fact 8) = 40320 /\
  INR (fact 9) = 362880 /\ INR (fact 10) = 3628800 /\ INR (fact 11) = 39916800 /\ INR (fact 12) = 479001600.
Proof.
  pose proof (eq_refl : INR (fact 0) = IZR 1) as H0. pose proof (fS _ _ H0) as H1. pose proof (fS _ _ H1) as H2.
  pose proof (fS _ _ H2) as H3. pose proof (fS _ _ H3) as H4. pose proof (fS _ _ H4) as H5.
  pose proof (fS _ _ H5) as H6. pose proof (fS _ _ H6) as H7. pose proof (fS _ _ H7) as H8.
  pose proof (fS _ _ H8) as H9. pose proof (fS _ _ H9) as H10. pose proof (fS _ _ H10) as H11.
  pose proof (fS _ _ H11) as H12.
  exact (conj (conj H0 (conj H1 (conj H2 (conj H3 (conj H4 H5)))))
    (conj H6 (conj H7 (conj H8 (conj H9 (conj H10 (conj H11 H12))))))).
Qed.
(* The number e lies between the binary32 numbers 402DF854 and 402DF855. *)
Lemma e_is : 11401300 / 4194304 <= exp 1 <= 11401301 / 4194304.
Proof.
  destruct (exp_neg 1 5) as [L _]; [lra |]. destruct (exp_neg 1 6) as [_ U]; [lra |].
  cbv beta iota zeta delta [sum_f_R0 tg_alt Nat.mul Nat.add] in L, U.
  destruct factorials as [[F0 [F1 [F2 [F3 [F4 F5]]]]] [F6 [F7 [F8 [F9 [F10 [F11 F12]]]]]]].
  rewrite F0, F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11 in L.
  rewrite F0, F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11, F12 in U.
  assert (A : 3678794390 / 10000000000 <= exp (- (1))) by lra.
  assert (B : exp (- (1)) <= 3678794414 / 10000000000) by lra. clear L U.
  rewrite exp_Ropp in A, B. pose proof (exp_pos 1) as P. revert A B P. generalize (exp 1). intros y A B P.
  assert (I : / y * y = 1) by (apply Rinv_l; lra).
  assert (A' : 3678794390 / 10000000000 * y <= 1) by (rewrite <- I; apply Rmult_le_compat_r; lra).
  assert (B' : 1 <= 3678794414 / 10000000000 * y) by (rewrite <- I at 1; apply Rmult_le_compat_r; lra).
  lra.
Qed.
(* ln 2 = 0.69314718055... *)
Lemma ln2_low : 693147180 / 1000000000 <= ln 2.
Proof.
  destruct (exp_neg (693147180 / 1000000000) 5) as [L _]; [lra |].
  cbv beta iota zeta delta [sum_f_R0 tg_alt Nat.mul Nat.add] in L.
  destruct factorials as [[F0 [F1 [F2 [F3 [F4 F5]]]]] [F6 [F7 [F8 [F9 [F10 [F11 F12]]]]]]].
  rewrite F0, F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11 in L.
  assert (H : / 2 <= exp (- (693147180 / 1000000000))) by (apply Rle_trans with (2 := L); lra).
  rewrite exp_Ropp in H. rewrite <- (ln_exp (693147180 / 1000000000)). apply ln_mono; [apply exp_pos |].
  rewrite <- (Rinv_inv 2), <- (Rinv_inv (exp (693147180 / 1000000000))). apply Rinv_le_contravar; [lra | exact H].
Qed.
Lemma ln2_high : ln 2 <= 693147181 / 1000000000.
Proof.
  destruct (exp_neg (693147181 / 1000000000) 6) as [_ U]; [lra |].
  cbv beta iota zeta delta [sum_f_R0 tg_alt Nat.mul Nat.add] in U.
  destruct factorials as [[F0 [F1 [F2 [F3 [F4 F5]]]]] [F6 [F7 [F8 [F9 [F10 [F11 F12]]]]]]].
  rewrite F0, F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11, F12 in U.
  assert (H : exp (- (693147181 / 1000000000)) <= / 2) by (apply Rle_trans with (1 := U); lra).
  pose proof (exp_pos (693147181 / 1000000000)) as P. rewrite exp_Ropp in H.
  rewrite <- (ln_exp (693147181 / 1000000000)). apply ln_mono; [lra |].
  rewrite <- (Rinv_inv 2), <- (Rinv_inv (exp (693147181 / 1000000000))).
  apply Rinv_le_contravar; [apply Rinv_0_lt_compat; exact P | exact H].
Qed.
(* e^(-1000) lies between 0 and the smallest binary32 number above it. *)
Lemma e_m1000_is : 0 <= exp (-1000) <= bpow radix2 (-149).
Proof.
  split; [left; apply exp_pos |]. rewrite <- (exp_ln (bpow radix2 (-149))) by apply bpow_gt_0. apply exp_le.
  change (-149)%Z with (- (149))%Z. rewrite bpow_opp, ln_Rinv by apply bpow_gt_0.
  rewrite (ln_two_pow 149) by lia. pose proof ln2_high. lra.
Qed.

(* 6. Sine and cosine of whole numbers of turns. *)
Lemma sin_whole (n : Z) : sin (IZR n * PI) = 0.
Proof. apply sin_eq_0_1. exists n. reflexivity. Qed.
Lemma sin_two (n : Z) : sin (2 * (IZR n * PI)) = 0.
Proof. rewrite sin_2a, sin_whole. ring. Qed.
Lemma cos_two (n : Z) : cos (2 * (IZR n * PI)) = 1.
Proof. rewrite cos_2a_sin, sin_whole. ring. Qed.

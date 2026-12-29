(* SFA_Round.v: rounding a whole number once, to nearest with ties to even, and why a number with a lost-bit mark rounds
   as the exact one does. Ruling ZS-7 (a) of 2026-12-23. Scratch, private. Written by the lead (Claude Opus 5.6). *)
From Coq Require Import ZArith List Bool Lia.
From MKF.sf64 Require Import SFW_Model.
From MKF.sf64 Require Import SFA_Pairs.
Open Scope Z_scope.

(* x / 2^p rounded to nearest, a tie to even *)
Definition ne (x p : Z) : Z :=
  let q := x / 2 ^ p in let r := x mod 2 ^ p in
  if (2 ^ p <? 2 * r) || ((2 * r =? 2 ^ p) && Z.odd q) then q + 1 else q.

(* what makes a whole number m the rounding of x: x lies between the two midpoints, and on one only if m is even *)
Definition near (x p m : Z) : Prop :=
  (2 * m - 1) * 2 ^ p <= 2 * x <= (2 * m + 1) * 2 ^ p
  /\ (2 * x = (2 * m - 1) * 2 ^ p \/ 2 * x = (2 * m + 1) * 2 ^ p -> Z.even m = true).

Lemma ne_near (x p : Z) : 0 <= p -> near x p (ne x p).
Proof.
  intro Hp. pose proof (pow_pos p Hp) as P. unfold ne, near.
  pose proof (Z.div_mod x (2 ^ p) ltac:(lia)) as D. pose proof (Z.mod_pos_bound x (2 ^ p) P) as R.
  set (q := x / 2 ^ p) in *. set (r := x mod 2 ^ p) in *. set (u := 2 ^ p) in *.
  destruct (Z.ltb_spec u (2 * r)) as [A | A]; cbn [orb].
  - split; [nia |]. intros [E | E]; exfalso; nia.
  - destruct (Z.eqb_spec (2 * r) u) as [C | C]; cbn [andb].
    + destruct (Z.odd q) eqn:O.
      * split; [nia |]. intros _. rewrite Z.even_add. rewrite <- Z.negb_odd, O. reflexivity.
      * split; [nia |]. intros _. rewrite <- Z.negb_odd, O. reflexivity.
    + split; [nia |]. intros [E | E]; exfalso; nia.
Qed.

Lemma near_one (x p m n : Z) : 0 <= p -> near x p m -> near x p n -> m = n.
Proof.
  intros Hp [A Ae] [C Ce]. pose proof (pow_pos p Hp) as P. set (u := 2 ^ p) in *.
  destruct (Z.lt_trichotomy m n) as [L | [E | L]]; [exfalso | exact E | exfalso].
  - assert (E : n = m + 1) by nia. subst n.
    assert (T : 2 * x = (2 * m + 1) * u) by nia.
    assert (E1 : Z.even m = true) by (apply Ae; right; exact T).
    assert (E2 : Z.even (m + 1) = true) by (apply Ce; left; rewrite T; ring).
    rewrite Z.even_add, E1 in E2. discriminate E2.
  - assert (E : m = n + 1) by nia. subst m.
    assert (T : 2 * x = (2 * n + 1) * u) by nia.
    assert (E1 : Z.even n = true) by (apply Ce; right; exact T).
    assert (E2 : Z.even (n + 1) = true) by (apply Ae; left; rewrite T; ring).
    rewrite Z.even_add, E1 in E2. discriminate E2.
Qed.

Lemma ne_is (x p m : Z) : 0 <= p -> near x p m -> ne x p = m.
Proof. intros Hp H. apply (near_one x p); [exact Hp | apply ne_near; exact Hp | exact H]. Qed.

Lemma ne_0 (x : Z) : ne x 0 = x.
Proof.
  apply ne_is; [lia |]. unfold near. rewrite Z.pow_0_r. split; [lia |]. intros [E | E]; exfalso; lia.
Qed.

Lemma ne_scale (x p j : Z) : 0 <= p -> 0 <= j -> ne (x * 2 ^ j) (p + j) = ne x p.
Proof.
  intros Hp Hj. apply ne_is; [lia |]. destruct (ne_near x p Hp) as [A C]. pose proof (pow_pos j Hj) as J.
  unfold near. rewrite Z.pow_add_r by assumption. set (m := ne x p) in *. set (u := 2 ^ p) in *. set (v := 2 ^ j) in *.
  split; [nia |]. intro E. apply C. destruct E as [E | E]; [left | right]; nia.
Qed.

Lemma ne_bounds (x p a b : Z) : 0 <= p -> a * 2 ^ p <= x <= b * 2 ^ p -> a <= ne x p <= b.
Proof.
  intros Hp H. destruct (ne_near x p Hp) as [A _]. pose proof (pow_pos p Hp) as P.
  set (m := ne x p) in *. set (u := 2 ^ p) in *. split; nia.
Qed.

(* ---- a number that sits as the exact one does ---- *)

(* v, in units of 2^x, stands to every multiple of 2^g as the exact number e stands to that multiple *)
Definition sits (g e v x : Z) : Prop :=
  forall c, (e < (c * 2 ^ g) * 2 ^ x <-> v < c * 2 ^ g) /\ (e = (c * 2 ^ g) * 2 ^ x <-> v = c * 2 ^ g).

Lemma sits_exact (g v x : Z) : 0 <= x -> sits g (v * 2 ^ x) v x.
Proof. intros Hx c. pose proof (pow_pos x Hx). split; split; intro K; nia. Qed.

Lemma sits_up (g h e v x : Z) : 0 <= g <= h -> sits g e v x -> sits h e v x.
Proof.
  intros Hg H c. specialize (H (c * 2 ^ (h - g))).
  replace (c * 2 ^ (h - g) * 2 ^ g) with (c * 2 ^ h) in H by (rewrite (pow_split g h) by lia; ring). exact H.
Qed.

Lemma sits_double (g e v x : Z) : 0 <= g -> 1 <= x -> sits g e v x -> sits (g + 1) e (2 * v) (x - 1).
Proof.
  intros Hg Hx H c. destruct (H c) as [H1 H2].
  assert (E : c * 2 ^ (g + 1) = 2 * (c * 2 ^ g)) by (rewrite Z.pow_add_r by lia; ring).
  assert (F : 2 ^ x = 2 * 2 ^ (x - 1)) by (rewrite (pow_split 1 x) by lia; ring).
  rewrite E. replace (2 * (c * 2 ^ g) * 2 ^ (x - 1)) with (c * 2 ^ g * 2 ^ x) by (rewrite F; ring).
  split; split; intro K; [apply H1 in K | apply H1 | apply H2 in K | apply H2]; lia.
Qed.

(* the shift that marks lost bits *)
Lemma sits_jam (a n x : Z) : 0 <= a -> 0 <= n -> 0 <= x -> sits 1 (a * 2 ^ x) (jam a n) (x + n).
Proof.
  intros Ha Hn Hx c. change (2 ^ 1) with 2. rewrite Z.pow_add_r by assumption.
  pose proof (pow_pos n Hn) as P. pose proof (pow_pos x Hx) as X. unfold jam. rewrite mark_eq.
  pose proof (Z.div_mod a (2 ^ n) ltac:(lia)) as D. pose proof (Z.mod_pos_bound a (2 ^ n) P) as R.
  set (q := a / 2 ^ n) in *. set (r := a mod 2 ^ n) in *. set (u := 2 ^ n) in *. set (t := 2 ^ x) in *.
  replace (c * 2 * (t * u)) with (u * (c * 2) * t) by ring.
  assert (S1 : a * t < u * (c * 2) * t <-> a < u * (c * 2)) by (split; intro K; nia).
  assert (S2 : a * t = u * (c * 2) * t <-> a = u * (c * 2)) by (split; intro K; nia).
  rewrite S1, S2. clear S1 S2.
  pose proof (Z.div_mod q 2 ltac:(lia)) as D2. pose proof (Z.mod_pos_bound q 2 ltac:(lia)) as R2.
  destruct (Z.eqb_spec r 0) as [E | E]; cbn [negb].
  - split; split; intro K; nia.
  - split; split; intro K.
    + assert (q < c * 2) by nia. lia.
    + assert (q < c * 2) by lia. nia.
    + exfalso. assert (q = c * 2) by nia. nia.
    + exfalso. lia.
Qed.

(* rounding two bits or more above the marks: the exact number and the one that sits as it does round alike *)
Lemma ne_sits (g e v x p : Z) : 0 <= g < p -> 0 <= x -> sits g e v x -> ne e (x + p) = ne v p.
Proof.
  intros Hg Hx H. apply ne_is; [lia |]. destruct (ne_near v p ltac:(lia)) as [A C]. set (m := ne v p) in *.
  assert (S : 2 ^ p = 2 * (2 ^ (p - 1 - g) * 2 ^ g)).
  { rewrite <- Z.pow_add_r by lia. rewrite <- Z.pow_succ_r by lia. f_equal. lia. }
  set (k := 2 ^ (p - 1 - g)) in *. set (G := 2 ^ g) in *.
  destruct (H ((2 * m - 1) * k)) as [L1 L2]. destruct (H ((2 * m + 1) * k)) as [U1 U2]. fold G in L1, L2, U1, U2.
  unfold near. rewrite Z.pow_add_r, S by lia. rewrite S in A, C. set (X := 2 ^ x) in *.
  assert (W1 : ~ v < (2 * m - 1) * k * G) by lia. rewrite <- L1 in W1.
  assert (W2 : v <= (2 * m + 1) * k * G) by lia.
  assert (W3 : e <= (2 * m + 1) * k * G * X).
  { destruct (Z_lt_le_dec v ((2 * m + 1) * k * G)) as [Q | Q]; [apply U1 in Q; lia |].
    assert (V : v = (2 * m + 1) * k * G) by lia. apply U2 in V. lia. }
  split; [split; nia |]. intros [E | E]; apply C.
  - left. assert (V : e = (2 * m - 1) * k * G * X) by nia. apply L2 in V. rewrite V. ring.
  - right. assert (V : e = (2 * m + 1) * k * G * X) by nia. apply U2 in V. rewrite V. ring.
Qed.

(* what the last three bits do in the text: t / 4, and one more if the round bit and a bit beside it are set *)
Lemma inc_bits (t : Z) : Z.land (Z.shiftr t 1) (Z.land (Z.lor t (Z.shiftr t 2)) 1)
  = b2z (Z.testbit t 1 && (Z.testbit t 0 || Z.testbit t 2)).
Proof.
  assert (L : forall y, Z.land y 1 = b2z (Z.testbit y 0)).
  { intro y. change 1 with (Z.ones 1). rewrite Z.land_ones by lia. change (2 ^ 1) with 2.
    rewrite Zmod_odd, Z.bit0_odd. destruct (Z.odd y); reflexivity. }
  rewrite Z.land_assoc, L, Z.land_spec, Z.lor_spec, !Z.shiftr_spec by lia. reflexivity.
Qed.

Lemma ne_two (t : Z) : 0 <= t ->
  ne t 2 = t / 4 + b2z (Z.testbit t 1 && (Z.testbit t 0 || Z.testbit t 2)).
Proof.
  intro Ht. pose proof (Z.div_mod t 4 ltac:(lia)) as D. pose proof (Z.mod_pos_bound t 4 ltac:(lia)) as R.
  unfold ne. change (2 ^ 2) with 4. set (q := t / 4) in *.
  assert (B2 : Z.testbit t 2 = Z.odd q).
  { rewrite <- Z.bit0_odd. unfold q. change 4 with (2 ^ 2). rewrite <- Z.shiftr_div_pow2, Z.shiftr_spec by lia.
    reflexivity. }
  assert (B1 : Z.testbit t 1 = Z.testbit (t mod 4) 1).
  { change 4 with (2 ^ 2). rewrite Z.mod_pow2_bits_low by lia. reflexivity. }
  assert (B0 : Z.testbit t 0 = Z.testbit (t mod 4) 0).
  { change 4 with (2 ^ 2). rewrite Z.mod_pow2_bits_low by lia. reflexivity. }
  rewrite B0, B1, B2.
  assert (C : t mod 4 = 0 \/ t mod 4 = 1 \/ t mod 4 = 2 \/ t mod 4 = 3) by lia.
  destruct C as [-> | [-> | [-> | ->]]]; cbn; destruct (Z.odd q); cbn; lia.
Qed.

(* ---- the pattern of a rounded magnitude ---- *)

(* s counts units of the smallest number of a format with fb fraction bits. enc_mag is the pattern of s rounded, without
   its sign: the field in steps of 2^fb, and the leading bit adds one to it. *)
Definition kept (fb s : Z) : Z := Z.max 0 (Z.log2 s - fb).
Definition enc_mag (fb s : Z) : Z := kept fb s * 2 ^ fb + ne s (kept fb s).

Lemma kept_big (fb s k : Z) : 0 <= fb -> 0 <= k -> 2 ^ (fb + k) <= s < 2 ^ (fb + k + 1) -> kept fb s = k.
Proof.
  intros Hf Hk H. unfold kept. rewrite (Z.log2_unique s (fb + k)); [lia | lia |].
  replace (Z.succ (fb + k)) with (fb + k + 1) by lia. exact H.
Qed.

Lemma kept_small (fb s : Z) : 0 <= fb -> 0 <= s < 2 ^ (fb + 1) -> kept fb s = 0.
Proof.
  intros Hf H. unfold kept. destruct (Z.eq_dec s 0) as [-> | N]; [cbn; lia |].
  assert (Z.log2 s < fb + 1) by (apply Z.log2_lt_pow2; lia). lia.
Qed.

(* the size of the rounded number: below the first normal it is s, above it has fb + 1 bits or is the next power *)
Lemma ne_kept (fb s : Z) : 0 <= fb -> 0 < s -> 0 < kept fb s -> 2 ^ fb <= ne s (kept fb s) <= 2 ^ (fb + 1).
Proof.
  intros Hf Hs Hk. assert (K : kept fb s = Z.log2 s - fb) by (unfold kept in *; lia).
  destruct (Z.log2_spec s Hs) as [A C]. rewrite K in *. apply ne_bounds; [lia |]. rewrite <- !Z.pow_add_r by lia.
  replace (fb + (Z.log2 s - fb)) with (Z.log2 s) by lia.
  replace (fb + 1 + (Z.log2 s - fb)) with (Z.succ (Z.log2 s)) by lia. lia.
Qed.

(* ---- moving a number that sits as the exact one does ---- *)

Lemma sits_plus (g e v x a : Z) : sits g e v x -> sits g (a * 2 ^ g * 2 ^ x + e) (a * 2 ^ g + v) x.
Proof.
  intros H c. destruct (H (c - a)) as [H1 H2].
  replace ((c - a) * 2 ^ g * 2 ^ x) with (c * 2 ^ g * 2 ^ x - a * 2 ^ g * 2 ^ x) in H1, H2 by ring.
  replace ((c - a) * 2 ^ g) with (c * 2 ^ g - a * 2 ^ g) in H1, H2 by ring.
  split; split; intro K.
  - assert (v < c * 2 ^ g - a * 2 ^ g) by (apply H1; lia). lia.
  - assert (e < c * 2 ^ g * 2 ^ x - a * 2 ^ g * 2 ^ x) by (apply H1; lia). lia.
  - assert (v = c * 2 ^ g - a * 2 ^ g) by (apply H2; lia). lia.
  - assert (e = c * 2 ^ g * 2 ^ x - a * 2 ^ g * 2 ^ x) by (apply H2; lia). lia.
Qed.

Lemma sits_minus (g e v x a : Z) : sits g e v x -> sits g (a * 2 ^ g * 2 ^ x - e) (a * 2 ^ g - v) x.
Proof.
  intros H c. destruct (H (a - c)) as [H1 H2].
  replace ((a - c) * 2 ^ g * 2 ^ x) with (a * 2 ^ g * 2 ^ x - c * 2 ^ g * 2 ^ x) in H1, H2 by ring.
  replace ((a - c) * 2 ^ g) with (a * 2 ^ g - c * 2 ^ g) in H1, H2 by ring.
  set (E := e) in *. split; split; intro K.
  - destruct (Z.lt_trichotomy v (a * 2 ^ g - c * 2 ^ g)) as [Q | [Q | Q]];
      [apply H1 in Q; lia | apply H2 in Q; lia | lia].
  - destruct (Z.lt_trichotomy E (a * 2 ^ g * 2 ^ x - c * 2 ^ g * 2 ^ x)) as [Q | [Q | Q]];
      [apply H1 in Q; lia | apply H2 in Q; lia | lia].
  - assert (v = a * 2 ^ g - c * 2 ^ g) by (apply H2; lia). lia.
  - assert (E = a * 2 ^ g * 2 ^ x - c * 2 ^ g * 2 ^ x) by (apply H2; lia). lia.
Qed.

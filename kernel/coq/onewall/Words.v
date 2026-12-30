(* Words.v: the two answers are true of every real line: HIDDEN, FREE, INSIDE, NOT_BOTH of ONEWALL_Statement.v.
   Written by the
   assistant (Claude Opus 5.6), 2026-12-26; in this form 2026-12-29. *)
From Coq Require Import ZArith Reals Lra Lia Psatz.
From MKF.onewall Require Import ONEWALL_Statement Plane.
Open Scope Z_scope.

(* the middle line's number, as one product form *)
Lemma cr_eq v e w : cr v e w = Z.abs (gV v e * (bx v - bx w) - gU v e * (by_ v - by_ w)).
Proof. unfold cr, gK. f_equal. ring. Qed.

(* "strictly between" is one of four plain cases *)
Lemma between_cases v e w : is_box v -> is_box e -> is_box w -> between v e w > 0 ->
  (bx v + ba v < bx w - ba w /\ bx w + ba w < bx e - ba e) \/ (bx e + ba e < bx w - ba w /\
    bx w + ba w < bx v - ba v) \/
  (by_ v + bb v < by_ w - bb w /\ by_ w + bb w < by_ e - bb e) \/ (by_ e + bb e < by_ w - bb w /\
    by_ w + bb w < by_ v - bb v).
Proof. unfold is_box, between, btw. lia. Qed.
Lemma beyond_cases v e w : beyond v e w > 0 ->
  (bx v + ba v < bx w - ba w /\ bx e + ba e < bx w - ba w) \/ (bx w + ba w < bx v - ba v /\
    bx w + ba w < bx e - ba e) \/
  (by_ v + bb v < by_ w - bb w /\ by_ e + bb e < by_ w - bb w) \/ (by_ w + bb w < by_ v - bb v /\
    by_ w + bb w < by_ e - bb e).
Proof. unfold beyond, off. lia. Qed.

Lemma inside_iff B p q : inside B p q <->
  (- IZR (ba B) <= p - IZR (bx B) <= IZR (ba B) /\ - IZR (bb B) <= q - IZR (by_ B) <= IZR (bb B))%R.
Proof. unfold inside. rewrite !rabs_le. tauto. Qed.
Lemma lt_R a b : a < b -> (IZR a < IZR b)%R. Proof. apply IZR_lt. Qed.

Theorem hidden_ok : HIDDEN.
Proof.
  intros v e w Bv Be Bw H p q u z Iv Ie. unfold says_hidden in H.
  assert (H1 : cr v e w <= al v e w - gB v e) by lia. assert (H2 : between v e w > 0) by lia. clear H.
  rewrite cr_eq in H1. unfold al, gB in H1.
  set (mx := Z.max (ba v) (ba e)) in *. set (my := Z.max (bb v) (bb e)) in *.
  assert (Mx : (IZR (ba v) <= IZR mx /\ IZR (ba e) <= IZR mx)%R) by (split; apply IZR_le; unfold mx; lia).
  assert (My : (IZR (bb v) <= IZR my /\ IZR (bb e) <= IZR my)%R) by (split; apply IZR_le; unfold my; lia).
  assert (C : (Rabs ((IZR (by_ e) - IZR (by_ v)) * (IZR (bx v) - IZR (bx w)) - (IZR (bx e) - IZR (bx v)) * (IZR (by_ v)
    - IZR (by_ w)))
               <= Rabs (IZR (bx e) - IZR (bx v)) * (IZR (bb w) - IZR my) + Rabs (IZR (by_ e) - IZR (by_ v)) * (IZR (ba
                 w) - IZR mx))%R).
  { rewrite <- !minus_IZR, <- !mult_IZR, <- !minus_IZR, <- !abs_IZR, <- !mult_IZR, <- plus_IZR. apply IZR_le.
    fold (gU v e) (gV v e). lia. }
  assert (Dx : (0 <= IZR (ba w))%R) by (apply IZR_le; apply Bw). assert (Dy : (0 <= IZR (bb w))%R) by (apply IZR_le;
    apply Bw).
  apply inside_iff in Iv, Ie. destruct Iv as [Ip Iq], Ie as [Iu Iz].
  destruct (between_cases v e w Bv Be Bw H2) as [[a b]|[[a b]|[[a b]|[a b]]]]; apply lt_R in a; apply lt_R in b;
    rewrite ?plus_IZR, ?minus_IZR in a, b;
    assert (Bv' : (0 <= IZR (ba v) /\ 0 <= IZR (bb v))%R) by (split; apply IZR_le; apply Bv);
    assert (Be' : (0 <= IZR (ba e) /\ 0 <= IZR (bb e))%R) by (split; apply IZR_le; apply Be).
  1,2: destruct (hidden_axis (IZR (by_ v) - IZR (by_ w)) (IZR (bx v) - IZR (bx w)) (IZR (by_ e) - IZR (by_ v)) (IZR (bx
    e) - IZR (bx v))
          (q - IZR (by_ w)) (p - IZR (bx w)) (z - IZR (by_ w)) (u - IZR (bx w)) (IZR my) (IZR mx) (IZR (bb w)) (IZR (ba
            w))) as (t & T & P & Q); try lra;
       try (rewrite Rabs_minus_sym; lra);
       exists t; split; [exact T|]; apply inside_iff; split; lra.
  1,2: destruct (hidden_axis (IZR (bx v) - IZR (bx w)) (IZR (by_ v) - IZR (by_ w)) (IZR (bx e) - IZR (bx v)) (IZR (by_
    e) - IZR (by_ v))
          (p - IZR (bx w)) (q - IZR (by_ w)) (u - IZR (bx w)) (z - IZR (by_ w)) (IZR mx) (IZR my) (IZR (ba w)) (IZR (bb
            w))) as (t & T & P & Q); try lra;
       exists t; split; [exact T|]; apply inside_iff; split; lra.
Qed.

Lemma abs_prod c w m : (- m <= w <= m -> - (Rabs c * m) <= c * w <= Rabs c * m)%R.
Proof. intro H. unfold Rabs; destruct (Rcase_abs c); split; nra. Qed.

Lemma mix_lt a b c t : (0 <= t <= 1 -> a < c -> b < c -> a + t * (b - a) < c)%R.
Proof. intros. destruct (Rle_dec a b); nra. Qed.
Lemma mix_gt a b c t : (0 <= t <= 1 -> c < a -> c < b -> c < a + t * (b - a))%R.
Proof. intros. destruct (Rle_dec a b); nra. Qed.

Theorem free_ok : FREE.
Proof.
  intros v e w Bv Be Bw H p q u z Iv Ie (t & T & M).
  apply inside_iff in Iv, Ie, M. destruct Iv as [Ip Iq], Ie as [Iu Iz], M as [Mx My].
  unfold says_free in H. assert (D : cr v e w - al v e w - gB v e > 0 \/ beyond v e w > 0) by lia. clear H.
    destruct D as [H|H].
  - rewrite cr_eq in H. unfold al, gB in H.
    set (mx := Z.max (ba v) (ba e)) in *. set (my := Z.max (bb v) (bb e)) in *.
    assert (Kx : (IZR (ba v) <= IZR mx /\ IZR (ba e) <= IZR mx)%R) by (split; apply IZR_le; unfold mx; lia).
    assert (Ky : (IZR (bb v) <= IZR my /\ IZR (bb e) <= IZR my)%R) by (split; apply IZR_le; unfold my; lia).
    set (U := (IZR (bx e) - IZR (bx v))%R). set (V := (IZR (by_ e) - IZR (by_ v))%R).
    set (w1 := ((1 - t) * (p - IZR (bx v)) + t * (u - IZR (bx e)))%R).
      set (w2 := ((1 - t) * (q - IZR (by_ v)) + t * (z - IZR (by_ e)))%R).
    assert (B1 : (- IZR mx <= w1 <= IZR mx)%R) by (apply mix; lra). assert (B2 : (- IZR my <= w2 <= IZR my)%R) by
      (apply mix; lra).
    set (d1 := (p + t * (u - p) - IZR (bx w))%R) in *. set (d2 := (q + t * (z - q) - IZR (by_ w))%R) in *.
    assert (C : (Rabs (V * (IZR (bx v) - IZR (bx w)) - U * (IZR (by_ v) - IZR (by_ w))) <= Rabs U * (IZR (bb w) + IZR
      my) + Rabs V * (IZR (ba w) + IZR mx))%R).
    { apply rabs_le. replace (V * (IZR (bx v) - IZR (bx w)) - U * (IZR (by_ v) - IZR (by_ w)))%R with (V * (d1 - w1) -
      U * (d2 - w2))%R by (unfold d1, d2, w1, w2, U, V; ring).
      pose proof (abs_prod V (d1 - w1) (IZR (ba w) + IZR mx)). pose proof (abs_prod U (d2 - w2) (IZR (bb w) + IZR my)).
        lra. }
    unfold U, V in C. rewrite <- !minus_IZR, <- !mult_IZR, <- !minus_IZR, <- !abs_IZR, <- !plus_IZR, <- !mult_IZR, <-
      plus_IZR in C. apply le_IZR in C.
    fold (gU v e) (gV v e) in C. lia.
  - destruct (beyond_cases v e w H) as [[a b]|[[a b]|[[a b]|[a b]]]]; apply lt_R in a; apply lt_R in b;
    rewrite ?plus_IZR, ?minus_IZR in a, b.
    + pose proof (mix_lt p u (IZR (bx w) - IZR (ba w)) t T). lra.
    + pose proof (mix_gt p u (IZR (bx w) + IZR (ba w)) t T). lra.
    + pose proof (mix_lt q z (IZR (by_ w) - IZR (bb w)) t T). lra.
    + pose proof (mix_gt q z (IZR (by_ w) + IZR (bb w)) t T). lra.
Qed.

Lemma within_inside s b p q : within s b -> inside s p q -> inside b p q.
Proof.
  intros [H1 H2] I. apply inside_iff in I. apply inside_iff. destruct I as [I J].
  assert (K1 : (IZR (bx s) - IZR (bx b) + IZR (ba s) <= IZR (ba b) /\ IZR (bx b) - IZR (bx s) + IZR (ba s) <= IZR (ba
    b))%R) by (split; rewrite <- minus_IZR, <- plus_IZR; apply IZR_le; lia).
  assert (K2 : (IZR (by_ s) - IZR (by_ b) + IZR (bb s) <= IZR (bb b) /\
    IZR (by_ b) - IZR (by_ s) + IZR (bb s) <= IZR (bb b))%R) by (split; rewrite <- minus_IZR, <- plus_IZR;
    apply IZR_le; lia).
  split; lra.
Qed.
Theorem inside_ok : INSIDE.
Proof.
  intros v' e' v e w Bv' Be' Bv Be Bw Wv We. split; intros H p q u z I J.
  - apply (hidden_ok v' e' w); eauto using within_inside.
  - apply (free_ok v' e' w); eauto using within_inside.
Qed.

Lemma middle_in B : is_box B -> inside B (IZR (bx B)) (IZR (by_ B)).
Proof. intros [H1 H2]. apply IZR_le in H1, H2. apply inside_iff. split; lra. Qed.
Theorem not_both_ok : NOT_BOTH.
Proof.
  intros v e w Bv Be Bw [H F]. apply (free_ok v e w Bv Be Bw F _ _ _ _ (middle_in v Bv) (middle_in e Be)).
  exact (hidden_ok v e w Bv Be Bw H _ _ _ _ (middle_in v Bv) (middle_in e Be)).
Qed.

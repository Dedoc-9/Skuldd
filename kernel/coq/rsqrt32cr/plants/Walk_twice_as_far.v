(* Walk.v: for an odd m, how far 2^73 is from the multiples of m^2, computed for one m after the other with whole
   numbers. far m says: more than 2^22 from each of them. The walk keeps s = m^2, the quotient q and the remainder r;
   from m to m + 2 it needs additions and products by small numbers only. The kernel computes it in Part0.v to
   Part7.v, for the 2^23 odd numbers between 2^24 and 2^25; Base.v says why these are the numbers that matter. *)
From Coq Require Import ZArith Bool Lia.
Open Scope Z_scope.

Definition far (m : Z) : Prop := exists q r : Z, 2 ^ 73 = q * (m * m) + r /\ 8388608 < r < m * m - 8388608.

(* m stands for itself; w = 4 m + 4 leads from m^2 to (m + 2)^2; p = q w; d is the last change of q, a first guess *)
Record st := St { ok : bool; w : Z; s : Z; q : Z; p : Z; r : Z; d : Z }.
Definition init (m : Z) : st :=
  let s := m * m in let q := 2 ^ 73 / s in let w := 4 * m + 4 in
  St true w s q (q * w) (2 ^ 73 - q * s) (q - 2 ^ 73 / (s + w)).
Definition step (t : st) : st :=
  match t with St ok w s q p r d =>
    if ok then
      let s1 := s + w in let r0 := r - p + d * s1 in
      let '(d1, r1) := if r0 <? 0 then (d + 1, r0 + s1) else if s1 <=? r0 then (d - 1, r0 - s1) else (d, r0) in
      let q1 := q - d1 in
      St ((8388608 <? r1) && (r1 <? s1 - 8388608)) (w + 8) s1 q1 (p + 8 * q1 - d1 * w) r1 d1
    else t
  end.
Definition run (m : Z) (n : positive) : bool := ok (Pos.iter step (init m) n).

Definition inv (m : Z) (t : st) : Prop :=
  s t = m * m /\ w t = 4 * m + 4 /\ p t = q t * w t /\ 2 ^ 73 = q t * s t + r t.

Lemma init_inv (m : Z) : inv m (init m).
Proof.
  unfold init, inv. cbv zeta. cbn [s w p q r]. repeat split. generalize (2 ^ 73 / (m * m)). intro a. generalize (2 ^
    73).
  intro b. ring.
Qed.

Lemma step_inv (m : Z) (t : st) : inv m t -> ok (step t) = true -> ok t = true /\ inv (m + 2) (step t) /\ far (m + 2).
Proof.
  destruct t as [k w0 s0 q0 p0 r0 d0]. unfold inv, step, far. cbn [s w p q r ok]. intros (E1 & E2 & E3 & E4) K.
  destruct k; [| cbn [ok] in K; discriminate K]. split; [reflexivity |]. cbv zeta in K |- *. revert E4. generalize (2
    ^ 73).
  intros c E4.
  assert (A : exists d1 : Z,
    (if r0 - p0 + d0 * (s0 + w0) <? 0 then (d0 + 1, r0 - p0 + d0 * (s0 + w0) + (s0 + w0))
     else if s0 + w0 <=? r0 - p0 + d0 * (s0 + w0) then (d0 - 1, r0 - p0 + d0 * (s0 + w0) - (s0 + w0))
     else (d0, r0 - p0 + d0 * (s0 + w0))) = (d1, r0 - p0 + d1 * (s0 + w0))).
  { destruct (_ <? 0); [exists (d0 + 1); f_equal; ring |]. destruct (_ <=? _); [exists (d0 - 1); f_equal; ring |].
    exists d0. reflexivity. }
  destruct A as (d1 & A). rewrite A in K |- *. cbn [s w p q r ok] in K |- *.
  apply andb_true_iff in K. destruct K as [K1 K2]. apply Z.ltb_lt in K1. apply Z.ltb_lt in K2.
  assert (S : s0 + w0 = (m + 2) * (m + 2)) by (rewrite E1, E2; ring).
  assert (R : c = (q0 - d1) * (s0 + w0) + (r0 - p0 + d1 * (s0 + w0))) by (rewrite E4, E3; ring).
  split; [split; [exact S | split; [rewrite E2; ring | split; [rewrite E3; ring | exact R]]] |].
  exists (q0 - d1), (r0 - p0 + d1 * (s0 + w0)). rewrite <- S. exact (conj R (conj K1 K2)).
Qed.

Lemma iter_ok (m : Z) (t : st) (n : positive) : inv m t -> ok (Pos.iter step t n) = true ->
  ok t = true /\ inv (m + 2 * Zpos n) (Pos.iter step t n) /\ forall j : Z, 1 <= j <= Zpos n -> far (m + 2 * j).
Proof.
  intros I. induction n as [| n IH] using Pos.peano_ind; intro K.
  - change (ok (step t) = true) in K. destruct (step_inv m t I K) as (H1 & H2 & H3). split; [exact H1 | split; [exact
    H2 |]].
    intros j Hj. replace j with 1 by lia. exact H3.
  - rewrite Pos.iter_succ in K |- *.
    assert (K' : ok (Pos.iter step t n) = true).
    { revert K. generalize (Pos.iter step t n). intros u K. destruct u as [k u1 u2 u3 u4 u5 u6]. destruct k;
      [reflexivity |].
      exact K. }
    destruct (IH K') as (H1 & H2 & H3). destruct (step_inv _ _ H2 K) as (_ & H4 & H5).
    replace (m + 2 * Z.pos n + 2) with (m + 2 * Z.pos (Pos.succ n)) in H4, H5 by lia.
    split; [exact H1 | split; [exact H4 |]]. intros j Hj. destruct (Z.eq_dec j (Z.pos (Pos.succ n))) as [-> | N];
      [exact H5 |].
    apply H3. lia.
Qed.

Theorem run_far (m : Z) (n : positive) : run m n = true -> forall j : Z, 1 <= j <= Zpos n -> far (m + 2 * j).
Proof. intro K. exact (proj2 (proj2 (iter_ok m (init m) n (init_inv m) K))). Qed.

(* what far gives: no multiple of m^2 lies within 2^22 of 2^73 *)
Lemma far_from (m R : Z) : far m -> 8388608 < Z.abs (R * (m * m) - 2 ^ 73).
Proof.
  intros (a & b & E & B1 & B2). rewrite E. replace (R * (m * m) - (a * (m * m) + b)) with ((R - a) * (m * m) - b) by
    ring.
  set (z := m * m) in *. destruct (Z_le_gt_dec (R - a) 0) as [L | G].
  - assert ((R - a) * z <= 0) by (apply Z.mul_nonpos_nonneg; lia). lia.
  - assert (1 * z <= (R - a) * z) by (apply Z.mul_le_mono_nonneg_r; lia). lia.
Qed.

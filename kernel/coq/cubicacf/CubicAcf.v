(* CubicAcf.v: a proof of CUBICACF_Statement.CUBICACF. Written by the assistant (Opus 5.5), 2026-12-16 (UTC).
   Method. The sum over u in 0 .. p-1 is split into u = 0, the one u in 1 .. p-1 with u + t = 0 mod p, and the
   other u, grouped by the pair of labels (i, j) of u and u + t: the group's size is cnt p L M t i j of CUBICCLASS.
   At u = 0 the difference of labels is -c, and at u = p - t it is c, with c the label of t (since -1 is a cube,
   by COVER and the multiplication of labels proved in CubicClass.v). SHIFT turns each count at t into a count at
   shift 1, and TB 999 gives those nine counts (Gauss), so for p <= 999 the inner sum is (-1, 0) and C(t) is
   term(-c) + term(c) + (-1, 0): (1, 0) when c = 0 and (-2, 0) otherwise. No recursive definition in this file, no
   primitive integers or arrays, and no library beyond the statements' and Lia. *)
From Coq Require Import ZArith Znumtheory List Bool Lia.
From MKF.cubicclass Require Import CUBICCLASS_Statement CubicClass.
From MKF.cubicacf Require Import CUBICACF_Statement.
Import ListNotations.
Open Scope Z_scope.

(* ---------------------------------------------------------------- sums and counts over a list *)

Definition sumz (f : Z -> Z) (l : list Z) : Z := fold_right (fun u acc => f u + acc) 0 l.

Lemma sumz_cons : forall f u l, sumz f (u :: l) = f u + sumz f l.
Proof. intros f u l. reflexivity. Qed.

Definition cntf (P : Z -> bool) (l : list Z) : Z := Z.of_nat (length (filter P l)).

Lemma cntf_cons : forall P u l, cntf P (u :: l) = (if P u then 1 else 0) + cntf P l.
Proof. intros P u l. unfold cntf. cbn [filter]. destruct (P u); cbn [length]; lia. Qed.

(* the u with u + t not 0 mod p, labelled i and with u + t labelled j *)
Definition q (B : Z -> bool) (g1 g2 : Z -> Z) (i j u : Z) : bool := negb (B u) && (g1 u =? i) && (g2 u =? j).

Definition c9 (B : Z -> bool) (g1 g2 : Z -> Z) (h : Z -> Z -> Z) (l : list Z) : Z :=
  h 0 0 * cntf (q B g1 g2 0 0) l + h 0 1 * cntf (q B g1 g2 0 1) l + h 0 2 * cntf (q B g1 g2 0 2) l +
  h 1 0 * cntf (q B g1 g2 1 0) l + h 1 1 * cntf (q B g1 g2 1 1) l + h 1 2 * cntf (q B g1 g2 1 2) l +
  h 2 0 * cntf (q B g1 g2 2 0) l + h 2 1 * cntf (q B g1 g2 2 1) l + h 2 2 * cntf (q B g1 g2 2 2) l.

Lemma group9 : forall (B : Z -> bool) (g1 g2 : Z -> Z) (h : Z -> Z -> Z) (f : Z -> Z) (X : Z) (l : list Z),
  (forall u, In u l -> B u = true -> f u = X) ->
  (forall u, In u l -> B u = false -> 0 <= g1 u <= 2 /\ 0 <= g2 u <= 2 /\ f u = h (g1 u) (g2 u)) ->
  sumz f l = X * cntf B l + c9 B g1 g2 h l.
Proof.
  intros B g1 g2 h f X l. induction l as [|u l IH]; intros H1 H2.
  - unfold c9, cntf, sumz. cbn [filter length fold_right Z.of_nat]. ring.
  - rewrite sumz_cons, IH.
    2: { intros v Hv. apply H1. right. exact Hv. }
    2: { intros v Hv. apply H2. right. exact Hv. }
    unfold c9. rewrite !cntf_cons. cbv [q].
    destruct (B u) eqn:EB.
    + rewrite (H1 u (or_introl eq_refl) EB). cbn [negb andb]. ring.
    + destruct (H2 u (or_introl eq_refl) EB) as [G1 [G2 F]]. rewrite F.
      assert (C1 : g1 u = 0 \/ g1 u = 1 \/ g1 u = 2) by lia.
      assert (C2 : g2 u = 0 \/ g2 u = 1 \/ g2 u = 2) by lia.
      destruct C1 as [E1|[E1|E1]]; destruct C2 as [E2|[E2|E2]]; rewrite E1, E2; cbn [negb andb Z.eqb Pos.eqb];
        ring.
Qed.

Lemma fold_pair : forall (g : Z -> Z * Z) (l : list Z),
  fold_right (fun u ab => (fst ab + fst (g u), snd ab + snd (g u))) (0, 0) l =
  (sumz (fun u => fst (g u)) l, sumz (fun u => snd (g u)) l).
Proof.
  intros g l. induction l as [|u l IH]; [reflexivity|].
  cbn [fold_right]. rewrite IH. unfold sumz. cbn [fold_right fst snd]. f_equal; ring.
Qed.

(* ---------------------------------------------------------------- the terms of the sum *)

Definition dd (p L M t u : Z) : Z := (s p L M u - s p L M (u + t)) mod 3.

Lemma acf_pair : forall p L M t, acf p L M t =
  (sumz (fun u => fst (term (dd p L M t u))) (map Z.of_nat (seq 0 (Z.to_nat p))),
   sumz (fun u => snd (term (dd p L M t u))) (map Z.of_nat (seq 0 (Z.to_nat p)))).
Proof. intros p L M t. exact (fold_pair (fun u => term (dd p L M t u)) (map Z.of_nat (seq 0 (Z.to_nat p)))). Qed.

Lemma seq0_split : forall p, 1 <= p -> map Z.of_nat (seq 0 (Z.to_nat p)) = 0 :: zrange 1 (p - 1).
Proof.
  intros p Hp. replace (Z.to_nat p) with (S (Z.to_nat (p - 1))) by lia. cbn [seq map].
  change (Z.of_nat 0) with 0. f_equal. unfold zrange. replace (p - 1 - 1 + 1) with (p - 1) by ring.
  rewrite <- seq_shift, map_map. apply map_ext. intro k. lia.
Qed.

Lemma dd0 : forall p L M t, 0 < p -> 1 <= t <= p - 1 -> dd p L M t 0 = (0 - cls p L M t) mod 3.
Proof.
  intros p L M t Hp Ht. unfold dd, s. rewrite Z.mod_0_l by lia. rewrite Z.add_0_l, (Z.mod_small t p) by lia.
  destruct (Z.eqb_spec t 0) as [E|E]; [lia|]. reflexivity.
Qed.

(* exactly one u in 1 .. p-1 has u + t = 0 mod p *)
Lemma one_boundary : forall p t, 0 < p -> 1 <= t <= p - 1 ->
  cntf (fun u => (u + t) mod p =? 0) (zrange 1 (p - 1)) = 1.
Proof.
  intros p t Hp Ht. unfold cntf.
  remember (filter (fun u => (u + t) mod p =? 0) (zrange 1 (p - 1))) as l eqn:El.
  assert (Hn : NoDup l) by (rewrite El; apply nodup_filter; apply NoDup_zrange).
  assert (Hi : In (p - t) l).
  { rewrite El. apply filter_In. split; [apply in_zrange; lia|]. cbv beta. apply Z.eqb_eq.
    replace (p - t + t) with p by ring. apply Z.mod_same. lia. }
  assert (Hs : incl l [p - t]).
  { intros x Hx. rewrite El in Hx. apply filter_In in Hx as [Hx Ex]. apply in_zrange in Hx.
    cbv beta in Ex. apply Z.eqb_eq in Ex.
    assert (D : (p | x + t)) by (apply Z.mod_divide; [lia|exact Ex]).
    destruct D as [k Hk]. assert (Ek : k = 1) by nia. subst k. left. lia. }
  pose proof (NoDup_incl_length Hn Hs) as Hle. cbn [length] in Hle.
  destruct l as [|y l']; [destruct Hi|]. cbn [length] in Hle |- *. lia.
Qed.

Lemma c9_cnt : forall p L M t i j,
  cntf (q (fun u => (u + t) mod p =? 0) (cls p L M) (fun u => cls p L M (u + t)) i j) (zrange 1 (p - 1)) =
  cnt p L M t i j.
Proof. intros p L M t i j. unfold cntf, cnt. rewrite zrange1_zrange. reflexivity. Qed.

Lemma m1_unit : forall p, 2 <= p -> ~ (p | -1).
Proof.
  intros p Hp [k Hk]. destruct (Z.le_gt_cases k (-1)) as [K1|K1].
  - assert (k * p <= -1 * p) by (apply Z.mul_le_mono_nonneg_r; lia). lia.
  - destruct (Z.le_gt_cases k 0) as [K0|K0].
    + assert (k = 0) by lia. subst k. lia.
    + assert (1 * p <= k * p) by (apply Z.mul_le_mono_nonneg_r; lia). lia.
Qed.

(* the sum over u in 1 .. p-1, grouped *)
Lemma comp_sum : forall (F : Z * Z -> Z) p L M t, prime p -> p mod 3 = 1 -> rep p L M -> 1 <= t <= p - 1 ->
  sumz (fun u => F (term (dd p L M t u))) (zrange 1 (p - 1)) =
  F (term ((cls p L M t - 0) mod 3)) * 1 +
  (F (term ((0 - 0) mod 3)) * cnt p L M t 0 0 + F (term ((0 - 1) mod 3)) * cnt p L M t 0 1 +
   F (term ((0 - 2) mod 3)) * cnt p L M t 0 2 + F (term ((1 - 0) mod 3)) * cnt p L M t 1 0 +
   F (term ((1 - 1) mod 3)) * cnt p L M t 1 1 + F (term ((1 - 2) mod 3)) * cnt p L M t 1 2 +
   F (term ((2 - 0) mod 3)) * cnt p L M t 2 0 + F (term ((2 - 1) mod 3)) * cnt p L M t 2 1 +
   F (term ((2 - 2) mod 3)) * cnt p L M t 2 2).
Proof.
  intros F p L M t Hp H3 HR Ht. pose proof (prime_ge_2 p Hp) as H2.
  pose proof (cover_holds p L M t Hp H3 HR Ht) as Ct.
  rewrite (group9 (fun u => (u + t) mod p =? 0) (cls p L M) (fun u => cls p L M (u + t))
             (fun i j => F (term ((i - j) mod 3))) (fun u => F (term (dd p L M t u)))
             (F (term ((cls p L M t - 0) mod 3))) (zrange 1 (p - 1))).
  - rewrite one_boundary by lia. unfold c9. rewrite !c9_cnt. reflexivity.
  - intros u Hu HB. cbv beta in HB |- *. apply in_zrange in Hu. apply Z.eqb_eq in HB.
    assert (E : cls p L M u = cls p L M t).
    { assert (Ut : ~ (p | t)) by (apply not_div_range; exact Ht).
      assert (Dv : (p | u - (-1) * t)).
      { replace (u - (-1) * t) with (u + t) by ring. apply Z.mod_divide; [lia|exact HB]. }
      rewrite (cls_cong p L M u ((-1) * t) ltac:(lia) Dv).
      rewrite (cls_mul p L M (-1) t Hp H3 HR (m1_unit p H2) Ut), (cls_m1 p L M Hp H3).
      rewrite Z.add_0_l. apply Z.mod_small. lia. }
    unfold dd, s. rewrite (Z.mod_small u p) by lia. rewrite HB, E.
    destruct (Z.eqb_spec u 0) as [W0|W0]; [lia|]. reflexivity.
  - intros u Hu HB. cbv beta in HB |- *. apply in_zrange in Hu. apply Z.eqb_neq in HB.
    assert (Uu : ~ (p | u + t)) by (intro D; apply HB; apply Z.mod_divide; [lia|exact D]).
    split; [exact (cover_holds p L M u Hp H3 HR Hu)|].
    split; [exact (K_range _ _ _ _ _ (cover_K p L M (u + t) Hp H3 HR Uu))|].
    unfold dd, s. rewrite (Z.mod_small u p) by lia.
    destruct (Z.eqb_spec u 0) as [W0|W0]; [lia|].
    destruct (Z.eqb_spec ((u + t) mod p) 0) as [W1|W1]; [contradiction|]. reflexivity.
Qed.

(* ---------------------------------------------------------------- closed values *)

Lemma r00 : (0 - 0) mod 3 = 0. Proof. reflexivity. Qed.
Lemma r01 : (0 - 1) mod 3 = 2. Proof. reflexivity. Qed.
Lemma r02 : (0 - 2) mod 3 = 1. Proof. reflexivity. Qed.
Lemma r10 : (1 - 0) mod 3 = 1. Proof. reflexivity. Qed.
Lemma r11 : (1 - 1) mod 3 = 0. Proof. reflexivity. Qed.
Lemma r12 : (1 - 2) mod 3 = 2. Proof. reflexivity. Qed.
Lemma r20 : (2 - 0) mod 3 = 2. Proof. reflexivity. Qed.
Lemma r21 : (2 - 1) mod 3 = 1. Proof. reflexivity. Qed.
Lemma r22 : (2 - 2) mod 3 = 0. Proof. reflexivity. Qed.
Lemma term0 : term 0 = (1, 0). Proof. reflexivity. Qed.
Lemma term1 : term 1 = (0, 1). Proof. reflexivity. Qed.
Lemma term2 : term 2 = (-1, -1). Proof. reflexivity. Qed.

(* ---------------------------------------------------------------- CUBICACF *)

Theorem acf_two_valued : CUBICACF.
Proof.
  intros p L M t Hp Hp999 H3 HR Ht. pose proof (prime_ge_2 p Hp) as H2.
  destruct (proj1 TB999 p L M Hp Hp999 H3 HR) as [N00 [N01 [N10 [N22 [N02 [N20 [N11 [N12 [N21 _]]]]]]]]].
  pose proof (cover_holds p L M t Hp H3 HR Ht) as Ct.
  rewrite acf_pair, seq0_split by lia. rewrite !sumz_cons. cbv beta.
  rewrite (comp_sum fst p L M t Hp H3 HR Ht), (comp_sum snd p L M t Hp H3 HR Ht).
  rewrite (dd0 p L M t ltac:(lia) Ht).
  rewrite !(shift_holds p L M t) by first [assumption | lia].
  assert (C3 : cls p L M t = 0 \/ cls p L M t = 1 \/ cls p L M t = 2) by lia.
  destruct C3 as [Ec|[Ec|Ec]]; rewrite Ec;
    rewrite ?r00, ?r01, ?r02, ?r10, ?r11, ?r12, ?r20, ?r21, ?r22, ?term0, ?term1, ?term2;
    cbn [fst snd Z.eqb Pos.eqb]; f_equal; lia.
Qed.

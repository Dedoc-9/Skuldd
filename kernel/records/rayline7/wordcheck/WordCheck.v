(* WordCheck.v: the statement's own four-point test, run inside Coq on the words the sweep found. A CHECK, scratch.

   Written by mkwordcheck.py (the assistant, Fable 5.2), 2026-12-13, at the owner's decision C (d). It changes no
   frozen file. CODE is the sweep's list, copied by the script: 120 numbers, sha256 of the list file 4af8dc095d8320396842a2f171d218f1c61b2eea4c15c13be96b4da0fc997dee.

   word_chi w is the table a word stands for: 20 trits, lowest first; the pair (a, b) with 1 <= a < b, b >= 3 is
   read at trit (b-1)(b-2)/2 - 1 + a - 1 (0 is +, 1 is -, 2 is |); every other pair is +. gp8b is the statement's
   four-point test on eight things as a yes/no, built from the statement's own zero3 and rmul, and proved here to
   be the statement's GP 8, both ways. What is then proved, by computation and with no axiom:
     code_GP             every word of CODE stands for a table that passes GP 8;
     code_points         so it comes from eight points over F_7 or F_4 (RL7_LIFT);
     neighbours_not_GP   a word of CODE with one trit changed never passes GP 8 (4800 words);
     neighbours_not_code and none of those is in CODE, which is the sweep's verdict on them.
   What it does not show: anything about a word that is neither in CODE nor one trit from it; that the C program
   decodes as word_chi does (the two agree on these 4920 words, no more); that the statement says its plain words. *)

From MKF.rayline7 Require Import RAYLINE7_Statement Rayline7.
Require Import Coq.Lists.List Coq.Bool.Bool Coq.Arith.Arith Coq.NArith.NArith Coq.micromega.Lia.
Import ListNotations.

Definition trit (w : N) (i : nat) : N := N.modulo (N.div w (N.pow 3 (N.of_nat i))) 3.

Definition t2r (t : N) : ray := match t with 0%N => Rp | 1%N => Rm | _ => Rb end.

Definition word_chi (w : N) (a b : nat) : ray :=
  if andb (Nat.ltb 0 a) (andb (Nat.ltb a b) (Nat.leb 3 b))
  then t2r (trit w ((b - 1) * (b - 2) / 2 - 1 + a - 1))
  else Rp.

Definition test4 (chi : nat -> nat -> ray) (q : nat * nat * nat * nat) : bool :=
  match q with
  | (a, b, c, d) => zero3 (rmul (chi a b) (chi c d)) (rmul (chi a c) (chi b d)) (rmul (chi a d) (chi b c))
  end.

Definition gp8b (chi : nat -> nat -> ray) : bool := forallb (test4 chi) (quads 8).

Lemma gp8b_GP chi : gp8b chi = true -> GP 8 chi.
Proof.
  intros H a b c d Hab Hbc Hcd Hd.
  exact (proj1 (forallb_forall _ _) H (a, b, c, d) (quads_in 8 a b c d Hab Hbc Hcd Hd)).
Qed.

Definition ord4 (q : nat * nat * nat * nat) : bool :=
  match q with
  | (a, b, c, d) => andb (Nat.ltb a b) (andb (Nat.ltb b c) (andb (Nat.ltb c d) (Nat.ltb d 8)))
  end.

Lemma quads8_ord : forallb ord4 (quads 8) = true.
Proof. vm_compute. reflexivity. Qed.

Lemma GP_gp8b chi : GP 8 chi -> gp8b chi = true.
Proof.
  intros G. unfold gp8b. apply forallb_forall. intros q Hin.
  pose proof (proj1 (forallb_forall _ _) quads8_ord q Hin) as O.
  destruct q as [[[a b] c] d]. unfold ord4 in O.
  apply andb_true_iff in O. destruct O as [Oab O].
  apply andb_true_iff in O. destruct O as [Obc O].
  apply andb_true_iff in O. destruct O as [Ocd Od].
  apply Nat.ltb_lt in Oab. apply Nat.ltb_lt in Obc. apply Nat.ltb_lt in Ocd. apply Nat.ltb_lt in Od.
  exact (G a b c d Oab Obc Ocd Od).
Qed.

Definition CODE : list N := [
  243177901; 243488941; 252665141; 253053941; 328873835; 329262635;
  338438787; 338749827; 366978251; 367017099; 367328139; 367367051;
  500394877; 501766225; 509883053; 511333097; 615020899; 616079335;
  634112455; 635172295; 672218743; 673240155; 681706903; 682807043;
  700414493; 701818467; 719506033; 720911459; 843306851; 844756895;
  852872271; 854243619; 881415011; 881453391; 882824739; 882865055;
  929395887; 930496027; 938961371; 939982783; 957631469; 957977007;
  976723945; 977069531; 1053247561; 1053285989; 1054307401; 1054347701;
  1274983135; 1276043443; 1284626831; 1285688075; 1389142597; 1390356553;
  1408195273; 1409527273; 1446457081; 1447867293; 1456100761; 1457511941;
  1475935871; 1476445605; 1494988531; 1495616357; 1646359573; 1646515093;
  1665413185; 1665685345; 1817997739; 1818891979; 1837168007; 1837945607;
  1961950873; 1962300777; 1971595021; 1971944957; 1990881897; 1993554491;
  2010053117; 2012607619; 2076275491; 2079293623; 2095446695; 2098346783;
  2392172327; 2393233571; 2401698867; 2402759175; 2430513267; 2430591527;
  2431573575; 2431652771; 2477911443; 2479322623; 2487438047; 2488848259;
  2506725843; 2507430065; 2525857247; 2526561421; 2602695785; 2602773997;
  2604105997; 2604185177; 2736189195; 2736539131; 2745716735; 2746066639;
  2765003595; 2767831709; 2784135935; 2786962597; 2851796869; 2853920761;
  2870929193; 2873051681; 3120314873; 3120392617; 3120664777; 3120742553
]%N.

Definition neighbours (w : N) : list N :=
  flat_map (fun i => let p := N.pow 3 (N.of_nat i) in let t := trit w i in
    [ (w - t * p + N.modulo (t + 1) 3 * p)%N ; (w - t * p + N.modulo (t + 2) 3 * p)%N ]) (seq 0 20).

Lemma code_len : length CODE = 120.
Proof. vm_compute. reflexivity. Qed.

Lemma neighbours_len : length (flat_map neighbours CODE) = 4800.
Proof. vm_compute. reflexivity. Qed.

Lemma code_pass_b : forallb (fun w => gp8b (word_chi w)) CODE = true.
Proof. vm_compute. reflexivity. Qed.

Lemma code_neigh_b : forallb (fun w => forallb (fun v => negb (gp8b (word_chi v))) (neighbours w)) CODE = true.
Proof. vm_compute. reflexivity. Qed.

Lemma neighbours_not_code : forallb (fun v => negb (existsb (N.eqb v) CODE)) (flat_map neighbours CODE) = true.
Proof. vm_compute. reflexivity. Qed.

Theorem code_GP : forall w, In w CODE -> GP 8 (word_chi w).
Proof.
  intros w H. apply gp8b_GP. exact (proj1 (forallb_forall _ _) code_pass_b w H).
Qed.

Theorem code_points : forall w, In w CODE -> realized7 8 (word_chi w) \/ realized4 8 (word_chi w).
Proof.
  intros w H. exact (RL7_LIFT_proof 8 (word_chi w) (code_GP w H)).
Qed.

Theorem neighbours_not_GP : forall w v, In w CODE -> In v (neighbours w) -> ~ GP 8 (word_chi v).
Proof.
  intros w v Hw Hv G.
  pose proof (proj1 (forallb_forall _ _) code_neigh_b w Hw) as A. cbv beta in A.
  pose proof (proj1 (forallb_forall _ _) A v Hv) as B. cbv beta in B.
  rewrite (GP_gp8b _ G) in B. cbn in B. discriminate B.
Qed.

Check code_GP.
Check code_points.
Check neighbours_not_GP.
Print Assumptions code_GP.
Print Assumptions code_points.
Print Assumptions neighbours_not_GP.
Print Assumptions neighbours_not_code.

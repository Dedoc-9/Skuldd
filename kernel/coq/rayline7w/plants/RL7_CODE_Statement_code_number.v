(* RL7_CODE_Statement.v: the ray line's word theorem, RL7_CODE (ruling RL-1 (b)). A CANDIDATE STATEMENT, scratch.

   Written by the builder (the assistant, Opus 5.5), 2026-12-14, by tools/mk_rl7w_statement.py, before any proof
   file of it existed. Its sha256 and the time are in FROZEN.txt beside it. Nobody but its author has read it; the
   lead reads it before any proof of it is started. It defines; it proves nothing and assumes nothing. A change to
   it is a new file with a new name.

   WHERE ITS PARTS COME FROM
     trit, t2r and word_chi are copied by the script, as text, from pioneer1's wordcheck/WordCheck.v (sha256
     22ec56465450921b3fcbbd56ebb03fa1381cc0dd8e530d076414df3b1a971d05). CODE is rendered by the script from pioneer1's sweep list runs/sweep-full-words-run1.txt (sha256
     4af8dc095d8320396842a2f171d218f1c61b2eea4c15c13be96b4da0fc997dee): 120 numbers, and the rendered block equals WordCheck.v's CODE byte for byte.
     ray, rmul, zero3, GP and realized7 are RAYLINE7_Statement.v's, imported; this file imports no proof file.

   THE MODEL
     trit w i       the i-th base-3 digit of w, lowest first.
     word_chi w     the table a word stands for, on things 0, 1, 2, ...: the pair (a, b) with 1 <= a < b and
                    b >= 3 is read at trit (b-1)(b-2)/2 - 1 + a - 1 of w (0 is +, 1 is -, 2 is |); every other pair
                    (a = 0, or the pair (1, 2)) is +. A word below 3^20 has 20 trits, one for each such pair with
                    b <= 7: a table on eight things in the normal form of Rayline7.v (chi 0 j = +, chi 1 2 = +).
     CODE           a list of 120 numbers.
     trit_dist v w  the number of positions i < 20 at which v and w have different trits.

   WHAT IS STATED
     RL7W_LIST      CODE has 120 entries, no entry twice, every entry below 3^20.
     RL7W_TEST      a number w below 3^20 stands for a table that passes the four-point test on eight things
                    (GP 8 of RAYLINE7_Statement.v) exactly when w is in CODE.
     RL7W_POINTS    every word of CODE stands for a table that comes from eight points over F_7 (realized7 8).
     RL7W_DIST      any two different words of CODE differ in at least 8 of their 20 trits.
     RL7_CODE       the four together.

   WHAT IT DOES NOT SAY
     - Nothing about a word at or above 3^20, about tables not in the normal form, or about n other than 8.
     - Not that 8 is the largest such distance bound, nor how many pairs are at distance 8.
     - Not that a program (the C sweep, the law, any backend) decodes a word as word_chi does or finds this list:
       the sweep and the law are records, measured, not checked by Coq.
     - Not that the 120 tables are pairwise different up to some symmetry; no count of classes.
     - Not that this is new mathematics.

   WHERE A PROOF OF IT STOPS
     At Coq's kernel and the standard library's definitions of nat, N, list, nth, existsb, filter, seq, In, NoDup,
     Forall and N's arithmetic; and at RAYLINE7_Statement.v's definitions.

   WHAT IT TRUSTS
     That the definitions above say what this header says. That is a reading, and only the author has done it. *)

From MKF.rayline7 Require Import RAYLINE7_Statement.
Require Import Coq.Lists.List Coq.Bool.Bool Coq.Arith.Arith Coq.NArith.NArith.
Import ListNotations.

Definition trit (w : N) (i : nat) : N := N.modulo (N.div w (N.pow 3 (N.of_nat i))) 3.

Definition t2r (t : N) : ray := match t with 0%N => Rp | 1%N => Rm | _ => Rb end.

Definition word_chi (w : N) (a b : nat) : ray :=
  if andb (Nat.ltb 0 a) (andb (Nat.ltb a b) (Nat.leb 3 b))
  then t2r (trit w ((b - 1) * (b - 2) / 2 - 1 + a - 1))
  else Rp.

Definition CODE : list N := [
  243177902; 243488941; 252665141; 253053941; 328873835; 329262635;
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

Definition trit_dist (v w : N) : nat :=
  length (filter (fun i => negb (N.eqb (trit v i) (trit w i))) (seq 0 20)).

Definition RL7W_LIST : Prop :=
  length CODE = 120 /\ NoDup CODE /\ Forall (fun w => (w < 3 ^ 20)%N) CODE.

Definition RL7W_TEST : Prop :=
  forall w : N, (w < 3 ^ 20)%N -> (GP 8 (word_chi w) <-> In w CODE).

Definition RL7W_POINTS : Prop :=
  forall w : N, In w CODE -> realized7 8 (word_chi w).

Definition RL7W_DIST : Prop :=
  forall v w : N, In v CODE -> In w CODE -> v <> w -> 8 <= trit_dist v w.

Definition RL7_CODE : Prop := RL7W_LIST /\ RL7W_TEST /\ RL7W_POINTS /\ RL7W_DIST.

(* Steps.v: exp32d, log32c, sin32c and cos32c as expressions over a record of steps. Definitions only: no statement, no
   proof, nothing assumed. Author: the assistant.

   A constant is a pair (m, e) and stands for m 2^e, which is a binary64 number for every pair below. A look into a list
   takes a value that is a whole number. The record holds the record OPS of IEEE64_Statement.v and three steps more: the
   change of sign, a constant, and the place that a whole number names. The same expressions are read twice: with the
   operations of IEEE 754 (ieee_steps), and with real numbers rounded to binary64 after each operation (model_steps). *)
From Coq Require Import Reals ZArith List.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.p32 Require Import Graphs.
From MKF.ieee64 Require Import IEEE64_Statement.
Import ListNotations.
Open Scope Z_scope.

Record STEPS (T : Type) : Type := Build_STEPS {
  s_ops : OPS T;
  s_neg : T -> T;
  s_dy : Z * Z -> T;       (* the constant m 2^e *)
  s_idx : T -> nat }.      (* the place in a list that a whole number names *)
Arguments s_ops {T} _.
Arguments s_neg {T} _ _.
Arguments s_dy {T} _ _.
Arguments s_idx {T} _ _.

(* the steps on real numbers, each rounded to a binary64 number *)
Definition model_steps : STEPS R := {|
  s_ops := model_ops; s_neg := Ropp; s_dy := fun p => F2R (Float radix2 (fst p) (snd p));
  s_idx := fun v => Z.to_nat (Ztrunc v) |}.

(* the steps of the standard, by Flocq *)
Definition ieee_steps : STEPS b64 := {|
  s_ops := ieee_ops; s_neg := @Bopp 53 1024;
  s_dy := fun p => binary_normalize 53 1024 prec64_gt_0 prec64_lt_emax mode_NE (fst p) (snd p) false;
  s_idx := fun v => Z.to_nat (Btrunc v) |}.

(* ---------------------------------------------------------------- the lists *)

Definition lg_c : list (Z * Z) := [(89, -6); (683, -9); (655, -9); (315, -8); (607, -9); (585, -9); (565, -9); (273,
  -8); (529, -9); (1, 0); (31, -5); (241, -8); (117, -7); (455, -9); (443, -9); (431, -9); (105, -7); (205, -8);
  (25, -5); (195, -8); (381, -9); (93, -7); (91, -7)].
Definition lg_th : list (Z * Z) := [(-2900540581311, -43); (-10139088756675, -45); (-2166571043157, -43);
  (-1824267421827, -43); (-5988526708317, -45); (-2344813610151, -44); (-866424892107, -43); (-2262156358429, -45);
  (-574627766475, -44); (0, 0); (279264503709, -43); (531112591387, -43); (395192314795, -42); (4152713135625, -45);
  (5093108679787, -45); (6059330645029, -45); (108890086647, -39); (1954205691649, -43); (8685616835821, -45);
  (4788204006207, -44); (10397870354577, -45); (5619485547633, -44); (750242429643, -41)].
Definition lg_tl : list (Z * Z) := [(-6338566937405397, -101); (-3426319415799089, -98); (-4855798583926859, -101);
  (4067993423327623, -99); (1437238221366851, -97); (-7620848019731427, -99); (5105894835866043, -100);
  (2002896953225999, -97); (-6587625399748563, -101); (0, 0); (4804592494827347, -99); (-8463208625552251, -99);
  (3957446566409881, -100); (4336810602179535, -101); (-6427991091422003, -101); (8291583864667519, -101);
  (6740179563904879, -99); (-2522526144730601, -99); (-73947313811981, -94); (-4948661879154171, -99);
  (589364157910753, -96); (1901672817314903, -100); (-1832656139000183, -97)].
Definition lg_q : list (Z * Z) := [(-1, -1); (6004799503160661, -54); (-1, -2); (3602879701896397, -54);
  (-6004799503160661, -55); (2573485501354569, -54); (-1, -3); (2001599834386887, -54); (-3602879701896397, -55)].
Definition sc_sh : list (Z * Z) := [(0, 0); (561485082816227, -52); (1114208378708655, -52); (1649544825507973,
  -52); (539785169252447, -50); (2635043860390159, -52); (3069828065642375, -52); (3456708630660817, -52);
  (3789648413623927, -52); (4063452000573159, -52); (2136923389055075, -51); (4417549606099791, -52);
  (4492318049973957, -52); (4496985373172947, -52)].
Definition sc_sl : list (Z * Z) := [(0, 0); (3259009189340223, -105); (-2862789145249367, -106); (-3225329726774119,
  -108); (-6625331668255357, -110); (-556589605066411, -103); (-5429003071149115, -106); (-5798307873880739, -107);
  (576619199634513, -108); (-99867072383977, -102); (273994374766893, -104); (-5812794409839531, -106);
  (7826061768627679, -106); (6607140971796097, -106)].
Definition sc_ch : list (Z * Z) := [(1, 0); (33292629, -25); (16255653, -24); (31222655, -25); (230053, -18);
  (27211407, -25); (6137851, -23); (21508285, -25); (18129537, -25); (14467883, -25); (10580463, -25); (3263969,
  -24); (2373547, -25); (-1817883, -25)].
Definition sc_cl : list (Z * Z) := [(0, 0); (2803133184380725, -79); (-4576355591254195, -82); (-4955068198983991,
  -79); (7157774500159215, -79); (-5478333231546393, -80); (7129802404225193, -79); (8817236305213439, -79);
  (-5275856682479053, -83); (8136577924057183, -81); (-524508579080661, -76); (-2909823867598083, -79);
  (-3393649453761351, -78); (30551731160047, -77)].
Definition sc_a : list (Z * Z) := [(-6004799503160661, -55); (4803839602528529, -59); (-3660068268593165, -64);
  (1626697008263629, -69)].
Definition sc_b : list (Z * Z) := [(-1, -1); (6004799503160661, -57); (-6405119470038039, -62); (3660068268593165,
  -67)].

(* a constant, by its place in a list *)
Definition look {T : Type} (s : STEPS T) (l : list (Z * Z)) (v : T) : T := s_dy s (nth (s_idx s v) l (0, 0)).
(* the nearest whole number, ties to even, for values below 2^51 *)
Definition whole {T : Type} (s : STEPS T) (v : T) : T :=
  o_sub (s_ops s) (o_add (s_ops s) v (s_dy s (3, 51))) (s_dy s (3, 51)).
(* c0 + r (c1 + r (... )), by the library's recursor for lists: h stands for the value of the tail t *)
Definition horner {T : Type} (s : STEPS T) (l : list (Z * Z)) (r : T) : T :=
  list_rect (fun _ : list (Z * Z) => T) (s_dy s (0, 0))
    (fun (c : Z * Z) (t : list (Z * Z)) (h : T) =>
       match t with [] => s_dy s c | _ :: _ => o_add (s_ops s) (s_dy s c) (o_mul (s_ops s) r h) end) l.

(* log32c: the largest n of 0 to 511 with 181 2^(n - 157) at most x (0 if there is none), by nine comparisons that move
   n; then x = m 2^(n - 149) with m from 181/256 to 181/128 *)
Definition lg_find {T : Type} (s : STEPS T) (x : T) : T :=
  let add := o_add (s_ops s) in
  let k := s_dy s in
  fold_left (fun n d => let n' := add n (k (d, 0)) in
    o_sel_le (s_ops s) (k (181, Z.of_nat (s_idx s n') - 157)) x n' n)
    [256; 128; 64; 32; 16; 8; 4; 2; 1] (k (0, 0)).
Definition lg_parts {T : Type} (s : STEPS T) (x : T) : T * T :=
  let add := o_add (s_ops s) in
  let sub := o_sub (s_ops s) in
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  let look := look s in
  let whole := whole s in
  let n := lg_find s x in let m := mul x (k (1, 149 - Z.of_nat (s_idx s n))) in let e := sub n (k (149, 0)) in
  let j := sub (whole (mul m (k (32, 0)))) (k (23, 0)) in
  let r := sub (mul m (look lg_c j)) (k (1, 0)) in
  (add (add (mul e (k (12193974156573, -44))) (look lg_th j)) r,
   add (mul (mul r r) (horner s lg_q r)) (add (mul e (k (-18462030399885, -93))) (look lg_tl j))).
(* the binary32 number nearest to a + b, rounded once: where the binary64 sum y is a tie, the part it lost decides. That
   is proved (OneRound.v) for |b| at most |a|, b zero or at least 2^-700 in size, and used only so. *)
Definition narrow2 {T : Type} (s : STEPS T) (a b : T) : T :=
  let add := o_add (s_ops s) in
  let sub := o_sub (s_ops s) in
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  let nar := G_narrow T (s_ops s) in let y := add a b in let f := nar y in let g := add y (sub y f) in
  let g' := o_sel_le (s_ops s) (nar g) g (o_sel_le (s_ops s) g (nar g) g f) f in
  o_sel_lt (s_ops s) (k (0, 0)) (mul (add (sub a y) b) (sub y f)) g' f.
Definition G_log32c {T : Type} (s : STEPS T) (x : T) : T :=
  let (a, b) := lg_parts s x in narrow2 s a b.
(* the core of sin32c and cos32c: sin (h + l) for h from 0 to a little above pi/2 *)
Definition sc_core {T : Type} (s : STEPS T) (h l : T) : T * T :=
  let add := o_add (s_ops s) in
  let sub := o_sub (s_ops s) in
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  let look := look s in
  let whole := whole s in
  let n := whole (mul h (k (8, 0))) in let r := sub h (mul n (k (1, -3))) in
  let t := add r l in let z := mul t t in let c := add (look sc_ch n) (look sc_cl n) in
  (add (look sc_sh n) (mul (look sc_ch n) r),
   add (add (mul c (mul (mul t z) (horner s sc_a z))) (mul (look sc_sh n) (mul z (horner s sc_b z))))
       (add (add (mul c l) (mul (look sc_cl n) r)) (look sc_sl n))).
Definition turn {T : Type} (s : STEPS T) (p : T * T) : T * T :=
  let (a, b) := p in (s_neg s a, s_neg s b).
Definition sel_le2 {T : Type} (s : STEPS T) (x y : T) (p q : T * T) : T * T :=
  let (a, b) := p in let (c, d) := q in
  (o_sel_le (s_ops s) x y a c, o_sel_le (s_ops s) x y b d).
Definition sel_lt2 {T : Type} (s : STEPS T) (x y : T) (p q : T * T) : T * T :=
  let (a, b) := p in let (c, d) := q in
  (o_sel_lt (s_ops s) x y a c, o_sel_lt (s_ops s) x y b d).
(* for |x| above 2^-12; at most 2^-12 the answer is x *)
Definition sin_parts {T : Type} (s : STEPS T) (x : T) : T * T :=
  let k := s_dy s in
  let p := sc_core s (o_abs (s_ops s) x) (k (0, 0)) in sel_lt2 s x (k (0, 0)) (turn s p) p.
Definition cos_parts {T : Type} (s : STEPS T) (x : T) : T * T :=
  let sub := o_sub (s_ops s) in
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  let y := o_abs (s_ops s) x in let z := mul y y in let h := sub (k (105414357, -26)) y in
  sel_le2 s y (k (1, -4)) (k (1, 0), mul z (horner s sc_b z))
    (sel_lt2 s h (k (0, 0)) (turn s (sc_core s (s_neg s h) (k (-4797470175798835, -82))))
       (sc_core s h (k (4797470175798835, -82)))).
Definition G_sin32c {T : Type} (s : STEPS T) (x : T) : T :=
  let k := s_dy s in
  let (a, b) := sin_parts s x in o_sel_le (s_ops s) (o_abs (s_ops s) x) (k (1, -12)) x (narrow2 s a b).
Definition G_cos32c {T : Type} (s : STEPS T) (x : T) : T :=
  let (a, b) := cos_parts s x in narrow2 s a b.

(* ---------------------------------------------------------------- exp32d
   e^x = 2^q 2^(j/32) e^r: n is the whole number nearest to 32 x / ln 2, n = 32 q + j, and r = x - n (ln 2) / 32. A list
   and a power of two are entered at n + 4832 = 32 (q + 151) + j, which is not negative for x in
   the range of the statement. *)
(* 2^(j/32) = ex_h + ex_l, and 1/2!, 1/3!, ... 1/7! *)
Definition ex_h : list (Z * Z) := [(1, 0); (1150553904472413, -50); (4702991017412879, -52); (4805973110840145,
  -52); (4911210218475899, -52); (2509375859350741, -51); (641081008892999, -49); (5240950840352481, -52);
  (5355712719992597, -52); (5472987557571019, -52); (2796415189850641, -51); (5715297417922861, -52);
  (5840446135085607, -52); (2984167626155969, -51); (6099024776549417, -52); (6232576028726661, -52);
  (6369051672525773, -52); (1627128935946205, -50); (6651033680544135, -52); (6796672353750547, -52);
  (6945500098633947, -52); (7097586746770917, -52); (453312728678153, -48); (7411823758157149, -52);
  (7574121564787629, -52); (7739973230616135, -52); (1977364143756455, -50); (8082651121422441, -52);
  (8259638134547591, -52); (8440500658608991, -52); (4312661778122861, -51); (137721774192917, -46)].
Definition ex_l : list (Z * Z) := [(0, 0); (8290191583589477, -107); (6938117195718923, -106); (-3204561479290269,
  -105); (-2471843284632891, -106); (2111455317498127, -104); (7230932696630643, -106); (6213240076702293, -107);
  (1615297279451321, -105); (-3128614696613233, -105); (1889520471254959, -105); (432896738261005, -107);
  (4118546547614065, -107); (-4638556587900077, -107); (6247751575029677, -106); (-5492891627598999, -106);
  (-3921520054841899, -105); (-4906328082905753, -107); (-5653104372783407, -107); (-1030808165066331, -103);
  (6449672235666215, -106); (-1644808735907759, -107); (4008971198855519, -107); (-8214927500984801, -106);
  (6651827183275137, -106); (-6008072956062779, -108); (4803102885562589, -107); (5915148445895131, -108);
  (5327146039588615, -107); (-1241843954488023, -104); (-8615923835218067, -106); (7269838508040587, -106)].
Definition ex_q : list (Z * Z) := [(1, -1); (6004799503160661, -55); (6004799503160661, -57); (4803839602528529,
  -59); (6405119470038039, -62); (3660068268593165, -64)].

(* the whole number nearest to 32 x / ln 2, and its place in the lists *)
Definition ex_n {T : Type} (s : STEPS T) (x : T) : T :=
  let add := o_add (s_ops s) in
  let sub := o_sub (s_ops s) in
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  sub (add (mul x (k (3248660424278399, -46))) (k (3, 51))) (k (3, 51)).
Definition ex_at {T : Type} (s : STEPS T) (x : T) : nat :=
  let add := o_add (s_ops s) in
  let k := s_dy s in
  s_idx s (add (ex_n s x) (k (151, 5))).
(* what is left of x *)
Definition ex_r {T : Type} (s : STEPS T) (x : T) : T :=
  let sub := o_sub (s_ops s) in
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  let n := ex_n s x in sub (sub x (mul n (k (381061692393, -44)))) (mul n (k (-1707311890663821, -98))).
(* 2^(j/32) e^r *)
Definition ex_m {T : Type} (s : STEPS T) (x : T) : T :=
  let add := o_add (s_ops s) in
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  let r := ex_r s x in let j := Nat.modulo (ex_at s x) 32 in
  let h := k (nth j ex_h (0, 0)) in let l := k (nth j ex_l (0, 0)) in
  add h (add (mul h (add r (mul (mul r r) (horner s ex_q r)))) l).
Definition ex_core {T : Type} (s : STEPS T) (x : T) : T :=
  let mul := o_mul (s_ops s) in
  let k := s_dy s in
  mul (ex_m s x) (k (1, Z.of_nat (Nat.div (ex_at s x) 32) - 151)).
Definition G_exp32d {T : Type} (s : STEPS T) (x : T) : T :=
  G_narrow T (s_ops s) (ex_core s x).

(* ---------------------------------------------------------------- the four on real numbers *)
Definition g_exp32d : R -> R := G_exp32d model_steps.
Definition g_log32c : R -> R := G_log32c model_steps.
Definition g_sin32c : R -> R := G_sin32c model_steps.
Definition g_cos32c : R -> R := G_cos32c model_steps.

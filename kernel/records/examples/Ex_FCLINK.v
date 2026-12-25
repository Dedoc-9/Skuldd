(* Ex_FCLINK.v: plain examples of what the statement FCLINK says (kernel/coq/fclink/FCLINK_Statement.v).

   Each fact of EX_FCLINK is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the reader on the text or the function on the
   number. If no input met a condition of the statement, or if a part of it said nothing, this file would not compile.

   What it is about. The statement ties a line of C text to the computation that FLOOR32 is about. Its first part says
   which text Coq prints for the floor and for the ceiling. Its second part says that the printed text and the
   computation agree under every reading of the text that goes operation by operation. Its other two parts are the
   statements FLOOR32 and CEIL32.

   How to read the facts. To show that such a reading exists and what follows from it, this file defines a small one.
   answer line v reads the characters of a line of C such as static double mk_floor32(double x) { return
   (x + 0x10000000000000p-52); } from left to right, takes + - * fabs <= < and ? : as the IEEE binary64 operations, and
   gives the number that is returned for x = v (here v + 1). The reader belongs to this file, not to the statement.
   That a C compiler reads the line in the same way is not shown. *)
From Coq Require Import String Ascii List ZArith Reals Lia Lra.
From Flocq Require Import Core BinarySingleNaN.
From MKF.f32 Require Import F32_Statement.
From MKF.ieee64 Require Import IEEE64_Statement.
From MKF.sincos32i Require Import SINCOS32_IEEE_Statement.
From MKF.floor32 Require Import FLOOR32_Statement.
From MKF.ceil32 Require Import CEIL32_Statement.
From MKF.fclink Require Import CPrint KernelText FCLINK_Statement.
From Examples Require Import Numbers.
Import ListNotations.
Open Scope string_scope.
Open Scope list_scope.

(* 1. The numbers. A binary64 number is a sign (true is minus), a whole number m and an exponent e: m * 2^e. Beside
   each number: its value, and its 32 bits as a binary32 number, in base 16. *)
Definition plus_zero : b64 := @B754_zero 53 1024 false.                                   (* +0, bits 00000000 *)
Definition minus_zero : b64 := @B754_zero 53 1024 true.                                   (* -0, bits 80000000 *)
Definition minus_half : b64 := @B754_finite 53 1024 true 4503599627370496 (-53) eq_refl.  (* -0.5, bits BF000000 *)
Definition one : b64 := @B754_finite 53 1024 false 4503599627370496 (-52) eq_refl.        (* 1, bits 3F800000 *)
Definition minus_one : b64 := @B754_finite 53 1024 true 4503599627370496 (-52) eq_refl.   (* -1, bits BF800000 *)
Definition two : b64 := @B754_finite 53 1024 false 4503599627370496 (-51) eq_refl.        (* 2, bits 40000000 *)
Definition two_and_half : b64 := @B754_finite 53 1024 false 5629499534213120 (-51) eq_refl.  (* 2.5, bits 40200000 *)
Definition three : b64 := @B754_finite 53 1024 false 6755399441055744 (-51) eq_refl.      (* 3, bits 40400000 *)
Definition two_to_23 : b64 := @B754_finite 53 1024 false 4503599627370496 (-29) eq_refl.  (* 8388608, bits 4B000000 *)
Definition shift : b64 := @B754_finite 53 1024 false 6755399441055744 0 eq_refl.
  (* 6755399441055744, bits 59C00000, which is 1.5 * 2^52 *)
Definition a_nan : b64 := @B754_nan 53 1024.  (* NaN (not a number), bits 7FC00000 and others *)

(* 2. The reader. It goes through the characters and keeps a list, newest first, of what it has read: numbers, signs
   and words. A closing bracket works out the operation that it closes. *)
Inductive item : Set :=
  | Num (b : b64) | Bracket | Fabs | Plus | Minus | Times | At_most | Below | Then | Else
  | Static | Double | Body | Return | Semicolon | Finish | Other (w : string).

Definition words : list (string * item) :=
  [("0.0", Num plus_zero); ("0x10000000000000p-52", Num one); ("0x18000000000000p0", Num shift);
   ("0x10000000000000p-29", Num two_to_23); ("fabs", Fabs); ("+", Plus); ("-", Minus); ("*", Times); ("<=", At_most);
   ("<", Below); ("?", Then); (":", Else); ("static", Static); ("double", Double); ("{", Body); ("return", Return);
   ("}", Finish)].
Definition item_of (v : b64) (w : string) : item :=
  if String.eqb w "x" then Num v
  else match find (fun p => String.eqb w (fst p)) words with Some p => snd p | None => Other w end.

Definition close (st : list item) : list item :=
  match st with
  | Num b :: Plus :: Num a :: Bracket :: r => Num (@Bplus 53 1024 prec64_gt_0 prec64_lt_emax mode_NE a b) :: r
  | Num b :: Minus :: Num a :: Bracket :: r => Num (@Bminus 53 1024 prec64_gt_0 prec64_lt_emax mode_NE a b) :: r
  | Num b :: Times :: Num a :: Bracket :: r => Num (@Bmult 53 1024 prec64_gt_0 prec64_lt_emax mode_NE a b) :: r
  | Num a :: Bracket :: Fabs :: r => Num (Babs a) :: r
  | Num d :: Else :: Num c :: Then :: Num b :: At_most :: Num a :: Bracket :: r => Num (if Bleb a b then c else d) :: r
  | Num d :: Else :: Num c :: Then :: Num b :: Below :: Num a :: Bracket :: r => Num (if Bltb a b then c else d) :: r
  | [Num _; Double; Bracket; Other _; Double; Static] => []         (* the heading: static double name(double x) *)
  | _ => Other "?" :: st                                            (* nothing else is understood *)
  end.

Definition state : Set := (list item * string)%type.                (* what was read, and the word being read *)
Definition flush (v : b64) (q : state) : state :=
  if String.eqb (snd q) "" then (fst q, "") else (item_of v (snd q) :: fst q, "").
Definition step (v : b64) (q : state) (c : ascii) : state :=
  if Ascii.eqb c " " then flush v q
  else if Ascii.eqb c "(" then (Bracket :: fst (flush v q), "")
  else if Ascii.eqb c ")" then (close (fst (flush v q)), "")
  else if Ascii.eqb c ";" then (Semicolon :: fst (flush v q), "")
  else (fst q, (snd q ++ String c "")%string).
Definition read (v : b64) (s : string) (q : state) : state := fold_left (step v) (list_ascii_of_string s) q.
Definition answer (line : string) (v : b64) : option b64 :=
  match fst (flush v (read v line ([], ""))) with
  | [Finish; Semicolon; Num r; Return; Body] => Some r
  | _ => None
  end.

(* 3. The facts, part by part of the statement. *)
Definition EX_FCLINK : Prop := FCLINK ->
  let floor32 := T_floor32 b64 tieee_ops in
  let ceil32 := T_ceil32 b64 tieee_ops in
  let floor_line := c_fun1 "mk_floor32" (T_floor32 string tprint "x") in       (* the text that Coq prints *)
  let ceil_line := c_fun1 "mk_ceil32" (T_ceil32 string tprint "x") in
  (* FC_TEXT: the text that Coq prints for the floor is this line of C, character by character. ++ joins two texts;
     n is the text for the whole number nearest to x, y the text for n or n - 1, whichever is the whole number just
     below or at x, and z the text for n or n + 1, the one just above or at x, which the ceiling uses. *)
  (let n := "((x + 0x18000000000000p0) - 0x18000000000000p0)"%string in
   let y := ("(x < " ++ n ++ " ? (" ++ n ++ " - 0x10000000000000p-52) : " ++ n ++ ")")%string in
   let z := ("(" ++ n ++ " < x ? (" ++ n ++ " + 0x10000000000000p-52) : " ++ n ++ ")")%string in
   floor_line = ("static double mk_floor32(double x) { return (0x10000000000000p-29 <= fabs(x) ? x : (fabs(" ++ y ++
                 ") <= 0.0 ? (x * 0.0) : " ++ y ++ ")); }")%string /\
   ceil_line = ("static double mk_ceil32(double x) { return (0x10000000000000p-29 <= fabs(x) ? x : (fabs(" ++ z ++
                ") <= 0.0 ? (x * 0.0) : " ++ z ++ ")); }")%string) /\
  (* FC_PARAM: reading the printed line at x = 2.5 gives what the computation gives for 2.5, and at NaN for NaN. *)
  (answer floor_line two_and_half = Some (floor32 two_and_half) /\ answer floor_line a_nan = Some (floor32 a_nan) /\
   answer ceil_line two_and_half = Some (ceil32 two_and_half) /\ answer ceil_line a_nan = Some (ceil32 a_nan)) /\
  (* FLOOR32, the third part: the computation gives 2 for 2.5 (Ex_FLOOR32.v holds more). *)
  floor32 two_and_half = two /\
  (* CEIL32, the fourth part: the computation gives 3 for 2.5 (Ex_CEIL32.v holds more). *)
  ceil32 two_and_half = three /\
  (* All four together: the line of C kept in fclink/KernelText.v, read at 2.5, -0.5, -0 and NaN, gives the floor. *)
  (answer floor32_c_text two_and_half = Some two /\ answer floor32_c_text minus_half = Some minus_one /\
   answer floor32_c_text minus_zero = Some minus_zero /\ answer floor32_c_text a_nan = Some a_nan) /\
  (* And the other line gives the ceiling: 3 for 2.5, -0 for -0.5, -0 for -0, NaN for NaN. *)
  (answer ceil32_c_text two_and_half = Some three /\ answer ceil32_c_text minus_half = Some minus_zero /\
   answer ceil32_c_text minus_zero = Some minus_zero /\ answer ceil32_c_text a_nan = Some a_nan).

(* 4. The reader goes operation by operation: this is the condition of FC_PARAM. *)
Definition says (v : b64) (s : string) (b : b64) : Prop :=
  forall st : list item, flush v (read v s (st, "")) = (Num b :: st, "").

Lemma read_app (v : b64) (s t : string) (q : state) : read v (s ++ t) q = read v t (read v s q).
Proof. revert q. induction s as [| c s I]; intro q; [reflexivity | exact (I (step v q c))]. Qed.
Lemma read_open (v : b64) (st : list item) : read v "(" (st, "") = (Bracket :: st, "").
Proof. reflexivity. Qed.
Lemma read_fabs (v : b64) (st : list item) : read v "fabs(" (st, "") = (Bracket :: Fabs :: st, "").
Proof. reflexivity. Qed.
Lemma read_close (v : b64) (q : state) : read v ")" q = (close (fst (flush v q)), "").
Proof. reflexivity. Qed.
Lemma read_word (v : b64) (q : state) :
  read v " + " q = (Plus :: fst (flush v q), "") /\ read v " - " q = (Minus :: fst (flush v q), "") /\
  read v " * " q = (Times :: fst (flush v q), "") /\ read v " <= " q = (At_most :: fst (flush v q), "") /\
  read v " < " q = (Below :: fst (flush v q), "") /\ read v " ? " q = (Then :: fst (flush v q), "") /\
  read v " : " q = (Else :: fst (flush v q), "").
Proof.
  destruct q as [st [| c w]]; refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))); reflexivity.
Qed.

Lemma says_two (v : b64) (a b s : string) (a' b' : b64) (i : item) (r : b64) :
  (forall q : state, read v s q = (i :: fst (flush v q), "")) ->
  (forall st : list item, close (Num b' :: i :: Num a' :: Bracket :: st) = Num r :: st) ->
  says v a a' -> says v b b' -> says v ("(" ++ a ++ s ++ b ++ ")") r.
Proof.
  intros S C A B st. rewrite read_app, read_app, read_app, read_app, read_close, S, read_open, A. simpl (fst _).
  rewrite B. simpl (fst _). rewrite C. reflexivity.
Qed.
Lemma says_abs (v : b64) (a : string) (a' : b64) : says v a a' -> says v ("fabs(" ++ a ++ ")") (Babs a').
Proof. intros A st. rewrite read_app, read_app, read_close, read_fabs, A. reflexivity. Qed.
Lemma says_choice (v : b64) (a b c d s : string) (a' b' c' d' : b64) (i : item) (r : b64) :
  (forall q : state, read v s q = (i :: fst (flush v q), "")) ->
  (forall st : list item, close (Num d' :: Else :: Num c' :: Then :: Num b' :: i :: Num a' :: Bracket :: st) =
     Num r :: st) ->
  says v a a' -> says v b b' -> says v c c' -> says v d d' ->
  says v ("(" ++ a ++ s ++ b ++ " ? " ++ c ++ " : " ++ d ++ ")") r.
Proof.
  intros S K A B C D st. rewrite !read_app, read_close, S, read_open, A. simpl (fst _).
  rewrite (proj1 (proj2 (proj2 (proj2 (proj2 (proj2 (read_word v _))))))), B. simpl (fst _).
  rewrite (proj2 (proj2 (proj2 (proj2 (proj2 (proj2 (read_word v _))))))), C. simpl (fst _).
  rewrite D. simpl (fst _). rewrite K. reflexivity.
Qed.

Lemma reader_goes_by_operations (v : b64) : FC_FIELDS string b64 tprint tieee_ops (says v).
Proof.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _))))))))).
  - intro st. vm_compute. reflexivity.
  - intro st. vm_compute. reflexivity.
  - intro st. vm_compute. reflexivity.
  - intro st. vm_compute. reflexivity.
  - intros a a' b b' A B. refine (says_two v a b " + " a' b' Plus _ _ _ A B); [| reflexivity].
    intro q. exact (proj1 (read_word v q)).
  - intros a a' b b' A B. refine (says_two v a b " - " a' b' Minus _ _ _ A B); [| reflexivity].
    intro q. exact (proj1 (proj2 (read_word v q))).
  - intros a a' b b' A B. refine (says_two v a b " * " a' b' Times _ _ _ A B); [| reflexivity].
    intro q. exact (proj1 (proj2 (proj2 (read_word v q)))).
  - intros a a' A. exact (says_abs v a a' A).
  - intros a a' b b' c c' d d' A B C D. refine (says_choice v a b c d " <= " a' b' c' d' At_most _ _ _ A B C D);
      [| reflexivity]. intro q. exact (proj1 (proj2 (proj2 (proj2 (read_word v q))))).
  - intros a a' b b' c c' d d' A B C D. refine (says_choice v a b c d " < " a' b' c' d' Below _ _ _ A B C D);
      [| reflexivity]. intro q. exact (proj1 (proj2 (proj2 (proj2 (proj2 (read_word v q)))))).
Qed.

(* A whole line: the heading is read, then the body, then the end. *)
Lemma line_says (v r : b64) (body : string) : says v body r ->
  answer (c_fun1 "mk_floor32" body) v = Some r /\ answer (c_fun1 "mk_ceil32" body) v = Some r.
Proof.
  intro B.
  assert (T : forall q : state, fst (flush v (read v "; }" q)) = Finish :: Semicolon :: fst (flush v q)) by
    (intros [st [| c w]]; reflexivity).
  unfold answer, c_fun1. refine (conj _ _).
  - rewrite !read_app, T.
    replace (read v "(double x) { return " (read v "mk_floor32" (read v "static double " ([], "")))) with
      ([Return; Body], "") by reflexivity.
    rewrite B. reflexivity.
  - rewrite !read_app, T.
    replace (read v "(double x) { return " (read v "mk_ceil32" (read v "static double " ([], "")))) with
      ([Return; Body], "") by reflexivity.
    rewrite B. reflexivity.
Qed.

(* 5. Each part of the statement. *)
Lemma param_says : FC_PARAM -> forall v : b64,
  answer (c_fun1 "mk_floor32" (T_floor32 string tprint "x")) v = Some (T_floor32 b64 tieee_ops v) /\
  answer (c_fun1 "mk_ceil32" (T_ceil32 string tprint "x")) v = Some (T_ceil32 b64 tieee_ops v).
Proof.
  intros P v. destruct (P (says v) v (reader_goes_by_operations v)) as [F C]; [intro st; reflexivity |].
  exact (conj (proj1 (line_says v _ _ F)) (proj2 (line_says v _ _ C))).
Qed.

Lemma text_says : FC_TEXT ->
  let n := "((x + 0x18000000000000p0) - 0x18000000000000p0)"%string in
  let y := ("(x < " ++ n ++ " ? (" ++ n ++ " - 0x10000000000000p-52) : " ++ n ++ ")")%string in
  let z := ("(" ++ n ++ " < x ? (" ++ n ++ " + 0x10000000000000p-52) : " ++ n ++ ")")%string in
  c_fun1 "mk_floor32" (T_floor32 string tprint "x") =
    ("static double mk_floor32(double x) { return (0x10000000000000p-29 <= fabs(x) ? x : (fabs(" ++ y ++
     ") <= 0.0 ? (x * 0.0) : " ++ y ++ ")); }")%string /\
  c_fun1 "mk_ceil32" (T_ceil32 string tprint "x") =
    ("static double mk_ceil32(double x) { return (0x10000000000000p-29 <= fabs(x) ? x : (fabs(" ++ z ++
     ") <= 0.0 ? (x * 0.0) : " ++ z ++ ")); }")%string.
Proof. intros [F C]. cbv zeta. rewrite F, C. refine (conj _ _); vm_compute; reflexivity. Qed.

(* What FLOOR32 and CEIL32 say at the four inputs, through their parts FL_IEEE and CL_IEEE: the right sides of those
   are Flocq's own function; that is what is run here, not floor32 or ceil32. *)
Lemma two_and_half_format : format32 (B2R two_and_half).
Proof.
  replace (B2R two_and_half) with (IZR 5 * bpow radix2 (-1))%R by (unfold two_and_half, B2R, F2R; simpl; lra).
  apply dy32; lia.
Qed.
Lemma minus_half_format : format32 (B2R minus_half).
Proof.
  replace (B2R minus_half) with (IZR (-1) * bpow radix2 (-1))%R by (unfold minus_half, B2R, F2R; simpl; lra).
  apply dy32; lia.
Qed.
Lemma floor_says : FLOOR32 ->
  let floor32 := T_floor32 b64 tieee_ops in
  floor32 two_and_half = two /\ floor32 minus_half = minus_one /\ floor32 minus_zero = minus_zero /\
  floor32 a_nan = a_nan.
Proof.
  intros [_ [_ [_ [_ I]]]]. cbv zeta. refine (conj _ (conj _ (conj _ _))).
  - rewrite (I two_and_half (or_intror two_and_half_format)). apply B2SF_inj. vm_compute. reflexivity.
  - rewrite (I minus_half (or_intror minus_half_format)). apply B2SF_inj. vm_compute. reflexivity.
  - rewrite (I minus_zero (or_intror (generic_format_0 _ _))). apply B2SF_inj. vm_compute. reflexivity.
  - rewrite (I a_nan (or_introl eq_refl)). apply B2SF_inj. vm_compute. reflexivity.
Qed.
Lemma ceiling_says : CEIL32 ->
  let ceil32 := T_ceil32 b64 tieee_ops in
  ceil32 two_and_half = three /\ ceil32 minus_half = minus_zero /\ ceil32 minus_zero = minus_zero /\
  ceil32 a_nan = a_nan.
Proof.
  intros [_ [_ [_ [_ I]]]]. cbv zeta. refine (conj _ (conj _ (conj _ _))).
  - rewrite (I two_and_half (or_intror two_and_half_format)). apply B2SF_inj. vm_compute. reflexivity.
  - rewrite (I minus_half (or_intror minus_half_format)). apply B2SF_inj. vm_compute. reflexivity.
  - rewrite (I minus_zero (or_intror (generic_format_0 _ _))). apply B2SF_inj. vm_compute. reflexivity.
  - rewrite (I a_nan (or_introl eq_refl)). apply B2SF_inj. vm_compute. reflexivity.
Qed.

(* 6. All of them, from the statement. *)
Theorem ex_FCLINK : EX_FCLINK.
Proof.
  intros [T [P [F C]]]. cbv zeta. pose proof (param_says P) as A. destruct (floor_says F) as [F1 [F2 [F3 F4]]].
  destruct (ceiling_says C) as [C1 [C2 [C3 C4]]]. refine (conj (text_says T) (conj _ (conj F1 (conj C1 (conj _ _))))).
  - exact (conj (proj1 (A two_and_half)) (conj (proj1 (A a_nan)) (conj (proj2 (A two_and_half)) (proj2 (A a_nan))))).
  - rewrite <- (proj1 T). refine (conj _ (conj _ (conj _ _))); rewrite (proj1 (A _));
      [rewrite F1 | rewrite F2 | rewrite F3 | rewrite F4]; reflexivity.
  - rewrite <- (proj2 T). refine (conj _ (conj _ (conj _ _))); rewrite (proj2 (A _));
      [rewrite C1 | rewrite C2 | rewrite C3 | rewrite C4]; reflexivity.
Qed.
Print Assumptions ex_FCLINK.

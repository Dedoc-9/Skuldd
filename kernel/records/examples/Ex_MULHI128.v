(* Ex_MULHI128.v: plain examples of what the statement MULHI128 says (kernel/coq/mulhi128/MULHI128_Statement.v).

   Each fact of EX_MULHI128 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by running the program or the texts. If the statement said
   nothing, or if a part of it did, this file would not compile.

   What it is about. The product of two whole numbers of 128 bits has up to 256 bits. The program mulhi128_program
   gives the upper 128 of them, in small steps on 32-bit words. Printers in Coq wrote it down as a text in four
   programming languages: C, Rust, Python and Orlog. The statement says that the program gives that upper half, and that
   each text, read by a meaning that is written down in the folder, gives what the program gives.

   How to read the facts. A 128-bit number is a list of eight limbs of 16 bits, the lowest first. eval gives what the
   program gives on the sixteen limbs of two numbers. c_run, r_run, p_run and l_call give what the C, the Rust, the
   Python and the Orlog text give; Some r is an answer, None would say that the text has no meaning there. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Mulhi_Statement PC_Print PC_Print_Law2.
From MKF.mulhi128 Require Import PC_Read PC_Read_C PC_Read_RP PC_Read_L PC_Program.
From MKF.mulhi128 Require Import PC_File_w32 PC_File_c PC_File_rs PC_File_py PC_File_orl MULHI128_Statement.
Import ListNotations.
Open Scope Z_scope.

(* 1. The numbers. *)
Definition largest : list Z := [65535; 65535; 65535; 65535; 65535; 65535; 65535; 65535].          (* 2^128 - 1 *)
Definition largest_high : list Z := [65534; 65535; 65535; 65535; 65535; 65535; 65535; 65535].     (* 2^128 - 2 *)
Definition two_64 : list Z := [0; 0; 0; 0; 1; 0; 0; 0].                                           (* 2^64 *)
Definition just_one : list Z := [1; 0; 0; 0; 0; 0; 0; 0].                                         (* 1 *)
Definition ten_38 : list Z := [0; 0; 8768; 2442; 50298; 23174; 19624; 19259].                     (* 10^38 *)
Definition ten_76_high : list Z := [10617; 59493; 46251; 1892; 5557; 4505; 52391; 5659].
(* 29387358770557187699218413430556141945: 10^76 divided by 2^128, without the rest *)
Definition full_words : list Z := repeat 4294967295 16.     (* sixteen words with all 32 bits set; they are no limbs *)
Definition blank_out : list Z := repeat 0 8.                (* what stands in the places of the results before a call *)

(* 2. The facts, part by part of the statement. *)
Definition EX_MULHI128 : Prop := MULHI128 ->
  (* (2^128 - 1) * (2^128 - 1) = 2^256 - 2^129 + 1: its upper half is 2^128 - 2. *)
  eval mulhi128_program (largest ++ largest) = largest_high /\
  (* 2^64 * 2^64 = 2^128: the upper half is 1, the lower one 0. *)
  eval mulhi128_program (two_64 ++ two_64) = just_one /\
  (* 10^38 * 10^38 = 10^76. *)
  eval mulhi128_program (ten_38 ++ ten_38) = ten_76_high /\
  (* The program written out, and the four printed texts, have as many bytes as their files. *)
  Z.of_nat (length (serialize mulhi128_program)) = 7572 /\
  Z.of_nat (length (print_c prog_name sha_program sha_contract sha_printer mulhi128_program)) = 13839 /\
  Z.of_nat (length (print_rust prog_name sha_program sha_contract sha_printer mulhi128_program)) = 15378 /\
  Z.of_nat (length (print_py prog_name sha_program sha_contract sha_printer mulhi128_program)) = 11097 /\
  Z.of_nat (length (print_law prog_name sha_program sha_contract sha_law_printer law_rows mulhi128_program)) = 175985 /\
  (* The C text, read as the tree c_tree mulhi128_program: the tree's text is as long as the file; it gives the upper
     half of 10^76; and it follows the program also on words that are no limbs. *)
  Z.of_nat (length (c_text prog_name sha_program sha_contract sha_printer (c_tree mulhi128_program))) = 13839 /\
  c_run (c_tree mulhi128_program) (ten_38 ++ ten_38) = Some ten_76_high /\
  c_run (c_tree mulhi128_program) full_words = Some (eval mulhi128_program full_words) /\
  (* The same of the Rust text and of the Python text. *)
  Z.of_nat (length (r_text prog_name sha_program sha_contract sha_printer (r_tree mulhi128_program))) = 15378 /\
  r_run (r_tree mulhi128_program) (ten_38 ++ ten_38) = Some ten_76_high /\
  Z.of_nat (length (p_text prog_name sha_program sha_contract sha_printer (p_tree mulhi128_program))) = 11097 /\
  p_run (p_tree mulhi128_program) (ten_38 ++ ten_38) = Some ten_76_high /\
  (* The same of the Orlog text. Its procedure works on names: nm gives a list the names 0, 1, 2 and so on. After the
     call the inputs are as they were, the results stand in the places that held 0, and nothing has been printed. *)
  Z.of_nat (length (l_text prog_name sha_program sha_contract sha_law_printer mulhi128_program
                      (l_tree law_rows mulhi128_program))) = 175985 /\
  l_call (l_tree law_rows mulhi128_program) (mk_store (nm (ten_38 ++ ten_38)) (nm blank_out) []) =
    Some (mk_store (nm (ten_38 ++ ten_38)) (nm ten_76_high) []).

(* 3. What the derivation needs. *)
Definition eight_limbs (l : list Z) : bool :=
  Nat.eqb (length l) 8 && forallb (fun x => (0 <=? x) && (x <? 65536)) l.
Lemma limbs_ok (l : list Z) : eight_limbs l = true -> length l = 8%nat /\ Forall lim l.
Proof.
  intro H. apply andb_prop in H. destruct H as [n f]. split; [apply Nat.eqb_eq; exact n |].
  apply Forall_forall. intros x i. pose proof (proj1 (forallb_forall _ _) f x i) as b. apply andb_prop in b.
  unfold lim. lia.
Qed.
Lemma inputs (a b : list Z) :
  MULHI128_STEPS -> eight_limbs a = true -> eight_limbs b = true -> words16 (a ++ b) /\ Forall lim (a ++ b).
Proof.
  intros [n _] A B. apply limbs_ok in A. apply limbs_ok in B. destruct A as [la fa]. destruct B as [lb fb].
  assert (F : Forall lim (a ++ b)) by (apply Forall_app; split; assumption). split; [| exact F].
  split; [rewrite n, length_app, la, lb; reflexivity |].
  apply Forall_impl with (2 := F). unfold lim, is_word, W. intros x. lia.
Qed.
(* the two parts on the program, put together: the steps give the upper half, and the program does the steps *)
Lemma upper_half (a b r : list Z) :
  MULHI128_STEPS -> MULHI128_VALUE -> eight_limbs a = true -> eight_limbs b = true ->
  limbsn 8 (val a * val b / 2 ^ 128) = r -> eval mulhi128_program (a ++ b) = r.
Proof.
  intros S V A B R. destruct (inputs a b S A B) as [w f]. destruct S as [_ [_ [_ s]]].
  destruct (s (a ++ b) w f) as [_ e]. rewrite e. unfold mulhi_spec. apply limbs_ok in A. apply limbs_ok in B.
  destruct A as [la fa]. destruct B as [lb fb].
  assert (X : firstn 8 (a ++ b) = a)
    by (rewrite <- la, firstn_app, Nat.sub_diag, firstn_all, firstn_O, app_nil_r; reflexivity).
  assert (Y : skipn 8 (a ++ b) = b) by (rewrite <- la, skipn_app, Nat.sub_diag, skipn_all, skipn_O; reflexivity).
  rewrite X, Y, (V a b fa fb la lb). exact R.
Qed.
Lemma full_ok : MULHI128_STEPS -> words16 full_words.
Proof.
  intros [n _]. split; [rewrite n; reflexivity |]. apply Forall_forall. intros x i. apply repeat_spec in i. subst x.
  unfold is_word, W. lia.
Qed.
Ltac bytes h := rewrite h; vm_compute; reflexivity.

Theorem ex_MULHI128 : EX_MULHI128.
Proof.
  intros [P [S [V [[pc [pr [pp pl]]] [[ct cr] [[rt rr] [[yt yr] [lt lr]]]]]]]].
  assert (T : eval mulhi128_program (ten_38 ++ ten_38) = ten_76_high)
    by (apply (upper_half _ _ _ S V); vm_compute; reflexivity).
  assert (w : words16 (ten_38 ++ ten_38)) by (apply (inputs _ _ S); vm_compute; reflexivity).
  split; [apply (upper_half _ _ _ S V); vm_compute; reflexivity |].
  split; [apply (upper_half _ _ _ S V); vm_compute; reflexivity |]. split; [exact T |].
  split; [bytes P |]. split; [bytes pc |]. split; [bytes pr |]. split; [bytes pp |]. split; [bytes pl |].
  split; [bytes ct |]. split; [rewrite (cr _ w); unfold result; rewrite T; reflexivity |].
  split; [exact (cr _ (full_ok S)) |].
  split; [bytes rt |]. split; [rewrite (rr _ w); unfold result; rewrite T; reflexivity |].
  split; [bytes yt |]. split; [rewrite (yr _ w); unfold result; rewrite T; reflexivity |].
  split; [bytes lt |]. rewrite (lr _ blank_out [] w eq_refl). unfold result. rewrite T. reflexivity.
Qed.
Print Assumptions ex_MULHI128.

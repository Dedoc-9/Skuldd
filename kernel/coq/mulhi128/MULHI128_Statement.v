(* MULHI128_Statement.v: what is stated of the wide multiply, mulhi128_program, and of its four printed files.
   Definitions only, no proof. Written by the assistant (Claude Opus 5.6) on 2026-12-28. A proof is written against
   this file only after the owner has given its sha256.

   IN WORDS.
   0. The program is the one whose text is printed/pc_s1_1.w32.txt.
   1. Its steps. On sixteen numbers below 2^16 the program gives what the steps of PC_Mulhi_Statement.v give.
   2. The steps' value. For two numbers of eight limbs of 16 bits those steps give the eight limbs of the high half of
      the product: (the first times the second) / 2^128, its whole part.
   3. The printers. Applied to the program they give the four printed files, byte for byte.
   4. The printed texts. For each of the four, a tree of its statements is named whose text is the file, byte for byte;
      and that tree, by the meaning written down in PC_Read_C.v, PC_Read_RP.v or PC_Read_L.v, gives on every sixteen
      32-bit words what the program gives. For the law this is said of its procedure, called with any eight old outputs.

   So 1, 2 and 4 together: handed the limbs of two numbers, each printed text gives the limbs of the high half of their
   product. On words of 2^16 or more, 4 still says that text and program agree, and 1 and 2 say nothing.

   WHAT IS NOT STATED. That a compiler, an interpreter or a processor gives a printed text the meaning written down
   here: those meanings are to be read, clause by clause, against each language's own document. That the language's own
   grammar reads the text as the tree named here. That the whole law runs to its end: only its procedure is spoken of.
   Nothing about the time a text takes, nothing about secrets, and nothing about crql.h, whose steps
   PC_Mulhi_Statement.v copies. *)
From Coq Require Import ZArith List.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Mulhi_Statement PC_Print PC_Print_Law2.
From MKF.mulhi128 Require Import PC_Read PC_Read_C PC_Read_RP PC_Read_L.
From MKF.mulhi128 Require Import PC_Program PC_File_w32 PC_File_c PC_File_rs PC_File_py PC_File_orl.
Import ListNotations.
Open Scope Z_scope.

(* ---- 0, 1 and 2: the program and its steps ---- *)

Definition MULHI128_PROGRAM : Prop := serialize mulhi128_program = file_w32.

Definition MULHI128_STEPS : Prop := Mulhi_Steps_Statement mulhi128_program.

Definition MULHI128_VALUE : Prop := Mulhi_Value_Statement.

(* ---- 3: the printers give the files ---- *)

Definition MULHI128_PRINTED : Prop :=
  print_c prog_name sha_program sha_contract sha_printer mulhi128_program = file_c /\
  print_rust prog_name sha_program sha_contract sha_printer mulhi128_program = file_rs /\
  print_py prog_name sha_program sha_contract sha_printer mulhi128_program = file_py /\
  print_law prog_name sha_program sha_contract sha_law_printer law_rows mulhi128_program = file_orl.

(* ---- 4: each file, read as a tree, does what the program does ---- *)

(* sixteen 32-bit words, and what the program gives on them *)
Definition words16 (ins : list Z) : Prop := inputs_ok mulhi128_program ins.
Definition result (ins : list Z) : list Z := eval mulhi128_program ins.

Definition MULHI128_C : Prop :=
  c_text prog_name sha_program sha_contract sha_printer (c_tree mulhi128_program) = file_c /\
  forall ins, words16 ins -> c_run (c_tree mulhi128_program) ins = Some (result ins).

Definition MULHI128_RUST : Prop :=
  r_text prog_name sha_program sha_contract sha_printer (r_tree mulhi128_program) = file_rs /\
  forall ins, words16 ins -> r_run (r_tree mulhi128_program) ins = Some (result ins).

Definition MULHI128_PYTHON : Prop :=
  p_text prog_name sha_program sha_contract sha_printer (p_tree mulhi128_program) = file_py /\
  forall ins, words16 ins -> p_run (p_tree mulhi128_program) ins = Some (result ins).

(* before the call the names v0 to v15 hold the inputs and o0 to o7 any eight numbers; after it the inputs are as they
   were, the outputs are the results, and nothing more has been said *)
Definition MULHI128_LAW : Prop :=
  l_text prog_name sha_program sha_contract sha_law_printer mulhi128_program (l_tree law_rows mulhi128_program)
    = file_orl /\
  forall ins old saying, words16 ins -> length old = 8%nat ->
  l_call (l_tree law_rows mulhi128_program) (mk_store (nm ins) (nm old) saying) =
  Some (mk_store (nm ins) (nm (result ins)) saying).

(* ---- all of it ---- *)

Definition MULHI128 : Prop :=
  MULHI128_PROGRAM /\ MULHI128_STEPS /\ MULHI128_VALUE /\ MULHI128_PRINTED /\
  MULHI128_C /\ MULHI128_RUST /\ MULHI128_PYTHON /\ MULHI128_LAW.

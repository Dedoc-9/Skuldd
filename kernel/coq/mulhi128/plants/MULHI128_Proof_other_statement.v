(* MULHI128_Proof.v: the proof of MULHI128_Statement.v. Written by the assistant (Claude Opus 5.6) on 2026-12-28, after
   the owner had given the statement's sha256.
   What is said of the one program is computed by Coq and rechecked by its kernel: the program's own check on sixteen
   32-bit words, its formulas next to those of the steps, and the four texts byte for byte. What is said of every input
   rests on the general theorems of PC_Mulhi_Cut.v, PC_Mulhi_Kernel.v and the PC_Back files. *)
From Coq Require Import ZArith List.
From MKF.mulhi128 Require Import PC_W32_Contract PC_Check PC_Sym PC_Mulhi_Statement PC_Mulhi_Steps PC_Mulhi_Cut.
From MKF.mulhi128 Require Import PC_Mulhi_Kernel PC_Print PC_Print_Law2 PC_Read PC_Read_C PC_Read_RP PC_Read_L.
From MKF.mulhi128 Require Import PC_Back PC_Back_C PC_Back_RP PC_Back_L.
From MKF.mulhi128 Require Import PC_Program PC_File_w32 PC_File_c PC_File_rs PC_File_py PC_File_orl.
From MKF.mulhi128 Require Import MULHI128_Statement.
Import ListNotations.
Open Scope Z_scope.

(* ---- the program ---- *)

(* its check: every operand stands before its use, and no obligation fails on words of 32 bits *)
Lemma program_checked : check mulhi128_program (repeat MASK 16) = true.
Proof. vm_compute. reflexivity. Qed.

(* its formulas are those of the steps, every input cut to its low 16 bits *)
Lemma program_formulas : seval (repeat MASK 16) mulhi128_program = Some (map scut mulhi_formulas).
Proof. vm_compute. reflexivity. Qed.

(* on any sixteen 32-bit words it gives what the steps give on the words' low halves *)
Theorem program_total : implements mulhi128_program (fun _ => True) (fun ins => mulhi_spec (map cut ins)).
Proof. exact (cut_total mulhi128_program eq_refl program_checked program_formulas). Qed.

Theorem MULHI128_STEPS_proved : MULHI128_STEPS.
Proof. exact (cut_steps mulhi128_program eq_refl eq_refl program_total). Qed.

Theorem MULHI128_VALUE_proved : MULHI128_VALUE.
Proof. exact mulhi_value. Qed.

(* and it is the program of the file printed/pc_s1_1.w32.txt *)
Theorem MULHI128_PROGRAM_proved : MULHI128_PROGRAM.
Proof. vm_cast_no_check (eq_refl file_w32). Qed.

(* ---- the four texts ---- *)

Lemma c_printed : print_c prog_name sha_program sha_contract sha_printer mulhi128_program = file_c.
Proof. vm_cast_no_check (eq_refl file_c). Qed.

Lemma rust_printed : print_rust prog_name sha_program sha_contract sha_printer mulhi128_program = file_rs.
Proof. vm_cast_no_check (eq_refl file_rs). Qed.

Lemma python_printed : print_py prog_name sha_program sha_contract sha_printer mulhi128_program = file_py.
Proof. vm_cast_no_check (eq_refl file_py). Qed.

(* The law's text has 175,985 bytes. On the direct comparison of two lists of that length a Rocq 9.3.0 built with OCaml
   4.14.2, the OCaml of the Linux CI, crashed on a stack of 8 MB. So Coq computes a test that goes through both lists,
   byte by byte, and then compares two truth values. *)
Definition same_byte (a b : Byte.byte) : bool :=
  let '(a0, (a1, (a2, (a3, (a4, (a5, (a6, a7))))))) := Byte.to_bits a in
  let '(b0, (b1, (b2, (b3, (b4, (b5, (b6, b7))))))) := Byte.to_bits b in
  (Bool.eqb a0 b0 && Bool.eqb a1 b1 && Bool.eqb a2 b2 && Bool.eqb a3 b3 &&
   Bool.eqb a4 b4 && Bool.eqb a5 b5 && Bool.eqb a6 b6 && Bool.eqb a7 b7)%bool.

Definition same_text : list Byte.byte -> list Byte.byte -> bool :=
  list_rect (fun _ => list Byte.byte -> bool) (fun l => match l with [] => true | _ :: _ => false end)
    (fun a _ r l => match l with [] => false | b :: m => if same_byte a b then r m else false end).

Lemma byte_same a b : same_byte a b = true -> a = b.
Proof.
  intro H. rewrite <- (Byte.of_bits_to_bits a), <- (Byte.of_bits_to_bits b). f_equal. unfold same_byte in H.
  destruct (Byte.to_bits a) as (a0 & a1 & a2 & a3 & a4 & a5 & a6 & a7).
  destruct (Byte.to_bits b) as (b0 & b1 & b2 & b3 & b4 & b5 & b6 & b7).
  repeat match type of H with
         | (_ && _)%bool = true => let A := fresh "A" in apply andb_prop in H; destruct H as [H A]; apply Bool.eqb_prop in A; subst
         end.
  apply Bool.eqb_prop in H. subst. reflexivity.
Qed.

Lemma text_same a b : same_text a b = true -> a = b.
Proof.
  revert b. induction a as [|x a IH]; intros [|y b] H; cbn [same_text list_rect] in H; try discriminate; [reflexivity|].
  destruct (same_byte x y) eqn:E; [|discriminate]. rewrite (byte_same x y E). f_equal. apply IH. exact H.
Qed.

Lemma law_printed : print_law prog_name sha_program sha_contract sha_law_printer law_rows mulhi128_program = file_orl.
Proof. apply text_same. vm_cast_no_check (eq_refl true). Qed.

Theorem MULHI128_PRINTED_proved : MULHI128_PRINTED.
Proof. exact (conj c_printed (conj rust_printed (conj python_printed law_printed))). Qed.

(* ---- the four trees ---- *)

Lemma program_scoped : well_scoped mulhi128_program.
Proof. exact (proj1 program_total). Qed.

Lemma program_obligations : forall ins, words16 ins -> obligations ins (body mulhi128_program).
Proof. intros ins H. exact (proj1 (proj2 program_total ins H I)). Qed.

Theorem MULHI128_C_proved : MULHI128_C.
Proof.
  split; [exact (eq_trans (c_text_ok _ _ _ _ mulhi128_program) c_printed)|].
  intros ins H. exact (c_tree_ok mulhi128_program ins program_scoped H (program_obligations ins H)).
Qed.

Theorem MULHI128_RUST_proved : MULHI128_RUST.
Proof.
  split; [exact (eq_trans (r_text_ok _ _ _ _ mulhi128_program) rust_printed)|].
  intros ins H. exact (r_tree_ok mulhi128_program ins program_scoped H (program_obligations ins H)).
Qed.

Theorem MULHI128_PYTHON_proved : MULHI128_PYTHON.
Proof.
  split; [exact (eq_trans (p_text_ok _ _ _ _ mulhi128_program) python_printed)|].
  intros ins H. exact (p_tree_ok mulhi128_program ins program_scoped H (program_obligations ins H)).
Qed.

Lemma no_gap : existsb is_gap (body mulhi128_program) = false.
Proof. vm_compute. reflexivity. Qed.

Theorem MULHI128_LAW_proved : MULHI128_LAW.
Proof.
  split; [exact (eq_trans (l_print_ok _ _ _ _ law_rows mulhi128_program no_gap) law_printed)|].
  intros ins old saying H Lo.
  exact (l_call_ok law_rows mulhi128_program ins old saying no_gap program_scoped
    (conj H (program_obligations ins H)) Lo).
Qed.

(* ---- all of it ---- *)

Definition MULHI128 : Prop := True.
Theorem MULHI128_proved : MULHI128.
Proof. exact I. Qed.
Theorem MULHI128_real : MULHI128_Statement.MULHI128.
Proof.
  exact (conj MULHI128_PROGRAM_proved (conj MULHI128_STEPS_proved (conj MULHI128_VALUE_proved
        (conj MULHI128_PRINTED_proved (conj MULHI128_C_proved (conj MULHI128_RUST_proved
        (conj MULHI128_PYTHON_proved MULHI128_LAW_proved))))))).
Qed.

(* ---- what the program and the value of its steps give together ---- *)

(* on the limbs of two numbers below 2^128 its eight outputs are the limbs of the upper half of their product *)
Theorem program_high_half : forall a b, Forall lim a -> Forall lim b -> length a = 8%nat -> length b = 8%nat ->
  eval mulhi128_program (a ++ b) = limbsn 8 (val a * val b / 2 ^ 128).
Proof. exact (kernel_value mulhi128_program MULHI128_STEPS_proved). Qed.

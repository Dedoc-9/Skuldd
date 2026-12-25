(* Ex_CRQL_LIMB.v: plain examples of what the statement CRQL_LIMB says (kernel/coq/sincos32c/CRQL_Limb_Statement.v).

   Each fact of EX_CRQL_LIMB is about numbers that are written out, and no condition is left in it. Coq derives each
   one from the statement alone, not from its proof. The numbers on the right come from running crq, the plain kernel
   on the right side of the statement; the kernel with the guards is never run. If the statement said nothing, this
   file would not compile.

   What it is about. crq is the sincos32c kernel, the sine and the cosine of an angle in turns, on unbounded whole
   numbers. crqlc is the same kernel written for 32-bit words only: every 128-bit number is eight limbs of 16 bits. (It
   is written after a C program; that it follows that program is not stated.) It has a guard at each sum, product,
   difference and shift that could leave a 32-bit word: the result is None as soon as one guard fails. The statement
   says that at every 32-bit input no guard fails, and that the answer is the one of crq.

   How to read the facts. Some (a, b) is an answer, the pair of the sine a and the cosine b, both as 32 bits. None
   would say that a guard failed. *)
From Coq Require Import ZArith Bool.
From MKF.sincos32c Require Import CRQ_Kernel CRQL_Limb_Statement.
Local Open Scope Z_scope.

(* 1. The numbers. Each is given by its 32 bits, in base 16; its value stands beside it. *)
(* The inputs, in turns: 0.25 is a quarter of a turn, 90 degrees. *)
Definition quarter_turn : Z := 0x3E800000.      (* 0.25 *)
Definition minus_quarter_turn : Z := 0xBE800000.  (* -0.25 *)
Definition half_turn : Z := 0x3F000000.         (* 0.5 *)
Definition eighth_turn : Z := 0x3E000000.       (* 0.125 *)
Definition tenth_turn : Z := 0x3DCCCCCD.        (* 0.100000001490116119384765625, the one nearest to 0.1 *)
Definition minus_zero : Z := 0x80000000.        (* -0 *)
Definition smallest : Z := 0x00000001.          (* about 1.4E-45: 2^-149, the smallest above 0 *)
Definition minus_smallest : Z := 0x80000001.    (* its opposite *)
Definition far_eighth : Z := 0x49800001.        (* 1048576.125: 1048576 full turns and an eighth *)
Definition far_quarter : Z := 0x4A000001.       (* 2097152.25: 2097152 full turns and a quarter *)
Definition far_half : Z := 0x4A800001.          (* 4194304.5: 4194304 full turns and a half *)
Definition largest : Z := 0x7F7FFFFF.           (* about 3.4028235E+38: (2^24 - 1) * 2^104, the largest one *)
Definition plus_infinity : Z := 0x7F800000.     (* +infinity *)
Definition last_pattern : Z := 0xFFFFFFFF.      (* a NaN (not a number): all bits are 1 *)
(* The answers. *)
Definition plus_zero : Z := 0x00000000.         (* +0 *)
Definition one : Z := 0x3F800000.               (* 1 *)
Definition minus_one : Z := 0xBF800000.         (* -1 *)
Definition root_half : Z := 0x3F3504F3.         (* 0.707106769084930419921875; half of sqrt 2 is 0.70710678... *)
Definition sine_36 : Z := 0x3F167918.           (* 0.587785243988037109375; sin 36 degrees = 0.58778525... *)
Definition cosine_36 : Z := 0x3F4F1BBD.         (* 0.809017002582550048828125; cos 36 degrees = 0.80901699... *)
Definition six_smallest : Z := 0x00000006.      (* about 8.4E-45: 6 * 2^-149; 2 pi is 6.28... *)
Definition minus_six_smallest : Z := 0x80000006.  (* its opposite *)
Definition the_nan : Z := 0x7FC00000.           (* the NaN that the kernel returns *)

(* 2. The facts, part by part of the statement. *)
Definition EX_CRQL_LIMB : Prop := CRQL_LIMB ->
  (* A quarter turn: sine 1, cosine 0. A quarter turn backwards: sine -1, cosine 0. Half a turn: sine 0, cosine -1. *)
  crqlc quarter_turn = Some (one, plus_zero) /\
  crqlc minus_quarter_turn = Some (minus_one, plus_zero) /\
  crqlc half_turn = Some (plus_zero, minus_one) /\
  (* An eighth of a turn, 45 degrees, and a tenth of a turn, 36 degrees. *)
  crqlc eighth_turn = Some (root_half, root_half) /\
  crqlc tenth_turn = Some (sine_36, cosine_36) /\
  (* The input -0 and the smallest number, with both signs. *)
  crqlc minus_zero = Some (minus_zero, one) /\
  crqlc smallest = Some (six_smallest, one) /\
  crqlc minus_smallest = Some (minus_six_smallest, one) /\
  (* Many turns. *)
  crqlc far_eighth = Some (root_half, root_half) /\
  crqlc far_quarter = Some (one, plus_zero) /\
  crqlc far_half = Some (plus_zero, minus_one) /\
  crqlc largest = Some (plus_zero, one) /\
  (* An infinity and a NaN give a NaN twice; no guard fails there either. *)
  crqlc plus_infinity = Some (the_nan, the_nan) /\
  crqlc last_pattern = Some (the_nan, the_nan).

(* 3. What the derivation needs. *)
Lemma guarded (p s c : Z) : CRQL_LIMB -> (0 <=? p) && (p <? 4294967296) = true -> crq p = (s, c) ->
  crqlc p = Some (s, c).
Proof.
  intros H B E. apply andb_true_iff in B. destruct B as [B1 B2]. rewrite <- E. apply H.
  split; [apply Z.leb_le; exact B1 | apply Z.ltb_lt; exact B2].
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_CRQL_LIMB : EX_CRQL_LIMB.
Proof.
  intro H.
  refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _
    _)))))))))))));
    (apply (guarded _ _ _ H); vm_compute; reflexivity).
Qed.
Print Assumptions ex_CRQL_LIMB.

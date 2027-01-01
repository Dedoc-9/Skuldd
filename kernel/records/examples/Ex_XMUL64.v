(* Ex_XMUL64.v: plain examples of what the statement XMUL64 says (kernel/coq/xmul64/XMUL64_Statement.v).

   Each fact of EX_XMUL64 is about numbers that are written out, and no condition is left in it. Coq derives each one
   from the statement alone: not from its proof, and not by computing one of the four formulas or running the program.
   If the statement said nothing, or if a part of it that is used here did, this file would not compile.

   What it is about. A Fix number is a whole number of steps of 2^-32: the number one is 2^32 steps. The product of two
   of them is rounded once, to the nearest step, and refused if it does not fit into 64 bits. fix_mul is that product as
   the specification says it. ref_mul, py_mul, rs_mul and c_mul are formulas, copied by hand from the reference, the
   Python, the Rust and the C text. Some z is an answer, None a refusal.

   How to read the facts. all_give a b r says that each of the four formulas gives r for a and b. in_order x y: x and
   y are both numbers, and x is not above y. opposite x y: both are numbers, and y is minus x. *)
From Coq Require Import ZArith List Bool Lia.
From MKF.walk64 Require Import PC_W64_Contract.
From MKF.xmul64 Require Import XMUL64_Statement.
Import ListNotations.
Open Scope Z_scope.

(* 1. The numbers. *)
Definition one : Z := 2 ^ 32.
Definition half : Z := 2 ^ 31.
Definition lowest : Z := - 2 ^ 63.
Definition all_give (a b : Z) (r : option Z) : Prop := ref_mul a b = r /\ py_mul a b = r /\ rs_mul a b = r /\ c_mul a b
  = r.
Definition in_order (x y : option Z) : Prop := exists u v, x = Some u /\ y = Some v /\ u <= v.
Definition opposite (x y : option Z) : Prop := exists u, x = Some u /\ y = Some (- u).

(* 2. The facts, part by part of the statement. *)
Definition EX_XMUL64 : Prop := XMUL64 ->
  (* The rounding: 5 halves is a tie between 2 and 3 and goes to 2; 7 halves goes to 4; 5 thirds goes to 2. *)
  half_even 5 2 = 2 /\ half_even 7 2 = 4 /\ half_even 5 3 = 2 /\
  (* Whatever 1000 sevenths are rounded to: seven times that is at most half of seven away from 1000. *)
  2 * Z.abs (1000 - half_even 1000 7 * 7) <= 7 /\
  (* 1.5 times 2.5 is 3.75. *)
  all_give (3 * half) (5 * half) (Some (15 * 2 ^ 30)) /\
  (* A half times one step is a tie between 0 and 1 step, and is 0; a half times three steps is 2 steps, not 1. The same
     below zero. *)
  all_give half 1 (Some 0) /\ all_give half 3 (Some 2) /\ all_give (- half) 3 (Some (- 2)) /\
  (* 2^48 - 1 steps times 2^48 + 1 steps is refused. A text that lost the carry of its rounding would answer 0. *)
  all_give (2 ^ 48 - 1) (2 ^ 48 + 1) None /\
  (* The lowest number times one is itself; times minus one it is refused. *)
  all_give lowest one (Some lowest) /\ all_give lowest (- one) None /\
  (* So is the lowest number times one and one step. *)
  all_give lowest (one + 1) None /\
  (* The largest number times one is itself; times one and one step it is refused. *)
  all_give (2 ^ 63 - 1) one (Some (2 ^ 63 - 1)) /\ all_give (2 ^ 63 - 1) (one + 1) None /\
  (* The program: a word of zeros and the number, or a word of ones and 0. *)
  eval xmul_program [one; one] = [0; one] /\ eval xmul_program [2 ^ 48 - 1; 2 ^ 48 + 1] = [2 ^ 64 - 1; 0] /\
  eval xmul_program [2 ^ 63; one] = [0; 2 ^ 63] /\
  (* Laws. 3 steps times 7/8 is 2.625 steps, and the answer is within half a step of it, so it is 3. The order of the
     factors does not matter. A larger number times 7/8 gives no smaller answer. Minus a number gives minus the
     answer. *)
  c_mul 3 (7 * 2 ^ 29) = Some 3 /\ c_mul 12345 (- half) = c_mul (- half) 12345 /\
  in_order (c_mul 999999 (7 * 2 ^ 29)) (c_mul 1000000 (7 * 2 ^ 29)) /\
  opposite (c_mul 12345 (7 * 2 ^ 29)) (c_mul (- 12345) (7 * 2 ^ 29)).

(* 3. What the derivation needs. *)
Lemma near (n d q : Z) : NEAREST -> 0 < d -> 2 * Z.abs (n - q * d) <= d -> (2 * Z.abs (n - q * d) = d -> Z.even q =
  true) -> half_even n d = q.
Proof. intros N p l t. symmetry. apply (proj2 (N n d p)). split; assumption. Qed.
Ltac closed := vm_compute; try reflexivity; try discriminate; intuition discriminate.
Lemma answer (a b z : Z) : NEAREST -> is_i64 z -> 2 * Z.abs (a * b - z * 2 ^ 32) <= 2 ^ 32 ->
  (2 * Z.abs (a * b - z * 2 ^ 32) = 2 ^ 32 -> Z.even z = true) -> fix_mul a b = Some z.
Proof.
  intros N [l h] d t. unfold fix_mul. rewrite (near (a * b) (2 ^ 32) z N ltac:(reflexivity) d t).
    unfold fix_chk, in_i64.
  rewrite (proj2 (Z.leb_le _ _) l), (proj2 (Z.ltb_lt _ _) h). reflexivity.
Qed.
Lemma every (a b : Z) (r : option Z) : TEXTS -> is_i64 a -> is_i64 b -> fix_mul a b = r -> all_give a b r.
Proof. intros T A B <-. exact (T a b A B). Qed.
Lemma prog2 (x y : Z) (r : list Z) : PROGRAM -> is_word x -> is_word y -> xmul_spec [x; y] = r -> eval xmul_program [x;
  y] = r.
Proof. intros [_ P] X Y <-. apply (P [x; y]); [| exact I].
  split; [reflexivity | repeat constructor; try apply X; apply Y]. Qed.
Lemma program_gives (x y z : Z) : PROGRAM -> is_word x -> is_word y ->
  fix_mul (fix_num x) (fix_num y) = Some z -> eval xmul_program [x; y] = [0; fix_word z].
Proof. intros P X Y m. apply (prog2 _ _ _ P X Y). unfold xmul_spec. rewrite m. reflexivity. Qed.
Lemma program_refuses (x y : Z) : PROGRAM -> is_word x -> is_word y ->
  fix_mul (fix_num x) (fix_num y) = None -> eval xmul_program [x; y] = [2 ^ 64 - 1; 0].
Proof. intros P X Y m. apply (prog2 _ _ _ P X Y). unfold xmul_spec. rewrite m. reflexivity. Qed.
Lemma some (a b : Z) : REFUSED -> - 2 ^ 95 - 2 ^ 31 <= a * b < 2 ^ 95 - 2 ^ 31 -> exists z, fix_mul a b = Some z.
Proof.
  intros R H. destruct (fix_mul a b) as [z |] eqn:E; [exists z; reflexivity | exfalso]. apply R in E. destruct E; lia.
Qed.
Lemma c_text (a b : Z) : TEXTS -> is_i64 a -> is_i64 b -> c_mul a b = fix_mul a b.
Proof. intros T A B. apply (T a b A B). Qed.
Ltac right_side := left; vm_compute; discriminate.
Ltac i64 := unfold is_i64, one, half, lowest; lia.
Ltac word := unfold is_word, W, one; lia.
Ltac gives N T := apply (every _ _ _ T); [i64 | i64 | apply (answer _ _ _ N); [i64 | closed | closed]].
Ltac refused R T := apply (every _ _ _ T); [i64 | i64 | apply R; unfold one, half, lowest; lia].

Theorem ex_XMUL64 : EX_XMUL64.
Proof.
  intros (N & T & P & R & comm & neutral & close & up & minus). repeat match goal with |- _ /\ _ => split end.
  { apply (near _ _ _ N); closed. } { apply (near _ _ _ N); closed. } { apply (near _ _ _ N); closed. }
  { apply (proj1 (N 1000 7 ltac:(lia))). }
  { gives N T. } { gives N T. } { gives N T. } { gives N T. } { refused R T. }
  { apply (every _ _ _ T); [i64 | i64 | apply neutral; i64]. } { refused R T. } { refused R T. }
  { apply (every _ _ _ T); [i64 | i64 | apply neutral; i64]. } { refused R T. }
  { apply (program_gives one one one P); [word | word | exact (neutral one ltac:(i64))]. }
  { apply (program_refuses (2 ^ 48 - 1) (2 ^ 48 + 1) P); [word | word | apply R; right_side]. }
  { apply (program_gives (2 ^ 63) one lowest P); [word | word | exact (neutral lowest ltac:(i64))]. }
  { rewrite (c_text _ _ T) by i64. destruct (some 3 (7 * 2 ^ 29) R ltac:(lia)) as [z E]. rewrite E.
    apply close in E. change (2 ^ 32) with 4294967296 in E. change (2 ^ 29) with 536870912 in E. f_equal. lia. }
  { rewrite !(c_text _ _ T) by i64. apply comm. }
  { rewrite !(c_text _ _ T) by i64. destruct (some 999999 (7 * 2 ^ 29) R ltac:(lia)) as [u U].
    destruct (some 1000000 (7 * 2 ^ 29) R ltac:(lia)) as [v V]. exists u, v. split; [exact U | split; [exact V |]].
    exact (up 999999 1000000 (7 * 2 ^ 29) u v ltac:(lia) ltac:(lia) U V). }
  { rewrite !(c_text _ _ T) by i64. destruct (some 12345 (7 * 2 ^ 29) R ltac:(lia)) as [u U].
    destruct (some (- 12345) (7 * 2 ^ 29) R ltac:(lia)) as [v V]. exists u. split; [exact U |].
    rewrite V, (minus _ _ _ _ U V). reflexivity. }
Qed.
Print Assumptions ex_XMUL64.

(* Ex_CRQ_VALUE_FLOCQ.v: plain examples of what the statement CRQ_VALUE_FLOCQ says
   (kernel/coq/sincos32c/CRQ_Value_Statement.v).

   Each fact of EX_CRQ_VALUE_FLOCQ is about numbers that are written out, and no condition is left in it. Coq derives
   each one from the statement alone: not from its proof, and not by running Flocq's reading. If no input met a
   condition of the statement, or if a part of it said nothing, this file would not compile.

   What it is about. The number that 32 bits stand for. The statements about sincos32c read the bits in words of their
   own (value32). This one says that at every finite pattern the reading agrees with that of Flocq, the Coq library for
   floating-point numbers. So the number that Flocq reads can be worked out by hand: a sign, a whole number and a power
   of two.

   How to read the facts. bpow radix2 e is 2^e. *)
From Coq Require Import Reals ZArith Lia Lra Bool.
From Flocq Require Import Core.
From Flocq Require Binary Bits.
From MKF.sincos32c Require Import SINCOS32_CR_Statement CRQ_Value_Statement.
Local Open Scope Z_scope.

(* 1. The numbers. Each is given by its 32 bits, in base 16; its value stands beside it. *)
Definition one : Z := 0x3F800000.                  (* 1 *)
Definition minus_two_and_a_half : Z := 0xC0200000.  (* -2.5 *)
Definition near_one_tenth : Z := 0x3DCCCCCD.       (* 0.100000001490116119384765625, the one nearest to 0.1 *)
Definition plus_zero : Z := 0x00000000.            (* +0 *)
Definition minus_zero : Z := 0x80000000.           (* -0 *)
Definition smallest : Z := 0x00000001.             (* about 1.4E-45: 2^-149, the smallest above 0 *)
Definition last_subnormal : Z := 0x007FFFFF.       (* about 1.2E-38: (2^23 - 1) * 2^-149, the last subnormal *)
Definition first_normal : Z := 0x00800000.         (* about 1.2E-38: 2^-126, the first normal number *)
Definition largest : Z := 0x7F7FFFFF.              (* about 3.4028235E+38: (2^24 - 1) * 2^104, the largest one *)

(* 2. The facts, part by part of the statement. *)
(* flocq_value p: the number that Flocq reads from the 32 bits p. *)
Definition flocq_value (p : Z) : R := @Binary.B2R 24 128 (Bits.b32_of_bits p).

Definition EX_CRQ_VALUE_FLOCQ : Prop := CRQ_VALUE_FLOCQ ->
  (* Numbers whose reading one can check by hand. *)
  flocq_value one = 1%R /\
  flocq_value minus_two_and_a_half = (- 5 / 2)%R /\
  flocq_value near_one_tenth = (13421773 / 134217728)%R /\
  (* Both zeros are read as the number 0. *)
  flocq_value plus_zero = 0%R /\ flocq_value minus_zero = 0%R /\
  (* The ends of the format: the smallest number above 0, the last subnormal number, the first normal number and the
     largest number. *)
  flocq_value smallest = bpow radix2 (-149) /\
  flocq_value last_subnormal = (8388607 * bpow radix2 (-149))%R /\
  flocq_value first_normal = bpow radix2 (-126) /\
  flocq_value largest = (16777215 * bpow radix2 104)%R.

(* 3. What the derivation needs: the hand reading of a pattern, with a signed whole number n and an exponent e. *)
Definition reads (p n e : Z) : bool :=
  (0 <=? p) && (p <? 4294967296) && negb (biased32 p =? 255) &&
  ((if negative32 p then -1 else 1) * mant32 p =? n) && (expo32 p =? e).
Lemma by_hand (p n e : Z) : CRQ_VALUE_FLOCQ -> reads p n e = true -> flocq_value p = (IZR n * bpow radix2 e)%R.
Proof.
  intros H B. unfold reads in B. rewrite !andb_true_iff in B. destruct B as [[[[B1 B2] B3] B4] B5].
  apply Z.leb_le in B1. apply Z.ltb_lt in B2. apply negb_true_iff in B3. apply Z.eqb_neq in B3.
  apply Z.eqb_eq in B4. apply Z.eqb_eq in B5. unfold flocq_value.
  rewrite <- (H p (conj (conj B1 B2) B3)), <- B4, <- B5. unfold value32. rewrite mult_IZR.
  destruct (negative32 p); ring.
Qed.

(* 4. All of them, from the statement. *)
Theorem ex_CRQ_VALUE_FLOCQ : EX_CRQ_VALUE_FLOCQ.
Proof.
  intro H. refine (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ _)))))))).
  - rewrite (by_hand one 8388608 (-23) H) by (vm_compute; reflexivity). simpl. lra.
  - rewrite (by_hand minus_two_and_a_half (-10485760) (-22) H) by (vm_compute; reflexivity). simpl. lra.
  - rewrite (by_hand near_one_tenth 13421773 (-27) H) by (vm_compute; reflexivity). simpl. lra.
  - rewrite (by_hand plus_zero 0 (-149) H) by (vm_compute; reflexivity). ring.
  - rewrite (by_hand minus_zero 0 (-149) H) by (vm_compute; reflexivity). ring.
  - rewrite (by_hand smallest 1 (-149) H) by (vm_compute; reflexivity). ring.
  - exact (by_hand last_subnormal 8388607 (-149) H eq_refl).
  - rewrite (by_hand first_normal 8388608 (-149) H) by (vm_compute; reflexivity).
    change (IZR 8388608) with (bpow radix2 23). rewrite <- bpow_plus. reflexivity.
  - exact (by_hand largest 16777215 104 H eq_refl).
Qed.
Print Assumptions ex_CRQ_VALUE_FLOCQ.

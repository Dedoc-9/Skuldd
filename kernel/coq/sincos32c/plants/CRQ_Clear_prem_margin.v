(* CRQ_Clear.v, version 2 of the statement set of the correctly rounded turns kernel. Written by the assistant:
   drafted 2026-11-28, completed 2026-11-29 (UTC). Definitions only: nothing is proved here and nothing is assumed.
   It is part of the statement SINCOS32_CR_OF_CLEAR, whose file names this one by sha256; that file is a statement
   only under the owner's sha256 of it (R1).

   WHAT IT SUCCEEDS. Version 1 of the statement set had no such file: these eight definitions stood in three proof
   files, outside the hashed statement. They are moved here so that the premise of SINCOS32_CR_OF_CLEAR is part of
   the hashed set (item CR-L4, option (a), of the Turn 305 sheet of 2026-11-28, sha256
   c1d0307b75ec672f40e51e016003cb19f681997cd1a4c1e64b83a53d925f4ed7). Each body is its proof file's, byte for byte:
     CRQ_Format.v  sha256 ead77fa5861275483026fd3abfa446e8be9fedeb3a9a3a1263b62d3548c350ff
                   line 12 (b2), lines 167 and 168 (norm32), line 246 (tie_hi), lines 249 to 252 (tie_lo)
     CRQ_Fold.v    sha256 4434b728db5f00e9fdd689ffeb5a0f8097acf990006ba39aeabcc1590917c4b8
                   lines 189 to 192 (crq_class), line 198 (turn)
     CRQ_Main.v    sha256 a3e3439529dd74c884d97d32cab11c38a5f54a6da24eb3e7453f33cacccf8667
                   lines 18 and 19 (tie_clear), lines 21 to 23 (CRQ_CLEAR)
   WHAT CHANGED. No body. crq_class is read with whole numbers in front, as CRQ_Fold.v read it; the others with real
   numbers in front, as their files read them. None of the eight used a word of the outside reviewer's file, and
   this file imports nothing of it (item CR-L3, option (a), of the same sheet): it rests on Coq's real numbers and
   on Flocq's power of two, bpow radix2. The three proof files had that file loaded, and it opened the same two
   notations beneath their own; that each body reads here as the term it was there is not stated.

   WHAT IS STATED. Nothing by this file alone. It defines CRQ_CLEAR, a proposition about the real sine and cosine
   and the grid of binary32 numbers. It mentions neither the kernel crq nor a bit pattern:
     for every class (un, k), a whole numerator un and an exponent k in one of the three ranges of crq_class, the
     angle being un / 2^k of a turn and at most one eighth of a turn, the number sin(2 pi un / 2^k) lies strictly
     between the two ties around one positive binary32 value N * 2^e, with un * 2^-k * 2^-95 to spare on both
     sides, and the number cos(2 pi un / 2^k) lies strictly between the two ties around one positive binary32
     value, with 2^-106 to spare on both sides.
   A tie is the midpoint of two neighbouring binary32 values; the tie above the greatest finite value is the
   midpoint of that value and 2^128. crq_class holds of finitely many pairs, so CRQ_CLEAR speaks of finitely many
   numbers: it is the finite check. The statement SINCOS32_CR_OF_CLEAR is: CRQ_CLEAR implies SINCOS32_CR.

   WHAT IS NOT STATED.
   - That CRQ_CLEAR holds. No file of this set says so. Whether, where and how it was checked is for records kept
     outside this file, not a clause.
   - That the two margins bound the kernel's error, and that the three ranges hold every numerator and exponent the
     kernel's two series can meet. Both are for the proof of SINCOS32_CR_OF_CLEAR to show; this file only fixes
     the numbers.
   - Anything about a bit pattern, a sign, a zero, an infinity or a NaN: this file has only positive values
     N * 2^e. SINCOS32_CR_Statement.v reads patterns.
   - Anything about a program in any language. *)
From Coq Require Import ZArith Reals.
From Flocq Require Import Core.

(* b2 e is 2^e as a real number, for any whole e *)
Notation b2 := (bpow radix2).

Local Open Scope Z_scope.

(* crq_class un k: the classes of the finite check, a folded numerator un and the exponent k of its denominator
   2^k, in three ranges; the header says what is not stated about them *)
Definition crq_class (un k : Z) : Prop :=
  (3 <= k <= 26 /\ 0 < un /\ 8 * un <= 2 ^ k) \/
  (27 <= k <= 149 /\ 8388608 <= un < 16777216) \/
  (k = 149 /\ 0 < un < 8388608).

Local Open Scope R_scope.

(* norm32 N e: N * 2^e is a positive binary32 value in its one form, a normal number or a nonzero subnormal one *)
Definition norm32 (N e : Z) : Prop :=
  ((8388608 <= N < 16777216 /\ -149 <= e <= 104) \/ (0 < N < 8388608 /\ e = -149))%Z.

(* tie_hi N e: the tie above N * 2^e, the midpoint of N * 2^e and (N + 1) * 2^e *)
Definition tie_hi (N e : Z) : R := IZR (2 * N + 1) * b2 (e - 1).

(* tie_lo N e: the tie below N * 2^e; below the lowest mantissa of a binade the grid is twice as fine *)
Definition tie_lo (N e : Z) : R :=
  if andb (Z.eqb N 8388608) (Z.ltb (-149) e)
  then IZR (4 * N - 1) * b2 (e - 2)
  else IZR (2 * N - 1) * b2 (e - 1).

(* tie_clear V err: V lies between the two ties around some binary32 value N * 2^e, with err to spare on both
   sides *)
Definition tie_clear (V err : R) : Prop :=
  exists N e : Z, norm32 N e /\ tie_lo N e + err < V /\ V + err < tie_hi N e.

(* turn un k: the angle of un / 2^k of a turn, in radians *)
Definition turn (un k : Z) : R := 2 * PI * (IZR un * b2 (- k)).

(* CRQ_CLEAR, the finite check: for every class, the true sine and the true cosine each clear of the ties by the
   margin written beside it *)
Definition CRQ_CLEAR : Prop := forall un k : Z, crq_class un k ->
  tie_clear (sin (turn un k)) (IZR un * b2 (- k) * b2 (-96)) /\
  tie_clear (cos (turn un k)) (b2 (-106)).

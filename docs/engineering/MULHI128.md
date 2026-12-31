<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# MULHI128: the high half of a 128-bit product, from one program to four printed texts

The conclusion of the work on `kernel/coq/mulhi128`, written by the assistant on 2026-12-28 (UTC). It is read with
`THEOREMS.md`, which lists what is proved and the folder gate's verdict. Claims below carry a grade: PROVEN
(a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), DECLARED (the
authors' word), NOT_MEASURED.

**What it is for.** `crql.h`, the integer sine and cosine of `kernel/coq/sincos32c`, multiplies two 128-bit numbers
and keeps the high half. This folder takes that one step, writes it as a program in a small language of 32-bit words,
and prints the program in four languages, so that the step from a proved program to a program text can be looked at
alone.

## What is proved

The statement `mulhi128.MULHI128_Statement.MULHI128` is proved by `mulhi128.MULHI128_Proof.MULHI128_proved`, which
`kernel/coq/mulhi128/Identity.v` types by the statement, with **no axiom** (PROVEN; the gate accepts only "Closed
under the global context"). Read the statement file, not this summary of it. Its parts, of which the first
two are the two statements of `kernel/coq/mulhi128/PC_Mulhi_Statement.v`; a part before them says that the program is
the one written in `printed/pc_s1_1.w32.txt`, in the contract's own form:

1. **The program does the steps.** On sixteen numbers below 2^16 the program of 376 instructions gives what the limb
   steps of the multiplication give (those steps are copied, line by line, from `kernel/coq/sincos32c`).
2. **The steps give the high half.** For two numbers of eight 16-bit limbs they give the eight limbs of the whole part
   of (the first times the second) / 2^128.
3. **The printers write the files.** Applied to the program they give four files of
   [`printed/`](../../kernel/coq/mulhi128/printed/), byte for byte: C, Rust, Python and Ørlǫg. (The file `rows.txt`
   beside them holds 202 rows of inputs, which the test below reads. The Ørlǫg text works through the same rows:
   they are the list `law_rows` of `PC_Program.v`, which the statement names. No statement names the file.)
4. **Each file, read by a meaning written down in the folder, does what the program does**, on every sixteen 32-bit
   words. For the Ørlǫg text this is said of its procedure.

Together: handed the limbs of two numbers, each printed text, by that meaning, gives the limbs of the high half of
their product.

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`). A proof shows that the
statement follows; it does not show that the statement is the right one.

## The proof

The program is a straight line: no branch, no loop, no memory (READ: `PC_W32_Contract.v`). Its formulas on unknown
inputs are computed once and compared with the formulas of the steps; a check of bounds, instruction by instruction,
shows where the cut to 32 bits changes nothing. The value of the steps is proved by adding up columns. The four texts
are compared with the files as long strings, and each text's tree is run by its meaning on unknown words.

## What is measured

[`demo/printed/check_printed.py`](../../demo/printed/README.md) builds and runs the C, Rust and Python texts on 20,202
rows of inputs, counting the low 16 bits of each input, and compares them with Python's whole numbers: no difference;
two copies of the texts with one change each were noticed, and a third, of the Rust text (MEASURED on 2026-12-28, one
computer: clang and rustc on Windows; GCC, clang and rustc in a Linux container).

## The gate

The folder's gate refuses 15 planted copies (MEASURED, on one host), each listed with its reason in
`kernel/coq/PLANT-REASONS.tsv`: wrong sums, a result that is not cut, a wrong shift, a wrong number in a file's head,
one byte of a file changed, printers and meanings that say something else, statements that ask for too much, a proof
without a step, an admitted theorem and an axiom. A refusal shows that the gate rejects the planted copy, not that the
copy's claim is false.

## What it does not show

- **That a compiler, an interpreter or a processor gives a text the meaning written down here.** Those meanings are to
  be read, clause by clause, against each language's own document.
- That a language's own grammar reads the text as the tree named in the statement.
- That the whole Ørlǫg law runs to its end: only its procedure is spoken of.
- That the copied lines are those of `kernel/coq/sincos32c`: they are (READ). The CI inventory compares the nine steps
  with those of `CRQL_Limb_Statement.v`, sentence by sentence; no check of this tree compares the other copied
  definitions (`word`, `bind`, `val`, `limbsn` and `lim`).
  The comments name a script for it, `copy_check.py`, and other working files that are not in this tree:
  `PC-MULHI-STATEMENT-READING.md`, `PC-W32-CONTRACT-READING.md`, `PC_Bridge_Statement.v`, `PC_Print_Law.v`,
  `FROZEN-CONTRACT.txt`, `PRINT-FORMAT-v1.md` and `LAW-FORMAT-v2.md`. The comments stay, because the owner's sha256 is
  of the whole file.
- That the C text of `crql.h` does the steps: that is a reading, as `docs/engineering/SINCOS32C.md` says. No line of
  `crql.h` changes, and only the test of `demo/printed/` uses the printed texts in this tree.
- Anything about the time a text takes, or about secrets. A straight line of instructions in the source does not show
  that a processor takes the same time on every input.

## Prior art

- Multiplying in limbs, column by column, is the schoolbook method; small limbs that leave room for the carries are
  usual (BearSSL's 15-bit words).
- **Machine-checked multiplication of wide numbers, down to a program text, exists and goes further.** Fiat
  Cryptography (Coq) makes modular arithmetic for whole curves and prints it in C, Rust, Go and others; HACL* (F*)
  proves whole libraries and extracts C. CompCert has a proof of how it splits 64-bit whole-number operations on
  32-bit targets (READ, summaries).
- **The printer.** Fiat Cryptography names its printer among the parts to be trusted, and the authors of a printer
  from Bedrock2 to Rust (CoqPL 2022) hoped to verify theirs later (READ, summaries). Here a theorem names the files'
  bytes, and what is trusted instead is the meaning of each printed form. CompCert's proof, down to assembly, trusts
  less.
- What is here: one small program, four languages, one statement. Nothing here is claimed to be new.

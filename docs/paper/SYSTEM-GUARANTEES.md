<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Skuldd: Proved Arithmetic, Prose Laws and a Deterministic Studio in One Repository

*Working draft of 2026-11-17, last revised on 2026-12-31 (UTC), written in the form of a systems paper. It reports
what is proved and what is measured, and grades everything else. Every graded claim carries READ (read in a file),
REPORTED (found by others or by agents, not rechecked here), NOT PROVEN, NOT MET or one of five grades: PROVEN (a
theorem Coq has checked), MEASURED (a run on record), DESIGNED (specified, not built), ARGUED (reasoning, not checked by
any run) or NOT MEASURED. Long evidence is collapsed.*

## Abstract

Some real-time simulations, lockstep competitive games among them, need the same numbers on every machine and in every
language that touches the simulation. Floating point gives that only when its behaviour is pinned down: the rounding
mode, contraction into fused operations, extended precision, flush-to-zero, NaN payloads and every library function.
This paper describes a repository that joins three subsystems built apart: **MathKernel**, binary32 functions computed
with binary64 or integer operations, a Coq model of two Direct3D square-root kernels, models of 64-bit arithmetic in
32-bit whole numbers, the basic operations on every 32-bit pattern, a printed 128-bit product, a walker that divides
only when it is set up, the product of two of Ørlǫg's fixed-point numbers, and statements on finite tables, integers and
straight lines between boxes, checked in Coq; **Ørlǫg**, a prose language whose programs are held to byte-identical
results (measured on one host, on the 13 programs of its corpus) on a reference interpreter and on Python, C99 and Rust
backends; and **Verðandi**, a deterministic studio and renderer. The guarantee proved today is narrow and exact: the
statement files that `THEOREMS.md` lists are proved in Coq 8.20.1 (PROVEN), those on finite tables and integers, on the
two products and on the walker, on no axiom, those on straight lines between boxes on two standard ones, the others with
Flocq 4.2.1 and no axiom beyond four standard ones. For one function pair, sine and cosine of 2πx, an exhaustive run of
a C transcription (not in this tree) over all 2^32 binary32 inputs found no result that is not faithfully rounded, every
zero with its required sign, and the one NaN pattern for every non-finite input (MEASURED). The bit-level law that would
turn that measurement into a theorem is stated; this tree holds no proof of it. The code generators that would carry the
kernel into C99, Rust and Python are designed, not built. A first printer, written in Coq, is PROVEN to give the C text
of `floor32` and `ceil32` that this tree quotes from an exhaustive sweep program; what that text means in C is trusted.
Two later folders print texts whose results are PROVEN by meanings of the languages that the authors wrote down; that
these are the languages' own is read, not proved. We describe the discipline that keeps these grades honest: statements
meant to be fixed before their proofs, gates that are shown to fail, the owner's own hashes, and documents that grade
every claim. We then argue, without measurement, how the merge could shorten work in art, design and engineering, and
say how most of these arguments would be measured.

## 1 Introduction

A lockstep multiplayer game sends inputs, not states, and trusts every peer to compute the same next state. A
replay system stores inputs and trusts the engine to recompute the same frames. A level editor shows a designer a
world and trusts the shipped game to behave the same way. Each of these trusts that arithmetic is deterministic
across machines, compilers and languages. IEEE 754 makes the basic operations deterministic under a fixed rounding
mode; nothing makes the rest deterministic by default. C compilers may fuse a multiply and an add, some by default
outside strict modes (reported, GCC and Clang manuals); 32-bit x86 may compute in extended precision; a program linked
with fast-math startup code may turn on flush-to-zero for every library in the process (reported, Clang manual);
Rust leaves NaN payloads unspecified (reported, RFC 3514); and transcendental functions differ between libraries.

The usual answers are fixed-point arithmetic, which gives up range and precision, or one blessed binary and
platform, which gives up portability. This repository takes a third route: keep binary64 floating point, pin its
behaviour by specification, and prove what each function computes.

**Contributions**, each with its present grade:
1. A discipline for numeric kernels in which each statement is to be written and hashed before its proof, each check
   is to be shown to fail on a planted fault, and the owner, not the author, is to compute the hashes that anchor the
   claims (DESIGNED; in use in part: not every statement file says that it was written before its proof, and this tree
   does not show the order; not every check has been shown to fail, and the owner has hashed the statement itself for
   some folders only: a folder's `FROZEN.txt`, where it has one, says whose hash it holds).
2. The proved statement files that `THEOREMS.md` lists: on binary32 functions computed in binary64; on a binary32 sine
   and cosine of 2πx computed in integer arithmetic, whose rounding rests on a finite check that a long gate proves,
   outside the folder's own gate; on a Coq model of two Direct3D square-root kernels on 32-bit words; on the C text that
   a printer in Coq gives for `floor32` and `ceil32`; on models of 64-bit IEEE 754 arithmetic in 32-bit whole numbers,
   and on one C text of it that Coq printed; on nine functions written from 32-bit patterns to 32-bit patterns, an exact
   dot product, and a word that says on which side of the true value an answer lies; on a faster text of the kernel in
   turns; on straight lines between boxes in the plane; and on finite tables and integers, on a 128-bit product and its
   texts in four languages, on a walker for a picture's floor and walls, and on the product of two of Ørlǫg's
   fixed-point numbers, by formulas copied by hand from its four texts, these last proved on no axiom (PROVEN; some
   approved as stated, the others candidates, section 3).
3. A bit-level law for the turns kernel (sine and cosine of 2πx) that speaks of 32-bit patterns in and out, of both
   conversions, of NaN bytes and of every intermediate value (stated; NOT PROVEN in this tree).
4. An exhaustive measurement of a C transcription of that law over all 2^32 inputs, against a correctly rounded oracle
   (MEASURED; section 5.3).
5. A hardened checking stack: a minimal harness, source rows that refuse risky Coq features, canaries, and
   refutations of planted claims (MEASURED).
6. The design of the merged repository: a shared operations record, one generic correspondence theorem, printers
   to C99, Rust and Python, one tree verdict and one anchors file (DESIGNED).

**What this paper does not claim.** The authors are the owner and AI assistants of one model family that work for the
owner. No reading of a statement here by a human outside them is on record, and only the owner has confirmed that a
statement says what was meant, for those approved as stated (section 3). `docs/GUARANTEES-LEDGER.md`, under Outside
reading, says which ones a model outside that family has read. None is adopted by its owner as final. Beyond one host,
only GitHub-hosted runners have run the kernel's checks (section 9). No C99, Rust, Python or Ørlǫg library of the
kernel's binary32 functions exists yet; the C sweep programs and Ørlǫg corpus laws of the five older ones (`narrow`,
`sqrt32`, `rsqrt32`, `hypot32`, `exp32`) under `verdandi/mathkernel/F32/orl` are unadmitted test renderings. No speed-up
for any person's work is measured.

## 2 The three subsystems

**MathKernel.** Most functions are first a real-number graph in which every rounding to binary64 is explicit (round to
nearest even, written RN64), proved to be at least a faithful rounding of the real function on its domain. The newer
kernels begin elsewhere: crq (`sincos32c`) is written on integers, the square-root kernels (`dxsqrt32`) on 32-bit
words, and `hypot32c` on IEEE binary64 operations. For the five older functions, the turns kernel, `floor32` and
`ceil32`, though not yet for `log32`, `sin32` or `cos32` on their own, an IEEE shape writes the same computation once,
polymorphic over a record of operations; instantiated at Flocq's binary64 operations, it is tied to the graph by a
theorem. For the turns kernel two more layers exist: a zero layer that fixes the sign of the result wherever the
function is exactly zero (that no other result is zero is MEASURED, section 5.3, and PROVEN for the graphs in Flocq's
model by `sincos32n`, not at the IEEE level), and the law, stated on 32-bit patterns. The kernel's folders
(`kernel/coq`) hold the proved statement files, their proofs, their plants (deliberately changed files each gate must
refuse) and their freeze lists.

**Ørlǫg.** A program is a numbered legal text. A reference interpreter is its authority by declaration, and three
generated backends, Python, C99 and Rust, are held to byte-identical output on a corpus run four ways on one host, and
the C99 and Rust runtimes to 34,405 runtime vectors in two files (READ, Ørlǫg's own brief and its record
`orlog/evidence/logb-scaleb-checks.txt`). Its floats are binary64, and every NaN is made canonical.

**Verðandi.** A deterministic studio over a frozen oracle: worlds are designed, previewed, admitted and undone through
a design tool, and rendered deterministically (READ, its own brief, which claims no determinism across platforms or
browsers).

## 3 Guarantees

| | Guarantee | Grade today | Evidence | What it does not show |
|---|---|---|---|---|
| G1 | Each statement file that `THEOREMS.md` lists is implied by its proof: in the flocq4 tier with no axiom beyond four standard ones, in the reals2 tier with none beyond two of these, in the noaxiom tier with none | PROVEN | each folder's gate; for two folders the stricter harness | that the statements are the right ones; anything about compiled code |
| G2 | The turns kernel on 32-bit patterns: every finite input gives a faithful rounding; zero signs as specified; every infinite or NaN input gives 0x7FC00000; on a finite input, every intermediate finite and moderate | stated, MEASURED on all 2^32 inputs | the exhaustive sweep (section 5.3), whose transcription and consoles are withheld from this tree with the law | a proof; that the transcription equals the law outside 2,096 sampled patterns; other hosts, compilers or MPFR builds; MPFR's correctness, which is trusted |
| G3 | Every backend (C99, Rust, Python; one for Ørlǫg planned, not yet designed) gives the same bytes as the proved program on every input | DESIGNED | none yet | — |
| G4 | The admitted floating-point state is checked at entry; conversions on integer bits make the turns kernel immune to flush-to-zero and denormals-are-zero | DESIGNED; immunity ARGUED from G2's measured ranges | that sweep's measured intermediate ranges | a check called at entry: a prototype exists (`kernel/runtime`; its README says where it was measured), and no library calls it |
| G5 | Every file of the tree is accounted for: two parts were blob-exact copies of pinned commits at the import, with every later change listed in `CHANGES-AFTER-IMPORT.md`, and the kernel's freeze lists match | MEASURED | the assembler's manifests; 665 of 665 freeze entries at the import | who wrote each file's content; that a listed change was ruled or is right; a file in a folder that the check leaves out (`__pycache__`, what the gates write under `kernel/coq`, the build folders of `orlog/` and `verdandi/`; none is tracked today) |
| G6 | A statement is read by someone outside the authors' model family before its owner adopts it | MET at statement level for the files that a model outside the authors' family has read (REPORTED: the owner's account; the reviews' texts are not in this tree), NOT MET for the others; `docs/GUARANTEES-LEDGER.md`, under Outside reading, names them | the review's findings, verified against the files (docs/GUARANTEES-LEDGER.md §1) | that a human outside the authors has read them; that the statements say what their owner meant; the law (G2), which was not in the review |

**G1 in plain words.** A statement is approved as stated when it is proved and the owner has read it and confirms that
it says what they meant and is as designed. It is a candidate when it is proved and not yet read by the owner as
approved. `README.md`, under Proved, gives each one's status. A proof shows that a statement follows from the axioms it
uses; it does not show that the statement says what its owner meant. That second question is why G6 exists, and why
the law (G2) is withheld from the published tree until an independent reviewer has written a blind formalisation of
the same convention and a gated proof shows that the law implies it.

**G2's scope.** Faithful rounding means the result is one of the two binary32 numbers around the real value, or the real
value itself if it is a binary32 number; it is not correct rounding, and the measurement shows the difference matters:
762 sine and 14,556 cosine results of 4,278,190,080 are faithful but not correctly rounded (MEASURED). Every NaN input
becomes the one pattern 0x7FC00000, by the owner's ruling; NaN payloads are not kept. A different kernel, crq, is proved
correctly rounded at every finite input, with the same conventions for zeros, infinities and NaNs, if a finite check
holds that a long gate proves, outside the folder's own gate (`docs/engineering/SINCOS32C.md`; `BOUNDARIES.md` rows B119
and B120); it is not the law's kernel.

## 4 Design

**One tree, one direction.** Verðandi and Ørlǫg may use the kernel; the kernel's proofs and gates use neither (the
`corpus` steps of two of its emitters, `kernel/coq/orl/emit.py` and `emit2.py`, run Ørlǫg's four executions against each
other and against the C program that the emitter writes, as a cross-check), and Ørlǫg is optional. Each part keeps its
own brief and its own checks; the root holds what
spans them (licence, provenance, the tree gate to come). Logical names in Coq are permanent once a frozen file imports
them: the kernel's prefixes, one per folder, stay, unmoved, and shared code is planned under a new sibling prefix
(DESIGNED).

**From hand renderings to one source** (DESIGNED). Today there are at least nine renderings of the turns kernel, most of
them kept by hand (reported: graph table, generated graph, IEEE shape typed by hand, ties, constants typed twice, zero
step, transcriptions) and two operation records with closed lists of constants. The design replaces them with:
- one operations record with open constants (an integer pair m, e meaning m·2^e), instantiated at Flocq's binary64,
  at the reals with explicit rounding, and at a flagged carrier that checks every intermediate;
- a straight-line program, a list of non-recursive instructions with sharing by index, so tier sources still define
  no recursive function (the source row refuses them);
- one soundness theorem: if every node is safe on the input set, both arms of every selection included, the binary64
  run equals the RN64 run node by node; a separate checker proves safety from light boxes, kept light because coqchk, by
  the authors' statement, replays every VM computation without the VM (`BOUNDARIES.md` row B001);
- printers, written in Coq's own language and evaluated by Coq, from a program to C99, Rust, Python and an
  S-expression, printing constants as 64-bit patterns and conversions as integer bit code. A gate row pins each
  committed file to the printer's output. What the printed text means under a compiler is shown only by sweeps,
  exhaustive for functions of one binary32 input and sampled for `narrow` and `hypot32`; the printers and compilers stay
  trusted, as in fiat-crypto (reported).

Built since, outside this design: `kernel/coq/fclink/CPrint.v`, a printer of the shapes of `floor32` and `ceil32` to
C text. FCLINK proves that its text is the one that `kernel/coq/fclink/KernelText.v` quotes from the sweep program
`kernel/coq/fclink/sweep_fc2.c`. The quote itself is checked in part by the gate (MEASURED) and in part by reading
(ARGUED, `BOUNDARIES.md` row B067). FCLINK also ties the text to the IEEE computation: take any relation between texts
and binary64 values that holds at the shapes' constants, is kept by their operations and relates the name `x` to an
input v; it then relates the printed text to the computation's result at v (FC_PARAM, PROVEN). That the two are
therefore built from the same operations in the same pattern is a reading, ARGUED in
`kernel/notes/FCLINK-TRUSTED-2026-11-22.md`, section 2. What the C text means stays trusted.

One measurement already supports the record's feasibility: the turns kernel's narrowing and the five older
functions' narrowing are the same term up to their records, accepted by Coq's kernel by reflexivity (MEASURED,
`kernel/hardening/r7-probes`).

**Gates and custody.** Each kernel folder has a gate that compiles it and its dependencies, has Coq check the closing
theorem against the type in the folder's `Identity.v` (`tools/ci/inventory.py` checks that this type is the statement),
reads Print Assumptions and coqchk, and refuses every plant. A minimal
harness runs none of the judged tree's scripts, only coqc and coqchk on its sources, and reads one recursive coqchk
summary strictly. A source row refuses recursive definitions, checking-flag changes and most of the Coq features named
by the upstream critical-bugs list that the tier does not use. Under the owner's custody ruling the owner computes the
sha256 of every statement file, for a new one before its proof begins, and of every freeze list, which holds the
statement's, and sets the list's as the anchor that CI gives the folder's gate (`kernel/coq/ANCHORS.md`). This tree does
not show the owner's own hash of every statement: a folder's `FROZEN.txt`, where it has one, says whose it is. For
`sincos32i` and `sincos32z` the harness is given the owner's values, never values read from the tree. Planned: one tree
verdict, one append-only anchors file whose head the owner computes (DESIGNED).

**Language surfaces** (DESIGNED). The same proved program, printed in three programming languages: a C99 header and source taking and
returning 32-bit patterns; a std-only Rust module; a standard-library Python module (Ørlǫg's use of the kernel is planned, not yet designed). Each is usable alone,
and any mix of them gives the same bytes, since each runs the same operations in the same order under the one admitted
floating-point state.

## 5 Evaluation

All runs in this section are on one Windows host. The Coq runs and the sweep ran in a pinned container image (Coq
8.20.1, Flocq 4.2.1) with no network; the source rows ran with the host's own Python. The containers of the hardening
runs and of the sweep had the judged files mounted read-only, while the folder gates mount the tree writable and fail
their last row if anything in it changed outside their own output folders. Each claim below is MEASURED unless marked;
most say what they do not show.

### 5.1 Proof checking

`THEOREMS.md` says when each folder's gate ran on that host and where its console is. The minimal harness held 8 of 8
rows on `sincos32i` and `sincos32z` with the owner's own anchors; it has run on no other folder.

<details>
<summary>The harness's rows, its canaries, and what they do not show</summary>

Rows: (1) the freeze list's sha256 is the owner's anchor; (2) the list is well formed; (3) every listed file has its
listed sha256; (4) the list covers the import closure; (5) a fresh root holds exactly the listed sources; (6) they
compile in import order; (7) the harness's own check file types the theorem by the statement and Print Assumptions
lists exactly the four axioms; (8) one recursive coqchk, its whole summary read strictly. Canaries, each run once with
the harness's first version: a wrong anchor failed row 1 only; one added comment line failed rows 3 and 5 only (the
compiled objects were byte-identical to the clean tree's, so only the byte rows see a comment change); an admitted top
theorem with the list rewritten to match failed rows 7 and 8; an unlisted import failed row 4 and, as a consequence,
rows 6 to 8. The expected rows were not written down before those runs, so the match is ARGUED. The comment canary ran
again with version 2, its failing rows (3 and 5) written down first; exactly those failed. Not shown: another host; a
Coq release other than 8.20.1; that the harness itself is right, since it was written by the same authors.

</details>

### 5.2 The checks fail when they should

The authors found two gaps in their own first source row: it scanned one line at a time, and it did not read strings
inside comments as Coq does. Both were shown to be real, in Coq: a checking-flag command split over two lines really
switched guard checking off, and a quoted `*)` inside a comment really hid a command (Coq itself warns about it). Even
then, the effect of a hidden unguarded fixpoint reached coqchk's summary, and the harness's summary reader refused it:
the gap was in the source row only. Version 2 fixed both. Version 3 added refusals for most of the critical-bugs
triggers that the tier does not use, and version 4, which CI runs beside it, refuses further spellings of five of them.
The predictions of versions 2, 3 and 4 were written before their runs. Those of versions 2 and 3 held. Of version 4's,
CI checks on every run those about its planted files and the tree's freeze lists
(`tools/ci/tests/test_feature_row4.py`), not those that compare it with version 3.

<details>
<summary>The plants and their labels</summary>

The plants of `sincos32i` and `sincos32z` are labelled (`kernel/hardening/plants/PLANT-LABELS.md` gives the counts).
Most are refuted by a Coq theorem: the planted claim is shown false at a named input. A few are variants that may be
true, none is function-equivalent, and the rest change no statement and are refused by the assumption reading or by
compilation. A refusal by a gate shows that the gate rejects the file, not that the planted claim is false; a refutation
shows the latter. For the plants of the other folders, what is known of the claim, where it was judged, stands in the
field `what` of the plant's entry in the folder's `gate.json`; the entries of `f32`, `p32`, `p32r`, `exp32` and `exp32r`
have no such field. `kernel/coq/PLANT-REASONS.tsv` gives a reason for each of
the planted copies of all folders, and what the gate prints when it refuses it; `BOUNDARIES.md`, row B148, says what
a reading of them found.

</details>

### 5.3 Exhaustive measurement of the turns kernel

A C transcription of the turns kernel's law, first shown equal bit for bit to Coq's own evaluation of the law at
2,096 patterns, was run on all 2^32 inputs beside GNU MPFR's correctly rounded sine and cosine of 2πx, with ten
predictions written before the run. All ten held.

<details>
<summary>Counts, digests and what the sweep does not show</summary>

Not faithful: 0 of 4,278,190,080 finite inputs, for both functions. Sine zero results 1,795,162,112 (897,581,056 of
each sign), each with the input's sign, exactly where 2x is a whole number; cosine zero results 16,777,216, all +0,
exactly where 4x is an odd whole number. All 16,777,216 infinite and NaN inputs give 0x7FC00000. No value computed on a
finite input is non-finite, and each is a zero or of magnitude between 2^-400 and 2^400 (smallest 0x1.810231811663dp-301,
largest 2^128 - 2^104). The integer-bit conversions equal the hardware conversions on every finite input and result.
Reported, not predicted: results equal to MPFR's round to nearest, sine 4,278,189,318 and cosine 4,278,175,524. Wall time 1,146 s on
12 worker processes. Digests of the results: sine 93a4a68e97524b7d7a235f135260ede57f23ab510f00fc10ca85245876d7e694,
cosine 8eaa582fa2c0b97566447b9cf0b06f1e189e83825f02d0b990fec9c466adeaf7. Not shown: a proof; that the transcription
equals the law outside the 2,096 sampled patterns (a planned Coq run over all inputs would compare per-block
digests); another host, compiler or MPFR build; MPFR's own correctness, which is trusted.

</details>

### 5.4 An unusual input

The kernel's reduction computes N(x) = (x + C) − C with C = 3·2^51 to find the nearest whole number. For every
binary32 input of magnitude at least 2^23, which is already a whole number, N(x) = x except at x = +2^106, where the
addition rounds back to x and the subtraction, starting from the bottom of a binade, rounds down to 2^106 − 2^53. The
values that follow (f = 2^53, q = k = 2^55, r = +0) are all discarded by the kernel's selections, and both functions
still return the right results, +0 and 1. Thirty-two Coq examples, accepted by coqc and a recursive coqchk, give the values at ±2^106 and N and r at +2^104, +2^105, +2^107 and the two binary32 neighbours of +2^106 (MEASURED, `kernel/hardening/big106`); that it is the only such input is MEASURED by the exhaustive sweep and
ARGUED by a short derivation; this tree holds no proof of the general lemma the law's proof needs.

### 5.5 Trusting Coq

Coq's own project keeps a list of critical bugs (`dev/doc/critical-bugs.md` in its repository). Read entry by entry, by
2026-11-17 (REPORTED; agents of the authors' family, with an adversarial check that upheld 45 of 46 labels and found no
entry missing), 45 entries affect Coq 8.20.1 and one is unclear; a count of the version ranges in that day's list (103
entries, commit bd52a243) gives the same (REPORTED, 2026-12-24). The check refuted one label: the tier's `field` calls
reach the `vm_cast_no_check` of entry #16891, which coqchk's re-check covers as it covers the VM entries below. For the
others, the reading found no trigger in the tier's own sources but Coq's virtual machine:
- the triggers of most are constructs the tier does not use, which versions 3 and 4 of the source row now refuse on
  every run (MEASURED: both hold on the tier and refuse each of their plants);
- the tier does use Coq's virtual machine (vm_compute, and the lia, lra, ring and field tactics build VM casts), so the
  VM entries are covered by a different fact: every proof of the folders' gates is re-checked by coqchk, which by the
  authors' statement does not use the VM (`BOUNDARIES.md` row B001; not measured here); the long gate of `sincos32c` has
  been re-checked that way on one host only, before its last file took its present form
  (`kernel/longgate/sincos32c/README.md`);
- fifteen entries could be reached only through library code, chiefly guard-checker and module-system bugs; closing
  them needs a second, later Coq release to re-check the libraries, which needs a download and the owner's word.

The list grows: on 2026-12-24 (commit 3e800caf) it holds eleven more entries, and eight of them name 8.20.1 in their
range. The source rows refuse what seven of the eight need (native compilation, primitive arrays, `SProp`, rewrite
rules or a plugin); the eighth is a VM bug, covered like the VM entries above (REPORTED). Whether library code can
reach any of the eight was not read.

Three guard-checker bugs have CVE records that name Coq 8.20.1 in their range: CVE-2026-72703, CVE-2026-72704 and
CVE-2026-72705. Each lets the checker accept a recursive definition that does not terminate. The first gives a proof of
False on no axiom; Rocq 9.2.0 fixes it. The published proof for the second also uses two axioms that follow from
univalence; its issue (22024) is open, and no release fixes it. The third came with Rocq 9.0.1 and 9.1.0 and is not in
8.20.1, although its record names every version before 9.2.0: so say Coq's own list and the kernel's texts of 8.20.1
and 9.0.1 (REPORTED, 2026-12-24: the records, the oss-security posts, Coq's list and its issues, the two texts). Each
needs a recursive definition in the source being checked, and the tier's own files hold none: outside the plants, no
`.v` file under `kernel/` or `verdandi/mathkernel/` declares a `Fixpoint`, `CoFixpoint`, `Function` or `Equations`
definition or uses a `fix` or `cofix` term (MEASURED on 2026-12-07 by a text search, which does not read what a
notation or a tactic could build), and the source rows refuse recursive definitions on every run (MEASURED, as above).
So the first two could be reached only through library code, like the fifteen entries above. coqchk's re-check does not
cover them: Coq's list says so of the first, and coqchk shares the kernel's code (ARGUED for the second). A release
from 9.2.0 on would close the first. Two more CVE records name 8.20.1, CVE-2026-72714 and CVE-2020-37268; both bugs
need universe checking switched off in a source, which the source rows refuse (REPORTED, 2026-12-24: the records and
Coq's list).

Checkers by others, not run here: MetaRocq (formerly MetaCoq) has a type checker for Coq's calculus, proved correct in
Coq, with a release for Coq 8.20. It assumes normalization and the guard condition, so it would not close these entries
(ARGUED). rocq-comparator, a judge for Rocq 9.2, sorts every built-in command on Rocq's own syntax tree, where the
source rows read text (REPORTED, 2026-12-24).

### 5.6 Assembly and provenance

The import commit's tree is built by one script from three sources; every later change is listed in `CHANGES-AFTER-IMPORT.md`. Ørlǫg and Verðandi are taken blob by blob at pinned commits, each
blob's git object id recomputed. The kernel is copied byte
for byte and its 13 freeze lists (665 entries) are checked against the copy. A privacy and naming scan of the whole tree was run outside it; the changes it led to are listed, with the rulings they carry out, in `CHANGES-AFTER-IMPORT.md`.

## 6 How the merge could speed art, design and engineering

*What this section says about people's work is ARGUED; none of that is measured. Facts from sections 3 and 5 keep their
grades. Each subsection but the last ends with how it would be measured.*

**Art.** An artist works in a tool (Verðandi's studio, or another editor fed by it) and the result ships in a
runtime. When the tool and the runtime compute geometry, animation curves and procedural placement with the same
proved functions, printed into each language from one source, what the artist sees and what ships can be the same
bytes. That removes a class of late surprises: a prop that clips on one platform, a procedural forest that grows
differently in the build. *Measure:* across a corpus of scenes, count the pixel or geometry differences between the
tool's preview and the shipped build on each platform, with and without the shared kernel.

**Design.** Byte-identical recomputation makes every design change a clean experiment: replay the same inputs before
and after, and the only differences are the change's own. Ørlǫg adds a layer a designer can read: rules written as
numbered prose, whose outputs are held byte-identical across four executions on Ørlǫg's corpus; all four read the prose through one shared front end. *Measure:* the time to find which change
caused a behaviour difference (a bisection over recorded sessions), with exact replay against approximate replay.

**Engineering.** One source for each function replaces several hand-kept renderings in several languages, so a fix
is made once. For the turns kernel, the proofs fix, at binary64, the sign of the result at each exact zero and a NaN
result for each non-finite input; `docs/GUARANTEES-LEDGER.md`, section 1, lists the other functions that state such
rules. Finite
intermediates in discarded branches are a clause of the turns kernel's law, measured (section 5.3), not proved in
this tree. Lockstep networking stops needing float workarounds when every peer
computes the same bits. The gates catch regressions before review. *Measure:* defects per thousand lines in numeric
code; desynchronisation rate in lockstep soak tests across platforms; time from a numeric fix to its release in all
languages.

**The symbiosis.** Each part gives the others something they lack. The kernel would give Ørlǫg and Verðandi functions whose Coq shapes are proved, not just tested, once printers carry them into code (G3, DESIGNED). Ørlǫg would give the kernel a fourth execution path and a readable
law layer, and its discipline of byte-identical backends is the model for the kernel's printers. Verðandi would give the
kernel a demanding consumer and a visual oracle: a deterministic renderer shows a wrong result as a difference in its
output bytes when the error reaches a pixel, which a one-bit error need not do. All three share one way of working:
claims graded, checks shown to fail, records changed only by the owner's ruling and listed (`CHANGES-AFTER-IMPORT.md`
lists each change after the import, file by file, with the ruling it carries out where it has one).

## 7 Prior art

Agents of the authors' family read nearly all the works below at their sources on 2026-12-24 and 25 (REPORTED); none is
copied.

- **Correct rounding and exhaustive testing.** CORE-MATH provides correctly rounded functions, checks its univariate
  binary32 functions exhaustively (bivariate ones on known hard cases), and has functions in GNU libc
  (core-math.gitlabpages.inria.fr). Its page lists proofs on paper for ten of its binary64 functions, and parts of two
  are being proved in Coq (P. Zimmermann and W. Lee, talk of August 2026). RLIBM approximates the correctly rounded
  result with one polynomial for several formats and rounding modes; LLVM's logf and log2f use RLIBM's polynomials and,
  by RLIBM's page, LLVM's expf and exp2f its range reduction (people.cs.rutgers.edu/~sn349/rlibm). LLVM's libc aims at
  correct rounding in all rounding modes and has an exhaustive test for each univariate single-precision function, in
  four modes (libc.llvm.org/math). These give stronger rounding, by testing and analysis, than the functions here that
  are proved faithful only; `sqrt32` (`sqrt32cr`), `rsqrt32` (`rsqrt32cr`), `dxsqrt32`, `hypot32c` and, with the finite
  check CRQ_CLEAR that a long gate proves, `sincos32c` are proved nearest, ties to even; the four functions of `raise32`
  only where the true value is clear of a halfway point, which is measured of every input, for the smallest argued, and
  not proved. This kernel's bit-level rules for NaN, zero signs and intermediates, for the turns kernel, are a law that
  is stated and measured, withheld from this tree and not proved in it.
- **Rounding proved by machine.** Others go further than this kernel. Every function that is proved faithful only here
  (`exp32`, `log32`, `sin32`, `cos32`) is proved correctly rounded in Lean 4 by Mathri (github.com/lifthrasiir/mathri:
  four rounding modes; C is printed from the proved programs; lists of hard cases are assumed, and an optional build
  proves those of the binary32 exp, log, sin and cos), as-if (github.com/phongndo/as-if: to nearest, on definitions
  made from C and, by 25 December 2026, on the machine code of two builds, over models of the instructions written by
  hand), FloatLib (arXiv:2609.19352: every binary format and rounding mode) and Azurite (github.com/mhogrefe/azurite:
  any precision, no limit on the exponent). as-if also proves that the three steps of `rsqrt32` give the nearest
  result (2026-12-21), as `rsqrt32cr` does here since, and Acorn (github.com/rbeauchamp/acorn) an error of at most 1/2
  + 2^-15 ulp for an exponential and a logarithm built like `exp32` and `log32`. rattle
  (github.com/anthropics/rattle), with a proof assistant of its own, has these four, sine and cosine up to 6.5 in
  size, and carries its theorems to machine code.
- **In Coq, and earlier.** OpenSeCura (github.com/OpenSeCura/Library) proves the conversions, square root and rounding
  to whole numbers of a RISC-V unit equal to Flocq's, for every word, mode and flag. For binary64: MorphIQ Numerics
  (github.com/MorphIQ-Labs/morphiq-numerics) proves models of its exp and log correctly rounded, given published hard
  cases, and of its sine and cosine within 1/2 + 2^-145 ulp; L. Théry and L. Rideau prove that a model of the first
  phase of CORE-MATH's power function, with wider error constants than the program's, rounds correctly whenever it
  answers (github.com/thery/ExpFloat); F. Faissole, P. Geneau de Lamarlière and G. Melquiond prove a program that
  encloses exp x between two numbers (ITP 2024). Earlier, in HOL Light, J. Harrison proved P. T. P. Tang's binary32
  exponential (1997, 2000: below 0.54 ulp for normal results, with the overflow rule) and, for Itanium, sine and cosine
  (2000) and a correctly rounded square root (2003); in ACL2, D. Russinoff proved the square roots of AMD's K7 and K5
  (1998, 1999), the last step to the root on paper.
- **Verified floating point in proof assistants.** Flocq formalises IEEE 754 in Coq and underlies this work.
  VCFloat proves round-off error bounds of floating-point expressions against exact reals
  (github.com/VeriNum/vcfloat); its expressions hold no selection and no shared stage, and its claim is a bound, where
  this kernel's is exact equality with a graph that rounds explicitly. CoqInterval and Gappa prove interval and
  rounding facts. The nearest precedent for the planned design is CoqInterval's `Language` folder (4.11.1; there since
  4.8.0, its tables and `equivPrim` since 4.10.0; P. Geneau de Lamarlière, G. Melquiond and F. Faissole, ARITH 2023,
  and the ITP 2024 paper named above): programs with shared stages and tables, and one proved theorem for all of them,
  that a program whose side conditions hold gives in binary64 what it gives over the reals with explicit rounding
  (`equivPrim`, in `Lang_expr.v`). So the planned theorem exists there, without a selection; no printer was found in
  the release. Mathri's programs have selection, sharing and a printer to C.
- **Code generated from proofs.** fiat-crypto proves field arithmetic in Coq and prints it as C, Rust, Go and more; it
  gives no quality guarantee for the code it generates, and its last step, to text, is not proved
  (github.com/mit-plv/fiat-crypto). bedrock2 prints C from Coq without extraction (github.com/mit-plv/bedrock2). HACL*
  proves code in a subset of F* and ships the C that a compiler, KaRaMeL, makes of it (github.com/hacl-star/hacl-star).
  Mathri prints proved numeric functions as C. The planned printers follow their discipline: committed output pinned to
  the printer, printers trusted. FCLINK prints in the way called tagless final (J. Carette, O. Kiselyov, C. Shan, 2009):
  one term, read once as text and once as a computation. What the printed C means is trusted here. Others prove more of
  it: CertiRocq (formerly CertiCoq) compiles Coq functions to Clight, a subset of C, with a theorem on what the result
  does and a trusted printer (github.com/CertiRocq/certirocq), and A. W. Appel and Y. Bertot verified a square root
  written in C through VST (`docs/engineering/DXSQRT32.md`, row S4).
- **Language-level floating point.** Rust specifies its basic operations as IEEE 754 and leaves a NaN's sign and payload
  open (rust-lang.github.io/rfcs/3514-float-semantics.html). GCC contracts into fused operations by default except in a
  standard C mode such as `-std=c99`, and Clang does so within one statement even there (gcc.gnu.org, clang.llvm.org).
  Python packs binary32 and binary64 as IEEE everywhere (docs.python.org). These facts set the build flags and the
  integer-bit conversions of the design. Stricter rules exist: an extension of C has a pragma for reproducible results
  (ISO/IEC TS 18661-5, 2016, not read; described in WG14's N2122), Java has required strict IEEE evaluation since
  version 17, and WebAssembly's deterministic profile and RISC-V fix the NaN that an operation returns to the pattern
  used here, 0x7FC00000 (`docs/engineering/DXSQRT32.md`, row S9).

What else differs from the works above, with no claim to be first: a law on bit patterns that covers NaN bytes, zero
signs and discarded branches (stated and measured; withheld from this tree and not proved in it). as-if proves two parts
of such a law for its own `sinpif`, as a Lean definition on 32-bit words: the same NaN pattern and the sign of every
zero. A custody discipline in which the owner, not the author, computes the hashes (section 4) has older relatives
outside proof work, Go's checksum database among them (`README.md`, the custody row). For the gates' identity check the
nearest prior work is the Coq test files of Software Foundations (public since 2018), the check files of proving
contests (2019), Lean's Comparator and, for Rocq 9.2, rocq-comparator (github.com/LLM4Rocq/rocq-comparator); for the
plants it is mutation testing (`docs/engineering/DXSQRT32.md`, rows C3 and C4).

## 8 Intellectual property

- **Ownership and authorship.** The repository's owner holds it. Apart from the licence text in its three `LICENSE`
  files (the Free Software Foundation's), nine fdlibm 5.3 source files and the short functions by other authors that
  `THIRD-PARTY.md` names (Third parties, below), its text, code and proofs were written by the owner and by AI
  assistants working for the owner, as its records state. How copyright applies to machine-written parts is a legal
  question this paper does not answer.
- **Licences.** The repository, apart from those files and functions, is offered under the GNU Affero General Public
  License version 3 only, whose exact text is in `LICENSE` (the same bytes as in the Ørlǫg and Verðandi repositories),
  and under a separate commercial licence from the copyright holder; `LICENSING.txt` gives the contact, in plain text.
- **Third parties.** Coq (LGPL-2.1), Flocq (LGPL-3.0 or later), GNU MPFR (LGPL-3.0 or later) and the compilers are tools
  the build runs; none is copied into the tree. CoqInterval (CeCILL-C) was studied for its pattern; none of its code was
  copied. Verðandi's art layer names engine content by path for an optional integration, under that engine's licence; no
  such content is in the tree. Nine fdlibm 5.3 source files (Sun Microsystems, under a permissive notice that must be
  kept) are copied into `verdandi/mathkernel/ORACLE/src` as the oracle of `verdandi/mathkernel`. Verðandi's graybox
  holds fdlibm's sine, cosine and atan2 written again in JavaScript and Python, nearly statement by statement. Some
  short functions in Verðandi's web pages and in Ørlǫg's C runtime are other authors' text; `THIRD-PARTY.md` names them,
  holds their notices and lists what was checked.
- **Patents and trademarks.** The AGPL-3.0's section 11 grants a patent licence from each contributor for the contents
  of its contributor version, that is, the work as that contributor licenses it; this paper makes no patent claim. Names
  of other products belong to their owners.
- **Contributions.** Because of the commercial licence, contributions from others need terms that let the holder
  license them both ways; until such terms exist, none is accepted.
- This section describes; it is not legal advice.

## 9 Limitations and threats to validity

One host ran everything that section 5 reports. On every push and pull request GitHub-hosted runners also run the folder
gates against the owner's anchors, the source rows, the manifest check, the examples and, on x86-64 and arm64, the
floating-point guard, the floor32/ceil32 sweep, the C step of `dxsqrt32`'s model check, the check of the page on
`crql.h` and that of the printed texts; the long gate of `sincos32c` runs there when it is started by hand.
`docs/engineering/MATHKERNEL-LINUX-CI.md` lists runs that held (MEASURED). They add other machines and a second build of
the same releases, not a second Coq release. One model family wrote and checked the statements, the proofs and the
checks, and agreement within one family
is corroboration, not proof. Coq's kernel and checker share one code base. MPFR, the compilers, the meaning in C of the
text FCLINK's printer prints, the meanings of C, Rust, Python and Ørlǫg written down in `sf64c` and `mulhi128`, and the
printers to come are trusted. No reading of the statements by a human third party
is on record, nor a secondary verification with acceptance by one, which would be useful further support. This tree
holds no proof of the law of section 3. The benefits of section 6 are not measured. No GPU result is part of this
guarantee; `docs/engineering/GPU-BIT-EXACTNESS.md` says how a GPU kernel can stay outside Direct3D's 32-bit
floating-point latitude, and what one device measured.

## 10 Conclusion

The repository's present guarantee is small and exact: proved statement files that a reader can check, exhaustive
measurements, among them two function pairs (sine and cosine of 2πx; floor32 and ceil32, whose sweep records are in
`kernel/records/`), and a record of every file's origin. Its design shows how the same proved source can reach three
languages and a studio without any claim outrunning its evidence. The next steps are the ones that change a grade: the
law's proof, the printers, the turns kernel's exhaustive measurement on a second host, and a second Coq release.

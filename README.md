<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Skuldd: MathKernel, Ørlǫg and Verðandi in one tree

**Licence:** [AGPL-3.0-only](LICENSE), and a commercial licence on request ([LICENSING.txt](LICENSING.txt)); nine
fdlibm files and some short functions are other authors' work and keep their terms ([THIRD-PARTY.md](THIRD-PARTY.md)).
**Status:** in work. No release has been made; the branch `main` is what there is. Nothing here is adopted as final by
its owner (this repository's account) unless a file says so.
**Theorems:** every proved claim of the kernel is listed in [THEOREMS.md](THEOREMS.md).

**What it is for.** Some simulations, competitive games among them, need the same numbers on every machine. This
repository holds small mathematical functions on 32-bit floating-point numbers with proofs, checked by the proof checker
Coq, of how close each answer is to the true one; and, built apart from them, a programming language and a studio with
the same aim; neither claims yet to reach it on every machine (their own documents say what was checked). AI assistants
working for the owner wrote the statements and the proofs. No reading of a statement by a person outside is on record
yet.

**Try what one theorem says.** The long side of a right triangle whose short sides are 32-bit numbers is seldom a 32-bit
number itself, so the best answer is the nearest one. The function `hypot32c`, written in Coq, always gives it, unless
it is too large for 32 bits. This is proved ([the statement](kernel/coq/hypot32c/HYPOT32C_Statement.v)). To see the
function's steps in Python beside your own computer's `hypotf`, run this in a clone of the repository (Python 3.8 or
later):

    python3 demo/nearest/try_hypot.py

On one Windows computer `hypotf` took the wrong one of two neighbours on 11,055 of 22,074 pairs built to be hard, each
time by a hair, and on none of 200,000 random pairs; the steps missed none (MEASURED, [BOUNDARIES.md](BOUNDARIES.md) row
B146). That is [a test](demo/nearest/README.md) and not the proof. C leaves the accuracy of `hypotf` to each library, so
two computers may give different bits; the nearest number is the same on both.

Three subsystems, built apart, in one tree:

| Part | What it is | Its own brief |
|---|---|---|
| [`kernel/`](kernel) | MathKernel: proofs, checked by Coq, about functions on 32-bit floating-point numbers (binary32), such as square root, hypotenuse, exponential, logarithm, sine, cosine, floor and ceiling, computed with binary64 operations or with whole numbers; about 64-bit floating-point arithmetic done in 32-bit whole numbers; and about finite structures, whole numbers and straight lines between boxes. The proofs are about Coq models of the functions; no library of them exists yet (see Not done yet) | this file and [AGENTS.md](AGENTS.md) |
| [`orlog/`](orlog) | Ørlǫg: a programming language in which a program is a numbered legal text; on its corpus programs a reference interpreter and Python, C99 and Rust backends are held to byte-identical output | [orlog/AGENTS.md](orlog/AGENTS.md) |
| [`verdandi/`](verdandi) | Verðandi: a deterministic studio, in which worlds are designed, and a renderer | [verdandi/AGENTS.md](verdandi/AGENTS.md) |

Verðandi and Ørlǫg may use the kernel; the kernel's proofs and gates use neither. This repository's CI runs neither
Ørlǫg's self-test nor Verðandi's gate ([BOUNDARIES.md](BOUNDARIES.md) rows B098 and B099). Where every file came from:
[PROVENANCE.md](PROVENANCE.md) for the import, [CHANGES-AFTER-IMPORT.md](CHANGES-AFTER-IMPORT.md) for every change
since. Why the three belong together: [the paper](docs/paper/SYSTEM-GUARANTEES.md).

## Proved

The table lists the statements whose proofs Coq accepts; what is only read or measured is folded below it and says so.
Each statement file below, with the files of definitions it imports, is the claim: read it, not a summary of it. A
reading aid in words is folded below the table, and [plain examples](kernel/records/examples/EXAMPLES.md), such as the
computed square root of 2, are derived from the statements by Coq. A folder's gate is the script that compiles and
checks its proofs. The proofs are in three tiers, and each folder's `gate.json` names its tier:

- **flocq4**: the closing theorems of a folder, taken together, rest on exactly four axioms of Coq's standard library,
  as its gate's Print Assumptions row reads: `ClassicalDedekindReals.sig_not_dec`,
  `ClassicalDedekindReals.sig_forall_dec`, `FunctionalExtensionality.functional_extensionality_dep` and
  `Classical_Prop.classic`. The statement's sha256 is held in the folder's `FROZEN4.txt`.
- **reals2** (`sightline`, `onewall`): each closing theorem rests on exactly two of these four,
  `ClassicalDedekindReals.sig_forall_dec` and `FunctionalExtensionality.functional_extensionality_dep`, which Coq's real
  numbers bring along. The gate script and the kind of freeze list are those of the first tier.
- **noaxiom**: the closing theorems rest on no axiom: the gate accepts only the Print Assumptions line "Closed under the
  global context". The statement's sha256 is held in the folder's `FROZEN5.txt`.

Each statement's name and closing theorem, and each gate's count, are in [THEOREMS.md](THEOREMS.md).

Under each status stands what is proved of the results, on the inputs that the statement names:

- **exact**: the true value itself; nothing is rounded.
- **correct**: the true value rounded once, to the nearest number of the format, ties to even.
- **faithful**: one of the two numbers beside the true value, or the true value itself where it is one; not always the
  nearest. [LIMITATIONS.md](kernel/notes/LIMITATIONS.md) says how often it is not.

**No new word** means that the statement adds something else about results that another row names, and **no result**
that it is not about a computed result. Where a row sends you to a function of `raise32` for the nearest number, a
condition stands behind it that is measured and argued, not proved (the row `raise32`). Most values of exp, ln, sine and
cosine are no binary32 number, so for these correct is the most there is. The words are a reading aid; the statement
file is the claim.

| Folder | Statement file | Status |
|---|---|---|
| `f32` | [`F32_Statement.v`](kernel/coq/f32/F32_Statement.v) | approved as stated<hr><span>faithful (a lemma)</span> |
| `p32` | [`P32_Statement.v`](kernel/coq/p32/P32_Statement.v) | approved as stated<hr><span>`narrow` correct; the others faithful, and correct by `sqrt32cr`, `rsqrt32cr`; for `hypot32` use `hypot32c`</span> |
| `p32r` | [`P32R_Statement.v`](kernel/coq/p32r/P32R_Statement.v) | approved as stated<hr><span>no new word: where the results of `p32` are finite</span> |
| `exp32` | [`EXP32_Statement.v`](kernel/coq/exp32/EXP32_Statement.v) | approved as stated<hr><span>faithful; for the nearest number, from about -103.97 up, use `exp32d` of `raise32`</span> |
| `exp32r` | [`RANGE_Statement.v`](kernel/coq/exp32r/RANGE_Statement.v) | approved as stated<hr><span>no new word: where exp and the result of `exp32` stay in range</span> |
| `ieee64` | [`IEEE64_Statement.v`](kernel/coq/ieee64/IEEE64_Statement.v) | approved as stated<hr><span>no new word: IEEE operations give the same values</span> |
| `sin32` | [`SIN32_Statement.v`](kernel/coq/sin32/SIN32_Statement.v) | approved as stated<hr><span>faithful; for the nearest number use `sin32c` of `raise32`</span> |
| `cos32` | [`COS32_Statement.v`](kernel/coq/cos32/COS32_Statement.v) | approved as stated<hr><span>faithful; for the nearest number use `cos32c` of `raise32`</span> |
| `log32` | [`LOG32_Statement.v`](kernel/coq/log32/LOG32_Statement.v) | approved as stated<hr><span>faithful; for the nearest number use `log32c` of `raise32`</span> |
| `sincos32` | [`SINCOS32_Statement.v`](kernel/coq/sincos32/SINCOS32_Statement.v) | approved as stated<hr><span>faithful, and exact where 4x is a whole number; for the nearest number use `sincos32c`</span> |
| `compose` | [`COMPOSE_Statement.v`](kernel/coq/compose/COMPOSE_Statement.v) | approved as stated<hr><span>`narrow` correct; the others faithful</span> |
| `sincos32i` | [`SINCOS32_IEEE_Statement.v`](kernel/coq/sincos32i/SINCOS32_IEEE_Statement.v) (`SINCOS32_IEEE`) | approved as stated<hr><span>no new word: IEEE operations give the same values</span> |
| `sincos32z` | [`SINCOS32_IEEE_Zero_Statement.v`](kernel/coq/sincos32z/SINCOS32_IEEE_Zero_Statement.v) (`SINCOS32_IEEE_ZERO`) | approved as stated<hr><span>no new word: signs of zero, infinities and NaN</span> |
| `sincos32n` | [`SINCOS32_NONZERO_Statement.v`](kernel/coq/sincos32n/SINCOS32_NONZERO_Statement.v) | approved as stated<hr><span>no new word: a zero comes out only where the true value is zero</span> |
| `exp32a` | [`EXP32_ADJ_Statement.v`](kernel/coq/exp32a/EXP32_ADJ_Statement.v) | approved as stated<hr><span>no result: the first input past the range</span> |
| `floor32` | [`FLOOR32_Statement.v`](kernel/coq/floor32/FLOOR32_Statement.v) | approved as stated<hr><span>exact</span> |
| `ceil32` | [`CEIL32_Statement.v`](kernel/coq/ceil32/CEIL32_Statement.v) | approved as stated<hr><span>exact</span> |
| `rti32` | [`RTI32_Statement.v`](kernel/coq/rti32/RTI32_Statement.v) | approved as stated<hr><span>exact</span> |
| `order32` | [`ORDER32_Statement.v`](kernel/coq/order32/ORDER32_Statement.v) | approved as stated<hr><span>no new word: how the results of `floor32` and `ceil32` are ordered and related</span> |
| `bits32` | [`BITS32_Statement.v`](kernel/coq/bits32/BITS32_Statement.v) | approved as stated<hr><span>exact, all 32 bits, on every pattern that is not a NaN</span> |
| `fclink` | [`FCLINK_Statement.v`](kernel/coq/fclink/FCLINK_Statement.v) | approved as stated<hr><span>no new word: the C text of `floor32` and `ceil32`, beside their own two statements</span> |
| `dxsqrt32` | [`DXSQRT32_Statement.v`](kernel/coq/dxsqrt32/DXSQRT32_Statement.v) | candidate<hr><span>correct on every positive finite pattern but zero; a fixed answer on every other</span> |
| `sqrt32cr` | [`SQRT32CR_Statement.v`](kernel/coq/sqrt32cr/SQRT32CR_Statement.v) | candidate<hr><span>correct</span> |
| `sincos32c` | [`SINCOS32_CR_Statement.v`](kernel/coq/sincos32c/SINCOS32_CR_Statement.v) (`SINCOS32_CR_OF_CLEAR`), [`CRQ_NoWrap_Statement.v`](kernel/coq/sincos32c/CRQ_NoWrap_Statement.v), [`CRQL_Limb_Statement.v`](kernel/coq/sincos32c/CRQL_Limb_Statement.v), [`CRQ_Value_Statement.v`](kernel/coq/sincos32c/CRQ_Value_Statement.v) | candidate<hr><span>correct; its one condition, CRQ_CLEAR, is proved in [the long gate](kernel/longgate/sincos32c/README.md)</span> |
| `sincos32j` | [`SINCOS32_CR_Joined_Statement.v`](kernel/coq/sincos32j/SINCOS32_CR_Joined_Statement.v) (`SINCOS32_CR_JOINED_OF_CLEAR`) | candidate<hr><span>correct; its one condition, CRQ_CLEAR, is proved in [the long gate](kernel/longgate/sincos32c/README.md)</span> |
| `hypot32c` | [`HYPOT32C_Statement.v`](kernel/coq/hypot32c/HYPOT32C_Statement.v) (`HYPOT32C_CR`) | candidate<hr><span>correct, every two inputs</span> |
| `rsqrt32cr` | [`RSQRT32CR_Statement.v`](kernel/coq/rsqrt32cr/RSQRT32CR_Statement.v) (`RSQRT32_CR`) | candidate<hr><span>correct</span> |
| `raise32` | [`RAISE32_Statement.v`](kernel/coq/raise32/RAISE32_Statement.v) (`RAISE32`, over the functions of `Steps.v`) | candidate<hr><span>faithful, and correct where the true value is clear of a halfway point (that every input is clear is measured, for the smallest inputs argued, and not proved)</span> |
| `sf64` | [`SFW_Statement.v`](kernel/coq/sf64/SFW_Statement.v), [`SFW_Join_Statement.v`](kernel/coq/sf64/SFW_Join_Statement.v), [`SFS_Statement.v`](kernel/coq/sf64/SFS_Statement.v), [`SFM_Statement.v`](kernel/coq/sf64/SFM_Statement.v), [`SFQ_Statement.v`](kernel/coq/sf64/SFQ_Statement.v) | candidate<hr><span>correct, every pattern (64-bit numbers)</span> |
| `sf64f` | [`SFC_Statement.v`](kernel/coq/sf64f/SFC_Statement.v) | candidate<hr><span>no new word: whole-number steps give the same results</span> |
| `sf64c` | [`SFX_IEEE_Statement.v`](kernel/coq/sf64c/SFX_IEEE_Statement.v) (`SFX_PRINTED`, `SFX_IEEE`), [`SFX_Statement.v`](kernel/coq/sf64c/SFX_Statement.v) (`SFX_ALL`) | candidate<hr><span>correct, by a meaning of C written down in the folder: one printed C text for the steps of `sf64`</span> |
| `rayline7` | [`RAYLINE7_Statement.v`](kernel/coq/rayline7/RAYLINE7_Statement.v) | candidate<hr><span>no result: a theorem about tables of rays</span> |
| `rayline7s` | [`RAYLINE7S_Statement.v`](kernel/coq/rayline7s/RAYLINE7S_Statement.v) | candidate<hr><span>no result: a theorem about tables of rays</span> |
| `rayline7w` | [`RL7_CODE_Statement.v`](kernel/coq/rayline7w/RL7_CODE_Statement.v) (`RL7_CODE`) | candidate<hr><span>exact</span> |
| `cubicsign` | [`CUBICSIGN_Statement.v`](kernel/coq/cubicsign/CUBICSIGN_Statement.v) | candidate<hr><span>exact</span> |
| `cubesum7` | [`CUBESUM7_Statement.v`](kernel/coq/cubesum7/CUBESUM7_Statement.v) | candidate<hr><span>no result: a theorem about whole numbers</span> |
| `cubicclass` | [`CUBICCLASS_Statement.v`](kernel/coq/cubicclass/CUBICCLASS_Statement.v) | candidate<hr><span>exact</span> |
| `cubicacf` | [`CUBICACF_Statement.v`](kernel/coq/cubicacf/CUBICACF_Statement.v) | candidate<hr><span>exact</span> |
| `mulhi128` | [`MULHI128_Statement.v`](kernel/coq/mulhi128/MULHI128_Statement.v) (`MULHI128`), [`PC_Mulhi_Statement.v`](kernel/coq/mulhi128/PC_Mulhi_Statement.v) (two parts of it) | candidate<hr><span>exact</span> |
| `walk64` | [`WALK64_Statement.v`](kernel/coq/walk64/WALK64_Statement.v) (`WALK64`), with [`PC_W64_Contract.v`](kernel/coq/walk64/PC_W64_Contract.v) | candidate<hr><span>exact</span> |
| `sightline` | [`SIGHTLINE_Statement.v`](kernel/coq/sightline/SIGHTLINE_Statement.v) (`SIGHTLINE`) | candidate<hr><span>exact</span> |
| `onewall` | [`ONEWALL_Statement.v`](kernel/coq/onewall/ONEWALL_Statement.v) (`ONEWALL`) | candidate<hr><span>exact where one of its two answers is given</span> |
| `every32` | [`EVERY32_Statement.v`](kernel/coq/every32/EVERY32_Statement.v) (`EVERY32`, over the texts of `EV_Model.v`), [`DOT32_Statement.v`](kernel/coq/every32/DOT32_Statement.v) (`DOT32`, over `DOT_Model.v`) | candidate<hr><span>on every pattern: floor and ceiling exact; `sqrt32`, `rsqrt32` and `hypot32c` correct; exp, ln, and sine and cosine in radians faithful, and correct where the true value is clear of a halfway point (that every input is clear is measured, for the smallest inputs argued, and not proved); the dot product correct</span> |
| `side32` | [`SIDE32_Statement.v`](kernel/coq/side32/SIDE32_Statement.v) (`SIDE32`, over the texts of `SD_Model.v`) | candidate<hr><span>no new word: beside the answers of `every32`, whether each is exact, too low or too high; for exp, ln, sine and cosine where the true value is apart from the answer (that it is so at every input is measured, not proved)</span> |
| `sincos32c_fast` | [`CRQF_Fast_Statement.v`](kernel/coq/sincos32c_fast/CRQF_Fast_Statement.v) (`CRQF_FAST`) | candidate<hr><span>no new word: a faster text gives the same bits as the kernel of `sincos32c`</span> |
| `xmul64` | [`XMUL64_Statement.v`](kernel/coq/xmul64/XMUL64_Statement.v) (`XMUL64`) | candidate<hr><span>correct: the product of two Fix numbers, rounded once to a multiple of 2^-32, or refused where that does not fit in 64 bits</span> |
| `basic32` | [`BASIC32_Statement.v`](kernel/coq/basic32/BASIC32_Statement.v) (`BASIC32`) | candidate<hr><span>on every 32-bit pattern: plus, minus, times, divide and the root correct; comparison, sign, size and the step to 64 bits exact; on every 64-bit pattern the step to 32 bits correct</span> |

<details>
<summary>What each statement says, in words (a reading aid, not the claim)</summary>

How the AI assistants read each statement file (ARGUED: read, not checked by Coq). Where a line and its file differ,
the file holds. "Faithful" means one of the two binary32 numbers on either side of the exact value, or the value itself
where it is one. "Correctly rounded" means the binary32 number nearest to the exact value, ties to even; no other
rounding mode is covered. A function's graph is its chain of operations on real numbers with every rounding to binary64
written out; its shape is the same chain with the operations left open, so that IEEE operations can be put in. Flocq is
the Coq library of floating-point numbers that the flocq4 tier uses.

| Folder | In words |
|---|---|
| `f32` | If a real y is within relative 2^-27 of the exact value f, then y rounded to the nearest binary32 number, ties to even, is a faithful rounding of f, in a model with no largest number. |
| `p32` | `narrow` rounds every binary64 number to the nearest binary32 number, ties to even, in a model with no largest number; the graphs of `sqrt32`, `rsqrt32` and `hypot32` give faithful roundings of sqrt x, 1/sqrt x and sqrt(x^2 + y^2) on their stated inputs. |
| `p32r` | Where the results of `p32` are finite binary32 numbers: `narrow` below 2^128 - 2^103 in size, `sqrt32` and `rsqrt32` on every finite binary32 input of their domains, `hypot32` where the exact result is at most the largest binary32 number. Beyond these limits `narrow` and `hypot32` need not give one. |
| `exp32` | The graph of `exp32` gives a faithful rounding of exp x on its stated binary32 inputs, up to XMAX = 11629079/131072. |
| `exp32r` | For every binary32 x up to XMAX, exp x is below the largest binary32 number and the graph's result lies between 0 and that number; at 11629080/131072, the next binary32 number (`exp32a`), exp is above 2^128. |
| `ieee64` | For `narrow`, `sqrt32`, `rsqrt32`, `hypot32` and `exp32`, on their stated inputs, IEEE binary64 operations in the graph's order give a finite value equal to the model's. |
| `sin32` | On binary32 x with abs x <= SMAX (about pi/2), the graph of `sin32` is a finite, faithful rounding of sin x. |
| `cos32` | The same for cos x, with abs x <= CMAX, the largest binary32 number below pi (the one nearest to pi lies just above pi, so it is not covered). |
| `log32` | On binary32 x with 0 < x < 2^128, the graph of `log32` is a finite, faithful rounding of ln x. |
| `sincos32` | On every finite binary32 x, the graphs of `sinturn32` and `costurn32` are faithful roundings of sin(2 pi x) and cos(2 pi x), and exactly 0, 1 or -1, as the sine and cosine are, where 4x is a whole number. |
| `compose` | For the five functions of `ieee64`, on their stated inputs, IEEE binary64 operations in the graph's order return a finite binary64 value that is a finite binary32 number: for `narrow` the one nearest to its input, ties to even; for the others a faithful rounding of the exact result. |
| `sincos32i` | As `ieee64`, for `sinturn32` and `costurn32`, on every finite binary32 input. |
| `sincos32z` | The shapes of `sincos32i` with one more step each, which changes no value at a finite binary32 input: an exact zero of the sine has the input's sign, one of the cosine is +0, and every infinite or NaN input gives a NaN, in Flocq's model with one NaN. |
| `sincos32n` | On every finite binary32 x, the graph of `sinturn32` is 0 only where sin(2 pi x) is 0, and that of `costurn32` only where cos(2 pi x) is 0. |
| `exp32a` | The binary32 number after XMAX is 11629080/131072, and exp there has no faithful rounding that is a finite binary32 number (in a model with no largest number). |
| `floor32`, `ceil32` | On every finite binary32 x, IEEE binary64 operations give exactly floor(x) or ceil(x), with x's sign (so `ceil32` of -0.5 is -0); infinite and NaN inputs are returned as they are, in Flocq's model with one NaN. |
| `rti32` | On every binary32 input, `floor32` and `ceil32` give the value and sign of IEEE 754's roundToIntegralTowardNegative and roundToIntegralTowardPositive, and a NaN for a NaN, held to clauses transcribed from a paraphrase of the standard; exception flags are not covered. |
| `order32` | How the results of `floor32` and `ceil32` on binary32 inputs are ordered and related: a difference of 0 or 1, fixed points, negation, idempotence, monotonicity. |
| `bits32` | On every pattern that is not a NaN, all 32 bits of the binary32 results of `floor32` and `ceil32` are those of an integer specification (it covers all 2^32 patterns), for a store to binary32 that keeps the value and its sign. |
| `fclink` | The printer in this tree's `CPrint.v`, applied to the shapes of `floor32` and `ceil32`, gives the C text quoted from the sweep program; the printed expression and the IEEE result are related by every relation that the shapes' constants and operations keep and that relates the name x to the input. What the text means in C is trusted. |
| `dxsqrt32` | The Coq model of the Direct3D square-root kernels K1b and K2b on 32-bit words gives the correctly rounded square root on every positive finite non-zero binary32 pattern (K2b for every word the device's square root may return); K2b equals K1b on every pattern; +0, -0 and +infinity are returned as they are, and every other pattern gives 0x7FC00000. |
| `sqrt32cr` | On every finite binary32 x >= 0, the graph of `sqrt32` is the correctly rounded square root. |
| `sincos32c` | If the finite check CRQ_CLEAR holds (a theorem of [the long gate](kernel/longgate/sincos32c/README.md), which then gives what is said here of crq's own results without the condition: `SINCOS32_CR_proved`), the integer kernel crq gives the correctly rounded sin(2 pi x) and cos(2 pi x) at every finite binary32 input, with the signs of zero results its statement gives, and 0x7FC00000 twice at every infinity and NaN; two Coq transcriptions of crq's C texts never leave their machine words at a guarded step and return crq's pair; and at every finite pattern the value the statement reads is the one Flocq's binary32 decoding gives. |
| `sincos32j` | If the finite check CRQ_CLEAR holds, crq's two results, read as Flocq's binary32 floats, are at every finite input of value v the binary32 numbers nearest to sin(2 pi v) and cos(2 pi v), ties to even; a zero sine has the input's sign and a zero cosine is +0; and every infinity and NaN gives 0x7FC00000 twice. |
| `hypot32c` | On every two binary32 inputs, finite, infinite or NaN, `G_hypot32c`, a function in Coq computed with IEEE binary64 operations, gives the correctly rounded sqrt(x^2 + y^2): the nearest binary32 number, ties to even, with a positive sign; a finite binary64 value of at least 2^128 where the root is 2^128 - 2^103 or more; +infinity beside an infinity; else a NaN beside a NaN. It is the one to use where the nearest number is wanted: `p32`'s `hypot32` is faithful, not always the nearest ([how often](kernel/notes/LIMITATIONS.md)). |
| `rsqrt32cr` | On every binary32 x with 0 < x < 2^128, the graph of `rsqrt32` gives the binary32 number nearest to 1/sqrt x. There is never a tie. |
| `raise32` | Four functions in Coq, computed with IEEE binary64 operations: `exp32d`, `log32c`, and `sin32c` and `cos32c` in radians. On stated ranges of binary32 x each gives a finite binary32 number, one of the two beside the true value, and the nearest one, ties to even, wherever the true value is clear of a halfway point by a small stated margin. That every input is clear is measured, for the smallest inputs argued, and not proved. |
| `sf64` | Models of IEEE 754's add, subtract, multiply, divide, square root, comparison, sign change, absolute value and format conversion, in steps on 32-bit words, give on every pattern what Flocq's operations give, rounded to nearest, ties to even; every NaN that they compute is one quiet NaN, but that of a sign change or an absolute value is not stated ([SF64.md](docs/engineering/SF64.md)). |
| `sf64f` | `narrow`, `sqrt32`, `rsqrt32`, `hypot32`, `exp32`, `sinturn32`, `costurn32`, `floor32` and `ceil32`, run on those whole-number steps, give the same results as on Flocq's IEEE operations, from a 32-bit pattern to a 32-bit pattern. |
| `sf64c` | One C text for 64-bit arithmetic is byte for byte what a printer in Coq gives for a program, and that program, by a meaning of C written down in the folder, gives on every 64-bit pattern the results of Flocq's operations. That a compiler keeps to that meaning is not stated. |
| `rayline7` | A table gives each pair of n things one of three rays (the classes of 1 to 6 mod 7 up to cubes); the four-point test is a condition on every four things ([RAYLINE7.md](docs/engineering/RAYLINE7.md)). A table that passes it comes from points over the field of seven elements or of four; no table on nine things passes; some table on eight things passes. |
| `rayline7s` | Tables from points over either field pass, so a table passes exactly when it comes from one. |
| `rayline7w` | Of the whole numbers below 3^20, each read as a table on eight things in one normal form, exactly the 120 of a list give a table that passes; each comes from eight points over the field of seven; any two differ in at least 8 of 20 base-3 digits. |
| `cubicsign` | For every prime p <= 999 with p mod 3 = 1: the cubic classes mod p are thin (for some classes A and B no u in 1 .. p-2 has u in A and u + 1 in B) exactly when p = 7 or 13; Gauss's count, 9 N00(p) = p - 8 + L, where N00(p) is the number of u in 1 .. p-2 with u and u + 1 both cubes mod p, for every L and M with 4p = L^2 + 27 M^2 and L mod 3 = 1; and such L and M exist. |
| `cubesum7` | For all integers x, y and z, if x^3 + y^3 and z^3 leave the same remainder on division by 7, then 7 divides x y z. |
| `cubicclass` | For a prime p with p mod 3 = 1 and L, M with 4p = L^2 + 27 M^2 and L mod 3 = 1, each u in 1 .. p-1 is labelled 0, 1 or 2 by tests on u^((p-1)/3) fixed by L and M; the count at a shift d in 1 .. p-1 (for labels i and j, how many u are labelled i with u + d labelled j) is that at shift 1 with d's label taken from i and from j, mod 3 (every such prime); for every such p <= 999 such L and M exist, the nine counts at shift 1 are Gauss's, and 2 is labelled 0 exactly when M is even. |
| `cubicacf` | For every such p <= 999, the sequence of labels (0 where p divides u) has, at each shift in 1 .. p-1, periodic autocorrelation 1 where the shift is labelled 0 and -2 where it is not, counted over a formal cube root of unity. |
| `mulhi128` | A program of 376 word instructions gives the high half of a product of two 128-bit numbers; its texts in C, Rust, Python and Ørlǫg are byte for byte what printers in Coq give for it; and each text (of the Ørlǫg text, its procedure), by a meaning written down in the folder, does what the program does ([MULHI128.md](docs/engineering/MULHI128.md)). |
| `walk64` | A walker that divides only when it is set up holds, after any number of steps, exactly the floor and the rest that the division would give; its step is a program of eight instructions on 64-bit words; and, for the formulas copied by hand from Verðandi's fast and slow texts, at every camera that the fast text accepts, the floor's and the wall's places read from the walker are those that division gives, and the numbers of the walker's set-up and steps stay in their width ([WALK64.md](docs/engineering/WALK64.md)). |
| `sightline` | For two boxes and any list of walls in the plane, all with whole-number sides: a program on whole numbers says yes exactly if some real point of one box and some real point of the other can be joined by a straight line that no wall touches ([SIGHTLINE.md](docs/engineering/SIGHTLINE.md)). |
| `onewall` | For two boxes and one wall: where one answer is given, the wall stops every straight line between the boxes; where the other is given, it stops none; they are never given together; and a test of a single line between two whole points says yes exactly if that line meets the wall. If neither is given, nothing is said ([SIGHTLINE.md](docs/engineering/SIGHTLINE.md)). |
| `every32` | Nine functions, each written as steps on 32-bit whole numbers, from 32-bit patterns to a 32-bit pattern: `floor32`, `ceil32`, `sqrt32`, `rsqrt32`, `hypot32c`, `exp32d`, `log32c`, and `sin32c` and `cos32c` in radians on their ranges. It says what each gives on every pattern, the zeros, the infinities, NaN and the inputs past a range among them. Floor and ceiling are exact and the three roots are the nearest number, without a condition; the other four are one of the two numbers beside the true value, and the nearest one wherever the true value is clear of a halfway point by a stated margin. A second statement: a dot product of up to 65,535 pairs is the exact sum rounded once, and the 75 words that hold the sum do not depend on the order of the terms or on how the sum was split ([EVERY32.md](docs/engineering/EVERY32.md)). |
| `side32` | For the seven of these functions that round, a second word beside the answer: the answer is the true value, lies below it, or lies above it, or there is no real true value. Where that word is right, the two give the true value rounded down and rounded up. It is right without a condition for `sqrt32`, `rsqrt32` and `hypot32c`; for the other four wherever the answer is a plain one, such as exp 0 = 1, or the true value is apart from it by a stated part of its size. That every input is so is measured, not proved ([SIDE32.md](docs/engineering/SIDE32.md)). |
| `sincos32c_fast` | A Coq copy of the C function `crqf_sincos` (sine and cosine of 2 pi x), which answers most inputs with a short check on 64-bit words, gives at every 32-bit pattern the two results of crq, bit for bit, and no guarded step leaves its range. No condition stands behind it. That crq's results are the nearest numbers is the row `sincos32c`; that the copy follows the C text is read, not proved ([SINCOS32C-FAST.md](docs/engineering/SINCOS32C-FAST.md)). |
| `xmul64` | The product of two Fix numbers of Ørlǫg, signed whole numbers of 64 bits that stand for themselves divided by 2^32. Ørlǫg's reference and its Python, C and Rust texts compute it in four different ways; as formulas, copied by hand, the four give for every two numbers the same answer: the true product rounded once to the nearest multiple of 2^-32, ties to even, or a refusal. A program of 54 instructions on 64-bit words, without a branch, gives that answer too. The statement also says exactly where the answers end and the refusals begin, and it holds five laws, among them that the order of the factors does not matter. That the texts do what the formulas do is read, not proved ([XMUL64.md](docs/engineering/XMUL64.md)). |
| `basic32` | Plus, minus, times, divide, the square root, comparison, sign, size and the steps between 32 and 64 bits, as the whole-number steps of `sf64` at 32 bits. Numbers and answers are 32-bit patterns; comparison answers 0 to 3, and the two steps between the widths have 64 bits on one side. It says what each gives on every pattern, the zeros with their signs, the infinities and NaN among them. Where the numbers that go in and the answer are finite, it also gives exact equations: for plus, minus and times the true value is the answer plus one more binary32 number; for divide and the root it is the first number that is made up exactly. For times the product, for divide and the root the first number has to be zero or at least 2^-102 in size there. It is stated that such a second number exists, not how it is computed ([BASIC32.md](docs/engineering/BASIC32.md)). |

</details>

Some comments inside frozen files are wrong or stale. Frozen bytes never change, so the corrections stand in dated
notes: for `f32`, `p32` and `exp32`, beside Verðandi's byte-identical copies (`verdandi/mathkernel/F32/<folder>/`); for
`sincos32i` and `sincos32z`, in [kernel/notes/CORRECTIONS-2026-11-16.md](kernel/notes/CORRECTIONS-2026-11-16.md); for
`floor32` and `ceil32`, in [BOUNDARIES.md](BOUNDARIES.md) row B063; for `fclink`, in
[kernel/notes/FCLINK-TRUSTED-2026-11-22.md](kernel/notes/FCLINK-TRUSTED-2026-11-22.md) section 6; for `dxsqrt32`, in
[CHANGES-AFTER-IMPORT.md](CHANGES-AFTER-IMPORT.md), section Push B2; for `hypot32c`, in
[docs/engineering/HYPOT32C.md](docs/engineering/HYPOT32C.md); for the C text `dot32.h` of `every32`, in
[the note beside it](kernel/coq/every32/NOTE-dot32-2026-12-30.md); for others, some of them in the same folders, and for
comments that cite files not in this tree, in [kernel/notes/LIMITATIONS.md](kernel/notes/LIMITATIONS.md). Where a frozen
header calls a statement a draft or a candidate, the table above holds.

"Approved as stated" means proved, and read by the owner, who confirms that each statement says what they meant and is
as designed (2026-11-30). "Candidate" means proved, and not yet read by the owner as approved. The statements and the
proofs were written, and Coq's checks of them run, by AI assistants working for the owner. A statement file's header
says whether it was written before its proof, where it says anything; this tree does not show the order. A proof shows
that the statement follows. It does not show that the statement is the right one, or, unless a statement or a checked
example says so, that any input meets its conditions: both rest on the owner's reading, which a candidate has not had.
What readers outside the authors have read, so far two AI models and no person:
[docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md), "Outside reading (G6)".

Where each proof stops, what covers the part beyond and where proof picks up again: the boundary map,
[BOUNDARIES.md](BOUNDARIES.md), one row per stop. CI checks that every proved statement has a well-formed row there
(`tools/ci/check_boundaries.py`), not that a row is true.

<details>
<summary>Evidence that the proofs are accepted (MEASURED on one host and on GitHub's runners; what it does not show)</summary>

- **What a gate does** (`kernel/coq/gate/gate4.py`, and `gate5.py` in the noaxiom tier). In a pinned container with no
  network it compiles the folder and the folders it depends on, has Coq check the closing theorem against the statement
  that the folder's `Identity.v` names, reads Print Assumptions, rechecks the compiled files with coqchk, and must
  refuse every plant (a deliberately changed file). A refusal shows that the gate rejects the file, not that the plant's
  claim is false: [PLANT-LABELS.md](kernel/hardening/plants/PLANT-LABELS.md) says which claims of the plants of
  `sincos32i` and `sincos32z` Coq has refuted. Of the 359 planted files of the first 33 folders, read one by one by
  agents, 246 change what is claimed (the changed claim is false for 226, as programs found, and still true for 20, of
  which 8 change only a blank or a comment), 6 change a step of a proof, and 107 rest on something unproved or on a
  smaller claim; what the gate prints names or shows the change for 276, only follows from it for 82, and has another
  cause for 1 ([PLANT-REASONS.tsv](kernel/coq/PLANT-REASONS.tsv) gives each reason, and those of the 226 of the
  fourteen folders since).
- **On the authors' host** every folder's gate held. [THEOREMS.md](THEOREMS.md) says when, how many rows it counted and
  what they count, which consoles are in this tree, and on which folders the minimal harness
  (`kernel/hardening/harness/harness.py`) held too.
- **On GitHub's runners** the Linux CI runs every folder's gate on every push and pull request, unless GitHub skips the
  run, an earlier job fails or a newer push stops it.
  [docs/engineering/MATHKERNEL-LINUX-CI.md](docs/engineering/MATHKERNEL-LINUX-CI.md) lists runs that held, and the
  folders for which none is cited.
- **It does not show** anything on another Coq release or another host. No folder's gate reads coqchk's axiom list; only
  the minimal harness does. No folder's gate proves CRQ_CLEAR, on which `sincos32c` and `sincos32j` rest: the long gate
  does ([kernel/longgate/sincos32c/README.md](kernel/longgate/sincos32c/README.md)). Coq's own kernel is trusted (the
  paper, section 5.5). Who set the freeze-list hash that CI gives each gate, and when:
  [kernel/coq/ANCHORS.md](kernel/coq/ANCHORS.md).

</details>

<details>
<summary>Measured, not proved: the turns kernel on every binary32 input (MEASURED; what it does not show)</summary>

A C transcription of the law of the turns kernel (`sincos32`: sine and cosine of 2πx; here with both conversions on
integer bits), shown equal bit for bit to Coq's evaluation of the law at 2,096 patterns, was run on all 2^32 inputs
beside GNU MPFR's correctly rounded `mpfr_sinu` and `mpfr_cosu`, with ten predictions written before the run, all ten
matched. Among them:
- not faithfully rounded: 0 of 4,278,190,080 finite inputs, for both functions;
- every zero result of the sine has the input's sign; every zero result of the cosine is +0;
- every infinite or NaN input gives the pattern 0x7FC00000;
- no value computed on a finite input is non-finite, and each is a zero or of magnitude in [2^-400, 2^400).

Counted in the same run, not predicted: 762 sine and 14,556 cosine results are not the nearest number. Where the nearest
is wanted, `sincos32c` gives it (its condition CRQ_CLEAR is proved in the long gate).

Result digests: sine 93a4a68e97524b7d7a235f135260ede57f23ab510f00fc10ca85245876d7e694, cosine
8eaa582fa2c0b97566447b9cf0b06f1e189e83825f02d0b990fec9c466adeaf7. The transcription, its consoles and the law
statement itself are withheld from this tree until an independent reviewer has written a blind formalisation of the
same convention, so that the reviewer's version cannot be shaped by this one, and, for the law, until a gated proof
shows that it implies the reviewer's version (`BOUNDARIES.md` row B050).
Does not show: a proof; that the transcription equals the law at patterns other than the 2,096 compared (Coq's own evaluation of the law has not been run on every input); another host or compiler; MPFR's own correctness, which is trusted.

</details>

## What is here to use

These files can be read, compiled and run. They are separate files, not a library: no library of the kernel exists yet
(see Not done yet). `crql.h` needs `crql_consts.inc` beside it, `crqf.c` needs `crqf_plan.inc` beside it and the folder
of `crql.h` among those the compiler searches, and `ib32_caller.c` needs `fc_text.h`, which `run_ib32_sweep.sh` writes.
Each line says how far it is checked; a theorem about a Coq model or a Coq transcription is not a theorem about the C,
HLSL or Python text.

| Files | What they are | How far they are checked |
|---|---|---|
| [`kernel/coq/sincos32c/crql.h`](kernel/coq/sincos32c/crql.h) | crq, an integer kernel for the sine and cosine of 2 pi x on binary32, in C integer arithmetic only (16-bit limbs in 32-bit words); `crql_sincos` takes the 32 bits of x and returns the bits of both; how to use it in a program of your own, and what its licence asks: [docs/USING-CRQL.md](docs/USING-CRQL.md) | PROVEN for its Coq transcription: correct rounding at every finite input given CRQ_CLEAR (`SINCOS32_CR_OF_CLEAR`, through `CRQL_LIMB`), and no guarded step leaving its word (`CRQL_LIMB`); CRQ_CLEAR held in the long gate (MEASURED); that the transcription follows the C text ARGUED; equal to the authors' 128-bit reference at all 2^32 inputs, as C and as HLSL, MEASURED on one host (`BOUNDARIES.md` row B122) ([docs/engineering/SINCOS32C.md](docs/engineering/SINCOS32C.md)) |
| [`kernel/coq/sincos32c_fast/crqf.c`](kernel/coq/sincos32c_fast/crqf.c) | crqf, a faster text for the answers of `crql.h`, in C whole-number arithmetic on 64-bit words: a short check answers most inputs, and `crql.h` the rest; angles in turns, not radians | PROVEN for a Coq copy of `crqf_sincos`, made by hand: the two results of crq, bit for bit, at every pattern (`CRQF_FAST`); that the copy follows the C text is read; every output bit on all 2^32 inputs MEASURED equal to crq's on one host, with two compilers ([SINCOS32C-FAST.md](docs/engineering/SINCOS32C-FAST.md)) |
| [`kernel/coq/every32/dot32.h`](kernel/coq/every32/dot32.h) | an exact dot product of up to 65,535 pairs of binary32 numbers, rounded once, in 32-bit whole numbers; one text for C99 and HLSL. It does not count the pairs: with more of them the answer can be wrong | PROVEN for the Coq model `DOT_Model.v` (`DOT32`); that the model follows this text is read, by its author; its own opening still calls it unproved, and [the note beside it](kernel/coq/every32/NOTE-dot32-2026-12-30.md) says what is so now |
| [`demo/sincos32c/`](demo/sincos32c) | the example of [docs/USING-CRQL.md](docs/USING-CRQL.md), a program that compares your build of `crql.h` with a stored list of sha256 sums, and the check of both | MEASURED on one host, with clang and with GCC: the example's check sum, and three of the 512 blocks, in which every answer is 0, 1, -1 or a NaN; CI repeats this with both on x86-64 and arm64, and it held there on 2026-12-25 (`BOUNDARIES.md` row B153) |
| [`kernel/coq/dxsqrt32/dxsqrt32_core.h`](kernel/coq/dxsqrt32/dxsqrt32_core.h) | the Direct3D square-root kernels K1b (32-bit integer operations only) and K2b (the device's square root, corrected), one header for HLSL and C | PROVEN for the Coq model (`DXSQRT32`); the header and the model are printed from one description by `g1.py` and compared byte for byte at every gate run (MEASURED), their agreement ARGUED; every output bit on all 2^32 inputs MEASURED on one Direct3D 12 GPU and on WARP, on one host, with an earlier text that compiles to the same DXIL ([docs/engineering/DXSQRT32.md](docs/engineering/DXSQRT32.md), [docs/engineering/GPU-BIT-EXACTNESS.md](docs/engineering/GPU-BIT-EXACTNESS.md)) |
| [`demo/dxsqrt32/`](demo/dxsqrt32) | Direct3D 12 host runners, the shaders of K1b and K2b, which compile to the DXIL of those device runs, a control and two plants, and their checks; `s1gpu3.c` calls `mk_fpenv_check()` first | MEASURED on one host, as `DXSQRT32.md` says; no device run of `s1gpu3.c` is recorded here |
| [`demo/dxsincos32c/`](demo/dxsincos32c) | the DXIL gate of `crql.h` compiled as a compute shader: the gate, four shaders and two pinned operation lists | MEASURED on one host with one release of DXC: the gate's self-test and its check held ([SINCOS32C.md](docs/engineering/SINCOS32C.md)); it runs nothing on a device (`BOUNDARIES.md` row B141) |
| [`demo/nearest/`](demo/nearest) | `try_hypot.py`, a demonstration, not a library: the steps of `hypot32c` in Python beside the plain formula and your computer's own `hypotf`, with whole numbers as the judge | MEASURED on one host: the nearest number on every pair of its run (`BOUNDARIES.md` row B146); the theorem is about the function in Coq, not about this text |
| [`sfx64.inc`](kernel/coq/sf64c/printed/sfx64.inc), [`mulhi128/printed/`](kernel/coq/mulhi128/printed) | program texts printed by Coq: 64-bit floating-point arithmetic in 32-bit whole numbers (C), and the high half of a 128-bit product (C, Rust, Python, Ørlǫg) | PROVEN: the files' bytes, and what the programs give by the meanings written down in the folders; MEASURED: the C, Rust and Python texts built and run on one host, the C and Python texts also on GitHub's x86-64 and arm64 runners, no difference from the computer's own arithmetic ([`demo/printed/`](demo/printed/README.md)); the Ørlǫg text is not run there |
| [`kernel/runtime/`](kernel/runtime) | `mk_fpenv`, a prototype check of the floating-point state a program runs in: refusals at compile time (fast-math, finite-math, excess precision); at run time probes (rounding mode, flush-to-zero, denormals-are-zero, contraction) and, on x86 and AArch64, a read of the control register, which alone shows traps | its gate `check_fpenv.py` MEASURED on one Windows host with clang, and, in its version of 2026-12-25, by CI with GCC and clang on x86-64 and arm64; what it cannot see is listed in [kernel/runtime/README.md](kernel/runtime/README.md) |
| [`kernel/coq/fclink/`](kernel/coq/fclink) | `CPrint.v`, a printer from Coq to C, and the C text of `floor32` and `ceil32` that it prints | PROVEN that the printer gives that text (`FCLINK`); what the C text means in C is trusted ([kernel/notes/FCLINK-TRUSTED-2026-11-22.md](kernel/notes/FCLINK-TRUSTED-2026-11-22.md)); the sweep program `sweep_fc2.c` is a test, run by CI over all 2^32 inputs on x86-64 and arm64 |
| [`kernel/records/ib32/`](kernel/records/ib32) | an integer-bit caller of `floor32` and `ceil32`: the binary32 widened and the result narrowed on the bits, with no conversion instruction | all 32 bits equal to those of a C transcription of `BITS32`'s specification SPEC32 on all 2^32 patterns, NaN patterns included, also with flush-to-zero and denormals-are-zero set: MEASURED once on one host |

### Portable NaN bits

Where this tree fixes the bits of a NaN result, and how far each is checked:

| Where | The bits | Grade |
|---|---|---|
| `sincos32c`, `sincos32j` (crq) | every infinite or NaN input gives 0x7FC00000, for the sine and for the cosine, set on the integer bits | PROVEN as part of `SINCOS32_CR` and `SINCOS32_CR_JOINED`, given CRQ_CLEAR, which the long gate proves |
| `dxsqrt32` (K1b, K2b) | +0, -0 and +infinity are returned as they are; every negative input and every NaN gives 0x7FC00000 | PROVEN for the Coq model; MEASURED on one GPU and on WARP |
| `bits32` (SPEC32) | a NaN pattern u gives u with its quiet bit (bit 22) set, every other bit kept | PROVEN as a fact about the specification only: which NaN the program returns is not stated; the integer-bit caller of `kernel/records/ib32/` matched its C transcription on every NaN pattern (MEASURED, one host) |
| Ørlǫg's runtimes | every binary64 NaN becomes 0x7FF8000000000000 | Ørlǫg's own specification and checks ([orlog/RUNTIME-SPEC.md](orlog/RUNTIME-SPEC.md)) |
| the turns kernel's law | every infinite or NaN input gives 0x7FC00000 | MEASURED on all 2^32 inputs (above); the law is withheld from this tree |
| `sf64`, `sf64f`, `sf64c` | a NaN from an addition, a subtraction, a product, a quotient, a square root or a conversion is 0x7FF8000000000000, and 0x7FC00000 where the result has 32 bits; which NaN a change of sign or an absolute value of a NaN gives is not stated | PROVEN for the models, and for the printed program by the meaning of C written down in `sf64c` |
| `every32` | every NaN that one of the nine functions gives is 0x7FC00000: for a NaN (but `hypot32c` of an infinity and a NaN is +infinity), for a number below zero in a root or in ln, and for an input outside the range of `sin32c` or `cos32c`; the dot product gives it as soon as one of its numbers is an infinity or a NaN | PROVEN for the models |
| `basic32` | a NaN from plus, minus, times, divide, the root or the step to 32 bits is 0x7FC00000, and from the step to 64 bits 0x7FF8000000000000; sign and size keep every other bit of a NaN | PROVEN for the models |
| `sincos32c_fast` | as crq: 0x7FC00000 twice for every infinite or NaN input | PROVEN for the Coq copy of the C text |

Every other NaN result of the kernel is stated in Flocq's model, which has one NaN with no sign and no payload, or not
stated at all: [docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md) section 1 lists which.

## How the claims are kept

<details>
<summary>The four workflows, and what each checks</summary>

| Workflow | When it runs | What it checks |
|---|---|---|
| [Integrity](.github/workflows/integrity.yml) | every push and pull request, and by hand; no Coq | no compiled Python is tracked; the import's manifests reconciled with the tree and `CHANGES-AFTER-IMPORT.md` (`tools/check_manifests.py`); the inventory and the CI judge against the owner's anchor; the boundary map well formed (`tools/ci/check_boundaries.py`); feature rows 3 and 4 on every freeze list; the tests of `tools/ci`, each checker held on honest inputs and seen to fail on its plants; the same again under an audit hook, which requires that every file their Python processes read in the checkout is a judge file, on a freeze list, in a manifest or listed with its sha256 in `CHANGES-AFTER-IMPORT.md` (`tools/ci/read_audit.py`) |
| [MathKernel on Linux](.github/workflows/mathkernel-linux.yml) | every push and pull request, and by hand | the inventory and the CI judge; the floating-point state guard with GCC and clang on x86-64 and arm64; the floor32/ceil32 sweep over all 2^32 inputs on both, with no x87 or fused multiply-add instruction in its objects; the C step of `dxsqrt32`'s model check, the example of [docs/USING-CRQL.md](docs/USING-CRQL.md) and the C texts of [`demo/printed/`](demo/printed), on both; the Coq image built from [`ci/mathkernel/Dockerfile`](ci/mathkernel/Dockerfile) and its toolchain compared with [`EXPECTED-TOOLCHAIN.txt`](ci/mathkernel/EXPECTED-TOOLCHAIN.txt); one gate job for each gated folder, with its feature rows and the owner's anchor; the examples and refutations of `kernel/hardening/` and the plain examples of `kernel/records/examples/` compiled again; one verdict over all of them |
| [Drift from the originals](.github/workflows/drift.yml) | every push and pull request, weekly, and by hand | how `orlog/` and `verdandi/` differ from the repositories they were copied from; a report on the copies, not a verdict on the MathKernel; a difference with no recorded reason, or an original that has moved on, turns it red |
| [Long gate of sincos32c](.github/workflows/longgate-sincos32c.yml) | by hand, on main only | CRQ_CLEAR, the finite check behind `sincos32c`, in parts on hosted runners in CI's image, then assembled, with `SINCOS32_CR` as the last theorem |

</details>

- **Custody.** Each gated folder has a freeze list, which names the files its gate judges, with their sha256, its
  statement's among them (`crql.h` and `crql_consts.inc` are on none: the gate of `sincos32c` compares them with what
  `mk_consts.py` prints). The owner sets the sha256 of every such list as a repository variable (`MK_ANCHOR_<FOLDER>`,
  listed in [kernel/coq/ANCHORS.md](kernel/coq/ANCHORS.md)). CI gives each gate the owner's value, never one read from
  the tree. The CI judge hashes the files that decide what CI says, with the inventory, and fails unless the digest
  equals the owner's `MK_ANCHOR_CI` (`tools/ci/judge_digest.py`), so a change to a check stays red until the owner has
  reviewed it and set a new value. A change that also edits the judge or a workflow need not turn a run red: there the
  owner's reading of the diff is the barrier. Which checks to require before a merge, and what each setting closes, is
  in [docs/engineering/BRANCH-PROTECTION.md](docs/engineering/BRANCH-PROTECTION.md); those settings are the owner's.
- **Plants.** Every gate must refuse each deliberately changed file of its folder (`plants/` beside the proofs), and
  every checker of `tools/ci` is tested on its own plants, so one that stopped refusing them would be seen. Which plants
  of `sincos32i` and `sincos32z` are refuted by a Coq theorem:
  [kernel/hardening/plants/PLANT-LABELS.md](kernel/hardening/plants/PLANT-LABELS.md).
- **Restricted Coq.** Feature rows 3 and 4 (`kernel/hardening/features/`) refuse, in every `.v` file of a freeze list
  but the plants, Coq features that no tier uses, among them most of those behind Coq's published list of critical bugs
  (the paper, section 5.5).
- **Records.** [kernel/records/INDEX.md](kernel/records/INDEX.md) lists gate runs and sweeps by name and sha256 and
  names the red ones as red (for `dxsqrt32` it leaves out the red runs of earlier versions of its checks);
  [kernel/records/rayline7/README.md](kernel/records/rayline7/README.md) lists the ray line's. Which other folders'
  consoles are in this tree: [THEOREMS.md](THEOREMS.md).
- **Provenance.** [PROVENANCE.md](PROVENANCE.md) and the four manifests describe the import file by file;
  [CHANGES-AFTER-IMPORT.md](CHANGES-AFTER-IMPORT.md) lists every later change with its sha256 and, where it has one, the
  owner's ruling it carries out.
- **Grades.** Claims outside a proof section carry their grade, here or in the document they link to: PROVEN (a theorem
  that Coq has checked), GATED (in `BOUNDARIES.md`: a theorem of the proved table), MEASURED (a run on record), READ
  (read in a file), REPORTED (told by others and not checked here), ARGUED (reasoning), DECLARED (the authors' word),
  DESIGNED (specified, not built) or NOT MEASURED. [docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md) keeps five
  kinds of assurance apart (theorems about models, code against the model, the floating-point state at run time, where
  it was measured, product readiness), and [BOUNDARIES.md](BOUNDARIES.md) says where each proof stops.

## What is trusted

What this tree claims rests on these. None of them is proved in this tree.

| Trusted | Why it matters | Where it is discussed |
|---|---|---|
| Coq 8.20.1's kernel, and `coqchk`, which every gate runs over the files it compiled and, with `--recheck` as in CI, over each outside library | a bug in either could accept a false proof | the paper's section 5.5 |
| The four axioms of the flocq4 tier | a theorem of that tier may rest on these, and on no other axiom; one of the reals2 tier on two of them; the noaxiom tier rests on none | the Proved section above |
| Flocq 4.2.1's definitions | most statements of the flocq4 tier use its floating-point formats, its rounding or its IEEE 754 operations | each statement file's header |
| That each statement says what is meant | a proof shows a statement follows, not that it is the right one | the owner's reading (Proved, above) |
| The generators, for generated files | a gate checks that each generated file that its `gate.json` names is what its generator prints, not that the generator is right | [BOUNDARIES.md](BOUNDARIES.md) |
| Compilers, processors, GPU drivers and C's semantics | no theorem here is about a compiled program | [docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md) sections 2 and 3 |
| The meanings of C, Rust, Python and Ørlǫg written down in `sf64c` and `mulhi128` | their theorems say what a printed text gives by these meanings; that they are the languages' own is read, not proved | [SF64.md](docs/engineering/SF64.md) and [MULHI128.md](docs/engineering/MULHI128.md), under What it does not show |
| The images and the runners | the gates ran in a pinned container on one host and in CI's image on GitHub's runners | [ci/mathkernel/EXPECTED-TOOLCHAIN.txt](ci/mathkernel/EXPECTED-TOOLCHAIN.txt); [docs/engineering/MATHKERNEL-LINUX-CI.md](docs/engineering/MATHKERNEL-LINUX-CI.md) |

## Not done yet

- The law on 32-bit patterns for the turns kernel: stated, not frozen, not proved in this tree, and withheld from this
  tree until an independent reviewer has formalised the same convention without seeing this version, and a gated proof
  shows that the law implies the reviewer's.
- No C, Rust or Python library of the kernel exists yet. The printers that would generate them from the proved shapes
  are designed, not built. Three folders hold printers written in Coq, each for its own program and none for a library:
  `sf64c` (C), `mulhi128` (C, Rust, Python and Ørlǫg) and, first, `kernel/coq/fclink/CPrint.v`. `FCLINK` proves that,
  applied to the shapes of `floor32` and `ceil32`, it gives the text that `kernel/coq/fclink/KernelText.v` quotes from
  the sweep program `kernel/coq/fclink/sweep_fc2.c`; that the quoted strings are the program's lines is argued
  ([BOUNDARIES.md](BOUNDARIES.md) row B067). What that C text means is trusted, not proved, and the sweep program is a
  test, not a library.
- The exhaustive measurements of the turns kernel, and of the Direct3D kernels on a GPU, ran on one host only; the
  floor32/ceil32 sweep also runs in CI, on x86-64 and arm64. No second Coq release has run the gates. No CI run on a
  push or a pull request checks CRQ_CLEAR; where and how often it was checked:
  [kernel/longgate/sincos32c/README.md](kernel/longgate/sincos32c/README.md).
- How fast the functions are is not measured here, but for one rough time of `crql.h` on one processor
  ([docs/USING-CRQL.md](docs/USING-CRQL.md)).
- What the kernel's older functions do not state, and other limits: [kernel/notes/LIMITATIONS.md](kernel/notes/LIMITATIONS.md).
  Where each statement stops: [BOUNDARIES.md](BOUNDARIES.md). Among the stops: `cubicsign`, `cubicclass`'s counts and
  `cubicacf` cover only the primes p up to 999 with p mod 3 = 1; `cubesum7` states that 7 divides x y z, not Fermat's
  theorem for cubes; `sincos32j` rests on CRQ_CLEAR, as `sincos32c` does; `hypot32c` gives a binary64 value.

## Checking it yourself

Each part's own brief gives its commands. For the kernel, [AGENTS.md](AGENTS.md) gives the harness and the feature
row; [PROVENANCE.md](PROVENANCE.md) gives the import's manifests and how to check them.

The kernel's proofs need Coq 8.20.1, and the flocq4 tier Flocq 4.2.1; the toolchain CI holds its image to, package
by package, is [ci/mathkernel/EXPECTED-TOOLCHAIN.txt](ci/mathkernel/EXPECTED-TOOLCHAIN.txt). The checks of `tools/`
need Python 3.12 or later and its standard library; the last one below also needs git 2.28 or later and bash with the
usual Unix tools, and can take an hour or more. From a clone's root, with no Coq:

```sh
python3 -B tools/check_manifests.py .
python3 -B tools/ci/inventory.py --root .
python3 -B tools/ci/check_boundaries.py --root .
python3 -B tools/ci/tests/run_all.py
```

They read the tree as it stands, so run them in a clean clone: a file that was added to it, such as the output of a
check in `demo/`, is listed nowhere and fails `check_manifests.py`.
Under Git Bash on Windows the last command ends `CI TESTS FAILED`: some of its cases need a bash that keeps a carriage
return ([MATHKERNEL-LINUX-CI.md](docs/engineering/MATHKERNEL-LINUX-CI.md)).

One folder's gate, in CI's image, given your own sha256 of the folder's freeze list (`FROZEN4.txt`, or `FROZEN5.txt`
in the noaxiom tier, with `gate/gate5.py`); the gate writes only the folder's `out4/` or `out5/` and `libcache/`:

```sh
docker build -f ci/mathkernel/Dockerfile -t skuldd-coq ci/mathkernel
sha256sum kernel/coq/cubesum7/FROZEN5.txt
docker run --rm --network none -e ANCHOR=<that sha256> -v "$PWD/kernel/coq:/work" -w /work skuldd-coq \
  python3 -B gate/gate5.py cubesum7 --recheck
```

The gate has held only if its verdict line reads `GATE5 HELD` (`GATE4 HELD` in the tiers flocq4 and reals2) with every
row counted, and names the first 16 hex digits of your value as its anchor. That binds the run to the list you hashed; a
tree whose sources and list were both changed passes against its own list. To know that it is the list the owner fixed,
compare your value with the anchor in the log of CI's gate job, or with the folder's row in
[kernel/coq/ANCHORS.md](kernel/coq/ANCHORS.md) at a commit you trust. That the folder's `Identity.v` names the right
statement is checked by `tools/ci/inventory.py`, above, not by the gate. In the flocq4 tier the gate compares axioms by
their printed text only; the feature rows ([AGENTS.md](AGENTS.md)) refuse a file that states one. On Windows, in Git
Bash, write `MSYS_NO_PATHCONV=1` before `docker run`, or it rewrites both `/work` paths; PowerShell's `Get-FileHash`
prints capitals, which the gate refuses as an anchor.

## Where things are

| Document | What it holds |
|---|---|
| [THEOREMS.md](THEOREMS.md) | every proved claim: statement names, closing theorems, gate counts, successors |
| [BOUNDARIES.md](BOUNDARIES.md) | where each proof stops, one row per stop |
| [kernel/notes/LIMITATIONS.md](kernel/notes/LIMITATIONS.md) | what the statements do not give |
| [docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md) | the guarantees, graded, five kinds kept apart |
| [docs/paper/SYSTEM-GUARANTEES.md](docs/paper/SYSTEM-GUARANTEES.md) | the working paper: why the three parts belong together, the design, the evaluation, prior art |
| [docs/engineering/](docs/engineering) | one conclusion per piece of work: `DXSQRT32.md` and `GPU-BIT-EXACTNESS.md` (Direct3D), `SINCOS32C.md`, `SQRT32CR.md`, `RSQRT32CR.md`, `RAISE32.md`, `HYPOT32C.md`, `RAYLINE7.md`, `SF64.md`, `MULHI128.md`, `WALK64.md`, `SIGHTLINE.md`, `EVERY32.md`, `SIDE32.md`, `SINCOS32C-FAST.md`, `XMUL64.md`, `BASIC32.md`; the CI (`MATHKERNEL-LINUX-CI.md`) and the settings that make it binding (`BRANCH-PROTECTION.md`) |
| [kernel/longgate/sincos32c/README.md](kernel/longgate/sincos32c/README.md) | the long gate of CRQ_CLEAR |
| [kernel/runtime/README.md](kernel/runtime/README.md) | `mk_fpenv` |
| [kernel/records/INDEX.md](kernel/records/INDEX.md) | the run records |
| [kernel/notes/](kernel/notes) | dated notes beside frozen files |
| [PROVENANCE.md](PROVENANCE.md), [CHANGES-AFTER-IMPORT.md](CHANGES-AFTER-IMPORT.md) | where every file came from, and every change since |
| [THIRD-PARTY.md](THIRD-PARTY.md), [LICENSE](LICENSE), [LICENSING.txt](LICENSING.txt) | other authors' work used here, and the licences |
| [AGENTS.md](AGENTS.md) | the brief for a coding agent |

| Folder | What it holds |
|---|---|
| `kernel/coq/` | the statements, proofs and plants, one folder each, and the folder gates (`gate/`) |
| `kernel/longgate/` | the long gate of `sincos32c` |
| `kernel/runtime/` | `mk_fpenv` |
| `kernel/hardening/` | the feature rows, the minimal harness, the plants' labels and kernel-checked examples |
| `kernel/records/`, `kernel/notes/` | run records; dated notes and limits |
| `kernel/records/examples/` | plain examples of what most of the proved statements say, and their check |
| `demo/dxsqrt32/` | the Direct3D host runners |
| `demo/dxsincos32c/` | the DXIL gate of the shader made from `crql.h` |
| `demo/nearest/` | the steps of `hypot32c` in Python, to run beside your computer's `hypotf` |
| `demo/printed/` | a test that compiles and runs the program texts that Coq printed |
| `demo/sincos32c/` | the example of `docs/USING-CRQL.md` and its check |
| `ci/mathkernel/` | CI's image recipe and its expected toolchain |
| `tools/` | the import's assembler and manifest check; `tools/ci/`, CI's checks and their tests |
| `orlog/`, `verdandi/` | the other two parts, with their own briefs |
| `.github/workflows/` | the workflows |

## Prior art

Evidence, not proof: nearest prior work for the axioms and most primitives, as the linked document, or where none is
linked the row itself, sets it out. No row says or implies that anything here is new, and a search that found nothing
does not show that nothing exists. Who needs a library to link against today finds one among these, such as CORE-MATH,
and not here.

| Primitive or axiom | Nearest prior work | Where set out, and its grade |
|---|---|---|
| The four axioms of the flocq4 tier | Coq's standard library declares them. Its real numbers (V. Semeria, 2019) are built with three: `functional_extensionality_dep`, `sig_forall_dec` and `sig_not_dec`. Flocq's `round` needs `classic` too, by way of exp and ln. So a development over Flocq inherits all four | [DXSQRT32.md](docs/engineering/DXSQRT32.md), X1 to X4: READ in the files of Coq 8.20.1 and Flocq 4.2.1; the way to `round` ARGUED from the links |
| Flocq's model of IEEE 754 | Flocq (S. Boldo, G. Melquiond, ARITH 2011; its IEEE 754 part with J.-H. Jourdan and X. Leroy, J. Automated Reasoning, 2015), on which the flocq4 tier is built. The paper of 2011 lists earlier models, from G. Barrett's (Z, 1989) on | [DXSQRT32.md](docs/engineering/DXSQRT32.md), S1 and S2: READ, both papers and the files of version 4.2.1; the earlier models REPORTED |
| Faithful and correct rounding of binary32 functions | By testing and analysis: CORE-MATH, RLIBM and LLVM's libc. By machine-checked proof: Mathri, as-if and FloatLib (Lean 4), Azurite (Lean 4, any precision) and rattle (its own proof assistant) have exp, log, sine and cosine correctly rounded (rattle the last two up to 6.5 in size), and all but rattle 1/sqrt, as-if with the very steps of `rsqrt32`; here `rsqrt32cr` proves 1/sqrt nearest too, and the other four are proved nearest only where the value is clear of a halfway point (`raise32`) | the paper, section 7 (REPORTED), with the works in Coq and the earlier ones; [SINCOS32C.md](docs/engineering/SINCOS32C.md) |
| Correctly rounded sine and cosine of pi times x in binary32 (`sincos32j`) | CORE-MATH's binary32 `sinpif` and `cospif` (A. Sibidanov), in the GNU C Library since release 2.42 (2025); the messages of both patches say that the code is correctly rounded in every rounding mode, and the review of `sinpif` (P. Zimmermann) confirms it for every binary32 input on x86-64. Machine-checked proofs exist in Lean 4: as-if (to nearest), Mathri and FloatLib (every rounding mode) and Azurite (any precision). `sincos32j`'s values are sin(2 pi v) and cos(2 pi v), sinpi and cospi at 2v | READ: the library's commits de2fca9f and be85208b and the four proofs' statements, 2026-12-24; the review on the library's patch tracker, 2026-12-18. `SINCOS32_CR_JOINED_OF_CLEAR` is about crq, for rounding to nearest with ties to even only, and rests on CRQ_CLEAR; the proofs, and how crq's C prototype compares with CORE-MATH's own code (the GNU copy was not compared): [SINCOS32C.md](docs/engineering/SINCOS32C.md) |
| Rounding binary64 to binary32 with binary64 operations only (`narrow` of `p32`; where it stays finite, `p32r`) | The splitting of G. W. Veltkamp and T. J. Dekker (Dekker, 1971), proved in Coq by S. Boldo (2006); the proof of `narrow` uses that theorem, from Flocq. S. M. Rump (2016) proves by hand a method that also covers overflow, NaN, infinity and signed zeros. es6-shim and core-js (2015) compute JavaScript's `Math.fround` with the same splitting. Done with integers, the conversion is proved in Coq on Flocq, for every word, rounding mode and flag, for OpenSeCura's RISC-V unit (November 2026). The limit 2^128 - 2^103 is in J. Harrison's HOL Light work (2000) and in the Isabelle entry IEEE_Floating_Point, which prove results below it finite; Flocq's `binary_normalize_correct` has the same rule, with the limit on the rounded value | READ at the sources, 2026-12-24; Boldo's paper in its abstract only |
| A binary32 square root through binary64 (`sqrt32cr`) | W. Kahan and D. Goldberg (course notes, 1988); S. A. Figueroa (1995, 2000); P. Roux (2014), whose proofs are part of Flocq; S. M. Rump (2016), who also treats the narrowing; proved by machine for binary32 through binary64, and earlier than here, in proof2weights (Coq, August 2026) and LeanExe (Lean 4, October 2026) | [SQRT32CR.md](docs/engineering/SQRT32CR.md) (READ, but for Figueroa's note of 1995) |
| A correctly rounded binary32 1/sqrt x (`rsqrt32cr`) | as-if (Lean 4, December 2026) proves the same result for the same three steps; Mathri, FloatLib and Azurite (Lean 4) prove other programs for it, in every rounding mode. C. Iordache and D. W. Matula (1999) show that 1/sqrt x is never halfway between two neighbours, and how close it comes | [RSQRT32CR.md](docs/engineering/RSQRT32CR.md) (READ) |
| exp, ln, sine and cosine, nearest where the value is clear (`raise32`) | Stronger results exist: Mathri and as-if (Lean 4) prove the nearest number for all four on every binary32 input, with programs; FloatLib and rattle prove it too, on stated inputs. The lists in two parts are P. T. P. Tang's method (1989 to 1991) | [RAISE32.md](docs/engineering/RAISE32.md) (READ) |
| IEEE 754 64-bit arithmetic in 32-bit whole numbers (`sf64`, `sf64f`, `sf64c`) | The method is old: J. Hauser's SoftFloat, GCC's soft-fp and LLVM's compiler-rt, all tested. By proof: Flocq's own operations on unbounded whole numbers; FloatLib (Lean 4) has verified implementations of nearly all of IEEE 754-2019, with rounding modes and status flags, which is more | [SF64.md](docs/engineering/SF64.md) (READ) |
| The largest binary32 input whose exponential is finite (`exp32r`, `exp32a`) | J. Harrison, "Floating Point Verification in HOL Light: The Exponential Function" (report 1997, paper 2000), names the same two neighbours, 11629079/131072 and 11629080/131072, and proves more: a binary32 exponential after P. T. P. Tang gives +infinity exactly where exp x reaches 2^128 - 2^103, and elsewhere an error below 0.54 ulp, or 0.77 ulp where the result is subnormal or zero. Intel's IA-64 `expf` (2000) holds both numbers too. In Lean 4: Mathri (December 2026) proves correct rounding at every binary32 input, from one axiom, which an optional part of it proves; Acorn (November 2026) proves the same two ends for its own exponential | READ at the sources, 2026-12-24; none run here |
| A correctly rounded binary32 hypotenuse (`hypot32c`) | The method is known: LLVM's C library (T. Ly, 2022) and CORE-MATH (A. Sibidanov, 2022) compute their `hypotf` in the same way, a binary64 root and a correction at a rounding boundary. Machine-checked proofs exist: Mathri, as-if and FloatLib (Lean 4) and rattle (its own proof assistant). Earlier papers: N. Brisebarre and others (2011), C. F. Borges (2019, 2020) | [HYPOT32C.md](docs/engineering/HYPOT32C.md) (READ; none run here) |
| From the real-number model to IEEE 754 operations (`ieee64`, `compose`) | CoqInterval's language of expressions (P. Geneau de Lamarlière, G. Melquiond, F. Faissole, ARITH 2023, Theorem 1; extended in their ITP 2024 paper): for every well-behaved expression, the IEEE 754 evaluation is finite and equals the rounded real one, proved in Coq and applied there to binary64 exponentials. `ieee64` proves this for five fixed graphs; these hold selections, which that language does not have. J. Harrison (HOL Light, 2000) proves a result like `compose` for one binary32 exponential, and LeanExe (Lean 4, October 2026) for a binary64 one, down to its WebAssembly bytes | READ at the sources, 2026-12-24: the papers, LeanExe's theorems, and `equivFloat` in CoqInterval 4.11.1 |
| Printing C from Coq (`fclink`) | fiat-crypto and bedrock2, which print C from Coq; HACL*, whose C is compiled from proved F* code; Mathri, which prints proved numeric functions from Lean 4; CertiRocq, a compiler from Coq to C, proved in large parts. One term, read once as text and once as a computation, is the way known as tagless final (J. Carette, O. Kiselyov, C. Shan, 2009) | the paper, section 7 (REPORTED) |
| One program printed in four languages (`mulhi128`) | Fiat Cryptography proves and prints whole modular arithmetic in C, Rust, Go and others, and trusts its printer; HACL* extracts proved C; CompCert is proved down to assembly | [MULHI128.md](docs/engineering/MULHI128.md) (READ) |
| Stepping with a carried rest in place of a division (`walk64`) | J. Bresenham's line algorithm (1965) holds an error in whole numbers and corrects by one. It is proved in Why3's gallery (each point drawn is the nearest to the line), and L. S. Marshall (1985) gave a formal specification that it satisfies | [WALK64.md](docs/engineering/WALK64.md) (READ: a gallery page and a summary) |
| A free straight line between two boxes (`sightline`, `onewall`) | S. Teller and C. Séquin (1991) for floor plans, S. Nirenstein, E. Blake and J. Gain (2002) and others for polygons in space: exact answers by lines through corners or edges; S. Coorg and S. Teller (1997): one occluder hides all, a part or nothing; H. Edelsbrunner and E. P. Mücke (1990): a positive number too small to matter, carried along by rule | [SIGHTLINE.md](docs/engineering/SIGHTLINE.md) (READ, abstracts and a summary) |
| Every 32-bit pattern in, a 32-bit pattern out (`EVERY32` of `every32`) | Correctly rounded programs for all nine functions exist (CORE-MATH, RLIBM, LLVM's libc, each for some). CORE-MATH tests those of one input on every input, the hypotenuse on known hard cases. By machine-checked proof Mathri, as-if and FloatLib (Lean 4) say more: the nearest number also for exp, ln, sine and cosine, which are proved nearest here only where the value is clear | [EVERY32.md](docs/engineering/EVERY32.md) (READ) |
| The basic operations on every 32-bit pattern (`BASIC32`) | Processors and software texts have given plus, minus, times, divide and the root, correctly rounded, for decades. By machine-checked proof, before and more widely: Flocq's own operations (Coq), on which this row rests, and FloatLib (Lean 4), which covers most of IEEE 754. That what the rounding drops from a sum, a difference or a product, and the remainder of a divide or a root, is one more number of the format is long known, and S. Boldo and M. Daumas proved in Coq in 2003 when it holds for small numbers | [BASIC32.md](docs/engineering/BASIC32.md) (REPORTED, from summaries) |
| An exact dot product, rounded once (`DOT32` of `every32`) | U. Kulisch's and W. Miranker's long register (REPORTED); R. Neal's superaccumulators (2015); the posit standard's quire. By machine-checked proof, more widely and before: silmaril-lean (Lean 4, December 2026), for every binary format and rounding mode, with every order and every way of joining; FloatLib's posit quires; OddDot (2026), by rounding to odd | [EVERY32.md](docs/engineering/EVERY32.md) (READ: files and abstracts) |
| On which side of the answer the true value lies (`side32`) | GNU MPFR's ternary value, at any precision; RLIBM's results rounded to odd with two more bits; the inexact flag of IEEE 754, without the side. Rounding down and up is proved by machine for such functions in Mathri and FloatLib (Lean 4) | [SIDE32.md](docs/engineering/SIDE32.md) (READ) |
| A quick check first, the exact kernel for the rest (`sincos32c_fast`) | A. Ziv (1991, REPORTED), CRlibm and CORE-MATH work in such steps. By proof: a logarithm's error bounds with Gappa (F. de Dinechin, C. Lauter, G. Melquiond, 2008); whole binary32 programs for sinpi and cospi, correctly rounded, in as-if and Mathri (Lean 4) | [SINCOS32C-FAST.md](docs/engineering/SINCOS32C-FAST.md) (READ, one abstract) |
| The product of two fixed-point numbers, rounded once, refused where it does not fit (`xmul64`) | Long multiplication from four products of halves is old and is in many libraries. B. Akbarpour, S. Tahar and A. Dekdouk formalised fixed-point arithmetic in HOL, with several rounding and overflow modes and error bounds; Gappa and Flocq prove roundings and bounds for fixed-point formats in general. A machine-checked proof that ties the formulas of several texts of one such product to each other was not found, after four short searches | [XMUL64.md](docs/engineering/XMUL64.md) (REPORTED, from summaries) |
| Floor and ceiling of binary32 through binary64 (`floor32`, `ceil32`, `rti32`) | The method is old: in 4.3BSD-Tahoe (1988) `floor`, by W. Kahan and Z-S. A. Liu, adds 2^52 (on IEEE machines), subtracts it and corrects by one. Such a rounding step is proved in Coq by S. Boldo, M. Daumas and R.-C. Li (2007) and in CoqInterval (2024); floor and ceiling themselves, done with integers, in OpenSeCura's RISC-V unit (Coq, November 2026: equal to Flocq's `Bnearbyint`) and in FloatLib (Lean 4, September 2026). The statements tie ours to `Bnearbyint` | READ at the sources, 2026-12-24: `floor.c` 5.4; arXiv:0708.3722, theorem 3; `Lang_expr.v`; `CvtRound.v`; `RoundToIntegral/Real.lean`; the statement files |
| Order laws and bit patterns of floor and ceiling (`order32`, `bits32`) | For real numbers the laws are Flocq's (`Raux.v`); for floats Why3's `ieee_float` (C. Fumex and others, 2017) has Coq proofs of the main ones in every binary format. J. Hauser's SoftFloat (`f32_roundToInt`) computes the same bits with integers only (a NaN's bits depend on its target); OpenSeCura (`fround_flocq_holds`, Coq, 2026) and FloatLib prove such a rounding done with integers | READ at the sources, 2026-12-24: Flocq's `Raux.v`; `GenericFloat.v`; SoftFloat 3e; `CvtRound.v`; `RoundToIntegral/Encoding.lean` |
| Faithful binary32 exp, ln, sin and cos computed in binary64 (`exp32`, `log32`, `sin32`, `cos32`) | The methods are known: a short polynomial in binary64 and cos x = sin(pi/2 - x) in FreeBSD's `sinf` and `cosf` (B. Evans, 2005), halving and squaring for exp and square roots for ln in CoqInterval. Wider or stronger proofs exist. In Lean 4: correct rounding (the row on faithful and correct rounding), and all four in binary64 within one step of the nearest number (LeanExe, October 2026). In HOL Light: J. Harrison's of a binary32 exp (1997) and of Intel's 80-bit sine and cosine (2000). In Coq, for binary64: models of the MorphIQ Numerics library (2026), steps of CORE-MATH's `pow` (L. Théry and L. Rideau, 2023), exp (G. Melquiond, 2017; F. Faissole and others, 2024), and sine and cosine for x up to 10 in size (NetTopologySuite.Proofs, November 2026). In Coq, for binary32: a sine in C with an error near 2^-18 (T. Ramananandro and others, VCFloat, 2016) | READ at the sources, 2026-12-24 (`s_cosf.c`, `Transcend.v`, `Cody_Waite.v`, VCFloat's paper, section 5.3, and the projects' theorems); more in the paper, section 7 |
| Checking the floating-point state before use (`mk_fpenv`) | Coq's own kernel tests at each start for double rounding, a wrong rounding mode and lost subnormals (P. Roux and E. Martin-Dorel, 2019). M. Miezaniec's `fp_guard.hpp` (August 2026) has most of `mk_fpenv`: `#error` on fast-math, then tests of contraction, rounding mode, flush-to-zero and denormals-are-zero. OpenJDK probes subnormals around each library it loads (A. Haley, 2023); programs that find out how a machine rounds go back to M. A. Malcolm (1972) and W. Kahan's Paranoia (1983) | READ at the sources, 2026-12-24: Coq 8.20.1's `float64_63.ml`; `fp_guard.hpp` in tfidf-stability-and-sensitivity on GitHub; OpenJDK's `globalDefinitions.cpp` and `os_linux.cpp`; `paranoia.cc` in GCC; of Malcolm's paper a summary only |
| Bit-exact square roots on Direct3D GPUs (`dxsqrt32`) | For K1b: NVIDIA's `OmmSoftwareSqrt` (HLSL, October 2026), the same restoring root, tested; as-if's shader root (December 2026), the same, its model proved in Lean 4. For K2b: FloatLib's square roots (Lean 4, October 2026), a guess, an exact check and an integer way out, proved; Ink's root (WGSL, November 2026), the same for binary32 in a shader, not proved. Then one row per primitive and axiom | [DXSQRT32.md](docs/engineering/DXSQRT32.md), [GPU-BIT-EXACTNESS.md](docs/engineering/GPU-BIT-EXACTNESS.md) (a grade in each row there) |
| The ray line over the field of seven elements (`rayline7`, `rayline7s`, `rayline7w`) | matroids over hyperfields and their foundations (M. Baker, N. Bowler, O. Lorscheid, T. Zhang), after A. Dress's matroids with coefficients (1986); the hyperfield itself is in a list by M. Baker and T. Jin | [RAYLINE7.md](docs/engineering/RAYLINE7.md) (READ: the papers' own text; Dress's REPORTED) |
| Cubic classes (`cubicsign`) | Both facts are known for every prime p with p mod 3 = 1. Gauss's count, 9 N00(p) = p - 8 + L: C. F. Gauss, Disquisitiones arithmeticae (1801), article 358, as M. H. Ahmed and J. Tanti, "Jacobi sums and cyclotomic numbers: A survey report", arXiv:1906.09960, state it (Theorem 5.1). Thin only for 7 and 13: D. B. Leep and D. B. Shapiro, "Multiplicative subgroups of index three in a field", Proc. AMS 105 (1989) 802-807, who call the finite case classical; M. Baker and T. Jin, arXiv:1912.11496, section 4. In Lean 4, dickie81/number-theory proves, for every such prime, that L and M exist and that x^3 + y^3 = 1 has p - 2 + L solutions modulo p | READ at those places, 2026-12-24 (Leep and Shapiro: the abstract only; the Lean files read, not run); from p - 2 + L to N00, and from sums of classes to thin, ARGUED. `CUBICSIGN` checks both for the primes up to 999 by a computation, and proves no theorem for every prime |
| Cubes modulo 7 (`cubesum7`) | The first of the two conditions of Sophie Germain's theorem on Fermat's equation, for p = 3 and the auxiliary prime q = 7: no two nonzero p-th powers differ by one modulo q (here they are 1 and -1), so x^p + y^p = z^p modulo q makes q divide x y z. D. Pengelley, arXiv:2605.15046, pages 5 and 6, gives this very case. The step from the condition is machine-checked for every odd prime p: for integers in Isabelle (B. Ballenghien, Archive of Formal Proofs, entry Sophie_Germain, 2025, which asks for both conditions), for integers and modulo q in Lean 4 (isomorphic-ai/fermat, 2026, from the first one alone). For integers, R. Oosterhuis's entry Fermat3_4 (2007) proves more, x y z = 0 | READ at those places, 2026-12-24 (no proof run); that both halves of `CUBESUM7` are cases of those theorems, ARGUED. `CUBESUM7` proves the modulo-7 fact on no axiom, for Coq's integers, and states nothing of Germain's theorem |
| Cyclotomic numbers of order 3 (`cubicclass`) | The labels, the counts, the rule for 2 and the shift are known for every prime p with p mod 3 = 1. K. S. Williams, "On Euler's criterion for cubic nonresidues", Proc. AMS 49 (1975), pages 277 and 278: the labels by L and M, and, as well known, Gauss's nine counts with the sign of M and that 2 is a cube exactly when M is even. G. Björck and U. Haagerup, arXiv:0803.2506 (2008), formula 1.9: the rule for a shift. In Lean 4, google-deepmind/formal-papers-2024 proves the rule for 2 for every such prime (after M. C. Relyea, arXiv:2410.21646); the nine counts were not found in a proof assistant | READ at those places, 2026-12-24 (the Lean file read, not run; that its p = C^2 + 27 D^2 is M even, ARGUED). `CUBICCLASS` proves the labels and the shift for every such prime, given L and M, and checks Gauss's counts for the primes up to 999 by a computation |
| A two-valued autocorrelation (`cubicacf`) | Known for every prime p with p mod 3 = 1: V. M. Sidel'nikov, "Some k-valued pseudo-random sequences and nearly equidistant codes", Problemy Peredachi Informatsii 5:1 (1969), Theorem 1 and its proof: a k-valued character psi modulo p, with 1 in place of its value at 0, has at a shift m the sum -1 + psi(1/m) + psi(m) when psi(-1) = 1, which for k = 3 is 1 or -2. The sum -1 in it, which D. Schipani and M. Elia (arXiv:1107.1364) cite as known, is machine-checked: for every finite field in Lean's mathlib (`jacobiSum_nontrivial_inv`), and for the cubic character modulo p in Coq (tushar-dadlani/theory, `jacobi_degenerate`) | READ at those places, 2026-12-24 (Sidel'nikov in the Russian original, page 18; no proof run); the step to k = 3, and from chi(1 - x) to chi(x + g), ARGUED. `CUBICACF` checks the autocorrelation for the primes p up to 999 with p mod 3 = 1, over a formal cube root of unity, and proves no theorem for every prime |
| Custody: the owner, not the author, holds the hashes | For the check that a proof proves a fixed statement on allowed axioms only: files held by a teacher or an organiser that state the theorem and take the proof by name (the Coq test files of Software Foundations, public since 2018; M. Haslbeck, S. Wimmer, 2019), and Lean's Comparator. For the holding of hashes: Go's checksum database (R. Cox, F. Valsorda, 2019), a server apart from the authors that keeps the hash of each published version; NIST's reference data for US voting software, whose hashes NIST and not the vendor computes and publishes; and, for proofs, a harness that keeps the specification's snapshot out of the proving agent's reach and asks for identical bytes (C. Sun and others, arXiv:2608.00965, 2026) | [DXSQRT32.md](docs/engineering/DXSQRT32.md), row C3; READ, 2026-12-24: the paper of 2019, Go's design document, NIST's page and the paper of 2026; the paper, section 7 |

## Citing

Cite this repository, Skuldd, by its URL and the full commit id you read. A claim is a statement
file at that commit; its sha256 is in its folder's freeze list.

## Reporting a problem

A statement that says something other than it should, a gate that accepts a file it should refuse, a record that does
not match its sha256, or a document that claims more than its check shows: open an issue on this repository, naming
the commit and the file.

## Contributing

No outside contribution is accepted until the owner sets contribution terms ([LICENSING.txt](LICENSING.txt)). Changes
reach main through a pull request that the owner merges, and each lands with its entry in
[CHANGES-AFTER-IMPORT.md](CHANGES-AFTER-IMPORT.md). A statement file is never edited: an addition is a new statement
(THEOREMS.md, Successors). A frozen file's bytes never change: a correction is a dated note beside it.
[AGENTS.md](AGENTS.md) is the brief for a coding agent working in this tree.

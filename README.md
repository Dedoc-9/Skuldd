<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Skuldd: MathKernel, Ørlǫg and Verðandi in one tree

**Licence:** [AGPL-3.0-only](LICENSE), and a commercial licence on request ([LICENSING.txt](LICENSING.txt)).
**Status:** first release. Nothing here is adopted as final by its owner unless a file says so.
**Theorems:** every proved claim of the kernel is listed in [THEOREMS.md](THEOREMS.md), the kernel-checked examples and plant refutations of `kernel/hardening/` among them; outside the imported documents of `orlog/` and `verdandi/` and the comments inside frozen files, nothing else is claimed as proved.

Three subsystems, built apart, in one tree:

| Part | What it is | Its own brief |
|---|---|---|
| [`kernel/`](kernel) | MathKernel: proofs about binary32 functions computed with binary64 operations (for `sincos32c`, with integer arithmetic), and one about a Coq model of two Direct3D square-root kernels on 32-bit words, in Coq models of them (no library of them exists yet; see Not done yet); twenty-nine statement files, twenty of which their authors declare were written before their proofs (DECLARED; compose's own header claims no such order, and sincos32i's, sincos32z's, dxsqrt32's, the four of sincos32c and sincos32j's say nothing of it in their headers), checked in Coq 8.20.1 with Flocq 4.2.1; and, in a second tier whose proofs rest on no axiom, seven statement files about finite structures (a ray line over the field of seven elements, cubic classes modulo primes, their counts and an autocorrelation, cubes modulo 7), checked in Coq 8.20.1 | this file and [AGENTS.md](AGENTS.md) |
| [`orlog/`](orlog) | Ørlǫg: a prose language whose law bytes are held byte-identical across a reference interpreter and Python, C99 and Rust backends | [orlog/AGENTS.md](orlog/AGENTS.md) |
| [`verdandi/`](verdandi) | Verðandi: the deterministic studio and renderer | [verdandi/AGENTS.md](verdandi/AGENTS.md) |

Verðandi and Ørlǫg may use the kernel; the kernel's proofs and gates use neither, and Ørlǫg is optional (the `corpus` steps of two frozen evidence scripts, `kernel/coq/orl/emit.py` and `emit2.py`, run Ørlǫg's arbiter). Where every file came from:
[PROVENANCE.md](PROVENANCE.md). Why the three belong together: [the paper](docs/paper/SYSTEM-GUARANTEES.md).

## Proved

What Coq accepts, and nothing more. Each statement file below is the claim: read it, not a summary of it. The
proofs are in two tiers, and each folder's `gate.json` names its tier:

- **flocq4**, the rows from `f32` to `hypot32c`: the statement's sha256 is held in its folder's `FROZEN4.txt`, and
  each closing theorem rests on exactly four axioms of Coq's standard library, as its gate's Print Assumptions row
  reads: `ClassicalDedekindReals.sig_not_dec`, `ClassicalDedekindReals.sig_forall_dec`,
  `FunctionalExtensionality.functional_extensionality_dep` and `Classical_Prop.classic`.
- **noaxiom**, the rows from `rayline7` to `cubicacf`: the statement's sha256 is held in its folder's `FROZEN5.txt`,
  and each closing theorem rests on no axiom: its gate (`kernel/coq/gate/gate5.py`) accepts only the Print
  Assumptions line "Closed under the global context".

Each statement's name and closing theorem, and each gate's count, are in [THEOREMS.md](THEOREMS.md).

| Folder | Statement file | Status |
|---|---|---|
| `f32` | [`F32_Statement.v`](kernel/coq/f32/F32_Statement.v) | approved as stated |
| `p32` | [`P32_Statement.v`](kernel/coq/p32/P32_Statement.v) | approved as stated |
| `p32r` | [`P32R_Statement.v`](kernel/coq/p32r/P32R_Statement.v) | approved as stated |
| `exp32` | [`EXP32_Statement.v`](kernel/coq/exp32/EXP32_Statement.v) | approved as stated |
| `exp32r` | [`RANGE_Statement.v`](kernel/coq/exp32r/RANGE_Statement.v) | approved as stated |
| `ieee64` | [`IEEE64_Statement.v`](kernel/coq/ieee64/IEEE64_Statement.v) | approved as stated |
| `sin32` | [`SIN32_Statement.v`](kernel/coq/sin32/SIN32_Statement.v) | approved as stated |
| `cos32` | [`COS32_Statement.v`](kernel/coq/cos32/COS32_Statement.v) | approved as stated |
| `log32` | [`LOG32_Statement.v`](kernel/coq/log32/LOG32_Statement.v) | approved as stated |
| `sincos32` | [`SINCOS32_Statement.v`](kernel/coq/sincos32/SINCOS32_Statement.v) | approved as stated |
| `compose` | [`COMPOSE_Statement.v`](kernel/coq/compose/COMPOSE_Statement.v) | approved as stated |
| `sincos32i` | [`SINCOS32_IEEE_Statement.v`](kernel/coq/sincos32i/SINCOS32_IEEE_Statement.v) (`SINCOS32_IEEE`) | approved as stated |
| `sincos32z` | [`SINCOS32_IEEE_Zero_Statement.v`](kernel/coq/sincos32z/SINCOS32_IEEE_Zero_Statement.v) (`SINCOS32_IEEE_ZERO`) | approved as stated |
| `sincos32n` | [`SINCOS32_NONZERO_Statement.v`](kernel/coq/sincos32n/SINCOS32_NONZERO_Statement.v) | approved as stated |
| `exp32a` | [`EXP32_ADJ_Statement.v`](kernel/coq/exp32a/EXP32_ADJ_Statement.v) | approved as stated |
| `floor32` | [`FLOOR32_Statement.v`](kernel/coq/floor32/FLOOR32_Statement.v) | approved as stated |
| `ceil32` | [`CEIL32_Statement.v`](kernel/coq/ceil32/CEIL32_Statement.v) | approved as stated |
| `rti32` | [`RTI32_Statement.v`](kernel/coq/rti32/RTI32_Statement.v) | approved as stated |
| `order32` | [`ORDER32_Statement.v`](kernel/coq/order32/ORDER32_Statement.v) | approved as stated |
| `bits32` | [`BITS32_Statement.v`](kernel/coq/bits32/BITS32_Statement.v) | approved as stated |
| `fclink` | [`FCLINK_Statement.v`](kernel/coq/fclink/FCLINK_Statement.v) | approved as stated |
| `dxsqrt32` | [`DXSQRT32_Statement.v`](kernel/coq/dxsqrt32/DXSQRT32_Statement.v) | candidate |
| `sqrt32cr` | [`SQRT32CR_Statement.v`](kernel/coq/sqrt32cr/SQRT32CR_Statement.v) | candidate |
| `sincos32c` | [`SINCOS32_CR_Statement.v`](kernel/coq/sincos32c/SINCOS32_CR_Statement.v) (`SINCOS32_CR_OF_CLEAR`), [`CRQ_NoWrap_Statement.v`](kernel/coq/sincos32c/CRQ_NoWrap_Statement.v), [`CRQL_Limb_Statement.v`](kernel/coq/sincos32c/CRQL_Limb_Statement.v), [`CRQ_Value_Statement.v`](kernel/coq/sincos32c/CRQ_Value_Statement.v) | candidate |
| `sincos32j` | [`SINCOS32_CR_Joined_Statement.v`](kernel/coq/sincos32j/SINCOS32_CR_Joined_Statement.v) (`SINCOS32_CR_JOINED_OF_CLEAR`) | candidate |
| `hypot32c` | [`HYPOT32C_Statement.v`](kernel/coq/hypot32c/HYPOT32C_Statement.v) (`HYPOT32C_CR`) | candidate |
| `rayline7` | [`RAYLINE7_Statement.v`](kernel/coq/rayline7/RAYLINE7_Statement.v) | candidate |
| `rayline7s` | [`RAYLINE7S_Statement.v`](kernel/coq/rayline7s/RAYLINE7S_Statement.v) | candidate |
| `rayline7w` | [`RL7_CODE_Statement.v`](kernel/coq/rayline7w/RL7_CODE_Statement.v) (`RL7_CODE`) | candidate |
| `cubicsign` | [`CUBICSIGN_Statement.v`](kernel/coq/cubicsign/CUBICSIGN_Statement.v) | candidate |
| `cubesum7` | [`CUBESUM7_Statement.v`](kernel/coq/cubesum7/CUBESUM7_Statement.v) | candidate |
| `cubicclass` | [`CUBICCLASS_Statement.v`](kernel/coq/cubicclass/CUBICCLASS_Statement.v) | candidate |
| `cubicacf` | [`CUBICACF_Statement.v`](kernel/coq/cubicacf/CUBICACF_Statement.v) | candidate |

<details>
<summary>What each statement says, in words (a reading aid, not the claim)</summary>

The assistant's reading of each statement file (ARGUED: read, not checked by Coq). Where a line and its file differ,
the file holds. "Faithful" means one of the two binary32 numbers nearest the exact value; the first tier's models
are Flocq's, as each file's header says.

| Folder | In words |
|---|---|
| `f32` | A binary32 result computed from a real y within relative 2^-27 of the exact value f is a faithful rounding of f. |
| `p32` | `narrow` rounds every binary64 number to nearest-even binary32; the graphs of `sqrt32`, `rsqrt32` and `hypot32` give faithful roundings of sqrt x, 1/sqrt x and sqrt(x^2 + y^2) on their stated inputs. |
| `p32r` | Range facts for P32: its results are binary32 numbers within binary32's range, which Flocq's model, having no upper exponent bound, does not give by itself. |
| `exp32` | The graph of `exp32` gives a faithful rounding of exp x on its stated binary32 inputs, up to XMAX = 11629079/131072. |
| `exp32r` | Range facts about XMAX, among them 2^128 < exp(11629080/131072), where 11629080/131072 is the binary32 number above XMAX. |
| `ieee64` | IEEE binary64 operations, in the order of each graph of `narrow`, `sqrt32`, `rsqrt32`, `hypot32` and `exp32`, give a finite value equal to the model's. |
| `sin32` | On binary32 x with abs x <= SMAX (about pi/2), the graph of `sin32` is a finite, faithful rounding of sin x. |
| `cos32` | The same for cos x, with abs x <= CMAX (about pi). |
| `log32` | On binary32 x with 0 < x < 2^128, the graph of `log32` is a finite, faithful rounding of ln x. |
| `sincos32` | On every binary32 x, `sinturn32` and `costurn32` are faithful roundings of sin(2 pi x) and cos(2 pi x), exact at their exact points. |
| `compose` | IEEE binary64 operations in each graph's order return a finite binary64 value whose real number is a finite binary32 number and a faithful rounding of the exact result. |
| `sincos32i` | The same correspondence for `sinturn32` and `costurn32`. |
| `sincos32z` | `sincos32i` with the signs of zero results, and a NaN for every infinite or NaN input, in Flocq's model with one NaN. |
| `sincos32n` | `sinturn32` and `costurn32` are not zero away from their exact points. |
| `exp32a` | XMAX is the largest input: the binary32 number above it has no finite faithful rounding of exp. |
| `floor32`, `ceil32` | Floor and ceiling of binary32 by binary64 IEEE operations: every finite result equals the model's, with its sign; infinite and NaN inputs are returned as they are. |
| `rti32` | `floor32` and `ceil32` compute IEEE 754's roundToIntegralTowardNegative and roundToIntegralTowardPositive, against a transcription of the standard's clauses. |
| `order32` | How the results of `floor32` and `ceil32` are ordered and related: a difference of 0 or 1, fixed points, negation, idempotence, monotonicity. |
| `bits32` | All 32 bits of the binary32 results of `floor32` and `ceil32` on every pattern that is not a NaN, against an integer specification of all 2^32 patterns. |
| `fclink` | Coq's printer, applied to the shapes of `floor32` and `ceil32`, gives the C text quoted from the sweep program. |
| `dxsqrt32` | The Coq model of the Direct3D square-root kernels K1b and K2b on 32-bit words gives the correctly rounded square root on every positive finite non-zero binary32 pattern (K2b for every word the device's square root may return); K2b equals K1b on every pattern; +0, -0 and +infinity are returned as they are, and every other pattern gives 0x7FC00000. |
| `sqrt32cr` | On every binary32 x >= 0, the graph of `sqrt32` is the correctly rounded square root. |
| `sincos32c` | If the finite check CRQ_CLEAR holds, the integer kernel crq gives the correctly rounded sin(2 pi x) and cos(2 pi x) at every finite binary32 input, with the signs of zero results its statement gives, and 0x7FC00000 twice at every infinity and NaN; two Coq transcriptions of crq's C texts never leave their machine words at a guarded step and return crq's pair; and the statement's reading of a pattern is Flocq's. |
| `sincos32j` | If the finite check CRQ_CLEAR holds, crq's two results, read as Flocq's binary32 floats, are at every finite input of value v the binary32 numbers nearest to sin(2 pi v) and cos(2 pi v), ties to even; a zero sine has the input's sign and a zero cosine is +0; and every infinity and NaN gives 0x7FC00000 twice. |
| `hypot32c` | On every two binary32 inputs, finite, infinite or NaN, `G_hypot32c`, a function in Coq computed with IEEE binary64 operations, gives the correctly rounded sqrt(x^2 + y^2): the nearest binary32 number, ties to even, with a positive sign; a finite binary64 value of at least 2^128 where the root is 2^128 - 2^103 or more; +infinity beside an infinity; else a NaN beside a NaN. It is the one to use where the nearest number is wanted: `p32`'s `hypot32` is faithful, not always the nearest ([how often](kernel/notes/LIMITATIONS.md)). |
| `rayline7` | A table of rays that passes the four-point test comes from points over the field of seven elements or of four; no table on nine things passes; some table on eight things passes. |
| `rayline7s` | Tables from points over either field pass, so a table passes exactly when it comes from one. |
| `rayline7w` | A list of 120 numbers below 3^20 that are exactly the passing tables on eight things in normal form; each comes from eight points over the field of seven; any two differ in at least 8 of 20 base-3 digits. |
| `cubicsign` | For every prime p <= 999 with p mod 3 = 1: the cubic classes mod p are thin exactly when p = 7 or 13; Gauss's count, 9 N00(p) = p - 8 + L, for every L and M with 4p = L^2 + 27 M^2 and L mod 3 = 1; and such L and M exist. |
| `cubesum7` | For all integers x, y and z, if x^3 + y^3 and z^3 leave the same remainder on division by 7, then 7 divides x y z. |
| `cubicclass` | For a prime p with p mod 3 = 1 and L, M with 4p = L^2 + 27 M^2 and L mod 3 = 1, each u in 1 .. p-1 is labelled 0, 1 or 2 by tests on u^((p-1)/3) fixed by L and M; the counts at a shift d are those at shift 1 with the labels moved by d's label (every such prime); for every such p <= 999 the nine counts at shift 1 are Gauss's, and 2 is labelled 0 exactly when M is even. |
| `cubicacf` | For every such p <= 999, the sequence of labels (0 where p divides u) has periodic autocorrelation 1 at every shift labelled 0 and -2 at every other, counted over a formal cube root of unity. |

</details>

Some comments inside frozen files are wrong or stale; frozen bytes never change, so corrections sit in dated notes: for `F32_Statement.v`, `P32_Statement.v` and `EXP32_Statement.v`, those of 2026-11-14 beside Verðandi's byte-identical copies (`verdandi/mathkernel/F32/<folder>/`); for `sincos32i` and `sincos32z`, a dated
note beside the tier: [kernel/notes/CORRECTIONS-2026-11-16.md](kernel/notes/CORRECTIONS-2026-11-16.md); for the eight
folders added later, [kernel/notes/LIMITATIONS.md](kernel/notes/LIMITATIONS.md),
[kernel/notes/FCLINK-TRUSTED-2026-11-22.md](kernel/notes/FCLINK-TRUSTED-2026-11-22.md) section 6 and
[BOUNDARIES.md](BOUNDARIES.md) row B063; for `hypot32c`,
[docs/engineering/HYPOT32C.md](docs/engineering/HYPOT32C.md).

"Approved as stated" means proved, and read by the owner, who confirms that each statement says what they meant and is
as designed (2026-11-30). `dxsqrt32`'s and `sqrt32cr`'s statements, the four of `sincos32c`, `sincos32j`'s,
`hypot32c`'s and the seven of the noaxiom tier are candidates: proved, and not yet read by the owner as approved. The
statements were written, and Coq's checks of the proofs run, by AI assistants working for the owner. One model outside
that family has read the first thirteen statement files, as the owner reports (G6; its text is not in this tree); no
reader outside the authors' family has read the sixteen added later (`sincos32n`, `exp32a`, `floor32`, `ceil32`,
`rti32`, `order32`, `bits32`, `fclink`, `dxsqrt32`, `sqrt32cr`, the four of `sincos32c`, `sincos32j`'s and
`hypot32c`'s), no reading of the seven of the noaxiom tier by a reader outside that family is reported in this tree,
and no human third party has read any. A proof shows that the statement follows; it does not show that the statement
is the right one, which rests on the owner's reading. A secondary verification with acceptance by a human third party
would be useful further support; none has been made.

Where each proof stops (an input class it does not cover, a model it abstracts, a layer it does not reach, or a
trust it rests on), what covers the part beyond and where proof picks up again: the boundary map,
[BOUNDARIES.md](BOUNDARIES.md), one row per stop. A check that CI runs (`tools/ci/check_boundaries.py`) holds every
proved statement to a well-formed row there; it does not show that a row is true.

<details>
<summary>Evidence that the proofs are accepted (MEASURED on one host; what it does not show)</summary>

- The gate of each of the first thirteen folders (`kernel/coq/gate/gate4.py`, run in a pinned container with no
  network) HELD (the consoles of `f32`, `p32`, `p32r`, `exp32`, `exp32r` and `ieee64` are in
  `verdandi/mathkernel/F32/<folder>/`, the rest only in the authors' workspace) on 2026-11-14 to
  2026-11-16: F32 20 of 20, P32 35 of 35, P32R 41 of 41, EXP32 47 of 47, EXP32R 54 of 54, IEEE64 13 of 13 rows of
  its own gate and 148 of 148 of gate4 on a copy, SIN32 75 of 75, COS32 103 of 103, LOG32 73 of 73, SINCOS32 134 of
  134, COMPOSE 145 of 145, SINCOS32_IEEE 290 of 290, SINCOS32_IEEE_ZERO 288 of 288. Of the last two counts, 119 and
  166 rows concern files outside the judged theorem's closure (REPORTED by the standards debate of 2026-11-16). Each
  gate compiles its folder and its dependencies, checks the closing theorem's type against the frozen statement,
  reads Print Assumptions, rechecks the libraries with coqchk and refuses every plant of its folder. A refusal shows
  that the gate rejects the planted file, not that the plant's claim is false: of the 59 plants of `sincos32i` and
  `sincos32z`, 45 are now refuted by a Coq theorem, 4 are possibly true and 10 change no statement
  ([PLANT-LABELS.md](kernel/hardening/plants/PLANT-LABELS.md)). Four of the folders' gates were also run by the
  owner in their own terminal.
- The gates of the four folders added next (`sincos32n`, `exp32a`, `floor32`, `ceil32`) HELD, each with `--recheck`
  on a copy of `kernel/coq` (`THEOREMS.md` says how it differs) and against an anchor equal to the owner's own
  sha256 of its freeze list, on 2026-11-21 and
  2026-11-22 (UTC): SINCOS32_NONZERO 131 of 131, EXP32_ADJ 68 of 68, FLOOR32 266 of 266, CEIL32 266 of 266. Their
  consoles hold details of the authors' host and are not in this tree; `THEOREMS.md` names each by its sha256, and
  `kernel/records/INDEX.md` lists them with the folders' other gate runs, red ones included, and with the floor and
  ceiling sweeps, whose records are in `kernel/records/`. Of those counts, 108, 45, 237 and 237 rows
  concern the folders each one depends on (52, 3, 137 and 137 of them check that a generated file is what its
  generator emits; the rest compile and recheck those folders' sources); the folder's own sources take 6, 6, 10 and
  10 rows, its plants 7, 7, 9 and 9, and 10 rows judge the run as a whole (the freeze list and its anchor, the sources
  judged, a fresh root, the identity's assumptions, the closure, nothing written). The Linux CI has run them since
  (below); none of their plants has a label in `PLANT-LABELS.md`.
- The gates of the four folders added after them (`rti32`, `order32`, `bits32`, `fclink`) HELD on one host, each in the
  last of three runs (a rehearsal and a recheck before it, all with `--recheck`), that last run on a copy of
  `kernel/coq` (`THEOREMS.md` says how it differs) and against the owner's own sha256 of its freeze list, on 2026-11-22
  (UTC): RTI32 296 of 296, ORDER32 296 of 296, BITS32 296 of 296, FCLINK 294 of 294. Their consoles hold details of
  the authors' host and are not in this tree; `THEOREMS.md` names each by its sha256, and `kernel/records/INDEX.md`
  lists them with each folder's rehearsal and recheck runs. Of those counts, 257 rows of
  each concern the folders each one depends on (137 of them check that a generated file is what its generator emits;
  the rest compile and recheck those folders' sources); the folder's own sources take 12, 8, 14 and 13 rows, its
  plants 17, 21, 15 and 14, and 10 rows judge the run as a whole. The Linux CI has run them since (below); none of
  their plants has a label in `PLANT-LABELS.md`.
- The stricter minimal harness (`kernel/hardening/harness/harness.py`: it executes nothing from the tree but coqc and
  coqchk, and reads one recursive coqchk summary strictly) HELD 8 of 8 on `sincos32i` and `sincos32z`, with the
  owner's own sha256 of their freeze lists, both in the workspace and again on this tree's copy of `kernel/coq`
  (2026-11-17); its four canaries (a wrong anchor, a changed byte, an admitted top theorem, an unlisted import) each
  failed at rows their change should reach (ARGUED: the expected rows were not written down before the runs).
- The gates of `dxsqrt32`, `sqrt32cr` and `sincos32c` HELD with `--recheck` on one host, against the owner's own
  sha256 of each freeze list, on 2026-12-01, 2026-12-05 and 2026-12-07 (UTC): DXSQRT32 55 of 55, SQRT32_CR 50 of 50,
  SINCOS32_CR_OF_CLEAR 88 of 88. Their consoles are in this tree, under `kernel/records/<folder>/`. The gate of
  `sincos32c` does not check CRQ_CLEAR; the long gate of `kernel/longgate/sincos32c/` does, on one host and on
  GitHub-hosted runners when started by hand on main.
- The gate of `sincos32j` HELD with `--recheck` on one host on 2026-12-18 (UTC), against the owner's own sha256
  of its freeze list: SINCOS32_CR_JOINED_OF_CLEAR 101 of 101. Its console is not in this tree. Like `sincos32c`'s,
  its gate does not check CRQ_CLEAR, on which its statement rests.
- The gate of `hypot32c` HELD with `--recheck` on one host on 2026-12-24 (UTC), against the owner's own sha256 of
  its freeze list: HYPOT32C_CR 139 of 139. Its console is not in this tree.
- The gates of the seven noaxiom folders HELD on one host, each given its folder's `FROZEN5.txt` sha256 as its anchor:
  RAYLINE7 28 of 28, RAYLINE7S 34 of 34, RL7_CODE 36 of 36, CUBICSIGN 28 of 28, CUBESUM7 28 of 28, CUBICCLASS
  29 of 29, CUBICACF 34 of 34.
  [THEOREMS.md](THEOREMS.md) says where each console is.
- On GitHub-hosted runners (Ubuntu 24.04, Coq 8.20.1 and Flocq 4.2.1 built from opam), the Linux CI runs every gated
  folder's gate with `--recheck` against the owner's anchor, on every push and pull request. On main at commit
  a9916e63 (2026-12-16 UTC) all 28 gate jobs held, with the toolchain check, the floating-point state guard and the
  floor32/ceil32 sweep on x86-64 and arm64 (run 49680266584); `cubesum7`'s gate held in the run of the pull request
  that added it. On main at commit cc98e14c (2026-12-17 UTC), after `cubicclass` and `cubicacf` landed, all 31
  gate jobs held, and every check run of the commit succeeded, 43 of 43 (run 49961931942).
- Does not show: anything on another Coq release, or on a host other than the one host and GitHub's runners (the
  Linux CI is described in
  [docs/engineering/MATHKERNEL-LINUX-CI.md](docs/engineering/MATHKERNEL-LINUX-CI.md)); no folder's gate reads
  coqchk's axiom list
  (each runs `coqchk -norec`, whose axiom list it does not read as a footprint; only the harness reads one, on
  `sincos32i` and `sincos32z`), and the recorded verdicts' anchors of the eleven older folders are freeze-list
  hashes the authors computed, not the owner (since 2026-11-18
  the Linux CI gives every gate an anchor the owner set); Coq's own kernel is trusted (its published list of
  critical bugs is being worked through: see the paper's section on trust).

</details>

<details>
<summary>Measured, not proved: the turns kernel on every binary32 input (MEASURED; what it does not show)</summary>

A C transcription of the turns kernel's law (sine and cosine of 2πx, both conversions on integer bits), shown equal
bit for bit to Coq's evaluation of the law at 2,096 patterns, was run on all 2^32 inputs beside GNU MPFR's correctly
rounded `mpfr_sinu` and `mpfr_cosu`, with ten predictions written before the run, all ten matched:
- not faithfully rounded: 0 of 4,278,190,080 finite inputs, for both functions;
- every zero result of the sine has the input's sign; every zero result of the cosine is +0;
- every infinite or NaN input gives the pattern 0x7FC00000;
- no value computed on a finite input is non-finite, and each is a zero or of magnitude in [2^-400, 2^400).
Result digests: sine 93a4a68e97524b7d7a235f135260ede57f23ab510f00fc10ca85245876d7e694, cosine
8eaa582fa2c0b97566447b9cf0b06f1e189e83825f02d0b990fec9c466adeaf7. The transcription, its consoles and the law
statement itself are withheld from this tree until an independent reviewer has written a blind formalisation of the
same convention, so that the reviewer's version cannot be shaped by this one.
Does not show: a proof; that the transcription equals the law at patterns other than the 2,096 compared (Coq's own evaluation of the law has not been run on every input); another host or compiler; MPFR's own correctness, which is trusted.

</details>

## What is here to use

No library of the kernel exists yet (see Not done yet). These files can be read, compiled and run today. Each line
says how far it is checked; a theorem about a Coq model or a Coq transcription is not a theorem about the C or HLSL
text.

| Files | What they are | How far they are checked |
|---|---|---|
| [`kernel/coq/sincos32c/crql.h`](kernel/coq/sincos32c/crql.h) | crq, an integer kernel for the sine and cosine of 2 pi x on binary32, in C integer arithmetic only (16-bit limbs in 32-bit words) | PROVEN for its Coq transcription: correct rounding at every input given CRQ_CLEAR (`SINCOS32_CR_OF_CLEAR`), no guarded step leaving its word (`CRQL_LIMB`); CRQ_CLEAR MEASURED by the long gate; that the transcription follows the C text ARGUED ([docs/engineering/SINCOS32C.md](docs/engineering/SINCOS32C.md)) |
| [`kernel/coq/dxsqrt32/dxsqrt32_core.h`](kernel/coq/dxsqrt32/dxsqrt32_core.h) | the Direct3D square-root kernels K1b (32-bit integer operations only) and K2b (the device's square root, corrected), one header for HLSL and C | PROVEN for the Coq model (`DXSQRT32`); the header and the model are printed from one description by `g1.py` and compared byte for byte at every gate run (MEASURED), their agreement ARGUED; every output bit on all 2^32 inputs MEASURED on one Direct3D 12 GPU and on WARP, on one host ([docs/engineering/DXSQRT32.md](docs/engineering/DXSQRT32.md), [docs/engineering/GPU-BIT-EXACTNESS.md](docs/engineering/GPU-BIT-EXACTNESS.md)) |
| [`demo/dxsqrt32/`](demo/dxsqrt32) | the Direct3D 12 host runners and shaders of those device runs, and their checks; `s1gpu3.c` calls `mk_fpenv_check()` first | MEASURED on one host, as `DXSQRT32.md` says |
| [`demo/dxsincos32c/`](demo/dxsincos32c) | the DXIL gate of `crql.h` compiled as a compute shader: the gate, four shaders and two pinned operation lists | MEASURED on one host with one release of DXC: the gate's self-test held 14 of 14 rows and its check 6 of 6, as [SINCOS32C.md](docs/engineering/SINCOS32C.md) says; it dispatches nothing, so it adds no device run and no latency figure (`BOUNDARIES.md` row B141) |
| [`kernel/runtime/`](kernel/runtime) | `mk_fpenv`, a prototype check of the floating-point state a program runs in: refusals at compile time (fast-math, finite-math, excess precision) and probes at run time (rounding mode, flush-to-zero, denormals-are-zero, contraction, traps) | its gate `check_fpenv.py` MEASURED by CI with GCC and clang on x86-64 and arm64; what it cannot see is listed in [kernel/runtime/README.md](kernel/runtime/README.md) |
| [`kernel/coq/fclink/`](kernel/coq/fclink) | `CPrint.v`, a printer from Coq to C, and the C text of `floor32` and `ceil32` that it prints | PROVEN that the printer gives that text (`FCLINK`); what the C text means in C is trusted ([kernel/notes/FCLINK-TRUSTED-2026-11-22.md](kernel/notes/FCLINK-TRUSTED-2026-11-22.md)); the sweep program `sweep_fc2.c` is a test, run by CI over all 2^32 inputs on x86-64 and arm64 |
| [`kernel/records/ib32/`](kernel/records/ib32) | an integer-bit caller of `floor32` and `ceil32`: the binary32 widened and the result narrowed on the bits, with no conversion instruction | all 32 bits equal to those of a C transcription of `BITS32`'s specification SPEC32 on all 2^32 patterns, NaN patterns included, also with flush-to-zero and denormals-are-zero set: MEASURED once on one host |

### Portable NaN bits

Where this tree fixes the bits of a NaN result, and how far each is checked:

| Where | The bits | Grade |
|---|---|---|
| `sincos32c` (crq) | every infinite or NaN input gives 0x7FC00000, for the sine and for the cosine, set on the integer bits | PROVEN as part of `SINCOS32_CR`, given CRQ_CLEAR |
| `dxsqrt32` (K1b, K2b) | +0, -0 and +infinity are returned as they are; every negative input and every NaN gives 0x7FC00000 | PROVEN for the Coq model; MEASURED on one GPU and on WARP |
| `bits32` (SPEC32) | a NaN pattern u gives u with its quiet bit (bit 22) set, every other bit kept | PROVEN as a fact about the specification only: which NaN the program returns is not stated; the integer-bit caller of `kernel/records/ib32/` matched its C transcription on every NaN pattern (MEASURED, one host) |
| Ørlǫg's runtimes | every binary64 NaN becomes 0x7FF8000000000000, decided on the bits, since an optimiser may fold a floating-point NaN test away | Ørlǫg's own specification and checks ([orlog/RUNTIME-SPEC.md](orlog/RUNTIME-SPEC.md)) |
| the turns kernel's law | every infinite or NaN input gives 0x7FC00000 | MEASURED on all 2^32 inputs (above); the law is withheld from this tree |

Every other result of the kernel is stated in Flocq's model, which has one NaN with no sign and no payload, or not
stated at all: [docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md) section 1 lists which.

## How the claims are kept

<details>
<summary>The four workflows, and what each checks</summary>

| Workflow | When it runs | What it checks |
|---|---|---|
| [Integrity](.github/workflows/integrity.yml) | every push and pull request, and by hand; no Coq | no compiled Python is tracked; the import's manifests reconciled with the tree and `CHANGES-AFTER-IMPORT.md` (`tools/check_manifests.py`); the inventory and the CI judge against the owner's anchor; the boundary map well formed (`tools/ci/check_boundaries.py`); feature rows 3 and 4 on every freeze list; the tests of `tools/ci`, each checker held on honest inputs and seen to fail on its plants; the same again under an audit hook, which requires that every file they read is a judge file, on a freeze list, in a manifest or listed with its sha256 in `CHANGES-AFTER-IMPORT.md` (`tools/ci/read_audit.py`) |
| [MathKernel on Linux](.github/workflows/mathkernel-linux.yml) | every push and pull request, and by hand | the inventory and the CI judge; the floating-point state guard with GCC and clang on x86-64 and arm64; the floor32/ceil32 sweep over all 2^32 inputs on both, with no x87 or fused multiply-add instruction in its objects; the C step of `dxsqrt32`'s model check on both; the Coq image built from [`ci/mathkernel/Dockerfile`](ci/mathkernel/Dockerfile) and its toolchain compared with [`EXPECTED-TOOLCHAIN.txt`](ci/mathkernel/EXPECTED-TOOLCHAIN.txt); one gate job for each gated folder, with its feature rows and the owner's anchor; one verdict over all of them |
| [Drift from the originals](.github/workflows/drift.yml) | every push and pull request, weekly, and by hand | how `orlog/` and `verdandi/` differ from the repositories they were copied from; a report, not a verdict |
| [Long gate of sincos32c](.github/workflows/longgate-sincos32c.yml) | by hand, on main only | CRQ_CLEAR, the finite check behind `sincos32c`, in parts on hosted runners in CI's image, then assembled |

</details>

- **Custody.** The owner sets the sha256 of every freeze list, which holds its statement's sha256, as a repository
  variable (`MK_ANCHOR_<FOLDER>`, listed in [kernel/coq/ANCHORS.md](kernel/coq/ANCHORS.md)); of twenty-two folders
  they hold the statement's own sha256 as well. A gate is given the owner's value, never one read from the tree. The
  CI judge hashes the files that decide what CI says, with the
  inventory, and fails unless the digest equals the owner's `MK_ANCHOR_CI` (`tools/ci/judge_digest.py`), so a change
  to a check stays red until the owner has reviewed it and set a new value. Which checks to require before a merge,
  and what each setting closes, is in
  [docs/engineering/BRANCH-PROTECTION.md](docs/engineering/BRANCH-PROTECTION.md); those settings are the owner's.
- **Plants.** Every gate must refuse each deliberately wrong file of its folder (`plants/` beside the proofs), and
  every checker of `tools/ci` is tested on its own plants, so a check that stopped running would be seen. Which
  plants are refuted by a Coq theorem: [kernel/hardening/plants/PLANT-LABELS.md](kernel/hardening/plants/PLANT-LABELS.md).
- **Restricted Coq.** Feature rows 3 and 4 (`kernel/hardening/features/`) refuse, in every file of a freeze list, the
  Coq features the tier does not use, among them those behind Coq's published list of critical bugs.
- **Records.** [kernel/records/INDEX.md](kernel/records/INDEX.md) lists, by name and sha256, the gate runs of the
  eleven folders from `sincos32n` to `sincos32c`, red runs included and named as red, and the sweep records under
  `kernel/records/` (those of `rayline7/` are in its own README). Of the other gates
  [THEOREMS.md](THEOREMS.md) gives the count and says whether the console is in this tree.
- **Provenance.** [PROVENANCE.md](PROVENANCE.md) and the four manifests describe the import file by file;
  [CHANGES-AFTER-IMPORT.md](CHANGES-AFTER-IMPORT.md) lists every later change with its sha256 before and after and,
  where it has one, the owner's ruling it carries out.
- **Grades.** Every claim outside a proof section carries its grade: PROVEN, MEASURED, READ, REPORTED, ARGUED,
  DECLARED, DESIGNED or NOT MEASURED. [docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md) keeps five kinds of
  assurance apart (theorems about models, code against the model, the floating-point state at run time, where it was
  measured, product readiness), and [BOUNDARIES.md](BOUNDARIES.md) says
  where each proof stops.

## What is trusted

A theorem here means what its statement file says only if these hold. None of them is proved in this tree.

| Trusted | Why it matters | Where it is discussed |
|---|---|---|
| Coq 8.20.1's kernel, and `coqchk`, which every gate runs again over the compiled libraries | a bug in either could accept a false proof | the paper's section 5.5; Coq's list of critical bugs is being worked through |
| The four axioms of the flocq4 tier | each such theorem assumes them; the noaxiom tier assumes none | the Proved section above |
| Flocq 4.2.1's definitions | the first tier's statements are about Flocq's model of IEEE 754 | each statement file's header |
| That each statement says what is meant | a proof shows a statement follows, not that it is the right one | the owner's reading (Proved, above) |
| The generators, for generated files | a gate checks that each generated file is what its generator prints, not that the generator is right | [BOUNDARIES.md](BOUNDARIES.md) |
| Compilers, processors, GPU drivers and C's semantics | no theorem here is about a compiled program | [docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md) sections 2 and 3 |
| The images and the runners | the gates ran in a pinned container on one host and in CI's image on GitHub's runners | [ci/mathkernel/EXPECTED-TOOLCHAIN.txt](ci/mathkernel/EXPECTED-TOOLCHAIN.txt); [docs/engineering/MATHKERNEL-LINUX-CI.md](docs/engineering/MATHKERNEL-LINUX-CI.md) |

## Not done yet

- The law on 32-bit patterns for the turns kernel: stated, not frozen, not proved in this tree, and withheld from this tree until
  the reviewer's blind formalisation exists.
- No C, Rust or Python library of the kernel exists yet: the printers that would generate them from the proved
  shapes are designed, not built, but for one first printer of two functions' C text. FCLINK proves that Coq's
  printer, `kernel/coq/fclink/CPrint.v`, applied to the shapes of `floor32` and `ceil32` gives the text that
  `kernel/coq/fclink/KernelText.v` quotes from the sweep program `kernel/coq/fclink/sweep_fc2.c` (the gate checks that
  `KernelText.v` is what `kernel/coq/fclink/gen_kernel_text.py` prints from that program; that its strings are the
  lines' bytes is argued from the generator, [BOUNDARIES.md](BOUNDARIES.md) row B067); what that C text means is
  trusted, not proved, and the sweep program is a test, not a library.
- The exhaustive measurements of the turns kernel, and of the Direct3D kernels on a GPU, ran on one host only; the
  floor32/ceil32 sweep also runs in CI, on x86-64 and arm64. Every folder's gate has run on GitHub-hosted runners as
  well as on one host (the Linux CI:
  [docs/engineering/MATHKERNEL-LINUX-CI.md](docs/engineering/MATHKERNEL-LINUX-CI.md)); no second Coq release has run
  them, and no CI run on a push or a pull request checks CRQ_CLEAR: only the long gate does.
- What the kernel's older functions do not state, and other limits: [kernel/notes/LIMITATIONS.md](kernel/notes/LIMITATIONS.md).
  Where the noaxiom statements stop (`cubicsign`, `cubicclass`'s counts and `cubicacf` cover the primes up to 999
  only; `cubesum7` states that 7 divides x y z, not Fermat's theorem for cubes): [BOUNDARIES.md](BOUNDARIES.md)
  rows B124 to B137. Where `sincos32j`'s statement stops (it rests on CRQ_CLEAR, as `sincos32c`'s does, and reads
  crq through Flocq's encoding with rounding to nearest, ties to even): rows B138 to B140. Where `hypot32c`'s stops (it
  gives a binary64 value, and reads one class of NaN): rows B142 to B144.

## Checking it yourself

Each part's own brief gives its commands. For the kernel, [AGENTS.md](AGENTS.md) gives the harness and the feature
row; [PROVENANCE.md](PROVENANCE.md) gives the manifests to recompute.

The kernel's proofs need Coq 8.20.1, and the flocq4 tier Flocq 4.2.1; the toolchain CI holds its image to, package
by package, is [ci/mathkernel/EXPECTED-TOOLCHAIN.txt](ci/mathkernel/EXPECTED-TOOLCHAIN.txt). The checks of `tools/`
need Python 3 and its standard library only. From a clone's root, with no Coq:

```sh
python3 -B tools/check_manifests.py .
python3 -B tools/ci/inventory.py --root . --json inventory.json
python3 -B tools/ci/check_boundaries.py --root .
python3 -B tools/ci/tests/run_all.py
```

One folder's gate, in CI's image, given your own sha256 of the folder's freeze list (`FROZEN4.txt`, or `FROZEN5.txt`
in the noaxiom tier, with `gate/gate5.py`); the gate writes only the folder's `out4/` or `out5/` and `libcache/`:

```sh
docker build -f ci/mathkernel/Dockerfile -t skuldd-coq ci/mathkernel
sha256sum kernel/coq/cubesum7/FROZEN5.txt
docker run --rm --network none -e ANCHOR=<that sha256> -v "$PWD/kernel/coq:/work" -w /work skuldd-coq \
  python3 -B gate/gate5.py cubesum7 --recheck
```

The gate has held only if its verdict line reads `GATE5 HELD` (`GATE4 HELD` in the flocq4 tier) with every row
counted, and names the first 16 hex digits of your value as its anchor.

## Where things are

| Document | What it holds |
|---|---|
| [THEOREMS.md](THEOREMS.md) | every proved claim: statement names, closing theorems, gate counts, successors |
| [BOUNDARIES.md](BOUNDARIES.md) | where each proof stops, one row per stop |
| [kernel/notes/LIMITATIONS.md](kernel/notes/LIMITATIONS.md) | what the statements do not give |
| [docs/GUARANTEES-LEDGER.md](docs/GUARANTEES-LEDGER.md) | the guarantees, graded, five kinds kept apart |
| [docs/paper/SYSTEM-GUARANTEES.md](docs/paper/SYSTEM-GUARANTEES.md) | the working paper: why the three parts belong together, the design, the evaluation, prior art |
| [docs/engineering/](docs/engineering) | one conclusion per piece of work: `DXSQRT32.md` and `GPU-BIT-EXACTNESS.md` (Direct3D), `SINCOS32C.md`, `SQRT32CR.md`, `HYPOT32C.md`, `RAYLINE7.md`; the CI (`MATHKERNEL-LINUX-CI.md`) and the settings that make it binding (`BRANCH-PROTECTION.md`) |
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
| `demo/dxsqrt32/` | the Direct3D host runners |
| `demo/dxsincos32c/` | the DXIL gate of the turns kernel's shader |
| `ci/mathkernel/` | CI's image recipe and its expected toolchain |
| `tools/` | the import's assembler and manifest check; `tools/ci/`, CI's checks and their tests |
| `orlog/`, `verdandi/` | the other two parts, with their own briefs |
| `.github/workflows/` | the four workflows |

## Prior art

Evidence, not proof: each primitive's and each axiom's nearest prior work, as the linked documents set it out. No
row says or implies that anything here is new, and a search that found nothing does not show that nothing exists.

| Primitive or axiom | Nearest prior work | Where set out, and its grade |
|---|---|---|
| The four axioms of the flocq4 tier | Coq's standard library declares them; its classical real numbers rest on `sig_forall_dec` and `sig_not_dec`, so a development over Coq's reals inherits them | ARGUED from the axioms' names and modules |
| Flocq's model of IEEE 754 | Flocq (S. Boldo, G. Melquiond), on which the first tier is built | [the paper](docs/paper/SYSTEM-GUARANTEES.md), section 7 |
| Faithful and correct rounding of binary32 functions | CORE-MATH, RLIBM and LLVM's libc, by testing and analysis; Mathri, as-if and FloatLib (Lean 4) and rattle (its own proof assistant), by machine-checked proofs | the paper, section 7; [SINCOS32C.md](docs/engineering/SINCOS32C.md) |
| Correctly rounded sine and cosine of pi times x in binary32 (`sincos32j`) | CORE-MATH's binary32 `sinpif`, taken into the GNU C Library in 2025 (patch 13 of 15 of the series "Add c23 CORE-MATH binary32 implementation"), whose message says the code is correctly rounded in every rounding mode, and whose review (P. Zimmermann) confirms every binary32 input correctly rounded in every rounding mode on x86-64; `cospif` is patch 12 of the same series. `sincos32j`'s values are sin(2 pi v) and cos(2 pi v), sinpi and cospi at 2v | READ: patch 13's message and review on the library's patch tracker, 2026-12-18; patch 12 not read. `SINCOS32_CR_JOINED_OF_CLEAR` is a theorem about crq, for rounding to nearest with ties to even only, on the finite check CRQ_CLEAR; the GNU copy was not compared; crq's C prototype equals CORE-MATH's own `sinpif` and `cospif` at 2x at every finite input (MEASURED in the authors' workspace, [SINCOS32C.md](docs/engineering/SINCOS32C.md)) |
| A binary32 square root through binary64 (`sqrt32cr`) | S. A. Figueroa (1995); P. Roux (2014), whose proofs are part of Flocq | [SQRT32CR.md](docs/engineering/SQRT32CR.md) |
| A correctly rounded binary32 hypotenuse (`hypot32c`) | The method is known: LLVM's C library (T. Ly, 2022) and CORE-MATH (A. Sibidanov, 2022) compute their `hypotf` in the same way, a binary64 root and a correction at a rounding boundary (READ). Machine-checked proofs exist: Mathri and as-if (Lean 4), by nearly this method, and rattle (its own proof assistant), each for every pair, infinities and NaN included; FloatLib (Lean 4), for finite inputs in every IEEE format (READ; none run here). N. Brisebarre and others (2011) on when it can be rounded correctly (abstract); C. F. Borges (2019, 2020) corrects the root in the same precision (READ: the preprint) | [HYPOT32C.md](docs/engineering/HYPOT32C.md) |
| Printing C from Coq (`fclink`) | fiat-crypto, bedrock2, HACL* | the paper, section 7 |
| Bit-exact square roots on Direct3D GPUs (`dxsqrt32`) | one row per primitive and axiom | [DXSQRT32.md](docs/engineering/DXSQRT32.md), [GPU-BIT-EXACTNESS.md](docs/engineering/GPU-BIT-EXACTNESS.md) |
| The ray line over the field of seven elements (`rayline7`, `rayline7s`, `rayline7w`) | matroids over hyperfields and their foundations (M. Baker, N. Bowler, O. Lorscheid, T. Zhang) | [RAYLINE7.md](docs/engineering/RAYLINE7.md) |
| Cubic classes (`cubicsign`) | C. F. Gauss determined all the cyclotomic numbers of order 3 modulo a prime p with p mod 3 = 1 (as the survey of M. H. Ahmed and J. Tanti, "Jacobi sums and cyclotomic numbers: A survey report", arXiv:1906.09960, says in its introduction) | READ: that introduction, 2026-12-16; that 9 N00(p) = p - 8 + L is Gauss's form of one of them is the attribution of the landing's entry in `CHANGES-AFTER-IMPORT.md`, not read in the survey. `CUBICSIGN` checks it for the primes up to 999 by a computation, and proves no theorem for every prime |
| Cubes modulo 7 (`cubesum7`) | Sophie Germain's theorem on the first case of Fermat's equation, whose auxiliary prime q must have no two nonzero p-th powers differing by one modulo q; for p = 3 and q = 7 the nonzero cubes modulo 7 are 1 and -1, which gives that 7 divides x y z. Germain's theorem, with auxiliary primes, is formalised in Isabelle in the Archive of Formal Proofs (B. Ballenghien, entry Sophie_Germain, 2025), over its entry for Fermat's theorem for the exponents 3 and 4 | READ: the theorem's statement on its Wikipedia page and the entry's abstract, 2026-12-16; the step to p = 3, q = 7 ARGUED. `CUBESUM7` proves the modulo-7 fact on no axiom, for Coq's integers, and states nothing of Germain's theorem |
| Cyclotomic numbers of order 3 (`cubicclass`) | C. F. Gauss determined all the cyclotomic numbers of order 3 modulo a prime p with p mod 3 = 1 (as the survey of M. H. Ahmed and J. Tanti, arXiv:1906.09960, says in its introduction) | READ: that introduction, 2026-12-18; that they are in section VII of the Disquisitiones Arithmeticae is the attribution of the landing's entry in `CHANGES-AFTER-IMPORT.md`, not read there. `CUBICCLASS` proves the labels and the shift for every such prime and checks Gauss's counts for the primes up to 999 by a computation |
| A two-valued autocorrelation (`cubicacf`) | for a nontrivial multiplicative character chi of a finite field, the sum over x of chi(x) times the conjugate of chi(x + g) is -1, as D. Schipani and M. Elia, "Additive decompositions induced by multiplicative characters over finite fields" (arXiv:1107.1364), state and use for the cubic character, with chi(-1) = 1, citing it as known; the two terms where a label is 0 by convention turn -1 into 1 or -2 | READ: those two passages, 2026-12-18; that g must be nonzero, and the step to 1 and -2, ARGUED. `CUBICACF` checks the autocorrelation for the primes up to 999, over a formal cube root of unity, and proves no theorem for every prime |
| Custody: the owner, not the author, holds the hashes | not searched | the paper, section 7 |

## Citing

Cite this repository, Skuldd, by its URL and the full commit id you read. A claim is a statement
file at that commit; its sha256 is in its folder's freeze list.

## Reporting a problem

A statement that says something other than it should, a gate that accepts a file it should refuse, a record that does
not match its sha256, or a document that claims more than its check shows: open an issue on this repository, naming
the commit and the file.

## Contributing

Changes reach main through a pull request that the owner merges, and each lands with its entry in
[CHANGES-AFTER-IMPORT.md](CHANGES-AFTER-IMPORT.md). A statement file is never edited: an addition is a new statement
(THEOREMS.md, Successors). A frozen file's bytes never change: a correction is a dated note beside it.
[AGENTS.md](AGENTS.md) is the brief for a coding agent working in this tree.

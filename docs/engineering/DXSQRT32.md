<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# The Direct3D square-root kernels K1b and K2b: what is proved, what is measured, what is trusted

The conclusion of the DirectX work for its two kernels K1b and K2b, written by the assistant for Push B2 on 2026-12-01
(UTC) under the owner's rulings (adopted by their representation). It is read with `THEOREMS.md`, which lists what is
proved, and with the boundary map, `BOUNDARIES.md`, which says where this proof stops.
`docs/engineering/GPU-BIT-EXACTNESS.md` is the earlier engineering note on the same GPU work, and it says why a kernel
whose output bits only integer operations decide is outside Direct3D's floating-point latitude. The grades used below:
PROVEN (a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an inference), DECLARED (a
vendor's or an author's statement, not measured here), NOT_MEASURED.

## What is proved

The statement `dxsqrt32.DXSQRT32_Statement.DXSQRT32`, in `kernel/coq/dxsqrt32/DXSQRT32_Statement.v`, is proved by
`dxsqrt32.DXSQRT32_Closed.DXSQRT32_proved`, which `kernel/coq/dxsqrt32/Identity.v` types by the statement, in Coq
8.20.1 with Flocq 4.2.1, on exactly the four axioms of the `flocq4` tier (`THEOREMS.md`) (PROVEN; the gate's Print
Assumptions row). Read the statement file, not this summary of it. In short, it says of a Coq model of the two kernels
on 32-bit words, `kernel/coq/dxsqrt32/DXSQRT32_Kernel.v`:

- on every positive finite binary32 pattern that is not zero (0x00000001 to 0x7F7FFFFF), the model of K1b returns a
  finite pattern whose value equals Flocq's binary32 round-to-nearest-even of the exact square root of the input's
  value, and so does the model of K2b for every 32-bit word that stands for the device's own square root;
- for every pattern and every such word, K2b's output equals K1b's (`DX_INDEPENDENT`, a statement about integers
  only);
- what both return on every other pattern: +0, -0 and +infinity as they are, and 0x7FC00000 for every NaN,
  -infinity and every negative pattern that is not zero (`DX_POLICY_SPEC`).

Its status is in `README.md`, under Proved. A proof shows that the statement follows; it does not show that the
statement is the right one.

The other two kernels of the earlier GPU work, K1 and K2, are covered by no statement.

## What the proof does not reach, and what it trusts

The proof is about the Coq model, not about the core header `kernel/coq/dxsqrt32/dxsqrt32_core.h`, not about the
DXIL that DXC compiles from it, and not about a driver or a device. Each stop has its row in `BOUNDARIES.md`:

- B107: the model, not the header. Both files are printed by `kernel/coq/dxsqrt32/g1.py` from one description, and
  the gate compares each with that print, byte for byte (MEASURED at every gate run).
- B108: the generator's rendering table, whose conditions (in C an `int` no wider than 32 bits, every shift amount below
  32, the argument of `firstbithigh` not 0, HLSL's `select` evaluating both arms, both total) are read in `g1.py` and
  argued, not proved (ARGUED); the statement proves the ranges of the model's words that stand for the argument and the
  three input-dependent shift amounts on core inputs (PROVEN), and that they stand for them is read.
- B109: the device's own 32-bit square root is not modelled; K2b's output needs no property of it.
- B110: DXC, the driver's compiler and the device, trusted; what was measured of them is below.
- B111: IEEE 754's squareRoot outside the positive finite patterns is not stated; the kernels' own convention is.
- B112: Flocq's reading of binary32 (`Bits.b32_of_bits`, `Binary.B2R`, its rounding), trusted as by every user of
  Flocq; the format in the statement has no upper bound, and that the result is finite is stated for each positive
  finite input that is not zero.
- B113: the runs of its gate.
- Shared by every statement of the `flocq4` tier: Coq's kernel and checker, the four axioms, the builds of Coq and Flocq
  in the pinned image (the local runs' toolchain is recorded in `kernel/records/dxsqrt32/TOOLCHAIN.txt`, which no gate
  checks), and whether the statement says what its owner meant.

No exception flag is modelled, and nothing is stated about the order in which a compiler emits or a processor
executes the operations.

## What is measured, and on what

- **The gate.** The folder's gate (`kernel/coq/gate/gate4.py`) held (MEASURED; `THEOREMS.md` says when it ran on the
  authors' host and where its console is). It compiles the folder and `f32`, checks the closing theorem's type and its
  axioms, rechecks every library with coqchk, checks that the model and the header are what `g1.py` prints, and refuses
  its plants.
- **`DX_INDEPENDENT` uses no axiom.** In a proof run outside the gate, Print Assumptions of
  `dxsqrt32.DXSQRT32_Indep.dxi_independent` printed "Closed under the global context" (MEASURED, one run on one host;
  its console is in this tree and listed in `kernel/records/INDEX.md`). No gate row checks it.
- **The model against the header compiled as C.** `kernel/coq/dxsqrt32/modelcheck.c`, compiled with the header as C,
  prints 4,105 cases into `kernel/coq/dxsqrt32/DXSQRT32_ModelCheck.v`; at every gate run Coq checks that the model
  gives each stored case's values (`dx_mc_agree`). `kernel/coq/dxsqrt32/mc_ci.sh` prints that file again from the
  header and compares it byte for byte; the workflow `.github/workflows/mathkernel-linux.yml` runs it on every push and
  pull request (its job `dxmc`). It gave the stored file on one host, with clang 22.1.8 (2026-12-01) and gcc 14.2.0
  (MEASURED; consoles sha256 be4e4a911a727b01c76b5fa752b9945120e8807291ece9cd88dc227334b80b3b and
  e981fb648c1651ad2091c8136be221da3286803727bd77d9b607e118de97a6bd, not in this tree), and with GCC and clang on
  GitHub's x86-64 and arm64 runners (MEASURED; `docs/engineering/MATHKERNEL-LINUX-CI.md`). It is a sample, of C's
  expansion of the header and not of HLSL's.
- **Using these files yourself** (added on 2026-12-24; the files are frozen, so their comments stay as they are;
  MEASURED with gcc 14.2.0 under dash and with clang 22.1.8). `mc_ci.sh` runs `CC` inside a work folder of its own:
  give a name on PATH or a full path, since `CC=./mycc` is refused by the compile row. A relative folder whose name
  holds `=` needs `./` before it: awk takes `v=1/FROZEN4.txt` for an assignment and waits for its input. `modelcheck.c`
  compiles with any 64 characters for the two sha256 and refuses them when it runs (exit 2), not at the compile as its
  comment says. The header also leaves its macros FN, UNROLL, SEL, BRANCH, U32 and S1_STEP defined, which its comment
  does not name: a file with macros of these names gets the header's after the include, with a compiler warning.
- **The DXIL of the recorded runs.** DXC 1.8.2502.11 at -O0 compiles the two kernel shaders over the header to the
  very DXIL blobs that the recorded device runs used; `demo/dxsqrt32/BLOB-AND-STREAM-SHA256.txt` gives their sha256
  (MEASURED on one host with one DXC release, on 2026-11-29 and, on 2026-12-01, from a clean copy of exactly the files
  that shipped that day; consoles sha256 3eb99fdaed36613bffc1bc83684d7a90643fa9957eb59102aa2c9a37c3b373b9 and
  6c2aa77067874f6bf177ecf33f0a373f78a94f115282356ff16eba68de06aa0e, not in this tree). In the second run the pins made
  again equal the shipped pins, and the DXIL gate accepted K1b, K2b and a plant with pins of its own, and refused the
  control, a second plant and K2b at -Od. In those runs any refusal met a row that expects one; since 2026-12-24 such a
  row names the rule that must refuse. The gate's self-test tries four of its rules one by one. What a GPU driver
  compiles the DXIL into is covered by no hash (ARGUED).
- **Every input on one GPU and on WARP.** On 2026-11-18 (UTC), the earlier study's sources of K1b and K2b, compiled
  by DXC 1.8.2502.11 at -O0 into those two blobs, returned the reference's output stream (by its sha256) on all
  4,294,967,296 input patterns, on one GPU (its model is not named in this repository), and on WARP, a software
  rasterizer (MEASURED: exhaustive, one host, one driver, one DXC release). The reference is the output of a C program
  over `demo/dxsqrt32/ref.h` (`ref_freeze.c`, not in this tree; the runners compute each chunk again from `ref.h` and
  compare it with the list): on every positive finite pattern that is not zero, the frozen sqrt32 graph's binary64
  operation sequence (`kernel/coq/p32/Graphs.v`) run as C; on every other pattern, what `DX_POLICY_SPEC` states. Its
  chunk list, `demo/dxsqrt32/REFERENCE-sqrt32-chunks.txt`, was fixed before any GPU run, and an integer check of the
  nearest value held on all 2,139,095,039 positive finite inputs. The records of these runs name the device's driver
  and are not in this tree; `kernel/records/INDEX.md` lists them by sha256.
- **The demo.** `demo/dxsqrt32/` holds five shaders over the header (the two kernels, a control and two plants), two
  runners, the DXIL gate with its pins, the checks of the blobs and of the generator, the CPU twin, the reference's C
  text and hash list, and the blob and stream sha256; no binary and no run record. CI runs no step of it. A reader runs
  it on Windows on an x86-64 processor, in that folder, with the environment variable `DXC` set to `dxc.exe`
  1.8.2502.11: `python -B gate3.py check r1` checks the DXIL (`gate2.py` only holds its rules),
  `python -B blob_check4.py dx-blob1` compares the blobs, and `s1gpu3.c`, built as its header says, runs a blob on the
  device (no device run of this third version is recorded; the recorded runs used an earlier one). The runner prints the
  reader's own adapter, driver and OS build, and no line of the authors' runs ships.

## What it does not show

- No proof of a run. The device runs are a certificate of those runs on that device, driver and compiled shader:
  not a theorem, and not a guarantee for later runs. Other GPUs, drivers and DXC releases: NOT_MEASURED; the
  exhaustive check must run again for each.
- That the header, compiled by DXC or by a C compiler, means what the model means: argued from the rendering table and,
  for C only, sampled by the model check, not proved (rows B107 and B108).
- Anything about K1 and K2, about exception flags, or about the sign and payload of a NaN input, which the kernels do
  not keep (every NaN gives 0x7FC00000).
- That the statement is the right one. Who outside the authors has read it: `docs/GUARANTEES-LEDGER.md`, Outside
  reading.
- Faults and tampering: every result assumes hardware that executes its instructions as specified, in runs no one
  alters (row B083).

## Prior art

This section is evidence. It sits outside the proof sections and proves nothing. It has one row for each primitive
(an operation, a kernel, a definition, a generator, a check) and each axiom that the folder `kernel/coq/dxsqrt32`
carries, under one rule for definitions: one row per statement part or per group of one file's definitions that
serve one purpose, and each such row lists every name it covers. A separate
block holds three rows beyond those required. Each row gives what the primitive is, the nearest prior work that a
time-boxed search found, with its source, what differs here, and the grade of the comparison. A search that found
nothing is reported as such, with the queries tried, in the last part. Finding nothing is not evidence that nothing
exists. No row says or implies that anything here is new.

The kernels in one paragraph, for reading the rows (ARGUED; the theorems are the statement's). Every positive finite
binary32 input that is not zero has the value X * 4^k with X = P * 2^22 in [2^46, 2^48). There sqrt X lies in [2^23,
2^24 - 1/2), where the binary32 grid is the integers, so the result's significand is the integer nearest sqrt X; there
is no tie. K1b finds it with 32-bit integer operations only: a restoring square root, two radicand bits a step, gives
Y = floor(sqrt(4X)), and the result is (Y + 1) >> 1. K2b asks the device's own 32-bit square root for a proposal, clamps
it, and decides with an exact 64-bit integer residual whether Q - 1, Q or Q + 1 is the answer. Otherwise it runs K1b's
steps. The closing theorem `DXSQRT32_proved` proves, of the Coq model, that the output pattern's value equals Flocq's
binary32 round-to-nearest-even of the exact square root of the input's value on every positive finite pattern that is
not zero, for K2b with any 32-bit proposal word.

### How to read the grades

- **READ (summary)**: the comparison rests on an abstract, an index page, a manual page, a fetched page's summary
  or a search engine's summary of the source. The source's full text was not read. A summary can be wrong about the
  work it summarises.
- **READ (index)**: only a bibliographic record (a DOI registry, an open archive's record, a library index) was
  read. It supports the citation (authors, venue, year, pages), not what the work says.
- **READ (secondary)**: the claim about a source rests on another document that states what the source says.
- **READ (source)**: the passage itself was read in the work: a paper's own text, a program, proof or specification
  file, or its maker's page. Rows have it since 2026-12-24.
- **NOT_FOUND**: the queries listed found no prior work for the point named.
- **ARGUED**: the authors' inference, with no source behind it.
- **MEASURED**: a count or a text search made by the authors on the folder's own files, or a reading of a run's
  console, named by its sha256.

Every reading of a source is that of agents of the authors' model family: on 2026-11-29 through summaries of fetched
pages and search engines, and again on 2026-12-24, then mostly at the source itself. What a row says of proofs and
programs of others was read, not run. The "what it is" line of each row was read from the file it describes. "Nearest"
means the nearest work the search found, not the nearest work that exists. Each row names its sources; the authors'
list of the sources, with what each supports, is kept outside this tree.

### Index

<details>
<summary>Index of the rows: 32 required rows, then 3 rows beyond them</summary>

The Grade column gives each row's main grades; the row's own Grade line and text give the rest.

| ID | Primitive (file) | Nearest prior work found | Grade |
|---|---|---|---|
| S1 | Reading a pattern (`dx_val`, `dx_core`) | Flocq's Bits and Binary | READ (source) |
| S2 | The answer (`dx_answer`, `RN32`) | Flocq's FLT, Round_NE, `Bsqrt_correct`, `b32_sqrt` | READ (source) |
| S3 | Independence of the proposal (`DX_INDEPENDENT`) | FloatLib's binary64 root and `sqrtChecked`; CompCert's validated oracles | READ (source) |
| S4 | The claims about the kernels (`DX_A`) | Flocq's `Bsqrt`; whole square roots proved in ACL2, Coq and Lean 4, binary32 among them; HOL Light proofs of a processor library's | READ (source) |
| S5 | One answer pattern (`DX_ANSWER_UNIQUE`) | Flocq's `B2R_inj` and Bits round trip | READ (source) |
| S6 | Named steps and the defined subset (`DX_NORM3_PARTS`, `DX_CORE_IN_DEFINED_SUBSET`) | C and Direct3D shift rules; Frama-C's range assertions | READ (source) |
| S7 | The proposal's operand (`DX_CANON_EXACT`) | Direct3D's flush rule; an LLVM GPU backend's scaling | READ (source) |
| S8 | Which proposals are accepted (`dx_clampQ` and three statements) | Tuckerman's test; Kahan and Ng's draft; MPFR's window | READ (source), READ (summary) |
| S9 | Inputs outside the core (`DX_POLICY_SPEC`) | C's `sqrt` under IEC 60559; WebAssembly; RISC-V | READ (source) |
| K1 | The word operations (`DXSQRT32_Kernel.v`) | CompCert's `Integers`; WasmCert-Coq; C and Direct3D rules | READ (source) |
| K2 | Normalisation (`norm3`) | fdlibm's even scaling; `e_sqrtf.c`; as-if's `rn_normalize` | READ (source) |
| K3 | K1b's restoring root (`step`, `pairs_of`, `k1b_q`) | NVIDIA's `OmmSoftwareSqrt`; as-if's `rn_sqrt`; fdlibm; Hacker's Delight | READ (source), READ (summary) |
| K4 | Rounding by one extra bit (`(Y + 1) >> 1`) | `e_sqrtf.c`'s nearest branch; MPFR; morphiq-numerics; OEIS A000194; Flocq's location | READ (source), READ (summary), ARGUED |
| K5 | The proposal's pattern (`canon`) | Flocq's `join_bits`; SoftFloat's `packFloat32` | READ (source) |
| K6 | K2b's exact decision (`k2b_decide`) | FloatLib's `sqrtChecked`; Ink's `ink_f32_sqrt`; Kahan and Ng; an LLVM GPU backend; Monniaux and Pain | READ (source), READ (summary) |
| K7 | The two kernels (`is_core`, `policy`, `k2b_core`, `sqrt32_k1b`, `sqrt32_k2b`) | FloatLib; Ink; Ziv's strategy; GPU precision rules | READ (source), READ (index) |
| G1 | The core header (`dxsqrt32_core.h`) | AMD's `ffx_a.h`; Fiat Cryptography's printers; KaRaMeL | READ (source) |
| G2 | One description, two printers (`g1.py`) | Kairn's generator; Sollya's `implementpoly`; Sail; Lem; Cogent; Jasmin | READ (source), READ (summary) |
| D1 | The decoding copy (`DXSQRT32_Dec.v`) | Flocq's Bits; the tier's `bits32` | READ (source), MEASURED |
| P1 | Words and normalisation (`DXSQRT32_Words.v`, `DXSQRT32_Norm.v`) | The no-midpoint fact for sqrt, on paper (Markstein; Jeannerod et al.) and by machine (Harrison; Flocq) | READ (source), MEASURED |
| P2 | The root by induction (`DXSQRT32_Root.v`) | The same step and invariant in HOL (Harrison, 1996), Coq's `Pos.sqrtrem`, Why3 and Lean 4; GMP proofs | READ (source), READ (summary), READ (index), MEASURED |
| P3 | The decision as integers (`DXSQRT32_Decide.v`) | Ink's check in a shader, not proved; FloatLib's exact check of any guess; Monniaux and Pain; a Why3 GMP proof | READ (source) |
| P4 | Values and rounding (`DXSQRT32_Val.v`, `DXSQRT32_Round.v`) | Flocq's `Fsqrt_core_correct`, `inbetween_float_NE`, `Bsqrt_correct` | READ (source), MEASURED |
| P5 | Assembly (`DXSQRT32_Indep.v`, `DXSQRT32_Main.v`, `DXSQRT32_Closed.v`) | FloatLib's equality with and without the proposal; CompCert's validators; Newton-Raphson square-root proofs | READ (source), READ (index), MEASURED |
| C1 | The sampled model check (`modelcheck.c`, `DXSQRT32_ModelCheck.v`) | Real runs checked as theorems in Isabelle, HOL4, HOL Light and Coq (fvzlib); Coq's primitive-float test suite | READ (source), READ (index), MEASURED |
| C2 | The CI step (`mc_ci.sh`) | CompCert's tests; Reproducible Builds | READ (source), READ (summary) |
| C3 | The identity check (`Identity.v`) | Software Foundations' test files; Kairn's `Audit.v`; Proving for Fun; Lean's Comparator | READ (source) |
| C4 | The plants (`gate.json`, `plants/`) | Mutation testing; mCoq; the tests of Lean's checkers | READ (source), READ (index) |
| X1 | Axiom `Classical_Prop.classic` | Coq standard library | READ (source) |
| X2 | Axiom `FunctionalExtensionality.functional_extensionality_dep` | Coq standard library | READ (source) |
| X3 | Axiom `ClassicalDedekindReals.sig_forall_dec` | Coq standard library reals | READ (source) |
| X4 | Axiom `ClassicalDedekindReals.sig_not_dec` | Coq standard library reals | READ (source) |

Beyond the required rows:

| ID | Subject | Nearest prior work found | Grade |
|---|---|---|---|
| T1 | The virtual machine (`vm_compute` in two files; `lia`, `lra`) | Gregoire and Leroy 2002; Candle's `compute` | READ (source), MEASURED |
| E1 | The tie of the compiled DXIL to the recorded runs | as-if; lean-spv; TxVerify; DXIL validator hashing; DXC's hash stability tests; Reproducible Builds | READ (source) |
| E2 | Other GPU platforms' square roots | OpenCL and its conformance test; CUDA; Vulkan; WGSL; an exhaustive survey | READ (source), READ (summary) |

</details>

Not a row: the files of the demo, `demo/dxsqrt32/` (the shaders; the runners `s1gpu2.c` and `s1gpu3.c`; the gate
`gate3.py` over `gate2.py`, with its pins; `blob_check4.py`; `check_g1v3.py`, which checks the generator and the header;
the CPU twin `twin3.c`; `ref.h` and the hash lists), which are outside the folder; row E1 describes what the blob
comparison measured.

### The statement

<details>
<summary>S1 to S9: the definitions of DXSQRT32_Statement.v, in groups (nine rows)</summary>

The statement `DXSQRT32` is `DX_INDEPENDENT /\ DX_A /\ DX_EXTRA`: row S3's part, `DX_A`, which joins row S4's four
parts, and `DX_EXTRA`, which joins the parts of rows S5 to S9 in their order.

#### S1. Reading a pattern

- **What it is.** `dx_val p := @Binary.B2R 24 128 (Bits.b32_of_bits p)`, the real value of a 32-bit pattern (0 for
  a zero, an infinity or a NaN, as Flocq's `B2R` gives), and `dx_core b := 1 <= b <= 2139095039`: the positive
  finite patterns that are not zero, 0x00000001 to 0x7F7FFFFF.
- **Nearest prior work.** Flocq's `IEEE754.Bits` module: binary32 is `binary_float 24 128`, `b32_of_bits` is
  `binary_float_of_bits 23 8`, `split_bits` and `join_bits` take a pattern apart and put it together, and the
  round-trip theorems `binary_float_of_bits_of_binary_float` and `bits_of_binary_float_of_bits` relate the two.
  Flocq's `IEEE754.Binary`: `B2R` maps a finite datum to `F2R` of its significand and exponent and every other datum
  to 0. The library: S. Boldo, G. Melquiond, "Flocq: A Unified Library for Proving Floating-Point Algorithms in
  Coq", ARITH 2011, pp. 243-252. The bit level is described by S. Boldo, J.-H. Jourdan, X. Leroy, G. Melquiond,
  "Verified Compilation of Floating-Point Computations", J. Automated Reasoning 54(2):135-163, 2015: section 5.3
  gives the two conversions and says they are proved inverse. CompCert 3.15 reads a 32-bit word in the same way:
  its `Float32.of_bits` is `b32_of_bits` of the word (`lib/Floats.v`, line 1106).
- **What differs.** Nothing: Flocq's functions are used as they are. The trust that `b32_of_bits` is IEEE 754's
  binary32 decoding is the trust every user of Flocq carries; the statement's header names it (WHAT IT TRUSTS). The
  `Bits` file states no theorem against the standard's text. The names above were read in the files of Flocq
  4.2.1, which this tree uses.
- **Grade.** READ (source): Flocq 4.2.1, CompCert 3.15 and both papers.

#### S2. The answer

- **What it is.** `dx_answer b r := 0 < r < 2139095040 /\ dx_val r = RN32 (sqrt (dx_val b))`, where `RN32` is the
  notation of `kernel/coq/f32/F32_Statement.v`, `round radix2 (FLT_exp (-149) 24) ZnearestE`. So r is a positive finite
  pattern whose value equals Flocq's binary32 round-to-nearest-even of the exact square root of b's value, in the
  binary32 format with gradual underflow and no upper bound.
- **Nearest prior work.** Flocq's `Core.FLT` (`FLT_exp e = Z.max (e - prec) emin`, the format with gradual
  underflow) and `Core.Round_NE` (`ZnearestE`; `round_NE_pt` gives `Rnd_NE_pt` for every x under the hypothesis
  `Exists_NE`, with `Valid_exp`). `Core.FLT` declares the instance `exists_NE_FLT : (Z.even beta = false \/
  (1 < prec)%Z) -> Exists_NE beta FLT_exp`. Flocq's `Binary.Bsqrt` and `Bsqrt_correct`: `B2R (Bsqrt sqrt_nan m x) =
  round radix2 fexp (round_mode m) (sqrt (B2R x))`, with conjuncts on `is_finite` and the sign. `Binary.Bsqrt` goes
  through `BinarySingleNaN.Bsqrt`, whose positive finite case computes with `SFsqrt_core_binary` of Coq's
  `Floats.SpecFloat`; at 4.2.1 `Bsqrt_correct_aux` proves that case through `Calc.Sqrt.Fsqrt_core_correct`.
  `Calc.Sqrt.Fsqrt_core` is Flocq's generic-radix core: it shifts the significand to an even exponent, takes
  `Z.sqrtrem` and returns a location. So `Bits.b32_sqrt`, between `b32_of_bits` and `bits_of_b32`, is already a
  proved binary32 root from pattern to pattern: at ties to even it gives the kernels' answer for every input but a
  NaN, which it returns as it came (ARGUED).
- **What differs.** The right side is `Bsqrt_correct`'s right side at binary32 and ties to even (ARGUED from the
  two texts). The statement is not written through `Bsqrt`: what it is about is a model on 32-bit words. No file of
  the folder names `Bsqrt`, `Fsqrt`, `Z.sqrt`, `Z.sqrtrem` or `Pos.sqrtrem` (MEASURED: a text search of the folder's
  14 top-level `.v` files, the header, `g1.py`, `modelcheck.c` and `mc_ci.sh`; 0 matches). With no upper bound,
  overflow is not modelled. That the result is finite is the first conjunct, r below 0x7F800000. `Exists_NE` holds
  for binary32's `FLT_exp` by `exists_NE_FLT`, since prec = 24 > 1 (ARGUED).
- **Grade.** READ (source); ARGUED for the equality of the right sides, for `b32_sqrt` beside the kernels and for
  the instance's hypothesis at binary32; MEASURED for the text search.

#### S3. Independence of the proposal

- **What it is.** `DX_INDEPENDENT`: for every pattern b and every 32-bit word h, `sqrt32_k2b b h = sqrt32_k1b b`.
  It is about integers only: whatever word stands for the device's square root, the model of K2b returns the word
  K1b returns. Its proof, `dxi_independent` in `DXSQRT32_Indep.v`, rests on no axiom: in a proof run outside the
  gate, Print Assumptions printed "Closed under the global context" for it (MEASURED: that run's console is in
  this tree, listed in `kernel/records/INDEX.md`). An earlier run, on the same proofs before their header
  comments changed, printed the same; its console's answers (sha256
  f90af540889089c0ace21b4ce2915bc67e39133205c0c98b001614903906b2f0, not in this tree) read in the order of that
  run's Print Assumptions file (sha256 ccae360c83da0ab9fde9f89a5b49c4004b15bdcfceaa15a06d21961c28c87063), where
  `dxi_independent` is the 16th of 24. No gate row checks this theorem's axioms.
- **Nearest prior work.** FloatLib (Lean 4; R. J. George, W. Adkisson, A. Anandkumar, arXiv:2609.19352, 2026) has
  theorems of this shape, since 2026-10-23. Its binary64 square root takes a guess, keeps it only after an exact
  check, and otherwise runs a restoring loop of 53 steps on 64-bit words; `rootAndRemainderChecked_eq` says that the
  result equals the loop's on every input. Its `sqrtChecked` takes the processor's binary64 root as the guess for the
  root of a 64-bit integer, keeps it or a neighbour after an exact check, and otherwise runs an integer root;
  `sqrt_eq_sqrtChecked` says the same there. StarkWare's `sound_u64_sqrt` (Lean 4, 2024) proves a root from an
  untrusted hint right when its range checks hold. More widely, an untrusted oracle with a verified checker:
  J.-B. Tristan, X. Leroy, "Formal verification of translation validators: a case study on instruction scheduling
  optimizations", POPL 2008, pp. 17-27; S. Rideau, X. Leroy, "Validating register allocation and spilling", CC 2010,
  pp. 224-243; CompCert's `Allocation`, where a failed check is a compile-time error. A correction that assumes an
  error bound: L. M. Dutton, C. K. Anand, R. Enenkel, S. M. Mueller, "Inexactness and Correction of Floating-Point
  Reciprocal, Division and Square Root", arXiv:2404.00387, 2024.
- **What differs.** The setting, not the shape of the theorem: with the proposal or without it, the output is the
  same. FloatLib's equalities are for the guess that its program computes; its theorems on the check alone hold for
  any guess. Here the proposal is any 32-bit word, a variable of the theorem; the root is a binary32 one on 32-bit
  words; one decision gives the rounded result; and the text is a GPU kernel's. In CompCert the guarantee is
  soundness when the check passes. Here the failure branch computes the answer, so the function is total. The
  correction of Dutton et al. assumes a precision for the approximation; this one assumes none (row K6).
- **Grade.** READ (source) for the statements, definitions and checks named; ARGUED for the comparison; MEASURED for
  the assumptions (the console with the run's file).

#### S4. The claims about the kernels

- **What it is.** `DX_A`: `DX_K1B_CORRECT` (for every core b, K1b's output is an answer), `DX_K2B_DECIDE_SOUND`
  (when the decision accepts a word h, the pattern built from its result is an answer), `DX_K2B_ANY_PROPOSAL` (for
  every core b and every word h, K2b's output is an answer) and `DX_DECIDE_OK_BIT` (the decision's second component
  is 0 or 1 for all integers).
- **Nearest prior work.** Machine-checked proofs of square roots exist, by several routes.
  - Flocq's own `Bsqrt`, for every format and mode, rounds the root and remainder of Coq's `Z.sqrtrem`, an integer root
    by two binary digits a step (Flocq 4.2.1, `BinarySingleNaN.v` 2355, 2466 and 2477; Coq 8.20.1, `SpecFloat.v`
    344-358).
  - Integer roots on words: OpenSeCura's RISC-V unit (Coq on Flocq, github.com/OpenSeCura/Library, `fsqrt_flocq_ok`,
    2026-11-15), a restoring root on bit vectors equal to `Bsqrt` for every format it admits, binary32 included, every
    mode and the flags; FloatLib (Lean 4, arXiv:2609.19352, first release 2026-09-15), a restoring root on 64-bit words
    for binary64 and Newton's iteration on integers for binary32, each rounded by its exact remainder; as-if (Lean 4,
    github.com/phongndo/as-if, `sqrt_correct`, 2026-12-21), a hand-written model of a Vulkan shader's restoring root on
    32-bit words, for all 2^32 patterns.
  - Hardware and microcode. In ACL2: D. M. Russinoff, "A Mechanically Checked Proof of IEEE Compliance of the Floating
    Point Multiplication, Division and Square Root Algorithms of the AMD-K7 Processor", LMS J. Comput. Math. 1 (1998)
    148-200, and "A Mechanically Checked Proof of Correctness of the AMD K5 Floating Point Square Root Microcode",
    Formal Methods in System Design 14(1) (1999) 75-125: both in rational numbers, with the last step to the root by
    hand; and, by the same author, a proof of an Arm processor's root (ACL2's books, `projects/arm/fsqrt`, 2018), for
    half, single and double precision, every operand, four modes and the flags. By model checking and a theorem prover:
    the Pentium Pro's root at gate level, all precisions, modes and flags (J. O'Leary, X. Zhao, R. Gerth, C.-J. H.
    Seger, "Formally Verifying IEEE Compliance of Floating-Point Hardware", Intel Technology Journal, Q1 1999).
  - Software: J. Harrison, "Formal verification of square root algorithms", Formal Methods in System Design 22 (2003)
    143-153 (HOL Light; an Itanium algorithm that starts from a table seed, four modes and the flags); A. W. Appel, Y.
    Bertot, "C floating-point proofs layered with VST and Flocq", J. Formalized Reasoning 13(1) (2020) 1-16 (a binary32
    Newton root in C that starts from x or 1: relative error at most 3 * 2^-23 for 2^-122 <= x < 2^125).
  - Shader code of the same shapes, with no machine-checked proof: NVIDIA's `OmmSoftwareSqrt` for K1b (HLSL; row K3),
    and Ink's `ink_f32_sqrt` for K2b (WebGPU; row K6).
- **What differs.** The setting, not the method or the result. The subject is two kernels for Direct3D compute shaders,
  modelled in Coq on 32-bit words only. The claim is equality of values with Flocq's binary32 round-to-nearest-even of
  the exact square root on every positive finite pattern, for K2b with every proposal word. Harrison's proof needs its
  seed's error bound; K2b needs none, and neither does FloatLib's check of a processor's root (S3, P3).
- **Grade.** READ (source): statements, definitions and shader texts, at commits 4830d52d (OpenSeCura), ec009395 and
  fdbbf094 (FloatLib), ef2c504e (as-if), 9a31d62d (ACL2), caede6c0 (NVIDIA) and a3588978 (Ink). The K5 paper was read
  in its author's manuscript of 1997.

#### S5. One answer pattern

- **What it is.** `DX_ANSWER_UNIQUE`: on a core b, at most one pattern is an answer. With `DX_K1B_CORRECT` there is
  exactly one, so "is an answer" becomes an equality of patterns.
- **Nearest prior work.** Flocq's `Binary.B2R_inj`: two finite data that are not zero and have one value are equal;
  with `bits_of_binary_float_of_bits` (S1) such a value has one pattern. HOL4 proves the like (`float_to_real_eq`).
  Flocq's `round` is a function, so the rounded value is unique.
- **What differs.** Little: the uniqueness of the pattern is proved directly on the positive finite patterns
  (`dxv_inj` and `dxv_unique` in `DXSQRT32_Val.v`), so that the answer can be compared bit for bit with a measured
  output stream.
- **Grade.** READ (source).

#### S6. Named steps and the defined subset

- **What it is.** Five words named after `norm3`'s steps (`dx_n3_ex`, `dx_n3_nz`, `dx_n3_m0`, `dx_n3_z`,
  `dx_n3_Eb`). `DX_NORM3_PARTS`: for every integer b, `norm3 b` is the pair built from them.
  `DX_CORE_IN_DEFINED_SUBSET`: on a core input the argument of `fbh` is not 0, `dx_n3_z b` is in [0, 31], and
  the two other shift amounts that depend on the input are 1 or 2. That these words stand for the argument and the
  amounts in the kernels' text is read by comparing the texts, not stated (the statement's header says so).
- **Nearest prior work.** C's rule for shifts: "The behavior is undefined if rhs is negative or is greater or equal
  the number of bits in the promoted lhs" (cppreference, "Arithmetic operators"). Direct3D's shader-assembly `ishl`
  shifts "by an unsigned integer bit count provided by the LSB 5 bits (0-31 range)" (Microsoft, "ishl (sm4 -
  asm)"). CompCert's `Integers` library defines `shl` without reducing the amount, so an amount at or above the word
  size gives 0 (row K1); its C semantics gives such a shift no result (`cfrontend/Cop.v`, `sem_shift`). Frama-C's RTE
  plug-in writes, for the shifts in a C program, the assertion that the amount is in range.
- **What differs.** The statement names the words that stand for the shift amounts and the `fbh` argument that depend
  on the input, and proves their ranges on the core, where C and HLSL agree (ARGUED for the correspondence). Off that
  subset the model follows Direct3D, not C: the amount is taken modulo 32, and `fbh 0` is 2^32 - 1, the value
  Microsoft's page on `firstbithigh` gives when no bit is found. The other amounts are not stated: eighteen are numbers
  written in the text, and the loop's 2 i - 24 runs over [0, 22].
- **Grade.** READ (source); ARGUED for the comparison.

#### S7. The proposal's operand

- **What it is.** `DX_CANON_EXACT`: on a core input, the value of the pattern `canon P` is exactly P * 2^22. That
  pattern is the one whose square root the device is asked for.
- **Nearest prior work.** Direct3D 11's floating-point rules flush denormals to sign-preserved zero on input and
  output of floating-point operations (Microsoft, "Floating-point rules (Direct3D 11)"). DXIL lets a shader ask for
  `any`, `preserve` or `ftz` (DXC, `docs/DXIL.rst`, attribute `fp32-denorm-mode`). Vulkan lets denormal inputs of a
  shader be flushed by default (Vulkan specification 1.4.372, "Vulkan Environment for SPIR-V"). An LLVM GPU backend
  scales inputs below 2^-96 by 2^32 before the square root and the result by 2^-16 (M. Arsenault, LLVM review D158129,
  "AMDGPU: Correctly lower llvm.sqrt.f32", 2023; the same in LLVM 23.1.8).
- **What differs.** The operand handed to the device is a normal number in [2^46, 2^48), and its value is
  proved. So a device's flush of subnormal inputs cannot reach the proposal (ARGUED: the statement says nothing of
  the device). Correctness does not depend on that, since K2b's output is K1b's for every proposal word (S3).
- **Grade.** READ (source); ARGUED.

#### S8. Which proposals are accepted

- **What it is.** `dx_clampQ h`: the proposal's pattern less 0x4A800000, modulo 2^32, clamped into
  [2^23, 2^24 - 1]. `DX_K2B_DECIDE_ACCEPTS`: the decision accepts h exactly when the clamped Q is within one step of
  the answer's significand. `DX_K2B_DECIDE_ACCEPTS_IN_WINDOW` says the same for the raw proposals 0x4B000000 to
  0x4B7FFFFF, where the clamp changes nothing. `DX_K2B_CLAMP_DISCLOSED` gives two computed acceptances: h = 0 at
  b = 0x007FFFFF, and h = 0x4A800000 at b = 0x3F800000. Both proposals are far from the answer and are accepted
  because of the clamp (arithmetic on these numbers; not stated, as the statement's header says).
- **Nearest prior work.** Tuckerman's rounding test: a guess g to sqrt(x) is rounded to nearest if and only if g(g - mu)
  < x <= g(g + mu), mu one ulp. It is Bryant Tuckerman's, of IBM: E. E. McDonnell, "A Perfect Square Root Routine", APL
  Quote Quad 16(4) (APL86), 1986, credits Tuckerman, states it without a proof, and names the IBM manual that has it
  (SH20-2230, 1984). P. Markstein and A. H. Karp's US Patent 5,671,170 (1997) states it too and cites P. W. Markstein,
  "Computation of elementary functions on the IBM RISC System/6000 processor", IBM J. Res. Develop. 34(1) (1990)
  111-119. W. Kahan and K. C. Ng's draft of May 1986, printed in fdlibm's `e_sqrt.c`, uses the two comparisons to choose
  among a guess and its two neighbours, as the decision here does. GNU MPFR's `mpfr_sqrt1` takes a window from its own
  approximation ("the exact square root is in [r0, r0 + 7]") and corrects upwards.
- **What differs.** Here the accepted set is a theorem for every 32-bit word h. At mu = 1 Tuckerman's inequality is
  the window -Q < R <= Q (R = X - Q^2) in which the decision returns Q (ARGUED: a one-line rearrangement). The
  decision also accepts the two neighbouring windows, so it accepts when -3Q + 3 <= R <= 3Q + 2 and then returns
  Q - 1, Q or Q + 1 (row K6). The clamp's effect on far proposals is disclosed by two computed cases instead of being
  hidden in the proof.
- **Grade.** READ (source) for fdlibm and for MPFR 4.2.2; READ (summary), through a fetch tool, for McDonnell's page
  and the patent's; READ (index) for Markstein 1990, whose text was not reached; ARGUED for the rearrangement and for
  the distance of the two disclosed proposals.

#### S9. Inputs outside the core

- **What it is.** `DX_POLICY_SPEC`: on every pattern outside the core, and for every integer h, both kernels return
  the input itself for +0, -0 and +infinity, and 0x7FC00000 for every other pattern: every NaN, -infinity and every
  negative pattern that is not zero.
- **Nearest prior work.** C's `sqrt` when the implementation supports IEC 60559: "If the argument is +inf or +-0,
  it is returned, unmodified" (cppreference, `sqrt`; its infinity and plus-minus signs transliterated here); below
  -0 it raises `FE_INVALID` and returns NaN; a NaN gives NaN (C23, F.10 and F.10.4.10). WebAssembly's `fsqrt` returns
  a zero as it is and +infinity as +infinity, and for a negative input the canonical NaN with either sign. In its
  deterministic profile "only positive canonical NaN outputs are produced", and the canonical payload has its most
  significant bit set and every other bit clear (WebAssembly core specification, "Numerics" and "Values"). There its
  `f32.sqrt` is the kernels' function on every pattern; so is RISC-V's `fsqrt.s` at ties to even, where a NaN result
  is always 0x7fc00000 (both ARGUED). WasmCert-Coq (`fsqrt`), HOL4 (`float_sqrt`) and ACL2 (`arm-sqrt-spec`) state
  such rules inside a prover.
- **What differs.** The zero and infinity cases are the same. For a NaN input the kernels keep neither its sign nor
  its payload, and no exception flag is modelled. 0x7FC00000 is the positive binary32 NaN with that canonical payload
  (RISC-V's manual prints the pattern; the WebAssembly page does not). IEEE 754's own text was not read: it
  is sold.
- **Grade.** READ (source); ARGUED for the comparison on every pattern.

</details>

### The model and its kernels

<details>
<summary>K1 to K7 (row names, not the kernels K1 and K2): the definitions of DXSQRT32_Kernel.v (seven rows)</summary>

#### K1. The word operations

- **What it is.** `W` (2^32), `u32`, `add`, `sub`, `mul`, `shl`, `shr`, `band`, `bor`, `ltu`, `geu`, `eqw`, `sel`
  and `fbh` on Coq's integers `Z`. The results of `u32`, `add`, `sub`, `mul` and `shl` are reduced modulo 2^32, a
  shift amount is taken modulo 32, `fbh v` is `Z.log2 v` and 2^32 - 1 at 0, and the comparisons give the word 1 or
  0. They are defined on every integer.
- **Nearest prior work.** CompCert's `lib/Integers.v` (version 3.18): machine integers modulo 2^N, a record of a `Z`
  value and a proof that it lies in range. `add`, `sub` and `mul` are wrapped by `repr`, and `shl` is `repr (Z.shiftl
  (unsigned x) (unsigned y))` with the amount not reduced. WasmCert-Coq (`theories/numerics.v`) puts WebAssembly's
  32-bit operations on these integers; its `ishl` and `ishr_u` take the amount modulo 32, as here, and so do the shifts
  of Lean 4's `UInt32`. The C and Direct3D shift rules of row S6.
- **What differs.** Plain functions on `Z` with no record type and no proof field. They compute with `vm_compute` and
  are opened by `lia`. The shift amount is taken modulo 32 (the choice of Direct3D and of WebAssembly, not CompCert's
  or C's). `fbh 0` is 2^32 - 1, which HLSL's `firstbithigh` returns when no bit is set (Microsoft's page for it; DXC's
  `DXIL.rst`, "FirstbitHi"). The C shim is undefined there.
- **Grade.** READ (source); ARGUED.

#### K2. Normalisation

- **What it is.** `norm3 b`: the exponent field ex, the fraction fr, nz (ex not 0), m0 = fr | (nz << 23),
  z = 23 - fbh m0, M = m0 << z, Eb = ex + 151 - nz - z, par = Eb & 1. It returns
  (P, E) = (M << (2 - par), (Eb >> 1) - 13 + par); on a core input P is in [2^24, 2^26) and m0 2^(max(ex, 1) + 126) = P
  2^(2E) (`dxn_core` in `DXSQRT32_Norm.v`, a statement about integers). The value of b is P 2^22 4^(E - 149) by
  `dxm_val_core` in `DXSQRT32_Main.v`, through `dxv_core_val` in `DXSQRT32_Val.v`.
- **Nearest prior work.** fdlibm's `e_sqrt.c` scales the input by an even power of two into [1, 4) (Sun
  Microsystems, 1993, version 1.3 95/01/18). Its float version `e_sqrtf.c`, as shipped in musl v0.8.0, doubles the
  mantissa when the exponent is odd and then shifts once.
- **What differs.** The parity move is the same, on 32-bit integers in both. `e_sqrtf.c` shifts a subnormal one bit at
  a time in a loop; here `firstbithigh` gives the whole shift, as `FindUMsb` does in as-if's `rn_normalize` (SPIR-V,
  2026-12-21, with a proof of its Lean model; row K3). The integer identity between the input's fields and (P, E) is
  proved (`dxn_core`), and the identity between the input's value and (P, E) is proved from it (`dxm_val_core`).
- **Grade.** READ (source); ARGUED.

#### K3. K1b's restoring root

- **What it is.** `step`: rem1 = (rem << 2) | pair, t = (Y << 2) | 1, ge = (rem1 >= t), Y' = (Y << 1) | ge,
  rem' = rem1 - (t & (0 - ge)). This is a restoring step with the comparison turned into a mask, so the step has
  no branch. `pairs_of P`: the 12 bit pairs of P's low 24 bits, then 12 zero pairs. `k1b_q P` folds `step` over
  them from (1, (P >> 24) - 1), the top pair already taken, and returns (Y + 1) >> 1. `k1b_core` adds E << 23.
- **Nearest prior work.**
  - NVIDIA's Opacity Micro-Map SDK (NVIDIA-RTX/OMM, 1.12.0, 2026-10-20), `OmmSoftwareSqrt`: one text for HLSL and C++,
    the same restoring step, 24 times, on 32-bit integers, for every input, with 0x7FC00000 for NaN and for negative
    inputs as here. It rounds up when the remainder exceeds the root. The argument is in its comments; a unit test has
    19 inputs. It follows Y. Li, W. Chu, "Parallel-Array Implementations of a Non-Restoring Square Root Algorithm",
    ICCD 1997, pp. 690-695, section 2.1.
  - as-if (phongndo/as-if), `rn_sqrt` in `kernels/vulkan/rn32.spvinc` (2026-12-21): the same in SPIR-V, with no branch
    in the step. Its Lean 4 model is proved right on every 32-bit pattern, and the shader gave a CPU's results on all
    of them on one AMD GPU. Older machine-checked roots of this kind are in rows S4 and P2.
  - fdlibm's `e_sqrt.c` and its float version `e_sqrtf.c` (float conversion by Ian Lance Taylor, Cygnus Support; musl
    v0.8.0): bit by bit with integer arithmetic and a moving bit, 25 passes in the float version, one extra rounding
    bit and the remainder.
  - H. S. Warren, Jr., Hacker's Delight, section 11-1 "Integer Square Root": the floor root of a 32-bit integer. The
    book's program `isqrt.c` has the loop with a branch (`isqrt4`) and with the comparison turned into a mask
    (`isqrt5`).
  - The textbook digit-by-digit root in base 2 (Wikipedia, "Integer square root" and "Square root algorithms", which
    cite M. Guy, "Fast integer square root by Mr. Woo's abacus algorithm", 1985). For hardware, with redundant digits
    and higher radix: M. D. Ercegovac, T. Lang, Digital Arithmetic, chapter 6 "Square Root by Digit Recurrence".
  - By another integer method on a GPU: `__fsqrt_rn` of NVIDIA's CUDA toolkit 2.2 (2009), a table, two Newton steps and
    an exact remainder.
- **What differs.** Not the method. K1b keeps one more root bit, so it needs no remainder test (row K4). Its step has
  no branch, as in `isqrt5` and `rn_sqrt`. It is a fixed fold of 24 steps over an explicit list, on 32-bit words
  throughout, and is proved in Coq. fdlibm's routines test the rounding mode with floating-point operations and raise
  inexact; K1b does neither.
- **Grade.** READ (source) for the programs, the Lean statements, and Li and Chu; Hacker's Delight's program and the
  CUDA header in public copies. READ (summary) for Wikipedia, and for Ercegovac and Lang a table of contents only; READ
  (secondary) for Guy 1985.

#### K4. Rounding by one extra bit

- **What it is.** The last line of `k1b_q`: `shr (add Y 1) 1`, with Y = floor(sqrt(4X)) carrying one bit beyond the
  24-bit significand.
- **Nearest prior work.**
  - `e_sqrtf.c`'s nearest branch: if the remainder is not 0 and the mode is to nearest, q += (q & 1), then the result
    is q >> 1.
  - GNU MPFR's `mpfr_sqrt1` rounds an inexact root to nearest from the one bit below the result, since a tie cannot
    occur.
  - morphiq-numerics (MorphIQ-Labs, 2026-10-06), a binary64 root in Rust with one extra root bit; a comment gives the
    parity reason why there is no tie. A Coq transcription of it is proved equal to Flocq's `b64_sqrt`.
  - OEIS A000194, "n appears 2n times, for n >= 1; also nearest integer to square root of n": its program lines
    give a(n) = (sqrtint(4*n) + 1)\2 (PARI; C. R. Greathouse IV, Jun 08 2020) and a(n) = ceil(sqrtint(4*n) / 2)
    (PARI; M. Somos, Feb 11 2004). That is round(sqrt n) = (floor(sqrt(4n)) + 1) >> 1, stated as a program, with no
    proof on the page.
  - Flocq's `Fsqrt_core` takes the location from the remainder r (exact when r = 0, otherwise below or above as
    r <= q or not).
- **What differs.** In round to nearest, `e_sqrtf.c`'s float path computes the same function as (q + 1) >> 1. With a
  remainder that is not 0, q += q & 1 followed by >> 1 equals (q + 1) >> 1; with a zero remainder q is even, so q >> 1
  = (q + 1) >> 1 (ARGUED, not checked by a run). So K1b's rounding is that branch with the remainder test and the mode
  test removed. The remainder test can go because there is no tie (row P1), as in MPFR. The identity itself is OEIS
  A000194's program line; here the rounding is proved, for the radicands K1b meets, as part of `dxr_k1b` (row P2;
  ARGUED that the lemma covers the identity on that range).
- **Grade.** READ (source) for the programs and Flocq's `Fsqrt_core`; READ (summary), through a fetch tool, for OEIS
  A000194; ARGUED for the equivalence and for the lemma's reach.

#### K5. The proposal's pattern

- **What it is.** `canon P = (P >> (1 + hi)) + ((172 + hi) << 23)` with hi = P >> 25: the binary32 pattern of
  P * 2^22, for the P that `norm3` gives (even, and a multiple of 4 from 2^25 on). Its value is the theorem
  `DX_CANON_EXACT` (S7).
- **Nearest prior work.** Flocq's `join_bits`, which packs sign, fraction and exponent (S1). J. Hauser's Berkeley
  SoftFloat adds the fields in the same way; the comment of release 2's `packFloat32` says that a significand which
  keeps its leading bit needs an exponent one less, as in `canon`.
- **What differs.** A two-term integer formula valid on this range only, whose value is proved, so the device is
  asked about an exact normal number.
- **Grade.** READ (source); ARGUED.

#### K6. K2b's exact decision

- **What it is.** `k2b_decide P h`. Q is h - 0x4A800000 modulo 2^32, clamped into [2^23, 2^24 - 1]. Q^2 is built
  as two 32-bit words from Q's 16-bit halves (q1 below 2^8) with a carry, and X = P 2^22 is split into two words.
  R = X - Q^2 is taken modulo 2^64 with a borrow, and U = R + 3Q - 3 modulo 2^64. The proposal is accepted (ok = 1)
  exactly when the high word of U is 0 and its low word is below 6Q, that is when -3Q + 3 <= R <= 3Q + 2. The result
  is Q - [U < 2Q - 2] + [U >= 4Q - 2]: Q - 1 when R <= -Q, Q when -Q < R <= Q, and Q + 1 when R > Q, each time the
  integer nearest sqrt X (`DXSQRT32_Decide.v`, its header and `dxc_near_m1`, `dxc_near_0`, `dxc_near_p1`).
- **Nearest prior work.** The first two assume nothing of the guess and have an exact way out. The others need a guess
  that is close. FloatLib's work, and Monniaux and Pain's on division, come with a machine-checked proof.
  - FloatLib's `sqrtChecked` (row S3): on a processor, for the floor root of a 64-bit integer, in Lean 4.
  - Ink's `ink_f32_sqrt` (siliconjungle/ink-lowering-gpu, `src/f32.wgsl`, in this form since 2026-11-27): in WGSL, the
    device's binary32 root or a neighbour is taken when an exact comparison with the two midpoints, in 64-bit integers
    made of 32-bit words, allows it. Otherwise an integer bisection runs.
  - gpu-bitexact's `softSqrtFast` (Slang, 2026-11-30): the device's root, one correction by an exact 32-bit integer
    remainder, else an integer root. It sees a wrong estimate up to about 256 ulp. It equals a CPU's root on all 2^32
    inputs on four GPUs.
  - Kahan and Ng (1986, row S8): Tuckerman's comparisons as a correction by one step; they say that it can be done in
    fixed point.
  - `__fsqrt_rn` in the headers of NVIDIA's CUDA toolkits 3.2, 4.0 and 6.5, for the first devices (compute capability
    1.x): from the device's reciprocal root, one Newton step in integers, then the exact remainder picks s or s + 1.
  - Monero's `variant2_int_sqrt.h` (2018): a binary64 root moved by -1, 0 or 1 by exact 64-bit integer comparisons,
    worked out in its comments.
  - musl's `sqrtf` (1.2.5): a table seed, two Goldschmidt iterations in 32-bit fixed point, then an exact integer
    residual d0 = (m << 16) - s*s that picks s or s + 1.
  - GNU MPFR's `mpfr_sqrt1`: an approximate integer root r0 and, when its low bits leave the rounding open, a loop on
    the exact remainder until 0 <= remainder <= 2 r0.
  - An LLVM GPU backend (row S7; `lowerFSQRTF32`, LLVM 23.1.8): the hardware square root, its neighbours by -1 and +1
    on the integer bit pattern, and two FMA residuals that choose among them. This is the default. Where denormal
    inputs are flushed or cannot occur it refines a hardware reciprocal root with FMAs; with approximate functions
    allowed it emits the raw instruction, whose code comment reads "Instruction is 1ulp but ignores denormals."
  - Two shader programs that correct the device's estimate by one step with an FMA residual: `in_sqrt_pos`
    (phantoslayer21/wronggpu, HLSL on Direct3D 12, 2026-11-13), checked on a GPU on all positive normal inputs, and
    `sqrt_exact` (V-Sekai-fire/contract-ggml-rd-guest, Slang, 2026-10-31), checked on all inputs in a C copy on a CPU.
  - N. Juffa, "Performance tweak for single-precision square root" (a vendor's developer forum, 25 Mar 2021): a
    hardware reciprocal-square-root estimate, one FMA residual and one FMA correction, a fast path for arguments in
    [2^-102, 2^128) and a slow path for the rest. The post calls the result correctly rounded for non-exceptional cases
    and reports "an exhaustive test with both `ftz=true` and `ftz=false`": a measurement, not a proof.
  - D. Monniaux, A. Pain, "Formally verified 32- and 64-bit integer division using double-precision floating-point
    arithmetic", ARITH 2022, pp. 128-132 (arXiv:2207.08420). A floating-point reciprocal gives a quotient, an integer
    remainder corrects it, and the proof is in Coq on Flocq, "without introducing any new axiom". It assumes a
    correctly rounded single-precision reciprocal.
- **What differs.** From Ink: a proof, in Coq, that the output is K1b's for every proposal word. From FloatLib: a GPU
  kernel on 32-bit words, and a decision that rounds to nearest at once. From the others: here nothing is assumed of
  the proposal. Any 32-bit word is clamped, a NaN, a negative value and an out-of-range word included, and a proposal
  more than one step away runs K1b's steps. There is no refinement step and no FMA: the residual is a 64-bit integer
  built from 32-bit operations, as in Ink. Juffa's evidence is an exhaustive measurement of one sequence on one
  vendor's devices, as the earlier study's device evidence for K1b and K2b is a measurement (row E1); what is proved
  here is the Coq model's output for every proposal word, and nothing about a device. Monniaux and Pain's correction is
  proved under the approximation's error bound and corrects in one direction.
- **Grade.** READ (source) for the programs and for Monniaux and Pain, the CUDA headers in public copies; READ
  (summary), through a fetch tool, for Juffa's post; ARGUED for the comparisons.

#### K7. The two kernels

- **What it is.** `is_core b = ltu (sub b 1) 0x7F7FFFFF` and `policy` (the output off the core). `k2b_core`
  decides on the proposal and, when it is not accepted, uses K1b's root. `sqrt32_k1b` and `sqrt32_k2b` choose
  between the core and the policy. In the header, the proposal is `S1_HINT(s1_canon(P))`, the device's square root
  of the pattern `canon P` in HLSL.
- **Nearest prior work.**
  - The same two paths for a square root: FloatLib's `sqrtChecked` and Ink's `ink_f32_sqrt` (row K6).
  - Ziv's strategy: a simple test decides whether an approximation suffices, and otherwise the value is recomputed
    more accurately (A. Ziv, "Fast evaluation of elementary mathematical functions with correctly rounded last bit",
    ACM TOMS 17(3):410-423, September 1991; F. de Dinechin, C. Lauter, J.-M. Muller, S. Torres, "On Ziv's rounding
    test", ACM TOMS 39(4), 2013). R. P. Brent, P. Zimmermann, Modern Computer Arithmetic, version 0.5.1, section
    3.1.10, names computing the exact value as one way to go on. K2b does that.
  - Why the device's own square root can only be a proposal. Microsoft's "Floating-point rules (Direct3D 11)" gives
    sqrt a tolerance of 1 ULP; its 0.5 ULP requirement "applies only to addition, subtraction, and multiplication".
    The shader-assembly `sqrt`, the Direct3D 11.3 functional specification (sections 3.1.3.2 and 22.10.21) and DXIL's
    own entry for `Sqrt` (DXC, `docs/DXIL.rst`) say 1 ulp too.
- **What differs.** Ziv's test is a floating-point inequality that needs an error bound, and its usual fallback
  recomputes at higher precision. K2b's test is an exact integer comparison that needs no bound, and its fallback is an
  exact integer root, so both paths give the same pattern (S3). On a device that keeps the 1 ULP tolerance the fast
  path would always accept (ARGUED from the rule; that is a rule, not a measurement).
- **Grade.** READ (source) for the Direct3D and DXIL texts, Brent and Zimmermann, and the programs; READ (index) for
  Ziv 1991; READ (summary) for de Dinechin et al. 2013 (its abstract); ARGUED.

</details>

### The header and its generator

<details>
<summary>G1 and G2: dxsqrt32_core.h and g1.py (two rows)</summary>

#### G1. The core header

- **What it is.** `dxsqrt32_core.h`: one text compiled as HLSL 2021 by DXC (`-HV 2021`) and as C99 or later by GCC
  or Clang (the C branch uses `__builtin_clz`). All arithmetic is on unsigned 32-bit integers, truth values aside:
  no signed arithmetic, no division, no remainder. The including file defines `S1_HINT(p)`. In HLSL it is
  `asuint(sqrt(asfloat(p)))`, K2b's one floating-point operation; K1b has none. Its macro blocks give `SEL` as HLSL's
  `select` and as C's `?:`. In HLSL 2021 a scalar `?:` short-circuits and `select` does not (Microsoft, "HLSL 2021
  Migration Guide", 2023). Its comment says what is stated, and of what: the statement is about the Coq model, not this
  text.
- **Nearest prior work.** One header for shaders and C: AMD's `ffx_a.h` (FidelityFX, 2021) has C, GLSL and HLSL
  branches. It has no proof. Code printed by a proof assistant: Fiat Cryptography (A. Erbsen, J. Philipoom, J. Gross,
  R. Sloan, A. Chlipala, "Simple High-Level Code For Cryptographic Arithmetic - With Proofs, Without Compromises", IEEE
  S&P 2019). Its README says only the Bedrock2 backend has proofs about its internal syntax, that even its conversion
  to strings is not proved, and that the C, Rust, Go, Java and Zig backends have none. KaRaMeL, which compiles Low* to
  readable C; its README says the compilation is formalised on paper (arXiv:1703.00053). A shader printed by one:
  contract-ggml-rd-guest (October 2026) prints Slang from Lean, a round-to-nearest fp32 square root among it; it proves
  nothing about the values. Other such roots on GPUs are in rows K6 and N8.
- **What differs.** As in `ffx_a.h`, one text serves a shading language and C. Here it is also tied to a Coq model, by
  a byte comparison of one generator's two prints, a rendering table whose agreement conditions are argued, and a
  sample of 4,105 cases compiled as C (G2, C1), not by a proof. HLSL's expansion of the macros is not run by the
  sample. The compiled DXIL is tied to the recorded device runs by a blob comparison (E1).
- **Grade.** READ (source) for the header and the two READMEs; the papers were not opened.

#### G2. One description, two printers

- **What it is.** `g1.py`: the kernels described once as expression trees (its section 2), and two printers. The
  printers read a rendering table of 30 rows (23 node rows and 7 construct rows) and six printer rules, P1 to P6. Each
  row gives its Coq form, its header form, why the two agree on 32-bit words and, where there is one, the condition
  under which they do. `g1.py table` prints all of it. The printers refuse a description that breaks a condition they
  can test. The gate compares `DXSQRT32_Kernel.v` and `dxsqrt32_core.h` with what `g1.py` prints, byte for byte. Its
  header says what the comparison shows: the two files come from one description through the table. It also says what it
  does not show: that a row is right. That the table exists and says what it says is READ; that each row's Coq and
  header texts mean the same under its condition is ARGUED (read, not proved).
- **Nearest prior work.**
  - Kairn (D. Panozzo, github.com/danielepanozzo/kairn, since 2026-11-19): a Python program that uses only the standard
    library prints, from one description of each kernel, the Coq model that the proofs are about and the C++ that
    ships. It refuses a description that breaks a rule, and its `check` catches a stored file that was edited by hand.
    Its README sets both forms of each operation side by side in a table, and says that nothing proves the two
    printers agree.
  - Sollya's `implementpoly`: from one polynomial it writes C code and a Gappa proof script about the code's rounding
    error. Its manual says to trust the code only when Gappa has accepted that proof.
  - FPBench's `export`: one FPCore program printed as C, as CUDA and as input to Gappa.
  - Sail: one ISA specification from which theorem-prover definitions (Coq, Isabelle, HOL4) and C or OCaml
    emulators are generated (A. Armstrong et al., "ISA Semantics for ARMv8-A, RISC-V, and CHERI-MIPS", PACMPL 3
    (POPL), 2019).
  - Lem: one source to OCaml, Coq, HOL4, Isabelle/HOL and LaTeX (D. P. Mulligan, S. Owens, K. E. Gray, T. Ridge,
    P. Sewell, ICFP 2014).
  - The byte comparison: a CI job of Fiat Cryptography prints its stored C, Rust, Go, Java and Zig files again and
    fails on any difference. TxVerify (row E1) does the same with the Lean text it prints from a PTX file, and
    contract-ggml-rd-guest (G1) with its Slang shaders.
  - GPU kernels printed from a prover: VerifiedGPU (Lean 4 to WGSL; theorems on races and barriers, none on values) and
    Kuiper (F* to CUDA, PLDI 2026; floats related to reals, not to IEEE 754 rounding).
  - Alternatives to an unverified printer: Jasmin, whose compiler is verified in Coq; Cogent ("Code and Proof
    Co-Generation", its README's title; its directory lists Isabelle/HOL theories for Cogent-C refinement; the paper,
    L. O'Connor et al., ICFP 2016, was read at index level only); CompCert's `clightgen` with VST, which imports C
    into Coq; SAW, which "provides the ability to reason about formal models describing the denotation of programs"
    (its README); Vellvm, a Coq semantics of LLVM IR (Y. Zakowski et al., PACMPL 5 (ICFP), 2021).
- **What differs.** Not the shape, which is Kairn's; `implementpoly`, Sail and Lem share its first part:
  one description, unverified translations to a prover and to executable code. No page read claims that its
  translators are proved. Here the scope is two kernels on 32-bit integers, the text is for HLSL and C, and
  every rendering choice is a printed table row, with its condition
  where it has one. The Coq proofs are about a printed file. The trusted gap is the table's rows on both sides, checked
  by the sample and by the earlier device runs, not proved. Of the alternatives, the nearest with a proof of the link is
  Cogent.
- **Grade.** READ (source) for the repositories' files and for Kuiper; READ (summary) for Sollya's manual; ARGUED for
  the rows' agreement; READ (index) for the Sail, Lem, Cogent and Vellvm papers.

</details>

### The decoding copy

<details>
<summary>D1: DXSQRT32_Dec.v (one row)</summary>

#### D1. The decoding copy

- **What it is.** `DXSQRT32_Dec.v`: a marked copy of the tier's `bits32` decoding (`dxd_` prefix). It holds four
  definitions of `kernel/coq/bits32/BITS32_Statement.v` (lines 87-90: `split32`, `join32`, `dec32`, `val32`, here
  `dxd_split32`, `dxd_join32`, `dxd_dec32` and `dxd_val32`), three of `kernel/coq/bits32/Bits32Dec.v` (`bfa`, `dec_body`
  and `mant`, here `dxd_bfa`, `dxd_dec_body` and `dxd_mant`) and nine lemmas of `kernel/coq/bits32/Bits32Dec.v`, seven
  of which the proofs use, each marked with the lemma it repeats, under a renaming and nothing else. It reads no library
  of the tier, so the folder depends on `f32` only.
- **Nearest prior work.** Flocq's `Bits` (`split_bits`, `join_bits`, `binary_float_of_bits_aux`; S1). The tier's
  own `bits32`, which is the source of the copy and is in this tree.
- **What differs.** Nothing new: a renamed copy. The folder's gate compiles it and rechecks it with coqchk
  (MEASURED: the gate's console, listed in `kernel/records/INDEX.md`).
- **Grade.** READ (source) for Flocq 4.2.1's `Bits.v`; MEASURED for the file's contents.

</details>

### The proof files

<details>
<summary>P1 to P5: what the proofs prove and how (five rows)</summary>

"Integers only" below describes what a file's theorems state. `DXSQRT32_Words.v` and `DXSQRT32_Root.v` import
neither Reals nor Flocq. `DXSQRT32_Norm.v`, `DXSQRT32_Decide.v` and `DXSQRT32_Indep.v` import the statement, which
loads Reals and Flocq, and `DXSQRT32_Norm.v` also imports `DXSQRT32_Dec.v`. The evidence that their exports carry no
axiom is the Print Assumptions run of rows S3 and P5.

#### P1. Words and normalisation

- **What it is.** `DXSQRT32_Words.v` (integers only): the word operations as integer arithmetic under bounds, and
  `dxw_nearest X q := (2q - 1)^2 < 4X < (2q + 1)^2` (line 102) with `dxw_nearest_unique` (line 104; MEASURED). The
  inequalities are strict because 4X is even and (2q +- 1)^2 is odd: the nearest integer to sqrt X is never a tie.
  `DXSQRT32_Norm.v` (integer statements): `dxn_parts`, `dxn_subset` and `dxn_core`.
- **Nearest prior work.** That the root of a floating-point number is never a midpoint is known, and was checked by
  machine.
  - On paper: M. Cornea-Hasegan, Intel Technology Journal, Q2 1998, Lemma 1 (stated); P. Markstein's book of 2000 (its
    Theorem 9.4), as credited by C.-P. Jeannerod, N. Louvet, J.-M. Muller, A. Panhaleux, "Midpoints and exact points of
    some algebraic functions in floating-point arithmetic", IEEE Transactions on Computers 60(2) (2011) 228-241, whose
    Theorem 1 covers any radix and subnormal inputs; Dutton, Anand, Enenkel and Mueller (arXiv:2404.00387), Theorem 8
    with Lemmas 6 and 7 in the PDF (9, 7 and 8 in the HTML page). The last two papers prove it by an even-equals-odd
    argument.
  - By machine: Harrison (2003, S4), section 3.3, in HOL Light; P. Roux, "Innocuous Double Rounding of Basic Arithmetic
    Operations", J. Formalized Reasoning 7(1) (2014) 131-142, whose `round_round_sqrt_aux` in Flocq says more: how far
    from a midpoint the root stays. Flocq's `Fsqrt_core` never returns a midpoint location: its proof compares 4(q q +
    r) with 4 q^2 + 4 q + 1.
  - In programs: fdlibm's `e_sqrt.c` says that the part cut off is never exactly half an ulp; morphiq-numerics (a Rust
    library; a Coq transcription of its binary64 root is proved, 2026) rounds by one extra bit and gives the same
    parity reason.
- **What differs.** The form only. Those theorems speak of real numbers and formats; here the fact is a small integer
  parity statement in Coq. It lets K1b skip the remainder test (K4).
- **Grade.** READ (source), but READ (secondary) for Markstein's book; MEASURED for the lines.

#### P2. The root by induction

- **What it is.** `DXSQRT32_Root.v` (integers only). `dxr_step`: one step keeps rem = N - Y^2 and
  0 <= rem <= 2Y, with Y below 2^24. `dxr_fold`: the fold over any list of pairs in [0, 3] short enough that (Y + 1)
  2^length is at most 2^25, by induction on the list; after it the remainder is `dxr_ext N l` - Y1^2, where
  `dxr_ext N l` is N followed by the pairs l as base-4 digits. `dxr_pairs`: `pairs_of P` is the explicit list `dxr_L P`.
  `dxr_k1b`: for P in [2^24, 2^26 - 4], `k1b_q P` is the integer nearest sqrt(P 2^22) and lies in [2^23, 2^24). The
  file's header records that the bound P < 2^26 is false at 2^26 - 3, 2^26 - 2 and 2^26 - 1, where `k1b_q P` is 2^24;
  `norm3` never gives those values (read).
- **Nearest prior work.** The same step (try 4s + 1 on two more digits) and the same invariant (N = s^2 + r with r <=
  2s) were proved by machine before:
  - HOL: J. Harrison, "Theorem Proving with the Real Numbers", University of Cambridge, UCAM-CL-TR-408, 1996, section
    7.5, for a restoring root on n-bit words.
  - Coq's standard library, `Pos.sqrtrem`: "We proceed by blocks of two digits" (Coq 8.20.1, `BinPosDef.v` 310-344;
    `sqrtrem_spec` and `sqrt_spec`, `BinPos.v` 1675-1720). `Z.sqrtrem` and `Z.sqrt` call it (`BinIntDef.v` 544-557).
  - On words, in 2026 (S4): OpenSeCura's `isqrt_step` and `iter_inv` (Coq), FloatLib's `RestoringSqrt` on pairs of
    64-bit words and as-if's 24 steps on 32-bit words (Lean 4).
  - Why3's example `isqrt_von_neumann` (C. Marche, 2017): Hacker's Delight's shift-and-subtract root on 16-, 32- and
    64-bit words. HOL4's `logroot` (2005) and Lean 3's `nat.sqrt` (2017): the same step on naturals.
  - Nuprl: J. O'Leary, M. Leeser, J. Hickey, M. Aagaard (TPCD 1994), a non-restoring root refined towards hardware; A.
    Trostle and M. Bickford (2014), after C. Kreitz (2003), recursion on x / 4, choosing 2r or 2r + 1.
  - Other methods: M. Eberl, "The Karatsuba Square Root Algorithm", Archive of Formal Proofs, 2024 (Isabelle); GMP's
    root, by Y. Bertot, N. Magaud, P. Zimmermann, "A Proof of GMP Square Root", J. Automated Reasoning 29 (2002)
    225-252 (Coq), and G. Melquiond, R. Rieu-Helft, "Formal Verification of a State-of-the-Art Integer Square Root",
    2019 IEEE 26th Symposium on Computer Arithmetic (ARITH), pp. 183-186 (Why3; one 64-bit word).
  - On paper: S. Pareth, arXiv:2601.02703, 2026, in decimal digits; it names no proof assistant.
- **What differs.** Nothing in the step or the invariant. They are proved again in Coq on integers that model 32-bit
  words, over a fixed list, with the extra rounding bit; `Pos.sqrtrem` is not used (MEASURED, the text search of row
  S2).
- **Grade.** READ (source), but READ (summary) for Nuprl's page of 2014 and Kreitz's note, and READ (index) for the
  papers of 2002 and 2019 (the 2019 one's proof file was read); MEASURED for the text search and the header.

#### P3. The decision as integers

- **What it is.** `DXSQRT32_Decide.v` (integer statements). Carry and borrow lemmas (`dxc_carry`, `dxc_borrow`), the
  64-bit difference in two halves (`dxc_main`), the three windows (`dxc_near_m1`, `dxc_near_0`, `dxc_near_p1`), and
  the exports `dxc_ok_bit`, `dxc_disclosed` (by `vm_compute` on closed terms), `dxc_accepts` and `dxc_result`.
- **Nearest prior work.** Ink's WebGPU root (K6), with no machine-checked proof, has this row's shape: the device's
  binary32 root proposes, the input as an exact integer is compared with the squares of the proposal's two midpoints, a
  neighbour may be tried once, and an integer root is the way out. FloatLib (Lean 4, since 2026-10-23): a processor's
  binary64 root proposes, exact squares on 64-bit words accept the guess or a neighbour, and the theorems hold for
  every guess (`isFloorRoot_spec`, `checkRoot?_spec`). Monniaux and Pain (K6): a Coq proof on Flocq, with the `gappa`
  tactic, of integer division by a floating-point approximation and an integer correction. The Why3 proof of GMP's
  64-bit integer square root (Melquiond and Rieu-Helft, P2): real numbers in the specification, one correction at the
  end. For arithmetic on two 32-bit halves: CompCert's `decompose_add`, `decompose_sub` and `decompose_mul`
  (`lib/Integers.v`, version 3.18).
- **What differs.** From Ink: a proof, in Coq, for every proposal word. From FloatLib: the guess is a GPU's binary32
  root, the words have 32 bits, and the nearest root is decided, not the floor. As there, no real number, no Flocq and
  no `gappa` is in the theorems. The two-word arithmetic on 32-bit halves is proved directly by `lia`.
- **Grade.** READ (source); for the Why3 proof the proof file was read, not the paper.

#### P4. Values and rounding

- **What it is.** `DXSQRT32_Val.v` (reals): `dxv_val_dx`, `dxv_core_val` (the value of a core pattern),
  `dxv_result_val` (the value of E 2^23 + q), `dxv_canon`, `dxv_inj` and `dxv_unique`. `DXSQRT32_Round.v`
  (reals): `dxo_round`. For X in [2^46, 2^48), q the integer nearest sqrt X in [2^23, 2^24) and k >= -149,
  `RN32 (sqrt (X 2^(2k))) = q 2^k`.
- **Nearest prior work.** Flocq's `Fsqrt_core_correct`, which gives `inbetween_float` for the exact root, and
  `Calc.Round.inbetween_float_NE`, which turns that place into the value rounded to nearest, ties to even;
  `Bsqrt_correct` joins the two steps for any mode (S2). By hand: R. P. Brent, P. Zimmermann, "Modern Computer
  Arithmetic" (arXiv:1004.4710), Theorem 3.5.1, an integer root with its remainder, for directed modes. Appel and
  Bertot's VST and Flocq proof of a Newton square root (S4) gives an error bound, not a rounding.
- **What differs.** `dxo_round` states directly that rounding the root of a scaled integer gives the nearest
  integer, scaled. It is proved from the integer no-tie fact and Flocq's `Znearest_imp`, not through Flocq's
  square-root algorithm, which the folder does not call (MEASURED, S2).
- **Grade.** READ (source); MEASURED.

#### P5. Assembly

- **What it is.** `DXSQRT32_Indep.v` (integer statements): `dxi_independent` (`DX_INDEPENDENT`) and `dxi_policy`
  (`DX_POLICY_SPEC`). `DXSQRT32_Main.v` (reals): the six theorems that need values, and `dxm_val_core`.
  `DXSQRT32_Closed.v`: `DXSQRT32_proved : DXSQRT32`, the thirteen exports joined in the statement's order. In the
  earlier proof run of row S3 (dx-pf3), Print Assumptions printed no axiom for the nine integer exports of Norm,
  Root and Decide (the 1st to 9th answers), for `dxi_independent` or for `dxi_policy` (the 16th and 17th). It
  printed the four axioms X1 to X4 for the reals files' exports and for `DXSQRT32_proved` (the 10th to 15th and
  the 18th to 24th). MEASURED: the console's answers paired with the order of Print Assumptions in the run's file
  (both named by sha256 in row S3); the run staged the twelve proof and statement files byte for byte as they
  stood before this push's changes to the proofs' header comments (ruling NP-2 (a)): the statement and the kernel
  are this tree's; the ten proof files differ from this tree's in those comments only.
- **Nearest prior work.** Two theorems of FloatLib (Lean 4, 2026-10-23) have this row's shape, each for every input.
  `sqrt_eq_sqrtChecked`: the root of a 64-bit integer with the processor's proposal equals the root without it.
  `rootAndRemainderChecked_eq`: the binary64 root with a computed guess equals its restoring loop. CompCert's
  validators (S3). Proofs of Newton-Raphson square roots for a 64-bit processor's library: M. A. Cornea-Hasegan, R. A.
  Golliver, P. Markstein, "Correctness proofs outline for Newton-Raphson based floating-point divide and square root
  algorithms", ARITH-14, 1999, pp. 96-105, and Harrison's HOL Light proofs (S4). These start from a table seed with a
  bounded error; Harrison proves the bound from the architecture's table.
- **What differs.** From FloatLib: the setting (a GPU's proposal, 32-bit words, Coq). The proof that the proposal does
  not matter uses no real number and no axiom; FloatLib admits Lean's three standard axioms and no other (its
  `TRUST.md`). The Newton-Raphson proofs depend on the seed's bound.
- **Grade.** READ (source) for FloatLib, CompCert's `Allocation.v` and Harrison; READ (index) for Cornea-Hasegan et
  al., whose text was not reached; MEASURED for the assumptions.

</details>

### The checks

<details>
<summary>C1 to C4: the model check, its CI step, the identity check and the plants (four rows)</summary>

#### C1. The sampled model check

- **What it is.** `modelcheck.c` (version 3) is compiled with the header as C, with `S1_HINT` recording the operand
  it is given. It runs 4,105 fixed cases: 256 input patterns with 16 proposals each, and 9 cases built to put the
  decision at its thresholds. It prints one tuple per case into `DXSQRT32_ModelCheck.v`: both outputs, P, E, `canon
  P`, the decision's two results and the hint's operand. The file ends with
  `dx_mc_agree : forallb dx_mc_agrees dx_mc_cases = true`, checked by `vm_compute` (line 4138; 4,105 tuples;
  MEASURED). The lemma states only that the model's values equal the stored tuples; that the tuples are what the
  header compiled as C printed is measured by the CI step (C2), not by Coq. The file names the header and the model
  by sha256. It runs C's expansion of the header (`?:` and `__builtin_clz`), not HLSL's, and uses no floating-point
  operation.
- **Nearest prior work.** Coq's own test suite, `test-suite/primitive/float/specs.v`: it checks the specifications
  of primitive float operations, `sqrt` among them, on fixed lists of values by `vm_compute`. The primitives are
  G. Bertholon, E. Martin-Dorel, P. Roux, "Primitive Floats in Coq", ITP 2019. Outputs of real runs checked inside
  a prover: M. Utting, B. J. Webb, I. J. Hayes, FormaliSE 2023 (arXiv:2212.01748), where each output of a Java run at
  fixed boundary values becomes an Isabelle lemma proved by `eval`; x86sem (S. Sarkar and others, POPL 2009, section
  4.3), where each run on a processor becomes a conjecture proved in HOL4; A. Fox, M. O. Myreen, ITP 2010 (HOL4, three
  Arm boards); s2n-bignum's `simulator.ml` (HOL Light, since 2023). QuickChick, randomised property-based testing in
  Coq. Csmith (X. Yang, Y. Chen, E. Eide, J. Regehr, PLDI 2011). Translation validation (A. Pnueli, M. Siegel,
  E. Singerman, TACAS 1998).
- **What differs.** In Coq's test suite the machine operations run inside Coq's reduction. Here the compiled C runs
  outside Coq, its outputs become a Coq data file, and Coq checks the model against them. That pattern is known: the
  works above do it in other provers, for Java and for machine instructions. fvzlib (github.com/peterallenwebb/fvzlib,
  2026-12-03) does it in Coq: a C program built with zlib prints a Coq file of compressed streams, and the model of the
  decoder is run on each by `vm_compute`. The cases here are fixed, not random, and no proof is produced per
  compilation. It is a sample, not every input, and no device is involved.
- **Grade.** READ (source); READ (index) for Pnueli et al.; MEASURED for the line and the count.

#### C2. The CI step

- **What it is.** `mc_ci.sh` (version 3) has four rows. Pin reads three sha256 from `FROZEN4.txt` (the header, the
  model and `modelcheck.c`), hashes copies and stops on any difference. Compile builds with
  `-std=c99 -pedantic-errors -O2 -Wall -Wextra -Werror` and the two sha256. Print runs the program. Compare checks
  the printed case file against the stored one, byte for byte. The script ends in one verdict line. The workflow
  `.github/workflows/mathkernel-linux.yml` runs it with GCC and clang on GitHub-hosted runners (its job `dxmc`).
- **Nearest prior work.** CompCert's tests (AbsInt/CompCert-small-tests, `c/Makefile`): each program is built by
  CompCert or by GCC and run, and its output is compared byte for byte with a stored result. fvzlib (row C1): `make
  differential` lets the C program print the stored Coq file again, with three builds of zlib, and asks for the same
  bytes. Reproducible Builds' definition: the same source, build environment and instructions let anyone make
  bit-identical artifacts.
- **What differs.** A narrow check: the stored case file, not a binary, is what must come out identical, from any C
  compiler compatible with GCC or Clang. Coq checks the model against that same file (C1), as in fvzlib.
- **Grade.** READ (source) for the two tests; READ (summary) for the definition.

#### C3. The identity check

- **What it is.** `Identity.v`, verbatim (its one line shown here on two):
  `Definition identity_check : MKF.dxsqrt32.DXSQRT32_Statement.DXSQRT32 :=`
  `MKF.dxsqrt32.DXSQRT32_Closed.DXSQRT32_proved.`
  then `Print Assumptions identity_check`. The kernel accepts it only if the closing theorem has the frozen
  statement's type, up to conversion, against the one statement module that both `Identity.v` and
  `DXSQRT32_Closed.v` load (the imports read; the conversion is Coq's typing, ARGUED), and coqchk rechecks it from
  the compiled file.
- **Nearest prior work.** In Coq: the test files of Software Foundations (B. C. Pierce and others; in public copies
  since 2018) hold the expected type of each exercise, compare the reader's theorem with it, and print its axioms.
  Kairn's generated `Audit.v` (row G2; since 2026-11-19) gives each theorem its statement's name as type, as
  `Identity.v` does, and a script compares the printed axioms with a list. In proving contests: Proving for Fun (M.
  Haslbeck, S. Wimmer, "Competitive Proving for Fun", 2019) has a check file that states the theorem and takes the
  competitor's proof by name; it began in Isabelle and has backends for Coq, Lean and HOL4. Lean's Comparator checks
  that the listed theorems prove the same statement as a trusted challenge file, use no more axioms than permitted, and
  are accepted by the Lean kernel. It builds in a sandbox. Its README says it was merged into Lean core as of v4.35.0,
  and the repository was archived on 20 October 2026. SafeVerify (2024) compares two compiled Lean files.
- **What differs.** The same idea at a small scale: the definition is typed by the frozen statement's own name, and the
  gate compares the axioms with the tier's expected list. None of them shows that the statement means what was
  intended.
- **Grade.** READ (source).

#### C4. The plants

- **What it is.** Planted files, each to be refused by a named gate row (`gate.json`):
  - three statement mutants, each with a counterexample recorded beside it: `indep-k1b-plus-one`,
    `answer-root-plus-one` and `core-zero`;
  - three proof-side cheats, which Print Assumptions or the strict reader must see: `admitted`, `axiom` and
    `guard`;
  - `twelve-of-thirteen`, for the identity check;
  - `kernel-hand-edited`, for the generated-file row;
  - `modelcheck-last-k1b-plus-one`, for the model check.
- **Nearest prior work.** Mutation testing: small deliberate changes (mutants) that a good test suite must detect
  ("kill"). An equivalent mutant changes no behaviour. The idea is R. Lipton's (1971), first published by
  R. A. DeMillo, R. J. Lipton, F. G. Sayward, "Hints on test data selection: Help for the practicing programmer",
  IEEE Computer 11(4), 1978, pp. 34-41. For Coq: mCoq (A. Celik, K. Palmskog, M. Parovic, E. J. Gallego Arias, M.
  Gligoric, "Mutation Analysis for Coq", ASE 2019) changes definitions and checks the proofs again; a change that no
  proof rejects can point to an incomplete specification. For checkers: Lean's Comparator, SafeVerify and the Lean
  Kernel Arena each keep bad files that must be refused.
- **What differs.** The mutants are aimed at the gate's rows, one per kind of fault, and each records what makes it
  wrong. As THEOREMS.md says of other folders, a refusal shows that the gate rejects a planted file, not that the
  plant's claim is false.
- **Grade.** READ (source) for mCoq and the checkers' files; READ (index) for the 1978 paper.

</details>

### The axioms

<details>
<summary>X1 to X4: the four axioms Print Assumptions shows (four rows)</summary>

The tier's expected list is these four and no other (`kernel/coq/gate/expected-pa-flocq4.txt`). They are axioms of Coq's
standard library; the folder adds none of its own. `DX_INDEPENDENT`'s proof uses none of them (S3). The wording of
each row, and where each axiom enters, were read in the files of Coq 8.20.1 and Flocq 4.2.1. Coq's real numbers are
built with X2, X3 and X4. X1 is not part of that: Coq uses it for the theorem that a continuous function on a segment
has a maximum (`continuity_ab_maj`, `Rtopology.v`), and it reaches Flocq's `round` through the mean value theorem,
`exp_increasing` and `mag` (ARGUED from the links read; no run traced it).

#### X1. `Classical_Prop.classic`

- **What it is.** The excluded middle: `forall P : Prop, P \/ ~ P`.
- **Nearest prior work.** Declared as an axiom in Coq's standard library (`Logic/Classical_Prop.v`, line 22).
- **What differs.** Nothing: the standard library's axiom, used as it is.
- **Grade.** READ (source).

#### X2. `FunctionalExtensionality.functional_extensionality_dep`

- **What it is.** Two dependent functions equal at every argument are equal.
- **Nearest prior work.** Declared in Coq's standard library (`Logic/FunctionalExtensionality.v`, line 26). The
  library's classical reals name it (as funext) as one of their three logical axioms; it makes two cuts with the same
  members equal (`Reals/ClassicalDedekindReals.v`, line 485).
- **What differs.** Nothing: the standard library's axiom.
- **Grade.** READ (source).

#### X3. `ClassicalDedekindReals.sig_forall_dec`

- **What it is.** For a decidable predicate on the natural numbers, either a counterexample is given or it holds
  everywhere.
- **Nearest prior work.** Declared in Coq's standard library (`Reals/ClassicalDedekindReals.v`, line 108; V. Semeria,
  2019). Its comment names funext, `sig_forall_dec` and `sig_not_dec` as what makes the lower cuts classical. Before
  that file the reals were axioms themselves, and this was a theorem from them (C. Kaliszyk, R. O'Connor, "Computing
  with Classical Real Numbers", J. Formalized Reasoning 2(1), 2009, section 2.2; `Reals/Rlogic.v`).
- **What differs.** Nothing: it comes with Coq's real numbers, which Flocq and the statement use.
- **Grade.** READ (source).

#### X4. `ClassicalDedekindReals.sig_not_dec`

- **What it is.** For every proposition P, a choice between not not P and not P.
- **Nearest prior work.** The same file as X3, line 113; it serves the least upper bound (`Reals/Raxioms.v`, line
  473). From the older axioms of the reals it too was a theorem (`Reals/Rlogic.v`, G. Melquiond, 2014).
- **What differs.** Nothing: it comes with Coq's real numbers.
- **Grade.** READ (source).

</details>

### Beyond the required rows

<details>
<summary>T1, E1 and E2: the checking engine and the evidence the public text cites (three rows)</summary>

These rows are not primitives of the folder.

#### T1. The virtual machine

- **What it is.** Coq's bytecode reduction machine. `vm_compute` is called in two files: `DXSQRT32_ModelCheck.v`
  (`dx_mc_agree`) and `DXSQRT32_Decide.v` (`dxc_disclosed`) (MEASURED). Nine proof files call `lia` and two call
  `lra`; both tactics check their certificates with it (Coq 8.20.1, `Lia.v`, line 29; `Lra.v`, lines 35 and 38).
  coqchk does not run it unless told to (`checker/checker.ml`, lines 138 and 199).
- **Nearest prior work.** B. Gregoire, X. Leroy, "A compiled implementation of strong reduction", ICFP 2002,
  pp. 235-246. It proves the abstract machine, the compilation and the readback in Coq, not the interpreter in C that
  runs. Six entries on the machine in Coq's list of critical bugs reach 8.20.1 (read 24 December 2026). Stronger:
  Candle's `compute` (O. Abrahamsson, M. O. Myreen, ITP 2023), a kernel function whose implementation is proved sound.
- **What differs.** Nothing in the engine. A text search of the folder's `.v` files found no use of
  `native_compute`, primitive integers, primitive floats or primitive arrays (MEASURED; it does not cover the
  libraries they import).
- **Grade.** READ (source); MEASURED.

#### E1. The tie of the compiled DXIL to the recorded runs

- **What it is.** Outside the folder, a blob comparison, which the demo (`demo/dxsqrt32/`) ships as a step a
  reader runs on Windows with DXC and which CI does not run; its run of 2026-11-29 is not in this tree (console
  sha256 3eb99fdaed36613bffc1bc83684d7a90643fa9957eb59102aa2c9a37c3b373b9). DXC release 1.8.2502.11, at the
  options of the recorded runs (-O0), compiles the two kernel shaders over
  the header to the two DXIL blobs whose sha256 the recorded exhaustive runs name. In that run a canary also recompiled
  the earlier study's own sources, which are not in this tree, to the same bytes; the script that ships has no such row.
  A plant that changes one line of the description changes K2b's blob and not K1b's.
- **Nearest prior work.** Three projects prove statements in Lean about the compiled program itself. as-if
  (github.com/phongndo/as-if, read again on 2026-12-25 at commit ce011d48) proves that the words of a Vulkan shader's
  SPIR-V file and the 132 bytes that one version of Mesa's AMD driver made of it do the same rounding of binary32 to
  bfloat16, with integer operations only (since 2026-12-18); that such AMD code of a guarded test hypot(x, y) < 1 gives
  no wrong answer, rounding included (since 2026-12-19); and that the PTX text of 38 functions, no square root among
  them, gives the correctly rounded result unless the thread stops, for 30 of them if `malloc` and `free` work as
  assumed (by 2026-12-25). All this is over models of the instructions written by hand. In lean-spv
  (github.com/emberian/lean-spv, December 2026) the words of a Vulkan shader's SPIR-V file stand in the Lean text,
  Lean's kernel checks that they are the program of the theorem, and the theorem says what a dispatch returns. In
  TxVerify (B. Hou, T. Chen, github.com/mlc-ai/tx-verify, November 2026) the Lean text of a CUDA kernel is printed from
  its PTX file and carries that file's sha256, and a test prints it again and compares. The DXIL validator's embedded
  digest: a modified-MD5 hash written after validation as weak tamper verification, not for security use (Microsoft
  hlsl-specs, INF-0004 "Validator Hashing"). The DirectX container's header digest and HASH part (LLVM, "DirectX
  Container"). DXC's hash stability tests: a test shader is compiled with and without debug information, and the two
  hashes must be equal (`CompilerTest.cpp`, `FileCheckerTest.cpp`). Reproducible Builds' definition (C2).
- **What differs.** All three go further here. But as-if has no theorem about its Vulkan square root (row K3) as
  compiled, lean-spv has no floats (K1b would need none), and TxVerify's kernel theorems read rounded arithmetic as
  exact reals. Here the theorem is about a Coq model, rounding included, and the compiled shader is tied to recorded
  runs, not to a proof. The identity is a full sha256 of the whole blob file, used to show that one DXC release at fixed
  options gives the bytes the earlier runs used. No DXC document or issue stating byte determinism was found; its
  maintainers do fix output that changes between runs as a defect (N12). What runs on the device is the driver's further
  compilation of the DXIL, which no hash here covers (ARGUED).
- **Grade.** READ (source); ARGUED for the driver point.

#### E2. Other GPU platforms' square roots

- **What it is.** Context for K2b's design, not a primitive: what other GPU interfaces require of a 32-bit square
  root.
- **Nearest prior work.**
  - Vulkan: GLSL.std.450 `Sqrt` has the accuracy of 1.0 / `InverseSqrt`, and `InverseSqrt` is 2 ULP (Vulkan
    specification, "Vulkan Environment for SPIR-V"). WebGPU's WGSL has the same two rules. SPIR-V has an Intel
    extension by which a square root is correctly rounded in a named mode (`SPV_INTEL_rounded_divide_sqrt`, April
    2026); a request to admit it in Vulkan is open (Vulkan-Docs, issue 2814).
  - OpenCL C: at most 3 ulp for a single-precision `sqrt`, 4 ulp in the embedded profile (its tables of relative
    error). With `-cl-fp32-correctly-rounded-divide-sqrt` it must be correctly rounded, and the build fails on a device
    that does not support this (`clBuildProgram`). The conformance suite tests that option: `sqrt_cr` in
    `math_brute_force` allows 0 ulp, and the version published in 2017 runs all 2^32 inputs on the device.
  - CUDA (guide 13.5): section 5.6, "Floating-Point Computation", lists `sqrtf` at 0 ULP, or 1 ULP with
    `--use_fast_math` (table 55, section 5.6.7.3); section 5.6.3 gives `-prec-sqrt=true` among the compiler's default
    floating-point options; and the bounds come from extensive, not exhaustive, tests and are not guaranteed (section
    5.6.7). `__fsqrt_rn` rounds to nearest, ties to even (section 5.6.1.7; CUDA Math API), with a maximum error of 0
    ULP (table 64).
  - B. Gladman and others, "Accuracy of Mathematical Functions in Single, Double, Double Extended, and Quadruple
    Precision" (August 2026, section 2.1), tested every binary32 input and found `sqrt` correctly rounded in every
    library that has it, CUDA 13.3.1 and ROCm 7.2.4 among them, each on one GPU.
- **What differs.** Of the interfaces read, Vulkan, WebGPU and OpenCL do not require the device's 32-bit square root to
  equal the round-to-nearest-even root (OpenCL only under its option, on devices that support it). CUDA has it as
  `__fsqrt_rn`. Direct3D asks 1 ulp (K7), and no HLSL or DXIL option for an exact root was found (N9). K2b's statement
  uses no tolerance at all.
- **Grade.** READ (source) for Vulkan, WGSL, OpenCL and the survey; READ (summary) for CUDA.

</details>

### Points not searched

<details>
<summary>What the time box left out (four points)</summary>

Each point below has no source in this section. None was searched, so none is NOT_FOUND.

- C's integer promotions: the condition "int is no wider than 32 bits" in `g1.py`'s rows 3 to 5. The cppreference
  page read points to its "Implicit conversions" page, which was not read.
- IEEE 754-2019's squareRoot clause and its NaN rules. The standard is sold; its text was not read.
- CompCert's square root and Coq's primitive floats, which trust the hardware's square root.
- Markstein's book IA-64 and Elementary Functions (2000; named at second hand in row P1) and Cornea, Harrison and Tang,
  Scientific Computing on Itanium-based Systems (2002) (book titles).

</details>

### Searches that found nothing

<details>
<summary>N1 to N14: what was searched for and not found, with the queries (fourteen rows; seven found since)</summary>

Each line gives the point searched, the queries (as typed, generic) and the nearest results. Nothing here claims
priority for the landing. It says only that these searches found no such work. Later reading found such work for N1,
N5, N7, N8, N10, N13 and N14, and each of these says so. Finding nothing does not show that nothing exists.

- **N1. The identity round(sqrt n) = (floor(sqrt(4n)) + 1) >> 1, stated in a source (superseded; kept as a record
  that one query missed a source).** Query: "rounded integer square root nearest integer "isqrt(4*n)" +1 >> 1
  round(sqrt(n))". The search engine returned its own derivation, which is not a source. A later generic query,
  nearest integer to square root "isqrt(4*n)" rounded integer square root formula, found OEIS A000194, which states
  the identity in program lines (row K4). So this point is not NOT_FOUND.
- **N2. A digit-by-digit integer square root proved in ACL2's community books.** Query: "ACL2 community books integer
  square root isqrt proof digit-by-digit". Found: real square-root books by bisection, and the Nuprl page. Read since
  (2026-12-24), near it: `rtz-sqrt`, one bit a step on rational numbers, with its bounds proved
  (`rtl/rel11/lib/sqrt.lisp`), and the digit-recurrence roots in `projects/arm` and `projects/srt`.
- **N3. A digit-by-digit integer square root theorem in HOL Light's library.** Queries: "HOL Light integer square root
  ISQRT theorem library digit-by-digit verified"; "Harrison "formal verification of square root algorithms" HOL Light
  IA-64" (as typed). Found: Harrison 2003 and Ferguson et al. 2017 (arXiv:1708.00140, digit-serial methods with HOL
  Light bounds) only. In other HOL systems there are Harrison's of 1996 and HOL4's `logroot` (row P2).
- **N4. A digit-by-digit integer square root in Isabelle or its Archive of Formal Proofs.** Query: "Isabelle AFP
  "integer square root" verified algorithm Discrete_Functions floor_sqrt". Found: `floor_sqrt` (a definition as a
  maximum), `Efficient_Discrete_Sqrt` (Heron) and `Karatsuba_Sqrt` only.
- **N5. A machine-checked binary32 square root built from an integer bit-by-bit root and rounded to nearest, or a Coq
  and Flocq proof of a bit-level binary32 square root from an integer root on machine words.** Queries: "formally
  verified single-precision square root software integer arithmetic bit-by-bit Coq proof round to nearest"; "Coq Flocq
  proof single precision square root integer algorithm bit-level implementation verified". Nearest: Appel and Bertot's
  Newton square root with an accuracy bound; the GMP proofs; Harrison; Flocq's own square root. Read since
  (2026-12-24): Flocq's root itself, OpenSeCura's unit (Coq) and as-if's shader root (Lean 4) are such proofs (row S4).
  So this point is not NOT_FOUND.
- **N6. The text of Hacker's Delight's shift-and-subtract integer square root (read since).** Query: "Hacker's Delight
  integer square root hardware algorithm m = 0x40000000 m >> 2 isqrt". The publisher's pages for both editions refused
  the fetch (HTTP 403). The book's program `isqrt.c` was read in a public copy on 2026-12-24 (row K3).
- **N7. A square-root correction proved for every initial approximation, with no bound and an exact fallback, in any
  proof assistant.** Query: "square root correction step proof result independent of initial approximation "any"
  approximation exact remainder fallback formally verified". Found: Harrison's material on a processor library (a seed
  with a bound), Shilov et al. arXiv:1801.00969 (Newton with a table) and a smart-contract library's 256-bit square
  root (one floor correction). None states a bound-free theorem. Read since (2026-12-24): FloatLib does (row S3). So
  this point is not NOT_FOUND.
- **N8. A software square root on HLSL or Direct3D 12 whose result equals the round-to-nearest-even root, or a formally
  verified floating-point operation on HLSL, DXIL or GPU compute shaders.** Queries: "HLSL correctly rounded square root
  compute shader integer emulation IEEE exact sqrt Direct3D"; "formally verified HLSL compute shader floating-point
  square root proof assistant DXIL". Found: Microsoft's rule pages, arXiv:2404.00387 and CPU-side work only. Read since
  (2026-12-24), in code and pull requests, so this point is not NOT_FOUND. First half, tested and not proved: in HLSL,
  NVIDIA's `OmmSoftwareSqrt` (row K3); on Direct3D 12, for positive normal inputs, wronggpu's `in_sqrt_pos` (row K6) and
  Principia's corrected root (its pull request 374, 2026-12-15). Second half, on other platforms: as-if's square root
  for Vulkan (row K3) and, read on 2026-12-25, its 38 functions in PTX, a fused multiply-add among them (row E1), and a
  Lean proof that 30 CUDA kernels, each in a sequential version, equal their Float32 specification (A. Browne and
  others, arXiv:2610.24548). No proof about HLSL or DXIL was found. More is in `docs/engineering/GPU-BIT-EXACTNESS.md`,
  "Nearest work by others".
- **N9. DXIL's own precision text for its Sqrt operation (opcode 24), and an HLSL or DXIL option for an exact square
  root.** Query: "HLSL sqrt intrinsic DXIL Sqrt operation precision documentation". Found: the HLSL `sqrt` page (no
  precision note), a Clang pull request lowering to the DXIL operation, and the shader-assembly page (1 ulp). Read
  since (2026-12-24): DXC's `DXIL.rst` gives 1 ulp for its Sqrt too. No option for an exact square root was found in
  HLSL or DXIL. A request for one is open since 3 September 2026 (microsoft/hlsl-specs, issue 926). SPIR-V has one in
  an Intel extension (row E2).
- **N10. An integer square root that takes a floating-point square root as its estimate and corrects it exactly for all
  64-bit inputs, with no bound on the estimate.** Query: "integer square root floating point sqrt estimate then correct
  while r*r > n decrement exact for all 64-bit". Found: library square-root sources and MPFR's bounded window only.
  Read since (2026-12-24): FloatLib's `sqrtChecked` does this, with a proof (row S3). So this point is not NOT_FOUND.
- **N11. A lowering of fsqrt in Mesa's NIR whose result equals the round-to-nearest-even root (for OpenCL).** Query:
  "Mesa NIR correctly rounded fsqrt lowering rusticl cl-fp32-correctly-rounded-divide-sqrt". Found: lowering flags
  from fsqrt to reciprocal square root, and NIR's definition of fsqrt only.
- **N12. A DXC statement, document or issue on byte-identical compilation output.** Queries: "DXC DirectXShaderCompiler
  deterministic output same input byte-identical DXIL container hash nondeterminism issue"; "github microsoft
  DirectXShaderCompiler issue nondeterministic compilation output differs between runs"; "dxc "-Zsb" "-Zss" shader hash
  binary source DXC options". Found: the validator-hash and container-hash documents only. Read since (2026-12-24) in
  DXC's issue tracker: output that changes between runs is reported and fixed as a defect (issue 6659, fixed in June
  2024; issue 8171, on arrays of resources, fixed in February 2026). Issue 9191, on the debug file (PDB), and pull
  request 6233, on worklist order, are open. No promise of identical output was found.
- **N13. A compiled GPU shader's hash tied to a proof's model or to recorded verification runs.** Query: "reproducible
  deterministic shader compilation hash of compiled GPU kernel binary tied to verification results". Found: RESOLVE
  (arXiv:2610.05683: GPU kernels validated by testing, reduction and proofs over the reals in F*/Pulse), the validator
  hashes and build-cache keys. Read since (2026-12-24 and 25; row E1): for PTX, as-if, whose Lean files hold the text
  itself, and TxVerify, whose Lean text of a kernel carries the sha256 of the compiled file it is printed from; for
  SPIR-V, lean-spv and as-if, whose Lean texts hold the shader's words themselves. So this point is not NOT_FOUND; for
  HLSL and DXIL nothing was found.
- **N14. A project that prints a compiled C program's outputs into a Coq file and checks a Coq model against them by
  `vm_compute`.** Query: "test vectors checked in Coq by vm_compute against C implementation outputs reference model
  differential testing". Nearest: Coq's own primitive-float test suite, where the operations run inside Coq (C1). Read
  since (2026-12-24): fvzlib does this for zlib, in Coq, and other works do it in Isabelle, HOL4 and HOL Light (row
  C1). So this point is not NOT_FOUND.

</details>

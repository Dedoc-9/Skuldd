<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# The Direct3D square-root kernels K1b and K2b: what is proved, what is measured, what is trusted

The conclusion of the DirectX work for its two kernels K1b and K2b, written by the assistant for Push B2 on 2026-12-01
(UTC) under the owner's rulings (adopted by their representation). It is read with `THEOREMS.md`, which lists what is
proved, and with the boundary map, `BOUNDARIES.md`, whose rows B080 and B107 to B113 say where this proof stops.
`docs/engineering/GPU-BIT-EXACTNESS.md` is the earlier engineering note on the same GPU work, and it says why a kernel
whose output bits only integer operations decide is outside Direct3D's floating-point latitude. Every claim below
carries its grade: PROVEN (a theorem, checked), MEASURED (a run produced it), READ (read in a file), ARGUED (an
inference), DECLARED (a vendor's or an author's statement, not measured here), NOT_MEASURED.

## What is proved

The statement `dxsqrt32.DXSQRT32_Statement.DXSQRT32`, in `kernel/coq/dxsqrt32/DXSQRT32_Statement.v`, is proved by
`dxsqrt32.DXSQRT32_Closed.DXSQRT32_proved`, which `kernel/coq/dxsqrt32/Identity.v` types by the statement, in Coq
8.20.1 with Flocq 4.2.1, on exactly the four standard axioms that every closing theorem of `THEOREMS.md` rests on
(PROVEN; the gate's Print Assumptions row). Read the statement file, not this summary of it. In short, it says of a
Coq model of the two kernels on 32-bit words, `kernel/coq/dxsqrt32/DXSQRT32_Kernel.v`:

- on every positive finite binary32 pattern that is not zero (0x00000001 to 0x7F7FFFFF), the model of K1b returns a
  finite pattern whose value equals Flocq's binary32 round-to-nearest-even of the exact square root of the input's
  value, and so does the model of K2b for every 32-bit word that stands for the device's own square root;
- for every pattern and every such word, K2b's output equals K1b's (`DX_INDEPENDENT`, a statement about integers
  only);
- what both return on every other pattern: +0, -0 and +infinity as they are, and 0x7FC00000 for every NaN,
  -infinity and every negative pattern that is not zero (`DX_POLICY_SPEC`).

Its status is **candidate**: proved, and not yet read by the owner as approved (`THEOREMS.md`). Twenty-one of the other
statements of the proved table are approved as stated. A proof shows that the statement follows; it does not show
that the statement is the right one.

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
  Flocq; the format in the statement has no upper bound, and that each result is finite is stated.
- B113: its gate, on one host.
- B001 to B004, shared by every statement: Coq's kernel and checker, the four axioms, the builds of Coq and Flocq in
  the pinned image (the local runs' toolchain is recorded in `kernel/records/dxsqrt32/TOOLCHAIN.txt`, which no gate
  checks yet), and whether the statement says what its owner meant.

No exception flag is modelled, and nothing is stated about the order in which a compiler emits or a processor
executes the operations.

## What is measured, and on what

- **The gate.** The folder's gate (`gate/gate4.py`) held 55 of 55 with `--recheck`, given the owner's
  own sha256 of `kernel/coq/dxsqrt32/FROZEN4.txt` as its anchor, on one host, in the pinned image (MEASURED; its
  console is in this tree and listed in `kernel/records/INDEX.md`). It compiles the folder and `f32`, checks the
  closing theorem's type and its axioms, rechecks every library with coqchk, checks that the model and the header
  are what `g1.py` prints, and refuses each of nine plants.
- **`DX_INDEPENDENT` uses no axiom.** In a proof run outside the gate, Print Assumptions of
  `dxsqrt32.DXSQRT32_Indep.dxi_independent` printed "Closed under the global context" (MEASURED, one run on one host;
  its console is in this tree and listed in `kernel/records/INDEX.md`). No gate row checks it.
- **The model against the header compiled as C.** `kernel/coq/dxsqrt32/modelcheck.c`, compiled with the header as C,
  prints 4,105 cases into `kernel/coq/dxsqrt32/DXSQRT32_ModelCheck.v`; at every gate run Coq checks that the model
  gives each stored case's values (`dx_mc_agree`). `kernel/coq/dxsqrt32/mc_ci.sh` prints that file again from the
  header and compares it byte for byte; the workflow `.github/workflows/mathkernel-linux.yml` runs it with GCC and
  clang on GitHub's runners (its job `dxmc`). Version 3 printed the stored file byte for byte with clang 22.1.8 on one
  host on 2026-12-01 and, on the same bytes in the NP-18 dry run, with gcc 14.2.0 in the pinned image (MEASURED;
  consoles sha256 be4e4a911a727b01c76b5fa752b9945120e8807291ece9cd88dc227334b80b3b and
  e981fb648c1651ad2091c8136be221da3286803727bd77d9b607e118de97a6bd, not in this tree); on GitHub's runners it has not
  run before this push's first run (NOT_MEASURED). It is a sample, of C's expansion of the header and not of
  HLSL's.
- **The DXIL of the recorded runs.** DXC 1.8.2502.11 at -O0 compiles the two kernel shaders over the header to the
  DXIL blobs whose sha256 the recorded device runs name, K1b
  d0395a872413fc5c379cd4d7ca86fa79325c668c6f52b54cf04bbded3bf033da and K2b
  5d4bd61f2dce52e5ffd9fd6f78316780c3b3b1847a387e20568f4915f7eff5c3 (MEASURED on one host on 2026-11-29, one DXC
  release; the check's console, sha256 3eb99fdaed36613bffc1bc83684d7a90643fa9957eb59102aa2c9a37c3b373b9, and its host
  output, sha256 30e824379a79eb646b821916535fbc2375625c2f8dae4f5a7ea1a144b49e635d, are not in this tree). Built again on
  2026-12-01 from a clean copy of exactly the files that ship (ruling NP-11 (a)), K1b and K2b gave those blobs byte for
  byte, the control's and the plants' blobs equal the earlier study's, the pins made again equal the shipped pins, and
  the gate's rows gave K1b, K2b and P1B ACCEPT and C0, P2B and K2b at -Od REFUSE (MEASURED on one host, 25 of 25 rows;
  console sha256 6c2aa77067874f6bf177ecf33f0a373f78a94f115282356ff16eba68de06aa0e, not in this tree).
  What a GPU driver compiles the DXIL into is covered by no hash (ARGUED).
- **Every input on one GPU and on WARP.** On 2026-11-18 (UTC), the earlier study's sources of K1b and K2b, compiled
  by DXC 1.8.2502.11 at -O0 into those two blobs, returned output streams whose sha256 equals the reference stream's,
  c9d1f6d15cc804e9b80da9e9c5e714a116ad8d09ecdfbdb3c268f40f79fe3c6b, on all 4,294,967,296 input patterns, on one GPU
  (its model is not named in this repository), and on WARP, a software rasterizer (MEASURED: exhaustive, one host,
  one driver, one DXC release; the runs on WARP printed its adapter as `Microsoft Basic Render Driver`). The reference
  is the output of a C program, `demo/dxsqrt32/ref.h`'s, on every pattern: on every positive finite pattern that is
  not zero, the frozen sqrt32 graph's binary64 operation sequence (`kernel/coq/p32/Graphs.v`) run as C; on every
  other pattern, the S1 policy's output, which `DX_POLICY_SPEC` also states (+0, -0 and +infinity as they are,
  0x7FC00000 for every NaN, -infinity and negative pattern that is not zero), as `ref.h` and the chunk list's
  header say. Its chunk list, sha256 c74f45be6e0390a149c5eedff7485a32f47578b696d249cd9891618ce9282a83, was fixed
  before any GPU run, and
  an integer check of the nearest value held on all 2,139,095,039 positive finite inputs (record sha256
  0e253d674788475680229acfe6d9a3f1901a02733429a694e2d4311f1601c854). The run records name the device's driver and are
  not in this tree: on the GPU, K1b 2b5963b1468ea1e7582983c10b04ecfa62eb2d8c61cc9d496132e3d8404e0a66 and K2b
  9e920fe62cce2d4212c3c28a9b788e06c60141e6bd934d76ddd4957463de6f94; on WARP, K1b
  f48cb36da143fed07661abc89c759cbe6395354429e6e72962797ad2e7a5ee64 and K2b
  383d082bfca485a70a82e450376be94f465b93d030dd4e3c53ae2875adbcb781; the blob registry
  0b489c9bfc8db326a93dac7d37ab51f94b2979811fc3b1c1c7147fa47fb46f4b. `kernel/records/INDEX.md` lists them.
- **The demo.** `demo/dxsqrt32/` holds the kernel shaders over the header, the runner, the study gate with its pins,
  the reference hash list and the blob and stream sha256; no binary and no run record. Its blob comparison and its
  DXIL check are steps a reader runs on Windows with DXC; CI runs neither. The runner prints the reader's own
  adapter, driver and OS build, and no line of the authors' runs ships.

## What it does not show

- No proof of a run. The device runs are a certificate of those runs on that device, driver and compiled shader:
  not a theorem, and not a guarantee for later runs. Other GPUs, drivers and DXC releases: NOT_MEASURED; the
  exhaustive check must run again for each.
- That the header, compiled by DXC or by a C compiler, means what the model means: argued from the rendering table
  and sampled by the model check, not proved (rows B107 and B108).
- Anything about K1 and K2, about exception flags, or about a NaN's sign and payload (the kernels return 0x7FC00000
  for every NaN).
- That the statement is the right one: it is a candidate, and no reader outside the authors' model family has read
  it.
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
- **READ (full text)**: the comparison rests on the source's full text. No row of this section has this grade.
- **NOT_FOUND**: the queries listed found no prior work for the point named.
- **ARGUED**: the authors' inference, with no source behind it.
- **MEASURED**: a count or a text search made by the authors on the folder's own files, or a reading of a run's
  console, named by its sha256.

Every reading of a source is that of agents of the authors' model family, made on 2026-11-29 through the summaries of
fetched pages and search engines; no paper's full text was read and no PDF was fetched. The "what it is" line of each
row was read from the file it describes. "Nearest" means the nearest work the search found, not the nearest work that
exists. Each row names its sources; the authors' list of the sources, with what each supports, is kept
outside this tree.

### Index

<details>
<summary>Index of the rows: 32 required rows, then 3 rows beyond them</summary>

| ID | Primitive (file) | Nearest prior work found | Grade |
|---|---|---|---|
| S1 | Reading a pattern (`dx_val`, `dx_core`) | Flocq's Bits and Binary | READ (summary) |
| S2 | The answer (`dx_answer`, `RN32`) | Flocq's FLT, Round_NE, `Bsqrt_correct` | READ (summary) |
| S3 | Independence of the proposal (`DX_INDEPENDENT`) | CompCert's validated oracles; bounded corrections | READ (index), READ (summary) |
| S4 | The claims about the kernels (`DX_A`) | ACL2 proofs of two processors' square roots; HOL Light proofs of a processor library's | READ (summary) |
| S5 | One answer pattern (`DX_ANSWER_UNIQUE`) | Flocq's Bits round trip | READ (summary) |
| S6 | Named steps and the defined subset (`DX_NORM3_PARTS`, `DX_CORE_IN_DEFINED_SUBSET`) | C and Direct3D shift rules | READ (summary) |
| S7 | The proposal's operand (`DX_CANON_EXACT`) | Direct3D's flush rule; an LLVM GPU backend's scaling | READ (summary) |
| S8 | Which proposals are accepted (`dx_clampQ` and three statements) | Tuckerman's test; MPFR's window | READ (summary) |
| S9 | Inputs outside the core (`DX_POLICY_SPEC`) | C's `sqrt` under IEC 60559; WebAssembly | READ (summary) |
| K1 | The word operations (`DXSQRT32_Kernel.v`) | CompCert's `Integers`; C and Direct3D rules | READ (summary) |
| K2 | Normalisation (`norm3`) | fdlibm's even scaling; `e_sqrtf.c` | READ (summary) |
| K3 | K1b's restoring root (`step`, `pairs_of`, `k1b_q`) | fdlibm; digit-by-digit roots; Ercegovac and Lang | READ (summary) |
| K4 | Rounding by one extra bit (`(Y + 1) >> 1`) | `e_sqrtf.c`'s nearest branch; OEIS A000194; Flocq's location | READ (summary), ARGUED |
| K5 | The proposal's pattern (`canon`) | Flocq's `join_bits` | READ (summary) |
| K6 | K2b's exact decision (`k2b_decide`) | Tuckerman; musl `sqrtf`; an LLVM GPU backend; Juffa; Monniaux and Pain | READ (summary) |
| K7 | The two kernels (`is_core`, `policy`, `k2b_core`, `sqrt32_k1b`, `sqrt32_k2b`) | Ziv's strategy; GPU precision rules | READ (summary), READ (index) |
| G1 | The core header (`dxsqrt32_core.h`) | Fiat Cryptography's printers; KaRaMeL | READ (summary) |
| G2 | One description, two printers (`g1.py`) | Sail; Lem; Cogent; Jasmin | READ (summary) |
| D1 | The decoding copy (`DXSQRT32_Dec.v`) | Flocq's Bits; the tier's `bits32` | READ (summary), MEASURED |
| P1 | Words and normalisation (`DXSQRT32_Words.v`, `DXSQRT32_Norm.v`) | Midpoint results for sqrt; Flocq's parity test | READ (summary), MEASURED |
| P2 | The root by induction (`DXSQRT32_Root.v`) | Coq's `Pos.sqrtrem`; Nuprl; Isabelle; GMP proofs | READ (summary), MEASURED |
| P3 | The decision as integers (`DXSQRT32_Decide.v`) | Monniaux and Pain; a Why3 GMP proof | READ (summary) |
| P4 | Values and rounding (`DXSQRT32_Val.v`, `DXSQRT32_Round.v`) | Flocq's `Bsqrt_correct`, `Fsqrt_core_correct` | READ (summary), MEASURED |
| P5 | Assembly (`DXSQRT32_Indep.v`, `DXSQRT32_Main.v`, `DXSQRT32_Closed.v`) | CompCert's validators; Newton-Raphson square-root proofs | READ (index), READ (summary), MEASURED |
| C1 | The sampled model check (`modelcheck.c`, `DXSQRT32_ModelCheck.v`) | Coq's primitive-float test suite; differential testing | READ (summary), MEASURED |
| C2 | The CI step (`mc_ci.sh`) | Reproducible Builds | READ (summary) |
| C3 | The identity check (`Identity.v`) | Lean's Comparator | READ (summary) |
| C4 | The nine plants (`gate.json`, `plants/`) | Mutation testing | READ (summary), READ (secondary) |
| X1 | Axiom `Classical_Prop.classic` | Coq standard library | READ (summary) |
| X2 | Axiom `FunctionalExtensionality.functional_extensionality_dep` | Coq standard library | READ (summary) |
| X3 | Axiom `ClassicalDedekindReals.sig_forall_dec` | Coq standard library reals | READ (summary) |
| X4 | Axiom `ClassicalDedekindReals.sig_not_dec` | Coq standard library reals | READ (summary) |

Beyond the required rows:

| ID | Subject | Nearest prior work found | Grade |
|---|---|---|---|
| T1 | The virtual machine (`vm_compute` in two files) | Gregoire and Leroy 2002 | READ (index), MEASURED |
| E1 | The tie of the compiled DXIL to the recorded runs | DXIL validator hashing; Reproducible Builds | READ (summary) |
| E2 | Other GPU platforms' square roots | OpenCL; CUDA; Vulkan | READ (summary) |

</details>

Not a row: the files of the demo, `demo/dxsqrt32/` (the kernel shaders, the runner, the study gate and its pins,
the hash lists, the blob comparison and the DXIL check), which are outside the folder; row E1 describes what
the blob comparison measured.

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
  Coq", ARITH 2011, pp. 243-252. CompCert's floating-point work (S. Boldo, J.-H. Jourdan, X. Leroy, G. Melquiond,
  "Verified Compilation of Floating-Point Computations", J. Automated Reasoning 54(2):135-163, 2015) concerns the
  compilation of floating-point code; only its record was read, so whether it uses Flocq's `Bits` was not read.
- **What differs.** Nothing: Flocq's functions are used as they are. The trust that `b32_of_bits` is IEEE 754's
  binary32 decoding is the trust every user of Flocq carries; the statement's header names it (WHAT IT TRUSTS). The
  `Bits` page states no theorem against the standard's text. The pages read are Flocq's current online
  documentation, not Flocq 4.2.1's; whether 4.2.1's definitions read the same was not checked (NOT_MEASURED).
- **Grade.** READ (summary) for the two Flocq pages; READ (index) for both papers.

#### S2. The answer

- **What it is.** `dx_answer b r := 0 < r < 2139095040 /\ dx_val r = RN32 (sqrt (dx_val b))`, where `RN32` is the
  notation of `f32/F32_Statement.v`, `round radix2 (FLT_exp (-149) 24) ZnearestE`. So r is a positive finite
  pattern whose value equals Flocq's binary32 round-to-nearest-even of the exact square root of b's value, in the
  binary32 format with gradual underflow and no upper bound.
- **Nearest prior work.** Flocq's `Core.FLT` (`FLT_exp e = Z.max (e - prec) emin`, the format with gradual
  underflow) and `Core.Round_NE` (`ZnearestE`; `round_NE_pt` gives `Rnd_NE_pt` for every x under the hypothesis
  `Exists_NE`, with `Valid_exp`). `Core.FLT` declares the instance `exists_NE_FLT : (Z.even beta = false \/
  (1 < prec)%Z) -> Exists_NE beta FLT_exp`. Flocq's `Binary.Bsqrt` and `Bsqrt_correct`: `B2R (Bsqrt sqrt_nan m x) =
  round radix2 fexp (round_mode m) (sqrt (B2R x))`, with conjuncts on `is_finite` and the sign. `Binary.Bsqrt` goes
  through `BinarySingleNaN.Bsqrt`, whose positive finite case calls `Bsqrt_valid`, which binds the result of
  `SFsqrt_core_binary` (a function of Coq's `Floats.SpecFloat`); whether that core is `Calc.Sqrt.Fsqrt_core` was not
  read. `Calc.Sqrt.Fsqrt_core` is Flocq's generic-radix core: it shifts the significand to an even exponent, takes
  `Z.sqrtrem` and returns a location.
- **What differs.** The right side is `Bsqrt_correct`'s right side at binary32 and ties to even (ARGUED from the
  two texts). The statement is not written through `Bsqrt`: what it is about is a model on 32-bit words. No file of
  the folder names `Bsqrt`, `Fsqrt`, `Z.sqrt`, `Z.sqrtrem` or `Pos.sqrtrem` (MEASURED: a text search of the folder's
  14 top-level `.v` files, the header, `g1.py`, `modelcheck.c` and `mc_ci.sh`; 0 matches). With no upper bound,
  overflow is not modelled. That the result is finite is the first conjunct, r below 0x7F800000. `Exists_NE` holds
  for binary32's `FLT_exp` by `exists_NE_FLT`, since prec = 24 > 1 (ARGUED).
- **Grade.** READ (summary); ARGUED for the equality of the right sides and for the instance's hypothesis at
  binary32; MEASURED for the text search.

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
- **Nearest prior work.** Translation validation with an untrusted oracle and a verified checker, correct whatever
  the oracle outputs: J.-B. Tristan, X. Leroy, "Formal verification of translation validators: a case study on
  instruction scheduling optimizations", POPL 2008, pp. 17-27; S. Rideau, X. Leroy, "Validating register allocation
  and spilling", CC 2010, pp. 224-243. CompCert's `Allocation` module is "Register allocation by external oracle and
  a posteriori validation", and its checks return `None` on failure. Corrections of an approximation that assume a
  bound on it: L. M. Dutton, C. K. Anand, R. Enenkel, S. M. Mueller, "Inexactness and Correction of Floating-Point
  Reciprocal, Division and Square Root", arXiv:2404.00387, 2024: it corrects approximations "even ones with slightly
  lower than target precision".
- **What differs.** The shape of the theorem is the same: correct for any oracle output. In CompCert a failed check
  aborts compilation, so the guarantee is soundness when the check passes. Here the failure branch computes the
  answer exactly, so the function is total and the theorem is an equality of outputs for every proposal. The
  oracle here is one floating-point hardware operation inside a GPU kernel. Every correction the search found
  assumes a precision for the approximation; this one assumes none (row K6). A bound-free correction theorem was
  searched for and not found (N7).
- **Grade.** READ (index) for the two papers; READ (summary) for the `Allocation` page and the Dutton et al.
  abstract; ARGUED for the comparison; MEASURED for the assumptions (the console with the run's file).

#### S4. The claims about the kernels

- **What it is.** `DX_A`: `DX_K1B_CORRECT` (for every core b, K1b's output is an answer), `DX_K2B_DECIDE_SOUND`
  (when the decision accepts a word h, the pattern built from its result is an answer), `DX_K2B_ANY_PROPOSAL` (for
  every core b and every word h, K2b's output is an answer) and `DX_DECIDE_OK_BIT` (the decision's second component
  is 0 or 1 for all integers).
- **Nearest prior work.** Machine-checked IEEE compliance of square root on every input, for hardware and
  microcode: D. M. Russinoff, "A Mechanically Checked Proof of IEEE Compliance of the Floating Point Multiplication,
  Division and Square Root Algorithms of the AMD-K7 Processor", LMS J. Comput. Math. 1 (1998) 148-200 (ACL2, RTL
  models); D. M. Russinoff, "A Mechanically Checked Proof of Correctness of the AMD K5 Floating Point Square Root
  Microcode", Formal Methods in System Design 14(1) (1999) 75-125 (the title as the DOI registry gives it; the
  author's page gives a variant title), where the IEEE statement is turned into "an equivalent formulation,
  expressed in terms of rational arithmetic" (the author's page). For software: J. Harrison, "Formal verification of
  square root algorithms", Formal Methods in System Design 22 (2003) 143-153 (HOL Light; square-root algorithms of a
  processor vendor's mathematical software); A. W. Appel, Y. Bertot, "C floating-point proofs layered with VST and
  Flocq", J. Formalized Reasoning 13(1) (2020) 1-16 (a Newton square root in C, verified through VST).
- **What differs.** Those are hardware or microcode proofs, CPU library code that starts from a seed with a known
  error bound, or a Newton iteration with an accuracy bound (about 3 * 2^-23 by a search summary of the paper, which
  was not read). Here the subject is a software kernel for GPU compute shaders, modelled on 32-bit words, and the
  claim is equality of values with Flocq's binary32 round-to-nearest-even of the exact square root on every positive
  finite pattern, for K2b with every proposal word. A machine-checked binary32 square root built from an integer
  bit-by-bit root was searched for and not found (N5).
- **Grade.** READ (index) for the 1999 paper's citation; READ (summary) for the abstracts of Russinoff's two papers
  and of the Harrison and Appel-Bertot papers.

#### S5. One answer pattern

- **What it is.** `DX_ANSWER_UNIQUE`: on a core b, at most one pattern is an answer. With `DX_K1B_CORRECT` there is
  exactly one, so "is an answer" becomes an equality of patterns.
- **Nearest prior work.** Flocq's `Bits` round-trip theorems (S1), from which the encoding of a finite datum is
  one-to-one; Flocq's `round` is a function, so the rounded value is unique.
- **What differs.** Little: the uniqueness of the pattern is proved directly on the positive finite patterns
  (`dxv_inj` and `dxv_unique` in `DXSQRT32_Val.v`), so that the answer can be compared bit for bit with a measured
  output stream.
- **Grade.** READ (summary).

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
  size gives 0 (row K1).
- **What differs.** The statement names the words that stand for the shift amounts and the `fbh` argument that depend on
  the input, and proves their ranges on the core, where C and HLSL agree (ARGUED for the correspondence). Off that
  subset the model makes its own choice: the
  amount is taken modulo 32, which matches Direct3D's masking, not C, and `fbh 0` is 2^32 - 1. The other amounts
  are not stated: eighteen are numbers written in the text, and the loop's 2 i - 24 runs over [0, 22].
- **Grade.** READ (summary); ARGUED for the comparison.

#### S7. The proposal's operand

- **What it is.** `DX_CANON_EXACT`: on a core input, the value of the pattern `canon P` is exactly P * 2^22. That
  pattern is the one whose square root the device is asked for.
- **Nearest prior work.** Direct3D 11's floating-point rules flush denormals to sign-preserved zero on input and
  output of floating-point operations (Microsoft, "Floating-point rules (Direct3D 11)"). Vulkan lets denormal inputs
  of a shader be flushed by default (Vulkan specification, "Vulkan Environment for SPIR-V"). An LLVM GPU backend
  scales inputs below 2^-96 by 2^32 before the hardware square root and the result by 2^-16 (M. Arsenault, LLVM
  review D158129, "AMDGPU: Correctly lower llvm.sqrt.f32", 2023).
- **What differs.** The operand handed to the device is a normal number in [2^46, 2^48), and its value is
  proved. So a device's flush of subnormal inputs cannot reach the proposal (ARGUED: the statement says nothing of
  the device). Correctness does not depend on that, since K2b's output is K1b's for every proposal word (S3).
- **Grade.** READ (summary); ARGUED.

#### S8. Which proposals are accepted

- **What it is.** `dx_clampQ h`: the proposal's pattern less 0x4A800000, modulo 2^32, clamped into
  [2^23, 2^24 - 1]. `DX_K2B_DECIDE_ACCEPTS`: the decision accepts h exactly when the clamped Q is within one step of
  the answer's significand. `DX_K2B_DECIDE_ACCEPTS_IN_WINDOW` says the same for the raw proposals 0x4B000000 to
  0x4B7FFFFF, where the clamp changes nothing. `DX_K2B_CLAMP_DISCLOSED` gives two computed acceptances: h = 0 at
  b = 0x007FFFFF, and h = 0x4A800000 at b = 0x3F800000. Both proposals are far from the answer and are accepted
  because of the clamp (arithmetic on these numbers; not stated, as the statement's header says).
- **Nearest prior work.** Tuckerman's rounding test: a guess g to sqrt(x) is rounded to nearest if and only if
  g(g - mu) < x <= g(g + mu), mu one ulp, as P. Markstein and A. H. Karp's US Patent 5,671,170 (1997) states it.
  The patent attributes the test to P. W. Markstein, "Computation of elementary functions on the IBM RISC
  System/6000 processor", IBM J. Res. Develop. 34(1) (1990) 111-119. GNU MPFR's `mpfr_sqrt1` takes a window from its
  own approximation ("the exact square root is in [r0, r0 + 7]") and corrects upwards.
- **What differs.** Here the accepted set is a theorem for every 32-bit word h. At mu = 1 Tuckerman's inequality is
  the window -Q < R <= Q (R = X - Q^2) in which the decision returns Q (ARGUED: a one-line rearrangement). The
  decision also accepts the two neighbouring windows, so it accepts when -3Q + 3 <= R <= 3Q + 2 and then returns
  Q - 1, Q or Q + 1 (row K6). The clamp's effect on far proposals is disclosed by two computed cases instead of being
  hidden in the proof.
- **Grade.** READ (summary) for the patent page, whose text the summarizer called garbled by OCR; READ (secondary)
  for Markstein 1990, through the patent; READ (summary) for MPFR; ARGUED for the rearrangement and for the
  distance of the two disclosed proposals.

#### S9. Inputs outside the core

- **What it is.** `DX_POLICY_SPEC`: on every pattern outside the core, and for every integer h, both kernels return
  the input itself for +0, -0 and +infinity, and 0x7FC00000 for every other pattern: every NaN, -infinity and every
  negative pattern that is not zero.
- **Nearest prior work.** C's `sqrt` when the implementation supports IEC 60559: "If the argument is +inf or +-0,
  it is returned, unmodified" (cppreference, `sqrt`; its infinity and plus-minus signs transliterated here); below
  -0 it raises `FE_INVALID` and returns NaN; a NaN gives NaN. WebAssembly's `fsqrt` returns a zero as it is and
  +infinity as +infinity, and a nondeterministic NaN for negative inputs. In its deterministic profile "only
  positive canonical NaN outputs are produced", and the canonical payload has its most significant bit set and
  every other bit clear (WebAssembly core specification, "Numerics" and "Values").
- **What differs.** The zero and infinity cases are the same. For a NaN input the kernels keep neither its sign nor
  its payload, and no exception flag is modelled. 0x7FC00000 is the positive binary32 NaN with that canonical payload
  (ARGUED from the encoding; the WebAssembly page does not print the pattern). IEEE 754's own text was not read: it
  is sold.
- **Grade.** READ (summary); ARGUED for the pattern.

</details>

### The model and its kernels

<details>
<summary>K1 to K7: the definitions of DXSQRT32_Kernel.v (seven rows)</summary>

#### K1. The word operations

- **What it is.** `W` (2^32), `u32`, `add`, `sub`, `mul`, `shl`, `shr`, `band`, `bor`, `ltu`, `geu`, `eqw`, `sel`
  and `fbh` on Coq's integers `Z`. The results of `u32`, `add`, `sub`, `mul` and `shl` are reduced modulo 2^32, a
  shift amount is taken modulo 32, `fbh v` is `Z.log2 v` and 2^32 - 1 at 0, and the comparisons give the word 1 or
  0. They are defined on every integer.
- **Nearest prior work.** CompCert's `lib/Integers.v`: machine integers modulo 2^N, a record of a `Z` value and a
  proof that it lies in range. `add`, `sub` and `mul` are wrapped by `repr`, and `shl` is
  `repr (Z.shiftl (unsigned x) (unsigned y))` with the amount not reduced (the first 100,000 characters of the page).
  The C and Direct3D shift rules of row S6.
- **What differs.** Plain functions on `Z` with no record type and no proof field. They compute with `vm_compute`
  and are opened by `lia`. The shift amount is taken modulo 32 (Direct3D's choice, not CompCert's or C's), and
  `fbh 0` is 2^32 - 1. That this is HLSL's `firstbithigh` at 0 is read in `g1.py`'s row 16; no Microsoft page for
  it was read. The C shim is undefined there.
- **Grade.** READ (summary); ARGUED.

#### K2. Normalisation

- **What it is.** `norm3 b`: the exponent field ex, the fraction fr, nz (ex not 0), m0 = fr | (nz << 23),
  z = 23 - fbh m0, M = m0 << z, Eb = ex + 151 - nz - z, par = Eb & 1. It returns
  (P, E) = (M << (2 - par), (Eb >> 1) - 13 + par), with P in [2^24, 2^26), and
  m0 2^(max(ex, 1) + 126) = P 2^(2E) (`dxn_core` in `DXSQRT32_Norm.v`, a statement about integers). The value of b
  is P 2^22 4^(E - 149) by `dxm_val_core` in `DXSQRT32_Main.v`, through `dxv_core_val` in `DXSQRT32_Val.v`.
- **Nearest prior work.** fdlibm's `e_sqrt.c` scales the input by an even power of two into [1, 4) (Sun
  Microsystems, 1993, version 1.3 95/01/18). Its float version `e_sqrtf.c`, as shipped in musl v0.8.0, doubles the
  mantissa when the exponent is odd and then shifts once.
- **What differs.** The same parity move, on 32-bit words with no floating-point operation. Subnormal inputs take
  the same path, through `firstbithigh`. The integer identity between the input's fields and (P, E) is proved
  (`dxn_core`), and the identity between the input's value and (P, E) is proved from it (`dxm_val_core`).
- **Grade.** READ (summary); ARGUED.

#### K3. K1b's restoring root

- **What it is.** `step`: rem1 = (rem << 2) | pair, t = (Y << 2) | 1, ge = (rem1 >= t), Y' = (Y << 1) | ge,
  rem' = rem1 - (t & (0 - ge)). This is a restoring step with the comparison turned into a mask, so the step has
  no branch. `pairs_of P`: the 12 bit pairs of P's low 24 bits, then 12 zero pairs. `k1b_q P` folds `step` over
  them from (1, (P >> 24) - 1), the top pair already taken, and returns (Y + 1) >> 1. `k1b_core` adds E << 23.
- **Nearest prior work.**
  - fdlibm's `e_sqrt.c`: bit by bit with integer arithmetic, slow but portable (the comment's words, not quoted),
    one result bit per step with a moving bit, then one more bit and a decision from that bit and the remainder.
  - Its float version `e_sqrtf.c` (float conversion by Ian Lance Taylor, Cygnus Support; musl v0.8.0): a moving bit
    from 0x01000000, about 25 passes, one extra rounding bit.
  - The textbook digit-by-digit root in base 2 (Wikipedia, "Integer square root" and "Square root algorithms",
    which cite M. Guy, "Fast integer square root by Mr. Woo's abacus algorithm", 1985).
  - H. S. Warren, Jr., Hacker's Delight, section 11-1 "Integer Square Root". Only a search summary of the section
    was seen; the routine's text was not read (HTTP 403, N6).
  - M. D. Ercegovac, T. Lang, Digital Arithmetic, chapter 6 "Square Root by Digit Recurrence", and their 1994
    monograph Division and Square Root: Digit-Recurrence Algorithms and Implementations (Kluwer). They treat
    hardware: redundant digit sets, digit selection from estimates, higher radix.
  - J.-M. Muller et al., Handbook of Floating-Point Arithmetic, 2nd ed., 2018. Its page shows no table of contents,
    and no square-root text was read.
- **What differs.** Radix 2, non-redundant and restoring, as a fixed fold of 24 steps over an explicit list, with
  no data-dependent branch, on 32-bit words throughout. K1b has no floating-point operation. fdlibm's routines
  test the rounding mode with floating-point operations and raise inexact; K1b does neither.
- **Grade.** READ (summary) for fdlibm, musl and Wikipedia; READ (secondary) for Guy 1985; READ (summary) from a
  search engine only for Hacker's Delight, Ercegovac and Lang, and Muller's books. The Hacker's Delight routine's
  text was not read (N6).

#### K4. Rounding by one extra bit

- **What it is.** The last line of `k1b_q`: `shr (add Y 1) 1`, with Y = floor(sqrt(4X)) carrying one bit beyond the
  24-bit significand.
- **Nearest prior work.**
  - `e_sqrtf.c`'s nearest branch: if the remainder is not 0 and the mode is to nearest, q += (q & 1), then the
    result is q >> 1.
  - OEIS A000194, "n appears 2n times, for n >= 1; also nearest integer to square root of n": its program lines
    give a(n) = (sqrtint(4*n) + 1)\2 (PARI; C. R. Greathouse IV, Jun 08 2020) and a(n) = ceil(sqrtint(4*n) / 2)
    (PARI; M. Somos, Feb 11 2004). That is round(sqrt n) = (floor(sqrt(4n)) + 1) >> 1, stated as a program, with no
    proof on the page.
  - Flocq's `Fsqrt_core` takes the location from the remainder r (exact when r = 0, otherwise below or above as
    r <= q or not).
- **What differs.** In round to nearest, `e_sqrtf.c`'s float path computes the same function as (q + 1) >> 1. With
  a remainder that is not 0, q += q & 1 followed by >> 1 equals (q + 1) >> 1; with a zero remainder q is even, so
  q >> 1 = (q + 1) >> 1 (ARGUED, not checked by a run). So K1b's rounding is that branch with the remainder test
  and the mode test removed. Removing the remainder test is possible because there is no tie (row P1). The identity
  itself is OEIS A000194's program line; here the rounding is proved, for the radicands K1b meets, as part of
  `dxr_k1b` (row P2; ARGUED that the lemma covers the identity on that range).
- **Grade.** READ (summary) for the code and for OEIS A000194; ARGUED for the equivalence and for the lemma's reach.

#### K5. The proposal's pattern

- **What it is.** `canon P = (P >> (1 + hi)) + ((172 + hi) << 23)` with hi = P >> 25: the binary32 pattern of
  P * 2^22, for the P that `norm3` gives (even, and a multiple of 4 from 2^25 on). Its value is the theorem
  `DX_CANON_EXACT` (S7).
- **Nearest prior work.** Flocq's `join_bits`, which packs sign, fraction and exponent (S1).
- **What differs.** A two-term integer formula valid on this range only, whose value is proved, so the device is
  asked about an exact normal number.
- **Grade.** READ (summary); ARGUED.

#### K6. K2b's exact decision

- **What it is.** `k2b_decide P h`. Q is h - 0x4A800000 modulo 2^32, clamped into [2^23, 2^24 - 1]. Q^2 is built
  as two 32-bit words from Q's 16-bit halves (q1 below 2^8) with a carry, and X = P 2^22 is split into two words.
  R = X - Q^2 is taken modulo 2^64 with a borrow, and U = R + 3Q - 3 modulo 2^64. The proposal is accepted (ok = 1)
  exactly when the high word of U is 0 and its low word is below 6Q, that is when -3Q + 3 <= R <= 3Q + 2. The result
  is Q - [U < 2Q - 2] + [U >= 4Q - 2]: Q - 1 when R <= -Q, Q when -Q < R <= Q, and Q + 1 when R > Q, each time the
  integer nearest sqrt X (`DXSQRT32_Decide.v`, its header and `dxc_near_m1`, `dxc_near_0`, `dxc_near_p1`).
- **Nearest prior work.**
  - Tuckerman's test as the Markstein and Karp patent states it (row S8). Markstein 1990 (title in row S8): on the
    processor it treats, the square root is done in software by Newton-Raphson with fused multiply-add, and
    Tuckerman rounding decides the last bit (a search summary; no page of the paper could be read).
  - musl's current `sqrtf`: a table seed, two Goldschmidt iterations in 32-bit fixed point, then an exact integer
    residual d0 = (m << 16) - s*s that picks s or s + 1.
  - GNU MPFR's `mpfr_sqrt1`: an approximate integer root r0, then a loop on the remainder until
    0 <= remainder <= 2 r0.
  - An LLVM GPU backend (M. Arsenault, review D158129, "AMDGPU: Correctly lower llvm.sqrt.f32", 2023) lowers
    `llvm.sqrt.f32` to an expansion, not to the raw instruction alone. When f32 denormals must be handled, the
    expansion takes the hardware square root, its neighbours by -1 and +1 on the integer bit pattern, and two FMA
    residuals that choose among them; otherwise it refines a hardware reciprocal-square-root estimate with FMAs; with
    approximate functions allowed it emits the raw instruction, whose code comment reads "Instruction is 1ulp but
    ignores denormals." Which branch is taken by default was not read, and two summaries of the page differ on it
    (the first 100,000 of 245,199 characters; the code was not read line by line).
  - N. Juffa, "Performance tweak for single-precision square root" (a vendor's developer forum, 25 Mar 2021): a
    hardware reciprocal-square-root estimate, one FMA residual and one FMA correction, a fast path for arguments in
    [2^-102, 2^128) and a slow path for the rest. The post calls the result correctly rounded for non-exceptional
    cases and reports "an exhaustive test with both `ftz=true` and `ftz=false`": a measurement, not a proof.
  - D. Monniaux, A. Pain, "Formally verified 32- and 64-bit integer division using double-precision floating-point
    arithmetic", arXiv:2207.08420, 2022. A floating-point reciprocal gives a quotient, an integer remainder corrects
    it, and the proof is in Coq on Flocq, "without introducing any new axiom". It assumes a correctly rounded
    single-precision reciprocal.
- **What differs.** The residual here is exact in 64-bit integer arithmetic built from 32-bit operations: no
  floating-point product and no FMA. There is no refinement step; one device operation gives the proposal. Any
  32-bit word is clamped, a NaN, a negative value and an out-of-range word included. A proposal more than one step
  away runs K1b's steps, and the outcome is proved equal to K1b's for every word. The LLVM expansion is the nearest
  found. Its residuals are floating-point FMA products, its neighbour branch rests on the hardware result being
  within one step (ARGUED from the summary), and the summaries read show no integer fallback. Juffa's evidence is an
  exhaustive measurement of one sequence on one vendor's devices, as the earlier study's device evidence for K1b and
  K2b is a measurement (row E1); what is proved here is the Coq model's output for every proposal word, and nothing
  about a device. Monniaux and Pain's correction is proved under the approximation's error bound and corrects in one
  direction.
- **Grade.** READ (summary), the LLVM review with the disagreement stated; READ (secondary) for Markstein 1990;
  ARGUED for the comparison with Tuckerman's test and for the LLVM branch's assumption.

#### K7. The two kernels

- **What it is.** `is_core b = ltu (sub b 1) 0x7F7FFFFF` and `policy` (the output off the core). `k2b_core`
  decides on the proposal and, when it is not accepted, uses K1b's root. `sqrt32_k1b` and `sqrt32_k2b` choose
  between the core and the policy. In the header, the proposal is `S1_HINT(s1_canon(P))`, the device's square root
  of the pattern `canon P` in HLSL.
- **Nearest prior work.**
  - Ziv's strategy: a simple test decides whether an approximation suffices, and otherwise the value is
    recomputed more accurately (A. Ziv, "Fast evaluation of elementary mathematical functions with correctly rounded
    last bit", ACM TOMS 17(3):410-423, September 1991, as F. de Dinechin, C. Lauter, J.-M. Muller and S. Torres
    describe it in "On Ziv's rounding test", ACM TOMS 39(4), 2013).
  - Why the device's own square root can only be a proposal. In Microsoft's "Floating-point rules (Direct3D 11)" the
    0.5 ULP requirement "applies only to addition, subtraction, and multiplication", and "sqrt and rcp have 1 ULP
    tolerance". The shader-assembly `sqrt` says "Precision is 1 ulp", and the Direct3D 11.3 functional
    specification, section 3.1.3.2, says the same.
- **What differs.** Ziv's test is a floating-point inequality that needs an error bound, and its fallback
  recomputes at higher precision. K2b's test is an exact integer comparison that needs no bound, and its fallback is
  an exact integer root, so both paths give the same pattern (S3). On a device that keeps the 1 ULP tolerance the
  fast path would always accept (ARGUED from the rule; that is a rule, not a measurement). DXIL's own text for its
  `Sqrt` operation was not read, and no page read says that the Direct3D 11 rules bind Direct3D 12 (N9).
- **Grade.** READ (index) for Ziv 1991 and for de Dinechin et al. 2013; READ (secondary) for what Ziv's test does
  (a search summary of the 2013 paper); READ (summary) for the Direct3D pages; ARGUED.

</details>

### The header and its generator

<details>
<summary>G1 and G2: dxsqrt32_core.h and g1.py (two rows)</summary>

#### G1. The core header

- **What it is.** `dxsqrt32_core.h`: one text compiled as HLSL 2021 by DXC (`-HV 2021`) and as C99 or later by GCC
  or Clang (the C branch uses `__builtin_clz`). All arithmetic is on unsigned 32-bit integers, truth values aside:
  no signed arithmetic, no division, no remainder. The including file defines `S1_HINT(p)`. In HLSL it is
  `asuint(sqrt(asfloat(p)))`, K2b's one floating-point operation; K1b has none. Its macro blocks give `SEL` as
  HLSL's `select` and as C's `?:`. Its comment says what is stated, and of what: the statement is about the Coq
  model, not this text.
- **Nearest prior work.** Fiat Cryptography (A. Erbsen, J. Philipoom, J. Gross, R. Sloan, A. Chlipala, "Simple
  High-Level Code For Cryptographic Arithmetic - With Proofs, Without Compromises", IEEE S&P 2019). Its README says
  only the Bedrock2 backend has proofs about its internal syntax, that even its conversion to strings is not proved,
  and that the C, Rust, Go, Java and Zig backends have none. KaRaMeL, which compiles Low* to readable C; its README
  says the compilation is formalised on paper (arXiv:1703.00053). On GPUs, the round-to-nearest square root found
  was a compiler lowering or a hand sequence (row K6).
- **What differs.** One text serves a shading language and C. Its tie to the Coq model is a byte comparison of one
  generator's two prints, a rendering table whose agreement conditions are argued, and a sample of 4,105 cases
  compiled as C (G2, C1), not a proof. HLSL's expansion of the macros is not run by the sample. The compiled DXIL is
  tied to the recorded device runs by a blob comparison (E1).
- **Grade.** READ (summary).

#### G2. One description, two printers

- **What it is.** `g1.py`: the kernels described once as expression trees (its section 2), and two printers. The
  printers read a rendering table of 30 rows (23 node rows and 7 construct rows) and six printer rules, P1 to P6. Each
  row gives its Coq form, its header form, why the two agree on 32-bit words, and the condition under which they do.
  `g1.py table` prints all of it. The printers refuse a description that breaks a condition they can test. The gate
  compares `DXSQRT32_Kernel.v` and `dxsqrt32_core.h` with what `g1.py` prints, byte for byte. Its header says what
  the comparison shows: the two files come from one description through the table. It also says what it does not
  show: that a row is right. That the table exists and says what it says is READ; that each row's Coq and header
  texts mean the same under its condition is ARGUED (read, not proved).
- **Nearest prior work.**
  - Sail: one ISA specification from which theorem-prover definitions (Coq, Isabelle, HOL4) and C or OCaml
    emulators are generated (A. Armstrong et al., "ISA Semantics for ARMv8-A, RISC-V, and CHERI-MIPS", PACMPL 3
    (POPL), 2019).
  - Lem: one source to OCaml, Coq, HOL4, Isabelle/HOL and LaTeX (D. P. Mulligan, S. Owens, K. E. Gray, T. Ridge,
    P. Sewell, ICFP 2014).
  - Alternatives to an unverified printer: Jasmin, whose compiler is verified in Coq; Cogent ("Code and Proof
    Co-Generation", its README's title; its directory lists Isabelle/HOL theories for Cogent-C refinement; the paper,
    L. O'Connor et al., ICFP 2016, was read at index level only); CompCert's `clightgen` with VST, which imports C
    into Coq; SAW, which "provides the ability to reason about formal models describing the denotation of programs"
    (its README); Vellvm, a Coq semantics of LLVM IR (Y. Zakowski et al., PACMPL 5 (ICFP), 2021).
- **What differs.** The shape of Sail and Lem: one description, unverified translations to a prover and to
  executable code. Neither README claims its translators are proved. Here the scope is two kernels, the
  description is a Python program outside Coq, and every rendering choice is a printed table row with its
  condition. The Coq proofs are about a printed file. The trusted gap is the table's rows on both sides, checked by
  the sample and by the earlier device runs, not proved. Of the alternatives, the nearest with a proof of the link
  is Cogent.
- **Grade.** READ (summary); ARGUED for the rows' agreement; READ (index) for the Cogent and Vellvm papers; READ
  (summary) from a search engine only for `clightgen`.

</details>

### The decoding copy

<details>
<summary>D1: DXSQRT32_Dec.v (one row)</summary>

#### D1. The decoding copy

- **What it is.** `DXSQRT32_Dec.v`: a marked copy of the tier's `bits32` decoding (`dxd_` prefix). It holds four
  definitions of `bits32/BITS32_Statement.v` (lines 87-90: `split32`, `join32`, `dec32`, `val32`, here `dxd_split32`,
  `dxd_join32`, `dxd_dec32` and `dxd_val32`), three of `bits32/Bits32Dec.v` (`bfa`, `dec_body` and `mant`, here
  `dxd_bfa`, `dxd_dec_body` and `dxd_mant`) and the lemmas of `bits32/Bits32Dec.v` that the proofs need, each
  marked with the lemma it repeats, under a renaming and nothing else. It reads no library of the tier, so the
  folder depends on `f32` only.
- **Nearest prior work.** Flocq's `Bits` (`split_bits`, `join_bits`, `binary_float_of_bits_aux`; S1). The tier's
  own `bits32`, which is the source of the copy and is in this tree.
- **What differs.** Nothing new: a renamed copy. The folder's gate compiles it and rechecks it with coqchk
  (MEASURED: the gate's console, listed in `kernel/records/INDEX.md`).
- **Grade.** READ (summary) for Flocq; MEASURED for the file's contents.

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
- **Nearest prior work.** Dutton, Anand, Enenkel and Mueller (arXiv:2404.00387), Theorem 9 with Lemmas 7 and 8: the
  square root of a floating-point number that is not a power of two is never the midpoint between two
  representable numbers, by an even-equals-odd argument; the paper claims no formal verification.
  C.-P. Jeannerod, N. Louvet, J.-M. Muller, A. Panhaleux, "Midpoints and exact points of some algebraic functions in
  floating-point arithmetic", IEEE Transactions on Computers (volume and year not read). fdlibm's comment that the
  result is never exactly half an ulp. Flocq's `Fsqrt_core` never returns a midpoint location: its proof compares
  4(q q + r) with 4 q^2 + 4 q + 1.
- **What differs.** Those arguments are made at the floating-point level, in prose, or inside Flocq's location
  machinery. Here the no-tie fact is a small integer parity statement in Coq. It lets K1b skip the remainder test
  (K4).
- **Grade.** READ (summary) for Dutton et al. and Flocq; READ (summary) from a search engine only for Jeannerod et
  al.; MEASURED for the lines.

#### P2. The root by induction

- **What it is.** `DXSQRT32_Root.v` (integers only). `dxr_step`: one step keeps rem = N - Y^2 and
  0 <= rem <= 2Y, with Y below 2^24. `dxr_fold`: the fold over any list of pairs in [0, 3], by induction on the list;
  after it the remainder is `dxr_ext N l` - Y1^2, where `dxr_ext N l` is N followed by the pairs l as base-4 digits.
  `dxr_pairs`: `pairs_of P` is the explicit list `dxr_L P`. `dxr_k1b`: for P in [2^24, 2^26 - 4], `k1b_q P` is the
  integer nearest sqrt(P 2^22) and lies in [2^23, 2^24). The file's header records that the bound P < 2^26 is false
  at 2^26 - 3, 2^26 - 2 and 2^26 - 1, where `k1b_q P` is 2^24; `norm3` never gives those values (read).
- **Nearest prior work.**
  - Coq's standard library `Pos.sqrtrem`: "We proceed by blocks of two digits". `sqrtrem_step` makes the same trial,
    `SqrtSpec` has `SqrtApprox` with r <= 2s, and `sqrtrem_spec` and `sqrt_spec` are proved (Coq 8.20.0,
    `BinPosDef` and `BinPos`). `Z.sqrtrem` and `Z.sqrt` are built on it: `Z.sqrtrem` matches on `Pos.sqrtrem` for a
    positive input, and `Z.sqrt` is `pos (Pos.sqrt p)` (Coq 8.20.0, `BinIntDef`).
  - Nuprl: A. Trostle and M. Bickford (2014), a constructive proof of the floor root by recursion on x / 4,
    choosing 2r or 2r + 1.
  - Isabelle: M. Eberl, "The Karatsuba Square Root Algorithm", Archive of Formal Proofs, 2024 (divide and conquer).
  - GMP's square root: Y. Bertot, N. Magaud, P. Zimmermann, "A Proof of GMP Square Root", J. Automated Reasoning 29
    (2002) 225-252 (Coq); G. Melquiond, R. Rieu-Helft, "Formal Verification of a State-of-the-Art Integer Square
    Root", 2019 IEEE 26th Symposium on Computer Arithmetic (ARITH), pp. 183-186 (Why3).
  - S. Pareth, arXiv:2601.02703, 2026: digit-by-digit roots in integer arithmetic; the abstract, as read, calls the
    proofs constructive and names no proof assistant (ARGUED: proofs in prose).
- **What differs.** Coq's `Pos.sqrtrem` has the same restoring step and the same remainder bound, proved in Coq. It
  runs on unbounded binary positives by recursion over the input's digits and has no rounding. Here the step and
  the fold are proved again on integers that model 32-bit words, over a fixed list, with the extra rounding bit;
  `Pos.sqrtrem` is not used (MEASURED, the text search of row S2). The others compute floor roots of unbounded or
  multi-precision integers.
- **Grade.** READ (summary) for Coq's library, Nuprl, Eberl and Pareth; READ (index) for the citation of the two GMP
  proofs and READ (summary) from a search engine only for their content; MEASURED for the text search and the header.

#### P3. The decision as integers

- **What it is.** `DXSQRT32_Decide.v` (integer statements). Carry and borrow lemmas (`dxc_carry`, `dxc_borrow`), the
  64-bit difference in two halves (`dxc_main`), the three windows (`dxc_near_m1`, `dxc_near_0`, `dxc_near_p1`), and
  the exports `dxc_ok_bit`, `dxc_disclosed` (by `vm_compute` on closed terms), `dxc_accepts` and `dxc_result`.
- **Nearest prior work.** Monniaux and Pain (K6): a Coq proof on Flocq, with the `gappa` tactic, of an integer
  correction after a floating-point approximation. The Why3 proof of GMP's 64-bit integer square root (Melquiond and
  Rieu-Helft, P2).
- **What differs.** Integers only: no real number, no Flocq and no `gappa` in its theorems, for every proposal word.
  The two-word arithmetic on 32-bit halves is proved directly by `lia`.
- **Grade.** READ (summary); READ (summary) from a search engine only for the Why3 proof.

#### P4. Values and rounding

- **What it is.** `DXSQRT32_Val.v` (reals): `dxv_val_dx`, `dxv_core_val` (the value of a core pattern),
  `dxv_result_val` (the value of E 2^23 + q), `dxv_canon`, `dxv_inj` and `dxv_unique`. `DXSQRT32_Round.v`
  (reals): `dxo_round`. For X in [2^46, 2^48), q the integer nearest sqrt X in [2^23, 2^24) and k >= -149,
  `RN32 (sqrt (X 2^(2k))) = q 2^k`.
- **Nearest prior work.** Flocq's `Bsqrt_correct` and `Fsqrt_core_correct`, which give `inbetween_float` for the
  exact root and then a rounding for any mode (S2). Appel and Bertot's VST and Flocq proof of a Newton square root
  (S4).
- **What differs.** `dxo_round` states directly that rounding the root of a scaled integer gives the nearest
  integer, scaled. It is proved from the integer no-tie fact, not through Flocq's square-root algorithm, which the
  folder does not call (MEASURED, S2).
- **Grade.** READ (summary); MEASURED.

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
- **Nearest prior work.** CompCert's validators (S3). Proofs of Newton-Raphson square roots for a 64-bit
  processor's library: M. A. Cornea-Hasegan, R. A. Golliver, P. Markstein, "Correctness proofs outline for
  Newton-Raphson based floating-point divide and square root algorithms", ARITH-14, 1999, pp. 96-105, and
  Harrison's HOL Light proofs (S4). Search summaries of Harrison's slides say these treat the seed as a black box
  with a documented error bound.
- **What differs.** The proof that the proposal does not matter uses no real number and no axiom. Those proofs
  depend on the seed's bound.
- **Grade.** READ (index) for Cornea-Hasegan et al.; READ (summary) for Harrison, and from a search engine only for
  the seed's bound; MEASURED for the assumptions.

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
  G. Bertholon, E. Martin-Dorel, P. Roux, "Primitive Floats in Coq", ITP 2019. Differential testing of a prover's
  model against the real code: M. Utting, B. J. Webb, I. J. Hayes, arXiv:2212.01748, 2022 (Isabelle/HOL models
  against Java). QuickChick, randomised property-based testing in Coq. Csmith (X. Yang, Y. Chen, E. Eide,
  J. Regehr, PLDI 2011). Translation validation (A. Pnueli, M. Siegel, E. Singerman, TACAS 1998).
- **What differs.** In Coq's test suite the machine operations run inside Coq's reduction. Here the compiled C runs
  outside Coq, its outputs become a Coq data file, and Coq checks the model against them. The cases are fixed, not
  random, and no proof is produced per compilation. It is a sample, not every input, and no device is involved. A
  project doing the same was searched for and not found (N14).
- **Grade.** READ (summary); READ (index) for Csmith and Pnueli et al.; MEASURED for the line and the count.

#### C2. The CI step

- **What it is.** `mc_ci.sh` (version 3) has four rows. Pin reads three sha256 from `FROZEN4.txt` (the header, the
  model and `modelcheck.c`), hashes copies and stops on any difference. Compile builds with
  `-std=c99 -pedantic-errors -O2 -Wall -Wextra -Werror` and the two sha256. Print runs the program. Compare checks
  the printed case file against the stored one, byte for byte. The script ends in one verdict line. The workflow
  `.github/workflows/mathkernel-linux.yml` runs it with GCC and clang on GitHub-hosted runners (its job `dxmc`).
- **Nearest prior work.** Reproducible Builds' definition: a build is reproducible if, given the same source code,
  build environment and build instructions, anyone can recreate bit-by-bit identical copies of the specified
  artifacts.
- **What differs.** A narrow check: the stored case file, not a binary, is what must come out identical, from any C
  compiler compatible with GCC or Clang.
- **Grade.** READ (summary).

#### C3. The identity check

- **What it is.** `Identity.v`, verbatim (its one line shown here on two):
  `Definition identity_check : MKF.dxsqrt32.DXSQRT32_Statement.DXSQRT32 :=`
  `MKF.dxsqrt32.DXSQRT32_Closed.DXSQRT32_proved.`
  then `Print Assumptions identity_check`. The kernel accepts it only if the closing theorem has the frozen
  statement's type, up to conversion, against the one statement module that both `Identity.v` and
  `DXSQRT32_Closed.v` load (the imports read; the conversion is Coq's typing, ARGUED), and coqchk rechecks it from
  the compiled file.
- **Nearest prior work.** Lean's Comparator, "a trustworthy judge for Lean proofs". It checks that the listed
  theorems prove the same statement as a trusted challenge file, use no more axioms than permitted, and are accepted
  by the Lean kernel. It builds in a sandbox. Its README says it was merged into Lean core as of v4.35.0, and the
  repository was archived on 20 October 2026.
- **What differs.** The same idea at a small scale in Coq: the definition is typed by the frozen statement's own
  name, and the gate compares the axioms with the tier's expected list. Neither shows that the statement means what
  was intended.
- **Grade.** READ (summary).

#### C4. The nine plants

- **What it is.** Nine planted files, each to be refused by a named gate row (`gate.json`):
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
  IEEE Computer 11(4), 1978, pp. 34-41 (as Wikipedia gives it).
- **What differs.** The mutants are aimed at the gate's rows, one per kind of fault, and each records what makes it
  wrong. As THEOREMS.md says of other folders, a refusal shows that the gate rejects a planted file, not that the
  plant's claim is false.
- **Grade.** READ (summary); READ (secondary) for the 1978 paper.

</details>

### The axioms

<details>
<summary>X1 to X4: the four axioms Print Assumptions shows (four rows)</summary>

The tier's expected list is these four and no other (`gate/expected-pa-flocq4.txt`). They are axioms of Coq's
standard library; the folder adds none of its own. `DX_INDEPENDENT`'s proof uses none of them (S3). Where in the
libraries each one enters was not traced for this section. The wording of each row was checked against the
Coq 8.20.0 library pages.

#### X1. `Classical_Prop.classic`

- **What it is.** The excluded middle: `forall P : Prop, P \/ ~ P`.
- **Nearest prior work.** Declared as an axiom in Coq's standard library (`Coq.Logic.Classical_Prop`).
- **What differs.** Nothing: the standard library's axiom, used as it is.
- **Grade.** READ (summary).

#### X2. `FunctionalExtensionality.functional_extensionality_dep`

- **What it is.** Two dependent functions equal at every argument are equal.
- **Nearest prior work.** Declared in Coq's standard library (`Coq.Logic.FunctionalExtensionality`). The library's
  classical reals name it (as funext) as one of their three logical axioms.
- **What differs.** Nothing: the standard library's axiom.
- **Grade.** READ (summary).

#### X3. `ClassicalDedekindReals.sig_forall_dec`

- **What it is.** For a decidable predicate on the natural numbers, either a counterexample is given or it holds
  everywhere.
- **Nearest prior work.** Declared in Coq's standard library (`Coq.Reals.ClassicalDedekindReals`). Its comment names
  funext, `sig_forall_dec` and `sig_not_dec` as what makes the lower cuts classical.
- **What differs.** Nothing: it comes with Coq's real numbers, which Flocq and the statement use.
- **Grade.** READ (summary).

#### X4. `ClassicalDedekindReals.sig_not_dec`

- **What it is.** For every proposition P, a choice between not not P and not P.
- **Nearest prior work.** The same module as X3.
- **What differs.** Nothing: it comes with Coq's real numbers.
- **Grade.** READ (summary).

</details>

### Beyond the required rows

<details>
<summary>T1, E1 and E2: the checking engine and the evidence the public text cites (three rows)</summary>

These rows are not primitives of the folder.

#### T1. The virtual machine

- **What it is.** Coq's bytecode reduction machine. `vm_compute` is called in two files: `DXSQRT32_ModelCheck.v`
  (`dx_mc_agree`) and `DXSQRT32_Decide.v` (`dxc_disclosed`) (MEASURED). Nine proof files call `lia` and two call
  `lra`. Whether those tactics' certificates are checked by the virtual machine was not read for this section.
- **Nearest prior work.** B. Gregoire, X. Leroy, "A compiled implementation of strong reduction", ICFP 2002,
  pp. 235-246 (the record).
- **What differs.** Nothing in the engine. A text search of the folder's `.v` files found no use of
  `native_compute`, primitive integers, primitive floats or primitive arrays (MEASURED; it does not cover the
  libraries they import).
- **Grade.** READ (index); MEASURED.

#### E1. The tie of the compiled DXIL to the recorded runs

- **What it is.** Outside the folder, a blob comparison, which the demo (`demo/dxsqrt32/`) ships as a step a
  reader runs on Windows with DXC and which CI does not run; its run of 2026-11-29 is not in this tree (console
  sha256 3eb99fdaed36613bffc1bc83684d7a90643fa9957eb59102aa2c9a37c3b373b9). DXC release 1.8.2502.11, at the
  options of the recorded runs (-O0), compiles the two kernel shaders over
  the header to the two DXIL blobs whose sha256 the recorded exhaustive runs name. A canary recompiles the earlier
  study's own sources to the same bytes. A plant that changes one line of the description changes K2b's blob and
  not K1b's.
- **Nearest prior work.** The DXIL validator's embedded digest: a modified-MD5 hash written after validation as weak
  tamper verification, not for security use (Microsoft hlsl-specs, INF-0004 "Validator Hashing"). The DirectX
  container's header digest and HASH part (LLVM, "DirectX Container"). Reproducible Builds' definition (C2).
- **What differs.** Here the identity is a full sha256 of the whole blob file, used to show that one DXC release at
  fixed options gives the bytes the earlier runs used. No DXC document or issue stating byte determinism was found
  (N12). What runs on the device is the driver's further compilation of the DXIL, which no hash here covers
  (ARGUED).
- **Grade.** READ (summary); ARGUED for the driver point.

#### E2. Other GPU platforms' square roots

- **What it is.** Context for K2b's design, not a primitive: what other GPU interfaces require of a 32-bit square
  root.
- **Nearest prior work.**
  - Vulkan: GLSL.std.450 `Sqrt` is "Inherited from 1.0 / inversesqrt()", and `InverseSqrt` is 2 ULP (Vulkan
    specification, "Vulkan Environment for SPIR-V").
  - OpenCL 1.2: `-cl-fp32-correctly-rounded-divide-sqrt` is an option, and the build fails on a device that does
    not support it (`clBuildProgram`). Without it the minimum is given as 3 ulp on Intel's comparison page; a Clang
    pull request's test (#66651) sets `!fpmath` 3.0 on the call in the default configuration (neither is the
    specification's own table).
  - CUDA: the guide's section 5.6, "Floating-Point Computation", lists `sqrtf` at 0 ULP, or 1 ULP with
    `--use_fast_math` (table 55, section 5.6.7.3); section 5.6.3 gives `-prec-sqrt=true` among the compiler's
    default floating-point options; and the bounds "are derived from extensive, though not exhaustive, testing.
    Therefore, they are not guaranteed" (section 5.6.7). `__fsqrt_rn` computes the square root in
    round-to-nearest-even mode (CUDA Math API), and section 5.6.1.7 defines `rn` as round to nearest, ties to even.
- **What differs.** Of the interfaces read, Vulkan and OpenCL do not require the device's 32-bit square root to
  equal the round-to-nearest-even root (OpenCL only under its option, on devices that support it). CUDA's guide
  lists `sqrtf` at 0 ULP under its default options and 1 ULP under `--use_fast_math`, with bounds derived from
  testing and not guaranteed, and its math API defines `__fsqrt_rn` as round-to-nearest-even. No HLSL or DXIL option
  of that kind was found (N9). K2b's statement uses no tolerance at all.
- **Grade.** READ (summary); READ (secondary) for the 3 ulp figure.

</details>

### Points not searched

<details>
<summary>What the time box left out (seven points)</summary>

Each point below has no source in this section. None was searched, so none is NOT_FOUND.

- HLSL's `select` (both arms evaluated) and the scalar `?:` of HLSL 2021 (one arm), as the header's preprocessor
  check and `g1.py`'s row 15 say. No Microsoft page was read.
- HLSL's `firstbithigh` at 0 (0xFFFFFFFF, as `g1.py`'s row 16 says). No Microsoft page was read.
- C's integer promotions: the condition "int is no wider than 32 bits" in `g1.py`'s rows 3 to 5. The cppreference
  page read points to its "Implicit conversions" page, which was not read.
- IEEE 754-2019's squareRoot clause and its NaN rules. The standard is sold; its text was not read.
- netlib's original fdlibm, glibc, Berkeley SoftFloat's `f32_sqrt`, CompCert's square root, and Coq's primitive
  floats, which trust the hardware's square root.
- Markstein's book IA-64 and Elementary Functions (2000) and Cornea, Harrison and Tang, Scientific Computing on
  Itanium-based Systems (2002) (book titles).
- Where each of the four axioms enters through Flocq and the reals.

</details>

### Searches that found nothing

<details>
<summary>N1 to N14: what was searched for and not found, with the queries (fourteen rows)</summary>

Each line gives the point searched, the queries (as typed, generic) and the nearest results. Nothing here claims
priority for the landing. It says only that these searches found no such work. Finding nothing does not show that
nothing exists.

- **N1. The identity round(sqrt n) = (floor(sqrt(4n)) + 1) >> 1, stated in a source (superseded; kept as a record
  that one query missed a source).** Query: "rounded integer square root nearest integer "isqrt(4*n)" +1 >> 1
  round(sqrt(n))". The search engine returned its own derivation, which is not a source. A later generic query,
  nearest integer to square root "isqrt(4*n)" rounded integer square root formula, found OEIS A000194, which states
  the identity in program lines (row K4). So this point is not NOT_FOUND.
- **N2. A digit-by-digit integer square root proved in ACL2's community books.** Query: "ACL2 community books integer
  square root isqrt proof digit-by-digit". Found: real square-root books by bisection, and the Nuprl page.
- **N3. A digit-by-digit integer square root theorem in HOL Light's library.** Queries: "HOL Light integer square
  root ISQRT theorem library digit-by-digit verified"; "Harrison "formal verification of square root algorithms" HOL
  Light IA-64" (as typed). Found: Harrison 2003 and Ferguson et al. 2017 (arXiv:1708.00140, digit-serial methods
  with HOL Light bounds) only.
- **N4. A digit-by-digit integer square root in Isabelle or its Archive of Formal Proofs.** Query: "Isabelle AFP
  "integer square root" verified algorithm Discrete_Functions floor_sqrt". Found: `floor_sqrt` (a definition as a
  maximum), `Efficient_Discrete_Sqrt` (Heron) and `Karatsuba_Sqrt` only.
- **N5. A machine-checked binary32 square root built from an integer bit-by-bit root and rounded to nearest, or a
  Coq and Flocq proof of a bit-level binary32 square root from an integer root on machine words.** Queries:
  "formally verified single-precision square root software integer arithmetic bit-by-bit Coq proof round to
  nearest"; "Coq Flocq proof single precision square root integer algorithm bit-level implementation verified".
  Nearest: Appel and Bertot's Newton square root with an accuracy bound; the GMP proofs; Harrison; Flocq's own
  square root.
- **N6. The text of Hacker's Delight's shift-and-subtract integer square root.** Query: "Hacker's Delight integer
  square root hardware algorithm m = 0x40000000 m >> 2 isqrt". The publisher's pages for both editions refused the
  fetch (HTTP 403). This is a source not read, not a search that found nothing about the method.
- **N7. A square-root correction proved for every initial approximation, with no bound and an exact fallback, in any
  proof assistant.** Query: "square root correction step proof result independent of initial approximation "any"
  approximation exact remainder fallback formally verified". Found: Harrison's material on a processor library (a
  seed with a bound), Shilov et al. arXiv:1801.00969 (Newton with a table) and a smart-contract library's 256-bit
  square root (one floor correction). None states a bound-free theorem.
- **N8. A software square root on HLSL or Direct3D 12 whose result equals the round-to-nearest-even root, or a
  formally verified floating-point operation on HLSL, DXIL or GPU compute shaders.** Queries: "HLSL correctly rounded
  square root compute shader integer emulation IEEE exact sqrt Direct3D"; "formally verified HLSL compute shader
  floating-point square root proof assistant DXIL". Found: Microsoft's rule pages, arXiv:2404.00387 and CPU-side work
  only.
- **N9. DXIL's own precision text for its Sqrt operation (opcode 24), and an HLSL or DXIL option for an exact square
  root.** Query: "HLSL sqrt intrinsic DXIL Sqrt operation precision documentation". Found: the HLSL `sqrt` page (no
  precision note), a Clang pull request lowering to the DXIL operation, and the shader-assembly page (1 ulp). DXC's
  `DXIL.rst` gave HTTP 503.
- **N10. An integer square root that takes a floating-point square root as its estimate and corrects it exactly for
  all 64-bit inputs, with no bound on the estimate.** Query: "integer square root floating point sqrt estimate then
  correct while r*r > n decrement exact for all 64-bit". Found: library square-root sources and MPFR's bounded
  window only.
- **N11. A lowering of fsqrt in Mesa's NIR whose result equals the round-to-nearest-even root (for OpenCL).** Query:
  "Mesa NIR correctly rounded fsqrt lowering rusticl cl-fp32-correctly-rounded-divide-sqrt". Found: lowering flags
  from fsqrt to reciprocal square root, and NIR's definition of fsqrt only.
- **N12. A DXC statement, document or issue on byte-identical compilation output.** Queries: "DXC
  DirectXShaderCompiler deterministic output same input byte-identical DXIL container hash nondeterminism issue";
  "github microsoft DirectXShaderCompiler issue nondeterministic compilation output differs between runs"; "dxc
  "-Zsb" "-Zss" shader hash binary source DXC options". Found: the validator-hash and container-hash documents only.
  A pull request on worklist ordering (number 6233) was seen only in a search summary and not read.
- **N13. A compiled GPU shader's hash tied to a proof's model or to recorded verification runs.** Query:
  "reproducible deterministic shader compilation hash of compiled GPU kernel binary tied to verification results".
  Found: RESOLVE (arXiv:2610.05683: GPU kernels validated by testing, reduction and proofs over the reals in
  F*/Pulse), the validator hashes and build-cache keys. None binds a blob hash to a formal model.
- **N14. A project that prints a compiled C program's outputs into a Coq file and checks a Coq model against them by
  `vm_compute`.** Query: "test vectors checked in Coq by vm_compute against C implementation outputs reference model
  differential testing". Nearest: Coq's own primitive-float test suite, where the operations run inside Coq (C1).

</details>

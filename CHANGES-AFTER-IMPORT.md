<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Changes after the import

The first commit is the import, exactly as `PROVENANCE.md` and the manifests describe it. Each later change is
listed here, file by file, with its sha256 before and after and, where it has one, the owner's ruling it carries out.

## Ruling C2 (b): account-name paths and host-named records

The account name in local paths is replaced by `USER`; the records named after the host are removed.

| File | Occurrences | sha256 before | sha256 after |
|---|---|---|---|
| `verdandi/verify/RUNGS.md` | 4 | 03083a73852306cbc4c4f236c8625106aff72b437c746a09d582a19fd384cabb | f6b6034829e028ef562c570f1e2c935b85d815ebfd8ea019c5e9ab8c7ff140ef |

Carried byte for byte by the owner's ruling S1 (a) of 2026-11-17, an exception to C2 (b) for this registered
file, though it holds the account name: `verdandi/verify/preregister.json` (1 occurrence; sha256 e8d8dc3f832b18f2f0ffbada37ae95050bdcb9fb64439f46a8e1d40ba247a6ae). Its entries are registered under
chain hashes, and Verdandi's gate refuses any edit of a registered entry (its rows records-preregistered
and input-tamper). The path is already public in Verdandi.

Removed (40 records; the host's name in each path is written `<host>` here):

| File | sha256 |
|---|---|
| `verdandi/kernel/attest/bearingfast-<host>.json` | 77dd5d9aff326828db836322f982be8d6750d1837a1e32674e5c01065f1d5296 |
| `verdandi/kernel/attest/bearingsweep-<host>.json` | cd7344f013e9aa0a95f159cd9f7c2ee7a05804aa3e3021664e31aaece2121e72 |
| `verdandi/kernel/attest/bench-<host>.json` | b03468815b66c048c63187d981d9e5bbe11beb9e165bbbe43ec5cc147422fa19 |
| `verdandi/kernel/attest/breakdown-<host>.json` | fe4d11d6bab8c19afaf1c0f350c4d5e57193b784d79a5599b8ba6e60a6711842 |
| `verdandi/kernel/attest/emit-breakdown-<host>.json` | 3602cfea630c3b54ee153e096698216337f23f0167996f280c87bbc92ef1db50 |
| `verdandi/kernel/attest/gauntlet1b-<host>.json` | b139058ac3d086a501b30f56fba2517b7301fb99ca3cd05682ea82156fe0dff2 |
| `verdandi/kernel/attest/gauntlet1c-<host>.json` | d6aea51d52fac2924d1be6d45c8f28e9fd964e2d01aa352969a66e8b0a83b3a1 |
| `verdandi/kernel/attest/gauntlet2-<host>.json` | 7bc318e0ebb70d0f252c1c4f707b31a62fa316865721d9a3db4ea9b540776c1a |
| `verdandi/kernel/attest/locality0-<host>.json` | d43a385d1b643ee05b45ddc51859bf01a951400c2284dfb45abd778bc03e7ded |
| `verdandi/shell/attest/allocreuse-<host>.json` | 9fd864742aa97afdf794de2a4d35964b8fcb60abc64782aaa3167fa9c8464082 |
| `verdandi/shell/attest/allocreuse-confirm-<host>.json` | a44c27a09f3b3db2a305920d1cf7ef5194f31e6d8e311b1d0386fa37c80ba268 |
| `verdandi/shell/attest/allocreuse1-<host>.json` | 6a0d1e59f7acbe0482df0183f18e598f2568e9bf313159d389aa9625109f7cab |
| `verdandi/shell/attest/allocreuse1-confirm-<host>.json` | 2a8071e45aedd2f5252c2949c3e477e2c8f8aee2e230d5aefdf3b8a9e080bd59 |
| `verdandi/shell/attest/drift-<host>-s1-r1.json` | 2ef5576bb780845f5e9d8d3044716e0539020ce51edd96d921abdd359e2b5ee2 |
| `verdandi/shell/attest/drift-<host>-s1-r2.json` | 52475c6410cccfe552545dc02d3a06f762a10824eb173c72ddc8baf2263c018c |
| `verdandi/shell/attest/drift-<host>-s1-r3.json` | 88f961168ff4fa84221723254ac72f06f94d73f0a08f21c2e6dbc97291466154 |
| `verdandi/shell/attest/drift-<host>-s1-r4.json` | 1c2cce8d502bac08811d88d0b3cd2dda5ad0f1c78974800c767e1019d677b5fe |
| `verdandi/shell/attest/framesplit-<host>.json` | d5e66f5ac6b35b9a2443bbe5461d7dd5d63aa2c6d68bade4a7e9160ee4d1706d |
| `verdandi/shell/attest/framesplit-confirm-<host>.json` | d4c981e982b5d34ef6237fff38086a37a98df7093d50a370a0c271acb6698fce |
| `verdandi/shell/attest/latency-<host>.json` | 8a5c9c344df04ea6e890375565ffb522ab4d111b18f63599d913aa862803168b |
| `verdandi/shell/attest/latency1-<host>.json` | e0b4be3ab43d5658fd69736b68095ccff794504ccb8eeca3c43d2a3742f6a1e7 |
| `verdandi/shell/attest/latency1-confirm-<host>.json` | 9ec5202e1d138d734ac97f1523286d13583461836e2818109e4273fd215109fb |
| `verdandi/shell/attest/latency1r-<host>.json` | b6e18ff1da80447772c441bfd0aa3f5026a982942588e924c1d23f016263e33d |
| `verdandi/shell/attest/latency1r-confirm-<host>.json` | 2cb209877aa87559b00726a1573d8e2083ba465eb6ece5bccdcb5657d8294170 |
| `verdandi/shell/attest/liveloop-<host>.json` | b754bdfe42e696d54d44a2cc042fbc6854f5950f91ef5559654d4efc5fcc3fe3 |
| `verdandi/shell/attest/livesession-<host>-47ae5de3c73a.json` | c95c5bb11740d9cd69a2490636fd2843dc8f624b7205d0cc3aac8f74567aa161 |
| `verdandi/shell/attest/livesession-<host>-5290c848217d.json` | 8dfd490500b59b288894393f35e2571ecf8c0698386df937120ff831693337f4 |
| `verdandi/shell/attest/livesession-<host>-a0861e0e837b.json` | cb2caa541ddc9d4cc73431466b1ee04b537eb5b19f4202d6d447226236d2d421 |
| `verdandi/shell/attest/livesession-<host>-aa850e786b6f.json` | 21e8f70c174fba05ff13fde7b76fc9e726307c54443612e9f9747260eec51505 |
| `verdandi/shell/attest/livesession-<host>-b28e42be62c4.json` | eb53c112e554f78a6819ff63d9365410edc6dcc67a6ed004f7f51454574b084d |
| `verdandi/shell/attest/livesession-<host>-dd874eff3a69.json` | 41e9840d3aed8739d4e7a87bb9d0194e88e08aa58cb6a1daaa9bb4a7d5431608 |
| `verdandi/shell/attest/livesession-<host>-e9dafb482675.json` | 7c80b9949059aa88aaba195e87484d7204bc42a550a1f71db2e01eb3eff17967 |
| `verdandi/shell/attest/livesession-<host>-eaf27cf3fc0c.json` | 82f21729a95314f795399a65165a2324e959a17faaa8b8a21e9e28867e2c5b2f |
| `verdandi/shell/attest/present-<host>.json` | 54f5d92dad552c952579f7f6879dea6ac355be6955bfdb160537c0a114cf3934 |
| `verdandi/shell/attest/presentexact-<host>.json` | 3aee31654edc5249a2f7fa978d514b36c491a8641202991154a497093b5bdc4d |
| `verdandi/shell/attest/presentexact-confirm-<host>.json` | ff165ff860e182307121cb53da3d22d1c98eb5e09579268af53ec84379e9dd06 |
| `verdandi/shell/attest/presentscale-<host>.json` | d64e1747bdc441b821a89a8fb201e48004c4d629cecd7f094100201a179fe013 |
| `verdandi/shell/attest/presentscale-confirm-<host>.json` | d749c0e49e9bdd510e117e7cb83a4c61a37077f4dfef0d00e83a8c05675e183e |
| `verdandi/shell/attest/presentstretch-<host>.json` | 68462613641dee9288dff428e5a8629d6e8555100380e7a3771bed1dc4d06187 |
| `verdandi/shell/attest/presentstretch-confirm-<host>.json` | ca89362b18a92c315341dc34cb0f0c11b506bfc5b6747c4f3dd14e4aa8f4fc9b |

## Ruling C3 (a): the engine name in Verdandi's art README

In `verdandi/art/README.md` the engine's name and version are replaced by "future engine integration" wording in 10 places;
in the owner's quoted words the change is marked with square brackets. File paths, a file name and a
module name that contain the word are kept (7 occurrences), since they name files and code. The art
briefs' licence references are unchanged, as the ruling says. sha256 before ec63c93d7be8bfa9ecb0eab9dcfdb2adc6c549af4fbeac6ab33a06bf3e915857, after c541568f4078fb17c638b855b7d23699236994420ecf6babf16fe71da543f191.

## The owner's ruling on private goals: one name withheld

One external tool's name is replaced by `[withheld]` in 18 places of 3 documents; the square brackets mark
the change, also where it falls inside quoted words.

| File | Occurrences | sha256 before | sha256 after |
|---|---|---|---|
| `verdandi/docs/RESEARCH-FINDINGS.md` | 2 | b5ba19c29e0f018137cec4b850e21d1767833d52e8e70f550326c7825030c142 | 22c4b6ab617e53a6fc2160cb9e88ebbd4d52bc371edde445cbbe05f45fc6639c |
| `verdandi/docs/ROADMAP.md` | 9 | dfbbad4bc79a2e101e11b4eb79ed977c561111fe1250283d96ad81ca9e5eda27 | 2702339d36f1f4aafa2310f968e6d5aa810802d1e60cbb0927a3e91f6e1c67d0 |
| `verdandi/docs/STUDIO-APP.md` | 7 | fb7ab399cd1c3d5d729794930e102b59630900516d64431b387eb8485f41bbda | d9ea819deff1d77847cf68b907918b010f0edde8c01e22632ee0f6d79f0cbdd0 |

## Ruling S2 (b): the engine's name in seven lines of Verdandi's README and brief

In seven lines the engine's name is replaced by future-engine-integration wording; every other file of
`verdandi/` keeps its bytes, apart from the changes listed in this file. The words that replace it:

| File | Line | Now reads |
|---|---|---|
| `verdandi/README.md` | 150 | `future engine: verdandi_import.py` |
| `verdandi/README.md` | 186 | `an importer for a future engine integration` |
| `verdandi/README.md` | 292 | `playable art, a future engine integration to render it,` |
| `verdandi/README.md` | 294 | `its import into a future engine not yet run)` |
| `verdandi/README.md` | 353 | `# the scene for a future engine: art/build/plaza-night/scene.json` |
| `verdandi/README.md` | 426 | `the engine-import steps` |
| `verdandi/AGENTS.md` | 45 | `the importer for a future engine integration (an optional path)` |

sha256 before and after: `verdandi/AGENTS.md` 823e7962c7ddebfde830d64c4230b30ad145e4af3bf82ca806cb11a24e1eae47, 63ad624f8496d7414b4ddae562ca7491a7d00311842982a6a25e6165671bcfce; `verdandi/README.md` 3a10c7f033d22367739b808650ab8ee5aae0cf5bd0903802cc5cd784e1dd0015, a1e6ccecbf5301d22ea15f574f3d0c6a718eda30f591183c165b3d1ac9721449.

## Ruling S6 (a) (1): commands written for a repository of their own

`AGENTS.md` gains the section "Inside Skuldd: commands written for a repository of their own": what each
command found on the import does here, and where or in which form to run it instead. Skuldd's copy of
`verdandi/tools/rung.py` gains a guard, the function `skuldd_guard`, called in `main` before any command:
it refuses in one line unless the folder it is given is Verdandi's root and git's top level, so inside
Skuldd it never passes over no rows. Verdandi's own repository has no such guard.

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | ca9311b9ccc780725ffb91ed6f84bb00a5e053d5391ed3c8d8a5fe2f53690f93 | 4841da869d8a6e2c1f34804f1411cb5ae3995bbfe9afac282830535979d960f5 |
| `verdandi/tools/rung.py` | ef1a05823ff3a10c4c619cf015b0acde2450219f8543f336063a8c6a2a99fe47 | de429a26f76514109ab6640ab261131297f53e37a96a4140c94d7426087e908e |

## Ruling S7 (a): the law's status, said of this tree

Seven spans now say what a reader can check in this tree: that it holds no proof of the law of the turns
kernel.

| File | Line | Was | Now |
|---|---|---|---|
| `README.md` | 95 | `stated, not frozen, not proved, and withheld from this tree until` | `stated, not frozen, not proved in this tree, and withheld from this tree until` |
| `THEOREMS.md` | 14 | `## The law of the turns kernel: stated, NOT PROVEN` | `## The law of the turns kernel: stated, NOT PROVEN IN THIS TREE` |
| `THEOREMS.md` | 18 | `**stated, not proven**; withheld from this tree until` | `**stated, not proven in this tree**; withheld from this tree until` |
| `kernel/notes/LIMITATIONS.md` | 20 | `**Its law on 32-bit patterns is stated, not proven.**` | `**Its law on 32-bit patterns is stated, not proven in this tree.**` |
| `kernel/notes/LIMITATIONS.md` | 22 | `it has no proof yet, and its statement is` | `this tree holds no proof of it, and its statement is` |
| `docs/paper/SYSTEM-GUARANTEES.md` | 21 | `is stated, not proved.` | `is stated; this tree holds no proof of it.` |
| `docs/paper/SYSTEM-GUARANTEES.md` | 48 | `(stated; NOT PROVEN).` | `(stated; NOT PROVEN in this tree).` |

With them, in the same commit, the 94 changes of ruling S9, each found by its exact old text (line breaks
inside a text are shown here as spaces):

<details>
<summary>The 94 changes of ruling S9</summary>

- `docs/paper/SYSTEM-GUARANTEES.md`, line 5: was "Every claim carries one of five grades:"; now "Every graded claim carries READ (read in a file), REPORTED (found by others or by agents, not rechecked here), NOT PROVEN, NOT MET or one of five grades:"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 11: was "Real-time simulations, competitive games among them, need the same numbers on every machine and in every language"; now "Some real-time simulations, lockstep competitive games among them, need the same numbers on every machine and in every language"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 15: was "a prose language whose programs give byte-identical results on"; now "a prose language whose programs are held to byte-identical results (measured on 11 programs of its corpus) on"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 22: was "Rust, Python and Ørlǫg are designed, not built."; now "Rust and Python are designed, not built; one for Ørlǫg is planned, not yet designed."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 43: was "every statement is written and hashed before its proof, every check is shown to fail on a planted fault, and the owner, not the author, computes the hashes that anchor the claims (DESIGNED and in use)."; now "each statement is to be written and hashed before its proof, each check is to be shown to fail on a planted fault, and the owner, not the author, is to compute the hashes that anchor the claims (DESIGNED; in use in part: `compose`'s statement claims no such order, not every check has been shown to fail, and the owner holds the hashes of two folders only)."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 57: was "No backend in C99, Rust, Python or Ørlǫg exists yet for the kernel."; now "No C99, Rust, Python or Ørlǫg library of the kernel's binary32 functions exists yet; the C sweep programs and Ørlǫg corpus laws of the five older ones (`narrow`, `sqrt32`, `rsqrt32`, `hypot32`, `exp32`) under `verdandi/mathkernel/F32/orl` are unadmitted test renderings."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 62: was "Then an IEEE shape"; now "For the five older functions and the turns kernel, though not yet for `log32`, `sin32` or `cos32` on their own, an IEEE shape"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 64: was "a zero layer that fixes the sign of every zero result"; now "a zero layer that fixes the sign of the result wherever the function is exactly zero (that no other result is zero is MEASURED, section 5.3)"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 70: was "are held to byte-identical output against 20,015 runtime vectors and a corpus run four ways"; now "are held to byte-identical output on a corpus run four ways, and the C99 and Rust runtimes to 20,015 runtime vectors"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 75: was "rendered without hidden state (READ, its own brief)"; now "rendered deterministically (READ, its own brief)"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 82: was "the T2 sweep (section 5.3) | a proof; other hosts, compilers or MPFR builds"; now "the T2 sweep (section 5.3), whose transcription and consoles are withheld from this tree with the law | a proof; that the transcription equals the law outside 2,096 sampled patterns; other hosts, compilers or MPFR builds; MPFR's correctness, which is trusted"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 83: was "Every backend (C99, Rust, Python, Ørlǫg) gives the same bytes as the proved program on every input | DESIGNED"; now "Every backend (C99, Rust, Python; one for Ørlǫg planned, not yet designed) gives the same bytes as the proved program on every input | DESIGNED"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 84: was "conversions on integer bits make the kernel immune to flush-to-zero and denormals-are-zero"; now "conversions on integer bits make the turns kernel immune to flush-to-zero and denormals-are-zero"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 85: was "two parts are blob-exact copies of pinned commits"; now "two parts were blob-exact copies of pinned commits at the import, with every later change listed in `CHANGES-AFTER-IMPORT.md`"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 88: was "**G1 in the owner's words.**"; now "**G1 in plain words.**"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 100: was "the kernel uses neither"; now "the kernel's proofs and gates use neither (the `corpus` steps of two of its emitters, `kernel/coq/orl/emit.py` and `emit2.py`, run Ørlǫg's arbiter as a cross-check)"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 105: was "Today a function exists in about nine hand-kept renderings ("; now "Today there are at least nine hand-kept renderings of the turns kernel (reported:"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 117: was "is shown only by exhaustive sweeps;"; now "is shown only by sweeps, exhaustive for one-input functions and sampled for `hypot32`;"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 128: was "The owner computes the sha256 of every statement and freeze list himself; checks are"; now "Under his custody ruling the owner computes the sha256 of each statement and freeze list himself; so far he has done so for the two newest folders, and the eleven older folders' anchors were computed by the authors. For those two folders the harness is"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 132: was "printed four ways: a C99 header and source taking and returning 32-bit patterns; a std-only Rust module; a standard-library Python module; Ørlǫg laws."; now "printed in three programming languages: a C99 header and source taking and returning 32-bit patterns; a std-only Rust module; a standard-library Python module (Ørlǫg's use of the kernel is planned, not yet designed)."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 139: was "with no network and the judged files mounted read-only."; now "with no network; the containers of the hardening runs and of the sweep had the judged files mounted read-only, while the folder gates mount the tree writable and fail their last row if anything in it changed outside their own output folders."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 196: was "correctly rounded results, sine 4,278,189,318 and cosine 4,278,175,524"; now "results equal to MPFR's round to nearest, sine 4,278,189,318 and cosine 4,278,175,524"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 210: was "Thirty-two kernel-checked examples prove the values at ±2^106 and at its neighbours (PROVEN, `kernel/hardening/big106`);"; now "Thirty-two Coq examples, accepted by coqc and a recursive coqchk, give the values at ±2^106 and N and r at +2^104, +2^105, +2^107 and the two binary32 neighbours of +2^106 (MEASURED, `kernel/hardening/big106`);"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 218: was "None is triggered by the tier's own sources:"; now "The check refuted one label: the tier's `field` calls reach the `vm_cast_no_check` of entry #16891, which coqchk's re-check without the VM covers, like the VM entries below. For the others, the reading found no trigger in the tier's own sources:"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 228: was "The tree is built by one script from three sources."; now "The import commit's tree is built by one script from three sources; every later change is listed in `CHANGES-AFTER-IMPORT.md`."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 230: was "A privacy and naming scan of the whole tree is recorded with the decision it raised."; now "A privacy and naming scan of the whole tree was run outside it; the changes it led to are listed, with the rulings they carry out, in `CHANGES-AFTER-IMPORT.md`."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 246: was "numbered prose whose meaning is held identical across four executions."; now "numbered prose, whose outputs are held byte-identical across four executions on Ørlǫg's corpus; all four read the prose through one shared front end."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 250: was "The proofs remove whole classes of edge-case defects (signs of zeros, NaN handling, overflow in discarded branches) for the functions they cover."; now "For the turns kernel, the proofs fix, at binary64, the sign of the result at each exact zero and a NaN result for each non-finite input; no other function's statement gives these rules, and finite intermediates in discarded branches are a clause of the law, measured (section 5.3), not proved in this tree."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 256: was "The kernel gives Ørlǫg and Verðandi functions whose results are proved, not just tested. Ørlǫg gives the kernel a fourth, independent execution path"; now "The kernel would give Ørlǫg and Verðandi functions whose Coq shapes are proved, not just tested, once printers carry them into code (G3, DESIGNED). Ørlǫg would give the kernel a fourth execution path"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 259: was "a deterministic renderer shows a wrong bit as a visible difference."; now "a deterministic renderer shows a wrong result as a difference in its output bytes when the error reaches a pixel, which a one-bit error need not do."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 260: was "records never rewritten."; now "records changed only by the owner's ruling and listed (`CHANGES-AFTER-IMPORT.md` lists each change after the import, file by file, with the ruling it carries out)."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 266: was "checks binary32 functions exhaustively"; now "checks its univariate binary32 functions exhaustively (bivariate ones on known hard cases)"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 268: was "LLVM adopted several of its functions (people.cs.rutgers.edu/~sn349/rlibm). LLVM's libc aims at correct rounding in all rounding modes and tests every single-precision input"; now "LLVM's logf and log2f use RLIBM's polynomials, and LLVM's expf and exp2f RLIBM's range reduction (people.cs.rutgers.edu/~sn349/rlibm). LLVM's libc aims at correct rounding in all rounding modes and tests every input of its univariate single-precision functions"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 271: was "this kernel gives weaker rounding with machine-checked proofs and bit-level rules for NaN, zero signs and intermediates."; now "this kernel gives weaker rounding with machine-checked proofs; its bit-level rules for NaN, zero signs and intermediates, for the turns kernel only, are a law that is stated and measured, withheld from this tree and not proved in it."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 289: was "patterns that covers NaN bytes, zero signs and discarded branches; and a custody discipline in which the owner, not the author, holds the hashes."; now "patterns that covers NaN bytes, zero signs and discarded branches (stated and measured; withheld from this tree and not proved in it); and a custody discipline in which the owner, not the author, holds the hashes (so far those of the two newest folders and of the law)."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 294: was "Its text, code and proofs were written by the owner and by AI assistants working for him, as its records state."; now "Apart from the licence text in its three `LICENSE` files (the Free Software Foundation's) and nine fdlibm 5.3 source files in `verdandi/mathkernel/ORACLE/src` (written by Sun Microsystems and carried with their notices as the oracle of `verdandi/mathkernel`), its text, code and proofs were written by the owner and by AI assistants working for him, as its records state."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 297: was "The repository is offered under"; now "The repository, apart from nine fdlibm 5.3 files under Sun Microsystems' notice (`verdandi/mathkernel/ORACLE/src`), is offered under"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 304: was "`THIRD-PARTY.md` lists what was checked."; now "Nine fdlibm 5.3 source files (Sun Microsystems, under a permissive notice that must be kept) are copied into `verdandi/mathkernel/ORACLE/src` as the oracle of `verdandi/mathkernel`. `THIRD-PARTY.md` lists what was checked."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 320: was "small, exact and checkable: thirteen proved statements"; now "small and exact: thirteen proved statement files that a reader can check"
- `THEOREMS.md`, line 4: was "Every proved claim of Skuldd, in one place. Nothing absent from this file is claimed as proved anywhere."; now "Every proved claim of the kernel, in one place. Coq has also checked the following, all under `kernel/hardening/` with their consoles: 32 examples at ±2^106, +2^104, +2^105, +2^107 and the two binary32 neighbours of +2^106 (`big106/Big106.v`), 25 examples about `sincos32i` and `sincos32z` (`examples/Examples.v`), 45 refutations of planted claims (`plants/stage3/`, listed in `plants/PLANT-LABELS.md`) and one narrowing probe (`r7-probes/NarrowProbe.v`); none of them is one of the candidate statements below. Skuldd claims as proved nothing absent from this file; the imported documents of `orlog/` and `verdandi/`, and comments inside frozen files, keep their own words."
- `THEOREMS.md`, line 23: was "container with no network between 2026-11-10 and 2026-11-16."; now "container with no network between 2026-11-14 and 2026-11-16, each given its folder's `FROZEN4.txt` sha256 as its anchor. The consoles of `f32`, `p32`, `p32r`, `exp32`, `exp32r` and `ieee64` are in Verðandi's copies of those folders (`verdandi/mathkernel/F32/<folder>/`, from the tree's root); those of the other seven stayed in the authors' workspace."
- `THEOREMS.md`, line 59: was "rechecks it independently"; now "rechecks it from the compiled files (coqchk shares Coq's kernel code, so this is a second check, not an independent one)"
- `README.md`, line 6: was "**Theorems:** every proved claim is listed in [THEOREMS.md](THEOREMS.md); nothing else is claimed as proved."; now "**Theorems:** every proved claim of the kernel is listed in [THEOREMS.md](THEOREMS.md), the kernel-checked examples and plant refutations of `kernel/hardening/` among them; outside the imported documents of `orlog/` and `verdandi/` and the comments inside frozen files, nothing else is claimed as proved."
- `README.md`, line 12: was "statements written before their proofs, checked in Coq 8.20.1 with Flocq 4.2.1"; now "statements that their authors declare were written before their proofs (DECLARED; compose's own header claims no such order), checked in Coq 8.20.1 with Flocq 4.2.1"
- `README.md`, line 16: was "the kernel uses neither, and Ørlǫg is optional."; now "the kernel's proofs and gates use neither, and Ørlǫg is optional (the `corpus` steps of two frozen evidence scripts, `kernel/coq/orl/emit.py` and `emit2.py`, run Ørlǫg's arbiter)."
- `README.md`, line 43: was "so the corrections sit in a dated"; now "so corrections sit in dated notes: for `F32_Statement.v`, `P32_Statement.v` and `EXP32_Statement.v`, those of 2026-11-14 beside Verðandi's byte-identical copies (`verdandi/mathkernel/F32/<folder>/`); for `sincos32i` and `sincos32z`, a dated"
- `README.md`, line 53: was "HELD on 2026-11-10 to"; now "HELD (the consoles of `f32`, `p32`, `p32r`, `exp32`, `exp32r` and `ieee64` are in `verdandi/mathkernel/F32/<folder>/`, the rest only in the authors' workspace) on 2026-11-14 to"
- `README.md`, line 68: was "failed at the row they target."; now "failed at rows their change should reach (ARGUED: the expected rows were not written down before the runs)."
- `README.md`, line 70: was "read coqchk's axiom list or a statement hash given from outside;"; now "read coqchk's axiom list (only the harness does, on two folders), and their anchors are freeze-list hashes the authors computed, not the owner;"
- `README.md`, line 89: was "Does not show: a proof; another host or compiler; MPFR's own correctness, which is trusted."; now "Does not show: a proof; that the transcription equals the law at patterns other than the 2,096 compared (Coq's own evaluation of the law has not been run on every input); another host or compiler; MPFR's own correctness, which is trusted."
- `AGENTS.md`, line 11: was "written before their proofs and checked in Coq 8.20.1 with Flocq 4.2.1 (`kernel/coq`)"; now "checked in Coq 8.20.1 with Flocq 4.2.1 (`kernel/coq`; ten of the thirteen statement files declare that they were written before their proofs, which this tree does not show, and `compose`'s says it makes no such claim)"
- `AGENTS.md`, line 12: was "exhaustive measurements that hold them (`kernel/hardening`, `kernel/evidence`)."; now "canaries that test them (`kernel/coq/gate`, `kernel/hardening`). `kernel/evidence/` is withheld with the law draft; the exhaustive sweeps of kernel functions in this tree are Verðandi's records for sqrt32, rsqrt32 and exp32 (narrow was swept at five binary64 values per finite binary32 number, except the values of magnitude at or above the largest binary32 number), under `verdandi/mathkernel/F32/orl/`."
- `AGENTS.md`, line 17: was "the kernel uses neither. Ørlǫg is optional:"; now "the kernel's proofs and gates use neither. Ørlǫg is optional, except for the corpus mode of the emitters (`kernel/coq/orl/emit.py` and `emit2.py`, and the five emitters in `verdandi/mathkernel/F32/orl/`), which runs Ørlǫg's arbiter (`orl.py`); apart from that,"
- `AGENTS.md`, line 44: was "All run in the pinned Coq image (Coq 8.20.1, Flocq 4.2.1)"; now "All run in a container image with Coq 8.20.1 and Flocq 4.2.1 (its recipe is not in this tree and no file under `kernel/` names it; the harness consoles print the sha256 of the coqc and coqchk they ran)"
- `AGENTS.md`, line 44: was "with `kernel/coq` mounted read-only:"; now "with `kernel/coq` mounted read-only, except for the folder gate, which writes `<folder>/out4/` and `libcache/` inside the tree it judges and so needs it mounted writable:"
- `AGENTS.md`, line 48: was "- the minimal harness: `python3 -B kernel/hardening/harness/harness2.py --src <coq-root> --list <folder>/FROZEN4.txt"; now "- the minimal harness, for a folder with a `Closed.v` (only `ieee64`, `sincos32i` and `sincos32z` have one; version 1 held on `sincos32i` and `sincos32z`, this version on `sincos32z`): `python3 -B kernel/hardening/harness/harness2.py --src <coq-root> --list <folder>/FROZEN4.txt"
- `AGENTS.md`, line 114: was "Every proved theorem is listed in `THEOREMS.md` with its statement file, its closing theorem and its evidence; a theorem that is not listed there is not claimed anywhere."; now "Every closing theorem of the kernel's folders is listed in `THEOREMS.md` with its statement file and its gate verdict. Other results checked by Coq in `kernel/hardening/` (the 45 plant refutations of `plants/PLANT-LABELS.md`, the examples of `examples/` and `big106/`, the narrowing probe of `r7-probes/`) are stated in their own files; `THEOREMS.md` names them and marks them as not candidates."
- `PROVENANCE.md`, line 12: was "| `verdandi/` | the Verðandi repository |"; now "| `verdandi/` | the Verðandi repository (github.com/Dedoc-9/Verdandi; the pinned commit is four commits past 577bc2a, the last main pushed there from the owner's checkout before the import) |"
- `PROVENANCE.md`, line 14: was "| 11 | f20ccb5f5f46c86db04545c88fe4592f2a5b093ea8b885b0074d3a0fa915a59d (all root files but PROVENANCE.md) |"; now "| 11, plus the four manifests | f20ccb5f5f46c86db04545c88fe4592f2a5b093ea8b885b0074d3a0fa915a59d (all root files but PROVENANCE.md and the four manifests) |"
- `PROVENANCE.md`, line 25: was "`kernel/law/`, `kernel/hardening/`, `kernel/evidence/`: named files and folders of the workspace"; now "`kernel/hardening/` and `kernel/notes/`: named files and folders of the workspace (the law draft and its T2 sweep, `kernel/law/` and `kernel/evidence/`, are withheld: the import was assembled without `--with-law`)"
- `THIRD-PARTY.md`, line 4: was "What this repository uses from other authors, and how. Nothing below is copied into the repository."; now "What this repository uses from other authors, and how. Nine fdlibm 5.3 source files are copied into the repository, in `verdandi/mathkernel/ORACLE/src/` (Copyright Sun Microsystems, Inc.; their notice permits use, copying, modification and distribution if it is preserved). Verðandi's graybox re-implements fdlibm 5.3's sine, cosine and atan2 algorithms, with fdlibm's constants and FreeBSD's later correction to atan2, in `verdandi/graybox/web/sim.js` and `verdandi/graybox/rules_ref.py`. Verðandi's characterization tooling (`verdandi/mathkernel/CHARACTERIZATION/tooling/`) imports gmpy2, python-flint and mpmath. None of these is in the table below, and nothing in the table is copied into the repository."
- `THIRD-PARTY.md`, line 15: was "The licences of Coq, Flocq, MPFR and CoqInterval were read from the Debian copyright files inside the pinned image"; now "From the Debian copyright files inside the container image of the kernel's runs, the licences of Coq, Flocq, MPFR and CoqInterval were read (DECLARED; no record of the reading is in this tree)"
- `THIRD-PARTY.md`, line 16: was "What was checked in the tree (2026-11-17, by search over the assembled tree):"; now "What was checked in the tree (2026-11-17, by search over the assembled tree; no record of these searches is in this tree, and two of their results, the SPDX count and the copyright holders, were corrected after an audit of the same day):"
- `THIRD-PARTY.md`, line 17: was "`AGPL-3.0-only` (238 files)"; now "`AGPL-3.0-only` (245 files in the import)"
- `THIRD-PARTY.md`, line 17: was "no copyright line names a holder other than the owner, apart from the Free Software"; now "copyright lines name only the owner, apart from Sun Microsystems, Inc. in the nine fdlibm 5.3 files of `verdandi/mathkernel/ORACLE/src/` (and in three records of `verdandi/mathkernel/` that cite those lines) and the Free Software"
- `LICENSING.txt`, line 3: was "This repository is offered under two licences."; now "This repository, apart from the nine fdlibm 5.3 files noted below, is offered under two licences."
- `LICENSING.txt`, line 23: was "The copyright holder offers the whole repository under both licences."; now "The nine fdlibm 5.3 files in verdandi/mathkernel/ORACLE/src/ carry Sun Microsystems' notice and stay under its terms; the copyright holder offers his own work in this repository under both licences."
- `LICENSING.txt`, line 25: was "None of it is copied"; now "Nine fdlibm 5.3 source files (Copyright Sun Microsystems, Inc.) are copied into verdandi/mathkernel/ORACLE/src/, and the graybox in verdandi/graybox/ re-implements fdlibm's sine, cosine and atan2 algorithms with fdlibm's constants; nothing else of it is copied"
- `kernel/notes/LIMITATIONS.md`, line 7: was "## The five older functions (folders f32, p32, p32r, exp32, exp32r, ieee64)"; now "## The radian and logarithm functions (folders sin32, cos32, log32) - **Proved about Coq graphs only.** Their statements are about graphs over Flocq's real-number model (no overflow, one zero). No IEEE-level statement, native program, exhaustive sweep or backend exists for them. SIN32 covers binary32 x with |x| <= 13176795 / 2^23 and COS32 |x| <= 13176794 / 2^22, in radians (a little more than a quarter turn and a little less than a half turn each way); LOG32 covers 0 < x < 2^128. Like the five below, they state no rule for the sign of a zero, for infinite or NaN inputs, or for overflow. ## The five older functions (folders f32, p32, p32r, exp32, exp32r, ieee64, compose)"
- `kernel/notes/LIMITATIONS.md`, line 10: was "finite binary32 inputs within stated domains;"; now "finite inputs within stated domains (numbers of the binary32 format; for narrow, binary64 values);"
- `kernel/notes/LIMITATIONS.md`, line 14: was "- **A comment in a frozen statement cites a file that is not here.** The comment at line 195 of"; now "- **Comments in the tier's frozen statements and freeze lists cite files that are not here.** Line 1 of every folder's `FROZEN4.txt` says an older `FROZEN.txt` is kept beside it; none is (the five in this tree, of f32, p32, p32r, exp32 and exp32r, are beside Verðandi's copies in `verdandi/mathkernel/F32/`). `coq/compose/COMPOSE_Statement.v` cites the folder's `STATE.md` (line 5) and a probe, `RvCompose.v` (line 13); `coq/sin32/SIN32_Statement.v` line 28, `coq/cos32/COS32_Statement.v` line 31 and `coq/log32/LOG32_Statement.v` line 41 cite `DESIGN.md`; `coq/sincos32/SINCOS32_Statement.v` line 9 cites `DRAFT2-Graph.v` and `proto_turn2.py`; `coq/sincos32z/SINCOS32_IEEE_Zero_Statement.v` lines 8 and 18 cite `zero-sign/MEASURE-run1.txt` and `zero-sign/MEASURE-step-run1.txt`. None of these is in this tree. The comment at line 195 of"
- `kernel/notes/LIMITATIONS.md`, line 22: was "and it is measured on all 2^32 inputs"; now "and it is measured on all 2^32 inputs through a C transcription (not in this tree), shown equal bit for bit to Coq's evaluation of the law at 2,096 patterns"
- `kernel/notes/LIMITATIONS.md`, line 31: was "conversions make it immune."; now "conversions should make the turns kernel immune (ARGUED from the measured ranges of its intermediate values on finite inputs, each a zero or of magnitude in [2^-400, 2^400); no run has had either mode on)."
- `kernel/notes/LIMITATIONS.md`, line 37: was "**One host, one compiler, one Coq release** (Coq 8.20.1 with Flocq 4.2.1)."; now "**One host, one compiler per program, one Coq release** (clang for the older functions' C programs and rustc for the Rust backend of their corpus step, GCC 14.2.0 for the turns kernel's exhaustive measurement; Coq 8.20.1 with Flocq 4.2.1)."
- `kernel/notes/LIMITATIONS.md`, line 38: was "entries that affect that release; none is triggered by this tier's own sources, the constructs behind most of them"; now "entries that affect that release and one unclear (REPORTED: read by agents of the authors' model family; an adversarial check upheld 45 of 46 labels). The tier does use Coq's virtual machine: its entries, and #16891, which the tier's `field` calls reach, are covered only by coqchk's re-check without the virtual machine. The constructs behind most of the other entries"
- `kernel/notes/LIMITATIONS.md`, line 40: was "**The older folders' gate does not read a statement hash given from outside**, and only two folders have also"; now "**The eleven older folders have no anchor of the owner's**: the gate runs behind their verdicts were given freeze-list hashes the authors computed. Only `sincos32i` and `sincos32z` have the owner's own, and only those two folders have also"
- `kernel/notes/LIMITATIONS.md`, line 44: was "Wrong or stale comments inside frozen files are corrected, without touching them, in"; now "Wrong or stale comments inside frozen files are corrected, without touching them: those of `F32_Statement.v`, `P32_Statement.v` and `EXP32_Statement.v` in the notes of 2026-11-14 beside Verðandi's byte-identical copies (`verdandi/mathkernel/F32/<folder>/`), those of `sincos32i` and `sincos32z` in"
- `kernel/notes/CORRECTIONS-2026-11-16.md`, line 7: was "audit agent, not re-checked."; now "audit agent, not re-checked. [Added after the import into this tree: the paths below are those of the authors' workspace. `mkf-ext\<folder>\` is `kernel/coq/<folder>/` here, `gate\` is `kernel/coq/gate/`, and `src\SINCOS32_IEEE_Zero_Statement.v` is `kernel/coq/sincos32z/SINCOS32_IEEE_Zero_Statement.v`; `STATEMENT-FROZEN.txt`, `STATEMENT-ZERO-FROZEN.txt` and `harden-probes\runs\` are not in this tree.]"
- `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, line 1: was "why the reduction's integer differs from x there, and only there"; now "why the reduction's integer differs from x there, and nowhere else at or above 2^23 in magnitude"
- `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, line 10: was "the frozen shapes of `mkf-ext/sincos32i` and `mkf-ext/sincos32z` at binary64:"; now "the frozen shapes of `kernel/coq/sincos32i` and `kernel/coq/sincos32z` at binary64 (the `ext-work/` files this note names are in the authors' workspace, not in this tree):"
- `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, line 16: was "Not proved: that +2^106 is the only binary32 input where N(x) differs from x. That is MEASURED over all 2^32 inputs by"; now "Not proved: that +2^106 is the only binary32 input with |x| >= 2^23 where N(x) differs from x (below 2^23, N(x) is x rounded to a whole number, ties to even). That is MEASURED on the 1,761,607,680 finite inputs with |x| >= 2^23 by"
- `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, line 29: was "- e <= 103: x + CN is exact"; now "- 23 <= e <= 103: x + CN is exact"
- `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, line 36: was "So N(x) differs from x only at x = 2^106."; now "So, for x >= 2^23, N(x) differs from x only at x = 2^106."
- `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, line 42: was "no file read claims N(x) = x without it."; now "two earlier review records of the authors' model family, kept in their workspace, do claim N(x) = x for every |x| >= 2^23 without it; a dated note beside them corrects them."
- `kernel/hardening/plants/PLANT-LABELS.md`, line 8: was "In `stage3/`, each `<tag>/S.v` is the gate's planted file, byte for byte; for the nine shape plants it is cut before its first eq_refl tie, the line where the gate refuses it."; now "In `stage3/`, each `<tag>/S.v` but one is the gate's planted file, byte for byte (`i_core_bound_2p200` has none: its planted lemma is restated in its `Refute.v`); for the nine shape plants it is cut before its first eq_refl tie, and the gate refuses each at the tie of the shape it changes, which is that first tie only for shape-narrow-add."
- `kernel/hardening/plants/PLANT-LABELS.md`, line 11: was "candidates' own theorems (IEEE_SINTURN32_proof, IEEE_COSTURN32_proof, IEEE_TCST_proof, sinturn32_exact)."; now "candidates' own theorems (IEEE_SINTURN32_proof, IEEE_COSTURN32_proof, IEEE_TCST_proof, sinturn32_exact) in 33 of the 45; the other 12 (ten sincos32z rows, i_prem_sin_no_finite and i_core_bound_2p200) use none of them and compute the planted claim with `vm_compute`, all but z_nonfinite_cos_unstepped helped by the lemmas of `stage3/R4Lib.v`."
- `kernel/hardening/plants/PLANT-LABELS.md`, line 83: was "with the T2 harness would settle it (candidate slice)."; now "would settle it."
- `kernel/hardening/plants/PLANT-LABELS.md`, line 85: was "The planted file itself does not compile past its first tie, and that tie is where the gate refuses it."; now "The planted file itself compiles up to the tie of the shape it changes and fails there, which is where the gate refuses it; only for shape-narrow-add is that the first tie."
- `kernel/hardening/plants/PLANT-LABELS.md`, line 91: was "An exhaustive comparison is possible with the T2 harness (candidate slice)."; now "An exhaustive comparison is possible."
- `kernel/hardening/plants/PLANT-LABELS.md`, line 92: was "Not refuted; argued probably true by the overclaim audit of Turn 227 (the cosine's value before narrowing is near 1 for every finite input)."; now "Not refuted, and not known false (the gate's own entry says so). The overclaim audit of Turn 227 reported one of the gate's two ROUTE ONLY plants (this one and ieee-mul-toward-zero) probably true; that it was this one is the assistant's account (REPORTED; the audit's reasoning was not kept)."
- `kernel/hardening/plants/PLANT-LABELS.md`, line 112: was "Evidence that each is refused (READ, own; the assistant's own gate runs of the frozen candidates):"; now "Evidence that each is refused (READ, own; the assistant's own gate runs of the frozen candidates; the two gate consoles named below are kept in the authors' workspace, not in this tree):"
- `docs/paper/SYSTEM-GUARANTEES.md`, line 212: was "the general lemma the law's proof needs is not written yet."; now "this tree holds no proof of the general lemma the law's proof needs."
- `docs/paper/SYSTEM-GUARANTEES.md`, line 315: was "The law of section 3 is not proved."; now "This tree holds no proof of the law of section 3."
- `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md`, line 18: was "whose proof must take this input as its own case (f is 0 everywhere else, 2^53 here); that lemma is not written yet."; now "which must hold at this input too, where f is 2^53 (0 at every other finite input with |x| >= 2^23); this tree holds no proof of that lemma."

</details>

sha256 before and after: `AGENTS.md` 4841da869d8a6e2c1f34804f1411cb5ae3995bbfe9afac282830535979d960f5, e965393a41aa54e11245372ec6babcfea4c29ddccdf755ab746c08336278c285; `LICENSING.txt` de1d9e8a47cc3fca1735a8707d4909c4a04dd22997c16aa809393b28e9780105, 4abc58d6db5c687e09971a09ba102a50afb86134402cb5bd44214967c69b7928; `PROVENANCE.md` 5826f61ec34d536371794f7fb176d3499a5df582c5894237aed90a789322837e, 237cf33ec55b7a4a0346aa64fd3c5d22344bdbec014a34d279bb47c58652fafa; `README.md` f3bad9d5a2f5f2f7fd7cd49fcb116eece8caa3cc7e1d1f76cbe53404b65ce5bd, 200987c9cbc99e405fdac52310d770801fb2950bbe610d8f84c7313274a47e20; `THEOREMS.md` 27f6c7234907817d43455fed54d56eb4cfca21b48e7a68762dd49dc8481734ed, e15b0ca9934d8053a56776233b465dcc527a54b7d4cdc9252061bfb8bc26b27c; `THIRD-PARTY.md` cda96fe9f23186d1c0f1b5ba37bd6f9baea4a940125bab9e0eca0e737c2cb746, d97c68d41e79695de1b9e8522481212a507ac399e92b6a4e41f695194b3e731f; `docs/paper/SYSTEM-GUARANTEES.md` 673db8c5fde881d0c4f731c1595be8e2a8eed3237e2b8d1c7c57f95b96eb99ae, cd1b3466adace9a078e9b1ff73e7eceda884d489cdf4c2b628487096ddb1b003; `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md` a0602341d5d4f6ffe97e9ed928fb1dfa73d717d67a7b5efd1cd0bfe7c0c22c27, ffc917b666342f54e806fa9a45c49b19a1c2d5554daa1195edd412e737522dc1; `kernel/hardening/plants/PLANT-LABELS.md` 9976cefa12fb9e481a20120ec490e5c0ba9cf75e6f3093ed50f453f3cc5b0b53, 7389613de51a1c08fd382013e60585272820487c1626d9429a0e3b9d6563c09f; `kernel/notes/CORRECTIONS-2026-11-16.md` 8ed9773c3fd173e361728573827e63bfd0044ca26c8dcbd296c1fe988e4b7b48, 73a0e236eec7a8ea1910c546aac3ea8b7669d6dd834bbbf1603d9f443ea6c5ba; `kernel/notes/LIMITATIONS.md` 460cab4a0bf52230d538387a59b8ee96d90c9e32634638684952dbb29efa107a, b97da394d1287ff1a53f642bca9033730c803bdfad8d5465b88e346c5d13acd4.

## The Linux CI, the floating-point state guard and the guarantees ledger (2026-11-17)

Added by the pull request `linux-ci`, prepared by the assistant at the owner's request of 2026-11-17; it is
part of this tree only if the owner merges it. No file of the import is changed by it, and no proof source,
statement, freeze list or gate: a Linux workflow and its image, a guarantees ledger, the manifest check, and
a prototype floating-point state guard with its gate.

| File | sha256 |
|---|---|
| `.github/workflows/mathkernel-linux.yml` | ccdb18335443011ebc9f183ecfd3cd8c9e1732d44ec535bb8d7ea2a06fab1082 |
| `ci/mathkernel/Dockerfile` | 0dc712cbafab7dbba07684a229cf35b73241106ef6db437eb1a1e7783fbcf593 |
| `docs/GUARANTEES-LEDGER.md` | a16ad9cafde68092b6d82ab9edd2a709ad546e747afb984dd5b17b3f1aab5f31 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 737bb1a98093f6de7cf5bf3ccb00a166a954df4568488aac2f7da5ea2ba26252 |
| `kernel/runtime/README.md` | b1000e7ca5822cf7e06092e6a31511ecdbd6b5ce3cd1d523b703a470137bccfe |
| `kernel/runtime/check_fpenv.py` | e3b0959ce742fd9e37ea056143ac7ec0138ba3c4527a1b5ab8020798aee2ead5 |
| `kernel/runtime/mk_fpenv.c` | f3abea02ccf388b85ddb5116b07774a629d28beab693daf83a7f2101c4e74555 |
| `kernel/runtime/mk_fpenv.h` | 1f82a206b0c2043248cd4ad8b9ac2707e2f814a8fe4deb063478e79c4715bbd6 |
| `kernel/runtime/test_fpenv.c` | 15c521b0fd7f9030654a87b63483fe7a9740af3571387a90dcc32ee403d1b814 |
| `tools/check_manifests.py` | 6fa83222e8104b3e59a73e2d94c7435da6605f5929efd63e2bdf32b54770de01 |

## Ruling D1 (a): G6's row

Carries out the owner's ruling D1 (a) of 2026-11-17.

- `docs/paper/SYSTEM-GUARANTEES.md`, line 83: was "| G6 | A statement is read by someone outside the authors' model family before its owner adopts it | process, NOT MET yet | — | — |"; now "| G6 | A statement is read by someone outside the authors' model family before its owner adopts it | MET at statement level for the 13 statement files: one model outside the authors' family (ChatGPT, OpenAI), administered by the owner, 2026-11-17 | the review's findings, verified against the files (docs/GUARANTEES-LEDGER.md §1) | that a human outside the authors has read them; that the statements say what their owner meant; the law (G2), which was not in the review |"

sha256 before and after: `docs/paper/SYSTEM-GUARANTEES.md` cd1b3466adace9a078e9b1ff73e7eceda884d489cdf4c2b628487096ddb1b003, 2cfadd0d4bd544aab5f73158b2db508821f6e8d21f360fdb22c87d785df85047

## The linux-ci change, revised: the guard (2026-11-17)

Revised after a review of the six commits above by agents of the authors' family, each finding confirmed by a second agent; part of this tree only if the owner merges it.

| File | sha256 before | sha256 after |
|---|---|---|
| `kernel/runtime/README.md` | b1000e7ca5822cf7e06092e6a31511ecdbd6b5ce3cd1d523b703a470137bccfe | ac840d342c71e7c38fc0ef581c65c2794e09bbd6e007403671adc14606f52912 |
| `kernel/runtime/check_fpenv.py` | e3b0959ce742fd9e37ea056143ac7ec0138ba3c4527a1b5ab8020798aee2ead5 | f6f6f47995c85f7d835d7891206a504a5a76eea1e318f65eb398c3e972eb1df0 |
| `kernel/runtime/mk_fpenv.c` | f3abea02ccf388b85ddb5116b07774a629d28beab693daf83a7f2101c4e74555 | 2f746a49c6b98edb62b7933ff7f6d736f49f2f98979d7d1c88d66ea23b0a135e |
| `kernel/runtime/mk_fpenv.h` | 1f82a206b0c2043248cd4ad8b9ac2707e2f814a8fe4deb063478e79c4715bbd6 | d1a760305dcc620488ee8d9a0f03700a04053afaa510160c542531cf57054981 |
| `kernel/runtime/test_fpenv.c` | 15c521b0fd7f9030654a87b63483fe7a9740af3571387a90dcc32ee403d1b814 | f3c9e4720823070d7d9be89b305fd335b0464ab1bc2343cf14ecc7fceaf6615d |

## The linux-ci change, revised: the workflows and the image (2026-11-17)

Revised after a review of the six commits above by agents of the authors' family, each finding confirmed by a second agent; part of this tree only if the owner merges it.

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/integrity.yml` | (new) | b1161b44a27d7805e73b8bbb1d1c245610b7022f2da49ccfac18d0ed972154ae |
| `.github/workflows/mathkernel-linux.yml` | ccdb18335443011ebc9f183ecfd3cd8c9e1732d44ec535bb8d7ea2a06fab1082 | 0ee2cd2373b009c8193e882effed27396898d44f2c9be473a3a3b57dfa9b087e |
| `ci/mathkernel/Dockerfile` | 0dc712cbafab7dbba07684a229cf35b73241106ef6db437eb1a1e7783fbcf593 | fef148b6668e8d732f0231539c68983541a012aaa54cf7230cd7aee6c91e69b5 |

## The linux-ci change, revised: the manifest check (2026-11-17)

Revised after a review of the six commits above by agents of the authors' family, each finding confirmed by a second agent; part of this tree only if the owner merges it.

| File | sha256 before | sha256 after |
|---|---|---|
| `tools/check_manifests.py` | 6fa83222e8104b3e59a73e2d94c7435da6605f5929efd63e2bdf32b54770de01 | 355e5ff4e88015007c70aa38064f18e9f86034994575479668dd970491fefd83 |

## The linux-ci change, revised: the ledger and the CI document (2026-11-17)

Revised after a review of the six commits above by agents of the authors' family, each finding confirmed by a second agent; part of this tree only if the owner merges it.

| File | sha256 before | sha256 after |
|---|---|---|
| `docs/GUARANTEES-LEDGER.md` | a16ad9cafde68092b6d82ab9edd2a709ad546e747afb984dd5b17b3f1aab5f31 | 3fd71c8d54108d6a42616c5bfe4b9a790d162d4efd141e381dd4e40d9399ff7e |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 737bb1a98093f6de7cf5bf3ccb00a166a954df4568488aac2f7da5ea2ba26252 | 3bfb369d499f23129dc6d6b80bcbba2ed572de2dc198461ffbedae7865c460c0 |

## The linux-ci change, revised: the agent brief, third parties, required checks (2026-11-17)

Revised after a completeness review of the commits above by an agent of the authors' family; part of this tree only if the owner merges it.

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | e965393a41aa54e11245372ec6babcfea4c29ddccdf755ab746c08336278c285 | c878d7b265a76544a6223a405c075b0a322a62f670c6c965007056f786761d19 |
| `THIRD-PARTY.md` | d97c68d41e79695de1b9e8522481212a507ac399e92b6a4e41f695194b3e731f | 055f0f8d5af9590a1f77bc536a9036d8edd6037075b4e676e6d538d160face33 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 3bfb369d499f23129dc6d6b80bcbba2ed572de2dc198461ffbedae7865c460c0 | a493580ad00a7d3a1628e6a5b738b3427419cb096bcca6147629ddf5706f88ad |

## D8: the lines that disagreed with G6 and G4 (2026-11-17)

Present in this tree only by the owner's ruling D8 (a). The texts, old and new, are in the commit that carries this section.

sha256 before and after: `docs/paper/SYSTEM-GUARANTEES.md` 2cfadd0d4bd544aab5f73158b2db508821f6e8d21f360fdb22c87d785df85047, 2c0096fb556e168cd8a662a30912cd63378ce0eeed684ef4bcbd25fc754fa76c
sha256 before and after: `README.md` 200987c9cbc99e405fdac52310d770801fb2950bbe610d8f84c7313274a47e20, 5b94957a82aabdd20de22c651fcd0dd9440a01be63fd89d47d2b475ce256c1cd
sha256 before and after: `kernel/notes/LIMITATIONS.md` b97da394d1287ff1a53f642bca9033730c803bdfad8d5465b88e346c5d13acd4, 19e898ad17f9f026c5a542384b43285c64be20270677d30fd8fc6cbf02bd48c9

## The base image's digest read from the build output (2026-11-18)

Found in the first CI runs; part of this tree only if the owner applies it.

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/mathkernel-linux.yml` | 0ee2cd2373b009c8193e882effed27396898d44f2c9be473a3a3b57dfa9b087e | 5bb305936a06b9b316f311e6d9f567c59bccc89b8c0ce8e506d1357a5d34a1c7 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | a493580ad00a7d3a1628e6a5b738b3427419cb096bcca6147629ddf5706f88ad | d99d28e62efc09f2331b9e0513d9a08c4cca48f20cc41576bbfa1d896f585d6e |

## D10: regraded from the first CI runs (2026-11-18)

Present in this tree only by the owner's ruling on D10's texts.

| File | sha256 before | sha256 after |
|---|---|---|
| `README.md` | 5b94957a82aabdd20de22c651fcd0dd9440a01be63fd89d47d2b475ce256c1cd | e825218a045ce9ad517b82809a2c26da75ad31e298c6b4c4389adb3eb31e206d |
| `docs/GUARANTEES-LEDGER.md` | 3fd71c8d54108d6a42616c5bfe4b9a790d162d4efd141e381dd4e40d9399ff7e | 718ab8e09b8f782933812fa06c96d7a6af8835a664106ef95f0319d4ea4bc327 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | d99d28e62efc09f2331b9e0513d9a08c4cca48f20cc41576bbfa1d896f585d6e | 3e5411b8db017d82cc301c19ca1514373cbf2aa2ab7737157916e75488dc5df3 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 2c0096fb556e168cd8a662a30912cd63378ce0eeed684ef4bcbd25fc754fa76c | 265327ed44718cf01837bd11aedd611e729edd00d7bb326dd1e533e9087e8003 |
| `kernel/notes/LIMITATIONS.md` | 19e898ad17f9f026c5a542384b43285c64be20270677d30fd8fc6cbf02bd48c9 | 5d75e982597d617b346e0f0cc9260848c5ef80f39dd188531d3b523fe4f190fb |
| `kernel/runtime/README.md` | ac840d342c71e7c38fc0ef581c65c2794e09bbd6e007403671adc14606f52912 | 00d36516d6595cb94625b41f16715ef3761e491e9ae4326ffa7ced1599699397 |

## E5: human readers dropped from the paper's next steps (2026-11-18)

Present in this tree only by the owner's ruling E5 (a); the facts that no human outside the authors has read the statements stay.

| File | sha256 before | sha256 after |
|---|---|---|
| `docs/paper/SYSTEM-GUARANTEES.md` | 265327ed44718cf01837bd11aedd611e729edd00d7bb326dd1e533e9087e8003 | 971c7d41b13adafde353e7052de64318a68fbbde5b1199446e3d726bfd4e4780 |

## The GPU note: bit-exact results on Direct3D (2026-11-18)

Added by patch 0016, prepared by the assistant at the owner's request of 2026-11-18; it is part of this tree only if
the owner applies it. An engineering note, graded claim by claim, and one sentence of the paper pointing to it; no
proof source, statement, freeze list or gate is changed.

| File | sha256 before | sha256 after |
|---|---|---|
| `docs/paper/SYSTEM-GUARANTEES.md` | 971c7d41b13adafde353e7052de64318a68fbbde5b1199446e3d726bfd4e4780 | 36fd4f6bed04be3c69899b081895ed778a976ccd0c51b5f3855068834e86ab6d |

| File | sha256 |
|---|---|
| `docs/engineering/GPU-BIT-EXACTNESS.md` | 0a75782fa5e845f495ad54b6dadc70d1b597f54da302316be646d68e59ca9245 |

## Ruling SY-1: `verdandi/` re-pinned at Verðandi's commit 94d7c28 (2026-11-22)

Carries out the owner's ruling SY-1 of 2026-11-21: a change in the Verðandi repository reaches this tree only by a
re-pin. `verdandi/` is now pinned at commit 94d7c28a446cb3df7f0b01d59687f716c9ecb8f8 (tree
79de963f1e7c2f93ed8616eb2396a83d4bbfc879), as the dated note in `PROVENANCE.md` says. The two files it changes
since the import pin are taken from it byte for byte; the manifests are not rewritten.

| File | sha256 before | sha256 after |
|---|---|---|
| `verdandi/mathkernel/F32/README.md` | b03522b16f033201acd86c3384c40ff2897eeb748807e2badf886a7df22ffe1b | a8fa998eacbcc70f9a4785c7c0d56c66c747c196df2692b0b89efd4378a2ad05 |
| `verdandi/mathkernel/F32/LIMITATIONS.md` | (new) | 6d57f39beeab7436e220f867bd043fa356f8fe1a9d42b5aad66573b0bb313567 |

## Ruling S280-25: the records C2 (b) removed, counted (2026-11-22)

Carries out the owner's ruling S280-25 of 2026-11-22. C2 (b)'s scan removed 40 records, 31 under
`verdandi/shell/attest/` and 9 under `verdandi/kernel/attest/`: the 40 rows of the table under ruling C2 (b)
above. The 9 under `verdandi/kernel/attest/` stay removed under C2 (b), as the 31 do. No file changes with this note.

## Drift classification (SY-2) (2026-11-22)

Carries out the owner's ruling SY-2, adopted as S280-26 (a) on 2026-11-22. Each file of `orlog/` and `verdandi/`
that differs from the commit its folder is pinned at has a row: its sha256 before (at the pin, or `absent`) and after
(here, or `removed`), and one class. `RE-PIN <commit>`: the file now equals the original at that commit; for these
rows, before is the file here before the re-pin. `SKULDD-ONLY BY RULING <id>`: a change ruled for this tree alone.
`SENT BACK Verdandi patch <file>`: a change that goes back to Verdandi by its own route, a patch for the owner to
apply to Verdandi's main; the file stays listed until a re-pin makes it equal to Verdandi's. Rows are appended,
never rewritten, and for a file the last row naming it is the one that counts. A path writes the host's name as
`<host>`. `tools/ci/drift.py` holds these rows to the originals' commits and `tools/check_manifests.py` (row M4) to
the manifests.

`orlog/` has no row: none of its files differs from its pin. In `verdandi/`, the two files of the re-pin to 94d7c28
(ruling SY-1, the section above) are RE-PIN rows. `verify/RUNGS.md` and the 40 records removed are Skuldd-only under
ruling C2 (b) (its section above; for `verify/RUNGS.md` as the owner's ruling S280-24 (b) of 2026-11-22 says, and for
the 40 records as S280-25 (a) says). The other seven files changed here go back to Verdandi under ruling XR-1:
`tools/rung.py` by rung 0268's patch, the three files that name an engine by one patch and the three that withhold a
tool's name by another, both made on Verdandi's main 94d7c28 to apply after rung 0268. Each application is the
owner's act and waits for its own restatement.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `verdandi/mathkernel/F32/LIMITATIONS.md` | absent | 6d57f39beeab7436e220f867bd043fa356f8fe1a9d42b5aad66573b0bb313567 | RE-PIN 94d7c28a446cb3df7f0b01d59687f716c9ecb8f8 |
| `verdandi/mathkernel/F32/README.md` | b03522b16f033201acd86c3384c40ff2897eeb748807e2badf886a7df22ffe1b | a8fa998eacbcc70f9a4785c7c0d56c66c747c196df2692b0b89efd4378a2ad05 | RE-PIN 94d7c28a446cb3df7f0b01d59687f716c9ecb8f8 |
| `verdandi/AGENTS.md` | 823e7962c7ddebfde830d64c4230b30ad145e4af3bf82ca806cb11a24e1eae47 | 63ad624f8496d7414b4ddae562ca7491a7d00311842982a6a25e6165671bcfce | SENT BACK Verdandi patch 0002-docs-an-engine-s-name-replaced-by-future-engine-word.patch |
| `verdandi/README.md` | 3a10c7f033d22367739b808650ab8ee5aae0cf5bd0903802cc5cd784e1dd0015 | a1e6ccecbf5301d22ea15f574f3d0c6a718eda30f591183c165b3d1ac9721449 | SENT BACK Verdandi patch 0002-docs-an-engine-s-name-replaced-by-future-engine-word.patch |
| `verdandi/art/README.md` | ec63c93d7be8bfa9ecb0eab9dcfdb2adc6c549af4fbeac6ab33a06bf3e915857 | c541568f4078fb17c638b855b7d23699236994420ecf6babf16fe71da543f191 | SENT BACK Verdandi patch 0002-docs-an-engine-s-name-replaced-by-future-engine-word.patch |
| `verdandi/docs/RESEARCH-FINDINGS.md` | b5ba19c29e0f018137cec4b850e21d1767833d52e8e70f550326c7825030c142 | 22c4b6ab617e53a6fc2160cb9e88ebbd4d52bc371edde445cbbe05f45fc6639c | SENT BACK Verdandi patch 0001-docs-one-tool-s-name-withheld-in-three-documents-as-.patch |
| `verdandi/docs/ROADMAP.md` | dfbbad4bc79a2e101e11b4eb79ed977c561111fe1250283d96ad81ca9e5eda27 | 2702339d36f1f4aafa2310f968e6d5aa810802d1e60cbb0927a3e91f6e1c67d0 | SENT BACK Verdandi patch 0001-docs-one-tool-s-name-withheld-in-three-documents-as-.patch |
| `verdandi/docs/STUDIO-APP.md` | fb7ab399cd1c3d5d729794930e102b59630900516d64431b387eb8485f41bbda | d9ea819deff1d77847cf68b907918b010f0edde8c01e22632ee0f6d79f0cbdd0 | SENT BACK Verdandi patch 0001-docs-one-tool-s-name-withheld-in-three-documents-as-.patch |
| `verdandi/tools/rung.py` | ef1a05823ff3a10c4c619cf015b0acde2450219f8543f336063a8c6a2a99fe47 | de429a26f76514109ab6640ab261131297f53e37a96a4140c94d7426087e908e | SENT BACK Verdandi patch 0001-fix-rung-0268-RUNG-0-at-both-layouts-reads-from-its-.patch |
| `verdandi/verify/RUNGS.md` | 03083a73852306cbc4c4f236c8625106aff72b437c746a09d582a19fd384cabb | f6b6034829e028ef562c570f1e2c935b85d815ebfd8ea019c5e9ab8c7ff140ef | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/bearingfast-<host>.json` | 77dd5d9aff326828db836322f982be8d6750d1837a1e32674e5c01065f1d5296 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/bearingsweep-<host>.json` | cd7344f013e9aa0a95f159cd9f7c2ee7a05804aa3e3021664e31aaece2121e72 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/bench-<host>.json` | b03468815b66c048c63187d981d9e5bbe11beb9e165bbbe43ec5cc147422fa19 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/breakdown-<host>.json` | fe4d11d6bab8c19afaf1c0f350c4d5e57193b784d79a5599b8ba6e60a6711842 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/emit-breakdown-<host>.json` | 3602cfea630c3b54ee153e096698216337f23f0167996f280c87bbc92ef1db50 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/gauntlet1b-<host>.json` | b139058ac3d086a501b30f56fba2517b7301fb99ca3cd05682ea82156fe0dff2 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/gauntlet1c-<host>.json` | d6aea51d52fac2924d1be6d45c8f28e9fd964e2d01aa352969a66e8b0a83b3a1 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/gauntlet2-<host>.json` | 7bc318e0ebb70d0f252c1c4f707b31a62fa316865721d9a3db4ea9b540776c1a | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/kernel/attest/locality0-<host>.json` | d43a385d1b643ee05b45ddc51859bf01a951400c2284dfb45abd778bc03e7ded | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/allocreuse-<host>.json` | 9fd864742aa97afdf794de2a4d35964b8fcb60abc64782aaa3167fa9c8464082 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/allocreuse-confirm-<host>.json` | a44c27a09f3b3db2a305920d1cf7ef5194f31e6d8e311b1d0386fa37c80ba268 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/allocreuse1-<host>.json` | 6a0d1e59f7acbe0482df0183f18e598f2568e9bf313159d389aa9625109f7cab | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/allocreuse1-confirm-<host>.json` | 2a8071e45aedd2f5252c2949c3e477e2c8f8aee2e230d5aefdf3b8a9e080bd59 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/drift-<host>-s1-r1.json` | 2ef5576bb780845f5e9d8d3044716e0539020ce51edd96d921abdd359e2b5ee2 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/drift-<host>-s1-r2.json` | 52475c6410cccfe552545dc02d3a06f762a10824eb173c72ddc8baf2263c018c | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/drift-<host>-s1-r3.json` | 88f961168ff4fa84221723254ac72f06f94d73f0a08f21c2e6dbc97291466154 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/drift-<host>-s1-r4.json` | 1c2cce8d502bac08811d88d0b3cd2dda5ad0f1c78974800c767e1019d677b5fe | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/framesplit-<host>.json` | d5e66f5ac6b35b9a2443bbe5461d7dd5d63aa2c6d68bade4a7e9160ee4d1706d | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/framesplit-confirm-<host>.json` | d4c981e982b5d34ef6237fff38086a37a98df7093d50a370a0c271acb6698fce | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/latency-<host>.json` | 8a5c9c344df04ea6e890375565ffb522ab4d111b18f63599d913aa862803168b | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/latency1-<host>.json` | e0b4be3ab43d5658fd69736b68095ccff794504ccb8eeca3c43d2a3742f6a1e7 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/latency1-confirm-<host>.json` | 9ec5202e1d138d734ac97f1523286d13583461836e2818109e4273fd215109fb | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/latency1r-<host>.json` | b6e18ff1da80447772c441bfd0aa3f5026a982942588e924c1d23f016263e33d | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/latency1r-confirm-<host>.json` | 2cb209877aa87559b00726a1573d8e2083ba465eb6ece5bccdcb5657d8294170 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/liveloop-<host>.json` | b754bdfe42e696d54d44a2cc042fbc6854f5950f91ef5559654d4efc5fcc3fe3 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/livesession-<host>-47ae5de3c73a.json` | c95c5bb11740d9cd69a2490636fd2843dc8f624b7205d0cc3aac8f74567aa161 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/livesession-<host>-5290c848217d.json` | 8dfd490500b59b288894393f35e2571ecf8c0698386df937120ff831693337f4 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/livesession-<host>-a0861e0e837b.json` | cb2caa541ddc9d4cc73431466b1ee04b537eb5b19f4202d6d447226236d2d421 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/livesession-<host>-aa850e786b6f.json` | 21e8f70c174fba05ff13fde7b76fc9e726307c54443612e9f9747260eec51505 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/livesession-<host>-b28e42be62c4.json` | eb53c112e554f78a6819ff63d9365410edc6dcc67a6ed004f7f51454574b084d | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/livesession-<host>-dd874eff3a69.json` | 41e9840d3aed8739d4e7a87bb9d0194e88e08aa58cb6a1daaa9bb4a7d5431608 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/livesession-<host>-e9dafb482675.json` | 7c80b9949059aa88aaba195e87484d7204bc42a550a1f71db2e01eb3eff17967 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/livesession-<host>-eaf27cf3fc0c.json` | 82f21729a95314f795399a65165a2324e959a17faaa8b8a21e9e28867e2c5b2f | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/present-<host>.json` | 54f5d92dad552c952579f7f6879dea6ac355be6955bfdb160537c0a114cf3934 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/presentexact-<host>.json` | 3aee31654edc5249a2f7fa978d514b36c491a8641202991154a497093b5bdc4d | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/presentexact-confirm-<host>.json` | ff165ff860e182307121cb53da3d22d1c98eb5e09579268af53ec84379e9dd06 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/presentscale-<host>.json` | d64e1747bdc441b821a89a8fb201e48004c4d629cecd7f094100201a179fe013 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/presentscale-confirm-<host>.json` | d749c0e49e9bdd510e117e7cb83a4c61a37077f4dfef0d00e83a8c05675e183e | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/presentstretch-<host>.json` | 68462613641dee9288dff428e5a8629d6e8555100380e7a3771bed1dc4d06187 | removed | SKULDD-ONLY BY RULING C2 (b) |
| `verdandi/shell/attest/presentstretch-confirm-<host>.json` | ca89362b18a92c315341dc34cb0f0c11b506bfc5b6747c4f3dd14e4aa8f4fc9b | removed | SKULDD-ONLY BY RULING C2 (b) |

## Push A: the hardening batch, eight gated folders, the boundary map and the records (2026-11-23)

Push A's files as they stand against the commit of patch 0016 version 3, which carries the GPU note at version 3 (the
note's row above names that version's sha256, as 0016 version 3 writes it). The batch carries the owner's rulings
recorded for it (ST-1, TR-1, BM-2 (a), SY-1, SY-2 as S280-26 (a), XR-1, U5, the Turn 280 sheet and its addendum, S282,
S283, S284, IB-1): the CI judge's hardening and its tests; the gated folders `floor32`, `ceil32`, `sincos32n`,
`exp32a`, `rti32`, `order32`, `bits32` and `fclink` in `kernel/coq/`; `BOUNDARIES.md`; `kernel/records/`;
`kernel/notes/FCLINK-TRUSTED-2026-11-22.md`; the drift workflow and its tests; and the documents that describe them.
The first table lists each changed file with its sha256 before (at that commit) and after; the second, each added
file. This file and `PROVENANCE.md` are the manifests check's own and have no rows: their changes are the sections
above (SY-1, S280-25, SY-2) and this one. Under ruling S284-1 (a): the change S283-2 (b) made to `BOUNDARIES.md` was
predicted by a file kept outside this tree, `ext-work/p2/s283/b1-build/PREDICTIONS-b1-build-2026-11-22.txt` (sha256
666fb5427041526a9bcac8f4e462446b3d2fc69ae24d7899f5cf8dc643bfc945).

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/integrity.yml` | b1161b44a27d7805e73b8bbb1d1c245610b7022f2da49ccfac18d0ed972154ae | 5c6c61ae7c671fbbd22b7ed901ea2def8ff5308c4e1303b62e897bc0fdd26241 |
| `.github/workflows/mathkernel-linux.yml` | 5bb305936a06b9b316f311e6d9f567c59bccc89b8c0ce8e506d1357a5d34a1c7 | 72f7975c5ab45628d585b3009f621cddee33c4fd802a2c144c0919f4e527e050 |
| `AGENTS.md` | c878d7b265a76544a6223a405c075b0a322a62f670c6c965007056f786761d19 | 2043600547eabdf36325cde08fe4ae96d4c3d082ebf5dfdff9f397c3526c0603 |
| `README.md` | e825218a045ce9ad517b82809a2c26da75ad31e298c6b4c4389adb3eb31e206d | 5dd6a2935bd51205f86c9a0e754efbcfe3108de5214624f8871144eb8cc1c498 |
| `THEOREMS.md` | e15b0ca9934d8053a56776233b465dcc527a54b7d4cdc9252061bfb8bc26b27c | ac7ee649ddbf442e2eff67dd479609938e5cb6ef3ca3031898e2e4f6df45b81f |
| `ci/mathkernel/Dockerfile` | fef148b6668e8d732f0231539c68983541a012aaa54cf7230cd7aee6c91e69b5 | 4cab83d903f543b3dd9f4391ab7372c6c2d256f6b56409c5462d7d18aaa43b34 |
| `docs/GUARANTEES-LEDGER.md` | 718ab8e09b8f782933812fa06c96d7a6af8835a664106ef95f0319d4ea4bc327 | 9e4c47aa188fe92b2308c531a983c9d90c95e4a1d61cd178421dded0e8be3b5e |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 3e5411b8db017d82cc301c19ca1514373cbf2aa2ab7737157916e75488dc5df3 | c657438b2b6b75f7fbc00566725fc4711b8de2222dcb9f99b9eeb4e9f023d0d8 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 36fd4f6bed04be3c69899b081895ed778a976ccd0c51b5f3855068834e86ab6d | bb59995c3a68f99e26bef34c74f56042b0f662468456e4bc4a571280adc07e2c |
| `kernel/notes/LIMITATIONS.md` | 5d75e982597d617b346e0f0cc9260848c5ef80f39dd188531d3b523fe4f190fb | cc704255ef5a5111e274bbfa1e914426a061e0f138dc3ae9948a987deefaaad6 |
| `tools/check_manifests.py` | 355e5ff4e88015007c70aa38064f18e9f86034994575479668dd970491fefd83 | 99055e86cfcfb0dad86e537292285b2e10bf9334e4e866b3c85338d3b29e1fce |
| `verdandi/mathkernel/F32/README.md` | b03522b16f033201acd86c3384c40ff2897eeb748807e2badf886a7df22ffe1b | a8fa998eacbcc70f9a4785c7c0d56c66c747c196df2692b0b89efd4378a2ad05 |

| File | sha256 |
|---|---|
| `.github/CODEOWNERS` | 21ac17c32495ae9631d103ae9cac09c8bb1b621b8fd4310fb5aa5c011c43a68a |
| `.github/workflows/drift.yml` | 690b85361bdbca642764ffbd9c8aa21c53dd7c89717701e6b552674dd2a7b22f |
| `BOUNDARIES.md` | 914a3f0181a8de5b8de7be154fbdb27cf43dfdb355817f1b58354a6210aef664 |
| `ci/mathkernel/EXPECTED-TOOLCHAIN.txt` | fde0bdb465ace340f2033fe5f77242d3edff0569ed4a3dbcece695b0baefe8c8 |
| `docs/engineering/BRANCH-PROTECTION.md` | 4b7ecb8be166f29447b1822c5eb44477a65565185b73232b7413d718eeed676b |
| `kernel/coq/ANCHORS.md` | eb468f8a780ddf5339275deb1b693d13993a65c90e9af12345dc7cb1ae52016e |
| `kernel/coq/EXPECTED-CI-LIBRARIES.txt` | 7659273d3eda85afdca69cb0fdc6ec64676fec189cc04d11627483db881cf97a |
| `kernel/coq/bits32/BITS32_Statement.v` | c3e65cb7285ddf438145e6fc7284e7749013472b3d4b06f8fc211d345b043e53 |
| `kernel/coq/bits32/Bits32Dec.v` | 1cffafdfe6a79e92b9e080c549de92d0ae7f1fa46d059c47023ee707214a11cb |
| `kernel/coq/bits32/Bits32Link.v` | 448f1405f649903a3cd9a8a79fc59309132e3b143b641bf64b761583d9f89618 |
| `kernel/coq/bits32/Bits32Spec.v` | d4ea1594c30451c6cb42ace43fd5764eed03251d77afb59ba945ed48d46a40d7 |
| `kernel/coq/bits32/Bits32Widen.v` | da39bfd9f5c216e443dde05bfbac94ca87756419d3263a4bdb4036334bd68d5a |
| `kernel/coq/bits32/Closed.v` | 2c0667aecc20ebce9ad234437a7e2f69a7b06776abfae32855167f61b787e48a |
| `kernel/coq/bits32/FROZEN.txt` | f6660ea4c6538b37ff18cf9cf2bc7f2b5bd2229391fcc6062b542d4ae10b738d |
| `kernel/coq/bits32/FROZEN4.txt` | 820e15169d17c2395d9abce4ad687e4e4eb17208bbb0ce2abb77650771d0ca06 |
| `kernel/coq/bits32/Identity.v` | e527cdc8e314b7c97fc4a75a860eabe9743d3b910fc21d890f1f415dde0f0b0a |
| `kernel/coq/bits32/gate.json` | 97ab8aeebf3dd27986a350fe5a30ca39d0576e872aa3666a4578c2e7f6ab4bdb |
| `kernel/coq/bits32/plants/BITS32_Statement_g10_widen_inf_sign_flipped.v` | d0c6cf307e8ce68ecbc1f1c2535ecb3067a74da35c0195726ee283445610480b |
| `kernel/coq/bits32/plants/BITS32_Statement_g11_finite_on_snan.v` | 9ad1fec4230839e0881d0a4a6ae4a150b638d8e5a82d9d76f5c1649ce50d4bfc |
| `kernel/coq/bits32/plants/BITS32_Statement_g1_no_quiet.v` | 4d50f1b694e38327459c830706b95051ca6cb68cb0bdbdf8aeed396ca1637d26 |
| `kernel/coq/bits32/plants/BITS32_Statement_g2_direction_swapped.v` | 15e03907ba945da0294583e726206c17e32b25f2673e6aea8652c5da49e67d23 |
| `kernel/coq/bits32/plants/BITS32_Statement_g3_zero_plus.v` | 47496d536ce30f70716b534a4f5fd6d3a5ba96777f994fd909a5838a28a847b7 |
| `kernel/coq/bits32/plants/BITS32_Statement_g4_k_off_by_one.v` | 19b111c8f6d69e9ffcf889e416140946b13dbbcf71a8f2e82f6d4ed9ce6d4e8f |
| `kernel/coq/bits32/plants/BITS32_Statement_g5_widen_zero_unsigned.v` | 5478ed55101e6edd13744477ad285ac48c5e4faa9258c8eb795c2328554167ab |
| `kernel/coq/bits32/plants/BITS32_Statement_g6_store_nan_included.v` | 5b297364c1d54d689a6fae4f318d6429854bd2563831886c499aa0cd2946d213 |
| `kernel/coq/bits32/plants/BITS32_Statement_g7_widen_nan_to_inf.v` | 53ff2b4a30d87514f5f69009c47a1ecb788c13ea76e4adcb4ec62004f54401eb |
| `kernel/coq/bits32/plants/BITS32_Statement_g8_range_wrap.v` | c7eeebceeaf86f372ba6144ae74ba5e88ccab6fe415be36d21f921ad409279a1 |
| `kernel/coq/bits32/plants/BITS32_Statement_g9_nan_sign_flipped.v` | b14f1e8d200d3e57eec74be0e1b6b9a34ccba87176cfb2ba63f889af78cc24ee |
| `kernel/coq/bits32/plants/Bits32Dec_admitted.v` | 0d22f7deef5755dd8676370d2894567c892845aa52a62fabc562c228c4a93814 |
| `kernel/coq/bits32/plants/Bits32Widen_axiom.v` | f18a8f09321921aab8cf1a5fc5f91d991418d7e2c3a0c0b9328e37ff9fc94f3f |
| `kernel/coq/bits32/plants/Closed_guard.v` | b65f043669036ebc78a7a230ed416efa65a69d38ad04d5fc8d26cad059b8ed84 |
| `kernel/coq/bits32/plants/Closed_seven_of_eight.v` | 21881dd513ec70eb8163d0a701af02fc84112381ccbb3355c8a0656c4b3955e5 |
| `kernel/coq/ceil32/CEIL32_Statement.v` | 2a2f21678a040cc49896146001e26f42e1258118b9496271afdde6aab0dd37a3 |
| `kernel/coq/ceil32/Ceil32.v` | d2eafd51d8a4eb71f9f586d318ca9c0709eb9826d1a6af68e1e12d4736e616cf |
| `kernel/coq/ceil32/CeilIEEE.v` | 403456e8e40a5ad263aea960cc97542a5c64e71515f09b2c998fff437aa851e7 |
| `kernel/coq/ceil32/Closed.v` | 77f1cd02e1c6cff60f9cad6642459db0385807775d13e1d94398ce09e78693f5 |
| `kernel/coq/ceil32/FROZEN.txt` | c1de4e89183c7493c4eb59af1882c0344ddea963a312f206829a3bf92ee577ff |
| `kernel/coq/ceil32/FROZEN4.txt` | 468d29c862d8e14338fb1434f24cc839e1c8a003a9ebb09ca60c5b6c9ce5ad23 |
| `kernel/coq/ceil32/Identity.v` | 1a490769256159ac29b61574aa1e96255dd4e0455ee33715128d51601c6daaa0 |
| `kernel/coq/ceil32/gate.json` | d7af1ba2950f14400acefbec5fdbbd8e009d25b9501108c219b02781c27c6fcf |
| `kernel/coq/ceil32/plants/CEIL32_Statement_format64_exact.v` | 60f399e05e0e23a774daa57916a0960358c40b5a09fe887d00027a9ad204e13f |
| `kernel/coq/ceil32/plants/CEIL32_Statement_ieee_other_mode.v` | cda223444f4d90ff7ddaafc3d92566624d7b9828c0cda049029e02d9f47ca2a6 |
| `kernel/coq/ceil32/plants/CEIL32_Statement_no_step.v` | e4779230ccc821e7eef84d8a22bc0da798756c53d37514009d9200c4ce2daa6f |
| `kernel/coq/ceil32/plants/CEIL32_Statement_sign_always_plus.v` | 41a65ac5a8a25deb16b1ac116e8b0fea5d8e91ec94f78fa5dd5bebe94a556373 |
| `kernel/coq/ceil32/plants/CEIL32_Statement_value_no_finite.v` | 8f3d25ad9fce11892ddb16d015499155dde8a5def0b50d4fa509e19217091d92 |
| `kernel/coq/ceil32/plants/Ceil32_admitted.v` | 74fae90cddc1e30582885d9e88bec2ff080ddac5141cdeedd1120471a13c6f8d |
| `kernel/coq/ceil32/plants/Ceil32_mul0_axiom.v` | 0e2384a5acdf041f11cfa986b9f3620a3634672077114db0395f5731aeaccef7 |
| `kernel/coq/ceil32/plants/Closed_four_of_five.v` | 1ebef64cdf94f5b7ef9fc84fc8219f572f203d8085dec6031834b5b7f55c85c1 |
| `kernel/coq/ceil32/plants/Closed_guard.v` | cb5047136ca2b1f608445aeb97b0186342718566678ccb186b1b9feed8924d60 |
| `kernel/coq/exp32a/EXP32_ADJ_Statement.v` | aa266075c8a8560f23c96467892c9fd14a2eb232d93b7bc281cff0584120c493 |
| `kernel/coq/exp32a/Exp32Adj.v` | f0e9bd24aa185f04994a4a48c4f17fbf229e5b7246c56a0569aba81d2a76928f |
| `kernel/coq/exp32a/FROZEN.txt` | 6b15bfb9208e8a1d7b846d59efcf77a5c7d98f33315a8441c23218d6d300c58e |
| `kernel/coq/exp32a/FROZEN4.txt` | 08c9c09cd28ffcea6cac962e759c3d056fc87e3cbb7b14e64729c20cc95ed2b4 |
| `kernel/coq/exp32a/Identity.v` | b4c69bc9925c7eb0287d6f9c99f0d0dcd17082f2bf18f3b58d7a5185866eed85 |
| `kernel/coq/exp32a/gate.json` | 4951e310284a9d0c113c127929809feac70f44f55f8beba43898aa66bd6d9eae |
| `kernel/coq/exp32a/plants/EXP32_ADJ_Statement_claim_at_xmax.v` | 0b5942a97ea4136059a78c607a2830efdaf5cc8f10d4226ebd23ced35b10fa86 |
| `kernel/coq/exp32a/plants/EXP32_ADJ_Statement_not_format.v` | c7a974bb96d1cdffaa639d9786305351f16091d7ffdc6d0873361256b9a0c88c |
| `kernel/coq/exp32a/plants/EXP32_ADJ_Statement_xnext_two_steps.v` | 1a0e539eaa9236ac4c9c3d4f083d98a9ee7c1055ad95f9d970912b1fc48b9fa0 |
| `kernel/coq/exp32a/plants/Exp32Adj_admitted.v` | 4d52dc65029c007e3bc07ac3103db2b0896b0f9c85d3e7caeb5d9bb183f9867d |
| `kernel/coq/exp32a/plants/Exp32Adj_four_parts.v` | 3a69ca220dca21badabb7eb2564b372f77d21a401224e013156dcec61e813fd1 |
| `kernel/coq/exp32a/plants/Exp32Adj_guard.v` | 109cb2408c7c19e6c865cdb2cf2195a2cd20152e529f77865c233236452b0476 |
| `kernel/coq/exp32a/plants/Exp32Adj_sharp_axiom.v` | 3f3ce57ebc8f1413c10bc14d0c7cc8e2b66beae657b55eec8400f746755273b5 |
| `kernel/coq/fclink/CPrint.v` | 1a2be9a46d46ab8956765cc21a38be79e8f71600fbe9ea37c579ab7739859ed5 |
| `kernel/coq/fclink/Closed.v` | 2c04676e31918be724660dde13d481e48bbdf2284444b2b744dcb56968396d75 |
| `kernel/coq/fclink/FCLINK_Statement.v` | b974b59c98d88ee935a003a51e9895f01c6d316a48ec7d5332617c1f9396ea4e |
| `kernel/coq/fclink/FROZEN.txt` | 923501fba9f1015be3435614f810bbed401f109696cd8ffee234d5abe0a8d96a |
| `kernel/coq/fclink/FROZEN4.txt` | 96ac2c42d44ef185ac8b70ab12da628268ab1471907ac4a5df5a97d3305b0dfa |
| `kernel/coq/fclink/Identity.v` | c8f6199f4fd91d24859ed65321eb9bf8001337ecdd4c5345a5255f6f6c75a55e |
| `kernel/coq/fclink/KernelText.v` | aa89a5557f5b8cf10709206fe267ffdba68b93e2322f61b3e7384cf8323456e7 |
| `kernel/coq/fclink/Link.v` | 1f6efdcc7fd06a8bca8830e274c1902dd6cdb30d04e1fadf275251e5f5cd7dc5 |
| `kernel/coq/fclink/gate.json` | 45a301de80e80ffb4002828d1267c5574c368062e7414fe1ef6859fe55b37d88 |
| `kernel/coq/fclink/gen_kernel_text.py` | 79dca82136338b94a6ac13c54b6dc26ac4cbcb5a47b2b911b19a214ace90b7dc |
| `kernel/coq/fclink/plants/CPrint_sub_plus.v` | dec809c4e389b3eecc887bb3436b0c6ac293f9ccc3a3f2a88c37c4b11ba70583 |
| `kernel/coq/fclink/plants/Closed_guard.v` | 823aa2b21d6046a8f7f99ca50cced19cd04b99c939b6e0c032ae028c15a4f538 |
| `kernel/coq/fclink/plants/Closed_three_of_four.v` | 93cdd7f3cf3410ced07eef8d2a47a9a6968bd2689a1a6941ed7d0d4ec024457e |
| `kernel/coq/fclink/plants/FCLINK_Statement_fields_no_mul.v` | 404855a960d39fe983bebe91fc0028e4c953eb22fe7f5c36cace5afd6dba456e |
| `kernel/coq/fclink/plants/FCLINK_Statement_param_floor_ceil.v` | 1749c24077a74dfcc43b8c98d23381868f9cff0e2a9747b2b76b121cd4ee04ad |
| `kernel/coq/fclink/plants/KernelText_cst_big_2p22.v` | d423fa2b069e20d826ed4f2ce1359555fcc61858ad43598953e970f7336a08ad |
| `kernel/coq/fclink/plants/KernelText_cst_cn_odd.v` | 42bac4a79c331b7b4f7ec3ca71658f45d2d69ba4cad3e6dd7c1e1d8a93b485da |
| `kernel/coq/fclink/plants/KernelText_equiv_big_lt.v` | fca3fdd29bc649ae69d744d0264bcd92f8f567bcdb5154901cbdc917c07f3111 |
| `kernel/coq/fclink/plants/KernelText_hand_edited.v` | fea8c53b460aa8fbdf66b28ec4439b705e650c376fe9026b87cd8274c4b03ff1 |
| `kernel/coq/fclink/plants/KernelText_nostep.v` | b60828d1310d22569d7f8cf280fb6fa411cfffd3c231d5e93c234ba2c127a4b8 |
| `kernel/coq/fclink/plants/KernelText_op_lt_le.v` | fb280e6f3a13e284a24fb8e6ff4201777cb61040903f57cbf57989b1df1a4712 |
| `kernel/coq/fclink/plants/KernelText_op_lt_le_ceil.v` | b8cec0782e735486e657f981cdf7953fbdbcb775269d1e44b1a5edf76ae4f34b |
| `kernel/coq/fclink/plants/Link_admitted.v` | 80aa36941ebdf2c0c1f0324d6983c68fe9b43d55c18cd5c3c97323211bb7013a |
| `kernel/coq/fclink/plants/Link_param_axiom.v` | 5599628250baafc29e4214d58986012d198f8e9a00b073e8da5b5d9a064909c9 |
| `kernel/coq/fclink/sweep_fc2.c` | 924bd031c84172fd98203f1b755f1f63b8cc62aecd76bd6358273f00fc2a7005 |
| `kernel/coq/floor32/Closed.v` | 5db3fc8ecb56f3608db542e7f7ed7110bf89b1490657d7a264997b9cc270837e |
| `kernel/coq/floor32/FLOOR32_Statement.v` | 32109ba742e330fc72e41014efabe2f42403c1331425b03c91aba155e0a16c7c |
| `kernel/coq/floor32/FROZEN.txt` | e1a676f02422f6a8f1024240e829543dd8aac631c3eff6abead22b329802d2ee |
| `kernel/coq/floor32/FROZEN4.txt` | 62db0a2ec778fb51c5e274b6df8784ad18b67940c33b273174f6df59e69a4998 |
| `kernel/coq/floor32/Floor32.v` | ef9aa247ba285645a2cecb6f777aa3391124d6bd5d4febaf46c33a59f88c7b31 |
| `kernel/coq/floor32/FloorIEEE.v` | 643ae58992b4bfe6982904a2f4d83cbfb2c31a0fed2eada0b29e83c66fdc5fb5 |
| `kernel/coq/floor32/Identity.v` | 1e014ae71895cb73e0791b8bfb77bb8629af3ec43ba354c9339fe99a78ef3d5f |
| `kernel/coq/floor32/gate.json` | 46c0c5f810110fb1b393c3718030af0de906a013a5ee67772e866b014142d07e |
| `kernel/coq/floor32/plants/Closed_four_of_five.v` | c8c857f27ddb4cd1deae337c9687e4bd15ab6ea5a56318a8cba0381cdd24d456 |
| `kernel/coq/floor32/plants/Closed_guard.v` | fbda8593a3562ec5917d79c7682818fb52807de8c8ca189a47e0cdd3f91a7162 |
| `kernel/coq/floor32/plants/FLOOR32_Statement_format64_exact.v` | 84328e7f7c59f5812bd62b73a8d0b313901358a95e1f609acf62486a63c92dda |
| `kernel/coq/floor32/plants/FLOOR32_Statement_ieee_other_mode.v` | 20ab6e9e4d57f3687fd964ebb2e493a407f03d9116685be1b2b620d66d79984c |
| `kernel/coq/floor32/plants/FLOOR32_Statement_no_step.v` | 0074c4492e8ee8325a094e7f6449b76dba56cb3850a2c4cc73468a8e738c3f28 |
| `kernel/coq/floor32/plants/FLOOR32_Statement_sign_always_plus.v` | 3a210ba12d3a9c2f582e5e69b22a36b1bbcf51e47b517116e4d12e97b2980695 |
| `kernel/coq/floor32/plants/FLOOR32_Statement_value_no_finite.v` | 0bfa208aa47bd2dd1501ef7952efe4ab9472870d6e88926d15ad1184118f78a8 |
| `kernel/coq/floor32/plants/Floor32_admitted.v` | f09c07a163186bc02e08a4d32954eae4705dc57e3167961859edb29734fc6090 |
| `kernel/coq/floor32/plants/Floor32_mul0_axiom.v` | 5fb70efc5b363a77e82d24f75407f7bd4e36774a9abeb2efc9ce28154c4b56ab |
| `kernel/coq/order32/Closed.v` | b3a24d49b71c6d3bf286fee3d4d742e4cabee62fee9ea686bedf8acd44fc3da2 |
| `kernel/coq/order32/FROZEN.txt` | 0e665e29e87907a68a56ae41f558b889e7e1ee97587184e74aaaae6dc22e74a4 |
| `kernel/coq/order32/FROZEN4.txt` | 0ea74cf1267a35e0d988c2c1efb8be5f5457c24d3f189de0ca1f75bc37133484 |
| `kernel/coq/order32/Identity.v` | 7971f41330b12899533ecb8a3e54d9cba03beb6d54994e0ffa0a1607f0dba2c6 |
| `kernel/coq/order32/ORDER32_Statement.v` | aa229794a1b476c3da3488aa9db96ad150761dff6da22f0c9937d069bd17cbab |
| `kernel/coq/order32/Order32.v` | c9c886eef0406400739f1c914e86a17e6843ecdab8d8beeda22dd84fe21c3775 |
| `kernel/coq/order32/gate.json` | d66a9ce2be2e1311a303911b0ce5f2c247310f4fe35a50892c593f7bccde8f16 |
| `kernel/coq/order32/plants/Closed_guard.v` | 72f7a927a2c610c83beac7095d17215f5e9a3527cf7694917bdd44815b480c4d |
| `kernel/coq/order32/plants/Closed_ten_of_eleven.v` | 54b127319f1addc335ff79937573e521a9d24f56339f723323e46e363f0e64f1 |
| `kernel/coq/order32/plants/ORDER32_Statement_diff_one_only.v` | 7cb53a9079f3c69546d4110fb6a138b5a88c3a7d5556e1af7a24951f62ededa8 |
| `kernel/coq/order32/plants/ORDER32_Statement_eq_int_no_format32.v` | 49d96cc91fa0ba1460e276ab75701cb29f26ecff5d3db609f3c649f45eb9a92b |
| `kernel/coq/order32/plants/ORDER32_Statement_eq_int_opp.v` | 306a7d802762c9bc57f9924dd37c2b5f98b9f021e886fbb05f87de70d92e31c5 |
| `kernel/coq/order32/plants/ORDER32_Statement_fix_no_format32.v` | 8f7827f90140858d052b9f00e742c8ff9dc74ed31eb12d017029264d60e36dd6 |
| `kernel/coq/order32/plants/ORDER32_Statement_fix_opp.v` | 0dbfc59a6514c5b888a4a2004f81470f96fa9db876fbc2f138ea3f3033e47fed |
| `kernel/coq/order32/plants/ORDER32_Statement_idem_is_identity.v` | ce56c22dc7d490d3d3ad4d37ce238bbe3c43b570cd7833dde8c0d1c19d0deb33 |
| `kernel/coq/order32/plants/ORDER32_Statement_mono_strict.v` | 1b3396afb0edd8d14362c670f7905f319292dc47efa31a647315ddbef3a75f7b |
| `kernel/coq/order32/plants/ORDER32_Statement_neg_no_outer_opp.v` | 4af3f83e359971a6be264d35e078a88ecf0e6af519ea2ebac955c7d60fa5ebf1 |
| `kernel/coq/order32/plants/ORDER32_Statement_ord_leb_nan_premise.v` | 726c1b6d48fb44003b68b2881e0650f7bcc475692468ed2f8e45f7e49c46fe61 |
| `kernel/coq/order32/plants/ORDER32_Statement_ord_leb_strict.v` | afd0beed6306fbfb024621a752bb683033d1acbc5bffb8a522a83024dbf92391 |
| `kernel/coq/order32/plants/ORDER32_Statement_ord_nan_eq.v` | 324b5401a7c820a38e8d5bc1e869892d66e5a533cacb810ba32e663ff90c71d6 |
| `kernel/coq/order32/plants/ORDER32_Statement_ord_nan_nonfinite_premise.v` | 91b3341d63e9a68c108e15025e76e362154184eca85054dde4b6703e4dd20a8c |
| `kernel/coq/order32/plants/ORDER32_Statement_ord_r_swapped.v` | 89e4e5258117521a3683535671f25c833d7c1a106590de17d01e692d85eb1608 |
| `kernel/coq/order32/plants/ORDER32_Statement_total_eq_false.v` | df31c3d8bd8d7e273f218bac7c9f4fce1824c3584f28ac6f585ffaffde8d41e7 |
| `kernel/coq/order32/plants/ORDER32_Statement_total_eq_true.v` | 58f79b8b2307307e342e6ccb6e5737c55f10e9cec65840b7d8bc7d46e00a60d9 |
| `kernel/coq/order32/plants/ORDER32_Statement_total_nn_flipped.v` | 2a51a789a3ce983cf0eea16df85ca2150dc139ae17afbad26e9cd09fe8e816db |
| `kernel/coq/order32/plants/ORDER32_Statement_total_zero_reversed.v` | 6685c4fa475a274971823ac318cc537de1f5a400136ffc45ab22b77ceb498792 |
| `kernel/coq/order32/plants/Order32_admitted.v` | 22f6dc9e05ece809ef3fe12a2684cc5599576221fea59e3def7c7190bae8b683 |
| `kernel/coq/order32/plants/Order32_bleb_inf_axiom.v` | 3f1ef31d627cfa5fa39b0d25af3f679e678ec23f2b95f9a06e8c43e2c2bcdf46 |
| `kernel/coq/rti32/BnRTI.v` | e9a4a2541658b824e1b017be7e26ec33e0566706f6eb16ba89794b544615e525 |
| `kernel/coq/rti32/CeilRTI.v` | 1d3dd06014c1059e1b8f90c47c26dce7bb752092d72b630f3e3971c4cff82cd5 |
| `kernel/coq/rti32/Closed.v` | 38d0fcc04660ee4fb29e8775f4995bf87f694a5d599d3157674d600993f98d8c |
| `kernel/coq/rti32/FROZEN.txt` | b4ce0e49397bf61cdf78aed3102c75524dbb0a3c72a96da20bea6d278823ec5d |
| `kernel/coq/rti32/FROZEN4.txt` | 1f0c20067174f98ce74c4c9d7e3377ee204b9c5618e3d790a1d891175a41885f |
| `kernel/coq/rti32/FloorRTI.v` | 2c30b86368ea1843a9a667b781769d5a980e81a7a1c48a8998b391333891f6df |
| `kernel/coq/rti32/Identity.v` | ad20a4b47ed6bcd9d3027f6f5d8bb96b95e3ef4848fa66a695473c9525bd2d10 |
| `kernel/coq/rti32/RTI32_Statement.v` | c880889571705e6760d35e8fe9badab376b2d5e64e339bc45a658e5d58c119b7 |
| `kernel/coq/rti32/gate.json` | 8c6380ec11858aab2552cb77bdca28eb886fde1707af8998576d23a613d6b887 |
| `kernel/coq/rti32/plants/BnRTI_axiom.v` | b0ec9ffbae9f11076663937e2c2d2889021ddea953795ba3932fdba8ef8c456e |
| `kernel/coq/rti32/plants/Closed_four_of_five.v` | d466e3274f50eb96cf3a8f0c006cb2aabcb81358cc88940ce8e47cd19379543a |
| `kernel/coq/rti32/plants/Closed_guard.v` | 29822bfa5ddce0f82f7a618f511ec8e3c507b31b000076b86026448dfaad0dab |
| `kernel/coq/rti32/plants/FloorRTI_admitted.v` | be7fe48bcc9a24869d350f5a2e06881654fbd49b7aafa969eca50bacd059b6a7 |
| `kernel/coq/rti32/plants/RTI32_Statement_bn_other_mode.v` | 1e6bc5a23282d11a7ae3017181c4d395136ecdd9c5a7070ced4c719f308a50bc |
| `kernel/coq/rti32/plants/RTI32_Statement_cl32_strict.v` | eb2b0f185fdd7143bc44fdf1442ef84120c57f598d05fdf5a887599f155f796c |
| `kernel/coq/rti32/plants/RTI32_Statement_fl32_strict.v` | 92e4b8439acba9aca52e2c95ca0a8f7ee5563c68f20abcc5e43f51b4daf2c8ca |
| `kernel/coq/rti32/plants/RTI32_Statement_inf_may_be_nan.v` | c7824297d27615a049d78ee009d5dec8793c116b97f44708daf63bbc6b6c0ded |
| `kernel/coq/rti32/plants/RTI32_Statement_inf_sign_flip.v` | 74284be9a6e90ff254e9aa7b0ddb597c7618959bac2c73af3ce1d5eadc41fa83 |
| `kernel/coq/rti32/plants/RTI32_Statement_inf_to_nan.v` | db2fb182bb809951e7b0f0d58b4c5fa8e2047194aa889947db0c7b63e546242c |
| `kernel/coq/rti32/plants/RTI32_Statement_nan_not_nan.v` | cefa8d9828affbba60ac8505ce8ba1fe40e3f774d42f787414ffa1d364dc9740 |
| `kernel/coq/rti32/plants/RTI32_Statement_no_finite.v` | b05c5760d56c8322c965c04ff23724de50342b0f735847b9b427406c5d326fba |
| `kernel/coq/rti32/plants/RTI32_Statement_no_greatest.v` | 464b87c04564f73e62284e096e48cd35ef0ed0d6d54ce668fa4e570e5a361aaf |
| `kernel/coq/rti32/plants/RTI32_Statement_no_premise.v` | 1fac48b00995f29e4bbbee5be801918a653024166ccbfae34722a0df99b0f7a6 |
| `kernel/coq/rti32/plants/RTI32_Statement_other_mode.v` | 1263074f3a72b0230dc70ae5d28f222ced99452ba04a5fb4c8b2e5fc1ca4ab4b |
| `kernel/coq/rti32/plants/RTI32_Statement_zero_sign_plus.v` | 2a690879f5fec9c78e9d38f4284f966dfa8de8e6317bf096a2d7211a19d0126f |
| `kernel/coq/rti32/plants/RTI32_Statement_zero_sign_plus_up.v` | 2c7ffa35c48d6dd207d045f69b3808f4068bbf9ea49b2fe227ff16e69715ad52 |
| `kernel/coq/sincos32n/FROZEN.txt` | ec71114f25851e5e0ae03272c84973884ee06770a2c4ddda5210769c2ff775a6 |
| `kernel/coq/sincos32n/FROZEN4.txt` | 7cf75e2cc75e86c07110eee868c72e5db56e00f62001c91ad0193f57a15a3558 |
| `kernel/coq/sincos32n/Identity.v` | 0d082829c218f4cab642230549ecd15080103c7e045779fe3b84bf089c7f4e5c |
| `kernel/coq/sincos32n/Nonzero.v` | 52d8b452c4a5afe67ad7cade2046bac9b8093b875395eb1625b7704ce4b34c1c |
| `kernel/coq/sincos32n/SINCOS32_NONZERO_Statement.v` | b3ea4523f9a0f752a0c203046cc84e9115f6ed4d902014aeffae7ede59fe71ee |
| `kernel/coq/sincos32n/gate.json` | 9608f940b95bdd198ed187ecf6577b8744ff6d5a521f847eaa3f09aba28826be |
| `kernel/coq/sincos32n/plants/Nonzero_admitted.v` | 97de2497728dd2b4b9a9e477d813bc49869247f71bdca157bad2ad0e9ef45131 |
| `kernel/coq/sincos32n/plants/Nonzero_guard.v` | 47e7e22c5b30a60bd4779859fd4b3d60b0adcbbb0c247323e3f3f819e873db2d |
| `kernel/coq/sincos32n/plants/Nonzero_halves_axiom.v` | e8afd13a6b19cc24237b1869d8f5753151e7c901fa4c9a901a5d7f1757f645cc |
| `kernel/coq/sincos32n/plants/Nonzero_sine_only.v` | fdcaacdf0afe9cbb27316dbba9cb436b686036f5e9a350fae75ba041bac6c215 |
| `kernel/coq/sincos32n/plants/SINCOS32_NONZERO_Statement_cos_crossed.v` | fc6767a7ed65929402a35bde25f3715bcd43ebc91e06d88b2d2cfb223d7afc4c |
| `kernel/coq/sincos32n/plants/SINCOS32_NONZERO_Statement_sin_format64.v` | 4302a3425396f26555555d7f17670a4386c92e9c1d057113171285ad05eeef41 |
| `kernel/coq/sincos32n/plants/SINCOS32_NONZERO_Statement_sin_no_premise.v` | 3ca465ebd698a8350a816fe33c973423f94124c4ac2c7cf586182f6988d9742d |
| `kernel/hardening/features/PREDICTIONS-row4-2026-11-18.md` | 29d657f9e3e06f35a700f12bc1dce5c9ac5c2c5c433b53bf887e3514a1a7bc04 |
| `kernel/hardening/features/feature_row4.py` | 8bc817c866f8912c30c2ca357e5f4c3ecbe535ce380f89dc1859081ecf4e5262 |
| `kernel/hardening/features/make_feature_plants4.py` | b7587e22c7495975d59c2380aa8fc301c0fd5fa934685c42ccaabce3e683d0b3 |
| `kernel/hardening/features/plants4/decoy4_at_sign.v` | a29a52be31b460334c0e5200fcf352391ee9f21932ba2e8dd0334c34bd98232d |
| `kernel/hardening/features/plants4/decoy4_attribute_comment.v` | ddaa785dda6be570bd9dd7994b7ac095d9aa0ca1e20317d0624255a7e55eef88 |
| `kernel/hardening/features/plants4/decoy4_attribute_strings.v` | 198c359fcd586aada50dd99cd2562b57cc340ea181b432b5d3cfea746cde856e |
| `kernel/hardening/features/plants4/decoy4_attribute_words.v` | 3baabd822269fd48b2b3aed8f53b5be7d85f5fccdcd6c882d2fdbb4453be10ee |
| `kernel/hardening/features/plants4/decoy4_class_reported.v` | 13857753fe649dd7ce35b8d10aad2ca1721badd13688ba7c8e94ea9e7b7e53b4 |
| `kernel/hardening/features/plants4/decoy4_comment.v` | 1e2c10c6bc31cfc047f0f8fa8af1f7eaf19b2cae5aa2fd4c938dd9d14da0738c |
| `kernel/hardening/features/plants4/decoy4_from_require.v` | 2075acec659ab8791b44774cc1f22d8ef4cc6914f1cf5b9897ec5cfcc14f7a6d |
| `kernel/hardening/features/plants4/decoy4_identifiers.v` | 9711e841306a820eecd0302d002fd7b8d1d8b5f3891a6cffabac46c43cc817b6 |
| `kernel/hardening/features/plants4/decoy4_instances.v` | bbc8c70e48a1ddb645211f6a064572e8350aaa9ea6f706a67af5d05d92e4be08 |
| `kernel/hardening/features/plants4/decoy4_load_comment.v` | dfa67d3ebdcf9c4873c943cdebdb257959ccd398e73860e86a3ae02f2633365d |
| `kernel/hardening/features/plants4/decoy4_load_identifiers.v` | cf03262564dc792140a604eab49dc5a8252b1cff323664e06fcee57aa5ae5597 |
| `kernel/hardening/features/plants4/decoy4_load_string.v` | 46690a359ff492836ea11ae36909021a1c7e4ed0e524a42563337aa0a00bdedb |
| `kernel/hardening/features/plants4/decoy4_lowercase.v` | 8c24b9d84cf6323b565908b9a1a3b1b9a8cbbd49f61a214413cb00645d78d51c |
| `kernel/hardening/features/plants4/decoy4_module_comment_string.v` | 8354878fafc4bdc9c3c84da66605834eb07cfa78bc1d1dc5dc067bc147685f7d |
| `kernel/hardening/features/plants4/decoy4_module_plain.v` | 03abb03486aafce96b98018604241881d74609f3c4213d9fcf89a4d542e2d55c |
| `kernel/hardening/features/plants4/decoy4_module_plain_forms.v` | e5217fe4a6d36eefc33baa5b40aa153c7f6d500c0c93529156e01c7bd268327d |
| `kernel/hardening/features/plants4/decoy4_module_word_comment.v` | 8ca73d6dd4d96bf28efb2c7e7d32d1fc0e5912b91e4f76f188d069082c099338 |
| `kernel/hardening/features/plants4/decoy4_module_words.v` | 0b1a6631a066aec9efb87d47d3e266e08fdd7339ea5218d6223c02c567ef86ba |
| `kernel/hardening/features/plants4/decoy4_other_attributes.v` | a0b4976e4d823591a34df39ef1b80f49fc64114b59b4df699cb89943dac1e2bd |
| `kernel/hardening/features/plants4/decoy4_state_comment.v` | e94e4de2f19ba9e90d400921dbbb9bcfef23d4e2116ec570b8ecfd9000917786 |
| `kernel/hardening/features/plants4/decoy4_state_string.v` | 624b54702c32c3f542847ef6c3f5ef2d076c9a82a6fc5a83e423a449c58ebafc |
| `kernel/hardening/features/plants4/decoy4_string.v` | 356ca441941d126632c29b2907f77c3abd34d004262fd1479623e07026122291 |
| `kernel/hardening/features/plants4/decoy4_string_in_comment.v` | 394fc8273150ae1aa8fcec973d97f4a99ebb3c2cef61da98f05b9e456fac6848 |
| `kernel/hardening/features/plants4/evade4_conjectures_after_string_in_comment.v` | 6e1a3f4126d43004fd4e60becb17ba9aa89ce21f866c813f8598c5ca825bfda1 |
| `kernel/hardening/features/plants4/evade4_context_after_string_in_comment.v` | ccf0c228b31ace551d2507f71e267d573e0ca062d83ac26f76b2dc4d3b2b42b1 |
| `kernel/hardening/features/plants4/evade4_module_comment.v` | f73c2147f86e0a7c56d63b4015a9dee0d6fdb3c1c63f246507fb305b326b08af |
| `kernel/hardening/features/plants4/evade4_program_attribute_bracket_in_comment.v` | 0be822c4abccb33cac21cabf9988951d69a52a196f6f4fba444be07c4607de43 |
| `kernel/hardening/features/plants4/evade4_program_attribute_bracket_in_string.v` | ac5a4783e47ab681fef26f8ccb1cecbf65ba144d21a924986198fc4c75743548 |
| `kernel/hardening/features/plants4/evade4_program_attribute_multiline.v` | 0b32aadf21a6d273eebfb0bc7b710d9fefb8c5c34a8a5347df065ef11e614adc |
| `kernel/hardening/features/plants4/evade4_split_declare_instance.v` | dc33d7b6db957ffe650563500002c296b5456991a681e63be54b0fff2eb1faf4 |
| `kernel/hardening/features/plants4/evade4_split_solve_all_obligations.v` | a5d80402174404dac6739347801d5b8ba3bdf6ea2bb02b2c77527b61495ca248 |
| `kernel/hardening/features/plants4/input4_absolute.txt` | ec48307e536c4947bfa8a0dc5f586a7d6a3a2493b988caa822bda7351e96f745 |
| `kernel/hardening/features/plants4/input4_backslash.txt` | 9eca1cce7e992b7be6134e2d4795ce6414b2e29917070a658198cce0815f881f |
| `kernel/hardening/features/plants4/input4_bad_line.txt` | 4c332a6f5b61698daccda87eda302d854e0b19ae3cdd94e11c96a324d49f27ac |
| `kernel/hardening/features/plants4/input4_dotdot.txt` | ff28954f06dffc5673af4737fbcf8cdec6062a8a2e47aec3827225d0180d679b |
| `kernel/hardening/features/plants4/input4_duplicate.txt` | 427ea8ddbde3ac052146faa7dff670b5f6595f11cd31da0a14f14e701db8cb90 |
| `kernel/hardening/features/plants4/input4_empty.txt` | 7ca4d0ee58fa3af484c46f826063ba7fadcfae7e1c8d724066a197dd3c20181a |
| `kernel/hardening/features/plants4/input4_hash_mismatch.txt` | 6a518a01f21e80117feece9f65fa8ecbdfd358c41080dd9122706b37ae64db26 |
| `kernel/hardening/features/plants4/input4_hidden_cr.txt` | 32ff4d31de0ac50fd70d6db9b7dbb58732f712e130a89aa1667f7248394a258c |
| `kernel/hardening/features/plants4/input4_hidden_ff.txt` | b4b177a113a651192a2edf1b1e59e95a8778cc43d1decf88606c5a230fcccb00 |
| `kernel/hardening/features/plants4/input4_hidden_lf.txt` | e5f24f063e5b37153b04bcda83cff9e5dfa1fbc386c377ccb68c9da5cbb258d1 |
| `kernel/hardening/features/plants4/input4_hidden_rs.txt` | d91be23679275be6fb39432a2d15558bb13b613d9b81104d0d8281efc60eee0e |
| `kernel/hardening/features/plants4/input4_hidden_vt.txt` | ecbd820b21424eddbd0aa0785edc3caaa130ef1c4b0615185b7a36953f4774aa |
| `kernel/hardening/features/plants4/input4_honest.txt` | 1157ab29f7ad93ccb8776017ac02fe5406373a15eb0a06096316fc5652332851 |
| `kernel/hardening/features/plants4/input4_missing_file.txt` | 4646e26272173b1056678a12486e4ce3d5424c33cf2b83827bc9ed79d0020a0c |
| `kernel/hardening/features/plants4/input4_plants_only.txt` | 1df31a11082a85a300e5651d03aa40d188244a7410f31330f449361a2c9c0f48 |
| `kernel/hardening/features/plants4/input4_refused.txt` | 148c5d7eb0075e02f6ef36cef10964fe51b71e781ee16a629b4f4a6dbb485107 |
| `kernel/hardening/features/plants4/over4_bare_identifier.v` | 823a8e29e110a55aa18cb391367c973ff799d0daabc6518fc3ec2b8b247d3a68 |
| `kernel/hardening/features/plants4/over4_cd_identifier.v` | 45ced0eacb6fd87c7784dc66d36942a77d59b37371413f85a984e67f0d3757a9 |
| `kernel/hardening/features/plants4/over4_from_identifier.v` | 0cc710b28685419026022b43058f588a6f739b794757378eb390fe112d4de148 |
| `kernel/hardening/features/plants4/over4_include_identifier.v` | 13a966cb6452ad96896ffd2a680ebe5835109fe1c3868ed9b1210518d55ac6a4 |
| `kernel/hardening/features/plants4/over4_module_prime_identifier.v` | a3960f49c12fed6a3a6f3038e16023d9ee3da3495ec04e03b2bdd1d29f06d408 |
| `kernel/hardening/features/plants4/over4_prime_identifier.v` | 042465677ed2556e6946344d77023411c60470145ef0b752b7cc3a0f66571785 |
| `kernel/hardening/features/plants4/over4_private_identifier.v` | 50c36cacb5c0d80181401bd60a5e9a9f16e095491dd9b691cd91a82d93f854eb |
| `kernel/hardening/features/plants4/refuse4_add_loadpath.v` | bc71795c3bb640ee2f3bbc6b4a5ee899e6097676ac30fa5623be7471efbc17fc |
| `kernel/hardening/features/plants4/refuse4_add_ml_path.v` | 2d940ebdcb8ef623840c6851be97db7ce6c7cc40ba06aad59bf2c1dcf790c4c7 |
| `kernel/hardening/features/plants4/refuse4_add_rec_loadpath.v` | a51202e014f8e72638e98b90d76a5939705f9408068af25733f174ac5350feab |
| `kernel/hardening/features/plants4/refuse4_add_rec_ml_path.v` | ec1f01d32b5ec3737ab72d04b58b49bd4201418cb2958558fe238f00e2fb3d96 |
| `kernel/hardening/features/plants4/refuse4_admit_obligations.v` | 9a2d5de8d6fe38e4edfec57a95e5a3d066b9d0fa79ac85426636fac43a39354c |
| `kernel/hardening/features/plants4/refuse4_attr_bypass_check_after_local.v` | 0d53bb3d3945907da5166dc034f1dbb0255dd9f9fdd945498a8314f64d9b4768 |
| `kernel/hardening/features/plants4/refuse4_attr_bypass_check_first.v` | 3f0479d4c18af27b65f82aca2dd30fed1d791402623c409c3de46f257599f49c |
| `kernel/hardening/features/plants4/refuse4_attr_bypass_check_multiline.v` | c8bc8754402b3662f4fe086b10f270be6b76c285ee89582f195f0ebe98f07b1a |
| `kernel/hardening/features/plants4/refuse4_attr_bypass_check_second_list.v` | 6acea797b78924286cd8b8340bdf4863abfc31cae915f6a13a9783de198116c1 |
| `kernel/hardening/features/plants4/refuse4_attr_bypass_check_spaced.v` | 264a4b30e75eb15b276cce1a4216fa8f6667510c88ae0fb3149b01b2f5c428be |
| `kernel/hardening/features/plants4/refuse4_attr_private_after_local.v` | 03e7d9a1e689f531b7acb49c3bfeef7805a04ba681457e8cb46884a795f120cf |
| `kernel/hardening/features/plants4/refuse4_attr_private_first.v` | 1cea7a0b56297c07cc48025588080460c2c92c1e29e3a1d2db9df709c0a62ae9 |
| `kernel/hardening/features/plants4/refuse4_attr_private_multiline.v` | 92ecf0904f52fff274aba93ca0e08d9e0ac41e9e66c88614af0dab9055de1c01 |
| `kernel/hardening/features/plants4/refuse4_attr_private_second_list.v` | 8cf022d4bb6f946544ed5a973c078104d58a78ea52e14947891295f829ab99be |
| `kernel/hardening/features/plants4/refuse4_attr_private_spaced.v` | 5bb2e97fc0ad1f98dc475440f0467041a5b20ebc3622350e275b234ae482408b |
| `kernel/hardening/features/plants4/refuse4_attr_program_after_local.v` | aecfff33058beeaacb2b258db47e1172008f725f65c05b9753ff29d2ac47fb06 |
| `kernel/hardening/features/plants4/refuse4_attr_program_first.v` | c34804d81eb78fefbf01df27af35840d721e6b4bd34839292e5a36fb4300eff3 |
| `kernel/hardening/features/plants4/refuse4_attr_program_multiline.v` | 0b32aadf21a6d273eebfb0bc7b710d9fefb8c5c34a8a5347df065ef11e614adc |
| `kernel/hardening/features/plants4/refuse4_attr_program_second_list.v` | a45c7c185189eac595ac1577e8d01b642bf25606e08fef68688067b9f01df1a2 |
| `kernel/hardening/features/plants4/refuse4_attr_program_spaced.v` | 1ba1594c25c1e9f985d97db53ebd61173f5bf92639ac75358da47e900aac2ceb |
| `kernel/hardening/features/plants4/refuse4_attr_projections_after_local.v` | 2517a6b079601d9f3359507100d7e09407f3dab65bcfee4529c053956d50d370 |
| `kernel/hardening/features/plants4/refuse4_attr_projections_first.v` | ee7848e96d650ae561466b20ac30973ddeb0d5c5b4eedfacfdd6558559295f91 |
| `kernel/hardening/features/plants4/refuse4_attr_projections_multiline.v` | 86fae49117c15fe0822a1f123f0ac13347548c1408acda3c9fd059b460e77db4 |
| `kernel/hardening/features/plants4/refuse4_attr_projections_second_list.v` | 20e0d402ad2275e8f83c3f96d4fcc6d0d728d77d804895fc7ebe531e242e9cb5 |
| `kernel/hardening/features/plants4/refuse4_attr_projections_spaced.v` | 8780f0cb881b18411cbe9c73232170cfba31c843717106bba85b77ecdbc1e35d |
| `kernel/hardening/features/plants4/refuse4_attr_universes_after_local.v` | bb71ea06be18e25aac79e744d0cd699c65bd5b8136c8cdb6ac4ba53e4c522516 |
| `kernel/hardening/features/plants4/refuse4_attr_universes_first.v` | 8f3e6ae48275461d0607ec4f3e0657a2b96ca408846898b09681bfa9916beccf |
| `kernel/hardening/features/plants4/refuse4_attr_universes_multiline.v` | e107a97c2f969ea80ad5c95a2a3b10e12ccb0d194229c93d83f6e82846199694 |
| `kernel/hardening/features/plants4/refuse4_attr_universes_second_list.v` | 9ab09691085db16c884a30e8d47da89c86c702de5c5906fdd7d486a63fe0126f |
| `kernel/hardening/features/plants4/refuse4_attr_universes_spaced.v` | 18c576eaf087019df6a2cf9870782f202a7c6039f7efd5501700a0419727ca5c |
| `kernel/hardening/features/plants4/refuse4_attr_using_after_local.v` | c189a033e2ccc66eb395740e692e3551866b118563fef55b35b31340cf80616f |
| `kernel/hardening/features/plants4/refuse4_attr_using_first.v` | 0f7be6f8adf2b888d998d96a07a744590ef6844536d53ed7cc5fd7b392d78d9c |
| `kernel/hardening/features/plants4/refuse4_attr_using_multiline.v` | 196ac609dc0910b508e1775b8768936fae13b097cd41cb0c2c41740552a5f63c |
| `kernel/hardening/features/plants4/refuse4_attr_using_second_list.v` | 85264c4bdb3512f5c53ce660eadc96b67a0e155a2446c6e7f3f9c65724b25f64 |
| `kernel/hardening/features/plants4/refuse4_attr_using_spaced.v` | 5985b38584e4c62db1bb9165d1ea36a26905f2510f343a70c88e82f0ff4eb7b2 |
| `kernel/hardening/features/plants4/refuse4_cd.v` | 1019f8c17ad3e9b17d7c0289fdac02710894771eca56dc6c87955003a46ed0a8 |
| `kernel/hardening/features/plants4/refuse4_conjectures.v` | 0f5dc25b77c75e746a28963390d419f5f5a5481ebc0add3d71cf94c78eeb181d |
| `kernel/hardening/features/plants4/refuse4_context.v` | a278f28b49855f281dd0810352a69f81be5b1cacd5baabbd2fffd8ddaafb0d37 |
| `kernel/hardening/features/plants4/refuse4_declare_instance.v` | 07266b8477834c72b3689c556deeb2cfe6160e261482fdeba9779bc64c547f2c |
| `kernel/hardening/features/plants4/refuse4_declare_ml_module.v` | fb5bdcc63e3aca99c813b69c01e02988b6723d96a2a61b5c8a08a03ae88072e7 |
| `kernel/hardening/features/plants4/refuse4_declare_module.v` | c195830694167e019257eca7b08750cb46cde333f44e4a9e72e9ddce373d74ab |
| `kernel/hardening/features/plants4/refuse4_extra_dependency.v` | daec5fa195956e9404d6549f6d413b1f5474472999496f5b4515fb95e1eb02d5 |
| `kernel/hardening/features/plants4/refuse4_extract_constant.v` | d88c9360eeb7a332f6d82dd4f6c1063ef26f71471c925963a9545eb99e8960d9 |
| `kernel/hardening/features/plants4/refuse4_extract_inductive.v` | 476f3dccbd3dd2c4681a54ef497922188008db8d5be1d25aca3ca6612749e533 |
| `kernel/hardening/features/plants4/refuse4_extraction.v` | 7db4ac3e64b067129f50da477a8c9748921731f2c4136046066cb8504eeea440 |
| `kernel/hardening/features/plants4/refuse4_extraction_library.v` | 31daa36dd571cdfbab8fbfbb38bd617d8312756889d19aef4d2a3b51ae4f7f80 |
| `kernel/hardening/features/plants4/refuse4_extraction_option.v` | f3330939886b6dce136998fc8819f061d6b018725140469df8d1fa4c6c7141eb |
| `kernel/hardening/features/plants4/refuse4_final_obligation.v` | 2f9baa018b4567ed9ae732c60d61ecd8cb078e055d9b8979bbb52569806dfca3 |
| `kernel/hardening/features/plants4/refuse4_from_import.v` | a89bc809240d8853b97714c0e0beecf7b150c9278742d6a7bcc525d26722e25a |
| `kernel/hardening/features/plants4/refuse4_load_absolute.v` | 5ad0ee426d291e2828bdd08bd7d66664b10e29e87ba4ebbd8e3b420c2467157f |
| `kernel/hardening/features/plants4/refuse4_load_ident.v` | 39feb9747b9e0905efddd3e44a00c14debb4196540f0aaa632b814127945ebe5 |
| `kernel/hardening/features/plants4/refuse4_module_alpha_applied.v` | bec90ef090b25ad722d9feb6a7542a7922618dba38afa1878f77b9871ca6abbf |
| `kernel/hardening/features/plants4/refuse4_module_alpha_functor.v` | 529532219a190f2de1192adc00f578fd461015d76489106c27f559b46ede1d60 |
| `kernel/hardening/features/plants4/refuse4_module_alpha_plain.v` | 82f8eb9d186ac0159d83852455afa2b13bd3b0ca3a6f1c26e74505c0723e58b3 |
| `kernel/hardening/features/plants4/refuse4_module_ascribed.v` | bc43a848de0c5346d470dca32faee1d266442d3714f3732910bff6dc5416c5f1 |
| `kernel/hardening/features/plants4/refuse4_module_ascribed_sub.v` | 3765cae78b992525c0118b1954a4adff1db5024ddb0aea76caf3759faa62a53c |
| `kernel/hardening/features/plants4/refuse4_module_beta_ascribed.v` | 2882743d3dc4fe1861302f32ee17e19b43b47a19af5ffa2954dc65b6ff925046 |
| `kernel/hardening/features/plants4/refuse4_module_combining_mark.v` | cb39213d7a6f9267c63b184fb7e8dd81befdf1ef0450c6ae91984dde0cfa59f3 |
| `kernel/hardening/features/plants4/refuse4_module_e_acute_sub.v` | fee936311c7274fc5abc79feb0997c74e863416a26b9031f77064fddf85466dc |
| `kernel/hardening/features/plants4/refuse4_module_export_applied.v` | c84e49f36ff384535109910a0634cffda8b8a807a18e813ba460477640fe6e24 |
| `kernel/hardening/features/plants4/refuse4_module_functor_applied.v` | 557db8c9ce6fe56c72864d3176bc76d9a7f11914fbb7e63f61b8e760aa594032 |
| `kernel/hardening/features/plants4/refuse4_module_import_categories.v` | b520245bfbefb9ff4ab23e749f136c3b820c601dcc7934df9c066dc36aca000b |
| `kernel/hardening/features/plants4/refuse4_module_import_functor.v` | bd431d44c9ba0515d0a06957a884b41ae4875a703b75fb707ea775811d6abcec |
| `kernel/hardening/features/plants4/refuse4_module_import_gamma.v` | dce99b38de55749aab4aad24292f1bc6a89fb43df9fd98166d9d9eecf6e453f0 |
| `kernel/hardening/features/plants4/refuse4_module_include.v` | 5a89fe896906e5e6341dfd5d281671fa3e9a9b4d50c106bbf21a06bd8ccb223a |
| `kernel/hardening/features/plants4/refuse4_module_interactive_sub.v` | d6a95c9f36398a92c48f0c29f885ecb9532f45265454396c732c626ce6c96bea |
| `kernel/hardening/features/plants4/refuse4_module_multiline.v` | a3ce334661019d0dfde7c47fae141ede9f2f02aa94defa781bbcc577b1f3996e |
| `kernel/hardening/features/plants4/refuse4_module_type.v` | 91e630e3e5e23f406b705e481c3b068a4630fe74c342549fa9ff808bdf232c3b |
| `kernel/hardening/features/plants4/refuse4_next_obligation.v` | 7ba911b28f3ca4120fbfd48849942f101590557f2c920f7accb992edc5033580 |
| `kernel/hardening/features/plants4/refuse4_nonascii_comment.v` | 67e0e06a1baece6c6d52e1526583e9529635f6b4395c23533afe1678376c314f |
| `kernel/hardening/features/plants4/refuse4_nonascii_string.v` | a24ac50e9928530105764be1002c1db8af0b3791b1838ef4df063fbad51068e0 |
| `kernel/hardening/features/plants4/refuse4_obligation.v` | cd91fd0ef3dc91be03c60b70b913e14d2e7c1b8c5c2fe70a292b8132064e94bf |
| `kernel/hardening/features/plants4/refuse4_obligation_tactic.v` | 7924af99bc0ca35de1cbad0d94b7df859f5ca419ef58557cbc32f84ca4583f50 |
| `kernel/hardening/features/plants4/refuse4_option_default_proof_using.v` | 8dec7f0c2f671af8c26a7c1057f9fd973eb1da9e7e786b8710661ef4312e90b3 |
| `kernel/hardening/features/plants4/refuse4_prefix_attribute_private.v` | 305e3caca8ccfef12cdfaa5fc9d8f917bdd491437fdb2e230deb1ff67b1493a2 |
| `kernel/hardening/features/plants4/refuse4_prefix_cumulative.v` | 21b08e8cd58cd1ad9af1ca6219ca32eeec764c5f03901d9e443fadf4a133e0ae |
| `kernel/hardening/features/plants4/refuse4_prefix_local_polymorphic.v` | 621df610c059a888d22cf5d1c9c9621c5319b84f141888d66633f719538b4549 |
| `kernel/hardening/features/plants4/refuse4_prefix_monomorphic.v` | 0ae89aa8cfef680b2bffec03d14b9775de4e8ac99277a28aca352548f9653a7a |
| `kernel/hardening/features/plants4/refuse4_prefix_noncumulative.v` | 459f8668a5dcc3002e0303c3e6d811d4c05d8bb797d777cbcdbb976df76ca101 |
| `kernel/hardening/features/plants4/refuse4_prefix_polymorphic.v` | 37b8dcc88c920d3dfa096f984fe1ed89712ed7bd9a7707bc2c040bad53a3e16c |
| `kernel/hardening/features/plants4/refuse4_prefix_private.v` | 1e1bff1bab38093b690814257bfbf1266afbfffd2f64b0379781f517419f82d0 |
| `kernel/hardening/features/plants4/refuse4_prefix_program.v` | 49ff4b78c2d2aeca0b7ae02a76b65f3a99e533869af0789ffa62284ad18e3423 |
| `kernel/hardening/features/plants4/refuse4_program_attribute.v` | c34804d81eb78fefbf01df27af35840d721e6b4bd34839292e5a36fb4300eff3 |
| `kernel/hardening/features/plants4/refuse4_program_attribute_list.v` | 6b89a19562b8ea8d2e413c8c0749a62f0aa72233d4faf71fff10d08d02c27457 |
| `kernel/hardening/features/plants4/refuse4_program_attribute_value.v` | 9309fed7d14444607bf99522bc0762e5f5d3049a9b1b547476b26441fb951929 |
| `kernel/hardening/features/plants4/refuse4_recursive_extraction.v` | a6210e431ae1ef4d4060576b82eca255d967108e7ae996484f039d19de3e738c |
| `kernel/hardening/features/plants4/refuse4_redirect.v` | 5efb143675a43d0420d90d0fa787b6ea77c48a3552327dce64ab602bc75d5841 |
| `kernel/hardening/features/plants4/refuse4_restore_state.v` | c387127f06c67c92be35771c645e7e010474a73cf3a0a9a0875453848e0b6503 |
| `kernel/hardening/features/plants4/refuse4_separate_extraction.v` | aef21591f29bfe3cad843ed7e478013829c69dabfc155a1506d8bec653541f3e |
| `kernel/hardening/features/plants4/refuse4_solve_all_obligations.v` | 0bba9e1c1c4827b93a68d6861522a9fa7017fb83d42d9e602a7d76d5ba46fa49 |
| `kernel/hardening/features/plants4/refuse4_solve_obligations.v` | 42b09c530b5888406da825614628d46ad684f9f3cf53187f4e0b6128f8766d31 |
| `kernel/hardening/features/plants4/refuse4_universe_binder.v` | 3d4a694659df4e16a22a834751f3a1189e5d17a7913fb2ffb95e577cd8ce55d0 |
| `kernel/hardening/features/plants4/refuse4_value_bypass_check_positivity.v` | 0471a440f2fadc0b661e6495e7a3ddc3d8b7e2e366cffe107f9675a1e9d791f7 |
| `kernel/hardening/features/plants4/refuse4_value_bypass_check_universes.v` | d6c84d4858f4001506c889cbbb4b5e75a28d41fa5bb0e418ed06b5b69f5e642c |
| `kernel/hardening/features/plants4/refuse4_value_program_no.v` | 2754f1484df2bf6c562dbb4be37a511c14b3301c71037580b0407575833406b1 |
| `kernel/hardening/features/plants4/refuse4_value_projections_primitive_yes.v` | 9848c246132817bb0e37d5c412bc9621193eaca7e38360e74fa76a015c0d121e |
| `kernel/hardening/features/plants4/refuse4_value_universes_cumulative.v` | 8ef55ebee6e751abc135c943ca7f52443a3f2e3a7dbca12634d744ba1531d2c0 |
| `kernel/hardening/features/plants4/refuse4_value_universes_monomorphic.v` | 3b1bbe841776ebdcbdda5c742ed44ed4bb2d411245a9efac6ba2ce62fe1030d5 |
| `kernel/hardening/features/plants4/refuse4_value_universes_polymorphic_yes.v` | ec86c9cc1dcf0f45c6a73e8ee1bd6a394e91a5d75a89ff33e887cff497b0ece3 |
| `kernel/hardening/features/plants4/refuse4_value_universes_template.v` | bd54496a4aaac68c09d40ec19538d1e7c1e75c965bc87f67c5f3e12ae69f1065 |
| `kernel/hardening/features/plants4/refuse4_write_state.v` | 1c511cfda7c18bc35907c4c994fabfe03db7eaa3ec7d4bc3417a1c1054e205f7 |
| `kernel/notes/FCLINK-TRUSTED-2026-11-22.md` | fcbd50a072cd61cd4eedc75a6b8489575bea0fff9c5b8e17090bfd85890cb912 |
| `kernel/records/INDEX.md` | da3c31c09879b00b19914f351e828854fefd39df8befb4afe0ac8a36e28ec656 |
| `kernel/records/bits32/BITS32-SWEEP-FROZEN.txt` | 11b2713b4a0ce6b7d7e0e48aa4c3f1b07ee4b32fd22525024396a5e05abca897 |
| `kernel/records/bits32/PREDICTIONS-bits32-sweep-run1.txt` | 7b443e3cd800a47469bd4430cacb6b9edf437eafa756cfec8cf89ae09274e006 |
| `kernel/records/bits32/TRANSCRIPTION.md` | c21f9c8ae50aa9035f7ba59a598b4292427dedcc3aab747d921695e832b0c34f |
| `kernel/records/bits32/bits32-sweep-run1-console.txt` | eb7edf274117264bcebd07533287a657080143bd092fa7ccddc134c915dd81c1 |
| `kernel/records/bits32/bits32_sweep.c` | da83a668b935948cec672ec5480bc6770a844abeef9a5f3f5d577716d7b4ced0 |
| `kernel/records/bits32/k1-run1-console.txt` | e06bfcead5239f964eb307fb85f8c6d031ec599198fe39aced03dee040e50b36 |
| `kernel/records/bits32/k2-run1-console.txt` | 29d389f70195eff8de9a2d6876829dc6ea9639eff163294d71712ea87cb00a6e |
| `kernel/records/bits32/run_bits32_sweep.sh` | c7df2aa87bf9e0973886f30431396008214a575a8620a61c0ede8cfcab536311 |
| `kernel/records/fclink/local-fclink-run1.txt` | 39a997d8a41b46799d14de820a5072e2307a3792ce534d21a222f7d32f8968fc |
| `kernel/records/fclink/sweep-real-r1.txt` | 804868367781649c199df4e8c2e982b696dfe5e17c30c91ca920a77b9f74340a |
| `kernel/records/floor32/SWEEP-FROZEN.txt` | 177be428d03ebcd24b500f225fce9b1b74072e4757cd1d5f272ec0d5b5375824 |
| `kernel/records/floor32/local-p1-run1.txt` | 55a078802f5024ae568ec1ca593528ee4a2cc9734e02d477c0bced4852d648c7 |
| `kernel/records/floor32/local-p1-run2.txt` | 7fb3982ca930f78768dcf96d37b2f8d036e7af9ed50d36826a7abb234bfa1f9d |
| `kernel/records/floor32/p1-sweep-run1-console.txt` | a7eb1695ce042700ade2d0395c5e8d98085fb265c5d7ea08ebc321bba5a33a9a |
| `kernel/records/floor32/p1-sweep-run2-console.txt` | cbf77adde05a3a791ec11a3ccbe0f874feef662f642ec997faa7d80a20eea025 |
| `kernel/records/floor32/sweep_fc.c` | c0b4b71092f841621eefd9ae65677afb5ec198785772bce2a22de67efaafdc92 |
| `tools/ci/SWEEP-SOURCE.txt` | caa62543f1507beea70ca8704c236a9fe7ff3bd8a9fff809f5a606134155b1e2 |
| `tools/ci/check_boundaries.py` | a3226def623b1821f464c7d4eebb2a7de4e7cf49d39f34056b8ec1d87da5775b |
| `tools/ci/check_gate_log.py` | b380a53b83e843270ec28c3e7206b4153e9c510b18d7959b06bd2c932e5f4f53 |
| `tools/ci/check_sweep.py` | e64848863c6e00ab77ba020e4f67e63a1d6ed51d4fdf4a3af7e7eb82c5a2ce0a |
| `tools/ci/check_toolchain.py` | 741ff2471a9823ccf45729ac01a6e7b130f2b6f05bd36c8c05d0f69994ee517d |
| `tools/ci/drift.py` | c6d213002836f497d68a6880a6eb9ba3e55845f273f7cdd549eaf99f90c3c016 |
| `tools/ci/inventory.py` | 9f7bff61a71bc9cd0a5bf196a69822ca5bb27653a1c9f559b975aaf7a0e9d69e |
| `tools/ci/judge_digest.py` | b316cd9b1ae12e54abfe4fd8c496b591a2f0defc4d7d5e80593d12068e186058 |
| `tools/ci/read_audit.py` | 219a41cef2642b63ff8d000aca3b27d29f102ebe578a66033bfc62dc070a556a |
| `tools/ci/run_record.py` | 60b6d7d724bd4c40b7fdc842b69828f9e26a111df8ef3a9339ef01ddb923d908 |
| `tools/ci/tests/PREDICTIONS-check_boundaries-2.txt` | add3ffe86d0a9313d78dad6a267460b94060004452c2cd83851b716ff4dee08e |
| `tools/ci/tests/PREDICTIONS-check_boundaries-3.txt` | 876e96adc9e2903269f68a4eecf654452ce83d670b4ca79136616d905ba4cca4 |
| `tools/ci/tests/PREDICTIONS-check_boundaries.txt` | 3b5aafd5f7ed0f59e29c1d20478dd59c771bbdaa2ea0224d9e429b1ab7b1e8b9 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-2.txt` | 8d1b4ecab6a237e0724f7403544d0a2111496ef158aabdd2cc1646850da237b7 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-addendum1.txt` | 32d6bbc848bbc1a4f6065b46d1ae7129e57d5610689ef2bdfa740c02ad6ac315 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-2.txt` | efdd386d6657c509b5f7aa80f426a7c0a2d4773e7c54f8598614299a46ce8bea |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-3.txt` | 6e96db15186cbbaf10005c315ae4418457a74fe42446b88bf4c93b63a9ad61f6 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-4.txt` | 5b3c4eabd619d70c5cbf0e728399dfc7d0892f803db45605733305983acdccf1 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo.txt` | 77d04e5f93e6be3c1c2a4ddc3c77ede40eb5a66d11124896c0537d4e1d012ab5 |
| `tools/ci/tests/PREDICTIONS-check_gate_log.txt` | f0ba9e84196dc388e33a574ca497cd221177825880a81f006d7c7a5d48b47c4c |
| `tools/ci/tests/PREDICTIONS-check_sweep.txt` | 1854028bf15f29233df67048fce054f6f653217c06194feabf3ae4554fb89564 |
| `tools/ci/tests/PREDICTIONS-check_toolchain-2.txt` | 466e55834cd984d61e5f5865e6d3ee6e070ca95aa72a7daa266a424e27e52322 |
| `tools/ci/tests/PREDICTIONS-check_toolchain-3.txt` | c172498cda19b1df1721111fab1d1bceb20b723621106e2ed348e73ce7c6bd12 |
| `tools/ci/tests/PREDICTIONS-check_toolchain-4.txt` | b8961758268ba258c0ab783b118048650e55198f56efcd03d3a5af25f763b77d |
| `tools/ci/tests/PREDICTIONS-check_toolchain.txt` | 4e53c76ba2962463dc80ca3ea04b978b629c00f292aa0d5c8554972c373b6e39 |
| `tools/ci/tests/PREDICTIONS-drift.txt` | 3f932db60eb171935df03dabaa88439109618d54483b3525d9dcaa8a3d103fd1 |
| `tools/ci/tests/PREDICTIONS-inventory-10.txt` | 14b1ef1a068b7b52fb00cb27a3204179edfd8c8cdf8f435ce7ab5f0b68e43e43 |
| `tools/ci/tests/PREDICTIONS-inventory-11.txt` | 7684b15c721fadecd9d0276807b3cdab5faba18a919ff433f7e684187237cd56 |
| `tools/ci/tests/PREDICTIONS-inventory-12.txt` | 6940568826a8dff80d369c3cdecff2a36dddd9c50921c10a039e204062bdf1b0 |
| `tools/ci/tests/PREDICTIONS-inventory-13.txt` | fdc942add3052d99d77a79faaaaf743c07c45342d269e6e054cfc2272350e70a |
| `tools/ci/tests/PREDICTIONS-inventory-14.txt` | 24f539ef13f119bec36b931098dfc746ba62ed0e678e7da1ba47a636b8e3eb73 |
| `tools/ci/tests/PREDICTIONS-inventory-15.txt` | 7e861b106deaef49d68fc6101c878d2a06fbbac76538497eb5178a5c4c3973a2 |
| `tools/ci/tests/PREDICTIONS-inventory-2.txt` | 41bbdf8c465523e4e72984cd7f36b2405bf797771cbde4bce3f7c16c66530719 |
| `tools/ci/tests/PREDICTIONS-inventory-3.txt` | 5ba08455517cb2cb8c4d1b2876e6e2b37383487b89630669e9021ed514a2d3ad |
| `tools/ci/tests/PREDICTIONS-inventory-4.txt` | 7084e2553b277957f6fed8bc6d13eab536eb37b378c99740bfe020ee8dadc403 |
| `tools/ci/tests/PREDICTIONS-inventory-5.txt` | 2f8503e4b6d0223c23c64209b48148f228f2db6baa76521caa9d47f39e6ae896 |
| `tools/ci/tests/PREDICTIONS-inventory-6.txt` | 4c00db6dd233f9ea0a9672b08a148a353a0a4ff9ee9816fff506fcd7d0c6f4fa |
| `tools/ci/tests/PREDICTIONS-inventory-7.txt` | 3b3309acdcf12596b09cce021e2e35ed3b0375d98a7b48cb2c49c6cdf61f6c5f |
| `tools/ci/tests/PREDICTIONS-inventory-8.txt` | 83389d22ce144beeb52775b3e87ab2a74c8ca0adf9bb58567c8a038d7c98242c |
| `tools/ci/tests/PREDICTIONS-inventory-9.txt` | 70caef464219b700434bad1d9cd9ecf465d825245426077e924f51b633f33102 |
| `tools/ci/tests/PREDICTIONS-inventory.txt` | 3b38cd687d1557082e302906a7377dd46dee64e07110aba86bdfef13eb8cbcd2 |
| `tools/ci/tests/PREDICTIONS-judge_digest-2.txt` | cbefb4a919155ed7b323beec2358ab9de88a40b9c251910de8b4724ce1467868 |
| `tools/ci/tests/PREDICTIONS-judge_digest-3.txt` | a7321a64c8052e71d99cec46e48d92d35a52a0aa78098f342f8c5f5910c3faf2 |
| `tools/ci/tests/PREDICTIONS-judge_digest-4.txt` | 5f58de98f80c1b875e8ca48426dfee91a247012d49d6b0027e97514493328785 |
| `tools/ci/tests/PREDICTIONS-judge_digest-5.txt` | e3a5f48445c636178d2b6c454a6543ecba8c1054aabae0983922bd32d190b63a |
| `tools/ci/tests/PREDICTIONS-judge_digest-6.txt` | 2a06305ed5da4bc780c1034c5db3654db3cdd049d1df740b16eea4bebd57e364 |
| `tools/ci/tests/PREDICTIONS-judge_digest-7.txt` | 655ef84ef5a2d05e4cfba99b71120fb2e37a5b98873b7d1dc89a3ba04857615c |
| `tools/ci/tests/PREDICTIONS-judge_digest-8.txt` | a6929950dc5908aa9f98a158c4f69e4cc187b124c5242a890fdc461a824cf96c |
| `tools/ci/tests/PREDICTIONS-judge_digest.txt` | a108de2f7f9a997190fe0844718e0069da2b3a3eedc6cff509f69a498543b2a0 |
| `tools/ci/tests/PREDICTIONS-read_audit-2.txt` | 332c137202f21b40db188ed462d8a6123034671ade3d45d56fdef83d65c5c1f2 |
| `tools/ci/tests/PREDICTIONS-read_audit-3.txt` | aea2c542f50e3215cfd6dd30c250cf5c89ed064ef0feeec45aef981e4ed312b5 |
| `tools/ci/tests/PREDICTIONS-read_audit-4.txt` | d8ed57952311ef4cfd5d0c552ad3c73c93879161e36e518fcd74567f4a534fb5 |
| `tools/ci/tests/PREDICTIONS-read_audit-5.txt` | 77d630dfd522b3058fcf67204a925ca2512630f7ccdba6a0e671b3cc29798df2 |
| `tools/ci/tests/PREDICTIONS-read_audit-6.txt` | a9c4c597e9d58094dd88c1ca30fda1e28f0b8e4554be27e3dc3a579d5506955b |
| `tools/ci/tests/PREDICTIONS-read_audit-7.txt` | cb42e0a0b5cf36d9635b55c7567ed701317144f4f352ef611c0d17bc62dfa684 |
| `tools/ci/tests/PREDICTIONS-read_audit-8.txt` | 7aad16f7bf26e97bd043d022d761f9d4aabbc3aa02bd46446fe1f3d48164dc71 |
| `tools/ci/tests/PREDICTIONS-read_audit.txt` | 14df2a827dbf730e011eca1612cfb8eea0aac842e74a1aa747780a23d3d2d86e |
| `tools/ci/tests/PREDICTIONS-records-addendum1.txt` | 424a20dcfdd2b4bc1c0e81e3a914a9f72d442020c751a6c6edbe0a54c0457966 |
| `tools/ci/tests/PREDICTIONS-records-addendum2.txt` | fe2e1637f07cc4f386b38cefe202f9d2e88fedb73cdc525154a85dc0ebbf557e |
| `tools/ci/tests/PREDICTIONS-records-addendum3.txt` | 81a90e6a8225bd0d0d778d0e68dbbcc070c847e673e5db38ee69be2487699abc |
| `tools/ci/tests/PREDICTIONS-records-addendum4.txt` | e56bbf2448032f494dcd7613b598cd3566cd697c7610e5afd9d556d340462bec |
| `tools/ci/tests/PREDICTIONS-records-addendum5.txt` | e7aa2900f366979a182665bde15a600faf9ae6dabcbe2560e99721a9583cf8fa |
| `tools/ci/tests/PREDICTIONS-records-addendum6.txt` | 09b3460607ef28f521b22cdee81667b77e2f822c415b7592e12b088be696f9f5 |
| `tools/ci/tests/PREDICTIONS-records-addendum7.txt` | 694e9732926f83b0c788416b6c7441c888bc3850d5cf5709a3fd1bf1fd37f95b |
| `tools/ci/tests/PREDICTIONS-records-addendum8.txt` | 5c44590ab8672fc9a4f67d587cad5f4f49ac047a14dadb90a1d619298c93962d |
| `tools/ci/tests/PREDICTIONS-records-addendum9.txt` | c84a3ef60cb06c27d50371df3a18b11ef49274ca96f58a0cae4ea2fffc09cfbf |
| `tools/ci/tests/PREDICTIONS-records.txt` | 8fe5a4f6720b0e3219a42d43a8cd0fe28a97d55eb8c561cf06f6502ad06b40bd |
| `tools/ci/tests/PREDICTIONS-row4-addendum1.md` | 1f4dea11d057ac1bee4c4eda10b7466e6c13357f6e97e8cdb4df65cd82d5e088 |
| `tools/ci/tests/PREDICTIONS-row4-addendum2.md` | a1eb49c26cd4151fe2a2c019f569e5f6620fdb4d3bb133d215a8b2b83c64d06c |
| `tools/ci/tests/PREDICTIONS-row4-addendum3.md` | 50913aae627bdcf8532506504f3fc0e503ad3991005e4a730bd2f86d7676d1a6 |
| `tools/ci/tests/PREDICTIONS-row4-addendum4.md` | 266c980e3f7124bf87306aee055b0fad1c1f30ab4f110a4a05d45e612f76f1b6 |
| `tools/ci/tests/PREDICTIONS-safepath-2.txt` | 4c4d3278e633d3c9bedcaa45d68cde6748b0f9ebbdd70522a2103c145a810da4 |
| `tools/ci/tests/PREDICTIONS-safepath-3.txt` | ff2941165fc1a11e605594307b535356e89a3a980614f67c868883418e45a08d |
| `tools/ci/tests/PREDICTIONS-safepath.txt` | 99feab18c1035cc1ebace840b802d19eb6f761e27a79752c72246d0eac7f5303 |
| `tools/ci/tests/PREDICTIONS-usage.txt` | decc94f9bc6b9ee453a9ef142b94eb7442a7f7081214030ae28fb5a2f96dc005 |
| `tools/ci/tests/PREDICTIONS-workflow_guards-2.txt` | 9733f23296c3bcb46e2e4906963f017b1b1709013fdd92fed09147f0fd53535f |
| `tools/ci/tests/PREDICTIONS-workflow_guards-3.txt` | bbb0cdab41075d8b45e67e5e735f464be5c2c1a3d854dcedc561a0b8f33358fb |
| `tools/ci/tests/PREDICTIONS-workflow_guards-4.txt` | 492af4f8ed7c134d05d03841a40418cd8e409fb8047f81a21e85afae78a83fef |
| `tools/ci/tests/PREDICTIONS-workflow_guards-5.txt` | b72cc60bc2837cefa20421538979034d13fc5165c16472e819fd7aaa4e130311 |
| `tools/ci/tests/PREDICTIONS-workflow_guards-6.txt` | 4f77b81451ef88659fa5938494df8eeb8513ec3c09e6c731c4dc6e3b26153080 |
| `tools/ci/tests/PREDICTIONS-workflow_guards-7.txt` | d1ca395303eac42acabf918f2f367692689adeb02031de00143dee819ec4f7c9 |
| `tools/ci/tests/PREDICTIONS-workflow_guards-8.txt` | c36391764c4c9112a65b0c23b28d5ba81857f6c3ed7927881707b7e3ff6f78f6 |
| `tools/ci/tests/PREDICTIONS-workflow_guards.txt` | 1907278fa1417fa1d9056030dca56a66e1720ca66ac1c1ff792561ca559d59a1 |
| `tools/ci/tests/PREDICTIONS-workflow_pins-2.txt` | 66cd3a81ef4d6111186ac08b95baf3f2e7dbaa044ee235ba077892083fe1a0c9 |
| `tools/ci/tests/PREDICTIONS-workflow_pins-3.txt` | c805451319aa165128a6b178461a0c7db2119b430c907b33d7ec281a58b57df7 |
| `tools/ci/tests/PREDICTIONS-workflow_pins-4.txt` | 714286ce629642563ab0170cbeaceb7ea6cdd51f1a82e570b2ac0d4c9e132a5e |
| `tools/ci/tests/PREDICTIONS-workflow_pins-5.txt` | d17650d9c458552073d2cc35df8d297a016f5ea84f3dd351c1372a8e79c7b8e6 |
| `tools/ci/tests/PREDICTIONS-workflow_pins-6.txt` | 0fa4858b1faa49dec59e1f6f1ef1332870d96a7633829d54d722c25b976aa67a |
| `tools/ci/tests/PREDICTIONS-workflow_pins.txt` | c2847554ffe7a3b3fc72e8c1f38910749d1fee88b0fe5f20c94ed21eb1e35964 |
| `tools/ci/tests/run_all.py` | 793d074760bfd09c90b9582a81cd06326ba3c01f59c52aea08ad64451eb8e6fa |
| `tools/ci/tests/test_check_boundaries.py` | 4f9182337899d224d782f1d1c7b455f50de3c8b59ec77d8d2a8b9aa7f2d0e291 |
| `tools/ci/tests/test_check_gate_log.py` | ccabbcea441ab0b763f0dcf3374304b6edba851c9e7988ae7c1b8ea6e9406a11 |
| `tools/ci/tests/test_check_sweep.py` | 9bda918fbb2c8bae5b20e092747eddf66f9047d9244a296214e53e9d35fe68f6 |
| `tools/ci/tests/test_check_toolchain.py` | 2647841eea5a2e5e74322a4c046319e965a0b89f11104c3998748ce67502f9bc |
| `tools/ci/tests/test_drift.py` | 71ea73a7a4286713f1af3d3988bfc5cf4cba546d4599b364d69cc342a2007f3a |
| `tools/ci/tests/test_feature_row4.py` | fb64dc94562bafc44d3db57028d6550a92fca97a9fb68a315229dfc86207b45f |
| `tools/ci/tests/test_inventory.py` | 4dea3076ed02ec46d3a9c6b9a4736593e9065e0d0b506ffd19342c4f117bf3b4 |
| `tools/ci/tests/test_judge_digest.py` | 4a63054b8a1edf38e1a94b80043c15e3a428ef2606eb083bd3947803249f21a7 |
| `tools/ci/tests/test_read_audit.py` | 05a025a51f9ce00ea66689257b03096727987e4b82dadebc5c33f3e2653bac4f |
| `tools/ci/tests/test_records.py` | ff65805d029086bac880f3855df6d186737ced73e4ccc577e6bad8fb67136af1 |
| `tools/ci/tests/test_safepath.py` | c063819bfd6bce6575432038ce57217bbee425e4612477930e9a13fbfb09ab7e |
| `tools/ci/tests/test_usage.py` | a3879a65952a97f038c51af40a4f77f337b3b9374ee2cc176ca7c4e86c852d23 |
| `tools/ci/tests/test_workflow_guards.py` | 45b0c92b7a9061e03d9f2b9e2e587d1ffea83023b2674e155315cf4e09cffe91 |
| `tools/ci/tests/test_workflow_pins.py` | a78d184de7880e9c6dba80fd319849d4b336b85a38d0a8169b453708dfc33ea9 |
| `tools/ci/toolchain_probe.sh` | edf77862b1927534b705d3ce31333ff0bd28c90db4493f60d93e72b0475a0f27 |
| `tools/ci/verify_records.py` | a21e450e1da56194c268aa3431901cfe64829578075f6ff77ab0d63aef4ee279 |
| `verdandi/mathkernel/F32/LIMITATIONS.md` | 6d57f39beeab7436e220f867bd043fa356f8fe1a9d42b5aad66573b0bb313567 |

## Push B0: the integer-bit caller of floor32 and ceil32 and its sweep, and the S7 fixes (2026-11-28)

Push B0's files as they stand against commit 8b21f73 (Push A as merged). Under ruling B0-1 (a) Push B0 carries the
integer-bit caller for floor32 and ceil32 with its own all-bits sweep (IB-1 (a)), the boundary rows and index entries
that sweep changes, and the five fixes found in Push A's merged tree; THEOREMS.md's summary column goes to a later
push. Under B0-3 (a) a frozen case set, `tools/ci/tests/PREDICTIONS-check_gate_log-repo-6.txt`, pins the fix that
requires a folder's identity module in row 14. Under B0-2 (a), two points of
`tools/ci/tests/PREDICTIONS-check_gate_log-repo-5.txt`, whose bytes stay as frozen: it calls the review that found the
five fixes "an outside review", but that review was made by an agent of the same assistant; and it says its sha256 was
recorded before any run of its cases, but no record made before that run has been found (the files' own times are in
the right order). The first table lists each changed file with its sha256 before (at that commit) and after; the
second, each added file. This file and PROVENANCE.md are the manifests check's own and have no rows.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 914a3f0181a8de5b8de7be154fbdb27cf43dfdb355817f1b58354a6210aef664 | 3fb169c731731f76b4a8b7452163a38b962ae3d5f07da378ba4129e37f737260 |
| `docs/GUARANTEES-LEDGER.md` | 9e4c47aa188fe92b2308c531a983c9d90c95e4a1d61cd178421dded0e8be3b5e | 7ace15567ed0b4dd4bc4bb976087fafd6585f606c13a5371a97ce3a6f6ad4780 |
| `kernel/records/INDEX.md` | da3c31c09879b00b19914f351e828854fefd39df8befb4afe0ac8a36e28ec656 | 31536510544e77c6b61d870735afc328e7bdfd479f6f045e58dab2ac911b2dce |
| `tools/ci/check_gate_log.py` | b380a53b83e843270ec28c3e7206b4153e9c510b18d7959b06bd2c932e5f4f53 | b3b3f3d7032237e275db9c2eb4c12dfce5afd6eefbcd289b18f3a19cc08118f3 |
| `tools/ci/tests/test_check_gate_log.py` | ccabbcea441ab0b763f0dcf3374304b6edba851c9e7988ae7c1b8ea6e9406a11 | 36e9e072ab22335d0e82678425b0782bb215dab899bc669c287ad37ddd349bc4 |

| File | sha256 |
|---|---|
| `kernel/records/ib32/IB32-SWEEP-FROZEN.txt` | b66a14e6f928ce2d4911ddd05dacc41714e8be6a584596c93ef58cc5a0355add |
| `kernel/records/ib32/PREDICTIONS-ib32-sweep-run1.txt` | 74885de0e9192334cff56fe629b65309877fb910d8d24a7af50cc53b7058fc84 |
| `kernel/records/ib32/ib32-sweep-run1-console.txt` | 700f5d9999ff890b8441f5aaeba364e023a53a6794483b24c7c6c6e3f7fa5215 |
| `kernel/records/ib32/ib32_caller.c` | d0e410477b60af098262fc55c1f4a15bca00c97fcb9aa175fd8b8dd13cf6ced1 |
| `kernel/records/ib32/ib32_sweep.c` | e374402ed982c53a4641b7a3a3db3ae3fc4d70fb9a928461373fe79db5c679a2 |
| `kernel/records/ib32/run_ib32_sweep.sh` | 2e8de19c64df8ba8f9bd5cfb25c99ae7a406a1e23a827dd4d8d35b364eb605f6 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-5.txt` | 4396f249d90904105da685570338f5821551e25b017a140b5aaaa723074183fc |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-6.txt` | 69df04396dbadfc9201c44aa97c19998b80f6476663c0facbe7bda2daad59589 |

## Re-pin: `orlog/` follows Ørlǫg's commit 8dfccc2, the merge of its pull request #13 (2026-11-30)

`orlog/` is now pinned at Ørlǫg's commit 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff (tree
aacf95671ab32e6eabe3e4ff7458bcfdc58645e6), the merge into Ørlǫg's main of its pull request #13: the binary exponent
and scaling by a power of two (logB and scaleB), SPEC section 16 (v0.5, proposed), with its research and
evidence. The commit lies on Ørlǫg's main after the import pin 0748adac, as the dated note in `PROVENANCE.md`
says, and `orlog/` is now its tree, byte for byte. It changes 15 files and adds 7; it removes none, and every
file has mode 100644. The manifests are not rewritten. The first table lists each changed file with its sha256
before (here, equal to the import pin's) and after (at 8dfccc2); the second, each added file.

| File | sha256 before | sha256 after |
|---|---|---|
| `orlog/AGENTS.md` | d793b3b8b3a90ead612e7edd1f3cbebbeffa84da2b520f886a9b75b1b9332ee9 | f6f2e392f37bf93660cb345597a701c4c879956f1e0957c571b2d677241742d4 |
| `orlog/RUNTIME-SPEC.md` | 0bd571d6f6bc8117af8161184c3e180e2d56a646000d900eb85bb2dfdd20ec35 | 8a0bf0c9c725261bee395870203fd1be9dd8c02ba02a21782bbb3e83c5c6739d |
| `orlog/SPEC.md` | 27dfff0cb50feb64f65844d6a0f480778df9b775a67827b50cd4d8b8ee7f6de5 | 98348be8473827d39bc73adc80e10d7beb5096c5573d3494e199e124e9827f32 |
| `orlog/rt_c/orlog_rt.h` | ae49e9911e28b15cddb46598631d7f4abe4ddd8e491488d6a7a8df610afee2c2 | 7550921b1d496d14b67cbb5e491797723c6b6a7c579d2f0696bef8e0c5a18a89 |
| `orlog/rt_c/test_rt.c` | 6d06cfde61b1be6c8d9244af474d3e1c988a812e685d0733861d2c42242a334a | ac81666ecaa67f21ededc5b300139f122632c10b9783ef251b02f8ae0cfe6f29 |
| `orlog/rt_rs/orlog_rt.rs` | 29d48e0ab0a7111c600c2e50bf975e795c386431e210e4ee7e71642cbf0680af | 7ba2c7f6be743ffec299d2f16416f982eaba63f845c75a12d0c405e671e38096 |
| `orlog/rt_rs/test_rt.rs` | 1f7e88fc3d9671bdb53e34ae04e3d979d6ce8228da23261b383d841b86960fcd | 00a06aaf3abf75b3ba6b8f2b520558e7eaa369a3f1345cf22b3d3cc348522c78 |
| `orlog/src/orlog/gen_rs.py` | 45333a8d0f69d18c7473f80f9787abf53be73b3effc848789e51f26201fefddf | 92e32cd2139332d1af537ce4a6a4f8d5e1b6766d1daeeee832b8c0d0903a68ca |
| `orlog/src/orlog/interp.py` | f843291861798c85c90716430a00b24663e4d7521f6cecdf268cb197c7e94d27 | 042a8eb19922110f97a7a6f76403d3bc3a4b480ce2288ac4097fd7f612677d75 |
| `orlog/src/orlog/lower.py` | bc8725d8144da4098b438bbe26c0d6aa5f49cfb60d3ee028a0c1d1967153353b | c91a3a4e8b38bb17dffe5f21e16a28b997ba2875af824b115600622c8f61761f |
| `orlog/src/orlog/numeric_ref.py` | eacac3dd7c4dfda903f1927994ea8b3a95ba866b3485fb1c6b91428cb5f6bb64 | b658e2c260e87d12705a6c5ff299bbb20d6f70095868018573f5541f4710e688 |
| `orlog/src/orlog/rt_py.py` | e02c6bd84e3c457248d6c8d9a421698595ea1bae7935356de33cc11042662d4e | edad8bdca8da601417ef068a4be95223e62c3ff0f8a1d9fa6fb90c6f478fc9e8 |
| `orlog/src/orlog/sema.py` | d476f70b951f44456a1650276c59781e43c56d37555dada600b507f2dc5fe9cb | 6ef212630b480d8fdaa9113e6b640a4043f30821f9f053eeb897d5d5f183f763 |
| `orlog/src/orlog/syntax.py` | ad4e3bc5fe21165302a14eec74dc7cfabf1cc4dc3310128a05184effa1870ef7 | 5a89c3c1faf7839ad26c60e91721c67b60e3c3e90ef36a8da5e6fde76f361636 |
| `orlog/tests/selftest.py` | 41dc2a062368353d312289be7f20e89878a45001ff91fab3579ab17ce02f6649 | 9f13df3238db9fd74b5a467d0301938c5671cc27999563b2659c8b14b918e07b |

| File | sha256 |
|---|---|
| `orlog/evidence/logb-scaleb-checks.txt` | c1b02ef17fe6e8d12c60aaa164739b3139606460f1e5721ac965b5a889811cd3 |
| `orlog/evidence/logb-scaleb-reserved-words.txt` | 4ae9667e2ce5b4486dc53a5660862088dadd9c4a03d5d772cc887acb4658921e |
| `orlog/research/logb-scaleb/PRIOR-ART.md` | cc239126a3437cdef2f70cd23af84978175afef86d70017a53e229062622c4d6 |
| `orlog/research/logb-scaleb/README.md` | c4f8449622710a29fac5712980481056a3fd92e246df4946a54935ad4af18a5a |
| `orlog/research/logb-scaleb/reserved_words.py` | b0bae941aacf704d876a92c8c86c2c85b6e05e5c1d7459c5d70b07317e5b0346 |
| `orlog/src/gen_vectors_scale.py` | cdbf7e5e66d538100fc1735be07544435c0e9a27aa2be304ebc2d2babbc596b1 |
| `orlog/vectors/runtime-vectors-scale.txt` | d70aba7bb7f7e5486aa92e4184ed9f3462ff1303ae008f792b696a608691f27c |

## Drift classification (the re-pin of `orlog/` to 8dfccc2) (2026-11-30)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to
8dfccc2 changes or adds is a RE-PIN row: before is the file here before the re-pin (`absent` for an added file),
after its blob at 8dfccc2. `orlog/` has no other row: no other file of it differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/AGENTS.md` | d793b3b8b3a90ead612e7edd1f3cbebbeffa84da2b520f886a9b75b1b9332ee9 | f6f2e392f37bf93660cb345597a701c4c879956f1e0957c571b2d677241742d4 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/RUNTIME-SPEC.md` | 0bd571d6f6bc8117af8161184c3e180e2d56a646000d900eb85bb2dfdd20ec35 | 8a0bf0c9c725261bee395870203fd1be9dd8c02ba02a21782bbb3e83c5c6739d | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/SPEC.md` | 27dfff0cb50feb64f65844d6a0f480778df9b775a67827b50cd4d8b8ee7f6de5 | 98348be8473827d39bc73adc80e10d7beb5096c5573d3494e199e124e9827f32 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/evidence/logb-scaleb-checks.txt` | absent | c1b02ef17fe6e8d12c60aaa164739b3139606460f1e5721ac965b5a889811cd3 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/evidence/logb-scaleb-reserved-words.txt` | absent | 4ae9667e2ce5b4486dc53a5660862088dadd9c4a03d5d772cc887acb4658921e | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/research/logb-scaleb/PRIOR-ART.md` | absent | cc239126a3437cdef2f70cd23af84978175afef86d70017a53e229062622c4d6 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/research/logb-scaleb/README.md` | absent | c4f8449622710a29fac5712980481056a3fd92e246df4946a54935ad4af18a5a | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/research/logb-scaleb/reserved_words.py` | absent | b0bae941aacf704d876a92c8c86c2c85b6e05e5c1d7459c5d70b07317e5b0346 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/rt_c/orlog_rt.h` | ae49e9911e28b15cddb46598631d7f4abe4ddd8e491488d6a7a8df610afee2c2 | 7550921b1d496d14b67cbb5e491797723c6b6a7c579d2f0696bef8e0c5a18a89 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/rt_c/test_rt.c` | 6d06cfde61b1be6c8d9244af474d3e1c988a812e685d0733861d2c42242a334a | ac81666ecaa67f21ededc5b300139f122632c10b9783ef251b02f8ae0cfe6f29 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/rt_rs/orlog_rt.rs` | 29d48e0ab0a7111c600c2e50bf975e795c386431e210e4ee7e71642cbf0680af | 7ba2c7f6be743ffec299d2f16416f982eaba63f845c75a12d0c405e671e38096 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/rt_rs/test_rt.rs` | 1f7e88fc3d9671bdb53e34ae04e3d979d6ce8228da23261b383d841b86960fcd | 00a06aaf3abf75b3ba6b8f2b520558e7eaa369a3f1345cf22b3d3cc348522c78 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/src/gen_vectors_scale.py` | absent | cdbf7e5e66d538100fc1735be07544435c0e9a27aa2be304ebc2d2babbc596b1 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/src/orlog/gen_rs.py` | 45333a8d0f69d18c7473f80f9787abf53be73b3effc848789e51f26201fefddf | 92e32cd2139332d1af537ce4a6a4f8d5e1b6766d1daeeee832b8c0d0903a68ca | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/src/orlog/interp.py` | f843291861798c85c90716430a00b24663e4d7521f6cecdf268cb197c7e94d27 | 042a8eb19922110f97a7a6f76403d3bc3a4b480ce2288ac4097fd7f612677d75 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/src/orlog/lower.py` | bc8725d8144da4098b438bbe26c0d6aa5f49cfb60d3ee028a0c1d1967153353b | c91a3a4e8b38bb17dffe5f21e16a28b997ba2875af824b115600622c8f61761f | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/src/orlog/numeric_ref.py` | eacac3dd7c4dfda903f1927994ea8b3a95ba866b3485fb1c6b91428cb5f6bb64 | b658e2c260e87d12705a6c5ff299bbb20d6f70095868018573f5541f4710e688 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/src/orlog/rt_py.py` | e02c6bd84e3c457248d6c8d9a421698595ea1bae7935356de33cc11042662d4e | edad8bdca8da601417ef068a4be95223e62c3ff0f8a1d9fa6fb90c6f478fc9e8 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/src/orlog/sema.py` | d476f70b951f44456a1650276c59781e43c56d37555dada600b507f2dc5fe9cb | 6ef212630b480d8fdaa9113e6b640a4043f30821f9f053eeb897d5d5f183f763 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/src/orlog/syntax.py` | ad4e3bc5fe21165302a14eec74dc7cfabf1cc4dc3310128a05184effa1870ef7 | 5a89c3c1faf7839ad26c60e91721c67b60e3c3e90ef36a8da5e6fde76f361636 | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/tests/selftest.py` | 41dc2a062368353d312289be7f20e89878a45001ff91fab3579ab17ce02f6649 | 9f13df3238db9fd74b5a467d0301938c5671cc27999563b2659c8b14b918e07b | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |
| `orlog/vectors/runtime-vectors-scale.txt` | absent | d70aba7bb7f7e5486aa92e4184ed9f3462ff1303ae008f792b696a608691f27c | RE-PIN 8dfccc2bd25f43f37bfbbb0d0e92fd3d089c3bff |

## Re-pin: `verdandi/` follows Verðandi's commit 1e25935, which removes the 40 host-named records (2026-11-30)

`verdandi/` is now pinned at Verðandi's commit 1e25935f473090e7e200d92772d472537e90bbe5 (tree
3c2dbd82a9e58ea2345fdfa7f5e18dd96a2eff36), as the dated note in `PROVENANCE.md` says. The commit comes directly after
94d7c28 on Verðandi's main and removes the 40 host-named run records (31 under `verdandi/shell/attest/`, 9 under
`verdandi/kernel/attest/`) that this tree has not held since ruling C2 (b) (the rows of its table and of the
section "Drift classification (SY-2)" above); it changes and adds nothing else. No file of `verdandi/` changes
with this re-pin. Before it, `tools/ci/drift.py --part verdandi` against Verðandi's main reported the original
ahead of the pin by these 40 files.

## Drift classification (the re-pin of `verdandi/` to 1e25935) (2026-11-30)

Under the reading of the section "Drift classification (SY-2)" above. Each of the 40 records is a RE-PIN row:
before is the file here before the re-pin, `absent` (ruling C2 (b) removed it), and after `removed`, as at 1e25935;
each path writes the host's name as `<host>`, as the C2 (b) rows do, and each row's path is the path of one C2 (b)
row. Those rows stay as history: with this re-pin their files no longer differ from the pin. The other eight rows
of `verdandi/` stand as they are: their files are the same at 1e25935 as at 94d7c28.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `verdandi/kernel/attest/bearingfast-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/kernel/attest/bearingsweep-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/kernel/attest/bench-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/kernel/attest/breakdown-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/kernel/attest/emit-breakdown-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/kernel/attest/gauntlet1b-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/kernel/attest/gauntlet1c-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/kernel/attest/gauntlet2-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/kernel/attest/locality0-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/allocreuse-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/allocreuse-confirm-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/allocreuse1-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/allocreuse1-confirm-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/drift-<host>-s1-r1.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/drift-<host>-s1-r2.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/drift-<host>-s1-r3.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/drift-<host>-s1-r4.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/framesplit-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/framesplit-confirm-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/latency-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/latency1-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/latency1-confirm-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/latency1r-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/latency1r-confirm-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/liveloop-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/livesession-<host>-47ae5de3c73a.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/livesession-<host>-5290c848217d.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/livesession-<host>-a0861e0e837b.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/livesession-<host>-aa850e786b6f.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/livesession-<host>-b28e42be62c4.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/livesession-<host>-dd874eff3a69.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/livesession-<host>-e9dafb482675.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/livesession-<host>-eaf27cf3fc0c.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/present-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/presentexact-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/presentexact-confirm-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/presentscale-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/presentscale-confirm-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/presentstretch-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |
| `verdandi/shell/attest/presentstretch-confirm-<host>.json` | absent | removed | RE-PIN 1e25935f473090e7e200d92772d472537e90bbe5 |

## Approved as stated: the status of the kernel's twenty-one statements (2026-11-30)

On 2026-11-30 the owner said that he agrees the statements say what he meant and are as designed, and asked that
what this tree calls a candidate now read "approved as stated"; he added that a secondary verification with
acceptance by a human third party is useful support. Where "candidate" is the status of the twenty-one statements,
it now reads "approved as stated": proved, and read by the owner, who confirms that each statement says what he
meant and is as designed. The facts about other readers stay: one model outside the authors' family read the
first thirteen statement files, as the owner reports, and no human third party has read any; no secondary
verification with acceptance by a human third party has been made. The uses that set the statements apart from
other results (`THEOREMS.md`'s heading and line 4, `AGENTS.md`, row B095 of `BOUNDARIES.md`) change with them.
Every other use of "candidate" stays as it is: the sweep job's candidates, quotes, the earlier entries of this
file and the dated notes (among them `kernel/notes/FCLINK-TRUSTED-2026-11-22.md`, whose lines 350 and 351 call
FCLINK a candidate, as it was on that date). The table lists each changed file with its sha256
before and after; the list below it gives each change by its exact old and new text (line numbers before the
change; line breaks inside a text are shown as spaces).

| File | sha256 before | sha256 after |
|---|---|---|
| `README.md` | 5dd6a2935bd51205f86c9a0e754efbcfe3108de5214624f8871144eb8cc1c498 | 2e135c5526b8d41d3c83e33798ffa99df548ad079a1eb5516028eb2a8d8c7967 |
| `THEOREMS.md` | ac7ee649ddbf442e2eff67dd479609938e5cb6ef3ca3031898e2e4f6df45b81f | c6bb97e8a58ecd2ae58ef1fdbdd1028e955de4e74971dca34e65e98d140805be |
| `BOUNDARIES.md` | 3fb169c731731f76b4a8b7452163a38b962ae3d5f07da378ba4129e37f737260 | 063be1ce0679eb1557c07290bbffb73205d4ad7d789c307bdbf1e865a7ab20cf |
| `docs/paper/SYSTEM-GUARANTEES.md` | bb59995c3a68f99e26bef34c74f56042b0f662468456e4bc4a571280adc07e2c | 7d484f45563a7674ffd1f383b6d959a115bbc2d8d4a2be8256ed2685d758dbff |
| `docs/GUARANTEES-LEDGER.md` | 7ace15567ed0b4dd4bc4bb976087fafd6585f606c13a5371a97ce3a6f6ad4780 | eb71c6cfa76baae63ca7322a791b50564086b7f92b5e17dbebbf09ee3457c50c |
| `kernel/notes/LIMITATIONS.md` | cc704255ef5a5111e274bbfa1e914426a061e0f138dc3ae9948a987deefaaad6 | 2a901c462f5d6e39f9dc6786b5ab1197d5c00d4741c6937ffbc00b5d5d815d2a |
| `AGENTS.md` | 2043600547eabdf36325cde08fe4ae96d4c3d082ebf5dfdff9f397c3526c0603 | 5c9332a674fc28347db1110f5ce36b7b5491421df497f4d5f04f65aa9c53640d |

<details>
<summary>The changes, each by its old and new text</summary>

- `README.md`, lines 29 to 49, the Status column of each of the 21 rows: was "candidate"; now "approved as stated".
- `README.md`, lines 57 to 63: was ""Candidate" means proved and not adopted: the statements were written, and Coq's checks of the proofs run, by AI assistants working for the owner. One model outside that family has read the first thirteen statement files, as the owner reports (G6; its text is not in this tree); no reader outside the authors' family has read the eight added later (`sincos32n`, `exp32a`, `floor32`, `ceil32`, `rti32`, `order32`, `bits32`, `fclink`), no human outside the authors has read any, and no reader has confirmed that a statement says what its owner meant. A proof shows that the statement follows; it does not show that the statement is the right one."; now ""Approved as stated" means proved, and read by the owner, who confirms that each statement says what he meant and is as designed (2026-11-30). The statements were written, and Coq's checks of the proofs run, by AI assistants working for the owner. One model outside that family has read the first thirteen statement files, as the owner reports (G6; its text is not in this tree); no reader outside the authors' family has read the eight added later (`sincos32n`, `exp32a`, `floor32`, `ceil32`, `rti32`, `order32`, `bits32`, `fclink`), and no human third party has read any. A proof shows that the statement follows; it does not show that the statement is the right one, which rests on the owner's reading. A secondary verification with acceptance by a human third party would be useful further support; none has been made.".
- `THEOREMS.md`, line 12: was "- **Candidate** means proved and not adopted by the owner as final (see `kernel/notes/LIMITATIONS.md`)."; now "- **Approved as stated** means proved, and read by the owner, who confirms that each statement says what he meant and is as designed (2026-11-30). No human third party has read any; a secondary verification with acceptance by one would be useful further support, and none has been made (see `kernel/notes/LIMITATIONS.md`).".
- `BOUNDARIES.md`, line 92 (row B004, its claim): was "- Claim: the statements are the right ones (G1's and G6's question); every statement is a candidate, not adopted"; now "- Claim: the statements are the right ones (G1's and G6's question); every statement is approved as stated: proved, and read by the owner, who confirms that each says what he meant and is as designed (2026-11-30)".
- `docs/paper/SYSTEM-GUARANTEES.md`, line 52: was "2. Twenty-one proved statement files for binary32 functions computed in binary64 (PROVEN; candidates, section 3)."; now "2. Twenty-one proved statement files for binary32 functions computed in binary64 (PROVEN; approved as stated, section 3).".
- `docs/paper/SYSTEM-GUARANTEES.md`, line 99: was "**G1 in plain words.** The twenty-one statements are candidates: proved, not adopted. A proof shows that a"; now "**G1 in plain words.** The twenty-one statements are approved as stated: proved, and read by the owner, who confirms that each says what he meant and is as designed (2026-11-30). A proof shows that a".
- `docs/paper/SYSTEM-GUARANTEES.md`, line 351: was "are candidates, not adopted. This tree holds no proof of"; now "are approved as stated by the owner (2026-11-30); no human third party has read them, and a secondary verification with acceptance by one, which would be useful further support, has not been made. This tree holds no proof of".
- `docs/GUARANTEES-LEDGER.md`, line 19, the Grade column of its first row: was "rechecked by coqchk; candidates, not adopted | `THEOREMS.md`; each folder's gate |"; now "rechecked by coqchk; approved as stated by the owner (2026-11-30), read by no human third party | `THEOREMS.md`; each folder's gate |".
- `kernel/notes/LIMITATIONS.md`, lines 88 to 92: was "- **Candidates, not adopted.** Every statement was written, and every proof made and Coq's checks of it run, by AI assistants working for the owner. One model outside that family has read the first thirteen statement files, as the owner reports (G6; its text is not in this tree); no reader outside the authors' family has read the eight added later (sincos32n, exp32a, floor32, ceil32, rti32, order32, bits32, fclink), no human outside the authors has read any, and no reader has confirmed that a statement says what its owner meant."; now "- **Approved as stated.** Every statement was written, and every proof made and Coq's checks of it run, by AI assistants working for the owner. One model outside that family has read the first thirteen statement files, as the owner reports (G6; its text is not in this tree); no reader outside the authors' family has read the eight added later (sincos32n, exp32a, floor32, ceil32, rti32, order32, bits32, fclink), and no human third party has read any. The owner has read the statements and confirms that each says what he meant and is as designed (2026-11-30). A secondary verification with acceptance by a human third party would be useful further support; none has been made.".
- `THEOREMS.md`, line 4: was "none of them is one of the candidate statements below."; now "none of them is one of the statements approved as stated below.".
- `THEOREMS.md`, line 24, a heading: was "## Proved (candidates)"; now "## Proved (approved as stated)".
- `AGENTS.md`, line 166: was "`THEOREMS.md` names them and marks them as not candidates."; now "`THEOREMS.md` names them and marks them as not among the statements approved as stated.".
- `BOUNDARIES.md`, lines 900 and 901 (row B095, its stop): was "- Stop: each is a fact at named inputs; none is a candidate statement, and the general lemma the law's proof needs is not in this tree"; now "- Stop: each is a fact at named inputs; none is one of the statements approved as stated, and the general lemma the law's proof needs is not in this tree".

</details>

## Push B2: the Direct3D square-root kernels K1b and K2b, `dxsqrt32` (2026-12-01)

Push B2's files as they stand against commit 840944edb446b66518151145f075e643c297ecac (main's head when the push was
cut). Under the owner's rulings
for Push B2 (NP-1 to NP-23 of 2026-11-30, adopted by his representation) it adds the folder `kernel/coq/dxsqrt32`.
That folder holds the statement `DXSQRT32_Statement.v`, whose sha256 the owner recorded under ruling R1 on
2026-11-29 (UTC), and its `FROZEN.txt`, written after the proofs, with his sha256 of the statement and of
`DXSQRT32_Kernel.v` (ruling NP-20 (b)). It also holds the Coq model of the Direct3D square-root kernels K1b and K2b
and their core header for HLSL and C, both printed by `g1.py`; the proofs and a marked copy of `bits32`'s decoding
definitions and lemmas (ruling NP-8 (a)); the sampled model check with its CI step, `mc_ci.sh`, whose version 3
compiles as C99 (ruling NP-18 (a)); the identity check; and the gate's description with nine plants. The statement
lands as a candidate: proved, and not yet read by the owner as approved (ruling NP-21 (a)). The push also adds the
demo core, `demo/dxsqrt32/` (rulings NP-4 (a), NP-5 (a), NP-11 (a), NP-12 (a) and NP-19 (a)); the conclusion,
`docs/engineering/DXSQRT32.md`, with its section Prior art (rulings NP-7 (b) and PA-1 (a), built from the drafts
NP-15 (a) adopts); the folder's records under `kernel/records/dxsqrt32/`, which are the consoles of the final
anchored gate run and of the Print Assumptions run of `DX_INDEPENDENT`, and the toolchain record of the local runs
(rulings NP-13 (b) and NP-14 (a)); a job of `.github/workflows/mathkernel-linux.yml` that runs `mc_ci.sh` with GCC
and clang (ruling DX-5 (a)); `dxsqrt32`'s model check on row 14's list in `tools/ci/check_gate_log.py`, with a new
case of its test and the test's predictions file `PREDICTIONS-check_gate_log-repo-7.txt` (ruling NP-3 (a)); a row
in THEOREMS.md's proved table and paragraphs about it; and the `dxsqrt32` row of `kernel/coq/ANCHORS.md`. It
changes the boundary map's list of what it covers, its rows B003, B004, B080, B082 and B083 and section 4's heading,
and adds rows B107 to B114 (the list and B114 under ruling DR-1 (a));
the ledger's rows; the GPU note's line 28 (ruling NP-17 (b)) and one dated line pointing to the conclusion; the
counts and status words of README.md, AGENTS.md, the paper and `kernel/notes/LIMITATIONS.md` (with the two lines
rulings NP-20 (b) and NP-2 (a) insert there); and the records index. No binary and no run record of the GPU study
is added (ruling S280-18 (a)). The first table lists each changed file with its sha256 before (at that commit) and
after; the second, each added file. This file and PROVENANCE.md are the manifests check's own and have no rows.

Note, 2026-12-01 (ruling NP-2 (a)): the header comments of `kernel/coq/dxsqrt32/DXSQRT32_Statement.v` and
`kernel/coq/dxsqrt32/DXSQRT32_Kernel.v`, whose bytes are those the owner's sha256 fixes and do not change, call
those files drafts. The statement's header also names `S2_Statement.v` (its line 20), which is not in this tree.

Note, 2026-12-01 (rulings DR-5 (a) and DR-7 (a)): the header comment of `kernel/coq/dxsqrt32/DXSQRT32_Dec.v`, whose
bytes do not change, holds a stale claim at its lines 29 and 30: "That the copied proofs still go through outside
bits32 is NOT MEASURED until it is compiled, after the owner's hash." The gate compiled the file and rechecked it
with coqchk.

Note, 2026-12-01: the statement's WHAT IT TRUSTS sentence (lines 101-103) lists the operations of Coq's Z and List that
DXSQRT32_Kernel.v uses; it leaves out Coq's boolean `orb`, which the kernel's `policy` uses (DXSQRT32_Kernel.v line 77).

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/mathkernel-linux.yml` | 72f7975c5ab45628d585b3009f621cddee33c4fd802a2c144c0919f4e527e050 | d174b12215918ac85847de963c91c92494c56d2b8b1a40528789af3f192ca60a |
| `AGENTS.md` | 5c9332a674fc28347db1110f5ce36b7b5491421df497f4d5f04f65aa9c53640d | 1e12d45cf72cded3cd7f3bc779dd1c70b2b293d4e2419997239b7fe4b9be07ff |
| `BOUNDARIES.md` | 063be1ce0679eb1557c07290bbffb73205d4ad7d789c307bdbf1e865a7ab20cf | 4c93e1f00276b295f07b77de885f3f6331f78cf8b94069bb703405e958a336f9 |
| `README.md` | 2e135c5526b8d41d3c83e33798ffa99df548ad079a1eb5516028eb2a8d8c7967 | 26d3ed33f465864abfd9b7cc161deae60c4b56e076e4a0c7595cbcdd5b9e7134 |
| `THEOREMS.md` | c6bb97e8a58ecd2ae58ef1fdbdd1028e955de4e74971dca34e65e98d140805be | 3245a1bb82d6d1598a921eafe6caed97f8edec103d72f146d6991b544300a11d |
| `docs/GUARANTEES-LEDGER.md` | eb71c6cfa76baae63ca7322a791b50564086b7f92b5e17dbebbf09ee3457c50c | 901d42057ba5b9c2aaae23dbab001bd99f44be9db989c13d2faf46a80ae67e60 |
| `docs/engineering/GPU-BIT-EXACTNESS.md` | 0a75782fa5e845f495ad54b6dadc70d1b597f54da302316be646d68e59ca9245 | b1a5e9385a9ee484a9417c0a4607efbe9bab26383f202107224398432bc47b92 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 7d484f45563a7674ffd1f383b6d959a115bbc2d8d4a2be8256ed2685d758dbff | db8baa6683f69e9f462e217d43f69ae78785e638f88f524784fe6b91715d2e46 |
| `kernel/coq/ANCHORS.md` | eb468f8a780ddf5339275deb1b693d13993a65c90e9af12345dc7cb1ae52016e | d510b525fbce4e1090639f3802cfaf7ac45105ceb30850a22f75478d5da7733c |
| `kernel/notes/LIMITATIONS.md` | 2a901c462f5d6e39f9dc6786b5ab1197d5c00d4741c6937ffbc00b5d5d815d2a | 32a1da01ef3a9a77929c6b7e5a0902e706c38c12091042e8ae48e8d126be0a7f |
| `kernel/records/INDEX.md` | 31536510544e77c6b61d870735afc328e7bdfd479f6f045e58dab2ac911b2dce | 364a3409554979f4e25fa036b7029b10dca3cfd2c116ade4a463a530b5396f75 |
| `tools/ci/check_gate_log.py` | b3b3f3d7032237e275db9c2eb4c12dfce5afd6eefbcd289b18f3a19cc08118f3 | 46addafc1bc7d21271ce02f65e4055d1818a7a3d397b927fa571d08007081c33 |
| `tools/ci/tests/test_check_gate_log.py` | 36e9e072ab22335d0e82678425b0782bb215dab899bc669c287ad37ddd349bc4 | 79f88992ea46bbf819a7b1e358911bb79a4c2e7d35276d6bcb3848edc318ed13 |
| `tools/ci/tests/test_inventory.py` | 4dea3076ed02ec46d3a9c6b9a4736593e9065e0d0b506ffd19342c4f117bf3b4 | 06e57d0ae5a5bbad105991bdc9d2521bb1537c95caa9913b5b2949bcabb69214 |
| `tools/ci/tests/test_safepath.py` | c063819bfd6bce6575432038ce57217bbee425e4612477930e9a13fbfb09ab7e | ad819363b453dfddb514553fd8b40841c06337e47757679b2a264ba29ad1a7c5 |
| `tools/ci/tests/test_workflow_guards.py` | 45b0c92b7a9061e03d9f2b9e2e587d1ffea83023b2674e155315cf4e09cffe91 | c93075813320e86def992984362e976812228e1750209d31e892803dea22f38b |

| File | sha256 |
|---|---|
| `docs/engineering/DXSQRT32.md` | 94834523e90eeab9fde0654cfd5260f84e9a97482395d81e1b01c30148034de9 |
| `kernel/coq/dxsqrt32/DXSQRT32_Closed.v` | bd44688c58c35281a56449437bb3314974a6e13282b17755ab47842cedccdfc1 |
| `kernel/coq/dxsqrt32/DXSQRT32_Dec.v` | 624d326c072573ff07c42e9319b03d65268cca77a37f326089e2e0062726a28f |
| `kernel/coq/dxsqrt32/DXSQRT32_Decide.v` | 58e5d4422d610e006a0c2f467063c98fe28a943cf33d1992ced8705ddc36b5b6 |
| `kernel/coq/dxsqrt32/DXSQRT32_Indep.v` | 1bd6fd1b18e6b233066f2be7230946964da56aeb3e5481e1b462a33a9613a0c2 |
| `kernel/coq/dxsqrt32/DXSQRT32_Kernel.v` | 28ddc239a1c1e7efd06a07c8295bf2614467d111b721b6bfe74cc305a54614c8 |
| `kernel/coq/dxsqrt32/DXSQRT32_Main.v` | 8308973f8916f85ac7a49ce907e6f716cf6947d0075c90eaf9bbc6838c56eff6 |
| `kernel/coq/dxsqrt32/DXSQRT32_ModelCheck.v` | e36f26999b9665ded2b99b87cb97b2a8caa8e207b95e0d0d02b3be087c986203 |
| `kernel/coq/dxsqrt32/DXSQRT32_Norm.v` | 2d3a3d8ba38857b86dfddcb0e9bed94f77fb797d000144116e6275998af73d82 |
| `kernel/coq/dxsqrt32/DXSQRT32_Root.v` | 7d9202a42f3ca53894ad9833dda2a401ec0a785de033b2b0cd09f306f5de0d16 |
| `kernel/coq/dxsqrt32/DXSQRT32_Round.v` | 554a993ff73a31770ab946e22906bcf69d2e987c45d902b18aba14a0d2b641b3 |
| `kernel/coq/dxsqrt32/DXSQRT32_Statement.v` | f9ed5b329c7b5401d727eb54e1f69b45fc0b0e1c933db3d67058d85d03ce28cb |
| `kernel/coq/dxsqrt32/DXSQRT32_Val.v` | b9cce73b43085ef2617af8a229edf537b86d5c32de4a1f5494efc67316da6d7a |
| `kernel/coq/dxsqrt32/DXSQRT32_Words.v` | b8b7673cdff3103a8c24f0e8f5ffb5ea0c14eac94cca8d5e84b264d34e8a599a |
| `kernel/coq/dxsqrt32/FROZEN.txt` | 7bc45505c22030d81ddd22612fe549c38025fe7aee3756713f8b462a0204b13f |
| `kernel/coq/dxsqrt32/FROZEN4.txt` | 197e668823d112c61acbf5fcf2bb6e9b6ce59bb86f76abc9b8a8b63ca73c3409 |
| `kernel/coq/dxsqrt32/Identity.v` | 2f6abedfd51459908b034b6a5a64bdd4eaa4b41880a3c19b20a907d8ee24a4a3 |
| `kernel/coq/dxsqrt32/dxsqrt32_core.h` | 3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8 |
| `kernel/coq/dxsqrt32/g1.py` | 710b3b7d3aa5ed76519c092eaf2c319c13b587308fdc29088bc5c2bac0291e25 |
| `kernel/coq/dxsqrt32/gate.json` | 203e5029badbdf4b075f53c07616bf60beaa00a1339115ee0cdb56809e4c25f0 |
| `kernel/coq/dxsqrt32/mc_ci.sh` | 391c3a4bd99535aa10b65c5eb52228a2a3b7a6744b1cc362b14bd18ffa3ca9d3 |
| `kernel/coq/dxsqrt32/modelcheck.c` | d5191415f8eaa4bf2877d6c5be8a237e27f97bc6162657d245ba2c175f3bd63b |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_Closed_guard.v` | bf0cc8e80eeacc546c5bed75941a0e0cad02d4ae8d241a1eed12005784b43cfd |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_Closed_twelve_of_thirteen.v` | b0dd646d7f25b03a63e67bd7077ee15797c67be980557ab948b831106a7eb1bc |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_Kernel_hand_edited.v` | d71da21370063d5af51a0c75d4198a3de04dbb2062ca1e67e0c28b9198e222e9 |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_ModelCheck_last_k1b_plus_one.v` | 4884c22fcab1a824b162941f0abf16fcc25ffd99e284222c7cec376e916995d9 |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_Round_admitted.v` | 91bedad19c9079bef988ddf1a4606e860f8605f21c21c116fc3ff8bf61ac6593 |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_Statement_answer_root_plus_one.v` | 49b02f82d93bbe8a3acf4448d50861bbc18a54eddf8928e42730cd4e8ff61ebc |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_Statement_core_zero.v` | 55d104cc7c7ea00aacb9b7f4694549fa6d7f8c44256356aa7636480b1d09ef22 |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_Statement_indep_k1b_plus_one.v` | 64b196368bced99e7d29aab81d7932dd39f65ca94f5db145126e6827d0bd6a62 |
| `kernel/coq/dxsqrt32/plants/DXSQRT32_Words_axiom.v` | 1462c9f41729a22c072a1d180197e29a32fee57f91c110a69e2687d0c92735a9 |
| `kernel/records/dxsqrt32/dx8-pa1-console.txt` | 67a05fb8376a6be6d6d1931e2f738a9c7efc3a1185b24bec3d39a3300bdb893f |
| `kernel/records/dxsqrt32/f-gate1-console.txt` | b99e4ba345e2f0828200a0da6317d5b05235e10125ac2dd5fcb46b0415544c21 |
| `kernel/records/dxsqrt32/TOOLCHAIN.txt` | 2d9f56aaaf18d0f21c72771f0945ac04b0a3c3dba278f7e2271ebcbd7e3acc2c |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-7.txt` | a56f7f3a655d1b76dfaf6e1190b015956df1a332102a9f4fac42e9832a7ab167 |
| `tools/ci/tests/PREDICTIONS-inventory-16.txt` | 01fafb59cbc5751a86b95996d09fb198fc64a546f9b914837948a2f373fab876 |
| `tools/ci/tests/PREDICTIONS-safepath-4.txt` | a96d6d6b2cb5583ded0b99fff67c7b7b1fab3754bd452d3e5370d9cfdbd7b0ad |
| `demo/dxsqrt32/BLOB-AND-STREAM-SHA256.txt` | 47776995468273b2508c3ef4aeb8226e2913e5b58415d9dd456b77f80abff78e |
| `demo/dxsqrt32/REFERENCE-sqrt32-chunks.txt` | c74f45be6e0390a149c5eedff7485a32f47578b696d249cd9891618ce9282a83 |
| `demo/dxsqrt32/blob_check4.py` | 164197df97e12457bc4cca3d1a290a4fdeb3b79e94542c96dc12be853e40f435 |
| `demo/dxsqrt32/c0.hlsl` | 079fba77c2ad81e514af3a296621364701655661bb11a1b182684f4673ccfcd9 |
| `demo/dxsqrt32/check_g1v3.py` | 0ac9f4c9cd0476b95688ca5f42ad4464c99a8ee9bdd756b67b5887b69b56166f |
| `demo/dxsqrt32/gate2.py` | 3e18854939fbce604e0b9673da14da877b34801c37d9e089240c8316b952c4fa |
| `demo/dxsqrt32/gate3.py` | 6c974ae64a18b5634973961d6672a88a163343022b7593feb143162e0ff1721e |
| `demo/dxsqrt32/k1b.hlsl` | bf366dbae1eed44f005061894b116f6784c9638430f707194c5e20600ba380e7 |
| `demo/dxsqrt32/k2b.hlsl` | 928afc170b2d489c6c30adefab62e32087f90c4a36c841aa333c866c8db2805c |
| `demo/dxsqrt32/p1b.hlsl` | abf55230b4315367969a18d386bbb716f80d8f522a02c2f7515ea4b24b7fb4c2 |
| `demo/dxsqrt32/p2b.hlsl` | 77db88cd8b1351d728e7bf1e9ea62cb0f99a5f38f6721102c8a8a280c083ba53 |
| `demo/dxsqrt32/pins3/K1B-O0.txt` | de1ceb529d55334e9f254007be1211e1ba1e675cdf872f6d987eb5152b40744c |
| `demo/dxsqrt32/pins3/K2B-O0.txt` | 3037312032a7b35e9dd4827524f7fdad38587fdcfc76adf0640a848d4951b413 |
| `demo/dxsqrt32/pins3/P1B-O0.txt` | 804fdd6ebda89482db3687e63d4fab01a961a5283b7ab7662268c184e9a9d2b9 |
| `demo/dxsqrt32/ref.h` | 96210526f571f6e4e939b59940314ee172c8bb5bd6712f7c5d3751bc281c16d1 |
| `demo/dxsqrt32/s1gpu2.c` | b53e79635320257b344b8dbb65ae060c37bcc1aa1005e9489f03c047e20a77f3 |
| `demo/dxsqrt32/sha.h` | 9a3f99423f49a78a24ca0b8ec851761ffb497cf09a2179186cc7328d99ce97fb |
| `demo/dxsqrt32/twin3.c` | 0994632fd823f93d8cea8e8d1b6a699d5b94817a8540737164ec51cb425a880e |

## Re-pin: `orlog/` follows Ørlǫg's commit b4175ee, the merge of its pull request #15 (2026-12-04)

`orlog/` is now pinned at Ørlǫg's commit b4175eeb8939150c67f10ee13584de755fbef0f3 (tree
11f1de021167617ea2742926945a5bdc8d6a51a9), the merge into Ørlǫg's main of its pull request #15: the floating-point state
checked at entry by its C and Rust runtimes and refused with status 4 (DH-4), the check carrying the logic of
this tree's `kernel/runtime/mk_fpenv.c`. Between the previous pin 8dfccc2 and b4175ee lies the merge e6da4c8 of
Ørlǫg's pull request #14 (DH-1 to DH-3: a strict ledger, receipts bound to the event chain, per-run
folders). The commit lies on Ørlǫg's main after 8dfccc2, as the dated note in `PROVENANCE.md` says, and
`orlog/` is now its tree, byte for byte. It changes 9 files and adds 1; it removes none, and every file has
mode 100644. The manifests are not rewritten. The first table lists each changed file with its sha256 before
(here, equal to 8dfccc2's) and after (at b4175ee); the second, each added file.

| File | sha256 before | sha256 after |
|---|---|---|
| `orlog/DOCTRINE.md` | 5a8815324798d53a16f1c412339171d5ee183b1713216e3ead9d5c30d76ca8cf | c6f629e60bb9fd00dd77896a2e857573667992cc502983841bbb121a9b5c55b3 |
| `orlog/RUNTIME-SPEC.md` | 8a0bf0c9c725261bee395870203fd1be9dd8c02ba02a21782bbb3e83c5c6739d | 055679ce28aa14ffe227df54d49e8293854c44fb8c90139113358b1b9408db9c |
| `orlog/orl.py` | e21b7667b276ba77c323d7293d3cf930b005e080725363798a458da75eafdfd2 | dc6c63a41b0a525a2f04192f9628365b6d10148312190cfa10622dc0756293ef |
| `orlog/rt_c/orlog_rt.h` | 7550921b1d496d14b67cbb5e491797723c6b6a7c579d2f0696bef8e0c5a18a89 | 77b485d23d95b346548d415fcbd0d19627871fa1ab5c019a6c1bf2eb3c44e866 |
| `orlog/rt_rs/NOTES.md` | 304eee723ff0684efdc638509e4f2af4c0ab8373265da9c1a56b9bdff1418406 | 8b4a6fcb3da311e7b5a361f9069b02a428594a79fcffd012888f7475f507b02d |
| `orlog/rt_rs/orlog_rt.rs` | 7ba2c7f6be743ffec299d2f16416f982eaba63f845c75a12d0c405e671e38096 | 9ae7513fa64865ee9002c13c725a73e328b0ad916b9b48e51e599a54af183c7d |
| `orlog/src/orlog/arbiter.py` | 78617b5861b49a4141bdda697ee18efa7ee44143af2f5a6f913ffc23c8151046 | fbf942c049410174f80a7bf37131aa4a6066ad2e21fdebd05559a4c3b50f89f3 |
| `orlog/src/orlog/court.py` | e7808a9dc9d444853f042cadf449ab32f1a800cb71102cd4fd187ac75a9926ec | bd852315eca2e6833ac14333232699fdfea773a9850ac588bde46b06f9503670 |
| `orlog/tests/selftest.py` | 9f13df3238db9fd74b5a467d0301938c5671cc27999563b2659c8b14b918e07b | c763a8b06fb6c37b1403c54bc275368905fb2b0cd1b956d818fb0e4c8a0d3bb5 |

| File | sha256 |
|---|---|
| `orlog/src/verify_chain.py` | dbeda384a9f029c37a1bc20f4ea8e0d203cd8fe2765b79859571d5495862fbcf |

## Drift classification (the re-pin of `orlog/` to b4175ee) (2026-12-04)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to
b4175ee changes or adds is a RE-PIN row: before is the file here before the re-pin (`absent` for an added file),
after its blob at b4175ee. `orlog/` has no other row: no other file of it differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/DOCTRINE.md` | 5a8815324798d53a16f1c412339171d5ee183b1713216e3ead9d5c30d76ca8cf | c6f629e60bb9fd00dd77896a2e857573667992cc502983841bbb121a9b5c55b3 | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/RUNTIME-SPEC.md` | 8a0bf0c9c725261bee395870203fd1be9dd8c02ba02a21782bbb3e83c5c6739d | 055679ce28aa14ffe227df54d49e8293854c44fb8c90139113358b1b9408db9c | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/orl.py` | e21b7667b276ba77c323d7293d3cf930b005e080725363798a458da75eafdfd2 | dc6c63a41b0a525a2f04192f9628365b6d10148312190cfa10622dc0756293ef | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/rt_c/orlog_rt.h` | 7550921b1d496d14b67cbb5e491797723c6b6a7c579d2f0696bef8e0c5a18a89 | 77b485d23d95b346548d415fcbd0d19627871fa1ab5c019a6c1bf2eb3c44e866 | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/rt_rs/NOTES.md` | 304eee723ff0684efdc638509e4f2af4c0ab8373265da9c1a56b9bdff1418406 | 8b4a6fcb3da311e7b5a361f9069b02a428594a79fcffd012888f7475f507b02d | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/rt_rs/orlog_rt.rs` | 7ba2c7f6be743ffec299d2f16416f982eaba63f845c75a12d0c405e671e38096 | 9ae7513fa64865ee9002c13c725a73e328b0ad916b9b48e51e599a54af183c7d | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/src/orlog/arbiter.py` | 78617b5861b49a4141bdda697ee18efa7ee44143af2f5a6f913ffc23c8151046 | fbf942c049410174f80a7bf37131aa4a6066ad2e21fdebd05559a4c3b50f89f3 | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/src/orlog/court.py` | e7808a9dc9d444853f042cadf449ab32f1a800cb71102cd4fd187ac75a9926ec | bd852315eca2e6833ac14333232699fdfea773a9850ac588bde46b06f9503670 | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/src/verify_chain.py` | absent | dbeda384a9f029c37a1bc20f4ea8e0d203cd8fe2765b79859571d5495862fbcf | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |
| `orlog/tests/selftest.py` | 9f13df3238db9fd74b5a467d0301938c5671cc27999563b2659c8b14b918e07b | c763a8b06fb6c37b1403c54bc275368905fb2b0cd1b956d818fb0e4c8a0d3bb5 | RE-PIN b4175eeb8939150c67f10ee13584de755fbef0f3 |

## DH-4: the floating-point check reads the register first and runs its probes masked (2026-12-04)

Under the owner's ruling SK4-1 (a) of 2026-12-01 (adopted by his representation). `kernel/runtime/mk_fpenv.c` reads
MXCSR or FPCR before its probes, runs them with every exception masked (on AArch64, every trap disabled) and puts the
register back after, its flags included, as Ørlǫg's runtimes do since its pull request #15; each probe stores its
result in a volatile object, so that it is computed between those two writes; FPCR is read into a `uint64_t` (a
`long` has 32 bits on Windows). Read the other way round, an exception that a probe raises (inexact, underflow,
denormal) and that is unmasked traps inside the probe instead of being reported. `kernel/runtime/test_fpenv.c` adds a
plant for each of those three exceptions unmasked alone, which must be reported as traps alone with the register left
as planted, the same for FPCR's trap enables where the processor keeps them, and a build in which every row expects
contraction beside its own problem, so that an unmasked inexact exception with contraction is reported as both.
`kernel/runtime/check_fpenv.py` runs that build and two mutants (the probes run with the exceptions as found; MXCSR
not put back). `kernel/runtime/mk_fpenv.h` states the order. `test_fpenv.c` and `check_fpenv.py` are CI judge
files, so the judge's digest moves, and MK_ANCHOR_CI with it (ruling SK4-4 (a)). The table lists each changed file
with its sha256 before (at Skuldd's commit 1a5b939) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `kernel/runtime/check_fpenv.py` | f6f6f47995c85f7d835d7891206a504a5a76eea1e318f65eb398c3e972eb1df0 | 61dc8ffbe3f9540bfc98404917f8f0331c1c77eac7ca3731a2b3813f99c5b12e |
| `kernel/runtime/mk_fpenv.c` | 2f746a49c6b98edb62b7933ff7f6d736f49f2f98979d7d1c88d66ea23b0a135e | 3e4648d8e6ff21f1ed0edf96d8bb4fe960add0a006bdcabf5379797e4c339ab8 |
| `kernel/runtime/mk_fpenv.h` | d1a760305dcc620488ee8d9a0f03700a04053afaa510160c542531cf57054981 | 557b11e177c684c863baeddb3c9768e003d3e176ee88b92ef2ccab42c884d836 |
| `kernel/runtime/test_fpenv.c` | f3c9e4720823070d7d9be89b305fd335b0464ab1bc2343cf14ecc7fceaf6615d | 94a0eecef5ecc6b3415ccb5fcd2df34d720df821f41da45c59a1318146a70e01 |

## DH-4: the DirectX host runner, third version, `demo/dxsqrt32/s1gpu3.c` (2026-12-04)

Under the owner's ruling SK4-2 (a) of 2026-12-01 (adopted by his representation). `s1gpu3.c` is `s1gpu2.c` with
`mk_fpenv_check()` called first in `main` (`kernel/runtime/mk_fpenv.c`, built and linked beside it with the same
flags): any problem prints "s1gpu3: FPENV-BROKEN" and the name of each failing bit on stderr and exits 4, before any
file is read or any device opened, as Ørlǫg's runtimes do; `ref_env_ok`'s MXCSR check (exit 3) stays after it. Its
header states the change and the build line, and its usage lines and usage message name `s1gpu3`. `s1gpu2.c` stays
byte for byte as Push B2's runs ran it, so its row above holds. The check reads the CPU's state on the runner's
thread only; the GPU's floating-point behaviour is a separate control. `dxsqrt32`'s freeze list names no file under
`demo/`, so MK_ANCHOR_DXSQRT32 does not move. The table lists the added file with its sha256.

| File | sha256 |
|---|---|
| `demo/dxsqrt32/s1gpu3.c` | 1e8e7076dddadad5395c3f868a6a61749903092ee84b957ef6502857965d4d41 |

## DH-4: the text, the boundary map's rows B091 and B092, the ledger's G4 and the runtime's README (2026-12-04)

Under the owner's rulings SK4-1 (a), SK4-2 (a) and SK4-3 (a) of 2026-12-01 (adopted by his representation).
`kernel/runtime/README.md` describes the check's new order, the self-test's exception plants and contraction build,
the gate's new rows, the measurement of this version, and the entry points DH-4 names. `BOUNDARIES.md` row B091 states
that the DirectX host runner `demo/dxsqrt32/s1gpu3.c` calls the check first and that Verdandi's MathKernel F32 has no
library entry and no unified executable prototype exists; row B092 adds a GPU's floating-point behaviour and, on
AArch64, an enabled trap on a core that keeps FPCR's trap-enable bits to its stops, and the exception plants to what
covers beyond. `docs/GUARANTEES-LEDGER.md` records, in G4's row, the runner and the two entry points that do not
exist yet, each to call `mk_fpenv_check()` first when it is made, and in the prototype's rows the new order, its
measurement and the GPU. `BOUNDARIES.md` is a CI judge file, so the judge's digest moves again (ruling SK4-4 (a)).
The table lists each changed file with its sha256 before (at Skuldd's commit 1a5b939) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 4c93e1f00276b295f07b77de885f3f6331f78cf8b94069bb703405e958a336f9 | 748fd951eb9b2cb20a4f3ed58d1bcd13979f073d3f0dfa84b4856d0c51a53070 |
| `docs/GUARANTEES-LEDGER.md` | 901d42057ba5b9c2aaae23dbab001bd99f44be9db989c13d2faf46a80ae67e60 | 2fc1d1f6252c3b31e23d985de0a9d4a2ed3fc3442510de61091c091c7a5454be |
| `kernel/runtime/README.md` | 00d36516d6595cb94625b41f16715ef3761e491e9ae4326ffa7ced1599699397 | e08569cd911b113191e8ad8ea69f0a3a42a49fa076953c816d5e0a0ab9c738ad |

## DH-4: the boundary map's rows B100 and B101 name the present pins (2026-12-04)

`BOUNDARIES.md` rows B100 and B101 named the import pin 0748adac for `orlog/` and the pin 94d7c28 for `verdandi/`.
`PROVENANCE.md`'s re-pin notes have named 8dfccc2 and 1e25935 since 2026-11-30, and this branch re-pins `orlog/` to
b4175ee. Each row's claim now names the pin that the last re-pin note for its part names, and each row's measurement
of 2026-11-22 now says which pin it measured. No other row changes. `tools/ci/check_boundaries.py` compares no row's
pin with `PROVENANCE.md`, before or after. `BOUNDARIES.md` is a CI judge file, so the judge's digest moves with it.
The table lists the file with its sha256 before (at this branch's commit e84a5da) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 748fd951eb9b2cb20a4f3ed58d1bcd13979f073d3f0dfa84b4856d0c51a53070 | 321b1434a56266f4f1ffdebdabef86429442fce61dc1f4571fd72feedc986062 |

## GD-2: the correctly rounded square root, `sqrt32cr` (2026-12-05)

GD-2's files as they stand against commit d1e60c9eef503751dd10f2faae289997a8a61c14 (main's head when the work was cut).
Under the owner's rulings GD-2 (a) of 2026-12-04 and NX-1 (a), GD2-D (a) and LS-1 (a) to LS-6 (a) of 2026-12-05 (adopted
by his representation) it adds the folder `kernel/coq/sqrt32cr`: the statement `SQRT32CR_Statement.v`, whose header says
it was written before its proof, and `FROZEN.txt`, holding the owner's sha256 of it; the proof `SQRT32CR.v`, from
`p32`'s T32 and Flocq's `round_round_sqrt_FLT`; the identity check; the gate's description with seven plants, written
with it by `plants/make_plants.py`; and the freeze list `FROZEN4.txt`. The statement lands as a candidate: proved, and
not yet read by the owner as approved. The push also adds the conclusion `docs/engineering/SQRT32CR.md` with its section
Prior art; a row in THEOREMS.md's proved table, a row of its successors table, paragraphs about them and about the
anchored gate run, and its definition of a candidate for two rows; the `sqrt32cr` row of `kernel/coq/ANCHORS.md` and a
sentence on when its variable is set; the boundary map's rows B115 to B117, the counts of its row B003, the status words
and outside-reader sentence of its row B004 and one entry of its list of the files it covers; three rows of the ledger,
the words of two others and a date in its introduction; the counts and status words of README.md and the statement's row
in its table, and the counts of AGENTS.md; the counts and status words of the paper and `kernel/notes/LIMITATIONS.md`,
which also name `sqrt32cr` in their sentences on the owner's hashes and anchors, the gate runs, the harness, the plants'
labels and the `FROZEN.txt` files; the sentence of `docs/engineering/DXSQRT32.md` that ruling LS-6 (a) gives; and two
prediction files of the CI tests, with their names in the tests' lists and, in the tests' comments, corrections to their
headers, whose bytes stay as recorded. The console of the anchored run of the folder gate is under
`kernel/records/sqrt32cr/` and listed in `kernel/records/INDEX.md`. `kernel/coq/p32` and its freeze list do not change.
The first table lists each changed file with its sha256 before (at that commit) and after; the second, each added file.
This file and PROVENANCE.md are the manifests check's own and have no rows.

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | 1e12d45cf72cded3cd7f3bc779dd1c70b2b293d4e2419997239b7fe4b9be07ff | 93b3e6edd742a7d06aeb91458c2ef25960fc7f189a36bfcc955e18e5bfcdec2c |
| `BOUNDARIES.md` | 321b1434a56266f4f1ffdebdabef86429442fce61dc1f4571fd72feedc986062 | 0c383424c5d14d9f859e1b7884ff8705710b328cd1b25c5e4137be96547be23e |
| `README.md` | 26d3ed33f465864abfd9b7cc161deae60c4b56e076e4a0c7595cbcdd5b9e7134 | e294727e6ad1f517e9f371f5543a6164cb890a922c81e7367ce6bf21be06d086 |
| `THEOREMS.md` | 3245a1bb82d6d1598a921eafe6caed97f8edec103d72f146d6991b544300a11d | bdb82e71998bcb720e17bf1a81c0be4d08d6901b1a57c2261777e1e694f4c01e |
| `docs/GUARANTEES-LEDGER.md` | 2fc1d1f6252c3b31e23d985de0a9d4a2ed3fc3442510de61091c091c7a5454be | 0cfd3ccaeed5cef6fe01ef568240d19ec629f1be5ab4531396e00a603e464b80 |
| `docs/engineering/DXSQRT32.md` | 94834523e90eeab9fde0654cfd5260f84e9a97482395d81e1b01c30148034de9 | 39e25d6897b898fe642c71881acdc3e3e3f29e2ab21da05e3a80afb1818e25be |
| `docs/paper/SYSTEM-GUARANTEES.md` | db8baa6683f69e9f462e217d43f69ae78785e638f88f524784fe6b91715d2e46 | 1279e8b7af2d74382625de6f7ea0b0d62e6e7f57399398204187185386c30eb7 |
| `kernel/coq/ANCHORS.md` | d510b525fbce4e1090639f3802cfaf7ac45105ceb30850a22f75478d5da7733c | 5f8506593a8f6cb781640b3f81f92a5807077c3f30668b46be7b31bdcdc16e80 |
| `kernel/notes/LIMITATIONS.md` | 32a1da01ef3a9a77929c6b7e5a0902e706c38c12091042e8ae48e8d126be0a7f | 81608846583cf4ece4b6a103bf7912861f6cfb97ca9388673cfb5adcbd1c1ab0 |
| `kernel/records/INDEX.md` | 364a3409554979f4e25fa036b7029b10dca3cfd2c116ade4a463a530b5396f75 | 358548ba990c3c2e4d759e337b39bd25baba009c22f4d16c863dd26d9526aff1 |
| `tools/ci/tests/test_check_gate_log.py` | 79f88992ea46bbf819a7b1e358911bb79a4c2e7d35276d6bcb3848edc318ed13 | cf8b279262014ff26417a980d4f2585845ce46069ae2e442c73f2c474394d118 |
| `tools/ci/tests/test_inventory.py` | 06e57d0ae5a5bbad105991bdc9d2521bb1537c95caa9913b5b2949bcabb69214 | 2638314a39794a00297856673ac206887bc10eaf49187c33a5d8e63449bfbe9c |

| File | sha256 |
|---|---|
| `docs/engineering/SQRT32CR.md` | 4ddf811f55239bf8905fffcf8fd074abc86a06eae78d9c53d2a3bb5cab2b530f |
| `kernel/coq/sqrt32cr/FROZEN.txt` | accf8601899595fba5631febd9c2259c3687631fedb960d5b8eb1545c0b7a4b5 |
| `kernel/coq/sqrt32cr/FROZEN4.txt` | a4065047ee4a5435c56ec79bd40e836000c7e6805619e481b46c89adec4079a8 |
| `kernel/coq/sqrt32cr/Identity.v` | 8d5902a3ec0b5353597bdd3ed66b0f171552ce5b7260221ff0a73f436636bdd8 |
| `kernel/coq/sqrt32cr/SQRT32CR.v` | 0fe4f84588292119aa93f95193a26025809e4f5838739a82e7caa1c4521c8ef4 |
| `kernel/coq/sqrt32cr/SQRT32CR_Statement.v` | 6465aa9c0880fc68fd1b4827a09159f961bea7109e3b2f058936c9527b2f40b0 |
| `kernel/coq/sqrt32cr/gate.json` | c841c220696536521f8237c2cb737f3e9dcbbd498a014bb9788a9631595cf2a2 |
| `kernel/coq/sqrt32cr/plants/SQRT32CR_Statement_concl_round_down.v` | 63ecd7698c33898325308f265156d99363002a4461996eacf28132cf62dc9ce5 |
| `kernel/coq/sqrt32cr/plants/SQRT32CR_Statement_prem_no_format.v` | 76c86bf33ee7e78ce804e78d9314e1c035390a8ed16d999c11f9622eea5bcc37 |
| `kernel/coq/sqrt32cr/plants/SQRT32CR_admitted_step.v` | 6b9d770d171a353d5d61cecb404413df9b64a90213e540d7ed8dc3edb1a39cfb |
| `kernel/coq/sqrt32cr/plants/SQRT32CR_axiom_step.v` | 6aa763d3894570c983f0635db4a4cf2690e43a5a05d3f504d8094421bd6c6e6b |
| `kernel/coq/sqrt32cr/plants/SQRT32CR_guard.v` | f6bbb92205f6e5ef42d465e846496292d7abaa64f3e89185c67b147185dd7633 |
| `kernel/coq/sqrt32cr/plants/SQRT32CR_one_bit_short.v` | 891efd901bb47314cc7661796f23b718ca12dd4754753ecc21031807609ca2ca |
| `kernel/coq/sqrt32cr/plants/SQRT32CR_other_statement.v` | 1ca8ea7d47c6a7afe7dbb5c3ca70b4f8d321fd28d3140f390f4f74f641474e8d |
| `kernel/coq/sqrt32cr/plants/make_plants.py` | ef767a70475b33f27d3ad17b000c244852b0485a44641935d8516def6121ed07 |
| `kernel/records/sqrt32cr/gate1-console.txt` | f784a13455422c8a53d71e03ba0ceb2a626c9f302a039f83b240a9d9553c85dd |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-8.txt` | 9fda6dba9e2e5567acbbde66932f547a43ac1fd20bfa77cf4ffd0cb1190371b6 |
| `tools/ci/tests/PREDICTIONS-inventory-17.txt` | f20f24d3b2113749e57faa9aa6edbb98586e2ef208856e64c8e57865cde4d066 |

## GD-2, second commit: the two libraries of `sqrt32cr` on CI's list (2026-12-05)

Under the owner's ruling LS-3 (a) of 2026-12-05 (adopted by his representation), this commit adds to
`kernel/coq/EXPECTED-CI-LIBRARIES.txt` the two libraries that the Gate sqrt32cr jobs of GD-2's first CI runs logged
and the list did not hold, `Flocq.Core.FTZ` and `Flocq.Prop.Double_rounding`, each where sorted order puts it, with a
dated header line naming their source; the boundary map's row B118, which says where those two lines come from, and
the count in its row B003; and a dated note and the count of the Compatibility paragraph of
`docs/engineering/MATHKERNEL-LINUX-CI.md`. The table lists each changed file with its sha256 before (at commit
da5976f24891ae0de1d26e90ec0fb8e99b8b4075) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 0c383424c5d14d9f859e1b7884ff8705710b328cd1b25c5e4137be96547be23e | 59d2f4728708e57151968396d9a7bfb5ce1c1b4a110de62709fbff69e4a282a5 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | c657438b2b6b75f7fbc00566725fc4711b8de2222dcb9f99b9eeb4e9f023d0d8 | d14e934057b8d4f737bfcdaa42fc699b4fbe40dea737a8ea2544b2f222c1395d |
| `kernel/coq/EXPECTED-CI-LIBRARIES.txt` | 7659273d3eda85afdca69cb0fdc6ec64676fec189cc04d11627483db881cf97a | 2b227da089bc411a7d0073909ddd0b52612985c8faefd3f16ae39018e3c7390d |

## GD-2, the branch's fifth commit: the one-host clauses of `sqrt32cr` corrected from its first CI runs (2026-12-05)

Under the owner's ruling LS-8 (a) of 2026-12-05 (adopted by his representation), as his ruling LS-9 (a) of the
same day sets out (adopted likewise), this commit corrects, for `sqrt32cr` alone, three clauses this landing wrote
before GD-2's first CI runs: row B003's claim line and its sentence on a second build, and the paragraph of
`docs/paper/SYSTEM-GUARANTEES.md` that named the gates run on the one host only. In the branch's run 47557916976
and its pull request's run 47557933976, the gate of `sqrt32cr` printed HELD 50 of 50 on GitHub's runners, and its
job was refused at the gate-log row for the two libraries of row B118 (`docs/engineering/MATHKERNEL-LINUX-CI.md`,
note of 2026-12-05). Each of the three now says so. The claim line, which said "the last ten on one host", now
says that every row held on one host and the first thirteen also on GitHub-hosted runners, in run 44211905832,
and that it does not read the other gates' jobs of the two runs. The sentence on a second build no longer says
that no second build ran the ten folders added later; its last clause, which said that no second build or Coq
release had run them, now says that no second Coq release has run any gate, a wider clause that row B001 and the
paper's section 9 already state. The paper's paragraph no longer names the gates run on the one host only. None
of the three restates what was said of the other folders added later; the other one-host lines, among them lines
70-71 of that paper, are not changed here. This heading counts the branch's commits; the heading above uses
ruling LS-3 (a)'s name, "second commit", for the commit after the first push. The table lists each other changed
file with its sha256 before (at commit 3b41edcd2795bbaa532dd6ddfbf5c1c31247bae0) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 59d2f4728708e57151968396d9a7bfb5ce1c1b4a110de62709fbff69e4a282a5 | 2aabf7ef7263be8e21bf33a62f8cc1baaf156f785235fda15c69737c34937790 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 1279e8b7af2d74382625de6f7ea0b0d62e6e7f57399398204187185386c30eb7 | 2583d68c318459b4b6ec26ff0908a48bc1402a20e916f7f7125f08f1acf504e2 |

## Re-pin: `orlog/` follows Ørlǫg's commit e72060e, the merge of its pull request #16 (2026-12-06)

`orlog/` is now pinned at Ørlǫg's commit e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a (tree
6c8c3d5c89c653ead6da7b23be0c044e8f3b42f4), the merge into Ørlǫg's main of its pull request #16 (DH-5): in its court a claim
line names its ground, and certificates are checked against a registry with a stated trust root. The commit's
first parent is the previous pin b4175ee, as the dated note in `PROVENANCE.md` says,
and `orlog/` is now its tree, byte for byte. It changes 5 files and adds 24; it removes none, and every file has
mode 100644. The manifests are not rewritten. The first table lists each changed file with its sha256 before
(here, equal to b4175ee's) and after (at e72060e); the second, each added file.

Of the added files, the 22 under `orlog/court/certificates/frozen/` are copies of freeze lists: each is byte for
byte the `FROZEN4.txt` of the gated folder of its name under `kernel/coq/` in this tree. The gated folder
`kernel/coq/sqrt32cr`, added to this tree after the registry's root was fixed, has no copy there; the copies
and `orlog/court/certificates/REGISTRY.json` are Ørlǫg's records and change nothing here.

| File | sha256 before | sha256 after |
|---|---|---|
| `orlog/AGENTS.md` | f6f2e392f37bf93660cb345597a701c4c879956f1e0957c571b2d677241742d4 | 09ccc4ffd04cb374887c857b89f7a1d9532755a45a252e4af60c6abcf9421ef5 |
| `orlog/DOCTRINE.md` | c6f629e60bb9fd00dd77896a2e857573667992cc502983841bbb121a9b5c55b3 | 9dc44ec5921d313f79c25628ef222f62bd8a538d2a249957faebdf2078a04210 |
| `orlog/orl.py` | dc6c63a41b0a525a2f04192f9628365b6d10148312190cfa10622dc0756293ef | 767b25b0708cfc363e9918b9a74922c34d6a4f0b0985c7060008830b5f31fd64 |
| `orlog/src/orlog/court.py` | bd852315eca2e6833ac14333232699fdfea773a9850ac588bde46b06f9503670 | 0e8aba24b00a957d00f3dcb16db2b5bcf3fa84bb3a4a79c833b2fd2cc86ee508 |
| `orlog/tests/selftest.py` | c763a8b06fb6c37b1403c54bc275368905fb2b0cd1b956d818fb0e4c8a0d3bb5 | 2a81a8ec7aec2db01dcb6b28f1d9f6125e1cdbebc8094c979f09627fafaf1711 |

| File | sha256 |
|---|---|
| `orlog/court/certificates/REGISTRY.json` | 36f9ce65fc647caf63f4e6434903f3e2282015b36e9fc3686d1b2123f6ebea51 |
| `orlog/court/certificates/frozen/bits32-FROZEN4.txt` | 820e15169d17c2395d9abce4ad687e4e4eb17208bbb0ce2abb77650771d0ca06 |
| `orlog/court/certificates/frozen/ceil32-FROZEN4.txt` | 468d29c862d8e14338fb1434f24cc839e1c8a003a9ebb09ca60c5b6c9ce5ad23 |
| `orlog/court/certificates/frozen/compose-FROZEN4.txt` | 7c907088bdf36179ab7cc8a523ca2659781f1a5670ce4d153193da00d0b7aef8 |
| `orlog/court/certificates/frozen/cos32-FROZEN4.txt` | c4f9cec1eb5ac2d49b9a9a7514e66f330f09c89df517a5ee40cb760d3c35cf8d |
| `orlog/court/certificates/frozen/dxsqrt32-FROZEN4.txt` | 197e668823d112c61acbf5fcf2bb6e9b6ce59bb86f76abc9b8a8b63ca73c3409 |
| `orlog/court/certificates/frozen/exp32-FROZEN4.txt` | 68481fb907358ff7d76ab974246b42ed4a1eb1c7ebbe31abe309c97c03273fb8 |
| `orlog/court/certificates/frozen/exp32a-FROZEN4.txt` | 08c9c09cd28ffcea6cac962e759c3d056fc87e3cbb7b14e64729c20cc95ed2b4 |
| `orlog/court/certificates/frozen/exp32r-FROZEN4.txt` | c7052646819b4e690ff7c85648f188643442e5701bedfd8fcbfd9151a1ad9b4a |
| `orlog/court/certificates/frozen/f32-FROZEN4.txt` | 53880a185dd4b23539f38a446d94f16dcb1f1cf1f69a061c78ec32c1f23ca002 |
| `orlog/court/certificates/frozen/fclink-FROZEN4.txt` | 96ac2c42d44ef185ac8b70ab12da628268ab1471907ac4a5df5a97d3305b0dfa |
| `orlog/court/certificates/frozen/floor32-FROZEN4.txt` | 62db0a2ec778fb51c5e274b6df8784ad18b67940c33b273174f6df59e69a4998 |
| `orlog/court/certificates/frozen/ieee64-FROZEN4.txt` | 42e3891e153bafae200b7e3b48c2573fbc4406d58fa941bd0bf1f672f51ddb42 |
| `orlog/court/certificates/frozen/log32-FROZEN4.txt` | ff05c06d41e2f96a5651d40095b5c1d27d36d44ce72220c889dbd167f59a0749 |
| `orlog/court/certificates/frozen/order32-FROZEN4.txt` | 0ea74cf1267a35e0d988c2c1efb8be5f5457c24d3f189de0ca1f75bc37133484 |
| `orlog/court/certificates/frozen/p32-FROZEN4.txt` | 9adba8eecba84425d258869e9a644622281644a1adcf4ebc40b147390ac7ee45 |
| `orlog/court/certificates/frozen/p32r-FROZEN4.txt` | 2fc8014ccb21d40bb0c9215cbeff931c45f4fc1831528eb6c52e9a07ee84cb5e |
| `orlog/court/certificates/frozen/rti32-FROZEN4.txt` | 1f0c20067174f98ce74c4c9d7e3377ee204b9c5618e3d790a1d891175a41885f |
| `orlog/court/certificates/frozen/sin32-FROZEN4.txt` | f221512da6f70c5a96d608a7b9ba5d2aa901df7bfaeb7e01ea7a1c2bf29a6ff0 |
| `orlog/court/certificates/frozen/sincos32-FROZEN4.txt` | 02c8e687a910dfe56bcf4220f56959c7901cf1fd3e28137410aeb0255cb41a16 |
| `orlog/court/certificates/frozen/sincos32i-FROZEN4.txt` | 1477b814c8295c55a11cbae2f332f9b9cde364853dcf5f7d132253fe4b95e2d4 |
| `orlog/court/certificates/frozen/sincos32n-FROZEN4.txt` | 7cf75e2cc75e86c07110eee868c72e5db56e00f62001c91ad0193f57a15a3558 |
| `orlog/court/certificates/frozen/sincos32z-FROZEN4.txt` | a55d1c08a6929a0e4ce46a05c83537be48901b0d5adadd0b05bdcf1da4531172 |
| `orlog/court/certificates/make_registry.py` | 36dce9ff3dfda008d1d9ebcf1dd519a844c0bedde2c7a34a931360d2bdf608d3 |

## Drift classification (the re-pin of `orlog/` to e72060e) (2026-12-06)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to
e72060e changes or adds is a RE-PIN row: before is the file here before the re-pin (`absent` for an added file),
after its blob at e72060e. `orlog/` has no other row: no other file of it differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/AGENTS.md` | f6f2e392f37bf93660cb345597a701c4c879956f1e0957c571b2d677241742d4 | 09ccc4ffd04cb374887c857b89f7a1d9532755a45a252e4af60c6abcf9421ef5 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/DOCTRINE.md` | c6f629e60bb9fd00dd77896a2e857573667992cc502983841bbb121a9b5c55b3 | 9dc44ec5921d313f79c25628ef222f62bd8a538d2a249957faebdf2078a04210 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/REGISTRY.json` | absent | 36f9ce65fc647caf63f4e6434903f3e2282015b36e9fc3686d1b2123f6ebea51 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/bits32-FROZEN4.txt` | absent | 820e15169d17c2395d9abce4ad687e4e4eb17208bbb0ce2abb77650771d0ca06 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/ceil32-FROZEN4.txt` | absent | 468d29c862d8e14338fb1434f24cc839e1c8a003a9ebb09ca60c5b6c9ce5ad23 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/compose-FROZEN4.txt` | absent | 7c907088bdf36179ab7cc8a523ca2659781f1a5670ce4d153193da00d0b7aef8 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/cos32-FROZEN4.txt` | absent | c4f9cec1eb5ac2d49b9a9a7514e66f330f09c89df517a5ee40cb760d3c35cf8d | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/dxsqrt32-FROZEN4.txt` | absent | 197e668823d112c61acbf5fcf2bb6e9b6ce59bb86f76abc9b8a8b63ca73c3409 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/exp32-FROZEN4.txt` | absent | 68481fb907358ff7d76ab974246b42ed4a1eb1c7ebbe31abe309c97c03273fb8 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/exp32a-FROZEN4.txt` | absent | 08c9c09cd28ffcea6cac962e759c3d056fc87e3cbb7b14e64729c20cc95ed2b4 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/exp32r-FROZEN4.txt` | absent | c7052646819b4e690ff7c85648f188643442e5701bedfd8fcbfd9151a1ad9b4a | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/f32-FROZEN4.txt` | absent | 53880a185dd4b23539f38a446d94f16dcb1f1cf1f69a061c78ec32c1f23ca002 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/fclink-FROZEN4.txt` | absent | 96ac2c42d44ef185ac8b70ab12da628268ab1471907ac4a5df5a97d3305b0dfa | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/floor32-FROZEN4.txt` | absent | 62db0a2ec778fb51c5e274b6df8784ad18b67940c33b273174f6df59e69a4998 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/ieee64-FROZEN4.txt` | absent | 42e3891e153bafae200b7e3b48c2573fbc4406d58fa941bd0bf1f672f51ddb42 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/log32-FROZEN4.txt` | absent | ff05c06d41e2f96a5651d40095b5c1d27d36d44ce72220c889dbd167f59a0749 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/order32-FROZEN4.txt` | absent | 0ea74cf1267a35e0d988c2c1efb8be5f5457c24d3f189de0ca1f75bc37133484 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/p32-FROZEN4.txt` | absent | 9adba8eecba84425d258869e9a644622281644a1adcf4ebc40b147390ac7ee45 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/p32r-FROZEN4.txt` | absent | 2fc8014ccb21d40bb0c9215cbeff931c45f4fc1831528eb6c52e9a07ee84cb5e | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/rti32-FROZEN4.txt` | absent | 1f0c20067174f98ce74c4c9d7e3377ee204b9c5618e3d790a1d891175a41885f | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/sin32-FROZEN4.txt` | absent | f221512da6f70c5a96d608a7b9ba5d2aa901df7bfaeb7e01ea7a1c2bf29a6ff0 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/sincos32-FROZEN4.txt` | absent | 02c8e687a910dfe56bcf4220f56959c7901cf1fd3e28137410aeb0255cb41a16 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/sincos32i-FROZEN4.txt` | absent | 1477b814c8295c55a11cbae2f332f9b9cde364853dcf5f7d132253fe4b95e2d4 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/sincos32n-FROZEN4.txt` | absent | 7cf75e2cc75e86c07110eee868c72e5db56e00f62001c91ad0193f57a15a3558 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/frozen/sincos32z-FROZEN4.txt` | absent | a55d1c08a6929a0e4ce46a05c83537be48901b0d5adadd0b05bdcf1da4531172 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/court/certificates/make_registry.py` | absent | 36dce9ff3dfda008d1d9ebcf1dd519a844c0bedde2c7a34a931360d2bdf608d3 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/orl.py` | dc6c63a41b0a525a2f04192f9628365b6d10148312190cfa10622dc0756293ef | 767b25b0708cfc363e9918b9a74922c34d6a4f0b0985c7060008830b5f31fd64 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/src/orlog/court.py` | bd852315eca2e6833ac14333232699fdfea773a9850ac588bde46b06f9503670 | 0e8aba24b00a957d00f3dcb16db2b5bcf3fa84bb3a4a79c833b2fd2cc86ee508 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |
| `orlog/tests/selftest.py` | c763a8b06fb6c37b1403c54bc275368905fb2b0cd1b956d818fb0e4c8a0d3bb5 | 2a81a8ec7aec2db01dcb6b28f1d9f6125e1cdbebc8094c979f09627fafaf1711 | RE-PIN e72060ee1cbf2fd0c04f7da1e6ca5891bde3dd2a |

## The boundary map's row B100 names the present pin (2026-12-06)

`BOUNDARIES.md` row B100 named the pin b4175ee for `orlog/`; the re-pin above moves it to e72060e. The row's claim
now names the pin that the last re-pin note for `orlog/` in `PROVENANCE.md` names. No other row changes, and the
row's measurement of 2026-11-22 stays as it is: it already says which pin it measured. `BOUNDARIES.md` is a CI
judge file, so the judge's digest moves with it. The table lists the file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 2aabf7ef7263be8e21bf33a62f8cc1baaf156f785235fda15c69737c34937790 | 3732fa6d82c71de58fd982546f1455407b88038819de633095b59e3e6b8004c1 |

## Two documents stop naming the GPU's model (2026-12-07)

`docs/GUARANTEES-LEDGER.md` (its row on the square-root kernels K1b and K2b on a Direct3D 12 GPU and on WARP) and
`docs/engineering/DXSQRT32.md` (its paragraph on every input on one GPU and on WARP) named the model of the one GPU
that the exhaustive runs of 2026-11-18 (UTC) used. The tree names no host's hardware, so both now say the runs were on
one GPU whose model this repository does not name. The measurement, its grade and its scope (one host, one driver, one
DXC release) do not change, and the earlier commits keep the old text. Neither file is a CI judge file, and no row of
`BOUNDARIES.md` changes. The table lists each file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `docs/GUARANTEES-LEDGER.md` | 0cfd3ccaeed5cef6fe01ef568240d19ec629f1be5ab4531396e00a603e464b80 | af71e687002adaa90e8ba5d7d734f2247f5a676992407f5810035ae4cffb5258 |
| `docs/engineering/DXSQRT32.md` | 39e25d6897b898fe642c71881acdc3e3e3f29e2ab21da05e3a80afb1818e25be | c498d172415d4aec98c7beea5a47f6e533354da23dbf4a8c8f22ac6c91411cc6 |

## The sincos32c landing: an integer turns kernel correctly rounded if a finite check holds, `sincos32c` (2026-12-07)

The landing's files as they stand against commit 3611ff3 (main's head when the work was cut). Under the owner's rulings
CR-L4 (a), CR-L6 (a), SR-1 (a), V2-1 (a), LG-1 (c), LG-3 (a) and SC-1 (a) to SC-4 (d) (adopted by his
representation) it adds the folder `kernel/coq/sincos32c`: the four statement files `SINCOS32_CR_Statement.v`,
`CRQ_NoWrap_Statement.v`, `CRQL_Limb_Statement.v` and `CRQ_Value_Statement.v` with the three files the first names by
sha256 (`CRQ_Consts.v`, `CRQ_Kernel.v`, `CRQ_Clear.v`) and the guards of the second (`CRQ_Guard.v`), and
`FROZEN.txt`, holding the owner's sha256 of those eight; the proofs; the identity check of the four statements; the
gate's description with ten plants, written with it by `plants/make_plants.py`; `mk_consts.py`, which prints
`CRQ_Consts.v`, `crql_consts.inc` and `crql.h` (the last only when its sha256 is the one pinned); the limb build
`crql.h`, version 3, and its constants file, with a dated note beside them, `NOTE-crql-2026-12-07.md`; and the freeze
list `FROZEN4.txt`. It adds the folder `kernel/longgate/sincos32c`: the generator of the 161 slice files, the list of
their sha256, the three files of the slices' folder written by hand, the compile list, the runner, the tree builder
`make_tree.py` and a README with the record of the long gate's run. The statements land as candidates: proved, and
not yet read by the owner as approved. The landing also adds the conclusion `docs/engineering/SINCOS32C.md`; a row in
THEOREMS.md's proved table, a paragraph on the anchored gate run, a paragraph on its counted rows and a sentence on
why it has no Successors row; the `sincos32c` row of `kernel/coq/ANCHORS.md`; the boundary map's rows B119 to B123,
three entries of its list of the files it covers and the status words of its rows B004; two rows of the ledger, the
row of the gate run and a date in its introduction; the counts and status words of README.md and the statements' row
in its table, and the counts and the kernel's description of AGENTS.md; the counts and status words of the paper and `kernel/notes/LIMITATIONS.md`,
which also name `sincos32c` in their sentences on the owner's hashes and anchors, the gate runs, the harness and the
plants' labels, and a sentence of the paper on G2's scope and one of LIMITATIONS.md on the C text; and two
prediction files of the CI tests, each with its name in its test's lists: `PREDICTIONS-check_gate_log-repo-9.txt`
(the honest cases of sincos32c) and `PREDICTIONS-inventory-18.txt` (twelve cases of the inventory's test predicted
again with sincos32c's row beside sqrt32cr's, superseding -17's lines; generated from -17 by a script that adds
those lines). The console of the anchored run of the folder gate is under
`kernel/records/sincos32c/` and listed in `kernel/records/INDEX.md`. No other folder and no freeze list of another
folder changes. The first table lists each changed file with its sha256 before (at that commit) and after; the
second, each added file. This file and PROVENANCE.md are the manifests check's own and have no rows.

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | 93b3e6edd742a7d06aeb91458c2ef25960fc7f189a36bfcc955e18e5bfcdec2c | b6b8712f7546ede264b41f69f9d75bc2efb2f1facda17e396847ec3c053d97f5 |
| `BOUNDARIES.md` | 3732fa6d82c71de58fd982546f1455407b88038819de633095b59e3e6b8004c1 | 89a06502d15f559173fcbb1f024ebf45ed0af74c29095c3da86317760c03ec19 |
| `README.md` | e294727e6ad1f517e9f371f5543a6164cb890a922c81e7367ce6bf21be06d086 | 18974697beddc25379b0a663e1b33ea6dbd9350c3636981cecd26d75cf64560f |
| `THEOREMS.md` | bdb82e71998bcb720e17bf1a81c0be4d08d6901b1a57c2261777e1e694f4c01e | f141b3526696d75bd93461e468f0da1d0715f42ea5074e55fa70f45d8700794b |
| `docs/GUARANTEES-LEDGER.md` | 0cfd3ccaeed5cef6fe01ef568240d19ec629f1be5ab4531396e00a603e464b80 | 668b9474cd7b4f5bad41df1c0c140dff7a9813b9287d24d1ac8533bf9286df72 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 2583d68c318459b4b6ec26ff0908a48bc1402a20e916f7f7125f08f1acf504e2 | 9a73f7dbb9f75b09788ce0a02fea73f1db17531f012d2a1b53f604f467130c7b |
| `kernel/coq/ANCHORS.md` | 5f8506593a8f6cb781640b3f81f92a5807077c3f30668b46be7b31bdcdc16e80 | 846c6e3503fadd26ae0090963597ad3f4c3f44491843c092ccd6894ef5b0933e |
| `kernel/notes/LIMITATIONS.md` | 81608846583cf4ece4b6a103bf7912861f6cfb97ca9388673cfb5adcbd1c1ab0 | 8aa0a9d81fc781bf6977052e5e9d0f09c0ffb7fd6a114e35fdd93ebc2bd00afa |
| `kernel/records/INDEX.md` | 358548ba990c3c2e4d759e337b39bd25baba009c22f4d16c863dd26d9526aff1 | 82953e0fab9b47ac3cf11e46c7440aee5940b851a065c3f4fb52816e615a6d3a |
| `tools/ci/tests/test_check_gate_log.py` | cf8b279262014ff26417a980d4f2585845ce46069ae2e442c73f2c474394d118 | 9969a6418451da814bd9339885c8400f5b863dec079a9eb3ad46c739ccf5a9ba |
| `tools/ci/tests/test_inventory.py` | 2638314a39794a00297856673ac206887bc10eaf49187c33a5d8e63449bfbe9c | 6b443cdbc4aaa361183ac2dd61da58346c7eee797eb10af60eef643a38755d9c |

| File | sha256 |
|---|---|
| `docs/engineering/SINCOS32C.md` | 1234d1f14e404eced3c13acbb241fdab9e6d5b5e2361b42cdadbd4c8bf12d2df |
| `kernel/coq/sincos32c/CRQL_Limb.v` | 0d08d48ac47ec445a543292a754a7c59fd9a5ae894050a76d62fdc002825d6d4 |
| `kernel/coq/sincos32c/CRQL_Limb_Statement.v` | f544e13f1f51c4d321617d4ad64db81465dea01c782fbf53d7b1dd0b8510fe2d |
| `kernel/coq/sincos32c/CRQL_Ops.v` | 4272193293d31e87e8a844a7bd54e699c2ba843454f7f7b6b72d74cf9e241cac |
| `kernel/coq/sincos32c/CRQL_Unfold.v` | e6373f47d15571db734ac128b7ebeaa2eac09d80022f47284b7906bfa176e775 |
| `kernel/coq/sincos32c/CRQL_Words.v` | 60359b42ad45d93251a6fdc61da4511ec95766d96f364c18dc7e58aca5e33854 |
| `kernel/coq/sincos32c/CRQ_Clear.v` | 11b0050517d1fdc839c9057ba8c275284e606e9be22ce17e55f2bec1483d57fd |
| `kernel/coq/sincos32c/CRQ_Consts.v` | 3144f95ebfac66d557981de721e2c79c9b7f6bd95e5042e7c662ce2eb54d9842 |
| `kernel/coq/sincos32c/CRQ_Fold.v` | 5e61e169655e963877ca2dd73ce4bd87a0ab584dbacdf7d063353f9b4bb4ced5 |
| `kernel/coq/sincos32c/CRQ_FoldInt.v` | 0e03c30cc168d5fe28bcbc2dc814d10e81e5f02f819b2803bc08406919f0ac5c |
| `kernel/coq/sincos32c/CRQ_Format.v` | ed8c8cf644e854ca06f4ed80d9bda6a11922b7f1a36dbb62a933810b09d5d970 |
| `kernel/coq/sincos32c/CRQ_Guard.v` | 272186c7c3b278ead2c2f82fc92f51d62dbf92b2e5fbfcfc9f262a7a808414fc |
| `kernel/coq/sincos32c/CRQ_Horner.v` | ffac0037b04db66719a125ddc38020a05b1fbab4749b40b32460d4354e40a20d |
| `kernel/coq/sincos32c/CRQ_KErr.v` | 25ed9c287563fcd11150278f6dcad2908634ec65e58a08787cf90087a04f470e |
| `kernel/coq/sincos32c/CRQ_Kernel.v` | fc95f005faae6da25c988b7b5261950aa72d2a72319dded3baee24d72630cce4 |
| `kernel/coq/sincos32c/CRQ_Main.v` | b79906be81359b7f5a9d1718ed9530e7112dd6d6019d3c8a536e6737ac418030 |
| `kernel/coq/sincos32c/CRQ_NoWrap.v` | 4593ec51fafe3f532e2462d2fad274ec20910e73aaef6d7036cfd662ce7b613d |
| `kernel/coq/sincos32c/CRQ_NoWrap_Statement.v` | 39b76cc868a986056224be7970065c2ec7bd95020ceaec14c937032b9ea125a6 |
| `kernel/coq/sincos32c/CRQ_Pi.v` | 4f2464076e4007163a5d601c291ee3e1003fa3dca84fdb2a259a24f5f80b51d6 |
| `kernel/coq/sincos32c/CRQ_Round.v` | 1589e796ddf1e079108373df8cf6709d531c05d415e0e03a0f6c3fefa89dc10e |
| `kernel/coq/sincos32c/CRQ_Series.v` | 5b79c9bbb3d73e65fb93f2b3981a12591bc3cdf8f18d83422599ea478912b12c |
| `kernel/coq/sincos32c/CRQ_Transfer.v` | 9f1c046ebe6dc9c7738cfc5695c84db59b7a217b3d4b3465cce80ce6c8526bfe |
| `kernel/coq/sincos32c/CRQ_Unfold.v` | 1db57906eca5aefed48fbebaeee4d1d6ee42f1f067a3e7057feebf9935445f63 |
| `kernel/coq/sincos32c/CRQ_Value.v` | 855b261c902775a2fd28aa83207fcb3fb56f826f0795c6c7b52a496ce98781ce |
| `kernel/coq/sincos32c/CRQ_Value_Statement.v` | 5afda6fdeeee6f278d94c88cd179915c36907407ac5c66acfd9bc5818d0db377 |
| `kernel/coq/sincos32c/Closed.v` | e87c70eee11e7b6af9a8a995b20664d543ab370394f55f859e7e098811de0996 |
| `kernel/coq/sincos32c/FROZEN.txt` | 35303a71dbcd0d4359e455dac261c9ae0dd7a2552fb3b9668740951a607f343c |
| `kernel/coq/sincos32c/FROZEN4.txt` | 8897cd9c061a729cbfe9ef81841857efcb602e93407a1a98538c40fd11743193 |
| `kernel/coq/sincos32c/Identity.v` | 46a0f900823f829511df31b836a7462f429a77d00752b23e248e01641037d246 |
| `kernel/coq/sincos32c/NOTE-crql-2026-12-07.md` | 459801f5100019b414f0d200b712a3df0b08d58d8adec0f4e704cd3956d9c5a2 |
| `kernel/coq/sincos32c/SINCOS32_CR_Statement.v` | 42f909c6a2c510fcfa833e44afb1ba4fc4581c7e2750b2e7413c857e4e783bd5 |
| `kernel/coq/sincos32c/crql.h` | dc805105590eb7103e87863161bbebbd1ce5b1a61853d7cfe40ae40c88971281 |
| `kernel/coq/sincos32c/crql_consts.inc` | dc3c12affd479613f44ffa9975fbf74e94b40455584642cb1771ac6a741cc0bf |
| `kernel/coq/sincos32c/gate.json` | 21a09180836ddba2b47f61da63332cb3c2e439b3678119c865daadec87ca417e |
| `kernel/coq/sincos32c/mk_consts.py` | 5e00fe94edf73d7f0a1eae33e87bc4d6bb57da624b91cf5499c486f3e9302970 |
| `kernel/coq/sincos32c/plants/CRQL_Limb_Statement_sub_borrow.v` | 32f8b319ac781da2bd36f2549c73af5a28d701a0cf4cc4ff3bb78b68373cf3ad |
| `kernel/coq/sincos32c/plants/CRQ_Clear_prem_margin.v` | 5b7bc4d0bd5b6b0da00a9c6c2d7590242aa77f3d302ffe53bde42d2e276366ae |
| `kernel/coq/sincos32c/plants/CRQ_NoWrap_Statement_nowrap_domain.v` | cc38b463b6813c619663ebc7557a3cffbed20abb64820cf65db02e50aa55bbb6 |
| `kernel/coq/sincos32c/plants/CRQ_Unfold_admitted_step.v` | f5a9dc02abd8e192c589df4539931d13e0ce22435de2f1cfdf0e729f02604dd9 |
| `kernel/coq/sincos32c/plants/CRQ_Unfold_axiom_step.v` | dd8bf1e27158ca71dbb4c1bbe7de20a7129321c664a8af93a366126fbdf638e7 |
| `kernel/coq/sincos32c/plants/CRQ_Value_Statement_tie_negated.v` | 9170f85db5e409223d3446df624b9867b9c01823c17b4251a16a01d42a3d12cc |
| `kernel/coq/sincos32c/plants/Closed_guard.v` | b798c8a6d5022faf375ce2674baac7665fe1d37840bd38c8de7717cc8a07fd7d |
| `kernel/coq/sincos32c/plants/Closed_other_statement.v` | 8efaa82ccd5cd4c7073f3ce97e0b246be2b8ddf7611e10ff011ccd7a05182530 |
| `kernel/coq/sincos32c/plants/SINCOS32_CR_Statement_concl_subnormal_exp.v` | bfad1c253d78aaa7ca49c5520f29e3f6928a82e6cbb1870e685aadb5bcff25d6 |
| `kernel/coq/sincos32c/plants/SINCOS32_CR_Statement_prem_nonfinite.v` | fcaebff7d3df317a667270bdcf7d57ad398ed282ff76000cdfc340a5372896b1 |
| `kernel/coq/sincos32c/plants/make_plants.py` | 354468985dc850a713ce350d5b3ca4e45ca1c4825069e34c8facf55397bde5fb |
| `kernel/longgate/sincos32c/CRQ_Check.v` | 9484309a2e64976693fc2217114185acdd49c6bb600f7f90894be794f0f68add |
| `kernel/longgate/sincos32c/CRQ_NDefs.v` | 28ff8bdac75089244eaa535d28664131a746b92e21cc8f2d4d1e6764cb859515 |
| `kernel/longgate/sincos32c/CRQ_Narrow.v` | fb184111baee6b29815f955bb87a36c05690834b0236d1995823c7303163f0e2 |
| `kernel/longgate/sincos32c/FILES.txt` | 4b31a0f3c29faa5b2c456e0217c13dbea1c1a28b1996ce8ab91339ac77bb12a3 |
| `kernel/longgate/sincos32c/README.md` | 8eda24a1f16d89285b5a32dfa210bdf11703bfc5a773acf17e89c75d0f59535e |
| `kernel/longgate/sincos32c/SLICES-SHA256.txt` | 951b6111807ef43d0fd6c3a3c0f19d31d619fd736c537ff930cfd70c2b0b9541 |
| `kernel/longgate/sincos32c/lg_in.sh` | 74dcbfc09bd728f3cb025b0d1488992c3995d41cb6274fcdab8f2e47bbec065c |
| `kernel/longgate/sincos32c/make_tree.py` | bb2e42efbfe1bc7ee210f97890e856856ab0f4feaed85e595a9610caa9832266 |
| `kernel/longgate/sincos32c/mk_slices.py` | 886a291b5f2e6d27b2087f3320de952a971b8c1ce014f83f00e32c6885b3b94a |
| `kernel/records/sincos32c/gate1-console.txt` | a054b84f04ae7905adaaa5429ddc7135c05aaf33cc196f804b03cf398f204c12 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-9.txt` | dad2ed8d03363fe4b0bcbd545a8886548b8211c3966c296d43c2c3beab5e9804 |
| `tools/ci/tests/PREDICTIONS-inventory-18.txt` | 7012fb4d74f2d7e2eb8f4264d50cdd146cbfaa8d456cc932bfe8e5732390deae |

## Three guard-checker bugs of 2026-10-26 named (2026-12-07)

Three guard-checker bugs were published after the reading of Coq's list of critical bugs that
`docs/paper/SYSTEM-GUARANTEES.md` section 5.5 reports: CVE-2026-72703, CVE-2026-72704 and CVE-2026-72705. The paper's
section 5.5 gets a paragraph naming
them, what their advisories report (Coq 8.20.1 in range of all three; the first and third fixed in Rocq 9.2.0, the
second in no release) and why the tier's own files cannot reach them (no recursive definition outside the plants, by a
text search of 2026-12-07, and the source rows' refusal on every run); `kernel/notes/LIMITATIONS.md` gets the same in
one sentence; and row B001 of `BOUNDARIES.md` lists them among what stays open. `BOUNDARIES.md` is a CI judge file, so
the judge's digest moves with it. The table lists each file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 89a06502d15f559173fcbb1f024ebf45ed0af74c29095c3da86317760c03ec19 | e9e7b08c04a2c01efe3d60284b5e1c94c4b29a1e9ae8662953176c1c8ba4c1a7 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 9a73f7dbb9f75b09788ce0a02fea73f1db17531f012d2a1b53f604f467130c7b | 7051b9d1ba7e30da52f314e1acc8f8ac63c6167ab8f7195892d749711eee2721 |
| `kernel/notes/LIMITATIONS.md` | 8aa0a9d81fc781bf6977052e5e9d0f09c0ffb7fd6a114e35fdd93ebc2bd00afa | 89f091cac828e7bc818a806e51e8fc9220b99653d096d6e9e372ccd4c8f3abbc |

## The strict series held: the long gate re-checked without the virtual machine (2026-12-09)

The strict series of ruling LG-1 (c), named a1-strict-1, ran coqchk without Coq's virtual machine over every compiled
file of the long gate of `kernel/longgate/sincos32c/` (its three proof files and its 160 slices among 180 modules),
from 2026-12-07 to 2026-12-09 UTC, and held: "STRICT-SERIES PASS 5 of 5". Its verdict is added to
`kernel/records/sincos32c/` and listed in `kernel/records/INDEX.md`; the four places that waited for it are filled:
row B120 of `BOUNDARIES.md` (now graded MEASURED), `docs/engineering/SINCOS32C.md`, row G1 of
`docs/GUARANTEES-LEDGER.md` (ruling LG-3 (a) let it say so only once every landed file had held) and section 5.5 of
`docs/paper/SYSTEM-GUARANTEES.md`. `BOUNDARIES.md` is a CI judge file, so the judge's digest moves with it. The table
lists each file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | e9e7b08c04a2c01efe3d60284b5e1c94c4b29a1e9ae8662953176c1c8ba4c1a7 | 25b9fab1fc5ba60fedea6010b02ee0c981028194aff01116398dfadff5c2c3bc |
| `docs/GUARANTEES-LEDGER.md` | 668b9474cd7b4f5bad41df1c0c140dff7a9813b9287d24d1ac8533bf9286df72 | f74f7d3112691dc05b4c4db7e12d0fbeedf9130863acf58f4a64d5edf558593a |
| `docs/engineering/SINCOS32C.md` | 1234d1f14e404eced3c13acbb241fdab9e6d5b5e2361b42cdadbd4c8bf12d2df | 9a9cef46d9b4bc0193661c761d7a285fd5808099c02661ecd01ff1409b021fa8 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 7051b9d1ba7e30da52f314e1acc8f8ac63c6167ab8f7195892d749711eee2721 | 0114a1d7db7e4c86c733c77df7c19f5ec63a5ab046c9a41dd14a85344dc92208 |
| `kernel/records/INDEX.md` | 82953e0fab9b47ac3cf11e46c7440aee5940b851a065c3f4fb52816e615a6d3a | 1e643009935b0ca2c075071a6a6ecfd56b532462655d34780ca51e3a5bd4f5c2 |
| `kernel/records/sincos32c/a1-strict-1-VERDICT.txt` | added | 9a1db93d3c2f1030fce06a9b61962fe25ff68fa2ca287febf6d7c033f9950717 |

## Re-pin: `orlog/` follows Ørlǫg's commit d1cf4aa, the merge of its pull request #17 (2026-12-09)

`orlog/` is now pinned at Ørlǫg's commit d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 (tree
91455337f602369b0324b9374e6cd1ff3610dda8), the merge into Ørlǫg's main of its pull request #17 (DH-6): the court's grounding
base gains R10, which reads each claim's backward slice, and a premise may name a definition. The commit's first
parent is the previous pin e72060e, as the dated note in `PROVENANCE.md` says, and `orlog/` is now its tree, byte
for byte. It changes 8 files and adds 5; it removes none, and every file has mode 100644. The manifests are not
rewritten. The first table lists each changed file with its sha256 before (here, equal to e72060e's) and after
(at d1cf4aa); the second, each added file.

| File | sha256 before | sha256 after |
|---|---|---|
| `orlog/AGENTS.md` | 09ccc4ffd04cb374887c857b89f7a1d9532755a45a252e4af60c6abcf9421ef5 | 3ff4716a6a928c5888aee403e9666d594bb163bdb09ea9950067ae6b1f427622 |
| `orlog/DOCTRINE.md` | 9dc44ec5921d313f79c25628ef222f62bd8a538d2a249957faebdf2078a04210 | c183d309180c3c20a4020a5a09b8e347dd1adc0e1bd7f0c4a54265940e84227b |
| `orlog/SPEC.md` | 98348be8473827d39bc73adc80e10d7beb5096c5573d3494e199e124e9827f32 | 3cd50c552032a9da9cf7f173fa0ede8069d2e288db690ec7197c7d1b805a86f1 |
| `orlog/orl.py` | 767b25b0708cfc363e9918b9a74922c34d6a4f0b0985c7060008830b5f31fd64 | b28718e8bb746a622f2c14146f73b9b6a153e9044df36f3728a8eb9b6510368a |
| `orlog/src/orlog/court.py` | 0e8aba24b00a957d00f3dcb16db2b5bcf3fa84bb3a4a79c833b2fd2cc86ee508 | 44a9b81e25d6a24155c0bcb081fcc3d851704a66569b4ed38fc695e36b3b3455 |
| `orlog/src/orlog/sema.py` | 6ef212630b480d8fdaa9113e6b640a4043f30821f9f053eeb897d5d5f183f763 | 4f080aa7db3bb2558c83891cc7565fb1634e69ef108891c73b4e9d9ccbbfe060 |
| `orlog/tests/court_monotone.py` | e3a1635ce7d849e648aca13aeb821a2ba1bf44356d8d157c9a1f0941f68683de | 942e6027a30bffba61da3e1a9080393ca50faaa5f6f546ed264f3653b0f277cc |
| `orlog/tests/selftest.py` | 2a81a8ec7aec2db01dcb6b28f1d9f6125e1cdbebc8094c979f09627fafaf1711 | bbe91b80c4457c3c5e9e928c385a603d8d51b019cbf738dfca55f0dfc65bc30d |

| File | sha256 |
|---|---|
| `orlog/evidence/court-r10.txt` | 51bc04492ca714cb9533cf35e061e1e42f75ad4f14471c1a5ced2f684ba343a2 |
| `orlog/evidence/slice-oracle.txt` | ee75b30b5f955ca65b5bdd80c9dfd806e8bc02b35b19284cd6e5af5d030dddb6 |
| `orlog/src/orlog/slice.py` | 8276e47733bcfa705c0822dc40885a3b8e0250a39e8a1dc79402410bc3159a16 |
| `orlog/tests/dh6_programs.py` | ff289783ca5fc84f39af794c7d3163035bff45369b86b9baea8964685c00767b |
| `orlog/tests/slice_oracle.py` | 81ed2fb8db13c4e59eae4015e3298862c09746a99f6226ce52eb0da5f6fcb8d7 |

## Drift classification (the re-pin of `orlog/` to d1cf4aa) (2026-12-09)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to
d1cf4aa changes or adds is a RE-PIN row: before is the file here before the re-pin (`absent` for an added file),
after its blob at d1cf4aa. `orlog/` has no other row: no other file of it differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/AGENTS.md` | 09ccc4ffd04cb374887c857b89f7a1d9532755a45a252e4af60c6abcf9421ef5 | 3ff4716a6a928c5888aee403e9666d594bb163bdb09ea9950067ae6b1f427622 | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/DOCTRINE.md` | 9dc44ec5921d313f79c25628ef222f62bd8a538d2a249957faebdf2078a04210 | c183d309180c3c20a4020a5a09b8e347dd1adc0e1bd7f0c4a54265940e84227b | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/SPEC.md` | 98348be8473827d39bc73adc80e10d7beb5096c5573d3494e199e124e9827f32 | 3cd50c552032a9da9cf7f173fa0ede8069d2e288db690ec7197c7d1b805a86f1 | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/evidence/court-r10.txt` | absent | 51bc04492ca714cb9533cf35e061e1e42f75ad4f14471c1a5ced2f684ba343a2 | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/evidence/slice-oracle.txt` | absent | ee75b30b5f955ca65b5bdd80c9dfd806e8bc02b35b19284cd6e5af5d030dddb6 | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/orl.py` | 767b25b0708cfc363e9918b9a74922c34d6a4f0b0985c7060008830b5f31fd64 | b28718e8bb746a622f2c14146f73b9b6a153e9044df36f3728a8eb9b6510368a | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/src/orlog/court.py` | 0e8aba24b00a957d00f3dcb16db2b5bcf3fa84bb3a4a79c833b2fd2cc86ee508 | 44a9b81e25d6a24155c0bcb081fcc3d851704a66569b4ed38fc695e36b3b3455 | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/src/orlog/sema.py` | 6ef212630b480d8fdaa9113e6b640a4043f30821f9f053eeb897d5d5f183f763 | 4f080aa7db3bb2558c83891cc7565fb1634e69ef108891c73b4e9d9ccbbfe060 | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/src/orlog/slice.py` | absent | 8276e47733bcfa705c0822dc40885a3b8e0250a39e8a1dc79402410bc3159a16 | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/tests/court_monotone.py` | e3a1635ce7d849e648aca13aeb821a2ba1bf44356d8d157c9a1f0941f68683de | 942e6027a30bffba61da3e1a9080393ca50faaa5f6f546ed264f3653b0f277cc | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/tests/dh6_programs.py` | absent | ff289783ca5fc84f39af794c7d3163035bff45369b86b9baea8964685c00767b | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/tests/selftest.py` | 2a81a8ec7aec2db01dcb6b28f1d9f6125e1cdbebc8094c979f09627fafaf1711 | bbe91b80c4457c3c5e9e928c385a603d8d51b019cbf738dfca55f0dfc65bc30d | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |
| `orlog/tests/slice_oracle.py` | absent | 81ed2fb8db13c4e59eae4015e3298862c09746a99f6226ce52eb0da5f6fcb8d7 | RE-PIN d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6 |

## The boundary map's row B100 names the present pin (2026-12-09)

`BOUNDARIES.md` row B100 named the pin e72060e for `orlog/`; the re-pin above moves it to d1cf4aa. The row's claim
now names the pin that the last re-pin note for `orlog/` in `PROVENANCE.md` names. No other row changes, and the
row's measurement of 2026-11-22 stays as it is: it already says which pin it measured. `BOUNDARIES.md` is a CI
judge file, so the judge's digest moves with it. The table lists the file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 25b9fab1fc5ba60fedea6010b02ee0c981028194aff01116398dfadff5c2c3bc | 1f53c88665459d26a7b3480ed72d7b02225a178ce3938a2628daf66d2ef9b411 |

## The two changes meet: main's pull request #10 merged into this landing (2026-12-09)

Pull request #10 (the section "Two documents stop naming the GPU's model" above) reached main first, as merge
commit c514505, while this landing was open on 3611ff3. Both changed `docs/GUARANTEES-LEDGER.md` and this file.
Main was merged into the landing: this file keeps both sections, #10's first; the ledger keeps the row this
landing added and takes #10's wording of the row on the square-root kernels K1b and K2b, so the ledger
names no GPU model. `docs/engineering/DXSQRT32.md` is #10's, unchanged by this landing. No CI judge file and no
row of `BOUNDARIES.md` changes in the merge. The table lists the ledger with its sha256 on each side and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `docs/GUARANTEES-LEDGER.md` (this landing) | f74f7d3112691dc05b4c4db7e12d0fbeedf9130863acf58f4a64d5edf558593a | 844bf374341566172129864ff2c2efa14e36a4f022759491f31ceb1c6d9bd8b8 |
| `docs/GUARANTEES-LEDGER.md` (#10) | af71e687002adaa90e8ba5d7d734f2247f5a676992407f5810035ae4cffb5258 | 844bf374341566172129864ff2c2efa14e36a4f022759491f31ceb1c6d9bd8b8 |

## The ray line over F_7: three folders of the noaxiom tier, and the fifth gate form (2026-12-14)

Under the owner's rulings RL-1 (b), RL-2 (c), RL-3 (a), RL-4 (a), RL-5 (a), RL-6 (b) and RL-7 (a). Added (no file
before):

- `kernel/coq/gate/gate5.py` (27f30ffd0908a1c06246b3f0308de8446739d7ee46fa0db48ee35191743af8c9),
  `kernel/coq/gate/strict_read5.py` (c4ebbccf0709e93e43d91d3e95c819c47f0e507110f2fef2a1e664bdabe1598b),
  `kernel/coq/gate/freeze5.py` (fcf42adaba2fe27b41445d16fa0e719ffee271b5011dffe6058b9726880c089d),
  `kernel/coq/gate/expected-pa-noaxiom.txt` (e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855, empty):
  the fifth form. New names it brings: the tier `noaxiom`, the freeze list `FROZEN5.txt`, the output folder `out5/`,
  the verdict word `GATE5`. The fourth form's files keep their bytes.
- `kernel/coq/rayline7/` (11 entries on its `FROZEN5.txt`), `kernel/coq/rayline7s/` (14), `kernel/coq/rayline7w/`
  (16), each with `gate.json`, `FROZEN.txt`, `FROZEN5.txt`, its statement, proof, closing file, `Identity.v` and
  plants. `rayline7s/Rayline7s.v` and `ClosedS.v` differ from pioneer1's in one import line each (the split,
  RL-3 (a)). `rayline7/Rayline7.v` (sha256
  fc1be35873cdaed4815590bdb28322dbdaae7e6280ff89131401a4a2f1d15f98) differs from pioneer1's
  (a590d63ae19b429924c7d8a5a82d32af31cfe8ec84f44080d27e7f317f5f38da) in its five recursive definitions, `cfg_of`,
  `all_rows`, `level`, `ins` and `perms`, written with the standard library's recursors `nat_rect` and
  `list_rect` (the kernel's ruling Q4: feature rows 3 and 4 refuse a recursive definition of its own), with the
  same names, types, cases and steps, and in a header paragraph saying so; nothing else. That each equals
  pioneer1's on every argument is proved by a Coq probe outside the gated folders, which compiles both files and
  proves the five equalities by induction (`five_same`, Print Assumptions "Closed under the global context"); a
  copy with one step of `ins` changed is refused by it (`kernel/records/rayline7/probe/`). (Version 1 of this
  entry said `Rayline7.v` differed in an import line: it did not; it had pioneer1's bytes.)
- `kernel/records/rayline7/`: the law, its writer and model, the sweep's source, the 120-word list
  (4af8dc095d8320396842a2f171d218f1c61b2eea4c15c13be96b4da0fc997dee), WordCheck.v, and the consoles.
- `docs/engineering/RAYLINE7.md`.

Changed (sha256 before and after to be filled by the landing): `THEOREMS.md`, `BOUNDARIES.md`,
`kernel/notes/LIMITATIONS.md`, `kernel/coq/ANCHORS.md`, and whichever CI judge files the landing changes for the fifth
form (`CI-PREDICTIONS.md`). Each moves the CI judge's digest; the landing restatement names the digest the judge
prints. Among the CI judge files: `tools/ci/inventory.py` and `tools/ci/drift.py` skip `out5/` as they skip `out4/`
(review Q3).

Under the owner's rulings LQ-7 (a) and LQ-8 (a):

- `.gitattributes` gains `kernel/records/rayline7/consoles/** -text` and `kernel/records/rayline7/probe/** -text`,
  beside the kernel's existing rule that keeps evidence byte for byte. Eight of those files were captured with CR LF
  line ends (`consoles/s12-features-run1.txt`, `consoles/s12-g5-run1.txt`, `consoles/s12-pilot-run1.txt`,
  `consoles/s8-law-console-run3.txt`, `consoles/s8-law-run3-law-plant-z3-run.txt`,
  `consoles/s8-law-run3-law-run.txt`, `consoles/sweep-full-run1.txt` and `probe/s12-probe-run3.txt`); they land byte
  for byte as captured, so the sha256 that `kernel/records/rayline7/README.md` gives each one holds on every
  checkout.
- `.gitignore` ignores `kernel/coq/*/out5/` beside `kernel/coq/*/out4/`, and `tools/check_manifests.py` and
  `tools/assemble.py` skip `out5` beside `out4`, as `tools/ci/inventory.py` and `tools/ci/drift.py` do. The fifth
  gate form writes its outputs to `out5/`; none of the four reads them as part of the tree.

| File | sha256 before | sha256 after |
|---|---|---|
| `.gitattributes` | dc16c8260c1f18fdb4b60ec9b7db44caaa75d15bf1c939165f88cc7d10200f0e | 6371a6f888629ccee2d18061006b1fd6174d547816e871b2090c3afc2030b0e9 |
| `.github/workflows/integrity.yml` | 5c6c61ae7c671fbbd22b7ed901ea2def8ff5308c4e1303b62e897bc0fdd26241 | 1d3a174c013c8f2eab84cce100bc418bbd8a6cd679b738bda598f85603c3f1aa |
| `.github/workflows/mathkernel-linux.yml` | d174b12215918ac85847de963c91c92494c56d2b8b1a40528789af3f192ca60a | f83d0dc321c3a89757fd6f0d0bc315ecd7638e5441a57f8c9ed36fc9186fabc4 |
| `.gitignore` | 8e05959cc8a9fa7aba9cd8fd16d9db0da13d83911b0cb539fb366ebd19055971 | 8d17e42e702398b07a2089e3da7dabebd65782903e16806985f24c6fb4254e32 |
| `BOUNDARIES.md` | 1f53c88665459d26a7b3480ed72d7b02225a178ce3938a2628daf66d2ef9b411 | 40675218b6410e08207eee5bf790b9a73c1a7f3394e1b39842b59a0c65d74fb7 |
| `THEOREMS.md` | f141b3526696d75bd93461e468f0da1d0715f42ea5074e55fa70f45d8700794b | e5acccc69e9398cd12082993cc4738a94984fae2447391cd4f183be467e8179c |
| `kernel/coq/ANCHORS.md` | 846c6e3503fadd26ae0090963597ad3f4c3f44491843c092ccd6894ef5b0933e | 0daa1e5816dc9a23fab7489c92710df3b40745b91f6ab16fd2b456ca084b9551 |
| `kernel/notes/LIMITATIONS.md` | 89f091cac828e7bc818a806e51e8fc9220b99653d096d6e9e372ccd4c8f3abbc | 6a9c94c62b6a5061881d4e7ce769ebda22a421e069f5256d9905ef4d0c72ee71 |
| `tools/assemble.py` | 7df7ec73c836f1c2735910fab5dc5bf531d770b109d0bc612854e312f62125ab | baf893704bcdd14b89b3f47eb0d6882b0ebcec2df411cd02c552fb470dc5c727 |
| `tools/check_manifests.py` | 99055e86cfcfb0dad86e537292285b2e10bf9334e4e866b3c85338d3b29e1fce | eec017fd3ef7e103b50b582735bf8f99db75bda46200a5bff6de47b6e49f8c77 |
| `tools/ci/check_gate_log.py` | 46addafc1bc7d21271ce02f65e4055d1818a7a3d397b927fa571d08007081c33 | 410542e51c8d296c5b804ce84688cebb8d1146ecc4342ac2e1c087153d0281f8 |
| `tools/ci/drift.py` | c6d213002836f497d68a6880a6eb9ba3e55845f273f7cdd549eaf99f90c3c016 | 730eddcd21f011f888cf81489d57790611fb78eee70b847de9983d0dff506ce8 |
| `tools/ci/inventory.py` | 9f7bff61a71bc9cd0a5bf196a69822ca5bb27653a1c9f559b975aaf7a0e9d69e | 67e301d4deff492086531822e839f7accfd955f95769a065264eba867dc55db0 |
| `tools/ci/read_audit.py` | 219a41cef2642b63ff8d000aca3b27d29f102ebe578a66033bfc62dc070a556a | ac1747cc03c28251f44dad31b5fc901617d128f82e9c7d46786359635951ff02 |
| `tools/ci/run_record.py` | 60b6d7d724bd4c40b7fdc842b69828f9e26a111df8ef3a9339ef01ddb923d908 | e65a0844da1ad01cb96b037a63d4fe3fa173f21ab4ac9494c5daa47ea57a94c3 |
| `tools/ci/tests/test_check_gate_log.py` | 9969a6418451da814bd9339885c8400f5b863dec079a9eb3ad46c739ccf5a9ba | 1a010ec8d699171bda0f872ccbbbdc301dc5e74ef1d26a64b56f336763ade7ad |
| `tools/ci/tests/test_inventory.py` | 6b443cdbc4aaa361183ac2dd61da58346c7eee797eb10af60eef643a38755d9c | 4b390bdaa95b7a348434bb59e2a2dce95aad6937f2bc769b13bc4b787ffbec9e |
| `tools/ci/tests/test_records.py` | ff65805d029086bac880f3855df6d186737ced73e4ccc577e6bad8fb67136af1 | fdf790fb34941640abca8e60cb3038dc526f83244d805f4e9879c1a26cba95d7 |
| `tools/ci/tests/test_workflow_guards.py` | c93075813320e86def992984362e976812228e1750209d31e892803dea22f38b | 67f96fe05690bed746934a1b1df11427325d6ca84ad6f6f18034bd7ba643b705 |
| `tools/ci/verify_records.py` | a21e450e1da56194c268aa3431901cfe64829578075f6ff77ab0d63aef4ee279 | c2552d9cfe6cefb202b53f6fe724caf5ac79b2001f77ec1a5dcdd16aef6a79f8 |

| File | sha256 |
|---|---|
| `docs/engineering/RAYLINE7.md` | 58b8feade6e9c1818412746a447180c6a3b7749cfde03a5ebc37279f1a112fc4 |
| `kernel/coq/gate/expected-pa-noaxiom.txt` | e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 |
| `kernel/coq/gate/freeze5.py` | fcf42adaba2fe27b41445d16fa0e719ffee271b5011dffe6058b9726880c089d |
| `kernel/coq/gate/gate5.py` | 27f30ffd0908a1c06246b3f0308de8446739d7ee46fa0db48ee35191743af8c9 |
| `kernel/coq/gate/strict_read5.py` | c4ebbccf0709e93e43d91d3e95c819c47f0e507110f2fef2a1e664bdabe1598b |
| `kernel/coq/rayline7/Closed.v` | ef852d61bd8eef54f92f3859ae04ce9b68fb4f0558d0c07f179760e7e243736e |
| `kernel/coq/rayline7/FROZEN.txt` | 2bc13fadaeecdf946b51e7143f52f330a1c4be589a28df22861c2440524db72c |
| `kernel/coq/rayline7/FROZEN5.txt` | 8c5b67c6214647daf78234bad875c5a48445a1005522fa8d3344f780050d715c |
| `kernel/coq/rayline7/Identity.v` | 6d7b0a5ff2081a0c003856d1b5d0a2a450c5b1dd62eb11f4d10eeba39d98726f |
| `kernel/coq/rayline7/RAYLINE7_Statement.v` | d02ca01050118db42ed6ab7c227103f2d809b6e398b6a174603a8790e708314a |
| `kernel/coq/rayline7/Rayline7.v` | fc1be35873cdaed4815590bdb28322dbdaae7e6280ff89131401a4a2f1d15f98 |
| `kernel/coq/rayline7/gate.json` | e5dacf862fa6f1079d98bb7aac975c2970995d117b607af542080404d4d3a311 |
| `kernel/coq/rayline7/plants/RAYLINE7_Statement_eight_is_nine.v` | a3748cde95b36c2b99f474b83d687f9713b9fcdd42a3e0ce0a779be1ce088133 |
| `kernel/coq/rayline7/plants/RAYLINE7_Statement_lift_no_f4.v` | f3faf0097fbae235bb5a8b672593fcbf20cc9e2bdc19e7f6ade6b19a1f7e89bf |
| `kernel/coq/rayline7/plants/RAYLINE7_Statement_nine_is_eight.v` | 64660ab1a5358c3cc2e5a64609049a4526fd90a24985ed6cddbcb1c165330224 |
| `kernel/coq/rayline7s/ClosedS.v` | 02b52920d15ccf465a18f3d37e2cb50cd65d529c9a7bda5b3f337db1b146541c |
| `kernel/coq/rayline7s/FROZEN.txt` | edcf632d9e2cb87298cc305982b57d91ca36b132b37f523d915caa0b75605f15 |
| `kernel/coq/rayline7s/FROZEN5.txt` | 29b44ff3eea1f41d0f2683960be1e93416044edd8a49c871fa9be2714d4531bf |
| `kernel/coq/rayline7s/Identity.v` | 44c22a38a5564b727b13a9c76c51e6cc4b4811b4de9f0e5c7f6fac0f3ade0d27 |
| `kernel/coq/rayline7s/RAYLINE7S_Statement.v` | f2648a55091e26a25bdda76bc5712497c26bf4b40f967c222632f7d8eed76d90 |
| `kernel/coq/rayline7s/Rayline7s.v` | d0b74c6eb4fa644351d67179280ccd315c587beeab67847374f2d6e3d8669bc3 |
| `kernel/coq/rayline7s/gate.json` | 76fff41f07cc65ede32967508131bb80062bd65ac9cb3b7c1a4c8ecdaed81765 |
| `kernel/coq/rayline7s/plants/RAYLINE7S_Statement_exact_no_f4.v` | a8aec56483b6500d27156d4cff84f61a726f6a7ed381b1db5f54c28a09ac4c6e |
| `kernel/coq/rayline7w/Closed.v` | ab0c34bf9db6c12adc106222246a0c1c085afe7a40a4963b18984ff300701c1b |
| `kernel/coq/rayline7w/FROZEN.txt` | a018f5c283d7e86cef730a7d8ec947878712707f3e3cc1af236e8a1f60abbcde |
| `kernel/coq/rayline7w/FROZEN5.txt` | 8b3c90d77cef2f148dc3b1593d7afdd58aeb32d19021ff8680dd72ff25416858 |
| `kernel/coq/rayline7w/Identity.v` | a6c3f477021c25914b31b8a7bff867ebe7599d221627d4e349ba3900ada23b5e |
| `kernel/coq/rayline7w/RL7_CODE_Statement.v` | 5db6df1f35a8c9f509a1fb0cb9a45c0bde7b6a01ac89984f63bb45f15501cc7e |
| `kernel/coq/rayline7w/Rayline7w.v` | a6d2608c2640952c1f64ccc552b0f64c961843c199901036bce9bd74b5dc9f6c |
| `kernel/coq/rayline7w/gate.json` | dbfa3adf9d33d408eeffe21283ff1dfeb05edd99a73d01630ff502198d5ce29b |
| `kernel/coq/rayline7w/plants/RL7_CODE_Statement_code_number.v` | b318b5cc530e7eba369cfe54355b04f6137a45a8250285bc1f09b33dddf80e0c |
| `kernel/coq/rayline7w/plants/RL7_CODE_Statement_dist_nine.v` | c727cb52faf28b662bc8acedbb7f7a04ddb6a6a51a77c0e788cb51776335910d |
| `kernel/coq/rayline7w/plants/RL7_CODE_Statement_test_wide.v` | ae8baf0b3212728f45014650394634ec238c7c2d342a53b8304a4367d9657cef |
| `kernel/records/rayline7/README.md` | c0c59ab99ebd77f22d858885ba487d247fc5e52e3e29bf4722a45093d80780fb |
| `kernel/records/rayline7/consoles/s12-features-run1.txt` | 94b178400550d073805a4574c0e3982b097bc399f6c466bda15782892c180106 |
| `kernel/records/rayline7/consoles/s12-g5-run1.txt` | 85a7f69d629058ed38e691347313b3ce68a80f55922f262eaeacabb8158ee34f |
| `kernel/records/rayline7/consoles/s12-pilot-run1.txt` | a424da5b3d6e1e08b995a75c693bedf54ff457199bd08730932bfa11929d059e |
| `kernel/records/rayline7/consoles/s8-law-console-run3.txt` | 36d253fbfe32f68212df8e66a8292427ef42556d346dbbb651bc91d883d8b701 |
| `kernel/records/rayline7/consoles/s8-law-run3-law-plant-z3-run.txt` | d97b0beff0829027048aa91103eb1bb2c640c4861b717eda5775e27f367bdb26 |
| `kernel/records/rayline7/consoles/s8-law-run3-law-plant-z3.orl` | aaf5f48bc58f24c9cac05e2cf7ad47b5bc060cff1014e68ceab7e8216aaba823 |
| `kernel/records/rayline7/consoles/s8-law-run3-law-run.txt` | 1c79413c3876c5db81d356b30f192e1073951bead3430f3baf567c034dd83b0b |
| `kernel/records/rayline7/consoles/s8-law-run3-model-lines.txt` | 0252d97aaf113099140b0a1e2b1bdf366151a96b23e5ae1dd01a694e440c2eaf |
| `kernel/records/rayline7/consoles/sweep-full-run1.txt` | a35c61190c9a4e7db85af039df7ea53a3e3a0401264472c6258764bbaa0527ef |
| `kernel/records/rayline7/law/gen_law.py` | 2b5e01592a61c8eb7d1cc12255877074ee724354a9ab29ef06e18c8824b43d87 |
| `kernel/records/rayline7/law/model.py` | 441d31f4ac29e36c12a420e8236b97786f5eea42719f5f5adcbedb7875a3c337 |
| `kernel/records/rayline7/law/rayline7.orl` | edbcda4b80b5327275204e3093aa6237a30ce2fac8b7fd2c1854fc06badceabb |
| `kernel/records/rayline7/probe/Probe7.v` | d8f0383fe634605e25cacb5400ab9335e0a06000477d429b81d2786978a038f6 |
| `kernel/records/rayline7/probe/Rayline7_ins_last.v` | ff90d3798f965e1058248eaeeffb677a736ab3100314a45a45d2eff375a77df8 |
| `kernel/records/rayline7/probe/probe7b.sh` | 7f987047c2ef8556be3d18e8be54f0e88014bd06ac3e949c4868257ceaf6b857 |
| `kernel/records/rayline7/probe/s12-probe-run3.txt` | 4be3cb5692cc11deb98c597bd2591aa1c626729701508a7ef5cce9f944a03acc |
| `kernel/records/rayline7/sweep/sweep.c` | 17afa21ad0a552cb77b9fd76a6baca323c92ec7cd6d2f28c37afae1dadd6d355 |
| `kernel/records/rayline7/wordcheck/WordCheck.v` | 22ec56465450921b3fcbbd56ebb03fa1381cc0dd8e530d076414df3b1a971d05 |
| `kernel/records/rayline7/words/sweep-full-words-run1.txt` | 4af8dc095d8320396842a2f171d218f1c61b2eea4c15c13be96b4da0fc997dee |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-10.txt` | 93c87535d9fb583230f8135c4547806d64c02d139ffccebe778dcfa2eb99abd7 |
| `tools/ci/tests/PREDICTIONS-inventory-19.txt` | 65b44729133506919f11a543fb0bc4c7c50b78c8532d65ad8515b73711e8732f |

## The long gate of sincos32c on hosted runners, started by hand (2026-12-15)

Under the owner's rulings HT-1 (a) of 2026-12-14 and HL-1 (a) and HL-2 (a) of 2026-12-15. Added (no file before):

- `.github/workflows/longgate-sincos32c.yml`: started by hand (`workflow_dispatch`) and on main only. Its first job
  holds the CI judge to `MK_ANCHOR_CI`, as MathKernel on Linux's first job does, and the others need it; then one
  job per slice family (20) compiles the 19 sources and the family's 8 slices in CI's image; then one job places
  the 160 compiled slices in a fresh tree, runs `kernel/longgate/sincos32c/lg_in.sh` unchanged on it, and reads the
  verdict. It is a CI judge file, so it moves the judge's digest.
- `kernel/longgate/sincos32c/lg_part.sh`: one family's part, run inside the container.
- `kernel/longgate/sincos32c/check_split.py`: the verdict over the 21 consoles and the uploaded compiled slices,
  13 rows; its last line is `LONG GATE SPLIT HELD: 13 of 13 rows` or RED.

`kernel/longgate/` is in no CI judge group, so the two scripts do not move the digest. No other file changes but
this one. The long gate's own files (`lg_in.sh`, `make_tree.py`, `mk_slices.py`, the three hand-written sources and
the lists) keep their bytes; its `README.md` does not yet name the two scripts.

| File | sha256 |
|---|---|
| `.github/workflows/longgate-sincos32c.yml` | 2b20a29a70243828a17f8fbf834dac9810ce3dad6caa1f0c1235279cf666d6bc |
| `kernel/longgate/sincos32c/check_split.py` | 853f8439d29cb25c36f5a1b182060c0995de89311baa0699966544ce9a051a69 |
| `kernel/longgate/sincos32c/lg_part.sh` | 1d967bd2f8c914c13570e4712e5dca0e642b083ffd570edda04eaa251f9cea7e |

## Cubic classes modulo the primes up to 999: the folder cubicsign, of the noaxiom tier (2026-12-15)

Under the owner's rulings of 2026-12-15 (the NT items and their addenda). Added (no file before): the folder
`kernel/coq/cubicsign/`, gated in the fifth form (tier noaxiom).

- `CUBICSIGN_Statement.v`: T N says that for every prime p <= N with p mod 3 = 1, the cubic classes mod p are thin
  exactly when p = 7 or p = 13 (two classes A, B with no u in 1 .. p-2 having u in A and u+1 in B); that
  9 N00(p) = p - 8 + L for every L, M with 4p = L^2 + 27 M^2 and L mod 3 = 1, N00(p) counting the u with u and u+1
  both cubes (Gauss); and that such L, M exist. CUBICSIGN is T 999. The text below the file's header was frozen
  before any proof of it was written; its last sentence, which names T 999 for the identity, was added after.
  `FROZEN.txt` holds the file's sha256, written before any proof file of the folder existed.
- `CubicSign.v`: T999, by a checker run by vm_compute whose soundness is proved. The cubic classes are computed and
  checked (no place labelled twice, every place labelled), not assumed. The file holds no recursive definition: the
  table is a function from places to labels, wrapped once per place set, and ranges, the fill, trial division and
  the hint are folds and searches of the standard library's lists; it loads no library beyond the statement's and
  Lia.
- `Closed.v` (the closing theorem `cubicsign_holds`) and `Identity.v`: Print Assumptions of the identity is exactly
  "Closed under the global context".
- `gate.json`, `FROZEN5.txt` and three plants: the statement with 13 left out of the thin primes, and with
  p - 7 + L, each refused where the proof is typed against the statement; the checker given the cube 1 as its hint
  for p = 19, refused at T999's check.

Changed: one row in `THEOREMS.md`'s proved table and one in `kernel/coq/ANCHORS.md` (`MK_ANCHOR_CUBICSIGN`, the
sha256 of `FROZEN5.txt`); two rows in `BOUNDARIES.md` (B128, trust; B129, the input class); the inventory test's
predictions again for the twelve cases whose plants reach the two tables, with cubicsign's row
(`PREDICTIONS-inventory-20.txt`, listed in `test_inventory.py`); the gate-log test's two honest cases of the folder
(`PREDICTIONS-check_gate_log-repo-11.txt`, listed in `test_check_gate_log.py`). No other file changes but this one.

The gate in a local image (not CI's): CUBICSIGN GATE5 HELD: 28 of 28 under its anchor, in about 4 minutes on one
host. On that host the proof compiled in about 57 s and coqchk took about 115 s (the computation runs again in
coqchk's reduction, without the VM). Not shown: T N for any N above 999, which is not claimed; CI's hashes of the
outside libraries, first held by the pull request's own run.

| File | sha256 |
|---|---|
| `kernel/coq/cubicsign/CUBICSIGN_Statement.v` | 38365d2b4b3a9a6d6613a3ce4de61c11c76d5ab1550d940ff96d6ec857246f85 |
| `kernel/coq/cubicsign/Closed.v` | 61346563fa11b91dd6b5c889499a49a02141f3b4e4c5eb4cb82cbe3a16101004 |
| `kernel/coq/cubicsign/CubicSign.v` | 1b008e1425189a52645263af70abae2b797feece7547eeceb68f6a4661f49817 |
| `kernel/coq/cubicsign/FROZEN.txt` | 05e00d65b0a5fc8b474c8fdc9fd35bbafbd24831819b8d5d81eb6dac0e035871 |
| `kernel/coq/cubicsign/FROZEN5.txt` | b4826c87caa6bc9706d586b437688e40d322b1f6ccdee87f8f2aad9ed2e2a3e3 |
| `kernel/coq/cubicsign/Identity.v` | 4b4f01143938d32c21243fe96016b99b5c47d9812ff2819cdc4d26bb2150cad7 |
| `kernel/coq/cubicsign/gate.json` | f6ccf04d40cee3040f76c15ed9d5565edfce34ac99dc461139c80ace469512fe |
| `kernel/coq/cubicsign/plants/CUBICSIGN_Statement_gauss_minus_7.v` | 12d7f25b1ec3f5d85678a5c1c2e34e8c82eb47c82c80a7161b9853d3a77c217f |
| `kernel/coq/cubicsign/plants/CUBICSIGN_Statement_thin_only_7.v` | d1108f4c17030cb3f1abf0296f5be6d9e89178ac97eeb8f15f495cd3073d0b20 |
| `kernel/coq/cubicsign/plants/CubicSign_hint_cube_19.v` | c227a172cd5154d9a7ce525305d832555e0a06d0f433a4b38f1beb0fa6bce481 |
| `THEOREMS.md` | 334d30df8001413c2e5fad6000745f5c216ece97d4c4b519a60e460faf346559 |
| `kernel/coq/ANCHORS.md` | c79745112e63b935919554258dad84ff5d92df3a451a3a094aa9a46fd99f3a27 |
| `BOUNDARIES.md` | fe128e07342461fdaab140210275993bbca11b83749cc1559a0f4909ae258ba5 |
| `tools/ci/tests/PREDICTIONS-inventory-20.txt` | 454251af114a31c3ee65a801e9359723faddd1946def19e1208c32842e6943a7 |
| `tools/ci/tests/test_inventory.py` | 6535907a392676ab6d469b9cc8da02c258f5a7c3239a7f4b533f691cc2ee1032 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-11.txt` | 7e2a31a3b10f4efdfe6cf1ab28b5156e8026ef8029aaa8889e5fcc51c5c7bc8c |
| `tools/ci/tests/test_check_gate_log.py` | 8307f64ef6a54fbdf6846b91f45ea073163936775b23992324d49717c0927186 |

## The hosted long gate's first run: its record, and the lines it made stale (2026-12-15)

Under the owner's rulings RH-1 (a) and RH-2 (a) of 2026-12-15 (adopted by the owner's representation). Added (no
file before): `kernel/records/sincos32c/hosted-1/`, the assembly job's artifact of run 49503315928 of
`.github/workflows/longgate-sincos32c.yml` (on main dabd37fa, started by hand, 2026-12-15), downloaded once and kept
byte for byte: `verdict.txt` ("LONG GATE SPLIT HELD: 13 of 13 rows"), `assembly.txt` (the assembly's console) and
`toolchain.json` ("TOOLCHAIN HELD: 9 of 9 rows").

Changed: `kernel/records/INDEX.md` (a section listing the three files with what they show and do not show, and two
sentences of its opening: the section's date, and that this run is the one that did not run on the authors' host);
row B119 of `BOUNDARIES.md` (its Stop, Covers beyond and Proof again); and the matching lines of
`docs/engineering/SINCOS32C.md` (the section "Where CRQ_CLEAR is checked" and a line of "What it does not show"),
`THEOREMS.md` (the paragraph on the gate of `sincos32c`), `kernel/notes/LIMITATIONS.md` and
`docs/GUARANTEES-LEDGER.md` (the row of crq). Each now says that the long gate's compile of CRQ_CLEAR held also on
GitHub's hosted runners in CI's image, that no CI run on a push or a pull request checks it, and that coqchk's
strict check has run on one host only. No other file changes but this one. `BOUNDARIES.md` and `THEOREMS.md` are
judge files: the CI judge's digest moves.

Measured before this landing: the 185 files of the hosted assembly's tree that are not compiled slices equal by
sha256 those `kernel/longgate/sincos32c/make_tree.py` builds from this tree. Not shown: the 20 parts' consoles and
compiles (kept by GitHub until 2027-03-15, not in this tree); coqchk on any host but the authors'.

| File | sha256 |
|---|---|
| `kernel/records/sincos32c/hosted-1/assembly.txt` | cca41010d992254082078bcaa12e74ffb1dd9013c7982306f7cf4f30e09014b9 |
| `kernel/records/sincos32c/hosted-1/toolchain.json` | 1e587d0c670d8998036b443cf7d2e3e22da8e2a584ed0539a3183a91aa9226de |
| `kernel/records/sincos32c/hosted-1/verdict.txt` | 27252413885f4141e4854096e8f0f2f7a854688c096a0261f49bff9f768dafbe |
| `kernel/records/INDEX.md` | da82fa510589f94688ad89e8cc7e56c4912af6830bc98dd1068d5ec83d6055f1 |
| `BOUNDARIES.md` | 3a61ea90f1830a6a506c8f5a23e664a98731330dc74f2558652c69c04ea0897d |
| `THEOREMS.md` | 531d9b671ea25789b6a9a1d6fe097d2c60579da6353ec06817dea5c40bed0eee |
| `docs/engineering/SINCOS32C.md` | 2a83d3592b651d9d21bc2d1b75cb1fcdc93e808325401ebcc17dc91c8626e2c0 |
| `kernel/notes/LIMITATIONS.md` | 081b48718b699305aba785072d6695307def984c2f19992aeffe6c9daade61c3 |
| `docs/GUARANTEES-LEDGER.md` | 2fd8cf2b5eac6b1bb7b248a2a75d4040a51952de5dd67723ecf67b55093137cc |

## Sums of two cubes modulo 7: the folder cubesum7, of the noaxiom tier (2026-12-16)

Under the owner's rulings on E9's sheet of 2026-12-15 and its addendum (the CB items). Added (no file before): the
folder `kernel/coq/cubesum7/`, gated in the fifth form (tier noaxiom).

- `CUBESUM7_Statement.v`: for all integers x, y, z, if x^3 + y^3 and z^3 leave the same remainder on division by 7,
  then 7 divides x y z; so, in particular, if x^3 + y^3 = z^3, then 7 divides x y z. The file was frozen before any
  proof of it was written; `FROZEN.txt` holds its sha256, written before any proof file of the folder existed.
- `CubeSum7.v`: x, y and z are replaced by their remainders on division by 7 (the remainders of sums and products
  are those of the remainders), and the 343 triples of remainders are checked by a boolean run by vm_compute, whose
  soundness is proved; a lemma shows the list of remainders holds every remainder, so no triple is left out. The
  integer form follows from the remainder form. It loads no library beyond the statement's, List, Bool and Lia.
- `Closed.v` (the closing theorem `cubesum7_holds`) and `Identity.v`: Print Assumptions of the identity is exactly
  "Closed under the global context".
- `gate.json`, `FROZEN5.txt` and three plants: the statement with 19 for 7 (1^3 + 4^3 = 2^3 mod 19) and with 7
  dividing x y for x y z (1^3 + 3^3 = 0^3 mod 7), each refused where the proof is typed against the statement; the
  list of remainders without 6, refused where the list is proved to hold every remainder.

Changed: one row in `THEOREMS.md`'s proved table and one in `kernel/coq/ANCHORS.md` (`MK_ANCHOR_CUBESUM7`, the
sha256 of `FROZEN5.txt`); two rows in `BOUNDARIES.md` (B130, trust; B131, the model); the inventory test's
predictions again for the twelve cases whose plants reach the two tables, with cubesum7's row
(`PREDICTIONS-inventory-21.txt`, listed in `test_inventory.py`); the gate-log test's two honest cases of the folder
(`PREDICTIONS-check_gate_log-repo-12.txt`, listed in `test_check_gate_log.py`). No other file changes but this one.

The gate in a local image (not CI's): CUBESUM7 GATE5 HELD: 28 of 28 under its anchor, in about one minute on one
host. Prior work: the statement is the first condition of Sophie Germain's theorem for the exponent 3 at the
auxiliary prime 7 (x^3 + y^3 + (-z)^3 = 0 mod 7 forces 7 to divide x y z); her theorem is formalized in Isabelle's
Archive of Formal Proofs (the entry Sophie_Germain), not compared with this proof. Not shown: Fermat's theorem for the
exponent 3, which is not stated (7 dividing x y z leaves solutions with x y z nonzero unexcluded); any modulus but 7;
CI's hashes of the outside libraries, first held by the pull request's own run.

| File | sha256 |
|---|---|
| `kernel/coq/cubesum7/CUBESUM7_Statement.v` | 62cfb8311ae731e5ed92126656a415701202b0a661c3cbca32894d04d2c7d368 |
| `kernel/coq/cubesum7/Closed.v` | 29577aecb287331dc697f2d86761bac684a2a3850c6100d11201faf2ff32f57b |
| `kernel/coq/cubesum7/CubeSum7.v` | 948995aa159bf279638377519b61dac91b7f1726d5182941b0962d9f71b6baf8 |
| `kernel/coq/cubesum7/FROZEN.txt` | 6172a470c9f100f2a4283191c711d1f0887855c8e1148f6f8ef9206268f776b9 |
| `kernel/coq/cubesum7/FROZEN5.txt` | 858c4f192f4a07d1416a021e6c0a9be6ebced8082aa32a66c0041e7e74be3f68 |
| `kernel/coq/cubesum7/Identity.v` | 8e229abfa293fe3458f2658930291b6e288846666f0d78486fe55e064899ff3c |
| `kernel/coq/cubesum7/gate.json` | 42f4a5cbcdd5059f90f6aee18cf53ae53e5b0b4b179f8132f17ae24ea6857791 |
| `kernel/coq/cubesum7/plants/CUBESUM7_Statement_divides_xy.v` | bc2c967a5cdbc35758cbe32e03573d70de7ac5dddd4a1a3f0b00af03400e5ca1 |
| `kernel/coq/cubesum7/plants/CUBESUM7_Statement_mod_19.v` | a116749d0003433ec20d93159c38c7a79c9fcd909302c9380dc5af1e2feb3136 |
| `kernel/coq/cubesum7/plants/CubeSum7_remainder_6_left_out.v` | 63e2ebf0e72a77c4f23147c8993c4facdfd512f0931f55e8f268374391cd2f71 |
| `THEOREMS.md` | 28cd107ab577b816f31d1d4531f88b451cbc4656a6ceb31ddb5d494fc8cd9e7f |
| `kernel/coq/ANCHORS.md` | 6761998636b2c5c3c0d83564857e9873f1917cb190fe758c75ebf5776a9521ad |
| `BOUNDARIES.md` | da55210be04499337734e447ea8a1d01d808e54667ffa507bcc06f062a538806 |
| `tools/ci/tests/PREDICTIONS-inventory-21.txt` | 7d07969c38c2cb0aa7153e969aae49904b753082f3b3b044f467d16d203837bb |
| `tools/ci/tests/test_inventory.py` | ad87e90b1e85b9e6919df4a3bf0bd99c6126f0dc0d46469891a11b327f46d8bb |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-12.txt` | ded193180e21289ee3bf382576c71103b1a4fece7368350f8e86445e78012d54 |
| `tools/ci/tests/test_check_gate_log.py` | dd955bb827110b817b7c2e1d56a6c74c738e35f895d45a41f14815fa11530d52 |

## The README brought up to date: both tiers, what is here to use, how the claims are kept (2026-12-16)

Under the owner's ruling DOC-1 (a) of 2026-12-16. Changes `README.md` only, in its existing sections and in new
ones, for the tree as it stands after the folder `cubesum7` landed:

- the kernel's description in the table of parts, and the opening of the Proved section, name both tiers: flocq4
  (four axioms, `FROZEN4.txt`) and noaxiom (no axiom, `FROZEN5.txt`, `gate/gate5.py`);
- the proved table gains the rows of `rayline7`, `rayline7s`, `rayline7w`, `cubicsign` and `cubesum7`, as
  candidates, and a closed section reads each statement in words, as a reading aid;
- the sentences on the owner's approval and on outside readers name the five, and refer to the owner as they;
- the closed section of evidence gains the gate runs of `dxsqrt32`, `sqrt32cr`, `sincos32c` and the five, and the
  Linux CI's run of every folder's gate on main (run 49680266584);
- new sections: What is here to use (with Portable NaN bits), How the claims are kept, What is trusted, Where things
  are, Prior art, Citing, Reporting a problem and Contributing;
- Not done yet no longer says that the folders added after the first thirteen have run on one host only, and points
  to the boundary rows of the noaxiom tier; Checking it yourself gives the commands of the checks and of one folder's
  gate.

No other file changes. The table lists the changed file with its sha256 before (at that commit) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `README.md` | 18974697beddc25379b0a663e1b33ea6dbd9350c3636981cecd26d75cf64560f | a135456990749e566bfed9a929499bfb53ae30366a26180635a7edadf2e3d9f4 |

## Five documents brought up to date, and the owner's pronoun in five more (2026-12-16)

Under the owner's ruling DC-1 (a) of 2026-12-16. Brings five documents up to date with the tree as it stands after
the folder `cubesum7` and the README landed, and refers to the owner as they in five more:

- `AGENTS.md`: the kernel's description names both tiers (flocq4: four axioms, `FROZEN4.txt`, `gate/gate4.py`;
  noaxiom: no axiom, `FROZEN5.txt`, `gate/gate5.py`) and the statements about finite structures and integers; it
  counts twenty-three of the thirty-two statement files as declaring they were written before their proofs; the
  frozen-files rule, the container line and the gate bullet name the noaxiom tier's files; the owner is they;
- `docs/GUARANTEES-LEDGER.md`: G1 has a row for each tier; section 1 gains rows for the ray line, `cubicsign` and
  `cubesum7`; the rows that said the Linux CI had not run the folders added later say it has since, beside a new row
  for every folder's gate on main (runs 49680266584 and 49726435529); a row for the noaxiom tier's gates on one host;
  rows for the outside readings of `sincos32c`'s four and the noaxiom tier's five statement files (none);
- `docs/paper/SYSTEM-GUARANTEES.md`: thirty-two statement files in two tiers, eleven of them candidates; what has run
  beyond one host; G1 and G6; sections 5.1 and 9 name the noaxiom tier's gates and the Linux CI's run on main; its
  last-revised date; the owner is they;
- `kernel/notes/LIMITATIONS.md`: a section on `cubicsign` and `cubesum7`; the ray line's section says the Linux CI
  has since run its gates on main; Everything counts thirty-two statements, eleven candidates and nineteen statement
  files with no outside reader, and says the Linux CI has run the gates of the folders added later; the owner is they;
- `docs/engineering/MATHKERNEL-LINUX-CI.md`: a note of 2026-12-16 on the fifth gate form and on what has run on
  GitHub since; the earlier text stays as written;
- `docs/engineering/BRANCH-PROTECTION.md`, `docs/engineering/DXSQRT32.md`, `docs/engineering/SINCOS32C.md`,
  `docs/engineering/SQRT32CR.md` and `kernel/records/INDEX.md`: one word each, the owner's pronoun.

No judge file changes, so the CI judge's digest stays as it was. No other file changes. The table lists each changed
file with its sha256 before (at main, `d9a06ef5`) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | b6b8712f7546ede264b41f69f9d75bc2efb2f1facda17e396847ec3c053d97f5 | 6af2092cf156fe98ecca3866917537177bb3a3c8744748d5dc8c482fd51ad9f4 |
| `docs/GUARANTEES-LEDGER.md` | 2fd8cf2b5eac6b1bb7b248a2a75d4040a51952de5dd67723ecf67b55093137cc | a70ca387fc63deb76f19985b4d7280b03767153615e3b5498f3a8b8e9af098e6 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 0114a1d7db7e4c86c733c77df7c19f5ec63a5ab046c9a41dd14a85344dc92208 | 8007017371cb458c35e051ae98e9ec93a04bfeff9371975fb226dcf526de786b |
| `kernel/notes/LIMITATIONS.md` | 081b48718b699305aba785072d6695307def984c2f19992aeffe6c9daade61c3 | 099c216b0760a74b43f9e2ebe2cff4cdc276d38d273f1596be1f488329f53b93 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | d14e934057b8d4f737bfcdaa42fc699b4fbe40dea737a8ea2544b2f222c1395d | d0ac4e489f5353a59096ac19b0f5178c6388e5b69bcd95b2f4172f4e5ebd3904 |
| `docs/engineering/BRANCH-PROTECTION.md` | 4b7ecb8be166f29447b1822c5eb44477a65565185b73232b7413d718eeed676b | abee739e23a76d3b9f333a754bee066c022a7328920263bd5de4943e024942f1 |
| `docs/engineering/DXSQRT32.md` | c498d172415d4aec98c7beea5a47f6e533354da23dbf4a8c8f22ac6c91411cc6 | 1d4894b13f31b15ac3ffc73676cc7faf8f88db2aebe571bc1da2da7ae1e167db |
| `docs/engineering/SINCOS32C.md` | 2a83d3592b651d9d21bc2d1b75cb1fcdc93e808325401ebcc17dc91c8626e2c0 | 4a672064e501834fa4f1034d06a5056fe223bd64c7e00dd6fe79065386077cd9 |
| `docs/engineering/SQRT32CR.md` | 4ddf811f55239bf8905fffcf8fd074abc86a06eae78d9c53d2a3bb5cab2b530f | a5f2cc959a79bbcdf621a3d8d9c97d9724861f35e2a5140358b99a145bb5528b |
| `kernel/records/INDEX.md` | da82fa510589f94688ad89e8cc7e56c4912af6830bc98dd1068d5ec83d6055f1 | 49bc83537d4435c06b1b80c49c6b110270786fad1a2cd85678a62428ae52789d |

## Cubic classes and a two-valued autocorrelation: the folders cubicclass and cubicacf, of the noaxiom tier (2026-12-16)

Under the owner's rulings CC-1 (a), CC-2 (a), CC-3 (c) and CC-4 (a) of 2026-12-16. Added (no file before): the
folders `kernel/coq/cubicclass/` and `kernel/coq/cubicacf/` (the second depends on the first), each gated in the
fifth form (tier noaxiom).

- `CUBICCLASS_Statement.v`: for a prime p with p mod 3 = 1 and L, M with 4p = L^2 + 27 M^2 and L mod 3 = 1, each u
  is labelled 0, 1 or 2 by three tests on u^((p-1)/3), fixed by L and M with no generator chosen (3 if none holds).
  CUBICCLASS is four parts: a census of the primes p <= 999 with p mod 3 = 1 (80 of them); COVER, for every such p,
  every u in 1 .. p-1 has a label in 0 .. 2; SHIFT, for every such p, the count of u labelled i with u + d labelled
  j is the count at shift 1 with i and j moved by d's label; and TB 999, Gauss's nine cyclotomic numbers of order 3
  at shift 1 for every such p <= 999, with 2 labelled 0 exactly when M is even, and L, M existing. The file was
  frozen before any proof of it was written; `FROZEN.txt`, a note, carries its sha256 and that freeze's scratch
  record.
- `CubicClass.v`: COVER and SHIFT for every prime by elementary proofs (Fermat's little theorem from the product of
  1 .. p-1, the factorization (r - 1)(a r - b)(b r - a) = 4p (r - 1)^3 - 108 M^2 (r^3 - 1) with a = L + 9M,
  b = L - 9M, labels that add under multiplication, and the substitution u = d v); the census and TB 999 by
  checkers run by vm_compute, whose soundness is proved (every L, M with 4p = L^2 + 27 M^2 is tried). It loads no
  library beyond the statement's and Lia.
- `CUBICACF_Statement.v`: the sequence s(u) = 0 when p divides u and u's label otherwise has periodic
  autocorrelation C(t) = 1 when t is labelled 0 and -2 otherwise, for every t in 1 .. p-1, for the primes
  p <= 999 with p mod 3 = 1, C(t) written as a pair over a formal cube root of unity. Frozen before any proof of it.
- `CubicAcf.v`: the sum is split at u = 0, at u = p - t and over the nine pairs of labels; SHIFT moves each count to
  shift 1 and TB 999 gives them.
- `Closed.v` (the closing theorems `cubicclass_holds`, `cubicacf_holds`) and `Identity.v`: Print Assumptions of each
  identity is exactly "Closed under the global context".
- `gate.json`, `FROZEN5.txt` and plants: in cubicclass, Gauss's first count with p - 7 (refused where the proof is
  typed against the statement), the census with 1 for 997 (refused where the census's computation is checked),
  SHIFT with i + c (refused where the proof is typed against the statement), and a checker whose hint for 19 is
  (-7, 1), which meets 4p = L^2 + 27 M^2 but not L mod 3 = 1 (refused where TB 999's computation is checked); in
  cubicacf, the statement with -1 for -2 (refused where the proof is typed against the statement).

Changed: two rows in `THEOREMS.md`'s proved table and two in `kernel/coq/ANCHORS.md` (`MK_ANCHOR_CUBICCLASS`,
`MK_ANCHOR_CUBICACF`, each the sha256 of its `FROZEN5.txt`); six rows in `BOUNDARIES.md` (B132 to B134 for
cubicclass, B135 to B137 for cubicacf: trust, input class, model); the inventory test's predictions again for the
twelve cases whose plants reach the two tables, with the two folders' rows (`PREDICTIONS-inventory-22.txt`, listed
in `test_inventory.py`); the gate-log test's four honest cases of the folders
(`PREDICTIONS-check_gate_log-repo-13.txt`, listed in `test_check_gate_log.py`). No other file changes but this one.

The gates in a local image (not CI's), with --recheck and no anchor: CUBICCLASS GATE5 HELD: 28 of 28 and CUBICACF GATE5
HELD: 33 of 33, on one host. Prior work: Gauss's cyclotomic numbers of order 3 (Disquisitiones Arithmeticae, section
VII) are classical, and the autocorrelation follows from the classical value -1 of the sum of a cubic character
times its conjugate shifted; neither was compared with a formalization in another prover. Not shown: Gauss's
counts or the autocorrelation for a prime above 999; that label 0 falls exactly on the cubes; CI's hashes of the
outside libraries, first held by a pull request's own run.

| File | sha256 |
|---|---|
| `kernel/coq/cubicclass/CUBICCLASS_Statement.v` | f58bd39ddbb8ff0d57e7a09a5ad1088615f35c937f3fac75ff4388ff8b7b0212 |
| `kernel/coq/cubicclass/Closed.v` | 29564a67eaca11f4cd5e7b3275615a3825073a78ace6c2577a63834b08f795eb |
| `kernel/coq/cubicclass/CubicClass.v` | abbeaf57d17bdc49b146ba23eeb3df85378889535a1f5184d7fc2d3ef99212da |
| `kernel/coq/cubicclass/FROZEN.txt` | c90294637ab9ee2c46e0dae73c4d1144b9c4aeb705aec29d685fa5986199be70 |
| `kernel/coq/cubicclass/FROZEN5.txt` | 8c80ba0c5b04624add9955e9d9ef7e73c2aed735fd7e6063d27244cd66039816 |
| `kernel/coq/cubicclass/Identity.v` | 29c8dc65bbd932da549beea5daba38faf4620136a2b641a471f61514aa2a641f |
| `kernel/coq/cubicclass/gate.json` | 6f0ada6d05e075a1bee3b09752898b41414e3bd46b076c1abfdcd4f066cccd50 |
| `kernel/coq/cubicclass/plants/CUBICCLASS_Statement_census_997_is_1.v` | 9123b97f462b8a16cdcccc092be28e1c4b8a33b96547b56c730958444bc9d902 |
| `kernel/coq/cubicclass/plants/CUBICCLASS_Statement_gauss_minus_7.v` | 7a9fe5880d1bc8d382d9d5fc071b9d89a5c6a8e04a40a0a47e5e84855ee5b30e |
| `kernel/coq/cubicclass/plants/CUBICCLASS_Statement_shift_plus_c.v` | 7e7c38fb02746dc060cc5d721e4be12ebf40c8d0c723e9558884a513aede1096 |
| `kernel/coq/cubicclass/plants/CubicClass_hint_19_near.v` | d2e04c803dc024b0024353b10da3b18e64bc4d686c0e4f4d89a5e0de5cc89856 |
| `kernel/coq/cubicacf/CUBICACF_Statement.v` | 026d1c60da722264b08d9854a6d763a2cf9137e538369414a4d3955d3dfc5c9a |
| `kernel/coq/cubicacf/Closed.v` | 7807acb802e91f5f4bcf51a64287de36f16137c3c62cd5b06e0e9ef6c2d300da |
| `kernel/coq/cubicacf/CubicAcf.v` | c5b6f1a554f8e1b8423a93f0631430b27abca07491375872cb2b14af306b3a19 |
| `kernel/coq/cubicacf/FROZEN.txt` | 732f958ac8a7072d3a05430a5134eef69b014b43b8cf625cb5413e763322b311 |
| `kernel/coq/cubicacf/FROZEN5.txt` | c8c261d1d148d6e57f321fc4b707f337ee91fa27a22bbe124eb55bb8a76b0c22 |
| `kernel/coq/cubicacf/Identity.v` | f0af0448fb9bfd5cfe438e235dcccdc37dd636bbb6a89d8ed7cd4dcabd0a650d |
| `kernel/coq/cubicacf/gate.json` | 27b500d25ff38fddffc770f2a1e798bc5fa64493b13835cea228331c2e84964b |
| `kernel/coq/cubicacf/plants/CUBICACF_Statement_acf_minus_one.v` | 669b19e37c86b79b8882ffef46f45d4ee34aa5787eeb9509e81a3d9520eedaf1 |
| `THEOREMS.md` | d8344ca07f838b2046b9bdb39c3dac3aafe8e4c2ad48de5813b246d2d485cd22 |
| `kernel/coq/ANCHORS.md` | 245df42c469818c1747e0d0c96397ccb3981b0ab36d75fd8f78ebde256b15481 |
| `BOUNDARIES.md` | 5bf2a983b37509547c83ca2a32435883113f554b547f7ecd828dc542cc84a4b9 |
| `tools/ci/tests/PREDICTIONS-inventory-22.txt` | cc6b2d90ee5c99f8808ac458dcbccb80cc261e99c03aab12f78f00433b85fbb7 |
| `tools/ci/tests/test_inventory.py` | 0fc0eb76c44d8075ced02f0bd474c976492aff2f17498370a511709cafd89158 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-13.txt` | 8cb71d9b42921a400600d0dc6750062c3eb83283014ac27dff679d003ef2eada |
| `tools/ci/tests/test_check_gate_log.py` | a44fabe059c521733421d95acb8971d3f323a40cd4f3be9f00a4d5db4d0fd74c |

## The judge files brought up to date with the noaxiom tier's seven folders, two gate counts corrected, and the owner's pronoun in three (2026-12-17)

Under the owner's rulings DC-2 (a) of 2026-12-16 and DC-3 (a) of 2026-12-17. Four judge files change:

- `.github/workflows/mathkernel-linux.yml`: its top comment says the fifth gate form is on main since its pull
  request, #12, merged, not "in scratch; a proposal";
- `THEOREMS.md`:
  - the noaxiom tier's sentence names its seven folders;
  - the candidates add `CUBICSIGN`, `CUBESUM7`, `CUBICCLASS` and `CUBICACF`;
  - the note on the noaxiom gates covers all seven: where each ran, and that CI's gate job, which runs the gate-log
    check, succeeded for all seven on the head of #19;
  - the rows of `cubicclass` and `cubicacf` give their gate counts under their anchors, 29 of 29 and 34 of 34. The
    rows had the counts of a run with no anchor, 28 and 33, which the entry above gives as such; under an anchor
    the gate adds the row "freeze list is the anchored one";
  - the owner is they;
- `BOUNDARIES.md`:
  - row B002 claims four axioms for the flocq4 tier and none for the noaxiom tier;
  - row B064 says the sweep job has run on GitHub and succeeded on both legs for main f9eb0ab4 and for #19's head
    (its NOT_MEASURED grade is dropped);
  - row B124 says CI's gate job succeeded for the three ray-line folders on #19's head;
  - the owner is they;
- `kernel/coq/ANCHORS.md`: the owner is they.

Judge files change, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest before the
push. No other file changes. The table lists each changed file with its sha256 before (at main, `cc98e14c`) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `THEOREMS.md` | d8344ca07f838b2046b9bdb39c3dac3aafe8e4c2ad48de5813b246d2d485cd22 | 4d1503f84e530d0b91faee5ea77a9a583bf24f8c1e6d4fb60b33f948c76d05bd |
| `BOUNDARIES.md` | 5bf2a983b37509547c83ca2a32435883113f554b547f7ecd828dc542cc84a4b9 | 571091a96a1998d03513a790a55597ea3060d878acb3c9fb149e8ee84d13f759 |
| `kernel/coq/ANCHORS.md` | 245df42c469818c1747e0d0c96397ccb3981b0ab36d75fd8f78ebde256b15481 | 4d49eb9eeff03e13dee301906094a655b71959584ec07706bcbe883b0cd14dbb |
| `.github/workflows/mathkernel-linux.yml` | f83d0dc321c3a89757fd6f0d0bc315ecd7638e5441a57f8c9ed36fc9186fabc4 | 838fe0d03af7b17e80b6bd6fa37ac83191508492813d830dd12ae94d9bfb456c |

## The joined turns statement: the folder sincos32j, of the flocq4 tier (2026-12-18)

Under the owner's rulings JL-1 (a) and JL-2 (a) of 2026-12-18. Added (no file before): the folder
`kernel/coq/sincos32j/`, gated in the fourth form (tier flocq4), which depends on `f32` and `sincos32c`.

- `SINCOS32_CR_Joined_Statement.v`: SINCOS32_CR_JOINED_OF_CLEAR reads `sincos32c`'s kernel crq as two functions
  on Flocq's binary32 floats (encode with Bits.bits_of_b32, run crq, decode with Bits.b32_of_bits) and says that,
  if `sincos32c`'s finite check CRQ_CLEAR holds, at every finite input of value v both results are finite, with
  the values RN32 (sin (2 pi v)) and RN32 (cos (2 pi v)), RN32 being Flocq's rounding to binary32 with ties to
  even (J_VALUE); that a zero sine carries the input's sign and a zero cosine is +0 (J_ZERO); and that every
  infinity and NaN gives the pattern 7FC00000 for both (J_NONFINITE). The file was frozen before any proof of it
  was written; `FROZEN.txt`, a note, carries its sha256, which the owner computed before the proof's first run,
  and that freeze's scratch record.
- `Joined.v`: `joined_of_cr`, that `sincos32c`'s SINCOS32_CR implies SINCOS32_CR_JOINED, from thirteen lemmas;
  the lemmas and the theorem each end in Qed. Among the lemmas: a number of format32 below 2^128 is a finite
  pattern's value, and the binary32 number strictly nearest to a real is its RN32.
- `Closed.v` (the closing theorem `sincos32_cr_joined_of_clear_holds`, from `sincos32c`'s
  `sincos32_cr_of_clear_holds`) and `Identity.v`: Print Assumptions of the identity is exactly the tier's four
  axioms.
- `gate.json`, `FROZEN4.txt` and nine plants: J_VALUE without its premise that the input is finite, the sine
  rounded down for rounded to nearest, a zero cosine with the input's sign, and the sine's NaN pattern 7FC00001
  (each refused where `Joined.v` is compiled against the planted statement); `joined_of_cr` and the lemma
  `j_pattern_of` ending with Admitted, `j_nearest_is_rn` as an Axiom, and the closing theorem from False by a
  recursion whose termination check is switched off (each refused where Print Assumptions is read); and
  `Closed.v` stating True under the closing theorem's name (refused where `Identity.v` is compiled).

Changed: in `THEOREMS.md`, the folder's row in the proved table, its gate's paragraph, a table note, the
Candidate sentence, and a row in the Successors table with the sentence before it (SINCOS32_CR_JOINED_OF_CLEAR
adds to SINCOS32_CR_OF_CLEAR); a row in `kernel/coq/ANCHORS.md` (`MK_ANCHOR_SINCOS32J`, the sha256 of the
folder's `FROZEN4.txt`); in `BOUNDARIES.md`, row B123 (its Stop no longer says that no statement of this tree
joins the two in Flocq's words, and its Proof again is now) and three new rows, B138 to B140 (trust, input
class, model); the inventory test's predictions again, with the folder's rows (`PREDICTIONS-inventory-23.txt`,
listed in `test_inventory.py`); the gate-log test's cases of the folder (`PREDICTIONS-check_gate_log-repo-14.txt`,
listed in `test_check_gate_log.py`). No other file changes but this one.

The gate in a local image (not CI's), with --recheck and the owner's anchor: SINCOS32J GATE4 HELD: 101 of 101, on one
host; its console is not in this tree. Prior work: CORE-MATH's correctly rounded binary32 `sinpif`, in the GNU C
Library since 2025, whose review confirms every binary32 input correctly rounded in every rounding mode on x86-64
(the README's prior-work table); this statement is a theorem about another kernel, for ties to even only, resting
on CRQ_CLEAR, and was not compared with a formalization in another prover. Not shown: that CRQ_CLEAR holds (the
long gate of `kernel/longgate/sincos32c/` checks it; this folder's gate does not); what a NaN input's payload or
sign becomes; another rounding mode, or the exception flags; any program, compiler or device; CI's hashes of the
outside libraries, first held by a pull request's own run.

| File | sha256 |
|---|---|
| `kernel/coq/sincos32j/Closed.v` | 69e0e54fd060f2d8868211f485e3ac727ab20e6300d4f535966ea47343eee067 |
| `kernel/coq/sincos32j/FROZEN.txt` | 86eebcdda0cf0006112d03ca69df154345a9cebed49c69b11532806a228da259 |
| `kernel/coq/sincos32j/FROZEN4.txt` | 876ac6cf6e257f4ca1e7c311e29ea0c77791a69458f757e0a69b76150ce4ca9a |
| `kernel/coq/sincos32j/Identity.v` | 19b95a178b51c2973a46180c817c70022d1414f45d758c1ea9d8a958d02498b7 |
| `kernel/coq/sincos32j/Joined.v` | 96ee0e2c90d4331f62b8e75aee8b7ac1ab463a5a4294eef8d3e57b9e5f502cfc |
| `kernel/coq/sincos32j/SINCOS32_CR_Joined_Statement.v` | a4beaf8ec83417659384412500a2afebbcaa8a11cab2e174baa9d230f9f739b1 |
| `kernel/coq/sincos32j/gate.json` | 6d3f0fe49cd1ff5959af08fa73a1406de51d2651384b9dd64c2f971ffa9566a4 |
| `kernel/coq/sincos32j/plants/Closed_guard.v` | 8171b436dc5dafaf3a8156e70fb89405995e0a3317718bc4c2890c3766a812c9 |
| `kernel/coq/sincos32j/plants/Closed_other_statement.v` | 4133800027ecabfa5e147f38941a2a33112ec9f44d18ff61d7c945ac1d47fcc0 |
| `kernel/coq/sincos32j/plants/Joined_admitted_part.v` | a7a105de3ab52089e245b072bb31c05ba613bc60cc024813f7fe2ddf4ec9faf9 |
| `kernel/coq/sincos32j/plants/Joined_admitted_top.v` | f3a55aa57b5313b03bee9556029935f17d5201bf247d7f104e2ae4076d9376a2 |
| `kernel/coq/sincos32j/plants/Joined_axiom_step.v` | f4f8a61a01a9543c7cef2400df88d6cf35b997f67511e759cd146ae59b30f57b |
| `kernel/coq/sincos32j/plants/SINCOS32_CR_Joined_Statement_concl_cos_zero_signed.v` | 710ed9225aa65c56a4e2bbb99ca821c67fc6885520948e551324e56d2af6ba7c |
| `kernel/coq/sincos32j/plants/SINCOS32_CR_Joined_Statement_concl_nonfinite_payload.v` | 327c9cb1833e50fe48392c3c89dd4512b21b0ecc6bc5fa08fd714c5185b7e53f |
| `kernel/coq/sincos32j/plants/SINCOS32_CR_Joined_Statement_concl_value_rd.v` | aaa0d2cbcce0d88d8e36fd02e5d1ee00b5b3c76faeaab642b6175a9e3b210529 |
| `kernel/coq/sincos32j/plants/SINCOS32_CR_Joined_Statement_prem_value_all.v` | 1153ea3c927fdd26e616aba62ac980a2e68961902a06c0d7c167b4a4fff64b0f |
| `THEOREMS.md` | 1653b2451f721692e6d9758e6db66137d2ddfb4f48abaaa7a0ad6401b86601ba |
| `kernel/coq/ANCHORS.md` | 9daa51edefeca0825334e330b25f0686654e0a13c860ee0146a62e03c27ab60e |
| `BOUNDARIES.md` | 4b1350a0056208fcf0804d8dd18c78a457888ea3cf6c39e4ab02084b322062ff |
| `tools/ci/tests/PREDICTIONS-inventory-23.txt` | 07231779b68e40bf9518b94010f625b7da2b413aca363b955c82b81991a6356a |
| `tools/ci/tests/test_inventory.py` | 977e8def11369d57314695f616c2edd43e59b071e1bfed787e67b1792a4fd338 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-14.txt` | 68425a6077e4d8193e585c425ee62c97a35bc97cfad36726f836203e68004733 |
| `tools/ci/tests/test_check_gate_log.py` | 6f22827532bcc13bc49f3ddc446b39895a06cec0bf3cfcb6bd0b418394c4f4ef |

## Six documents brought up to date with the noaxiom tier's seven folders and the joined turns statement (2026-12-18)

Under the owner's ruling JL-2 (a) of 2026-12-18. Brings six documents up to date with the tree as it stands after
the folders `cubicclass` and `cubicacf` (#19) and `sincos32j` landed; the counts are this tree's, `sincos32j`
counted:

- `README.md`: the parts table counts twenty-eight statement files in the flocq4 tier and seven in the noaxiom
  tier; the tiers' ranges of rows end at `sincos32j` and `cubicacf`; the folder table and the reading aid gain
  `sincos32j`, `cubicclass` and `cubicacf`; the candidates and the outside readings count them; the gate bullets
  add `sincos32j`'s gate, the anchored counts CUBICCLASS 29 of 29 and CUBICACF 34 of 34, and the Linux CI's run
  on main at cc98e14c (run 49961931942); where the statements stop names rows B124 to B140; the prior-work table
  gains rows for `sincos32j`, `cubicclass` and `cubicacf`, each graded as its row says;
- `AGENTS.md`: noaxiom, seven folders; twenty-five of the thirty-five statement files declare that they were
  written before their proofs, and `sincos32j`'s header says nothing of it;
- `docs/GUARANTEES-LEDGER.md`: G1's rows count twenty-eight and seven statement files and their candidates;
  section 1 gains rows for `sincos32j`, `cubicclass` and `cubicacf`; the Linux CI's row adds main at cc98e14c;
  a row for `sincos32j`'s gate on one host; the noaxiom gates' row adds CUBICCLASS and CUBICACF; the rows of
  outside readings name `SINCOS32_CR_Joined_Statement.v` and the noaxiom tier's seven files (none);
- `docs/paper/SYSTEM-GUARANTEES.md`: thirty-five statement files, twenty-eight and seven, fourteen of them
  candidates; the owner holds the statement hashes of twenty-one folders; G1 and G6; the paragraphs on what has
  run name `sincos32j`'s gate and the run on main at cc98e14c; its last-revised date;
- `kernel/notes/LIMITATIONS.md`: a section on `cubicclass` and `cubicacf`; Everything counts thirty-five
  statements, fourteen candidates and twenty-two statement files with no outside reader, names the run on main
  at cc98e14c, and says how `sincos32j`'s gate ran;
- `docs/engineering/MATHKERNEL-LINUX-CI.md`: a note on the fifth form's two newer folders and on main at
  cc98e14c; the earlier text stays as written.

No judge file changes, so the CI judge's digest stays as the commit before this one leaves it. No other file
changes. The table lists each changed file with its sha256 before (at main, `9e355939`) and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `README.md` | a135456990749e566bfed9a929499bfb53ae30366a26180635a7edadf2e3d9f4 | 01949a973d534d98806896526441f0d33cfdd9fea63df8fb336a1878f26e501e |
| `AGENTS.md` | 6af2092cf156fe98ecca3866917537177bb3a3c8744748d5dc8c482fd51ad9f4 | 51b0e0f6c8b67461fe2d066d7c6a5f4717669d0d7f93a93adb7c4158bc80a70c |
| `docs/GUARANTEES-LEDGER.md` | a70ca387fc63deb76f19985b4d7280b03767153615e3b5498f3a8b8e9af098e6 | 77c913ba183e0f5345ae7d5e44f485eb5d3e132c1ee243c25ce413ecea2bddb6 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 8007017371cb458c35e051ae98e9ec93a04bfeff9371975fb226dcf526de786b | 8d4f0e3c8f1810e5508f5e92992a98d6cd35b3364e9d84c010a535d07c29ba32 |
| `kernel/notes/LIMITATIONS.md` | 099c216b0760a74b43f9e2ebe2cff4cdc276d38d273f1596be1f488329f53b93 | cc6c8a20abc7a40deea334b7bc2ec4dbfc2ff88f289f49dc99fa77470bb2803c |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | d0ac4e489f5353a59096ac19b0f5178c6388e5b69bcd95b2f4172f4e5ebd3904 | 09bd79d8141deee349bc2afbec9c5b8be0d30a871d110664ee3c19d9b7f641db |

## The DXIL gate of the turns kernel's shader: the folder demo/dxsincos32c (2026-12-19)

Under the owner's rulings TG-1 (a) and TG-2 (a) of 2026-12-19. Adds `demo/dxsincos32c/`, a gate for
`kernel/coq/sincos32c/crql.h` compiled as a compute shader, in the manner of `demo/dxsqrt32/`. No file of `kernel/`
changes: `crql.h`, `crql_consts.inc` and every frozen or statement file keep their bytes.

- `demo/dxsincos32c/gate_crql.py`: the rules of `demo/dxsqrt32/gate2.py` as the authors' workspace fitted them to
  this kernel (it has no floating-point operation and no intrinsic of its own, so both are refused outright), and
  two more: in the shader's one function an integer type other than i1, i8 and i32 is refused, and so is an undef
  value, except in the three value operands that the store call's write mask leaves out. Its check has six rows and
  its self-test 14, with one plant for each of the two new rules. Its header lists the refusals that have no plant
  and says that it has no rule on compare predicates;
- `demo/dxsincos32c/crql_k.hlsl`, `crql_one.hlsl`, `crql_c0.hlsl` and `crql_c1.hlsl`: the kernel's shader, a plant
  with one result bit flipped, and two controls the gate must refuse (a division, a floating-point square root).
  Each includes `crql.h` from its own folder;
- `demo/dxsincos32c/pins/K-O0.txt` and `ONE-O0.txt`: the pinned operation lists of the first two, 7,662 and 7,670
  operations, byte for byte as the authors' workspace pinned them with DXC 1.8.2502.11;
- `docs/engineering/SINCOS32C.md`: a section, "The DXIL gate of the kernel's shader", with the run's results, what
  the gate does not show and its nearest prior work;
- `README.md`: a row for the folder in the table of programs and a row in the table of folders;
- `BOUNDARIES.md`: row B141, the gate on one host, and `demo/dxsincos32c/` (its comments) in the list of what the
  map covers.

What ran, on one host on 2026-12-19 UTC: the gate's self-test held 14 of 14 rows and its check 6 of 6 rows, PASS,
on the files this entry lists (MEASURED; console sha256
2723499d3b55ad6d54b486b53f58d3d18900bfeeb0be708ebc2961ff2119404a, not in this tree). The run dispatched nothing: it
adds no device run and no latency figure, and no CI run compiles a shader.

`BOUNDARIES.md` is a judge file, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest
before the push. No other file changes. The first table lists each new file with its sha256; the second lists each
changed file with its sha256 before (at main, `961b730b`) and after.

| New file | sha256 |
|---|---|
| `demo/dxsincos32c/gate_crql.py` | 4d4dae7cb82cf0d9f1e6d6a218a66819bc8cb9c3d9f7a164076d0fb0910afd07 |
| `demo/dxsincos32c/crql_k.hlsl` | df239f2f552cea0f0b2b8f72c6adb2c3d753432443e9ac4a591b2bccae98f970 |
| `demo/dxsincos32c/crql_one.hlsl` | c9f2794cfc0313b099a72fcfd4a3d2c3743010db9f189a830ec79369c02045ed |
| `demo/dxsincos32c/crql_c0.hlsl` | d77202d5440a445d639812347041f11368310039e450fe803d6b2c37914de221 |
| `demo/dxsincos32c/crql_c1.hlsl` | 3013869882b40d00312cea1156ad8d8f4d3b8fc8776186c248cbd7c35faf72c8 |
| `demo/dxsincos32c/pins/K-O0.txt` | 8d4becdaeb0f23ef92a9ec4261b6e6d3aaf20f944442a0dcce76462adada7319 |
| `demo/dxsincos32c/pins/ONE-O0.txt` | 3d216712961e48d5ec0a562447b99609442a93e8303e7c58519056b7436664b4 |

| File | sha256 before | sha256 after |
|---|---|---|
| `README.md` | 01949a973d534d98806896526441f0d33cfdd9fea63df8fb336a1878f26e501e | 1ef911240b209fb4f3b3d0acf94189d8ac3e77a4e84bba39e84e4820122237f4 |
| `BOUNDARIES.md` | 4b1350a0056208fcf0804d8dd18c78a457888ea3cf6c39e4ab02084b322062ff | 196b02441c66d47615d7d6c0e8d143c0cf691b417781367490031e21e6723762 |
| `docs/engineering/SINCOS32C.md` | 4a672064e501834fa4f1034d06a5056fe223bd64c7e00dd6fe79065386077cd9 | 3661bec787709fc88aec1baa1f2529d2703250c4a13b600b0d3128757c3d4c20 |

## The correctly rounded hypotenuse: the folder `kernel/coq/hypot32c` (2026-12-24)

Under the owner's rulings NX-1 (a), RL-1 (a), RL-2 (b) and RL-4 (a) of 2026-12-24. Adds the gated folder
`kernel/coq/hypot32c/` (tier flocq4). No statement or frozen file changes: `p32`'s hypot32 and its statement keep their
bytes.

- `HYPOT32C_Statement.v`: HYPOT32C_CR, that on every two binary32 inputs the function `G_hypot32c`, computed with
  Flocq's IEEE binary64 operations, gives the binary32 number nearest to sqrt(x^2 + y^2), ties to even, with a clause
  for overflow, one for infinities and one for NaN. `FROZEN.txt` carries its sha256, computed by the owner;
- `Model.v`, `IEEE.v`, `Identity.v`, `gate.json`, `FROZEN4.txt` and `plants/`: the proof in the model and on the IEEE
  operations, the identity check, the gate's configuration, the freeze list, and ten plants with their generator;
- `THEOREMS.md`: the folder's row, its gate's paragraph, a table note, the Candidate sentence, and why the Successors
  table has no row for it; `kernel/coq/ANCHORS.md`: its row; `BOUNDARIES.md`: rows B142 to B144;
- `tools/ci/tests/`: the predictions for the tree with this folder, and the two test files that list them.

What ran, on one host: the folder's gate with `--recheck`, against the owner's sha256 of `FROZEN4.txt`, held 139 of 139
(MEASURED). Eight of these files are judge files (the folder's `FROZEN.txt`, the three just named and the four of
`tools/ci/tests/`), so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest before the push.
The table lists each new or changed file with its sha256.

| File | sha256 |
|---|---|
| `kernel/coq/hypot32c/FROZEN.txt` | 88f64e247ca7c790c926131a9bc856c06859a067ecfc2ec1dfaf0aac68dc1834 |
| `kernel/coq/hypot32c/FROZEN4.txt` | 059e8b7c835bce062e43dbf00c4ae220e241bc3c5dc88a3ff8423f3566282af4 |
| `kernel/coq/hypot32c/HYPOT32C_Statement.v` | 28e7008a5222cf0a2ff8e9a6c1b208bf335043156e73d1ce6898ca9ba07398aa |
| `kernel/coq/hypot32c/IEEE.v` | 3c29905feb6c5d216930d6564d3cb52293ef64c72cd4411b72ad5cac7e4a3704 |
| `kernel/coq/hypot32c/Identity.v` | c2cd2b51ed595309d5327345c6121a782160cc710f05a5019dc48fe73e9cdac1 |
| `kernel/coq/hypot32c/Model.v` | 7215f7776c2cd1df8be5ff66652959d049438f9d9e7f4fcd8d14cbaf4bc95364 |
| `kernel/coq/hypot32c/gate.json` | 11734668915481780e587fd00efbba0021a6c37dde4b2d838fb8d8e81a137d5f |
| `kernel/coq/hypot32c/plants/HYPOT32C_Statement_nan_any.v` | 0f6e631dea6da8507e3bab087985188eaeddd24baf58c16ee36f118d5f331073 |
| `kernel/coq/hypot32c/plants/HYPOT32C_Statement_no_correction.v` | c31c2016240f8283887c3ffca4520d4ef0dd85288a6985cc33905059a463ee95 |
| `kernel/coq/hypot32c/plants/HYPOT32C_Statement_overflow_late.v` | dda587df714264df1b5b816f97e0a1abca4e7ddcc336f40f89ad6f9bf358b26b |
| `kernel/coq/hypot32c/plants/HYPOT32C_Statement_sign_minus.v` | 459437a929cf6323aa8eb5698d39234bdef289241978a883a9be62082b5604e7 |
| `kernel/coq/hypot32c/plants/HYPOT32C_Statement_wrong_way.v` | 70b521b46c64c0363dba3598cb53b878ad3678b5b97b3a6faf083c6d0b743ca3 |
| `kernel/coq/hypot32c/plants/IEEE_admitted_top.v` | d8461864ceed019a0db0562363d60f080d7fd7a43c9526d69941dd25553812fb |
| `kernel/coq/hypot32c/plants/IEEE_guard.v` | c735e7ab7d484eaefc3c4e07ddcad3b1785cd0e0acef811bff3150a031fb031b |
| `kernel/coq/hypot32c/plants/IEEE_other_statement.v` | 28c08e6d0cf1c93d04b43ec0c06466972b7cf76e2b8514aefc6f325a83932657 |
| `kernel/coq/hypot32c/plants/Model_axiom_model.v` | b301371e91d0cc9e89a8687980cefaf19e1a08befb78d8b5c1259f3022221cbc |
| `kernel/coq/hypot32c/plants/Model_no_step.v` | f41d22005365c617e00661d98a222adc7b595528548116db5266f19a47809306 |
| `kernel/coq/hypot32c/plants/make_plants.py` | 5967b94cb47a78ae3d670b86507750892bda542e6d32b2e590c54e5cac064874 |
| `THEOREMS.md` | 8648c27a6ef9bc86c02dc9e472c148abc204dd8b41234c78ac060bc8397f34b4 |
| `kernel/coq/ANCHORS.md` | f598390ee830cbda09a25cd13fdd1551a410fdec8877d4463b9bc2fc3687ada0 |
| `BOUNDARIES.md` | f31a370d3c02756caf9a9c9801405c5882f93dece5d3928742d349b3b23e77d3 |
| `tools/ci/tests/PREDICTIONS-inventory-24.txt` | d6002b684dc084ab276ba964743c822657fe8d0a75ec048d72f0ddee7c3ae357 |
| `tools/ci/tests/test_inventory.py` | f853bda01d1f72f59f5f13ff3d9c34961d710169dda08b3f50e92ca21d1f4b68 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-15.txt` | 7d357e0be45a57532049f85741d869b99831af076c1c60c126904b9da654aa22 |
| `tools/ci/tests/test_check_gate_log.py` | b1d8b3e0ddaeec7d755af216e43daa9b7ac06583193059410088522794c8888b |

## The documents on hypot32c, and where hypot32 misses the nearest number (2026-12-24)

Under the rulings RL-1 (a) and RL-4 (a) of 2026-12-24 by the owner. Adds `docs/engineering/HYPOT32C.md`: what is proved,
how, what it does not show, where `p32`'s hypot32 misses the nearest number, a correction to the statement file's
first comment, and the earlier work by others, machine-checked proofs among it. Brings eight documents up to date with
the tree, after readings of the statement and the documents by agents of the authors' model family on 2026-12-24. The
corrections of older sentences, those not about hypot32c, carry out no ruling of their own:

- `README.md`: twenty-nine statement files in the flocq4 tier; the folder's rows in the table of statements, in the
  reading aid (which names hypot32c as the one to use) and in the table of prior work, which now names machine-checked
  proofs by others; the candidates and the outside readings count it; its gate; where it stops; that the Linux CI ran
  the gates of the eight folders added later; which hashes the owner holds; what the index of records lists; that crq
  was compared with CORE-MATH's own code;
- `AGENTS.md`: twenty-six of the thirty-six statement files declare that they were written before their proofs;
- `docs/GUARANTEES-LEDGER.md`: G1's counts, rows for HYPOT32C_CR, its gate and outside readings of its statement;
  which statements speak of a zero's sign, of infinities and of NaN, and which of Flocq's IEEE type;
- `docs/paper/SYSTEM-GUARANTEES.md`: thirty-six statement files, twenty-nine and seven, fifteen of them candidates; the
  owner holds the statement hashes of twenty-two folders; which functions are proved nearest, and machine-checked proofs
  by others; its last-revised date;
- `kernel/notes/LIMITATIONS.md`: that hypot32 is faithful and not always the nearest number; the counts; how the
  folder's gate ran and which `FROZEN.txt` it holds; which records the index lists;
- `docs/engineering/SINCOS32C.md`: twelve refusals of the shader's gate have no plant, the eight that the entry on
  `demo/dxsincos32c` above speaks of and four more; `sincos32j` proves the joined statement;
- `THEOREMS.md`: the sha256 of the console of hypot32c's gate; the grade of its sentence on hypot32; that hypot32c is a
  function in Coq;
- `BOUNDARIES.md`: row B145, how often hypot32 misses the nearest number; `HYPOT32C.md` in the list of what the map
  covers; row B004 names all the candidates, B020 names HYPOT32C_CR, and B141 to B144 are made exact; rows B066, B070,
  B072, B074 and B076 say that the Linux CI runs those gates.

`THEOREMS.md` and `BOUNDARIES.md` are judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to
the new digest before the push. No other file changes. The first table lists the new file with its sha256; the second
lists each changed file with its sha256 before (as the two entries above leave it, or at main) and after.

| New file | sha256 |
|---|---|
| `docs/engineering/HYPOT32C.md` | 80cddfb44073fc0bec82604ea4cdcb497decead62fbb403e4c0ad13769402998 |

| File | sha256 before | sha256 after |
|---|---|---|
| `README.md` | 1ef911240b209fb4f3b3d0acf94189d8ac3e77a4e84bba39e84e4820122237f4 | 604ca075693a7b4df4ba9754dd0befdac03cad42cc4e5b89a3ffce3a43bd6e9f |
| `AGENTS.md` | 51b0e0f6c8b67461fe2d066d7c6a5f4717669d0d7f93a93adb7c4158bc80a70c | b0052828bafe45c72e8ab2fb242e526e80daec7f8b0d6e14f5f1dfbd992b351b |
| `docs/GUARANTEES-LEDGER.md` | 77c913ba183e0f5345ae7d5e44f485eb5d3e132c1ee243c25ce413ecea2bddb6 | 9721d2a348bfd1d44bb59a685623a645e391b9de75bd30827787fd7400029cf8 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 8d4f0e3c8f1810e5508f5e92992a98d6cd35b3364e9d84c010a535d07c29ba32 | 34d174c6e0ea12f9e5f08bfe2cd8408a2a63b3294fb1679cfa994d5f75280260 |
| `kernel/notes/LIMITATIONS.md` | cc6c8a20abc7a40deea334b7bc2ec4dbfc2ff88f289f49dc99fa77470bb2803c | d2fe121f7aa94ae43435a1e12f3efe5df9688964f0dead0dde2d3aaa27d2b5ec |
| `docs/engineering/SINCOS32C.md` | 3661bec787709fc88aec1baa1f2529d2703250c4a13b600b0d3128757c3d4c20 | ecfa88e7a703659abe5be037a6df3f179bb0526b738bef4e0728ba676b32195b |
| `THEOREMS.md` | 8648c27a6ef9bc86c02dc9e472c148abc204dd8b41234c78ac060bc8397f34b4 | 26663bfce5d057233fd8e0d4e5a4fec3815058329ab5dd609d0547bdcf1545c1 |
| `BOUNDARIES.md` | f31a370d3c02756caf9a9c9801405c5882f93dece5d3928742d349b3b23e77d3 | 730e4f28ca399374097d3d054be8c6c21c21fd7915392a6a0d2c5e2c9e3dd7cb |

## A program that a visitor can run: the folder `demo/nearest` (2026-12-24)

Under ruling NM-1 (a) of 2026-12-24. Adds `demo/nearest/try_hypot.py` and its page,
`demo/nearest/README.md`. The program repeats the steps of `G_hypot32c`
in Python and asks, beside them, the plain binary64 formula and the `hypotf` of the computer's C library; whole numbers
decide which binary32 number is nearest. It needs Python 3.8 or later and no package, uses no network and writes no
file. No theorem is about its text.

- `BOUNDARIES.md`: row B146, what the program showed and where that stops; rows B142 to B145 name its page, and B144 the
  program; `demo/nearest/` in the list of what the map covers;
- `docs/engineering/HYPOT32C.md`: the sentence on program texts of hypot32c names the program.

What ran, on one host (MEASURED; one console, not in this tree, sha256
3bf873214635b362bdb8b836ec9301f3c136a2dc6710a1f8fdabd99cffc1044e): the program, HELD on 222,075 of 222,075 pairs, and
its self-test, 12 of 12 rows, with seven wrong functions and three wrong judges noticed; its three functions beside the
Coq definitions, equal operation by operation, by a check that refused each of 27 changed texts; its judge beside
another that takes no root, equal on 40,340 pairs; and the 1,813,044 base pairs of row B145, the nearest number on
each. No CI run starts the program.

`BOUNDARIES.md` is a judge file, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest
before the push. No other file changes. The first table lists the new files with their sha256; the second lists each
changed file with its sha256 before (as the entry above leaves it) and after.

| New file | sha256 |
|---|---|
| `demo/nearest/README.md` | ed1dcad352a6e9dcfb68d6aaf948a528771c887675fb04c2d93c761e4f9b084b |
| `demo/nearest/try_hypot.py` | 0927a6f676838a2af9de1bb496e7169700c3b27d149d4a61b9faa2c15c1f4ee5 |

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 730e4f28ca399374097d3d054be8c6c21c21fd7915392a6a0d2c5e2c9e3dd7cb | a5ac8fbad77fbf6ccf295b646ec233449a03863c6bfc13fc72b999dfcbac214f |
| `docs/engineering/HYPOT32C.md` | 80cddfb44073fc0bec82604ea4cdcb497decead62fbb403e4c0ad13769402998 | 707b3652656e69fb78c16a152c353633acb72de8a44dea217725dc0362b230c8 |

## The documents say each changing fact in one place (2026-12-24)

Under ruling NM-1 (a) of 2026-12-24.
An audit of every public document of the kernel against its sources (2026-12-24, by agents of the authors' model family)
found 410 sentences to repair: 130 said something wrong, 91 left a needed limit out, 78 were unclear and 111 were small
matters. Most of the wrong ones had been true once: a count, a date or a list of folders stood in many files, and a
later landing had changed it in some of them only. So each such fact now has one home, and the other places point to it
or say nothing:

- `THEOREMS.md`: the folders, the statements, the tiers with their axioms, each gate's count, and when each gate ran on
  the authors' host;
- `README.md`: which statement is approved as stated and which is a candidate;
- `docs/GUARANTEES-LEDGER.md`, "Outside reading": who outside the authors has read which statement;
- `docs/engineering/MATHKERNEL-LINUX-CI.md`, "What has run on GitHub": the runs that are cited;
- `kernel/coq/ANCHORS.md`: each freeze list's sha256, who set it and when;
- `kernel/longgate/sincos32c/README.md`: where and how often CRQ_CLEAR was checked.

No statement, proof, plant, gate, checker or workflow changes, and no frozen file. The audit's other findings, on
scripts and workflows, are not part of this change. Every changed sentence was compared with its source by a second
reader of the same model family (READ); that is no proof that none is wrong.

An AI agent that did not know the project then read the new front page as a visitor would. After its report the page
opens with what the project is for and who wrote it, says what each grade means, and says that no speed is measured.

One thing that this file says above, corrected here:

- Note, 2026-12-24, on "DH-4: the DirectX host runner, third version", which says that `s1gpu2.c` stays as Push B2's
  runs ran it: this tree records no device run of Push B2. The device runs of the square roots that it records are the
  earlier study's, of 2026-11-18; the one recorded run with this text of `s1gpu2.c` is the check of `BOUNDARIES.md`
  row B091.

`THEOREMS.md` and `BOUNDARIES.md` are judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to
the new digest before the push. The table lists each changed file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | b0052828bafe45c72e8ab2fb242e526e80daec7f8b0d6e14f5f1dfbd992b351b | f7d58d18d5684c1e94c0f6b3651f734861edda0738e0dc023d9dec382393302c |
| `BOUNDARIES.md` | a5ac8fbad77fbf6ccf295b646ec233449a03863c6bfc13fc72b999dfcbac214f | 5bc70d7406d8cc507897f4824e92c2b6339e54a1b46bfad3be1c6986e942584f |
| `PROVENANCE.md` | b94c6d3ec02527cf80b7d04c588c523589fb35b7ba98b1ddcf207d93ec0187a4 | 96e1ae62f03c223f497a803b9d48f6659efd1b8c4376b5077113419d89d05f08 |
| `README.md` | 604ca075693a7b4df4ba9754dd0befdac03cad42cc4e5b89a3ffce3a43bd6e9f | 0f48be9674396a5d91b862c711fe8ddd3ffb839712f32201237a1b8c6a2c825b |
| `THEOREMS.md` | 26663bfce5d057233fd8e0d4e5a4fec3815058329ab5dd609d0547bdcf1545c1 | 1db803c1a2c017712c230fde7d47d6eb6a71fb5bdbfe43bf3c967700f5bca671 |
| `THIRD-PARTY.md` | 055f0f8d5af9590a1f77bc536a9036d8edd6037075b4e676e6d538d160face33 | 942377ad2d3996c9b617465ece0d93e91648ef8a598499ed2d9723271cc2ed7f |
| `docs/GUARANTEES-LEDGER.md` | 9721d2a348bfd1d44bb59a685623a645e391b9de75bd30827787fd7400029cf8 | 056919875b34409784f32729d97d5233fc6c89cb9de2b69a80fab8bdaff40340 |
| `docs/engineering/BRANCH-PROTECTION.md` | abee739e23a76d3b9f333a754bee066c022a7328920263bd5de4943e024942f1 | 09e77400ae4967dc1e6f58a2cd1127ac75e55b8850f2a03d285ce254a268a7d7 |
| `docs/engineering/DXSQRT32.md` | 1d4894b13f31b15ac3ffc73676cc7faf8f88db2aebe571bc1da2da7ae1e167db | b3049d84c003481ada8790625ce327cd726bb6dd05fad17a719b44170655c08a |
| `docs/engineering/GPU-BIT-EXACTNESS.md` | b1a5e9385a9ee484a9417c0a4607efbe9bab26383f202107224398432bc47b92 | b0c4b7b9698aa3905550265d5f1462a10d5653cad0602abd654119ec603035b4 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 09bd79d8141deee349bc2afbec9c5b8be0d30a871d110664ee3c19d9b7f641db | 0f6b6a1367a25cb0e9a92e5a782f1b779ad82e2fa2be1490a3f5a250e41fb08c |
| `docs/engineering/RAYLINE7.md` | 58b8feade6e9c1818412746a447180c6a3b7749cfde03a5ebc37279f1a112fc4 | 04fbbd4a29a6ee911ccc8a991425c069925ddc65decdec01cb619f98fc0c2bfd |
| `docs/engineering/SINCOS32C.md` | ecfa88e7a703659abe5be037a6df3f179bb0526b738bef4e0728ba676b32195b | 4e917c0e4e7766e7856d321edcb2ade1257ebe1350d8875c765ea6cb0ed1c64a |
| `docs/engineering/SQRT32CR.md` | a5f2cc959a79bbcdf621a3d8d9c97d9724861f35e2a5140358b99a145bb5528b | 4aa296da4827ba4c5d62c0df858a49322c07b4d8a2d781089bf5092355fda7f5 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 34d174c6e0ea12f9e5f08bfe2cd8408a2a63b3294fb1679cfa994d5f75280260 | 2ebbe9f97721794ed52d70074b2f8b12db9f69140ce2b8f6e213e22089fc3286 |
| `kernel/longgate/sincos32c/README.md` | 8eda24a1f16d89285b5a32dfa210bdf11703bfc5a773acf17e89c75d0f59535e | aaf9cb6fa17a0ecddc0c8766cea1c5a96ddeeeabe59c536923b1ee80a71f5089 |
| `kernel/notes/CORRECTIONS-2026-11-16.md` | 73a0e236eec7a8ea1910c546aac3ea8b7669d6dd834bbbf1603d9f443ea6c5ba | 2964abafc068394abf7d0b24ff4682a95f41363175b4ffdd19042e27d8db209a |
| `kernel/notes/FCLINK-TRUSTED-2026-11-22.md` | fcbd50a072cd61cd4eedc75a6b8489575bea0fff9c5b8e17090bfd85890cb912 | d401a590b6fceb99c52ffacc9961577b8b09855ee3eef99b549991a43002030d |
| `kernel/notes/LIMITATIONS.md` | d2fe121f7aa94ae43435a1e12f3efe5df9688964f0dead0dde2d3aaa27d2b5ec | d13a8c444bf2ee5a6cbc2e904e16b9fa0f8a004ec4eee425e022e9ffd8e949bd |
| `kernel/records/INDEX.md` | 49bc83537d4435c06b1b80c49c6b110270786fad1a2cd85678a62428ae52789d | 9407bb35a3c89fc566d6f41563b57bb9f1c2b7d0cceea2ad7ab9dd79043a8835 |
| `kernel/records/rayline7/README.md` | c0c59ab99ebd77f22d858885ba487d247fc5e52e3e29bf4722a45093d80780fb | af49ccdd74eb236289e1000ad1f615ea1fb5e225c5dde6505b802a75cac259ee |
| `kernel/runtime/README.md` | e08569cd911b113191e8ad8ea69f0a3a42a49fa076953c816d5e0a0ab9c738ad | d28d8a3024e3e8213a78b111ae9c1c6f2250478386a2ad361d27698ab46eed0a |

## Checks beside the gate: a reason for each refused copy, nine inventory rows, the examples in CI (2026-12-24)

Under ruling NM-1 (a) of 2026-12-24 by the owner. Checks only: no statement, proof, plant, gate or freeze list changes,
so no folder's anchor changes, and the inventory's digest is the same.

**What each refusal prints, and why.** A gate accepts the refusal of a planted copy when the copy fails in the named
module and a named text stands somewhere in coqc's output (for a copy that compiles: in the answer of the reader of its
assumptions; nine copies of generated files are refused because they are not the generator's output). It prints a part
of that output, but nothing compared it with anything, so a copy that came to be refused at another place, with the same
named text, would have passed. Now:

- `kernel/coq/PLANT-REASONS.tsv` (new) has one line for each of the 359 planted copies of the 33 gated folders: the
  printed end, the random name of the gate's folder written as `*`, and the reason in plain words. The printed ends come
  from the gate jobs of two public CI runs, 51614447978 for `hypot32c` and 50431905892 for the other folders;
- `tools/ci/check_gate_log.py` has a row 16, which fails when a copy has no line, a line no copy, a printed end differs
  or a reason is missing or still open; `tools/ci/verify_records.py` asks each record for 16 of 16 rows; the list is a
  judge file (`tools/ci/judge_digest.py`, the group plant-reasons).

What the reading of the copies found, one line a copy, by six agents and again by three others (`hypot32c`'s ten by
one). Of the 359, 246 change what is claimed: 227 a statement or a definition that it speaks of, 19 a table, a generated
text or a generated file. Six change a step of a proof. 107 rest on something unproved, or on a smaller claim under the
old name. The changed claim is false for 226 of the 246: a program found an input, a number or a line of text at which
it fails, and Coq has refuted 44 of them (`kernel/hardening/plants/PLANT-LABELS.md`). It is still true for 20: eight
have only a blank more, or three words more in a comment, in a generated file, and for the other twelve it is argued,
not proved. The printed end names or shows the change for 276 copies, only follows from it for 82, and has another cause
for one, `sincos32/big-2p22`: Coq stops there at a step that is right in the copy too, since the proof has the old
number written in. Not shown: that a reason is right, since no program compares it with the printed end, or what a gate
leaves out of a refusal, of which it prints 170 characters at most.

**The long gate in the CI judge, and nine rows of the inventory.**

- `tools/ci/judge_digest.py` has a required group, `longgate`: every file under `kernel/longgate/`, whose scripts give
  the verdict of `longgate-sincos32c.yml`. A change to one of them moved no digest before.
- `tools/ci/inventory.py` has five more rows: every script under `kernel/coq`, `gate/` apart, is named under `generated`
  in a `gate.json`, and so is every file of a gated folder that one of four signs shows as written by one; no string in
  a comment holds a comment mark; imports, then scopes, then definitions in each file a statement is read with;
  `Identity.v` reaches every proposition of the statement files; no name hides another file's or a library's, as far as
  the script's two lists of names go. The known exceptions stand in the script with a reason each. A second agent tried
  44 planted changes on these rows: eleven had got past a row and are refused now, and the ten that still pass are named
  in the script.
- `tools/ci/inventory.py` has four rows more, from another agent, repaired after a second one's trial: every key of a
  `gate.json` is a known word, so a misspelt `generated` is refused; each `gate.json` names a planted file; every file
  that a folder's `FROZEN.txt` lists has the listed sha256; and the numbers of gate rows and of plants that
  `THEOREMS.md` gives for a folder, in the forms that the script names, are the ones its `gate.json` gives.

**The counted examples in CI, and a test of `gate5.py`'s own rows.**

- `tools/ci/check_examples.py` with its list `tools/ci/EXAMPLES.txt` compiles again the 57 examples, the 45 refutations
  and the probe of `kernel/hardening/` that `THEOREMS.md` counts, and holds each to its line of the list: its bytes, its
  claim and the axioms it may rest on, one run of coqchk over all of them, and eight planted faults that each run must
  refuse. In the authors' own image, not CI's, on one host, its second run held 35 of 35 rows in 364 s
  (`kernel/hardening/runs/check_examples-run2-console.txt`); the first had failed eight of them, for two faults of the
  script, since repaired. The console names the list by another sha256: three texts that the list looks for in
  `THEOREMS.md` were changed after the run, with the sentence there. `mathkernel-linux.yml` has a job, `examples`, that
  runs the script; the verdict needs it. Neither the job nor the new rows above have run on GitHub: NOT MEASURED.
- `kernel/hardening/gate5/gate5_selftest.py` tests the rows of `kernel/coq/gate/gate5.py`, in the manner of
  `verdandi/mathkernel/F32/gate/gate4_selftest.py`: in the authors' own image, on one host, 27 of 27 cases on copies of
  `cubesum7` (`kernel/hardening/gate5/runs/gate5_selftest-run1-console.txt`). It is run by hand.

**The tests**, on one Windows host with all of this in the tree, before it was joined with the documents of this day
(MEASURED): `test_check_gate_log.py` 176 of 176 cases,
`test_judge_digest.py` 102 of 102, `test_inventory.py` 361 of 361, `test_check_examples.py` (new) 81 of 81,
`test_records.py` 93 of 93, `test_safepath.py` 12 of 12, and `test_workflow_guards.py` 177 of 182: this host's shell
drops the carriage return that the other five plant. Each new case was predicted in a file before its first run.
Three of those files gave cases names that were taken; their predictions stand in further files under free names,
`PREDICTIONS-workflow_guards-10.txt`, `PREDICTIONS-judge_digest-10.txt` and `PREDICTIONS-inventory-36.txt`. Two
sentences in frozen predictions files are wrong and stay: `PREDICTIONS-records-addendum10.txt` names, in a comment,
the cases that fail when `verify_records.py` still asks for 15 rows, and missed 38 of the 41 and named one too many;
`PREDICTIONS-inventory-35.txt` counts 47 planted and 16 honest changes, which were 44 and 22.

`docs/engineering/MATHKERNEL-LINUX-CI.md` and `BOUNDARIES.md` (rows B147 to B151) say what the checks show and what
they do not; `docs/engineering/BRANCH-PROTECTION.md` and `.github/CODEOWNERS` name the two new judge paths. The
workflows, the files of `tools/ci`, the list of reasons, `BOUNDARIES.md`, `THEOREMS.md` and `.github/CODEOWNERS` are
judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest after review.
The first table lists the new files with their sha256; the second
lists each changed file with its sha256 before and after.

| New file | sha256 |
|---|---|
| `kernel/coq/PLANT-REASONS.tsv` | e3de4d9f709c2ae7a77e105975c9ad9ccfaa6456c384a035aca87ff558f17806 |
| `kernel/hardening/gate5/PREDICTIONS-gate5_selftest.txt` | 9dfd4532116b9adbb4422f045a805f82bb38d8e186ace744e2626a7f01c1be2e |
| `kernel/hardening/gate5/gate5_selftest.py` | b15c4b7eb182385a6d22dc6b0b77c6eeeb97639f414d930c71f4dc8e702b5f5b |
| `kernel/hardening/gate5/runs/gate5_selftest-run1-console.txt` | d94d05a844979437afee1dcaf663154045d1b148b81dcdcab427c54670e3fb63 |
| `kernel/hardening/runs/check_examples-run2-console.txt` | 1b2f5f87f247df93a7340684acab7a8fd2e8ef1e785266bc671d95b564d9cb2c |
| `tools/ci/EXAMPLES.txt` | df385f29145180330547676be48dad03246f091ff2fe58d5acd7259294ed8967 |
| `tools/ci/check_examples.py` | 7791ae525c8ef6579cb251ad3cbc3478b8ef14ad4c5c896dff58ea55fe01a959 |
| `tools/ci/tests/PREDICTIONS-check_examples-2.txt` | ffaeeb51721d6953949752e0ed1922ae05aa6d4d9255e97b86df335456ae26c8 |
| `tools/ci/tests/PREDICTIONS-check_examples.txt` | a3cf98ed9ea31e1012a4a14b99b9b884b020a7b85988eaa0c9847bed7afa87c0 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-addendum2.txt` | 696b0f90f76a7dce3701c73b68651b49768c204014e3ca4f059144104b84d102 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-16.txt` | 95af154c5cdaa0ee5da6620f1bbcb25a865774e6935f290be67739166fba02f2 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-17.txt` | 2723be57a7b95ed4de28502b32181a599d4f68f767ddc7d6cdc151c11d9aec7e |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-18.txt` | 04632d4279691b832bfde2b9d7eaa4a788bdcf6a58f3dbeece41e5110deaeb9e |
| `tools/ci/tests/PREDICTIONS-inventory-25.txt` | a35e4079fb766356b36c6b3b852a07f37a57bbfc752eff3e0d8170ed933d2de7 |
| `tools/ci/tests/PREDICTIONS-inventory-27.txt` | 87815cd6ff3f9cc693010b29a4669a50b886d31cdf72efc5d4505d431371fa2b |
| `tools/ci/tests/PREDICTIONS-inventory-29.txt` | f3d571f456cd0d95ac201b2279b1de610823a3d4201a03182986586edec0bb12 |
| `tools/ci/tests/PREDICTIONS-inventory-30.txt` | 634def3cc490e538d3d7a52f85fc8a3db2dc22ba2cbd1e90d600128cde31399d |
| `tools/ci/tests/PREDICTIONS-inventory-31.txt` | 58a2030d6bc34e8108a572c48dfec6669b99739b48d9bce4ab7e8f53d2f89e86 |
| `tools/ci/tests/PREDICTIONS-inventory-32.txt` | f71dc8f4e936881620a30e0ab471cb5349b6b5be0d2ead746482b7d178cb743d |
| `tools/ci/tests/PREDICTIONS-inventory-33.txt` | e700139d763c78d3ca147a52566f28832b0d20d23c6f26babcf3ac3bc27f7e62 |
| `tools/ci/tests/PREDICTIONS-inventory-34.txt` | 972c9c636f6c1fc88feb057161eb6556849d04a2a93139ed92f0507e26a90df2 |
| `tools/ci/tests/PREDICTIONS-inventory-35.txt` | 7e2c33a2e9d3a4f48a86a8aa56d8b42a5ac41b347636f3645f815ec8e5179935 |
| `tools/ci/tests/PREDICTIONS-inventory-36.txt` | 6c403452ff45307ae97308197d52379775eb8d7a0656ebd1c375753dea38a776 |
| `tools/ci/tests/PREDICTIONS-judge_digest-10.txt` | 98db76354531020f7589606a7324440c028ff13a52cd221bcb97293a72c8e699 |
| `tools/ci/tests/PREDICTIONS-judge_digest-9.txt` | e6c94d76a51c8da57b6b8d62f91b2e9e443050d3711d50783aad631c00e4df65 |
| `tools/ci/tests/PREDICTIONS-records-addendum10.txt` | 712f900e5f313423db588f0c75ffbc22d5f0dec5ce61eedfbd653ab8714dd132 |
| `tools/ci/tests/PREDICTIONS-safepath-5.txt` | c617d0efe361fce5f38201b46cdcab0aa0ca39277f3e73bcdb12091914af9a5a |
| `tools/ci/tests/PREDICTIONS-workflow_guards-10.txt` | f1dbb24720e45d4742a1652c4442861ab03e27cf23789c6247ab6377ade73edd |
| `tools/ci/tests/PREDICTIONS-workflow_guards-9.txt` | bbf03df3bbc9b10d3ed9ce158cb10dcbde371560ec62eba632bf881a306a4174 |
| `tools/ci/tests/test_check_examples.py` | 68f1a92fa169c2296e05ffe73a0d95569c85882cad32e6b170c60a7b857d6578 |

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/CODEOWNERS` | 21ac17c32495ae9631d103ae9cac09c8bb1b621b8fd4310fb5aa5c011c43a68a | 3d93e9ea6a3650451cc537fa6dd64e10686913f6e6c68b529016724660c91b5a |
| `.github/workflows/integrity.yml` | 1d3a174c013c8f2eab84cce100bc418bbd8a6cd679b738bda598f85603c3f1aa | 3b0ff28666fe5c3ed917af2146c239d44d032cae75b072427df52139ffb7aa29 |
| `.github/workflows/longgate-sincos32c.yml` | 2b20a29a70243828a17f8fbf834dac9810ce3dad6caa1f0c1235279cf666d6bc | d38b1eb1f3af854ae112adc06a7a04898d7072bca1adcf16e16b67bd156988e3 |
| `.github/workflows/mathkernel-linux.yml` | 838fe0d03af7b17e80b6bd6fa37ac83191508492813d830dd12ae94d9bfb456c | c199512f3863664cabcde68eb27129d2209bf4030209c224f4003e9d85f55a2e |
| `AGENTS.md` | f7d58d18d5684c1e94c0f6b3651f734861edda0738e0dc023d9dec382393302c | bb4515138f8dd765491001db26b8031eafbc9d0ae100593d82fb0250d1a1db1c |
| `BOUNDARIES.md` | 5bc70d7406d8cc507897f4824e92c2b6339e54a1b46bfad3be1c6986e942584f | d3186336b142891ffcff6a53483458a31018d0d0544fd2e46640995f153fe839 |
| `README.md` | 0f48be9674396a5d91b862c711fe8ddd3ffb839712f32201237a1b8c6a2c825b | 85ffa5d4e6caa76b6ce6979e861d9317be032e2fd82882278e8b91d4e970a97e |
| `THEOREMS.md` | 1db803c1a2c017712c230fde7d47d6eb6a71fb5bdbfe43bf3c967700f5bca671 | 09e06b457b7a8bb3573c11da59f67f80d9fc2c59e6ed4236808a63e607902989 |
| `docs/engineering/BRANCH-PROTECTION.md` | 09e77400ae4967dc1e6f58a2cd1127ac75e55b8850f2a03d285ce254a268a7d7 | 613e8b4b29257f88a9d7334c4692aa15d14e5030346213eeefe2e2f7f3a16bc0 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 0f6b6a1367a25cb0e9a92e5a782f1b779ad82e2fa2be1490a3f5a250e41fb08c | 5e9d01a51245dd6fd2fd8ab1a15aa7fa8cec258c9fa62a55969331c2f3f1ffd8 |
| `docs/engineering/SINCOS32C.md` | 4e917c0e4e7766e7856d321edcb2ade1257ebe1350d8875c765ea6cb0ed1c64a | f32f49a65a58f9382dd0572981f8fd2c015e8fc5f26894c3f6a46284327c5b5f |
| `docs/paper/SYSTEM-GUARANTEES.md` | 2ebbe9f97721794ed52d70074b2f8b12db9f69140ce2b8f6e213e22089fc3286 | 65edb4456569a08973b423d937c8a5d2b68f681549c64b8b56e068cb341bddbb |
| `tools/ci/check_gate_log.py` | 410542e51c8d296c5b804ce84688cebb8d1146ecc4342ac2e1c087153d0281f8 | 5fa509567db1efc7f3af933c653990fbe9e977bdeffcfe7d42c94de8452c9512 |
| `tools/ci/inventory.py` | 67e301d4deff492086531822e839f7accfd955f95769a065264eba867dc55db0 | 81808bed52bb1b3ad201bf08f35d96b5a70140addffb47ba107e833e817d6667 |
| `tools/ci/judge_digest.py` | b316cd9b1ae12e54abfe4fd8c496b591a2f0defc4d7d5e80593d12068e186058 | fd0d7044255967eb437c35d29433616fb246d53b1e6e540b98593d3748458a3d |
| `tools/ci/tests/run_all.py` | 793d074760bfd09c90b9582a81cd06326ba3c01f59c52aea08ad64451eb8e6fa | 0b96196c7a59984579698805d48dd0d4de4923c7595512fc56fede830c49b730 |
| `tools/ci/tests/test_check_gate_log.py` | b1d8b3e0ddaeec7d755af216e43daa9b7ac06583193059410088522794c8888b | f87963d8a6d76e07ad8b0076e2554f8580c6cad3b81db363ce96c327318358c2 |
| `tools/ci/tests/test_inventory.py` | f853bda01d1f72f59f5f13ff3d9c34961d710169dda08b3f50e92ca21d1f4b68 | f07473b246fcaad72621e6647064782eeb8ea8102e9dceb1aa98ad82891e2e30 |
| `tools/ci/tests/test_judge_digest.py` | 4a63054b8a1edf38e1a94b80043c15e3a428ef2606eb083bd3947803249f21a7 | 7892e1371e44a732e80132bc6b50dfc52c2f953adbe69736f09b5e0254746650 |
| `tools/ci/tests/test_records.py` | fdf790fb34941640abca8e60cb3038dc526f83244d805f4e9879c1a26cba95d7 | 4781f9834d1948707a1076c7223f0679c28844959d9c8531a32dc69f0984ffa0 |
| `tools/ci/tests/test_safepath.py` | ad819363b453dfddb514553fd8b40841c06337e47757679b2a264ba29ad1a7c5 | f620892e886bd198b28bdff875d62f81ab90f1b64fad9d3ddeb321e044457a7a |
| `tools/ci/tests/test_workflow_guards.py` | 67f96fe05690bed746934a1b1df11427325d6ca84ad6f6f18034bd7ba643b705 | 7c94d8a2d23ae005e207cb5b53c5178b3eefbb58cd80fe9692691caea474e76a |
| `tools/ci/verify_records.py` | c2552d9cfe6cefb202b53f6fe724caf5ac79b2001f77ec1a5dcdd16aef6a79f8 | 34dda19331b0065ec515337bbf7ec4b7eba17c610971ec2f945d55c1eb7ac9a4 |

## A second reading of the public pages: 273 faults found (2026-12-24)

Under ruling NM-1 (a) of 2026-12-24. The pages that the entry "The documents say each changing fact in one
place" above lists, as it left them, and the words of the scripts and workflows that they name, were read again in
eleven parts, but for closed dated notes and for what the pages say of `hypot32c`. The entries of this file,
`demo/nearest`, `docs/engineering/HYPOT32C.md` and the words that the entry before this one added were not read.
Two readers took each part, apart from each other and without
knowing the project, and compared each sentence with its source. Other agents then tried to refute every finding. Of 410
findings 399 stand; they are 273 separate faults, 119 of them found by both readers, and at least one reader called 90
of them wrong or wider than the evidence. Two of the 273 have no correction here. The corrected sentences are in the
files listed below.

What a reader of the project may notice:

- `THEOREMS.md` gives for each of seven more folders (`sin32`, `cos32`, `log32`, `sincos32`, `compose`, `sincos32i`,
  `sincos32z`) the day on which its gate ran on the authors' host and the sha256 of its console, which is not in this
  tree; and its table of successors names CUBICCLASS after CUBICSIGN.
- Many sentences now say what their evidence is: that a number is REPORTED since no record of its run is here, that a
  statement about a gate's own rules was read and not proved, or on which host and day something was measured.
- `docs/engineering/GPU-BIT-EXACTNESS.md` cites two outside texts at their source: LLVM 3.7's language reference, whose
  integer rules DXIL takes over, and Vulkan's extension `VK_KHR_shader_fma`.
- Eighteen of the scripts and workflows change in comments only. `demo/dxsqrt32/gate2.py`, `demo/dxsqrt32/s1gpu3.c` and
  `kernel/runtime/test_fpenv.c` also print other words. No computation changes (compared without comments).
- The second sentence of this file now says that an entry names its ruling where it has one.

What this does not show: that no fault is left. The overlap of the two readers of each part suggests that about 48 were
seen by neither, and that about 30 of them were not met later either (ESTIMATED, by Chapman's form of the capture and
recapture count, which takes the readers as independent; they are one model, so the number is a floor). No person
outside the authors has read these pages for this change.

Seventeen of the files are judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new
digest after review. No statement, proof, plant or freeze list changes, and nothing in `kernel/coq/gate/`. Four other
scripts that are called gates change in their words only: `gate2.py`, `gate3.py`, `gate_crql.py` and `check_fpenv.py`.
The table lists each changed file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/integrity.yml` | 3b0ff28666fe5c3ed917af2146c239d44d032cae75b072427df52139ffb7aa29 | 4d3d354e0eb36f314637e437e3d83752b8eec7a58945052e91bc4eab160fd7d0 |
| `.github/workflows/mathkernel-linux.yml` | c199512f3863664cabcde68eb27129d2209bf4030209c224f4003e9d85f55a2e | d9d723a25f294d75d169012704abfd4ee9a3d2ea07484f89840e23a216c3ea29 |
| `AGENTS.md` | bb4515138f8dd765491001db26b8031eafbc9d0ae100593d82fb0250d1a1db1c | 189161aa2b626b920ad8349cf6940c0b3d5873c917e88aa5c70e0378a12d0840 |
| `BOUNDARIES.md` | d3186336b142891ffcff6a53483458a31018d0d0544fd2e46640995f153fe839 | bf872655b73af5e0b96448a364fb571c5756f89a22dd733ffbe17f98692cd84a |
| `PROVENANCE.md` | 96e1ae62f03c223f497a803b9d48f6659efd1b8c4376b5077113419d89d05f08 | bb96ce8ad5d4510ea184df537267211c2e52751d7b7d993d02b3343dfd65436b |
| `README.md` | 85ffa5d4e6caa76b6ce6979e861d9317be032e2fd82882278e8b91d4e970a97e | 1d25eaa4d087f171f6fd43a9d70cbfbfa01a5d84d780e45c9488fa5c30a5e407 |
| `THEOREMS.md` | 09e06b457b7a8bb3573c11da59f67f80d9fc2c59e6ed4236808a63e607902989 | ddb79b40c8a1e426a953d9e07b73c6b580d7b666795bb733e0fcd439f4e13b13 |
| `THIRD-PARTY.md` | 942377ad2d3996c9b617465ece0d93e91648ef8a598499ed2d9723271cc2ed7f | c5320ad1c0d93485ddbc56bdcd06d6b5e154c2fd1ef9eb376fda9edf57bb15c9 |
| `demo/dxsincos32c/gate_crql.py` | 4d4dae7cb82cf0d9f1e6d6a218a66819bc8cb9c3d9f7a164076d0fb0910afd07 | 3dc85a0d5b587f0669cd6d27babb776926628ba699bb411e18187d17faed82f0 |
| `demo/dxsqrt32/check_g1v3.py` | 0ac9f4c9cd0476b95688ca5f42ad4464c99a8ee9bdd756b67b5887b69b56166f | 190289902ee902b3826a2b72942742d3e32a9a691dbb49353402e85dfeb272a4 |
| `demo/dxsqrt32/gate2.py` | 3e18854939fbce604e0b9673da14da877b34801c37d9e089240c8316b952c4fa | 91a52e8c6a2ce2c423721479caea3eddb97b9a0ddef8efaedf74048a0181dc43 |
| `demo/dxsqrt32/gate3.py` | 6c974ae64a18b5634973961d6672a88a163343022b7593feb143162e0ff1721e | 3b8d79d7af7b6b1a994302ad77b0dddc09a7dec7a8e05e6352ce83e4a6bc2240 |
| `demo/dxsqrt32/ref.h` | 96210526f571f6e4e939b59940314ee172c8bb5bd6712f7c5d3751bc281c16d1 | 0e4c3906e85f93cbde7d32de8342a6aacda355fdb47d011cf938f0b3199a5074 |
| `demo/dxsqrt32/s1gpu3.c` | 1e8e7076dddadad5395c3f868a6a61749903092ee84b957ef6502857965d4d41 | 854611f8cd08d643c5d4a005c468fd535605e75bc70bcc8b2e334272a6244e14 |
| `demo/dxsqrt32/twin3.c` | 0994632fd823f93d8cea8e8d1b6a699d5b94817a8540737164ec51cb425a880e | b31ec3b9ac48bda47c6bde539e04ee12a6a8a55c7393029c2cd00ddebae67716 |
| `docs/GUARANTEES-LEDGER.md` | 056919875b34409784f32729d97d5233fc6c89cb9de2b69a80fab8bdaff40340 | f7d8a799dc84dba426acc1a550d211728b7ef23abb97888208683dd70f1f9990 |
| `docs/engineering/BRANCH-PROTECTION.md` | 613e8b4b29257f88a9d7334c4692aa15d14e5030346213eeefe2e2f7f3a16bc0 | b2e2a148ea7f077a5b768ad737e92fbb094987469c25ea048ef804ba35cd1a99 |
| `docs/engineering/DXSQRT32.md` | b3049d84c003481ada8790625ce327cd726bb6dd05fad17a719b44170655c08a | ad8f20cf912169f57d296315e3edd9166c1bdde79f965809a49c6e45abd92981 |
| `docs/engineering/GPU-BIT-EXACTNESS.md` | b0c4b7b9698aa3905550265d5f1462a10d5653cad0602abd654119ec603035b4 | 95f329c70a358743d6c45709179ee65745f45b92d9a3f52e205a326324192c43 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 5e9d01a51245dd6fd2fd8ab1a15aa7fa8cec258c9fa62a55969331c2f3f1ffd8 | 6eb309658e36d0b12e20d5c1b68a037bc280361af0fd98c827222aa7a870b09e |
| `docs/engineering/RAYLINE7.md` | 04fbbd4a29a6ee911ccc8a991425c069925ddc65decdec01cb619f98fc0c2bfd | 13982a0fab5d5ffe132c92a0b739833857b0feb3770dc8cc669e8bd9839958c0 |
| `docs/engineering/SINCOS32C.md` | f32f49a65a58f9382dd0572981f8fd2c015e8fc5f26894c3f6a46284327c5b5f | c7f029d2e2b3873ffbf9a9bda3d1c9987f4b10f80cc28cd88ebb975ba014dac0 |
| `docs/engineering/SQRT32CR.md` | 4aa296da4827ba4c5d62c0df858a49322c07b4d8a2d781089bf5092355fda7f5 | ab7a492c1c71ea2d2cc47457579ac242944e9006d5dbe030aa1c88fd2ffda2b1 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 65edb4456569a08973b423d937c8a5d2b68f681549c64b8b56e068cb341bddbb | 1ecab0f8691efa40fae81cef5cf8531a5b38d6c1819c550450670374bb9a1331 |
| `kernel/longgate/sincos32c/README.md` | aaf9cb6fa17a0ecddc0c8766cea1c5a96ddeeeabe59c536923b1ee80a71f5089 | d647bd2d68ce2fb0db78b29252d52fb818090392fbf92e14620182f4747f3c25 |
| `kernel/notes/FCLINK-TRUSTED-2026-11-22.md` | d401a590b6fceb99c52ffacc9961577b8b09855ee3eef99b549991a43002030d | 52d1bfb69e08696ceace22b5526b34903e7fb56f0f14f3ec5676b4b6437c2287 |
| `kernel/notes/LIMITATIONS.md` | d13a8c444bf2ee5a6cbc2e904e16b9fa0f8a004ec4eee425e022e9ffd8e949bd | 714368eaadaa335376c1f8d9b256da210030ab13711ce40c4a59c6c151541796 |
| `kernel/records/INDEX.md` | 9407bb35a3c89fc566d6f41563b57bb9f1c2b7d0cceea2ad7ab9dd79043a8835 | 2d3129246e6e8d1f333b2ae94168956b356487cf05248dfff767b89427c4aac9 |
| `kernel/records/rayline7/README.md` | af49ccdd74eb236289e1000ad1f615ea1fb5e225c5dde6505b802a75cac259ee | 36dccc782c0d63c765be6e87130dbe0fef114a819fbcb6e35c45576a569cba2e |
| `kernel/runtime/README.md` | d28d8a3024e3e8213a78b111ae9c1c6f2250478386a2ad361d27698ab46eed0a | 3aa18c776f7d6152ad3cb7dfda5e18afae9e9284a20a246089072255db1eb8f1 |
| `kernel/runtime/check_fpenv.py` | 61dc8ffbe3f9540bfc98404917f8f0331c1c77eac7ca3731a2b3813f99c5b12e | ca366aba2771faaa56582a4506bcb222561c028015fc15a276ae52dafe4b2026 |
| `kernel/runtime/test_fpenv.c` | 94a0eecef5ecc6b3415ccb5fcd2df34d720df821f41da45c59a1318146a70e01 | 2557587dc4c00b2b9b29cbe5aaef771d24bc4d1cc210f20337d0755f64663aec |
| `tools/ci/check_gate_log.py` | 5fa509567db1efc7f3af933c653990fbe9e977bdeffcfe7d42c94de8452c9512 | 581d123ab1fa0fb04a4af52d3fb21a98537e311e0db1c7e61a8801d3d1373931 |
| `tools/ci/drift.py` | 730eddcd21f011f888cf81489d57790611fb78eee70b847de9983d0dff506ce8 | 192f87332e139f58c9532e182995afdfa1540e49ad36f4a33721c9deb283f467 |
| `tools/ci/inventory.py` | 81808bed52bb1b3ad201bf08f35d96b5a70140addffb47ba107e833e817d6667 | a96baf5b76e9bd3932f3382908556656a32363f23807edf5256b6b7b88078643 |
| `tools/ci/read_audit.py` | ac1747cc03c28251f44dad31b5fc901617d128f82e9c7d46786359635951ff02 | 9d466032e74462f9708fa14f78b5fbde6cd5c66e967b588b9b1e0e84bce20269 |
| `tools/ci/run_record.py` | e65a0844da1ad01cb96b037a63d4fe3fa173f21ab4ac9494c5daa47ea57a94c3 | 64994c79e6cb5a71c0cfcef6c6fdea6bb20d79431db80f30a6ae52bfde504ddc |
| `tools/ci/tests/test_check_gate_log.py` | f87963d8a6d76e07ad8b0076e2554f8580c6cad3b81db363ce96c327318358c2 | 9c66dc3285fddf115dc14fab0e07f6038d5a993152f6d397fea92e77b3d9114e |
| `tools/ci/tests/test_inventory.py` | f07473b246fcaad72621e6647064782eeb8ea8102e9dceb1aa98ad82891e2e30 | 6c252363a24a368860d8ac588e8b6f52afcb38ef19751150dcc00e4acfddebd7 |
| `tools/ci/tests/test_records.py` | 4781f9834d1948707a1076c7223f0679c28844959d9c8531a32dc69f0984ffa0 | a7b4c25fa07b735873076ce7b94fcf7e13d9e9b41af28c227139c32ed163c209 |
| `tools/ci/tests/test_workflow_guards.py` | 7c94d8a2d23ae005e207cb5b53c5178b3eefbb58cd80fe9692691caea474e76a | 15e054cce23ff7eeba511d8a9818baa9545b5f55ee3c58d83cb01e8590410f4f |
| `tools/ci/verify_records.py` | 34dda19331b0065ec515337bbf7ec4b7eba17c610971ec2f945d55c1eb7ac9a4 | 783f533539f6117e594e22ff33e1b20e456b46bebf86c5a4ba8594d8d049f2cf |

## What others did before: the texts on earlier work, read again at the sources (2026-12-24)

Under ruling NM-1 (a) of 2026-12-24. Most of what these pages said about earlier work had been written from search
results and summaries. Ten readers opened the sources: papers, manuals, and the files of programs and proofs at named
versions. Three others tried to refute what they wrote, and one joined the texts. All are agents of one model family.
156 passages in the nine files below are new.

What a reader of the project may notice:

- Thirteen sentences were wrong. Seven gave a false fact: of Coq's own list, two guard-checker bugs reach version 8.20.1
  and not three (section 5.5 of the paper and row B001 of `BOUNDARIES.md`); five are in rows S2, S6, S8, P2 and P5 of
  `docs/engineering/DXSQRT32.md`, and one is in `docs/engineering/RAYLINE7.md`. Six said that nothing had been found, or
  called a work the nearest, where there is more: rows S3, S4, K6, P1 and C1 of `DXSQRT32.md`, with the records of the
  searches behind them, and one sentence of `RAYLINE7.md`.
- 117 works and programs are named that no page named before (counted by a list of names; two parts of one library count
  as two). For most functions here they include a machine-checked proof by others that says as much or more; the table
  in `README.md`, "Prior art", says which.
- `DXSQRT32.md` has one more grade, READ (source), for a text that was opened itself. Its records of searches that found
  nothing stay, and seven of the fourteen say what was found since.

What this does not show: that no earlier work is missing. None of the proofs and programs named was run for this change.
Some papers were read in their abstract only or at second hand, as their grades say. Several of the projects are of 2026
and change often; they were read on 24 December 2026.

Two of the files, `BOUNDARIES.md` and `THEOREMS.md`, are judge files, so the CI judge's digest changes, and the owner
sets MK_ANCHOR_CI to the new digest after review. No statement, proof, plant, gate or freeze list changes. The table
lists each changed file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | bf872655b73af5e0b96448a364fb571c5756f89a22dd733ffbe17f98692cd84a | 3109c1b23a9cea2b832f64833b33570dfb9f9bf9791e3436b5d3c0a466ce797e |
| `README.md` | 1d25eaa4d087f171f6fd43a9d70cbfbfa01a5d84d780e45c9488fa5c30a5e407 | 6f5cc862b7705104fda10d63c4dac9a1cbf25bf3ff744031fd533545c60b2049 |
| `THEOREMS.md` | ddb79b40c8a1e426a953d9e07b73c6b580d7b666795bb733e0fcd439f4e13b13 | 8be5d7d8003ab0cd6355a37f1d3b297a4ef86057bf1b6001c1cbec57231b099c |
| `docs/engineering/DXSQRT32.md` | ad8f20cf912169f57d296315e3edd9166c1bdde79f965809a49c6e45abd92981 | 9085e0d92529b3dc7169281dc8601de9cea80f068dd7b693009ec0123534176c |
| `docs/engineering/GPU-BIT-EXACTNESS.md` | 95f329c70a358743d6c45709179ee65745f45b92d9a3f52e205a326324192c43 | ab50046d66f2b0801185d38d5fa0b20c1c1b842b88fc63633dc444e289e3b636 |
| `docs/engineering/RAYLINE7.md` | 13982a0fab5d5ffe132c92a0b739833857b0feb3770dc8cc669e8bd9839958c0 | 01d3613d7aecb1304575680076d041ad052531e33a47738869d8ea940ffda8d7 |
| `docs/engineering/SINCOS32C.md` | c7f029d2e2b3873ffbf9a9bda3d1c9987f4b10f80cc28cd88ebb975ba014dac0 | 1d5d4f590c432d86416b47c2dc218e5832bf670c5ec95b62d6ff394f773b462c |
| `docs/engineering/SQRT32CR.md` | ab7a492c1c71ea2d2cc47457579ac242944e9006d5dbe030aa1c88fd2ffda2b1 | 926186330d6d8879bad3f13073bc6aa3a09c5267f1d30097c4891dbc78436f5a |
| `docs/paper/SYSTEM-GUARANTEES.md` | 1ecab0f8691efa40fae81cef5cf8531a5b38d6c1819c550450670374bb9a1331 | 6bff5601ed933076c6fa05940b7d901a9f3a526785f964785a43b1e02ed73aeb |

## The runtime guard refuses x86 where x87 may compute, and its gate knows its command line (2026-12-25)

Under ruling NM-1 (a) of 2026-12-24. This entry and the four after it correct faults in public programs, scripts and the
commands that the documents give. Ten agents of the authors' model family used five parts of the tree as a hostile user
would and ran what they suspected; five others repeated the findings, refuted what did not hold and repaired the rest;
one more joined the repairs. Five readers then tried to break the joined repairs and found 37 faults, most of them
small; another repeated all 37 and repaired nearly all of them, and the lead of the work read each repair. No file on a
freeze list, no sealed file and no registered record changes: most of what such a file's own text leaves out or gets
wrong stands in a note now.

The runtime guard, `kernel/runtime/`:

- `mk_fpenv.h`: refuses x86 where x87 may compute, so every 32-bit build by Microsoft's compiler, every 32-bit build
  with SSE and without SSE2, and clang's `-mno-sse2` on x86-64; before, Microsoft's default 32-bit build and clang's
  builds of the other two kinds passed, and the check said 0 beside results computed in x87. On ARM targets it refuses
  `-funsafe-math-optimizations`, which clang announces there. It links from C++. Its sentences on contraction with GCC,
  on `FLT_EVAL_METHOD` 16 and on ARM64 are now so;
- `mk_fpenv.c`: the probes are a function of their own, so the canary sees `/fp:contract` of Microsoft's compiler; MXCSR
  is read in 32-bit x86 builds too, where an unmasked exception ended the program inside the check or went unreported;
  on AArch64 the exception flags are put back as well; it compiles after `windows.h`;
- `check_fpenv.py` and `test_fpenv.c`: a command line that the gate does not know is refused; before, `--cc=NAME` was
  dropped and the gate held for a compiler that it never ran. A header that accepts x87, or a part of fast-math that the
  compiler announces, fails the gate. On a processor that cannot fuse, the plants that need it are skipped by name;
- `kernel/runtime/README.md` and `docs/GUARANTEES-LEDGER.md`: what this version was measured to do.

What ran (MEASURED, 2026-12-25 UTC, one x86-64 Windows host, clang 22.1.8, this tree): `check_fpenv.py --cc clang` held
with 23 of 23 rows, and in a Linux container on that host `--cc gcc` (GCC 14.2.0) with 23 of 23; two planted faults that
change nothing on this processor are skipped by name. Not run: this version on AArch64, on GitHub's runners, with
Microsoft's ARM64 compiler, or on processors without fused multiply-add.

`check_fpenv.py` and `test_fpenv.c` are judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI
to the new digest after review. The table lists each changed file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `docs/GUARANTEES-LEDGER.md` | f7d8a799dc84dba426acc1a550d211728b7ef23abb97888208683dd70f1f9990 | 15dab79b782eab7e7f6b60021f65c2cf9a2eda6d977cb94b04bf0dbe706b974f |
| `kernel/runtime/README.md` | 3aa18c776f7d6152ad3cb7dfda5e18afae9e9284a20a246089072255db1eb8f1 | 44ce7460489f6de9685ff84ab5733914fec6a845d547436e188d2468c99ebc2e |
| `kernel/runtime/check_fpenv.py` | ca366aba2771faaa56582a4506bcb222561c028015fc15a276ae52dafe4b2026 | 74723d830114bcf0a002369695fceda67d9c1bb7b1e1c5f299b9069555192446 |
| `kernel/runtime/mk_fpenv.c` | 3e4648d8e6ff21f1ed0edf96d8bb4fe960add0a006bdcabf5379797e4c339ab8 | 37722fafdbbb7a3917eed02882034f208ace71d56f256c0e203819ef5ccafb2f |
| `kernel/runtime/mk_fpenv.h` | 557b11e177c684c863baeddb3c9768e003d3e176ee88b92ef2ccab42c884d836 | c8e5c9e5f6042fab43c921001967f87fd4183a76a0caa9f9eaf9a7d888fc503f |
| `kernel/runtime/test_fpenv.c` | 2557587dc4c00b2b9b29cbe5aaef771d24bc4d1cc210f20337d0755f64663aec | de6aa5938a327e0a2bf93e1efe263b239a1c810665066c40407b11ecbae4d945 |

## The shader gates compare the kernels' blobs, and their programs refuse a command they do not know (2026-12-25)

Under ruling NM-1 (a) of 2026-12-24; the second of five entries, see the one before. The shaders, the pinned lists, the
recorded blobs and `s1gpu2.c`, the second version of the device runner, keep their bytes.

- `demo/dxsqrt32/ref.h`: refuses x87 arithmetic, at the compile or, for clang without SSE2, at the start. With the x87
  at 64 bits 2,049 of 8,323,327 patterns tried gave a neighbour of the right value;
- `twin3.c`: a thread that does not start refuses the run; before, its inputs were left out and the line said PASS;
- `gate2.py` and `demo/dxsincos32c/gate_crql.py`: the pinned lists count operations, so a changed constant passed. The
  check now also compares the kernels' blobs with the recorded ones when DXC is release 1.8.2502.11, and says so when it
  is another. A header beside the shaders that is not the kernel's, which DXC would take, is refused. A row that expects
  a refusal names the rule it is for. The lints find a function without FN, one with brackets two deep between its own,
  and in `gate2.py` a second function of a name that the header defines for C alone. Two rows of `gate_crql.py`'s
  self-test run the check's own steps, so a check without them fails its self-test. Each row compiles in a folder of its
  own, so two runs with one run name do not read each other's blobs. A misspelt command line ends with exit 2 and no
  verdict;
- `gate3.py` and `twin3.c` name the new sha256 of `gate2.py` and of `ref.h`; `blob_check4.py` runs in a folder whose
  name holds letters outside ASCII;
- `s1gpu3.c`: a word it does not know, or in the wrong place, refuses the run, also `--warp` joined to the word before
  it and a number with something behind it; before, such words were dropped, `--warp` among them (of a number, only what
  stood behind it), and the run went to the hardware. `time` wants verify's own line for the blob on this machine.
  verify and paths print the sha256 of the blob they ran. info asks for the shader model from 6.15 downward. The
  adapter's name fits its buffer. Its refusal to start, like `twin3.c`'s, names the x87's precision beside MXCSR.
  `--nobarrier` resolves only the two timestamps it wrote;
- `kernel/coq/sincos32c/NOTE-crql-2026-12-24.md` (new) and a sentence in `docs/engineering/SINCOS32C.md`: `crql.h` with
  a 16-bit `int`, the names it leaves defined, a float handed over, the older shader compiler;
- `docs/engineering/DXSQRT32.md`: four things to know when using the frozen header, model check and script.
  `GPU-BIT-EXACTNESS.md` and `SINCOS32C.md`: what the counts do not see, and the comparison of the blobs.

What ran (MEASURED, 2026-12-25 UTC, one Windows host, DXC 1.8.2502.11, this tree): `gate3.py check` and `gate_crql.py
check` pass, their self-tests hold with 8 of 8 and 18 of 18 rows, and `blob_check4.py` holds with 11 of 11. Nothing ran
on a graphics card for this entry, and no other release of DXC.

The first table lists the new file with its sha256; the second each changed file with its sha256 before and after.

| New file | sha256 |
|---|---|
| `kernel/coq/sincos32c/NOTE-crql-2026-12-24.md` | 8f7345dfc6c57b38a0ff7a8eb7b0d7527a303b5549237cffa28561410fc42064 |

| File | sha256 before | sha256 after |
|---|---|---|
| `demo/dxsincos32c/gate_crql.py` | 3dc85a0d5b587f0669cd6d27babb776926628ba699bb411e18187d17faed82f0 | 733b1313e5fdc02b2dc4496f850bfccdfa4647c7699a416c72597f293cbda6cd |
| `demo/dxsqrt32/blob_check4.py` | 164197df97e12457bc4cca3d1a290a4fdeb3b79e94542c96dc12be853e40f435 | 4d654417d7afb6e452f0f066863ca2759c88080310ba791db5069b01377c9b72 |
| `demo/dxsqrt32/gate2.py` | 91a52e8c6a2ce2c423721479caea3eddb97b9a0ddef8efaedf74048a0181dc43 | 493f07b2ace48b93e72451c934f043720ac8e9a69d1ca143170d993fd00671c1 |
| `demo/dxsqrt32/gate3.py` | 3b8d79d7af7b6b1a994302ad77b0dddc09a7dec7a8e05e6352ce83e4a6bc2240 | 27d7f43a3f55bd0163f32236d3b1cc768b4e1ce7a72836bf42f07e2ed4575543 |
| `demo/dxsqrt32/ref.h` | 0e4c3906e85f93cbde7d32de8342a6aacda355fdb47d011cf938f0b3199a5074 | 6e0e6712839378ac79b0ece4808bfd93277ea3c821d5f0a7b6b7d455f39b8c94 |
| `demo/dxsqrt32/s1gpu3.c` | 854611f8cd08d643c5d4a005c468fd535605e75bc70bcc8b2e334272a6244e14 | 77736f213c64858481d61a9ebbea05257a906ea0ef8497c07619363961ad7c91 |
| `demo/dxsqrt32/twin3.c` | b31ec3b9ac48bda47c6bde539e04ee12a6a8a55c7393029c2cd00ddebae67716 | 7661095bada121d339c1cf9c56531c7f40b408a93a75e025f0c17b9a98f4d478 |
| `docs/engineering/DXSQRT32.md` | 9085e0d92529b3dc7169281dc8601de9cea80f068dd7b693009ec0123534176c | 9ec641b1b9f2cb0f80c19c713e729db28cef127e5a70367093531d579d0577dd |
| `docs/engineering/GPU-BIT-EXACTNESS.md` | ab50046d66f2b0801185d38d5fa0b20c1c1b842b88fc63633dc444e289e3b636 | df8c4a72ccfc9ac4b1de0574e5f0134860499f37db686d618e26be70ba517dfe |
| `docs/engineering/SINCOS32C.md` | 1d5d4f590c432d86416b47c2dc218e5832bf670c5ec95b62d6ff394f773b462c | 809ea987c1b877c7b704defda831d47ae8b58f85f506ffbc21503165e8e4a7aa |

## The long gate's split check reads the whole output, and notes stand beside files that stay (2026-12-25)

Under ruling NM-1 (a) of 2026-12-24; the third of five entries. The kernel's own scripts:

- `kernel/longgate/sincos32c/check_split.py`: the row on axioms reads the whole output with the gate's own reader;
  before, it read as far as the first line that is no axiom, and Coq's "logic is inconsistent" after it passed. A
  console that names no Coq version, a negative test ended by a time limit, and a missing folder no longer pass or end
  with a traceback;
- `kernel/hardening/features/`: `feature_row4.py` without `--list` refuses a file that is no `.v` file; before, a freeze
  list given there was scanned as if it were a source, and held. `identity_check.py` and `identity_check2.py` end with
  exit 1 when a file differs; before, with 0.

Notes beside files that keep their bytes:

- `kernel/coq/orl/README.md` (new): how to run the modes of `emit.py` and `emit2.py` that no gate runs, in a copy
  outside the tree; that the hash in the sweeps' last line is the C text's, not the program's; the numbers of inputs to
  compare; what a log that was cut makes of later runs; the names that `sweep.exe` knows;
- `kernel/longgate/sincos32c/README.md`: the long gate's tree goes outside this repository, and how to tell a good run
  of `lg_in.sh`, which ends with exit 0 whatever failed: its two controls must end with exit 1, which a time limit does
  not give;
- `kernel/records/rayline7/README.md` and `kernel/records/INDEX.md`: running the sealed files again; what rayline7's
  sweep notices of its output file; the flags with which `ib32_caller.c` must not be built; which runners are for
  Windows; the build line of `sweep_fc2.c`.

The changed `check_split.py` was tried on made-up consoles only, by its new test, `tools/ci/tests/test_check_split.py`;
its first real one is the next long gate's. `check_split.py`, the README beside it, `feature_row4.py` and the four files
of `tools/ci/tests/` are judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new
digest after review. Nothing in `kernel/coq/gate/` changes. The first table lists the new files with their sha256; the
second each changed file with its sha256 before and after.

| New file | sha256 |
|---|---|
| `kernel/coq/orl/README.md` | 017fa07ac0b6f575806ee615204f61916d3598c6a697c21cee229cad46de0e5c |
| `tools/ci/tests/PREDICTIONS-check_split.txt` | 39017f388d8dcbf0531e4f1a11587d4a642c53257d1ed20026f8cec58858d893 |
| `tools/ci/tests/PREDICTIONS-row4-addendum5.md` | 8ceb0aa59f84db205f8a99aa26fea6f967adcea0b104f242a039c9a09f08bd6e |
| `tools/ci/tests/test_check_split.py` | cec5c3675842b7cd5046a6e5026929394c304eb65d1421b9cafa99d0272d6651 |

| File | sha256 before | sha256 after |
|---|---|---|
| `kernel/hardening/features/feature_row4.py` | 8bc817c866f8912c30c2ca357e5f4c3ecbe535ce380f89dc1859081ecf4e5262 | ee93eb7b6337e76f4d46614115407a557bd8abb5d433dd32c40a17bd9f8eb379 |
| `kernel/hardening/features/identity_check.py` | dce524a0c69e5127392d22d047329da2a955d0e7243e19644967853fc3f62298 | e97d22faff3d99c71484e851bb100cd48c9fb4b87ee11f0080f8ae87d0db4641 |
| `kernel/hardening/features/identity_check2.py` | f8897ff7b734784eb5632e64c498a1ceb1e23446908e5725f41bdd2bf536dbf0 | 1f51e29c4134dbb352567da6d78f7e26466900eb00bd01681395a93568258d20 |
| `kernel/longgate/sincos32c/README.md` | d647bd2d68ce2fb0db78b29252d52fb818090392fbf92e14620182f4747f3c25 | 67c63e117be1db1d97719887e713a3a9a62bf2b759fe2d131693ce9e73d78d77 |
| `kernel/longgate/sincos32c/check_split.py` | 853f8439d29cb25c36f5a1b182060c0995de89311baa0699966544ce9a051a69 | 07ff97d67633118cb7915738190b1a8dca1fe3705d37bd0e099b25157ad5ec12 |
| `kernel/records/INDEX.md` | 2d3129246e6e8d1f333b2ae94168956b356487cf05248dfff767b89427c4aac9 | 57870ffcb2e86f9150dc6b0ce4b5c0a8c20acce456a8c58aa49a86a73bbfc3fd |
| `kernel/records/rayline7/README.md` | 36dccc782c0d63c765be6e87130dbe0fef114a819fbcb6e35c45576a569cba2e | 8b7659ccd5ea28870570a8a143faf0d26daa3aed6f42dc6e6d68df6f62f15cbd |
| `tools/ci/tests/test_feature_row4.py` | fb64dc94562bafc44d3db57028d6550a92fca97a9fb68a315229dfc86207b45f | 4f8d3842236fb3c8251fd8319ce899f6f5baf82b343d2d4e9c60136611090d0f |

## The check scripts of tools/ see what a reader sees (2026-12-25)

Under ruling NM-1 (a) of 2026-12-24; the fourth of five entries. Each fault below was shown by a run of the old script.

- `tools/check_manifests.py`: a new row, M5: the tree is what this file says it is now. Before, an added file that was
  gone passed, and so did a file put back to older bytes that some row still named. Build folders are left out by their
  place, not by their name alone; a link is read as the path it holds; a git worktree holds. The classification sections
  are read as a reader sees them: a row inside a comment and a line with a bar that is no row fail, an arrow in a
  sentence does not. A row may have words in round brackets after its path and its sha256 in backticks. `PROVENANCE.md`,
  this file and the manifests need no row, so a re-pin does not turn M5 red. A folder without manifests and a file that
  cannot be read end with a usage line or a verdict;
- `tools/ci/drift.py`: the same reading of the sections, and a re-pin note that does not parse fails, also behind a
  list's number; the original's own objects and parents are read, not those that a clone puts in their place
  (`refs/replace`, `info/grafts`); a message prints `<root>` and `<origin>` for this computer's paths;
- `tools/ci/check_boundaries.py`: a heading is read as GitHub shows one. Before, a row whose marks stood after a blank
  was not read, and a line such as `#x` ended a row. A path counts only as its folder spells it, so Windows and Linux
  give one answer;
- `tools/ci/run_record.py`: "no tracked file differs from HEAD" also compares each file's bytes with HEAD's. Before, a
  changed file that git diff does not name (marked assume-unchanged, its line ends converted, its size and time as
  before) got a record;
- `tools/ci/read_audit.py`: a file that C code opens by its name (`sqlite3.connect`, `ctypes.CDLL`, an extension module)
  is a read too; before, the audit held over such a read of a file that nothing binds. sqlite's own reading of a name is
  followed (a `file:` address, a `%00`, a path object); a named pipe is no file and is not opened. A run stopped at its
  limit is waited for 30 seconds more, not until its last child ends. It works from a virtual environment on Windows;
- `tools/ci/check_toolchain.py`: the expected file must name real values; before, "failed" or an empty value on both
  sides held. Its output is UTF-8;
- `tools/ci/check_gate_log.py` and `check_sweep.py`: a count of thousands of digits, also in the sweep program's own
  output, is a failed row or a usage error, not a traceback. `verify_records.py` and `run_record.py`: an object of many
  keys is read in one pass; before, 511 KiB of them took 50 seconds;
- `judge_digest.py`, `check_gate_log.py`, `check_toolchain.py` and `read_audit.py`: `--json` with the name of an input
  file is a usage error (for `check_gate_log.py` the log and the expected-libraries file, not the files it reads under
  `--root`); before, the input was written over and the script held;
- `tools/ci/tests/`: a test for `check_manifests.py`, which had none, a case for each of these faults, and more for
  faults that the tests did not notice when they were planted in the scripts. Each case was predicted before its own
  first run; for most of the 22 that came from the second reading a reader had tried the form by hand, so the outcomes
  were known. `PREDICTIONS-drift-3.txt` keeps its bytes: it names 14 cases that fail on the script as it was, and 15 do.
  The read audit's case a68 is retired, as `docs/build/` is read now;
- `tools/assemble.py`: checks the freeze lists of the fifth form as well, and refuses a list's line that it cannot read
  and a source's path with `..` in it. The import is not made again.

Three files that earlier entries changed have their present sha256 there in a sentence only; the last table gives it as
a row, as the new row M5 asks, and a fourth file's row once more. They do not change now.

What ran (MEASURED, 2026-12-25 UTC, one Windows host, the tree of this landing): all 17 test files of `tools/ci/tests`,
each for itself, three at a time, in about 35 minutes. Sixteen held, 1,673 cases in all; `test_workflow_guards.py`
failed 5 of its 182, as predicted, since Git Bash drops the carriage return that they plant. Nothing of this has run on
Linux or on GitHub's runners yet.

The scripts of `tools/ci` and their tests, and `tools/check_manifests.py`, are judge files, so the CI judge's digest
changes, and the owner sets MK_ANCHOR_CI to the new digest after review. The first table lists each new file with its
sha256; the second each changed file with its sha256 before and after.

| New file | sha256 |
|---|---|
| `tools/ci/tests/PREDICTIONS-check_boundaries-4.txt` | bf8b0f049cb6eeffcc7ee174800a6f8d554ae5adc0211a0ae9bb85965c33aa2b |
| `tools/ci/tests/PREDICTIONS-check_boundaries-5.txt` | a145ae7ea452467feb2ff8af162b5a9ac82097f56a3ab68f069ca642e0b91c08 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-addendum3.txt` | 2cb822228a196aca431590c0948f243845085fb677fb880fcb47ee32fb4a3b9f |
| `tools/ci/tests/PREDICTIONS-check_gate_log-addendum4.txt` | 6012f4f37c2a26352b93f57722da71c510db7cf93ce47d325afae98849f12f41 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-19.txt` | b6fdf91556e1e6026b0c1d343a30759eb2341e2497fac731e27dfbc9b5d2e865 |
| `tools/ci/tests/PREDICTIONS-check_manifests-2.txt` | 9e0b1f357da907b5ba7dbedcac8b4bfd04e29ffddb5f5bac68fe19c7e2f1cb4d |
| `tools/ci/tests/PREDICTIONS-check_manifests-3.txt` | 0225fdfbdf223f467a68c6f6fe7b59af5df4a3e07cb35083a75685b68252a91a |
| `tools/ci/tests/PREDICTIONS-check_manifests.txt` | e22a25977bc1a7c6ec383c5cea2ae62c8a20e6bdc9f1ac6d4ff2a6e565560da2 |
| `tools/ci/tests/PREDICTIONS-check_sweep-2.txt` | 849987bccabd13f1c268f25253162a876824ccab67699515ff60ccd590887335 |
| `tools/ci/tests/PREDICTIONS-check_sweep-3.txt` | b4ebbdf6c2a17ee37e1f92be8d2ed576124c3e4ab4ea20a60c55ace92fcf7616 |
| `tools/ci/tests/PREDICTIONS-check_toolchain-5.txt` | b06514b6c6273e3e06cee3d9c9123955408e48f5c8eb985d2f99d3ecd37ae197 |
| `tools/ci/tests/PREDICTIONS-check_toolchain-6.txt` | f8e5965b5320c5e1880ce8b6349946636db2e055c908ab462d9d576e7c44b253 |
| `tools/ci/tests/PREDICTIONS-drift-2.txt` | ce51387330ccfcde1d5a5f1154fd9c8f409d9241832e557153a463bab8205709 |
| `tools/ci/tests/PREDICTIONS-drift-3.txt` | 7b0171b57f4e95953f174e7a7a9c5c6b62562e0af58d8c30bfe01ecdf1c60856 |
| `tools/ci/tests/PREDICTIONS-drift-4.txt` | 79eb2e88b7f9b92dd747215ba811b40a7737dd426334399ffac191bf69fd8d35 |
| `tools/ci/tests/PREDICTIONS-judge_digest-11.txt` | 5cb4a4171ad8cbd716551aa9b3d386aba1f30f83088e86e242e8795f1be38523 |
| `tools/ci/tests/PREDICTIONS-judge_digest-12.txt` | adb8a222cf1326d7835fdd7809f2000a662c6658d918a6f59a6e321f2ee9ba10 |
| `tools/ci/tests/PREDICTIONS-read_audit-10.txt` | 853e5bdd606b4b0576e56937a2ecfdc438709d0478042dc1bf29599525830344 |
| `tools/ci/tests/PREDICTIONS-read_audit-11.txt` | 771d8e95e29842ace849abaff4b5fdb0529f5a0152f4f6fedf2aa87acae8f7fd |
| `tools/ci/tests/PREDICTIONS-read_audit-9.txt` | 2885a21a02aef5050583a5c144f59a7c30ff99b67e5fef4f892327ea961e3d33 |
| `tools/ci/tests/PREDICTIONS-records-addendum11.txt` | 4090844d77af5af9f523c822fceb2b68434905ed91bd50a8b354a66c88c5d22d |
| `tools/ci/tests/PREDICTIONS-records-addendum12.txt` | 39d7089729f61288878cf22a73c405d3d925cfd50614febbd232c2fb5a412faf |
| `tools/ci/tests/test_check_manifests.py` | 2aaf977d9b62ffdf74991513498f280787774c5855485448d9a72f702966599b |

| File | sha256 before | sha256 after |
|---|---|---|
| `tools/assemble.py` | baf893704bcdd14b89b3f47eb0d6882b0ebcec2df411cd02c552fb470dc5c727 | 750570948295e4ab7b56f6206ec7ab2c63deca8f3dcfd57f9f520cf85758a2e1 |
| `tools/check_manifests.py` | eec017fd3ef7e103b50b582735bf8f99db75bda46200a5bff6de47b6e49f8c77 | 9e185d083799f1f8e2f2f8826b45b695e004e64f8eb8a25e8876912a6b7148a5 |
| `tools/ci/check_boundaries.py` | a3226def623b1821f464c7d4eebb2a7de4e7cf49d39f34056b8ec1d87da5775b | 61fdb5bea52c6e273a9a3299a54cab1c8ea8e639c6b502dd140a1caeb1cdf5f4 |
| `tools/ci/check_gate_log.py` | 581d123ab1fa0fb04a4af52d3fb21a98537e311e0db1c7e61a8801d3d1373931 | 055a9caf5e9ee5e257765140d56ec6572941a45c2c5807a6101faa2a54df2588 |
| `tools/ci/check_sweep.py` | e64848863c6e00ab77ba020e4f67e63a1d6ed51d4fdf4a3af7e7eb82c5a2ce0a | 39ff9f850e7f50b139153c61b4549fb98d5b951e86c09bf09d615db084fc1369 |
| `tools/ci/check_toolchain.py` | 741ff2471a9823ccf45729ac01a6e7b130f2b6f05bd36c8c05d0f69994ee517d | d9122071b1b264c5862ad0e2dd056df24305b7e1b5cccb7a762e27b59a8af87d |
| `tools/ci/drift.py` | 192f87332e139f58c9532e182995afdfa1540e49ad36f4a33721c9deb283f467 | 43cd4d70b05d9bc56b1e30d010d89c9285de5a81fd4e12233fb9ab9b00c36653 |
| `tools/ci/judge_digest.py` | fd0d7044255967eb437c35d29433616fb246d53b1e6e540b98593d3748458a3d | 09275a70b6f591b7264eb858c113ccb1fd7b8637cc2665dc14ca986a0595acc9 |
| `tools/ci/read_audit.py` | 9d466032e74462f9708fa14f78b5fbde6cd5c66e967b588b9b1e0e84bce20269 | ba008a845166e39e8d8ba7356a3b5ab4b5a16d0d1fb953ef40dae92cea99ca64 |
| `tools/ci/run_record.py` | 64994c79e6cb5a71c0cfcef6c6fdea6bb20d79431db80f30a6ae52bfde504ddc | c0fcda74f45e87eaf5bebb6fa816b20992cda4ff92318e32f70eb38e32406a64 |
| `tools/ci/tests/run_all.py` | 0b96196c7a59984579698805d48dd0d4de4923c7595512fc56fede830c49b730 | 9f37e04b7d1aece32cf8baf2c7ee70ebc7c9afb5f1ecac00d2538237573e0b6a |
| `tools/ci/tests/test_check_boundaries.py` | 4f9182337899d224d782f1d1c7b455f50de3c8b59ec77d8d2a8b9aa7f2d0e291 | add247415d5f2f1ad6da3ea83cb74b6fb069b125f365be77706fc6ffab3b6f5a |
| `tools/ci/tests/test_check_gate_log.py` | 9c66dc3285fddf115dc14fab0e07f6038d5a993152f6d397fea92e77b3d9114e | 2d37f735b8709402f43527956a94d66e9e213f43343482dbb8d9642de78db3b7 |
| `tools/ci/tests/test_check_sweep.py` | 9bda918fbb2c8bae5b20e092747eddf66f9047d9244a296214e53e9d35fe68f6 | f5a0819e453cf73a6b06b430188a2eea80c3f76cc276360b3c8857b085eab1f4 |
| `tools/ci/tests/test_check_toolchain.py` | 2647841eea5a2e5e74322a4c046319e965a0b89f11104c3998748ce67502f9bc | 1d6596292377f1b364d1646c3935417febb5480b5b5d96c74b4b527afac25ef3 |
| `tools/ci/tests/test_drift.py` | 71ea73a7a4286713f1af3d3988bfc5cf4cba546d4599b364d69cc342a2007f3a | 2e4329fd23470c7264081dee6d631e505d41b82dbbc9c7bf8ff0dc645f11af9e |
| `tools/ci/tests/test_judge_digest.py` | 7892e1371e44a732e80132bc6b50dfc52c2f953adbe69736f09b5e0254746650 | 847f45d0d48bebb8b8993bee921692063b3a3ade2c8fdd8d8655e5d141ab65c0 |
| `tools/ci/tests/test_read_audit.py` | 05a025a51f9ce00ea66689257b03096727987e4b82dadebc5c33f3e2653bac4f | 2bb18de225af6f24879ef6a085187d89a2bc9eda78966e2ffea81245fed94bc0 |
| `tools/ci/tests/test_records.py` | a7b4c25fa07b735873076ce7b94fcf7e13d9e9b41af28c227139c32ed163c209 | fede79b2a9d09f73b57aa454fc8b3c1b94cf3bb8ff404c93c9b1085ca9c5bd3d |
| `tools/ci/verify_records.py` | 783f533539f6117e594e22ff33e1b20e456b46bebf86c5a4ba8594d8d049f2cf | 7099c16c2efc931b6f62a3daad2e96a7397020c572f77de38096a75efaaf9e7d |

| File, not changed | sha256 |
|---|---|
| `LICENSING.txt` | 4abc58d6db5c687e09971a09ba102a50afb86134402cb5bd44214967c69b7928 |
| `kernel/hardening/big106/BIG106-NOTE-2026-11-17.md` | ffc917b666342f54e806fa9a45c49b19a1c2d5554daa1195edd412e737522dc1 |
| `kernel/hardening/plants/PLANT-LABELS.md` | 7389613de51a1c08fd382013e60585272820487c1626d9429a0e3b9d6563c09f |
| `kernel/notes/CORRECTIONS-2026-11-16.md` | 2964abafc068394abf7d0b24ff4682a95f41363175b4ffdd19042e27d8db209a |

## What the documents' commands need, and how they end (2026-12-25)

Under ruling NM-1 (a) of 2026-12-24; the last of five entries.

- `README.md`: the checks want a clean clone; their tests take an hour or more and end in FAILED on Windows;
  `MSYS_NO_PATHCONV=1` for the docker command in Git Bash; what the gate's anchor binds;
- `THEOREMS.md`: "Checking a row yourself" compiles the folders that `gate.json` names first, and in a copy outside the
  repository, where the compiled files do not fail `check_manifests.py`; the harness runs one recursive coqchk;
- `AGENTS.md`: what to know before running the kernel's checks (a Coq start file, a count of 0 files, `--list`
  forgotten, `--build`, `gate4.py` on a folder of the noaxiom tier, a library check that was cut off, the freeze scripts
  given `./<folder>`), the folders that the harness can hold on, and the commands that stop here; the harness's command
  no longer reads as the folder's gate's.

`THEOREMS.md` is a judge file, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest after
review. The table lists each changed file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | 189161aa2b626b920ad8349cf6940c0b3d5873c917e88aa5c70e0378a12d0840 | dca4b67124bb4c3f1f8debd686eae3ade737480294a41f9dadd4179416522133 |
| `README.md` | 6f5cc862b7705104fda10d63c4dac9a1cbf25bf3ff744031fd533545c60b2049 | 8445550b210e0d9958e609083cfd32984d0d4ed93acc77f47428b07da7abff1c |
| `THEOREMS.md` | 8be5d7d8003ab0cd6355a37f1d3b297a4ef86057bf1b6001c1cbec57231b099c | a076ee3da7e1151686e12dd7a297094852cfeaa15364c92ac550d47261475d72 |

## The day's corrections read again by second readers, and the source of two shader functions (2026-12-25)

Under ruling NM-1 (a) of 2026-12-24, which lets a piece land only as far as a second reader has confirmed it. Five
agents, none of whom had written the words, compared 880 places (a sentence, a table cell or a field each) with their
sources: what the entries "Checks beside the gate" and "A second reading of the public pages" above changed, and the
first screen of `README.md`. 841 were right. The other 39, and four beside them that no longer agreed with them, got 41
repairs, one of which mends three sentences. A sixth agent opened the evidence of each fault again; it refused none and
worded one repair anew.

- 11 were wrong, 12 said more than their evidence, 5 said less than the tree holds, 5 were unclear, and 8 contradicted
  another sentence. Six of the 41 still spoke of a tree without the checks of "Checks beside the gate".
- Seven more sentences changed so that every page says the same, and six more on the offer of the readers: the seven
  states of row B065 by name, a second script outside this tree that agrees with the counts over the field of 13
  elements, that the first run of a check in `docs/engineering/GPU-BIT-EXACTNESS.md` had found 127 wrong results, and
  how `hypot32c`'s closing theorem gives its optional statement (row B149).
- Two entries above, whose words were repaired too, are corrected in place, since neither had been published.
- What a reader may notice: `docs/engineering/MATHKERNEL-LINUX-CI.md` names a run on GitHub for `sincos32j` and one for
  `hypot32c`; every page that says why the turns law is withheld gives both conditions; of the 20 planted copies whose
  changed claim is still true, 8 change only a blank or a comment; `kernel/runtime/check_fpenv.py` prints another label
  in one row.
- Five sentences gave a gender to authors whose pronouns this project does not know; they no longer do.
- `THIRD-PARTY.md` names the source of two short shader functions in two WebGL files of Verðandi: one of the two faults
  that the entry "A second reading of the public pages" leaves open.

Six more agents then read, each a share, what no second reader had seen: this entry's own changes, the examples and the
usage page of the two entries below, the whole tree as a newcomer, other people's code in it, and the ruling as a limit.
They made 106 finds in 2,658 places, 34 of them more than small; the lead opened the evidence, joined their repairs,
and laid them here and, where a page is new with an entry below, there:

- other people's code: a search of the whole tree found three more pieces whose authors no file named: the inverse of a
  4 x 4 matrix (SGI), the test whether a point lies in a polygon (W. Randolph Franklin) and a noise function (Inigo
  Quilez). And Ørlǫg's runtime holds the text of musl's `scalbn`, not only its method, and the graybox follows
  fdlibm's text nearly statement by statement. `THIRD-PARTY.md` says so now, with the notices, and the paper's
  section 8 and `README.md` agree;
- the table of gate runs in `THEOREMS.md` names the day first: its rows began like those of the proved table, so that
  five of the faults that `tools/ci/tests/test_inventory.py` plants could not be laid;
- `LICENSING.txt`: two places say now that the functions by other authors stay under their own terms (the owner's ruling
  LN-1 (a) of 2026-12-25);
- three pages still gave the limits that `tools/check_manifests.py` had before the entry "The check scripts of tools/
  see what a reader sees"; rows B091, B092 and B141 of `BOUNDARIES.md` say which version of a program a run was of;
- `docs/GUARANTEES-LEDGER.md`, `kernel/runtime/README.md` and `README.md` say in plain words what the S1 policy, G4,
  DH-4 and the blind formalisation are.

On 2026-12-25 the lead opened again the pages of sixteen of the projects on GitHub that these documents name, and read
what five of them had added in the last day. One addition changes sentences here: as-if now proves the machine code of
two builds of its functions, and the PTX text of 38 of them. It also had proofs about compiled Vulkan shaders since
2026-12-18, which are nearer to row E1 of `docs/engineering/DXSQRT32.md` than the works that row named. Five pages say
so now (READ in its Lean files at commit ce011d48; nothing of it was run). One more agent tried to refute the new
sentences at the source: the facts stood, and six wordings, a missing proof and one more place were repaired.

Last, three more agents read every line newer than these readings, the entries and messages of this change, and the page
that asks the owner to confirm it. A fourth repeated each of their 50 finds: it refused none and called nine smaller
than told. The largest here: two rules in `AGENTS.md` and a sentence of `docs/paper/SYSTEM-GUARANTEES.md` had become
narrower than they were before this change. They say again what they said: the owner computes the sha256 of every
statement file and of every freeze list, a successor lands with its row in `THEOREMS.md`'s table, and conversions to and
from binary32 go on integer bits. The other repairs correct dates, grades that were missing in `BOUNDARIES.md` and small
words, here and in the entries above and below.

Not checked: 267 of the 359 reasons in `kernel/coq/PLANT-REASONS.tsv`, `docs/engineering/HYPOT32C.md`, most of the
outside pages, copies of other people's code in which every name and number was changed, and whether each correction
answers its finding (they were read as sentences). No proof was compiled and no device run repeated. All these agents
are of one model family; no person outside the authors read this.

Five of the files are judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest
after review. No statement, proof, plant or freeze list changes, and nothing in `kernel/coq/gate/`. The table lists each
changed file with its sha256 before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/mathkernel-linux.yml` | d9d723a25f294d75d169012704abfd4ee9a3d2ea07484f89840e23a216c3ea29 | bc38db77dae1920d93a87c4ff418272a546fff455f900c1b622f9b4f0ef917a0 |
| `AGENTS.md` | dca4b67124bb4c3f1f8debd686eae3ade737480294a41f9dadd4179416522133 | db39e2bb930b7246df77585d8e482bd6c9e409a741a3f7e4d6bc22789d0cd0ce |
| `BOUNDARIES.md` | 3109c1b23a9cea2b832f64833b33570dfb9f9bf9791e3436b5d3c0a466ce797e | bd76f32871a1cc563477d8dd0a992bad2b9a5be51985790fe02faa275734ea29 |
| `LICENSING.txt` | 4abc58d6db5c687e09971a09ba102a50afb86134402cb5bd44214967c69b7928 | 90b2b7958acdbf380328275c0969e737356c744a3ce1811e3de1f4ee0a5959d2 |
| `PROVENANCE.md` | bb96ce8ad5d4510ea184df537267211c2e52751d7b7d993d02b3343dfd65436b | 1225145be912116c43b7c0b0cb09f741764a877dee415aa899cac3a791c7e3d9 |
| `README.md` | 8445550b210e0d9958e609083cfd32984d0d4ed93acc77f47428b07da7abff1c | 0eebdadceb8b27432c96a44e22f9b42ff7c95494878bdd313b2539bc055b2804 |
| `THEOREMS.md` | a076ee3da7e1151686e12dd7a297094852cfeaa15364c92ac550d47261475d72 | 0cf6b3be7e1cff81f0977095fa6f6419532a084e577078418ab70921066fe517 |
| `THIRD-PARTY.md` | c5320ad1c0d93485ddbc56bdcd06d6b5e154c2fd1ef9eb376fda9edf57bb15c9 | 584b99e54040aafc84a43da01bf0ca100332fe56a6cb72139f2f24bb283b67a5 |
| `demo/dxsqrt32/s1gpu3.c` | 77736f213c64858481d61a9ebbea05257a906ea0ef8497c07619363961ad7c91 | 4e4ec0e02f1a4b6fcd433efcfb06cafa549a2de943ecff1f1bf9d60ff10af376 |
| `demo/nearest/README.md` | ed1dcad352a6e9dcfb68d6aaf948a528771c887675fb04c2d93c761e4f9b084b | f7b121b79f18ead6b9b0fd24986f97a6652b422fafec1624700f9ffef3e4d369 |
| `docs/GUARANTEES-LEDGER.md` | 15dab79b782eab7e7f6b60021f65c2cf9a2eda6d977cb94b04bf0dbe706b974f | 716187810c43af9041b534e31735a4c03dfcfdfb32ed30dc3b3921822608f059 |
| `docs/engineering/DXSQRT32.md` | 9ec641b1b9f2cb0f80c19c713e729db28cef127e5a70367093531d579d0577dd | 974a0ff4461546a9d42c530d2c05387c4f4790277a694115d91553f1c8dca87e |
| `docs/engineering/GPU-BIT-EXACTNESS.md` | df8c4a72ccfc9ac4b1de0574e5f0134860499f37db686d618e26be70ba517dfe | 2998f0ba95c587de19139494ca99b1befea0df4d035dd62a805f312f8fa5f078 |
| `docs/engineering/HYPOT32C.md` | 707b3652656e69fb78c16a152c353633acb72de8a44dea217725dc0362b230c8 | ee0eb19ef53016f5cbf94e89a6b2e02506a1456b1f448fc4b3b81c7c425225a1 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 6eb309658e36d0b12e20d5c1b68a037bc280361af0fd98c827222aa7a870b09e | a4d656f948236050485d47eadea74aa3dc2b88450796afc931693c8442b3ebb6 |
| `docs/engineering/RAYLINE7.md` | 01d3613d7aecb1304575680076d041ad052531e33a47738869d8ea940ffda8d7 | 16bcb52125807cde7fc61a2e00f8ced4ff68e4929fcf918eb5f8b3c91c5a39e3 |
| `docs/engineering/SINCOS32C.md` | 809ea987c1b877c7b704defda831d47ae8b58f85f506ffbc21503165e8e4a7aa | 678bf9452cc26eb8c0fccc345dcb68377531841a9bf44f37253b059036d48e14 |
| `docs/engineering/SQRT32CR.md` | 926186330d6d8879bad3f13073bc6aa3a09c5267f1d30097c4891dbc78436f5a | e3a52b82f03828b5305b338ae9ec3c717a63765d8695071281b0efe43ae0006a |
| `docs/paper/SYSTEM-GUARANTEES.md` | 6bff5601ed933076c6fa05940b7d901a9f3a526785f964785a43b1e02ed73aeb | cace4a63e4f54b4cdca920ad6ade382a322f55db0b7c98b4e516dfd2e289b569 |
| `kernel/notes/LIMITATIONS.md` | 714368eaadaa335376c1f8d9b256da210030ab13711ce40c4a59c6c151541796 | 073f8291ff10dd2201a5d46445dcf585de96bffcceeb408304fa7a9c1c099788 |
| `kernel/records/INDEX.md` | 57870ffcb2e86f9150dc6b0ce4b5c0a8c20acce456a8c58aa49a86a73bbfc3fd | 0f02d4d6a27698034b4abc6ca13dcc8a5d5132fda17ffe08b2fd753d0cdf5406 |
| `kernel/runtime/README.md` | 44ce7460489f6de9685ff84ab5733914fec6a845d547436e188d2468c99ebc2e | 5b8a4953c4ee2c06cd3d6f2d2c29826321d936be518902d77062bf9ccf4d480e |
| `kernel/runtime/check_fpenv.py` | 74723d830114bcf0a002369695fceda67d9c1bb7b1e1c5f299b9069555192446 | ccca0e0bfc1960596836e0c14b290ac23afe0e0352b1a2376c51fbc213885861 |
| `tools/ci/tests/run_all.py` | 9f37e04b7d1aece32cf8baf2c7ee70ebc7c9afb5f1ecac00d2538237573e0b6a | d4d22f1dc2768d734e4b9a3ea7f2edc87f3dc0d42300a6f417f2a1c58f4e35f2 |

## Plain examples of what the statements say, derived by Coq from the statements, with a check (2026-12-25)

Under ruling NM-1 (a) of 2026-12-24. No statement, proof or freeze list changes, and nothing in `kernel/coq/gate/`.

- `kernel/records/examples/` (new): 36 Coq files, one for each statement file of `THEOREMS.md`, that derive plain facts,
  582 in all, from the statement and not from its proof: what the computed square root of 2 is, that e^x is too large
  for 32 bits one step above the last input that `exp32`'s statement covers, and so on. `EXAMPLES.md` there tells some
  of them in words; `check_examples.py` compiles them and refuses each changed statement and each wrong number of
  `plants.json`; the console is of one whole run, and `SHA256.txt` names each file there but itself and the console;
- `tools/ci/EXAMPLES.txt`: the 38 results of these files, so that the CI job `examples` compiles them too;
  `kernel/hardening/runs/check_examples-run3-console.txt` (new) is that script's run over the longer list;
- `README.md`, `THEOREMS.md`, `AGENTS.md`, `kernel/records/INDEX.md` and the CI page point to the folder, and
  `BOUNDARIES.md` has row B152.

MEASURED on 2026-12-25 UTC on one Windows host, in the authors' own image, not CI's: the record's check, 685 rows, and
`tools/ci/check_examples.py`, 39 rows, every row held. Not run yet: the CI job with these files, and the record's own
check in the image that `ci/mathkernel/Dockerfile` builds. No program compares the words of the page with the facts;
agents of the authors' model family read them against each other.

`tools/ci/EXAMPLES.txt`, `BOUNDARIES.md`, `THEOREMS.md` and the workflow are judge files, so the CI judge's digest
changes, and the owner sets MK_ANCHOR_CI to the new digest after review. The first table lists the new files with their
sha256; the second each changed file with its sha256 before and after.

| New file | sha256 |
|---|---|
| `kernel/hardening/runs/check_examples-run3-console.txt` | a2eb3572a8511bc99cdcba7385bdcd529c7af6b5fc65782f03caf5cf68614580 |
| `kernel/records/examples/EXAMPLES.md` | f64d65b9ee9bdd074fd9baa4e9c3aade17f76be5790fd81e69a5eb33013908f6 |
| `kernel/records/examples/Ex_BITS32.v` | 0197fb3ade56948dceb53ca50be9df00b4492439c9c4ea2093e38319c1ed15ae |
| `kernel/records/examples/Ex_CEIL32.v` | 33e475e5e776365094c3c230bc5f355d13e3569736c7bad9bcba7c0f01a5b76d |
| `kernel/records/examples/Ex_COMPOSE.v` | 87c4d3393d3523268273ea7e909dcaa43d15d88bccc47dfddc2594958bf39f11 |
| `kernel/records/examples/Ex_COS32.v` | 4d69afa3b11e730038a63d0648fe04f689a9a2479b1550b51a30dcc700da2270 |
| `kernel/records/examples/Ex_CRQL_LIMB.v` | ed0c77cc4231647ff394e63e5922028101a59780833aeac09ce3f00b8a4db50e |
| `kernel/records/examples/Ex_CRQ_NOWRAP.v` | 39d7a78bfde56a3bec52e0439e7efd72e304dca7d1e0abafb9028e4b3f443cda |
| `kernel/records/examples/Ex_CRQ_VALUE_FLOCQ.v` | f635d17ea1cb79b0f69974f32e8c9e7bc256850babf358195e288c99d0e0b584 |
| `kernel/records/examples/Ex_CUBESUM7.v` | 2e92e988a5f860d54905d2272089d3d01ad95df9a7f4c3ba0a23184b00ab7a96 |
| `kernel/records/examples/Ex_CUBICACF.v` | 185f4a4299d91cf56d161b6eff3680aa42b6e3f294717bad8831bfc51746694f |
| `kernel/records/examples/Ex_CUBICCLASS.v` | 539d66c0455a95b03865153e98e91905540e8167e954d83b20896dbc5fed55e2 |
| `kernel/records/examples/Ex_CUBICSIGN.v` | a3f639687fcf6b8289e4f6c5666f033fdef7777e4569c28b4ec69d6fdb271e40 |
| `kernel/records/examples/Ex_DXSQRT32.v` | 7d0073840773da1b29cad1acc4c650f1b7053f0b99986a07d173bfd74cb706a9 |
| `kernel/records/examples/Ex_EXP32.v` | cf4e0fdc04637017eecd9ae540d7e44929c429188e9569b9422185b58183561f |
| `kernel/records/examples/Ex_EXP32_ADJ.v` | aa8df50eb00acd9c43529bd83228d520307a5ce2855037c97317779f19c0f0db |
| `kernel/records/examples/Ex_EXP32_RANGE.v` | be6ca0ff7797fa8e52af5e9b531b481d3f5fa83c7e7c52bbe1dff762cef7dcfe |
| `kernel/records/examples/Ex_F32.v` | ab5a31dd29ac5ec7deb97eedc275f7dea4d7c175fee1ee2774a13736da52dd47 |
| `kernel/records/examples/Ex_FCLINK.v` | 5a4bffb6633026f945eb582b82493e831d705d7a12762a8276ca2b1f38445387 |
| `kernel/records/examples/Ex_FLOOR32.v` | 2e2a9cce847a4ddaf662ce9cb47c50f4f0aa53f3ca760e1e2c6cd9d422cd9f31 |
| `kernel/records/examples/Ex_HYPOT32C.v` | c59eec67863e8cead983daa7c5eb922345d2e3832aa57a6e44a77c8dea304f56 |
| `kernel/records/examples/Ex_IEEE64.v` | 88de6ae53ecba91e39682b87c3bb870fef2a6ed2e22c9532048b2a59f0acb11b |
| `kernel/records/examples/Ex_LOG32.v` | 073ccc26cf7eef8d1b718ac4a9fb7ded3c3c95332bd29f9fbdb0ed03e9d9f99c |
| `kernel/records/examples/Ex_ORDER32.v` | 32b0a1aff156861557bf75454c9285cfb6a4d48031200fe25c5efa119e5d1083 |
| `kernel/records/examples/Ex_P32.v` | dcf4ff1898e25363709d219b0c794c60b600e25ef24c591eb824dd1f071e7eb7 |
| `kernel/records/examples/Ex_P32R.v` | d06ffdfe6c7153dd5fc40318f3043b7744477bf24954270dd1c6c7245e289bb7 |
| `kernel/records/examples/Ex_RAYLINE7.v` | b809d6dc317fc7d75644cc314c61e02fb38c94a82148f351c17134040840a0d0 |
| `kernel/records/examples/Ex_RAYLINE7S.v` | 946dee4837c3a7545f2035fa91418fdd974ec64d763fa2d4dbcd85ce97e4a1c8 |
| `kernel/records/examples/Ex_RL7_CODE.v` | 473fdebf3fad69db10f58008d005bca169a3927e175145f5e93fe903c9ce510c |
| `kernel/records/examples/Ex_RTI32.v` | c93fbe39e007b7caf44a3f1bef568f590562e285991c7be55990800ca98852e7 |
| `kernel/records/examples/Ex_SIN32.v` | 18847942cc9e012a258ce9508216b3df1cdc45dbfe8ff1aa92545f018d1bcbd1 |
| `kernel/records/examples/Ex_SINCOS32.v` | b7ef17af05783e88203134932ea5ba9a7a3e8ff614ac2d2e8ff9263394adf2b4 |
| `kernel/records/examples/Ex_SINCOS32_CR_JOINED_OF_CLEAR.v` | 505551f24b4c17ac66503648e3113356fd722932f4e9a7126a1ac838988867d8 |
| `kernel/records/examples/Ex_SINCOS32_CR_OF_CLEAR.v` | bae3b34c9bc0b7dda1a54f97fe52e687bb396b3d86342cba2caf09b145b42b38 |
| `kernel/records/examples/Ex_SINCOS32_IEEE.v` | 48f22d4901ea7cea8c7cfe1cadbf7c6b1c6da520a056b147e695fefe540dcc55 |
| `kernel/records/examples/Ex_SINCOS32_IEEE_ZERO.v` | 404196a350c257a89636fd3f53fcf5b524194e0b927bb1eb0a0a4124e516b09e |
| `kernel/records/examples/Ex_SINCOS32_NONZERO.v` | 1da78015da6837f56b0add297aad360caee25d24b94a485bc82af992d1baf1c0 |
| `kernel/records/examples/Ex_SQRT32CR.v` | 154a127ccb9a017828c0d194659f3726175c494fe4f10a18776442707613f296 |
| `kernel/records/examples/Numbers.v` | 184b1885a9ee66da8323620e116f9804b90fe06d22f3ab0a1e364c31c74dfedf |
| `kernel/records/examples/SHA256.txt` | c8fd180ee28c96d1fca22cd915784437201ce642b5818c5c6e06d65fb954434c |
| `kernel/records/examples/check_examples.py` | 8206fb387610807b8818d519cbed86089622e34614418fb53e7ecba71072cfde |
| `kernel/records/examples/console-1.txt` | 5d10fd9d4945605064bc25ac5832cd8658921cac19491b973fc54622fe366c45 |
| `kernel/records/examples/plants.json` | 10c2601e93e71fb8d1e6a43720bb76cd4edefaab5f50f4ce5a8d3fd222e79e77 |

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/mathkernel-linux.yml` | bc38db77dae1920d93a87c4ff418272a546fff455f900c1b622f9b4f0ef917a0 | c27e1f8f1bff55c3f94292307fe28c5a7c1d65ae29cb0f50aaf37b66e3bee9c2 |
| `AGENTS.md` | db39e2bb930b7246df77585d8e482bd6c9e409a741a3f7e4d6bc22789d0cd0ce | 1f4811139a6e785799fa6d88f6da38cd5d181a01f1a12b759c7815ef583e396e |
| `BOUNDARIES.md` | bd76f32871a1cc563477d8dd0a992bad2b9a5be51985790fe02faa275734ea29 | 3cfc3f24eb02b88e8d56b6eaabdb003a6b1ea510375dfa9280cf320d94df6b5b |
| `README.md` | 0eebdadceb8b27432c96a44e22f9b42ff7c95494878bdd313b2539bc055b2804 | 94c591f09aed90e8272f93253fde027da054cc1cbc54190024a0b1adc41e4b36 |
| `THEOREMS.md` | 0cf6b3be7e1cff81f0977095fa6f6419532a084e577078418ab70921066fe517 | c221e9201133a8c32a3722664e02560a62b2c5a121624f251e218243cd8c6dae |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | a4d656f948236050485d47eadea74aa3dc2b88450796afc931693c8442b3ebb6 | 21520c7b889201c4cb56e27e94ddb59c9c8d5cc0a1066bbffbdd16eabf56bc01 |
| `kernel/records/INDEX.md` | 0f02d4d6a27698034b4abc6ca13dcc8a5d5132fda17ffe08b2fd753d0cdf5406 | 92dca6e8842d38f8990ca347b235e9189a14853dbc279e912c4d06d83d033028 |
| `tools/ci/EXAMPLES.txt` | df385f29145180330547676be48dad03246f091ff2fe58d5acd7259294ed8967 | 7e944ca1d7629d62063d5e487dbc38ce2f365f8e348b01821d164a9a2354826a |

## How to use `crql.h` in a program of your own: a page, its example and a check (2026-12-25)

Under rulings NM-1 (a) and NM-4 (a) of 2026-12-24. The header itself does not change.

- `docs/USING-CRQL.md` (new): what the function `crql_sincos` returns, how to call it from C and C++, which shader
  compilers take it, what the caller must look after, what is proved about it and what is not, how to compare one's own
  build with stored sums, and in plain words what the licence asks of somebody who copies the file;
- `demo/sincos32c/turn.c` (new) is the page's example, `blocks.c` (new) compares a build with a list of sums, and
  `check_page.py` (new) checks both: the page shows the example as it is, the example prints the page's lines and check
  sum, three of 512 blocks have their stored sha256, and a planted change of one constant is seen;
- `kernel/records/sincos32c/blocks-512.txt` (new): the sha256 of the answers for each of 512 blocks of 2^23 patterns,
  all 2^32 inputs, of one clang build of this header;
- `.github/workflows/mathkernel-linux.yml`: the job dxmc runs that check with GCC and clang on x86-64 and arm64; the CI
  page says so. `README.md`, `docs/engineering/SINCOS32C.md` and `kernel/records/INDEX.md` point to the page and the
  list, and `BOUNDARIES.md` has row B153.

MEASURED on 2026-12-25 UTC on one Windows host: `PAGE CHECK HELD: 8 of 8 rows` with clang 22.1.8, and the same with GCC
14.2.0 under Linux in the authors' own image, not CI's. Not run yet: the CI step, which expects 12 of 12 rows with both
compilers. The sums say that two builds agree, not that their answers are right; for that the page points to rows B119
to B122.

`check_page.py` decides a step of CI and is no judge file, so the workflow, which is one, holds its sha256. The workflow
and `BOUNDARIES.md` are judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to
the new digest after review. The first table lists the new files with their sha256; the second each changed file with
its sha256 before and after.

| New file | sha256 |
|---|---|
| `demo/sincos32c/blocks.c` | b70ec86a66c9a6dc959813c2f2ffb2362d4b5a33c5c2ffbdc38a96e4a44600f8 |
| `demo/sincos32c/check_page.py` | 711b123f47e06d18109c20205e681bc0994c2fc5f4050109cc5fa62b2c111d2e |
| `demo/sincos32c/turn.c` | f92cffdb35506290f600fc92588e9977142df102bc56e09f506e7f0322a45ae6 |
| `docs/USING-CRQL.md` | 8bd17712941cdb238f4ae3964b00cd9d9418a22c0575cdce40bfea3a5232d1d4 |
| `kernel/records/sincos32c/blocks-512.txt` | 18fc81aa4432fc59f218450eab0ff09866d91990c96153f4f5dc429e90e7b8b9 |

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/mathkernel-linux.yml` | c27e1f8f1bff55c3f94292307fe28c5a7c1d65ae29cb0f50aaf37b66e3bee9c2 | 23921f7a67781c191068ab32dfbcac4a3289492ee64b1bce4b8a8421db816739 |
| `BOUNDARIES.md` | 3cfc3f24eb02b88e8d56b6eaabdb003a6b1ea510375dfa9280cf320d94df6b5b | df6e425a6f2425fb1a62fb9d27faf0c0223176f72714c4ebd63e916fb506ce16 |
| `README.md` | 94c591f09aed90e8272f93253fde027da054cc1cbc54190024a0b1adc41e4b36 | 10cb39fa6be05b95929f52ff7f721c78044ec76a81a67bf34be66f8e4e9764aa |
| `docs/GUARANTEES-LEDGER.md` | 716187810c43af9041b534e31735a4c03dfcfdfb32ed30dc3b3921822608f059 | 311ebc15079aa70ac7e201bc7d5460d96f817b0ee114687bb097bf954620c74c |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 21520c7b889201c4cb56e27e94ddb59c9c8d5cc0a1066bbffbdd16eabf56bc01 | 6747c38af8550044dfced03e1668bcb8957c573f4b14cc6d88672e84fc81788b |
| `docs/engineering/SINCOS32C.md` | 678bf9452cc26eb8c0fccc345dcb68377531841a9bf44f37253b059036d48e14 | 73c9bfb26bead3c227e8aa5c3ebb084ce32708629775ffb6231001b76266f602 |
| `kernel/records/INDEX.md` | 92dca6e8842d38f8990ca347b235e9189a14853dbc279e912c4d06d83d033028 | 47876ce37a700a711e49476d31db606243328149be27feee9ba3df54b5b9e404 |

## Re-pin: `verdandi/` follows Verðandi's commit 5dead7f, which names the other authors whose code it holds (2026-12-25)

`verdandi/` is now pinned at Verðandi's commit 5dead7f3d489c6e6c0231bf123bef465bcc48987 (tree
bebd5e35d2c29e4553f8dcdc32c2e934fc8a6cc7), as the dated note in `PROVENANCE.md` says. It and the commit before it,
6e0dd12, come directly after 1e25935 on Verðandi's main; they add `THIRD-PARTY.md` and change one line of `README.md`;
no program, map or gate row of Verðandi changes with them. Before this re-pin, `tools/ci/drift.py --part verdandi`
against Verðandi's main reported the original ahead of the pin by these two files. Row B101 of `BOUNDARIES.md` now
says on which pin the check held on GitHub, and that on this one it has not run there yet. `BOUNDARIES.md` is a judge
file, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest after review.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | df6e425a6f2425fb1a62fb9d27faf0c0223176f72714c4ebd63e916fb506ce16 | c22fffe454f90cd70ff4086f055ae16fa5fdaad2a043805115ff180d88aaf5b1 |
| `PROVENANCE.md` | 1225145be912116c43b7c0b0cb09f741764a877dee415aa899cac3a791c7e3d9 | b18f3b3a492efd5d0656659dc13a4f14c34dbaa70928bf73592a29f2bb90b1fa |

## Drift classification (the re-pin of `verdandi/` to 5dead7f) (2026-12-25)

Under the reading of the section "Drift classification (SY-2)" above. Each of the two files is a RE-PIN row: before is
the file here before the re-pin (`absent` for the added file), after its blob at 5dead7f. `README.md` has a second row,
which counts: this tree's copy still differs from the original by the words that patch 0002 sends back. The other
rows of `verdandi/` stand as they are: their files are the same at 5dead7f as at 1e25935.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `verdandi/THIRD-PARTY.md` | absent | 7e3a52f13261986c651ad9a7d438a41ee4123ff7d41f8122844dd84bb0fc5ddc | RE-PIN 5dead7f3d489c6e6c0231bf123bef465bcc48987 |
| `verdandi/README.md` | a1e6ccecbf5301d22ea15f574f3d0c6a718eda30f591183c165b3d1ac9721449 | be42e9f0ea7067f36ee3e6d5109c44997b6b833373ed26d283a11c814ac46b0a | RE-PIN 5dead7f3d489c6e6c0231bf123bef465bcc48987 |
| `verdandi/README.md` | be42e9f0ea7067f36ee3e6d5109c44997b6b833373ed26d283a11c814ac46b0a | 393919754d6d40958b706ba18b2ce68aa601a2e4b82bb98b94d793da0f37ad54 | SENT BACK Verdandi patch 0002-docs-an-engine-s-name-replaced-by-future-engine-word.patch |

## The published rsqrt32 is correctly rounded: the folder `kernel/coq/rsqrt32cr` (2026-12-25)

Under the owner's rulings RL-3 (a), RL-4 (a), NL-1 (a) and NM-2 (a) of 2026-12-24. Adds the gated folder
`kernel/coq/rsqrt32cr/` (tier flocq4). No statement or frozen file changes: `p32`'s rsqrt32 and its statement keep
their bytes, and rsqrt32 itself is not changed.

- `RSQRT32CR_Statement.v`: RSQRT32_CR, that on every binary32 number x with 0 < x < 2^128 the graph of rsqrt32, in the
  model of `p32`, gives the binary32 number nearest to 1/sqrt x, ties to even. `FROZEN.txt` carries its sha256,
  computed by the owner before a proof was moved to it;
- `Scale.v`, `Base.v`, `Walk.v`, `Part0.v` to `Part7.v`, `Final.v`: the proof, with a check of 2^23 whole numbers that
  Coq computes in eight parts; `Identity.v`, `gate.json`, `FROZEN4.txt` and `plants/`: the identity check, the gate's
  configuration, the freeze list, and ten plants with their generator;
- `docs/engineering/RSQRT32CR.md`: what is proved, how, what it does not show, and earlier work. as-if (Lean 4) proved
  the same result for the same three steps on 2026-12-21; the page, `README.md` and `docs/paper/SYSTEM-GUARANTEES.md`
  say so;
- `THEOREMS.md`: the folder's rows, and one in the Successors table under RSQRT32; `kernel/coq/ANCHORS.md`: its row;
  `BOUNDARIES.md`: four new rows; and the places in the other documents that said of rsqrt32 that no statement names
  which of the two neighbouring numbers comes back;
- `kernel/coq/PLANT-REASONS.tsv`: what the gate prints for each of the ten plants, and why each is refused;
- `tools/ci/inventory.py`: the statement file also names two steps of the proof, RSQRT32_BASE and RSQRT32_SPLIT, which
  `Identity.v` does not reach. The list of such names gains both, each with its reason: they follow from RSQRT32_CR;
- `tools/ci/tests/`: the predictions for the tree with this folder, and the two test files that list them.

What ran, on one host: the folder's gate with `--recheck`, against the owner's sha256 of `FROZEN4.txt`, held 78 of 78
(MEASURED). `THEOREMS.md`, `BOUNDARIES.md`, `kernel/coq/ANCHORS.md`, `kernel/coq/PLANT-REASONS.tsv`, the folder's
`FROZEN.txt`, `tools/ci/inventory.py` and the four files of `tools/ci/tests/` are judge files, so the CI judge's digest
changes, and the owner sets MK_ANCHOR_CI to the new digest before the push. The tables list each new or changed file
with its sha256.

| New file | sha256 |
|---|---|
| `docs/engineering/RSQRT32CR.md` | 4a88d14f605c5a9049853072f91c89b603afe965ab59797e95f79f52b83e0693 |
| `kernel/coq/rsqrt32cr/Base.v` | 5a553051bfb8bdc7acd812d1a5a10904538c8414ad9c14b1461478440f436d54 |
| `kernel/coq/rsqrt32cr/FROZEN.txt` | 3a49c33bb7f7beaa0f9e0e8979b7639cecbae33804d88840de25f7c4f4aa1792 |
| `kernel/coq/rsqrt32cr/FROZEN4.txt` | 58bab8d298b11cf7634698beee05dc7e3e550c939482f1c075dc47342183c83b |
| `kernel/coq/rsqrt32cr/Final.v` | 4ff3c0d68489c662d6c360ba09980cafd2a7f7c9ba1b51678a54a65a8c8ce9cd |
| `kernel/coq/rsqrt32cr/Identity.v` | 192d85a245d86ea5c2d3286685fea2a7f59aeec9a34445ca32d350de191d79b0 |
| `kernel/coq/rsqrt32cr/Part0.v` | 6d546bb34bce4e2b86548d5a90753d31c7369d22dd101cd8123d6537886081bd |
| `kernel/coq/rsqrt32cr/Part1.v` | 1da394ef57080e287504215df5eaaaadd85092fd12df45b02f425c236edce49d |
| `kernel/coq/rsqrt32cr/Part2.v` | 62e9331f43e8f2dbef63d866174a69a2586510fd0a20e4524d4b97fb6a07d483 |
| `kernel/coq/rsqrt32cr/Part3.v` | 6e437f2580686a76cfb2ec046d9b37caecdb696654c988b3b36a87b06d124fb4 |
| `kernel/coq/rsqrt32cr/Part4.v` | 1db205793bc8ad0e3924cc0827fe2e6abe34a47bc44bb5fdacca23a94b5baa59 |
| `kernel/coq/rsqrt32cr/Part5.v` | 4877b524f1902b25117a6603fab37f83e344ed24a53a8760d293ceef2d495e52 |
| `kernel/coq/rsqrt32cr/Part6.v` | 5d02d9f33da88d189e2d0d44374a66dc893ab088fb8c527d0e4cd23b9e87bd6b |
| `kernel/coq/rsqrt32cr/Part7.v` | 1ee4a7b32075672b7d6144ab23914ddb02beaf8aaa2ea2a2d7142585af568ee6 |
| `kernel/coq/rsqrt32cr/RSQRT32CR_Statement.v` | 474d4478e71a28f8ede26f53b189631753644d8033ae220979371adaec2704d6 |
| `kernel/coq/rsqrt32cr/Scale.v` | cc81a263bba3d0256adf9532c7e0f3a103699b317525b839f0bb5733f8c78f01 |
| `kernel/coq/rsqrt32cr/Walk.v` | f9654f6deb3f325ec741756a2d125abc87a0169a29e1d01acf1ac12772db928e |
| `kernel/coq/rsqrt32cr/gate.json` | 2742d7128bcbc5c75f3ab5d470593e48634706776fcc5621e466d04648bb468b |
| `kernel/coq/rsqrt32cr/plants/Base_closer.v` | 627edd8eb52cc7ac64ba6e797ae6d10b06e519679fc884de48e4738b2c8246cc |
| `kernel/coq/rsqrt32cr/plants/Final_admitted_top.v` | e4584985746e71939a7c8f202bf080aa67ace7a6abd8ecbd571311eeb7c8659b |
| `kernel/coq/rsqrt32cr/plants/Final_guard.v` | 95ecb91eaf028fe1ef329aa8e64daca19a1e769ad9406d02bd637488f2e7298d |
| `kernel/coq/rsqrt32cr/plants/Final_other_statement.v` | d115bba604609f708582b4a12a21b95e3dcce2143edeac147d8b96b5abc416b1 |
| `kernel/coq/rsqrt32cr/plants/Part3_short_part.v` | d1c2b6220d20caad33c3af19cbc5bd916afc74bfcdc3700a153b3dace671cc87 |
| `kernel/coq/rsqrt32cr/plants/Part5_axiom_part.v` | 044b4c51c8deb11f865d620cfef4e179842dbc33b87b9496be7bd0c6f7291c0c |
| `kernel/coq/rsqrt32cr/plants/RSQRT32CR_Statement_any_real.v` | 59fe63ce8d19ab9b51664c7e8a4f43167bdb464f249f8cd09a0c71c222c9dadb |
| `kernel/coq/rsqrt32cr/plants/RSQRT32CR_Statement_round_down.v` | aa3d78a9a33e678416c222a5bc6af3a6ae77b33d556de2f438ca35ae1baa058c |
| `kernel/coq/rsqrt32cr/plants/Walk_twice_as_far.v` | 7443d274a6e014b4f5e30db09430c3523e15d49ca60a524185538f77c487642d |
| `kernel/coq/rsqrt32cr/plants/Walk_wrong_step.v` | bb3a3e19d92788bad056e6f2d83300b9d5031cbd5ccdc8e31db73338448313e2 |
| `kernel/coq/rsqrt32cr/plants/make_plants.py` | c4724b5bc8fdb3128036c9c1347503d68cefa35c3e85ae589a81824737b77478 |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-20.txt` | e3bd8b544fcb57f9ff5c8ca1b7ffe655ef1850a58620f61471c705affd6c78f6 |
| `tools/ci/tests/PREDICTIONS-inventory-37.txt` | 74e3ad18cbc07e207a4a5dc5c7670ea1feb10b00639881c30f2fb027686bd97e |

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | c22fffe454f90cd70ff4086f055ae16fa5fdaad2a043805115ff180d88aaf5b1 | cc766da8a41ae0200009872e485804dda3583a375b66126030c1363b8d3b29bc |
| `README.md` | 10cb39fa6be05b95929f52ff7f721c78044ec76a81a67bf34be66f8e4e9764aa | 63e88e69e9ef31d27e78eb9f121985e9960ca01b4550bf3dfa91032e98e113cb |
| `THEOREMS.md` | c221e9201133a8c32a3722664e02560a62b2c5a121624f251e218243cd8c6dae | 5d5e5c06dc9143b04245c79d9c6dda5f181878b5fa6e46477972fca81b806c47 |
| `docs/GUARANTEES-LEDGER.md` | 311ebc15079aa70ac7e201bc7d5460d96f817b0ee114687bb097bf954620c74c | 923c1afc8425327b4c9bd8ee1fe030233d9dc33b7e5a877bb3fbfc1c3dee2ad2 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 6747c38af8550044dfced03e1668bcb8957c573f4b14cc6d88672e84fc81788b | 777524ba6a618ef92f54f9392c179ba18d3b21aedf5458edf6e483935c6e7f11 |
| `docs/paper/SYSTEM-GUARANTEES.md` | cace4a63e4f54b4cdca920ad6ade382a322f55db0b7c98b4e516dfd2e289b569 | 35f2870dd5c5b0a28448279eed570839dcdc3ef80fa27067b8a00efa146951f2 |
| `kernel/coq/ANCHORS.md` | f598390ee830cbda09a25cd13fdd1551a410fdec8877d4463b9bc2fc3687ada0 | c6e89940c4b7e05d12c7cb2ebd0729763f15dfc0c3d26f6aab619ab02013d17c |
| `kernel/coq/PLANT-REASONS.tsv` | e3de4d9f709c2ae7a77e105975c9ad9ccfaa6456c384a035aca87ff558f17806 | b549e3b3040c74da5e1cd4888f0c28bc18182ad47c2c9d6cfd9664969fa6a078 |
| `kernel/notes/LIMITATIONS.md` | 073f8291ff10dd2201a5d46445dcf585de96bffcceeb408304fa7a9c1c099788 | 1d8678bd872db2bbc0c60e639a0989acc3c846032d59da0d7be30c07caea571d |
| `tools/ci/inventory.py` | a96baf5b76e9bd3932f3382908556656a32363f23807edf5256b6b7b88078643 | 85f3de26ec6704181968f14e4ff464625156b6d10e84b71d89411b729a4eaec1 |
| `tools/ci/tests/test_check_gate_log.py` | 2d37f735b8709402f43527956a94d66e9e213f43343482dbb8d9642de78db3b7 | 065afef78cda2fbbf62c19c0245a435235f7b3b5c9733c0c67526aebacd72224 |
| `tools/ci/tests/test_inventory.py` | 6c252363a24a368860d8ac588e8b6f52afcb38ef19751150dcc00e4acfddebd7 | 37e9ff09c11c608394a6e77dc926e48978171cfc9bb1435730b84a354aebe727 |

## Corrected forms of exp32, log32, sin32 and cos32: the folder `kernel/coq/raise32` (2026-12-25)

Under the owner's rulings RL-4 (a) and NM-2 (a) of 2026-12-24. Adds the gated folder `kernel/coq/raise32/` (tier
flocq4). No statement or frozen file changes: the four published functions and their statements keep their bytes.

- `Steps.v`: the expressions `exp32d`, `log32c`, `sin32c` and `cos32c`; `RAISE32_Statement.v`: RAISE32, about these
  expressions computed with Flocq's IEEE 754 binary64 operations. On the stated ranges of binary32 x each result is a
  finite binary32 number beside the true value, and it is the nearest one wherever the true value is clear of the
  points halfway between two binary32 numbers. If every input of the ranges is clear, every result is the nearest
  number; that every input is clear is measured outside this tree, not proved. `FROZEN.txt` carries the sha256 of both
  files, computed by the owner before the parts that version 2 adds were proved;
- the other files of the folder: the proof, the identity check, the gate's configuration, the freeze list, and sixteen
  plants with their generator;
- `docs/engineering/RAISE32.md`: what is proved, how, what it does not show, how many inputs the published four get
  wrong, and earlier work;
- `THEOREMS.md`: the folder's rows; `kernel/coq/ANCHORS.md`: its row; `BOUNDARIES.md`: five new rows, and two older rows
  that said of the published four that nothing was known; and the places in the other documents that name the function
  to use where the nearest number is wanted;
- `kernel/coq/PLANT-REASONS.tsv`: what the gate prints for each of the sixteen plants, and why each is refused;
- `tools/ci/tests/`: the predictions for the tree with this folder, and the two test files that list them. In
  `test_inventory.py` the plants that append a sentence to log32's statement file now renew every freeze list that names
  that file; until now only log32's own list did, and this folder's list is the first other one.

What ran, on one host: the folder's gate with `--recheck`, against the owner's sha256 of `FROZEN4.txt`, held 241 of 241
(MEASURED). A run before it had failed one row of 240: one plant was refused at another line than `gate.json` named,
since the proof left a bound to be inferred; the bound is written out now. `THEOREMS.md`, `BOUNDARIES.md`,
`kernel/coq/ANCHORS.md`, `kernel/coq/PLANT-REASONS.tsv`, the folder's `FROZEN.txt` and the four files of
`tools/ci/tests/` are judge files, so the CI judge's digest changes, and the owner sets MK_ANCHOR_CI to the new digest
before the push. The tables list each new or changed file with its sha256.

| New file | sha256 |
|---|---|
| `docs/engineering/RAISE32.md` | b219c7c85be07f9d888733f8acb1862ea5126d8eac0bb5be84961622366eef1b |
| `kernel/coq/raise32/CosGoals.v` | f70dd4add210ec6d5ad91e3f1c37bc1b84d0b69741689b47468f8c32fe5b471a |
| `kernel/coq/raise32/CosProof.v` | f93731753d5bd17bff412dab6a814387e692e1e26a355eb223f6ca5bffd8469d |
| `kernel/coq/raise32/ExpBound.v` | e8b33866b5e85bf026ca4682eebd69eb8c7a260d4847d40e39bd817d89e55c2b |
| `kernel/coq/raise32/ExpGoals.v` | eb189e3023a5b0e2a980c843a2df5384e9b8be1f7c6ab74456c1c2ca3f851d8e |
| `kernel/coq/raise32/ExpProof.v` | 604d83e99d51a029dedb1a2b6de6997854599f440f1701ec56e0aa9a788e1a62 |
| `kernel/coq/raise32/ExpReduce.v` | c4fcb6148bb85fb8e1e6e30b894986c2734776034a9734114e65f571cd3ddbd3 |
| `kernel/coq/raise32/ExpSums.v` | a133ce0b8ee57797204bf892f673b470834857e78d73c8b94c0116c05fe70d25 |
| `kernel/coq/raise32/FROZEN.txt` | 688a3e61f2777f1bb4a8f98574cbf08a9220ab01f88a8e4e4174f2ef7127c835 |
| `kernel/coq/raise32/FROZEN4.txt` | 81757760b41ea0939de8c8cbc8faabab833bc137105e9d16905f7fca040d89ed |
| `kernel/coq/raise32/Final.v` | 362726d66b4548fcd8ffe1ba2f8b585912d906dd0f061780ec5c08fa8aa44c4e |
| `kernel/coq/raise32/Identity.v` | 457c29df8b86e42bcc86b4fddba9f55afcee09ae6e6c95d688de5951443633b9 |
| `kernel/coq/raise32/Lands.v` | a25d3bf4a1237f3c9ebbdb1157bddae70bf4772ea778e87bede5a173ded45709 |
| `kernel/coq/raise32/Link.v` | 6d950b9c709c4c338b902ef3420a521b43ac3d210bee07cebfb6b2609a696a57 |
| `kernel/coq/raise32/LogErr.v` | 552a01d13e5e343aa0b61114908bd4988f83586f1324272ac2915036e06046a6 |
| `kernel/coq/raise32/LogGoals.v` | 7a330717a965ce5665cd4f4fba649ae8a70e81f945fbf60c357a4ea2e06d3b71 |
| `kernel/coq/raise32/LogParts.v` | d5ad82fef0f877a980bbb3ad3650e3b6a8eb4ffac14f562e939d0f2fa5f901d9 |
| `kernel/coq/raise32/LogProof.v` | 063e414e8c5d60c967dcba00cbabca53a8d91a82af03006077cefb9a982ec866 |
| `kernel/coq/raise32/LogSums.v` | f9a6213b3347893bc476c9c0e2683c5905fc16a90ae83cb41a22902dcf4a2c26 |
| `kernel/coq/raise32/OneRound.v` | de4d8c96472fa3f2a7bf9e3ebffe6545cee3c8ebd81fd84c3eab12de46f1c64f |
| `kernel/coq/raise32/RAISE32_Statement.v` | fc956eed16c2b363c10eae264a30941486e791364561d1ee934d478eb06e6fc0 |
| `kernel/coq/raise32/Round64.v` | 2d6409421bace8deff20a92745d539bddbd6d82bff0b4c0f330b7c362f80e7f0 |
| `kernel/coq/raise32/SinGoals.v` | 1b83ac2120cfac1a2ffa64cbb7c36a571e8a836f530120f826d5eae123eb3d9a |
| `kernel/coq/raise32/SinProof.v` | 524ab53df7e21e081fc03d6f03e3dea87ccb7f8298453c7b779efc22f5c69e3a |
| `kernel/coq/raise32/Steps.v` | e1d2f687f98924145759d096f7e59aee34804f2f41a8783dd82c8e65a13e550f |
| `kernel/coq/raise32/Sums.v` | c518c1a062cc7486fa0b23487b7c6491c698a2b4057d59541e7b476227399611 |
| `kernel/coq/raise32/TrigCore.v` | 7f979327e12171a5cb6b7e14324882d8faeff0ca862792b7581e3c9194c635d9 |
| `kernel/coq/raise32/TrigPoly.v` | c7d532dab0a4aec8141d0f1c4d58bf090581db79a6a62d6b9c01b800635094e8 |
| `kernel/coq/raise32/TrigSums.v` | a18aed16299004ed61e0fe33ee52fd5a7a5985231508743a7ab1b9378feb87d4 |
| `kernel/coq/raise32/Walk.v` | 89dbb7223b77dd79d4c49aee9764814e954731457791ed24d7f419d2ba8bd580 |
| `kernel/coq/raise32/gate.json` | ee4deff41e9bd2aaf0061fdf640d8610a0192cfae1ed799b1c8538232474183c |
| `kernel/coq/raise32/plants/Final_admitted_top.v` | 026318691ab9b8c73297b7d7b03fe2451f4e11cc86dce32d4e528b0056d2c75c |
| `kernel/coq/raise32/plants/Final_guard.v` | d2359ffb3b38ba1939d98e2a59b90216a406f232a67c544d308978e726353202 |
| `kernel/coq/raise32/plants/Final_other_statement.v` | ec873ebb98f4b3c1a9ede49bcf708c0ff06f73b40dafd70d87bd719c75a2a94a |
| `kernel/coq/raise32/plants/LogProof_axiom_bound.v` | 767c412d476bbd9627831de17dcfff52d5f9db955f78ce0a212634405b9449f2 |
| `kernel/coq/raise32/plants/LogSums_no_step.v` | 3fca37db29c91209c8dcf0f969e09a711de9f7d09118f94d9069129647fc36e9 |
| `kernel/coq/raise32/plants/RAISE32_Statement_any_input.v` | 02fce563abc56c85e547a135f7bfa5bb282b6358190b58b91f0cdbebba615638 |
| `kernel/coq/raise32/plants/RAISE32_Statement_clear_three.v` | 20c16694ce7ab7a499e65fb465f73e26519cad98ef1639b0fdfc17643a618ce4 |
| `kernel/coq/raise32/plants/RAISE32_Statement_ends_early.v` | 4628d2dd635f331b85a43678cdc5b2b15d74514b9ad8c8a95e755c37bafa55b8 |
| `kernel/coq/raise32/plants/RAISE32_Statement_lands_half.v` | 9a6f8038c0a9b704dc31caebc4e35385c16873e037170983a65f5489e8e84957 |
| `kernel/coq/raise32/plants/RAISE32_Statement_no_clear.v` | edead678c9d63a425d7519dc0044b095551c565e9d350d20eab1002d5b10674a |
| `kernel/coq/raise32/plants/RAISE32_Statement_round_down.v` | 6e935089eaa8e839ad2dc5ed9f70244fabe232d5bb090d54418991036b69728e |
| `kernel/coq/raise32/plants/RAISE32_Statement_small_wide.v` | 8920bb51562cf22998605b4769c6775e8686cfc36ae33202734358c64c70f523 |
| `kernel/coq/raise32/plants/Steps_exp_list.v` | c8f43f98b19b87a6b3d9fa0e2c40200e6b8011410d2cf5337cf4a3837d3ae00a |
| `kernel/coq/raise32/plants/Steps_log_list.v` | ad3a4b0aa3d2f934bdd8230e1c8508cd451c43ffb203c025e7f93bda64a85ea7 |
| `kernel/coq/raise32/plants/Steps_sine_sign.v` | 5fb989fced4e78493560edfde7728bb65acb4a200be60d6a16edaf33837588b9 |
| `kernel/coq/raise32/plants/Sums_root_down.v` | 188abb495b95eef58020315511b7cfec7097e24ab9f36f504d4a471db9eea701 |
| `kernel/coq/raise32/plants/make_plants.py` | 57058babb4a27812c24b133f33b502cb5d52ac402c08b06030ee0107b09bd23a |
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-21.txt` | 8cefb3ae6b6c8859267fe349442c2c029b53855260f41fee3838367b771c3a6e |
| `tools/ci/tests/PREDICTIONS-inventory-38.txt` | 4ac8501e24c5ad6c4170ff630d26537d7833d8bb437481b80e04793d2e480cd2 |

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | cc766da8a41ae0200009872e485804dda3583a375b66126030c1363b8d3b29bc | b4fb0b00308e3a2db2d3776b8720b6a94d16d2d04ae1ccc9c2e3d42438807766 |
| `README.md` | 63e88e69e9ef31d27e78eb9f121985e9960ca01b4550bf3dfa91032e98e113cb | b7b62142cb48dc1e9bbc7adcd72b33799da4f40b40b45b14db1189039ec41ce4 |
| `THEOREMS.md` | 5d5e5c06dc9143b04245c79d9c6dda5f181878b5fa6e46477972fca81b806c47 | 70036cfc133ba2dbecc708500488a32e17bd1e5283391414b18a8726c876e86b |
| `docs/GUARANTEES-LEDGER.md` | 923c1afc8425327b4c9bd8ee1fe030233d9dc33b7e5a877bb3fbfc1c3dee2ad2 | a36fe1380056e27f4c81faa8ff1f72fd4be1ab79de9fa076522d060b3b94501a |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 777524ba6a618ef92f54f9392c179ba18d3b21aedf5458edf6e483935c6e7f11 | e4d3cc3aeb324ed2da1fe7e82ff8d220f5109f36259c543163aface2d6b18353 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 35f2870dd5c5b0a28448279eed570839dcdc3ef80fa27067b8a00efa146951f2 | 1be9b585ea9fb319552cc96c325fdc5b9b524ea8c73646865e526e30945d76bd |
| `kernel/coq/ANCHORS.md` | c6e89940c4b7e05d12c7cb2ebd0729763f15dfc0c3d26f6aab619ab02013d17c | a6efcf42c9f8d4d4461c5d85eb6f7edf5ccde1822914fb7f7fb1584fba81b85a |
| `kernel/coq/PLANT-REASONS.tsv` | b549e3b3040c74da5e1cd4888f0c28bc18182ad47c2c9d6cfd9664969fa6a078 | 86ab6f594e96629b5f4451181eac2a50f9295514356d087210e15850c2127006 |
| `kernel/notes/LIMITATIONS.md` | 1d8678bd872db2bbc0c60e639a0989acc3c846032d59da0d7be30c07caea571d | 0fe69174ed52b9e98fb1380a8a243a10a3f99d83b54416599a073d0d3b0c805d |
| `tools/ci/tests/test_check_gate_log.py` | 065afef78cda2fbbf62c19c0245a435235f7b3b5c9733c0c67526aebacd72224 | 6c0baec07aa9acac7639c3c97b7c4a90f6da1c690804f3a177ae4b99bff62db0 |
| `tools/ci/tests/test_inventory.py` | 37e9ff09c11c608394a6e77dc926e48978171cfc9bb1435730b84a354aebe727 | b4be4e77da0362b0d1c16b459c4a1661f36592fec1a82baa2f8f788e20f86d6c |

## Two more files of plain examples, for `rsqrt32cr` and `raise32` (2026-12-25)

Under ruling NM-2 (a) of 2026-12-24. No statement, proof, freeze list or gate changes.

- `kernel/records/examples/Ex_RSQRT32CR.v` and `Ex_RAISE32.v` (new): plain facts that Coq derives from the statements
  of the two folders and from nothing else about the functions: the computed 1 / square root of 6, e^1, ln 2, and so
  on. Four facts of the second file hold only given `RAISE32_CLEAR`, which is measured and not proved. `EXAMPLES.md`
  there has a line for each, `plants.json` its planted faults, `SHA256.txt` the new files;
- `kernel/records/examples/console-2.txt` (new) is one whole run of the record's own check,
  `kernel/hardening/runs/check_examples-run4-console.txt` (new) the run of `tools/ci/check_examples.py` over the
  longer list;
- `tools/ci/EXAMPLES.txt`: the four results of the two files, so that the CI job `examples` compiles them too;
- `THEOREMS.md`, `BOUNDARIES.md` (the row on the examples) and `kernel/records/INDEX.md`: the new numbers.

MEASURED on 2026-12-25 UTC on one Windows host, in the gate's image: the record's own check, 764 rows, and
`tools/ci/check_examples.py`, 39 rows, every row held. Not run yet: the CI job with these files. No program compares
the words of the page with the facts.

`tools/ci/EXAMPLES.txt`, `BOUNDARIES.md` and `THEOREMS.md` are judge files, so the CI judge's digest changes. The
first table lists the new files with their sha256; the second each changed file with its sha256 before and after.

| New file | sha256 |
|---|---|
| `kernel/hardening/runs/check_examples-run4-console.txt` | d0679a48eb15df4f369901415041e9c62bdbbf9d69654f82a8fd7f3fd81d7ecf |
| `kernel/records/examples/Ex_RAISE32.v` | 4057244233d09b55bcb83592b4f619329c23d6db0d015866ee2ad28c434759f8 |
| `kernel/records/examples/Ex_RSQRT32CR.v` | f1fba156eea5ea511503fb5654434ac95b1f2b83f8a31b86fcf8464e552447bb |
| `kernel/records/examples/console-2.txt` | eb941ecf766c95d0d960b209efd37d421ed5df74771dacdcccc6c7fa31ec17a3 |

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | b4fb0b00308e3a2db2d3776b8720b6a94d16d2d04ae1ccc9c2e3d42438807766 | 03221c65b36fb7a0a67315ba2664a43b5d6875fa0a47f02023ea85d0a9c1492c |
| `THEOREMS.md` | 70036cfc133ba2dbecc708500488a32e17bd1e5283391414b18a8726c876e86b | fafddd7f12f8b0d516d1db1e2159c2524b0832f11c19d811f7443718cc07ae9e |
| `kernel/records/INDEX.md` | 47876ce37a700a711e49476d31db606243328149be27feee9ba3df54b5b9e404 | 744375599a2be91014e0554785a855a31a569c971bf10e2a30aa1039142d3194 |
| `kernel/records/examples/EXAMPLES.md` | f64d65b9ee9bdd074fd9baa4e9c3aade17f76be5790fd81e69a5eb33013908f6 | 56fbc4274d91f3b24c6ea2d4aa97f0cb7e1a26f158797999136331fbef9978e5 |
| `kernel/records/examples/SHA256.txt` | c8fd180ee28c96d1fca22cd915784437201ce642b5818c5c6e06d65fb954434c | 3ff419e29a07089d1fd0252423ae523db48a402882c8d7cbd48588fbfb7a982e |
| `kernel/records/examples/plants.json` | 10c2601e93e71fb8d1e6a43720bb76cd4edefaab5f50f4ce5a8d3fd222e79e77 | c2bcedcfe9f16ab1128d125753253d35e8ebfdf96891f4673c88974373d2a910 |
| `tools/ci/EXAMPLES.txt` | 7e944ca1d7629d62063d5e487dbc38ce2f365f8e348b01821d164a9a2354826a | cf0a9950cd45bb459f3dafb7fe186fbc8730c1dc6f532afb666c83b9a8f7e940 |

## What ran on GitHub for the first time with the last landing (2026-12-25)

No statement, proof, freeze list, gate or program changes. The commit 6733816c, the head of pull request #23, ran on
GitHub in run 51771190366 of `mathkernel-linux.yml` (push) and 51771195292 (pull request), and every gate, 33 of 33,
held in both. The job `examples`, the check of the page on `crql.h`, the present version of the floating-point guard
and the drift check at Verðandi's commit 5dead7f had not run there before; all of them held.

- `docs/engineering/MATHKERNEL-LINUX-CI.md`: a row for that run, and what ran for the first time, with its counts;
- `BOUNDARIES.md`: rows B091, B092, B095, B101, B152 and B153 said that a check had not run on GitHub, or named an
  older version of it; they name this run now. Row B152 still says what has not run there: the two newest files of
  examples;
- `README.md`, `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md` and `kernel/notes/LIMITATIONS.md`: the
  lists of what GitHub's runners repeat.

READ in the jobs' logs and through GitHub's API on 2026-12-25. A run speaks only for its own commit.

`BOUNDARIES.md` is a judge file, so the CI judge's digest changes. The table lists each changed file with its sha256
before and after.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 03221c65b36fb7a0a67315ba2664a43b5d6875fa0a47f02023ea85d0a9c1492c | e09ea7805f00097b9ff681cb1a5db8395a94dbcc3c31c696dc45c0dabe0f6846 |
| `README.md` | b7b62142cb48dc1e9bbc7adcd72b33799da4f40b40b45b14db1189039ec41ce4 | 840f7c5332720ac17db87eb0e82919180645d40c77ab6180f21b89db793f9ce3 |
| `docs/GUARANTEES-LEDGER.md` | a36fe1380056e27f4c81faa8ff1f72fd4be1ab79de9fa076522d060b3b94501a | f611e8d341cd25b14a786a9d8191be1b8fe307c7bf21bc28388aaae6cbeb85e9 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | e4d3cc3aeb324ed2da1fe7e82ff8d220f5109f36259c543163aface2d6b18353 | 52612d0d6056fbd9f3eb3c1fe2ee7178ba4edcb6faf4aa412e0b4725c749bb3c |
| `docs/paper/SYSTEM-GUARANTEES.md` | 1be9b585ea9fb319552cc96c325fdc5b9b524ea8c73646865e526e30945d76bd | f836cd8f7934c35a1627f1b3ae11fc5f76dac31f892c8c04c80f4e1aeea4551f |
| `kernel/notes/LIMITATIONS.md` | 0fe69174ed52b9e98fb1380a8a243a10a3f99d83b54416599a073d0d3b0c805d | 0e139152b85c4de19c3ede063087fcf808f18403b863d101739a87fc09ca9f7b |

## Re-pin: `orlog/` follows Ørlǫg's commit 13790fc, the merge of its pull request #18 (2026-12-25)

`orlog/` is now pinned at Ørlǫg's commit 13790fc7858395495431e64308388c6f7b1764b2 (tree
9923878ff9b283e2ececa93e48e459a63317b020), as the dated note in `PROVENANCE.md` says. The commit's first parent is the
previous pin d1cf4aa, and `orlog/` is now its tree, byte for byte: 4 files changed, 3 added, none removed, every file
with mode 100644. In Ørlǫg the arbiter now keeps the execute bit of a program it has built on POSIX, tries a busy
start again and names libm when it links C; the rest is tests and their evidence. No law, no part of the specification
and no other source file of the language changes. No test of Ørlǫg ran in this tree for this commit; the pull
request's own evidence is `orlog/evidence/posix-selftest-linux.txt` and `orlog/evidence/posix-selftest-windows.txt`.

Row B100 of `BOUNDARIES.md` now says on which pin the drift check held on GitHub, and that on this one it has not run
there yet. Row B125 and `kernel/records/rayline7/README.md` called d1cf4aa the pinned commit; they name it now.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | e09ea7805f00097b9ff681cb1a5db8395a94dbcc3c31c696dc45c0dabe0f6846 | e1344259ab5f2508bcbb6e3325f600e08f33a71b62dfe946fd79fcfd648f32b1 |
| `PROVENANCE.md` | b18f3b3a492efd5d0656659dc13a4f14c34dbaa70928bf73592a29f2bb90b1fa | 0d18220b6c3aa83feeaa0c2dc85d7fced16f6b7667bd36015a7cb07f18354e61 |
| `kernel/records/rayline7/README.md` | 8b7659ccd5ea28870570a8a143faf0d26daa3aed6f42dc6e6d68df6f62f15cbd | 5d34d5cd90f490f77f9a5975f49acf2f37591e5f4495a9049fcbc916534b38f6 |

## Drift classification (the re-pin of `orlog/` to 13790fc) (2026-12-25)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to 13790fc
changes or adds is a RE-PIN row: before is the file here before the re-pin (`absent` for an added file), after its
blob at 13790fc. No other file of `orlog/` differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/evidence/posix-run-path.txt` | absent | ad3106df04988824e5ff765bde75c13cc9fab63112a01f8f1fe2f627cf1a3568 | RE-PIN 13790fc7858395495431e64308388c6f7b1764b2 |
| `orlog/evidence/posix-selftest-linux.txt` | absent | 16e517a4d559dc9f7d1b9133460d6bd60984c39451769ca4186804ef6053c6d9 | RE-PIN 13790fc7858395495431e64308388c6f7b1764b2 |
| `orlog/evidence/posix-selftest-windows.txt` | absent | 5226fb4f71130cb19394554c377a8efda6fff2e2ff78fccd0ead40c6a30ebac3 | RE-PIN 13790fc7858395495431e64308388c6f7b1764b2 |
| `orlog/src/orlog/arbiter.py` | fbf942c049410174f80a7bf37131aa4a6066ad2e21fdebd05559a4c3b50f89f3 | a13479df2582e5bcc373696b1d692dfe37a052d1c92652ff5acca581aaea84ce | RE-PIN 13790fc7858395495431e64308388c6f7b1764b2 |
| `orlog/tests/e21_list_leak.py` | 98a90d634ce5c295c4a1ad017086ebfc74aa066db17fc2ed2f8020b53029ca7c | 6a70469556a297f57f2045cd4d4207429b424e802f12ab78c3fb3c5ebb267013 | RE-PIN 13790fc7858395495431e64308388c6f7b1764b2 |
| `orlog/tests/race_arbiter.py` | 5bfc3ce4eda6dea8a4a23b83221475b2df5e1463d6183d2b49ad8152391476b1 | 70bc7d3e8aa3a08cdea31e66bbe71838ceca0988e32f5ee93ff9e2dcc40bf8f0 | RE-PIN 13790fc7858395495431e64308388c6f7b1764b2 |
| `orlog/tests/selftest.py` | bbe91b80c4457c3c5e9e928c385a603d8d51b019cbf738dfca55f0dfc65bc30d | f5596683ab2fdd32c2eede6e6abc692e3dfac6ae8f0c76cc2dfee966e29830f1 | RE-PIN 13790fc7858395495431e64308388c6f7b1764b2 |

## The CI inventory's lists of named cases (2026-12-28)

Under the owner's ruling SV-3 (a) of 2026-12-28. `tools/ci/inventory.py` refuses some forms in a statement file and in
the definition files that a statement is read with, and keeps lists of single cases that were looked at and let
through, each with its reason. The four folders of the next two sections need 41 more such cases. No rule is loosened
for any other file. Each entry holds for its own file or files: a copied step, a notation and a command word for word;
a name that two files give to two things, or that hides a library's, by the name only.

- `tools/ci/inventory.py`: the 41 entries, one row more, which refuses an entry that no file of the tree needs, and
  its own description brought up to these lists;
- `tools/ci/tests/test_inventory.py` and three lists of predictions (`PREDICTIONS-inventory-39.txt` to
  `-41.txt`): for each kind of case, a tree in which the entry no longer fits must be refused. The third list predicts
  four cases again, with one row more each: the first run had shown that they were not predicted right.

What ran, on one host: with the folders in place the inventory held 392 of 392 rows; each of the 53 entries, taken out
alone, was missed; and all 382 cases of the test came out as predicted (MEASURED). Both files are judge files, so the
CI judge's digest changes, and the owner sets MK_ANCHOR_CI before the push.

| New file | sha256 |
|---|---|
| `tools/ci/tests/PREDICTIONS-inventory-39.txt` | c0c9593124baa696362a9328f5f4e1879bf05b707500a8219285164306aa40b1 |
| `tools/ci/tests/PREDICTIONS-inventory-40.txt` | 0ab788a043227c33e8285391ab5fa1b44429e82521a351eee0ab1ecc2517be27 |
| `tools/ci/tests/PREDICTIONS-inventory-41.txt` | 5d55d71a2dcabc564af87c10281744a971ac547156e2efebc3cf79064295bcc9 |

| File | sha256 before | sha256 after |
|---|---|---|
| `tools/ci/inventory.py` | 85f3de26ec6704181968f14e4ff464625156b6d10e84b71d89411b729a4eaec1 | 47ff965458d0f37a8640036002a7d45fa7f4c27902f796cf4281803b382e80ce |
| `tools/ci/tests/test_inventory.py` | b4be4e77da0362b0d1c16b459c4a1661f36592fec1a82baa2f8f788e20f86d6c | 9920ebd1b3797614e15ee26661fb2aa421698113d1bd9b7bf8bb3fd69bba3d46 |

## 64-bit floating-point arithmetic in 32-bit steps: the folders `sf64`, `sf64f` and `sf64c` (2026-12-28)

Under the owner's rulings OW-2 (a), SV-1 (a), SV-2 (a) and SV-5 (a) of 2026-12-28. Adds three gated folders under
`kernel/coq/` (tier flocq4). No statement or frozen file of another folder changes.

- `sf64`: models of IEEE 754's add, subtract, multiply, divide, square root, comparison, sign change, absolute value
  and format conversion, in steps on 32-bit words, and 23 statements about them: on every pattern the steps give what
  Flocq's operations give, rounded to nearest, ties to even. A NaN that arithmetic, a square root or a conversion
  gives is one quiet NaN; which NaN a sign change or an absolute value of a NaN gives is not stated;
- `sf64f`: seven statements; nine published functions, run on those steps, give the same results as on Flocq's
  operations;
- `sf64c`: a program of such steps, its text in C, `printed/sfx64.inc`, and three statements: the text is what a
  printer in Coq gives for the program, byte for byte (SFX_PRINTED); by a meaning of C written down in `SFX_C.v` the
  program does what the models do (SFX_ALL), and so gives Flocq's results on every 64-bit pattern (SFX_IEEE);
- in each folder the proofs, the identity check, the gate's configuration, the freeze list and the plants (14, 10 and
  14); `docs/engineering/SF64.md`: what is proved, how, what it does not show, and earlier work.

The comments of the statement files were written while the work was still private, and some say so ("draft", "Scratch,
private"). They keep their words, because the owner's sha256 is of the whole file. They also name a header, `sf64.h`,
written by hand: it is not in this tree, and no statement is about it.

What ran, on one host: the gates of the three folders with `--recheck` held 105 of 105, 381 of 381 and 153 of 153
(MEASURED). A run before that of `sf64f` had failed one row of 381, because one plant's expected text was wrong; the
text was corrected and no proof changed. The owner gives the sha256 of each statement file and of each freeze list.

`sf64c` loads one library of Coq, `Coq.Numbers.DecimalString`, that no folder of this tree loaded before, so the first
run of its gate job is expected to fail at that one library; the next section says why, and what follows.

| New file | sha256 |
|---|---|
| `docs/engineering/SF64.md` | 1081d6207457f61a1b771463cd0b3d1be2c5ac72c225efbe9d2fc2b4f0647d25 |
| `kernel/coq/sf64/FROZEN4.txt` | 483dd4eca7df952667d31803ad9f46e6bb12b717e85ee8af982e508e7540d4ed |
| `kernel/coq/sf64/Identity.v` | 70a0a60ff212005ce3dbce4ea01bab83e1eb8f87cbc5c2cab49c258a4b4dedf8 |
| `kernel/coq/sf64/SFA_Fin.v` | c5980d017b3ccd3d5ded802dcca0c1f8a4eeec58c30bfa98f2bb07c7b50caef3 |
| `kernel/coq/sf64/SFA_Flocq.v` | b4db30a915517f5c1a9942d6a4e5de068b8fc20439166e7f8cbe262c9d264d4e |
| `kernel/coq/sf64/SFA_Main.v` | 4886ace1f7f934de216183094a11684efd2438a5d215ec21a86ef72f50a70e7a |
| `kernel/coq/sf64/SFA_Pack.v` | d5fcfffa048a7a5b624602a17e3a51a79d7778d878a98ac3255c5f2390991d3c |
| `kernel/coq/sf64/SFA_Pairs.v` | 11b6571dd96e7fbf7dd5629614643b269a606b41fe6f315ffc1a7d565a4f28f2 |
| `kernel/coq/sf64/SFA_Round.v` | 636a844d4185e402e7ac55d4dce5aa47a573b42bcc927f8341afd3c207d79ac2 |
| `kernel/coq/sf64/SFA_Sum.v` | 2a0cea0067c841017b4a050b6ece5f23cb33b976994a9924dc7b08ac354034f2 |
| `kernel/coq/sf64/SFA_Unp.v` | 3465c2e449e8ad35fdd35a5db3553f9b1877d1e7cc10ae88d03e2f54b6b8c7e9 |
| `kernel/coq/sf64/SFM_Model.v` | d0b9d832220fef6ca76d659b630634bdebae226e9c402e2d4500d294d0a255da |
| `kernel/coq/sf64/SFM_Proof.v` | ea005d68abcf95bf6b9ce01761ad9081ce7c3480cff6a648e1a34219d717dfb2 |
| `kernel/coq/sf64/SFM_Statement.v` | e6e6ad27f1e05ab1d4a33290b2e749d2fde525f57400eca542af37173329bc37 |
| `kernel/coq/sf64/SFM_Words.v` | b918e17cefc2a0a26ad180a4ca3b1ee004c34019f6f53f6f463a6a63d4c78309 |
| `kernel/coq/sf64/SFP_Proof.v` | c3f0b9ab57370f461f0d6b05b6dc7830f85f272a0f07770a82f8d4ebbfd94691 |
| `kernel/coq/sf64/SFQ_Div.v` | 3608893b1f4a775b7ecb9abd93521e0a6281d2061d5a7c9f792b4f416477c9dd |
| `kernel/coq/sf64/SFQ_Model.v` | 5a4c8cf43448958a2b983e65eedf0a35684efff3e8842e3b5f99967dce6e92b1 |
| `kernel/coq/sf64/SFQ_Out.v` | b9a86ec28439370eaeef835a05ae501140b06815e05acf165cd7e09b987a6814 |
| `kernel/coq/sf64/SFQ_Proof.v` | 7b9a2fc26a36f64e346d21cc246ff13a942086a8cacee68c2cd29cf0ef107236 |
| `kernel/coq/sf64/SFQ_Root.v` | b9a6b81b955d40a17e1b1194b918d6a7392daeb362d8d51e30cbb6ef6fef58ff |
| `kernel/coq/sf64/SFQ_Statement.v` | 8f4d0dd4e189cb1568cc497edf5081a847333b3ca1d5a3d91bb6976c678211c7 |
| `kernel/coq/sf64/SFQ_Steps.v` | 0a930f4972f6a9423a48a515b8ec492c65b77cde9ccfd15ecbf1521aafb6fa1e |
| `kernel/coq/sf64/SFR_Real.v` | 94784ddab5f80362fff658854d22446c6693e35e41146cff3c9e5a40d1e3711c |
| `kernel/coq/sf64/SFR_Two.v` | 3a9552927d640d2b03fa0a08e85144daf4d104b0f3a2ff2ac3f66ee8fa9c0d61 |
| `kernel/coq/sf64/SFS_Conv.v` | 4200d8c6722c33748db3a8bd1dad5629853ced43c181406b01a6b65dbf7d847e |
| `kernel/coq/sf64/SFS_Main.v` | c10b0dd17edc26366494e6c15fcbf8a2de292eb18b4521cbdc3f4d1f331cb119 |
| `kernel/coq/sf64/SFS_Model.v` | c0134f3dd4ad89b31a4bd784d637750e8f0ac8adcb1e18fcbbf6acddaede0bc1 |
| `kernel/coq/sf64/SFS_Norm.v` | 089fbb099e3c5dbf59656cc8fa469540f04932186bdf203441e65a77d4f4fd44 |
| `kernel/coq/sf64/SFS_Range.v` | 0833b3417d7e73c5d41366cea7752215127e52e584b253252e93cc150d8b8290 |
| `kernel/coq/sf64/SFS_Statement.v` | 0b3daf5610b8f4fbe257adb4315de00aba341e28b01c582b959a96ebe7f6d83c |
| `kernel/coq/sf64/SFS_Vals.v` | 8c99615fb8ac2d09e966a82b2c2047b801188dbde9606a6e6765a26084d21c5e |
| `kernel/coq/sf64/SFW_Join_Statement.v` | 5cefd290fba188486ac37b27e121277c41cc6e8ea0f56891c521c98410e0a91d |
| `kernel/coq/sf64/SFW_Model.v` | 58f53a2c8f9f8da72a3a7a7090d95ed8e8ba0e2c66c394bb80312088b5e1d4eb |
| `kernel/coq/sf64/SFW_Statement.v` | 2d8c0df1c8fbf56cc28ba945152e91096b9e7bd8b18625aeaf1ce2c91f01e5b4 |
| `kernel/coq/sf64/gate.json` | 9d2423ac15cd0d12fe42c61f161f129fd3e5865abb930f7654d1b8f4f9de1197 |
| `kernel/coq/sf64/plants/SFA_Main_admitted_64.v` | bf3b66f74d743ccaa6f1f9f8ce9b7a079c0f206009584a54158b1589ed1112cb |
| `kernel/coq/sf64/plants/SFM_Model_carry_lost.v` | e403d173188bce1aa7e387d3646d732046a246a670f946e7534bc2274d970dfa |
| `kernel/coq/sf64/plants/SFM_Proof_other_statement.v` | a1e3e5a9432bd043665d1918a0e3442b9b0360aa282483148eacf75acbc911db |
| `kernel/coq/sf64/plants/SFM_Words_no_step.v` | b278ef7a752e2b2069615e6f1d4fb2a9aae6fbdf8a719005ccb617d34f175353 |
| `kernel/coq/sf64/plants/SFP_Proof_axiom_count.v` | 4a000f63cbabb571f3f52f774da827032bfc2f5eb2e546fdec5665390fd21ec8 |
| `kernel/coq/sf64/plants/SFQ_Model_root_place.v` | 740a6ef872a3d13d709266ec9fd682182f002da2d7d21e9a46b43aea00da7b70 |
| `kernel/coq/sf64/plants/SFQ_Model_turn_less.v` | 61f41435c31ee9fc077eda1b8cbfb8f93c59d43e2602140e073461976061625c |
| `kernel/coq/sf64/plants/SFQ_Proof_guard.v` | 24780153e81a0350a0fc30bade1cd8cae1cd4e56f314875a7d1747afeaf1ec66 |
| `kernel/coq/sf64/plants/SFS_Model_order_turned.v` | bedfdbe9a2b0ec4472ddfcf1d97012df12ea45eff72c899070b1d1645b5a5f46 |
| `kernel/coq/sf64/plants/SFS_Model_sign_set.v` | 68c4c43a1d86203cbd9be9d005c144a04b515b8e96ea9eded184b9984586c86a |
| `kernel/coq/sf64/plants/SFS_Statement_narrow_any.v` | eeac9ba39023ec91a1d92d2146e27b74fcd44d76cbd3ee38e4d75ae122656979 |
| `kernel/coq/sf64/plants/SFS_Statement_no_fourth_answer.v` | 94f81af6d592356f9dd7da9778592757b0df201fc0ccfc13347d58ea403e4b8e |
| `kernel/coq/sf64/plants/SFW_Model_add_no_mark.v` | 8691a4d03fc62f53b739f2ae17174f406edf158bb3d8ef28b50ed6e33d56a203 |
| `kernel/coq/sf64/plants/SFW_Statement_ties_away.v` | 0cda2e0bcbe10250507d7d94c41332880fafb9c2fbb8b67d328ee15d328ddbab |
| `kernel/coq/sf64/plants/make_plants.py` | da232abff809db33eb5eed3f15fc7a8d4bee85f30c284cbb43dabfd120ebbd6e |
| `kernel/coq/sf64c/FROZEN4.txt` | bb0c434ba4be0ec64c027881b0b3b5e11fb4ef6663fc1464269d44489d505ba0 |
| `kernel/coq/sf64c/Identity.v` | 4ebf69c3150b5210c39344c57bf69563cc72ee7b473e17870abe9c69e0576fec |
| `kernel/coq/sf64c/SFX_Add.v` | 08833de3e78ac2488f0b6e1d87eedc9430b718338a6b37e3d2e236b5bb28e716 |
| `kernel/coq/sf64c/SFX_C.v` | c36237ccb657af5189b2bff94f007c1786a32d318e1abc348b8c57153e371d6e |
| `kernel/coq/sf64c/SFX_File.v` | e94bfa6c4bd15311495ea9d040192bd6f3519d27f603247169950b4cae4fd68c |
| `kernel/coq/sf64c/SFX_IEEE.v` | ef0bfc2da5c4cfeb3a4ee5b0037786a0cbd57d78c4478355d937b586c230d837 |
| `kernel/coq/sf64c/SFX_IEEE_Statement.v` | ead65ebcfff658832e25cdb2918a7d328fba71d093e0df9701329c1f1999d6b9 |
| `kernel/coq/sf64c/SFX_Loops.v` | 0afcef64659d78f6d249165d470d3819ffc9fe4c044e79e97cc3be7a6d4f00d2 |
| `kernel/coq/sf64c/SFX_Low.v` | 4db635a21a487291ed37167e547feab49b21500aa7392cda8684ea084475af50 |
| `kernel/coq/sf64c/SFX_Mid.v` | 6ef169d7c0f1aadb6bde0c281440f25e3c5a8088381dea3b9da0a7e2d2f5fa2f |
| `kernel/coq/sf64c/SFX_Mul.v` | 28edc939257329b00789865f129f1267ddfdaed802712a8356b79b4f12dc3fd3 |
| `kernel/coq/sf64c/SFX_Pack.v` | d7078bb70f082b2016a5331fa09124dad14a94ddf126589c04ed675b3cbb024f |
| `kernel/coq/sf64c/SFX_Proof.v` | 9c74013ba95ee69aa3e0ef83661f2e2466ce9d11dc12b3309468ed18b0f6d153 |
| `kernel/coq/sf64c/SFX_Sem.v` | bafb00ca8906edd46e1e376e7a42e90373b253562c924d12013d484a73c88465 |
| `kernel/coq/sf64c/SFX_Statement.v` | f620361c9b481fed120cb3c104a0691d2cb85cadb7100e3f7b60bff1a46bca9e |
| `kernel/coq/sf64c/SFX_Steps.v` | d4ecdce0a1e9958984d24a0d75428e6e41ac9f205eadeeb82f62d7a91bed5e76 |
| `kernel/coq/sf64c/SFX_Sum.v` | 82a9db825bd4d2187e7d283eddbf34b860855dcbb191c32a00d26b3f4a223a4a |
| `kernel/coq/sf64c/gate.json` | bef2ca6fa2fbcf5bc1c39b6902070328a6dd694c3104b0fe0dc6a9928ba7d61a |
| `kernel/coq/sf64c/gen/text.py` | 5850bbdc4a243d283bc7fabd83cd68a70fec58815129db4af40ba5d835bf2150 |
| `kernel/coq/sf64c/plants/SFX_Add_borrow_lost.v` | d69119c88dec0afbce38d2f1146ff41e59dde153c95620eb21a84085aee8f2c6 |
| `kernel/coq/sf64c/plants/SFX_C_minus_printed.v` | 21c4d844792e43398d516bb2aebfd5fe38b49c86dcd3fd2bb59a8baa4c75916b |
| `kernel/coq/sf64c/plants/SFX_C_shift_meant.v` | 07ad697c26d0f98ccb475817207ff89bcfa1132d23e31e622acb6da08897b654 |
| `kernel/coq/sf64c/plants/SFX_File_file_byte.v` | 16e017438ad64c43527b8b7ef7cada941a0826e5ebb374f644796de1c1126005 |
| `kernel/coq/sf64c/plants/SFX_IEEE_Statement_high_word_first.v` | bbd0f15ccd025aa5193ba96f1966afb69a26127c73759c8ec6cda10df12145d5 |
| `kernel/coq/sf64c/plants/SFX_IEEE_Statement_sum_for_less.v` | 2d11783932216be09958fdfd217b3c482dc59d64ba873d63d118140ec171195c |
| `kernel/coq/sf64c/plants/SFX_IEEE_axiom_words.v` | 13976e6455d84e6d100449f70da20cb0129470d8969bc4e5140cde123b43c488 |
| `kernel/coq/sf64c/plants/SFX_IEEE_other_statement.v` | 2658d7b9e833156dd875af04d6e63e09ef4c3911b147b795cdd113b073b043bb |
| `kernel/coq/sf64c/plants/SFX_Loops_no_step.v` | 9f0ed237f69f48ba89fb0c913d02019f4fa0ae25088388df1a77a0613ed19acf |
| `kernel/coq/sf64c/plants/SFX_Proof_admitted_all.v` | 08f51a95976ffc04298db34c1e0f7a80e582e52914e99ad0de0733c8160f2d68 |
| `kernel/coq/sf64c/plants/SFX_Proof_guard.v` | 3b549cb5db02b0d6ce522f19c4cab5535c3a1f95dc416f2ee645256c00acb7d6 |
| `kernel/coq/sf64c/plants/SFX_Statement_any_low_word.v` | 9a8a9102d04d011566cd3589c37f28b0a8e4351171bf375c48725f558a719416 |
| `kernel/coq/sf64c/plants/SFX_Steps_sign_set.v` | 579e5a1487da8d254a90554446be79a2fbb22b1c1fa31b150e5137c46ced946d |
| `kernel/coq/sf64c/plants/SFX_Steps_turn_less.v` | 8c311ae0946cd98bb42c0e567f22b2026b9fae11dd186cf58feb61b872a8386f |
| `kernel/coq/sf64c/plants/make_plants.py` | fdc30e957573ab3ffdf7f333394d0447946fc03c9fb0a9b11ad5ba863735ca7e |
| `kernel/coq/sf64c/printed/sfx64.inc` | e3e9e0520cba18f12357e524f91ddb829eb104863759135f825c7461e2d9d257 |
| `kernel/coq/sf64f/FROZEN4.txt` | 8ab95384d725590685ae5e5b2966c9ac6f319719da23925e40b95f248c0d117e |
| `kernel/coq/sf64f/Identity.v` | 95e37869944cf45cec8f0c525adc827df7f4c367fc629f242b8bb03ef4e29c44 |
| `kernel/coq/sf64f/SFC_Carry.v` | 8d0e89c48f9af5ac880f58301a66eac3993b28587758f3a90ea8089a7a49eb5f |
| `kernel/coq/sf64f/SFC_Model.v` | 4f711e1884d69ab35aca6f71e259649ec41b9d74bc501fcd94809aad6999f956 |
| `kernel/coq/sf64f/SFC_Proof.v` | 8ebeaea3a9601c6d69f2dbe863b53ac6d1e3c4ef0071d2aa435156ef0dbfb800 |
| `kernel/coq/sf64f/SFC_Round.v` | d2d108f91b632837887211f546360af69e8b2cd4f391c38771df9c87ef4410dc |
| `kernel/coq/sf64f/SFC_Statement.v` | f37c57eef3a7bf412ba1b39a67aa7554bde93f56915a54e20312f2f65be6f315 |
| `kernel/coq/sf64f/gate.json` | 234465ea1ceff56b7755bbdcb3e16469e4711c6b417444dfce3522ea4defae36 |
| `kernel/coq/sf64f/plants/SFC_Carry_eleven_squares.v` | 08c9fc8dcc2929893cd016ecadd9666fa87426d7607962f1a1757283d3b5221c |
| `kernel/coq/sf64f/plants/SFC_Carry_other_statement.v` | 1b4bc3515fc4bdfc5584faebf7f21caadcad04e52d84abcaa19cdedaa6007635 |
| `kernel/coq/sf64f/plants/SFC_Model_at_most.v` | 21a5dd84a1723cc4fe84ef47151542879c409a400f46a4f8bc3211b85d23f275 |
| `kernel/coq/sf64f/plants/SFC_Model_ends_cut.v` | 201b62afedea64c907e0bc39813fbb2b40c6cf1fb0cd03e9d15d534fec7944f6 |
| `kernel/coq/sf64f/plants/SFC_Model_sign_lost.v` | a398b9f6f54a602055ad9f64d497ba944d670cb9a5e9ec3e576a7354e3183edb |
| `kernel/coq/sf64f/plants/SFC_Proof_admitted_path.v` | 1456d895a3a5ab1a0570c85a52a306467c9134de05eb822fe76d9c9cd486d285 |
| `kernel/coq/sf64f/plants/SFC_Proof_axiom_match.v` | 3795049d9cb46e2173c15d15edd3a4beb605083731c0f978974304ae6e590007 |
| `kernel/coq/sf64f/plants/SFC_Proof_guard.v` | a262903e51ede8fedc2d726035e4bf505ebab8120d35a84601ddb7212925a245 |
| `kernel/coq/sf64f/plants/SFC_Statement_any_record.v` | 53d73916d8538684a47bd3caa79b354415255c249577b904a0353f25f0a7b42e |
| `kernel/coq/sf64f/plants/SFC_Statement_round_turned.v` | 8c675dc0d79614ff1062c0eaeee200a5ffa43631951a6d32c79c389775af8317 |
| `kernel/coq/sf64f/plants/make_plants.py` | e82284b7ecd16605df140b378f3687c7297d87d9a7aa7289718becfdf6ed41d4 |

| File | sha256 before | sha256 after |
|---|---|---|

## A 128-bit product's upper half, printed in four languages: the folder `kernel/coq/mulhi128` (2026-12-28)

Under the owner's rulings OW-2 (a), PF-6 (a), SV-2 (a) and SV-4 (a). Adds one gated folder (tier noaxiom).

- a small language of programs on 32-bit words (`PC_W32_Contract.v`), with printers in Coq that write a program as C,
  Rust, Python and Ørlǫg, and meanings of the four languages, written down as far as the printed texts use them;
- one program of 376 instructions and its four texts (`printed/`); `MULHI128_Statement.v`: the program does the steps
  of the function `crql_mulhi` of `kernel/coq/sincos32c/crql.h`, as a model in Coq has them; the steps give the upper
  half of the product of two 128-bit numbers; the printers give the four files, byte for byte; and each text
  (of the Ørlǫg text, its procedure), by its meaning, gives on every sixteen 32-bit words what the program gives;
- the proofs, the identity check, the gate's configuration, the freeze list `FROZEN5.txt` and fifteen plants;
  `docs/engineering/MULHI128.md`: what is proved, how, what it does not show, and earlier work.

What ran, on one host: the folder's gate with `--recheck` held 110 of 110 (MEASURED). A run before it held as well, but
two of its plants were then found to change nothing that the program gives, by running them; they were replaced by two
that do, and the gate ran again. No statement and no proof changed. The comments of `PC_Mulhi_Statement.v` still say
"draft 2" and "Scratch": they keep their words, because the owner's sha256 is of the whole file.

The folder loads one library of Coq, `Coq.Vectors.Fin`, that no folder of this tree loaded before, as `sf64c` does with
`Coq.Numbers.DecimalString`. The sha256 of a library as CI's image builds it can only be read from a CI run, so neither
is in `kernel/coq/EXPECTED-CI-LIBRARIES.txt` yet: the first run of these two folders' gate jobs is expected to fail,
each at its one library, and the two lines are added in a commit of their own (rulings SV-6 (a) and SV-7 (a), as LS-3
(a) of 2026-12-05 did it before).

| New file | sha256 |
|---|---|
| `docs/engineering/MULHI128.md` | 850a6729bc81ea0847e87fe4f682de0c4e4e23eb0c18ba7732443ae656c359c4 |
| `kernel/coq/mulhi128/FROZEN5.txt` | 8c4211fa59463acc12c47781f287e12785c37b731b97cfbd1a2113729e5ca82c |
| `kernel/coq/mulhi128/Identity.v` | 323acfcb6cdf39893d82fa9d8f93ce5215f9d320f5900281f2dd8719b2dc80ef |
| `kernel/coq/mulhi128/MULHI128_Proof.v` | 5e207a4a6675d7555fd7cdb771d14b81a2d467dc9e88c72df6470f1e5894bd75 |
| `kernel/coq/mulhi128/MULHI128_Statement.v` | e3f79ad0a6369b00e9714afe6848afda266db63c16b89963d0a18dec5675155d |
| `kernel/coq/mulhi128/PC_Back.v` | f90d348717204013173b03eb97b65d242fac21e87578699a9ea92d56f2e67b0f |
| `kernel/coq/mulhi128/PC_Back_C.v` | 0d2c2e20aa2a9c2037b531100ceeaf31e51a1e4176fec3b90a077cb48e181083 |
| `kernel/coq/mulhi128/PC_Back_L.v` | 5e6d2b523d19f5a46e2efcfbfa0cbfe16f329b1b5e4698dd965738a49c5c32b6 |
| `kernel/coq/mulhi128/PC_Back_RP.v` | 15eec54d16cacfa3ba4d81394456d4610ec36f37555332307a8e754c21b46fa0 |
| `kernel/coq/mulhi128/PC_Check.v` | 8bc759079bf5720de243e9b7e1910cd17ac30f65a91ae14af1255e4ff36a029e |
| `kernel/coq/mulhi128/PC_File_c.v` | 48a17f2daa0fe671d8bcddac3d25df617c277d5708176168add276b7883909f7 |
| `kernel/coq/mulhi128/PC_File_orl.v` | 3d71f3b96d6eb15c3e1f612587496e87173016fa9decc8b01381ab7226773e6c |
| `kernel/coq/mulhi128/PC_File_py.v` | 43e7ecd399135f34d657e13561d5445b23644772d6490da18799320ad5087e9a |
| `kernel/coq/mulhi128/PC_File_rs.v` | 7613ba764f8e741d4911c19d70a661f10c090bc2d189e03d8a17bb2b93390251 |
| `kernel/coq/mulhi128/PC_File_w32.v` | 71b72cf3ae3bbc5bbe511b2444dadf1c8e9aef11698943b9b158d2e8e57f43fe |
| `kernel/coq/mulhi128/PC_Mulhi_Cut.v` | 994b1361834970a3e1799709ce811000701b48c9a62d66e91763d6bb8e8948a6 |
| `kernel/coq/mulhi128/PC_Mulhi_Kernel.v` | 9fb54d499d756df3698246dbc1bc8efa036b9fa5f5e7cbe8dabf3566acecb640 |
| `kernel/coq/mulhi128/PC_Mulhi_Statement.v` | 228775ba5727abc39e1814ee5305b773b0d39002e64351e9ba9c987d1cc3c5f0 |
| `kernel/coq/mulhi128/PC_Mulhi_Steps.v` | 2fd1471f1aa1e676e83e4a7dc875f497696b7dcdf2eea18ac2cbe48678749fd0 |
| `kernel/coq/mulhi128/PC_Print.v` | 665d158a368bed03030ff624cf2ff996c2dedaaf40b1401208622b9d59eab3b4 |
| `kernel/coq/mulhi128/PC_Print_Law2.v` | c2ca64cdc5201f10aad0b2675ca8f29163cfdc9190fb56f150a90d07e3f32e08 |
| `kernel/coq/mulhi128/PC_Program.v` | f853b87a250f25474a0504b190f54582c4bc06790f1883197c7a87f2b3e401ce |
| `kernel/coq/mulhi128/PC_Read.v` | c98b37fa056a96626734523eefa1dde1fbda79139e37fe2cf6be7e4c3df6e00d |
| `kernel/coq/mulhi128/PC_Read_C.v` | ed77f804bc5178fdfaac686a43232383bb252b51321a7d1303bb4af081c3013e |
| `kernel/coq/mulhi128/PC_Read_L.v` | 97467b553f2c6cd6eaf6ef60c6473cdc71e67af763e5a729a049512bc3d02255 |
| `kernel/coq/mulhi128/PC_Read_RP.v` | c253a22c3a7efc3fd10200c23b588a0565d6b0c1446f5aac6e867f0a71189a06 |
| `kernel/coq/mulhi128/PC_Sym.v` | 77da303e809be35ff2dbcc31c04577a334f6de2857390ed5fa2729941fce9e12 |
| `kernel/coq/mulhi128/PC_W32_Contract.v` | c1ec02e3ac56427f772606a91f3424c4bc41f4840cce05b49eb62d5744bb6830 |
| `kernel/coq/mulhi128/PC_W32_Unfold.v` | 90c30eea76af9468f5a4c5bf93b81f0eb0f852870f98883a156cf680544165a5 |
| `kernel/coq/mulhi128/PC_W32_Words.v` | 1dac48a3c297a441263974baf2644f52a84f45979631d9f4fc88ae11affb0987 |
| `kernel/coq/mulhi128/gate.json` | 29d024dd213ce6bdf53405298ecfd10c89baf61845d793f3222e0f925394b9e7 |
| `kernel/coq/mulhi128/gen/texts.py` | a0ff1ee7d465bd0bb7742efa2f6b87aff54b5c47787b956802e13dca7f1dbf3e |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_admitted_value.v` | 56e9ab849e20fcb023ba7365324686f5d5080e0674ca595321b9ebc263c9d616 |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_axiom_total.v` | ef2b18de3ec0fbe63263f1771231bf193bcd931165db01aa1d9b3fe1aa254553 |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_other_statement.v` | 8e936257e6a1eecd3b3c7b6f0dacd09fbfd720df253d890c9892b41a92bf9266 |
| `kernel/coq/mulhi128/plants/MULHI128_Statement_any_words.v` | bd4bfeef645d0ce85ca27f37e643a3846a761eaafc7196bf8777b6cf6e94b7c0 |
| `kernel/coq/mulhi128/plants/PC_File_rs_file_byte.v` | bf8ece74f3957f9cdbbf0018dc8481496c6931494ecd839b775d37500e845c1a |
| `kernel/coq/mulhi128/plants/PC_Mulhi_Cut_no_step.v` | bb8d9bafba472cf221b4b9539c25c5d5c2cc57ca63fddf7db961f3a0d55db254 |
| `kernel/coq/mulhi128/plants/PC_Mulhi_Statement_half_too_low.v` | 097ec960e2d8d220a55e9b26348c5d683fb6c1f5679bb13885bf1a6592904af6 |
| `kernel/coq/mulhi128/plants/PC_Mulhi_Steps_guard.v` | 38d44679a510d06baa16812056b6afa5a9b42dc16afcbcbf478b2a6faae41d27 |
| `kernel/coq/mulhi128/plants/PC_Print_minus_printed.v` | 667deb5fd4c7515b5fb3878515c713516e141a26b35456627757340f794281e5 |
| `kernel/coq/mulhi128/plants/PC_Program_half_kept.v` | b17e967bb2123a478cbf0aaa5aa56c11768ad0e8d7b3f13e4b29468c88ea5f8b |
| `kernel/coq/mulhi128/plants/PC_Program_head_digit.v` | 89114259bafa52153cda68b4ff684ed4fe4672ab1ee12a82891b9b92137eef8d |
| `kernel/coq/mulhi128/plants/PC_Program_shift_less.v` | 649b092612db8855453aef80f60061d40107839eaa34052234a0260d8988980a |
| `kernel/coq/mulhi128/plants/PC_Program_sum_place.v` | fe471167d2aad18ef4b4eb219f92e7fe2d7751ecc746e7661d5b2455cbba0cde |
| `kernel/coq/mulhi128/plants/PC_Read_C_shift_meant.v` | c2b2e5f39a31e45a08891ab0e84c325f537ecbfe4d62cca966d5fd753da96bc9 |
| `kernel/coq/mulhi128/plants/PC_Read_L_product_meant.v` | 4699b2d10c74ca3287484124e739a3e8131b56879d7972d8cfd48e6cd672b98d |
| `kernel/coq/mulhi128/plants/make_plants.py` | eaa17103ecdc5c4fde2dee8365ea71057ea42e98f505370ae9881438b788d62f |
| `kernel/coq/mulhi128/printed/pc_s1_1.c.txt` | dacd181f745132c75020305430730354af444699dfd5aa59218f95f4ebdd4452 |
| `kernel/coq/mulhi128/printed/pc_s1_1.orl.txt` | 7ec4f313874e8e80972d6ee21b620fc70135d1cfedf284a54954af5425933b10 |
| `kernel/coq/mulhi128/printed/pc_s1_1.py.txt` | 5bc32034763c285936ce04c4cf292e39480cf936a0236a07658030bfe108d733 |
| `kernel/coq/mulhi128/printed/pc_s1_1.rs.txt` | 8b86b56fa3c275fa99c196f00bf84951676645d8cee84ae6b41fada7dd2b6847 |
| `kernel/coq/mulhi128/printed/pc_s1_1.w32.txt` | 848b3a4dadb27817f9a6cb43ea1ce7005f3bcfaf52658d30d29f3af2084b6068 |
| `kernel/coq/mulhi128/printed/rows.txt` | 3667aa34f55bcaae8947a4ef90aaa35e362fe8fad9c0cc275ce306cdf28b5aaf |

| File | sha256 before | sha256 after |
|---|---|---|

## A test of the program texts that Coq printed: `demo/printed` (2026-12-28)

- `demo/printed/`: `check_printed.py` builds `kernel/coq/sf64c/printed/sfx64.inc` and the C, Rust and Python texts of
  `kernel/coq/mulhi128/printed/`, runs them, and compares what they give with the computer's own 64-bit arithmetic and
  with Python's whole numbers. Five planted faults must be seen, and a sixth, in the Rust
  text, where rustc is named. The two C programs refuse to build where `int` has another width than 32 bits;
- `.github/workflows/mathkernel-linux.yml`: one step more in the job `dxmc`, which runs this with GCC and clang on
  x86-64 and arm64 and holds the sha256 of its three files.

What ran, on one host: 16 of 16 rows on Windows with clang and rustc, and 20 of 20 in a Linux container with GCC,
clang and rustc (MEASURED). It is a test on some inputs and no proof: what is proved of the texts stands in the two
folders. The workflow is a judge file. The step has not run on GitHub yet (NOT_MEASURED).

| New file | sha256 |
|---|---|
| `demo/printed/README.md` | 22bd69c9d983ba50e8a0fed692ca8174b16027ea474eadbafb21c9e76c0b1a38 |
| `demo/printed/check_printed.py` | 1e47075dc1c4684e6b0188eee5c9e232de72c73208b54effec868d727980f42d |
| `demo/printed/mulhi128.c` | d72280e13d1f46e8f17162d7233ed5fbbe735dc76972f4336375dba8970d2567 |
| `demo/printed/mulhi128.rs` | 7e3874cdfe38de88a1ff290b047cde8c07f0e2c8c4992171725f837844aaada2 |
| `demo/printed/sfx64.c` | 55564af483687439012744389b43bbaabbfa82be33443bbbf5cf3275970d524d |

| File | sha256 before | sha256 after |
|---|---|---|
| `.github/workflows/mathkernel-linux.yml` | 23921f7a67781c191068ab32dfbcac4a3289492ee64b1bce4b8a8421db816739 | 5e0edb046263da81945160f32887117931aec8f091e68c5f8873cf3d52d1ae87 |

## Plain examples for two more statement files (2026-12-28)

- `kernel/records/examples/Ex_SFX_IEEE.v` and `Ex_MULHI128.v`: facts about written-out numbers, which Coq derives from
  the statements of `sf64c` and `mulhi128` alone, such as 0.1 + 0.2 = 0.30000000000000004; `EXAMPLES.md`: the same in
  words; `plants.json`: 17 wrong statements and three wrong numbers, which must be refused, and why eight other
  statement files have no example of their own yet;
- `check_examples.py` there: it refused every file of definitions that holds the word `Declare`; now `Declare Scope`,
  which only names a set of notations, passes, and every other form is refused as before;
- `console-3.txt`: a whole run; `tools/ci/EXAMPLES.txt`: the two files, so that CI compiles them on every push.

What ran, on one host: the examples' own check, 656 facts and 833 of 833 rows; and CI's own check of the same files,
39 of 39 rows (MEASURED).

| New file | sha256 |
|---|---|
| `kernel/hardening/runs/check_examples-run5-console.txt` | df9c71c1927e0a4def10abef961cd68daaef01be63b9e6a89e11e6eceaff988f |
| `kernel/records/examples/Ex_MULHI128.v` | ea21cf79a1d626efb39c43527507858fbab4603b4895c20959d92eef7a31de18 |
| `kernel/records/examples/Ex_SFX_IEEE.v` | c2e0e2707b9b147133e436a3079992e16d1763742bc1b04c7b5a0627a9e37286 |
| `kernel/records/examples/console-3.txt` | 0fedcfded38064529f6d44426be3af186ef64f1a0d4845872a4acb0284c63ff3 |

| File | sha256 before | sha256 after |
|---|---|---|
| `kernel/records/examples/EXAMPLES.md` | 56fbc4274d91f3b24c6ea2d4aa97f0cb7e1a26f158797999136331fbef9978e5 | ea7d47a6f9652406902db0101c9e549a56fd29617b76d0a78a153b2f7c99e21f |
| `kernel/records/examples/SHA256.txt` | 3ff419e29a07089d1fd0252423ae523db48a402882c8d7cbd48588fbfb7a982e | 762decb329044e4273865d98920be123cdf894af1c2936d81da6b4b948360713 |
| `kernel/records/examples/check_examples.py` | 8206fb387610807b8818d519cbed86089622e34614418fb53e7ecba71072cfde | 2ab695afd7a7d6681e10ac5db61da38cf3687ef36cb43b31098dc31695505e49 |
| `kernel/records/examples/plants.json` | c2bcedcfe9f16ab1128d125753253d35e8ebfdf96891f4673c88974373d2a910 | bb4e5e5fcc5e65cc7523e245bb820a595cfeb5f0fbef11c111713ee224af37a2 |
| `tools/ci/EXAMPLES.txt` | cf0a9950cd45bb459f3dafb7fe186fbc8730c1dc6f532afb666c83b9a8f7e940 | 2818b44076f4560e1e90e1b88b79abe469814e4dd4ecc34ac1af247490b1a5a9 |

## The rows of the four new folders in the tree's documents (2026-12-28)

`sf64`, `sf64f`, `sf64c` and `mulhi128` get their places in the documents that every gated folder stands in.

- `THEOREMS.md`: the counts, the run and the statements of each; `README.md`: what each statement says, in words, the
  files, and earlier work by others; `BOUNDARIES.md`: seven new rows, B163 to B169, on what is not covered: a compiler,
  a processor, exception flags, other rounding modes, and time;
- `kernel/coq/ANCHORS.md`: four rows; `kernel/coq/PLANT-REASONS.tsv`: what the gate prints for each of the 53 planted
  copies, and why each is refused;
- `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `kernel/notes/LIMITATIONS.md`: the same results and
  limits in their words; older sentences there, in `README.md` and in `BOUNDARIES.md` said that no statement speaks of a
  program's text and that one printer exists: they now name `sf64c` and `mulhi128`;
- `kernel/records/INDEX.md`: the examples' new console; `tools/ci/tests/`: the predictions for the log check on a tree
  with these folders;
- `docs/engineering/MATHKERNEL-LINUX-CI.md`: the new step, and main's run of 2026-12-28, in which the gates of
  `rsqrt32cr` and `raise32` and the examples of these two folders held on GitHub.

Several sentences spoke of "all" planted copies and gave the number of the first 33 folders, 359, though two folders had
come since. They now say which folders they are about. What agents found by reading the copies one by one is said of
those 359 only.

What ran, on one host: `tools/ci/check_boundaries.py` 9 of 9 rows, `tools/check_manifests.py` 16 of 16 and
`tools/ci/inventory.py` 392 of 392 (MEASURED). `AGENTS.md` names the two lists of names that two statement files may
share. `THEOREMS.md`, `BOUNDARIES.md`, `ANCHORS.md`, `PLANT-REASONS.tsv` and the files of `tools/ci/tests/` are judge
files.

| New file | sha256 |
|---|---|
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-22.txt` | f9e7bd81f0dd0d1565306e51f8b99b5e1fd0b061449ef730a94c1fac8df2cde6 |

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | 1f4811139a6e785799fa6d88f6da38cd5d181a01f1a12b759c7815ef583e396e | c7038c853d29857fa6557fb75c25d79b82837238ef95715279604fa9fea45268 |
| `BOUNDARIES.md` | e1344259ab5f2508bcbb6e3325f600e08f33a71b62dfe946fd79fcfd648f32b1 | aeb47c777b18657f505ee823e82c085a2b97cb922df4c9793c28cc0fd74ef48d |
| `README.md` | 840f7c5332720ac17db87eb0e82919180645d40c77ab6180f21b89db793f9ce3 | f66a3593e35cfa5854a949f58bda5cee1a3cb652cd45d012aa25c19fb0c39306 |
| `THEOREMS.md` | fafddd7f12f8b0d516d1db1e2159c2524b0832f11c19d811f7443718cc07ae9e | b5e4fe136871fcafada247c08f7a1e8b2aa22b479c62484a4af38def19d31000 |
| `docs/GUARANTEES-LEDGER.md` | f611e8d341cd25b14a786a9d8191be1b8fe307c7bf21bc28388aaae6cbeb85e9 | d46d5d899a370710f2eceab1840bcbc55576de329cb77474c621b9b4c0cfc810 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 52612d0d6056fbd9f3eb3c1fe2ee7178ba4edcb6faf4aa412e0b4725c749bb3c | c66771768f398a94037e6998f063ed30431b353618affde33ed99f82c4640b99 |
| `docs/paper/SYSTEM-GUARANTEES.md` | f836cd8f7934c35a1627f1b3ae11fc5f76dac31f892c8c04c80f4e1aeea4551f | 87d4df3820593e27b5cc487a81761d3d90af7e57d506dd5e1befecca081cb4cc |
| `kernel/coq/ANCHORS.md` | a6efcf42c9f8d4d4461c5d85eb6f7edf5ccde1822914fb7f7fb1584fba81b85a | a571c152a290afbae3255e35efc5489ffd4a5d19ada6966cb2b415173cbb7528 |
| `kernel/coq/PLANT-REASONS.tsv` | 86ab6f594e96629b5f4451181eac2a50f9295514356d087210e15850c2127006 | 85248825c8ab2366f9df5806f230dfc12425d31cc521df63bfe4d7377bf6c012 |
| `kernel/notes/LIMITATIONS.md` | 0e139152b85c4de19c3ede063087fcf808f18403b863d101739a87fc09ca9f7b | 1b3080f8cb10a4869ce1ba994788b62f624ee565ae2ad57f7ca1fa786ed9f123 |
| `kernel/records/INDEX.md` | 744375599a2be91014e0554785a855a31a569c971bf10e2a30aa1039142d3194 | 0e2ca62a635a888dd1dbd636ba9579b5a2fdf029e8acb81c125a992bdbb35853 |
| `tools/ci/tests/test_check_gate_log.py` | 6c0baec07aa9acac7639c3c97b7c4a90f6da1c690804f3a177ae4b99bff62db0 | 492e18bc2091ed159be2515a2b9aef1915e4d11f40dc30949a64414db9161871 |

## Re-pin: `orlog/` follows Ørlǫg's commit 8e41c08, the merge of its pull request #20 (2026-12-28)

`orlog/` is now pinned at Ørlǫg's commit 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 (tree
6ed48f36aebd3c8e785387b2148fb43b08beb3b3), as the dated note in `PROVENANCE.md` says. The commit follows the previous
pin 13790fc by two merges, of the pull requests #19 and #20, and `orlog/` is now its tree, byte for byte: 36 files
changed, 85 added, none removed, every file with mode 100644. Of the 85, 73 are probes of the twin's fourth round. The
language gains three refusals when a text is compiled (`orlog/SPEC.md`, section 17); the reference, the three
generators, the runtimes, the arbiter and the court change. No test of Ørlǫg ran in this tree for this commit; the
consoles that came with the two are `orlog/evidence/probes4-first-run.txt` and `orlog/evidence/probes4-run.txt`.

Row B100 of `BOUNDARIES.md` says that the drift check held on this pin here and has not run on GitHub yet;
`kernel/records/rayline7/README.md` says that the law of the ray line has not run again since.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | aeb47c777b18657f505ee823e82c085a2b97cb922df4c9793c28cc0fd74ef48d | 60ee03e98d851f1936b1085b4e8a0594722935d1657300f1a1625d4f6e906b82 |
| `PROVENANCE.md` | 0d18220b6c3aa83feeaa0c2dc85d7fced16f6b7667bd36015a7cb07f18354e61 | 9f7778398234710d87789808ea5a71dcf997abae1475f9867f1b3e04babdee53 |
| `kernel/records/rayline7/README.md` | 5d34d5cd90f490f77f9a5975f49acf2f37591e5f4495a9049fcbc916534b38f6 | ec8998a0b1a7866eadf7a24c9e0f5cf3d9f8d070c88bc993181e5a86cf31ecf8 |

## Drift classification (the re-pin of `orlog/` to 8e41c08) (2026-12-28)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to 8e41c08
changes or adds is a RE-PIN row: before is the file here before the re-pin (`absent` for an added file), after its
blob at 8e41c08. No other file of `orlog/` differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/.gitignore` | b340000c4564071ad7dd9448d8f2afa565c3c27d71f52b7edcf1e19b6c15b5ae | 6064f14a5ec60ea66104798519315e86fa32bd777c3a969c2732a0ee77e12444 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/AGENTS.md` | 3ff4716a6a928c5888aee403e9666d594bb163bdb09ea9950067ae6b1f427622 | 00b2c5f3c2acf6ec4bdd87797e75e969b480228b1409ef247b032e16cf869144 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/DOCTRINE.md` | c183d309180c3c20a4020a5a09b8e347dd1adc0e1bd7f0c4a54265940e84227b | a3d4252f9c9af054bb94c32d13abee72ded8980f6e1d60a50efb33fc46bd58b6 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/ERRATA.md` | 0a1a90606cb44359fb9c8cc59af0d6594b58aa9cd263ee630c4424e1582467d5 | 4980718a21335ea4dfba3e0647a521f481a5341ccd9cf972c24e481aabfe8005 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/README.md` | 9ce3b9f3cd79e474e7169e653698c33b250001b766a147bdebb02674b50ba0d3 | eadd779029cdc860400c70dd30089f8472d850cd612f3760483ad695285a177d | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/RUNTIME-SPEC.md` | 055679ce28aa14ffe227df54d49e8293854c44fb8c90139113358b1b9408db9c | 7a7a9315580ae2ee04cf7bae8405f9eb26efeae28a9bf18417f9d18bdc96b403 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/SPEC.md` | 3cd50c552032a9da9cf7f173fa0ede8069d2e288db690ec7197c7d1b805a86f1 | 5ba4ee5c773ef01903b4128b3497705ed53351729284e91add08a943ee2c04a9 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/STATUS.md` | a9543fbeef45bdfcc5410650e80c8a218b2421f813a4be8550ef2148c2bf50df | ba0d8f304418b0e281bbc3bd806bd8a5db5386d06ee46be82ca64928b9b85e36 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/evidence/probes4-first-run.txt` | absent | f0ff5bde89b3f1bc91bfb5f3a8032d2a701f0828e1497e57e35a4507f4e949b5 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/evidence/probes4-run.txt` | absent | 9dcd3bf2372ffbb8c01c53c40d432f397be78680dfa0ec798c3a6e1ff46d92ff | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/orl.py` | b28718e8bb746a622f2c14146f73b9b6a153e9044df36f3728a8eb9b6510368a | de84b3421e818dc91294d09d10c1fae874ae71513da8820ed23aa83da2774b03 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/research/logb-scaleb/PRIOR-ART.md` | cc239126a3437cdef2f70cd23af84978175afef86d70017a53e229062622c4d6 | 13068e784cd8d84a0b4ac33687276c1c6974cec0d650afc68178456550d6496e | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/research/logb-scaleb/README.md` | c4f8449622710a29fac5712980481056a3fd92e246df4946a54935ad4af18a5a | e6bcfbe98cfc61f1c686e5e1d48c31db32df1d9f0b646021811168ddbe29cdd7 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/research/rust-core/LAW-FORMAT-0-DRAFT-10.md` | absent | 0ecfd98f9f4b207d61d0d025a336f9319a7b1ed8e4539a5eacb8c2b6173a397d | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/research/rust-core/gen_worked_10.py` | absent | 04c6a4c3122998dfce780b98a30a0677ea2c096fddde3d1769eaf7546b4087fb | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/research/rust-core/worked-examples-10.md` | absent | 6b4784b84b998c416ec4a42af165f6ad147069d9db6fb3087574e4215d39edb8 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/rt_c/NOTES.md` | 228612a15e709104975390cd429c6bb8bc3b5fef6197b76c3bd7bafac372282a | e3f6d90521266acd2ade15f7d55e6cebd7a15242d4847abc9794e30676913f47 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/rt_c/orlog_rt.h` | 77b485d23d95b346548d415fcbd0d19627871fa1ab5c019a6c1bf2eb3c44e866 | c48e6997c1eb72d53d25dec1771039b90bfca2029899392577a2902f71ec492b | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/rt_rs/NOTES.md` | 8b4a6fcb3da311e7b5a361f9069b02a428594a79fcffd012888f7475f507b02d | 47b3907b4fb86be589520ca7a9fc39a0e3f37cc7259096ed7258508de27c18e8 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/arbiter.py` | a13479df2582e5bcc373696b1d692dfe37a052d1c92652ff5acca581aaea84ce | 695fbce64f36f5b6495465c72e2c3d7f6c82c839912eef87c19776196325ba58 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/canon.py` | f69a227ce372aa3898893993ea70d67b5cfda95fc235e8d1e456778d85eb6a24 | 1ae2377290048e90e4099319cc199958a2258b6c67fd6ae5aca679a60b0c6199 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/court.py` | 44a9b81e25d6a24155c0bcb081fcc3d851704a66569b4ed38fc695e36b3b3455 | 1bb7ca18b071dc1c3ccbe30d1d6ce53d0a3747852a602a7b609c22f7bee16ad5 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/front.py` | f826228f2fdb703c1001de21190008dc622c3de53932e942637af478616adafd | fc71687434ff9004ff67c22f935548e9ea84725b426a9b741b0aadc7a3aa4895 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/gen_c.py` | 57ca24a16731c22308eca8d9143deffdd66038eebfbc0568cea90b68df79023a | 726727c17266d0f316845f97cbe58a830dbc5019b550e9f17f6a952bf07e9fe9 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/gen_py.py` | 4da95ce53172719bad1c004ed963b5475395f9daefecb4c9117de4c14fafb697 | 17f0c731ae9407f73f48ecda11dd2cb043ef9e9b6138d67a124cbd9230da8bff | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/gen_rs.py` | 92e32cd2139332d1af537ce4a6a4f8d5e1b6766d1daeeee832b8c0d0903a68ca | 331fea760ca315bed10b1234ff0dc16dd319df2c463ef9d7a816022a82068620 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/interp.py` | 042a8eb19922110f97a7a6f76403d3bc3a4b480ce2288ac4097fd7f612677d75 | b229cfdfde466a023d8f001fd91c7cc49ddd67fefe54d8dd60d08601f322e102 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/lower.py` | c91a3a4e8b38bb17dffe5f21e16a28b997ba2875af824b115600622c8f61761f | 5668dc9ebc1ebfb87eadf8da96943def3c0aae28af7296936678d80f0a66c4a8 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/rt_py.py` | edad8bdca8da601417ef068a4be95223e62c3ff0f8a1d9fa6fb90c6f478fc9e8 | 9bf40d84b3273931a618d7d4f923fae225998380ea1a82679f2caddf3a22bb25 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/sema.py` | 4f080aa7db3bb2558c83891cc7565fb1634e69ef108891c73b4e9d9ccbbfe060 | 66ac2d35335634c1616a0b8a9176624a981ef2ebf18045e1da1662ec2f1ff373 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/slice.py` | 8276e47733bcfa705c0822dc40885a3b8e0250a39e8a1dc79402410bc3159a16 | d59c2043528d54668ffdc46b2a92bb745dcaf6801a3dc2898535f07ebc64c5a8 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/orlog/syntax.py` | 5a89c3c1faf7839ad26c60e91721c67b60e3c3e90ef36a8da5e6fde76f361636 | 208e41982844aa84aecd3ba235340439ff08ecfc3d8f5bfb4b13e1826b5e6b8a | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/src/verify_chain.py` | dbeda384a9f029c37a1bc20f4ea8e0d203cd8fe2765b79859571d5495862fbcf | 2aca90cfac31905f311be1349611c77358b857396c1ffc20b663e748c816f7db | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/tests/compare_probes.py` | 55d5e141e67d41a69a449f214dd7843b6c65414abb49b1ef2668e885469207fd | 49c0d87b10b77fdcbaebd563cc2ea0435dea266d19dc6492340f77dae6546827 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/tests/compat/README.md` | de434b91e69f2a6054a95bd987261e6671f44fed0187afdc6b25afc2c6e4a5d8 | 30db44487c8d66f369c9a1b6bf34c73943d6b25729a75d3301396cf65c0f6063 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/tests/dh6_programs.py` | ff289783ca5fc84f39af794c7d3163035bff45369b86b9baea8964685c00767b | 24f15955e8e8d72f50c0f2c034ce793ca0cd8894917932b326601fce509079e6 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/tests/e21_text_leak.py` | absent | a569b37024fe602bf08be48d69523d8af59507ac05717b424b197e3d00b38d3a | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/tests/race_arbiter.py` | 70bc7d3e8aa3a08cdea31e66bbe71838ceca0988e32f5ee93ff9e2dcc40bf8f0 | 6d0b28b189bb0e6662fe8cc3573543a56273f47346d141997eced2a28025d380 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/tests/random_laws.py` | absent | ea138414b7459dca3a93ed9f78d49f80e70b2144dbb253d219bee93f3c6ffcee | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/tests/selftest.py` | f5596683ab2fdd32c2eede6e6abc692e3dfac6ae8f0c76cc2dfee966e29830f1 | e8af27fe20fcd63e28707c35a7e0579c139737aaad9d20d139e655914f0bfdea | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/tools/observe/observe.py` | 5f4b6a03cd4a1fa8caf04265b104978eaf66026f3bcca35a0d956a9c0a4e6659 | aa745792e0308b2e16d50a8bce397731c6a426245af5546108d71bb3655e7587 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/NOTES-4.md` | absent | 31b833f8ce1279a063b526c3bf39e872b4f81bce0c5d10098ffeeed2e37db392 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/REPORT-4.md` | absent | c1b7ad99e3e8b4f502c536b46eb29e4b9a0ad118863e99f68621ca6840a84e98 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/bound4.py` | absent | ab9d1442110fcb230a7cd172c31d040c281573f081997947e79b27391138eb32 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/make_probes4.py` | absent | a0a03bf357324e539f7a18fa16af9ebecc516cb4fc83527942caf713f0ace82a | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/plants4.py` | absent | c8a5162f100e5348bb11563468faf64efb7633f45b3bcdd32ad50d8fa1ac09f2 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probe_run.py` | 7169913e7d7d03a4553a7a439d88881406e1551e62a95f67e02aa44b5b5950c2 | e85c8b93da3764a72f531639199e3c877a0a30bd49368001605dd5e710d949e5 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/EXPECTED.md` | absent | 5f540e187df50a7b03127077f8d1700538c406da099797ded3ba30034f4203f6 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-agreement-then-given.orl` | absent | 649ccdc041ef9035b093395528d71fb98adee22daec512f60407097d93a4625f | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-by-then-given.orl` | absent | c2c7078c301d3893674eebf6ab6ab0c610f58b3ba1b93c5863d4214c5cd41e02 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-given-and-and.orl` | absent | c8952c914cca733245f7c5131b7930c135286df79a36bc1c15dfe449014dba46 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-given-and-given.orl` | absent | 022a43a98da8436933a538678d58978cee6e39a3f2ca02676230c7fe3893c398 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-given-and.orl` | absent | 7f9237bde7ca73ff085e8239f1b32b7b7d88b279ad64000431b3f0d59abe1f96 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-given-comma-and.orl` | absent | ab1a34938310ab8f5479387dcea6b3ef5abffa21e6b38d85a790918885f2720a | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-given-commas-and.orl` | absent | 6d42b4442f3b3d6434a0aaf7145067b7cea5bb76276f2d816f820536578514ca | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-given-commas.orl` | absent | 8ab5b505e0b4c995caf9ca50c3fee06f422b0f923dc8663900352c9a342a559f | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-given-then-by.orl` | absent | f65ef7ab2011b1929674d81615a357b578b8dffa306f513a2e3b601a44eeb3c4 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-inline-else-right-order.orl` | absent | df9936e56355502d5e995919738e4672a1f69e5ef4632691ef3428db620ee100 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-inline-if-wrong-order.orl` | absent | cbecf3dbc4a9071ce6dd8d476f60a07343dcc06d39672514b2abc401db0517b1 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-inline-then-right-order.orl` | absent | 882c85a002bf3feb0aaad0fe6c7cbcf71b67d867101508af56ce8630964b73eb | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-lex-before-order.orl` | absent | a2065c337b3d11181fd9f2af59996b937dc54e29e18dd048e369d530ec57f928 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-nesting-before-order.orl` | absent | 55fcc679f626cd788b175ceffda942fa32be06e5675302a2b2808677c136c218 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-order-before-later-nesting.orl` | absent | 9a3aa644130b6a46d77b4972e19af85a0704842738b18046f3fb79b25f46aa24 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-order-before-shape.orl` | absent | 311c88b96a4f03f7169e47230568765cee0e03c4b2a757133e5d5a27bcd657d6 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-order-before-static.orl` | absent | f324713403c474b79fe547cddfcf341374fb8abf82831de6a926c5c1816dac75 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-order-before-tree.orl` | absent | dab53cebe277933965ba4367b060583fcda43e0996a81c4a9477a18803eda246 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-order-before-unknown-call.orl` | absent | be193e3eefdd71209c96f6c59daac57a269d1e82690d25b6611b1d79d10f3330 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-otherwise-wrong-order.orl` | absent | 92d858650d4450fdcbcf01b89fb3dc87f53d0463bc9f95bb0e72bb0e8483ca99 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-parts-inside-a-name.orl` | absent | db08da64a5b5ad848d354ae834f9be1bb4b10798a40aba5f51f8db8f9e0e38ae | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-procedure-wrong-order.orl` | absent | 9ec5e2ea83e033c929913e18c3cf8f507727828a5b95649b8f6574acb60b13ac | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-second-by.orl` | absent | 6931e5ea33da0efa37795db932768dbde645f59b6ebab4988cd3b0287386643b | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-tree-62-right-order.orl` | absent | 184018e82330c210e71e6843b162019896f48f56277f36466a4baced5120a2aa | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-tree-63-right-order.orl` | absent | 0a1204fe83805e9af6083436452f0a8bd0d8cf06af5212f327018c0249ffcdba | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c1-two-givens.orl` | absent | 8a73612865093fe108126c055088e3e8318c34f899d7b37567550c92d2107b9f | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-after-the-while.orl` | absent | 5f5df09a1004ea72a07848e393704beea8e577bbf4fa725b0fae11de10438000 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-agreement-of-the-holder.orl` | absent | 5dbba339666b00653336e33a144ec602e10ebabf0741246abdce707563f5484a | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-before-cycle-and-seal.orl` | absent | d18ec661e6db70905656685472a7097f24757850bc046d4784113acbb28cb0a9 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-behind-the-chain.orl` | absent | 99450d6440a6b29a238a73d9ab678121eb19d4b6ccfdce681eead43a74360694 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-chain-in-an-earlier-arm.orl` | absent | 0aa104e680962eae0273551c994f4fca5b4c8afe05646d76d16763d1dd893108 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-condition-first.orl` | absent | 0172405f544e4791892ed705e0760b5bd41aa6968bbb1248afd55cd3a0c3511e | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-define-place-first.orl` | absent | 002cec3725080499f13914e0f74cbbe6a4924a67fa07fbd16801e5f51bd8a04b | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-earlier-arm-earlier-turn.orl` | absent | 2725d894c926a57ebb46b0847671f82e94b4b8c3d03feba40126da96e366bb86 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-earlier-fault-first.orl` | absent | dada45193566d1fd0fd5435857deed25a689e58e5ad82bd5f9db98d01495742e | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-earlier-in-the-block.orl` | absent | 8d99d03ea06ea3e4e6420ea3d5951503e310b88c3f0585db06e33fe8a7d70890 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-earlier-in-the-otherwise.orl` | absent | a7b630d5812cb9ad0c429ce9bc8af7184c681912cedbccd10aa7df57ae8ea3ee | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-else-block-deep.orl` | absent | 782037e6af8d82d1154997238c268a125f5593b70efb496de0484e1122f587d4 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-else-block.orl` | absent | f6848afb13c7c15233e8de8cf9b338622269e9ca96e32f5d2e99931c763edd0a | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-else-if-inline.orl` | absent | db87bad41155c07e4ed10195b4391e4be19a004cc23397761ba86c1939001480 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-else-inline.orl` | absent | e4ff7880bce571fc7319a2814207c2a640ee9c818ba94e9e2d8b2518ba71da9f | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-for-holds.orl` | absent | 2913575dbede74045ce5b3f00951f2e6dab3785b5e13db2d8ce4e434bfb3147d | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-if-holds.orl` | absent | b4905bf2795cbe210e7c970385e6a69602994cb31017b6723468930f1328bbfc | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-inline-in-an-if-below.orl` | absent | 24386b527d63952b210dc38d278f98838fd2b7e13483f2e5ac499040a9514e75 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-inside-an-earlier-arm.orl` | absent | 003f5542e4eb4f0e0a88d35f6f920e45fc81c175cc4f54ff05e11789a8024fed | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-later-fault-second.orl` | absent | 5dadd0a6cae53412030200d4cf6ad179014dd3d49591a96cff18446f8e0d4f1f | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-names-its-otherwise.orl` | absent | 356a8eb3a46d68acb30b297c47b1205053f36905676e694d6e37a4f62cbf8faf | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-names-the-call-round-it.orl` | absent | 7d7ae6ddc429af3bc1476aae5f6eeace5ac7693e44ae26f7e6e9610a79b72709 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-names-the-call.orl` | absent | d65580eb57f29e7c283b88c07b90723cec215c22894a0adc0e7baa1c12747c10 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-own-clause.orl` | absent | 50a200b1959bda3f5ef0df7f8605e7f5853389eb551e87880350a5d44bf0f94f | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-procedure-called-in-a-loop.orl` | absent | f584e5b275389ec5de24618505c30b89d035a06947fec8a9e368c4569a33055d | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-procedure-earlier.orl` | absent | bc6c0126e57263bea207ef397791dcd6320495ab6c6753ada722b92686917682 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-procedure-loop-holds.orl` | absent | b8a7d4f0900bdb0e6dc08752450c38f4898f286732a2c53eebd08a4fec5401cb | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-target-before-premise.orl` | absent | 0f94f80b29dfef865e8e66af8e6b716af1285bcfed1dd49a397ade0930a92d7c | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-target-has-inline-claim.orl` | absent | d8ad94181872109ae863b2759403a7557fe008357ee53f66ec63b8154eec5041 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-target-holds-another.orl` | absent | 4202511983448497c2166318d8c75ccde626ea8824545a2f4eeeb5ba25adbabc | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-the-chain-beside-unless.orl` | absent | cbbb4fae45444f8eede821026f7ea0a2a134d969d281bcc4626ae05a1f75c05a | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-the-chain-beside.orl` | absent | 0383765ddd3e82b60f33daaac03693d98c3f680a407d4c11ec37a46d15e3edeb | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-third-arm.orl` | absent | 5dab734830ea487e35cfd48488a647f689f3904bcc362f6c3216d1bb3dacc466 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-three-levels-up.orl` | absent | 40a2bca81914c4293b411c62fa920f425739e4b3db2e1cc1364bdf34e09d9aac | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-to-holds.orl` | absent | 2ddf049c82fdca101a07b9a913e59cbbdf8632ca574ce07f70b6b4f5690bcbc9 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-unless-else-block.orl` | absent | d7ee6625773f4dbc5e57b0d83fded1d3df9790abfc313b7be5e1307dca9a9deb | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-unless-else-inline.orl` | absent | d415773f13ad6c7f9dba9fa294053d2a2cf33e56d0332a4e282785645a1a9bf6 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-unless-holds.orl` | absent | 4fec32aab3c6ad35b0ba7ee3351dc9e3d58a8c86be2cfd2450abcc7606694ccb | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c2-while-holds.orl` | absent | 2cb232a917d4c2ac60c397ea411cd6abb3800f539e768500a6c9caae89c0ac2e | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c3-copies-over-not-run.orl` | absent | 1297202aa0bf96679292e8351a42b8b3d11e4bc24dc5833ec3d6161e7ad7ed77 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c3-copies-over-the-bound.orl` | absent | 8e8122a329c428de4f59ec2e25e43f6f0ac4573f9af4bec76af309be976eb662 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c3-item-order.orl` | absent | f083bc512f856cb97cb8f4484a93c0e73a1bb8a177dcff2065117d77bba6b1ef | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c3-items-then-type.orl` | absent | babd31c383423998972b6b4154923287a04dc09ebf11680cb5bc4e2a87ce10dd | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/c3-text-item-first.orl` | absent | aeed1b39e741b910316486565726bc4f36851460953b419154dce62604e1330d | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/expected.json` | absent | eda183923a3b5f48950787b2a665d46c22a41026baa7eb7fa237636558334d65 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/probes4/manifest.json` | absent | 4bde6f6091045c40f3cbfa062d8f816dbb7c58a3597886558e595b8321cad18c | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |
| `orlog/twin/twin.py` | bc796c1021934325d5823ddf18ee7a5111f428cc123555e1b3b6f7d08cb28541 | f88d9efa54b7bdfca65836fbece356b10161b8a002f5d1eb46f038226e3c9a82 | RE-PIN 8e41c08bf8ebaa6ae03f8dd30239591ce1aaa3a6 |

## 2026-12-28: `mulhi128`, the printed law in shorter strings

Under the owner's ruling SV-9 (a), adopted by the owner's representation. On the first CI runs of the pull request Coq
overflowed its stack on `PC_File_orl.v`, which held the printed law of 175,985 bytes as one string.
`kernel/coq/mulhi128/gen/texts.py` now writes a text of more than 16,000 characters as strings of at most 4,000, cut
at line ends and joined; the other four files that it writes this way keep their bytes, and so do the printed files
and every statement. In `MULHI128_Proof.v` the lemma `law_printed` rests on a test that compares two texts byte by
byte, proved to mean equality. The three planted copies of that file, `gate.json`, the plant script and the freeze
list are made again; the folder's anchor changes with them, and `ANCHORS.md`, `THEOREMS.md`, row B169 and the printed
ends in `PLANT-REASONS.tsv` follow. A dated note in `docs/engineering/MATHKERNEL-LINUX-CI.md` says what the runs
showed.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 60ee03e98d851f1936b1085b4e8a0594722935d1657300f1a1625d4f6e906b82 | 0519cbf1df8d8d8c24052114f22aa09f68c028774810641bb56848a8f76f6cf2 |
| `THEOREMS.md` | b5e4fe136871fcafada247c08f7a1e8b2aa22b479c62484a4af38def19d31000 | 92afb565c4c4b77ccc4540e4305cdf12a8a41fdbdefa1505ca359d5a4e7f5d5a |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | c66771768f398a94037e6998f063ed30431b353618affde33ed99f82c4640b99 | 68dbee0adc820555eac2743c46ec772e2497e42a03267cec416a162b2429c931 |
| `kernel/coq/ANCHORS.md` | a571c152a290afbae3255e35efc5489ffd4a5d19ada6966cb2b415173cbb7528 | 35fef29dd80ca8c7f21e9bc5c2e91bbcfca465f56405ef91d9fbeb15066bb7e1 |
| `kernel/coq/PLANT-REASONS.tsv` | 85248825c8ab2366f9df5806f230dfc12425d31cc521df63bfe4d7377bf6c012 | a21827d023bf6f56ad48ca039baa907ae08bd070e10e07bf2f227b9b5e1dc6bd |
| `kernel/coq/mulhi128/FROZEN5.txt` | 8c4211fa59463acc12c47781f287e12785c37b731b97cfbd1a2113729e5ca82c | 515312df9dd8ece8a1673c3295b4072fbb78df987ae984da03de17d8c61e2975 |
| `kernel/coq/mulhi128/MULHI128_Proof.v` | 5e207a4a6675d7555fd7cdb771d14b81a2d467dc9e88c72df6470f1e5894bd75 | 19009df92e7776ba7bfb023a27e6053b5cd8615ee08b70630d4923035ab13075 |
| `kernel/coq/mulhi128/PC_File_orl.v` | 3d71f3b96d6eb15c3e1f612587496e87173016fa9decc8b01381ab7226773e6c | 700b5457007206e501a149beb73f6f630f16bb1e4e5ba31aaf61579788aa3ff7 |
| `kernel/coq/mulhi128/gate.json` | 29d024dd213ce6bdf53405298ecfd10c89baf61845d793f3222e0f925394b9e7 | 988b35071b25b403cbd1fb5135678f52be08211010e757bfa900277a5221695a |
| `kernel/coq/mulhi128/gen/texts.py` | a0ff1ee7d465bd0bb7742efa2f6b87aff54b5c47787b956802e13dca7f1dbf3e | 8bc99d97f795b4d5b13e1b1e2200d886db2623851beec65866c00757a10c96ba |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_admitted_value.v` | 56e9ab849e20fcb023ba7365324686f5d5080e0674ca595321b9ebc263c9d616 | c18720bbc3309bdbda846ede7e03c26ad8e3ba4533591d8a3bd0b14bb6048fa1 |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_axiom_total.v` | ef2b18de3ec0fbe63263f1771231bf193bcd931165db01aa1d9b3fe1aa254553 | 74865fc7b535637cc3a59b745df376e6ed20574ff9bfe928047692e69b0d9379 |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_other_statement.v` | 8e936257e6a1eecd3b3c7b6f0dacd09fbfd720df253d890c9892b41a92bf9266 | 45d755f0824c7f8a95f518e419068344e31f81ffc2af5d309ec46fe29ed06bd3 |
| `kernel/coq/mulhi128/plants/make_plants.py` | eaa17103ecdc5c4fde2dee8365ea71057ea42e98f505370ae9881438b788d62f | 8994456e3ab33384f210994a67bd5e4d903d62379d621e5ddf3f684737def969 |

## 2026-12-28: `mulhi128`, the closing proof loads every file

Under the owner's ruling SV-10 (a), adopted by the owner's representation. The CI's check of the gate log wants every
Coq file of a folder in the closure of its `Identity.v`; `PC_Mulhi_Kernel.v` was loaded by none. `MULHI128_Proof.v`
now loads it, as its head already said, and has one more theorem, `program_high_half`, which follows from it: on the
limbs of two numbers below 2^128 the program gives the limbs of the upper half of their product. The three planted
copies of that file and the freeze list are made again; the folder's anchor changes, and `ANCHORS.md`, `THEOREMS.md`
and row B169 follow. No statement, no printed file and no script changes. A dated note in
`docs/engineering/MATHKERNEL-LINUX-CI.md` says what the runs showed.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 0519cbf1df8d8d8c24052114f22aa09f68c028774810641bb56848a8f76f6cf2 | 078170f110f160f515d6df2cd06add9238d1cf79a0823c2f0e8e5cbb663a8f67 |
| `THEOREMS.md` | 92afb565c4c4b77ccc4540e4305cdf12a8a41fdbdefa1505ca359d5a4e7f5d5a | 86d6a88843f30b92ad9d19465344a0dbc3d25f3d54d9f9457de1c784dd1e7080 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 68dbee0adc820555eac2743c46ec772e2497e42a03267cec416a162b2429c931 | 2a245dff4be49329655657a5ad444dbfa1cb26ece8b251a04c2aad52e334fc5c |
| `kernel/coq/ANCHORS.md` | 35fef29dd80ca8c7f21e9bc5c2e91bbcfca465f56405ef91d9fbeb15066bb7e1 | 6e64a4cf463a53aa926be9289ca5630815ca942e13acb498c4f024e477333edf |
| `kernel/coq/mulhi128/FROZEN5.txt` | 515312df9dd8ece8a1673c3295b4072fbb78df987ae984da03de17d8c61e2975 | d6f0323427dd7f2c69bf4b6b8da9df17e4a42de9ae659ab17e5d431df8297de5 |
| `kernel/coq/mulhi128/MULHI128_Proof.v` | 19009df92e7776ba7bfb023a27e6053b5cd8615ee08b70630d4923035ab13075 | 07cb9e241136416a07cde27b8f1de45dd9c0c97fdb954deee13c5db2e2c659ff |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_admitted_value.v` | c18720bbc3309bdbda846ede7e03c26ad8e3ba4533591d8a3bd0b14bb6048fa1 | 92e913d22d6b1f09f52f27bd08633bc208d0a39944d153c77beed82d9a1e89bf |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_axiom_total.v` | 74865fc7b535637cc3a59b745df376e6ed20574ff9bfe928047692e69b0d9379 | 1d1016f549d0196a433857b114d0cff70ab4061be84f659496360f8fa934d90c |
| `kernel/coq/mulhi128/plants/MULHI128_Proof_other_statement.v` | 45d755f0824c7f8a95f518e419068344e31f81ffc2af5d309ec46fe29ed06bd3 | 4130b02b0847c0095eee4418b6519a80694d9578876d773f510bbd6dcfe67059 |

## 2026-12-28: CI's list holds the two libraries of `sf64c` and `mulhi128`

Under the owner's rulings SV-6 (a) and SV-7 (a), adopted by the owner's representation. This commit adds to
`kernel/coq/EXPECTED-CI-LIBRARIES.txt` the two libraries that the jobs Gate sf64c and Gate mulhi128 of the CI runs
logged and the list did not hold, `Coq.Numbers.DecimalString` and `Coq.Vectors.Fin`, each where sorted order puts it,
with a dated line in the file's head that names their source; the map's row B170, which says where the two lines come
from, and its number in row B003; and a dated note and the count in `docs/engineering/MATHKERNEL-LINUX-CI.md`. No
statement, proof, freeze list or script changes.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 078170f110f160f515d6df2cd06add9238d1cf79a0823c2f0e8e5cbb663a8f67 | be1521643745212ae7ca1a1e5a627c97267460bb887672ee43facf6f868e936b |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 2a245dff4be49329655657a5ad444dbfa1cb26ece8b251a04c2aad52e334fc5c | 3fc4c47ac251710c099e7cc1bee747d0ed67a9255eeb83f9b7c5b5a1d4cd00a4 |
| `kernel/coq/EXPECTED-CI-LIBRARIES.txt` | 2b227da089bc411a7d0073909ddd0b52612985c8faefd3f16ae39018e3c7390d | a8ff9d53cb4d25b2b86814fc450972b6a856581d76e51f62f0e555756884060a |

## Re-pin: `orlog/` follows Ørlǫg's commit f3de278, the merge of its pull request #21 (2026-12-29)

`orlog/` is now pinned at Ørlǫg's commit f3de27853d5e58ea2107611423624f6e79fa8da6 (tree
6fc0ec596538a10dcb5da8301505c7c6c61bd0ec), as the dated note in `PROVENANCE.md` says. The commit follows the
previous pin 8e41c08 by one merge, of the pull request #21, and `orlog/` is now its tree, byte for byte: 31 files
changed, 244 added, none removed, every file with mode 100644. Of the 244, 231 stand under `twin/` and 2 under `tests/`.
The language gains five sentences, and values that are handed to a procedure or a rule (`orlog/SPEC.md`, section 18);
the reference, the three generators and the runtimes change. No test of Ørlǫg ran in this tree for this commit.

Row B100 of `BOUNDARIES.md` says that the drift check held on this pin here and has not run on GitHub yet;
`kernel/records/rayline7/README.md` says that the law of the ray line has not run again since.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | be1521643745212ae7ca1a1e5a627c97267460bb887672ee43facf6f868e936b | 96a4a57e13f48d641b15163c7fbce6dbb4599a845e856f34826a1af60fb5ffcc |
| `PROVENANCE.md` | 9f7778398234710d87789808ea5a71dcf997abae1475f9867f1b3e04babdee53 | 18b32f28b8390df65870c6bdaf33e15eef2770acd3482f2be2e837955494a74f |
| `kernel/records/rayline7/README.md` | ec8998a0b1a7866eadf7a24c9e0f5cf3d9f8d070c88bc993181e5a86cf31ecf8 | 02b5d0298d8ada1a899a47552edd9ac5448fe8c38e3432d7e297d99f1c66bf28 |

## Drift classification (the re-pin of `orlog/` to f3de278) (2026-12-29)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to f3de278
changes or adds is a RE-PIN row: before is the file here before the re-pin (`absent` for an added file), after its
blob at f3de278. No other file of `orlog/` differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/AGENTS.md` | 00b2c5f3c2acf6ec4bdd87797e75e969b480228b1409ef247b032e16cf869144 | ac117458e82798ea38a927389aa945c4ac29e30454a9e0881fa50ca407495b49 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/DOCTRINE.md` | a3d4252f9c9af054bb94c32d13abee72ded8980f6e1d60a50efb33fc46bd58b6 | 69d54d0147cae8c3118bcdc9fd63c88915f13c7342e0f759f7cec37b122087c5 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/README.md` | eadd779029cdc860400c70dd30089f8472d850cd612f3760483ad695285a177d | a15302136c19b6a9df6b9b1e33317c4f9221c8bcafb1595eb0ebff2420add278 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/RUNTIME-SPEC.md` | 7a7a9315580ae2ee04cf7bae8405f9eb26efeae28a9bf18417f9d18bdc96b403 | 8c1a5ba84639f9e7ca6b0a94c4417bca71bbb7530d5d1c182d64fe8277e160f8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/SPEC.md` | 5ba4ee5c773ef01903b4128b3497705ed53351729284e91add08a943ee2c04a9 | 86d9ff85b959e6b14fa818d431ebd13f5338df29eba5411f089ce6ee966788b8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/STATUS.md` | ba0d8f304418b0e281bbc3bd806bd8a5db5386d06ee46be82ca64928b9b85e36 | 836ae7e7a39f078c12f53ac656d9014156b41c0a7461e23e401943b23aa0e4ff | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/evidence/probes5-first-run.txt` | absent | 700b671066c675da9a16ae7fb6c95ed6985c56deed5e81d0227861dd592705eb | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/evidence/probes5-run.txt` | absent | fc78f3a0121e79fa4da6c0d0e3980337aa44ad5f8ee2cfd9ac93d5ea03d8a5ac | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/evidence/rust-core-depth-11.txt` | absent | b24fdbf6ba3813afa20b932d450f31700afea55c0ed39b6e4aaef8efa7494220 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/evidence/section18-checks.txt` | absent | 8336f9d413038d8dfa3874abcdb6afb0b7da649f6edd286837be80cdd5b4dc0f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/examples/season.orl` | absent | 59a9c746cf8906c2840e1ba1d9010906b3b82410d4d13d78e33fa4e9a98e1f67 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/research/rust-core/LAW-FORMAT-0-DRAFT-11.md` | absent | 67b63ec2ba0663fe491e3e58f6c5d2f21d400f043b2ab8dd4fea0ee9e541a8c5 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/research/rust-core/depth_probe_18.py` | absent | e54ba632cfad3725f00e6b635fdac635a2c609d7b55efb2e7d283d04a0724acd | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/research/season/README.md` | absent | 046619027bbcc59740b1f7442b6654bed87fab84cc53a90d86774404f372ffd0 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/research/season/season-18.orl` | absent | 7c8430f814532420f056ebb871a65c092e6bf3b435ab0cdda093af869ad93b07 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/rt_c/NOTES.md` | e3f6d90521266acd2ade15f7d55e6cebd7a15242d4847abc9794e30676913f47 | 0e4ca1880b73b03c25f5bd7832283961f5ae3c19fb5c3d8cc74ddb3d6a2cbe6e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/rt_c/orlog_rt.h` | c48e6997c1eb72d53d25dec1771039b90bfca2029899392577a2902f71ec492b | 333e25bb8e87dc177870d0e0ebd96025ae0224dd51c41d08bd8ddc382ff59684 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/rt_c/test_rt.c` | ac81666ecaa67f21ededc5b300139f122632c10b9783ef251b02f8ae0cfe6f29 | 404bab3eb2d11ff34a19e322f46b12cb11331bb4785346644788b22d7565392c | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/rt_rs/orlog_rt.rs` | 9ae7513fa64865ee9002c13c725a73e328b0ad916b9b48e51e599a54af183c7d | bc463ebb8ef9ef4c2473c7e3b0e6f2dac8317599e4567a06409f5f9a9377ec04 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/rt_rs/test_rt.rs` | 00a06aaf3abf75b3ba6b8f2b520558e7eaa369a3f1345cf22b3d3cc348522c78 | fe41afc76fef7b9bc1ba9409f787cd170c7d91b24617e97ee0d17feaa208a454 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/gen_vectors_places.py` | absent | de5286a59db13e1ca09691fae10e9b3e2c1d524c621efcbd62aef27fbae7f312 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/court.py` | 1bb7ca18b071dc1c3ccbe30d1d6ce53d0a3747852a602a7b609c22f7bee16ad5 | ea2527246d92ed5f80c7d64ea095dbe5ba86fa4776ca599cfe09e01af132ec03 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/gen_c.py` | 726727c17266d0f316845f97cbe58a830dbc5019b550e9f17f6a952bf07e9fe9 | 646e65bdc66b5e53fe00dc28abdccf9d82c33f5f77890ee60394c51ffaff1396 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/gen_py.py` | 17f0c731ae9407f73f48ecda11dd2cb043ef9e9b6138d67a124cbd9230da8bff | ac79255ea317f124192cf69b005b822fad8402f8cd088e4f0ac73cb45f54fc25 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/gen_rs.py` | 331fea760ca315bed10b1234ff0dc16dd319df2c463ef9d7a816022a82068620 | 7cc344e85a50f7bdc343ec1e28750082a45355aa4ad274cdd9cc026f3a67155d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/interp.py` | b229cfdfde466a023d8f001fd91c7cc49ddd67fefe54d8dd60d08601f322e102 | 23e2a549c22e9b78f9e87bfb004b51613b6c76c103c9b5dc72051635f12971df | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/lower.py` | 5668dc9ebc1ebfb87eadf8da96943def3c0aae28af7296936678d80f0a66c4a8 | 0d3dc966ffba6f3468ff336adca7a512ed0b8cf5d348879b63d1e08bc9db7c2a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/rt_py.py` | 9bf40d84b3273931a618d7d4f923fae225998380ea1a82679f2caddf3a22bb25 | 0748ce56e195c5e4c43d732274fd762892a91032b27cfa2437eee79a4a51f3e9 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/sema.py` | 66ac2d35335634c1616a0b8a9176624a981ef2ebf18045e1da1662ec2f1ff373 | 258018cfde4477d5c7d25b5b54efac1290896eb4926026c94d29c2a16333b9f6 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/slice.py` | d59c2043528d54668ffdc46b2a92bb745dcaf6801a3dc2898535f07ebc64c5a8 | ecd9e8b6480815d7f7effe490e9f8e80219e0b2b2e9bfd1dc83064079e1de3f3 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/src/orlog/syntax.py` | 208e41982844aa84aecd3ba235340439ff08ecfc3d8f5bfb4b13e1826b5e6b8a | 4c4755126ded38f3993354dbdc436c16c303355453dbb857179830daf63a76d4 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/asan_c.py` | a4467b0b24e91deffdab893771cacd6f2b490a2189765b306cac8924a8aa2a8b | b4e5cb0a52231a5b36f894cfc47a75249a28953ab0967cb72cb1ead2376f0356 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/backends_many.py` | absent | 1ec0fb7b5408348cf5b6640ff232e343084ab1b24c085a5537c88a4429413f98 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/compare_probes.py` | 49c0d87b10b77fdcbaebd563cc2ea0435dea266d19dc6492340f77dae6546827 | e8e5ff1f3d67d8c700fcc15cb0f529b74fb7e58e7803150fd14bb9bc49f42d7d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/compat/README.md` | 30db44487c8d66f369c9a1b6bf34c73943d6b25729a75d3301396cf65c0f6063 | 62d18caafabe8e1dc812a83a66f62144cd53ee4e51c2724a4eea2b8d59ab8ae5 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/dh6_programs.py` | 24f15955e8e8d72f50c0f2c034ce793ca0cd8894917932b326601fce509079e6 | f37bc42b6fc3b641b6e803353489b711a843d99218328888e6c0b5cc3b725951 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/numeric_oracle.py` | 71ef2ff54894fa64b75bf629d9b07a0293b1ff49ae5e1668acebbe23696b7e0d | b9ab31cbfda9a12eaf433c7126932db3d36974611ae87d8b7439c2280f4ea655 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/random_laws.py` | ea138414b7459dca3a93ed9f78d49f80e70b2144dbb253d219bee93f3c6ffcee | fd186853bcbfa6d37300f2fbe94c259d6728b515a4109e0f60e1fea8d7cafd57 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/said_twice.py` | absent | f8be2d3a400e9f2feac50c5ae40a2e66feb7dbab273798e078049ae2819fb27b | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/selftest.py` | e8af27fe20fcd63e28707c35a7e0579c139737aaad9d20d139e655914f0bfdea | d4d347e25bd807757822a37e897cec55b782707cadcb6529dd6d723cb22f687f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/tests/vectors_independent.py` | b018cdd3d9a46a57551de2c6862c1ade970872d40bc5cb5fb9fe0b334edf3c5a | eca71a11867c7ac531adcf09c9239b580855b83c4ce3b56bd00686a94a662c90 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/NOTES-5.md` | absent | 76ed9f23233a40548e8f82df77752d8f7014302ac0aef6a1fab18ca15c13d05a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/REPORT-5.md` | absent | f79c92d0d15517a974bd20a05c79791694c85b8ac5cd09201ee704f379c16de7 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/make_probes5.py` | absent | 7592d722f4e061a1b40a796437cb9e37e649052887e701ef26f994e1316b3e37 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/plants5.py` | absent | 091fff05444a582af87f0de74397f436b02c66fa44b885ae26a96cb4be556a4e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probe_run.py` | e85c8b93da3764a72f531639199e3c877a0a30bd49368001605dd5e710d949e5 | 4ae620672b66fc4a45e5ae8d21612ba821b3a3a357e0dad7186cd687708a5015 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/EXPECTED.md` | absent | 4ba70595b245cb83e50870146bd4b757edb74ed21a0e7f7e5b336597e57745e6 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-bounds-are-sums.orl` | absent | 01366d39f035708781f7f5dca258e70285d81f70a4e3c8bae2fd8afc6febd7e3 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-bounds.orl` | absent | 14221e57490105c39c2204ade9f8f02baf06cbe49ac78e5bc3c67111861e5270 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-children.orl` | absent | 0b3a5508b8b1b97677515483e2ff32e7dafed57c32f88b06140a870e9b64ff85 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-claim-inline.orl` | absent | 21367b8a4f5bd936692e48ee61feaf6f22d66aef5b423f9d9340d8f08c563563 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-claim-own-loop.orl` | absent | 6652d11242ff192357af49975f9c349725df341ea0525dcd8596f6ae702ce22a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-counter-read-only.orl` | absent | 3023b85eea61e148cea8654dd08346f4cb2145554c935fe13d919d18f05ee39b | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-inline-otherwise.orl` | absent | c1490b6d0b036624f449d4477097101dea10dc43d5840267920ce059502a4be2 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-let-counter.orl` | absent | eedabdc33275472916d12d5c072b310d1525ad6e39dbdce04ff2a8d10f23a3a1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-let-each-turn.orl` | absent | bac5e83f17ba45c2077c17d7ae2b5097e138f52be813e0ab4bcbfb9816c0aa35 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-loop-in-if.orl` | absent | 938c35ecedb2b0ff0d6336dbecd6ce865936be00996e66f67d0b1b42397ec298 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-must-fails.orl` | absent | cb890a4292261e2b303874a90cfa7752b8d8d2fad57a8670c677b02e459ce6a9 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-nested.orl` | absent | 02a189611a0e299699361e4fbcdf187bfbe9333142185060480f1f54116ea446 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-nesting-16.orl` | absent | cb62fa2c5f42c06dfd4f2708c571b6a7a4f1c5c6b1e3e50c65bd9ab9d0281985 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-nesting-17.orl` | absent | 258d7dbd409880a90c43aa5973d619e2388b6d95c13956d8c5a3051173a7a7e1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-order-bound-first.orl` | absent | 2533e15d011659686a4ec8a5f10e10c66940939fbc2de303069ddd80eb37574e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-order-counter-before-s.orl` | absent | ab70c49d0fbf82e0dd58ba19a429d42afe60b77746d21dd69e3e06cc7b2b5d90 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-plain.orl` | absent | 431463ce6bd25cbb077bda91e8639d15a831f012c0a6ec2ce4c64963fc7fe84f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-then.orl` | absent | b5c2caa96eeca24a8d6b921d97680d956f09cdfdf7872a652858aaaf7da70116 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-tree-62.orl` | absent | 8ee645ee2a31de608052dd5a6f1288753385184aeff62b9fd1aad55c729b6794 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-tree-63.orl` | absent | a048142048a918e20d44150e70980b6d6d358c5504b8aac7453902d10713dbd7 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/a-unknown-procedure.orl` | absent | 4fa679f613101f2ca1aac6dff54fc716a8c8769cb780481263bcbf072beab978 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-append-to-item.orl` | absent | 033743f9c5a9b7c52267df0ffc08e479b0838b736d0d8447d329aee5b6313b0e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-block.orl` | absent | fd2b922b41e7bc727f613ff9e63223ff63cfa54e23be918f85887ef77f2ec138 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-children.orl` | absent | 2506c8c673f446b50a4f8cac5483a992c5ce09539c19c7369e318e42b165bdab | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-empty-block.orl` | absent | d6f67934428159501a750ef5bdd99f19ef3741320f1d675e4461cec456d57c01 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-floats.orl` | absent | f4ed722c3d8008a6b5dce940b269a421bdc41e28709258b0fdc202f7a2aa48e9 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-in-from.orl` | absent | f8f7cb47f95e29f30b3d079b2a2b92c8455b2e9280e599846ea6d48d3c2dc309 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-list-before-name.orl` | absent | a0694f51ab9d637ea5076fc868c904dddfb3168bd076fd6e0e9dc558de3acd79 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-literal-list.orl` | absent | 4c3641d8bc610005489f4c5c3a6882f37dcddc4f0a19e80ec4ae638d7e0a1de8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-name-before-body.orl` | absent | 4485eb4a1f1516dffec842944aa8bd54dcfe65dcbc0841e2506324d4e94aff28 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-names-in.orl` | absent | 0667fe4fe9c9f4a55d4e1fab60b08e6402cf71333b627ac1f3108c31aec4cc27 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-nesting-17.orl` | absent | eb82415cb3970c824fb08e77d5ba2a360b44d988241c12240bf19750094f967b | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-plain.orl` | absent | 7bcbbef6124f0800db12207586ba2418172915f091c8a4a02bc1f8bc1d49d1e7 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-read-only.orl` | absent | 24f8e61d6219e0f1ea538594ff9ba233b41cad8898080eb9bff954125f7555ba | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-refusal.orl` | absent | cd49d2139208252c926efd43d0e08f1161708d0e97be1c6fc20829fd84f8262f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-rule-name.orl` | absent | 7d81a9707a5cac080433580522f475f58ae40c35965ce2819f2955417f0d4570 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-snapshot-append.orl` | absent | 4dc904399c301bd87be7ac6b656692c518f0ebbb02a9ecb3fec3bb15222c6172 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-snapshot-remove.orl` | absent | 11f0bf816dc1ad0d409351d7eb41c78943a28905179f44b77fc79579362a81c4 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-snapshot-set-item.orl` | absent | 1b3ec5b6ac31ecf2b45649a1f2f99f8b3c7f3991d862674e9f9c28ba7c0ccd50 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-tree-63.orl` | absent | 1448145b31175960e61071f3efbdfb4223543dd75306038f5022f527dfd04db1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-type-before-name.orl` | absent | a6cdf20a2301b92d84afa38129088b391d14766c5b909f6bd4ca5e6598003288 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/b-unknown-procedure.orl` | absent | d75e87e44428bab94448b28f39b5a45f528d755842d8d36f34fe9f22d0ff6aec | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-and-three.orl` | absent | acb6f12c54a5ff2967037d32545227f8ab0b89b546af90a95d27277d64cc9c8e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-empty.orl` | absent | 9e3738c42a81bd9bcd77c89a1c7481fd977e805089c42073e55d362fbaa0c0c1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-floats.orl` | absent | f20e78649fedc11acca97423b5fc35554a91e11da695d0048c384170c5919edd | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-in-an-index.orl` | absent | e33c334d27d558cf5b0241a40f9db4260f01299dbb364f80215b5eac40c10dfc | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-items-capital.orl` | absent | 8856cf198f6aa61b4d49e1800cd71341f6221eb79431d8d748a9d98e2c46131b | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-literal-list.orl` | absent | 84b8ec1c077ac58e33ef7c724acf03f5ea7acab8b1d6d3b1d0c5a4d9c3cbea1b | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-nesting-24.orl` | absent | af06d09e24481d10273a09bd95c9588abd6a51eeaafaa99577eec0d1992d7e5a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-nesting-25.orl` | absent | 131f51726e2741cd4e5e9ca1a957ec7d5a8aecb48f08b62b107a5dd4009043f8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-old-items-name.orl` | absent | e1ff6e70b3c061db98d8744b1702debd9e843801c5139efe8161572384b978b6 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-overflow.orl` | absent | d202800bbf245bf93fc6fb0248f6b8e0f763dfa6b24e7c067e928b74a9ebcc2d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-plain.orl` | absent | a6a2d9183ffddb1598697d78d864b6836bee4dc156ef1442666bf6462eb63d13 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-rule-items-bare.orl` | absent | b11d78f1bb6077f23a8e7a7d035866436973d10394c3cff82366e5e56fd3746f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-rule-items.orl` | absent | 76eabafca6e8ce86ad06365afc98d332388c665465e8b730e5e27e82fd93473a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-rule-name.orl` | absent | 3c9040712c177b146f25ec17f908c4f3ac8ce0f87fb7d79d007ad8a91556e906 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-tree-63.orl` | absent | da297ff1ec49d0a9643edd68ecad63096b54aeb8e0aa4a4e96cfb8f70615867b | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/c-truth-values.orl` | absent | b77082fb3570c3a6d48d1001a4acc6fbce0ce6c4f4f85326a0b6464a7fd63348 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-comma-behind-otherwise.orl` | absent | 9cc3df097ea93da9a9877448ca1cf23c95b2de1b1184ff61f5693cb2de22251b | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-condition-parentheses.orl` | absent | bcbec61b2f31370ce78ff9d28e517d1c0328a63c967b5a0e5dd091b81bfafb67 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-condition-swallows.orl` | absent | 8220218b9e7c7ac52b4253f04d4a1271a3089cd34e8bb450507a607e033cd2c8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-define.orl` | absent | b350221c5a1518c3f7289d9393918873c94be6f4da65ccee77cee3b06b1adf2f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-hundred-cases.orl` | absent | 7b1967819580c5998252eb6c951cd4ccfc49868109195a1f4d76cdfdfa9b6e61 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-inline-if.orl` | absent | df91319f41bde2df085ab0f71daf462343202a52a5382ae9fbe4e1dd1321fb16 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-lazy.orl` | absent | 736024ffeb0fe87f07bcb61f053766dcf387e202bcd9d5eaeaf3bd889f3dffc6 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-list-goes-on.orl` | absent | 0ff1377f157f20a98868422ec6f80c5b4568e98e855d5d44fafc50fad8c643d5 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-lists-of-two-types.orl` | absent | 3d9b30741ba548bf3bceb478303d8915feb1d7f4c51c8046b81e5fd79a5bc4ca | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-mixed-types.orl` | absent | 3578627782eb57a6c02aa537dfc0562f04f7726b9a3cd3008fb2330a5fbc9fba | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-nesting-24.orl` | absent | d66b4a13dea2605f535961db6ce3d3f6793dad16ed47d00f7e60dacafd47868e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-not-chosen-is-checked.orl` | absent | 5baca0d1889ee51ac80f0b189b2d7b01c5d43ef0e8a802d6350ecaee7ffc766f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-order-condition-first.orl` | absent | a91e5bbe05c8c121f5bbacec8d60fccfff647aacc4c717ab20fa74f49f3247e6 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-order-counter-first.orl` | absent | e335f10dcc5cb5aae35d5a20b64dff3202cd92d114648250b116855403341623 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-order-set-fit-last.orl` | absent | a5d4e36544c5b38312bea540ad2586bca91efc9563dda6ec722a0de3f17e3781 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-order-value-type.orl` | absent | 36b96ea596d6b14beaf77bb401ea110e7e62896af7be38537fc6da2310310c92 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-otherwise-chain.orl` | absent | a7fdc83154422fe8577a97c726119a8490f970dc5931647da59609661995f9a9 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-otherwise-clause.orl` | absent | 493aa64dc6c47e44de14e750895d9446f339efeb241a03659615ebb1ede8c80f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-parentheses.orl` | absent | 832868f6495c497f969a7cc84746c8da3cc2009c8622e485b0a29e15ab50650a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-refusal-in-condition.orl` | absent | a4ee5a7254736011af8c5cd105ec05ff1bb9e81fc1408e57268f310af5b822a2 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-say.orl` | absent | e83402ee2644b12906c8387215b39ae9a355ec1d772399ee899902985c9dba87 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-semicolon-in-let.orl` | absent | 7c7d04c1e49055f44ad1776243c41fa159efa0c9604fa0ae37124eae1553de9e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-semicolon.orl` | absent | 228e84a5093becc7763ac3e920c06c8bbaa38422c3c5bf66fa406a2ad040acf2 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-set-item.orl` | absent | 49d691f9f313adc02d51ec767a2e9dbdc3f0078c80261981c92fb917ac62672a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-set-promotes.orl` | absent | 9e2c5f27bd68e7dc59058576ce0f9e273903d7049b13f0de412946677bca23b1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-three-ways.orl` | absent | 40208215d21ae7aa46d364c47bdc409b5e5f8e6a8d241782f596f0ec17869ba4 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-tree-62.orl` | absent | 0cb9dba6592d860810a4c6c5388c6e836d1f445df845b1df4c532fede479c717 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/d-tree-63.orl` | absent | 819bdbfe5162e5058654a9d93cc100700b457d17da762ca171419aa7c3040527 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-append.orl` | absent | 6d4a0b392a9715ee223bfaf246841d9568a4fb7d54de2eff7137a89b82ab02f1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-converted-division.orl` | absent | 4d4d6d9b6b2740bccc4624232d8e2cdde674fb7fd34336d27892aee33d198cb1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-division-by-zero.orl` | absent | ee0f241570d5d884a6ee8c051b102b3c505efc8f8757f65be766c6472ef5dc68 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-extremes.orl` | absent | b53c5d9018327224affd5c6d8771cdb98366a496b9235683aa394760da846b6d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-first-of-two.orl` | absent | 90baba313907d61bfc4c6c639bf574bc34ad4480397cd50887ec58e5c66f8a80 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-floats.orl` | absent | 3ccf65f812964b3010011562cf29c6833a28adade1dfbc24531e08be47413cec | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-infinity.orl` | absent | 5077c2a5191108a5c0b3b081e18287505cd742111710788ed6224b37d32ce944 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-list-item.orl` | absent | 7341a2fb24839b511aee3318b23d015a8c81f9aefbd847b899433cc8418c02cb | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-loop-bound-upper.orl` | absent | 868d30b105daaadb62cc2fa296b2858dffecc2baeb446657adc83d0182e6d1bf | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-loop-bound.orl` | absent | 7a38e6f5a9ab2044a75dd35a7ff304614572f30337dada260ff15749d0a5d1cf | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-minus-outside.orl` | absent | fffdb9f6d9acb9791b6e4fd57bac2c21e907121f17dd785a8410dc2a269c8370 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-n-ten.orl` | absent | 700fdd2b32cf57e0208954ca02015a6ccd608bf61369ce7578651b099556eb9d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-n-with-a-point.orl` | absent | 83e991ed6e19fdf8e7e357c2687be024c8600856375eb8fb9146a73914d9b246 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-n-zero-in-front.orl` | absent | 3dcbfb3dd928747f155402ff623c4b5dfaa01716e12ccee3c95305b14c3c78fc | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-n-zero.orl` | absent | fb00dac1891e292764b79c80b017d2d60086a9f5efeaf33367a88b01356930ae | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-nan.orl` | absent | 2cc2e94d9ec7f7f82cfaab0acfae380b22082b38c27e4e0d0500798ad3e705ea | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-near-ties.orl` | absent | 8ba5761722db0367ef6f093dbfda1726b680bc829e1a8311476fde89a336a29d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-nesting-24.orl` | absent | ae75dccc41f30848f1846934fce750125c790931f494fc819bef26967c66b1a7 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-operand.orl` | absent | f77f390f5ffe72ad2578cc78485fe382e5e4e02cbbe526b12078785714b65142 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-order-n-before-next.orl` | absent | 740a67b07cbdd7f2ceea04a144f0f290f0f0c223bfc7ce825c9c7d3e613428da | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-order-type-before-n.orl` | absent | a637f9806f077849684ab211004e66a60c2d0dc3e0c768d798e7c17bf06c762a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-outermost.orl` | absent | 58d55d78c2271b64e304037766700db78cc60c4fb0f6f6e58c1d6c0c0f6dc5d7 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-reach.orl` | absent | 6bc3bbbfba3c6c1f68621e05af9ef88f0e7fe5f4bcaf4930e8e7072c231c3276 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-set.orl` | absent | 4c1b6ec04e775225f56c37b8b5a4c91046e517467ce30e10bc2d757fadf96ada | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-sign-of-zero.orl` | absent | 42c143a775685be4f1935afc4b849bca346c08a918719dfcba90f098806902f1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-table-refused.orl` | absent | b47b6f200a7ec369e1041485c355b9eff82f076ee28abc204178dfeed8feaff6 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-table.orl` | absent | 0655d2c0b1cc03559367d6e8714d75a05a50d29fc385d09b83c6b3961021fb57 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-ties-and-carries.orl` | absent | 1577ac1ab341d1c794447147178cdbb1d1a451856ebc050fac81226614ad7a29 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-tree-62.orl` | absent | d07f405e37f8ab0166c40fdee8df45e4367b6c798a3fb774abd2aa6a12ac55a1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-tree-63.orl` | absent | 605f0e9ce15a82d73019e08f926324e020c82477948deef2467e6c57a59fec70 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-tree-division-62.orl` | absent | 895d8823b8fb04cf96eda9e1441ddea712979cdc7232f5d9ffc7155eb2530972 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-tree-division-63.orl` | absent | 96742c3df13e374c5d8530ef6ba44cdc32b19627c8427fbc46d5b5e2e34d0914 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-tree-division-fixed.orl` | absent | f420df7aeecc892820cbb28a031498002f9285709cc285b012fb7c9c69ed3c10 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-tree-parentheses.orl` | absent | 993693a998b8699a4b6e93ecf08b62c21f1c1c550d4ecdb405df7ea05851334b | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/e-twice.orl` | absent | 3892fc6640697538ab7335b10800bd7020ff1a9fb8b436e0a49f697c4a357956 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/expected.json` | absent | 270c827ba64dca7447e61c50fb4197c0c242b00e634dbe9e812e1b50a028e795 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-all-kinds.orl` | absent | 6e248c364d5d2e699ecf8cb035d4df37dc446e9b7d8c3b265cf4edf1fd434acc | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-and-is-two-values.orl` | absent | b48575b5e3222adb2c947c49bdc618e1907da2f222d78784f15907d69980c13d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-and-of-the-sum.orl` | absent | 780fbcdbfc8ffeff80a1e55fe8f37590c2a451feeec38d39d881d7dd1b24f2a4 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-body-sets-it.orl` | absent | 25212ac9d34ab1205461245e5643a0292c43ec28f6f7e32a1c7135974bbce22c | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-call-in-a-body.orl` | absent | ae3c973d9abfc5a85e389cd08113d37b800b9566bffde926cc1ddba19b6783fe | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-call-two-ands.orl` | absent | 862514c79cf82bf591ce9342a131a12aabf1fc6da36dbf4c75d734ba0b7d0548 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-callers-names.orl` | absent | 21e6106bce3a03974a2b70b32ddef88bedac6912738532f73d6856b768d21a48 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-comparison.orl` | absent | 67293fac675c93ccc3adca165ed733db7e78f11918c66def99994277324c8c9d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-definition-comma-and.orl` | absent | 8db235f7dd95560d054a351ca09d61d018cd60a52f0ce0feda82e307967c1bc5 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-example.orl` | absent | ff7ff8fdc1debeec5172cca8cb9156a33ff9dedaea1d811d3f72b2e166fde032 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-inline.orl` | absent | c8d53771a4fdfd6ae30c2b746efcc05916dbdebcb8cb627928d966b3cd649002 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-kind-for-one-name.orl` | absent | 5642b0da019ed47935b8223aaedd272ea02de312b63657aec708dbf39cb73ca3 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-let-in-the-body.orl` | absent | bcc78c5f8449ffd53872447e5b2e22899b94a9793f0d3dca336d972b2fa01523 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-list-is-no-value.orl` | absent | 8139eb4564d0d79cee12611189f94d4ac2fe0a93e8b145acbcccb896cabf2afa | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-list-swallows-a-name.orl` | absent | 35d4c0a517304384be834605a9d3f70b323c2220fd99f4fad65a16ce13326615 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-name-of-a-later-rule.orl` | absent | 3a5b80e25f8fcd3622c91490a0ca4568765a502247545463cb14241c91f01034 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-name-of-a-procedure.orl` | absent | 6f063c29c9ac2a85db9d89d216f45d662a09dea2267bdde7738ff292ccf800f5 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-none-given.orl` | absent | b838daaac66dd7e81d4176ba4524e6e4c749aa5a240c455aabfc2fe85b6c5f91 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-none-wanted.orl` | absent | b41a1e8e5db71c5645bac7cae3c0c0cabc7455c75e1b0c1b78472d504ea54fad | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-numbers.orl` | absent | 760341581a4f18d84fee88a8867eda9a27e768031c114415ce490a9151dafb63 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-one-name-twice.orl` | absent | 4780c0d7178ecaa20c0e4114c91f53e660b25f9270e6d99de8522f73c4618e81 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-one-name-two-counts.orl` | absent | cdfc6df18283ea5098042aba4196cc0e686256ba1659a8b59f4e1dfbe14127fd | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-one-too-many.orl` | absent | cbdced603c54c5e4568bc579a1c6651655da2cdf77029323f8829d8f1b5e718f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-order-definition-first.orl` | absent | 588ed5ee6b3333a5d45df83029ce406435748ac730758a1d15e3367efd49d828 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-order-place-first.orl` | absent | 120d8fda041f46599ac9d20338e737524644d05badfa0e5a58596b239c1a06a8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-order-value-by-value.orl` | absent | 933afc128c7a959220f8060bd562487e98efda1f1d8827bc8cf9781619848eb5 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-premise-inline.orl` | absent | 46be449e79d1645630ad570ebd4b8fce300f74ef864abeb2e03cf516032f6086 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-premise-no-values.orl` | absent | 81d51e088d2b3ef16effd7d5c820845b474064efe1494e760da3de9c70143dda | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-premise.orl` | absent | 151a1c1edba00dce5ef006fad444194327111b63ebc2fe41c94e64fa64c47529 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-procedure-name.orl` | absent | 22a4d7a10a0c63c9c116c5d8b3f50856b420bac152f38ed44b1a863168a176ed | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-promotion-refuses.orl` | absent | 648d29ee3327149b52456390dc4cdbd70e346faf553486ca643e8af20f8c3446 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-second-value-refuses.orl` | absent | 9264ad840adc96877810ccf16203e2e19206741de4db4aa31005ffaac71c791d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-text-and-truth-as-names.orl` | absent | 5f13c88f1471d8383381e441e9cf3c5b7ef250c955924fc562262da9bf80cae7 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-the-behind-the-kind.orl` | absent | c3c876d435ba41c85a5c14198d15afa0e2899e47e49932f0d782471c16e16976 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-the-the.orl` | absent | e4e58fa0784beb09db74706972ac6fa989e79ec2884da72f48f32e66bc44df40 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-today-new-law.orl` | absent | 8bd5e5e41f7452f6dc3c9363d1ad013fc1ca2c15b0db2a79f5a1e36c98ce94ba | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-today-refused.orl` | absent | 5d82d2c4afa0405217b1418fe999f3ce5b6233e7f3c6717c1eb407803ed79217 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-today-rule-refuses.orl` | absent | 817234ed14b8d0c1ad241c8b34f83bc02d64c4f501fb7f3076d3f49aac40b584 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-tree-63.orl` | absent | 4591a3ac4dae3a588ece512fd0ce6e3aa4b270d5843a3f1c5e840d99ea9d9f6d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-tree-64.orl` | absent | c301ac96a119d26afff0acc4c75be93b0b0a974919091f19a56c876b091a98dd | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-unknown-after-syntax.orl` | absent | 3712596e6f0c8364bd46b5e86c8edacfd58a535d091fc2ba9084113dae46d43c | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-unknown-procedure.orl` | absent | 694bd4f477594befedeb5ca9e73befe046c32a45848bbe0da6f9c009a02870b1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-visible-name.orl` | absent | 8a8f506f14a5f8787b7c115e02ef3550783873594f279e96b1a092405cb2a816 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-with-and-no-name.orl` | absent | 38ed149dfcf328a451e574fd0e07578cf341121541ca4c6c2f0b47aa5819ec6f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/f-with-in-names.orl` | absent | ce14f9e798cd2caebe8bd4dbcd2f7b81ec07ff92a84d68a28b5b0f409a205c4e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-as-spelled.orl` | absent | 68c98136b71f3f95239f67b9ed41df558cc3e5857e251987fa474f1b6489a0ad | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-exchanged.orl` | absent | 5d0aa3fbdf9419f393162e2f9314144ffc82f0e1fd72b6ef7bde72fdd247e30e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-kinds-of-numbers.orl` | absent | 02c148f191a8c905cb0fbf96dc7ed94308c900887bb9bfbc874a2aa8fea96ef5 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-minus-no-name.orl` | absent | c143c4267cd2c2bed22fa1cae57f10a5c1682f1761bc4839b0e9dca7392f56ab | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-minus.orl` | absent | 64f71d7f1589b0869e0cd7d231026f3a6a8b454b091572f05df51c578a074a2d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-nesting-24.orl` | absent | c8846ceb35ff7745f64a285e90b84a208aa88b4423b875b80500ee3e3fc80656 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-not-needed.orl` | absent | bae2b8cecbf6ca111f09ec02565fe29da2a248f79e29ae970076718643362a35 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-one-of-two.orl` | absent | 60c4a48ce9e7f91eb62f56f0845bce0b85528c5039c80a8a65daa7f66908f031 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-only-the-second.orl` | absent | 2a840f82eb8baecbfd2e6d600beda25146deb815bb0b8c00ffc19de01596fd74 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-order-count-first.orl` | absent | 61f6c097a6b02df1a45e91035118751d2b331d629f5f544672c0e09c7d203965 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-order-names-first.orl` | absent | 3c5b38c9ecd9693c16817b27afabc6a8cae720279c47dbe22e77e97d20d19d92 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-tree-63.orl` | absent | 3a04b3d597dc5be590f85d4a4c6d9ddeb46f9ccf8e541c0774277e6789fdcec0 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/g-truth-values.orl` | absent | 219474a3d7b5f49b5aca8bc128a591b8da7cc3bc8ac5178f862740387e67143e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-conflict.orl` | absent | 68ec3373921d143652f341074b6c26a1afc074ec14d709d00e4b0ca1154c46b9 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-conversion.orl` | absent | 627a3607f6c2b8c972a901354d7740525539a3aa52db6bba74ec88a83c48e3d4 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-example.orl` | absent | 91595096189cfee3832524ba9543f7df3d7575b624c9134b0544d91a6d732213 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-in-an-index.orl` | absent | 0fe1c90fb52f719e3c31da9a097b8525b84a586c6e1a808e4c18127e76eb45f0 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-index-bare.orl` | absent | 86a55088ed9003b8c05468a454c01796dd537a2fbe8a9251876c4aa1c05fcda4 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-index-in-an-index.orl` | absent | 829668bf97bc060f6497dfa441aee6ab1eb381357459cf3c90bf1e79214cfb56 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-index-of-today.orl` | absent | 43a27aa5dbf2a0ebde09bab188f1c8e070bfdf1506394ad69a01f1fa46509e64 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-index-without-of.orl` | absent | bd10e3b9f34813bd0fbb924ef28c9c8037458316d308f36c69b76634bebc7c9c | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-label.orl` | absent | 071fc4f3a81722bb22d2074920e3120501af01c9018116711422b3d305dbe307 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-nesting-23.orl` | absent | 894bb85a7fdf4c7db4c158467229d3abf4a1094d72651ba851a793cd1684f7ff | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-nesting-24.orl` | absent | 094a2496294215504604710e42f4307043be898aa3e87b434b2023db96064500 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-no-value-given.orl` | absent | f2ee7a545de5e18384a56845161f26e8f1b22bf9b2b17f91dfcbd457aee30d3c | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-no-value-wanted.orl` | absent | 10af2600ccecfec3bab6aacbfc1e233a509496c1b195c6575e5d317f3f626fe8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-one-with-one-without.orl` | absent | ca1b02850e6417331eebb230b08a7931d7f541476816dfb0245e3a46c7ab6e7d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-order-definition-first.orl` | absent | 32401f14f47b2e4cd702fe76c5efa92d75dbe0cac0c0c7df4c147b6a639c2fda | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-order-kind-before-name.orl` | absent | 6d5ccf2feb090530194d68af8cea93e5c0dea1664a53e60181c52d35feefa12d | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-order-name-before-value.orl` | absent | c3fe42e36ffa9f6d2c3683b36ac3fd96780e9b98737da59beee8201a4f150513 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-own-name.orl` | absent | 5e6da806bd5c89cfd004fe2177e37f2d52bdff85d5719abc4b5c7c8e96c3d282 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-promotion-refuses.orl` | absent | 13e3db445de49b0aa8d126330e1da4df41fa1508093b0a2c0c07a6af68c0f2d9 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-reach.orl` | absent | 3229cd91517f1346f7103dde4f446d5eab41227f706b9f2df9f646252f0d44bc | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-reads-at-use.orl` | absent | 56055cdb0a1e0234da27ca2a3cc8a9631f9d3ba70f361aa2968cd536f5613c0e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-rules-in-rules.orl` | absent | ff4f4bac5059e49c13778f0af340f699432d6ea8d7ba4ecf3b19f0f5c4577af8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-text-is-a-name.orl` | absent | 6ecd1f9a2d0497fa3c662890ca57382c9897601f14b8fd4b364cb76c4b92105a | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-tree-62.orl` | absent | acb46c4971bbe9a1ba4d65dc5f11bca7f2df271b382b78e00bbdac257ad7506f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-tree-63.orl` | absent | c62184bd6ffa66a5fcdb0d53a0c514d9180f7404943bbbd50fccff7ac24e4310 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-truth-value.orl` | absent | c6e7fbdfbfa757d838741590d8a5957586c01e2ed52f65a5d34916b2fafaabde | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-two-defines.orl` | absent | b3528405e7b099064cc5c40e7914ee1105069de86c84ec5a9c063e97a7bc65fa | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-unless.orl` | absent | f36258ae875579e7e43bd481c045c524e667c822f4e73cc57f77c5d8dd325219 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-value-refuses.orl` | absent | 3fc4f54606c96e00881bf3cf7c1a4c7fc826e061a58dbe9ad286f70380753e10 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/h-variable-of.orl` | absent | 42c99272631c69a175ccc2b74a7346426b330ffc2b7f867afbc328c629f8cf9c | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-cases-in-a-value.orl` | absent | e17de370d8782f635208f976cafa1f62ecc1be9f2aa93fe9125499cbcfb46d50 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-cases-with-rules.orl` | absent | f5a4194ad17b8c7ff94c326a03f3a537099b008ca2fea75f004f3d3d9161fadc | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-division-in-a-rule.orl` | absent | b5f98a43e4632d013ede6eab0adebdbb1b5044109b3dbe457473fb04e2f96956 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-loop-and-call.orl` | absent | e83e6b55611ab1a83410fd8df28cb5c635742d6c9b52fab617fe3e56c46304c8 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-loop-in-a-procedure.orl` | absent | 65db106c0d2be9436940df88f082c03975513aaeb25d369e0efe57a0ff9bb1ef | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-loop-with-cases.orl` | absent | 109b9bed00dd319faf516efd0338fa84794a20385fcc1183078c5926296e8de7 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-loop-with-sum.orl` | absent | 596cb9b4ccb462a572c6ad454d0d210eff3722c9764ff8d190801710009adca6 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-rule-to-decimals.orl` | absent | 563bf30d9e67da3054b5578eedada24842b3f0bd80d50730b65dd12dbd91352f | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-sum-to-decimals.orl` | absent | 1027bc6381fdd1fe9cd78471b0f1ec5fe8c8c0bc1101c54ad441f995ad9e39f4 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-uses-everywhere.orl` | absent | 8cdef5381ba20de5a1e05b98335f70b06940451bade250a903a9c2db418c06d1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/m-values-of-a-call.orl` | absent | bde0d1c5cbdbdc0fd828905006911a9b16146ce837ed05ea274d60bb9cce8f72 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/manifest.json` | absent | a95fcee689fd64794e318b00a558c61ab9ade8975943a16569268380883ca41e | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/t-names-of-today.orl` | absent | cc857072ae9555d914775cefb5a6da75ff3fa1b89b961fa7091fd39b29ab8821 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/probes5/t-to-and-a-number.orl` | absent | 79ce1600051331cd7c6641d52b2e210efb5292dff73443d31e5d3f17e3663e43 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/round5.py` | absent | 5c7265ef17733527149101b531df766a5508f4beacb760058175654950c397d1 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/same5.py` | absent | 4f4bd3eaf0ae5bc2576df0e9ffa9a08fc971de8208acc48e6561be12bbe2c629 | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/twin/twin.py` | f88d9efa54b7bdfca65836fbece356b10161b8a002f5d1eb46f038226e3c9a82 | 225afdf75380d56cd85e43c62a1fbb1728a18d52f8e62a771122e018beeeaaca | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |
| `orlog/vectors/runtime-vectors-places.txt` | absent | 72cf907d860264f37a003d2969ff2a836b5d9df3e9e6f08afe00b631b18fb64c | RE-PIN f3de27853d5e58ea2107611423624f6e79fa8da6 |

## The turns sine and cosine: the theorem without its condition (2026-12-29)

Under the owner's ruling SV-19 (a) of 2026-12-29. The statement `SINCOS32_CR_OF_CLEAR` of the folder `sincos32c` says
what holds if the finite check CRQ_CLEAR holds, and the long gate proves that check. Its last file now joins the two:
`SINCOS32_CR_proved` is the statement `SINCOS32_CR` itself, with no condition left.

- `mk_slices.py`: the assembly that it writes has that one theorem more, and prints its axioms in place of CRQ_CLEAR's;
  the 160 slices keep their bytes;
- `SLICES-SHA256.txt`: the assembly's new sha256; `lg_in.sh`: the probe reads the types of both theorems;
- `README.md` and `docs/engineering/SINCOS32C.md`: the same in words.

What ran, on one host: the 19 files and the assembly compiled beside the 160 slices of an earlier whole run, whose
sources are the same; the theorem rests on the four axioms of the tier (MEASURED). The long gate as a whole has not run
again. No statement and no folder of `kernel/coq` changed for this.

| File | sha256 before | sha256 after |
|---|---|---|
| `docs/engineering/SINCOS32C.md` | 73c9bfb26bead3c227e8aa5c3ebb084ce32708629775ffb6231001b76266f602 | 70f3b912fa5edaaa50075e81c5af5cccce4708b4cac9dcb51060f8fdc52d582d |
| `kernel/longgate/sincos32c/README.md` | 67c63e117be1db1d97719887e713a3a9a62bf2b759fe2d131693ce9e73d78d77 | 4d306d5180e23f9e0996b0e7c51f07dc3a84af216d28126ea702bd549dba042a |
| `kernel/longgate/sincos32c/SLICES-SHA256.txt` | 951b6111807ef43d0fd6c3a3c0f19d31d619fd736c537ff930cfd70c2b0b9541 | e8ffbf7dd399895cd3a8e03b2be2ec230ae9a4b9bf590f9c0444fcc8bfff13e3 |
| `kernel/longgate/sincos32c/check_split.py` | 07ff97d67633118cb7915738190b1a8dca1fe3705d37bd0e099b25157ad5ec12 | af8fb21005da96c8568de798687ce7d65b6e07b8d40002a87eb9a6de724d8bd0 |
| `kernel/longgate/sincos32c/lg_in.sh` | 74dcbfc09bd728f3cb025b0d1488992c3995d41cb6274fcdab8f2e47bbec065c | 3ff0ee47640a300df3ec6055e3b7b5578e6ec69dc682369f241d2fc93f963fec |
| `kernel/longgate/sincos32c/mk_slices.py` | 886a291b5f2e6d27b2087f3320de952a971b8c1ce014f83f00e32c6885b3b94a | e2518e0bf4794c6263626830cde788d2253aecb8ca3ea9ef576f9d22db68b2b5 |

## A tier with two axioms: `reals2` (2026-12-29)

Under the owner's rulings SV-19 (a) and SV-20 (a). The folders `sightline` and `onewall` are about real numbers, and
rest on two of the four axioms that the tier flocq4 names. The gate asks for exactly the axioms of a tier's list,
neither more nor fewer, so they have a list of their own.

- `kernel/coq/gate/expected-pa-reals2.txt`: `ClassicalDedekindReals.sig_forall_dec` and
  `FunctionalExtensionality.functional_extensionality_dep`. `gate4.py` takes a list by its tier's name and is not
  changed;
- `tools/ci/inventory.py`: knows the tier. The gate's folder may hold the list exactly when a gated folder names it;
- `tools/ci/tests/`: four planted trees and one honest one for this (`PREDICTIONS-inventory-42.txt`), and the older
  cases that name every folder, predicted again (`-43.txt`). Both were written before any of these cases ran. One
  older case, S14, then failed one row more, because its plant used a name that `walk64` defines too; the plant has
  another name now (`-44.txt`).

No folder that was here before changes its tier or its list. These are judge files.

| New file | sha256 |
|---|---|
| `kernel/coq/gate/expected-pa-reals2.txt` | 020725038ea000d8f0710b516591585e194f9b8527d73c85057c70aa84dc1889 |
| `tools/ci/tests/PREDICTIONS-inventory-42.txt` | 1049bd4d0b53464ccdc78d9102a56d63d131d5d0e5497e46465580289fe476a0 |
| `tools/ci/tests/PREDICTIONS-inventory-43.txt` | 709b387d0ecb5993c870e65b802406211115ce8e56ba4fc47a13e8e6875997e3 |
| `tools/ci/tests/PREDICTIONS-inventory-44.txt` | 156f7ba0912907c9308ca03dcd3a0ac81477a293069ac4523b51d7c09b07447d |

| File | sha256 before | sha256 after |
|---|---|---|
| `tools/ci/inventory.py` | 47ff965458d0f37a8640036002a7d45fa7f4c27902f796cf4281803b382e80ce | fc2115a0a1fe19905f959234b7e0491a0e5fbb4f2e1df5b17b7c4d2c9a630be6 |
| `tools/ci/tests/test_inventory.py` | 9920ebd1b3797614e15ee26661fb2aa421698113d1bd9b7bf8bb3fd69bba3d46 | 3ad16a50f0936072d1f2d289de59db2670557cb2b738419133a6fbeb772a5943 |

## An exact walker for a picture's floor and walls: the folder `kernel/coq/walk64` (2026-12-29)

Under the owner's rulings SV-15 (a), SV-19 (a), SV-20 (a) and SV-24 (a). Adds one gated folder (tier noaxiom).

- `PC_W64_Contract.v`: the small language of word programs of `mulhi128`, with 64-bit words in place of the 32-bit ones;
- `WALK64_Statement.v`: a walker that divides only when it is set up holds, after any number of steps, the floor and the
  rest that the division would give; its step is a program of eight instructions on 64-bit words; and, for the formulas
  copied by hand from Verðandi's fast and slow texts, at every camera that the fast text accepts, the floor's and the
  wall's places read from the walker are those that division gives, and the numbers of the walker's set-up and steps
  stay in their width;
- the proofs, the identity check, the gate's configuration, the freeze lists and fifteen plants;
  `docs/engineering/WALK64.md`: what is proved, what it does not show, and earlier work.

What ran, on one host: the folder's gate with `--recheck` held 58 of 58 (MEASURED). The formulas were copied by hand
from two Rust texts of `verdandi/`; no statement says that these texts compute them.

| New file | sha256 |
|---|---|
| `docs/engineering/WALK64.md` | 74abb9705f030b7bc42244146597cde866c30834bb62bc1acf09108b446aa171 |
| `kernel/coq/walk64/Closed.v` | cb5c18191eebb8c7969ee4323720bd9e2e3f730d64968c485497fef11ab78c8f |
| `kernel/coq/walk64/FROZEN.txt` | 5191a5e75cc82fa8cf74ce5d784d57fc8353031ed0e7a97f98d0ca09736e3bc4 |
| `kernel/coq/walk64/FROZEN5.txt` | b38367f6514954f3b0625112ccdfbbbdaf31a09de567c6822107dc11dd37fdbb |
| `kernel/coq/walk64/Identity.v` | 470e6ef44b14be5008fa0eff591fd7945d7580576c333f31bf83f63ab5229249 |
| `kernel/coq/walk64/PC_W64_Contract.v` | a26816144029a03fcf2c3711d3423bf5572d72ce66bb4ae350dcec12383e649e |
| `kernel/coq/walk64/WALK64_Proof.v` | a796a2a23c6c7fecb1ea31582cf5a614ee3a6c9cb75f6981adce24cc70f45c90 |
| `kernel/coq/walk64/WALK64_Statement.v` | ecf1d0403a20c477f79612f32ae93de74f3e7664b5845fd8d8f806ada5c3cac4 |
| `kernel/coq/walk64/gate.json` | f3235dc4b1038d3514be031bb1beadcefb4c9f5db75688dced0e064e5c88f400 |
| `kernel/coq/walk64/plants/Closed_guard.v` | 0084f4bc0e499b071bdd8a20e2f215a047361678d3cea75ff53a22b7b4486603 |
| `kernel/coq/walk64/plants/Closed_other_statement.v` | 75e6f7743e252fce0da45426d1ac0d8669e7e80f35f089b50b7420c9c919a8c9 |
| `kernel/coq/walk64/plants/PC_W64_Contract_sum_not_cut.v` | 7b669c2d75108c1b4691b24988b1bac1f70c7886823a3258ee7491b2b324aa08 |
| `kernel/coq/walk64/plants/WALK64_Proof_admitted_fits.v` | 0d7ab729d310c939a4e0a853f91df41d134706d3e77e6835faf43193eec4acaa |
| `kernel/coq/walk64/plants/WALK64_Proof_axiom_pixel.v` | 9710100711a3dd733d6568b53aff571aff020a7a77339141a74e037441a6baae |
| `kernel/coq/walk64/plants/WALK64_Proof_no_step.v` | 6189f4826545873608a46d78d3783d44eb6f930dae574ba7a875e03d9e463d92 |
| `kernel/coq/walk64/plants/WALK64_Statement_carry_of_two.v` | 3fd1a2e9ebc08dc1aa94963f0a2ca80f64578c00d0be1d44488ebc484b2986e5 |
| `kernel/coq/walk64/plants/WALK64_Statement_cell_before_first.v` | 9f2cb61ea3e5b1c34587cc0b996e50aa78d2369b41fe9a202a417e7bed7b1901 |
| `kernel/coq/walk64/plants/WALK64_Statement_cell_of_half.v` | 512a151393ec96717919ffa0884dddb7f840c0d7dbe65a521ec1f543d57f095d |
| `kernel/coq/walk64/plants/WALK64_Statement_compare_turned.v` | 47e1b95fc7ad553fc8f6b0a2776ce3eb00c27a167753a8620cb570d12224281d |
| `kernel/coq/walk64/plants/WALK64_Statement_divisor_to_2_64.v` | ad4f1c07a9f5ba490e82f06a542972b0943e0a712a4369ca76fb528af67b1a96 |
| `kernel/coq/walk64/plants/WALK64_Statement_fits_in_57.v` | 7d3f4fe4c8247488875afbf35f1e8ddd2ae842d072232826974e87b85211882f |
| `kernel/coq/walk64/plants/WALK64_Statement_rest_at_the_divisor.v` | 4d11427f1ad14176b1ef63d4061351b434c9f586e6f4f1aa72030a65a69f30c1 |
| `kernel/coq/walk64/plants/WALK64_Statement_rests_exchanged.v` | 3d4ae2403fe93f2392ccde3e3a43528b2326e70e481852cc764bdafea75905e8 |
| `kernel/coq/walk64/plants/WALK64_Statement_tile_bit_lost.v` | d6ca3574623eee36acfbc657917af756ec5ceaf6ffce2238ca996418821c3c04 |
| `kernel/coq/walk64/plants/make_plants.py` | c99e6b428475e4a7e19403c067fe127c6852f23e77f066f1e22533e68d9daaaa |

## Straight lines between boxes: the folders `kernel/coq/sightline` and `kernel/coq/onewall` (2026-12-29)

Under the owner's rulings SV-19 (a) and SV-20 (a). Adds two gated folders (tier reals2).

- `SIGHTLINE_Statement.v`: a program on whole numbers says yes exactly if some real point of one box and some real point
  of another can be joined by a straight line that no wall of a list touches;
- `ONEWALL_Statement.v`: for two boxes and one wall, two quick answers, that the wall stops every such line and that it
  stops none, are right where they are given and are never given together; and a test of one line between two whole
  points says yes exactly if that line meets the wall;
- the proofs, the identity checks, the gates' configurations, the freeze lists and fourteen plants each;
  `docs/engineering/SIGHTLINE.md`: what is proved, what it does not show, and earlier work.

What ran, on one host: the folders' gates with `--recheck` held 55 of 55 and 51 of 51 (MEASURED). Both statements are
about definitions in Coq and about the plane, not about a program in another language or about walls with a height.

| New file | sha256 |
|---|---|
| `docs/engineering/SIGHTLINE.md` | 0d2b695ba1dddb97b1f99928469bb707f645447b03cc1c981d9447e50044e313 |
| `kernel/coq/onewall/Closed.v` | b815692ede3aa360959400c54a81f1942683fcb7d9e867237f2199b8e0d3ae0b |
| `kernel/coq/onewall/FROZEN.txt` | 8989cadb01d0598fb25ef0e41f97f9de25b2de96b692ae5bfcd5e412a6b3f4ec |
| `kernel/coq/onewall/FROZEN4.txt` | bb114a87b66aa7d76c6cfe235d864283dbab08aa20628fb2c9c69263168bf2f3 |
| `kernel/coq/onewall/Identity.v` | a3c3d0640a621ae23193bdb0436c3a87da18d52a521420e22b7ceb6b97566c8c |
| `kernel/coq/onewall/Line.v` | 3c6f170bb0ce9a444665936f636bbc16fbafbff13569246070ddb7ab0aa232df |
| `kernel/coq/onewall/ONEWALL_Statement.v` | 86e063484ff526d5fd48f3f8eefda51bd30ea864d919804f7851727ec4e01c2f |
| `kernel/coq/onewall/Plane.v` | 0b48c2a396ce5ffb26d54944efd7c300e25ae16b1ea9d419cc44eb8aa6fca90b |
| `kernel/coq/onewall/Words.v` | c55ca905118715a36fff8e1c96b59b8a6c215b2a451374f5dee3b75009a503ae |
| `kernel/coq/onewall/gate.json` | 1db5c77fbe91a20325c3b24e216c71396c39e312c7ef1879470ac35e01a76599 |
| `kernel/coq/onewall/plants/Closed_guard.v` | 02cb0d715446df66bfc6a3ef889c6bf44542f17673b41e3e8b14c0b5abf64b76 |
| `kernel/coq/onewall/plants/Closed_other_statement.v` | f77660347a9709bec276f92dcfb584959adb4a6487c4a43aef42136635d23acd |
| `kernel/coq/onewall/plants/Line_admitted_turned.v` | bc10a6ee697b2b06d927a10df1a320bbddf4d71d3f3dbdac1b2b8a92ece19c72 |
| `kernel/coq/onewall/plants/Line_axiom_meets.v` | 3c3f1839c810760272bf04bd7173a252858feeb6bd0d38f67016f70c8e3a19c6 |
| `kernel/coq/onewall/plants/ONEWALL_Statement_between_the_far_side.v` | 0bd133e4d33de552fb4a28aa90c0abdab9b909aed583288af24d608bd1fa5806 |
| `kernel/coq/onewall/plants/ONEWALL_Statement_end_at_the_wall.v` | a56062beda141e5a02d1f41b9460884e5ca3bfb76b564f3a931ef78d1bd96a9d |
| `kernel/coq/onewall/plants/ONEWALL_Statement_example_elsewhere.v` | f626be87478b860da5f21d0d51137e842d4c35b7d51fdcec5d96273b19b95064 |
| `kernel/coq/onewall/plants/ONEWALL_Statement_free_with_the_margin.v` | f491d2abee1da37441bed868b1ae7ae267e1bd4dfdfc2deb0571af3ef5e98a90 |
| `kernel/coq/onewall/plants/ONEWALL_Statement_hidden_by_one.v` | e484f1515ff02c576db22afa592cfdb78525e27555d58e6b9e927f55275b871a |
| `kernel/coq/onewall/plants/ONEWALL_Statement_line_number_side.v` | 7b9acd6dfc9cffce6e4bf9524567941a7d2d7dd8256ac6d7833617cfba8caef4 |
| `kernel/coq/onewall/plants/ONEWALL_Statement_smaller_box.v` | 872ed9c18683ffefadfff074cb77d3bc8a3acc6ed4f21cc0974a9f6c6e70c8e6 |
| `kernel/coq/onewall/plants/ONEWALL_Statement_touch_is_free.v` | 21ac06c843cc9687d9f1da6cb453345c289271b67b1f1533b6273ba48714831f |
| `kernel/coq/onewall/plants/ONEWALL_Statement_wall_of_one_side.v` | 765d9adb1532ad1f8a104e4f5879d39a714b1ea85d623844e3a2b3a1ee0f7b45 |
| `kernel/coq/onewall/plants/Words_no_step.v` | c1ce8ab4135a68fd1b88355aa7524429278264d241fa403e0959daaa005d2330 |
| `kernel/coq/onewall/plants/make_plants.py` | 56a0b6fbc03ec222f2509e72b233d98cffe2d433c5d21a1c9769d2db63794b3f |
| `kernel/coq/sightline/Closed.v` | b86ec8558f451c8af05ea14863fe6d6ecb95f170475ea62897249d1533472321 |
| `kernel/coq/sightline/FROZEN.txt` | 7c3380c4e155611ac6464e92086a2a88f851abd83664a76bbb22f8d3cb27de13 |
| `kernel/coq/sightline/FROZEN4.txt` | 90c3e19db015f1178ab21cac15bf4b8ee6f8ee4f6a452b6f4a62d8e2eb7e8330 |
| `kernel/coq/sightline/Identity.v` | e30cf67bead64e38f140a74d4a1351b4190b1eb6895a89d3f8eea9d86205d8b1 |
| `kernel/coq/sightline/Keep.v` | aebafe17fe352361b931fe227a8e0f916c18c5379b23d62a48f323b8159ea103 |
| `kernel/coq/sightline/Meaning.v` | d92fd44f81012960b172694d10fc7d7b9a5e4ac9cf897d72c976c58061830dde |
| `kernel/coq/sightline/Move.v` | f6e243c1acea354395bd8a131800de40b151d3a238c022bdb3c77f4bd5f1cc31 |
| `kernel/coq/sightline/Plane.v` | e5a21e2ca600240902352a2cb81c7db60f014c5e407fbc772427de0b0addb6c1 |
| `kernel/coq/sightline/SIGHTLINE_Statement.v` | d7eb30ce35df072d6279b1b1b2939480b8c8f97d3fcc2cda28a0cca160d1700b |
| `kernel/coq/sightline/Sees.v` | 4924bb6ccf77c31ab7a878a9fe897fc530f704c5889cc95f55804116a78cb409 |
| `kernel/coq/sightline/gate.json` | 07c782880909be77d23d417fc0e40ac762e6a776ce9391dffe820f16a58bc65e |
| `kernel/coq/sightline/plants/Closed_guard.v` | 9a30884e113860fdd2655a8487d19ae26d25c7170ba9b5d005c6f1e5a8d921cd |
| `kernel/coq/sightline/plants/Closed_other_statement.v` | 3984039d5f9da1c69bd682f718d6b17e6de52244dd572e25c7824cc2f4be3188 |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_any_order.v` | 9ce4a3b9d62e3153a550aae8157b49845fb3f1169c9863a01697b58f74513537 |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_backwards.v` | 45494ac77dae31390ac7f02458e09bb88d03ee0f62f848177d84a257b03cd13e |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_earlier_beginning.v` | bb80e358a8aed6c5c9ff2ee8a2e3d59d6a28d37bbc689a5954cc3000a10ab8f4 |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_ends_not_asked.v` | 0fada3a4d5da07d939b0d2ecfbfd7d3d570eb76c35bc8818750007d4250f953d |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_no_hair.v` | af70a553c40e91b0cc4d1653629c7f32259028eb2167f506c0eb3d982b8bbabf |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_no_single_corner.v` | 4c50394084cf3b75759b608b0dddc9830ee769583c1f1111fa50eb6c0824f2bb |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_no_wall_corners.v` | 753c919168804001794e36cb48de08db4ea2e9e3eef0488a052334664528560c |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_square_cut_off.v` | 04630d306bef31e91ccc655ea18c1eae2663556dae3152c545e1eab84917847b |
| `kernel/coq/sightline/plants/SIGHTLINE_Statement_wall_with_border.v` | 5ae7fea4c5060a9b9be91a403e8b1038c2b6ac9348702afc2cc2e99d7c7eaae7 |
| `kernel/coq/sightline/plants/Sees_admitted_axis.v` | bc028b0081c49d7f782442a2e3f831d070a044da52ca6172da1fc0280ca14266 |
| `kernel/coq/sightline/plants/Sees_axiom_sees.v` | cc2a618f3c0fc46113be327d1646da69af794ac0b321ea359aabd8672ebdc265 |
| `kernel/coq/sightline/plants/Sees_no_step.v` | 9a798a0787d1964df47444ed56f6c74fa58921f0ed832228d61230806aec5651 |
| `kernel/coq/sightline/plants/make_plants.py` | 24c7b65e00c0bc94e8382ada470d8211edebe36ef3d7367723d78ca9d60f278f |

## The words exact, correct and faithful, and the rows of the three new folders (2026-12-29)

Under the owner's ruling SV-19 (a).

- `README.md`: under each statement's status stands what is proved of its results: exact, correct (the exact answer
  rounded once), faithful (one of its two neighbours), or that nothing new or no result is stated, with a key above the
  table; and the rows of `walk64`, `sightline` and `onewall`;
- `THEOREMS.md`, `BOUNDARIES.md` (six new rows, B171 to B176), `docs/GUARANTEES-LEDGER.md`,
  `docs/paper/SYSTEM-GUARANTEES.md`, `kernel/notes/LIMITATIONS.md`, `AGENTS.md`: the three folders, the third tier, and
  the turns theorem without its condition, where they spoke of these;
- `kernel/coq/ANCHORS.md`: three rows; `kernel/coq/PLANT-REASONS.tsv`: what the gate prints for each of the 43 planted
  copies, and why each is refused; `tools/ci/tests/`: the predictions for the log check on a tree with these folders;
- older sentences that these changes had made untrue, or that a second reading on 2026-12-30 found untrue, are corrected
  in the same documents, in `kernel/records/examples/EXAMPLES.md` and in the head of
  `kernel/longgate/sincos32c/check_split.py`, where a part of one sentence is left out;
- the three new statement files have no file of plain examples yet, and the texts say so; `docs/GUARANTEES-LEDGER.md`:
  who outside the authors' family has read them;

`THEOREMS.md`, `BOUNDARIES.md`, `ANCHORS.md`, `PLANT-REASONS.tsv` and the files of `tools/ci/tests/` are judge files.

| New file | sha256 |
|---|---|
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-23.txt` | 511e2b7e5655e836e86bbc0d046c1c55f2ec6f5a72f1259acb907801d67f2cf9 |

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | c7038c853d29857fa6557fb75c25d79b82837238ef95715279604fa9fea45268 | 56eb8d51cb070ad62dfda5eb4067dd3f8a011cfef2ae991f682aa7a9f3fff947 |
| `BOUNDARIES.md` | 96a4a57e13f48d641b15163c7fbce6dbb4599a845e856f34826a1af60fb5ffcc | cb660fe9829be262b6dc3b9b8e9ab3972cca1b66fa70e9546d32ce921d136177 |
| `README.md` | f66a3593e35cfa5854a949f58bda5cee1a3cb652cd45d012aa25c19fb0c39306 | ae65a0db3b29d73b0a123905bc37620351032a170e376e522cd66d5fde90b4b5 |
| `THEOREMS.md` | 86d6a88843f30b92ad9d19465344a0dbc3d25f3d54d9f9457de1c784dd1e7080 | f21ff7318c536efb6182f2b6a4f7021b032c32bf4b0c7b1ef867f80ed029c954 |
| `docs/GUARANTEES-LEDGER.md` | d46d5d899a370710f2eceab1840bcbc55576de329cb77474c621b9b4c0cfc810 | 3a16591f8488c633a53929eab11614336e00bbc114efa8df71428b2b171aed58 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 3fc4c47ac251710c099e7cc1bee747d0ed67a9255eeb83f9b7c5b5a1d4cd00a4 | ddcc6d98c45d80dea9e16ac4b73890f14795d10599bd8341f96bb99fb65d6e1d |
| `docs/paper/SYSTEM-GUARANTEES.md` | 87d4df3820593e27b5cc487a81761d3d90af7e57d506dd5e1befecca081cb4cc | 002bdcbd43730099baa78fb69b085a19a70df134f01a31f9dfdc9abc66dc3a82 |
| `kernel/coq/ANCHORS.md` | 6e64a4cf463a53aa926be9289ca5630815ca942e13acb498c4f024e477333edf | d9eba4023a0bd179019e611cd496880c642e463c6ee5fabf3568f9ad749ac055 |
| `kernel/coq/PLANT-REASONS.tsv` | a21827d023bf6f56ad48ca039baa907ae08bd070e10e07bf2f227b9b5e1dc6bd | 99261047a89d21a16524fb4220e0a89eff7129cd1b5d43c4a2e246e012ea6b91 |
| `kernel/notes/LIMITATIONS.md` | 1b3080f8cb10a4869ce1ba994788b62f624ee565ae2ad57f7ca1fa786ed9f123 | ea505a4a261636a29ff4f0e337c99edd1b0292677aa76548933a3c5707d4f19b |
| `kernel/records/examples/EXAMPLES.md` | ea7d47a6f9652406902db0101c9e549a56fd29617b76d0a78a153b2f7c99e21f | b6d4f223ad77a14b26df31378ee65265855f5fd33bd7044d6373b1cc03470217 |
| `kernel/records/examples/SHA256.txt` | 762decb329044e4273865d98920be123cdf894af1c2936d81da6b4b948360713 | 72a3647eeb2e9182bda6a4f62690a5a66b29965b32eb174df41afbe915605b23 |
| `kernel/records/examples/plants.json` | bb4e5e5fcc5e65cc7523e245bb820a595cfeb5f0fbef11c111713ee224af37a2 | bb7f3ba0c17a59be4a020454798f692105cae15fa9e14ba985bb5edcb59e55c5 |
| `tools/ci/tests/test_check_gate_log.py` | 492e18bc2091ed159be2515a2b9aef1915e4d11f40dc30949a64414db9161871 | 19eefbe993041e97d88479491da2757fc0eb8a1ce4a9804b53a23d5b33ae5760 |

## Re-pin: `orlog/` follows Ørlǫg's commit 88755ce, the merge of its pull request #22 (2026-12-30)

`orlog/` is now pinned at Ørlǫg's commit 88755cec32d142659c87addbbf1d9256c6795642 (tree
cc984916c1aff5171a6db642ca9b76f315e87d80), as the dated note in `PROVENANCE.md` says. The commit follows the
previous pin f3de278 by one merge, of the pull request #22, and `orlog/` is now its tree, byte for byte: 31 files
changed, 137 added, none removed, every file with mode 100644. Of the 137, 133 stand under `twin/` and 0 under `tests/`.
The language gains rows of data and the characters of a text (`orlog/SPEC.md`, section 19), and the court a demand;
the reference, the three generators and the runtimes change. No test of Ørlǫg ran in this tree for this commit.

Row B100 of `BOUNDARIES.md` says that the drift check held on this pin here and has not run on GitHub yet;
`kernel/records/rayline7/README.md` says that the law of the ray line has not run again since.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | cb660fe9829be262b6dc3b9b8e9ab3972cca1b66fa70e9546d32ce921d136177 | 806c7ad1625da41ba4515e9577a0405651a95e332e95d7b4e8bfd4271016e1d5 |
| `PROVENANCE.md` | 18b32f28b8390df65870c6bdaf33e15eef2770acd3482f2be2e837955494a74f | 0066a6d804644cf127e8f81dcfd3998a5d0530ca1e9b920526a56cdb1899659a |
| `kernel/records/rayline7/README.md` | 02b5d0298d8ada1a899a47552edd9ac5448fe8c38e3432d7e297d99f1c66bf28 | a835258b538d4ec38acac3b0253572498cb85e7d857b69c89b1db455ef140893 |

## Drift classification (the re-pin of `orlog/` to 88755ce) (2026-12-30)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to 88755ce
changes or adds is a RE-PIN row: before is the file here before the re-pin (`absent` for an added file), after its
blob at 88755ce. No other file of `orlog/` differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/AGENTS.md` | ac117458e82798ea38a927389aa945c4ac29e30454a9e0881fa50ca407495b49 | 257da74622143efced80786c1f2a7dc8e1ec60bfe14e0fbede491230263bb438 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/DOCTRINE.md` | 69d54d0147cae8c3118bcdc9fd63c88915f13c7342e0f759f7cec37b122087c5 | 2fe30e5641abf78d60e04da480b7523f6b5794968db9994cbce3037a3347e2f7 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/README.md` | a15302136c19b6a9df6b9b1e33317c4f9221c8bcafb1595eb0ebff2420add278 | c74b4bd41b1f448546718cc946157f5632111209844af92aa540c439ece3b1d2 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/RUNTIME-SPEC.md` | 8c1a5ba84639f9e7ca6b0a94c4417bca71bbb7530d5d1c182d64fe8277e160f8 | d0e670e522e45aca4a6f12e752d83b957d2f9bd10ecffe203609addf7939febb | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/SPEC.md` | 86d9ff85b959e6b14fa818d431ebd13f5338df29eba5411f089ce6ee966788b8 | 2045591be95179d836973ecfce37252897cf2d10b3d4fb7401a5c44b7aaf9227 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/STATUS.md` | 836ae7e7a39f078c12f53ac656d9014156b41c0a7461e23e401943b23aa0e4ff | 54ead5602980993f86d2bc5acfec6b35627eea253b59fa86436e167b4c11389f | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/evidence/probes6-first-run.txt` | absent | 7ca612ea170d89c0c7046488b6817fa9b1586a6a80c8f1ee8f757d2c0fbc8b6d | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/evidence/probes6-run.txt` | absent | b747a4392fff192cd4a60300c05a86221a85242da8d527221f87da9d6c2b96ef | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/evidence/section19-checks.txt` | absent | 21db65cf4e9cae1df845677fb3758cae9f13b2579de464b98668970a9b5c6d98 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/orl.py` | de84b3421e818dc91294d09d10c1fae874ae71513da8820ed23aa83da2774b03 | 39e02d5cbc01c6111abf31461943e2ed24f3dd83c2e39f3af9f268cde7575b82 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/research/rust-core/LAW-FORMAT-0-DRAFT-12.md` | absent | 74c351c2ef09c7f835d972cf8c19c0c5b47e46b9105825afba01ad11c39caedc | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/rt_c/orlog_rt.h` | 333e25bb8e87dc177870d0e0ebd96025ae0224dd51c41d08bd8ddc382ff59684 | ea9ac0b5dd4fe8d6ef0828952b7e2aaf40349bb9543e38667c0c09c733981481 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/rt_rs/orlog_rt.rs` | bc463ebb8ef9ef4c2473c7e3b0e6f2dac8317599e4567a06409f5f9a9377ec04 | 76c77be03a91275ca21aac0811837530c48ae9528f1a32746f8f2b0202387dbe | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/court.py` | ea2527246d92ed5f80c7d64ea095dbe5ba86fa4776ca599cfe09e01af132ec03 | 5356740bb2808a5a77007139127c5d98cd6fe3d08e03e891b7dfb120edfd47f1 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/gen_c.py` | 646e65bdc66b5e53fe00dc28abdccf9d82c33f5f77890ee60394c51ffaff1396 | a34a4a95d268fd9d83a5343cbc9a8aa3e9802b9f47c81e6673e1c673102b0e49 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/gen_py.py` | ac79255ea317f124192cf69b005b822fad8402f8cd088e4f0ac73cb45f54fc25 | 6b5965d7a90a9a41b5ee20c4e07782e2db6656c764ba5d6b1540a52c7bd1a5b5 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/gen_rs.py` | 7cc344e85a50f7bdc343ec1e28750082a45355aa4ad274cdd9cc026f3a67155d | bcbd28ea448f01628409ddff2fd1b0e7f9de91a6451ee44f64a5cad1c22ad7d4 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/interp.py` | 23e2a549c22e9b78f9e87bfb004b51613b6c76c103c9b5dc72051635f12971df | 1e9a525a399bd98dba88e595b10f40b2ab1aae583361ffc8596137f46ba8c0c0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/lower.py` | 0d3dc966ffba6f3468ff336adca7a512ed0b8cf5d348879b63d1e08bc9db7c2a | b84e942f81cb6f3305762c340e6d6c73bf5e99bd56884d38271b5147f094998b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/rt_py.py` | 0748ce56e195c5e4c43d732274fd762892a91032b27cfa2437eee79a4a51f3e9 | 412068a870cc1f441e167e19e7e59807f4d8e263ff4778cc5dff28abf1c447fa | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/sema.py` | 258018cfde4477d5c7d25b5b54efac1290896eb4926026c94d29c2a16333b9f6 | 6e6fe50ff4ae830d61ed3d6ec5fec28fd661c8fecd05aefe2365d616b810dbbf | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/slice.py` | ecd9e8b6480815d7f7effe490e9f8e80219e0b2b2e9bfd1dc83064079e1de3f3 | c0944404883ea2f94c6c038b2a1709424e0f0be51e0b380dc2e4b18530784048 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/src/orlog/syntax.py` | 4c4755126ded38f3993354dbdc436c16c303355453dbb857179830daf63a76d4 | 9fed9ddc9d3d0d66883cffc26bb4e8657d811167a91a76a4bea553f4b82910b8 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/backends_many.py` | 1ec0fb7b5408348cf5b6640ff232e343084ab1b24c085a5537c88a4429413f98 | 9f871696f63996ca015f983c28f03ef6345a17f77c048fcbca45e7ba716679b9 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/compare_probes.py` | e8e5ff1f3d67d8c700fcc15cb0f529b74fb7e58e7803150fd14bb9bc49f42d7d | 8c368c0733619b1427de70014ab400ab5a258e01572d76aff351c7587d52996f | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/compat.py` | af36de4cff10d6eabb73fb42bfc5588a673c653c5b133bc0aae4c830bcc0d2aa | cc5c9ba05d701c2ebfc1e2f4bbb2138ea511a3b01fd03855cf13867793d46ff6 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/compat/README.md` | 62d18caafabe8e1dc812a83a66f62144cd53ee4e51c2724a4eea2b8d59ab8ae5 | b1a4e4dece0283fe5d620b87fc1a1948dfbb92bc969ed907c1f83b895033e9c7 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/compat/settled.json` | 75687c4b19518f39a3cf04ef11aaa5f7edd8b617d5dee744db81bd32ee0434a6 | 88b6f33530bb4b898fcd6276e2252afee392256004a48eadd931826326b86353 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/dh6_programs.py` | f37bc42b6fc3b641b6e803353489b711a843d99218328888e6c0b5cc3b725951 | 4488fbfec59e64351f1d3dfd725cb5296c60256888412361c555782297e3fe9e | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/random_laws.py` | fd186853bcbfa6d37300f2fbe94c259d6728b515a4109e0f60e1fea8d7cafd57 | 6fcc301ab3f575b7ecf97e366dee956cc374e6217c677b30f49a111432231694 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/said_twice.py` | f8be2d3a400e9f2feac50c5ae40a2e66feb7dbab273798e078049ae2819fb27b | 6cf34bc66403322f05ab63e9fa8cdec066708ceec9eff6b675d893552be9c800 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/tests/selftest.py` | d4d347e25bd807757822a37e897cec55b782707cadcb6529dd6d723cb22f687f | 4bb96568c5f4c0760ef3f13b21d7b43c5467e784360652ae3defeb20caa3ddac | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/NOTES-6.md` | absent | c12c40a371760181ca7e206e3e27e187a241329fda7456381c3b212a7a5587be | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/REPORT-6.md` | absent | 325304e73ef13cd9037f1950ad10851cd9c62e2be05759036112accd1cf885c0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/bound6.py` | absent | 39fe4ff02d6bddada2798f78a4f5bb36b1ffdd4e7c220a7f28118524e2629cc4 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/make_probes6.py` | absent | bb1c79e26554b3e3f4cda2f0b89eb3933f7d7acb5759f553b57c359e76517fcc | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/plants6.py` | absent | a53b4f24296aa201ad46b50d578da90f868542244a16c1a7f9b002925c3ab379 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probe_run.py` | 4ae620672b66fc4a45e5ae8d21612ba821b3a3a357e0dad7186cd687708a5015 | 4a855b8cb485e152f8d8f5e4e377fc978598bc767e7a9351a0c06caf5a655a34 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes/settled.json` | 793d16faadcea43f0d1bb51bfb021fb1070e2c83eb0fe8aee7d53e6444e10388 | 6fdde61c47821098020de9a1362bf36aa68eedbe3beb956c1caa1dc9a26763ee | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/EXPECTED.md` | absent | c7b3df13d3d5f4d7bd935a3f03fbcf6d9107058cc7233ce31bee5bfff18b48e0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-block.orl` | absent | e4cf797bcb072f20d83140c64bdc972fc312a5a0e44badcb757775ee54658123 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-certificate.orl` | absent | d5b79cea66dbea41d62fb5cdbc190bd41d53cc9d0d10985c645174f6ab25cd28 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-fixed.orl` | absent | c9041d5eb6a69038e9501d96f1445421f5287e8c1b387cc23de11cf7082ec9d4 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-floats.orl` | absent | ccf3b62b63b2652d4702d2c3274e9660771f1d6a707f1786f1ed440f259ec6fa | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-free-again.orl` | absent | 09ce13c577743a795ee1efe3ac60011fa7ad5d21ae6307580ffd88fcfaeb472c | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-must-fails.orl` | absent | ca95968cdbec06e50568769a1ea86a7bc5185113936603d4cdd13e5a9befb2ec | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-name-in.orl` | absent | 68789cbb656d6be39e7e156e5169bf0f40a435bc971adaff69d5c7f64613ae08 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-name-rows.orl` | absent | be0b712eb3af53df8079d19f1fcff99a2d174dccc92dc63aeb8e3f2faca2a73b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-names-may-stand.orl` | absent | a3127587f56f5bdb06f55ba0048b300d3cfba0fa69461bf4b76e0571bae5afb7 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-nested.orl` | absent | a22a4c0c73fee0c7c29b044e51c97cd912216f3abd158a2b3d11afccfa76333b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-nesting-16.orl` | absent | a7b0d196a31c9a03387673f09e515a26c90fc178c5c73ca4d4b37cce06369609 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-one-name.orl` | absent | 084ff84b8cf977f03d3142a294eb779a5d9ee1339dce00209ec936c29d06c126 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-plain.orl` | absent | d091ccb116458d8111be415f8e9a128ad272e9c2be4b9ae9926711c71e3e251e | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-premise.orl` | absent | 14229ebd612cb3e114c64e34322388413982f37e62d75d1572345a921ef77421 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-same-value.orl` | absent | 6bce00032db3a866e7be8b2863d2f8fa89c96c843ee226b4d2ce0d0a4ad1d74b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-spaces.orl` | absent | a09e1293ef7b2e9ee8815c4a8a2ceb7c16a8b23b56a51de20ed708338a474719 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-texts.orl` | absent | fca6de93fd47717f4a572af8cf28a35e395f04eefe0e2be8c055eddc19d27cd5 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-tree-62.orl` | absent | 470f7abcd70a9ee30a0a981a7420d94e3fdca7d4331717f7b88f9863a7361128 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/a-words.orl` | absent | 4f76694f7cec53ad94ed49fe2ea8d51887de7a9bccf670d6ccd637a723720d31 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-children.orl` | absent | 24b9bb1ff7fd984a2c7eb98614f6e2463a4d56c944b51383ee3a9f327566e66f | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-comma-and-head.orl` | absent | ee394429d0dd3a596518644d3e5016406ece09ffe232dddb4ba201067a78dec2 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-comma-and-rows.orl` | absent | 0811d870e74af6fe05945a3c83392d83e5b93876cb06da6f8f81e6408e5f48ad | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-date.orl` | absent | 04aa95e348a8aac2869b58d5ab395c07b73dd59f024e70b050ff0b373a3d5e5a | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-deep-parentheses.orl` | absent | 406c823ff83fff07eb4f657f6b8f0c8232a985274b42f05f2993db7ec6fbc7ee | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-empty-block.orl` | absent | edb86ee8112e383215ae8506fe9ee257623ba707b8d05db08cbd7b6915e0b68f | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-empty-row.orl` | absent | 3505528df65c5b819e876c73e4f840828028a97b7f7a0d285ef9cd0d8a694d44 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-label-reserved.orl` | absent | 151a8fd11b13581c0a2165f7fc8ab61f29ced5159e7ffd1ecc28ad1ad2775cd5 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-minus-text.orl` | absent | 8b5a6ad04c4c999b8e3132dcdef722d5ad7ead9aef0f92f4ec26e891a8640af0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-name-in-row.orl` | absent | 2ac19ea7d04fb69ab1f2d2f9f67335952ad509efddbbbaae190e3545cbe4b581 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-no-parentheses.orl` | absent | 6f12ac9ba24bae33f3c60893a9e1ea58e524470955a38015498bdeaa19024ecb | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-no-the.orl` | absent | 3cbb1dbe0c4eb34cfbc7f24cf7867e04f6d68dda557cf728a1568fd6fba73ddd | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-row-behind-and.orl` | absent | 83e2415a263f3bbe2e25239c962ea24bd49abb3a5437ae617ab759727364e234 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-two-ands-rows.orl` | absent | b193b341fc715088b419b475c64f42eb8d30a45d8f006328182a10adf367a69c | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-two-minuses.orl` | absent | 6241432f7fedc1ee67534fa36d25c5de12dbde088ceab2a66b6b166ee37234d8 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-two-names-from.orl` | absent | 0ac7e1d96847ca5070e30c18213713f0d2967786fb38a7a702936963c2456cb6 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-two-names-in.orl` | absent | 710436e287caec74e5c8c53bd53b707c0e3d9d493d67585e794aff38fba58f2c | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/b-unknown-procedure.orl` | absent | d5d93baac0c299303be7c853b518950cb9f8b46d334d1f9fac47c16d4d9c7200 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-behind.orl` | absent | bd75d7ce60b404f22e14e5782c3d1c3f0ebdd676760f9554743c9aaa246d4ba8 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-count-before-names.orl` | absent | 0d96eb57d0d567d9c74c1dd0201269459e970ae8c764c21c2d85f5254e0702f3 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-count-second-row.orl` | absent | 3c1d43087b440dddbb933fecbdd7c23f176de0d1af8f811f276ebf0a0cd96365 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-count.orl` | absent | e290bf8d86ff310d11c2000adda95be23fb6a1a82b92df25f1604b132fff322b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-decimals-behind.orl` | absent | 5502307e90d96bce2d3a932ed56624b6b64a141e8d0c59be4bd36bb5ee82f4fb | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-group-by-place.orl` | absent | e95dbc6b7e74e19e15f2e2b11e92cb39691f7fa59a3b3ce593f6c1a5d1259f99 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-group-first-row.orl` | absent | 9baef7f0d268612593829fa3e2c8119535b4f4357173514e561a15955c3dfcb0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-let-in-body.orl` | absent | 694f5df317327324057e033c4084ad154655995628b3cc19c73fa474641b9d68 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-before-next-row.orl` | absent | 132b206cb00dc6b95d7d7a76b5a7450303699ed47225a95e138e24da9cb27049 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-before-range.orl` | absent | ad57de94f0c3b9f99b1d3c6211c50247aef5b90fed0ce8ee940376ab1307e03b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-capitals.orl` | absent | 227130cc53a48cd9ed588053d10ee03b02bd00828d163427e41daddf91962f7b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-later-row.orl` | absent | 64da4d3f8c2d65c89635865c2bf6a17bf7240b3592202c13a67b2801f03f796f | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-numbers.orl` | absent | 6824659169c3c8c7493e07698c1820d8715684260c616828f24a2a51be0fc3ea | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-one-of-two.orl` | absent | 7a0b16b77e31b472b36aa6ef5fc3eab30590afe5b8268bc6b3ea5db48a314feb | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-order.orl` | absent | 44e441bd1739bf0866078dc89e3aa9d8af0c8d7352ec43170cfdd53f7e048b16 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-truths.orl` | absent | 204f485a44967b99a8f1677fb75253408963d84ca92a30a949d76ecb76b8e3f3 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-name-wrong.orl` | absent | bc9f21441c015cd6a73aa0febd4847ce0f7450c7afaf372d27f2f34a210ee78f | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-names-before-values.orl` | absent | 3482c350320b8135fcaf43d90343c72d72099f7004528538da4c3220053cfb73 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-nesting-17.orl` | absent | 5b5711badc388d3ece530d11f0f52cc8951b7e93f92e1859281509fe3a687256 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-premise-bounds.orl` | absent | 9a9cd4b08c1b0627527c1fa4eab1c43fb3f09c347daa2b3bfdb1df884d739e0b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-range-before-later-names.orl` | absent | 47b86604fd25d4f6ad7d837289c44837464fcabafec6fdf379fb6cb8409658d5 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-range-before-next-row.orl` | absent | 9c01426ef8e1a45a0c41ebb09ae19cb7dd873e2a447a02538f37d2d137b1eec5 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-range-before-type.orl` | absent | de46463d4952cbe01131a961204b4c88a7b8a212a1f1c513fdb65ca73949ace9 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-range-minus.orl` | absent | 357698810eebb5b1605d288e8da2793be398266b90d4ee4b712f3d0771f461a2 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-read-only.orl` | absent | b0ad195fb663024806393cbeb25bd9354315354d321164c116710178a9b09d10 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-redeclared-before-rows.orl` | absent | 3479345d0786aea509a43db27debb8c48fda122522a2253590175c580dc5876f | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-redeclared-rule.orl` | absent | b64bdf55f2d5f81c3d43ad8afa4d859bd33e07dcd1f3ff71bd833c0cf887c128 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-redeclared-twice.orl` | absent | aea8eb8a1af8f9abd1bf4da9102f13fd82aff06c3ecdbeea40e051471711b4b7 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-rows-before-body.orl` | absent | f2ebdb7cef1c16fcceefe0d355355ef393363f0122a06a5e42fed18af49dde6c | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-tree-63.orl` | absent | 9d86a73a993ae18a88a8439fc652789bdecc45bdad9dbf9edcb20902b3362a5b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-type-before-next-row.orl` | absent | 0a1ae47ae029520a59f01765128f4e54f638fcba6d9224089fad1dc1f0625c8d | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-type-before-next-value.orl` | absent | 6208773a44b8b773edad22d91db654c4eaf6380a1dd96257a672af400b9a2ebd | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-type-floats.orl` | absent | 5ad91e12f40ecf025a701a16a972575785b4d829ef2ad04fbf0a2e0f7a8cd624 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-type-other-way.orl` | absent | 4d69c325116a09fc852ee9c40c146818cc196a010a34f20d4e047f9b16cccefc | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/c-type.orl` | absent | ea17fb50e1f2c5add8005513eee90bfbc1bc5096f12f22a1511241707489e183 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-append-order.orl` | absent | 26b9063c972576e2feca6b6a66571acf3ef30bb958a336cffd85826a576c16c5 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-append.orl` | absent | abd19882b02c471b015f6868ddbaa057d46b8da3571a04756df0bbaacf9634a0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-certificate.orl` | absent | f1b5075540b9035ec1c274564ba272e3ea5b0096060afd29f747dce04cc47714 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-digit-no-number.orl` | absent | 9abf7ef44f0b4eb75790779a0508ced3de4879ec9387dfead1f0c35919b34a58 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-increase-item.orl` | absent | 5d4ebbac67103d1bfb7f9185028cd39ae540f947ea83d82d5a56df95015b103e | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-item-is-a-text.orl` | absent | 84cb24f1d76a5aa481ad9577c3d77d225d6563b381f9119cb2608b5eba5e9833 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-item-last.orl` | absent | 75af6f6625911fff3eb77fb86fc88dfb70c727afa7084c554f2c69b18819b47a | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-item-negative.orl` | absent | 91eda5953c62720e8ea7510a0750e3c9b1ba333bce86fe6b1b7eb1f8d3f0d616 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-item-order.orl` | absent | 82f66bed4334ceaf47022266149fcfc90061b14e03a1dd15f99cfc51e5cfb180 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-item-too-far.orl` | absent | 8582a3527dbaf062b51c3e98ee743e91e930d88fa87153378e3df8d7962bd261 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-item-zero.orl` | absent | 73128853afe3af337671431fd2491b55907f3e341dde5808f9e4f85e7af6fab2 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-item.orl` | absent | de31666d8d825bb46ae7d982f848ec5cddcc74dac39467f9fc5eac83058fddbd | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-joined.orl` | absent | 31dd70c9f26fa9ab1f93e366dab065b895f5642d6b31126d3b2950ee9e718a32 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-length-is-an-int.orl` | absent | 4cdee394df2025ebe503b3cea98bee0a435dce3f126b4d9dd5c494bbfeaca184 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-length.orl` | absent | 2767625cf5df562ef994cda871753827832abc2d4168fdb87dc6d5cdf0010b65 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-list-of-texts.orl` | absent | f508b5275f79a8780285cc52040b9b255a36f292df1e95c117d0cfebfb745d47 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-literal-item.orl` | absent | e3c145ba9f0df7e2b2e8bec4cb61b8666a4c8fb5fb355e9d35b0ebcae95ea6ae | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-literal-length.orl` | absent | 79c72b7c5699d7f1237cb97d5769124f945ab4beaa0b991ba18c2784af69aa38 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-literal-loop.orl` | absent | 85e7542cd2246311d233b40c98a334615a241ba2d53b6ec2b400c35f655e886e | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-loop-empty.orl` | absent | a6bea99912fe29245944710942929d95408a59d1e1afa8576cceda891eb3cbae | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-loop-name-visible.orl` | absent | dad471f3d35bffcc653330f862d217e639967277411eb5ecf0996e12652aefa1 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-loop-nested.orl` | absent | 423eace277040d75c04eb5c9f13479d1bc0bf73ff50548c90c472a7f540e996a | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-loop-order.orl` | absent | 0e0fd709ba639006348affdc8676c3762bdb33d16de93fe4516ec7a732bb8dea | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-loop-text-emptied.orl` | absent | e4363204db15ebcf783ae82e9b7eaf0cb1de3dbd972a7fb0355715a2f35cb4ad | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-loop-text-grows.orl` | absent | ab796ad5092fbbf5dbe93c2fc5968df5f153193d7412cf7ce865d16504b943fe | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-loop.orl` | absent | 7c30d235faa4af739815c188959834464f36ce8b3f77c91ce8395a7af37e317b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-nesting-17.orl` | absent | 57b3eb4f56344c5a2983c4a64a1c0324fc8fdbbaa8876d0ae4d604d86489b159 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-number.orl` | absent | 00c5465c455a8a387e16ddc5e32e6459d85d9adbd37412802d933027d89ed1f3 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-premise.orl` | absent | d227d8612d3fe3eb21c2a468672bb0404e4ec7d9e6c01e9469de242e272307f0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-printed-number.orl` | absent | 87202376dcf21a79d45f3280d8377d648462c4efee6863b100c753cf0f4080a0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-quote.orl` | absent | 3208e1288927a29d7a41718d23be2c4a217e7f257c56a9c2c6383de2c086d130 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-read-only.orl` | absent | 392e2229e5daaca09cd9ce8035ec3fefd41ac6ad3b00e33604ce89fbf4bd84b9 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-remove.orl` | absent | fb4cee80abf7dc2a2fee6ead619002f059f2f279f16e5908d6227c1e1704b364 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-rule-name.orl` | absent | 2cf4da6d542e89ff11f166c91675ee79c27ad792c5a27d602b52c7b47de20829 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-set-item-of-character.orl` | absent | cd9bc7761316e7d15cd6f6082b8bbe5f0c824b4809e074633706c88d113be660 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-set-item-order.orl` | absent | 6f2a1da8c7fe750e31fbc4fcb052f8d165dbb0d420a7f93acd15d8c98312c28c | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-set-item.orl` | absent | 04bf0c6057c5f00dd6ec7070cb4108b3060f03035ac17fa71f6e8aa5c728fb0b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-signs.orl` | absent | b7d471756705131612e7ca56aec1e00747e16691c491ff12d95d828ca50f5b2c | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-sum.orl` | absent | 1eb7bc880c08823c3284bb0d2b24cfe472bf5cd412390da47394aef7bc05a7bc | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/d-widths.orl` | absent | 20f56f97f1e2ed6634e5849a577151f9d8de0741035a5c2d9d3c292bd532d67d | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-call.orl` | absent | 6150ebbfd7cdb4bc09cc2ce0b6506ffa8cdc8747bb1a4e1f1982489ccc03aa50 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-cases.orl` | absent | b24d508c92f738103da8e2f07a587e4776d644ff666e47cce70ff16147b2c5b3 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-length-as-index.orl` | absent | 7069f19adeee697aae3a20d234dd6729c55239f05e23aa3ee62c111fc9ccc852 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-lengths-summed.orl` | absent | ce401e47f7aff7ed14edd32432a80175e4534c4246c3ff1dd1c195fc807c71d0 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-procedure-text.orl` | absent | 80028309524e86933c032ed726c16424cc2c924faa8f00da5efb986b7f327b7b | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-rows-and-characters.orl` | absent | ba207e0bc4a900077b0c1409680d422eb4920fb67a079782d2d0f8ea10ef3918 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-rule-refuses.orl` | absent | 24fefe23ef33d6eb4ec175b4c8c153b00d9140750263cd57f73380692e932cba | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-rule-text.orl` | absent | c5cca9db01853a7c21dc9c9770e022809a223271c5ac2ba3765c175c6922fd9a | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/e-set-item-of-row.orl` | absent | 8a8c8ed49646c86c29769180867e5a1fa0adf783e78b127224d094d947c7e98f | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/expected.json` | absent | 46eb60651754b1ea9e4e97134ca1af10b3ee461abb59d7e3314d4c7da4ad0c01 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/manifest.json` | absent | 08d1ddd4e0b8195acfd08abd8a59b0cf61ec20a14a02a5bb03db6ddb1d4d0423 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/t-in-the-rows.orl` | absent | 07dca5d289f7e770cdd957176836a2b9cf4c2d78134c060f87efef2b38c0f0fd | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/t-procedure-name.orl` | absent | e928cf9d23c69d2388288037ba423e8695731947e7cf3b6385891d4ce9a4b0e9 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/probes6/t-rule-rows.orl` | absent | 55234de0daf1e9e503bf91a38b238bc50b49b20c686c3b5ddf44f7e1c7229e20 | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/same6.py` | absent | 2b9d5281eeafe6d21ddb31a7532671320f05d4060005c88d7284f8f77d7a71ef | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |
| `orlog/twin/twin.py` | 225afdf75380d56cd85e43c62a1fbb1728a18d52f8e62a771122e018beeeaaca | 82ab9588811dbb70b89f46fd3cfaaebf97cb4e2d98c24e091403379e748833fe | RE-PIN 88755cec32d142659c87addbbf1d9256c6795642 |

## What ran on GitHub with the landing of `walk64`, `sightline` and `onewall` (2026-12-30)

No statement, proof, freeze list, gate or program changes. The commit 64ece824, the head of pull request #27, ran on
GitHub in run 52680722575 of `mathkernel-linux.yml` (push) and 52680730163 (pull request); all 52 jobs of each
succeeded, the 42 folder gates among them. The merge of the pull request, ac32ff9d, holds the same tree.

- `docs/engineering/MATHKERNEL-LINUX-CI.md`: a row for that run, which names the seven folders for which none was
  cited, and a paragraph with what else held;
- `BOUNDARIES.md`: rows B100 and B152 said that a check had not run on GitHub yet; rows B163 and B167 name the runs of
  the printed texts there;
- `README.md`: the printed texts ran on GitHub's runners too; the floating-point guard ran there in its version of
  2026-12-25, where the page named the version of 2026-12-04;
- `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md` and `kernel/notes/LIMITATIONS.md`: the lists of what
  GitHub's runners repeat.

READ in the jobs' logs on 2026-12-30. A run speaks only for its own commit. `BOUNDARIES.md` is a judge file, so the CI
judge's digest changes.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 806c7ad1625da41ba4515e9577a0405651a95e332e95d7b4e8bfd4271016e1d5 | ec60bfb30db6225719c86aede630acfd70d5958c5a9778a1ef72855b73846f99 |
| `README.md` | ae65a0db3b29d73b0a123905bc37620351032a170e376e522cd66d5fde90b4b5 | 8fce5628e6cf7bcedd4a3a56ef38200f7f51f8df61aff6269a1da4fd92d74df6 |
| `docs/GUARANTEES-LEDGER.md` | 3a16591f8488c633a53929eab11614336e00bbc114efa8df71428b2b171aed58 | 5c522dc606d23971c6f74c975d40bd648fcaf90a07c3459647a5d420ce79d4c7 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | ddcc6d98c45d80dea9e16ac4b73890f14795d10599bd8341f96bb99fb65d6e1d | c4cf25e90084b9aa5733a8ac9cf13c1fabad17df2d1c0e39363cb0a0e24541b3 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 002bdcbd43730099baa78fb69b085a19a70df134f01a31f9dfdc9abc66dc3a82 | 4460ddb3491115f55dcd75bc5ecf37a92a003076b0cf5636ff85c12fcda15f60 |
| `kernel/notes/LIMITATIONS.md` | ea505a4a261636a29ff4f0e337c99edd1b0292677aa76548933a3c5707d4f19b | 7c66021de755f94e7135193777143b9e8eaf176172bcbc42b023dbd3590e681a |

## Sentences that the tree had overtaken (2026-12-30)

No statement, proof, freeze list, gate or program changes. A reading of Skuldd's own documents against the tree found
sentences that were right when they were written and no longer are:

- `README.md` and `BOUNDARIES.md`: the lists of the pages in `docs/engineering/` lacked `RSQRT32CR.md`, `RAISE32.md`,
  `WALK64.md` and `SIGHTLINE.md`; the map's list also lacked `SF64.md`, `MULHI128.md` and `demo/sincos32c/`. Their
  claims have had their rows since they landed; three measured numbers of `RSQRT32CR.md` had none and now stand in row
  B157. The map now says that the note of 2026-12-24 on `crql.h` has no rows yet;
- `docs/engineering/MATHKERNEL-LINUX-CI.md`: the printed texts of `sf64c` and `mulhi128` are run there, which one
  sentence denied; the inventory's list of shared names holds `join_by` too; the title of its dated notes has the date
  of the last one;
- `docs/engineering/MULHI128.md` and `kernel/notes/LIMITATIONS.md`: a test of this tree uses the printed texts;
- `docs/GUARANTEES-LEDGER.md`: a row for the third tier, `reals2`, and what its statements are about; `sf64`, `sf64f`
  and `sf64c` among the statements that say something about signs, infinities and NaN;
- `docs/paper/SYSTEM-GUARANTEES.md`: the date of its last revision; the walker and the straight lines in its summaries;
- `README.md` and `AGENTS.md`: the summary of the kernel names 64-bit arithmetic and the straight lines, `AGENTS.md`
  also the 128-bit product and the walker.

`BOUNDARIES.md` is a judge file, so the CI judge's digest changes.

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | 56eb8d51cb070ad62dfda5eb4067dd3f8a011cfef2ae991f682aa7a9f3fff947 | 75ac5b8a6608ca874fccc32ae550f055e265ee5fe82d2e373a49ab1388b78071 |
| `BOUNDARIES.md` | ec60bfb30db6225719c86aede630acfd70d5958c5a9778a1ef72855b73846f99 | 83d0c2569cdc053fc2c63e69edc97495389ad4d4dfa3761a74bf4be99d679e71 |
| `README.md` | 8fce5628e6cf7bcedd4a3a56ef38200f7f51f8df61aff6269a1da4fd92d74df6 | a1aa40cfb4415d16cef4d62dcb9d27b4b35b71ca47436803b30c20ef6265f901 |
| `docs/GUARANTEES-LEDGER.md` | 5c522dc606d23971c6f74c975d40bd648fcaf90a07c3459647a5d420ce79d4c7 | 7cd3273e03b6ee22a795ec9709576337df78dd0fb01e79c06e2fb88a461c8f46 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | c4cf25e90084b9aa5733a8ac9cf13c1fabad17df2d1c0e39363cb0a0e24541b3 | 8e15f611d723e2afa3f09bc8246d0e35ac436f534ee35e6bf53a901117ac7f46 |
| `docs/engineering/MULHI128.md` | 850a6729bc81ea0847e87fe4f682de0c4e4e23eb0c18ba7732443ae656c359c4 | 56e31ae373d3960f7f45398ded86f78c351845c44ff7075e911fe120f725b236 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 4460ddb3491115f55dcd75bc5ecf37a92a003076b0cf5636ff85c12fcda15f60 | ec1a42c0ecd1cb8ce5b17f7f6eb48c9921296a0312f3f13d1ad39eb737b1998f |
| `kernel/notes/LIMITATIONS.md` | 7c66021de755f94e7135193777143b9e8eaf176172bcbc42b023dbd3590e681a | 8540d950243fc87dd2e7bce2bcaf8a9292395aca881e4d3f8d337a40f8cb2595 |

## Re-pin: `orlog/` follows Ørlǫg's commit 34edddc, the merge of its pull request #23 (2026-12-30)

`orlog/` is now pinned at Ørlǫg's commit 34edddcb33012f970b8b8c97951bdaa394870835 (tree
b7f80495e96b267e60d0338f7e94c78da8689f57), as the dated note in `PROVENANCE.md` says. The commit follows the
previous pin 88755ce by one merge, of the pull request #23, and `orlog/` is now its tree, byte for byte: five files
changed, none added, none removed, every file with mode 100644. All five are documents, in which lines that had gone
stale are corrected; no program, generator, runtime, law text or test changes. No test of Ørlǫg ran in this tree for
this commit.

Row B100 of `BOUNDARIES.md` says that the drift check held on this pin on the authors' host and has not run on GitHub
yet; `kernel/records/rayline7/README.md` says that the law of the ray line has not run again since. `BOUNDARIES.md` is a
judge file, so the CI judge's digest changes.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 83d0c2569cdc053fc2c63e69edc97495389ad4d4dfa3761a74bf4be99d679e71 | 3260a6210c1f0f537c1e5501f38b757d9f17ab00e476b62006b09493709a834d |
| `PROVENANCE.md` | 0066a6d804644cf127e8f81dcfd3998a5d0530ca1e9b920526a56cdb1899659a | d7f3faf4391f350af95496769fb9806a7df5202a9a2510d9bbdef6aaea14137b |
| `kernel/records/rayline7/README.md` | a835258b538d4ec38acac3b0253572498cb85e7d857b69c89b1db455ef140893 | f3f6d0316b73d5560c2cde0552185e4042b99f62bf331ae67d89fc2b186ec2bc |

## Drift classification (the re-pin of `orlog/` to 34edddc) (2026-12-30)

Under the reading of the section "Drift classification (SY-2)" above. Each file the re-pin of `orlog/` to 34edddc
changes is a RE-PIN row: before is the file here before the re-pin, after its blob at 34edddc. No other file of `orlog/`
differs from its pin.

| File | sha256 before | sha256 after | Class |
|---|---|---|---|
| `orlog/AGENTS.md` | 257da74622143efced80786c1f2a7dc8e1ec60bfe14e0fbede491230263bb438 | 1ae3294a2a54e96f137df788f67bd9a5ede1fe44427334098ea2cb2aea06d9d8 | RE-PIN 34edddcb33012f970b8b8c97951bdaa394870835 |
| `orlog/DOCTRINE.md` | 2fe30e5641abf78d60e04da480b7523f6b5794968db9994cbce3037a3347e2f7 | 8ce0f398b86fa9ceba323340e01fdaf7d4bd4f46232c2d487e00c9b16bed8381 | RE-PIN 34edddcb33012f970b8b8c97951bdaa394870835 |
| `orlog/README.md` | c74b4bd41b1f448546718cc946157f5632111209844af92aa540c439ece3b1d2 | 0092a70b3ca5c51b81780eb4f177fdbb4f24c44907629552e6122269d1a549fd | RE-PIN 34edddcb33012f970b8b8c97951bdaa394870835 |
| `orlog/rt_c/NOTES.md` | 0e4ca1880b73b03c25f5bd7832283961f5ae3c19fb5c3d8cc74ddb3d6a2cbe6e | 7c3b505deb4e85f439209656162eb396d1280d1e81b73ddff6d66c675aab7211 | RE-PIN 34edddcb33012f970b8b8c97951bdaa394870835 |
| `orlog/tests/compat/README.md` | b1a4e4dece0283fe5d620b87fc1a1948dfbb92bc969ed907c1f83b895033e9c7 | e8ee767730a1ab60c716f36572a22948de13356575cd23f3dfa820995446202c | RE-PIN 34edddcb33012f970b8b8c97951bdaa394870835 |

## Every 32-bit pattern, an exact dot product, and the side of an answer: `every32` and `side32` (2026-12-30)

Under the owner's ruling SV-25 (a). Adds two gated folders (tier flocq4).

- `EVERY32_Statement.v`, over the texts of `EV_Model.v`: nine functions, each written as steps on 32-bit whole numbers,
  and what each gives on every 32-bit pattern;
- `DOT32_Statement.v`, over `DOT_Model.v`: a dot product of up to 65,535 pairs is the exact sum rounded once, and the
  words that hold the sum depend neither on the order of the terms nor on a split;
- `dot32.h`, the C text that this model follows, with its bytes as they were, and `NOTE-dot32-2026-12-30.md`, which says
  what has changed since its opening was written; `print_dot.py`, with which the gate holds it to one sha256;
- `NOTE-EVERY32-2026-12-30.md`: how to read three places of the opening comment of `EVERY32_Statement.v`;
- `SIDE32_Statement.v`, over the texts of `SD_Model.v`: for the seven functions that round, a word that says whether the
  answer is the true value, lies below it or lies above it, and the two directed roundings that follow;
- the proofs, the identity checks, the gates' configurations, the freeze lists and fifteen and fourteen plants;
  `docs/engineering/EVERY32.md` and `docs/engineering/SIDE32.md`: what is proved, what it does not show, earlier work.

What ran, on one host: the folders' gates with `--recheck` held 611 of 611 and 651 of 651 (MEASURED). The statements are
about definitions in Coq. That exp, ln, sine and cosine are nearest at every input, and that the side of their answers
is right at every input, is measured, not proved. The closure of `every32` holds three libraries of Coq for which
`kernel/coq/EXPECTED-CI-LIBRARIES.txt` has no line yet.

| New file | sha256 |
|---|---|
| `docs/engineering/EVERY32.md` | 0e6c04ce7bc8916c3dced22f84bf3bbd482e69468f31ab1c7c90bf0a7bfcae49 |
| `docs/engineering/SIDE32.md` | 7edf40fb4205c13491a877e3acecf8a2439d20a749c0bd837e4df4c56155607d |
| `kernel/coq/every32/Closed.v` | 6f7b73e1a5fd6536bd63a0be2e8e3cc5ab2d4e70c2b11a4a2bcd85d9647a06e9 |
| `kernel/coq/every32/ClosedDot.v` | 8f8629ec25c74b162c61ca622128ac8bcf2cf00867090b4c14b0270bf77bdf01 |
| `kernel/coq/every32/Convert.v` | f5a636a873ddc685927ef5f24779d813bb9f794255545003d9ca80538f9a1c50 |
| `kernel/coq/every32/DOT32_Proof.v` | dd8c9a4e73046d84edbe376a8f1d768ea60a6eedf573176afe7c56aae342e3c2 |
| `kernel/coq/every32/DOT32_Statement.v` | 1ff67cf6c94cefb3e1825acf4214d0afcaa60dcf549007095f8659d629365c67 |
| `kernel/coq/every32/DOT_Model.v` | 1d3501e33c3cb4b231a366a185950cbbfa755b396822878bc0432043d69a35a8 |
| `kernel/coq/every32/Dot16.v` | 7f3f6181783581f50f777f58b74f587bb1b32be4e49069e904bbef9c9afa0023 |
| `kernel/coq/every32/DotEnd.v` | 6352ab2711cbb98d3a22434488ca64c785e4d3c26fefe544c2becb96dd87aec1 |
| `kernel/coq/every32/DotSum.v` | 3a8d50850d99fdae36f451b0b29461759f85f691155e9f077dbefd549809013f |
| `kernel/coq/every32/DotTerm.v` | a6fe51e7b7616c34dd8080217cc607bbc4709775119bca5ffd8d096cabfd90d3 |
| `kernel/coq/every32/EVERY32_Proof.v` | e83057b1d343d3ca9d8f1fca0c51a973ead19f5961590793c8aa5f4c5539941a |
| `kernel/coq/every32/EVERY32_Statement.v` | e63cd0152d167adaed649c6ff8e26db51f69fe018998148e3d6613aab97f6d26 |
| `kernel/coq/every32/EV_Model.v` | 534a26d55f2c4c36dde200ebb322aea1108f959dd0a1cbaca249c01223d6b10b |
| `kernel/coq/every32/FROZEN.txt` | 02a80d9dc6c9d4986af21540aa66068083873480d4b16a6d467f7cc87e23963f |
| `kernel/coq/every32/FROZEN4.txt` | b733ee0fb39d78dd334543cb49811b8ef468ce05cc774afa85f232d792c13bbc |
| `kernel/coq/every32/Identity.v` | bde1452dd624919c74475899c98a1b6c0f08a9203dad4382bcfbeb697b0594d1 |
| `kernel/coq/every32/NOTE-EVERY32-2026-12-30.md` | b7f9d8ef7e8f2dcd2bcf0e3c39554f298324604411c1756ca8d9df97aa4d2132 |
| `kernel/coq/every32/NOTE-dot32-2026-12-30.md` | 6cb918bdf260823198f2190eefa3f6f29a200589b89cbca81e2c95befe4e51c8 |
| `kernel/coq/every32/Number.v` | 403cb415e962909843d21374936e0fc457c2f92ce9c67063f1e4686770a8de15 |
| `kernel/coq/every32/Plain.v` | c4e0562d860614b02b68505434c0f489ed37ff26dd9d8da2a7f25fd17013c583 |
| `kernel/coq/every32/Raised.v` | c646d1c8319c66536be9b119f46317c01ba733d60f717ec264ac92bf474805e5 |
| `kernel/coq/every32/Same.v` | e8e8e963249c9a1a2013709f13f46dee66f660029608e213218a19a24fb24381 |
| `kernel/coq/every32/Three.v` | 0cd74ea8c4fa814a6d49cd60fd20e85a71331e971c276bc67d8de01886c620a4 |
| `kernel/coq/every32/Trunc.v` | 3b3617eacaf857b3f881664fc19a94b931ab0f22573584400ce81eb134b64c18 |
| `kernel/coq/every32/dot32.h` | f85e65bda8673a60eac1cb331cf39fe634a8144bf479b78bd3ee76bab81ecc5c |
| `kernel/coq/every32/gate.json` | 4dfebfe9af1026b11309072eac12cafc66a0886d86c2cbee1b3547cb0e702f91 |
| `kernel/coq/every32/plants/ClosedDot_other_statement.v` | 67520bd124242c2bf8a8e33e7a4ea446d6dce1c16b664121822a88ec6c65d2d5 |
| `kernel/coq/every32/plants/Closed_guard.v` | 159611bf163d8242dcfc47d0c33d47da7488c4799bd10ee62fb06ad31cb00d2b |
| `kernel/coq/every32/plants/Convert_no_step.v` | 4d2e62e9953bf2b2b527bf3f439415144131317289118cce42b0b070bb9e8e20 |
| `kernel/coq/every32/plants/DOT32_Proof_axiom_bad.v` | b06eba313cd3d67aa177e17a7879e14165d66ea19a15fd2f867a517fd8b617fd |
| `kernel/coq/every32/plants/DOT32_Statement_any_order_any_list.v` | 6b914a327b6c61297136aced8f9142902a2a37198d365903658d5b3ddb7e1d8e |
| `kernel/coq/every32/plants/DOT32_Statement_bad_is_infinity.v` | 218a703a6100ab5a5bd7d32bbc99bbd6ef0478b38d0c93cad5ccc1eb59ce8d56 |
| `kernel/coq/every32/plants/DOT32_Statement_more_terms.v` | 2314e5459045085756305b4bd4615127c3078d321cc97261470ae4af10d91110 |
| `kernel/coq/every32/plants/DOT_Model_carry_double.v` | 82239d88bef6a2b429e095b45986affef32d3336eea7025dd398baacffa71724 |
| `kernel/coq/every32/plants/DOT_Model_middle_twice.v` | 9111e2c367460efd0412e8cdce2386aa3512830c04c6723dcc2a757891be5390 |
| `kernel/coq/every32/plants/EVERY32_Statement_floor_up.v` | 9827cc4b28955ed713865feaa3ccb7457442ffb9a0f4367af33a5ec8580c5c9e |
| `kernel/coq/every32/plants/EVERY32_Statement_half_distance.v` | 9e6d02b6bb76c9a9cc2f84dffc0611268a6ff8e3757d148cfd6282a8c11929e4 |
| `kernel/coq/every32/plants/EVERY32_Statement_root_of_minus_zero.v` | 3da63ee2d5eae79df0ebb4625fc734ecb3c0e57a9b69e8fc57b5adf89b8e0592 |
| `kernel/coq/every32/plants/EV_Model_range_end.v` | 520ce6cbe6fd00131f1ce9eb45c20189d0f658e991633694432725dbd6e679cf |
| `kernel/coq/every32/plants/EV_Model_table_place.v` | d7d2380fd603b7f0464a77c464ec4f08e4930d6ad6cab58258dcb5a535e8e040 |
| `kernel/coq/every32/plants/Number_admitted_one.v` | ccef688ebd392484d6c9f8ab3dda87b1079bec50fc5ac0bfcd8e29c154c44645 |
| `kernel/coq/every32/plants/make_plants.py` | 364af8ced579f1e0bd3d5a59a0296ef2e431f8b892b1c57e709f4d59430b59bf |
| `kernel/coq/every32/print_dot.py` | bafec839494624b6bba11a0267b88b08b459d006055173404f0a65a55a390f9e |
| `kernel/coq/side32/Closed.v` | 2966a02cd5ca89dc5bea6d3e688c3f332f4420a0f340fc02ce1696796cf09a14 |
| `kernel/coq/side32/Exact.v` | fec63b54399f9fa3d324e90556c3c1975c224bf0d5eff806490590f1f18c3ea4 |
| `kernel/coq/side32/ExpSide.v` | 75e0305bdac5b72622f38356ff6b1114847d17382d1e3eb4d5250f3bab01803f |
| `kernel/coq/side32/ExpTight.v` | bdd5d443e486ec968c666865631ef5e2cb0d3016fc257ff485ca018f0175bc8d |
| `kernel/coq/side32/FROZEN.txt` | 8dc60e1aba346591adc0cb4e456628e0eef6246c6a50f7494462d5d2a44e637b |
| `kernel/coq/side32/FROZEN4.txt` | 83ec026aec0f4733b29e3936d632208ad1de00338a7f621f264740fcee5dc116 |
| `kernel/coq/side32/Identity.v` | 81a5466ed6c154c8fbe9b0a856c29d2fb76d449ef25a7719dfc441600b362b84 |
| `kernel/coq/side32/Near.v` | 5d1763e22014ce3c277d036d29f8bcc466f92c08c9dde0ebbda7a7cb79403887 |
| `kernel/coq/side32/Nowhere.v` | 7b543ec49342e155fc8bde4efaa7f9afa4c65006393e5079c72780b18ac90480 |
| `kernel/coq/side32/Pair.v` | 2f482c4fd004dd984d8285807eebb21a33fc05a9502346333a466c6498158946 |
| `kernel/coq/side32/Roots.v` | 28a75b6f23f24c584092234739e4446e59e891505392530472b9d7a4fb2264f2 |
| `kernel/coq/side32/SD_Model.v` | 4d4d1037261d67d95e49d0605cbcb2a9bfecb7333348a062d2eec01c4526c7d4 |
| `kernel/coq/side32/SIDE32_Proof.v` | 9f6c11de08de8c02b63f305147943a23fce9ee7519bc7c30c0c676e1ab803a8b |
| `kernel/coq/side32/SIDE32_Statement.v` | e3aa40e876b99fc7d379ec3e6f9bf249a3c0410c9a1cb63ec5b95412541d0b56 |
| `kernel/coq/side32/Waves.v` | a3818ccc5d3aef717091477a9856a41279c0cc403d51b810e1dddbff36a1986b |
| `kernel/coq/side32/gate.json` | 757911081fa4187c8e9848db1928023c67f581fdfe5c9a0a274e5dc4c6fcd9cd |
| `kernel/coq/side32/plants/Closed_guard.v` | 1434d957c9bd6257e858079fb0e3c106100946bb326faf0309740dee3f3e52d6 |
| `kernel/coq/side32/plants/Closed_other_statement.v` | 84801e212d2923de4d8f686bb74c5fbb8d9910a8f783f6c395c2ec04f9608092 |
| `kernel/coq/side32/plants/ExpSide_no_step.v` | b588d23ed47ca903a5c839775ded4582f4623b005b99ea71c5540c68bd95c35f |
| `kernel/coq/side32/plants/Nowhere_admitted_same.v` | 2d5660e8d5e533ca3cdff06da6de171ca7833e45a300a26e504f52f90de04829 |
| `kernel/coq/side32/plants/SD_Model_down_goes_up.v` | 606e482d6dfe7e53c6f1f7e26149e767081d73a01dbc704d81b5c0d180acc317 |
| `kernel/coq/side32/plants/SD_Model_half_lost.v` | 17feca0d59460f4c609e397d2da677b52b6c7813bd62127539edfd8cdb17f626 |
| `kernel/coq/side32/plants/SD_Model_last_of_exp.v` | 1eef98d0c62c7104be8b3435608cd604a829ceda8c2403728656399bc76a3fcd |
| `kernel/coq/side32/plants/SD_Model_low_part_sign.v` | 399cae77732949218b3a517f0d26f8a1372a05d33cbc0cd2d514dacff7a6f371 |
| `kernel/coq/side32/plants/SD_Model_small_side.v` | 66a2578dd26625eeadc4ec9d857907129d246a6b25920b33bf66a53117953c98 |
| `kernel/coq/side32/plants/SIDE32_Proof_axiom_all.v` | 15039b02b15442686138829c3c123423d56adb1549dd3187f2cb0c24625874a1 |
| `kernel/coq/side32/plants/SIDE32_Statement_below_is_above.v` | 030f3be0786aa68788f0d02eff64f43e9e59fb8c633395aeab23ca8f4bc095de |
| `kernel/coq/side32/plants/SIDE32_Statement_half_apart.v` | a88f757a5a3334032d0a3007baef9e3de68758b605f3d9e98b69f626ec7d72e6 |
| `kernel/coq/side32/plants/SIDE32_Statement_never_exact.v` | fae177cb16faece8f2594784a08f23ee3be9c6dff4bb2e0d133774a83f43b682 |
| `kernel/coq/side32/plants/SIDE32_Statement_root_at_zero.v` | 984150a452f4c46bdd7e9fa410764fd331fd5cd74e06c37d8c2770ba1bd8bd68 |
| `kernel/coq/side32/plants/make_plants.py` | 5e1ea50ae31b67ac1ae9b30d5c88893ceb42eab7b4c00dcf2b98d710a9504fd6 |

## A faster text for the turns kernel: the folder `kernel/coq/sincos32c_fast` (2026-12-30)

Under the owner's ruling SV-26 (a). Adds one gated folder (tier flocq4). No file of `kernel/coq/sincos32c` changes.

- `CRQF_Fast_Statement.v`, with the table `CRQF_Plan.v`: a copy in Coq, made by hand, of the C function `crqf_sincos`
  gives at every 32-bit pattern the two results of the kernel crq, bit for bit, and no guarded step leaves its range;
- `crqf.c` and its table `crqf_plan.inc`: a short check on 64-bit words answers most inputs, `crql.h` the rest;
  `crqf_plan_v.py` prints `CRQF_Plan.v` from the table, and `print_fast.py`, which the gate runs, holds both texts to
  one sha256 each;
- `CRQ_NDefs.v`, `CRQ_Check.v` and `CRQ_Narrow.v`: copies of three files of the long gate; new are an opening comment,
  which names the original and its sha256, and in the last one the name of this folder in one import;
- the proofs, the identity check, the gate's configuration, the freeze lists and eleven plants;
  `docs/engineering/SINCOS32C-FAST.md`: what is proved, what it does not show, and earlier work;
- `tools/ci/inventory.py`: two entries in its list of scripts that no `gate.json` names.

What ran, on one host: the folder's gate with `--recheck` held 138 of 138 (MEASURED). That the copy follows the C text
is read, not proved. That crq's results are the nearest numbers is the statement of `sincos32c`, not this one's.
`tools/ci/inventory.py` is a judge file.

| New file | sha256 |
|---|---|
| `docs/engineering/SINCOS32C-FAST.md` | e07dad66d2c54fbcbb941ab9edd5a55d2a5c9f3993a3677cfd7b5d5ff2299494 |
| `kernel/coq/sincos32c_fast/CRQF_ChkOk.v` | 8ccc530f7ed31586033afcd703f98310336180cc903981e827ddcad80badd3ed |
| `kernel/coq/sincos32c_fast/CRQF_Fast.v` | 16fe7ee7d0c8afb752715e0369cf6eacc1fad436c81644d9ef2fba06a5a52915 |
| `kernel/coq/sincos32c_fast/CRQF_Fast_Statement.v` | 94686229bfafbbcd7ee40aa18c517955879ba13dc899b00ff999c34afb2970d5 |
| `kernel/coq/sincos32c_fast/CRQF_HornerOk.v` | 27b9bc6c3517debd0077118d92e7ffe656653cf74578717f8b22ec94e1106a11 |
| `kernel/coq/sincos32c_fast/CRQF_MagOk.v` | a3bac4c153c5ac3496f3832965a8a12770325f8435aed83cf608f26b062fa79d |
| `kernel/coq/sincos32c_fast/CRQF_NsinOk.v` | 0780a7000d32507c7bfeef8082d8e615490f5d509a4e7d3552b495dfa2ad05ed |
| `kernel/coq/sincos32c_fast/CRQF_Plan.v` | 325a22cc33aea4645fe2f13839178941d607d492579a1103f7e7cca410b52368 |
| `kernel/coq/sincos32c_fast/CRQF_Split.v` | 0cdf39acb2e95dfc352678e5d69ea6270850f42f77c4fc5b5ef21b82f5e3e76a |
| `kernel/coq/sincos32c_fast/CRQF_Tables.v` | 25d0806d154eda146e97f29742d613b1aa826f33464e9f38bec6356d0ef6aa17 |
| `kernel/coq/sincos32c_fast/CRQF_Tier1.v` | a00749a08b9afb737b9c891627bf76714ab23b746065bb8e2b970f2994953a36 |
| `kernel/coq/sincos32c_fast/CRQF_Ties.v` | 37ba00d7b9c266d9deb581cdf40a30a0f720f67c88c842ab6f0c7025e08f942d |
| `kernel/coq/sincos32c_fast/CRQF_Words.v` | 74ef0b3767643e46a375de24c71a5f98fe7fbeab8711a7f79cce579999c1dc79 |
| `kernel/coq/sincos32c_fast/CRQ_Check.v` | 6de5d4b6bb64b91f5c3bd963324801965528e9f88f9498c44952d1f81c8f9835 |
| `kernel/coq/sincos32c_fast/CRQ_NDefs.v` | b55b5460c02b7c60ecf0ca14dddb2f3e0ebad7122f807c561fcb4f51c369e10f |
| `kernel/coq/sincos32c_fast/CRQ_Narrow.v` | e6f841940d95728a7ae3d199901f3de60d6cb567313fa16f1b674c4c53faf612 |
| `kernel/coq/sincos32c_fast/Closed.v` | 54be6b2750f576da3798d580b5b86b95ed8028e250a47281378f35bca2cfd797 |
| `kernel/coq/sincos32c_fast/FROZEN.txt` | fe718085ea3d8015f273932396eadab078d084a7fa6e06546079b5f0bfefe9b2 |
| `kernel/coq/sincos32c_fast/FROZEN4.txt` | 64759abcb85af45d6c9a5cfb220ad324e19e12845bae8c65d7b45176603a6465 |
| `kernel/coq/sincos32c_fast/Identity.v` | d8a757007cf60b6db5ab0a96951fc91ebe77e2d587785620d145019b1213c7f5 |
| `kernel/coq/sincos32c_fast/crqf.c` | bea2db756544a728295c73d95fdcd8854521176749261ec16fa0c7cf8e043679 |
| `kernel/coq/sincos32c_fast/crqf_plan.inc` | 9bd5d8b3dfbd3be65594e30854c9cad4734a1117a29cda6c7164a7ed5181d161 |
| `kernel/coq/sincos32c_fast/crqf_plan_v.py` | b16055da5400f21a527c9b255be8b656c39cd5b15c6ba3837e9522cdf4120ba6 |
| `kernel/coq/sincos32c_fast/gate.json` | be39df8274ec9ce5f0a56f36e702cb01a4d14453d7719b9d358646a19a3e2466 |
| `kernel/coq/sincos32c_fast/plants/CRQF_Fast_Statement_any_number.v` | 17d61e2b35433e9d4310fb160d2c764e97a1c1132e3f2082cf458513385a4f0c |
| `kernel/coq/sincos32c_fast/plants/CRQF_Fast_Statement_carry_lost.v` | f5a19308cd5c1160b9fa666f6fab3d93b254488196d1010c2b801271a07e5fa3 |
| `kernel/coq/sincos32c_fast/plants/CRQF_Fast_Statement_sign_of_cosine.v` | ba82809eadb295ede6b047aff00b5208fbcf81557b3d98d9aac859e42bbe10df |
| `kernel/coq/sincos32c_fast/plants/CRQF_Fast_Statement_swapped_pair.v` | 3fb8a8f0a3156652f1d7115c7c34f614b677ff5b54e4a2e8678cc55ac7ab71e3 |
| `kernel/coq/sincos32c_fast/plants/CRQF_Fast_Statement_tie_test_turned.v` | 1ff536c710f5533095b83be2e52a973421be5fe8843283e8e61f691010451d3f |
| `kernel/coq/sincos32c_fast/plants/CRQF_Fast_axiom_tier.v` | 58b15c7fe4882f409386e5048d3a4e3455416dccd3854b21021df03e3a79b980 |
| `kernel/coq/sincos32c_fast/plants/CRQF_Plan_allowance_less.v` | 119896a664f564e38dcbca343ce012ca9f6016e1ff8cccfc1c1df81fe5e2e64d |
| `kernel/coq/sincos32c_fast/plants/CRQF_Tier1_admitted_tier.v` | a31c6b2a8789b5ad7804d636edeb4391b589118a77677af3ebc85a6b108c3648 |
| `kernel/coq/sincos32c_fast/plants/CRQF_Ties_next_pattern.v` | 7cc71d5d9511c3e68ffa6166476042e1824a6202fe00a9ad83f25549a79c2dad |
| `kernel/coq/sincos32c_fast/plants/Closed_guard.v` | 59a312cdf08afe388b6e2345d893417967319edbd3cc569113145d1f4503db09 |
| `kernel/coq/sincos32c_fast/plants/Closed_other_statement.v` | fba931f5ea366b7c534b51466bbb97b33a52cdd88fc69cfea22a193262d89ef0 |
| `kernel/coq/sincos32c_fast/plants/make_plants.py` | ff9ec93f63e3973d4a6beae7c41cc3ae571b4baee2c193c4dc24fe0aa9c0e2a7 |
| `kernel/coq/sincos32c_fast/print_fast.py` | 7bae8cac767857f2656ae4708bc26a853e85bc2f8dabbf0d7e9868696418260b |

| File | sha256 before | sha256 after |
|---|---|---|
| `tools/ci/inventory.py` | fc2115a0a1fe19905f959234b7e0491a0e5fbb4f2e1df5b17b7c4d2c9a630be6 | fd6f0da4fd0c914f699bede740019bcafdbecfc71f9c8eeb0e6f572529f018d0 |

## The rows of the three new folders (2026-12-30)

Under the owner's rulings SV-25 (a) and SV-26 (a).

- `README.md`, `THEOREMS.md`, `BOUNDARIES.md` (ten new rows, B177 to B186), `docs/GUARANTEES-LEDGER.md`,
  `docs/paper/SYSTEM-GUARANTEES.md`, `kernel/notes/LIMITATIONS.md`, `AGENTS.md`: the folders `every32`, `side32` and
  `sincos32c_fast`, and their nearest earlier work; in `THEOREMS.md` six rows under Successors, for the six older
  statements to which `EVERY32` adds the special inputs and the whole path from pattern to pattern;
- `kernel/coq/ANCHORS.md`: three rows; `kernel/coq/PLANT-REASONS.tsv`: what the gate prints for each of the 40 planted
  copies, and why each is refused; `tools/ci/tests/`: the predictions for the inventory and for the log check on a tree
  with these folders;
- `docs/engineering/MATHKERNEL-LINUX-CI.md`: no CI run has judged the three folders yet;
- the four new statement files have no file of plain examples yet, and `kernel/records/examples/` says so.

`THEOREMS.md`, `BOUNDARIES.md`, `ANCHORS.md`, `PLANT-REASONS.tsv` and the files of `tools/ci/tests/` are judge files.

| New file | sha256 |
|---|---|
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-24.txt` | f3de6afaaf5cced7204d62ff613f949e0bb4427851a63dfc60631184d5070d97 |
| `tools/ci/tests/PREDICTIONS-inventory-45.txt` | 8cee37e03430f086b00e592c71a6152f3009094bcea279ab38a97bb7d3b6cb98 |

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | 75ac5b8a6608ca874fccc32ae550f055e265ee5fe82d2e373a49ab1388b78071 | 35ef2df2c56557c918f53a8627f6871869287854e9e2d70bdd7d6e1eb402a79d |
| `BOUNDARIES.md` | 3260a6210c1f0f537c1e5501f38b757d9f17ab00e476b62006b09493709a834d | 79a83cbf7911a6d85e8c73e10fd498b86260aba9270621734b2e14420cc222a3 |
| `README.md` | a1aa40cfb4415d16cef4d62dcb9d27b4b35b71ca47436803b30c20ef6265f901 | 590f745dfcc618c61fff31e95bff14fc25111c00908777e79051810c096d7b70 |
| `THEOREMS.md` | f21ff7318c536efb6182f2b6a4f7021b032c32bf4b0c7b1ef867f80ed029c954 | e02465b3665dad26b082724fdab59238829766941fa6dbec5e16a8f23a60124d |
| `docs/GUARANTEES-LEDGER.md` | 7cd3273e03b6ee22a795ec9709576337df78dd0fb01e79c06e2fb88a461c8f46 | 25b5d26448ac0bad60e22208f83097753def1a9b0aed5880a43de226e79b0b83 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 8e15f611d723e2afa3f09bc8246d0e35ac436f534ee35e6bf53a901117ac7f46 | c7c19d0fcf63af943eb41e86b9159a153558c75ecc2cdab94684282db3659868 |
| `docs/paper/SYSTEM-GUARANTEES.md` | ec1a42c0ecd1cb8ce5b17f7f6eb48c9921296a0312f3f13d1ad39eb737b1998f | 04060f5a1a5dfd3c5fcb20c616f5529d2e7560db1d3cb5cd50f87d5f680b06b8 |
| `kernel/coq/ANCHORS.md` | d9eba4023a0bd179019e611cd496880c642e463c6ee5fabf3568f9ad749ac055 | 1e67af93d0f823aa2380b40f67572e55a5e8e4ee6251ecbc19b4afa037538827 |
| `kernel/coq/PLANT-REASONS.tsv` | 99261047a89d21a16524fb4220e0a89eff7129cd1b5d43c4a2e246e012ea6b91 | 656aef66e4c14d4b4c04f7958f10083aa9764cf6ec723dd39dc9ddf858d0b211 |
| `kernel/notes/LIMITATIONS.md` | 8540d950243fc87dd2e7bce2bcaf8a9292395aca881e4d3f8d337a40f8cb2595 | e842dc143f7f48afe8c7748d58d20ee72de6725d8bdfc725f4399b79db4161eb |
| `kernel/records/examples/EXAMPLES.md` | b6d4f223ad77a14b26df31378ee65265855f5fd33bd7044d6373b1cc03470217 | 33c3e4470686a433eaf5e87d4c232a0191deecdf9e51cef3276538db93aa7d6d |
| `kernel/records/examples/SHA256.txt` | 72a3647eeb2e9182bda6a4f62690a5a66b29965b32eb174df41afbe915605b23 | 02793e09b73a835557a5c89720049554eccbb70462673a95704d13e47229f28d |
| `kernel/records/examples/plants.json` | bb7f3ba0c17a59be4a020454798f692105cae15fa9e14ba985bb5edcb59e55c5 | adf22b1d099b4d7d433560b6e7b98a5775d4ef6e06fecd9759363288ac794f16 |
| `tools/ci/tests/test_check_gate_log.py` | 19eefbe993041e97d88479491da2757fc0eb8a1ce4a9804b53a23d5b33ae5760 | 1ec95b28b95d33242bba331e469e52e8c894e14b8d146478687b144d14b0c952 |
| `tools/ci/tests/test_inventory.py` | 3ad16a50f0936072d1f2d289de59db2670557cb2b738419133a6fbeb772a5943 | 79cb7860c4b236c777ef23f9508176f9a5c0aaa551a501a2affe110747ebd72d |

## 2026-12-31: CI's list holds the three libraries of `every32`

Under the owner's ruling SV-28 (a), adopted by the owner's representation. This commit adds to
`kernel/coq/EXPECTED-CI-LIBRARIES.txt` the three libraries that the job Gate every32 of the first CI runs logged and
the list did not hold, `Coq.Lists.ListDec`, `Coq.Logic.FinFun` and `Coq.Sorting.Permutation`, each where sorted order
puts it, with a dated line in the file's head that names their source; the map's row B186 now says where the three
lines come from, and row B003 names it; and a dated note and the count stand in
`docs/engineering/MATHKERNEL-LINUX-CI.md`. No statement, proof, freeze list or script changes.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 79a83cbf7911a6d85e8c73e10fd498b86260aba9270621734b2e14420cc222a3 | b96e97181ad5812885e87ccbf0826bb911ec2b303e099025eb3c420f823d588d |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | c7c19d0fcf63af943eb41e86b9159a153558c75ecc2cdab94684282db3659868 | a16a05f9420d93bcd8b8d7f8a19640037e42087ce76c23b0cab5189859637dc7 |
| `kernel/coq/EXPECTED-CI-LIBRARIES.txt` | a8ff9d53cb4d25b2b86814fc450972b6a856581d76e51f62f0e555756884060a | 66e8af311a5be417babd760c783bc335ae7969a9c0b9fec8b863d76d3ef834bd |

## 2026-12-31: what ran on GitHub with `every32`, `side32` and `sincos32c_fast`

Under the owner's ruling SV-36 (a), adopted by the owner's representation. `BOUNDARIES.md` row B100 said that the
drift check on the present pin of `orlog/`, 34edddc, had not run on GitHub yet, and row B186 that no commit but one
had logged the three added libraries of Coq there. Both have since happened, in the runs of 68dcad8a;
`docs/engineering/MATHKERNEL-LINUX-CI.md` now cites them, and its table names a run for the three folders. No
statement, proof, freeze list or script changes. `BOUNDARIES.md` is a judge file.

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | b96e97181ad5812885e87ccbf0826bb911ec2b303e099025eb3c420f823d588d | 163d0f35d6d84e7dc715a540a5d863b560888c4bed86ab5200c5060ef8a7fa2b |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | a16a05f9420d93bcd8b8d7f8a19640037e42087ce76c23b0cab5189859637dc7 | b08f4e1baa64e3e90d6f60b9ef3a2d9269ecb081ff4ad1dbb89cbbd841829af5 |

## 2026-12-31: a line in the README's table of statement files

Under the owner's ruling SV-36 (a), adopted by the owner's representation. In the 45 rows of the table under "Proved"
the status of a statement and the words on what is proved of its results stand in one box; a line now stands between
them (`<hr>` in place of `<br>`, and the words in a `<span>`, so that GitHub leaves the same gap above and below it).
No word changes.

| File | sha256 before | sha256 after |
|---|---|---|
| `README.md` | 590f745dfcc618c61fff31e95bff14fc25111c00908777e79051810c096d7b70 | f957e2ef3b1f4b21065a2dee8ee2f8fcd088e87426a534213bcd0665dcfc44bb |

## The folder `xmul64` (2026-12-31)

Under the owner's ruling SV-36 (a), adopted by the owner's representation. The statement was final under SV-29 (a),
before its proof.

- `XMUL64_Statement.v`: the owner computed its sha256 before the proof was written; `XMUL64_Proof.v`, `Closed.v`,
  `Identity.v`: the proof, on no axiom, over the word contract of `walk64`, which does not change;
- the gate's configuration, the freeze lists and 22 planted copies;
- `docs/engineering/XMUL64.md`: what is proved, what it does not show, and earlier work.

What ran, on one host: the folder's gate with `--recheck` held 96 of 96 (MEASURED), with the small stack that GitHub's
runners have. That Ørlǫg's four texts do what the formulas do is read, not proved.

| New file | sha256 |
|---|---|
| `docs/engineering/XMUL64.md` | 44f517e1b8664963f8a3851ad8711c0f6408716d778ffbcb4ed8f1a294f8f281 |
| `kernel/coq/xmul64/Closed.v` | bc75d36c30dd133a32bc86385793cb61e6d058f840e07263b3fad0804985a6bc |
| `kernel/coq/xmul64/FROZEN.txt` | 15cfc9e52bd72333de8b2dfe716df7723cb7532ea9ed6c416d1a82d3bf414a6b |
| `kernel/coq/xmul64/FROZEN5.txt` | ffbd1298bb10eb863418bdaa8edac0790b280005bf7a308fafd038546377b7d4 |
| `kernel/coq/xmul64/Identity.v` | 5ef0560d2acf286b4210df565d2b44b4420fa025871945e03e902f25d9cf1b6c |
| `kernel/coq/xmul64/XMUL64_Proof.v` | 91b7880d7011e44ae387d7040bd90086ad74cd322cd9aaccb67820c47a3298af |
| `kernel/coq/xmul64/XMUL64_Statement.v` | 364459a686054c8e3796865f320c7db18c7bf76bfb2d968428b635773dbd3ffe |
| `kernel/coq/xmul64/gate.json` | 41e323efbd602402f29ac87450f9068e736ebc2a8f6171ad4c10bed0a9f57349 |
| `kernel/coq/xmul64/plants/Closed_guard.v` | 349917696cb7df0fdf23e7f082680a0ae00836c09184d9ede37485c508431946 |
| `kernel/coq/xmul64/plants/Closed_other_statement.v` | 6768a9fbea9d9edcee7b0ddae8b6359fd6e58a86cb80b0a3129375cf9ce8a7a9 |
| `kernel/coq/xmul64/plants/XMUL64_Proof_admitted_refused.v` | 2cd14ee72c441d6a4471f28b080e81cb5d19f6ce72fa1e01562738757c1aca2e |
| `kernel/coq/xmul64/plants/XMUL64_Proof_axiom_program.v` | 473127af6271d5c948602b0bdaf83ff37566d25709d3c7522d4a49c4bfaf016e |
| `kernel/coq/xmul64/plants/XMUL64_Proof_no_carry_lemma.v` | b001b085fb646e7b01edba8fb4d4bf7e4c5f706280a0c42899dddb5bd6f43e43 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_c_carry_lost.v` | 82869ea4bc01115295371bd2df4da9db1481ec26ea465555db0c6687e078ec9c |
| `kernel/coq/xmul64/plants/XMUL64_Statement_c_middle_bit_lost.v` | 0b2950dd9c8493e96c7b0912c7b7cad201f86b72fb2b050e0f9db2316bc55402 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_c_refuses_lowest.v` | 05cc147e4ad7849839eba766a19808ea0a1e3d864d339de090560e0974fe163a |
| `kernel/coq/xmul64/plants/XMUL64_Statement_carry_turned.v` | 64937d4e058f0c5bed90f48822ab577bfdc5abf66050c3f9e07f960fd620d885 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_factor_below_zero.v` | 8da0cf3c720a9a450be3c55410a81f175be270dce290d3b64721fa66242ad64e |
| `kernel/coq/xmul64/plants/XMUL64_Statement_half_is_one.v` | 4c5ecd677c762071b51cf1ddf683a78976dd1e44f06c717b87de91c96782a021 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_lower_border_refused.v` | 2162ef4691d6d8b865c9bc2775407cb321c9fa24b509d2a577804f4b285c2ec7 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_never_half_a_step.v` | f25ec9c7b5e1b2be1e5971e8ba2261e34b6db2b2537964a0f7484a02d05afc2b |
| `kernel/coq/xmul64/plants/XMUL64_Statement_python_sign.v` | 635d88ba30a2f426d80d51a3a1d87c14f8b99efe1cf58b359d1b1de893f1cff5 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_reference_not_reduced.v` | fb00fe7758399d592be120b81a1b2cf9c2b4150445428688a36d562da3c2f787 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_refused_not_cleared.v` | 9c8db462806ca226ed52ae3d2396574181f34c409849355048abc3c4614f82ee |
| `kernel/coq/xmul64/plants/XMUL64_Statement_rust_tie_to_odd.v` | 17e60caba83378f3031561eed9878ecd9394ee68835cd75144fdd944a04b9cc5 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_tie_either_side.v` | 5617eb9c4b87ec9e36d3e541c83edd68e49e74f86d859bd9a1efc34af798f4b0 |
| `kernel/coq/xmul64/plants/XMUL64_Statement_tie_goes_up.v` | 7833d918edfaf11fe63a1a2a6ce459196ba6c79f98dc9ac89dd1ad7e8c0f689d |
| `kernel/coq/xmul64/plants/XMUL64_Statement_two_to_63_fits.v` | 8038303964a6888dd939d1b5fe1f87fcd8ac9ea3eb1a18050ad72220f624ea7b |
| `kernel/coq/xmul64/plants/XMUL64_Statement_upper_border_accepted.v` | ead4404146fccf514de195c11c5ca086b3dc8473901be6596d391e489d37a7cc |
| `kernel/coq/xmul64/plants/XMUL64_Statement_wrong_half.v` | 3bace39ab2a336c7b3e3a20f4db60b14bd2740c554624f4d7057fc4fb41bebcc |
| `kernel/coq/xmul64/plants/make_plants.py` | e327335390c14079605a8df6dc9eae6a455da9194ef6567e821132e68da258e0 |

## The rows of `xmul64` (2026-12-31)

Under the owner's ruling SV-36 (a), adopted by the owner's representation.

- `README.md`, `THEOREMS.md`, `BOUNDARIES.md` (three new rows, B187 to B189), `docs/GUARANTEES-LEDGER.md`,
  `docs/paper/SYSTEM-GUARANTEES.md`, `kernel/notes/LIMITATIONS.md`, `AGENTS.md`: the folder and its nearest earlier
  work;
- `kernel/coq/ANCHORS.md`: one row; `kernel/coq/PLANT-REASONS.tsv`: what the gate prints for each of the 22 planted
  copies, and why each is refused; `tools/ci/tests/`: the predictions for the inventory and for the log check on a tree
  with this folder;
- `docs/engineering/MATHKERNEL-LINUX-CI.md`: no CI run has judged the folder yet;
- the new statement file has no file of plain examples yet, and `kernel/records/examples/` says so.

`THEOREMS.md`, `BOUNDARIES.md`, `ANCHORS.md`, `PLANT-REASONS.tsv` and the files of `tools/ci/tests/` are judge files.

| New file | sha256 |
|---|---|
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-25.txt` | 6dc1deaa53bd39836e17d59610b2f383b00066e6fdb268662c33320edc1e3071 |
| `tools/ci/tests/PREDICTIONS-inventory-46.txt` | 85f9075d916e86b8a3ad3721a84fd5fbce32f2cdac1def7fee164afaf077208d |

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | 35ef2df2c56557c918f53a8627f6871869287854e9e2d70bdd7d6e1eb402a79d | 2ec78cb26f760191714fcbc3e175755c97ad66fb679bbd3faa3f2700d5871eaf |
| `BOUNDARIES.md` | 163d0f35d6d84e7dc715a540a5d863b560888c4bed86ab5200c5060ef8a7fa2b | bef6a64a40414b6abcec0b7d14fc00bdb40121260854bd79d41afa87fac323b0 |
| `README.md` | f957e2ef3b1f4b21065a2dee8ee2f8fcd088e87426a534213bcd0665dcfc44bb | 05703e7922d066a1b92b45c1e731c97559598d92bb860536d0195a5e5f9ffd41 |
| `THEOREMS.md` | e02465b3665dad26b082724fdab59238829766941fa6dbec5e16a8f23a60124d | 35e5bb6997ff12f789ce26052c21b1da174e5d3938d6cb42c7e606bafc6f577e |
| `docs/GUARANTEES-LEDGER.md` | 25b5d26448ac0bad60e22208f83097753def1a9b0aed5880a43de226e79b0b83 | 14a19cfc7589eec3be0b731b8af1865c871c50ad53e5b882fcfe4dacb886275d |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | b08f4e1baa64e3e90d6f60b9ef3a2d9269ecb081ff4ad1dbb89cbbd841829af5 | a57faa8ac9d49b41dab7de655571892561cc86326b6247df66c7c7dc7b62beef |
| `docs/paper/SYSTEM-GUARANTEES.md` | 04060f5a1a5dfd3c5fcb20c616f5529d2e7560db1d3cb5cd50f87d5f680b06b8 | 611fe8cae2a954fb665f73696ef829d8c36f3815e281227df6072c37796e91a4 |
| `kernel/coq/ANCHORS.md` | 1e67af93d0f823aa2380b40f67572e55a5e8e4ee6251ecbc19b4afa037538827 | 8e20413db49057894f9743270e5830de22600cc32d00e9005455e7d0e63ed2a0 |
| `kernel/coq/PLANT-REASONS.tsv` | 656aef66e4c14d4b4c04f7958f10083aa9764cf6ec723dd39dc9ddf858d0b211 | 13e55b27ebd47e2c290a10ddd777a6e913a5c4ee16b2f16af35c186c6a33eb93 |
| `kernel/notes/LIMITATIONS.md` | e842dc143f7f48afe8c7748d58d20ee72de6725d8bdfc725f4399b79db4161eb | 9dea1f44fe019b827e0e1ecee471a4f3f75c9d1d1b2bd3d4f30e3c3100e41fca |
| `kernel/records/examples/EXAMPLES.md` | 33c3e4470686a433eaf5e87d4c232a0191deecdf9e51cef3276538db93aa7d6d | 34e003412c16dc0a5e661702463ee37634dfef15465aef4970a2f42aa454bebd |
| `kernel/records/examples/SHA256.txt` | 02793e09b73a835557a5c89720049554eccbb70462673a95704d13e47229f28d | 8a4e817361ff972b458bdc40eae850aa1bb60d215b97fbc85c9d674de469408e |
| `kernel/records/examples/plants.json` | adf22b1d099b4d7d433560b6e7b98a5775d4ef6e06fecd9759363288ac794f16 | 1a97bb8f67335db7ebdf2b8924c6c042adce92395fb0e493127b94e0c9373712 |
| `tools/ci/tests/test_check_gate_log.py` | 1ec95b28b95d33242bba331e469e52e8c894e14b8d146478687b144d14b0c952 | 64a9dec825bb6a35c8518094a5e3ac1ee57eb749a125ab63bc43943e137c0fdc |
| `tools/ci/tests/test_inventory.py` | 79cb7860c4b236c777ef23f9508176f9a5c0aaa551a501a2affe110747ebd72d | 36f1d7ee4371658cd0652a6155953581b3c950d1c24eddc7105d0592e0eeefdd |

## What ran on GitHub with `xmul64` (2026-12-31)

Under the owner's rulings SV-31 (a) and SV-36 (a), adopted by the owner's representation.
`docs/engineering/MATHKERNEL-LINUX-CI.md` said that no cited run had judged the folder `xmul64`. The two runs of
fbade95f have since judged it, and the page cites them. No statement, proof, freeze list or script changes.

| File | sha256 before | sha256 after |
|---|---|---|
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | a57faa8ac9d49b41dab7de655571892561cc86326b6247df66c7c7dc7b62beef | 1f5c53714274c63be4486d99e7b350c2e51f5fcd5b39d977c9a3fa5a1ae81b97 |

## The folder `basic32` (2026-12-31)

Under the owner's rulings SV-31 (a) and SV-36 (a), adopted by the owner's representation. The owner computed the
statement's sha256 before its proof was written; the equations of `BA_PAIR` had been proved before in scratch, for
real numbers without an upper limit, as its header says.

- `BASIC32_Statement.v`: the statement; `Ops.v`, `Cores.v`, `Arith.v`, `Bits.v`, `Rest.v`, `BASIC32_Proof.v`,
  `Closed.v`, `Identity.v`: the proof, on the four axioms, over `sf64`, `sf64f` and `every32`, which do not change;
- the gate's configuration, the freeze lists and 42 planted copies;
- `docs/engineering/BASIC32.md`: what is proved, what it does not show, and earlier work.

What ran, on one host: the folder's gate with `--recheck` held 699 of 699 (MEASURED), with the small stack that
GitHub's runners have. That a text or a processor does what the steps do is not said.

| New file | sha256 |
|---|---|
| `docs/engineering/BASIC32.md` | 23737e377c067e7828e8fca270b28927dedd4faf7f68887c55f3d4a2c181add1 |
| `kernel/coq/basic32/Arith.v` | 380971eec36b8fd8c6af7bc2f7df82296535940cb5683f8e1657726ae56d13ba |
| `kernel/coq/basic32/BASIC32_Proof.v` | c56836772c0278d614964a7c2e4f04da6d225a7364947ffc5eb7518b93bbacc9 |
| `kernel/coq/basic32/BASIC32_Statement.v` | ec54226d0ea40002f77fdf93c93aefac2aeed160c42a288ef0796bd12496473c |
| `kernel/coq/basic32/Bits.v` | 19ff83900e565ad127919ac5a46b97fb43273d07ce67bca293c53be89f77bb96 |
| `kernel/coq/basic32/Closed.v` | ebac53f913742b54208f23904c39887454b4762c695970bc90b324696ec08847 |
| `kernel/coq/basic32/Cores.v` | 48947198e0354771e158f0d009be19196057160b5a20ae3dccd0b5abdb97e38f |
| `kernel/coq/basic32/FROZEN.txt` | 78b7decf3640d72e2e2964259d8952c17aad5191b08e631f7e804684e4ee0018 |
| `kernel/coq/basic32/FROZEN4.txt` | c696606de58156a48ed1f80320643a2115109b51f5d211601c906a1412c92fbd |
| `kernel/coq/basic32/Identity.v` | 3be4e9b79e051d01b25c4d1f25d32b488b07d1c3592970ac27b71427d2c06d14 |
| `kernel/coq/basic32/Ops.v` | d18b4780dedd34100e2c5f4f1c41bc2bdf04201ab576a4e16e57ce3ef6b8120e |
| `kernel/coq/basic32/Rest.v` | 9da9a79705cb2d407bc3882867f8ea36230f560a3e705d93c11b854028d22a4c |
| `kernel/coq/basic32/gate.json` | 7147b354b78344f6bf35d0f7ce755d3c8d15e5c1d081ade2dd45255f7483fe91 |
| `kernel/coq/basic32/plants/Arith_axiom_divide.v` | a4f67556b40ba2e577f77791424a7f7d3a5ab6457c9f0e46d3c1ad6782d0efe8 |
| `kernel/coq/basic32/plants/BASIC32_Statement_compare_2_means_before.v` | 558dc7d43a76dd94c79e0a2af356deb60fc2e4234aa14c293d445370a0c0a032 |
| `kernel/coq/basic32/plants/BASIC32_Statement_compare_before_means_at_most.v` | 09752fdfbdb6f9045471e2eb28a2dded8cbf56b4a088649cb64c539614fd4548 |
| `kernel/coq/basic32/plants/BASIC32_Statement_compare_never_3.v` | b9faad36bb89e0e843b924828a3887a3343fe3048b302fee2e73336abc0543e3 |
| `kernel/coq/basic32/plants/BASIC32_Statement_compare_two_like_infinities_are_not_level.v` | 90d0c97044707a4e0a0560a06c775a881797f9e4622289b4b5aee142eabfc187 |
| `kernel/coq/basic32/plants/BASIC32_Statement_divide_a_number_by_infinity_is_always_0.v` | 7577a8c097d42a29fb1ab075bb3d11977874d5d091970de71d43650f7be4e8f1 |
| `kernel/coq/basic32/plants/BASIC32_Statement_divide_a_zero_by_a_zero_is_infinity.v` | 311a6725d213f3ea56c4eede341cbd4124a20184e93dd89532943959e3f1e8f6 |
| `kernel/coq/basic32/plants/BASIC32_Statement_divide_infinity_by_infinity_is_infinity.v` | 868b01188695133623758cbd2c4806fdbc6955de5d7e96ecae50ba352dddf1b4 |
| `kernel/coq/basic32/plants/BASIC32_Statement_divide_right_for_the_divisor_zero_too.v` | e952b9d4aa34ffe30006396d47fc97e5953f0e520cec985a9ac375dc24c2f477 |
| `kernel/coq/basic32/plants/BASIC32_Statement_minus_sign_of_a_zero_as_for_plus.v` | 619ad34a069dd7557fdd3d55cb21aaf616701837e065db037ac5aab510a49117 |
| `kernel/coq/basic32/plants/BASIC32_Statement_minus_sign_of_the_infinity_taken_away.v` | 290e99a23093186466066c385c2e50432b613898d4fdc95e6ca7e49ccbc4adce |
| `kernel/coq/basic32/plants/BASIC32_Statement_minus_two_infinities_the_other_way_round.v` | bc2374f1cdf8247655e99c4fa08a4d781fbd045d98af516d102ab5ed6cb2d578 |
| `kernel/coq/basic32/plants/BASIC32_Statement_plus_a_nan_gives_infinity.v` | 19430773ea9f34b00f771c2ed1fcd413ab86781c76f41602978234a1260bd027 |
| `kernel/coq/basic32/plants/BASIC32_Statement_plus_infinity_and_a_number_gives_the_number.v` | e34591d4bd407c4949586d9b64927d85fe8d8d4015f1eb797edd2c9cc8412fd1 |
| `kernel/coq/basic32/plants/BASIC32_Statement_plus_sign_of_a_zero_by_or.v` | 4cd6619b527bdb593d4ecef317f8dcfaf9257d08ae6e45617bde2e8a84e84bd5 |
| `kernel/coq/basic32/plants/BASIC32_Statement_plus_two_infinities_the_other_way_round.v` | 79c0834d05273eef1ffe136aa0d594e07cc3346013657e58613733fba80c1722 |
| `kernel/coq/basic32/plants/BASIC32_Statement_rest_divide_times_the_wrong_number.v` | b2bf0177b2ac8470d7dc88c3930dc3047c3074ab8d90e76b6f2e3dc7b9543a7b |
| `kernel/coq/basic32/plants/BASIC32_Statement_rest_plus_without_a_finite_answer.v` | a86deeafae184cb2a4a339effcc0121869a07ee8208993ac342748a09c4ed932 |
| `kernel/coq/basic32/plants/BASIC32_Statement_rest_the_border_at_2_103.v` | 4a733028e1437ba58fd3904cb961f386f56d4578963cf3bee55a22be7115b636 |
| `kernel/coq/basic32/plants/BASIC32_Statement_rest_times_without_a_border.v` | 91cc6b298e1fd5461b16ce8661c77f4fc4044dca980398adecf35bd4607987d4 |
| `kernel/coq/basic32/plants/BASIC32_Statement_root_minus_infinity_gives_infinity.v` | bbf5d3bf0a7c1dd08ea4f510f51d4c447a2eccfa6bf88ee546ebd4c3b8389316 |
| `kernel/coq/basic32/plants/BASIC32_Statement_root_right_below_zero_too.v` | 96aa921010b20f9ce2160c98d21ce6a79093d68a0418ebc048195da3e4fc0abf |
| `kernel/coq/basic32/plants/BASIC32_Statement_sign_the_constant_one_higher.v` | 911c1ac1009f606e76ba0a02d99dd28a8a25969bee21cf975398e2348cf9ad73 |
| `kernel/coq/basic32/plants/BASIC32_Statement_sign_the_constant_one_lower.v` | 906aeef1c0a3060d205b20621d3872de306a671ecfc500589ebf3c3d9457f296 |
| `kernel/coq/basic32/plants/BASIC32_Statement_sign_the_number_keeps_its_sign.v` | 8e93873bc56424eecbb96ed5666ad7cd6c368b221a2cb9b4f8cb3ac415fb8ef4 |
| `kernel/coq/basic32/plants/BASIC32_Statement_size_the_constant_one_higher.v` | de1b58753c977367cd3f98810c9f509c1de4e8013fe67efd83351d497cb479e6 |
| `kernel/coq/basic32/plants/BASIC32_Statement_size_the_constant_one_lower.v` | a0d184e93c806f2a6c4c59946a73b4f381e1427c154218561db374705fdc45d3 |
| `kernel/coq/basic32/plants/BASIC32_Statement_size_the_number_as_it_is.v` | 031739f03f34652bfd04778f8a6ce35d8adc26f5ca2fcd12ea0185bab85d8097 |
| `kernel/coq/basic32/plants/BASIC32_Statement_steps_minus_runs_the_steps_of_plus.v` | 90606eaf1ffed4a18011b961bd0d037d0929c872fce39997232c18eadee3c2f6 |
| `kernel/coq/basic32/plants/BASIC32_Statement_steps_the_size_runs_the_steps_of_the_sign.v` | e4488165890ac1b54690a9f7eeb5bdd002a2cef7f92380acba1489765efeb12e |
| `kernel/coq/basic32/plants/BASIC32_Statement_there_and_back_a_nan_too.v` | ae8ff7a3bba8b2bcd5b6d21f7af7d887c10338d5b8ee2c8167152d88963ad984 |
| `kernel/coq/basic32/plants/BASIC32_Statement_times_infinity_times_one_is_a_nan.v` | 8d66fab9a33283a59a4a1dfc2b6f4ae874efc5c47371df68cfd20edf202473de |
| `kernel/coq/basic32/plants/BASIC32_Statement_times_the_sign_turned.v` | 7b438badad62fb1440c10e4933e611ece41bf0c315a766dee74644232361b5c3 |
| `kernel/coq/basic32/plants/BASIC32_Statement_to_32_bits_infinity_gives_a_nan.v` | f41ba296b6d294bc73aa2ffae90431197e9119c5713ecbbfb42f40ad0840993e |
| `kernel/coq/basic32/plants/BASIC32_Statement_to_32_bits_the_sign_turned.v` | a889506a45a55a7981844170cfeb48b451d6da046ac3248260e6bb6915a7f05a |
| `kernel/coq/basic32/plants/BASIC32_Statement_to_64_bits_another_nan.v` | e668703240c88940462289189c91485b61583ac45107b1b2d476b0e0c85ff65a |
| `kernel/coq/basic32/plants/BASIC32_Statement_to_64_bits_infinity_one_lower.v` | dd25f8a78eec7631cd718dc3aaf19eb1a9af19f5f9fa20843e5cdd9a769ca683 |
| `kernel/coq/basic32/plants/BASIC32_Statement_to_64_bits_minus_infinity_one_higher.v` | 8a2fd1e0f7aa2e8910d701c9bfd3abe9c39ebe037ce0daac9510a74f4c1a21d9 |
| `kernel/coq/basic32/plants/BASIC32_Statement_widths_64_bits_fit_in_32.v` | 4076bb6bd9d5667e3a9834fb1830e924301a1bbcf5e7515512dc106f6a53c1c9 |
| `kernel/coq/basic32/plants/Bits_admitted_compare.v` | 7fe7681f1a0e852554395fda4c5be766e8eb176920402ddaed4265182bfe4e78 |
| `kernel/coq/basic32/plants/Closed_guard.v` | 6becf07b93d7e0c8bfb9daf592ff2bc7282a44c545413baefc93d713e0adec1c |
| `kernel/coq/basic32/plants/Closed_other_statement.v` | 71cb9dd7c5e87d03c89a03f0e87068f01b75f2288c73c8d4a9341a0be6ad3d1b |
| `kernel/coq/basic32/plants/make_plants.py` | 89340d0150c7e0e972f42cf76fb5473c3644396ba79bcd55af7031fc8ef33c2e |

## The rows of `basic32` (2026-12-31)

Under the owner's rulings SV-31 (a) and SV-36 (a), adopted by the owner's representation.

- `README.md`, `THEOREMS.md` (ten successor rows for statements of `sf64` among them), `BOUNDARIES.md` (three new rows,
  B190 to B192), `docs/GUARANTEES-LEDGER.md`, `docs/paper/SYSTEM-GUARANTEES.md`, `kernel/notes/LIMITATIONS.md`,
  `AGENTS.md`: the folder and its nearest earlier work;
- `kernel/coq/ANCHORS.md`: one row; `kernel/coq/PLANT-REASONS.tsv`: what the gate prints for each of the 42 planted
  copies, and why each is refused; `tools/ci/tests/`: the predictions for the inventory and for the log check on a tree
  with this folder;
- `docs/engineering/MATHKERNEL-LINUX-CI.md`: no CI run has judged the folder yet;
- the new statement file has no file of plain examples yet (the next section adds one), and `kernel/records/examples/`
  says so.

`THEOREMS.md`, `BOUNDARIES.md`, `ANCHORS.md`, `PLANT-REASONS.tsv` and the files of `tools/ci/tests/` are judge files.

| New file | sha256 |
|---|---|
| `tools/ci/tests/PREDICTIONS-check_gate_log-repo-26.txt` | f93a697f12da0cd8630423732f2364447dd92c772062e5972e2fcce1e56da39b |
| `tools/ci/tests/PREDICTIONS-inventory-47.txt` | a150e43c1ea7e81006f409d60df3bb7927cdc5c58ee16db45fd67b9f4ea239f8 |

| File | sha256 before | sha256 after |
|---|---|---|
| `AGENTS.md` | 2ec78cb26f760191714fcbc3e175755c97ad66fb679bbd3faa3f2700d5871eaf | 7ad69fb32fc2113b0172e9a73c56d2e4b0d1c41700f513c5e7f095d56adf2998 |
| `BOUNDARIES.md` | bef6a64a40414b6abcec0b7d14fc00bdb40121260854bd79d41afa87fac323b0 | 819a6d7f91a14af8d29d95d0d76f3b1945560cbbf97c85659fa9ab365888c9b7 |
| `README.md` | 05703e7922d066a1b92b45c1e731c97559598d92bb860536d0195a5e5f9ffd41 | f9554ca58feb6cb5847fe9c12500cccd59e10871a8c498c099853e0f898ab544 |
| `THEOREMS.md` | 35e5bb6997ff12f789ce26052c21b1da174e5d3938d6cb42c7e606bafc6f577e | 385cab0403ed678bd2162bc5160ab4f4e51360f0f25683208f9682a9dd3da1fd |
| `docs/GUARANTEES-LEDGER.md` | 14a19cfc7589eec3be0b731b8af1865c871c50ad53e5b882fcfe4dacb886275d | fe8c328a24566864ef12a0a5c33e82d668fa5851367cb5da58bbb1f90b6faef3 |
| `docs/engineering/MATHKERNEL-LINUX-CI.md` | 1f5c53714274c63be4486d99e7b350c2e51f5fcd5b39d977c9a3fa5a1ae81b97 | 414afe5b7dc1dfa1f936035f4fca2132f37abc3ac289610d1b7a3cd6bc9e7b37 |
| `docs/paper/SYSTEM-GUARANTEES.md` | 611fe8cae2a954fb665f73696ef829d8c36f3815e281227df6072c37796e91a4 | 20b1e034226b70a7da2a8b70d9c679bc24ef55db61a59821227fa4294905db6b |
| `kernel/coq/ANCHORS.md` | 8e20413db49057894f9743270e5830de22600cc32d00e9005455e7d0e63ed2a0 | 5ddad0653eb83d543973eb0151557721ba9b9d33f22122c6d7c4fc8817d117f6 |
| `kernel/coq/PLANT-REASONS.tsv` | 13e55b27ebd47e2c290a10ddd777a6e913a5c4ee16b2f16af35c186c6a33eb93 | 9fa631b4ae101915c0861ac9f7baedaa3c29d0d096ff874abac4604ac653bda9 |
| `kernel/notes/LIMITATIONS.md` | 9dea1f44fe019b827e0e1ecee471a4f3f75c9d1d1b2bd3d4f30e3c3100e41fca | 3a24ec701a8cf8957956b0b5e74c774309b6762012823ed11ccba1a36f1a7be0 |
| `kernel/records/examples/EXAMPLES.md` | 34e003412c16dc0a5e661702463ee37634dfef15465aef4970a2f42aa454bebd | 33f0ccb253d1a7171fa5e5e96e504b0b564ff045af9838e7cbc1e23f2d663ab5 |
| `kernel/records/examples/SHA256.txt` | 8a4e817361ff972b458bdc40eae850aa1bb60d215b97fbc85c9d674de469408e | 1be1cfc217deaf75508bfff030a00f738a6f1c5363c615a4c59a4cb689c93b3d |
| `kernel/records/examples/plants.json` | 1a97bb8f67335db7ebdf2b8924c6c042adce92395fb0e493127b94e0c9373712 | 6e8824b96eea55c0ff48a69930eb3909a62ff27c7807e52430d78c54c8edee5b |
| `tools/ci/tests/test_check_gate_log.py` | 64a9dec825bb6a35c8518094a5e3ac1ee57eb749a125ab63bc43943e137c0fdc | d0807a5732eeb4eb233348e601dff891e48782ba6851db22f1727fcef16d717b |
| `tools/ci/tests/test_inventory.py` | 36f1d7ee4371658cd0652a6155953581b3c950d1c24eddc7105d0592e0eeefdd | bb8456e54026480e22cd0dfeba60595bb82411c04473fd60015cd6de4fdbe3d7 |

## Plain examples for `BASIC32` and `XMUL64` (2026-12-31)

Under the owner's rulings SV-31 (a) and SV-36 (a), adopted by the owner's representation.

- `kernel/records/examples/Ex_BASIC32.v`, `Ex_XMUL64.v`: facts about numbers that are written out, derived from the
  statement alone, not from its proof; each line of the two statements is used by at least one fact;
- `plants.json`: 24 wrong statements, two wrong numbers and two runs that hide the functions; `EXAMPLES.md`: the words
  and the counts; `console-4.txt`: a whole run of the record's own check, on one host;
- `tools/ci/EXAMPLES.txt`: the two files, which CI compiles again; `THEOREMS.md`, `BOUNDARIES.md`: the counts.

`THEOREMS.md`, `BOUNDARIES.md` and `tools/ci/EXAMPLES.txt` are judge files.

| New file | sha256 |
|---|---|
| `kernel/records/examples/Ex_BASIC32.v` | 0b8cd215dd812ec2e9f15f9cbd0e72b41d847ab3da54d6dc1e15158b2b2311ab |
| `kernel/records/examples/Ex_XMUL64.v` | cfe59b286fd322ac14c1d120e5e4bd9df9920d95521a1f92024a139f54794f24 |
| `kernel/records/examples/console-4.txt` | 3202ea0ff103d839e75111c52c5f07fe7d16ff854a5be28cc512814d6cc8ccfd |

| File | sha256 before | sha256 after |
|---|---|---|
| `BOUNDARIES.md` | 819a6d7f91a14af8d29d95d0d76f3b1945560cbbf97c85659fa9ab365888c9b7 | 9959cc1ae0f2324df26a3daf5b7c1032cb86a3842e73a70ea50f4438d3e9e07c |
| `THEOREMS.md` | 385cab0403ed678bd2162bc5160ab4f4e51360f0f25683208f9682a9dd3da1fd | b63a322644e5e98e7a1ada2f31091ca9e497c9285f033e590b2b309bcfee33ed |
| `kernel/records/examples/EXAMPLES.md` | 33f0ccb253d1a7171fa5e5e96e504b0b564ff045af9838e7cbc1e23f2d663ab5 | 84f47c98f519ea6685bf325f9a107112c5c5ca52865aec03562c2e26cc3be69d |
| `kernel/records/examples/SHA256.txt` | 1be1cfc217deaf75508bfff030a00f738a6f1c5363c615a4c59a4cb689c93b3d | ccdf217af1f287da724e4749225fb67abcc42bc0e442a0e645844d3afdc6a2bb |
| `kernel/records/examples/plants.json` | 6e8824b96eea55c0ff48a69930eb3909a62ff27c7807e52430d78c54c8edee5b | 77deda8dd590dec8fc49f306d7dcafebb438451cf146a91a0bc5d608f632834c |
| `tools/ci/EXAMPLES.txt` | 2818b44076f4560e1e90e1b88b79abe469814e4dd4ecc34ac1af247490b1a5a9 | bd33f8d656e6ddf8b0ae31ec566997f0162d5e841836d6cde4c1cbdf29038382 |

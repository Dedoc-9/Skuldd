<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# AGENTS.md: Skuldd

A brief for a coding agent working in this tree. Read it first, then the brief of the part you will touch:
`orlog/AGENTS.md` and `verdandi/AGENTS.md` govern inside their folders and are not repeated here.

## What this is

One repository holding three subsystems that were built apart and are meant to strengthen each other:
- `kernel/`: MathKernel, binary32 mathematical functions computed with binary64 operations (`sincos32c`'s with integer
  arithmetic), a Coq model of two Direct3D square-root kernels on 32-bit words, models of 64-bit floating-point
  arithmetic in 32-bit whole numbers and of the high half of a 128-bit product, with program texts that Coq printed,
  models of nine functions, of the basic operations and of an exact dot product from 32-bit patterns to 32-bit patterns,
  a walker that divides only when it is set up, the product of two of Ørlǫg's fixed-point numbers, and statements about
  finite structures and integers (the ray line over F_7, cubic classes modulo primes, sums of two cubes modulo 7), and
  about straight lines between boxes in the plane. Their statements are checked in Coq 8.20.1 (`kernel/coq`) in three
  tiers: flocq4, with Flocq 4.2.1 and exactly four axioms of Coq's standard library (`FROZEN4.txt`,
  `kernel/coq/gate/gate4.py`), reals2, with exactly two of these four (the same kind of list and the same gate), and
  noaxiom, with no axiom (`FROZEN5.txt`, `kernel/coq/gate/gate5.py`). A statement file's header says whether it was
  written before its proof, where it says anything; this tree does not show the order. With them are the gates, plants
  and canaries that test them (`kernel/coq/gate`, `kernel/hardening`). `kernel/evidence/` is withheld with the law
  draft; the exhaustive sweeps of kernel functions in this tree are Verðandi's records for sqrt32, rsqrt32 and exp32
  (narrow was swept at five binary64 values per finite binary32 number, except the values of magnitude at or above the
  largest binary32 number), under `verdandi/mathkernel/F32/orl/`, and the records of the floor32 and ceil32 sweeps under
  `kernel/records/`, which `kernel/records/INDEX.md` lists.
- `orlog/`: Ørlǫg, a prose language: a program is a numbered legal text. On its corpus programs a reference
  interpreter and Python, C99 and Rust backends are held to byte-identical output.
- `verdandi/`: Verðandi, the deterministic studio and renderer over a frozen oracle.

The direction of use is one way: Verðandi and Ørlǫg may use the kernel; the kernel's proofs and gates use neither.
Ørlǫg is optional but for two things. The corpus mode of the emitters (`kernel/coq/orl/emit.py` and `emit2.py`, and
the five emitters in `verdandi/mathkernel/F32/orl/`) runs Ørlǫg's arbiter (`orl.py`), which it looks for in a folder
`O/` beside the emitter: copy `orlog/` there. And the ray line's recorded law,
`kernel/records/rayline7/law/rayline7.orl`, is an Ørlǫg program. Nothing else in `kernel/` or `verdandi/` needs it.

## Rules that hold everywhere

- **No claim beyond what is proven.** A section of a document headed as proof states only what a kernel-checked
  theorem states, and names the theorem and its file. Measured, argued and reported results go in separate evidence
  sections, each with its grade (MEASURED, READ, ARGUED, REPORTED, NOT_MEASURED) and what it does not show. Long
  evidence goes in a collapsed `<details>` section, with a blank line after `</summary>`.
- **Every claim of a result has its boundary row.** A sentence of the documents that `BOUNDARIES.md` lists under
  "What it covers" that states a proved or measured result has a row there (ruling BM-2 (a)), graded GATED, MEASURED,
  ARGUED, DECLARED or NOT_MEASURED.
  `tools/ci/check_boundaries.py` holds every statement of `THEOREMS.md`'s proved table to a row, and a review before
  each push holds every other sentence to its row. A row changes only in a push that carries the evidence for the
  change.
- **Frozen files are never edited.** A file named in a freeze list (`kernel/coq/<folder>/FROZEN4.txt`, or
  `FROZEN5.txt` in the noaxiom tier) or a statement file keeps its bytes. A correction is a new file or a dated note
  beside the old one.
- **Records are never overwritten.** A rerun gets a new run name and new files; consoles stay byte for byte (see
  `.gitattributes`: the files its lines name are stored without line-ending conversion; any other text file is stored
  with LF).
- **Every check is seen to fail.** A new row, gate or harness comes with a plant or canary that makes it fail, run
  before its result is believed. A plant that changes nothing is an equivalent mutant and is said to be one. A new or
  changed planted copy in a proof folder, or another version of Coq, changes what the folder's gate prints: read the new
  printed end against the copy, then write it and the reason, in plain words, into the copy's line of
  `kernel/coq/PLANT-REASONS.tsv`, since row 16 of `tools/ci/check_gate_log.py` fails the folder's gate job until they
  agree; a refusal alone shows little (of the 359 copies of the first 33 folders, 246 change what is claimed, 20 of
  these make a claim that is still true, and for 83 of the 359 the printed end does not show the change).
- **A successor is a new statement.** A statement that adds to, narrows or replaces a proved one takes a statement
  name no other statement file defines, and lands with its row in `THEOREMS.md`'s Successors table. `THEOREMS.md`, its
  rows and its prose alike, holds no character outside printable ASCII but the four the inventory allows there (U+00B1,
  U+00F0, U+03C0 and U+2026: `OUTSIDE_ASCII_ALLOWED` in `tools/ci/inventory.py`); a new one needs that judge file
  changed first, with the review that change asks for. Text that credits the old name with more than its definition gets
  a dated note naming the successor. The inventory's row
  "statement files: each name defined in one of them" (`tools/ci/inventory.py`) enforces the name rule: no name is
  defined in two statement files, apart from the names of its lists `SHARED_NAMES` (the same sentence in both files) and
  `OWN_NAMES` (two things under one name, with the reason); the row reads every sentence
  of a statement file: a command on its list of commands that define no name, or a defining command on its lists,
  whose every name it reads; it fails on any other command, defining or not (its header lists both lists and examples
  of each), and on a character outside printable ASCII (tab, line feed, carriage return and form feed allowed) outside
  comments and strings.
  It compares names as written (a notation by its string)
  and reads the statement files it finds: each top-level `<NAME>_Statement.v` of a gated folder and each file holding
  a statement an `Identity.v` names, so a statement file is named so or named by its folder's `Identity.v`.
- **The CI judge is anchored.** `tools/ci/judge_digest.py` hashes the files that decide what CI says, the boundary map
  `BOUNDARIES.md` and each `kernel/coq/<folder>/FROZEN.txt` (its header lists them; ruling S282-3 (b) added the last
  two) with the inventory's digest; three workflows (`integrity.yml`, `mathkernel-linux.yml` and, started by hand,
  `longgate-sincos32c.yml`; the fourth, `drift.yml`, is a report and does not read it) fail unless that digest equals
  the repository Actions variable `MK_ANCHOR_CI`. A change to a judge file is proposed with the digest the judge
  prints; only the owner, after review, sets the variable. Nothing in the tree sets it. Each run takes the judge's
  code and the workflows from the commit it judges, so a change that also edits them could print any digest: the
  review of the diff is the barrier there.
- **Determinism is specified, not assumed.** Floating point is allowed where its behaviour is specified: binary64,
  round to nearest even, no contraction (`-ffp-contract=off`), no fast-math, never x87; conversions to and from binary32
  on integer bits (the sweep programs on record use C's casts).
- **Standard library only**, but for the characterization tools that `THIRD-PARTY.md` names. Python is run as
  `python -B` with `PYTHONHASHSEED=0` and `PYTHONUTF8=1`; C is C99; Rust is std-only. Adding a dependency, downloading
  or installing anything needs the owner's word.
- **Containers run with `--rm --network none`**, inputs mounted read-only, one container at a time.
- **Nothing personal, nothing branded.** No local path, account name, host name or hardware name enters a file you
  write; no game-engine brand in public-facing text (say "future engine integration"). Scan before proposing a
  change.

## The kernel's checks

The Linux CI (`.github/workflows/`, described in `docs/engineering/MATHKERNEL-LINUX-CI.md`) runs the folder gates in a
second image, built from `ci/mathkernel/Dockerfile`, and the feature rows both there and on the runner itself. Its base
image is pinned by digest and its top opam packages by version; its apt packages and both opam repositories are read at
each build, and CI compares the toolchain each build holds with `ci/mathkernel/EXPECTED-TOOLCHAIN.txt`. CI also runs
feature row 4 (`kernel/hardening/features/feature_row4.py`, row 3's arguments and refusals and fifteen more: among them
every `Module` command but a plain one; the commands that read a source file by name or name a file for plugins, change
the load path or the working folder, load or write a saved state, write files, or load a plugin by name, by their words;
every `From` but `From <name> Require` (`Require` stays allowed: it loads compiled libraries, which the gate-log check
compares one by one, and the plugins they declare, which are the image's); and any character outside printable ASCII
(tab, line feed, carriage return and form feed allowed) anywhere in a file). CI's runs are graded apart from those on
the authors' host, whose Coq runs were made in the image described next.

The harness and the folder gates run in a container image with Coq 8.20.1 and Flocq 4.2.1 (its recipe is not in this
tree; `kernel/records/dxsqrt32/TOOLCHAIN.txt` gives the name and the id of the image of `dxsqrt32`'s runs, and the
harness consoles print the sha256 of the coqc and coqchk they ran), with `kernel/coq` mounted read-only, except for the
folder gate, which writes `<folder>/out4/` (or `out5/`) and `libcache/` inside the tree it judges and so needs it
mounted writable; the feature rows need Python alone. `coqc` is called without `-q`, so run them where the user has no
Coq start file (`coqrc`): an axiom, a notation or a flag in such a file takes part in every compile. The commands:
- the feature row: `python3 -B kernel/hardening/features/feature_row3.py <coq-root> --list <coq-root>/<folder>/FROZEN4.txt`
  or, for a folder of the noaxiom tier, `FROZEN5.txt`
  (refuses recursive definitions, checking-flag changes and most of the Coq features behind the upstream critical-bugs
  list that the tier does not use; earlier versions are kept beside it with their runs). Read its count: `HELD: 0
  file(s)` is no pass; version 3 says it for an empty list and for one whose lines it cannot read, and with `--list`
  forgotten it scans the list itself. `feature_row4.py` takes the same arguments and fails on all three;
- the minimal harness, for a flocq4 folder that has a `Closed.v` (`ieee64`, `sincos32i`, `sincos32z`, `floor32`,
  `ceil32`, `rti32`, `order32`, `bits32`, `fclink`, `sincos32c` and `sincos32j` have one; version 1, `harness.py`, held
  on `sincos32i` and `sincos32z`, version 2, below, on `sincos32z`; the tree records no run on the others). A flocq4
  folder without a `Closed.v` fails its row 4, and every folder of the noaxiom tier its row 3, which takes that tier's
  empty axioms file for a missing one. For both use the folder's gate, the next point. The harness's command:
  `python3 -B kernel/hardening/harness/harness2.py --src <coq-root> --list <folder>/FROZEN4.txt --anchor <the owner's
  sha256 of that list> --statement <folder>.<Module>.<NAME> --theorem <folder>.<Module>.<name> --axioms
  gate/expected-pa-flocq4.txt`: eight rows, among them a fresh root, compilation in import order, the harness's own
  check file and one recursive coqchk with its summary read strictly. With `--build DIR`, give the absolute path of an
  empty folder: `DIR/root` is deleted at the start, without a word, and a relative path fails honest sources. A listed
  source that is missing ends the run with a traceback and no verdict line;
- the folder gate: `kernel/coq/gate/gate4.py` (it writes only `<folder>/out4/` and `libcache/`); in the noaxiom tier,
  `kernel/coq/gate/gate5.py`, whose Print Assumptions row accepts only "Closed under the global context" (it writes
  only `<folder>/out5/` and `libcache/`). `gate4.py` starts on a folder of the noaxiom tier too and reads an empty
  Print Assumptions output as "no axiom": its HELD there means nothing. Both keep the outcome of each library check in
  `libcache/`: one that was cut off stays there as failed and fails every later run, until a run with `--recheck`.
  Give `gate/freeze4.py` and `gate/freeze5.py`, which write the freeze lists, the folder's bare name: with
  `./<folder>` they stop at a list that is there; with `--replace`, or where there is none, they write a list of other
  paths, which the gate refuses, and still print an anchor and end with exit 0.
The owner computes every statement file's sha256, a new one's before its proof begins, and every freeze list's, each
from the file; a check is given the owner's value, never one read from the tree.

## Inside Skuldd: commands written for a repository of their own

Git's top level here is this folder, one above `orlog/` and `verdandi/`, and this history starts at the import: the
histories of Ørlǫg and Verðandi stay in their own repositories (`PROVENANCE.md` names them and the commits
imported). Three rules of git decide what a command sees here:
- `REV:path` is read from the root of the revision's tree. From this folder write `HEAD:orlog/src/...`; from
  `orlog/` or `verdandi/`, `HEAD:./src/...` reads the folder you stand in.
- `HEAD^{tree}` is the whole tree. One part's tree is `git rev-parse HEAD:orlog`, `HEAD:verdandi` or `HEAD:kernel`.
- `status`, `ls-tree` and `archive` take their paths from the working folder, and `git worktree add` checks out the
  whole tree.

Every mode that reads Ørlǫg's or Verðandi's history runs in that repository's own checkout: `tests/corpus_seals.py`
with a revision, `tests/compat.py history` and `freeze`, the reproducers pinned to a commit, `tools/rung.py`, and
looking up a commit that a record names. The tables below say what each command found on the import does here and
what to do instead. Each was run on the import (2026-11-17) unless its line says read; "stops" means a traceback or
exit 128.

In `orlog/`:

| Command | Here | Instead |
|---|---|---|
| `tests/corpus_seals.py REV` | stops: with an Ørlǫg revision at once, since this history does not hold it; with a Skuldd revision after printing "13 of 13", at its `git show HEAD:src/orlog/canon.py` | Ørlǫg's own checkout |
| `tests/compat.py history REV` | with an Ørlǫg revision it stops before computing anything, since this history does not hold it; with a Skuldd revision it computes, over this history's copies only (run on 2026-12-24) | Ørlǫg's own checkout |
| `tests/compat.py freeze` (the owner's act) | read, not run: it would stop at its first corpus file, and could see only the imported versions | Ørlǫg's own checkout |
| the reproducers pinned to commit 2e9805a: `research/law-sufficiency/run_all.py`, `run_all_1.py`, and six generators and `run_format.py` in `research/rust-core/` | refuse unless HEAD is that commit, which this history does not hold (one run, eight read) | Ørlǫg's own checkout at 2e9805a |
| `research/reporting-pass/reproducers/run_all.py` | names a Skuldd commit as Ørlǫg's tree, and its dirty flag reads the whole tree | Ørlǫg's own checkout |
| `research/stepwalk/compare.py` | prints Skuldd's commit as both the Ørlǫg and the Verðandi HEAD | the commits imported are in `PROVENANCE.md` |
| `research/run-1/twin-r7/ar_compute.py` and the other commands written relative to the working folder | run only from `orlog/` | change to `orlog/` first |
| the commits that evidence headers, `AGENTS.md` and `README.md` name, and the gate record in commit 9de2792's message | not in this history | Ørlǫg's own repository |
| `docs/engineering/release/PR-VERIFICATION-DISCIPLINE.md`'s `HEAD^{tree}` (its item 1) and `git rev-parse <commit>:<path>` (its item 5) | the first is the whole tree; the second fails for a path given from Ørlǫg's root | `git rev-parse HEAD:orlog`; for a file, `<commit>:orlog/<path>` |

In `verdandi/`:

| Command | Here | Instead |
|---|---|---|
| `tools/rung.py classify`, `plants` and `selftest` | Skuldd's copy refuses with one line unless the folder it is given is Verðandi's root at git's top level (`CHANGES-AFTER-IMPORT.md`). Without that guard, `plants` printed PLANTS HELD over no rows, `classify` from this folder graded against a one-file trusted base and from `verdandi/` stopped, and `selftest` read 20 of 21 | Verðandi's own checkout, as `verdandi/AGENTS.md` says |
| the brief's `git show origin/main:tools/rung.py` (in `AGENTS.md`, `docs/ROADMAP.md` and `art/director/inverse/0254-spec.md`) | stops, from either folder | Verðandi's own checkout: the classifier is the copy Verðandi's pushed tree holds |
| the landing check in `AGENTS.md` (the commit's Gated-Tree against `HEAD^{tree}`) | compares with the whole tree | the tree Verðandi's gate reads is `git rev-parse HEAD:verdandi`. Never run the check's recovery step, `git reset --hard origin/main`, here: it would move all three parts (read, not run) |
| `mathkernel/F32/RUN.md`'s `git status --porcelain mathkernel/F32` | from this folder it names no file, so it cannot fail (run on a model of this layout) | run it from `verdandi/` |
| `mathkernel/F32/RUN.md`'s `git archive` and `p1-oracle/evidence/README.md`'s `git show HEAD:...` | stop from this folder; the second also from `verdandi/` | from `verdandi/`; there, write `HEAD:./PATH` |
| the commits that records name, among them 29352e51, 7dee210 and e759213 | not in this history | Verðandi's own repository |
| the record paths of `shell/win32.rs` and the defaults of `verify/seal_walk.py` and `verify/seal_sessionwalk.py` | relative to the working folder (read) | run from `verdandi/` |

In `kernel/` and this folder:

| Command | Here | Instead |
|---|---|---|
| `kernel/hardening/features/run_row2.sh` and `run_row3.sh` | written for the workspace in which their records, `runs2/row2-console.txt` and `runs3/row3-console.txt`, were made; here every input is missing and they do not refuse (`run_row2.sh` prints "same verdict: 0; different: 0") | do not run them here; the feature row is run as "The kernel's checks" says |
| `kernel/hardening/plants/gen_refute.py` and `gen_refute2.py` | stop: they read the workspace's `mkf-ext/` | none in this tree |
| `kernel/hardening/examples/build_examples.sh` | read, not run: it copies `Examples2.v`, which the import names `Examples.v` | `tools/ci/check_examples.py`, which compiles `Examples.v` again |
| `kernel/records/examples/check_examples.py` (run on 2026-12-25) | needs an image with Coq 8.20.1, Flocq 4.2.1 and Python 3; whole runs took 9 to 20 minutes in the authors' own image (REPORTED: no file here gives the time); in the one that the next column builds it has not been run yet | `docker build -f ci/mathkernel/Dockerfile -t skuldd-coq ci/mathkernel`, then `python3 -B kernel/records/examples/check_examples.py --docker skuldd-coq --jobs 6`; its last line is `EXAMPLES HELD` or `EXAMPLES FAILED` |
| `kernel/hardening/plants/build_refute.sh` and `kernel/hardening/big106/build_big106.sh` | read, not run: each needs a prebuilt closure (`/pre`) that nothing in the tree builds | `tools/ci/check_examples.py`, which compiles the same refutations and examples again, and first the files of `kernel/coq` that they need |
| `kernel/coq/orl/emit.py` and `emit2.py`, mode `corpus` (run on 2026-12-24) | stops with a traceback: it looks for Ørlǫg's `orl.py` in a folder `O` beside the script, and for two programs that have to be built first | in a copy outside the tree, as `kernel/coq/orl/README.md` says |
| `tools/assemble.py` | read, not run: it built the import from the workspace and the two repositories, and needs them to run again | to check the import, the manifests and `PROVENANCE.md` are enough |

## Working here

- Changes reach the main branch through a pull request the owner merges. No outside contribution is accepted until
  the owner sets contribution terms (`LICENSING.txt`).
- One phase per session; record what was built, what ran and how each result is graded.
- Every closing theorem of the kernel's folders is listed in `THEOREMS.md` with its statement file and its gate verdict.
  Other results checked by Coq in `kernel/hardening/` (the plant refutations of `plants/PLANT-LABELS.md`, the examples
  of `examples/` and `big106/`, the narrowing probe of `r7-probes/`) are stated in their own files and named under the
  proved table of `THEOREMS.md`; they are not statements of that table.
- Changes after the import are listed in `CHANGES-AFTER-IMPORT.md`; the manifests describe the import.
- Licensing: `LICENSE` (AGPL-3.0-only), `LICENSING.txt` (the dual offer), `THIRD-PARTY.md`, `PROVENANCE.md`.

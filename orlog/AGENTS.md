# AGENTS.md — working in Ørlǫg

Ørlǫg is a prose programming language in which a program is a numbered legal text. Each clause is one statement, and
the text spells a typed law. One law is held to byte-identical output on a reference interpreter and three backends:
Python, C99 and Rust. The door repairs, notes or refuses the bytes its tables name as able to read two ways. Every run writes a
receipt and a hash chain of its events. Claims made in a program are checked during the run, and a court reads each
claim's standing from the channel that supports it. Ørlǫg lives in its own repository and has no authority anywhere
else, Verðandi included.

This file is the brief for a coding agent: what to read, what never to touch, what to run, and how to write a claim.
It is plain Markdown in the [agents.md](https://agents.md/) format. A user's own instructions override it.

The rule under every rule: **integrity is not truth.** Ørlǫg computes integrity, and the truth of a claim's formal
condition in one run. It cannot compute whether a condition says what its author meant. `declared ≠ verified`.
`built ≠ adopted`. A claim's standing never exceeds its channel. Read the code, not the prose, and that includes this
file.

**Agreement is not grounding.** A green self-test, matching hashes, four executions agreeing, or the twin, the
runtimes and the prosecutors agreeing: all of these are integrity. They rule out disagreement, and nothing more.
Every verifier in this repository comes from one model family, so their agreement is consistency by construction.
Treat what a generator makes, your own work here included, as a well-made fiction until something outside the
program grounds it: a checked certificate, a cited result, or the owner's ratification. Disagreement is the signal.
Never smooth one away to make a run agree, and never count agreement as proof.

## 1. Where the truth is

- **What a run computes:** the reference interpreter (`src/orlog/interp.py`, with `src/orlog/numeric_ref.py`, which
  computes Fix in exact rationals and Float in the host's binary64 arithmetic, but SPEC §16's two operations in exact
  rationals too) is the authority, by declaration. That is not proven, and it is not a vote. The backends must match it
  byte for byte. A backend that disagrees is a dissent the arbiter localizes to its first divergent event.
- **What the language is:** `SPEC.md`, read with its amendments §11 (v0.1), §12 (v0.2), §13 (v0.3), §14 (v0.4),
  §16 (v0.5), §17 (v0.6), §18 (v0.7) and §19 (v0.8), which govern the body where they differ, and `RUNTIME-SPEC.md`.
  Version 1, the open run, is §15, drafted in `research/run-1/` and governing nothing until it is built into `SPEC.md`.
- **What the owner has ruled:** `research/run-1/RULINGS.md`, each ruling quoted whole with what it fixes and what it
  leaves open. A reviewer's text is a proposal until he rules it; an open question stays open until he rules it.
- **Where the specification and the code disagree,** that is a finding, and neither is presumed right. Settle it in
  writing, as §11–§14 do: "Code changed", or a reading settled with its reason.
- **What agreement measures:** what the agreeing executions do not share (DOCTRINE T11). The front end is shared by
  all four, so their agreement says nothing about it; the twin and grounded claims are what can see a front-end
  defect. The lowering is shared by the three backends, so only the reference sees a lowering defect.

| read | when |
|---|---|
| [`STATUS.md`](STATUS.md) | first: where the work stands and what is open |
| [`DOCTRINE.md`](DOCTRINE.md) | before any claim: each stage's theorem as the court narrowed it, the non-claims (§8), the owner's forks (§9) |
| [`SPEC.md`](SPEC.md) §13 | before touching the front end: every compile code's phase and the order within each phase |
| [`RUNTIME-SPEC.md`](RUNTIME-SPEC.md) | before touching a runtime, a generator, the receipt or the event chain |
| [`court/RECORD.md`](court/RECORD.md) | every finding against the design and its disposition |
| `rt_c/NOTES.md`, `rt_rs/NOTES.md`, `twin/NOTES.md` | each separate author's own record (one model family; the C header's E21 code is the maintainer's) |
| `research/roadmap-debate/VERDICT.md` | before planning: the next steps ranked by foundational value, and the documentation findings' dispositions |
| `research/run-1/RULINGS.md` | before any work on version 1: the owner's rulings in his words, and what each leaves open |
| `research/run-1/SPEC-15-DRAFT-N.md`, the highest N | SPEC §15 as drafted now, each clause tagged ruled, pinned, open or fixed; earlier drafts are kept as they were |
| `research/run-1/twin-r7/` | R7's independent review and its re-reads: each brief, report (word for word) and disposition; each draft's changes; each ruling's affected clauses |

## 2. The map

| folder | what |
|---|---|
| `src/orlog/` | the door (`canon.py`), the clause tree and parser (`syntax.py`), types and the law (`sema.py`), seals and check syllables (`seal.py`), these four run one after the other (`front.py`), the reference (`interp.py`, `numeric_ref.py`), lowering and the three generators (`lower.py`, `gen_py.py`, `gen_c.py`, `gen_rs.py`, `rt_py.py`), the arbiter (`arbiter.py`), the court (`court.py`) and its backward slice over the lowered program (`slice.py`, R10) |
| `rt_c/`, `rt_rs/` | the C99 and Rust runtimes, each written by a separate author (one model family) who did not read the other's work, each held to the vectors |
| `vectors/` | `runtime-vectors.txt`, 20,015 lines generated from `numeric_ref.py` by `src/gen_vectors.py`: the contract every runtime meets. Generated by the reference, so held to `tests/vectors_independent.py`. `runtime-vectors-scale.txt`, 14,390 lines by `src/gen_vectors_scale.py`, is the same for SPEC §16's two operations, and no derivation holds it yet. `runtime-vectors-places.txt`, 10,211 lines by `src/gen_vectors_places.py` from `interp.py`'s `fmt_places`, is the same for SPEC §18.5's decimals, and is held to `tests/vectors_independent.py` too |
| `tests/` | `selftest.py` (every self-claim a row; a plant wherever a guard could pass by accident), `compat.py` with `compat/` (COMPAT-0: 3,361 frozen texts and their results; what it does not protect is in `compat/README.md`), `vectors_independent.py` with `numeric_oracle.py` (the vectors against a derivation that never imports the reference, and hand-worked cases), `compare_probes.py`, `diff_twin.py` and `diff_worker.py`, `random_laws.py` (laws that run, on the reference and the twin), `said_twice.py` (SPEC §18's and §19's forms beside the older sentences that they equal, in the reference alone), `backends_many.py` (the random laws and the probes on the generated programs, many laws in one build), `asan_c.py`, `corpus_seals.py`, `race_arbiter.py`, `e21_list_leak.py`, `e21_text_leak.py`, `make_twin_inputs.py`, `slice_oracle.py` with `dh6_programs.py` (R10's slices against the reference, one-sided), `court_monotone.py` (the court's rules R8 and R10 may only withhold), `plants.py` (a copy of a module with exact edits, made in memory), `fixtures/redteam/`, `fixtures/e21/`, `fixtures/r8/`, `fixtures/court/` |
| `twin/` | the clean-room twin: a second interpreter written from the specification, importing the reference's `numeric_ref.py` and `seal.py`; its hand-worked probes, and each round's `probes*/settled.json` |
| `court/` | the prosecutions, the red team (`redteam-eng/`), the judge and its record |
| `examples/` | the corpus: Collatz, a certified gcd, leapfrog physics, chaos, defeasible law, the plankton parable, Aztec tilings, a falling body, a game's jump (checked against Verðandi's tick and a prediction in `research/jump/`) and its ground-and-step walk (likewise, in `research/stepwalk/`), a season's calendar for 19 squads (`research/season/`), three spellings of one law |
| `research/` | the literature behind the theorems, prior art, and the debate records (`roadmap-debate/`, `ragnarok/`), each saved verbatim with the judge's verdict beside it |
| `research/run-1/` | version 1, the open run, as research: the rulings, CUT-0 and its schema, the contract debate and the theorem ledger (`ROUNDS.md`), SPEC §15's drafts, the decision packets (`packets/`), the manifold debate and its adversary (`manifold/`), the probes (`probes/`, indexed by `PROBES.md`), and R7's review (`twin-r7/`) with its clause tools, `clause_diff.py` and `ar_compute.py`. Nothing in the program reads any of it |
| `evidence/` | recorded runs, tracked; a new file is headed by its command and tree, which not every one there is: the self-test twice, the probe comparisons, the vectors at both optimization levels and against the derivation, the differential runs, the corpus seals, the race, the door fuzz, the E21 measurements, and the open run's probes (`run1-*.txt`) |
| `docs/` | how a pull request is checked before it is merged (section 4 names the file) |
| `tools/observe/` | two laws side by side: the law, the status and the output of each; it reports and decides nothing |
| `build/`, `work/` | generated output, ignored by git |

## 3. Never, without the owner's word

- **Edit the twin's hand-worked expectations** (`twin/probes*/expected.json`, `EXPECTED.md`). If a reading is settled
  against the twin, record it in that round's `twin/probes*/settled.json` with its reason and amendment.
- **Change a hand-worked case's expected value** in `tests/vectors_independent.py` to fit the code. A case worked
  wrongly is corrected with its working, and said.
- **Refreeze, edit or delete a COMPAT-0 version** (`tests/compat/texts-v*.json.gz`, `baseline-v*.jsonl`) to make
  `check` pass. A deliberate change of a frozen text's result is declared in `tests/compat/settled.json` with its exact
  new result, its reason and its amendment; a new version is frozen at the owner's word, beside the old.
- **Delete or invert the front-end MONITORED NEGATIVE row** because it passes. It passes while a front-end defect
  slips past all four executions, which is the claim; it flips to expect detection only the day the front end gains
  real diversity.
- **Read the reference while acting as the twin.** A twin round is a separate author who reads only `SPEC.md`,
  `RUNTIME-SPEC.md`, `src/orlog/numeric_ref.py`, `src/orlog/seal.py` and `twin/`. One read of `src/` makes the twin
  worthless.
- **Edit the vectors to fit a runtime.** The vectors are generated. A change to `numeric_ref.py` regenerates them, and
  both runtimes are then run against them again.
- **Change the meaning of an existing law.** These are versioned, and a change is a new version, never a fix to
  existing seals:
  - the law's bytes (`law_bytes` in `sema.py`, header `orlog-law 0`);
  - the receipt (`orlog-receipt 0`);
  - the event chain (`orlog-trace-0`);
  - the claim seal (`orlog-claim-1`);
  - the numeric semantics.
- **Write a ratification or a theorem line to a ledger, or a record to the certificate registry.** `orl.py ratify`,
  `ratify-theorem` and `ratify-certificate` are a person's act (a self-test fixture that writes one marks its note
  FIXTURE), and so is a record of the certificate registry (`court/certificates/`): its root is the owner's anchors,
  and `make_registry.py` copies them, never chooses them.
- **Let a standing exceed its channel.** Computation and agreement never ground a claim, and grounding binds to the
  claim's own seal.
- **Relax a bound or a check to make something pass:** NESTING-DEPTH 24, LOOP-NESTING 16, EXPRESSION-DEPTH 24/64,
  the quote boundary, the strictness of the receipt, a self-test row, a plant.
- **Add a dependency.** Python is the standard library. C is C99, built by the system's clang with
  `-ffp-contract=off -fno-fast-math`. Rust is std-only, built by bare `rustc`. There is no pip, and there is no
  Cargo.
- **Rewrite the court record or a finding.** Records are appended. A record that was wrong is corrected in place,
  with a note saying so.
- **Claim** a timing, or determinism on a host, compiler or flag set nobody ran. "Here" means the host where the
  output was produced.
- **In the open run's records (`research/run-1/`):**
  - **Paraphrase or trim a ruling's record.** `RULINGS.md` quotes him whole; a draft that restates a ruling is tagged
    with it.
  - **Edit a draft of SPEC §15, a twin's report or a disposition after the fact.** A change to a draft is the next
    draft, with its changes computed by `clause_diff.py` into `twin-r7/DRAFT-N-CHANGES.md`. A report is saved word
    for word, and every finding is disposed once.
  - **Narrow a ruling's affected-clause set, or build a §15 clause before its re-read.** R7: each ruling's
    A_r = T_r ∪ L_r ∪ D_r is computed by `ar_compute.py` and recorded in `twin-r7/AR-*.md`, and the twin re-reads it.
    His words: *"no push before the final gate, and no §15 clause built before the required review."*
  - **Build or run 1a against an unpinned CUT-0.** His words: *"Complete the version-1 containment check first, pin
    the exact CUT-0 digest second, and only then run 1a’s rows against that pinned candidate."*
  - **Settle an open question by drafting around it.** His words: *"Keep N2, N3, the read-once `NOT-RUN` byte form,
    and other explicitly open questions from being silently treated as settled."*
  - **Normalize the seven first-form adversary outputs** in `research/run-1/manifold/adversary/`, or widen their
    `.gitattributes` lines. His words: *"Preserve the seven original outputs byte-for-byte as captured."* Each of the
    seven exact paths is `-text`; the current reruns beside them keep the repository's normalization.
- **Commit or push.**

## 4. What to run, by what changed

Set `PYTHONHASHSEED=0` and `PYTHONUTF8=1` for every run, and use `python -B`.

All pull requests follow the PR Verification Discipline (`docs/engineering/release/PR-VERIFICATION-DISCIPLINE.md`).

| what changed | run | expect |
|---|---|---|
| anything | `python -B tests/selftest.py` (`--backends python` without compilers) | `ORLOG SELFTEST n/n`; read every FAIL line, and when a row fails, check first whether its expectation is stale |
| what a law means or does: the door, the front end, the reference, the receipt, the numeric semantics | the self-test; `python -B tests/compat.py check --jobs 8`; `python -B tests/corpus_seals.py <the last pushed commit>` | `COMPAT-0 HELD`: every frozen text same, newly accepted (refused at v0) or settled. A DIFFERS line is a change of a v0 text's meaning: repair it, or declare it in `tests/compat/settled.json` with its amendment. COMPAT-0 sees neither timings, memory, the arbiter nor the backends (`tests/compat/README.md`) |
| the door (`canon.py`) | the self-test, then `python -B court/redteam-eng/doorfuzz.py 60000 5` | `0 distinct minimal counterexamples` |
| the front end (`syntax.py`, `sema.py`, `front.py`) | the self-test; `python -B tests/compare_probes.py`, then the same with `--dir probes3`, with `--dir probes4`, with `--dir probes5` and with `--dir probes6`; `python -B tests/diff_twin.py --n 3000 --seed 1`; `python -B tests/random_laws.py`; `python -B tests/said_twice.py`; `python -B tests/corpus_seals.py fc19339` | the probes: 0 different (settled ones named); the random laws and the pairs: 0 differ; the differential run: only the signatures of the readings SPEC §14 settled against the twin (items 6, 7 and 9; `evidence/difftwin-n3000-seed1.txt`), any other explained in writing; the corpus's law seals all equal. A new or removed compile code changes SPEC §13's table in the same change, and the self-test holds the table to the source |
| the numeric semantics (`numeric_ref.py`, and `fmt_places` in `interp.py`) | `python -B src/gen_vectors.py`, `python -B src/gen_vectors_scale.py` and `python -B src/gen_vectors_places.py`, then both runtimes' vector checks below on `vectors/runtime-vectors.txt`, on `vectors/runtime-vectors-scale.txt` and on `vectors/runtime-vectors-places.txt`, then `python -B tests/vectors_independent.py`, then the self-test | `RUNTIME VECTORS 20015 / 20015`, `RUNTIME VECTORS 14390 / 14390` and `RUNTIME VECTORS 10211 / 10211` from each runtime at both optimization levels (or the new counts, said); `VECTORS AGREE WITH THE DERIVATION, THE HAND TABLE AND THE PUBLISHED DIGESTS` with every plant CAUGHT. The derivation (`tests/numeric_oracle.py`) imports only `fractions` and holds no float: its fence is checked, never widened |
| the C runtime (`rt_c/`) | from the root, with a `work/` folder made first (git ignores it): `clang -std=c99 -pedantic -Wall -Wextra -O2 -ffp-contract=off -fno-fast-math rt_c/test_rt.c -o work/test_rt.exe`, then `work/test_rt.exe vectors/runtime-vectors.txt work` (the second argument is the folder its chain files go to: without it they overwrite the tracked `rt_c/chain-*.txt`) and the same on `vectors/runtime-vectors-scale.txt` and `vectors/runtime-vectors-places.txt`, then all three at `-O0`; then `python -B tests/asan_c.py` and `python -B tests/asan_c.py --plant`, from the root; then the self-test | `RUNTIME VECTORS 20015 / 20015`, `14390 / 14390` and `10211 / 10211`, each twice, outputs byte-identical; `ASAN C n/n clean`; `plant free-before-copy: CAUGHT`; the `memory` row flat and its plant caught; `python -B tests/backends_many.py --n 300 --seed 1` prints `0 differ`. A text or list the runtime makes has one owner, a variable's slot or the temp stack (E21): never let a store free before it copies, and never add a maker of heap texts or lists that does not push onto the temp stack |
| the Rust runtime (`rt_rs/`) | from the root, with `work/` made: `rustc --edition 2021 -O rt_rs/test_rt.rs -o work/test_rt_rs.exe`, then `work/test_rt_rs.exe` on the same three files, then the same without `-O` | `RUNTIME VECTORS 20015 / 20015`, `14390 / 14390` and `10211 / 10211`, each twice, outputs byte-identical |
| the event chain | `python -B src/check_chain.py` | the four heads each runtime's harness prints |
| a generator or `lower.py` | the self-test; `python -B tests/backends_many.py --n 300 --seed 1`, then with `--probes twin/probes5`, with `--probes twin/probes6` and with `--plant` | the corpus four-way identical; codegen identical under two hash seeds; every backend plant caught; the lowering row still REFERENCE-DISSENT; `BACKENDS MANY: … 0 differ` and `PLANTS n of n CAUGHT`. A new form or a new runtime function gets a law and a fault in its table `FAULTS`. In C a text is stored in a slot by a statement only, never in the middle of an expression (RUNTIME-SPEC §4a): a rule's value is lent |
| the arbiter | the self-test; `python -B tests/race_arbiter.py` | the receipt rows (E7), the masking row (E8), the non-ASCII work folder (E11), one run folder per arbitration with every run in it, and its plants, the race of 16, BUILD-FAILED counted neither way, the host budget's stop at the same operation twice, each of the four agreement conditions failed alone by a mutant backend, the stand-in compiler and the cached Python source; the race of 48 all `NONE`, no folder left. A verdict may depend only on the law, the backends' builds and their runs: never on a file another arbitration could write, and never on a cached program built by another toolchain |
| the court or its record | the self-test; `python -B tests/court_monotone.py --jobs 8`; `python -B court/build_record.py && python -B court/judge.py` | the court rows, R8's and R10's among them; `COURT R8 ONE-SIDED: 0 gained` and `COURT R10 ONE-SIDED: 0 gained`, each with both its plants caught; after a change to `slice.py` or `lower.py`, `python -B tests/slice_oracle.py --compat` prints `SLICE ORACLE HELD: 0 differences`, its three plants as named; `court/VERDICT.txt` recomputed, never typed. A rule that withholds is measured one-sided over COMPAT-0's frozen texts and the court's fixtures. A rule that grants needs its own rows, never only a count. Never give a rule a module switch that rows set before reading: a row must read the value `orl.py` reads (the reporting pass's finding 1) |
| what `orl.py` prints or exits with | the self-test (its `orl.py court` rows run the command in process) | the run's status and integrity first, every key a row holds, and the exit statuses of section 4a |
| the specification | the self-test and the probes | the phase-table row; a settled reading recorded in `settled.json` |
| a draft of SPEC §15 (`research/run-1/`) | `python -B research/run-1/twin-r7/clause_diff.py OLD NEW` | its output, unchanged, in the new draft's `twin-r7/DRAFT-N-CHANGES.md`, beside a reason for every change; and every earlier `DRAFT-N-CHANGES.md` reproduced by the same command |
| a ruling on SPEC §15 | `python -B research/run-1/twin-r7/ar_compute.py N` (N is the set; the script refuses any draft but the one its set names, by sha256) | its output, unedited, in that ruling's `twin-r7/AR-*.md`, and every earlier set reproduced byte for byte. A new set is added to the script, never computed by hand |
| an open-run probe (`research/run-1/probes/`) | the command on the `# command:` line of its output in `evidence/run1-*.txt` | that output again, byte for byte below its header. An output kept for an earlier draft (`run1-cut0-schema-draft1.txt`) is history and is not expected to recur. Nor are four of an earlier tree: SPEC §16 added a refusal code that `run1-cut0-schema.txt` does not have, rule R10 withholds the grounding `run1-r6-indirect.txt` shows, and `run1-cut0-claims.txt` and `run1-door-canon.txt` counted the examples and fixtures of their day. `run1-gate-before-push.txt` is a gate's record, not a probe. A probe is evidence for a proposal, never of a contract |

Before believing a surprising result, run it again, with `python -B`. No run of a law finds an earlier build: since DH-3
each builds in a folder of its own and removes it, and what lies in `build/` is output. Three tools do keep something and
use it again: `tests/compat.py history` and `tests/corpus_seals.py` an older commit's `src/`, in `build/compat-src-*` and
`build/seals-*`, taken as it stands, so remove a folder that was cut short; `tests/diff_twin.py` its results, in
`work/difftwin/cache.json`, while neither implementation's source has changed.

### 4a. What `orl.py` exits with

| status | when |
|---|---|
| 0 | every execution asked for agreed and was verified, or the command did what it says |
| 1 | the text is refused when compiling; a file cannot be read or written; a ledger or a registry is broken; `ratify` writes nothing; the output was closed before all of it was printed (a `ratify` may have written its line by then) |
| 2 | something did not agree or was not verified: a dissent, a failed build, a broken event chain, a receipt that cannot be read, a backend or the chain verifier that the host stopped, a backend that refused its floating-point state. Or the command line is wrong |
| 3 | the host stopped the reference or the comparison: its budget or its memory ran out, and there is no verdict |
| 5 | the law refused in its run (a guard, a refuted claim, an overflow, its fuel), and every execution asked for agreed on it: `run` and `court` alike |
| 7 | a claim does not have the standing that `court --demand` asks of it. The last lines printed say which claim and why. A dissent and the law's own refusal are among the reasons, so 7 goes before 2 and 5 there; without a reading (1, 3, a broken receipt) nothing changes |

With several files `run` exits with 3 before 2 before 1 before 5. The words on the screen are the same as before status 5.
A generated program that is started by itself has statuses of its own, 0 after a law's own refusal too
(`RUNTIME-SPEC.md` section 1). A fault of `orl.py` itself ends in Python's traceback, which has status 1 too.

`run --witness DIR` writes `DIR/NAME.witness.json` for `NAME.orl`. An older file of that name is removed first, also
where the command then runs nothing, so that it does not stand for this run. It stays if it is itself one of the files
to be read, or if the system does not say which file it is; if it cannot be removed, the command says so and runs
nothing; and if the command line cannot be read, nothing is touched.

## 5. Environment

- Seen in use: Windows 11, CPython 3.14.5, clang 22.1.8, rustc 1.96.1. No version is pinned.
- Line endings are LF. Write planted files and stdin as binary, because text mode on Windows turns LF into CR LF and a
  law's seals are of exact bytes.
- Byte-sensitive evidence. Distinguish a deliberately normalized text listing transcribed into a record from a
  captured artifact whose exact bytes are evidence. For the latter, preserve the captured bytes, including CR and
  CRLF. Before staging, give the exact path an explicit `-text` rule wherever Git normalization would alter those
  bytes. Hash the working file before staging; after staging, verify the index blob against that hash; after
  committing, verify the committed blob against it. If normalization has already occurred, record the discrepancy and
  recover the original only from an independently identified source. Never infer or reconstruct original bytes from
  the normalized copy.
- Git Bash heredocs drop backslashes from Python sources. Write such files with an editor tool.
- A redirected stdout on Windows uses a legacy code page. Set `PYTHONUTF8=1`. It also writes CR LF: normalize a
  listing before appending it to a record, and count CR bytes in Python, never with Git Bash's `grep -c $'\r'`, which
  counted every line of a file holding non-ASCII text.

## 6. Writing a claim

- **Grade it:** MEASURED, ESTABLISHED, DECLARED, OBSERVED (seen once), SPECULATIVE (proposed, unsupported) or
  NOT_MEASURED. Give it a `does_not_show` boundary and a falsifier that can fail. A statement that nothing checks
  something states an absence: grade it DECLARED, never MEASURED.
- **Type a count only beside the evidence file that records it.** The self-test's last line is its summary.
- **Say where it happened, and stay inside the channel.** A program's claim stands no higher than its channel, and a
  doc's claim stands no higher than its check.
- **No scalar scorecards.** Report witnesses side by side.
- **Novelty needs a prior-art search, cited.** The court withdrew every unsearched claim of novelty.
- **Quote the owner's rulings in his words.**
- **A re-read is a reading.** A clean report from the twin shows that a text says what was ruled, as far as one
  reader found. It shows neither that CUT-0 is sound nor that an owed check passes; those need their own evidence. A
  gate that passed holds for the tree it ran on, not for a later draft.
- **A test asserts the apparatus.** Plant the defect and require the refusal. A plant that changes nothing is an
  equivalent mutant, declared as such and never counted as caught. Plant the defect in the code the row is about:
  a predicate inside a function is planted in a copy of its module made in memory (`tests/plants.py`), never in a
  stand-in function the verdict does not call.

## 7. Lessons that cost something

- **A row written before a repair goes stale without a sound.** E16c expected SYNTAX after the repair made it
  PROCEDURE-PLACE, and the L12 input stopped reaching its case after E9. Rerun the self-test after every repair.
- **A false event is a defect, even under a true verdict.** E19's line logged a QUOTE-BOUNDARY that never happened,
  and E26 logged a note about a literal that did not exist.
- **A harness can manufacture agreement.** A zero law seal's words are `babab-babab-babab-babab`, so a text sealed with
  them looked accepted to the twin.
- **State a bound as it is measured.** §12 said "more than 24 nested parentheses"; the code refuses 24.
- **An unlisted code hides in a phase.** STATEMENT-PERIOD was raised but listed nowhere, until the table was held to
  the source.
- **An optimizer can fold a NaN test.** Decide NaN on the bits.
- **A compiler flag can miss its target.** FMA flags did not fuse Ørlǫg's generated C; an explicit `fma()` plant did.
- **A build cache serves the old build.** Twice a check picked a cached source by its law's seal words, and both
  times it got the wrong file. The FMA row counted a plant's FMA, and the red team's `memleak.py` reported the leak
  unchanged after its repair. Measure the build you just made, never one you find; clear the cache before believing
  a result that did not change.
- **A repair is only as wide as what it measured.** E21 named texts; the C runtime's author had also named lists
  (finding 8). The lists leaked until a measurement looked.
- **One model family wrote every independent part:** the twin, both runtimes, the prosecutors and the reference.
  Their agreement shows consistency, not truth.
- **Agreement measures what is not shared.** A front-end defect passed all four executions, which agreed; only the
  twin saw it. Ask what the agreeing parties share before counting their agreement.
- **A generator's output cannot check its generator.** The vectors were written by the reference, so they held the
  runtimes to the reference and the reference to nothing, until a derivation that never imports it was written.
- **An equivalent mutant can hide in a hand table.** Negating 0xFFF8… gives the canonical NaN even without
  canonicalization, so the table first missed a plant that kept NaN payloads. Pick cases that route the defect to the
  output.
- **A verdict that reads ambient files is impure.** Two arbitrations sharing a work folder once read each other's
  outputs and reported false dissents. Give every run its own folder.
- **The components that report are the ones that lie.** A lenient receipt comparison (E7), an arbiter reading another
  run's files, and a court counting only the evaluations that finished (DP-5) each reported agreement or standing that
  was not there. Give the reporting layer its own adversarial pass; it is not plumbing. The first such pass
  (`research/reporting-pass/`) found 18 more: none was a live false GROUNDED, and 10 of its 14 planted regressions
  left the self-test whole, because no row read the rule where it runs.
- **"None dissented" is not "all agreed".** A backend that did not build is neither, so 21 rows passed with a compiler
  refusing the program. A row about agreement counts the agreeing backends against the backends that ran.
- **A cache answers for its key, so the key must hold everything the entry depends on.** A warm cache served a binary
  for a compiler that could not build it, because the compiler was not in the key. And during that repair, a file
  published while it was still open for reading was quietly kept on Windows, so the check that rewrote a wrong cached
  source ran the wrong source until its own row caught it. Close before replacing, and read back what you wrote.
- **Failure must be deterministic too.** A ledger torn by a crash made every court reading raise; now it refuses at its
  line. A host stop is not a refusal, and is never written as one.
- **A repository's policy can rewrite its evidence.** Under `text=auto eol=lf`, staging would have stripped the CR
  bytes from seven captured adversary outputs. They are kept by `-text` on their seven exact paths, and were compared
  byte for byte after staging and again before the push.
- **A drafter's paraphrase drifts from the ruling.** In R7's re-reads the twin caught the drafter's own words where
  they departed from the owner's: "no execution" for his "a particular execution", and a closing line that put the
  tick block among the kinds the rule table does not name. Quote him, and tag the clause with the ruling.
- **A check that also writes is not a check.** A script that both edited the theorem ledger and checked it added its
  note a second time when it was run again. Keep checks read-only, and edits in a script of their own that refuses to
  apply twice.
- **A decimal here is not a float.** A decimal literal is Fix, a fixed-point number (Q31.32), unless the text says
  `Decimals are floats` (SPEC §5). Sums of Int and of Fix are exact, so another grouping of a sum never changes its
  value; it can only change whether a partial sum leaves the type (OVERFLOW). In a text with floats the grouping is
  part of the result: with a = 1.0, b = 10000000000000000.0, c = -10000000000000000.0 and d = 1.0, `a + b + c + d`
  is 1.0 and `(a + b) + (c + d)` is 0.0. Read which kind of number a text uses before you apply a remark about
  floating point to it, and never regroup a sum of floats to get under EXPRESSION-DEPTH.

## 8. Privacy

Record about a host only what its own output establishes. Do not write the owner's personal details or hardware into
the repository. Never write a home path or a host name into a tracked file: the court's records carry `{session}` and
`{python}` where their captures held paths, and the key stays in the git-ignored `work/`. History through 95dac79
still holds those paths, and whether to rewrite it is his decision (prosecutor F42, open).

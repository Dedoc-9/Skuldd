# COMPAT-0: the conservative-extension gate

**What it holds.** Every text that version 0 of the language accepted keeps its law bytes and its run. Every text
version 0 refused keeps its refusal, or becomes accepted. This is MEASURED on the frozen set below and DECLARED for
every other text, but for those that SPEC §16 (v0.5) names: a text that has `binary`, `exponent`, `scaled` or `power` as
the name of a variable or a rule, or as the first word of a procedure's name, ran in version 0 and is refused since.
SPEC §17 (v0.6) names three more: a claim with its `given` before its `by`, or with two of them; a certificate for a
clause that holds the claim; and a written list of more than 2^24 items, which the C program could not run. SPEC §18
(v0.7) names one more, in 18.6 item 8: a procedure whose name held `with`. Since then the name ends before that word,
and such a text is refused, or it is another law with a longer record. Refusals can move as well: a text that version 0
refused and that has a word of §18's forms in the right place may be refused with another code or at another line
(`Pay with a: 1.` was `SYNTAX` and is `UNKNOWN-PROCEDURE`). SPEC §19 (v0.8) names no text that version 0 accepted, but
it moves refusals too: a text with a loop over rows or over the characters of a text, or with the length or an item of
a text, gets past the place where version 0 refused it, and may be refused further on. Three frozen texts get
past it. The mutant `mutant/s1/1011` is refused further on: `TYPE` at its line 2, now `SEAL-MISMATCH` at line 3,
declared in `settled.json`. The mutant `mutant/s1/0396` and the probe `n44-length-of-text` are accepted now. No frozen
text does any of the rest, so the gate cannot see it. It is the first rung of the roadmap
(`research/roadmap-debate/VERDICT.md`), built at the owner's word of 2026-10-26.

**Why the run, not only the seal.** A law seal says the law's bytes are the same. It does not say the law does the same
thing. The plant `say-counts-twice` makes the reference count one more operation per Say: no law seal moves, and 99
receipts do. So the baseline holds the core of each text's reference receipt: its status, output, events, trace head,
operations and claims.

## The files

| file | what |
|---|---|
| `texts-v0.json.gz` | the 3,361 frozen texts, their bytes in base64, gzip written with mtime 0. Every version of every corpus program in the history (13, chaos and leapfrog's notes before and after b4eaf11 among them); the twin's hand-worked probes (291); the red team's and E21's fixtures and the twin's inputs (57); and 3,000 mutants, diff_twin's seed 1, the same mutants as `evidence/difftwin-n3000-seed1.txt` |
| `baseline-v0.jsonl` | line 1, the header: the commit (b4eaf11), the texts file's sha256, the budgets and the note that records the owner's word; then one line per text: its id, its bytes' sha256 and its result. A result is a refusal code and line; or a law seal, a text seal, a status and the sha256 of the receipt's core; or a stop by the host at an operation; or a crash, frozen as found. v0 holds 3,061 refusals and 300 completed runs, and no stop or crash |
| `settled.json` | declared changes, empty at v0; two since, both from SPEC §19.2: the mutant named above, and a probe of the twin that is accepted now |

The budgets of counted operations are 10^7 for the corpus and 10^6 for the rest. A run found past its budget before one of
its statements is recorded as stopped, at its operation, which is the same on every run.

## Running it

```
PYTHONHASHSEED=0 python -B tests/compat.py check --jobs 8         # the gate: COMPAT-0 HELD
PYTHONHASHSEED=0 python -B tests/compat.py selftest               # its plants: COMPAT SELFTEST 9/9
PYTHONHASHSEED=0 python -B tests/compat.py history REV [REV ...]  # the audit: the frozen texts under each revision
```

The self-test runs the first two as its `compat` rows. `history` takes each revision's `src/` from git into `build/`,
leaves the working tree alone, and computes the frozen texts there. For revisions older than the host budget, it runs
unbounded only the texts whose baseline finished within its budget, and skips the others.

## A change, declared

`check` reads a text's verdict as one of these:
- **same**;
- **newly accepted**: refused at v0, accepted now. This is an extension: it is allowed, counted and listed;
- **settled**: a declared change;
- **differs**: the gate fails;
- **input changed**: the frozen text itself was altered. The gate fails, and names the input, never the compiler.

A deliberate change of a v0 text's result goes into `settled.json` as `{"id", "now", "reason", "amendment"}`:
- `now` is the text's exact new result;
- `amendment` names the SPEC section or rung that made the change, recorded before the code it governs.

The gate passes the text only when its result equals `now` exactly; the self-test plants a declaration one line off,
and it fails. An entry whose `reason` or `amendment` is missing or empty settles nothing, and `check` refuses the file
until it has both. `check` names every settled text with its reason and amendment, never only a count. A rung that
changes many texts (a new law version, say) freezes a new version, `freeze --version v1 --note …`, at the owner's word.
It never rewrites v0, which `history` keeps checkable.

**What the gate covers is checked first.** `check` refuses, before comparing anything, unless the baseline's rows are
exactly the frozen texts, as many as its header counts. Before this, a text whose row was removed was never compared and
HELD was printed over the rest (the reporting pass's finding 11, `research/reporting-pass/FINDINGS.md`).

## What COMPAT-0 does not protect

The owner asked for this list on 2026-10-26, naming the first three. Each line says why the gate cannot see the thing,
and what does see it, if anything.

| not protected | why the gate cannot see it | what does, if anything |
|---|---|---|
| **Performance.** For example the four-way check of a just-edited law, 5.6 s cold and 0.66 s warm while builds were kept between runs, or the reference's 0.67–1.74 M counted operations a second (the architect's figures, OBSERVED) | the gate compares results, never timings: a change ten times slower passes | nothing. Timings are software timings on one host and no row asserts one. PERF-0 would add a benchmark that prints and asserts nothing |
| **Memory over long runs**, still relevant after bounded execution | the gate runs only the reference, under a budget of counted operations; it never runs a compiled backend, nor a run long enough to grow | the self-test's `memory` row and the E21 measurements, on two programs (`evidence/e21-*.txt`); the bound is DECLARED in general, and does not hold for a statement that uses a text-making rule many times (RUNTIME-SPEC §4a) |
| **The arbiter**: false dissents from runs sharing a work folder (the defect found on 2026-10-25), and any other defect of the comparison | the gate calls the reference in process and never the arbiter | the self-test's isolation rows (one folder per arbitration, its plant, a race of 16) and the race of 48 (`evidence/race-after.txt`) |
| **The backends** | the baseline holds the reference's receipts; whether Python, C99 and Rust still produce them is not compared here | the self-test's `corpus` rows (four executions) and the arbiter on every run |
| **Texts outside the frozen set** | the gate samples; it does not enumerate | the differential run against the twin; new texts join through a new version |
| **The door's events** | the gate holds refusal codes, text seals and receipts. A door that turned the same bytes into the same text with different repairs or notes would pass | the self-test's `door` rows |
| **Refusal messages** | only the code and the line are held | nothing: a message is not part of the contract |
| **The court's readings** | standings come from the receipts and the ledger, outside the receipt | the self-test's `court` rows |
| **Other hosts** | everything here ran on one host | HOST-0, not yet run: NOT_MEASURED |
| **The baseline's correctness** | it freezes what b4eaf11 did, defects included: a wrong result there is held as right until a declared change repairs it | the twin's probes, the vectors' derivation, the courts; nothing mechanical |

It is a regression gate, not a proof of meaning. Two compilers agreeing on these texts' law bytes and receipts shows
that the language kept its word over time. It does not show that the word was right.

## The audit trail, at the freeze (`evidence/compat-history.txt`)

- **fc19339 and b4eaf11** reproduce the baseline on all 3,361 texts.
- **83eb044 and 7186e50** differ on exactly two: the probe `ln-place-before-condition` and one mutant of it. Each
  reads refused UNDECLARED where v0 reads LOOP-NESTING. That is SPEC §14 item 8's code change in fc19339, a loop's
  place checked first.
- **Every version of every corpus program** has the same law seal, text seal and receipt core under all four commits.
- **The sealing path's code** (canon, syntax, sema, seal, front) is the same through every revision but that one change
  to sema at fc19339 (`evidence/seal-audit.txt`, from `tests/corpus_seals.py`).

## Plants (`selftest`)

| plant | the defect | its witness |
|---|---|---|
| reserve-tick | a word newly reserved that fall.orl names its loop variable with | fall.orl now refused SYNTAX at line 15 |
| law-line-format | one law line respelled, `(decimals` as `(decimal` | of 142 accepted texts, 141 law seals move, and the one sealed text (E13b) is refused SEAL-MISMATCH |
| say-counts-twice | the reference counts one more operation per Say | 0 law seals move; 99 receipt cores do |
| frozen-text-altered | a byte appended to one frozen text | that text, and only it, reads INPUT CHANGED |
| settled-without-reason | a declaration with the exact new result and no reason or amendment | the text reads DIFFERS, and the check names the entry |
| accepted-undeclared | the declarations left out, where this tree accepts a non-mutant text that v0 refused | the control row names the text |
| baseline-row-removed | one baseline row removed | the gate refuses before comparing: a frozen text without a row, and the rows short of the count |

Two further rows. A control with no plant: every non-mutant text the same, or newly accepted with the exact result that
`settled.json` declares for it. And a declared change, which passes only with its exact new result.

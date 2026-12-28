# The twin, round 4: report

Read: `TASK.md`, `SPEC.md`, `RUNTIME-SPEC.md`, `src/orlog/numeric_ref.py`, `src/orlog/seal.py` (its limits only by
search), `twin/`. Nothing outside this folder was opened, listed or searched, and no part of the reference was seen.
The new files were written by one model in one session; the cases and the twin have the same author.

## What changed

`twin/twin.py` (sha256 `bc796c10…` before, `f88d9efa…` after). Lines of the new file:

| lines | what |
|---|---|
| 12-16, 23-24 | the head's account of what the twin follows, and of the two new `--alt` names |
| 63-64 | `LIST_MAX`, `TEXT_MAX`: one constant each for the run's bound and the literal's (values as before) |
| 129-132 | `--alt text-names`, `--alt list-item-type`: the other way at the two open points |
| 781-782 | item 1: a comment only. The parser already took the parts in §3's order and no other |
| 969, 979 | a clause keeps the Otherwise clauses that it absorbed |
| 1339-1354 | `stands_below`, `holds`: §17 item 2's definition |
| 1447-1465 | phase 4 notes which If or Unless absorbs which Otherwise; its refusals are as before |
| 1762-1773, 1783-1786 | a certificate's target must not hold the claim; the theorem's name under `text-names` |
| 1863, 2089-2094 | a text literal of more than 2^24 bytes is `LITERAL-RANGE` |
| 1921-1926, 1942-1943 | a list literal: items, then common type, then number, `LITERAL-RANGE`; the run's own test of a list literal's length, which nothing can reach now, is gone |

`twin/probe_run.py`: its help text names `probes4`; no code changed. New: `twin/NOTES-4.md`, `twin/make_probes4.py`,
`twin/probes4/` (70 cases with their working), `twin/bound4.py` (54 cases), and one file that the task did not ask for,
`twin/plants4.py`. Untouched, by sha256: every file of `twin/probes/`, `twin/probes3/`, `twin/inputs/`, `src/`,
`twin/NOTES.md`, the two specifications.

## The runs (all MEASURED here)

| run | result |
|---|---|
| `probe_run.py --dir probes4 --check` | 70 cases: 44 refused, 26 ran; **0 differ** |
| the same with `--alts` | 1 case under its other reading; 0 differ |
| `probe_run.py --dir probes3 --check --settled` | 128 cases: 103 refused, 25 ran; **3 differ, the same 3 as before my change** (below) |
| `probe_run.py --dir probes --check --settled` | 163 cases: 102 refused, 61 ran; 0 differ, 1 more on a door code, as before my change |
| `run_all.py` | 23 programs, 0 without a receipt |
| `bound4.py` | 54 cases, 0 differ; the two constants are 2^24 |
| `plants4.py` | 27 wrong readings of §17 put into a copy of the twin: every one noticed, the twin itself clean |
| `probe_run.py --dir probes3 --alts` | 23 cases, 0 differ |

- The twin as it was before this round, run on the new cases as a control: 17 of the 70 and 24 of the 54 differ, all of
  them where §17 is new. It met all of item 1.
- Every output, receipt and trace of the 23 programs and of the 291 older cases (532 files) is byte-identical before and
  after the change. No older case gives another result.
- What this does not show: agreement with the reference (not seen, not run); a literal of 2^24 items or bytes itself (only
  the comparison at a small bound); the law's bytes (the twin has none).

**The three that differ in `probes3`**: `ed-missing-atom`, `ed-tree-paren-node`, `w-copies-count-post-order`. They are the
readings that §14 items 6, 7 and 9 settled against the twin. The twin was never brought to them, so it stands at v0.4 but
for these three. The task names §17 "and nothing else", so I left them. Whether the twin should take them is for whoever
gives the next task.

## Places of §17 that can be read in two ways

Two that no sentence decides (the numbers are those of `twin/NOTES-4.md`):

1. **Point 14: is the name in `by the theorem "<name>"` a "text literal"?** Taken: no, so it is not bounded. §5's rule
   stands under "Types", item 3's heading speaks of a run, and a name never enters one; the While's bound is likewise "an
   integer literal" that §5's range does not reach. Other way: `--alt text-names`.
2. **Point 15: a Text or a list as an item of a list literal**, as in `the list "a", y` with y undeclared. Taken: its fault is one
   of the common type, after all the items (`UNDECLARED`). §17's "items first, then their common type" leans this way. Other
   way: a fault of the item, when it is reached (`TYPE`), `--alt list-item-type`. Probe `c3-text-item-first`.

Places where a hasty reader could go wrong but a sentence decides; each has a case:

- The parts' order is met inside the parse (SYNTAX), before the tree's depth and before an arm behind it, not compared
  afterwards.
- "Holds" is at any depth, by an Unless as by an If, over every absorbed arm, else-if arms included, and not by an If beside
  the chain.
- An agreement may still name a clause that holds the claim.
- `a list of 16777217 copies of 0` is no list literal: `LIST-TOO-LONG` in the run, and nothing where it does not run.
- A wrong item behind the first item too many is still reported first.

## Slips of the hand, faults of the program

- **Expectations:** none was changed after the first run. sha256 of `expected.json` before that run: `e5e5e58b…`. It is
  another now only because I corrected a citation in two cases (next line).
- **Citation:** `c3-copies-over-the-bound` and `c3-copies-over-not-run` gave §7 as their basis. §7 does not say it;
  RUNTIME-SPEC §8 does. Their expected results are the same.
- **Set-up:** the first draft of `bound4.py` used both small bounds at once, so a list of five items could not have been said in
  6 bytes. Seen in reading, before any run; each case now has one small bound.
- **Number of cases:** I wrote 77, and took out 7 near-doubles before any run.
- **Faults of the twin found by the cases:** none beyond what §17 asked for.
- **A fault of the runner, not repaired:** `settled.json` of `probes3` gives `ed-tree-paren-node` with `"settled": null` and a
  `"run"`. `probe_run.py --settled` turns that into "expected refused None" and never reads the `run`. Today it shows as a
  difference, rightly; but if the twin took §14 item 7, any run at all would pass there unchecked.

## The specification: what I think is wrong or unclear

1. **§17 item 3 and §7.** "The run's own bound is the same (`LIST-TOO-LONG`, §7)": §7 gives `LIST-TOO-LONG` for Append only.
   That `a list of N copies` refuses it, and `NEGATIVE-LENGTH`, stands in RUNTIME-SPEC §8 alone. One sentence in §7 would do.
2. **§17 item 3** should say whether a theorem's name is meant (point 14), and that `a list of … copies of …` is not (its heading
   "too long for any run" fits `a list of 16777217 copies of 0`).
3. **§11 item 30** now says less than §17 item 2: "a clause in whose block the claim stands" (only the parent?), "an If whose
   Otherwise holds it" (no Unless; nothing of a claim inline in the Otherwise). §17 governs, but a reader of item 30 alone
   builds the wrong check.
4. **§5's `CERTIFICATE-TARGET`** says "executed", which only §11 item 30's list explains; a clause in an arm that never ran is
   a target (§17 says so itself).
5. **§17 item 2 is exact, as far as I can see.** A clause that is still running when the claim is evaluated and stands before it
   is a clause that holds it, or a To: a call always stands after the whole definition, so nothing that runs round a call can be
   an earlier clause. ARGUED in general; MEASURED on 926 random small programs without a difference (a scratch script, not kept).
   A sentence in §17 on why calls need no rule would save the next reader the question.

# Round 4: notes on SPEC §17, written before any code

Read for this: `SPEC.md` (all of it, §17 last and twice), `RUNTIME-SPEC.md`, `twin/`, `src/orlog/numeric_ref.py`,
`src/orlog/seal.py`. Nothing outside this folder. Nothing here says what the reference does.

Three marks:
- **settled**: a hasty reader could go wrong, but some sentence decides it; the sentence is named.
- **open**: no sentence decides it; the way the twin takes, and why, is given.
- **not visible**: the two ways give the same result on every text; said so that nobody looks for a probe.

## Item 1: a claim's parts stand in their written order

1. **Read in the parse, or checked after it? (settled)** "Are `SYNTAX`, as a second `by` is." A second `by` is text left
   over when the statement should end, met by the left-to-right parse. So the fault has its place in that reading (§13
   phase 3): after a nesting fault in the condition, which stands before it; before a nesting fault in an arm that stands
   behind it; before the tree's depth, which is checked after the parse; before `UNKNOWN-PROCEDURE` of the same clause;
   and before every fault of phases 4 to 8 in the whole text. A checker that let the parts come in any order and compared
   their order afterwards would report another code where it stands before something.
2. **Several references, one `given` (settled).** "At most one `given` with all its references": the list is §11 item
   23's `§a(, §b)*( and §c)?`. So `given §1, §2 and §3`, `given §1, §2, §3` and `given §1 and §2` are claims, and
   `given §1 and §2 and §3`, `given §1, and §2`, `given §1 and §2, §3`, `given §1 and given §2` and `given §1, given §2` are
   `SYNTAX`.
3. **Words inside a theorem's name (settled).** `by the theorem "a, given §1"` holds no part: §2 reads the text as one
   token.
4. **What changes for the twin: nothing.** Its parser has always read the parts in §3's order, because §3's form said so
   before §17 did. That the reference took other orders was not something this specification told its reader.

## Item 2: a certificate does not name a clause that holds the claim

5. **How deep (settled).** §11 item 30 now says "neither a clause in whose block the claim stands", which could be read as
   the parent alone. §17 says "at any depth", and the later amendment governs.
6. **If only, or Unless too (settled).** §11 item 30 says "nor an If whose Otherwise holds it"; §17 says "An If, or an
   Unless". §17 governs.
7. **Which Otherwise clauses (settled).** "The Otherwise clauses that it absorbed" are the else-if arms (`Otherwise, if C`)
   as well as the last arm: §3 gives both forms the same attachment rule and calls both absorbed. A claim in the third arm
   is held by the If at the head of the chain, not only by the arm next to it.
8. **An If beside the chain (settled).** Two Ifs one after the other are two chains. A claim in the Otherwise of the second
   may name the first: that one did not absorb it.
9. **A clause inside an earlier arm (settled).** §17 says it stays a target. It need not have run: its counter is then 0,
   or what earlier turns of a loop left in it. So is an If with an Otherwise of its own inside an earlier arm.
10. **"The claim's own clause" of an inline claim (settled).** It is the clause in whose statement the claim is written
    (§11 item 18). `§1 If C, we claim that D, by the certificate of §1` names its own clause, which is not earlier, so it is
    `CERTIFICATE-TARGET` by the old condition; whether the clause also "holds" it is **not visible**.
11. **Other holders (settled, as far as visible).** A To that holds the claim is no target already by its kind.
    An agreement may still name a clause that holds the claim: §17 speaks of a certificate, and §11 item 31 lets an
    agreement name any earlier clause.
12. **Holding through a call (not visible).** A claim in a procedure's body is evaluated while the `Perform`, and every
    block round the `Perform`, is running, and §17's "holds" does not reach over a call. It need not: a call stands after
    the whole definition (§5), a To stands at the top level, so everything that runs round the call has a larger clause id
    than the claim and is not an earlier clause. ARGUED: with that, the clauses still running when a claim is evaluated and
    having a smaller id than the claim are exactly those that hold it, or are a To. So the rule refuses every target that
    has not ended, and none that has.
13. **Order (settled).** "Checked where the other conditions on the target are": in phase 6, after the claim's condition
    and before its premises (§13), and after `UNKNOWN-CLAUSE` for a reference to nothing. Among the conditions on one target
    the order is **not visible**, they have one code.

## Item 3: a literal too long for any run

14. **Is the `"<name>"` of a theorem a text literal? (open)** `by the theorem "N"` and `under the theorem "N"` hold a `str`
    token of §2, and §17 says "a text literal of more than 2^24 bytes". Against that: the rule in the body stands in §5
    under "Types", for literals that have a type; the heading of item 3 is "too long for any run", and a theorem's name
    never enters a run; and While's bound N is "an integer literal" (§3) that §5's rule for integer literals does not reach
    either (above 2^63−1 it is `FUEL`, not `LITERAL-RANGE`). **The twin's way: a name is not bounded.** Other way:
    `--alt text-names`, checked where the oracle is, after the certificate's target.
15. **A Text or a list as an item: that item's fault, or a fault of the common type? (open, though §17 leans)** Seen in
    `the list "a", y` with y undeclared. "Its items are checked first, in written order, then their common type": a Text has
    no common type with anything a list may hold, so the twin checks it with the common type, after every item
    (`UNDECLARED` here). For that way also: §14 item 9 gives a requirement to a part only when the phrase names that part's
    type, and `the list` names none. Other way (`--alt list-item-type`): §5's "a list holds Int, Fix, Float or Bool" is a
    requirement on each item, checked when the item is reached (`TYPE` here). It was open before §17 too; no earlier probe
    asked it.
16. **Is `a list of N copies of V` a "list literal"? (settled)** §4's bullet "List literals" speaks of the form in which `,`
    and `and` continue the list, which is `the list …`; `copies` is another form, whose N is any expression. So a written
    N of 2^24 + 1 is no compile refusal: it meets `LIST-TOO-LONG` in the run, and nothing where the clause does not run.
    The heading "too long for any run" taken alone could be read the other way.
17. **Number after the whole of the items (settled).** A wrong item behind the first item too many is still reported first:
    "its items are checked first". So the count is not a bound met while reading.
18. **Number before whoever uses the list (settled).** A part is checked completely before what comes after it (§13): the
    list's number comes before the declared name of its Let (`REDECLARED`), before the target of its Append, before "a rule
    is not a list", before a further operand; and after the variable of its Set.
19. **An Int item too large and a list too long (not visible).** Both are `LITERAL-RANGE`.
20. **Bytes (settled).** §17: "bytes, counted as §2 reads it (`""` is one byte)"; §5: Text is UTF-8 bytes. So é is two.
21. **Joined literals (settled).** `"…" followed by "…"` is a run's concatenation. No literal in it is too long, so it is
    `TEXT-TOO-LONG` in the run.
22. **Never run (settled).** A phase-6 refusal does not ask whether the clause can run: an arm that is never taken, a
    procedure that is never performed, a rule that is never used.
23. **What a Title or a Note holds (settled)** is free text, no literal.
24. **What changes for the twin.** It counted a list literal at run time and refused it `LIST-TOO-LONG`; no text can reach
    that now, so the test goes away. The bound of the run (`copies`, Append, `followed by`, Say) and the bound of a literal
    are one constant each, `LIST_MAX` and `TEXT_MAX` at the top of `twin.py`; `bound4.py` puts small values there.

## What I did not take up

- §16 (the four words, the two phrases) and the PREMISE-TARGET of 2026-12-06: the task keeps the twin at v0.4 for both.
- §14 items 6, 7 (parentheses) and 9 (the count of `copies`). The twin still follows the readings that §14 settled against
  it. That was so before this round (three lines of `probe_run.py --dir probes3 --check --settled` differ, before any
  change of mine as after). The task names §17 "and nothing else", so I report it and leave it. No probe of this round
  depends on one of the three.

## After the code (added when everything had run)

- Point 12, MEASURED on a sample: 926 random small programs (If, Unless, Otherwise, For, While, procedures and calls, up to
  four levels; seed 17) in which one claim names one earlier clause that the older conditions allow. With §17's test
  switched off in the twin, the named clause was still running at the claim's evaluations exactly when §17 says that it
  holds the claim: 166 did, 760 did not, no difference. The script was scratch and is not kept. It shows nothing about
  programs outside its shapes, and the running is the twin's.
- Point 4, MEASURED: the twin as it was before this round met every probe of item 1.
- `plants4.py`: 27 wrong readings of §17, each put into a copy of the twin, are each noticed by at least one case.

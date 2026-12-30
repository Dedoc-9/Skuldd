# §18 cases: expected outcomes and their working

Written by the clean-room twin's author from SPEC.md alone. The first 197 expectations were worked before the twin was changed for §18; the 25 marked *added* came later, each worked before it was run itself. The working stands with each. `python twin/probe_run.py --check --dir probes5` checks the twin against them, `--alts` the other readings. `expected.json` holds the same for a machine, with every event's payload. The points are those of `twin/NOTES-5.md`.

- **refused CODE** is a compile refusal, so there is no receipt.
- Otherwise: the receipt lines that do not depend on the law's seal, then the events: kind, clause id, what it holds (`#0` is the variable with number 0). How runs are counted stands at the head of `twin/make_probes5.py`.
- **basis** is the section that decides, or *twin reading* where none does; cases that an older section decides stand here as neighbours, so that §18 is seen to change nothing beside it.

## 18.1 A loop with one statement

### a-plain

The plain case.

```
§1 For each i from 1 to 3, say i.
```

- expected: `status COMPLETED`, output `1\n2\n3\n`, `events 6`, `ops 7`
- events: `A 1 #0 = 1`; `S 1 says 1`; `A 1 #0 = 2`; `S 1 says 2`; `A 1 #0 = 3`; `S 1 says 3`
- basis: §18.1 (18.1 items 1, 2)
- working: the For 1; a turn 1 and its Say 1: 3 times 2. All events name the loop's clause.

### a-let-each-turn

A Let as the statement; both names are free behind the clause.

```
§1 For each i from 1 to 2, let y be i times 2.
§2 Let y be 5.
§3 Let i be y.
```

- expected: `status COMPLETED`, no output, `events 6`, `ops 9`
- events: `A 1 #0 = 1`; `A 1 #1 = 2`; `A 1 #0 = 2`; `A 1 #1 = 4`; `A 2 #2 = 5`; `A 3 #3 = 5`
- basis: §18.1 (18.1 item 2, point 11)
- working: For 1; a turn 1, Let 1, times 1: 2 times 3; then two Lets: 1+6+2. Numbers: i 0, y 1 (one number for all turns), y 2, i 3.

### a-bounds

Bounds that are worked out once; a loop with no turn; the counter's name used again.

```
§1 Let xs be a list of 0 copies of 1.
§2 For each i from 1 plus 1 to the larger of 2 and 3, append i to xs.
§3 For each i from 2 to 1, say i.
§4 Say xs.
```

- expected: `status COMPLETED`, output `[2, 3]\n`, `events 6`, `ops 11`
- events: `A 1 #0 = []`; `A 2 #1 = 2`; `P 2 #0 gets 2`; `A 2 #1 = 3`; `P 2 #0 gets 3`; `S 4 says [2, 3]`
- basis: §18.1 (18.1 items 2, 3, point 4)
- working: Let 1, the list 1. For 1, plus 1, larger 1, two turns of 1 and Append 1: 7. The second For 1, no turn. Say 1. 2+7+1+1.

### a-claim-inline

A claim as the statement; then a certificate that names the loop.

```
§1 Let n be 3.
§2 For each i from 1 to 2, we claim that i is less than n, by the certificate of §1.
§3 We claim that true, by the certificate of §2.
```

- expected: `status COMPLETED`, no output, `events 6`, `ops 9`, `claim 0 2 2 2 2 1 1`, `claim 1 3 1 1 0 2 7`
- events: `A 1 #0 = 3`; `A 2 #1 = 1`; `C 2 claim 0 holds`; `A 2 #1 = 2`; `C 2 claim 0 holds`; `C 3 claim 1 holds`
- basis: §18.1 (18.1 item 2, §11 item 30, point 9)
- working: Let 1. For 1; a turn 1, claim 1, comparison 1: 1+6 = 7, which is the loop's cost counter. The last claim 1. The first claim's own clause is the loop (2): evaluated twice at cost 1 each. The loop is an earlier clause for §3 and holds another claim, not that one.

### a-claim-own-loop

The claim in the loop names the loop itself.

```
§1 For each i from 1 to 2, we claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §18.1 (18.1 item 2, §11 item 30, point 9)
- working: the claim's own clause is §1, which is not earlier than itself.

### a-must-fails

The statement refuses in the second turn.

```
§1 Say 0.
§2 For each i from 1 to 3, it must hold that i is less than 2.
```

- expected: `status REFUSED MUST-FAILED 2`, output `0\n`, `events 6`, `ops 8`
- events: `S 1 says 0`; `A 2 #0 = 1`; `M 2 must 0 holds`; `A 2 #0 = 2`; `M 2 must 0 fails`; `R 2 MUST-FAILED`
- basis: §18.1 (18.1 item 2, point 10)
- working: Say 1; For 1; two turns of 1, must 1, comparison 1. Refusal and events name the loop's clause.

### a-nested

The form in a procedure, in a loop in an If, and called from an Otherwise.

```
§1 To count, do the following.
§1.1 For each i from 1 to 2, say i.
§2 If true, do the following.
§2.1 For each i from 1 to 2, do the following.
§2.1.1 For each j from i to 2, say i times 10 plus j.
§3 If false, say 0.
§4 Otherwise, do the following.
§4.1 Count.
```

- expected: `status COMPLETED`, output `11\n12\n22\n1\n2\n`, `events 12`, `ops 25`
- events: `A 4 #1 = 1`; `A 5 #2 = 1`; `S 5 says 11`; `A 5 #2 = 2`; `S 5 says 12`; `A 4 #1 = 2`; `A 5 #2 = 2`; `S 5 says 22`; `A 2 #0 = 1`; `S 2 says 1`; `A 2 #0 = 2`; `S 2 says 2`
- basis: §18.1 (18.1 item 2, point 10)
- working: §2's arm 1, §2.1 1; i=1: 1, the inner loop 1, two turns of 1, Say 1, times 1, plus 1: 10; i=2: 1, 1, 4: 6. That is 18. §3's arm 1. The call 1, its loop 1, two turns of 2: 6. Clause ids: §1.1 2, §2.1 4, §2.1.1 5. Numbers: i 0 (in the procedure), i 1, j 2.

### a-children

A clause below the loop with a statement.

```
§1 For each i from 1 to 2, say i.
§1.1 Say 3.
```

- expected: refused **UNEXPECTED-CHILDREN**
- basis: §18.1 (18.1 item 1)
- working: the form has no children.

### a-unknown-procedure

An unknown procedure as the statement, behind an unknown bound.

```
§1 For each i from y to 2, go.
```

- expected: refused **UNKNOWN-PROCEDURE**
- basis: §18.1, §13 (18.1 item 1, §13, point 12)
- working: UNKNOWN-PROCEDURE is phase 3, over every statement of a clause, S too; UNDECLARED is phase 6.
- added after the first run, worked before it was run itself: the second pass over §18: whoever walks over the inline statements has to know S

### a-inline-otherwise

The If's `; otherwise` behind the statement.

```
§1 For each i from 1 to 2, say i; otherwise, say 3.
```

- expected: refused **SYNTAX**
- basis: §18.1 (18.1 item 1, point 7)
- working: the form ends with S.

### a-then

The If's `then` before the statement.

```
§1 For each i from 1 to 2, then say i.
```

- expected: refused **SYNTAX**
- basis: §18.1 (18.1 item 1, point 6)
- working: the form has no `then`; as a reserved word it begins no call either.

### a-loop-in-if

The loop itself where an inline statement is asked for.

```
§1 If true, for each i from 1 to 2, say i.
```

- expected: refused **SYNTAX**
- basis: §18.1 (18.1 item 1, §3, point 8)
- working: §3's list of inline statements has no loop, and §18 adds none.

### a-counter-read-only

The statement changes the counter.

```
§1 For each i from 1 to 2, increase i by 1.
```

- expected: refused **LOOP-VARIABLE**
- basis: §18.1 (18.1 item 2, §5)
- working: the counter is read-only in S as in a block.

### a-let-counter

The statement declares the counter's name.

```
§1 For each i from 1 to 2, let i be 3.
```

- expected: refused **REDECLARED**
- basis: §18.1 (18.1 item 2, §5, point 11)
- working: S's scope lies inside the counter's, where i is visible.
- added after the first run, worked before it was run itself: its plant was noticed for another reason only

### a-bounds-are-sums

A comparison as the upper bound.

```
§1 For each i from 1 to 2 is 2, say i.
```

- expected: refused **SYNTAX**
- basis: §3, §18.5 (18.5 item 1, §3, point 4)
- working: §3: the bounds are sums, and 18.5 item 1 counts them among the places below a part, though §18's grammar writes E, an expression. Read so, `2 is 2` would be the bound, and TYPE.
- added after the first run, worked before it was run itself: the second pass over §18: the grammar's E misleads here, and no case showed it

### a-order-bound-first

A bound that is no Int, a counter that is visible already, an unknown name in S.

```
§1 Let i be 1.
§2 For each i from 1 to 2.5, say y.
```

- expected: refused **TYPE**
- basis: §18.1 (18.1 item 3, point 12)
- working: A, B, the counter, S: B is the first fault.

### a-order-counter-before-s

The same with good bounds.

```
§1 Let i be 1.
§2 For each i from 1 to 2, say y.
```

- expected: refused **REDECLARED**
- basis: §18.1 (18.1 item 3, point 12)
- working: the counter before S.

### a-nesting-16

The form as the sixteenth loop.

```
§1 For each i1 from 1 to 1, do the following.
§1.1 For each i2 from 1 to 1, do the following.
§1.1.1 For each i3 from 1 to 1, do the following.
§1.1.1.1 For each i4 from 1 to 1, do the following.
§1.1.1.1.1 For each i5 from 1 to 1, do the following.
§1.1.1.1.1.1 For each i6 from 1 to 1, do the following.
§1.1.1.1.1.1.1 For each i7 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1 For each i8 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1 For each i9 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1 For each i10 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1 For each i11 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1 For each i12 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1 For each i13 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i14 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i15 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each j from 1 to 1, say 1.
```

- expected: `status COMPLETED`, output `1\n`, `events 17`, `ops 33`
- events: `A 1 #0 = 1`; `A 2 #1 = 1`; `A 3 #2 = 1`; `A 4 #3 = 1`; `A 5 #4 = 1`; `A 6 #5 = 1`; `…`; `A 12 #11 = 1`; `A 13 #12 = 1`; `A 14 #13 = 1`; `A 15 #14 = 1`; `A 16 #15 = 1`; `S 16 says 1`
- basis: §18.1, §12 (18.1 item 3, §12)
- working: 16 loops of one turn, 2 each, and the Say 1. Sixteen are allowed.

### a-nesting-17

The form as the seventeenth loop, its first bound an unknown name.

```
§1 For each i1 from 1 to 1, do the following.
§1.1 For each i2 from 1 to 1, do the following.
§1.1.1 For each i3 from 1 to 1, do the following.
§1.1.1.1 For each i4 from 1 to 1, do the following.
§1.1.1.1.1 For each i5 from 1 to 1, do the following.
§1.1.1.1.1.1 For each i6 from 1 to 1, do the following.
§1.1.1.1.1.1.1 For each i7 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1 For each i8 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1 For each i9 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1 For each i10 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1 For each i11 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1 For each i12 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1 For each i13 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i14 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i15 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i16 from 1 to 1, do the following.
§1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each j from y to 1, say 1.
```

- expected: refused **LOOP-NESTING**
- basis: §18.1, §12 (18.1 item 3, §12, §14 item 8, point 12)
- working: the loop's place is checked before its bounds.

### a-tree-62

A statement whose expression is 62 levels deep.

```
§1 For each i from 1 to 1, say 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus  … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: `status COMPLETED`, output `62\n`, `events 2`, `ops 64`
- events: `A 1 #0 = 1`; `S 1 says 62`
- basis: §18.1, §13 (18.1 item 3, point 13)
- working: the loop is level 1, S 2, the 62 terms 62 more: 64, allowed. For 1, turn 1, Say 1, 61 additions.

### a-tree-63

One term more.

```
§1 For each i from 1 to 1, say 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus  … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.1, §13 (18.1 item 3, point 13)
- working: 65 levels.

## 18.2 A loop over a list

### b-plain

With a statement, over whole numbers and over truth values.

```
§1 Let xs be the list 3, 1 and 2.
§2 For each x in xs, say x.
§3 Let bs be the list true, false.
§4 For each b in bs, say not b.
```

- expected: `status COMPLETED`, output `3\n1\n2\nfalse\ntrue\n`, `events 12`, `ops 18`
- events: `A 1 #0 = [3, 1, 2]`; `A 2 #1 = 3`; `S 2 says 3`; `A 2 #1 = 1`; `S 2 says 1`; `A 2 #1 = 2`; `S 2 says 2`; `A 3 #2 = true, false`; `A 4 #3 = true`; `S 4 says false`; `A 4 #3 = false`; `S 4 says true`
- basis: §18.2 (18.2 items 1, 2, 4)
- working: Let 1, the list 1. The loop 1, an item 1 and its Say 1: 7. Let 2. The loop 1, an item 1, Say 1, not 1: 7. Sum 18.

### b-block

With a block, `the` before both names, over Fix; then over an empty list.

```
§1 Let xs be the list 2.5, 0.5.
§2 For each the x in the xs, do the following.
§2.1 Let y be x times 2.
§2.2 Say y.
§3 Let none be a list of 0 copies of 1.
§4 For each x in none, say x.
```

- expected: `status COMPLETED`, output `5.0\n1.0\n`, `events 8`, `ops 16`
- events: `A 1 #0 = [5/2, 1/2] fixed`; `A 2 #1 = 5/2 fixed`; `A 3 #2 = 5.0 fixed`; `S 4 says 5.0`; `A 2 #1 = 1/2 fixed`; `A 3 #2 = 1.0 fixed`; `S 4 says 1.0`; `A 5 #3 = []`
- basis: §18.2 (18.2 items 1, 2, 4)
- working: Let 2. The loop 1; an item 1, Let 1, the 2 promoted 1, times 1, Say 1: 11. Let 2. The empty loop 1. Sum 16. x has the items' type.

### b-floats

Over Floats.

```
§1 Let fs be the list 1.5 as a float, 2 as a float.
§2 For each f in fs, say f.
```

- expected: `status COMPLETED`, output `1.5\n2.0\n`, `events 5`, `ops 9`
- events: `A 1 #0 = [1.5, 2.0] float`; `A 2 #1 = 1.5 float`; `S 2 says 1.5`; `A 2 #1 = 2.0 float`; `S 2 says 2.0`
- basis: §18.2 (18.2 items 2, 4)
- working: Let 1, two conversions, the list 1; the loop 1, an item 1, Say 1: 4 + 1 + 2 times 2.
- added after the first run, worked before it was run itself: the last look over the list of cases: no loop over Floats

### b-snapshot-append

The body appends to the list.

```
§1 Let xs be the list 1, 2.
§2 For each x in xs, append x times 10 to xs.
§3 Say xs.
```

- expected: `status COMPLETED`, output `[1, 2, 10, 20]\n`, `events 6`, `ops 10`
- events: `A 1 #0 = [1, 2]`; `A 2 #1 = 1`; `P 2 #0 gets 10`; `A 2 #1 = 2`; `P 2 #0 gets 20`; `S 3 says [1, 2, 10, 20]`
- basis: §18.2 (18.2 item 2, point 16)
- working: Let 2; the loop 1, two items of 1, Append 1, times 1: 7; Say 1. The appended items do not come.

### b-snapshot-set-item

The body sets an item that has not come yet.

```
§1 Let xs be the list 1, 2, 3.
§2 For each x in xs, do the following.
§2.1 Set item 3 of xs to 9.
§2.2 Say x.
```

- expected: `status COMPLETED`, output `1\n2\n3\n`, `events 10`, `ops 12`
- events: `A 1 #0 = [1, 2, 3]`; `A 2 #1 = 1`; `E 3 #0 item 3 = 9`; `S 4 says 1`; `A 2 #1 = 2`; `E 3 #0 item 3 = 9`; `S 4 says 2`; `A 2 #1 = 3`; `E 3 #0 item 3 = 9`; `S 4 says 3`
- basis: §18.2 (18.2 item 2, point 16)
- working: Let 2; the loop 1, three items of 1, Set 1, Say 1: 10. The third item is 3 as it was, not 9.

### b-snapshot-remove

The body removes the items.

```
§1 Let xs be the list 1, 2, 3.
§2 For each x in xs, remove the last item of xs.
§3 Say the length of xs.
```

- expected: `status COMPLETED`, output `0\n`, `events 8`, `ops 11`
- events: `A 1 #0 = [1, 2, 3]`; `A 2 #1 = 1`; `Q 2 #0 has 2 left`; `A 2 #1 = 2`; `Q 2 #0 has 1 left`; `A 2 #1 = 3`; `Q 2 #0 has 0 left`; `S 3 says 0`
- basis: §18.2 (18.2 item 2, point 16)
- working: Let 2; the loop 1, three items of 1, Remove 1: 7; Say 1, length 1. All three turns take place.

### b-unknown-procedure

An unknown procedure as the statement, behind an unknown list.

```
§1 For each x in y, go.
```

- expected: refused **UNKNOWN-PROCEDURE**
- basis: §18.2, §13 (18.2 item 1, §13, point 18)
- working: as in 18.1: phase 3 before phase 6.
- added after the first run, worked before it was run itself: the second pass over §18, as a-unknown-procedure

### b-names-in

`in` as the name of the item, then as the name of the list.

```
§1 Let xs be the list 4, 5.
§2 For each in in xs, say in.
§3 Let in be the list 7.
§4 For each x in in, say x.
```

- expected: `status COMPLETED`, output `4\n5\n7\n`, `events 8`, `ops 12`
- events: `A 1 #0 = [4, 5]`; `A 2 #1 = 4`; `S 2 says 4`; `A 2 #1 = 5`; `S 2 says 5`; `A 3 #2 = [7]`; `A 4 #3 = 7`; `S 4 says 7`
- basis: §18.2 (18.2 item 1, point 14)
- working: no word becomes reserved; the word after X decides. Let 2, loop 1+4, Let 2, loop 1+2.

### b-in-from

A text of today: a counter named `in`.

```
§1 For each in from 1 to 2, do the following.
§1.1 Say in.
```

- expected: `status COMPLETED`, output `1\n2\n`, `events 4`, `ops 5`
- events: `A 1 #0 = 1`; `S 2 says 1`; `A 1 #0 = 2`; `S 2 says 2`
- basis: §3 (18.2 item 1, §3, point 14)
- working: the word after X is `from`: the loop of §3. For 1, two turns of 2.

### b-literal-list

A list literal where the list's name is asked for.

```
§1 For each x in the list 1, 2, say x.
```

- expected: refused **SYNTAX**
- basis: §18.2 (18.2 item 1, point 15)
- working: L is a name; `list` is reserved.

### b-empty-block

`do the following` with nothing below.

```
§1 Let xs be the list 1.
§2 For each x in xs, do the following.
```

- expected: refused **EMPTY-BLOCK**
- basis: §18.2 (18.2 item 1)
- working: the first form must have children.

### b-children

A clause below the loop with a statement.

```
§1 Let xs be the list 1.
§2 For each x in xs, say x.
§2.1 Say 3.
```

- expected: refused **UNEXPECTED-CHILDREN**
- basis: §18.2 (18.2 item 1)
- working: "the second none".
- added after the first run, worked before it was run itself: the second pass over §18: only the loop of 18.1 had this case

### b-rule-name

A rule's name as the list.

```
§1 Define r as 1.
§2 For each x in r, say x.
```

- expected: refused **UNDECLARED**
- basis: §18.2 (18.2 item 3, point 19)
- working: a rule is no variable (§13, item 48).

### b-list-before-name

The item's name visible already, the list unknown.

```
§1 Let x be 1.
§2 For each x in y, say 1.
```

- expected: refused **UNDECLARED**
- basis: §18.2 (18.2 item 3, point 18)
- working: L is checked before X, though X is written first.

### b-type-before-name

One name for both, and it is no list.

```
§1 Let x be 1.
§2 For each x in x, say 1.
```

- expected: refused **TYPE**
- basis: §18.2 (18.2 item 3, point 18)
- working: L: a variable that is no list. X's fault would come after it.

### b-name-before-body

The list's own name as the item's, and an unknown name in S.

```
§1 Let xs be the list 1.
§2 For each xs in xs, say y.
```

- expected: refused **REDECLARED**
- basis: §18.2 (18.2 item 3, point 18)
- working: L is good; then X; S comes last.

### b-read-only

The statement increases the item.

```
§1 Let xs be the list 1.
§2 For each x in xs, increase x by 1.
```

- expected: refused **LOOP-VARIABLE**
- basis: §18.2 (18.2 item 2, 18.10, point 17)
- working: X is as a counter is.

### b-append-to-item

The statement appends to the item.

```
§1 Let xs be the list 1.
§2 For each x in xs, append 1 to x.
```

- expected: refused **TYPE**
- basis: §18.2, §13 (18.2 item 2, §13, point 17)
- working: §13's ruling on a counter: Append and Remove on it are TYPE, not LOOP-VARIABLE.

### b-nesting-17

The seventeenth loop, over an unknown list; the first of the sixteen round it goes over a list too.

```
§1 Let xs be the list 1.
§2 For each x in xs, do the following.
§2.1 For each i2 from 1 to 1, do the following.
§2.1.1 For each i3 from 1 to 1, do the following.
§2.1.1.1 For each i4 from 1 to 1, do the following.
§2.1.1.1.1 For each i5 from 1 to 1, do the following.
§2.1.1.1.1.1 For each i6 from 1 to 1, do the following.
§2.1.1.1.1.1.1 For each i7 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1 For each i8 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1 For each i9 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1.1 For each i10 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1.1.1 For each i11 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1.1.1.1 For each i12 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1.1.1.1.1 For each i13 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i14 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i15 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i16 from 1 to 1, do the following.
§2.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each z in y, say 1.
```

- expected: refused **LOOP-NESTING**
- basis: §18.2, §12 (18.2 items 1, 3, §12)
- working: a loop over a list counts like any other, round others and inside them, and its place is checked before L.

### b-tree-63

A statement whose expression is 63 levels deep.

```
§1 Let xs be the list 1.
§2 For each x in xs, say 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.2, §13 (18.2 item 1, 18.1 item 3, point 13)
- working: the loop 1, S 2, 63 below it: 65, as in 18.1.
- added after the first run, worked before it was run itself: the third pass over §18: S's depth was asked for the loop of 18.1 only

### b-refusal

The statement refuses at the second item.

```
§1 Let xs be the list 3, 0.
§2 For each x in xs, say 6 divided by x.
```

- expected: `status REFUSED DIVISION-BY-ZERO 2`, output `2\n`, `events 5`, `ops 9`
- events: `A 1 #0 = [3, 0]`; `A 2 #1 = 3`; `S 2 says 2`; `A 2 #1 = 0`; `R 2 DIVISION-BY-ZERO`
- basis: §18.2 (18.2 item 4, point 20)
- working: Let 2; the loop 1; two items of 1, Say 1, division 1. The refusal names the loop's clause.

## 18.3 The sum of a list

### c-plain

Alone, with a conversion behind it, inside a sum.

```
§1 Let xs be the list 3, 1, 2.
§2 Say the sum of the items of xs.
§3 Say the sum of the items of the xs as a float.
§4 Say the sum of the items of xs plus the length of xs.
```

- expected: `status COMPLETED`, output `6\n6.0\n9\n`, `events 4`, `ops 20`
- events: `A 1 #0 = [3, 1, 2]`; `S 2 says 6`; `S 3 says 6.0`; `S 4 says 9`
- basis: §18.3 (18.3 items 1, 5, point 26)
- working: Let 2. The sum is 1 and 3 additions: 4. Say 1+4; Say 1+4 and the conversion 1; Say 1+4, length 1, plus 1. 2+5+6+7.

### c-empty

Of empty lists of whole and of fixed numbers.

```
§1 Let xs be a list of 0 copies of 1.
§2 Let ys be a list of 0 copies of 1.5.
§3 Say the sum of the items of xs.
§4 Say the sum of the items of ys.
```

- expected: `status COMPLETED`, output `0\n0.0\n`, `events 4`, `ops 8`
- events: `A 1 #0 = []`; `A 2 #1 = [] fixed`; `S 3 says 0`; `S 4 says 0.0`
- basis: §18.3 (18.3 item 3)
- working: each Let 2, each Say 1 and the sum 1. 0 of the items' type.

### c-floats

The Float -0.0 alone; and an order of additions that shows.

```
§1 Decimals are floats.
§2 Let zs be the list -0.0.
§3 Say item 1 of zs.
§4 Say the sum of the items of zs.
§5 Let fs be the list 9007199254740992.0, 1.0, 1.0.
§6 Say the sum of the items of fs.
```

- expected: `status COMPLETED`, output `-0.0\n0.0\n9007199254740992.0\n`, `events 5`, `ops 15`
- events: `A 2 #0 = [-0.0] float`; `S 3 says -0.0`; `S 4 says 0.0`; `A 5 #1 = [9007199254740992.0, 1.0, 1.0] float`; `S 6 says 9007199254740992.0`
- basis: §18.3 (18.3 item 3, point 28)
- working: 0.0 + -0.0 is 0.0. 2^53 + 1 lies between two Floats and goes to the even one, 2^53, twice; an exact sum would give ...994. Let 1, minus 1, list 1; Say 1, item 1; Say 1, sum 1+1; Let 2; Say 1, sum 1+3. 3+2+3+2+5.

### c-overflow

An overflow at the second item, though all three together would fit.

```
§1 Let xs be the list 9223372036854775807, 1, -1.
§2 Say the sum of the items of xs.
```

- expected: `status REFUSED OVERFLOW 2`, no output, `events 2`, `ops 7`
- events: `A 1 #0 = [9223372036854775807, 1, -1]`; `R 2 OVERFLOW`
- basis: §18.3 (18.3 item 3, point 28, point 29)
- working: Let 1, the minus 1, the list 1. Say 1, the sum 1, the first addition 1, the second 1, refused there. 3+4.

### c-and-three

A trap: `and 3` behind the list's name.

```
§1 Let xs be the list 1, 2.
§2 Say the sum of the items of xs and 3.
```

- expected: refused **TYPE**
- basis: §18.3 (18.3 item 1, point 25)
- working: the form ends with xs; `and` joins two truth values, and neither is one.

### c-old-items-name

A text of today: the sum of a variable named `items` and 1.

```
§1 Let items be 4.
§2 Say the sum of the items and 1.
```

- expected: `status COMPLETED`, output `5\n`, `events 2`, `ops 3`
- events: `A 1 #0 = 4`; `S 2 says 5`
- basis: §4 (18.3 item 2, point 23)
- working: no `of` behind `the items`: the phrase of §4. Let 1, Say 1, sum 1.

### c-rule-items

A rule named `items` beside the form.

```
§1 Define items of n as n times 2.
§2 Say the sum of (the items of 3) and 4.
§3 Say the sum of items of 3 and 4.
§4 Say the product of the items of 3 and 4.
§5 Let xs be the list 1, 2.
§6 Say the sum of the items of xs.
```

- expected: `status COMPLETED`, output `10\n10\n24\n3\n`, `events 5`, `ops 18`
- events: `S 2 says 10`; `S 3 says 10`; `S 4 says 24`; `A 5 #1 = [1, 2]`; `S 6 says 3`
- basis: §18.3 (18.3 item 2, 18.8, points 23, 24)
- working: §2 to §4: Say 1, the use 1, times 1, sum or product 1. The words are `the items of`, so without the second `the`, and behind `product`, it is the rule. §5 2. §6: Say 1, sum 1+2; the form, though the rule exists. 4+4+4+2+4. The rule's n has number 0, xs 1.

### c-rule-items-bare

The rule without its parentheses.

```
§1 Define items of n as n times 2.
§2 Say the sum of the items of 3 and 4.
```

- expected: refused **SYNTAX**
- basis: §18.3 (18.3 item 2, point 24)
- working: it is the form, and 3 is no name.

### c-items-capital

A rule named `Items`, with a capital letter.

```
§1 Define Items of n as n times 2.
§2 Say the sum of the Items of 3 and 4.
```

- expected: refused **SYNTAX**
- basis: twin reading (18.3 item 2, §2, point 3)
- working: §2: keywords match case-insensitively, and here the word is one.
- other reading (`--alt items-as-spelled`): it runs, if only `items` spelled so is the form's word → `status COMPLETED`, output `10\n`, `events 1`, `ops 4`

### c-rule-name

A rule's name as the list.

```
§1 Define r as 1.
§2 Say the sum of the items of r.
```

- expected: refused **UNDECLARED**
- basis: §18.3 (18.3 item 4, 18.2 item 3)
- working: L as in 18.2: a rule is no variable.

### c-literal-list

A list literal where the name is asked for.

```
§1 Say the sum of the items of the list 1, 2.
```

- expected: refused **SYNTAX**
- basis: §18.3 (18.3 item 1, point 27)
- working: "L is the name of a list of numbers."
- added after the first run, worked before it was run itself: its plant was missed

### c-truth-values

A list of truth values.

```
§1 Let bs be the list true, false.
§2 Say the sum of the items of bs.
```

- expected: refused **TYPE**
- basis: §18.3 (18.3 item 4)
- working: it is a list, but not of numbers.

### c-in-an-index

The form as the N of `item N of X`, without parentheses.

```
§1 Let xs be the list 1, 1.
§2 Let ys be the list 7, 8, 9.
§3 Say item the sum of the items of xs of ys.
```

- expected: `status COMPLETED`, output `8\n`, `events 3`, `ops 9`
- events: `A 1 #0 = [1, 1]`; `A 2 #1 = [7, 8, 9]`; `S 3 says 8`
- basis: §18.3 (18.3 item 1, point 88)
- working: a name takes no `of` there, but this `of` is the form's. Two Lets of 2; Say 1, sum 1+2, item 1.

### c-nesting-24

The form at the twenty-fourth place.

```
§1 Let xs be the list 1, 2.
§2 Say (((((((((((((((((((((((the sum of the items of xs))))))))))))))))))))))).
```

- expected: `status COMPLETED`, output `3\n`, `events 2`, `ops 6`
- events: `A 1 #0 = [1, 2]`; `S 2 says 3`
- basis: §18.3, §13 (18.3 item 1, §13, point 30)
- working: 23 parentheses and one atom: 24. Read as `the sum of` over `the items` it would be 25. 2+1+3.

### c-nesting-25

One parenthesis more.

```
§1 Let xs be the list 1, 2.
§2 Say ((((((((((((((((((((((((the sum of the items of xs)))))))))))))))))))))))).
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.3, §13 (18.3 item 1, §13, point 30)
- working: 25.

### c-tree-63

The form as the first of 63 terms.

```
§1 Let xs be the list 1, 2.
§2 Say the sum of the items of xs plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: `status COMPLETED`, output `65\n`, `events 2`, `ops 68`
- events: `A 1 #0 = [1, 2]`; `S 2 says 65`
- basis: §18.3, §13 (18.3 item 1, §14 item 7, point 30)
- working: Say 1, 62 additions, the form: 64 levels, for L is part of its node; as a node of its own it would be the 65th. Let 2; Say 1, sum 1+2, 62 additions.
- added after the first run, worked before it was run itself: the third pass over §18: `L is part of its node` had no case

## 18.4 A value by cases

### d-three-ways

The first, the second and the last value; a value that is itself an `or`.

```
§1 Let a be 1 if true, 2 if true, otherwise 3.
§2 Let b be 1 if false, 2 if true, otherwise 3.
§3 Let c be 1 if false, 2 if false, otherwise 3.
§4 Let d be a is 1 or b is 9 if c is 3, otherwise false.
§5 Say a times 100 plus b times 10 plus c followed by d.
```

- expected: `status COMPLETED`, output `123true\n`, `events 5`, `ops 19`
- events: `A 1 #0 = 1`; `A 2 #1 = 2`; `A 3 #2 = 3`; `A 4 #3 = true`; `S 5 says 123true`
- basis: §18.4 (18.4 items 1, 2, 5, point 33)
- working: §1: Let 1, one condition asked 1. §2, §3: Let 1, two asked 2. §4: Let 1, asked 1, its comparison 1, the value: comparison 1, or 1. §5: Say 1, two times, two plus, one joining. 2+3+3+5+6.

### d-lazy

Divisions by zero in values and conditions that are not reached.

```
§1 Let x be 1 divided by 0 if false, otherwise 2 plus 3.
§2 Let y be 1 if true, 2 if 1 divided by 0 is 1, otherwise 1 divided by 0.
§3 Say x plus y.
```

- expected: `status COMPLETED`, output `6\n`, `events 3`, `ops 7`
- events: `A 1 #0 = 5`; `A 2 #1 = 1`; `S 3 says 6`
- basis: §18.4 (18.4 item 2, point 41)
- working: Let 1, asked 1, plus 1; Let 1, asked 1; Say 1, plus 1.

### d-refusal-in-condition

The second condition refuses.

```
§1 Let x be 1 if false, 2 if 1 divided by 0 is 1, otherwise 3.
```

- expected: `status REFUSED DIVISION-BY-ZERO 1`, no output, `events 1`, `ops 4`
- events: `R 1 DIVISION-BY-ZERO`
- basis: §18.4 (18.4 item 5, point 40)
- working: Let 1, asked 1, asked 1, division 1.

### d-set-promotes

A Set of a fixed variable to one of two whole numbers.

```
§1 Let x be 1.5.
§2 Set x to 1 if false, otherwise 2.
§3 Say x.
```

- expected: `status COMPLETED`, output `2.0\n`, `events 3`, `ops 5`
- events: `A 1 #0 = 3/2 fixed`; `A 2 #0 = 2.0 fixed`; `S 3 says 2.0`
- basis: §18.4 (18.4 items 3, 5, point 40)
- working: Let 1; Set 1, asked 1, the promotion of the chosen value 1; Say 1.

### d-mixed-types

A whole number beside a fixed one.

```
§1 Let fee be 0 if true, otherwise 2.50.
```

- expected: refused **TYPE**
- basis: §18.4 (18.4 item 3, 18.10, point 39)
- working: no promotion between the values; 18.10's own example.

### d-list-goes-on

18.9's lists.

```
§1 Let ok be true.
§2 Let ys be the list 1, 2 if ok, otherwise the list 4.
§3 Say ys.
```

- expected: `status COMPLETED`, output `[1, 2]\n`, `events 3`, `ops 5`
- events: `A 1 #0 = true`; `A 2 #1 = [1, 2]`; `S 3 says [1, 2]`
- basis: §18.4 (18.4 item 3, 18.9, point 35)
- working: the list goes on over its comma and ends before `if`. Let 1; Let 1, asked 1, the list 1; Say 1.

### d-condition-swallows

A trap: a condition that ends with a list literal.

```
§1 Let s be "[1]".
§2 Let t be "a" if s is "" followed by the list 1, "b" if true, otherwise "c".
```

- expected: refused **SYNTAX**
- basis: §11 item 34 (18.4 item 1, §11 item 34, point 35)
- working: the list goes on over the comma before a text, so "b" is its second item; then an `if` stands where a comma must.

### d-condition-parentheses

The same with the list in parentheses.

```
§1 Let s be "[1]".
§2 Let t be "a" if s is "" followed by (the list 1), "b" if true, otherwise "c".
§3 Say t.
```

- expected: `status COMPLETED`, output `a\n`, `events 3`, `ops 7`
- events: `A 1 #0 = "[1]"`; `A 2 #1 = "a"`; `S 3 says a`
- basis: §18.4 (18.4 item 1, point 35)
- working: Let 1; Let 1, asked 1, the list 1, joined 1, compared 1; Say 1.

### d-inline-if

18.4's own If, once with its arm and once with its otherwise.

```
§1 Let x be 0.
§2 If x is 0, set x to 1 if x is 5, otherwise 2; otherwise, set x to 3.
§3 If x is 0, set x to 1 if x is 5, otherwise 2; otherwise, set x to 3.
§4 Say x.
```

- expected: `status COMPLETED`, output `3\n`, `events 4`, `ops 10`
- events: `A 1 #0 = 0`; `A 2 #0 = 2`; `A 3 #0 = 3`; `S 4 says 3`
- basis: §18.4 (18.4 item 8, point 32)
- working: Let 1. §2: arm 1, comparison 1, Set 1, asked 1, comparison 1. §3: arm 1, comparison 1, false; Set 1. Say 1.

### d-otherwise-clause

The form in an Otherwise clause.

```
§1 If false, say 1.
§2 Otherwise, let y be 1 if false, otherwise 2.
```

- expected: `status COMPLETED`, no output, `events 1`, `ops 3`
- events: `A 2 #0 = 2`
- basis: §18.4 (18.4 item 1, §11 item 18, point 36)
- working: §1's arm 1; Let 1, asked 1. The event names the Otherwise clause.

### d-comma-behind-otherwise

A comma behind `otherwise`.

```
§1 Let x be 1 if true, otherwise, 2.
```

- expected: refused **SYNTAX**
- basis: §18.4 (18.4 item 1, point 32)
- working: "No comma stands behind `otherwise`."

### d-semicolon

An If whose Set has a case and no `otherwise` of its own.

```
§1 Let x be 1.
§2 If true, set x to 1 if true; otherwise, set x to 2.
```

- expected: refused **SYNTAX**
- basis: §18.4 (18.4 items 1, 8, point 32)
- working: behind the case a comma must stand; the semicolon belongs to the If and comes too early.

### d-semicolon-in-let

A semicolon before `otherwise`.

```
§1 Let x be 1 if true; otherwise 2.
```

- expected: refused **SYNTAX**
- basis: §18.4 (18.4 item 1, point 32)
- working: the form has a comma there.
- added after the first run, worked before it was run itself: its plant was missed: the text above has a comma behind `otherwise` too

### d-lists-of-two-types

A list of whole and a list of fixed numbers.

```
§1 Let xs be the list 1 if true, otherwise the list 2.5.
```

- expected: refused **TYPE**
- basis: §18.4 (18.4 item 3, point 39)
- working: two types as they are written; no promotion between the values.
- added after the first run, worked before it was run itself: the second pass over §18: "a value may be a list" had no refused neighbour

### d-otherwise-chain

A second case behind `otherwise`.

```
§1 Let x be 1 if false, otherwise 2 if true, otherwise 3.
```

- expected: refused **SYNTAX**
- basis: §18.4 (18.4 item 1, point 34)
- working: behind `otherwise` stands an E, no new V.

### d-set-item

The form behind `Set item`.

```
§1 Let xs be the list 1.
§2 Set item 1 of xs to 1 if true, otherwise 2.
```

- expected: refused **SYNTAX**
- basis: §18.4 (18.4 item 1, point 37)
- working: named in item 1 among the places that take none.

### d-say

The form behind Say.

```
§1 Say 1 if true, otherwise 2.
```

- expected: refused **SYNTAX**
- basis: §18.4 (18.4 item 1, point 37)
- working: named in item 1.

### d-parentheses

The form inside parentheses.

```
§1 Let x be (1 if true, otherwise 2).
```

- expected: refused **SYNTAX**
- basis: §18.4 (18.4 item 1, point 37)
- working: "a value inside another" takes none.

### d-define

The form as a rule's definition.

```
§1 Define r as 1 if true, otherwise 2.
§2 Say r.
```

- expected: refused **SYNTAX**
- basis: §18.4 (18.4 item 1, point 37)
- working: named in item 1.

### d-order-condition-first

A condition that is no truth value, then an unknown value.

```
§1 Let x be 1 if 2, y if true, otherwise 3.
```

- expected: refused **TYPE**
- basis: §18.4 (18.4 item 4, point 38)
- working: the condition's type is checked at that condition, before the next value.

### d-order-value-type

A second value of another type, with an unknown condition.

```
§1 Let x be 1 if true, 2.5 if y, otherwise 3.
```

- expected: refused **TYPE**
- basis: §18.4 (18.4 item 4, point 38)
- working: that a value has the first one's type is checked at that value, before its condition.

### d-order-set-fit-last

Texts for a whole-number variable, with an unknown condition.

```
§1 Let x be 1.
§2 Set x to "a" if y, otherwise "b".
```

- expected: refused **UNDECLARED**
- basis: §18.4 (18.4 item 3, §13, point 38)
- working: whether the value fits x is asked when the whole form has its type.

### d-order-counter-first

A Set of a counter, with a condition that is no truth value.

```
§1 For each i from 1 to 2, set i to 1 if 2, otherwise 3.
```

- expected: refused **LOOP-VARIABLE**
- basis: §18.4 (18.4 item 4, §11 item 29, point 38)
- working: Set checks its variable before its value.

### d-not-chosen-is-checked

A literal too large in a value that no run reaches.

```
§1 Let x be 1 if true, otherwise 9223372036854775808.
```

- expected: refused **LITERAL-RANGE**
- basis: §18.4 (18.4 item 4, point 41)
- working: all parts are compiled.

### d-tree-62

A first value 62 levels deep.

```
§1 Let x be 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plu … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 if true, otherwise 1.
```

- expected: `status COMPLETED`, no output, `events 1`, `ops 63`
- events: `A 1 #0 = 62`
- basis: §18.4, §13 (18.4 item 6, point 42)
- working: Let 1, the form 1, 62: 64, allowed. Let 1, asked 1, 61 additions.

### d-tree-63

One term more.

```
§1 Let x be 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plu … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 if true, otherwise 1.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.4, §13 (18.4 item 6, point 42)
- working: 65 levels; without the form a Let may hold 63.

### d-nesting-24

A first value whose number is the twenty-fourth atom.

```
§1 Let x be (((((((((((((((((((((((1))))))))))))))))))))))) if true, otherwise 2.
```

- expected: `status COMPLETED`, no output, `events 1`, `ops 2`
- events: `A 1 #0 = 1`
- basis: §18.4, §13 (18.4 item 6, §13, point 42)
- working: 23 parentheses and the 1: 24. The form itself is no atom position. Let 1, asked 1.
- added after the first run, worked before it was run itself: the third pass over §18: `the form is no atom position` had no case

### d-hundred-cases

A hundred cases.

```
§1 Let x be 1 if false, 2 if false, 3 if false, 4 if false, 5 if false, 6 if fal … e, 97 if false, 98 if false, 99 if false, 100 if false, otherwise 101.
```

- expected: `status COMPLETED`, no output, `events 1`, `ops 101`
- events: `A 1 #0 = 101`
- basis: §18.4, §13 (18.4 item 6)
- working: one node, however many cases. Let 1, a hundred asked.

## 18.5 A number as a text with N decimals

### e-table

The rows of the table that run, and two more Fix.

```
§1 Say 1250 divided by 100 to 2 decimals.
§2 Say 2 divided by 3 to 2 decimals.
§3 Say -1 divided by 8 to 2 decimals.
§4 Say 0.125 to 2 decimals.
§5 Say 7 to 1 decimals.
§6 Say the quotient of 7 by 2 to 1 decimals.
§7 Say 2.675 to 2 decimals.
§8 Say 0.95 to 1 decimals.
```

- expected: `status COMPLETED`, output `12.50\n0.67\n-0.13\n0.13\n7.0\n3.0\n2.68\n0.9\n`, `events 8`, `ops 21`
- events: `S 1 says 12.50`; `S 2 says 0.67`; `S 3 says -0.13`; `S 4 says 0.13`; `S 5 says 7.0`; `S 6 says 3.0`; `S 7 says 2.68`; `S 8 says 0.9`
- basis: §18.5 (18.5's table, 18.5 item 4, point 49)
- working: Say 1, the text 1; the division 1 in §1 to §3, the minus 1 in §3, the quotient 1 in §6: 3, 3, 4, 2, 2, 3, 2, 2. The Fix 2.675 is 11489037517/2^32, above 2.675 (11489037516.8), so 2.68; the Fix 0.95 is 4080218931/2^32, below 0.95 (4080218931.2), so 0.9.

### e-table-refused

The table's row with a division inside a sum.

```
§1 Say 1 plus 1 divided by 3 to 2 decimals.
```

- expected: `status REFUSED INEXACT-DIVISION 1`, no output, `events 1`, `ops 2`
- events: `R 1 INEXACT-DIVISION`
- basis: §18.5 (18.5 item 7, point 51)
- working: the outermost construct is the sum; the division in it is today's. Say 1, division 1.

### e-ties-and-carries

Halves go away from zero on both sides; a carry through the point.

```
§1 Say 1 divided by 4 to 1 decimals.
§2 Say 3 divided by 4 to 1 decimals.
§3 Say -5 divided by 4 to 1 decimals.
§4 Say 1 divided by -8 to 2 decimals.
§5 Say -3 divided by -8 to 2 decimals.
§6 Say 999 divided by 1000 to 2 decimals.
§7 Say 9.96 to 1 decimals.
§8 Say -999 divided by 1000 to 2 decimals.
```

- expected: `status COMPLETED`, output `0.3\n0.8\n-1.3\n-0.13\n0.38\n1.00\n10.0\n-1.00\n`, `events 8`, `ops 28`
- events: `S 1 says 0.3`; `S 2 says 0.8`; `S 3 says -1.3`; `S 4 says -0.13`; `S 5 says 0.38`; `S 6 says 1.00`; `S 7 says 10.0`; `S 8 says -1.00`
- basis: §18.5 (18.5 items 4, 5, 7, points 49, 50)
- working: 0.25, 0.75, -1.25, -0.125, 0.375, 0.999, 9.9599999999627…, -0.999. Say, division, text: 3, and 1 for each minus: 3, 3, 4, 4, 5, 3; §7 has no division: 2; §8 4.

### e-near-ties

Just below and above a half; and the same quotient of whole numbers and of a Fix.

```
§1 Say 1249999999 divided by 10000000000 to 2 decimals.
§2 Say 1250000001 divided by 10000000000 to 2 decimals.
§3 Say 1 divided by 2000000000 to 9 decimals.
§4 Say 1.0 divided by 2000000000 to 9 decimals.
§5 Say 1 divided by 4.0 to 1 decimals.
```

- expected: `status COMPLETED`, output `0.12\n0.13\n0.000000001\n0.000000000\n0.3\n`, `events 5`, `ops 17`
- events: `S 1 says 0.12`; `S 2 says 0.13`; `S 3 says 0.000000001`; `S 4 says 0.000000000`; `S 5 says 0.3`
- basis: §18.5 (18.5 items 4, 7, point 52)
- working: 0.1249999999 and 0.1250000001. 0.0000000005 is a half at the ninth place. As a Fix it is 2^32/2000000000 = 2.147 rounded to 2, that is 2/2^32 = 0.00000000046…, below the half. 1/4.0 is the Fix 0.25. 3, 3, 3, and with one promotion 4, 4.

### e-floats

Floats as they are stored; the Float -0.0.

```
§1 Decimals are floats.
§2 Say 2.675 to 2 decimals.
§3 Say 0.25 to 1 decimals.
§4 Say 1.005 to 2 decimals.
§5 Say 100000000000000000000000.0 to 1 decimals.
§6 Say -0.0 to 2 decimals.
§7 Say -0.0.
```

- expected: `status COMPLETED`, output `2.67\n0.3\n1.00\n99999999999999991611392.0\n0.00\n-0.0\n`, `events 6`, `ops 13`
- events: `S 2 says 2.67`; `S 3 says 0.3`; `S 4 says 1.00`; `S 5 says 99999999999999991611392.0`; `S 6 says 0.00`; `S 7 says -0.0`
- basis: §18.5 (18.5 items 4, 5, 18.5's table, points 49, 50)
- working: 2.67499999999999982…, 0.25, 1.00499999999999989…; 10^23 = 2^23 * 5^23 lies half way between two Floats, the even one is 99999999999999991611392. Say 1, text 1; §6 and §7 one minus.

### e-sign-of-zero

Results whose digits are all 0, and neighbours that keep a sign.

```
§1 Say -0.001 to 2 decimals.
§2 Say -0.006 to 2 decimals.
§3 Say -1 divided by 200 to 2 decimals.
§4 Say -1 divided by 201 to 2 decimals.
§5 Say 0 divided by -5 to 2 decimals.
```

- expected: `status COMPLETED`, output `0.00\n-0.01\n-0.01\n0.00\n0.00\n`, `events 5`, `ops 18`
- events: `S 1 says 0.00`; `S 2 says -0.01`; `S 3 says -0.01`; `S 4 says 0.00`; `S 5 says 0.00`
- basis: §18.5 (18.5 item 5, point 50)
- working: -0.005 is a half and goes to -0.01; -1/201 = -0.004975… goes to 0. Say, minus, text: 3, 3; with the division 4, 4, 4.

### e-extremes

The smallest whole number, alone and divided by -1; nothing overflows.

```
§1 Let low be -9223372036854775807 minus 1.
§2 Say low to 1 decimals.
§3 Say low divided by -1 to 2 decimals.
§4 Say 9223372036854775807 divided by 9223372036854775807 to 9 decimals.
```

- expected: `status COMPLETED`, output `-9223372036854775808.0\n9223372036854775808.00\n1.000000000\n`, `events 4`, `ops 12`
- events: `A 1 #0 = -9223372036854775808`; `S 2 says -9223372036854775808.0`; `S 3 says 9223372036854775808.00`; `S 4 says 1.000000000`
- basis: §18.5 (18.5 item 7, point 52)
- working: 2^63 is no whole number of the language, but the text is made of the exact quotient. Let 1, minus 1, minus 1; Say 1, text 1; Say 1, minus 1, division 1, text 1; Say 1, division 1, text 1.

### e-division-by-zero

A whole number divided by 0.

```
§1 Say 5 divided by 0 to 2 decimals.
```

- expected: `status REFUSED DIVISION-BY-ZERO 1`, no output, `events 1`, `ops 2`
- events: `R 1 DIVISION-BY-ZERO`
- basis: twin reading (18.5 items 7, 9, §11 G4, point 54)
- working: Say 1, the division 1, which refuses; the text's 1 is never reached.
- other reading (`--alt quotient-refused-late`): the digits are made in one step behind both counts → `status REFUSED DIVISION-BY-ZERO 1`, no output, `events 1`, `ops 3`

### e-infinity

An infinity.

```
§1 Decimals are floats.
§2 Say 1.0 divided by 0.0.
§3 Say 1.0 divided by 0.0 to 2 decimals.
```

- expected: `status REFUSED NOT-FINITE 3`, output `Infinity\n`, `events 2`, `ops 5`
- events: `S 2 says Infinity`; `R 3 NOT-FINITE`
- basis: §18.5 (18.5 items 6, 9, point 55)
- working: Say 1, division 1; Say 1, division 1, the text 1 and the refusal behind it.

### e-nan

A NaN.

```
§1 Decimals are floats.
§2 Say 0.0 divided by 0.0 to 1 decimals.
```

- expected: `status REFUSED NOT-FINITE 2`, no output, `events 1`, `ops 3`
- events: `R 2 NOT-FINITE`
- basis: §18.5 (18.5 items 6, 9, point 55)
- working: Say 1, division 1, text 1.

### e-outermost

Divisions that stand on top.

```
§1 Let a be 7.
§2 Let b be 3.
§3 Say a times 2 divided by b to 2 decimals.
§4 Say ((a divided by b)) to 2 decimals.
§5 Say -a divided by b to 2 decimals.
§6 Say the negation of a divided by b to 2 decimals.
§7 Say a / b to 2 decimals.
§8 Say (a divided by b to 2 decimals).
§9 Say 6 divided by 3 divided by 4 to 2 decimals.
```

- expected: `status COMPLETED`, output `4.67\n2.33\n-2.33\n-2.33\n2.33\n2.33\n0.50\n`, `events 9`, `ops 27`
- events: `A 1 #0 = 7`; `A 2 #1 = 3`; `S 3 says 4.67`; `S 4 says 2.33`; `S 5 says -2.33`; `S 6 says -2.33`; `S 7 says 2.33`; `S 8 says 2.33`; `S 9 says 0.50`
- basis: §18.5 (18.5 item 7, points 51, 58)
- working: 14/3, 7/3, -7/3, -7/3, 7/3, 7/3 and 2/4. Two Lets; Say, division, text: 3; one more each for the times, the minus, the negation and the first division of §9, which is exact: 2+4+3+4+4+3+3+4.

### e-minus-outside

The minus outside the parentheses.

```
§1 Say -(1 divided by 3) to 2 decimals.
```

- expected: `status REFUSED INEXACT-DIVISION 1`, no output, `events 1`, `ops 2`
- events: `R 1 INEXACT-DIVISION`
- basis: §18.5 (18.5 item 7, point 51)
- working: the outermost construct is the minus. Say 1, division 1.

### e-first-of-two

Two divisions, the first not exact.

```
§1 Say 1 divided by 3 divided by 2 to 2 decimals.
```

- expected: `status REFUSED INEXACT-DIVISION 1`, no output, `events 1`, `ops 2`
- events: `R 1 INEXACT-DIVISION`
- basis: §18.5 (18.5 item 7, point 51)
- working: (1/3)/2: the first division is A, "one inside E". Say 1, division 1.

### e-converted-division

A conversion on top of the division.

```
§1 Say (1 divided by 3) as a fixed to 2 decimals.
```

- expected: `status REFUSED INEXACT-DIVISION 1`, no output, `events 1`, `ops 2`
- events: `R 1 INEXACT-DIVISION`
- basis: §18.5 (18.5 item 7, point 51)
- working: the outermost construct is the conversion. Say 1, division 1.

### e-reach

How far the form reaches.

```
§1 Say 1 plus 2 to 1 decimals.
§2 Say "a" followed by 1 plus 2 to 1 decimals.
§3 Say 5 to 1 decimals followed by 6 to 2 decimals followed by 7.
§4 Say 5 to 1 decimals is "5.0".
§5 Say "5.0" is 5 to 1 decimals and not 5 to 1 decimals is "5.00".
§6 Say the larger of 1 and 2 to 1 decimals.
```

- expected: `status COMPLETED`, output `3.0\na3.0\n5.06.007\ntrue\ntrue\n2.0\n`, `events 6`, `ops 25`
- events: `S 1 says 3.0`; `S 2 says a3.0`; `S 3 says 5.06.007`; `S 4 says true`; `S 5 says true`; `S 6 says 2.0`
- basis: §18.5 (18.5 item 1, points 43, 60)
- working: §1: Say, plus, text. §2: the same and one joining. §3: Say, two texts, two joinings. §4: Say, text, comparison. §5: Say, text, comparison, and, text, comparison, not. §6: Say, larger, text. 3+4+5+3+7+3.

### e-set

Two `to` in one Set.

```
§1 Let t be "".
§2 Set t to 3 to 2 decimals.
§3 Say t.
```

- expected: `status COMPLETED`, output `3.00\n`, `events 3`, `ops 4`
- events: `A 1 #0 = ""`; `A 2 #0 = "3.00"`; `S 3 says 3.00`
- basis: §18.5 (18.5 item 1, point 44)
- working: the first `to` is Set's, the second the form's. Let 1; Set 1, text 1; Say 1.
- added after the first run, worked before it was run itself: the second pass over §18: the only two `to` that can stand in a text that runs

### e-append

Two `to` in one Append.

```
§1 Let xs be the list 1.
§2 Append 2 to 2 decimals to xs.
```

- expected: refused **TYPE**
- basis: §18.5 (18.5 item 1, point 44)
- working: the first `to` is the form's, the second Append's: a Text for a list of whole numbers.

### e-loop-bound

The form as a loop's bound without parentheses.

```
§1 For each i from 1 to 2 decimals, say i.
```

- expected: refused **SYNTAX**
- basis: §18.5 (18.5 item 1, point 44)
- working: the bounds are 1 and 2; `decimals` is left over.

### e-loop-bound-upper

The form as the upper bound without parentheses.

```
§1 For each i from 1 to 2 to 2 decimals, say i.
```

- expected: refused **SYNTAX**
- basis: §18.5 (18.5 item 1, point 44)
- working: the bounds are 1 and 2; the second `to` is left over.
- added after the first run, worked before it was run itself: its plant was missed: with the text above both readings end in SYNTAX

### e-list-item

The form as a list's item without parentheses.

```
§1 Say the list 1 to 2 decimals, 3.
```

- expected: refused **SYNTAX**
- basis: §18.5 (18.5 item 1, point 44)
- working: the list ends before `to`, the form takes the whole sum, which is the list, and the comma is left over.
- added after the first run, worked before it was run itself: the second pass over §18: of the three places named only two had a case

### e-operand

The form as an operand without parentheses.

```
§1 Say the sum of 1 to 2 decimals and 3.
```

- expected: refused **SYNTAX**
- basis: §18.5 (18.5 item 1)
- working: behind the first operand of `the sum of` an `and` must stand.

### e-twice

The form twice.

```
§1 Say 1 to 2 decimals to 1 decimals.
```

- expected: refused **SYNTAX**
- basis: §18.5 (18.5 item 1, point 48)
- working: "A part takes it once."

### e-n-zero

No decimals.

```
§1 Say 1 to 0 decimals.
```

- expected: refused **LITERAL-RANGE**
- basis: §18.5 (18.5 item 3, point 46)
- working: N is from 1 to 9.

### e-n-ten

Ten decimals.

```
§1 Say 1 to 10 decimals.
```

- expected: refused **LITERAL-RANGE**
- basis: §18.5 (18.5 item 3, point 46)
- working: N is from 1 to 9.

### e-n-with-a-point

N with a point, behind an unknown name.

```
§1 Say y to 2.0 decimals.
```

- expected: refused **SYNTAX**
- basis: §18.5 (18.5 item 3, point 45)
- working: SYNTAX is phase 3, before UNDECLARED.

### e-n-zero-in-front

N written 02.

```
§1 Say 1 to 02 decimals.
```

- expected: `status COMPLETED`, output `1.00\n`, `events 1`, `ops 2`
- events: `S 1 says 1.00`
- basis: twin reading (18.5 item 3, point 47)
- working: 02 is the number 2, as everywhere. Say 1, text 1.
- other reading (`--alt n-one-digit`): as written it is none of 1 to 9 → refused **LITERAL-RANGE**

### e-order-type-before-n

A text for E, and no decimals.

```
§1 Say "a" to 0 decimals.
```

- expected: refused **TYPE**
- basis: §18.5 (18.5 item 8, point 56)
- working: E, then that it is a number, then N.

### e-order-n-before-next

No decimals, then an unknown name.

```
§1 Say 1 to 0 decimals followed by y.
```

- expected: refused **LITERAL-RANGE**
- basis: §18.5 (18.5 item 8, §13, point 56)
- working: the first part completely before the second.

### e-tree-62

An E 62 levels deep.

```
§1 Say 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 p … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 to 1 decimals.
```

- expected: `status COMPLETED`, output `62.0\n`, `events 1`, `ops 63`
- events: `S 1 says 62.0`
- basis: §18.5, §13 (18.5 item 10)
- working: Say 1, the form 1, 62: 64, allowed. Say 1, 61 additions, text 1.

### e-tree-63

One term more.

```
§1 Say 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 p … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 to 1 decimals.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.5, §13 (18.5 item 10)
- working: 65 levels.

### e-tree-division-62

A division of whole numbers whose A is 62 levels deep.

```
§1 Say 1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 …  1 times 1 times 1 times 1 times 1 times 1 divided by 2 to 1 decimals.
```

- expected: `status COMPLETED`, output `0.5\n`, `events 1`, `ops 64`
- events: `S 1 says 0.5`
- basis: §18.5, §13 (18.5 item 10, point 57)
- working: in case 7 one node stands over A and B: 1, 1, 62. With a level for the division it would be 65. Say 1, 61 products, division 1, text 1.

### e-tree-division-63

One factor more.

```
§1 Say 1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 …  1 times 1 times 1 times 1 times 1 times 1 divided by 2 to 1 decimals.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.5, §13 (18.5 item 10, point 57)
- working: 65 levels.

### e-tree-division-fixed

The same depth with a Fix on top of A.

```
§1 Say 1.0 times 1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 times …  1 times 1 times 1 times 1 times 1 times 1 divided by 2 to 1 decimals.
```

- expected: `status COMPLETED`, output `0.5\n`, `events 1`, `ops 126`
- events: `S 1 says 0.5`
- basis: twin reading (18.5 item 10, §14 item 7, point 57)
- working: the parse cannot know the types: one node over A and B wherever the outermost construct is written as a division. Say 1; 61 products, each with a promotion: 122; the 2 promoted 1, division 1, text 1.
- other reading (`--alt decimals-over-division`): a node over E and the division's own below it: 65 levels → refused **EXPRESSION-DEPTH**

### e-tree-parentheses

Parentheses round the whole of the deep division.

```
§1 Say (1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 times 1 times  … 1 times 1 times 1 times 1 times 1 times 1 divided by 2) to 1 decimals.
```

- expected: `status COMPLETED`, output `0.5\n`, `events 1`, `ops 64`
- events: `S 1 says 0.5`
- basis: §18.5, §14 (18.5 item 7, §14 item 7, point 58)
- working: they change nothing: 64 levels still. (24 nested atoms are far off.) Counted as before.

### e-nesting-24

E at the twenty-fourth place.

```
§1 Say (((((((((((((((((((((((1))))))))))))))))))))))) to 2 decimals.
```

- expected: `status COMPLETED`, output `1.00\n`, `events 1`, `ops 2`
- events: `S 1 says 1.00`
- basis: §18.5, §13 (18.5 item 3, §13, point 59)
- working: 23 parentheses and the 1. Neither the form nor N is an atom. Say 1, text 1.

## 18.6 A procedure with values

### f-example

The section's own example.

```
§1 To bill the item with the text name, quantity and price, do the following.
§1.1 Say name followed by ": " followed by quantity followed by " at " followed by price.
§2 Bill the item with "Coffee", quantity: 3 and price: 280.
```

- expected: `status COMPLETED`, output `Coffee: 3 at 280\n`, `events 4`, `ops 9`
- events: `A 3 #0 = "Coffee"`; `A 3 #1 = 3`; `A 3 #2 = 280`; `S 2 says Coffee: 3 at 280`
- basis: §18.6 (18.6's example, 18.6 item 5)
- working: the call 1, three values of 1; Say 1, five parts joined 4. The values' events name the call's clause, the Say its own.

### f-callers-names

A caller's variable of the same name; the bare name and Perform.

```
§1 To double with n, do the following.
§1.1 Say n times 2.
§2 Let n be 5.
§3 Double with n plus 1.
§4 Perform double with n.
§5 Say n.
```

- expected: `status COMPLETED`, output `12\n10\n5\n`, `events 6`, `ops 11`
- events: `A 3 #1 = 5`; `A 4 #0 = 6`; `S 2 says 12`; `A 5 #0 = 5`; `S 2 says 10`; `S 6 says 5`
- basis: §18.6 (18.6 items 3, 5, points 69, 75)
- working: Let 1. §3: call 1, value 1, plus 1, Say 1, times 1. §4: call 1, value 1, Say 1, times 1. Say 1. The value's n has number 0, the Let's 1, and it stays 5.

### f-all-kinds

The five kinds, two promotions, an `and` in parentheses.

```
§1 To show with the integer a, the fixed b, the float c, the truth value d and the text e, do the following.
§1.1 Say a followed by " " followed by b followed by " " followed by c followed by " " followed by d followed by " " followed by e.
§2 Show with a: 1, b: 2, c: 3, (true and false) and e: "x".
```

- expected: `status COMPLETED`, output `1 2.0 3.0 false x\n`, `events 6`, `ops 18`
- events: `A 3 #0 = 1`; `A 3 #1 = 2.0 fixed`; `A 3 #2 = 3.0 float`; `A 3 #3 = false`; `A 3 #4 = "x"`; `S 2 says 1 2.0 3.0 false x`
- basis: §18.6 (18.6 items 1, 5, §5, points 62, 76)
- working: call 1; a 1; b 1 and promoted 1; c 1 and promoted 1; d 1 and its `and` 1; e 1: 9. Say 1, nine parts joined 8. The numbers are one group of three and are named; the one truth value need not be.

### f-second-value-refuses

The first value is stored before the second is worked out.

```
§1 To go with a and b, do the following.
§1.1 Say a.
§2 Go with a: 1 and b: 1 divided by 0.
```

- expected: `status REFUSED DIVISION-BY-ZERO 3`, no output, `events 2`, `ops 4`
- events: `A 3 #0 = 1`; `R 3 DIVISION-BY-ZERO`
- basis: §18.6 (18.6 item 5, point 74)
- working: call 1, a 1, b 1, division 1. The refusal names the call.

### f-promotion-refuses

A whole number too large for a fixed one.

```
§1 To go with the fixed x, do the following.
§1.1 Say x.
§2 Go with 3000000000.
```

- expected: `status REFUSED OVERFLOW 3`, no output, `events 1`, `ops 3`
- events: `R 3 OVERFLOW`
- basis: §18.6 (18.6 item 5, §5)
- working: 3000000000 is over 2^31. Call 1, value 1, promotion 1, refused there; no event A.

### f-inline

Calls in both arms of an If and in an Otherwise clause.

```
§1 To show with n, do the following.
§1.1 Say n.
§2 If true, show with 1; otherwise, show with 2.
§3 If false, say 0.
§4 Otherwise, show with 3.
```

- expected: `status COMPLETED`, output `1\n3\n`, `events 4`, `ops 8`
- events: `A 3 #0 = 1`; `S 2 says 1`; `A 5 #0 = 3`; `S 2 says 3`
- basis: §18.6 (18.6 item 5, §11 item 18, point 74)
- working: §2: arm 1, call 1, value 1, Say 1. §3: arm 1; §4: call 1, value 1, Say 1. The value of §4 names clause 5, the arm's own.

### f-call-in-a-body

A procedure that hands its value on.

```
§1 To show with the text line, do the following.
§1.1 Say line.
§2 To greet with the text name, do the following.
§2.1 Show with "Hello " followed by name.
§3 Greet with "Ada".
```

- expected: `status COMPLETED`, output `Hello Ada\n`, `events 3`, `ops 6`
- events: `A 5 #1 = "Ada"`; `A 4 #0 = "Hello Ada"`; `S 2 says Hello Ada`
- basis: §18.6 (18.6 items 3, 5)
- working: call 1, value 1; call 1, value 1, joined 1; Say 1. The inner value names §2.1, clause 4.

### f-with-in-names

Names that begin with `with`, a value named `with`, a value named as its procedure.

```
§1 To with care, do the following.
§1.1 Say 1.
§2 To pay with with, do the following.
§2.1 Say with.
§3 To with with n, do the following.
§3.1 Say n.
§4 To go with go, do the following.
§4.1 Say go.
§5 With care.
§6 With with 3.
§7 Pay with with: 4.
§8 Go with 5.
```

- expected: `status COMPLETED`, output `1\n3\n4\n5\n`, `events 7`, `ops 11`
- events: `S 2 says 1`; `A 10 #1 = 3`; `S 6 says 3`; `A 11 #0 = 4`; `S 4 says 4`; `A 12 #2 = 5`; `S 8 says 5`
- basis: §18.6 (18.6 items 1, 2, 3, 8, 18.7 item 1, points 61, 67)
- working: the name ends at the first `with` behind its first word: "with care", "pay", "with", "go". §5 2; the others call 1, value 1, Say 1. Procedure "go" is defined when its body ends, so its value may be named go. (§2 stands before §3, else its value would have the name of a procedure already defined.)

### f-with-and-no-name

`with` and no value's name.

```
§1 To pay with, do the following.
§1.1 Say 1.
```

- expected: refused **SYNTAX**
- basis: §18.6 (18.6 item 1, point 61)
- working: "one at least". Today it is a procedure named "pay with".

### f-text-and-truth-as-names

`text` and `truth` as names, then `text` as both.

```
§1 To add with text, truth and n, do the following.
§1.1 Say text plus truth plus n.
§2 To show with the text text, do the following.
§2.1 Say text.
§3 Add with text: 1, truth: 2 and n: 3.
§4 Show with "a".
```

- expected: `status COMPLETED`, output `6\na\n`, `events 6`, `ops 10`
- events: `A 5 #0 = 1`; `A 5 #1 = 2`; `A 5 #2 = 3`; `S 2 says 6`; `A 6 #3 = "a"`; `S 4 says a`
- basis: §18.6 (18.6 item 1, point 62)
- working: behind the first `text` stands a comma, behind `truth` an `and`: three whole numbers. Call 1, three values, Say 1, two additions; call 1, value 1, Say 1.

### f-kind-for-one-name

A trap: a kind holds for its own name only.

```
§1 To show with the fixed width and height, do the following.
§1.1 Say height.
§2 Show with width: 1.5 and height: 2.5.
```

- expected: refused **TYPE**
- basis: §18.6 (18.6 item 1, point 63)
- working: height is a whole number, and 2.5 does not fit.

### f-the-behind-the-kind

`the` once more behind the kind.

```
§1 To show with the integer the n, do the following.
§1.1 Say n.
§2 Show with 4.
```

- expected: `status COMPLETED`, output `4\n`, `events 2`, `ops 3`
- events: `A 3 #0 = 4`; `S 2 says 4`
- basis: twin reading (18.6 item 1, §11 item 26, point 5)
- working: X is an identifier with `the` before it where item 26 allows it, and it allows it at any identifier position. Call, value, Say.
- other reading (`--alt kind-bare-name`): the grammar's own `the` is the only one → refused **SYNTAX**

### f-the-the

`the` twice before a name without a kind.

```
§1 To show with the the n, do the following.
§1.1 Say n.
§2 Show with 4.
```

- expected: refused **SYNTAX**
- basis: §4 (18.6 item 1, §4, point 5)
- working: §4: `the` is a filler only where the next word is not reserved, and `the` is.

### f-call-two-ands

Three values joined by two `and`s.

```
§1 To add with a, b and c, do the following.
§1.1 Say a.
§2 Add with a: 1 and b: 2 and c: 3.
```

- expected: refused **SYNTAX**
- basis: §18.6 (18.6 item 2, point 65)
- working: `h ("," h)* ["and" h]`: the second `and` is left over.

### f-definition-comma-and

A comma before the `and` of the definition.

```
§1 To add with a, and b, do the following.
§1.1 Say a.
```

- expected: refused **SYNTAX**
- basis: §18.6 (18.6 item 1, point 64)
- working: `p ("," p)* ["and" p]`.

### f-and-of-the-sum

18.9's sum in a value; then a list in parentheses.

```
§1 To bill the item with the text name, quantity and price, do the following.
§1.1 Say name followed by " " followed by quantity times price.
§2 Bill the item with "x", quantity: the sum of 1 and 2 and price: 3.
§3 Bill the item with "x" followed by (the list 1, 2), quantity: 2 and price: 3.
```

- expected: `status COMPLETED`, output `x 9\nx[1, 2] 6\n`, `events 8`, `ops 19`
- events: `A 3 #0 = "x"`; `A 3 #1 = 3`; `A 3 #2 = 3`; `S 2 says x 9`; `A 4 #0 = "x[1, 2]"`; `A 4 #1 = 2`; `A 4 #2 = 3`; `S 2 says x[1, 2] 6`
- basis: §18.6 (18.6 item 2, 18.9, point 65)
- working: §2: call 1, values 3, the sum 1; Say 1, times 1, joined 2. §3: call 1, values 3, the list 1, joined 1; the Say 4 again. 9+10.

### f-list-swallows-a-name

A trap: a list literal before the next value's name.

```
§1 To show with the text line and price, do the following.
§1.1 Say line.
§2 Show with "x" followed by the list 1, 2 and price: 3.
```

- expected: refused **SYNTAX**
- basis: §11 item 34 (18.6 item 2, §11 item 34, point 66)
- working: the list goes on over `and` before a word that is not reserved, so price is its third item, and the `:` is left over.

### f-and-is-two-values

A trap: `true and false` for one truth value.

```
§1 To check with the truth value ok, do the following.
§1.1 Say ok.
§2 Check with true and false.
```

- expected: refused **VALUE-COUNT**
- basis: §18.6 (18.6 items 2, 4, point 65)
- working: an `and` between values divides them; as a condition it stands in parentheses.

### f-comparison

A comparison as a value without parentheses.

```
§1 To check with the truth value ok, do the following.
§1.1 Say ok.
§2 Check with 1 is 1.
```

- expected: refused **SYNTAX**
- basis: §18.6 (18.6 item 2)
- working: a value is a `cat`; `is` is left over.

### f-visible-name

A value named as a variable before it, and an unknown name in the body.

```
§1 Let n be 1.
§2 To show with n, do the following.
§2.1 Say y.
```

- expected: refused **REDECLARED**
- basis: §18.6 (18.6 items 3, 4, points 67, 71)
- working: the values before the body.

### f-name-of-a-later-rule

A value named as a rule defined further on.

```
§1 To show with r, do the following.
§1.1 Say r.
§2 Define r as 1.
```

- expected: refused **REDECLARED**
- basis: §18.6 (18.6 item 3, §11 item 47, point 67)
- working: rules are collected first, wherever they stand.

### f-name-of-a-procedure

A value named as an earlier procedure, in other letters.

```
§1 To go, do the following.
§1.1 Say 1.
§2 To show with Go, do the following.
§2.1 Say 2.
```

- expected: refused **REDECLARED**
- basis: §18.6 (18.6 item 3, §13, point 67)
- working: a procedure's name is compared lowercased.

### f-one-name-twice

Two values of one name.

```
§1 To go with n and n, do the following.
§1.1 Say 1.
```

- expected: refused **REDECLARED**
- basis: §18.6 (18.6 item 3, 18.6 item 5, point 68)
- working: "as in a Let": the second Let of a name is.

### f-body-sets-it

The body sets a value.

```
§1 To go with n, do the following.
§1.1 Set n to 2.
```

- expected: refused **LOOP-VARIABLE**
- basis: §18.6 (18.6 item 3, point 69)
- working: read-only, as a counter is.

### f-let-in-the-body

The body declares a value's name.

```
§1 To go with n, do the following.
§1.1 Let n be 2.
```

- expected: refused **REDECLARED**
- basis: §18.6 (18.6 item 3, point 69)
- working: the name is seen in the body.
- added after the first run, worked before it was run itself: its plant was missed

### f-one-name-two-counts

A second procedure of the same name, with a value.

```
§1 To go, do the following.
§1.1 Say 1.
§2 To go with n, do the following.
§2.1 Say n.
```

- expected: refused **REDECLARED**
- basis: §18.6, §13 (18.6 item 4, §13, point 73)
- working: both are named "go": the name ends before `with`. Nothing chooses by the number of values.
- added after the first run, worked before it was run itself: its plant was missed

### f-list-is-no-value

A list handed over.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 Let xs be the list 1.
§3 Go with xs.
```

- expected: refused **TYPE**
- basis: §18.6 (18.6 item 1, point 76)
- working: "A list is no value."
- added after the first run, worked before it was run itself: the second pass over §18: the sentence had no case

### f-numbers

Numbers of values, of the body's names, of later ones; commas alone between the values.

```
§1 To go with a, b, do the following.
§1.1 Let c be a plus b.
§1.2 Say c.
§2 Let d be 1.
§3 Go with a: d, b: 2.
```

- expected: `status COMPLETED`, output `3\n`, `events 5`, `ops 7`
- events: `A 4 #3 = 1`; `A 5 #0 = 1`; `A 5 #1 = 2`; `A 2 #2 = 3`; `S 3 says 3`
- basis: §18.6 (18.6 items 1, 3, point 70)
- working: a 0, b 1, c 2, d 3. Let 1; call 1, two values; Let 1, plus 1; Say 1.

### f-order-place-first

A To inside an If, its value's name visible already.

```
§1 Let n be 1.
§2 If true, do the following.
§2.1 To go with n, do the following.
§2.1.1 Say n.
```

- expected: refused **PROCEDURE-PLACE**
- basis: §18.6 (18.6 item 4, §13, point 71)
- working: a To checks its place first.

### f-procedure-name

A To with a value whose name is a statement word.

```
§1 To say with n, do the following.
§1.1 Say n.
```

- expected: refused **PROCEDURE-NAME**
- basis: §18.6, §11 (18.6 item 1, §3, §11 item 20)
- working: the name is what stands before `with`: "say", a reserved word.
- added after the first run, worked before it was run itself: the last look over the list of cases: no line with values asked for this code

### f-unknown-procedure

An unknown name in the first clause, then a call with a value of a procedure that nobody defines.

```
§1 Say z.
§2 Fly with y.
```

- expected: refused **UNKNOWN-PROCEDURE**
- basis: §18.6, §13 (18.6 items 2, 4, §13, point 72)
- working: that the procedure is known is phase 3, over the whole text; `z` and `y` are phase 6.
- added after the first run, worked before it was run itself: the last look over the list of cases: no line with values asked for this code

### f-unknown-after-syntax

The same with a value that does not parse.

```
§1 Fly with 1 plus.
```

- expected: refused **SYNTAX**
- basis: §18.6, §13 (18.6 item 2, §13)
- working: §13: UNKNOWN-PROCEDURE "only once the whole clause has parsed"; the values are part of the clause.
- added after the first run, worked before it was run itself: as f-unknown-procedure

### f-order-definition-first

A call before the definition, with one value too many.

```
§1 Go with 1 and 2.
§2 To go with n, do the following.
§2.1 Say n.
```

- expected: refused **PERFORM-BEFORE-DEFINITION**
- basis: §18.6 (18.6 item 4, point 72)
- working: the name before the number of values. (That both are numbers without names would be VALUE-NAME, later still.)

### f-one-too-many

Two values for one name, the second unknown.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 Go with 1 and y.
```

- expected: refused **VALUE-COUNT**
- basis: §18.6 (18.6 item 4, point 72)
- working: the number before the values.

### f-none-given

A call without values.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 Go.
```

- expected: refused **VALUE-COUNT**
- basis: §18.6 (18.6 item 4)
- working: "also where one side has none".

### f-none-wanted

A value, an unknown name, for a procedure without values.

```
§1 To go, do the following.
§1.1 Say 1.
§2 Go with y.
```

- expected: refused **VALUE-COUNT**
- basis: §18.6 (18.6 item 4)
- working: "also where one side has none".

### f-order-value-by-value

A first value that does not fit, a second that is unknown.

```
§1 To go with the text a and b, do the following.
§1.1 Say a.
§2 Go with 1 and y.
```

- expected: refused **TYPE**
- basis: §18.6 (18.6 item 4, 18.7 item 2, points 72, 81)
- working: each value and whether it fits, one after the other. One text and one number: no names are asked for.

### f-tree-63

A value 63 levels deep.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 Go with 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: `status COMPLETED`, output `63\n`, `events 2`, `ops 65`
- events: `A 3 #0 = 63`; `S 2 says 63`
- basis: §18.6, §13 (18.6 item 6, point 77)
- working: the call 1, its value below it 63: 64, allowed. Call 1, value 1, 62 additions, Say 1.

### f-tree-64

One term more.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 Go with 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.6, §13 (18.6 item 6, point 77)
- working: 65 levels.

### f-premise

Premises that name calls with values, one of them later; a certificate of a call.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 Go with 1.
§3 We claim that true, by the certificate of §2, given §2 and §4.
§4 Go with 2.
```

- expected: `status COMPLETED`, output `1\n2\n`, `events 5`, `ops 7`, `claim 0 4 1 1 0 3 3`
- events: `A 3 #0 = 1`; `S 2 says 1`; `C 4 claim 0 holds`; `A 5 #0 = 2`; `S 2 says 2`
- basis: §18.6 (18.6 item 7, §11 items 30, 32, point 78)
- working: a call 1, its value 1, its Say 1: 3, the certificate's cost. The claim 1. 3+1+3. The claim refers to clause 3.

### f-premise-no-values

A premise that names a call without values.

```
§1 To go, do the following.
§1.1 Say 1.
§2 Go.
§3 We claim that true, given §2.
```

- expected: refused **PREMISE-TARGET**
- basis: §18.6 (18.6 item 7, point 78)
- working: "as today".

### f-premise-inline

A premise that names an If with a call with values in it.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 If true, go with 1.
§3 We claim that true, given §2.
```

- expected: refused **PREMISE-TARGET**
- basis: §18.6, §13 (18.6 item 7, §13, point 78)
- working: the clause's own statement is an If (§13: "whatever it holds inline").

### f-today-refused

A text of today that is refused now.

```
§1 To pay with care, do the following.
§1.1 Say 1.
§2 Pay with care.
```

- expected: refused **UNDECLARED**
- basis: §18.6 (18.6 item 8, point 79)
- working: care is a value now, and nothing has this name.

### f-today-new-law

A text of today that runs on, with a longer record.

```
§1 To pay with care, do the following.
§1.1 Say 1.
§2 Let care be 9.
§3 Pay with care.
```

- expected: `status COMPLETED`, output `1\n`, `events 3`, `ops 4`
- events: `A 3 #1 = 9`; `A 4 #0 = 9`; `S 2 says 1`
- basis: §18.6 (18.6 item 8, point 79)
- working: Let 1, call 1, value 1, Say 1; without §18 it was 3 and two events.

### f-today-rule-refuses

The word that is a value now is a rule, and it refuses.

```
§1 Define n as 1, provided that false.
§2 To go with N, do the following.
§2.1 Say 1.
§3 Go with n.
```

- expected: `status REFUSED RULE-UNDEFINED 4`, no output, `events 1`, `ops 3`
- events: `R 4 RULE-UNDEFINED`
- basis: §18.6 (18.6 item 8, §6, point 79)
- working: call 1, value 1, the rule's use 1; its proviso is false. N is another name than n, so §2 is good.

## 18.7 Names at a call

### g-minus

Item 5's two good values.

```
§1 To bill with quantity and price, do the following.
§1.1 Say quantity times price.
§2 Let price be 9.
§3 Bill with quantity: 3 and price: price - 3.
§4 Bill with quantity: 3 and price: -3.
```

- expected: `status COMPLETED`, output `18\n-9\n`, `events 7`, `ops 13`
- events: `A 3 #2 = 9`; `A 4 #0 = 3`; `A 4 #1 = 6`; `S 2 says 18`; `A 5 #0 = 3`; `A 5 #1 = -3`; `S 2 says -9`
- basis: §18.7 (18.7 items 1, 5, 18.6 item 3, point 80)
- working: Let 1. Each call: 1, two values, the minus 1, Say 1, times 1: 6. A name counts nothing. quantity 0, price 1, the Let's price 2.

### g-minus-no-name

Item 5's bad one.

```
§1 To bill with quantity and price, do the following.
§1.1 Say quantity times price.
§2 Let price be 9.
§3 Bill with quantity: 3 and price - 3.
```

- expected: refused **VALUE-NAME**
- basis: §18.7 (18.7 item 5, point 80)
- working: `price - 3` is a value without a name.

### g-one-of-two

Two numbers, only the first named.

```
§1 To bill with quantity and price, do the following.
§1.1 Say quantity times price.
§2 Bill with quantity: 3 and 4.
```

- expected: refused **VALUE-NAME**
- basis: §18.7 (18.7 item 2, point 81)
- working: "a call names each value of that group".

### g-only-the-second

Two numbers, only the second named.

```
§1 To bill with quantity and price, do the following.
§1.1 Say quantity times price.
§2 Bill with 3 and price: 4.
```

- expected: refused **VALUE-NAME**
- basis: §18.7 (18.7 item 2, point 81)
- working: each value of the group, the first too.
- added after the first run, worked before it was run itself: its plant was missed

### g-exchanged

Both names, in the other order.

```
§1 To bill with quantity and price, do the following.
§1.1 Say quantity times price.
§2 Bill with price: 3 and quantity: 4.
```

- expected: refused **VALUE-NAME**
- basis: §18.7 (18.7 item 2, point 83)
- working: a name is compared with the one at its place; it moves nothing.

### g-not-needed

A group of two texts named, the only number not; single ones with and without a name.

```
§1 To show with the text head, the text line and n, do the following.
§1.1 Say head followed by line followed by n.
§2 To note with the text line and n, do the following.
§2.1 Say line followed by n.
§3 Show with head: "x", line: "y" and 3.
§4 Note with the line: "a" and 2.
§5 Note with "b" and n: 3.
```

- expected: `status COMPLETED`, output `xy3\na2\nb3\n`, `events 10`, `ops 17`
- events: `A 5 #0 = "x"`; `A 5 #1 = "y"`; `A 5 #2 = 3`; `S 2 says xy3`; `A 6 #3 = "a"`; `A 6 #4 = 2`; `S 4 says a2`; `A 7 #3 = "b"`; `A 7 #4 = 3`; `S 4 says b3`
- basis: §18.7 (18.7 items 1, 2, points 80, 82)
- working: §3: call 1, three values, Say 1, joined 2. §4, §5: call 1, two values, Say 1, joined 1. 7+5+5.

### g-as-spelled

A name that need not stand, with a capital letter.

```
§1 To note with the text line and n, do the following.
§1.1 Say n.
§2 Note with Line: "a" and 2.
```

- expected: refused **VALUE-NAME**
- basis: §18.7 (18.7 item 1, point 82)
- working: compared as spelled; a name that stands must be right.

### g-kinds-of-numbers

A whole and a fixed number without names.

```
§1 To go with a and the fixed b, do the following.
§1.1 Say a.
§2 Go with 1 and 2.5.
```

- expected: refused **VALUE-NAME**
- basis: §18.7 (18.7 item 2, point 81)
- working: whole, fixed and float are one group.

### g-truth-values

Two truth values without names.

```
§1 To go with the truth value a and the truth value b, do the following.
§1.1 Say a.
§2 Go with true and false.
```

- expected: refused **VALUE-NAME**
- basis: §18.7 (18.7 item 2, point 81)
- working: truth values are a group too.

### g-order-count-first

One value for two, and its name wrong.

```
§1 To bill with quantity and price, do the following.
§1.1 Say quantity times price.
§2 Bill with cost: 1.
```

- expected: refused **VALUE-COUNT**
- basis: §18.7 (18.7 item 3, point 72)
- working: names are checked behind VALUE-COUNT.

### g-order-names-first

An unknown name in the first value, no name before the second.

```
§1 To bill with quantity and price, do the following.
§1.1 Say quantity times price.
§2 Bill with quantity: y and 2.
```

- expected: refused **VALUE-NAME**
- basis: §18.7 (18.7 item 3, point 72)
- working: all names before the first value.

### g-nesting-24

A named value at the twenty-fourth place.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 Go with n: (((((((((((((((((((((((1))))))))))))))))))))))).
```

- expected: `status COMPLETED`, output `1\n`, `events 2`, `ops 3`
- events: `A 3 #0 = 1`; `S 2 says 1`
- basis: §18.7, §13 (18.7 item 4, point 84)
- working: 23 parentheses and the 1; the name is no atom. Call, value, Say.

### g-tree-63

A named value 63 levels deep.

```
§1 To go with n, do the following.
§1.1 Say n.
§2 Go with n: 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 p … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: `status COMPLETED`, output `63\n`, `events 2`, `ops 65`
- events: `A 3 #0 = 63`; `S 2 says 63`
- basis: §18.7, §13 (18.7 item 4, 18.6 item 6, point 84)
- working: the call 1, its value 63: 64. The name is no level. Call 1, value 1, 62 additions, Say 1.
- added after the first run, worked before it was run itself: the third pass over §18: `no trace in the tree` had no case

## 18.8 A rule with one value

### h-example

The section's own example.

```
§1 Define the money of amount as the quotient of amount by 100 followed by " dollars".
§2 Say the money of 1250.
```

- expected: `status COMPLETED`, output `12 dollars\n`, `events 1`, `ops 4`
- events: `S 2 says 12 dollars`
- basis: §18.8 (18.8's example)
- working: Say 1, the use 1, the quotient 1, joined 1. The value leaves no event.

### h-reach

How much of what follows is the rule's value.

```
§1 Define the double of n as n times 2.
§2 Say the double of 3 plus 4.
§3 Say the double of -3.
§4 Say the double of the double of 3.
§5 Say the double of (3 plus 4).
§6 Say double of 5.
```

- expected: `status COMPLETED`, output `10\n-6\n12\n14\n10\n`, `events 5`, `ops 20`
- events: `S 2 says 10`; `S 3 says -6`; `S 4 says 12`; `S 5 says 14`; `S 6 says 10`
- basis: §18.8 (18.8 items 2, 5, point 86)
- working: a use is 1 and its times 1. Say 1+2 and plus 1; Say 1, minus 1, 2; Say 1, 2, 2; Say 1, plus 1, 2; Say 1, 2.

### h-conversion

A trap: a conversion behind the value; and a promoted value.

```
§1 Define half of the fixed x as x divided by 2.
§2 Say the half of 2.5 rounded to an integer.
§3 Say the half of 3.
§4 Say (the half of 2.5) rounded to an integer.
```

- expected: `status COMPLETED`, output `1.0\n1.5\n1\n`, `events 3`, `ops 16`
- events: `S 2 says 1.0`; `S 3 says 1.5`; `S 4 says 1`
- basis: §18.8 (18.8 items 2, 5, §4, point 87)
- working: §2: 2.5 is rounded to 2 first, then promoted: Say, conversion, promotion, use, the 2 of the rule promoted, division: 6. §3: Say, promotion, use, promotion, division: 5. §4: Say, use, promotion, division, conversion of 1.25: 5.

### h-two-defines

Two Defines with names of their own, one before the other; a name free again behind them.

```
§1 Define fee of n as 5.
§2 Notwithstanding §1, define fee of amount as 0, provided that amount is greater than 100.
§3 Let n be 7.
§4 Say the fee of n.
§5 Say the fee of 101.
```

- expected: `status COMPLETED`, output `5\n0\n`, `events 3`, `ops 7`
- events: `A 3 #2 = 7`; `S 4 says 5`; `S 5 says 0`
- basis: §18.8 (18.8 items 1, 5, §6, points 95, 99)
- working: n 0, amount 1, so the Let's n is 2. Let 1; each Say 1, the use 1, the proviso's comparison 1.

### h-unless

A proviso with `unless` over the value; no Define left at 0.

```
§1 Define fee of n as 5, unless n is zero.
§2 Say the fee of 1.
§3 Say the fee of 0.
```

- expected: `status REFUSED RULE-UNDEFINED 3`, output `5\n`, `events 2`, `ops 8`
- events: `S 2 says 5`; `R 3 RULE-UNDEFINED`
- basis: §18.8 (18.8 items 1, 5, §6)
- working: each: Say 1, use 1, zero 1, its not 1.

### h-truth-value

Two Defines that take a truth value, one for each.

```
§1 Define word of the truth value b as "yes", provided that b.
§2 Define word of the truth value c as "no", unless c.
§3 Say the word of (1 is 2).
§4 Say the word of (1 is 1).
```

- expected: `status COMPLETED`, output `no\nyes\n`, `events 2`, `ops 8`
- events: `S 3 says no`; `S 4 says yes`
- basis: §18.8 (18.8 item 1, 18.6 item 1, §6)
- working: each: Say 1, the comparison 1, use 1, the not of `unless` 1.
- added after the first run, worked before it was run itself: the last look over the list of cases: no rule that takes a truth value ran

### h-conflict

Two Defines that agree at 1 and not at 2; the value is worked out once.

```
§1 Define f of n as n.
§2 Define f of m as m times m.
§3 Say the f of (0 plus 1).
§4 Say the f of 2.
```

- expected: `status REFUSED RULE-CONFLICT 4`, output `1\n`, `events 2`, `ops 7`
- events: `S 3 says 1`; `R 4 RULE-CONFLICT`
- basis: §18.8 (18.8 item 5, §6, point 97)
- working: §3: Say 1, plus 1 (once for two Defines), use 1, times 1. §4: Say 1, use 1, times 1.

### h-value-refuses

The value refuses.

```
§1 Define f of n as n.
§2 Say the f of (1 divided by 0).
```

- expected: `status REFUSED DIVISION-BY-ZERO 2`, no output, `events 1`, `ops 2`
- events: `R 2 DIVISION-BY-ZERO`
- basis: §18.8 (18.8 item 5, point 96)
- working: the value first: Say 1, division 1; the use is not counted yet.

### h-promotion-refuses

A whole number that no Float holds.

```
§1 Define f of the float x as x.
§2 Say the f of 9007199254740993.
```

- expected: `status REFUSED INEXACT-CONVERSION 2`, no output, `events 1`, `ops 2`
- events: `R 2 INEXACT-CONVERSION`
- basis: §18.8 (18.8 item 5, §11 item 40, point 96)
- working: 2^53+1. Say 1, the promotion 1; the use behind it is not counted yet.

### h-reads-at-use

A variable that changes between two uses.

```
§1 Let rate be 10.
§2 Define tax of amount as the quotient of amount times rate by 100.
§3 Say the tax of 200.
§4 Set rate to 20.
§5 Say the tax of 200.
```

- expected: `status COMPLETED`, output `20\n40\n`, `events 4`, `ops 10`
- events: `A 1 #0 = 10`; `S 3 says 20`; `A 4 #0 = 20`; `S 5 says 40`
- basis: §18.8 (18.8 item 3, point 98)
- working: Let 1; Say 1, use 1, times 1, quotient 1; Set 1; the Say 4 again.

### h-in-an-index

A use in parentheses as an index, read and written.

```
§1 Define place of n as n plus 1.
§2 Let prices be the list 5, 6, 7.
§3 Say item (the place of 2) of prices.
§4 Set item (the place of 0) of prices to 9.
§5 Say prices.
```

- expected: `status COMPLETED`, output `7\n[9, 6, 7]\n`, `events 4`, `ops 10`
- events: `A 2 #1 = [5, 6, 7]`; `S 3 says 7`; `E 4 #1 item 1 = 9`; `S 5 says [9, 6, 7]`
- basis: §18.8 (18.8 item 2, point 88)
- working: Let 2; Say 1, use 1, plus 1, item 1; Set 1, use 1, plus 1; Say 1.

### h-index-bare

The same without parentheses.

```
§1 Define place of n as n plus 1.
§2 Let prices be the list 5, 6, 7.
§3 Say item the place of 2 of prices.
```

- expected: refused **SYNTAX**
- basis: §18.8 (18.8 item 2, point 88)
- working: `place` takes no `of` there, so `of` is the item's, and 2 is no name.

### h-index-without-of

A rule that takes a value as an index, `of` going to the item; the list unknown.

```
§1 Define place of n as n plus 1.
§2 Say item place of zs.
```

- expected: refused **VALUE-COUNT**
- basis: §18.8 (18.8 items 2, 4, point 89)
- working: the index is `place` without a value, and it is checked before the list.

### h-index-of-today

Texts of today: a name before the `of` of an item.

```
§1 Let n be 2.
§2 Let xs be the list 4, 5.
§3 Say item n of xs.
§4 Set item n of xs to 1.
§5 Increase item n of xs by 1.
§6 Say item the larger of n and 1 of xs.
§7 Say item item n of xs of xs.
```

- expected: `status COMPLETED`, output `5\n2\n2\n`, `events 7`, `ops 15`
- events: `A 1 #0 = 2`; `A 2 #1 = [4, 5]`; `S 3 says 5`; `E 4 #1 item 2 = 1`; `E 5 #1 item 2 = 2`; `S 6 says 2`; `S 7 says 2`
- basis: §4, §7 (18.8 item 2, §4, point 88)
- working: 1; 2; Say 1, item 1; Set 1; Increase 1, read 1, add 1; Say 1, larger 1, item 1; Say 1, item 1, item 1.

### h-index-in-an-index

A text of today: behind an inner item, a name before the outer item's `of`.

```
§1 Let n be 2.
§2 Let xs be the list 3, 1, 2.
§3 Say item the larger of item n of xs and n of xs.
```

- expected: `status COMPLETED`, output `1\n`, `events 3`, `ops 7`
- events: `A 1 #0 = 2`; `A 2 #1 = [3, 1, 2]`; `S 3 says 1`
- basis: §4, §7 (18.8 item 2, §4, point 88)
- working: item 2 is 1, the larger of 1 and 2 is 2, item 2 is 1. Let 1; Let 1, list 1; Say 1, item 1, larger 1, item 1.
- added after the first run, worked before it was run itself: its plant was missed

### h-no-value-given

A rule that takes a value, used without.

```
§1 Define f of n as n.
§2 Say f.
```

- expected: refused **VALUE-COUNT**
- basis: §18.8 (18.8 item 4)
- working: VALUE-COUNT, as at a call.

### h-no-value-wanted

A rule without a value, used with an unknown one.

```
§1 Define f as 1.
§2 Say the f of y.
```

- expected: refused **VALUE-COUNT**
- basis: §18.8 (18.8 item 4, point 92)
- working: "or the other way round", and before the value.

### h-variable-of

A variable with `of`.

```
§1 Let v be 1.
§2 Say the v of 3.
```

- expected: refused **UNDECLARED**
- basis: §18.8 (18.8 item 4, point 93)
- working: a variable is no rule.

### h-order-definition-first

A use before the Define, with a value it does not take, itself unknown.

```
§1 Say the f of y.
§2 Define f as 1.
```

- expected: refused **RULE-BEFORE-DEFINITION**
- basis: §18.8 (18.8 item 4, §5, point 92)
- working: that it is a rule; RULE-BEFORE-DEFINITION; VALUE-COUNT; the value.

### h-one-with-one-without

Two Defines, one with a value and one without.

```
§1 Define f of n as 1.
§2 Define f as 2.
```

- expected: refused **TYPE**
- basis: §18.8 (18.8 items 1, 4)
- working: all have a value of one kind, or none has one.

### h-own-name

The value named as its rule.

```
§1 Define f of f as 1.
```

- expected: refused **REDECLARED**
- basis: §18.8 (18.8 item 1, 18.6 item 3, point 94)
- working: a rule's name, and rules are collected first.

### h-order-name-before-value

A visible name, and an unknown one in the definition.

```
§1 Let n be 1.
§2 Define f of n as y.
```

- expected: refused **REDECLARED**
- basis: §18.8 (18.8 item 4, point 91)
- working: the value's name, then as today.

### h-order-kind-before-name

A second Define of another kind whose name is visible.

```
§1 Define f of n as 1.
§2 Let m be 1.
§3 Define f of the text m as 2.
```

- expected: refused **TYPE**
- basis: §18.8 (18.8 item 4, point 91)
- working: agreement with the Defines before it, then the name.

### h-label

A name at a rule's value.

```
§1 Define f of n as n.
§2 Say the f of n: 3.
```

- expected: refused **SYNTAX**
- basis: §18.7 (18.7 item 6, point 80)
- working: "A rule takes one value and gets no name."

### h-text-is-a-name

A trap: `of the text as` names a whole number.

```
§1 Define loud of the text as text plus 1.
§2 Say the loud of "hi".
```

- expected: refused **TYPE**
- basis: §18.8 (18.8 item 1, 18.6 item 1, point 85)
- working: `as` is reserved, so `text` is the name; the Define is good, and "hi" does not fit.

### h-nesting-23

23 uses, one inside the other.

```
§1 Define f of n as n.
§2 Say the f of the f of the f of the f of the f of the f of the f of the f of t … f of the f of the f of the f of the f of the f of the f of the f of 1.
```

- expected: `status COMPLETED`, output `1\n`, `events 1`, `ops 24`
- events: `S 2 says 1`
- basis: §18.8, §13 (18.8 item 2, §13, point 90)
- working: 23 atom positions and the 1: 24. Say 1, 23 uses.

### h-nesting-24

24 uses.

```
§1 Define f of n as n.
§2 Say the f of the f of the f of the f of the f of the f of the f of the f of t … f of the f of the f of the f of the f of the f of the f of the f of 1.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.8, §13 (18.8 item 2, §13, point 90)
- working: 25.

### h-tree-62

A use as the first of 62 terms.

```
§1 Define f of n as n.
§2 Say the f of 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: `status COMPLETED`, output `62\n`, `events 1`, `ops 63`
- events: `S 2 says 62`
- basis: §18.8, §13 (18.8 item 2, §14 item 7)
- working: Say 1, 61 additions, the use 1, its value 1: 64 levels. Say 1, use 1, 61 additions.

### h-tree-63

As the first of 63.

```
§1 Define f of n as n.
§2 Say the f of 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 … plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §18.8, §13 (18.8 item 2, §14 item 7)
- working: 65: the value is a child of the use's node. (63 plain terms would be 64.)

### h-rules-in-rules

Rules with values inside a rule with a value, used in a procedure with one.

```
§1 Define double of n as n times 2.
§2 Define loud of the text t as t followed by "!".
§3 Define both of k as the loud of (the double of the double of k followed by "").
§4 To show with m, do the following.
§4.1 Say the both of m.
§5 Show with 3.
```

- expected: `status COMPLETED`, output `12!\n`, `events 2`, `ops 11`
- events: `A 6 #3 = 3`; `S 5 says 12!`
- basis: §18.8 (18.8 items 1, 2, 5)
- working: call 1, value 1. Say 1, both 1; two doubles of 1 and times 1; joined 1; loud 1, joined 1. n 0, t 1, k 2, m 3.

## 18.9 Where two of them meet, and 18.10

### m-loop-and-call

18.9's bill for each price.

```
§1 To bill the item with the text name, quantity and price, do the following.
§1.1 Say name followed by " " followed by quantity times price.
§2 Let prices be the list 250, 300.
§3 For each price in prices, bill the item with "x", quantity: 2 and price: price.
```

- expected: `status COMPLETED`, output `x 500\nx 600\n`, `events 11`, `ops 21`
- events: `A 3 #3 = [250, 300]`; `A 4 #4 = 250`; `A 4 #0 = "x"`; `A 4 #1 = 2`; `A 4 #2 = 250`; `S 2 says x 500`; `A 4 #4 = 300`; `A 4 #0 = "x"`; `A 4 #1 = 2`; `A 4 #2 = 300`; `S 2 says x 600`
- basis: §18.9 (18.9 row 1, points 65, 100)
- working: Let 2; the loop 1; an item 1, the call 1, three values, Say 1, times 1, joined 2: 9. The item is number 4, the value price number 2; both events name the loop's clause.

### m-rule-to-decimals

A rule's number with decimals; a rule that gives the text; the division itself.

```
§1 Let total be 10.
§2 Define share of n as total divided by n to 2 decimals.
§3 Define tax of x as x times 0.19.
§4 Say the tax of 80 to 2 decimals.
§5 Say the share of 3.
§6 Say total divided by 3 to 2 decimals.
```

- expected: `status COMPLETED`, output `15.20\n3.33\n3.33\n`, `events 4`, `ops 13`
- events: `A 1 #0 = 10`; `S 4 says 15.20`; `S 5 says 3.33`; `S 6 says 3.33`
- basis: §18.9 (18.9 row 3, 18.10, point 101)
- working: 0.19 is stored as 816043786/2^32, times 80 that is 15.199999995…: 15.20. Let 1; Say 1, use 1, promotion 1, times 1, text 1; Say 1, use 1, division 1, text 1; Say 1, division 1, text 1.

### m-sum-to-decimals

The sum of a list with decimals, and a mean.

```
§1 Let xs be the list 1, 2, 2.
§2 Say the sum of the items of xs to 2 decimals.
§3 Say the sum of the items of xs divided by the length of xs to 2 decimals.
```

- expected: `status COMPLETED`, output `5.00\n1.67\n`, `events 3`, `ops 16`
- events: `A 1 #0 = [1, 2, 2]`; `S 2 says 5.00`; `S 3 says 1.67`
- basis: §18.9 (18.9 row 4, 18.5 item 7)
- working: Let 2; Say 1, sum 1+3, text 1; Say 1, sum 4, length 1, division 1, text 1.

### m-cases-with-rules

A case that uses a rule; a case with decimals.

```
§1 Define the money of amount as amount followed by " dollars".
§2 Let vip be true.
§3 Let fee be the money of 3 if vip, otherwise "none".
§4 Let x be 2.25.
§5 Let t be x to 1 decimals if x is less than 10, otherwise "many".
§6 Say fee followed by ", " followed by t.
```

- expected: `status COMPLETED`, output `3 dollars, 2.3\n`, `events 5`, `ops 14`
- events: `A 2 #1 = true`; `A 3 #2 = "3 dollars"`; `A 4 #3 = 9/4 fixed`; `A 5 #4 = "2.3"`; `S 6 says 3 dollars, 2.3`
- basis: §18.9 (18.9 row 5, 18.5 item 1, point 60)
- working: Let 1; Let 1, asked 1, use 1, joined 1; Let 1; Let 1, asked 1, the 10 promoted 1, comparison 1, text 1; Say 1, joined 2.

### m-cases-in-a-value

Cases in a value handed over.

```
§1 To bill the item with the text name, quantity and price, do the following.
§1.1 Say name.
§2 Let vip be true.
§3 Bill the item with "x", quantity: 1 if vip, otherwise 2 and price: 3.
```

- expected: refused **SYNTAX**
- basis: §18.9 (18.9 row 7, 18.4 item 1, point 102)
- working: 18.9 says so.

### m-division-in-a-rule

18.10's average, a division inside a rule.

```
§1 Let total be 10.
§2 Define average of n as total divided by n.
§3 Say the average of 3 to 2 decimals.
```

- expected: `status REFUSED INEXACT-DIVISION 3`, no output, `events 2`, `ops 4`
- events: `A 1 #0 = 10`; `R 3 INEXACT-DIVISION`
- basis: §18.10 (18.10, 18.5 item 7, point 53)
- working: Let 1; Say 1, use 1, division 1, refused as today.

### m-values-of-a-call

The `and` behind the sum of a list divides two values; a value with decimals.

```
§1 To show with n and the text line, do the following.
§1.1 Say line followed by n.
§2 Let xs be the list 1, 2.
§3 Show with the sum of the items of xs and 2 divided by 3 to 2 decimals.
§4 Show with the length of xs and the length of xs followed by "".
```

- expected: `status COMPLETED`, output `0.673\n22\n`, `events 7`, `ops 20`
- events: `A 3 #2 = [1, 2]`; `A 4 #0 = 3`; `A 4 #1 = "0.67"`; `S 2 says 0.673`; `A 5 #0 = 2`; `A 5 #1 = "2"`; `S 2 says 22`
- basis: §18.3, §18.5, §18.6 (18.3 item 1, 18.5 item 1, 18.6 item 2, point 25)
- working: Let 2. §3: call 1; n 1, sum 1+2; line 1, division 1, text 1; Say 1, joined 1: 10. §4: call 1; n 1, length 1; line 1, length 1, joined 1; Say 1, joined 1: 8.

### m-loop-with-cases

A value by cases as the statement of a loop.

```
§1 Let x be 0.
§2 For each i from 1 to 3, set x to i if i is even, otherwise x.
```

- expected: `status COMPLETED`, no output, `events 7`, `ops 14`
- events: `A 1 #0 = 0`; `A 2 #1 = 1`; `A 2 #0 = 0`; `A 2 #1 = 2`; `A 2 #0 = 2`; `A 2 #1 = 3`; `A 2 #0 = 2`
- basis: §18.1, §18.4 (18.1, 18.4, point 36)
- working: Let 1; For 1; a turn 1, Set 1, asked 1, even 1.

### m-loop-with-sum

The sum of the list that the loop goes over and lengthens.

```
§1 Let xs be the list 1, 2.
§2 For each x in xs, append the sum of the items of xs to xs.
§3 Say xs.
```

- expected: `status COMPLETED`, output `[1, 2, 3, 6]\n`, `events 6`, `ops 15`
- events: `A 1 #0 = [1, 2]`; `A 2 #1 = 1`; `P 2 #0 gets 3`; `A 2 #1 = 2`; `P 2 #0 gets 6`; `S 3 says [1, 2, 3, 6]`
- basis: §18.2, §18.3 (18.2 item 2, 18.3)
- working: the loop keeps the old list, the sum reads the new one. Let 2; the loop 1; item 1, Append 1, sum 1+2; item 1, Append 1, sum 1+3; Say 1.

### m-uses-everywhere

Uses as bounds, as items of a list, as count and value of copies.

```
§1 Define low of n as n minus 1.
§2 Define high of m as m plus 1.
§3 For each i from the low of 3 to the high of 3, say i.
§4 Say the list the low of 1, the high of 1 and 3.
§5 Say a list of the high of 1 copies of the low of 2.
```

- expected: `status COMPLETED`, output `2\n3\n4\n[0, 2, 3]\n[1, 1]\n`, `events 8`, `ops 23`
- events: `A 3 #2 = 2`; `S 3 says 2`; `A 3 #2 = 3`; `S 3 says 3`; `A 3 #2 = 4`; `S 3 says 4`; `S 4 says [0, 2, 3]`; `S 5 says [1, 1]`
- basis: §18.8 (18.8 item 2, §4)
- working: For 1, two uses of 2, three turns of 2: 11. Say 1, 2, 2, the list 1. Say 1, 2, 2, the list 1.

### m-loop-in-a-procedure

A loop over a list in a procedure with a value; the call in it lengthens the list.

```
§1 Let xs be the list 1, 2.
§2 To add with n, do the following.
§2.1 Append n to xs.
§3 To scale with factor, do the following.
§3.1 For each x in xs, add with x times factor.
§4 Scale with 10.
§5 Say xs.
```

- expected: `status COMPLETED`, output `[1, 2, 10, 20]\n`, `events 9`, `ops 16`
- events: `A 1 #0 = [1, 2]`; `A 6 #2 = 10`; `A 5 #3 = 1`; `A 5 #1 = 10`; `P 3 #0 gets 10`; `A 5 #3 = 2`; `A 5 #1 = 20`; `P 3 #0 gets 20`; `S 7 says [1, 2, 10, 20]`
- basis: §18.2, §18.6 (18.2 item 2, 18.6 item 5, points 10, 16)
- working: Let 2; call 1, value 1; the loop 1; an item 1, call 1, value 1, times 1, Append 1: 10; Say 1. Clause ids: §2.1 3, §3.1 5, §4 6, §5 7.

## Texts of today that look like a new form and are none

### t-names-of-today

`with`, `in`, `items`, `text`, `truth` as names, in a procedure's name, and the forms' words in a text.

```
§1 To look for items in the text to the end, do the following.
§1.1 Say "x to 2 decimals if y, otherwise z".
§2 Let with be the list 1.
§3 Let in be 2.
§4 Let items be 3.
§5 Let text be 4.
§6 Let truth be 5.
§7 Append in plus items plus text to with.
§8 Say item (truth minus 3) of with.
§9 Look for items in the text to the end.
```

- expected: `status COMPLETED`, output `9\nx to 2 decimals if y, otherwise z\n`, `events 8`, `ops 14`
- events: `A 3 #0 = [1]`; `A 4 #1 = 2`; `A 5 #2 = 3`; `A 6 #3 = 4`; `A 7 #4 = 5`; `P 8 #0 gets 9`; `S 9 says 9`; `S 2 says x to 2 decimals if y, otherwise z`
- basis: §2, §3 (§18, §2, point 2)
- working: Let 2, four Lets; Append 1, plus 2; Say 1, minus 1, item 1; call 1, Say 1.

### t-to-and-a-number

A `to` with a number and no `decimals`.

```
§1 Say 1 to 2.
```

- expected: refused **SYNTAX**
- basis: §18 (18.5 item 1, point 44)
- working: "not this form", and nothing else either.

## Slips of the hand

None: no expectation of this folder was changed after the twin first ran on it.

## Added after the first run

25 of the 222 cases. The others were worked, and their `expected.json` frozen, before the twin was changed at all (sha256 `a5f9e6f1c47fe77e9dbce481d898e3e3f675bd172626aae11fc00204ed04d952`).

- `a-unknown-procedure`: the second pass over §18: whoever walks over the inline statements has to know S
- `a-let-counter`: its plant was noticed for another reason only
- `a-bounds-are-sums`: the second pass over §18: the grammar's E misleads here, and no case showed it
- `b-floats`: the last look over the list of cases: no loop over Floats
- `b-unknown-procedure`: the second pass over §18, as a-unknown-procedure
- `b-children`: the second pass over §18: only the loop of 18.1 had this case
- `b-tree-63`: the third pass over §18: S's depth was asked for the loop of 18.1 only
- `c-literal-list`: its plant was missed
- `c-tree-63`: the third pass over §18: `L is part of its node` had no case
- `d-semicolon-in-let`: its plant was missed: the text above has a comma behind `otherwise` too
- `d-lists-of-two-types`: the second pass over §18: "a value may be a list" had no refused neighbour
- `d-nesting-24`: the third pass over §18: `the form is no atom position` had no case
- `e-set`: the second pass over §18: the only two `to` that can stand in a text that runs
- `e-loop-bound-upper`: its plant was missed: with the text above both readings end in SYNTAX
- `e-list-item`: the second pass over §18: of the three places named only two had a case
- `f-let-in-the-body`: its plant was missed
- `f-one-name-two-counts`: its plant was missed
- `f-list-is-no-value`: the second pass over §18: the sentence had no case
- `f-procedure-name`: the last look over the list of cases: no line with values asked for this code
- `f-unknown-procedure`: the last look over the list of cases: no line with values asked for this code
- `f-unknown-after-syntax`: as f-unknown-procedure
- `g-only-the-second`: its plant was missed
- `g-tree-63`: the third pass over §18: `no trace in the tree` had no case
- `h-truth-value`: the last look over the list of cases: no rule that takes a truth value ran
- `h-index-in-an-index`: its plant was missed

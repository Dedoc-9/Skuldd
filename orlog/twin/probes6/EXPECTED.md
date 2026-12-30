# §19 cases: expected outcomes and their working

Written by the clean-room twin's author from SPEC.md alone. 119 expectations were worked, and their `expected.json` frozen (sha256 `82943574a16fbf0a5566ebeff864cb187495d1ea94f18814237295da3884d758`), before the twin was changed for §19; 5 marked *added* came later, each worked before it was run itself. The working stands with each. `python twin/probe_run.py --check --dir probes6` checks the twin against them, `--alts` the other readings. `expected.json` holds the same for a machine, with every event's payload. The points are those of `twin/NOTES-6.md`.

- **refused CODE** is a compile refusal, so there is no receipt.
- Otherwise: the receipt lines that do not depend on the law's seal, then the events: kind, clause id, what it holds (`#0` is the variable with number 0). How runs are counted stands at the head of `twin/make_probes6.py`.
- **basis** is the section that decides, or *twin reading* where two sentences pull apart or none decides; cases that an older section decides stand here as neighbours, so that §19 is seen to change nothing beside it.
- Some letters here are made of two characters, `e` and U+0301; an editor that composes them changes the case.

## 19.1 A loop over rows of data: texts that run

### a-plain

The plain case, the first example of the section.

```
§1 For each day and hour of the rows ("Mo", 9), ("Tu", 14) and ("We", 9), say day followed by " " followed by hour.
```

- expected: `status COMPLETED`, output `Mo 9\nTu 14\nWe 9\n`, `events 9`, `ops 16`
- events: `A 1 #0 = "Mo"`; `A 1 #1 = 9`; `S 1 says Mo 9`; `A 1 #0 = "Tu"`; `A 1 #1 = 14`; `S 1 says Tu 14`; `A 1 #0 = "We"`; `A 1 #1 = 9`; `S 1 says We 9`
- basis: §19.1 (19.1 items 1, 5, 7)
- working: the loop 1; a row two values of 1, Say 1, three parts joined 2: 3 times 5. Nothing for the row itself. Numbers: day 0, hour 1.

### a-block

With a block, the second example of the section.

```
§1 For each name, count and price of the rows ("Tea", count: 2, price: 240) and ("Rye", count: 1, price: 95), do the following.
§1.1 Say name followed by ": " followed by count times price.
```

- expected: `status COMPLETED`, output `Tea: 480\nRye: 95\n`, `events 8`, `ops 15`
- events: `A 1 #0 = "Tea"`; `A 1 #1 = 2`; `A 1 #2 = 240`; `S 2 says Tea: 480`; `A 1 #0 = "Rye"`; `A 1 #1 = 1`; `A 1 #2 = 95`; `S 2 says Rye: 95`
- basis: §19.1 (19.1 items 1, 3, 7)
- working: the loop 1; a row 3, Say 1, joined 2, times 1: 2 times 7. The values' events name the loop, the Say's its own clause.

### a-one-name

One name, one value with a minus.

```
§1 For each x of the rows (3) and (-3), say x.
```

- expected: `status COMPLETED`, output `3\n-3\n`, `events 4`, `ops 6`
- events: `A 1 #0 = 3`; `S 1 says 3`; `A 1 #0 = -3`; `S 1 says -3`
- basis: §19.1 (19.1 items 2, 7, points 32, 33)
- working: the loop 1; 1 and Say 1; 1, the negation 1 and Say 1.

### a-same-value

The same value in two rows, one after the other.

```
§1 For each x of the rows (1) and (1), say x.
```

- expected: `status COMPLETED`, output `1\n1\n`, `events 4`, `ops 5`
- events: `A 1 #0 = 1`; `S 1 says 1`; `A 1 #0 = 1`; `S 1 says 1`
- basis: §19.1 (19.1 item 7)
- working: the loop 1; two rows of 1 and Say 1. Each value is stored and leaves its event, the second 1 too.
- added after the first run, worked before it was run itself: a plant that writes an event only where the value changes was missed

### a-fixed

Fixed numbers; rows with a comma and no `and`.

```
§1 For each p of the rows (2.50), (-0.25), say p to 2 decimals.
```

- expected: `status COMPLETED`, output `2.50\n-0.25\n`, `events 4`, `ops 8`
- events: `A 1 #0 = 5/2 fixed`; `S 1 says 2.50`; `A 1 #0 = -1/4 fixed`; `S 1 says -0.25`
- basis: §19.1 (19.1 items 1, 2, 4)
- working: the loop 1; 1, Say 1, the text 1; 1, the negation 1, Say 1, the text 1.

### a-floats

Floats, a zero with a minus, truth values in capitals.

```
§1 Decimals are floats.
§2 For each x and ok of the rows (-0.0, TRUE) and (2.5, False), say x followed by " " followed by ok.
```

- expected: `status COMPLETED`, output `-0.0 true\n2.5 false\n`, `events 6`, `ops 12`
- events: `A 2 #0 = -0.0 float`; `A 2 #1 = true`; `S 2 says -0.0 true`; `A 2 #0 = 2.5 float`; `A 2 #1 = false`; `S 2 says 2.5 false`
- basis: §19.1 (19.1 items 2, 4, point 19)
- working: the loop 1; 1 and the negation 1, 1, Say 1, joined 2: 6; then 1, 1, 1, 2: 5. The negation of 0.0 is -0.0 (§8).

### a-words

Every word of the form in other capitals, `the` before the names.

```
§1 FOR Each the Day, The hour AND n Of The ROWS (The Day: 1, hour: 2, the n: 3), Say Day plus hour plus n.
```

- expected: `status COMPLETED`, output `6\n`, `events 4`, `ops 7`
- events: `A 1 #0 = 1`; `A 1 #1 = 2`; `A 1 #2 = 3`; `S 1 says 6`
- basis: §19.1 (19.1 items 1, 3, §2, points 2, 3, 5)
- working: the loop 1, three values, Say 1, plus 2. `rows` is read in either case, a name as it is spelled.

### a-spaces

No blanks where none are needed, and some where they do nothing; commas only, in the head and between the rows.

```
§1 For each a,b of the rows( - 3 ,"a"),(4,b:"c"),say a followed by b.
```

- expected: `status COMPLETED`, output `-3a\n4c\n`, `events 6`, `ops 10`
- events: `A 1 #0 = -3`; `A 1 #1 = "a"`; `S 1 says -3a`; `A 1 #0 = 4`; `A 1 #1 = "c"`; `S 1 says 4c`
- basis: §19.1 (19.1 items 1, 2, §2, points 5, 10)
- working: the loop 1; 1, the negation 1, 1, Say 1, joined 1: 5; 1, 1, 1, 1: 4. The comma behind the second row begins the body, since no `(` follows.

### a-texts

Texts that look like rows, and a doubled quote.

```
§1 For each s of the rows ("(1), (2) and (3)") and ("say ""x"""), say s.
```

- expected: `status COMPLETED`, output `(1), (2) and (3)\nsay "x"\n`, `events 4`, `ops 5`
- events: `A 1 #0 = "(1), (2) and (3)"`; `S 1 says (1), (2) and (3)`; `A 1 #0 = "say "x""`; `S 1 says say "x"`
- basis: §19.1 (19.1 item 2, §2)
- working: the loop 1; a row 1 and Say 1. A text is one token.

### a-name-rows

`rows` as a name in the head, then as a list.

```
§1 For each rows of the rows (2), say rows.
§2 Let rows be the list 7, 8.
§3 For each x of the rows (2) and (1), say item x of rows.
§4 For each x in rows, say x.
```

- expected: `status COMPLETED`, output `2\n8\n7\n7\n8\n`, `events 11`, `ops 17`
- events: `A 1 #0 = 2`; `S 1 says 2`; `A 2 #1 = [7, 8]`; `A 3 #2 = 2`; `S 3 says 8`; `A 3 #2 = 1`; `S 3 says 7`; `A 4 #3 = 7`; `S 4 says 7`; `A 4 #3 = 8`; `S 4 says 8`
- basis: §19.1 (§19, `rows` is no reserved word, points 2, 57)
- working: §1 1+1+1; §2 Let 1, the list 1; §3 1 and two rows of 1, Say 1, item 1; §4 1 and two items of 1 and Say 1: 3+2+7+5.

### a-name-in

`in` as the first name, and as the second.

```
§1 For each in of the rows (1) and (2), say in.
§2 For each x and in of the rows (x: 3, in: 4), say x times in.
```

- expected: `status COMPLETED`, output `1\n2\n12\n`, `events 7`, `ops 10`
- events: `A 1 #0 = 1`; `S 1 says 1`; `A 1 #0 = 2`; `S 1 says 2`; `A 2 #1 = 3`; `A 2 #2 = 4`; `S 2 says 12`
- basis: §19.1 (19.1 item 1, point 4)
- working: what follows the first name decides: `of`, and `and`. 1 and two rows of 1 and Say 1; 1, 2, Say 1, times 1.

### a-names-may-stand

Names that need not stand, one in each row.

```
§1 For each day and hour of the rows (day: "Mo", 9) and ("Tu", hour: 14), say day followed by hour.
```

- expected: `status COMPLETED`, output `Mo9\nTu14\n`, `events 6`, `ops 9`
- events: `A 1 #0 = "Mo"`; `A 1 #1 = 9`; `S 1 says Mo9`; `A 1 #0 = "Tu"`; `A 1 #1 = 14`; `S 1 says Tu14`
- basis: §19.1 (19.1 item 3, point 17)
- working: the loop 1; a row 2, Say 1, joined 1. A name in a row counts nothing and leaves no event.

### a-free-again

The names behind the loop, and a Let as the statement.

```
§1 For each x and y of the rows (1, true), say x.
§2 For each x of the rows ("a"), let y be x.
§3 Let x be 5.
§4 Let y be x.
```

- expected: `status COMPLETED`, output `1\n`, `events 7`, `ops 9`
- events: `A 1 #0 = 1`; `A 1 #1 = true`; `S 1 says 1`; `A 2 #2 = "a"`; `A 2 #3 = "a"`; `A 3 #4 = 5`; `A 4 #5 = 5`
- basis: §19.1 (19.1 item 5, points 30, 31)
- working: 1+2+1; 1+1+1; two Lets. The names are seen in the body only, so each may come again, with a number and a type of its own.

### a-nested

In a procedure, one in another, in an If, in an Otherwise.

```
§1 To count, do the following.
§1.1 For each a and s of the rows (1, "p") and (2, "q"), do the following.
§1.1.1 For each b of the rows (10), (20), say s followed by a plus b.
§2 If true, do the following.
§2.1 For each a of the rows (7), do the following.
§2.1.1 Let d be a.
§2.1.2 If d is 7, count.
§3 If false, say 0.
§4 Otherwise, do the following.
§4.1 For each z of the rows (true), say z.
```

- expected: `status COMPLETED`, output `p11\np21\nq12\nq22\ntrue\n`, `events 16`, `ops 34`
- events: `A 5 #3 = 7`; `A 6 #4 = 7`; `A 2 #0 = 1`; `A 2 #1 = "p"`; `A 3 #2 = 10`; `S 3 says p11`; `…`; `A 3 #2 = 10`; `S 3 says q12`; `A 3 #2 = 20`; `S 3 says q22`; `A 10 #5 = true`; `S 10 says true`
- basis: §19.1 (19.1 items 5, 7, 18.1 item 2, points 31, 35)
- working: §2's arm 1, the loop 1, its value 1, Let 1, the arm 1, the comparison 1, the call 1: 7. In the procedure: 1; a row 2, the inner loop 1, two rows of 1, Say 1, joined 1, plus 1: 11; twice: 23. §3's arm 1; §4.1 1, 1, Say 1. Numbers: a 0, s 1, b 2 in the procedure, a 3, d 4, z 5.

### a-must-fails

The statement refuses in the second row; the third does not come.

```
§1 Say 0.
§2 For each x and ok of the rows (1, true), (2, false) and (3, true), it must hold that ok.
```

- expected: `status REFUSED MUST-FAILED 2`, output `0\n`, `events 8`, `ops 8`
- events: `S 1 says 0`; `A 2 #0 = 1`; `A 2 #1 = true`; `M 2 must 0 holds`; `A 2 #0 = 2`; `A 2 #1 = false`; `M 2 must 0 fails`; `R 2 MUST-FAILED`
- basis: §19.1 (19.1 item 7, point 36)
- working: Say 1; the loop 1; two rows of 2 and must 1. Both values of the second row are stored before the body runs.

### a-certificate

A certificate that names the loop.

```
§1 For each x of the rows (1) and (-2), let y be x.
§2 We claim that true, by the certificate of §1.
```

- expected: `status COMPLETED`, no output, `events 5`, `ops 7`, `claim 0 2 1 1 0 1 6`
- events: `A 1 #0 = 1`; `A 1 #1 = 1`; `A 1 #0 = -2`; `A 1 #1 = -2`; `C 2 claim 0 holds`
- basis: §19.1 (19.1 item 7, §7, point 41)
- working: the loop 1; 1 and Let 1; 1, the negation 1 and Let 1: its cost counter is 6. The claim 1.

### a-premise

Premises that name loops over rows, from before, from behind and from inside.

```
§1 We claim that true, given §2 and §3.
§2 For each x of the rows (1) and (2), we claim that x is less than 3, given §2.
§3 For each x of the rows (5), do the following.
§3.1 We claim that x is 5, given §3.
§4 We claim that true, by the owner, given §2.
```

- expected: `status COMPLETED`, no output, `events 8`, `ops 13`, `claim 0 1 1 1 0 0 0`, `claim 1 2 2 2 2 0 0`, `claim 2 4 1 1 1 0 0`, `claim 3 5 1 1 0 0 0`
- events: `C 1 claim 0 holds`; `A 2 #0 = 1`; `C 2 claim 1 holds`; `A 2 #0 = 2`; `C 2 claim 1 holds`; `A 3 #1 = 5`; `C 4 claim 2 holds`; `C 5 claim 3 holds`
- basis: §19.1, §11 (19.1 item 9, §11 item 32, point 40)
- working: the claim 1; the loop 1, two rows of 1, claim 1, comparison 1; the loop 1, 1, claim 1, comparison 1; the claim 1: 1+7+4+1. A premise may stand behind the claim or be the claim's own clause (item 32), and item 9 sets no condition on it.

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
§1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each j of the rows (1), say 1.
```

- expected: `status COMPLETED`, output `1\n`, `events 17`, `ops 33`
- events: `A 1 #0 = 1`; `A 2 #1 = 1`; `A 3 #2 = 1`; `A 4 #3 = 1`; `A 5 #4 = 1`; `A 6 #5 = 1`; `…`; `A 12 #11 = 1`; `A 13 #12 = 1`; `A 14 #13 = 1`; `A 15 #14 = 1`; `A 16 #15 = 1`; `S 16 says 1`
- basis: §19.1, §12 (19.1 item 6, §12, point 39)
- working: 16 loops of one turn, 2 each, and Say 1. Sixteen are allowed.

### a-tree-62

A statement whose expression is 62 levels deep.

```
§1 For each i of the rows (1), say 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus …  1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: `status COMPLETED`, output `62\n`, `events 2`, `ops 64`
- events: `A 1 #0 = 1`; `S 1 says 62`
- basis: §19.1, §13 (19.1 item 8, point 37)
- working: the loop is level 1, S 2, the 62 terms 62 more: 64, allowed. The loop 1, the value 1, Say 1, 61 additions.

## 19.1 A loop over rows of data: what is no such loop

### b-no-the

`of rows` without `the`.

```
§1 For each x of rows (1), say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 1)
- working: the head goes on to `of the rows`.

### b-empty-row

A row with nothing in it.

```
§1 For each x of the rows (), say 1.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 grammar, point 9)
- working: R has one value at least. Not VALUE-COUNT: the text does not parse.

### b-no-parentheses

Values without parentheses.

```
§1 For each x of the rows 1 and 2, say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 1, point 9)
- working: a row stands in parentheses, also with one value.

### b-name-in-row

A variable as a value.

```
§1 Let y be 1.
§2 For each x of the rows (y), say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 2, point 10)
- working: no name stands there. Not UNDECLARED, not a value read from y.

### b-date

A date.

```
§1 For each d of the rows (2026-12-29), say d.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 2, point 10)
- working: one token is a value; elsewhere this is 2026 less 12 less 29.

### b-deep-parentheses

A value in 25 more pairs of parentheses.

```
§1 For each x of the rows ((((((((((((((((((((((((((1)))))))))))))))))))))))))), say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 2, point 11)
- working: "no parentheses stand there": the second `(` is the fault, read from left to right, however many follow. No expression begins here, so nothing is counted towards EXPRESSION-DEPTH.

### b-two-minuses

Two minuses.

```
§1 For each x of the rows (--3), say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 2, point 10)
- working: with or without one `-`.

### b-minus-text

A minus before a text.

```
§1 For each x of the rows (-"a"), say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 2, point 10)
- working: the `-` belongs to a number. SYNTAX and not TYPE, for the text has no such form.

### b-comma-and-rows

A comma in front of the `and` between rows.

```
§1 For each x of the rows (1), and (2), say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 grammar, 19.3, point 6)
- working: 19.3: "never in front of `and`".

### b-two-ands-rows

Two `and` between rows.

```
§1 For each x of the rows (1) and (2) and (3), say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 grammar, point 6)
- working: `["and" R]` stands once.

### b-row-behind-and

One more row behind the row that `and` brought.

```
§1 For each x of the rows (1) and (2), (3), say x.
```

- expected: refused **SYNTAX**
- basis: twin reading (19.1 item 1, 19.1 grammar, point 7)
- working: the grammar has the body there and nothing else; S begins with no `(`.
- other reading (`--alt rows-after-and`): item 1 to the letter: "A comma behind a row goes on to the next row if `(` follows it". Then three rows: 1, and each 1 and Say 1. → `status COMPLETED`, output `1\n2\n3\n`, `events 6`, `ops 7`

### b-comma-and-head

A comma in front of the `and` of the head.

```
§1 For each a, b, and c of the rows (a: 1, b: 2, c: 3), say a.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 grammar, point 5)
- working: `X ("," X)* ["and" X]`.

### b-two-names-in

Two names over a list.

```
§1 Let xs be the list 1, 2.
§2 For each x and y in xs, say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 1, 19.3, point 4)
- working: a list gives one name (19.3).

### b-two-names-from

Two names with bounds.

```
§1 For each x, y from 1 to 2, say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 item 1, point 4)
- working: `from` stands behind the first name only.

### b-label-reserved

A reserved word before the `:`.

```
§1 For each x of the rows (sum: 1), say x.
```

- expected: refused **SYNTAX**
- basis: §19.1 (19.1 grammar, point 12)
- working: X is an identifier, so this is no name of a value: phase 3, not VALUE-NAME.

### b-unknown-procedure

An unknown procedure as the statement, behind a row that is too long.

```
§1 For each x of the rows (1, 2), go.
```

- expected: refused **UNKNOWN-PROCEDURE**
- basis: §19.1, §13 (19.1 item 1, §13, point 22)
- working: UNKNOWN-PROCEDURE is phase 3, over S too; VALUE-COUNT is phase 6.

### b-empty-block

`do the following` with nothing below, and a row that is too long.

```
§1 For each x of the rows (1, 2), do the following.
```

- expected: refused **EMPTY-BLOCK**
- basis: §19.1, §13 (19.1 item 1, point 22)
- working: the first form must have children; that is phase 4, before the rows are looked at.

### b-children

A clause below the loop with a statement.

```
§1 For each x of the rows (1, 2), say x.
§1.1 Say 3.
```

- expected: refused **UNEXPECTED-CHILDREN**
- basis: §19.1, §13 (19.1 item 1, point 22)
- working: "and the second none": phase 4.

## 19.1 A loop over rows of data: names, types and the order of checks

### c-count

Two values for one name.

```
§1 For each x of the rows (1, 2), say x.
```

- expected: refused **VALUE-COUNT**
- basis: §19.1 (19.1 item 6, 19.3)
- working: that is one row with two values (19.3).

### c-count-second-row

Too few values in the second row.

```
§1 For each x and s of the rows (1, "a") and (2), say x.
```

- expected: refused **VALUE-COUNT**
- basis: §19.1 (19.1 item 6)
- working: each row has as many values as there are names.

### c-count-before-names

One value too few, and a wrong name.

```
§1 For each a and b of the rows (c: 1), say a.
```

- expected: refused **VALUE-COUNT**
- basis: §19.1 (19.1 item 6, point 23)
- working: first how many values stand there, then their names.

### c-name-wrong

Another name than the one at that place.

```
§1 For each x of the rows (1) and (y: 2), say x.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 3, point 17)
- working: "another name is VALUE-NAME".

### c-name-capitals

The name in other capitals.

```
§1 For each day of the rows (Day: 1), say day.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 3, §14 item 11, point 17)
- working: compared as spelled.

### c-name-order

The right names in the wrong order.

```
§1 For each a and b of the rows (b: 1, a: 2), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 3, point 17)
- working: X is the name at that place; a name does not move a value.

### c-name-numbers

A whole and a fixed number without names.

```
§1 For each a and b of the rows (1, 2.5), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 3, point 14)
- working: both are numbers: one group of two.

### c-name-one-of-two

One of two texts named.

```
§1 For each a and b of the rows (a: "p", "q"), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 3, point 16)
- working: each value of the group is named.

### c-name-truths

Two truth values without names.

```
§1 For each a, n and b of the rows (true, 1, false), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 3, point 14)
- working: a and b are one group; n is alone in its own.

### c-name-later-row

Names in the first row only.

```
§1 For each a and b of the rows (a: 1, b: 2) and (3, 4), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 3, point 15)
- working: "every row names each value of that group".

### c-group-first-row

A second number that only the second row has.

```
§1 For each a and b of the rows (1, "x") and (2, 3), say a.
```

- expected: refused **TYPE**
- basis: §19.1 (19.1 item 3, point 15)
- working: the groups come from the first row: a is a number, b a text, so no name is asked for. The 3 is no text.

### c-group-by-place

A text without a name where the first row has the first of two numbers.

```
§1 For each a and b of the rows (a: 1, b: 2) and ("x", b: 3), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 items 3, 6, point 15)
- working: a is in the group of numbers, so its value is named in every row; the names come before the types.

### c-name-before-range

A number too large, and no names.

```
§1 For each a and b of the rows (9223372036854775808, 2), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 6, point 23)
- working: the names of all values, then the values.

### c-names-before-values

A number too large with its name, and behind it a number without.

```
§1 For each a and b of the rows (a: 9223372036854775808, 2), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 6, point 23)
- working: the names of all values of a row come before its first value.
- added after the first run, worked before it was run itself: a plant that asks for each name just before its value was missed: in c-name-before-range the first value lacks its name, too

### c-range-before-later-names

A number too large in the first row, no names in the second.

```
§1 For each a and b of the rows (a: 9223372036854775808, b: 1) and (2, 3), say a.
```

- expected: refused **LITERAL-RANGE**
- basis: §19.1 (19.1 item 6, point 23)
- working: the first row is checked whole, its values too, before the second row's names.
- added after the first run, worked before it was run itself: a plant that asks for the names of all rows first was missed

### c-type

A fixed number under a whole one.

```
§1 For each x of the rows (1) and (2.5), say x.
```

- expected: refused **TYPE**
- basis: §19.1 (19.1 item 4, 19.3, point 19)
- working: nothing is promoted.

### c-type-other-way

A whole number under a fixed one.

```
§1 For each x of the rows (2.5) and (-1), say x.
```

- expected: refused **TYPE**
- basis: §19.1 (19.1 item 4, point 19)
- working: nor here, though a fixed variable would take a 1.

### c-type-floats

The same after `Decimals are floats`.

```
§1 Decimals are floats.
§2 For each x of the rows (2.5) and (1), say x.
```

- expected: refused **TYPE**
- basis: §19.1 (19.1 item 4, 19.3, point 19)
- working: 19.3: "That holds after `Decimals are floats.` too."

### c-range-minus

The least whole number written out.

```
§1 For each x of the rows (-9223372036854775808), say x.
```

- expected: refused **LITERAL-RANGE**
- basis: §19.1 (19.1 item 6, §11 item 36, point 21)
- working: the number behind the `-` is 2^63, one too large.

### c-range-before-next-row

A number too large in the first row, a value too many in the second.

```
§1 For each x of the rows (9223372036854775808) and (1, 2), say x.
```

- expected: refused **LITERAL-RANGE**
- basis: §19.1 (19.1 item 6, point 23)
- working: all checks of a row come before the next row.

### c-name-before-next-row

No names in the first row, a value missing in the second.

```
§1 For each a and b of the rows (1, 2) and (1), say a.
```

- expected: refused **VALUE-NAME**
- basis: §19.1 (19.1 item 6, point 23)
- working: the first row is checked whole.

### c-type-before-next-row

A wrong type in the second row, a value too many in the third.

```
§1 For each x of the rows (1), ("a") and (1, 2), say x.
```

- expected: refused **TYPE**
- basis: §19.1 (19.1 item 6, point 23)
- working: the types of a row, too, come before the next row.

### c-range-before-type

A number too large where a text is asked for.

```
§1 For each x of the rows ("a") and (9223372036854775808), say x.
```

- expected: refused **LITERAL-RANGE**
- basis: §19.1 (19.1 item 6, point 24)
- working: each with its own check and then its type.

### c-type-before-next-value

A wrong type, and behind it a number too large.

```
§1 For each a and b of the rows ("a", 1) and (2, 9223372036854775808), say a.
```

- expected: refused **TYPE**
- basis: §19.1 (19.1 item 6, point 24)
- working: the first value is done, its type included, before the second.

### c-redeclared-before-rows

A name that is visible, and a row that is too long.

```
§1 Let x be 1.
§2 For each x of the rows (1, 2), say x.
```

- expected: refused **REDECLARED**
- basis: §19.1 (19.1 items 5, 6, point 26)
- working: the names, then the rows: not as in the loops of §3 and 18.2, whose names come last.

### c-redeclared-twice

One name twice in the head.

```
§1 For each x and x of the rows (x: 1, x: 2), say 1.
```

- expected: refused **REDECLARED**
- basis: §19.1 (19.1 item 5, point 29)
- working: "also where it stands twice in the head".

### c-redeclared-rule

The name of a rule that is defined later.

```
§1 For each a and r of the rows (true, 1), say a.
§2 Define r as 2.
```

- expected: refused **REDECLARED**
- basis: §19.1, §11 (19.1 item 5, §11 item 47, point 29)
- working: rules are collected first, wherever they are defined.

### c-rows-before-body

A wrong type in a row, and an unknown name in the statement.

```
§1 For each x of the rows (1) and (true), say y.
```

- expected: refused **TYPE**
- basis: §19.1 (19.1 item 6, point 23)
- working: S comes last.

### c-read-only

The statement increases the name.

```
§1 For each x of the rows (1), increase x by 1.
```

- expected: refused **LOOP-VARIABLE**
- basis: §19.1 (19.1 item 5, point 28)
- working: as a counter is.

### c-let-in-body

The statement declares the name.

```
§1 For each x of the rows (1), let x be 2.
```

- expected: refused **REDECLARED**
- basis: §19.1 (19.1 item 5, point 30)
- working: the name is visible in the body.

### c-behind

The name behind the loop.

```
§1 For each x of the rows (1), say x.
§2 Say x.
```

- expected: refused **UNDECLARED**
- basis: §19.1 (19.1 item 5, point 30)
- working: seen in the body only.

### c-decimals-behind

`Decimals are floats` behind a row with a decimal.

```
§1 For each x of the rows (1.5), say x.
§2 Decimals are floats.
```

- expected: refused **DECIMALS-PLACE**
- basis: §3 (§3, point 20)
- working: it stands before any decimal literal, and the 1.5 is one.

### c-nesting-17

The seventeenth loop, with a name that is visible; the first of the sixteen round it goes over rows too.

```
§1 For each x of the rows (1), do the following.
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
§1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1.1 For each i2 of the rows (1), say 1.
```

- expected: refused **LOOP-NESTING**
- basis: §19.1, §12 (19.1 item 6, §12, point 39)
- working: the loop's place comes before its names; and a loop over rows counts for those inside it.

### c-tree-63

A statement whose expression is 63 levels deep.

```
§1 For each i of the rows (1), say 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus …  1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §19.1, §13 (19.1 item 8, point 37)
- working: the loop 1, S 2, 63 more: 65.

### c-premise-bounds

A premise that names a loop with bounds.

```
§1 For each i from 1 to 2, say i.
§2 We claim that true, given §1.
```

- expected: refused **PREMISE-TARGET**
- basis: §19.1 (19.1 item 9, point 40)
- working: it stays PREMISE-TARGET.

## 19.2 A text is read as the list of its characters

### d-length

The lengths of the section's table, and of the empty text.

```
§1 Let a be "Tea".
§2 Let b be "¢ 5".
§3 Let c be "né".
§4 Let d be "né".
§5 Let e be "".
§6 Say the list the length of a, the length of b, the length of c, the length of d, the length of e.
```

- expected: `status COMPLETED`, output `[3, 3, 2, 3, 0]\n`, `events 6`, `ops 12`
- events: `A 1 #0 = "Tea"`; `A 2 #1 = "¢ 5"`; `A 3 #2 = "né"`; `A 4 #3 = "né"`; `A 5 #4 = ""`; `S 6 says [3, 3, 2, 3, 0]`
- basis: §19.2 (19.2 items 1, 2, point 42)
- working: five Lets; Say 1, five lengths of 1, the list 1. In bytes they would be 3, 4, 3, 4 and 0. In §4 the accent is a character of its own (U+0301).

### d-widths

Characters at the edges of one, two, three and four bytes.

```
§1 Let t be "~¡߿ࠀ�𐀀􏿽".
§2 Say the length of t.
§3 For each c in t, say c.
```

- expected: `status COMPLETED`, output `8\n~\n¡\n߿\nࠀ\n\n�\n𐀀\n􏿽\n`, `events 18`, `ops 20`
- events: `A 1 #0 = "~¡߿ࠀ�𐀀􏿽"`; `S 2 says 8`; `A 3 #1 = "~"`; `S 3 says ~`; `A 3 #1 = "¡"`; `S 3 says ¡`; `…`; `A 3 #1 = "�"`; `S 3 says �`; `A 3 #1 = "𐀀"`; `S 3 says 𐀀`; `A 3 #1 = "􏿽"`; `S 3 says 􏿽`
- basis: §19.2 (19.2 items 1, 2, 4, point 43)
- working: U+007E; U+00A1, U+07FF; U+0800, U+E000, U+FFFD; U+10000, U+10FFFD: 1+2+2+3+3+3+4+4 = 22 bytes, 8 characters. Let 1; Say 1, length 1; the loop 1, a character 1 and Say 1.

### d-signs

A flag and a family: more characters than a reader sees.

```
§1 Let flag be "🇳🇴".
§2 Let family be "👨‍👩‍👧".
§3 Say the length of flag followed by " " followed by the length of family.
```

- expected: `status COMPLETED`, output `2 5\n`, `events 3`, `ops 7`
- events: `A 1 #0 = "🇳🇴"`; `A 2 #1 = "👨‍👩‍👧"`; `S 3 says 2 5`
- basis: §19.2 (19.2 item 1, 19.3, point 42)
- working: two letters of a flag; three faces and two joiners. Two Lets; Say 1, two lengths, joined 2.

### d-quote

A doubled quote, and a backslash.

```
§1 Let t be "a""b\n".
§2 Say the length of t followed by item 2 of t.
```

- expected: `status COMPLETED`, output `5"\n`, `events 2`, `ops 5`
- events: `A 1 #0 = "a"b\n"`; `S 2 says 5"`
- basis: §19.2 (19.2 item 1, §2, point 42)
- working: a, one quote, b, the backslash, n: 5. Let 1; Say 1, length 1, item 1, joined 1.

### d-joined

A letter joined to an accent.

```
§1 Let t be "e" followed by "́".
§2 Say the length of t.
```

- expected: `status COMPLETED`, output `2\n`, `events 2`, `ops 4`
- events: `A 1 #0 = "é"`; `S 2 says 2`
- basis: §19.2 (19.2 item 1, point 42)
- working: nothing is composed: two characters. Let 1, joined 1; Say 1, length 1.

### d-printed-number

How many characters a number prints.

```
§1 Let n be -12.5.
§2 Let s be "" followed by n.
§3 Say the length of s.
```

- expected: `status COMPLETED`, output `5\n`, `events 3`, `ops 6`
- events: `A 1 #0 = -25/2 fixed`; `A 2 #1 = "-12.5"`; `S 3 says 5`
- basis: §19.2, §19.3 (19.3, 19.2 item 2)
- working: Let 1, the negation 1; Let 1, joined 1; Say 1, length 1.

### d-length-is-an-int

A conversion and `to 1 decimals` behind a length.

```
§1 Let t be "Té".
§2 Say the length of t as a fixed.
§3 Say the length of t to 1 decimals.
§4 Say the length of t divided by 4 to 1 decimals.
```

- expected: `status COMPLETED`, output `2.0\n2.0\n0.5\n`, `events 4`, `ops 11`
- events: `A 1 #0 = "Té"`; `S 2 says 2.0`; `S 3 says 2.0`; `S 4 says 0.5`
- basis: §19.2 (19.2 item 2, §4, 18.5 item 7, point 46)
- working: Let 1; Say 1, length 1, conversion 1; Say 1, length 1, the text 1; Say 1, length 1, the division of two whole numbers 1, the text 1.

### d-item

Characters of one to four bytes by their numbers.

```
§1 Let t be "né€😀".
§2 For each i from 1 to 4, say item i of t.
```

- expected: `status COMPLETED`, output `n\né\n€\n😀\n`, `events 9`, `ops 14`
- events: `A 1 #0 = "né€😀"`; `A 2 #1 = 1`; `S 2 says n`; `A 2 #1 = 2`; `S 2 says é`; `A 2 #1 = 3`; `S 2 says €`; `A 2 #1 = 4`; `S 2 says 😀`
- basis: §19.2 (19.2 item 3, point 43)
- working: Let 1; For 1, four turns of 1, Say 1, item 1.

### d-item-last

The last character, and the one before it.

```
§1 Let t be "né€".
§2 Say item the length of t of t.
§3 Say item (the length of t minus 1) of t.
```

- expected: `status COMPLETED`, output `€\né\n`, `events 3`, `ops 8`
- events: `A 1 #0 = "né€"`; `S 2 says €`; `S 3 says é`
- basis: §19.2 (19.2 item 3, §4, point 46)
- working: Let 1; Say 1, length 1, item 1; Say 1, length 1, minus 1, item 1.

### d-item-too-far

A number between the characters and the bytes.

```
§1 Let t be "né".
§2 Let i be 3.
§3 Say item i of t.
```

- expected: `status REFUSED INDEX-OUT-OF-RANGE 3`, no output, `events 3`, `ops 4`
- events: `A 1 #0 = "né"`; `A 2 #1 = 3`; `R 3 INDEX-OUT-OF-RANGE`
- basis: §19.2 (19.2 item 3, point 47)
- working: two characters in three bytes. Two Lets, Say 1, item 1: the refused one is counted.

### d-item-zero

Item 0.

```
§1 Let t be "ab".
§2 Say item 0 of t.
```

- expected: `status REFUSED INDEX-OUT-OF-RANGE 2`, no output, `events 2`, `ops 3`
- events: `A 1 #0 = "ab"`; `R 2 INDEX-OUT-OF-RANGE`
- basis: §19.2 (19.2 item 3, point 47)
- working: the first character is item 1. Let 1, Say 1, item 1.

### d-item-negative

A number below 1.

```
§1 Let t be "ab".
§2 Say item -1 of t.
```

- expected: `status REFUSED INDEX-OUT-OF-RANGE 2`, no output, `events 2`, `ops 4`
- events: `A 1 #0 = "ab"`; `R 2 INDEX-OUT-OF-RANGE`
- basis: §19.2 (19.2 item 3, point 47)
- working: nothing is counted from the end. Let 1; Say 1, the negation 1, item 1.
- added after the first run, worked before it was run itself: the second reading of §19: many languages take the last one here, and no case showed it

### d-item-is-a-text

Characters compared and joined.

```
§1 Let t be "305".
§2 Say item 1 of t is "3".
§3 Say item 2 of t followed by item 1 of t.
```

- expected: `status COMPLETED`, output `true\n03\n`, `events 3`, `ops 8`
- events: `A 1 #0 = "305"`; `S 2 says true`; `S 3 says 03`
- basis: §19.2 (19.2 item 3, 19.3, point 54)
- working: Let 1; Say 1, item 1, comparison 1; Say 1, two items, joined 1.

### d-digit-no-number

A digit of a text compared with a number.

```
§1 Let t be "305".
§2 Say item 1 of t is 3.
```

- expected: refused **TYPE**
- basis: §19.3 (19.3, point 54)
- working: a digit in a text is a text.

### d-item-order

An unknown name as the number, and no text.

```
§1 Let n be 5.
§2 Say item y of n.
```

- expected: refused **UNDECLARED**
- basis: §19.2, §13 (19.2 item 7, §13, point 50)
- working: I, then T.

### d-number

The length of a number.

```
§1 Let n be 305.
§2 Say the length of n.
```

- expected: refused **TYPE**
- basis: §19.3 (19.3)
- working: a number is no list and no text.

### d-rule-name

The length of what a rule gives.

```
§1 Define r as "abc".
§2 Say the length of r.
```

- expected: refused **UNDECLARED**
- basis: §13 (§13, item 48, point 45)
- working: a rule is no variable.

### d-literal-length

The length of a text that is written there.

```
§1 Say the length of "abc".
```

- expected: refused **SYNTAX**
- basis: §19.2 (19.2 item 6, point 44)
- working: T is a name.

### d-literal-loop

A loop over a text that is written there.

```
§1 For each x in "abc", say x.
```

- expected: refused **SYNTAX**
- basis: §19.2 (19.2 item 6, point 44)
- working: T is a name.

### d-literal-item

An item of a text that is written there.

```
§1 Say item 1 of "305".
```

- expected: refused **SYNTAX**
- basis: twin reading (19.2 item 6, 19.3, point 44)
- working: T is a name, says item 6; it leaves this form out of its list.
- other reading (`--alt item-of-literal`): 19.3 writes "`item 1 of "305"` is `"3"`", as if it could stand in a text. Then Say 1, item 1. → `status COMPLETED`, output `3\n`, `events 1`, `ops 2`

### d-loop

A loop over a text, `the` before both names.

```
§1 Let t be "né".
§2 For each the letter in the t, say letter followed by ".".
```

- expected: `status COMPLETED`, output `n.\ne.\ń.\n`, `events 7`, `ops 11`
- events: `A 1 #0 = "né"`; `A 2 #1 = "n"`; `S 2 says n.`; `A 2 #1 = "e"`; `S 2 says e.`; `A 2 #1 = "́"`; `S 2 says ́.`
- basis: §19.2 (19.2 item 4)
- working: Let 1; the loop 1; three characters of 1, Say 1, joined 1. The accent is the third.

### d-loop-empty

A loop over the empty text.

```
§1 Let t be "".
§2 For each c in t, say c.
§3 Say t.
```

- expected: `status COMPLETED`, output `\n`, `events 2`, `ops 3`
- events: `A 1 #0 = ""`; `S 3 says `
- basis: §19.2 (19.2 item 4, 18.2 item 4)
- working: Let 1, the loop 1 and no turn, Say 1.

### d-loop-nested

Two loops over one text, and one over the character of a loop.

```
§1 Let t be "aé".
§2 For each c in t, do the following.
§2.1 For each d in t, say c followed by d.
§2.2 For each d in c, say the length of d.
```

- expected: `status COMPLETED`, output `aa\naé\n1\néa\néé\n1\n`, `events 15`, `ops 26`
- events: `A 1 #0 = "aé"`; `A 2 #1 = "a"`; `A 3 #2 = "a"`; `S 3 says aa`; `A 3 #2 = "é"`; `S 3 says aé`; `…`; `A 3 #2 = "a"`; `S 3 says éa`; `A 3 #2 = "é"`; `S 3 says éé`; `A 4 #3 = "é"`; `S 4 says 1`
- basis: §19.2 (19.2 items 4, 6, point 52)
- working: Let 1; the loop 1; a character 1, then 1 and twice 1, Say 1, joined 1: 7, then 1 and once 1, Say 1, length 1: 4. So 1+1+2 times 12.

### d-loop-text-grows

The statement makes the loop's text longer.

```
§1 Let t be "né".
§2 For each c in t, set t to t followed by c.
§3 Say t.
```

- expected: `status COMPLETED`, output `néné\n`, `events 6`, `ops 9`
- events: `A 1 #0 = "né"`; `A 2 #1 = "n"`; `A 2 #0 = "nén"`; `A 2 #1 = "é"`; `A 2 #0 = "néné"`; `S 3 says néné`
- basis: §19.2 (19.2 item 4, point 49)
- working: Let 1; the loop 1, two characters of 1, Set 1, joined 1; Say 1. The new characters do not come.

### d-loop-text-emptied

The block empties the loop's text.

```
§1 Let t be "abc".
§2 For each c in t, do the following.
§2.1 Set t to "".
§2.2 Say c.
```

- expected: `status COMPLETED`, output `a\nb\nc\n`, `events 10`, `ops 11`
- events: `A 1 #0 = "abc"`; `A 2 #1 = "a"`; `A 3 #0 = ""`; `S 4 says a`; `A 2 #1 = "b"`; `A 3 #0 = ""`; `S 4 says b`; `A 2 #1 = "c"`; `A 3 #0 = ""`; `S 4 says c`
- basis: §19.2 (19.2 item 4, point 49)
- working: Let 1; the loop 1; three characters of 1, Set 1, Say 1.

### d-loop-order

A name that is visible, over a number.

```
§1 Let x be 1.
§2 For each x in x, say y.
```

- expected: refused **TYPE**
- basis: §19.2, §18.2 (19.2 item 7, 18.2 item 3, point 55)
- working: T, then X, then S; a number is neither a list nor a text.

### d-loop-name-visible

The text's own name as the character's.

```
§1 Let t be "a".
§2 For each t in t, say y.
```

- expected: refused **REDECLARED**
- basis: §19.2, §18.2 (19.2 item 7, 18.2 item 3, point 55)
- working: t is good as the text; then the new name; S last.

### d-read-only

The statement sets the character.

```
§1 Let t be "a".
§2 For each c in t, set c to "b".
```

- expected: refused **LOOP-VARIABLE**
- basis: §19.2, §18.2 (19.2 item 4, 18.2 item 2, point 52)
- working: X is as a counter is.

### d-nesting-17

The seventeenth loop, over an unknown name; the first of the sixteen round it goes over a text.

```
§1 Let t be "a".
§2 For each c in t, do the following.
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
- basis: §19.2, §12 (19.2 item 7, §12, point 55)
- working: a loop over a text counts like any other, and its place is checked first.

### d-premise

A premise that names a loop over a text.

```
§1 Let t be "a".
§2 For each c in t, say c.
§3 We claim that true, given §2.
```

- expected: refused **PREMISE-TARGET**
- basis: §19.1 (19.1 item 9, point 40)
- working: it stays PREMISE-TARGET.

### d-certificate

The cost of a loop over a text.

```
§1 Let t be "aé".
§2 For each c in t, say c.
§3 We claim that the length of t is 2, by the certificate of §2.
```

- expected: `status COMPLETED`, output `a\né\n`, `events 6`, `ops 9`, `claim 0 3 1 1 2 2 5`
- events: `A 1 #0 = "aé"`; `A 2 #1 = "a"`; `S 2 says a`; `A 2 #1 = "é"`; `S 2 says é`; `C 3 claim 0 holds`
- basis: §19.2 (19.2 item 7, §7)
- working: Let 1; the loop 1, two characters of 1 and Say 1: 5; the claim 1, length 1, comparison 1, so its own cost is 2.

### d-set-item

An item of a text set, to an unknown name.

```
§1 Let t be "ab".
§2 Set item 1 of t to y.
```

- expected: refused **TYPE**
- basis: §19.2 (19.2 item 5, point 50)
- working: the number, T, then what is stored: T is the first fault.

### d-set-item-order

An item of a text set, at an unknown number.

```
§1 Let t be "ab".
§2 Set item y of t to "x".
```

- expected: refused **UNDECLARED**
- basis: §19.2, §13 (19.2 item 5, §13, point 50)
- working: the number comes before T.

### d-increase-item

An item of a text increased.

```
§1 Let t be "12".
§2 Increase item 1 of t by 1.
```

- expected: refused **TYPE**
- basis: §19.2 (19.2 item 5, point 50)
- working: it stays TYPE.

### d-append

A text appended to a text.

```
§1 Let t be "ab".
§2 Append "c" to t.
```

- expected: refused **TYPE**
- basis: §19.2 (19.2 item 5, point 50)
- working: a text is built with `followed by`.

### d-append-order

An unknown name appended to a text.

```
§1 Let t be "ab".
§2 Append y to t.
```

- expected: refused **UNDECLARED**
- basis: §19.2, §13 (19.2 item 5, §13, point 50)
- working: E, then T.

### d-remove

The last item of a text removed.

```
§1 Let t be "ab".
§2 Remove the last item of t.
```

- expected: refused **TYPE**
- basis: §19.2 (19.2 item 5, point 50)
- working: it stays TYPE.

### d-sum

The sum of the items of a text.

```
§1 Let t be "12".
§2 Say the sum of the items of t.
```

- expected: refused **TYPE**
- basis: §19.2 (19.2 item 5, point 50)
- working: it stays TYPE.

### d-set-item-of-character

An item of a loop's character set.

```
§1 Let t be "ab".
§2 For each c in t, set item 1 of c to "x".
```

- expected: refused **LOOP-VARIABLE**
- basis: twin reading (19.2 items 5, 6, §11 item 29, point 51)
- working: a read-only name is LOOP-VARIABLE, item forms included, "checked before the list type" (§11 item 29); "stay" keeps what was.
- other reading (`--alt text-item-type`): item 5 to the letter: `Set item I of T` is TYPE, T being any of the names of item 6. → refused **TYPE**

### d-list-of-texts

Characters in a list.

```
§1 Let t be "ab".
§2 Let xs be the list item 1 of t, item 2 of t.
```

- expected: refused **TYPE**
- basis: §5, §19.4 (§5, 19.4, point 53)
- working: there is no list of texts.

## Where the new forms meet each other and those of §18

### e-rows-and-characters

The characters of a text in a row, and its length in a claim.

```
§1 For each word and n of the rows ("né", 2) and ("", 0), do the following.
§1.1 We claim that the length of word is n.
§1.2 For each c in word, say c followed by n.
```

- expected: `status COMPLETED`, output `n2\né2\n`, `events 10`, `ops 19`, `claim 0 2 2 2 4 0 0`
- events: `A 1 #0 = "né"`; `A 1 #1 = 2`; `C 2 claim 0 holds`; `A 3 #2 = "n"`; `S 3 says n2`; `A 3 #2 = "é"`; `S 3 says é2`; `A 1 #0 = ""`; `A 1 #1 = 0`; `C 2 claim 0 holds`
- basis: §19 (19.1 item 7, 19.2 items 2, 4, 6)
- working: the loop 1; a row 2, claim 1, length 1, comparison 1, the inner loop 1; in the first row two characters of 1, Say 1, joined 1: 12; in the second 6.

### e-set-item-of-row

An item of a row's text increased.

```
§1 For each w of the rows ("a"), increase item 1 of w by 1.
```

- expected: refused **LOOP-VARIABLE**
- basis: twin reading (19.1 item 5, 19.2 item 5, point 51)
- working: as for a loop's character.
- other reading (`--alt text-item-type`): item 5 to the letter. → refused **TYPE**

### e-call

A call with values as the statement.

```
§1 To bill the item with the text name, quantity and price, do the following.
§1.1 Say name followed by ": " followed by quantity times price.
§2 For each what, n and cents of the rows ("Tea", n: 2, cents: 240) and ("Rye", n: 1, cents: 95), bill the item with what, quantity: n and price: cents.
```

- expected: `status COMPLETED`, output `Tea: 480\nRye: 95\n`, `events 14`, `ops 23`
- events: `A 3 #3 = "Tea"`; `A 3 #4 = 2`; `A 3 #5 = 240`; `A 3 #0 = "Tea"`; `A 3 #1 = 2`; `A 3 #2 = 240`; `S 2 says Tea: 480`; `A 3 #3 = "Rye"`; `A 3 #4 = 1`; `A 3 #5 = 95`; `A 3 #0 = "Rye"`; `A 3 #1 = 1`; `A 3 #2 = 95`; `S 2 says Rye: 95`
- basis: §19.1, §18.6 (19.1 item 7, 18.6 item 5, 18.7, point 56)
- working: the loop 1; a row 3, the call 1, its values 3, Say 1, joined 2, times 1: 11. The procedure's names are 0 to 2, the loop's 3 to 5; all six events of a row name the loop's clause.

### e-procedure-text

The characters of a text handed to a procedure.

```
§1 To spell with the text word, do the following.
§1.1 For each c in word, say c.
§1.2 Say item the length of word of word.
§2 Spell with "né".
```

- expected: `status COMPLETED`, output `n\né\né\n`, `events 6`, `ops 10`
- events: `A 4 #0 = "né"`; `A 2 #1 = "n"`; `S 2 says n`; `A 2 #1 = "é"`; `S 2 says é`; `S 3 says é`
- basis: §19 (19.2 item 6, 18.6 item 3)
- working: the call 1, its value 1; the loop 1, two characters of 1 and Say 1; Say 1, length 1, item 1.

### e-rule-text

The first character by a rule, with a proviso.

```
§1 Define the first of the text t as item 1 of t, provided that the length of t is greater than 0.
§2 Say the first of "éa".
§3 Say the first of "".
```

- expected: `status REFUSED RULE-UNDEFINED 3`, output `é\n`, `events 2`, `ops 9`
- events: `S 2 says é`; `R 3 RULE-UNDEFINED`
- basis: §19.2, §18.8 (19.2 item 6, 18.8)
- working: Say 1, the use 1, length 1, comparison 1, item 1; Say 1, the use 1, length 1, comparison 1, and no Define is left.

### e-rule-refuses

The first character of nothing, inside a rule.

```
§1 Define the head of the text t as item 1 of t.
§2 Say the head of "".
```

- expected: `status REFUSED INDEX-OUT-OF-RANGE 2`, no output, `events 1`, `ops 3`
- events: `R 2 INDEX-OUT-OF-RANGE`
- basis: §19.2, §6 (19.2 item 3, §6, 18.8)
- working: Say 1, the use 1, item 1. A refusal inside a rule names the clause that used it.

### e-cases

A value by cases as the statement, then with a text's items in it.

```
§1 For each a and ok of the rows (1, true) and (2, false), let y be a if ok, otherwise 0.
§2 Let t be "€".
§3 Let c be item 1 of t if the length of t is positive, otherwise "-".
§4 Say c.
```

- expected: `status COMPLETED`, output `€\n`, `events 9`, `ops 16`
- events: `A 1 #0 = 1`; `A 1 #1 = true`; `A 1 #2 = 1`; `A 1 #0 = 2`; `A 1 #1 = false`; `A 1 #2 = 0`; `A 2 #3 = "€"`; `A 3 #4 = "€"`; `S 4 says €`
- basis: §19, §18.4 (18.4, 19.2 items 2, 3, point 56)
- working: the loop 1; a row 2, Let 1, the condition 1: 9. Let 1. Let 1, the condition 1, length 1, positive 1, item 1. Say 1.

### e-lengths-summed

The lengths of the texts of the rows, summed.

```
§1 Let xs be a list of 0 copies of 1.
§2 For each w of the rows ("a"), ("né"), append the length of w to xs.
§3 Say the sum of the items of xs to 1 decimals.
```

- expected: `status COMPLETED`, output `3.0\n`, `events 6`, `ops 14`
- events: `A 1 #0 = []`; `A 2 #1 = "a"`; `P 2 #0 gets 1`; `A 2 #1 = "né"`; `P 2 #0 gets 2`; `S 3 says 3.0`
- basis: §19, §18 (18.3, 18.5, 19.2 item 2)
- working: Let 1, the list 1; the loop 1, two rows of 1, Append 1, length 1; Say 1, the sum 1 and 2, the text 1.

### e-length-as-index

The length of a text as the number of a list's item.

```
§1 Let t be "né".
§2 Let xs be the list 1, 2, 3.
§3 Set item the length of t of xs to 9.
§4 Say xs.
```

- expected: `status COMPLETED`, output `[1, 9, 3]\n`, `events 4`, `ops 6`
- events: `A 1 #0 = "né"`; `A 2 #1 = [1, 2, 3]`; `E 3 #1 item 2 = 9`; `S 4 says [1, 9, 3]`
- basis: §19.2, §3 (19.2 item 2, §11 item 27, point 46)
- working: Let 1; Let 1, the list 1; Set 1, length 1; Say 1.

## Texts of today that look like a new form

### t-procedure-name

The words of the form in a procedure's name and in a text.

```
§1 To print each name of the rows, do the following.
§1.1 Say "for each x of the rows (1) and (2), say x".
§2 Print each name of the rows.
```

- expected: `status COMPLETED`, output `for each x of the rows (1) and (2), say x\n`, `events 1`, `ops 2`
- events: `S 2 says for each x of the rows (1) and (2), say x`
- basis: §13 (§13, point 58)
- working: the call 1, Say 1. A name may hold any words behind its first.

### t-in-the-rows

A list named `rows` with `the` before it.

```
§1 Let rows be the list 1, 2.
§2 For each x in the rows, say x.
```

- expected: `status COMPLETED`, output `1\n2\n`, `events 5`, `ops 7`
- events: `A 1 #0 = [1, 2]`; `A 2 #1 = 1`; `S 2 says 1`; `A 2 #1 = 2`; `S 2 says 2`
- basis: §18.2 (§19, `rows` is no reserved word, 18.2, point 57)
- working: `in` begins a loop over a list; `rows` is its name. Let 1, the list 1; the loop 1, two items of 1 and Say 1.
- added after the first run, worked before it was run itself: the second reading of §19: `in the rows` stands one word beside the form

### t-rule-rows

A rule named `rows` that takes a value, beside the form.

```
§1 Define the rows of n as n times 2.
§2 Say the rows of 3.
§3 For each x of the rows (1) and (2), say the rows of x.
§4 For each i from 1 to the rows of 1, say i.
```

- expected: `status COMPLETED`, output `6\n2\n4\n1\n2\n`, `events 9`, `ops 19`
- events: `S 2 says 6`; `A 3 #1 = 1`; `S 3 says 2`; `A 3 #1 = 2`; `S 3 says 4`; `A 4 #2 = 1`; `S 4 says 1`; `A 4 #2 = 2`; `S 4 says 2`
- basis: §18.8, §19 (18.8, point 57)
- working: Say 1, the use 1, times 1; the loop 1, two rows of 1, Say 1, the use 1, times 1; For 1, the use 1, times 1, two turns of 1 and Say 1: 3+9+7.

## Slips of the hand

None: no expectation of this folder was changed after the twin first ran on it.

## Added after the first run

- `a-same-value`: a plant that writes an event only where the value changes was missed
- `c-names-before-values`: a plant that asks for each name just before its value was missed: in c-name-before-range the first value lacks its name, too
- `c-range-before-later-names`: a plant that asks for the names of all rows first was missed
- `d-item-negative`: the second reading of §19: many languages take the last one here, and no case showed it
- `t-in-the-rows`: the second reading of §19: `in the rows` stands one word beside the form

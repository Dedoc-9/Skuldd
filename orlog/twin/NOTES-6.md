# Round 6: notes on SPEC §19, written before any case and any code

Read for this: `TASK.md`, `SPEC.md` (§19 several times; §1 to §9, §11 to §14, §16 to §18 with it), `RUNTIME-SPEC.md` §3, §5, §7, §8,
`twin/`. Nothing outside this folder. Nothing here says what a reference does.

Marks, as in `NOTES-5.md`:
- **settled**: a hasty reader could go wrong, but a sentence decides; it is named.
- **thin**: a sentence decides only if it is read together with another one, or two sentences pull apart; I say which. Somebody who
  writes a second program may miss it.
- **open**: no sentence decides. The way the twin takes, and why, is given.
- **not visible**: both ways give the same result on every text.

Where a text can show the other way of a thin or open point, that way is an `--alt` name. The numbers are used by `twin/probes6/`.

## 19.0 The whole section

1. **What the section holds before (thin).** Its third sentence lists "§3, §4, §5, §7, §11 items 11 and 31, §13, §14 and §18". Item 31 speaks of
   the targets of an agreement, and §19 says nothing about these. The two items that §19 does contradict are not in the list: **item 32**
   ("A premise is a clause whose own statement is a claim") against 19.1 item 9, and **item 44** ("`length of` applies to lists only")
   against 19.2 item 2. The way taken: §19 holds before both, by the head of the file ("the later amendment governs the earlier") and §13,
   "Precedence". No text can show another way that makes sense: with item 44 in force 19.2 would say nothing.
2. **Words (settled).** `rows` is not reserved: "in this place it is read in either case, and elsewhere it is a name". So `of the ROWS` is the form;
   `rows` can be a list, a rule, a name in the head itself. `For`, `each`, `of`, `the`, `and`, `true`, `false` in either case, by §2.
3. **`the` before a name (settled).** One, where the next word is not reserved: before each name of the head, before T, before the X of a label.
   `(the the day: 1)` is nothing.

## 19.1 A loop over rows of data

**The grammar**

4. **Which word decides (settled).** The one behind the first name. `in` can be a name on either side: `For each in of the rows (1)` has the name `in`;
   `For each x and in of the rows (…)` has two names; `For each in in xs` is 18.2. Behind a second name neither `from` nor `in` begins
   anything: `For each x and y in xs` and `For each x, y from 1 to 2` are `SYNTAX`.
5. **The commas and the `and` of the head (settled).** `X ("," X)* ["and" X]`: commas alone will do (`a, b of the rows`), `, and` will not, nor will two `and`.
6. **The commas and the `and` of the rows (settled by the grammar).** The same. `(1), (2) and (3)`; `(1), (2)`; never `(1), and (2)` (19.3 says so), never `(1) and
   (2) and (3)`.
7. **A row behind the `and` row (thin).** `(1) and (2), (3), say x`. Item 1 says: "A comma behind a row goes on to the next row if `(` follows it". The
   grammar has nothing but the body behind the row that follows `and`. **The twin's way: the grammar, `SYNTAX`.** The sentence tells which
   of two things a comma begins where both can stand; it does not add a place. Other way: `--alt rows-after-and`.
8. **The comma between the last row and the body (settled).** Always there. What follows it is no `(`, since no statement begins with one; so one
   token decides.
9. **A row (settled).** At least one value: `()` is `SYNTAX`. One value stands in parentheses too: `of the rows 1 and 2` is `SYNTAX`.
10. **A value (settled).** One token, a number with one `-` at most in front. `(--3)`, `(-"a")`, `(-true)`, `(+3)`, `((3))`, `(1 plus 2)`, `(3 as a float)`, `(y)`,
    `(this law's seal)`, `(the list 1)` are `SYNTAX`, whatever `y` is. `(- 3)` is `(-3)`: blanks are skipped (§2).
    - **A trap:** a date `(2026-12-29)` is `SYNTAX` here, where elsewhere it is a sum; `(1,000)` is two values.
11. **Many parentheses (settled).** The second `(` of `((((…1…))))` is `SYNTAX`, however many follow: "no parentheses stand there". A program that reads a
    value as an expression first and looks at it afterwards says `EXPRESSION-DEPTH` for 25 of them.
12. **A label (settled).** At the beginning of a value, before its `-`. A reserved word is none: `(sum: 3)` is `SYNTAX`, in phase 3 and not `VALUE-NAME`.
13. **The body (settled).** As in 18.1: a block or one S; no `then`, no `; otherwise` behind it. The loop is no inline statement: not in an If's arm, not as another
    loop's S.

**Names in a row**

14. **The groups (settled).** Three: numbers (whole, fixed and float together, as 18.7 has it), texts, truth values. A name belongs to one by "the value that stands for it in the
    first row": by the kind of the token, before any check of it.
15. **What a later row has to name (settled, and a reader may go wrong).** "Every row names each value of that group", and a group is made of names of the head. So the
    place decides, not what a later row writes there.
    - `(1, "x") and (2, 3)`: the two names are in two groups, no name is asked for, and the 3 is `TYPE`. By the values of row 2 it would be `VALUE-NAME`.
    - `(a: 1, b: 2) and ("x", b: 3)`: the first place is one of two numbers, so its value has to be named: `VALUE-NAME`, before `TYPE`.
16. **All of a group or none (settled).** Where two are in one group each of the two is named, in the first row too.
17. **A name that need not stand (settled).** It may, and then it must be the one at that place, as spelled (`Day` is not `day`). The right names in the wrong order are `VALUE-NAME`: a
    name does not move a value.
18. **No trace (settled).** Not counted, no event, no node.

**The types**

19. **The first row decides (settled).** Not the widest type of a column: `(1) and (2.5)` is `TYPE`, and so is `(2.5) and (1)`. `Decimals are floats` changes what 2.5 is and nothing in this.
20. **A decimal in a row is a decimal literal (settled, §3).** So a `Decimals are …` behind such a loop is `DECIMALS-PLACE`.
21. **−2^63 (settled, §11 item 36).** `(-9223372036854775808)` is `LITERAL-RANGE`: the number is checked without its `-`.

**The order of checks**

22. **In phase 3 (settled).** The form, then S; `UNKNOWN-PROCEDURE` looks into S (§13), so before every fault of a row that is no `SYNTAX`. Phase 4 comes before the rows too: `EMPTY-BLOCK`, `UNEXPECTED-CHILDREN`.
23. **In phase 6 (settled by item 6).** Place; names from left to right; row by row; the number of rows; S or the block. All three checks of one row come before the next row: `(9223372036854775808) and (1, 2)` is
    `LITERAL-RANGE`, not `VALUE-COUNT`. Inside a row: its length; the names of all its values; then value by value.
24. **The two checks of one value (settled).** `LITERAL-RANGE`, then `TYPE`; and both before the next value. `("a") and (9223372036854775808)` is `LITERAL-RANGE`; `("a", 1) and (2, 9223372036854775808)` is `TYPE`.
25. **In the first row (settled).** Its length and its names are checked like any other's. No value of it can be `TYPE`.
26. **Names before rows (settled, and against the habit of a For).** 18.1 and 18.2 check what the loop goes over before its counter, §13 refinement 1 says so of every statement ("a name the statement declares is
    checked after the statement's expressions"). Item 6 turns it round here: with `x` visible, `For each x of the rows (1, 2)` is `REDECLARED`.
27. **More than 2^24 rows (settled).** Behind the last row and before S. The twin asks with the bound of a list literal; a small bound can show the order (`twin/bound6.py`).

**The names**

28. **As a counter is (settled).** `Set`, `Increase`, `Decrease`, their item forms too, are `LOOP-VARIABLE` before anything about the type (§11 item 29); Append and Remove are `TYPE` (§13).
29. **Against what a name is new (settled).** What is visible, the names before it in the head, every rule wherever it stands, a procedure already defined (lowercased).
30. **Seen in the body only (settled).** Behind the clause they are free again; in S's own `Let` the name is visible, `REDECLARED`. No row can ask whether they are seen there, since no name stands in a row.
31. **Numbers (settled).** One for each name, in the order of the head, before those of the body; the same number in each turn.

**Running**

32. **There is no count for a turn (settled, a trap).** The For of §7 counts 1 a turn; here item 7 has 1 for each value and nothing for the row itself. A row of m values with k minuses costs m + k, then the body. n rows: 1 + sum.
33. **A minus (settled).** +1, behind the value's own +1. No value can refuse while running: the largest number has a negative.
34. **"With one name this is what 18.2 does over a list of these values" (thin).** True of the turns' counts and events where no `-` stands. With one, the list counts it when it is made and the loop does not; the list promotes 1 beside 2.5 and the rows do
    not; and a list of texts does not exist. Items 4 and 7 decide.
35. **Which clause (settled).** The events of the values name the loop's clause; S's events and refusals too (18.1 item 2); a block's name their own.
36. **All values of a row before the body (settled).** Not a name, then a turn.

**Tree, nesting, court**

37. **The tree (settled; for the rows not visible).** The loop is level 1, a value 2, the number under a `-` 3, S 2. No text can have a deep row. What shows is S: its expression may be 62 levels deep, as in 18.1.
38. **Nesting count of a value (not visible).** 1, and 2 with a `-`.
39. **`LOOP-NESTING` (settled).** "The loop's place": it counts as every loop, and is asked first, before the names.
40. **A premise (settled; one part thin).** The clause whose own statement is the loop, in either form, before or behind the claim (§11 item 32). A claim that is the S of the loop, or that stands in its block, may name the very loop: item 32 allows "the claim itself",
    and 19.1 item 9 has no condition. A loop with bounds, over a list or over a text is `PREMISE-TARGET`; so is an If, whatever is below it.
41. **A certificate (settled).** The loop is a clause like any other: a target behind it, its counter holds the whole loop; for a claim that it holds, `CERTIFICATE-TARGET` (§17).

## 19.2 A text is read as the list of its characters

42. **A character (settled).** One UTF-8 sequence. `e` and U+0301 are two; a ZWJ is one; a flag is two; `""` in a literal is one `"` (§2), `\n` is two. Texts that are joined keep their characters: nothing is composed when `"e"` meets U+0301.
43. **Where a character ends (settled).** At the next byte that is no continuation byte. Not in 16-bit units (U+1F600 is one, not two), not in bytes.
44. **T is a name (settled for two forms; for `item` thin).** Item 6 names `the length of "abc"` and `For each x in "abc"` as `SYNTAX` and leaves the third out, and 19.3 writes "`item 1 of "305"` is `"3"` and not 3" as if that could be written. "T is a name, as a list's is there"
    and the block ("`X` and `T` are identifiers") decide: `item 1 of "305"` is `SYNTAX`. Other way: `--alt item-of-literal`.
45. **Which names (settled).** Every visible variable that is a Text. A rule that gives a Text is `UNDECLARED` (§13, item 48), also where it takes no value.
46. **`the length of T` as a value (settled).** An atom: a conversion takes all of it, `to N decimals` too. As the I of an item it needs no parentheses: `item the length of t of t` is the last character.
47. **The bounds (settled).** 1 ≤ I ≤ the number of characters. For `"né"`, three bytes long, 3 is out of range. `item 1 of ""` always is.
48. **Counts (settled, item 7).** `length` 1. `item` I, then 1, then the bounds, so a refused one is counted. The loop 1, then 1 a character. How long the program looks counts nothing.
49. **The loop's text (settled).** "As it was when the loop began": `Set t to …` in the body changes no turn, neither longer nor shorter.
50. **Only reading: the five forms of item 5 (settled).** Each is `TYPE` where a list is asked for, at the place in the order where a list's name is checked: `Set item y of t` with an unknown `y` is `UNDECLARED`, `Set item 1 of t to y` is `TYPE`, `Append y to t` is `UNDECLARED`.
51. **The same on a name that is read-only (thin).** Item 5 says "stay `TYPE`", item 6 says that T can be a loop's name, a row's, a value handed over. For these `Set item 1 of c` and `Increase item 1 of c` are `LOOP-VARIABLE`, "checked before the list type" (§11 item 29), and have been until now: "stay" keeps
    them so. **The twin's way: `LOOP-VARIABLE`.** Other way, item 5 to the letter: `--alt text-item-type`. Append and Remove are `TYPE` in both.
52. **X in the loop (settled).** A Text, read-only. So it is itself a T: `the length of c` is 1, `For each d in c` has one turn.
53. **A text is no list elsewhere (settled).** `Say t` prints the text without brackets; a text beside a list in `=` is `TYPE` as ever; `the list item 1 of t` is `TYPE`, for there is no list of texts.
54. **A digit (settled).** `item 1 of t is 3` and `item 1 of t as an integer` are `TYPE`.
55. **Order at the loop (settled).** Place, T, X, S; X's fault behind T's though it is written first.

## Where they meet, and texts of today

56. **S of a loop over rows (settled).** A call with values: its `A` events name the loop's clause, and its labels are the callee's names. A Let with cases: its comma is behind the body's own comma and no row follows it.
57. **`rows` with a value (settled).** A rule `rows` that takes a value keeps `the rows of 3`; in the head of a loop the words `of the rows` are the form, whatever is defined. A rule `rows` and a head name `rows` are `REDECLARED`.
58. **A procedure's name (settled).** `To print each name of the rows, do the following` is a name of six words, as before.
59. **A text of before that is now something else (settled).** None that was accepted. A text that was refused may be refused with another code, or run: `Say the length of t.` was `TYPE`.

## What the twin keeps from before, and what I therefore do not ask a case about

As in rounds 4 and 5: §14 item 6 (an atom that is missing at the 25th position), item 7 (parentheses as a level of the tree), item 9 (the count of `copies`); §13's narrowed `PREMISE-TARGET` (a Let, a Set, an Increase, a Decrease, a Define as a premise); §16. A
premise that names a loop over rows is the one thing that §19 adds there. The law's bytes, the court and the notes are not the twin's.

# After the code

Everything above stood before the first case and the first line of code. Added afterwards:

60. **All 119 frozen cases were met at the first run.** No expectation was changed.
61. **Five cases came later**, each worked before it was run and marked in `probes6/EXPECTED.md`. Three because a plant was missed: `a-same-value` (point 32: the event is written also where the value does not change), `c-names-before-values` (point 23: the names of all values of
    a row, then the values), `c-range-before-later-names` (point 23, too: a row whole before the next). Two from a second reading of §19: `d-item-negative` (point 47: nothing is counted from the end) and `t-in-the-rows` (point 57: `in the rows` is a loop over a list named `rows`).
62. **An old case has another result now, as §19 wants it:** `probes/n44-length-of-text` holds `Say the length of t.` with a Text `t`, worked for §11 item 44 as `TYPE`; by 19.2 item 2 it runs (point 59). The case stays as it is; `probe_run.py --dir probes --check` says so and
    ends with 1. It is the only text of the older folders whose result changed.
63. **The own check of a text in a row** (more than 2^24 bytes, `LITERAL-RANGE`) is counted in bytes, not in characters, and comes before the next row. `bound6.py` shows it with a small bound, beside the bound on the rows (point 27).

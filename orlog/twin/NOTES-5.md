# Round 5: notes on SPEC §18, written before any case and any code

Read for this: `TASK.md`, `SPEC.md` (all of it, §18 several times), `RUNTIME-SPEC.md`, `twin/`, `src/orlog/numeric_ref.py`,
`src/orlog/seal.py`. Nothing outside this folder. Nothing here says what a reference does; §18 says no program does it yet.

Marks:
- **settled**: a hasty reader could go wrong, but a sentence decides; it is named.
- **thin**: a sentence decides if it is read together with another one that does not speak of §18; I say which. Somebody who
  writes a second program may miss it.
- **open**: no sentence decides. The way the twin takes, and why, is given; the other way is an `--alt` name where a text can show
  the difference.
- **not visible**: both ways give the same result on every text.

The numbers are used by `twin/probes5/`.

## 18.0 The whole section

1. **"Each of these forms is `SYNTAX` before this section" (settled, and the sentence is too wide).** `To pay with care, do the
   following.` and `Pay with care.` are accepted today: a procedure named "pay with care". The third sentence of the same
   paragraph and 18.6 item 8 say so. So for one value without a kind (or with a kind made of words) the form is not new, its
   meaning is.
2. **New words that are not reserved: `in`, `with`, `items`, `text`, `truth` (settled).** "No word becomes reserved." Each can be a
   variable, a rule, a value's name or a word of a procedure's name. Where the grammar asks for the word it is the word, elsewhere
   it is a name. §2's list "Not reserved: `a`, `an`, `under`, `case`" does not name them yet.
3. **Upper and lower case of these words (thin).** §2: "Keywords match case-insensitively; identifiers are case-sensitive", and
   words that are not reserved (`a`, `an`, `under`, `case`) are keywords in their places already. So `For each x IN xs`, `To pay
   WITH n` and `the sum of the Items of xs` are the new forms, also where a rule is named `Items`. Other way: a word that is not
   reserved is an identifier, and only `items` spelled so is the form. `--alt items-as-spelled`.
4. **`E` in "For each X from E to E, S" (settled).** The block calls `E` an expression. §3's row says the bounds are `sum`-level, and
   18.5 item 1 says that a loop's bound takes the decimals form in parentheses only, which is true of a `sum` and false of an
   expression. The bounds stay sums.
5. **`the` before a name that has its own `["the"]` in the grammar (open).** The block says that `X` is an identifier "with `the` before
   it where §11 item 26 allows it", and writes `["the"]` out in `p`, `h` and the atom besides.
   - `h` and the atom: one `the`, before the name. `the the n` is nothing in §4 either: "a filler before an identifier only when
     the next word is not reserved", and the next word after the first `the` is `the`.
   - `p` without a kind: the same, one `the`. `with the the n` is `SYNTAX`.
   - `p` with a written kind: `with the integer the n`, `with integer the n`. Item 26 allows a `the` at "any identifier
     position", and the place behind the kind is one. **The twin's way: accepted.** Other way: the grammar's own `["the"]` is the
     only place, so `SYNTAX`; `--alt kind-bare-name`.
   - `with text the n` is `SYNTAX` in both ways: `text` is the kind only before a word that is not reserved, `the` is reserved, so
     `text` is the name and `the n` is left over. (So the four kinds do not behave alike under the twin's way.)

## 18.1 A loop with one statement

6. **`then` (settled).** "As an `If` takes it (§3)" is about which statements S may be. An If writes `[then]` in its own form, this loop
   does not: `For each i from 1 to 2, then say i.` is `SYNTAX`.
7. **`; otherwise` behind S (settled).** Not in the form: `SYNTAX`. A clause `Otherwise, …` after the loop attaches to nothing:
   `ORPHAN-OTHERWISE`, as behind any loop.
8. **Is the loop itself an inline statement? (settled)** §3 lists the inline statements and §18 adds none. A loop inside an If's arm or
   as the S of another loop is `SYNTAX`.
9. **What the clause is (settled).** Its own statement is the loop. So a claim that stands in S is not "a clause whose own statement is a
   claim" (§11 item 32): naming the loop's clause as a premise is `PREMISE-TARGET`; naming it from a certificate behind it is
   allowed, and its cost counter holds the whole loop. A certificate written in S that names the loop's own clause names no
   earlier clause: `CERTIFICATE-TARGET`.
10. **Which clause (settled).** S's events and refusals name the loop's clause; so do a `Perform`'s values in S (18.6 item 5: "the call's
    clause"). What runs in the body of a procedure performed by S names the body's clauses, as ever.
11. **Scopes (settled).** The counter's scope, inside it S's own at each turn. `Let` in S declares anew each turn with one number. S may
    not declare the counter's name (`REDECLARED`). Behind the clause both names are free again.
12. **Order (settled).** Place (`LOOP-NESTING`), A and that it is an Int, B and that it is an Int, the counter's name, S. For phases:
    `EMPTY-BLOCK` cannot happen to this form, `UNEXPECTED-CHILDREN` can.
13. **The tree (settled).** The loop is level 1, its bounds and S at level 2, S's expression at 3. So S's expression may be 62 deep where
    the block's own clause may have 63.

## 18.2 A loop over a list

14. **Which word decides (settled).** The word after X. `in` may be the name on either side: `For each in from 1 to 2` is the loop of §3
    with a counter `in`; `For each in in xs` goes over xs; `For each x in in` over a list named `in`. `For each the in xs` has the
    name `in` and then no `from` or `in`: `SYNTAX`.
15. **L is a name (settled).** `in the list 1, 2`, `in (xs)`, `in xs of 3`, `in xs followed by ys` are `SYNTAX`. (`the` before it, as item 26.)
16. **"As it was when the loop began" (settled).** Every item is as it was, not only their number: `Set item 2 of L` in the first turn does not
    change the X of the second. `Set L to …` in the body neither.
17. **X is as a counter is (settled).** So the older rulings on a counter hold for it: Set, Increase, Decrease, item forms included, are
    `LOOP-VARIABLE`, before anything else about its type (§11 item 29); Append and Remove on it are `TYPE` (§13). Its type is that of
    the items, a truth value included.
18. **Order (settled, against the order of writing).** L is checked before X, though X is written first. `For each xs in xs` is `REDECLARED`
    (L is fine, X is visible); `For each r in y` with a rule `r` and no `y` is `UNDECLARED`. This is §13's refinement 1.
19. **L's three faults (settled).** No visible variable: `UNDECLARED`; a rule's name: `UNDECLARED`; a variable that is no list: `TYPE`.
20. **Counts and events (settled).** 1 for the loop, 1 for each item, the body. A list of n items and a body of b: 1 + n(1 + b). Event A, X's
    number, the item's value encoding, the loop's clause (§7's row for For). An empty list: 1, no event.
21. **Whether the list is copied before or after the loop's +1 (not visible).** Nothing stands between.
22. **L in the tree (settled).** Part of the loop's node. A node of its own would be a leaf at level 2: not visible either.

## 18.3 The sum of a list

23. **Which `sum` it is (settled).** The four words behind `the sum`: `of the items of`. `the sum of items of 3 and 4`, without the second
    `the`, is the old phrase with a rule `items` that takes a value. `the sum of the items and 1` is the old phrase with a
    name `items`. `the product of the items of 3 and 4` is a use of the rule `items`.
24. **It is the form whether or not a rule `items` exists (settled).** "Where … it is this form": decided by the words, in phase 3. So `the sum
    of the items of 3 and 4` is `SYNTAX` (3 is no name), whatever is defined.
25. **`the sum of the items of xs and 3` (settled, a trap).** The form ends with its name. What follows is the `and` of two conditions:
    `TYPE`. Nobody adds 3. In a call's values it is two values, in a list literal two items.
26. **A conversion behind it (settled, a trap beside 18.8).** It takes the whole sum: `the sum of the items of xs as a float` converts the
    sum. Behind a rule's use, `the tax of x as a float`, it converts x (point 87).
27. **L is a name (settled).** `the sum of the items of the list 1, 2` and `… of xs of 3` are `SYNTAX`.
28. **The value (settled).** It begins with 0 of the type and goes in order. So 2^63−1, 1, −1 is `OVERFLOW` at the second item though the sum
    would fit; and for Floats the order of the additions shows in the last digits. No exact or paired sum.
29. **Counts (settled).** 1, then 1 before each addition, the refused one included. n items: 1 + n. The first addition, 0 + item 1, is one.
30. **Nesting (settled).** One atom position. Read as the old phrase it would be two deep (`the sum of` over `the items`), so at the 24th
    place it tells the two readings apart.
31. **Order (settled).** `UNDECLARED`, then `TYPE` for no list or a list of truth values.

## 18.4 A value by cases

32. **The comma (settled).** Between the cases and before `otherwise` one comma, behind `otherwise` none. The If of §3 has it the other way
    round: a `;` before `otherwise`, a comma allowed behind it; the Otherwise clause needs the comma behind it. Three forms, three rules.
33. **What E and C are (settled).** Whole expressions, `or` included; `if` is reserved and ends them. `Let b be p or q if r, otherwise s` has the
    value `p or q`.
34. **A second case behind `otherwise` (settled).** `otherwise 2 if b, otherwise 3` is `SYNTAX`: the last part is an E, not a V.
35. **Where a list literal ends (settled, §11 item 34; a trap).** `the list 1, 2 if ok, otherwise the list 4`: the list goes on over its comma, and stops
    before `if` and before `, otherwise`. A condition that ends with a list literal takes the next case's value into the list:
    `"a" if s is "" followed by the list 1, "b" if t, otherwise "c"` is `SYNTAX` at the second `if`.
36. **Inline (settled).** "Behind these two and nowhere else" means behind Let and Set wherever these may stand: item 8 shows it in an If. So also
    in the S of a loop, in an Unless, in an Otherwise.
37. **Nowhere else (settled).** `Set item 1 of xs to 1 if …`, Say, Append, Increase, a value of a call, a Define, a claim, parentheses: `SYNTAX`,
    since `if` is left over.
38. **Order (settled).** Set: X and that it is no counter; then A; C and that it is a truth value; B and that it has A's type; D …; E and
    its type; only then whether the value fits X (§13 refinement 3; "then Let and Set go on as with any value of that type"). So
    with x an Int, `Set x to "a" if y, otherwise "b"` with y undeclared is `UNDECLARED`. Let: X's name last.
39. **"As they are written" (settled).** No promotion between the values; lists of different items are different types. A list literal's
    own promotion inside (`the list 1, 2.5`) is its own affair.
40. **Counts (settled).** Let or Set 1; 1 for each condition asked, before it; the condition's own; the chosen value's own; for a Set into a
    Fix or a Float the promotion 1, once, behind the value. Nothing for `otherwise`.
41. **What is not chosen (settled).** It is compiled (`LITERAL-RANGE`, `TYPE` and so on are met in it) and never worked out: `1 divided by 0` in a
    case that is not chosen does no harm.
42. **The tree (settled).** Let 1, the form 2, its parts 3. No atom position, so nothing for the nesting count.

## 18.5 A number as a text with N decimals

43. **How far E goes (settled).** `part := sum ["to" num "decimals"]`: the whole sum before it. `1 plus 2 to 1 decimals` is `3.0`. `"a" followed by 1
    plus 2 to 1 decimals` converts `1 plus 2`. Both sides of a comparison may have the form bare, though the text calls "an
    operand" one that needs parentheses: it means the operands of a sum, a term, a phrase.
44. **`to` that belongs to somebody else (settled).** `Append 1 to xs`: no number behind it. `Append x to 2 decimals to xs`: the first `to` is the
    form, the second Append's. `Set x to 3 to 2 decimals`: the other way round. `from 1 to 2 decimals` in a loop: a bound is a sum, so
    `decimals` is left over, `SYNTAX`. `to 2` without `decimals`, `to n decimals`: not the form, `SYNTAX` by what follows.
45. **N with a point (settled).** `SYNTAX`, in phase 3, before `UNDECLARED` in E.
46. **N outside 1 to 9 (settled).** `LITERAL-RANGE`, in phase 6, after E's faults and after `TYPE`. However long the number is.
47. **N with a zero in front, `to 02 decimals` (open).** "A whole number as written, from 1 to 9". `02` is a `num` of §2 and the number 2, as `Say 02.` says 2.
    **The twin's way: accepted, N is 2.** Other way: as written it is none of the nine digits, `LITERAL-RANGE`; `--alt n-one-digit`.
48. **Twice (settled).** `x to 2 decimals to 1 decimals` is `SYNTAX`; `(x to 2 decimals) to 1 decimals` is `TYPE`, a Text is no number.
49. **The rounding (settled).** Of the exact value, on its size, a half away from zero. Not the language's other rounding, which is half to even
    (`rounded to an integer`), and not that of the shortest text of a Float. `0.95 to 1 decimals` is `0.9`, for the Fix that is stored is
    0.9499999999534338712…; the Fix `2.675` gives `2.68` where the Float gives `2.67`.
50. **The sign (settled).** Of E, dropped when every digit of the result is 0. For the quotient: E is A/B, so its sign is that of the exact quotient:
    `1 divided by -8` is negative, `0 divided by -5` is not.
51. **"E's outermost construct is `A divided by B`" (settled).** What the parse puts on top: `a times b divided by c` is a division (A is the product);
    `a divided by b times c`, `a divided by b plus c`, `the negation of (a divided by b)`, `-(a divided by b)`, `(a divided by b) as a
    fixed` are none, and the division inside is exact or refused. `-a divided by b` and `the negation of a divided by b` are divisions. In
    `a divided by b divided by c` the first division is A, "one inside E", and must be exact. `/` is the same operator.
52. **"With both Int" (settled).** By their types. With one Fix or Float the division is today's, with its promotion (+1), and rounded to the type first;
    the digits are then those of the stored quotient. So two roundings, and they can show: `1.0 divided by 2000000000 to 9 decimals` is
    `0.000000000`, `1 divided by 2000000000 to 9 decimals` is `0.000000001`.
53. **A rule that ends in a division (settled).** "One inside a rule that E uses" is as today: refused if not exact. The rule's name on top of E is no division.
54. **Where the refusal of B = 0 falls (thin).** Item 9: the operands, then +1 for the division, then +1 for the text. §11 G4: a count stands immediately before its operation.
    So the refusal follows the division's +1 and the text's is not counted. Other way: the division is no operation of its own any more
    ("no exact division is asked for"), the digits are made in one step behind both counts; `--alt quotient-refused-late` (one more).
55. **`NOT-FINITE` (settled).** Behind the text's +1.
56. **Order (settled).** E with everything in it (for a division A, B, then that they go together), that it is a number, N.
57. **The tree of a division (open; the text asks for something it cannot have).** Item 10: "one node over E, and in case 7 one node over A and B". Case 7 is
    known when A and B have types, in phase 6. The tree is "the tree its parse builds" (§14 item 7) and its depth is checked in phase 3 (§13).
    No sentence says what the parse builds for `x divided by y to 2 decimals`. **The twin's way: wherever the outermost construct is
    written `A divided by B`, one node over A and B, whatever their types.** It is the only tree a parse can build that is right for whole numbers;
    for a Fix or a Float it lets one level more pass than "one node over E" would. Other way: always a node over E, and the division
    below it; `--alt decimals-over-division`. (A third way, a second check in phase 6, would put a phase-3 code into two phases.)
58. **Parentheses around the whole of E (settled).** They "change nothing (§14 item 7)": the division under them is seen, and for this form they are no
    level of the tree. The twin's own tree counts parentheses elsewhere (the reading that §14 settled against it, kept by the task). They are still
    atom positions for the nesting count.
59. **N in the count and the tree (settled).** No atom, no node.
60. **What the form is in the end (settled).** A Text: it can be compared with a Text, joined, handed over as a text, be a case's value. It is no
    number: `Increase x by 1 to 2 decimals` is `TYPE`.

## 18.6 A procedure with values

61. **Where the name ends (settled).** At the first `with` that is not its first word, in the definition and in the call. `To with care, do the following`
    has the name "with care" and no value; `To with with n` the name "with" and the value n; `To pay with with` a value named `with`.
    `To pay with, do the following` has a `with` and no name behind it: `SYNTAX`, though it is a procedure today.
62. **The kinds (settled).** `integer`, `fixed`, `float` are reserved, so always the kind; without a name behind them `SYNTAX`. `truth value` likewise,
    since `value` is reserved; `truth` alone is a name. `text` is the kind only before a word that is not reserved: `with text`,
    `with text and n`, `with the text, n` are names of whole numbers.
63. **A kind holds for its own name only (settled by the example; a trap).** `with the text name, quantity and price`: the law line gives `text, int, int`. So `with
    the fixed width and height` has a whole number `height`.
64. **The commas and `and` of the definition (settled).** `p ("," p)* ["and" p]`: no `, and`, no second `and`; `a, b` without `and` is allowed. The comma before `do the
    following` is the clause's: no name begins with `do`.
65. **The commas and `and` of the call (settled).** The innermost open form takes them: `the sum of 1 and 2 and 3` is the value 3 and then 3. `Check with a and b` is two
    values, never one condition: `VALUE-COUNT` where one truth value is asked for. In front of `;` the call ends.
66. **A list literal in a value (settled, §11 item 34; a trap).** It goes on over `,` and `and` before a name, and a label begins with a name: `Show with "x" followed by
    the list 1, 2 and price: 3` reads `price` as the third item and stops at the `:`, `SYNTAX`. The list needs parentheses.
67. **`REDECLARED` (settled).** A value's name against: what is visible at the To (the top-level variables before it), every rule wherever it stands (§11 item 47),
    a procedure already defined, compared lowercased (§13). Not against the procedure's own name: it is defined when its body ends (§13).
    `To pay with pay` is allowed.
68. **Two values of one name (thin).** `with n and n`. The name "is seen in the body and nowhere else", so at the second `n` the first is, strictly, not visible. But "a
    new name, as in a Let", and "a Let of each name before the body": the second Let would be `REDECLARED`. So it is.
69. **Behind the clause (settled).** The names are gone. A later top-level Let, another To, a loop may use them. In the body they are visible: a Let of
    the same name there is `REDECLARED`, Set and Increase are `LOOP-VARIABLE`.
70. **Numbers (settled).** The values are numbered at the To, in order, then the body's names. A procedure that nobody performs uses up its numbers.
71. **Order at a To (settled).** Place; name; each value's name from left to right; body.
72. **Order at a call (settled).** Phase 3: that the statement parses, that the name is known. Phase 6: `PERFORM-BEFORE-DEFINITION`; `VALUE-COUNT`; all names (`VALUE-NAME`);
    then the first value and that it fits, the second and that it fits.
73. **One name with two numbers of values (settled).** `To go` and `To go with n` have one name: the second is `REDECLARED`. There is no choice by number.
74. **Counts and events (settled).** Call 1; for each value 1, its own, a promotion 1; event A at once, before the next value is worked out. Its number is the
    name's, its clause the call's (for an inline call the arm's, for the S of a loop the loop's).
75. **What the call sees (settled).** The caller's names. The callee's names are not visible to it, even when one is spelled as the caller's.
76. **Kinds (settled).** A whole number fits fixed and float. Nothing else is changed on the way: Fix to integer, Fix to float, a number to text are `TYPE`.
    A list never fits.
77. **The tree (settled).** The call is the statement's node, each value a child. An inline call: one level more.
78. **A premise that names a call with values (settled).** A clause whose own statement is such a call. An If or a loop that holds one inline is not
    (§13 says so of an If). It may stand behind the claim (§11 item 32). A To with values is none.
79. **A procedure whose name holds `with` today (settled).** Item 8. The second of its two cases needs the word spelled with other capitals in the two lines: a rule `n`
    refuses at the call `Go with n`, and `To go with n` would itself be `REDECLARED` by the rule; `To go with N` is not.

## 18.7 Names at a call

80. **What is a label (settled).** `X:` or `the X:` at the very beginning of a value, X no reserved word. `price - 3` is a value. `sum: 3` is `SYNTAX`, for no value can have that name.
81. **When it must stand (settled).** By the kinds in the To, not by the types handed over. Numbers are one group. With two in a group each of the two is named, not only one.
82. **A name that need not stand (settled).** It may, and then it must be right.
83. **The right name in the wrong place (settled).** `VALUE-NAME`: values keep their order, a name does not move them.
84. **No trace (settled).** Not counted, no atom position, no level.

## 18.8 A rule with one value

85. **The name's kind and `the` (settled).** As 18.6. `Define r of the text as …` has a whole number named `text`: `as` is reserved.
86. **What E is (settled).** A unary: `the double of 3 plus 4` is 10, `the double of -3` is allowed, `the f of the g of 3` is f of (g of 3).
87. **A conversion behind it (settled, a trap).** It belongs to E: `the half of 3 as a fixed` hands over 3.0. To convert the result write parentheses.
88. **`of` in the N of `item N of X` (settled).** Not taken by a name there, at any depth outside parentheses: `item the larger of i and j of xs`. The statements `Set item N of X`
    and `Increase item N of X` have the same N; the sentence names only the phrase, but `Set item n of xs to 2` is accepted today, and "no text that is
    accepted today changes its meaning". `the sum of the items of L` in such an N is still the form: its `of` belongs to no name.
89. **A use without `of` in such an N (settled).** `item place of k` with a rule `place` that takes a value: the rule is used without one, `VALUE-COUNT`, checked before `k`.
90. **Nesting (settled).** The name is one atom position and E is read inside it. 23 uses around a name pass, 24 do not. A use without `of` counts 1 as today.
91. **Order at a Define (settled).** References; name; kind against the Defines before it (`TYPE`); the value's name (`REDECLARED`); E; that it is no list; its type against the
    Defines before it; the proviso.
92. **Order at a use (settled, against the order of a statement's parts).** That X is a rule, `RULE-BEFORE-DEFINITION`, `VALUE-COUNT`, and only then E. §13's post-order would have E first.
93. **X is a variable (settled).** `n of 3` with a variable n is `UNDECLARED`, as §11 item 48 has it for the other way round. So for a loop's X, a value's name, a procedure's name.
94. **Its own name (settled).** `Define f of f` is `REDECLARED`: rules are collected first. A use of f in its own Define is `RULE-BEFORE-DEFINITION`, as today.
95. **Numbers (settled).** Each Define's name takes a number where the Define stands; later variables move by one. It shows in the events of these.
96. **Counts (settled, and against §11 G4's exception).** "A use works out its value first", then "as in §6", whose first step is the count. So E's operations, a promotion, then the use's 1.
    It shows where E refuses: the use is not counted.
97. **Once (settled).** With three Defines the value is worked out once; each proviso and each value reads its own name.
98. **What the rule reads (settled).** Variables visible at the Define, as they are at the use. Two uses in one statement read the same; two in two statements may not.
99. **The name in a Define is seen in that Define only (settled).** A later Let may have it; an earlier one makes the Define `REDECLARED`.

## 18.9 Where two of them meet

100. **A label and a loop's item of the same name (settled).** `price: price`: the label is compared, the value is looked up in the caller's scope.
101. **`to N decimals` behind a rule's use (settled).** It takes the use (and the whole sum around it), not E: unlike a conversion (point 87).
102. **Cases in a value (settled).** `quantity: 1 if vip, otherwise 2` is `SYNTAX`.

## What the twin keeps from before, and what I therefore do not ask a case about

- §14 item 6 (a position is counted before what stands there is seen): the twin counts when it sees the atom. A text whose 25th position is empty
  (`the f of` twenty-four times and nothing) would show it. It is no form of §18, the twin stays, no case here asks it.
- §14 item 7 for parentheses anywhere but around the whole of E in the decimals form. No case here has parentheses near the 64th level.
- §14 item 9, the count of `copies`.
- §13's narrowed `PREMISE-TARGET`: a Let, a Set, an Increase, a Decrease or a Define named as a premise. The twin still refuses it; only the call with values is new.
- §16: the four words are no reserved words for the twin.

## After the code (added when the cases, the program and the plants stood; nothing above was changed)

103. **`the value is worked out, a promotion included` (settled).** A promotion is no part of the value's own 1: §7 counts "every conversion, including
    each implicit promotion". So a whole number handed to a fixed value costs 1 for the value and 1 for the promotion.
104. **"An operand, a list's item and a loop's bound take the form in parentheses only" (settled, but it helps nobody).** Of 11 such places tried in
    parentheses, ten are `TYPE`, since the form is a text: a term, a factor, a minus, `the sum of`, `the absolute value of`, a conversion, a list's item,
    the V of `copies of`, a loop's bound, the N of an item. The one that compiles is the value behind a rule's `of`, for a rule that takes a text:
    `the shout of (3 to 2 decimals)`. (`scratch/where_parens.py`)
105. **`a list of N copies of V to 2 decimals` (settled by the grammar).** V is a unary, the form takes a sum, so it takes the list: `TYPE`.
106. **A statement S that names an unknown procedure (settled, §13).** `UNKNOWN-PROCEDURE` is phase 3 and looks at every statement of a clause, S too. So it
    stands before an `UNDECLARED` in the loop's bounds. A program that walks over the arms of an If must learn to walk over S. No case
    asked it at first; two do now.
107. **18.6 item 8 holds on what was tried.** The twin of before and the twin of now on 20,000 texts written with a `with` in a procedure's name, on
    80,000 mangled texts and on the 606 texts of the case folders and of `inputs/`: where the old one ran a text with such a name, the new one
    refuses it when compiling, or prints the same with a longer record (one event more for each call), or stops at a rule that refuses.
    Nothing else was met. A cost certificate is no third case: it writes the cost down and refuses nothing. Without such a name no accepted
    text changed its output, its count, its events or its receipt. (`scratch/old_new.py`)
108. **Four levels for one letter.** The section's block says "`E` an expression". Where the text writes E it means four things: an expression (18.4,
    a Define), a sum (the bounds, `E to N decimals`), a `cat` (18.7), a unary (`X of E`). The grammar decides each time; the prose misleads.

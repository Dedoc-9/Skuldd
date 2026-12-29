# LAW-FORMAT-0: `orlog-law 0`, draft 11 (2026-12-29): the forms of SPEC §18

**Status.** Draft 11 of RUST-CORE-0's phase 0. It is not a ruling and not yet the core's specification.

**What draft 11 is.** Draft 10 (`LAW-FORMAT-0-DRAFT-10.md`, sha256
`0ecfd98f9f4b207d61d0d025a336f9319a7b1ed8e4539a5eacb8c2b6173a397d`) together with this page. Draft 10's text is not
repeated. Where the two differ, or draft 10 names fewer forms, this page holds. The section numbers here are draft 10's.
- **Why there is one.** SPEC §18 gives laws forms that draft 10 does not know. A law without them has the bytes it had
  before, and all that draft 10 says of such a law stays as it is.
- **The checker is not changed.** `format_check.py`, its runner and its records read draft 9 by name, and no change of
  the checker is authorized. It refuses a law with one of these forms with W2.
- No reader has read draft 11 afresh. It was written by the assistant after the front end, from `src/orlog/sema.py`'s
  writer and SPEC §18, and nothing holds it to the code yet but the worked law at its end.
- Draft 10's first line of remarks stays: the end of W12, on premises, does not say what SPEC §13 (DH-6) allows.

## Section 4: the forms

**Statements.** The first three stand in the place of draft 10's `for`, `procedure` and `perform`, the last one in the
place of its `define`.

| form | SPEC construct | may stand inline |
|---|---|---|
| `(for ⟨V⟩ ⟨E⟩ ⟨E⟩)`, `(for ⟨V⟩ ⟨E⟩ ⟨E⟩ ⟨S⟩)` | For: with ⟨S⟩, one inline statement, that is the body; without it, this clause's children are | no |
| `(for-in ⟨V⟩ ⟨M⟩)`, `(for-in ⟨V⟩ ⟨M⟩ ⟨S⟩)` | For each X in L (§18.2): ⟨V⟩ the item's variable, ⟨M⟩ the list's; the body as with `for` | no |
| `(procedure ⟨str⟩ ⟨value⟩ …)` | To, with none, one or more values (§18.6) | no |
| `(perform ⟨C⟩ ⟨E⟩ …)` | Perform, with one ⟨E⟩ for each value of the procedure, in the same order | yes |
| `(define ⟨str⟩ ⟨E⟩ ⟨E or -⟩ (over …))`, `(define ⟨str⟩ ⟨value⟩ ⟨E⟩ ⟨E or -⟩ (over …))` | Define, without a value or with one (§18.8) | no |

⟨value⟩ is `(value ⟨V⟩ ⟨type⟩)`: the variable that takes the value, and its type, one of `int`, `fix`, `float`, `bool`
and `text`. A procedure's or a rule's value has no name in the law, as a counter has none.

**Expressions.**

| form | meaning | its type |
|---|---|---|
| `(rule ⟨str⟩ ⟨E⟩)` | a use of a rule that takes a value | the rule's type |
| `(sum-items ⟨type⟩ ⟨M⟩)` | the sum of the items of the list variable ⟨M⟩ (§18.3) | ⟨type⟩ |
| `(choose ⟨type⟩ (case ⟨E⟩ ⟨E⟩) … ⟨E⟩)` | a value by cases (§18.4): one case or more, each its condition and then its value; last the value of `otherwise` | ⟨type⟩ |
| `(decimals ⟨n⟩ ⟨E⟩)` | the number ⟨E⟩ with ⟨n⟩ decimals (§18.5) | text |
| `(quotient-decimals ⟨n⟩ ⟨E⟩ ⟨E⟩)` | the exact quotient of two whole numbers with ⟨n⟩ decimals (§18.5 item 7) | text |

`(decimals ⟨mode⟩)` is a statement and `(decimals ⟨n⟩ ⟨E⟩)` an expression; no place takes both. In a `case` the
condition stands before the value, as it is worked out, while the text names the value first.

## Section 5: what runs, and where

- **Termination.** `for-in` runs once for each item that its list held when the loop began, which is at most 2^24.
  `sum-items` adds at most as many. The arguments on performs and rule uses stay: a value handed over is an expression,
  and is checked where the perform or the use stands.
- **The walk.**
  - `for` and `for-in`: the body is ⟨S⟩ if there is one, which runs as this clause, else the sequence of its children.
  - `for-in`: count one operation and take the list as it is; for each item count one, store it in ⟨V⟩, write an event
    `'A'` for ⟨V⟩, run the body.
  - `perform` with values: count one operation; for each value in order count one, work it out, store it in the
    procedure's variable, write an event `'A'` for that variable, all as the clause the perform runs as; then the body.
- **`(rule ⟨str⟩ ⟨E⟩)`:** ⟨E⟩ is worked out once, before the use's own operation is counted. Each define of the rule
  reads it through its own ⟨V⟩. It leaves no event.
- **`sum-items`:** count one; begin with 0 (0.0 for a Float), and for each item count one and add it by ⟨type⟩'s own
  addition. **`choose`:** for each case count one and work out its condition; at the first that is true work out its
  value and stop; with none true, work out the last ⟨E⟩.
- **`decimals`:** work ⟨E⟩ out, count one, write the text. **`quotient-decimals`:** work out both, count one for the
  division, refuse DIVISION-BY-ZERO, count one for the text.
- **The budget's check** is also made before ⟨S⟩, at each turn, as before an inline arm.

## Section 5a: the functions

| form, by operand type | function (RUNTIME-SPEC §2 and §2b) | refusals |
|---|---|---|
| `sum-items` | `i_add`, `x_add`, `f_add` | OVERFLOW, at the item where it happens |
| `decimals` of int, fix, float | `i_places`, `x_places`, `f_places` | NOT-FINITE, for `f_places` |
| `quotient-decimals` | `q_places` | DIVISION-BY-ZERO comes before it |

## Section 6: the derivations

- **8, a variable's type.** The variable of a `for-in`: the element type of ⟨M⟩, read as the walk meets the loop; it is
  underived when ⟨M⟩'s type is underived or is no list. A ⟨value⟩'s variable: the ⟨type⟩ written there.
- **9.** A `for-in`'s variable and a ⟨value⟩'s are never changed (W8), so they are no `change`'s slot.
- **16, 18, the variables.** ⟨value⟩ and `for-in` declare variables as `let` and `for` do. *Top* is also true for the
  variable of a ⟨value⟩, since the caller stores it.
- **17, a rule's type,** is as before; a define's own ⟨value⟩ has the type that is written, so a first define whose
  value reads only that is never self-using.

## Section 7: the order of ids

The walk meets the declarations in this order:
- in a `procedure`: its values in written order, then its body;
- in a `define`: its value's variable, then what its value and its proviso hold;
- in a `for-in`: its variable, then the body; in a `for`, as before, its bounds, its variable, the body. Where the body
  is an ⟨S⟩, that is met there.

In a `choose` a case's condition stands before its value. No declaration can stand in either.

## Section 8: well-formedness

| | what is added |
|---|---|
| W2 | a `choose` stands only as the value of a `let` or of a `set` without an index, and never under a `promote`; anywhere else the form does not parse |
| W5 | a `for` or a `for-in` has children exactly when it has no ⟨S⟩ |
| W7 | ⟨S⟩ is a form that section 4 marks inline |
| W8 | ⟨M⟩, in `for-in` and `sum-items`, is a use of a variable. The variables of `for-in` and of a ⟨value⟩ are never set, changed, appended to or removed from. **Scope:** the variable of a `for` or a `for-in`: that loop's ⟨S⟩ and the clauses below it. A procedure's: the clauses below it. A define's: that define's own value and proviso, and nowhere else. A `let` that is an ⟨S⟩: nowhere, as in an arm |
| W9 | `for-in`: ⟨M⟩ is a list. `sum-items`: ⟨M⟩ is a list, ⟨type⟩ is its element's type and numeric. `choose`: each condition is bool; each value and the last ⟨E⟩ has ⟨type⟩, and either none of them is a `promote` or each one is. `decimals`: ⟨E⟩ is numeric. `quotient-decimals`: both are int; and a `decimals` never holds `(/ int …)` as its ⟨E⟩, since the front end writes `quotient-decimals` there. A `perform`'s ⟨E⟩, and a `rule`'s, has after promotion the type of the value it is for |
| W9, where a `promote` may stand | 4. as a `perform`'s ⟨E⟩ or a `rule`'s, when the type of the value it is for is fix or float and is the promote's target. 5. As each value of a `choose` that a `set` holds, the last ⟨E⟩ with them, when the variable's type is fix or float and is the promote's target |
| W10 | either every define of a name has a ⟨value⟩, all of one type, or none has one; a use has an ⟨E⟩ exactly when they have (VALUE-COUNT) |
| W11 | a `perform` has as many ⟨E⟩ as its procedure has values (VALUE-COUNT) |
| W12 | as before; where SPEC §13 (DH-6) lets a premise name a clause that defines a variable, a `perform` with values counts among them; a `perform` without values, a `for` and a `for-in` do not |
| W13 | the ⟨n⟩ of `decimals` and of `quotient-decimals` is in 1…9 |
| W14(b) | `for-in` counts as `for` does |

VALUE-NAME (SPEC §18.7) has no check here: a name at a call leaves no trace in the law, so a reader cannot ask for it.

**W14(c), the 91.** It stays, and stays REASONED and not proven. The argument of section 8, taken once more over the new
forms by the assistant, and read again by nobody:
1. The tree's 64 nodes hold for them too: `choose`, `decimals`, `sum-items` and the values of a perform and of a rule
   are nodes of the parsed tree or children of one.
2. A law-only wrapper is new, the `case`. A `choose` stands under a `let` or a `set`, so on such a path stand the
   clause, the arm if there is one, and the case: three, as on the path of an Unless's condition.
3. A `promote` is new under a perform and under a rule's use. Under a perform it is the topmost of its path. The value
   of a rule's use is an atom position inside the use's own (SPEC §18.8), and the innermost atom of a text nested 24
   deep is a literal or a name; so at most 23 uses stand over one another, with those of the conversions counted among
   them.
4. A `promote` is new in a `choose` too, as the topmost of a value's path. It stands in each value and never over the
   `choose`. A review met a line of 92 while it stood over it: a condition, whose own path can hold 24 promotes, then
   had one more above it. The bound was not moved for that; the form was, before it was ever in the repository.

The deepest line met is 91, in a Set of a Fix by cases inside an If's arm, on the path of a condition
(`depth_probe_18.py`, MEASURED: `evidence/rust-core-depth-11.txt`). So the new forms reach the bound, as the older ones do.

## Section 9

The round trip holds the new parts too: the written ⟨type⟩ of a ⟨value⟩ and of a `sum-items`, and the order of the
values.

## A worked law

The text:
```
§1 To bill the item with the text name, quantity and price, do the following.
§1.1 Say name followed by ": " followed by quantity followed by " at " followed by price.
§2 Define the money of the amount as the quotient of amount by 100 followed by ".", provided that amount is at least 0.
§3 Let xs be the list 1, 2 and 3.
§4 For each x in xs, increase item 1 of xs by x.
§5 For each x in xs, do the following.
§5.1 Bill the item with the money of x, quantity: x and price: the sum of the items of xs.
§6 For each i from 1 to 2, say i to 2 decimals.
§7 Let w be "few" if the length of xs is less than 3, "some" if item 1 of xs is 2, otherwise "many".
§8 Say 2 divided by 3 to 2 decimals.
```

The law, written by `src/orlog/sema.py` (sha256 of the bytes below, that is the law seal:
`3e2ad1c44adb30480c226049a3e08912821e78fcfbb92adefd0f0d99aea3994c`):
```
orlog-law 0
(decimals fixed)
(clause 1 0 (procedure "bill the item" (value 0 text) (value 1 int) (value 2 int)))
(clause 2 1 (say (cat (var 0) (str ": ") (var 1) (str " at ") (var 2))))
(clause 3 0 (define "money" (value 3 int) (cat (quot int (var 3) (lit int 100)) (str ".")) (>= bool (var 3) (lit int 0)) (over )))
(clause 4 0 (let 4 "xs" (list list-int (lit int 1) (lit int 2) (lit int 3))))
(clause 5 0 (for-in 5 4 (change + 4 (lit int 1) (var 5))))
(clause 6 0 (for-in 6 4))
(clause 7 6 (perform 1 (rule "money" (var 6)) (var 6) (sum-items int 4)))
(clause 8 0 (for 7 (lit int 1) (lit int 2) (say (decimals 2 (var 7)))))
(clause 9 0 (let 8 "w" (choose text (case (< bool (length 4) (lit int 3)) (str "few")) (case (== bool (item 4 (lit int 1)) (lit int 2)) (str "some")) (str "many"))))
(clause 10 0 (say (quotient-decimals 2 (lit int 2) (lit int 3))))
```

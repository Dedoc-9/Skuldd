# LAW-FORMAT-0: `orlog-law 0`, draft 12 (2026-12-29): the forms of SPEC §19

**Status.** Draft 12 of RUST-CORE-0's phase 0. It is not a ruling and not yet the core's specification.

**What draft 12 is.** Draft 11 (`LAW-FORMAT-0-DRAFT-11.md`, sha256
`67b63ec2ba0663fe491e3e58f6c5d2f21d400f043b2ab8dd4fea0ee9e541a8c5`), and with it draft 10, together with this page.
Their text is not repeated. Where they differ from this page, or name fewer forms, this page holds. The section numbers
here are draft 10's.
- **Why there is one.** SPEC §19 gives laws one form that draft 11 does not know, `for-rows`, and lets three of its
  forms take a text where they took a list. A law without them has the bytes it had before.
- **The checker is not changed.** `format_check.py`, its runner and its records read draft 9 by name, and no change of
  the checker is authorized. It refuses a law with `for-rows` with W2, and one that reads a text by its characters with
  W9.
- No reader has read draft 12 afresh. It was written by the assistant after the front end, from `src/orlog/sema.py`'s
  writer and SPEC §19, and nothing holds it to the code yet but the worked law at its end.

## Section 4: the forms

| form | SPEC construct | may stand inline |
|---|---|---|
| `(for-rows (⟨name⟩ …) (⟨row⟩ …))`, `(for-rows (⟨name⟩ …) (⟨row⟩ …) ⟨S⟩)` | For each … of the rows (§19.1); the body as with `for` | no |

- ⟨name⟩ is `(⟨V⟩ ⟨type⟩)`: the variable that a loop's name is, and its type, one of `int`, `fix`, `float`, `bool` and
  `text`. At least one stands there.
- ⟨row⟩ is `(row ⟨written⟩ …)`, with one ⟨written⟩ for each ⟨name⟩, in the same order. At least one row stands there.
- ⟨written⟩ is `(lit ⟨type⟩ ⟨value⟩)`, `(str …)`, or `(neg ⟨type⟩ (lit ⟨type⟩ ⟨value⟩))` of a number.
- `row` stands nowhere else. What a row names before its values (`price: 95`) leaves no trace.

`(length ⟨M⟩)`, `(item ⟨M⟩ ⟨E⟩)` and `(for-in ⟨V⟩ ⟨M⟩ …)` keep their form; ⟨M⟩ may be a text variable (§19.2). Then an
`item`'s type, and that of a `for-in`'s variable, is `text`.

## Section 5: what runs, and where

- **Termination.** `for-rows` runs its body once for each row that is written; `for-in` over a text once for each of its
  characters, at most 2^24.
- **The walk.** `for-rows`: count one operation; for each row in order, and in it for each ⟨written⟩ in order, count
  one, work it out (a `neg` counts one more), store it in the variable of its ⟨name⟩, write an event `'A'` for that
  variable; then run the body. `for-in` over a text: as over a list, its characters being the items.
- **`length` of a text:** count one; the number of its characters. **`item` of a text:** as of a list, with
  INDEX-OUT-OF-RANGE. A character is one Unicode scalar value (RUNTIME-SPEC §4c: `t_count`, `t_char`, `t_next`).
- **The budget's check** is also made before the ⟨S⟩ of a `for-rows`, at each turn.

## Section 6: the derivations

- **8, a variable's type.** A variable of a `for-rows`: the ⟨type⟩ written there. The variable of a `for-in` over a
  text: text.
- **9.** The variables of a `for-rows` are never changed (W8).
- **16, 18, the variables.** `for-rows` declares its variables as `for` does.

## Section 7: the order of ids

In a `for-rows`: its variables in written order, then the body.

## Section 8: well-formedness

| | what is added |
|---|---|
| W5 | a `for-rows` has children exactly when it has no ⟨S⟩ |
| W7 | ⟨S⟩ is a form that draft 11 marks inline |
| W8 | the variables of a `for-rows` are never set, changed, appended to or removed from; their scope is that loop's ⟨S⟩ and the clauses below it |
| W9 | each ⟨written⟩ has the ⟨type⟩ of its ⟨name⟩, and none is a `promote`. ⟨M⟩ is a list or a text in `length`, `item` and `for-in`; a list in `item`'s other uses, in `append`, `remove` and `sum-items` |
| W11 | each ⟨row⟩ has as many ⟨written⟩ as there are ⟨name⟩ (VALUE-COUNT) |
| W12 | a `for-rows` counts among the clauses that a premise may name, with ⟨S⟩ or without; a `for` and a `for-in` still do not |
| W14(b) | `for-rows` counts as `for` does |
| W14 | a `for-rows` has at most 2^24 rows (LITERAL-RANGE) |

VALUE-NAME has no check here, as with a call (draft 11).

**W14(c), the 91.** It stays, and stays REASONED and not proven. A ⟨written⟩ lies at most six deep: the clause, the
`for-rows`, its list of rows, the `row`, a `neg`, the `lit`. On the path to ⟨S⟩ a `for-rows` is one level, as a `for`
is. A text's `length` and `item` nest as a list's do. So no path is longer than one that the older forms already make.

## Section 9

The round trip holds the new parts too: the written ⟨type⟩ of each ⟨name⟩, the order of the names, of the rows and of
the values in a row.

## A worked law

The text:
```
§1 Let word be "né€".
§2 For each name, count, price and open of the rows ("Tea", count: 2, price: -240, true) and ("Rye", count: 1, price: 95, false), do the following.
§2.1 Say name followed by count times price followed by open.
§3 For each c in word, say c.
§4 For each n of the rows (1.5) and (-0.25), say n.
§5 Say item 2 of word followed by the length of word.
```

The law, written by `src/orlog/sema.py` (sha256 of the bytes below, that is the law seal:
`fa27c55fb6c138739da1a29939fcc98108de80a721fd649a01415ae53a82792c`):
```
orlog-law 0
(decimals fixed)
(clause 1 0 (let 0 "word" (str "n\u{e9}\u{20ac}")))
(clause 2 0 (for-rows ((1 text) (2 int) (3 int) (4 bool)) ((row (str "Tea") (lit int 2) (neg int (lit int 240)) (lit bool 1)) (row (str "Rye") (lit int 1) (lit int 95) (lit bool 0)))))
(clause 3 2 (say (cat (var 1) (* int (var 2) (var 3)) (var 4))))
(clause 4 0 (for-in 5 0 (say (var 5))))
(clause 5 0 (for-rows ((6 fix)) ((row (lit fix 6442450944)) (row (neg fix (lit fix 1073741824)))) (say (var 6))))
(clause 6 0 (say (cat (item 0 (lit int 2)) (length 0))))
```

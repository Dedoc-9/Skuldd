# ØRLǪG OL-0 — normative specification

Status: DECLARED, 2026-10-25. Off the gate; no Verðandi authority. Where this text and the implementation disagree,
the disagreement is a finding: neither is presumed right. Numeric meaning is defined by
[`src/orlog/numeric_ref.py`](src/orlog/numeric_ref.py) (exact rationals) and by [RUNTIME-SPEC.md](RUNTIME-SPEC.md) §2–§7;
this document defines everything else.

**Read the amendments with the body.** §11 (v0.1), §12 (v0.2), §13 (v0.3), §14 (v0.4), §16 (v0.5), §17 (v0.6), §18
(v0.7) and §19 (v0.8) amend §1–§10.
Where they differ, the amendment governs, and the later amendment governs the earlier. (§15 is held for version 1,
the open run, drafted in `research/run-1/`.)

A program is a sequence of lines of canonical text (UTF-8, LF). A run produces output bytes and a receipt. Two runs of
one law agree only if both are byte-identical.

## 1. Lines

Blank lines are ignored. Every other line is exactly one of:

- `Title: <free text>` — at most one, and before any clause. A final period is dropped from the title. It is not part
  of the law.
- `Note: <free text>` — a comment. It may appear anywhere and is not part of the law.
- `Sealed: <four proquints>.` — at most one, and the last non-blank line. It must equal the law's seal words (§9);
  otherwise the program is refused with `SEAL-MISMATCH`.
- A clause line: a label, one space, then a statement that ends with a period. An optional check suffix may follow:
  one space, then `[` + three lowercase letters + `]`.
  - Labels are `§N`, `§N.M`, … (U+00A7 followed by dot-separated decimal integers), or the same digits followed by a
    period (`3.1.`).
  - If the suffix is present, it must equal the line's check syllable (§9), computed over the line from the label up
    to and including the period. Otherwise the line is refused with `LINE-CHECK`.

Any other line is refused with `LINE-FORM`.

**Outline numbering.** The first label is `1`. Each later label must be one of:
- the next sibling of the previous label (its last part plus one);
- its first child (append `.1`);
- the next sibling of one of its ancestors.

Anything else is refused with `NUMBERING`. The label tree is the block structure: the children of a clause are the
clauses whose labels extend it by one part. Clause ids are 1, 2, … in document order.

## 2. Tokens (inside a statement, after its final period is removed)

| token | form |
|---|---|
| spaces | one or more U+0020, skipped |
| ref | `§` digits (`.` digits)* , e.g. `§3.1` (a clause reference) |
| num | `[0-9]+(\.[0-9]+)?` |
| str | `"` … `"`, where `""` inside stands for one `"`; no line break |
| word | `[A-Za-z][A-Za-z0-9_]*` |
| op | `<=` `>=` `!=` `-` `+` `*` `/` `(` `)` `,` `;` `:` `<` `>` `=` `'` |

A text has no escapes but `""`: `\n` in one is a backslash and an n, and is recorded as a NO-ESCAPE note, as `\t` is. That
is a compile note; it is not in the law.

**Case.** Keywords match case-insensitively; identifiers are case-sensitive.

**Reserved words.** These cannot be identifiers:

```
let be set to say if then otherwise unless while at most least times do the following for each from perform it must
hold that we claim by given define as provided notwithstanding append remove last item of length list copies is not
and or plus minus divided quotient remainder modulo equals equal less greater than even odd zero positive negative
true false sum product larger smaller absolute value square root integer part float fixed rounded followed this law
seal computation theorem owner certificate agreement decimals are floats negation increase decrease
binary exponent scaled power
```

Not reserved: `a`, `an`, `under`, `case`.

## 3. Statements (one per clause; the first word decides)

`E` is an expression, `C` an expression of type Bool, `X` an identifier, and `§k` a ref.

| form | notes |
|---|---|
| `Let X be E` | declares X with E's type; a value by cases: §18.4 |
| `Set X to E` · `Set item E of X to E` | X declared; types per §5; for X alone, a value by cases: §18.4 |
| `Increase X by E` · `Decrease X by E` (also `item E of X`) | numeric |
| `Say E` | output one line |
| `If C, [then] S[; otherwise[,] S]` | S is an inline statement (below) |
| `If C, [then] do the following` | block = children |
| `Unless C, S` · `Unless C, do the following` | as If with `not C` |
| `Otherwise, S` · `Otherwise, do the following` | attaches to the immediately preceding sibling If/Unless chain without an otherwise yet, else `ORPHAN-OTHERWISE` |
| `Otherwise, if C, [then] S` · `… do the following` | an else-if arm, same attachment rule |
| `While C, at most N times, do the following` | N an integer literal, 1 ≤ N ≤ 2^62 |
| `For each X from E to E, do the following` | Int bounds, inclusive, counted upward; the bounds are `sum`-level expressions (§4). With the first above the last there is no turn; where both are written numbers, that is recorded as a NO-TURN note, a compile note that is not in the law. With one statement in place of the block: §18.1; over the items of a list, `For each X in L`: §18.2, or the characters of a text: §19.2; over rows of written data, `For each X and Y of the rows (1, "a") and (2, "b")`: §19.1 |
| `To <words>, do the following` | a procedure, top level only; its name is its words, lowercased and space-joined; a name may not begin with a statement word, and ends before `with`, behind which the names of its values stand: §18.6 |
| `Perform <name>` or the name alone as a statement | calls the procedure; with values: §18.6, §18.7 |
| `It must hold that C` | a guard |
| `We claim that C[, by O][, given §a[, §b…][ and §c]]` | a claim; O as below, default `computation`; its parts stand in this order, each at most once (§17) |
| `[Notwithstanding §a[, §b][ and §c], ]define X as E[, provided that C][, unless C]` | a rule (§6), top level only; with one value: §18.8 |
| `Append E to X` · `Remove the last item of X` | lists |
| `Decimals are fixed` · `Decimals are floats` | at most once, top level, before any decimal literal |

- **Inline statements** (S) are Let, Set, Increase, Decrease, Say, Append, Remove, Perform (or a bare procedure name),
  the must form and the claim form.
- **Oracles** (O):
  - `computation`;
  - `the theorem "<name>"`;
  - `the owner`;
  - `the certificate of §k[ under the theorem "<name>"]`;
  - `agreement of §a and §b`.
- **Blocks.** A clause whose statement says `do the following` (and a While, For or To clause) must have children,
  else `EMPTY-BLOCK`. Any other clause must have none, else `UNEXPECTED-CHILDREN`. Otherwise clauses that are
  absorbed into an If chain are not separate statements.

## 4. Expressions (lowest precedence first)

```
expr    := or
or      := and ("or" and)*
and     := not ("and" not)*
not     := "not" not | "it is not the case that" not | cmp
cmp     := cat [ ("<="|">="|"!="|"<"|">"|"=") cat | "equals" cat | is-tail ]
is-tail := "is" ["not"] ("even"|"odd"|"zero"|"positive"|"negative")
         | "is" ["not"] ("less than"|"greater than"|"at least"|"at most"|["equal to"]) cat
cat     := sum ("followed by" sum)*
sum     := term (("plus"|"+"|"minus"|"-") term)*
term    := unary (("times"|"*"|"divided by"|"/"|"modulo") unary)*
unary   := "-" unary | postfix
postfix := atom ("as an integer"|"as a fixed"|"as a float"|"rounded to an integer"|"rounded to a fixed"
                 |"rounded to a float"|"scaled by 2 to the power" power)*
power   := "-" power | atom
atom    := num | str | "true" | "false" | "(" expr ")" | "this law's seal" | "item" unary "of" X
         | "a list of" sum "copies of" unary | "the" phrase | ["the"] X
phrase  := "sum of" sum "and" sum | "product of" sum "and" sum | "quotient of" sum "by" sum
         | "remainder of" sum "by" sum | "larger of" sum "and" sum | "smaller of" sum "and" sum
         | "absolute value of" unary | "square root of" unary | "integer part of" unary | "negation of" unary
         | "binary exponent of" unary | "length of" X | "list" sum (("," sum)* ["and" sum])
```

- **More forms.** §18 adds the sum of a list (§18.3), `E to N decimals` as a part of a `cat` (§18.5) and a rule used
  with a value, `X of E` (§18.8). In `the length of X` and `item I of X`, X may be a text (§19.2).
- **Negated comparisons.** `is not less than` (and its kin) means `not (a < b)`, which differs from `a >= b` for a
  NaN.
- **Binary operators** are left-associative.
- **`the`.** It is a filler before an identifier only when the next word is not reserved.
- **List literals.** In a list literal, `,` and `and` continue the list only when the next token can begin an
  expression.
- **How far a phrase reaches.** The grammar above decides it, and only parentheses change it.
  - A phrase with one operand (`the absolute value of`, `the square root of`, `the integer part of`, `the negation of`,
    `the binary exponent of`) takes the one value after it, with the minuses in front of that value and with its
    conversions: `the absolute value of 2 minus 5` is -3.
  - A phrase with two operands (`the sum of`, `the product of`, `the quotient of`, `the remainder of`, `the larger of`,
    `the smaller of`) takes a whole sum as its last one, up to `followed by`, a comparison, `and`, `or` or the end of
    the expression: `the product of 3 and 27 plus 1` is 84.
  - A conversion (`as …`, `rounded to …`, and `scaled by 2 to the power …`) belongs to the value directly before it, and
    is done before a phrase or a minus that stands in front: `the square root of 2 as a float` is the root of 2.0, and
    `the sum of 1 and 2 as a float` adds 1 and 2.0.
  - `the length of X` is such a value itself, and so is what `scaled by 2 to the power k` gives, its power with its
    minus: a conversion behind one of them takes all of it. `the length of xs as a fixed` converts the length, and
    `6.0 scaled by 2 to the power -1 as an integer` is 3. Only where the power is a phrase other than `the length
    of X`, with a minus in front of it or without, does the conversion belong to the last value of that phrase: write
    the scaling in parentheses there.
- **Read back.** A phrase or a conversion beside an operator takes what this grammar gives it, where a reader may expect
  more or less: `the absolute value of 3 minus 10` is -7. Such a clause is recorded as a READ-AS note, with parentheses
  around what was taken together: `(the absolute value of 3) minus 10`. That is a compile note; it is not in the law.
  A conversion inside a minus, a negation or an absolute value is not noted for that alone, since the other order gives
  the same but for the sign of a zero and at the edge of a type: for the Int 0, `-x as a float` is -0.0. Nor is a
  conversion to Fix or Float behind an operand that is converted to the same: in `x as a float divided by y as a float`
  the other reading is TYPE (§11 item 43).

## 5. Types and static semantics

**Types.** Int (i64), Fix (Q31.32), Float (binary64), Bool, Text (UTF-8 bytes), and List of Int / Fix / Float / Bool.
The types come from these rules:

- **Literals.** An integer literal is Int (above 2^63−1 is `LITERAL-RANGE`). A decimal literal is Fix by default and
  Float after `Decimals are floats`.
  - Fix stores the nearest raw value, ties to even. Float stores the nearest binary64, ties to even.
  - A text literal of more than 2^24 bytes, and a list literal of more than 2^24 items, are `LITERAL-RANGE` (§17).
  - A decimal so small that 0.0 is stored, such as the Fix `0.0000000001`, is recorded as a STORED-AS-ZERO note.
  - An inexact literal is recorded as a LITERAL-ROUNDED note. That is a compile note; it is not in the law.
  - A comma never groups digits, and a hyphen between numbers subtracts: in a list, `1,000` is the two items 1 and 0, and
    `2026-12-24` is 1990. A number whose digits commas group in threes, with a fraction or without, and a date with its
    year first or last and two digits each for its month and its day (`24-12-2026`, not `1-2-2026`) are recorded as a
    NUMERAL-READ-APART note, a compile note too.
- **Promotion.** An Int is promoted (a counted operation, §7) wherever it meets Fix or Float:
  - as one operand of `+ - * / max min`, a comparison, `=` or `!=`;
  - as a value stored into a Fix or Float variable, list item or append;
  - as a list-literal item when the list's type is Fix or Float.
- **Operators.** Fix with Float is never mixed (`TYPE`). `quotient` and `remainder`/`modulo` take Int only. `even`
  and `odd` take Int only. `zero`, `positive`, `negative`, `neg`, `abs` and `sqrt` take any number. `integer part of`
  takes Fix or Float and yields Int. `the binary exponent of` takes Float and yields Int; `scaled by 2 to the power`
  takes a Float on its left and an Int on its right and yields Float; neither promotes (§16).
  - The root of an Int is an Int, rounded down (§8): the square root of 2 is 1, and that of 2.0 is not. Every root of
    an Int is recorded as a WHOLE-ROOT note, a compile note that is not in the law.
- **Equality.** `=`/`!=` also compare Bool with Bool and Text with Text.
- **Concatenation.** `followed by` takes anything and yields Text.
- **Conversions:**

  | | as | rounded to |
  |---|---|---|
  | to an integer | from Fix or Float | from Fix or Float |
  | to a fixed | from Int or Float | from Int or Float |
  | to a float | from Int or Fix | from Int or Fix |

**Scopes:**
- Each block (and each inline arm) opens a scope. A For opens a scope holding its counter, which is read-only
  (`LOOP-VARIABLE`).
- Declaring a name that is visible in any enclosing scope, or that names a rule or a procedure, is `REDECLARED`.
  Shadowing is refused.
- A procedure body sees the top-level variables declared textually before the procedure, plus its own locals.
- A procedure may perform only procedures whose definitions it follows (no recursion, direct or mutual):
  `PERFORM-BEFORE-DEFINITION` or `UNKNOWN-PROCEDURE`.

**Rules:**
- A rule name may be used only textually after all of its Define clauses (inside a procedure: before the procedure's
  definition), else `RULE-BEFORE-DEFINITION`.
- All Define clauses of a name have one type, which is not a list.

**Ids.** Variables are numbered 0, 1, … in textual order of declaration (Let, For counter), including inside
procedure bodies. Claims are numbered 0, 1, … and musts 0, 1, … the same way.

**Other compile refusals:**
- `UNDECLARED`;
- `TYPE`;
- `FUEL` (a While bound outside 1…2^62);
- `PRIORITY-CYCLE` (the notwithstanding relation of one rule name has a cycle);
- `NOTWITHSTANDING-TARGET` (a ref that is not a Define of the same name);
- `CERTIFICATE-TARGET` (a certificate ref that is not an earlier, executed, non-procedure, non-define,
  non-claim clause, or that holds the claim: §17);
- `AGREEMENT-TARGET`;
- `PREMISE-TARGET` (a premise that is not a claim clause; narrowed in §13 by DH-6: nor a definition);
- `UNKNOWN-CLAUSE`;
- `DECIMALS-PLACE`;
- `DEFINE-PLACE`;
- `PROCEDURE-PLACE`.

## 6. Rules (defeasible definitions)

A use of rule name R evaluates as follows, left to right, in clause order:
1. Count one operation.
2. For each Define of R, evaluate its proviso if it has one. The Define is *applicable* if it has no proviso or its
   proviso is true. Every proviso is evaluated; there is no short-circuit across Defines.
3. Remove every applicable Define that another applicable Define overrides. *Overrides* is the transitive closure of
   `notwithstanding`.
4. If none remain, refuse `RULE-UNDEFINED`.
5. Evaluate the values of the remaining Defines, in clause order, all of them before any comparison.
6. If any later value is not equal to the first (`==` on its type, so Float NaN ≠ NaN), refuse `RULE-CONFLICT`.
   Otherwise the result is the first value. The Floats 0.0 and -0.0 are equal, so two Defines that differ only in the
   sign of a zero do not conflict, and the first one's sign is taken. That is the only case in which the order of the
   Defines shows in the value.

A refusal inside a rule names the clause of the statement that used the rule.

## 7. Dynamic semantics

**State.** A run holds:
- `ops` (u64, starting at 0);
- the variables (by id);
- the event chain head;
- the event count;
- the output bytes;
- the claim accumulators (one per claim id: evaluations, trues, cost, ref clause, ref cost);
- one cost counter per clause named by a certificate.

**Evaluation.** Expressions are pure and evaluate left to right, depth first. Every refusal names the clause whose
statement is executing (§6 for rules).

**Operation counting.** Add 1 to `ops` immediately before each of the following:
- every arithmetic operator, quotient, remainder, negation, absolute value, square root, larger, smaller,
  integer part, binary exponent, scaling (§16);
- every conversion, including each implicit promotion;
- every comparison and predicate (`even`, `zero`, …);
- every `not`;
- every `and`/`or`, counted after its left operand, whether or not the right operand is evaluated;
- every `item … of` (after its index);
- every `length of`;
- every list construction (after its operands);
- every rule use (§6).

A concatenation of k parts adds k−1 after all its parts are evaluated. Literals, variable reads and
`this law's seal` count 0.

**Statements:**

| statement | order |
|---|---|
| Let, Set X | +1; evaluate; store (lists are copied: values, not references); event A |
| Set item | +1; index; value; bounds check (`INDEX-OUT-OF-RANGE` unless 1 ≤ k ≤ length); store; event E |
| Increase/Decrease X | +1; evaluate E; +1; add or subtract with the variable's checked rule; store; event A |
| Increase item | +1; index; +1; read the item (bounds); evaluate E; +1; add/subtract; store; event E |
| Say | +1; evaluate; the line is the value (Text as is, else printed per RUNTIME-SPEC §3); `TEXT-TOO-LONG` if it exceeds 2^24 bytes; the line plus LF is appended to the output (`OUTPUT-TOO-LONG` beyond 2^30 bytes total); event S |
| If chain | for each arm in order: +1; evaluate its condition; on true run its body and stop; if no arm ran, run the otherwise body (no count for the otherwise itself) |
| While | n = 0; repeat: +1; evaluate C; stop if false; if n = N refuse `FUEL-EXHAUSTED`; n += 1; run the body |
| For | +1; evaluate lo, then hi; k = lo; while k ≤ hi: +1; store k in the counter (event A); run the body; stop if k = hi; k += 1 |
| Perform | +1; run the body |
| must | +1; evaluate; event M; refuse `MUST-FAILED` if false |
| claim | +1; s = ops; evaluate C; cost = ops − s; event C; accumulate (evaluations+1, trues+result, cost+=cost, ref clause and ref cost = the certificate clause's id and its cost counter now, or 0 and 0); refuse `CLAIM-REFUTED` if false |
| Append | +1; evaluate; `LIST-TOO-LONG` beyond 2^24; push; event P |
| Remove the last item | +1; `EMPTY-LIST` if empty; pop; event Q (with the new length) |
| Define, To, Decimals | nothing at run time |

**Cost counters.** For a clause named by a certificate, `start = ops` before the statement (before its own +1);
afterwards its counter grows by `ops − start`.

**Text.** The text of `this law's seal` is the seal words (§9). Concatenation evaluates every part, then appends them
in order, refusing `TEXT-TOO-LONG` at the append that would exceed 2^24 bytes. Numbers print per RUNTIME-SPEC §3; Bool
prints `true`/`false`; a List prints `[a, b, c]`.

**Events and the receipt.** RUNTIME-SPEC §5 and §7, with the law-seal as given.
- A **refusal** emits event R (the code), then stops. The receipt says `status REFUSED <CODE> <clause id>`.
- **Completion** says `status COMPLETED`.
- **Event payload variable numbers** are the variable ids of §5.
- **Event payloads for list assignments** encode the whole list.

## 8. Numbers

RUNTIME-SPEC §2 and numeric_ref.py, with the order of refusal tests stated there. Integer `divided by` is exact
division, refused with `INEXACT-DIVISION` when it is not exact. `quotient` and `remainder`/`modulo` are Euclidean:
a = b·q + r with 0 ≤ r < |b|.

`as an integer`:
- **from Fix:** `INEXACT-CONVERSION` unless the fraction bits are zero, then truncation;
- **from Float:** `NOT-FINITE` for NaN or ±∞; `INEXACT-CONVERSION` if not integral; `OVERFLOW` outside i64.

`rounded to an integer` is half-even. `integer part of` truncates toward zero.

The square root of an Int is ⌊√n⌋; of a Fix it is isqrt(raw · 2^32); of a Float it is IEEE's (NaN for a negative).

`the binary exponent of X` is IEEE 754-2019's logB with an integer result, and `X scaled by 2 to the power N` is its
scaleB; §16 gives their exact meaning, refusals included.

## 9. Identity

- **text-seal:** sha256 of the canonical text. Its free text is composed (NFC, §12) by the Unicode version of the Python
  that runs the door: 16.0 where this repository's seals were made. By Unicode's own stability rule a later version
  composes a character that an earlier one knew as before, so only a text with a character that one of two versions does
  not know can have two text-seals. The law holds no composed text.
- **law-seal:** sha256 of the law's bytes, which `src/orlog/sema.py` (`law_bytes`) defines.
  - The law is `orlog-law 0`, the decimals mode, then one line per clause in id order, with resolved typed literal
    values, variable ids and clause ids.
  - The names of variables, rules and procedures are in it, but for the name of a For's counter or item (§18.2), the
    names of a loop over rows (§19.1) and the name of a value that a procedure or a rule takes (§18.6, §18.8): two loops
    that differ in nothing else have one law-seal. A claim's premises and the clauses of an agreement stand in it by their labels in
    whole numbers, a certificate's clause by its clause id.
  - Titles, notes, labels' spelling, check suffixes and the seal line are not in the law.
- **Seal words:** the first 64 bits of the law-seal as four proquints (consonants `bdfghjklmnprstvz`, vowels `aiou`,
  pattern CVCVC per 16 bits, big-endian, joined by `-`).
- **Check syllable:** fold the line's UTF-8 bytes with acc ← 2·acc ⊕ byte in GF(2^8) (polynomial 0x11B), starting
  from 0. Render acc as consonant[acc >> 4] + vowel[(acc >> 2) & 3] + `nrsl`[acc & 3].

## 11. Amendments v0.1 (2026-10-25), settling the clean-room twin's 62 notes

The clean-room twin (`twin/NOTES.md`), written from this specification and RUNTIME-SPEC.md with the reference's
`numeric_ref.py` and `seal.py` imported (so its agreement on numbers and seals is shared code: prosecutor F8), named 62
places where a literal reader could go two ways. Each is settled below. The number is the twin's. "Code changed" marks where the implementation was
changed to meet the reading, rather than the reading chosen to meet the implementation.

**General**
- **G1.** Runs agree when their output bytes and their receipts, minus the `backend` line, are byte-identical. Runs
  of different texts of one law also differ in `text-seal`.
- **G2.** A compile refusal writes no receipt. The arbiter's witness records its code, line and message; the
  command line exits 1.
- **G3.** Compile refusals are reported phase by phase. The first refusal in the first phase that has one is
  reported:
  1. the door, in byte order;
  2. lines, in order: LINE-FORM, TITLE-PLACE, SEAL-FORM, SEAL-PLACE, LINE-CHECK, NUMBERING;
  3. statement syntax, in clause order: SYNTAX, LEX, PROCEDURE-NAME, UNKNOWN-PROCEDURE;
  4. block shape and Otherwise attachment, in tree order: ORPHAN-OTHERWISE, EMPTY-BLOCK, UNEXPECTED-CHILDREN;
  5. DEFINE-PLACE, over all clauses;
  6. static semantics, in document walk order;
  7. PRIORITY-CYCLE;
  8. SEAL-MISMATCH.
- **G4.** Every count falls after the operation's operands are evaluated, immediately before the operation. A rule
  use is the exception: it counts first.

**§1 Lines**
- **1.** A blank line is empty or spaces only.
- **2.** The prefixes `Title:` and `Note:` are case-sensitive; any text may follow. `Sealed: ` is exact.
- **3.** A second Title, or a Title after content, is TITLE-PLACE.
- **4.** A Note may follow the Sealed line, because Notes are not law. Any other line after it is SEAL-PLACE.
- **5.** A Sealed line that is not four `-`-joined proquints is SEAL-FORM. A well-formed one that differs from the
  seal words is SEAL-MISMATCH.
- **6.** Label parts are compared as integers. `§1.` is LINE-FORM.
- **7.** Exactly one space follows the label. Code changed.
- **8.** A malformed statement is SYNTAX; an unreadable token is LEX. Both are added to §5's list.
- **9.** The two label forms may be mixed.

**§2 Tokens**
- **10.** Longest match; no separator is required.
- **11.** `:` begins nothing, so it is SYNTAX.
- **12.** Reserved words are reserved case-insensitively.
- **13.** `this law's seal` is a fixed five-token sequence; `s` is an ordinary identifier elsewhere.
- **14.** A CR cannot reach a statement, because the door has removed it.

**§3 Statements**
- **15.** Unless counts its `not`.
- **16.** Unless takes no `then` and no inline otherwise. An Otherwise clause after it attaches.
- **17.** An else-if arm takes no inline otherwise.
- **18.** An absorbed arm's condition, inline statement and events carry its own clause id.
- **19.** A While bound must be an integer literal; a decimal one is SYNTAX. A bound outside 1…2^62 is FUEL.
- **20 and 21.** A procedure's name may not begin with any reserved word (PROCEDURE-NAME). Code changed.
- **22.** Performing a procedure before its definition is PERFORM-BEFORE-DEFINITION, wherever it occurs.
- **23.** `notwithstanding` and `given` take one or more references: `§a(, §b)*( and §c)?`.
- **24.** A Define's `unless C` counts its `not`.
- **25.** A Define has at most one proviso: `provided that` or `unless`. Both together is SYNTAX.
- **26.** An optional `the` may precede any identifier position, when the next word is not reserved.
- **27.** In statements, `item U of X` takes a unary `U`, as the atom does. Parenthesize anything larger.
- **28.** A form that is not inline, written inside an inline arm, is SYNTAX.
- **29.** Setting, increasing or decreasing a For counter, item forms included, is LOOP-VARIABLE. This is checked
  before the list type.

**§3 and §5: oracles and their targets**
- **30.** A certificate target has a smaller clause id than the claim. It is not a To, Define, Decimals or claim
  clause, and not absorbed. Clauses inside procedure bodies are allowed; their counters grow each run. It does not hold
  the claim, as §17 item 2 says: it is neither a clause below which the claim stands, at any depth, nor an If or an
  Unless in one of whose Otherwise clauses the claim stands, inline or in a block.
- **31.** Agreement targets are earlier clauses. Ref clause and ref cost are 0 0.
- **32.** A premise is a clause whose own statement is a claim. It may be later than the claim, or the claim itself.
- **33.** A reference to no clause is UNKNOWN-CLAUSE, everywhere.

**§4 Expressions**
- **34.** Inside a list literal, `,` and `and` continue the list only before one of: a number; a text; `(`; `-`; a
  word that is not reserved; or `the`, `item`, `true`, `false`, `this`.
- **35.** `and` and `or` short-circuit.
- **36.** Unary minus is a counted negation, even on a literal.
- **37.** `is not E` (equality) is the single comparison `!=`: one operation. `is not <predicate>` and
  `is not less than`, `is not greater than`, `is not at least` and `is not at most` are a `not` around the inner
  test: two operations. This is the one reading that changed the twin's receipts. With it, the twin matches the
  reference on all 23 programs.

**§5 Types and static semantics**
- **38.** A decimal literal outside its range is LITERAL-RANGE: a Fix raw value outside i64, or a Float that rounds
  to infinity. Code changed: the compiler used to crash with CPython's OverflowError.
- **39.** List literal types:
  - Int with Fix makes Fix; Int with Float makes Float;
  - Bool goes only with Bool;
  - Fix with Float is TYPE;
  - a Text or list item is TYPE.
- **40.** An Int promoted to Float is converted exactly; otherwise INEXACT-CONVERSION.
- **41 and 42.** A promotion is counted right after its own operand or list item.
- **43.** Identity conversions, and `integer part of` an Int, are TYPE.
- **44.** `length of` applies to lists only. (Since §19.2 to texts too.)
- **45.** All Defines of one name have exactly one type, with no promotion between them.
- **46.** A Define's expressions see the top-level variables declared textually before it, and the rules completely
  defined before it.
- **47.** A variable may not take the name of any rule (rules are collected first, wherever they are defined). It
  may not take the lowercased name of a procedure already defined.
- **48.** Writing to a rule name is UNDECLARED, because it is not a variable.
- **49.** DECIMALS-PLACE covers all three faults.
- **50.** `zero`, `positive` and `negative` are IEEE comparisons with zero. So −0.0 is zero, and NaN is none of the
  three.

**§6 Rules**
- **51.** Priority is the static transitive closure.
- **52.** The comparisons behind RULE-CONFLICT are not counted.

**§7 Dynamic semantics**
- **53.** Event E carries the 1-based index k.
- **54.** Event E's value encoding includes its tag byte.
- **55.** Increase's promotion is counted inside "evaluate E".
- **56.** A claim never evaluated has ref clause and ref cost 0 0.
- **57.** Every receipt line, `end` included, ends with LF.
- **58.** A cost counter does not grow on a refusal. This is unobservable.

**RUNTIME-SPEC and numeric_ref**
- **59.** `as an integer` is defined in §8, and as `x_as_i`/`f_as_i` in numeric_ref.
- **60.** The square root of a negative Int or Fix is NEGATIVE-SQRT.

**§9 and §10**
- **61 and 62.** Noted. The law's bytes are defined by `sema.py`.

## 12. Amendments v0.2 (2026-10-25), from the engineering red team (court/redteam-eng/FINDINGS.md)

**New compile refusals.** Each is a deliberate bound sized to the hosts' limits (E23 asked that they be listed here):
- **NESTING-DEPTH:** clause labels have more than 24 parts.
- **LOOP-NESTING:** more than 16 While or For loops nest within one body; a procedure body starts again at 0.
- **EXPRESSION-DEPTH:** more than 24 nested parentheses, unary minuses, `not`s or phrases, or an expression tree
  deeper than 64.
- **QUOTE-BOUNDARY:** the door refuses a line where repairing a typographic quote would move a literal's boundary.

**The door:**
- A literal opened by a straight `"` closes only at a straight `"`; typographic quotes inside it are its text (E9).
- A literal opened by a typographic quote closes at U+201C, U+201D, U+201F or a straight `"`.
- U+2033 is not a quote.
- In code, any non-ASCII character outside the typographic table below is refused before any normalization (E17).
  NFC applies to free text only.
- Inside literals and free text, these are refused:
  - format characters (category Cf) other than ZWJ and ZWNJ;
  - Hangul fillers;
  - line and paragraph separators (E19).
- LITERAL-NOT-NFC is noted for literals only (E26).

**The typographic table** (written out here on 2026-12-28; until then only `src/orlog/canon.py` held it). What the door
does with one character. A code in capitals is a refusal; `kept` with one is a note; anything else is what the character
is read as. The self-test compares every code point, in each of the three places, with the door.

| characters | in code | in a text literal | in a Note or a Title |
|---|---|---|---|
| U+0009, the tab | a blank | `CONTROL-CHAR` | a blank |
| U+0000–U+0008 U+000A–U+001F U+007F–U+009F, the other controls (a CR or an LF ends the line before this is asked) | `CONTROL-CHAR` | `CONTROL-CHAR` | `CONTROL-CHAR` |
| U+2028 U+2029, the line and the paragraph separator | `NON-ASCII-CODE` | `CONTROL-CHAR` | `CONTROL-CHAR` |
| U+00A0 U+1680 U+2000–U+200A U+202F U+205F U+3000, the other blanks | a blank | kept, `SPACE-IN-LITERAL` | a blank |
| U+2800, the empty Braille pattern | `NON-ASCII-CODE` | kept, `SPACE-IN-LITERAL` | kept |
| U+2018–U+201B U+2032, single quotes and the prime | `'` | kept | kept |
| U+201C–U+201F, double quotes | `"` | kept, where they do not close it | kept |
| U+2010 U+2011 U+2212, hyphens and the minus sign | `-` | kept | kept |
| U+00D7 | `*` | kept | kept |
| U+00F7 | `/` | kept | kept |
| U+2264 | `<=` | kept | kept |
| U+2265 | `>=` | kept | kept |
| U+2260 | `!=` | kept | kept |
| U+2013–U+2015, dashes | `DASH-AMBIGUOUS` | kept | kept |
| U+061C U+200E U+200F U+202A–U+202E U+2066–U+2069, bidi controls | `BIDI-CONTROL` | `BIDI-CONTROL` | `BIDI-CONTROL` |
| U+200C U+200D, the joiners | `INVISIBLE-CHAR` | kept, `JOINER-IN-LITERAL` | kept, `JOINER-IN-FREE-TEXT` |
| U+00AD U+180E U+200B U+2060–U+2064 U+FEFF (which is taken away as the byte-order mark where the file begins with it) | `INVISIBLE-CHAR` | `INVISIBLE-CHAR` | `INVISIBLE-CHAR` |
| U+115F U+1160 U+3164 U+FFA0, Hangul fillers | `NON-ASCII-CODE` | `INVISIBLE-CHAR` | `INVISIBLE-CHAR` |
| every other character of category Cf | `NON-ASCII-CODE` | `INVISIBLE-CHAR` | `INVISIBLE-CHAR` |
| U+034F U+17B4 U+17B5 U+180B–U+180D U+180F U+2065 U+FE00–U+FE0F U+FFF0–U+FFF8 U+E0000 U+E0002–U+E001F U+E0080–U+E0FFF, which show nothing of their own | `NON-ASCII-CODE` | kept, `INVISIBLE-IN-LITERAL` | kept |
| every other character that is not ASCII, `§` aside | `NON-ASCII-CODE` | kept | kept |

**Labels and procedures:**
- A reference `§02` names `§2`: references and the label table use integer parts, so label spelling never reaches the
  law (E20).
- Procedures are collected from top-level clauses by the lexer, so spacing inside `, do the following` does not matter
  (E16).
- A nested `To` clause is parsed and refused PROCEDURE-PLACE.

**The arbiter:**
- Agreement is byte equality of receipts with the second line, and only that line, removed. That line must read
  `backend <name>`, and every line must end with LF (E7).
- The dissent kind is read over the backends that built. A failed build is reported in `build_failed` and never
  counted as a dissent (E8).
  - *Code changed, 2026-10-25 (prosecutor F2):* the arbiter had still added a failed build to the dissenting backends,
    and a compiler that is not installed raised instead of being reported. A failed build, a missing compiler
    included, is now counted neither as a dissent nor as an agreement; the court reads every claim's integrity
    INCOMPLETE and the sandwich VACUOUS.
- Compilers and programs see relative ASCII paths, with their working directory set (E11).
- *Added 2026-10-25, after the foundations review (`research/roadmap-debate/`):*
  - Each arbitration runs in a folder of its own, removed after it, so arbitrations sharing a work folder cannot read
    each other's files. (Two programs arbitrated at once in one folder had produced false dissents.)
  - The reference runs under a host budget of counted operations. The check is made immediately before each statement
    is run, a statement in the body of a loop, a procedure or an If included, and nowhere else. If the count is past
    the budget there, the run is STOPPED-BY-HOST: the law said nothing, so there is no receipt, no refusal, and no
    agreement or dissent. Between one check and the next the budget bounds nothing: one Say over a chain of rules,
    each using the one before it twice, may hold any number of operations. A backend's run is bounded by a wall
    clock, which depends on the host and is labelled so.

## 13. Amendments v0.3 (2026-10-25), settling the twin's second round (twin/probes/EXPECTED.md)

The twin's author wrote 163 probes by hand from v0.1, each with its expected result, and named the points where v0.1
still left a reader two ways. The reference met 155 of them as first run (OBSERVED: that run's output was not kept).
Each difference and each open point is
settled below. "Code changed" marks a reading the implementation was changed to meet; "against the twin" marks the
two readings settled the other way, recorded probe by probe in `twin/probes/settled.json` (the twin's own
`expected.json` is left as its author wrote it). After these changes the reference meets 161 probes and the two
settled ones (`python tests/compare_probes.py`).

**Precedence.** §11, §12 and this section amend the body. Where they differ from it, the amendment governs, and a
later amendment governs an earlier one. (The twin found the body still stating rules §11 had replaced.)

**G3, completed.** Every compile refusal belongs to exactly one phase, except INTERNAL, which marks a defect in the
implementation rather than a verdict on the text (its row reads phase "none"). The first refusal in the first phase
that has one is reported, and within a phase the order is the one given here.

| phase | order within the phase | codes |
|---|---|---|
| 1. the door | `BYTES-NOT-UTF8` for the whole text first; then line by line: within a line, the characters by column, then `UNTERMINATED-TEXT`, then `QUOTE-BOUNDARY` | `BYTES-NOT-UTF8` `BIDI-CONTROL` `CONTROL-CHAR` `INVISIBLE-CHAR` `DASH-AMBIGUOUS` `NON-ASCII-CODE` `UNTERMINATED-TEXT` `QUOTE-BOUNDARY` |
| 2. lines | line by line; within a line, in the order listed | `LINE-FORM` `TITLE-PLACE` `SEAL-FORM` `SEAL-PLACE` `LINE-CHECK` `NESTING-DEPTH` `NUMBERING` |
| 3. statements | clause by clause; within a clause: `LEX`, the statement being read into tokens whole before it is parsed; then the parse, which meets `SYNTAX` or `EXPRESSION-DEPTH` reading left to right, the tree's depth checked after it; then `PROCEDURE-NAME`; then `UNKNOWN-PROCEDURE` | `LEX` `SYNTAX` `EXPRESSION-DEPTH` `PROCEDURE-NAME` `UNKNOWN-PROCEDURE` |
| 4. shape | depth-first pre-order (document order); within a clause, in the order listed | `ORPHAN-OTHERWISE` `EMPTY-BLOCK` `UNEXPECTED-CHILDREN` |
| 5. Define placement | every clause, in document order | `DEFINE-PLACE` |
| 6. static semantics | document walk order (below) | `TYPE` `UNDECLARED` `REDECLARED` `LOOP-VARIABLE` `LOOP-NESTING` `FUEL` `PROCEDURE-PLACE` `PERFORM-BEFORE-DEFINITION` `RULE-BEFORE-DEFINITION` `DECIMALS-PLACE` `LITERAL-RANGE` `UNKNOWN-CLAUSE` `CERTIFICATE-TARGET` `AGREEMENT-TARGET` `PREMISE-TARGET` `NOTWITHSTANDING-TARGET` `VALUE-COUNT` `VALUE-NAME` |
| 7. priority | the static transitive closure (item 51) | `PRIORITY-CYCLE` |
| 8. the seal | the Sealed line against the law's seal words | `SEAL-MISMATCH` |
| none | an invariant of the implementation failed: a defect, never a verdict on the text | `INTERNAL` |

The self-test holds this table to the code: the set of codes it lists equals the set the front end can raise.

**Phase 1, the door.**
- **Its codes.** The door's refusals had no codes in v0.1 (the twin's open point); they are listed above.
- **Unterminated text, against the twin.** A literal not closed on its line is refused `UNTERMINATED-TEXT` by the
  door, not `LEX`. The door must know every literal's boundary before it repairs anything outside literals (T6), and
  such a line has none. Items 1 and 14 have no probe because the door delivers canonical text.

**Phase 2, lines.**
- **One pass (the twin's reading (a)).** The listed codes order the checks of one line; the first faulty line
  decides. So a `LINE-CHECK` on line 1 comes before a `LINE-FORM` on line 9.
- **`Sealed:x`.** Only the exact prefix `Sealed: `, its space included, opens a Sealed line. `Sealed:x` is
  `LINE-FORM`, as `sealed: x` is (items 2 and 5). Code changed.
- **A malformed line after the Sealed line is `LINE-FORM`, not `SEAL-PLACE`,** because `LINE-FORM` is checked first
  in a line. For the same reason a second Sealed line that is malformed is `SEAL-FORM`. Code changed.
- **Content (item 3).** A Note is not content. The Sealed line is: a Title after it is `TITLE-PLACE`. Code changed.
- **A clause line ends with a period (§1).** A clause line without one is `LINE-FORM` here. It used to be
  `STATEMENT-PERIOD` in phase 3, a code no table listed. Code changed.
- **Placement.** `NESTING-DEPTH` (§12) is checked after `LINE-CHECK` and before `NUMBERING`.

**Phase 3, statements.**
- **LEX before SYNTAX within a clause, against the twin.** A statement is read into tokens whole before it is
  parsed. The first character that begins no token is fixed by the lexical grammar alone (longest match). The
  twin's "first offending position" would make the code depend on where a parse fails, and that needs a property of
  the parser (detecting each error at the earliest token, the correct-prefix property), which nobody has shown for
  the reference. Across clauses, clause order still decides: a `SYNTAX` in clause 1 comes before a `LEX` in clause 2.
- **SYNTAX before the procedure checks within a clause.** `PROCEDURE-NAME` and `UNKNOWN-PROCEDURE` are reported only
  once the whole clause has parsed. So `Perform fly away 1.` is `SYNTAX`. Code changed: both used to be raised while
  parsing.
- **The name alone calls the procedure.** A statement whose first word is not reserved is a call, and its words to
  the end (or to a `;` in an inline arm) are the name. A name no `To` clause defines is `UNKNOWN-PROCEDURE`. So
  `Fly away.` with no procedure named `fly away` is `UNKNOWN-PROCEDURE`; it used to be `SYNTAX` ("no statement
  begins with"). A call that holds anything but words, such as `Fly 1.`, is `SYNTAX`. Code changed.
- **A call cannot begin with a reserved word (items 20 and 21).** No procedure can have such a name, so the call is
  `SYNTAX`: `Perform the go.` and `If true, do the following; otherwise say 2.` both are. The optional `the` of item
  26 belongs to identifiers, not to procedure names. Code changed for `Perform the go.`, which was
  `UNKNOWN-PROCEDURE`.
- **Empty names.** A `To` with no name, and a `Perform` with nothing after it, are `SYNTAX`. They used to be
  `PROCEDURE-NAME` and `UNKNOWN-PROCEDURE`. Code changed.
- **What the parse settles, and what it does not.** Within a statement, `SYNTAX` and the nesting part of
  `EXPRESSION-DEPTH` are met in the order of a left-to-right predictive reading of §4, with the lookahead of items
  26 and 34. That this order is independent of how a parser is written holds for predictive parsers of this grammar;
  that the reference parser is one is DECLARED, not shown.

- **EXPRESSION-DEPTH, stated exactly (a correction of §12's wording, measured against the code).** On the path from
  a statement to each atom, count the atoms (a number, a text, a name, a parenthesized expression, a phrase), the
  unary minuses and the `not`s, the atom itself included. A count over 24 is refused. So `Say 1.` counts 1, and 23
  nested parentheses around a name pass while 24 are refused (§12 said "more than 24 nested parentheses"). The
  statement's tree, the statement node counted as level 1, may be at most 64 deep: `Say` with 63 terms joined by
  `plus` passes, with 64 it is refused.

**Phase 4, shape.** "Tree order" is depth-first pre-order, which is document order (the twin's reading, probe
`g3-shape-preorder`).

**Phase 6, static semantics.**
- **Document walk order.** Top-level clauses are walked in document order. A block is walked when its clause is
  reached, and a procedure's body when its `To` clause is reached. An absorbed Otherwise arm is walked with the
  clause that absorbed it.
- **Within a statement: written order, post-order.** A statement's parts are checked in the order they are written,
  each part completely before the next. Within an expression, the operands are checked in written order and then the
  operator's own check (post-order, as G4 counts at run time). Three refinements:
  1. A name the statement declares (a Let's variable, a For's counter) is checked after the statement's
     expressions. So in `Let x be y`, with `x` declared and `y` not, the code is `UNDECLARED` (the twin's reading).
  2. A requirement on one part is checked when that part is reached: an index is an Int, a target is a list, a
     counter is not set (item 29: before the list type), a number is what is increased.
  3. A relation between two parts is checked at the later part: a value fits where it is stored, and every Define of
     a name has one type.

  So:
  - `item I of X` checks I, then X.
  - `Set item I of X to E` and `Increase item I of X by E` check I, then X, then E.
  - `Append E to X` checks E, then X, then whether E fits X.
  - `While C, at most N times` checks C, then N (`FUEL`).
  - `For each i from A to B` checks A, then B, then the counter i.
  - A Define checks its Notwithstanding references, then its name, then its value, then its proviso.
  - A `To` checks its place (`PROCEDURE-PLACE`), then its name (`REDECLARED`), then its body.
  - A claim checks its condition, then its oracle's targets, then its premises.
  - `and`, `or`, `quotient` and `remainder` type both operands before their own check.

  Code changed in the reference, which used to: check a target before its index or its value; check a Define's
  references last; and stop typing `and`, `or`, `quotient` and `remainder` at the first operand of the wrong type.
  The differential run found these (below). No accepted program changes: only which of two faults is reported.
- **LITERAL-RANGE** is static semantics (phase 6), not a reading of tokens (the twin's reading). Since §17 it is also
  the code of a text and of a list written too long.
- **Item 29, Append and Remove on a For counter, are `TYPE`.** A counter is an Int, not a list. `LOOP-VARIABLE`
  covers Set, Increase and Decrease.
- **Item 47 both ways, and rules.** One name may not stand for a variable and a procedure, or for a rule and a
  procedure, whichever comes first. A procedure's name is compared with an identifier lowercased, since procedure
  names are lowercased words. Code changed: the reference had refused none of these.
  - A variable may not take the lowercased name of a procedure already defined (item 47). The reference compared
    without lowercasing.
  - A procedure may not take the lowercased name of a visible variable (the converse, by §5's rule).
  - A procedure may not take the lowercased name of any rule. Rules are collected first, wherever they stand.
  - A Define may not take the name of any procedure. Procedure names are collected first by the lexer (§12).
  - A procedure is defined when its body ends. So inside its own body its name is not yet taken, and the body can
    neither call it (`PERFORM-BEFORE-DEFINITION`) nor be refused a local of that name.
- **Item 48, reads.** A rule name used where a list variable is needed, as in `item 1 of r` or `length of r`, is
  `UNDECLARED`: `r` is not a variable. This holds for reads as for writes (the twin's reading).

**The twin's notes, kept as they are.**
- **Item 31.** Agreement targets may be any earlier clause. The agreement channel is never admissible for grounding
  (the court's rule), so its targets record a claim's basis and never decide a standing. No change.
- **Items 53 and 54.** The trace head depends on the law seal. `probe_run.py --seals` reruns the twin with the
  reference's seals.

**Found while settling: the door's events.** A line already refused for another character is no longer compared
for `QUOTE-BOUNDARY`. Its refused characters are missing from the repaired line, so its literals differed with no
quote involved, and the event said what had not happened (E19's line carried a false `QUOTE-BOUNDARY` after its
real refusals). The set of accepted texts and their canonical forms cannot change: a refused line refuses the text.
The red team's door fuzz, rerun after the change, finds 0 counterexamples in 60,000 lines (seed 5, MEASURED).
Code changed.

**The differential run.** `tests/diff_twin.py`. (This line first read "results below", and no results followed: the
twin's third round found it. The results are in §14.)

**PREMISE-TARGET, narrowed (DH-6, 2026-12-06: the owner's ruling DS-2 (a), adopted by his representation).** A
premise names a claim's clause, as item 32 says, or a definition: a Let, a Set, an Increase or a Decrease, or a rule's
Define. Any other clause is still `PREMISE-TARGET`, at the same point of phase 6 (a claim checks its premises last);
an If is one, whatever it holds inline, so a Let or a Set is written in a block to be named.
A definition named as a premise is a declared leaf. It enters the claim's law statement by its label in whole numbers,
as a claim premise does, so the claim's seal and any ratification of it sign it by name. (*Corrected 2026-12-28:* this
said "by its clause id", which the code never wrote. Where a nested clause stands before it, the two numbers differ:
`given §2` is `(given 2)` in the law though the clause's id is 3.) It is not a claim: it is never
evaluated, has no support of its own and grounds nothing by itself. Its one effect is in the court's rule R10, where a
constant or rule definition so named counts as declared (DOCTRINE T12, limit 3). Code changed: `sema.py`. No text v0
accepted changes: such a text names only claims as premises, and its law bytes are unchanged. A text v0 refused only
for naming a definition as a premise is now accepted, which COMPAT-0 counts as newly accepted. The clean-room twin,
written before this reading, still refuses such a premise.

## 14. Amendments v0.4 (2026-10-25), settling the twin's third round (twin/probes3/EXPECTED.md)

The twin's author updated the twin to §12 and §13, reading nothing but this specification, RUNTIME-SPEC.md and the
two shared modules, and wrote 128 new probes by hand. The reference met 124 of them as first run
(`evidence/probes3-first-run.txt`). The twin named
twelve places where it found §12 and §13 undecided, and the four differences were all among them. Each is settled
below. The three readings settled against the twin are in `twin/probes3/settled.json`. After these, the reference
meets 125 probes as worked and 3 as settled (`python tests/compare_probes.py --dir probes3`).

1. **Only a top-level To defines a procedure** (§12). A nested To defines nothing: it is refused PROCEDURE-PLACE in
   phase 6. So a call to its name is UNKNOWN-PROCEDURE (phase 3), and a Define of its name is not REDECLARED by it.
   §13's "no To clause defines" means no top-level one. (The twin's reading, already the reference's.)
2. **A To that does not parse defines nothing.** A top-level clause defines a procedure only when its statement is a
   well-formed To. (The twin's reading, already the reference's.)
3. **Every atom counts toward EXPRESSION-DEPTH**: every form of §4's atom, including `true`, `false`,
   `this law's seal`, `item … of` and `a list of … copies of`, and not only §13's five examples. (The twin's reading,
   already the reference's.)
4. **Only a written not counts**, that is `not` and `it is not the case that`. The not inside `is not <test>`, an
   Unless's not and a Define's `unless` are counted operations at run time, but they add nothing to the nesting
   count. (The twin's reading, already the reference's.)
5. **The count, defined once.** The nesting count at a position is the number of atom positions, unary minuses and
   written nots that the left-to-right parse is inside when it reaches that position, the position itself
   included. This is the "path" §13 meant. On the left operand of `is not even` the two descriptions now agree,
   because the implicit not is not counted (item 4). (The twin's reading, already the reference's.)
6. **The count rises on entering an atom position**, before what stands there is read. So twenty-four `(` followed
   by `)` is EXPRESSION-DEPTH, not SYNTAX. Against the twin: the bound guards the parser's own recursion, so it must
   hold before the parser goes deeper.
7. **The statement's tree is the tree its parse builds**, defined here: every construct is one node whose children
   are its written operands, in written order, except as the bullets below say. `src/orlog/syntax.py` is the
   reference's implementation of this tree, not its definition. (This item first defined the tree as the nodes of
   `syntax.py`, code a twin may not read: prosecutor F10.) This is against the twin on parentheses only. In that
   tree:
   - parentheses group and make no node;
   - `a followed by b followed by c` is one node over its parts;
   - `is not <test>` (`is not less than` and its kin) is a not node over the test, and so is a Define's `unless C`.
     An Unless statement's not is added after the check, so it is not in the tree;
   - an inline statement is a child of its clause's statement;
   - conversions are nodes;
   - the X of `item I of X` and `length of X` is part of its node, not a child.

   The 64-level bound protects the stages that walk this tree (checking, lowering, generating), and none of them
   recurses on parentheses.
8. **A loop's place first.** A While or a For checks LOOP-NESTING before its own parts, as a To checks its place
   before its name. Code changed: the twin's reading.
9. **Which checks belong to a part.** A requirement belongs to a part when the statement or phrase names that part's
   type: an index, a count (`a list of N copies of V`), a bound, a condition, a stored value. It is checked when the
   part is reached. An operator's own check is a relation between its operands (unification, comparison, the
   integers of quotient and remainder, the truth values of `and` and `or`), so it comes after them.
   - `a list of 1.5 copies of y` is TYPE, from the count. This is against the twin.
   - A For's lower bound has its Int requirement checked at that bound. This is the twin's reading, already the
     reference's.
10. **Item 47 is its bullets.** "One name may not stand for a variable and a procedure" summarizes §13's bullets
    ("already defined", "visible") and adds nothing to them. So a procedure may take the name of a variable that is
    no longer visible. (The twin's reading, already the reference's.)
11. **Rules and variables are compared as spelled.** Identifiers are case-sensitive (§2). Only a procedure's name,
    being lowercased words, is compared lowercased. (The twin's reading, already the reference's.)
12. **NESTING-DEPTH is about labels.** A reference with more than 24 parts names no clause, so it is UNKNOWN-CLAUSE in
    phase 6. (The twin's reading, already the reference's.)

**Dead rules the twin found.** No canonical text reaches these; they stay, marked:
- Within one clause, PROCEDURE-NAME before UNKNOWN-PROCEDURE, and EXPRESSION-DEPTH before PROCEDURE-NAME. Only a To
  can be PROCEDURE-NAME, and a To holds no call and no expression.
- §12's "a procedure body starts again at 0". A To stands only at the top level, where the depth is 0 anyway, and a
  nested To is refused before its body is walked.
- Phase 1 and the arbiter's rules concern raw bytes and comparisons, not canonical text. The door's rows and the
  arbiter's rows hold them.

**The differential run** (`python -B tests/diff_twin.py --n 20000 --seed 1 --minimize`):
- §13's run, against the round-2 twin (OBSERVED in the session's scratch folder before the move to this repository;
  its output was not kept, and it cannot be rerun, since the twin is now the round-3 twin): 20,221 texts. 18,749
  were refused alike, 1,185 ran byte-identically and 287 disagreed:
  - 282 because that twin predated §12 and §13 (LEX first, the depth bounds, a RecursionError);
  - 1 artifact of the harness, since fixed (a zero law seal's words are `babab-babab-babab-babab`);
  - 4 orders within a statement, settled in §13.
- This round's runs, against the round-3 twin, MEASURED here:
  - seed 1, with §13's seeds: 20,221 texts (221 seeds and 20,000 mutants). 19,036 were refused alike, 1,185 ran
    byte-identically and **0 disagreed** (`evidence/difftwin-seed1.txt`). Today's `diff_twin.py` always adds this
    round's probes and the E21 fixtures as seeds, so this run cannot be reproduced with it: run now, seed 1 meets the
    readings settled against the twin among its disagreements (prosecutor F5);
  - seed 2, with this round's probes and the E21 fixtures added as seeds: 20,353 texts. 19,282 were refused alike,
    1,023 ran byte-identically and 48 disagreed:
    - 47 are the three readings settled against the twin above (items 6, 7 and 9), as mutants of their probes;
    - 1 exceeded the run's time limit. Run again without the limit, both implementations refuse it FUEL-EXHAUSTED
      after 270,000,669 operations, with byte-identical receipts.
- Agreement on these samples is consistency between two readers of one text (§8 of DOCTRINE.md); it is not a proof
  that either reads the text rightly.

## 16. Amendments v0.5 (2026-11-30): the binary exponent and scaling by a power of two

Status: in force since 2026-11-30, when the owner merged it (8dfccc2). Until 2026-12-28 this line said PROPOSED.

Two phrases give a law the pair IEEE 754-2019 §5.3.3 calls logB and scaleB, which C99 calls `ilogb` and `scalbn`.
They add four reserved words, `binary`, `exponent`, `scaled` and `power`, which are reserved as every other word of §2
is: none of them can be the name of a variable or a rule (`SYNTAX`) or begin a procedure's name (`PROCEDURE-NAME`, §11
items 20 and 21), while further on in a procedure's name it is a word like any other, as in `To turn power on, do the
following`. Over the texts measured, the 485 `.orl` files of the repository and the 3,361 frozen COMPAT-0 texts, neither
phrase changes the meaning of an existing text: none of them uses any of the four words. Any other text that has one of
them in one of the two refused places was accepted before this amendment and is refused after it.

1. **Syntax.** `the binary exponent of X` is a phrase: `phrase += "binary exponent of" unary` (§4). `X scaled by 2 to
   the power N` is a postfix form at the level of the conversions: `postfix += "scaled by 2 to the power" power`, with
   `power := "-" power | atom`.
   - The `2` is the literal token `2`. Any other base is `SYNTAX`.
   - The power is an atom, so scalings chain to the left: `x scaled by 2 to the power a scaled by 2 to the power b`
     is (x·2^a)·2^b. A computed power is written in parentheses: `x scaled by 2 to the power (k plus 1)`.
   - The form is a postfix, so it binds tighter than `times` and `plus`: `y times x scaled by 2 to the power 3` is
     y·(x·2^3). The phrase's operand is a unary, so `the binary exponent of x plus 1` is (logB x) + 1.
2. **Reserved words** (§2): `binary`, `exponent`, `scaled`, `power`.
3. **Types** (§5).
   - `the binary exponent of X`: X is a Float, and the result is an Int.
   - `X scaled by 2 to the power N`: X is a Float, N is an Int, and the result is a Float.
   - Any other operand type is `TYPE`, raised as for an operator: both operands first, then the operator (§13).
   - Nothing is promoted. An Int X is refused rather than converted, so a scaling never hides a conversion.
4. **The binary exponent** of a finite nonzero X is the Int e with 2^e ≤ |X| < 2^(e+1).
   - It is exact.
   - A subnormal has its true exponent, from −1074 (the smallest) to −1023, not the format's −1022.
   - A NaN or an infinity refuses `NOT-FINITE`, as at every Float-to-Int crossing (§8).
   - A zero of either sign then refuses `NO-EXPONENT`, a new runtime code. For these inputs IEEE 754 returns a value
     outside the exponent range in an integer format and signals invalid. Ørlǫg has no out-of-range Int, so it refuses.
5. **Scaling** gives X·2^N rounded once, to nearest, ties to even, as every Float operation does (§8, RUNTIME-SPEC §2).
   It never refuses.
   - Past the largest finite binary64 the result is an infinity with X's sign.
   - Below 2^−1022 the result is the correctly rounded subnormal, or a zero with X's sign.
   - A NaN gives the canonical NaN. An infinity or a zero comes back as it is.
   - N may be any Int. Beyond ±2200, every finite nonzero X has already overflowed or rounded to zero.
6. **The significand follows from the pair.** Let X be finite and nonzero, and let e be the binary exponent of X. Then
   `X scaled by 2 to the power -e` is exact and lies in [1, 2) with X's sign. C's `frexp` fraction is the same value
   scaled by 2 to the power −1. No third phrase is needed.
7. **Counting and events** (§7). Each phrase adds 1 to `ops` after its operands, as `integer part of` and `times` do.
   Neither phrase emits an event.
8. **The law's bytes** (§9). The phrases appear in the law as `(logb int A)` and `(scaleb float A B)`, by the existing
   rule for a unary and a binary node. `orlog-law 0` is unchanged, and no existing law's bytes change.
9. **The tree** (§14 item 7). Each phrase is one node over its written operands, in written order. For
   EXPRESSION-DEPTH, the power is an atom position, and a minus before it counts as a unary minus.

## 17. Amendments v0.6 (2026-12-28): three refusals

Status: by the owner's ruling NV-4 (a) of 2026-12-25; in force from the merge that brought this section into the file.

Three kinds of text that ran before are refused when compiling. None of the 485 `.orl` files that the repository held
before this section, and none of the 3,361 frozen COMPAT-0 texts, is refused by it. No new code is needed, and the law's
bytes do not change.

1. **A claim's parts stand in their written order.** The form is §3's: the condition, then at most one `by`, then at
   most one `given` with all its references. A `by` after a `given`, and a second `given`, are `SYNTAX`, as a second
   `by` is.
   - `We claim that x is 1, given §1, by the owner.` is written `We claim that x is 1, by the owner, given §1.`, and
     `given §1, given §2` is written `given §1 and §2`.
   - The law holds the oracle first and then the premises, whatever their order in the text was. So a claim rewritten in
     this way keeps its law statement, its seal and its ratifications.
2. **A certificate does not name a clause that holds the claim** (§5, §11 item 30). Such a target is
   `CERTIFICATE-TARGET`, checked where the other conditions on the target are.
   - A clause *holds* a claim when the claim's own clause stands below it in the label tree, at any depth. An If, or an
     Unless, holds a claim also when one of the Otherwise clauses that it absorbed is the claim's own clause (the claim
     stands inline there) or holds it.
   - The reason: a clause's cost counter grows when its statement ends (§7). A claim inside the statement asks for the
     cost of a run that has not ended. The court read `CLAUSE NOT RUN` for a clause that was running or, from its second
     run on, the cost of the runs before.
   - A call needs no rule of its own. A claim in a procedure's body runs while the Perform and all that holds the
     Perform are running, but a Perform stands after the whole definition (§5), so none of them is an earlier clause.
   - A clause that does not hold the claim is a target as before: an earlier clause of the same block, or, for a claim
     in an Otherwise, a clause inside an earlier arm. It need not have run: then its cost is 0, and the court reads
     `CLAUSE NOT RUN`. (The word "executed" in §5 means a clause of a kind that §11 item 30 allows: no To, no Define,
     no `Decimals are ...`, no claim, and no `Otherwise` that belongs to an `If` or an `Unless` before it. Whether the
     run reaches it is not asked.)
3. **A literal too long for any run is refused when compiling**, as `LITERAL-RANGE`.
   - A list literal of more than 2^24 items. Its items are checked first, in written order, then their common type, then
     their number. A Text or a list as an item is a fault of the common type (`TYPE`). The run's own bound is the same
     (`LIST-TOO-LONG`, §7 and RUNTIME-SPEC §8), but a list literal never met it: the C program alone stopped, with no
     receipt.
   - `a list of N copies of V` is no literal: its number is computed, and the run alone refuses it.
   - A text literal of more than 2^24 bytes, counted as §2 reads it (`""` is one byte). The reference refused it so
     before this section, and no sentence said it. The name of a theorem (`by the theorem "…"`) is no text literal: it
     never enters the run, and no bound is set on it.
   - A list or a text of exactly 2^24 is accepted.

The twin had the three before the reference did (`twin/NOTES-4.md`, `twin/REPORT-4.md`). Its 70 probes were worked by
hand from this section, and the reference meets them all. The sentences here on calls, on an item's type, on `copies`
and on a theorem's name were added after its report asked for them; the twin and the reference had taken each of them
the same way.

## 18. Amendments v0.7 (2026-12-29): five sentences, and values handed over

Status: by the owner's rulings NS-1 (a), VA-1 (a) and VA-2 (a) of 2026-12-28 and NC-1 (a) of 2026-12-29; in force from
the merge that brought this section into the file.

Five sentences and two ways to hand a value over are added. Before this section each of these forms was `SYNTAX`, but
for a procedure's line or call with nothing but words behind `with` (`To pay with care, …`): there those words were part
of the name (18.6 item 8). No word becomes reserved. No other text that was accepted before changes its meaning, and its
law keeps its bytes: none of the 555 `.orl` files that the repository held before this section, and none of the 3,361
frozen COMPAT-0 texts, gets another law or another refusal by it. Two codes are new, both of phase 6: `VALUE-COUNT` and
`VALUE-NAME`. Where §2, §3, §5, §7, §11 G4 and §13 name fewer forms or say otherwise, this section holds. It also
holds before three older sentences: §8's, that a whole-number division is exact or refused (18.5 item 7); §11 item 11,
that `:` begins nothing (18.7); and §14 item 2, that a To that does not parse defines nothing, for a To whose name
parses and whose values do not (18.6 item 8).

**What the forms of §3 and §4 become.** `X`, `L` are identifiers (with `the` before them where §11 item 26 allows it),
`S` an inline statement, `E` an expression, `C` a condition; a loop's bounds are sums, as in §4. The words of a form are
read in either case (§2), a name as it is spelled.

```
For each X from sum to sum, S                                          18.1
For each X in L, do the following   ·   For each X in L, S             18.2
Let X be V   ·   Set X to V                                            18.4
    V      := E | E "if" C ("," E "if" C)* "," "otherwise" E
To <words> [with p ("," p)* ["and" p]], do the following               18.6
    p      := ["the"] ["text" | "integer" | "fixed" | "float" | "truth value"] X
[Perform] <words> [with h ("," h)* ["and" h]]                          18.6, 18.7
    h      := [["the"] X ":"] cat
... define X ["of" p] as E ...                                         18.8

cat    := part ("followed by" part)*                                   18.5
part   := sum ["to" num "decimals"]
phrase := ... | "sum of the items of" L                                18.3
atom   := ... | ["the"] X ["of" unary]                                 18.8
```

### 18.1 A loop with one statement

1. `For each X from A to B, S`: S is one inline statement as an `If` takes it (§3). The clause has no children
   (`UNEXPECTED-CHILDREN`).
2. It does what the loop does whose block holds S alone. S opens its own scope at each turn, inside the counter's. What
   S refuses, and the events it leaves, name the loop's clause, as an inline arm's name the arm's.
3. **When compiling:** as the loop with a block, then S. In the tree (§14 item 7), S is a child of the loop's node.
4. **The court.** What S sets is defined at the loop's clause, as an If's clause defines what its arm sets. So rule R10
   asks for a constant that S sets at that clause, and no premise can name it (`PREMISE-TARGET`): to be declared, the
   Set is written in a block, as a clause of its own. The same holds for the second form of 18.2.
5. Law: `(for V A B S)`, with S written as an inline arm's statement is.

### 18.2 A loop over a list

1. `For each X in L, do the following` and `For each X in L, S`: L is the name of a list variable. The word after X
   decides: `from` begins the bounds of §3, `in` a list. Both are For loops: they count for `LOOP-NESTING`, the first
   must have children and the second none, and S is as in 18.1.
2. **Which items.** The loop goes over the list as it was when the loop began: the body may append to L, remove from it
   and set its items, and none of this changes which items come. X is the item, with the type of L's items. For the rest
   X is as a counter is: numbered in the order of the text, a new name (`REDECLARED`), read-only (`LOOP-VARIABLE`).
3. **When compiling** (§13): the loop's place, then L (a name that is no visible variable, a rule's name included, is
   `UNDECLARED`; a variable that is no list is `TYPE`), then X, then S or the block. L is part of the loop's node, as
   the X of `length of X` is (§14 item 7).
4. **When running:** +1 for the loop; then, for each item in order: +1, the item is stored in X (event A), the body
   runs. An empty list gives no turn. Keeping the list as it was counts nothing and leaves no event.
5. **The court.** The loop defines X, from L. No premise can name the loop (`PREMISE-TARGET`), as none can name a For
   with bounds.
6. Law: `(for-in V M)` or `(for-in V M S)`, V and M the numbers of X and L.

### 18.3 The sum of a list

1. `the sum of the items of L`: a value itself, as `the length of X` is, so a conversion behind it takes all of it. L is
   the name of a list of numbers. It is one atom, and L is part of its node.
2. **Which `sum` it is.** Where `the sum of` is followed by the words `the items of`, it is this form. A rule named
   `items` that takes a value (18.8) stands in parentheses there: `the sum of (the items of 3) and 4`.
3. **Its value:** 0 of the items' type, plus each item in order, each sum by the type's own rule. So it is what a loop
   gives that begins with 0 and increases by each item. An overflow is refused at the item where it happens. Of an
   empty list it is 0. A list of the Float -0.0 alone gives 0.0.
4. **When compiling:** L as in 18.2; a list of truth values is `TYPE`. The type is that of the items.
5. **When running:** +1, then +1 before each addition.
6. Law: `(sum-items T M)`.

### 18.4 A value by cases

1. `Let X be A if C, B if D, otherwise E` and `Set X to A if C, B if D, otherwise E`, with any number of cases before
   `otherwise`, at least one. No comma stands behind `otherwise`. The form stands behind these two and nowhere else:
   `Set item I of L to …`, `Say …`, a value handed over, a rule's definition and a value inside another take none
   (`SYNTAX`).
2. **Its value.** The conditions are asked in order; the value of the first one that holds is worked out, else E. No
   other value and no later condition is worked out.
3. **Types.** Each condition is a truth value. All values have one type as they are written, with no promotion between
   them: 1 beside 2.5 is `TYPE`. A value may be a list. Then Let and Set go on as with any value of that type, a
   promotion by Set included.
4. **When compiling:** the parts in written order, so A before C; a condition's type is checked at that condition, and
   that a value has the first one's type at that value.
5. **When running:** the +1 of the Let or the Set; then +1 before each condition that is asked; then the value; then the
   store.
6. **The tree** (§14 item 7): one node over all its parts in written order, however many cases there are. So a hundred
   cases add one level and not a hundred. The form is no atom position (§14 item 5).
7. **The court.** X's definition rests on every condition and every value of the form. With one that reads a variable it
   is not a constant's definition for rule R10.
8. In `If P, set x to 1 if C, otherwise 2; otherwise, set x to 3.` the comma belongs to the value and the semicolon to
   the If, as §3 has it.
9. Law: `(choose T (case C A) (case D B) E)`. Where a Set promotes (item 3), T is the variable's type and each value
   stands in a promotion of its own; no condition stands in one. For the run it is the same: one promotion, behind the
   value that is taken.

### 18.5 A number as a text with N decimals

1. `E to N decimals`: a Text. E is the whole sum before it, back to `followed by`, a comparison, `and`, `or`, or the
   start of the expression. It stands wherever a part of a text stands, on both sides of a comparison too. What is
   behind a rule's `of` takes it in parentheses, if the rule takes a text. A part takes it once. A `to` that is not
   followed by a number and `decimals` is not this form.
2. No note READ-AS (§4) comes with it: E is a number and the result a text, so of two ways to read such a text at most
   one has fitting types.
3. **N** is a whole number as written, from 1 to 9; `02` is 2, as everywhere. Another whole number is `LITERAL-RANGE`;
   one with a point is `SYNTAX`. N is no atom.
4. **The digits.** E is an Int, a Fix or a Float (`TYPE` otherwise). Take the exact decimal value of E as it is stored,
   which is what `Say` prints (RUNTIME-SPEC §3), with zeros added behind it without end. Keep N digits behind the
   point; if the next digit is 5 or more, add one to the last digit kept, with its carries. That is rounding to the
   nearest, and a half goes away from zero. The text has at least one digit before the point, and N behind it.
5. **The sign.** `-` in front if E is less than zero and a digit of the result is not 0. So -0.001 to 2 decimals is
   `0.00`, and so is the Float -0.0.
6. An infinity or a NaN is refused, `NOT-FINITE`.
7. **A division of two whole numbers.** Where E's outermost construct is `A divided by B` with both Int, no exact
   division is asked for: the digits are those of the exact quotient A/B, worked out as in 4. A B of 0 is refused,
   `DIVISION-BY-ZERO`; nothing overflows. Parentheses around the whole of E change nothing (§14 item 7). Every other
   division of two whole numbers stays exact or refused (§8): one inside E, and one inside a rule that E uses.
8. **When compiling:** E, then that it is a number, then N.
9. **When running:** E as ever, and in case 7 its two operands, then +1 for the division, with `DIVISION-BY-ZERO`
   behind it; then +1 for the text, with `NOT-FINITE` behind it. No event.
10. **The tree** (§14 item 7): one node over E. Where E's outermost construct is written `A divided by B`, whatever the
    types of A and B, it is one node over A and B.
11. Law: `(decimals N E)`, and in case 7 `(quotient-decimals N A B)`.

| written | gives |
|---|---|
| `1250 divided by 100 to 2 decimals` | `12.50` |
| `2 divided by 3 to 2 decimals` | `0.67` |
| `-1 divided by 8 to 2 decimals` | `-0.13` |
| `0.125 to 2 decimals` | `0.13` |
| `2.675 to 2 decimals`, a Float | `2.67`, since 2.67499999999999982236431605997495353221893310546875 is stored |
| `7 to 1 decimals` | `7.0` |
| `the quotient of 7 by 2 to 1 decimals` | `3.0`, since `the quotient of` takes the whole sum and is a whole number |
| `1 plus 1 divided by 3 to 2 decimals` | the text compiles, and the run stops there: `INEXACT-DIVISION` |

### 18.6 A procedure with values

```
§5 To bill the item with the text name, quantity and price, do the following.
§5.1 Say name followed by ": " followed by quantity followed by " at " followed by price.
§6 Bill the item with "Coffee", quantity: 3 and price: 280.
```

1. **The definition.** From the first `with` behind the name's first word on stand the names of the values, one at
   least. With no kind written, X is a whole number; a kind holds for one name only. A `the` may stand before the kind,
   before the name, or both. `text` is read as the kind where a word that is not reserved follows it, and is a name
   elsewhere: `with text and n` names two whole numbers. A list is no value.
2. **The call** gives one value for each name, in the same order. Its name ends before the first `with` behind its first
   word. A value is a `cat` (§4): a comparison, an `and` or an `or` stands in parentheses. A call without `with` hands
   over no value.
3. **What the names hide: nothing.** A value's name is a new name, as in a Let: if it is visible already, stands twice
   in the line, is a rule's name or that of a procedure already defined, the clause is `REDECLARED`. It is seen in the
   body and nowhere else, so another clause may use the same name again. For the rest it is as a counter is: read-only
   (`LOOP-VARIABLE`), and numbered in the order of the text. It never changes a variable of the caller, and a call's
   values are worked out with what the caller sees.
4. **When compiling** (§13, phase 6). A `To` checks its place, its name, its values from left to right, then its body. A
   call checks its name (`PERFORM-BEFORE-DEFINITION`), how many values stand there (`VALUE-COUNT`, also where one side
   has none), the names of all of them (18.7), then each value and whether it fits its kind (`TYPE`; a whole number fits
   a fixed or a float and is promoted, §5).
5. **When running.** A call counts one operation. Then, for each value from left to right: +1, the value is worked out,
   a promotion included, and stored, and an event A is written with the name's number and the call's clause. Then the
   body runs. So a call with values is a call without them, with a Let of each name before the body. A refusal while a
   value is worked out names the clause of the call.
6. **The tree** (§14 item 7): each value is a child of the call's node.
7. **The court.** A call with values defines the names it hands values to. For the slice that is a definition at the
   call, and all calls of a procedure count together, as now. For rule R10 a call that hands over a written value is a
   constant's definition, like a Set. So a name is a constant as a variable is one (DOCTRINE T12): where every call
   hands it a value that reads no variable. Then a claim that can rest on the value has to name the call. Where one call
   hands over a value that reads a variable, the name is no constant and no call is asked for because of it, as after
   `Let x be 9.` and `Set x to k.` neither clause is. A call inline in an If or a loop is kept apart, as a Set there is.
   A premise may name a call with values (`given §6`); a call without values is `PREMISE-TARGET`, as before.
8. **A procedure whose name held `with`.** Since this section the name ends before `with`. Such a text is refused when
   compiling, or it is a new law, with a longer record wherever the procedure is called. Its output stays the same but
   in two cases: it prints its own law's seal, or the word now read as a value is a rule that refuses (this needs other
   capitals in the two lines, since a value's name is no rule's), and then the run stops there. A name may still begin
   with `with`. The lexer collects the names (§12), so a `To` that is refused for its values has given its name all the
   same: of a call above it nothing is refused, and the clause at fault is the `To`.
9. Law: `(procedure "bill the item" (value 3 text) (value 4 int) (value 5 int))` and `(perform 5 E E E)`. The law format
   gets a new draft.

### 18.7 Names at a call

1. A value of a call may be written `X: E`, X being the name that stands at this place in the line that begins with
   `To`, compared as spelled. Another name is `VALUE-NAME`.
2. **When it must be.** The values of a procedure fall into three groups: numbers (whole, fixed and float together),
   texts, truth values. Where a group holds two or more of them, a call names each value of that group, in the order of
   the `To` line; one that is not named is `VALUE-NAME`, and the message shows the name that belongs there.
3. **When compiling:** the names of a call are checked from left to right behind `VALUE-COUNT` and before the first
   value.
4. A name leaves no trace in the law, in the record, in the tree or in the count of operations.
5. `price: -3` hands over -3, and `price: price - 3` a variable's value less 3. In `quantity: 3 and price - 3` the
   second value has no name and is `VALUE-NAME`.
6. A rule takes one value and gets no name.

### 18.8 A rule with one value

```
§7 Define the money of amount as the quotient of amount by 100 followed by " dollars".
§8 Say the money of 1250.
```

1. **The definition.** `define X of p as E …`, with one name and its kind as in 18.6. Each Define of X has a value of
   one kind, or none of them has one; the names may differ. The name is seen in this one Define, its value and its
   proviso, and is otherwise as in 18.6 item 3. Each Define's name has a number of its own.
2. **The use.** `X of E` is a value wherever one stands. E is one value, as after `the absolute value of`:
   `the double of 3 plus 4` is (the double of 3) plus 4, and the note READ-AS (§4) says so. The note comes too where a
   rule that takes a text stands before `followed by`, and where one that takes a truth value stands before `and`, `or`
   or a comparison with a truth value. The use is one atom position, and E is read inside it, as with that phrase; in
   the tree E is a child of the use's node. In the N of `item N of X`, also behind `Set`, `Increase` and `Decrease`, a
   name outside parentheses takes no `of`: `item (the place of 7) of prices`.
3. **What a rule may read.** A rule with a value may read variables visible where it is defined; they are read when the
   rule is used, not when it is defined. Rules without a value do so too.
4. **When compiling.** A Define checks its references, its name, that its value agrees with the Defines of X before it
   (`TYPE`), the value's name, then as before. A use checks that X is a rule (a variable, or a name that is neither, is
   `UNDECLARED`), `RULE-BEFORE-DEFINITION`, then `VALUE-COUNT` where a rule that takes a value is used without one or
   the other way round, then its value and whether it fits the kind, as at a call.
5. **When running.** A use works out its value first, once, a promotion included; handing it to the Defines counts
   nothing and leaves no event. Then it goes on as in §6, so the use's own +1 comes behind its value. A refusal while
   the value is worked out names the clause that uses the rule.
6. **The court.** A Define with a value is asked for as every Define is (R10). A written value that a use hands over is a
   part of the statement that uses the rule, as the 5 of `base plus 5` is, and is not asked for by itself.
7. Law: `(define "money" (value 6 int) E …)` and `(rule "money" E)`.

### 18.9 Where they meet

| written | is |
|---|---|
| `For each price in prices, bill the item with "x", quantity: 1 and price: price.` | one call for each item; the first `price` of the last value is the value's name, the second the loop's item |
| `Bill the item with "x", quantity: the sum of 1 and 2 and price: 3.` | quantity 3 and price 3; the first `and` belongs to the sum |
| `Say the tax of amount to 2 decimals.` | (the tax of amount) to 2 decimals, so `tax` has to give a number |
| `Say the sum of the items of xs to 2 decimals.` | the sum of the list, with 2 decimals |
| `Let fee be the money of 3 if vip, otherwise "none".` | a case may use a rule |
| `Let ys be the list 1, 2 if ok, otherwise the list 4.` | the list of 1 and 2 if ok: the list goes on over its comma (§4) |
| `Bill the item with "x", quantity: 1 if vip, otherwise 2 and price: 3.` | `SYNTAX`: write a Let with the cases first |

### 18.10 What a reader may trip over

- **An `If` is no inline statement** (§3): `For each x in xs, if x is 3, say x.` is `SYNTAX`. Write the loop with a
  block.
- `INEXACT-DIVISION`, `DIVISION-BY-ZERO` and `NOT-FINITE` stop the run at the clause. The text itself compiles.
- A rule's name is one word, also with a value; only a procedure's name may have several.
- `""` is the text with nothing in it. `a list of 0 copies of 0` is a list with no item; a count below 0 stops the run,
  `NEGATIVE-LENGTH`.
- `x to 1 decimals`: the word is `decimals` for 1 as well.
- `Let fee be 0 if vip, otherwise 2.50.` is `TYPE`. Write `0.0 if vip`.
- In `For each price in prices, increase total by price` nothing is stored back: price is read-only.
- **A division inside a rule stays exact.** With `Define the average of n as total divided by n`, the text `the average
  of 3 to 2 decimals` stops the run, `INEXACT-DIVISION`, unless 3 divides the total. `total divided by 3 to 2 decimals`
  is rounded. A rule that is to be printed gives the text itself: `Define the average of n as total divided by n to 2
  decimals`.
- **What stands around a division decides whether it has to be exact.** `-7 divided by 9 to 2 decimals` is -0.78; `-(7
  divided by 9) to 2 decimals` stops the run, `INEXACT-DIVISION`.
- **Two roundings.** `4.5 rounded to an integer` is 4, a half to the even number; the Fix `0.45 to 1 decimals` is 0.4,
  since what is stored lies just below the half. (The Float 0.45 is stored just above it and gives 0.5.) For money count
  in whole cents and divide: `45 divided by 100 to 1 decimals` is 0.5.
- **What stands before `if` is one value, all of it.** `Let s be "Total: " followed by "paid" if ok, otherwise "open".`
  gives `Total: paid`, or else `open` without `Total: `. `10 plus 5 if vip, otherwise 0` is 15 or 0. For a part of a
  value write a Let with the cases first.
- `with the fixed width and height`: the height is a whole number. Each name has its own kind.
- A list that is written out goes on over the next comma or `and`. Put it in parentheses if more follows.
- `the sum of the items of xs and 3` is `TYPE`: write `the sum of the items of xs plus 3`.
- A rule with a value looks like a function of it. It is not one if it reads a variable (18.8 item 3).

### 18.11 Left out

A procedure that gives a value back, a rule with two values, lists as values, recursion, rows of data, a list of texts.
The library mode is not started by this section: nothing is exported, and nothing can be called from outside a text.

### 18.12 How it was made, and what came before it

The clean-room twin had this section before the reference did (`twin/NOTES-5.md`). Its 222 cases (`twin/probes5/`) were
worked by hand from this text, and the reference meets them all, their event records included. The digits of 18.5 are
held by a file of their own (`vectors/runtime-vectors-places.txt`, RUNTIME-SPEC §2b) and by a second derivation. Two
readers of one text can share a mistake, so each implementation is also held to itself: random programs that say a form
and, a second time, the older sentences that it equals (`twin/same5.py`, `tests/said_twice.py`). Compiler testing calls
this metamorphic testing. Forms that only refuse, and the values that a law cannot reach, are not covered by it. The
random laws and the 222 cases run on the generated programs too (`tests/backends_many.py`), the cases in every
self-test.

None of the forms is new to programming:
- **18.1, 18.2.** Loops over the items of a collection are at least as old as CLU's iterators. Python's `for` reads the
  list as it changes, and its tutorial advises to loop over a copy where the loop changes it. Java's collections stop
  such a loop with an exception when they notice it. Swift's arrays are values, so its loop goes over a copy, as here.
- **18.3.** Python has `sum`. For Floats its result is not that of the loop: since 3.12 it makes up for the additions'
  rounding errors. Here the sum is the loop's, addition by addition.
- **18.4.** McCarthy's conditional expression, ALGOL 60's `if … then … else` in an expression, and `CASE` in SQL, which
  gives NULL where no case holds and no `ELSE` stands. Here `otherwise` has to stand. People do leave it out: of 39 who
  told an assistant such cases in words, 56 percent did so at least once (Radensky, Li and Myers, VL/HCC 2018). That
  the value before `if` takes all that stands there is Python's rule too, and a trap there: a published checker has a
  rule for it (Semgrep, `improper-list-concat`).
- **18.5.** COBOL's `ROUNDED`, by custom a half away from zero, on decimals. The euro was introduced with the same order
  of work: the rates are not rounded, an amount turned into euros is rounded once, at the end, and an exact half goes up
  (Council Regulation (EC) No 1103/97, Articles 4 and 5). The `printf` of a good C library rounds the exact value of a
  binary64, as here, but a half to the even digit. Libraries have changed their digits: Java's `HALF_UP` in version 8,
  Microsoft's C library for exact halves in 2020, Rust's `{:.0}` of 0.5 in 2022. A zero without a minus sign is Python's
  option `z` (PEP 682, 3.11); C++20 was offered the same and did not take it (P1496).
- **18.6, 18.8.** Parameters. English-like languages have them in the sentence as well: AppleScript's handlers take
  labelled ones, with labels of the writer's own behind `given`, and Inform 7 writes a value's name and its kind into
  the phrase, `To admire (item - an object)`. That a kind may be left out and then means a whole number is Fortran's old
  idea of a type by default, with one default in place of its rule on first letters. That a name is a constant where
  every call hands it one is the usual definition in compilers (Callahan, Cooper, Kennedy and Torczon, PLDI 1986).
- **18.7.** Ada's named association may be used at a call, and Swift's labels must be. Here a name must stand only where
  two values could be swapped without a type noticing it. clang-tidy warns of such neighbours in C++ by nearly the same
  test (`bugprone-easily-swappable-parameters`) and advises types of their own. That such swaps happen, and that the
  names give them away, is what Rice et al. measured on Java code (*Detecting Argument Selection Defects*, OOPSLA 2017).

## 19. Amendments v0.8 (2026-12-29): rows of data, and the characters of a text

Status: by the owner's rulings NC-5 (a) and NC-7 (a) of 2026-12-29; in force from the merge that brought this section
into the file.

One sentence is added, a loop over rows of written data (19.1), and three forms that take the name of a list take the
name of a text too (19.2). No word becomes reserved and no code is new. Each text that uses one of them was refused
before, `SYNTAX` or `TYPE`, so no text that was accepted before changes its meaning, and its law keeps its bytes. Where
§3, §4, §5, §7, §11 items 11, 32 and 44, §13, §14 and §18 name fewer forms or say otherwise, this section holds.
(18.11 lists rows of data among what was left out there.)

```
For each X ("," X)* ["and" X] of the rows R ("," R)* ["and" R], do the following   ·   the same, S          19.1
    R      := "(" v ("," v)* ")"
    v      := [["the"] X ":"] (["-"] num | str | "true" | "false")
the length of T   ·   item I of T   ·   For each X in T, do the following   ·   For each X in T, S          19.2
```

`X` and `T` are identifiers (with `the` before them where §11 item 26 allows it), `S` is an inline statement and `I` a
value as in §4. `rows` is no reserved word: in this place it is read in either case, and elsewhere it is a name.

### 19.1 A loop over rows of data

```
§1 For each day and hour of the rows ("Mo", 9), ("Tu", 14) and ("We", 9), say day followed by " " followed by hour.
§2 For each name, count and price of the rows ("Tea", count: 2, price: 240) and ("Rye", count: 1, price: 95), do the
   following.
§2.1 Say name followed by ": " followed by count times price.
```

(§2 stands on two lines here only for the width of this page: a clause is one line.)

1. **The form.** At least one name and one row stand there. What follows the first name decides: `from` begins the
   bounds of §3, `in` a list or a text (18.2, 19.2), and anything else has to go on to `of the rows`. A row stands in
   parentheses, also with one value. A comma behind a row goes on to the next row if `(` follows it, and to the body
   otherwise. The `and` before the last name and the one before the last row may be left out: `(1), (2), (3), say x` has
   three rows. The body is a block or one inline statement S, as in 18.1, so the first form must have children and the
   second none.
2. **A value is written out:** a number with or without one `-`, a text, `true` or `false`. No name, no sum and no
   parentheses stand there (`SYNTAX`).
3. **Names in a row** are asked for as at a call (18.7). A value may be written `X: v`, X being the name at that place
   in the head, compared as spelled (§14 item 11); another name is `VALUE-NAME`. The names of the head fall into three
   groups, each by the value that stands for it in the first row: numbers (whole, fixed and float together), texts, and
   truth values. Where a group holds two or more of them, every row names each value of that group; one that is not
   named is `VALUE-NAME`. A name in a row leaves no trace in the law, in the record, in the tree or in the count of
   operations.
4. **The types.** A name has the type of its value in the first row, and each value under it has that type as it is
   written. Nothing is promoted: 1 beside 2.5 is `TYPE`, as in 18.4.
5. **The names** are as a counter is: numbered in the order of the text, each a new name (`REDECLARED`, also where it
   stands twice in the head), read-only (`LOOP-VARIABLE`), and seen in the body only.
6. **When compiling** (§13, phase 6): the loop's place (`LOOP-NESTING`); the names, from left to right; then the rows,
   from left to right; then S or the block. For each row: how many values stand there, which has to be the number of
   the names (`VALUE-COUNT`); then what item 3 asks, for each value from left to right; then the values from left to
   right, each with its own check (`LITERAL-RANGE`) and then its type. Behind the last row: more than 2^24 rows are
   `LITERAL-RANGE`, as the items of a list are (§17 item 3).
7. **When running:** +1 for the loop. Then for each row in order: for each of its values from left to right, +1, the
   value is worked out, it is stored under its name, and an event A is written with the name's number and the loop's
   clause; then the body runs. A `-` is the negation of §7 and counts as such, so `-3` counts one operation more than
   `3`. With one name, no `-`, and values that a list can hold, the loop counts and records what the loop of 18.2 does
   over a list of these values.
8. **The tree** (§14 item 7): one node over the values of all rows in written order, and S behind them. A value with a
   `-` is two nodes. A row's parentheses are no nesting of an expression.
9. **The court.** The loop defines its names, from written values. So each name is a constant for rule R10, and a claim
   that can rest on the value of one has to name the loop, as it has to name a call that hands over a written value
   (18.6 item 7); else the court lists the loop as an undeclared dependency. A premise may name the loop (`given §1`); a
   loop with bounds and one over a list or a text stay `PREMISE-TARGET`. A premise names a clause and not a part of it:
   with the second form it names what S sets too.
10. Law: `(for-rows ((V Y) (V Y)) ((row E E) (row E E)))`, with S behind the rows as in `(for-in V M S)`: V the number
    of a name, Y its type, E the law of a value. `-3` is `(neg int (lit int 3))`, as everywhere.

### 19.2 A text is read as the list of its characters

1. **A character** is one Unicode scalar value: what one UTF-8 sequence stands for. A character is a Text. Nothing but
   UTF-8 decides where one ends, so a law's answer does not hang on the version of a table.
2. `the length of T`, T the name of a Text: how many characters it has, an Int. The empty text has 0.
3. `item I of T`: the I-th character, a Text. Unless 1 ≤ I ≤ the length, the run stops there: `INDEX-OUT-OF-RANGE`. The
   text compiles, also where I and T are written out.
4. `For each X in T, …`: X is each character in order, a Text. The loop goes over the text as it was when the loop
   began, and the body may set T. For the rest it is the loop of 18.2.
5. **Only reading.** `Set item I of T`, `Increase item I of T`, `Decrease item I of T`, `Append E to T`, `Remove the
   last item of T` and `the sum of the items of T` stay refused, and as before: with `TYPE`, but the first three with
   `LOOP-VARIABLE` where T is read-only (§11 item 29). A text is built with `followed by`.
6. T is a name, as a list's is there: a variable, a value handed over (18.6, 18.8), a loop's name or a row's.
   `the length of "abc"`, `item 1 of "abc"` and `For each x in "abc"` are `SYNTAX`: name the text with a Let first.
7. **When compiling, when running, in the tree, for the court and in the law** each of the three is what it is for a
   list: the same order of checks, the same counts and events, `(length M)`, `(item M I)` and `(for-in V M)`. The law's
   line does not say whether M is a list or a text; the clause that gives M its value does.

| T | its length | `item 2 of T` |
|---|---|---|
| `"Tea"` | 3 | `e` |
| `"¢ 5"` | 3 | a space |
| `"né"`, the é one character (U+00E9) | 2 | `é` |
| `"né"`, the é typed as `e` and U+0301 | 3 | `e` |

### 19.3 What a reader may trip over

- `For each x of the rows (1, 2), say x.` is `VALUE-COUNT`: that is one row with two values. Two rows are `(1) and
  (2)`.
- `(1,000)` is `VALUE-COUNT` too: a number has no comma, so that is a row with the values 1 and 0. A date is no value
  either: `(2026-12-29)` is `SYNTAX`, and `("2026-12-29")` is a text.
- `(1) and (2.5)` is `TYPE`: write `(1.0) and (2.5)`. That holds after `Decimals are floats.` too.
- The comma goes in front of the next row or of the body, never in front of `and`: `(1), (2) and (3), say x`.
- Values that are worked out do not go into a row. Write a call for each (18.6), or a list for each column.
- `For each x and y in xs` is `SYNTAX`: a list gives one name, rows give several.
- `For each count and weight of the rows (3, 2.5), …` is `VALUE-NAME`: a whole number and a fixed are both numbers.
- Some words that one wants over a column are reserved (§2), so the head is `SYNTAX`: `value`, `times`, `sum`, `item`,
  `length`, `part`, `last`. `name`, `count` and `price` are free.
- `the length of n` for a number is `TYPE`. How many characters it prints: `Let s be "" followed by n`, then `the
  length of s`.
- A digit in a text is a text. With `Let t be "305"`, `item 1 of t` is `"3"` and not 3, and no form turns a text into a
  number.
- Nothing counts from the end: `item -1 of t` stops the run, `INDEX-OUT-OF-RANGE`. The last one is `item (the length of
  t) of t`.
- **What people call a letter can be more than one character:** an accent typed apart, a flag, a family emoji. Such a
  text counts more than a reader sees. The compiler records a LITERAL-NOT-NFC note where a literal is not in NFC.
- How many characters a text has does not say how wide it is on a screen: some take two places there, some none.
- `item I of T` counts one operation, but a program looks for the I-th character from the front. To see all of them
  take the loop.

### 19.4 Left out

Rows with a name of their own, rows worked out while running, one row picked by its number, sorting. Of a text: capital
and small letters, searching, cutting out more than one character at once, reading it as a number, lists of texts.

### 19.5 What came before it

Neither is new to programming.
- **Rows.** Python takes a tuple apart in the head of a `for`. Inform 7 repeats through a table and uses the names of
  its columns in the body. Gherkin runs a scenario once for each row of its examples. BASIC's `DATA` lines are the
  oldest of these.
- **Characters.** Python's `for` goes through a text by code points and Rust's `chars` by scalar values, as here; Go's
  `range` too. Swift and Raku count the signs that a reader sees, which needs Unicode's tables, and these change from
  version to version. Inform 7 has `number of characters in` and `character number 1 in`.

## 10. What the canonical text is

The door ([`src/orlog/canon.py`](src/orlog/canon.py)) maps raw bytes to canonical text and records every action as
REPAIR, NOTE or REFUSE:
- **Never changed:** text-literal contents.
- **Repaired outside literals:** the blanks named in §12's table (the tab, NBSP and 15 others), line terminators, the
  BOM, and trailing spaces and blank lines. In code alone: the typographic variants of that table (curly delimiters and
  apostrophes, two hyphens, U+2212, U+00D7, U+00F7, ≤ ≥ ≠), which a Note and a Title keep. In free text alone: NFC
  (§12).
- **Noted, the bytes kept:** in a text literal, a joiner, text that is not in NFC, a blank other than U+0020
  (SPACE-IN-LITERAL), and a character that shows nothing of its own, such as a variation selector
  (INVISIBLE-IN-LITERAL); in free text, a joiner.
- **Repaired, and noted too:** a U+201C that closes a literal another U+201C opened, as in a quotation inside curly
  quotes (§12 reads it so): LEFT-QUOTE-CLOSES.
- **Refused:** bytes that are not UTF-8, bidi controls, control characters, invisible characters, and in code non-ASCII
  letters and ambiguous dashes (§12's table names them all).
- The door is meant to be a retraction, canonical text passing through unchanged. That is DECLARED: the self-test
  checks idempotence on texts that needed repairs, and the red team's fuzz found no counterexample in 60,000 lines
  (`evidence/doorfuzz-60000-5.txt`).

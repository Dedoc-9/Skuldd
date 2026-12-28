# §17 probes: expected outcomes and their working

Written by the clean-room twin's author from SPEC.md alone. Every expectation was worked before the twin ran on the probe; the working stands with it. `python twin/probe_run.py --check --dir probes4` checks the twin against them, `--alts` the other readings. `expected.json` holds the same for a machine. The edge of the bound of 2^24 is in `twin/bound4.py`, with a small bound. The open points are in `twin/NOTES-4.md`.

- **refused CODE** is a compile refusal, so there is no receipt.
- Otherwise: the receipt lines that do not depend on the law's seal. How runs are counted stands at the head of `twin/make_probes4.py`.
- **basis** is the section that decides; cases that an older section decides stand here as neighbours, so that §17 is seen to change nothing beside it.

## Item 1: a claim's parts stand in their written order

### c1-by-then-given

§17's own example, in the right order.

```
§1 Let x be 1.
§2 We claim that x is 1.
§3 We claim that x is 1, by the owner, given §2.
```

- expected: `status COMPLETED`, no output, `events 3`, `ops 5`, `claim 0 2 1 1 1 0 0`, `claim 1 3 1 1 1 0 0`
- basis: §17 (§17 item 1)
- working: Let 1; each claim 1 and its comparison 1: 1+2+2 = 5. Events A, C, C. No certificate: ref 0 0.

### c1-given-then-by

§17's own example, in the wrong order.

```
§1 Let x be 1.
§2 We claim that x is 1.
§3 We claim that x is 1, given §2, by the owner.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1)
- working: after the `given` with its references the statement should end; `, by` is left over.

### c1-two-givens

§17's own example of a second `given`.

```
§1 We claim that true.
§2 We claim that true.
§3 We claim that true, given §1, given §2.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1)
- working: a `,` goes on with the references only before a reference (§11 item 23); `given` is none, so `, given §2` is left over.

### c1-given-and

The same claim as §17 rewrites it.

```
§1 We claim that true.
§2 We claim that true.
§3 We claim that true, given §1 and §2.
```

- expected: `status COMPLETED`, no output, `events 3`, `ops 3`, `claim 0 1 1 1 0 0 0`, `claim 1 2 1 1 0 0 0`, `claim 2 3 1 1 0 0 0`
- basis: §17 (§17 item 1)
- working: three claims at 1 each, `true` costs 0; events C, C, C.

### c1-given-commas

Three references behind one `given`, commas alone.

```
§1 We claim that true.
§2 We claim that true.
§3 We claim that true.
§4 We claim that true, by computation, given §1, §2, §3.
```

- expected: `status COMPLETED`, no output, `events 4`, `ops 4`, `claim 0 1 1 1 0 0 0`, `claim 1 2 1 1 0 0 0`, `claim 2 3 1 1 0 0 0`, `claim 3 4 1 1 0 0 0`
- basis: §17 (§17 item 1, §11 item 23)
- working: §11 item 23: `§a(, §b)*( and §c)?`, the last part may be absent. Four claims at 1.

### c1-given-commas-and

Three references behind one `given`, after a theorem.

```
§1 We claim that true.
§2 We claim that true.
§3 We claim that true.
§4 We claim that true, by the theorem "t", given §1, §2 and §3.
```

- expected: `status COMPLETED`, no output, `events 4`, `ops 4`, `claim 0 1 1 1 0 0 0`, `claim 1 2 1 1 0 0 0`, `claim 2 3 1 1 0 0 0`, `claim 3 4 1 1 0 0 0`
- basis: §17 (§17 item 1, §11 item 23)
- working: four claims at 1; a theorem has no reference: 0 0.

### c1-given-and-given

A second `given` joined by `and`.

```
§1 We claim that true.
§2 We claim that true, given §1 and given §1.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1)
- working: after `and` a reference must stand.

### c1-given-and-and

Two `and`s in one list of references.

```
§1 We claim that true.
§2 We claim that true, given §1 and §1 and §1.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §11 item 23)
- working: `and §c` ends the list; the second `and` is left over.

### c1-given-comma-and

A comma before the `and` of the references.

```
§1 We claim that true.
§2 We claim that true, given §1, and §1.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §11 item 23)
- working: the form has `, §b` or ` and §c`, no `, and §c`.

### c1-second-by

A second `by`, the fault §17 compares the others with.

```
§1 We claim that true, by the owner, by computation.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1)
- working: at most one `by`.

### c1-agreement-then-given

`and` in the agreement, and again in the `given`.

```
§1 We claim that true.
§2 We claim that true.
§3 We claim that true, by agreement of §1 and §2, given §1 and §2.
```

- expected: `status COMPLETED`, no output, `events 3`, `ops 3`, `claim 0 1 1 1 0 0 0`, `claim 1 2 1 1 0 0 0`, `claim 2 3 1 1 0 0 0`
- basis: §17 (§17 item 1)
- working: the agreement takes exactly two references, then `, given` with two. Agreement: ref 0 0 (§11 item 31).

### c1-parts-inside-a-name

`given` and `by` inside the theorem's name are no parts.

```
§1 Let x be 1.
§2 We claim that true.
§3 We claim that x is 1, by the certificate of §1 under the theorem "t, given §9, by the owner", given §2.
```

- expected: `status COMPLETED`, no output, `events 3`, `ops 4`, `claim 0 2 1 1 0 0 0`, `claim 1 3 1 1 1 1 1`
- basis: §17 (§17 item 1, §2)
- working: the name is one token. Let 1, claim 1, claim 1 + comparison 1 = 4; events A, C, C. The certificate's clause is §1 (id 1), whose counter is its Let's 1.

### c1-inline-if-wrong-order

A claim inside an If, parts exchanged.

```
§1 We claim that true.
§2 If true, we claim that true, given §1, by the owner.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §3)
- working: the claim form is the same inline (§3).

### c1-inline-else-right-order

A claim in the inline otherwise, parts in order.

```
§1 We claim that true.
§2 If false, say 1; otherwise, we claim that true, by the owner, given §1.
```

- expected: `status COMPLETED`, no output, `events 2`, `ops 3`, `claim 0 1 1 1 0 0 0`, `claim 1 2 1 1 0 0 0`
- basis: §17 (§17 item 1, §3)
- working: claim 1; the If's arm 1 (false), the otherwise adds none, the claim 1: 3. Events C, C.

### c1-inline-then-right-order

The claim's `given` ends at the `;`.

```
§1 We claim that true.
§2 If true, we claim that true, by the owner, given §1; otherwise, say 1.
```

- expected: `status COMPLETED`, no output, `events 2`, `ops 3`, `claim 0 1 1 1 0 0 0`, `claim 1 2 1 1 0 0 0`
- basis: §17 (§17 item 1, §3)
- working: claim 1; arm 1 (true); claim 1. Events C, C; nothing said.

### c1-otherwise-wrong-order

A claim inline in an Otherwise clause, parts exchanged.

```
§1 If false, say 1.
§2 Otherwise, we claim that true, given §3, by computation.
§3 We claim that true.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §3)
- working: `by` after `given`, though `by computation` says no more than the default.

### c1-procedure-wrong-order

The wrong order in a procedure that nothing performs.

```
§1 To go, do the following.
§1.1 We claim that true, given §1.1, by the owner.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1)
- working: a compile refusal does not ask whether the clause runs.

### c1-order-before-shape

Clause 1 has no block (phase 4), clause 2 the wrong order (phase 3).

```
§1 If true, do the following.
§2 We claim that true, given §2, by the owner.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §13 G3)
- working: SYNTAX is phase 3, over all clauses, before EMPTY-BLOCK.

### c1-order-before-static

UNDECLARED in clause 1, UNKNOWN-CLAUSE in the misordered claim itself.

```
§1 Let x be y.
§2 We claim that true, given §9, by the owner.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §13 G3)
- working: phase 3 before phase 6.

### c1-lex-before-order

The misordered claim holds an unreadable character behind the fault.

```
§1 We claim that true, given §1, by the owner @.
```

- expected: refused **LEX**
- basis: §13 (§17 item 1, §13 phase 3)
- working: the clause is read into tokens whole first.

### c1-nesting-before-order

The condition is nested too deep, the parts behind it exchanged.

```
§1 We claim that ((((((((((((((((((((((((true)))))))))))))))))))))))), given §1, by the owner.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §13 (§17 item 1, §13 phase 3)
- working: 24 parentheses and `true` count 25, over 24, met in the condition, left of the `by`.

### c1-order-before-later-nesting

The parts exchanged in the first arm, nesting in the second.

```
§1 If true, we claim that true, given §1, by the owner; otherwise, say ((((((((((((((((((((((((true)))))))))))))))))))))))).
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §13 phase 3)
- working: read left to right, the left-over `, by` comes first: after the first arm only `;` or the end may stand.

### c1-tree-62-right-order

A claim whose tree is just deep enough, parts in order.

```
§1 We claim that 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 pl … 1 plus 1 plus 1 plus 1 plus 1 is 62, by the owner, given §1.
```

- expected: `status COMPLETED`, no output, `events 1`, `ops 63`, `claim 0 1 1 1 62 0 0`
- basis: §13 (§13 phase 3)
- working: the claim is level 1, the comparison 2, 62 terms joined by `plus` are 62 levels: 64, allowed. Claim 1, 61 additions, 1 comparison: 63, the claim's cost 62.

### c1-tree-63-right-order

One term more.

```
§1 We claim that 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 pl … 1 plus 1 plus 1 plus 1 plus 1 is 63, by the owner, given §1.
```

- expected: refused **EXPRESSION-DEPTH**
- basis: §13 (§13 phase 3)
- working: 65 levels.

### c1-order-before-tree

The same text with the parts exchanged.

```
§1 We claim that 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 plus 1 pl … 1 plus 1 plus 1 plus 1 plus 1 is 63, given §1, by the owner.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §13 phase 3)
- working: the tree's depth is checked after the parse, and the parse meets the `by`.

### c1-order-before-unknown-call

One clause: an unknown procedure left, the wrong order right.

```
§1 If true, fly; otherwise, we claim that true, given §1, by the owner.
```

- expected: refused **SYNTAX**
- basis: §17 (§17 item 1, §13 phase 3)
- working: UNKNOWN-PROCEDURE is reported only once the whole clause has parsed.

## Item 2: a certificate does not name a clause that holds the claim

### c2-for-holds

A claim in a For names the For.

```
§1 For each i from 1 to 2, do the following.
§1.1 We claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: §1.1 stands below §1.

### c2-while-holds

A claim in a While names the While.

```
§1 Let n be 0.
§2 While n is less than 2, at most 5 times, do the following.
§2.1 Increase n by 1.
§2.2 We claim that true, by the certificate of §2.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: §2.2 stands below §2.

### c2-after-the-while

The same claim behind the While.

```
§1 Let n be 0.
§2 While n is less than 2, at most 5 times, do the following.
§2.1 Increase n by 1.
§3 We claim that n is 2, by the certificate of §2.
```

- expected: `status COMPLETED`, no output, `events 4`, `ops 13`, `claim 0 4 1 1 1 2 10`
- basis: §17 (§17 item 2, §7)
- working: Let 1. While: three tests at 1+1, two Increases at 1+1: 10, its counter. Claim 1+1. Sum 13. Events A, A, A, C. Clause ids: §1 1, §2 2, §2.1 3, §3 4.

### c2-earlier-in-the-block

An earlier clause of the same block is a target.

```
§1 For each i from 1 to 2, do the following.
§1.1 Let y be i plus 1.
§1.2 We claim that y is greater than i, by the certificate of §1.1.
```

- expected: `status COMPLETED`, no output, `events 6`, `ops 11`, `claim 0 3 2 2 2 2 4`
- basis: §17 (§17 item 2, §7)
- working: For 1; a turn: 1, the Let 1+1, the claim 1+1: 5; 1+10 = 11. Events a turn A, A, C. Two evaluations of cost 1; the Let's counter is 2 at the first and 4 at the second, and the line keeps the later.

### c2-if-holds

A claim in an If's block names the If.

```
§1 If true, do the following.
§1.1 We claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: below it.

### c2-unless-holds

A claim in an Unless's block names the Unless.

```
§1 Unless false, do the following.
§1.1 We claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: below it.

### c2-three-levels-up

The clause that holds it stands three levels up.

```
§1 For each i from 1 to 1, do the following.
§1.1 If true, do the following.
§1.1.1 Unless false, do the following.
§1.1.1.1 We claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: "at any depth".

### c2-inline-in-an-if-below

The claim stands inline in an If inside the For.

```
§1 For each i from 1 to 1, do the following.
§1.1 If i is 1, we claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2, §11 item 18)
- working: the claim's own clause is §1.1, below §1.

### c2-else-inline

A claim inline in the Otherwise names the If that absorbed it.

```
§1 If false, say 1.
§2 Otherwise, we claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: §2 is absorbed by §1 and is the claim's own clause.

### c2-else-block

The same with the claim in the Otherwise's block.

```
§1 If false, say 1.
§2 Otherwise, do the following.
§2.1 We claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: §2 is absorbed by §1 and holds §2.1.

### c2-else-block-deep

The same, two levels deeper.

```
§1 If false, say 1.
§2 Otherwise, do the following.
§2.1 For each i from 1 to 1, do the following.
§2.1.1 If true, we claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: §2 holds §2.1.1, at any depth.

### c2-else-if-inline

A claim inline in an else-if arm names the If.

```
§1 If false, say 1.
§2 Otherwise, if true, we claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: an else-if arm is an Otherwise clause that §1 absorbed (§3).

### c2-third-arm

A claim in the third arm names the head of the chain.

```
§1 If false, say 1.
§2 Otherwise, if false, say 2.
§3 Otherwise, we claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: §1 absorbed §2 and §3.

### c2-unless-else-inline

A claim inline in the Otherwise of an Unless.

```
§1 Unless true, say 1.
§2 Otherwise, we claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: "An If, or an Unless".

### c2-unless-else-block

A claim in the block of the Otherwise of an Unless.

```
§1 Unless true, say 1.
§2 Otherwise, do the following.
§2.1 We claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: "An If, or an Unless", and the Otherwise holds it.

### c2-names-its-otherwise

A claim in an Otherwise's block names that Otherwise.

```
§1 If false, say 1.
§2 Otherwise, do the following.
§2.1 We claim that true, by the certificate of §2.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §11 (§11 item 30)
- working: an absorbed clause was no target before §17 either.

### c2-the-chain-beside

Two Ifs; the claim in the second one's Otherwise names the first.

```
§1 If false, say 1.
§2 If false, say 2.
§3 Otherwise, we claim that true, by the certificate of §1.
```

- expected: `status COMPLETED`, no output, `events 1`, `ops 3`, `claim 0 3 1 1 0 1 1`
- basis: §17 (§17 item 2, §3)
- working: §3 attaches to §2, the sibling just before it, so §1 did not absorb it. §1: 1; §2's arm 1; the claim 1. §1's counter 1.

### c2-the-chain-beside-unless

An If, an Unless with a block, and the claim in the Unless's Otherwise.

```
§1 If true, say 1.
§2 Unless true, do the following.
§2.1 Say 2.
§3 Otherwise, do the following.
§3.1 We claim that true, by the certificate of §1.
```

- expected: `status COMPLETED`, output `1\n`, `events 2`, `ops 5`, `claim 0 5 1 1 0 1 2`
- basis: §17 (§17 item 2, §3)
- working: §1: arm 1, Say 1: counter 2. §2's arm 1, its not 1 (§11 item 15): not true = false. The Otherwise adds none; the claim 1. 2+2+1 = 5. Events S, C. Clause ids: §2.1 3, §3 4, §3.1 5.

### c2-behind-the-chain

A claim behind a chain names its head.

```
§1 If false, say 1.
§2 Otherwise, say 2.
§3 We claim that true, by the certificate of §1.
```

- expected: `status COMPLETED`, output `2\n`, `events 2`, `ops 3`, `claim 0 3 1 1 0 1 2`
- basis: §17 (§17 item 2, §7)
- working: §1's arm 1, the Otherwise's Say 1: the chain is one statement, its counter 2. The claim 1. Events S, C.

### c2-inside-an-earlier-arm

A claim in the Otherwise names a clause in the first arm, which did not run.

```
§1 If false, do the following.
§1.1 Let y be 1.
§2 Otherwise, we claim that true, by the certificate of §1.1.
```

- expected: `status COMPLETED`, no output, `events 1`, `ops 2`, `claim 0 3 1 1 0 2 0`
- basis: §17 (§17 item 2)
- working: §17 names this target as allowed. Arm 1, claim 1; the Let never ran, its counter is 0.

### c2-earlier-arm-earlier-turn

The same in a loop: the first arm ran a turn before.

```
§1 For each i from 1 to 2, do the following.
§1.1 If i is 1, do the following.
§1.1.1 Let y be i times 2.
§1.2 Otherwise, we claim that true, by the certificate of §1.1.1.
```

- expected: `status COMPLETED`, no output, `events 4`, `ops 10`, `claim 0 4 1 1 0 3 2`
- basis: §17 (§17 item 2, §7)
- working: For 1. Turn 1: 1, arm 1+1, Let 1+1: 5. Turn 2: 1, arm 1+1, claim 1: 4. Sum 10. Events A, A, A, C. The Let (id 3) has 2.

### c2-chain-in-an-earlier-arm

The target is itself an If with an Otherwise, inside the first arm.

```
§1 If false, do the following.
§1.1 If true, say 1.
§1.2 Otherwise, say 2.
§2 Otherwise, we claim that true, by the certificate of §1.1.
```

- expected: `status COMPLETED`, no output, `events 1`, `ops 2`, `claim 0 4 1 1 0 2 0`
- basis: §17 (§17 item 2)
- working: §1.1 absorbed §1.2, which is not the claim's clause and does not hold it. Arm 1, claim 1; §1.1 never ran: 0.

### c2-earlier-in-the-otherwise

An earlier clause of the Otherwise's own block.

```
§1 If false, say 1.
§2 Otherwise, do the following.
§2.1 Let y be 1 plus 1.
§2.2 We claim that y is 2, by the certificate of §2.1.
```

- expected: `status COMPLETED`, no output, `events 2`, `ops 5`, `claim 0 4 1 1 1 3 2`
- basis: §17 (§17 item 2)
- working: arm 1; Let 1+1; claim 1+1. Events A, C. The Let (id 3) has 2.

### c2-target-holds-another

The target holds a claim, but not this one.

```
§1 For each i from 1 to 2, do the following.
§1.1 We claim that true.
§2 We claim that true, by the certificate of §1.
```

- expected: `status COMPLETED`, no output, `events 5`, `ops 6`, `claim 0 2 2 2 0 0 0`, `claim 1 3 1 1 0 1 5`
- basis: §17 (§17 item 2)
- working: For 1, a turn 1 and its claim 1: 5, the counter. The claim 1. Events A, C, A, C, C.

### c2-target-has-inline-claim

The target is an If with another claim inline.

```
§1 If true, we claim that true.
§2 We claim that true, by the certificate of §1.
```

- expected: `status COMPLETED`, no output, `events 2`, `ops 3`, `claim 0 1 1 1 0 0 0`, `claim 1 2 1 1 0 1 2`
- basis: §17 (§17 item 2, §11 item 30)
- working: an If is not a claim clause (its own statement is an If, §11 item 32). Arm 1, claim 1: counter 2; claim 1.

### c2-agreement-of-the-holder

An agreement may name the For that holds the claim.

```
§1 For each i from 1 to 1, do the following.
§1.1 We claim that true, by agreement of §1 and §1.
```

- expected: `status COMPLETED`, no output, `events 2`, `ops 3`, `claim 0 2 1 1 0 0 0`
- basis: §17 (§17 item 2, §11 item 31)
- working: §17 speaks of certificates only. For 1, turn 1, claim 1. Events A, C.

### c2-procedure-loop-holds

A loop inside a procedure holds the claim.

```
§1 To go, do the following.
§1.1 For each i from 1 to 1, do the following.
§1.1.1 We claim that true, by the certificate of §1.1.
§2 Go.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2)
- working: §1.1.1 stands below §1.1.

### c2-procedure-earlier

An earlier clause of the same procedure, performed twice.

```
§1 To go, do the following.
§1.1 Let y be 1 plus 1.
§1.2 We claim that y is 2, by the certificate of §1.1.
§2 Go.
§3 Go.
```

- expected: `status COMPLETED`, no output, `events 4`, `ops 10`, `claim 0 3 2 2 2 2 4`
- basis: §17 (§17 item 2, §11 item 30)
- working: a call: 1, Let 1+1, claim 1+1: 5; twice 10. Events A, C, A, C. The Let's counter is 4 at the second evaluation.

### c2-procedure-called-in-a-loop

A claim in a procedure names a clause before the procedure; a loop calls it.

```
§1 Let x be 1.
§2 To go, do the following.
§2.1 We claim that x is 1, by the certificate of §1.
§3 For each i from 1 to 2, do the following.
§3.1 Go.
```

- expected: `status COMPLETED`, no output, `events 5`, `ops 10`, `claim 0 3 2 2 2 1 1`
- basis: §17 (§17 item 2)
- working: Let 1; For 1; a turn: 1, the call 1, the claim 1+1: 4; 1+1+8 = 10. Events A, then A, C twice. The Let's counter stays 1.

### c2-names-the-call

A claim names an earlier call of a procedure that holds another claim.

```
§1 To go, do the following.
§1.1 We claim that true.
§2 Go.
§3 We claim that true, by the certificate of §2.
```

- expected: `status COMPLETED`, no output, `events 2`, `ops 3`, `claim 0 2 1 1 0 0 0`, `claim 1 4 1 1 0 3 2`
- basis: §17 (§17 item 2)
- working: the call 1, its claim 1: the counter of §2 (id 3) is 2; the claim 1. Events C, C.

### c2-names-the-call-round-it

A claim in a procedure names the call that performs it.

```
§1 To go, do the following.
§1.1 We claim that true, by the certificate of §2.
§2 Go.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §11 (§11 item 30)
- working: a call always stands after the definition, so it is a later clause: refused before §17 too.

### c2-to-holds

A claim in a procedure names its To.

```
§1 To go, do the following.
§1.1 We claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §11 (§11 item 30)
- working: a To is no target by its kind.

### c2-own-clause

An inline claim names the If it is written in.

```
§1 If true, we claim that true, by the certificate of §1.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §11 (§11 item 30)
- working: its own clause is not an earlier one.

### c2-condition-first

The condition is UNDECLARED, the target holds the claim.

```
§1 For each i from 1 to 1, do the following.
§1.1 We claim that y, by the certificate of §1.
```

- expected: refused **UNDECLARED**
- basis: §13 (§17 item 2, §13 phase 6)
- working: a claim checks its condition, then its oracle's targets, then its premises.

### c2-target-before-premise

The target holds the claim, the premise names no clause.

```
§1 If false, say 1.
§2 Otherwise, we claim that true, by the certificate of §1, given §9.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2, §13 phase 6)
- working: the targets come before the premises, and the new condition is checked with the target.

### c2-earlier-fault-first

UNDECLARED in the clause before the claim.

```
§1 For each i from 1 to 1, do the following.
§1.1 Let x be y.
§1.2 We claim that true, by the certificate of §1.
```

- expected: refused **UNDECLARED**
- basis: §13 (§17 item 2, §13 phase 6)
- working: document walk order.

### c2-later-fault-second

UNDECLARED in the clause behind the claim.

```
§1 If false, say 1.
§2 Otherwise, do the following.
§2.1 We claim that true, by the certificate of §1.
§2.2 Let x be y.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2, §13 phase 6)
- working: document walk order.

### c2-define-place-first

A nested Define behind the claim.

```
§1 For each i from 1 to 1, do the following.
§1.1 We claim that true, by the certificate of §1.
§1.2 Define r as 1.
```

- expected: refused **DEFINE-PLACE**
- basis: §13 (§17 item 2, §13 G3)
- working: phase 5 before phase 6.

### c2-before-cycle-and-seal

A priority cycle before it and a wrong Sealed line behind it.

```
§1 Notwithstanding §2, define r as 1.
§2 Notwithstanding §1, define r as 2.
§3 For each i from 1 to 1, do the following.
§3.1 We claim that true, by the certificate of §3.
Sealed: lusab-lusab-lusab-lusab.
```

- expected: refused **CERTIFICATE-TARGET**
- basis: §17 (§17 item 2, §13 G3)
- working: phase 6 before phases 7 and 8.

## Item 3: a literal too long for any run (the neighbours; the edge itself is in bound4.py)

### c3-copies-over-the-bound

`a list of N copies` with a written N one over the bound.

```
§1 Let x be a list of 16777217 copies of 0.
```

- expected: `status REFUSED LIST-TOO-LONG 1`, no output, `events 1`, `ops 2`
- basis: §4, RUNTIME-SPEC §8 (§17 item 3, §4, §7)
- working: it is no list literal (§4 "List literals"), so the run refuses it: Let 1, the list's making 1; event R.

### c3-copies-over-not-run

The same in an arm that is not taken.

```
§1 If false, say a list of 16777217 copies of 0.
§2 Say 1.
```

- expected: `status COMPLETED`, output `1\n`, `events 1`, `ops 2`
- basis: §4, RUNTIME-SPEC §8 (§17 item 3, §4)
- working: nothing is refused when compiling, and the arm does not run: If 1, Say 1.

### c3-items-then-type

Items of two types, then an undeclared item.

```
§1 Say the list true, 1, y.
```

- expected: refused **UNDECLARED**
- basis: §17 (§17 item 3)
- working: all the items first, then their common type.

### c3-item-order

An Int too large, then an undeclared item.

```
§1 Say the list 1, 9223372036854775808, y.
```

- expected: refused **LITERAL-RANGE**
- basis: §17 (§17 item 3, §5)
- working: the items in written order; 2^63 is over the largest Int.

### c3-text-item-first

A Text item, then an undeclared one.

```
§1 Say the list "a", y.
```

- expected: refused **UNDECLARED**
- basis: twin reading (§17 item 3, §14 item 9)
- working: NOTES-4 point 15: a Text is judged with the common type, after all items.
- other reading (`--alt list-item-type`): TYPE, if "a list holds Int, Fix, Float or Bool" is a requirement on each item, checked when the item is reached → refused **TYPE**

## Slips of the hand

None: no expectation of this folder was changed after the twin first ran on it.

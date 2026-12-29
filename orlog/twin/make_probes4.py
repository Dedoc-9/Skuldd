#!/usr/bin/env python3
"""Write the round-4 probes for SPEC §17: twin/probes4/NAME.orl, manifest.json, expected.json and
EXPECTED.md.

Every expectation below was worked by hand from SPEC.md (§17, and §3, §5, §7, §11 to §14 where §17
leans on them) before the twin was run on any of these texts; "work" is that working. The twin is
checked against them (python probe_run.py --check --dir probes4), never the other way round. "basis"
names the section that decides the outcome, or is "twin reading" when the twin's author had to
choose (NOTES-4.md, the numbered points marked open); then "alt" says the other reading, "alt_key"
is the twin's --alt switch for it and "alt_expect" the outcome under it (--alts checks it).

What a run at the full bound of 2^24 cannot show here is in bound4.py, with a small bound.

How the runs are counted (SPEC §7): a statement +1; `is 1`, `is less than 2`, `plus`, `times`, a list
made: +1 each; true, false, a literal, a variable read: 0. Events: A for a Let, an Increase and each
turn of a For; S, C, M, P, R; none for If, While, For, To and Perform themselves. A claim's line is
"claim ID CLAUSE EVALUATIONS TRUES COST REF-CLAUSE REF-COST"; clause ids count clause lines from 1.
"""
import hashlib
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
PROBES = os.path.join(HERE, "probes4")
SEAL = "lusab-lusab-lusab-lusab"          # well formed; not the law's words (barring 2^-64)


def R(code):
    return {"refused": code}


def RUN(status="COMPLETED", out="", ops=0, events=0, claims=()):
    return {"status": status, "output": out, "ops": ops, "events": events, "claims": list(claims)}


P = []
SECTIONS = []


def section(title):
    SECTIONS.append((title, len(P)))


def probe(name, items, what, text, expect, work, basis="§17", alt=None, alt_key=None, alt_expect=None, note=None):
    P.append(dict(name=name, items=items, what=what, text=text, expect=expect, work=work, basis=basis,
                  alt=alt, alt_key=alt_key, alt_expect=alt_expect, note=note))


def par(n, inner):
    return "(" * n + inner + ")" * n


def plus(n):
    return " plus ".join(["1"] * n)


def L(*lines):
    return "".join(l + "\n" for l in lines)


TARGET = R("CERTIFICATE-TARGET")
SYN = R("SYNTAX")

# ------------------------------------------------------------------ item 1: the order of a claim's parts
section("Item 1: a claim's parts stand in their written order")
probe("c1-by-then-given", ["§17 item 1"], "§17's own example, in the right order",
      L("§1 Let x be 1.", "§2 We claim that x is 1.", "§3 We claim that x is 1, by the owner, given §2."),
      RUN(ops=5, events=3, claims=["claim 0 2 1 1 1 0 0", "claim 1 3 1 1 1 0 0"]),
      "Let 1; each claim 1 and its comparison 1: 1+2+2 = 5. Events A, C, C. No certificate: ref 0 0.")
probe("c1-given-then-by", ["§17 item 1"], "§17's own example, in the wrong order",
      L("§1 Let x be 1.", "§2 We claim that x is 1.", "§3 We claim that x is 1, given §2, by the owner."), SYN,
      "after the `given` with its references the statement should end; `, by` is left over.")
probe("c1-two-givens", ["§17 item 1"], "§17's own example of a second `given`",
      L("§1 We claim that true.", "§2 We claim that true.", "§3 We claim that true, given §1, given §2."), SYN,
      "a `,` goes on with the references only before a reference (§11 item 23); `given` is none, so `, given §2` is left over.")
probe("c1-given-and", ["§17 item 1"], "the same claim as §17 rewrites it",
      L("§1 We claim that true.", "§2 We claim that true.", "§3 We claim that true, given §1 and §2."),
      RUN(ops=3, events=3, claims=["claim 0 1 1 1 0 0 0", "claim 1 2 1 1 0 0 0", "claim 2 3 1 1 0 0 0"]),
      "three claims at 1 each, `true` costs 0; events C, C, C.")
probe("c1-given-commas", ["§17 item 1", "§11 item 23"], "three references behind one `given`, commas alone",
      L("§1 We claim that true.", "§2 We claim that true.", "§3 We claim that true.",
        "§4 We claim that true, by computation, given §1, §2, §3."),
      RUN(ops=4, events=4, claims=["claim %d %d 1 1 0 0 0" % (i, i + 1) for i in range(4)]),
      "§11 item 23: `§a(, §b)*( and §c)?`, the last part may be absent. Four claims at 1.")
probe("c1-given-commas-and", ["§17 item 1", "§11 item 23"], "three references behind one `given`, after a theorem",
      L("§1 We claim that true.", "§2 We claim that true.", "§3 We claim that true.",
        "§4 We claim that true, by the theorem \"t\", given §1, §2 and §3."),
      RUN(ops=4, events=4, claims=["claim %d %d 1 1 0 0 0" % (i, i + 1) for i in range(4)]),
      "four claims at 1; a theorem has no reference: 0 0.")
probe("c1-given-and-given", ["§17 item 1"], "a second `given` joined by `and`",
      L("§1 We claim that true.", "§2 We claim that true, given §1 and given §1."), SYN,
      "after `and` a reference must stand.")
probe("c1-given-and-and", ["§17 item 1", "§11 item 23"], "two `and`s in one list of references",
      L("§1 We claim that true.", "§2 We claim that true, given §1 and §1 and §1."), SYN,
      "`and §c` ends the list; the second `and` is left over.")
probe("c1-given-comma-and", ["§17 item 1", "§11 item 23"], "a comma before the `and` of the references",
      L("§1 We claim that true.", "§2 We claim that true, given §1, and §1."), SYN,
      "the form has `, §b` or ` and §c`, no `, and §c`.")
probe("c1-second-by", ["§17 item 1"], "a second `by`, the fault §17 compares the others with",
      L("§1 We claim that true, by the owner, by computation."), SYN, "at most one `by`.")
probe("c1-agreement-then-given", ["§17 item 1"], "`and` in the agreement, and again in the `given`",
      L("§1 We claim that true.", "§2 We claim that true.", "§3 We claim that true, by agreement of §1 and §2, given §1 and §2."),
      RUN(ops=3, events=3, claims=["claim 0 1 1 1 0 0 0", "claim 1 2 1 1 0 0 0", "claim 2 3 1 1 0 0 0"]),
      "the agreement takes exactly two references, then `, given` with two. Agreement: ref 0 0 (§11 item 31).")
probe("c1-parts-inside-a-name", ["§17 item 1", "§2"], "`given` and `by` inside the theorem's name are no parts",
      L("§1 Let x be 1.", "§2 We claim that true.",
        "§3 We claim that x is 1, by the certificate of §1 under the theorem \"t, given §9, by the owner\", given §2."),
      RUN(ops=4, events=3, claims=["claim 0 2 1 1 0 0 0", "claim 1 3 1 1 1 1 1"]),
      "the name is one token. Let 1, claim 1, claim 1 + comparison 1 = 4; events A, C, C. The certificate's clause is §1 "
      "(id 1), whose counter is its Let's 1.")
probe("c1-inline-if-wrong-order", ["§17 item 1", "§3"], "a claim inside an If, parts exchanged",
      L("§1 We claim that true.", "§2 If true, we claim that true, given §1, by the owner."), SYN,
      "the claim form is the same inline (§3).")
probe("c1-inline-else-right-order", ["§17 item 1", "§3"], "a claim in the inline otherwise, parts in order",
      L("§1 We claim that true.", "§2 If false, say 1; otherwise, we claim that true, by the owner, given §1."),
      RUN(ops=3, events=2, claims=["claim 0 1 1 1 0 0 0", "claim 1 2 1 1 0 0 0"]),
      "claim 1; the If's arm 1 (false), the otherwise adds none, the claim 1: 3. Events C, C.")
probe("c1-inline-then-right-order", ["§17 item 1", "§3"], "the claim's `given` ends at the `;`",
      L("§1 We claim that true.", "§2 If true, we claim that true, by the owner, given §1; otherwise, say 1."),
      RUN(ops=3, events=2, claims=["claim 0 1 1 1 0 0 0", "claim 1 2 1 1 0 0 0"]),
      "claim 1; arm 1 (true); claim 1. Events C, C; nothing said.")
probe("c1-otherwise-wrong-order", ["§17 item 1", "§3"], "a claim inline in an Otherwise clause, parts exchanged",
      L("§1 If false, say 1.", "§2 Otherwise, we claim that true, given §3, by computation.", "§3 We claim that true."), SYN,
      "`by` after `given`, though `by computation` says no more than the default.")
probe("c1-procedure-wrong-order", ["§17 item 1"], "the wrong order in a procedure that nothing performs",
      L("§1 To go, do the following.", "§1.1 We claim that true, given §1.1, by the owner."), SYN,
      "a compile refusal does not ask whether the clause runs.")
probe("c1-order-before-shape", ["§17 item 1", "§13 G3"], "clause 1 has no block (phase 4), clause 2 the wrong order (phase 3)",
      L("§1 If true, do the following.", "§2 We claim that true, given §2, by the owner."), SYN,
      "SYNTAX is phase 3, over all clauses, before EMPTY-BLOCK.")
probe("c1-order-before-static", ["§17 item 1", "§13 G3"], "UNDECLARED in clause 1, UNKNOWN-CLAUSE in the misordered claim itself",
      L("§1 Let x be y.", "§2 We claim that true, given §9, by the owner."), SYN, "phase 3 before phase 6.")
probe("c1-lex-before-order", ["§17 item 1", "§13 phase 3"], "the misordered claim holds an unreadable character behind the fault",
      L("§1 We claim that true, given §1, by the owner @."), R("LEX"), "the clause is read into tokens whole first.", "§13")
probe("c1-nesting-before-order", ["§17 item 1", "§13 phase 3"], "the condition is nested too deep, the parts behind it exchanged",
      L("§1 We claim that %s, given §1, by the owner." % par(24, "true")), R("EXPRESSION-DEPTH"),
      "24 parentheses and `true` count 25, over 24, met in the condition, left of the `by`.", "§13")
probe("c1-order-before-later-nesting", ["§17 item 1", "§13 phase 3"], "the parts exchanged in the first arm, nesting in the second",
      L("§1 If true, we claim that true, given §1, by the owner; otherwise, say %s." % par(24, "true")), SYN,
      "read left to right, the left-over `, by` comes first: after the first arm only `;` or the end may stand.")
probe("c1-tree-62-right-order", ["§13 phase 3"], "a claim whose tree is just deep enough, parts in order",
      L("§1 We claim that %s is 62, by the owner, given §1." % plus(62)),
      RUN(ops=63, events=1, claims=["claim 0 1 1 1 62 0 0"]),
      "the claim is level 1, the comparison 2, 62 terms joined by `plus` are 62 levels: 64, allowed. Claim 1, 61 additions, "
      "1 comparison: 63, the claim's cost 62.", "§13")
probe("c1-tree-63-right-order", ["§13 phase 3"], "one term more", L("§1 We claim that %s is 63, by the owner, given §1." % plus(63)),
      R("EXPRESSION-DEPTH"), "65 levels.", "§13")
probe("c1-order-before-tree", ["§17 item 1", "§13 phase 3"], "the same text with the parts exchanged",
      L("§1 We claim that %s is 63, given §1, by the owner." % plus(63)), SYN,
      "the tree's depth is checked after the parse, and the parse meets the `by`.")
probe("c1-order-before-unknown-call", ["§17 item 1", "§13 phase 3"], "one clause: an unknown procedure left, the wrong order right",
      L("§1 If true, fly; otherwise, we claim that true, given §1, by the owner."), SYN,
      "UNKNOWN-PROCEDURE is reported only once the whole clause has parsed.")

# ------------------------------------------------------------------ item 2: the certificate's target
section("Item 2: a certificate does not name a clause that holds the claim")
probe("c2-for-holds", ["§17 item 2"], "a claim in a For names the For",
      L("§1 For each i from 1 to 2, do the following.", "§1.1 We claim that true, by the certificate of §1."), TARGET,
      "§1.1 stands below §1.")
probe("c2-while-holds", ["§17 item 2"], "a claim in a While names the While",
      L("§1 Let n be 0.", "§2 While n is less than 2, at most 5 times, do the following.", "§2.1 Increase n by 1.",
        "§2.2 We claim that true, by the certificate of §2."), TARGET, "§2.2 stands below §2.")
probe("c2-after-the-while", ["§17 item 2", "§7"], "the same claim behind the While",
      L("§1 Let n be 0.", "§2 While n is less than 2, at most 5 times, do the following.", "§2.1 Increase n by 1.",
        "§3 We claim that n is 2, by the certificate of §2."),
      RUN(ops=13, events=4, claims=["claim 0 4 1 1 1 2 10"]),
      "Let 1. While: three tests at 1+1, two Increases at 1+1: 10, its counter. Claim 1+1. Sum 13. Events A, A, A, C. Clause "
      "ids: §1 1, §2 2, §2.1 3, §3 4.")
probe("c2-earlier-in-the-block", ["§17 item 2", "§7"], "an earlier clause of the same block is a target",
      L("§1 For each i from 1 to 2, do the following.", "§1.1 Let y be i plus 1.",
        "§1.2 We claim that y is greater than i, by the certificate of §1.1."),
      RUN(ops=11, events=6, claims=["claim 0 3 2 2 2 2 4"]),
      "For 1; a turn: 1, the Let 1+1, the claim 1+1: 5; 1+10 = 11. Events a turn A, A, C. Two evaluations of cost 1; the "
      "Let's counter is 2 at the first and 4 at the second, and the line keeps the later.")
probe("c2-if-holds", ["§17 item 2"], "a claim in an If's block names the If",
      L("§1 If true, do the following.", "§1.1 We claim that true, by the certificate of §1."), TARGET, "below it.")
probe("c2-unless-holds", ["§17 item 2"], "a claim in an Unless's block names the Unless",
      L("§1 Unless false, do the following.", "§1.1 We claim that true, by the certificate of §1."), TARGET, "below it.")
probe("c2-three-levels-up", ["§17 item 2"], "the clause that holds it stands three levels up",
      L("§1 For each i from 1 to 1, do the following.", "§1.1 If true, do the following.", "§1.1.1 Unless false, do the following.",
        "§1.1.1.1 We claim that true, by the certificate of §1."), TARGET, "\"at any depth\".")
probe("c2-inline-in-an-if-below", ["§17 item 2", "§11 item 18"], "the claim stands inline in an If inside the For",
      L("§1 For each i from 1 to 1, do the following.", "§1.1 If i is 1, we claim that true, by the certificate of §1."), TARGET,
      "the claim's own clause is §1.1, below §1.")
probe("c2-else-inline", ["§17 item 2"], "a claim inline in the Otherwise names the If that absorbed it",
      L("§1 If false, say 1.", "§2 Otherwise, we claim that true, by the certificate of §1."), TARGET,
      "§2 is absorbed by §1 and is the claim's own clause.")
probe("c2-else-block", ["§17 item 2"], "the same with the claim in the Otherwise's block",
      L("§1 If false, say 1.", "§2 Otherwise, do the following.", "§2.1 We claim that true, by the certificate of §1."), TARGET,
      "§2 is absorbed by §1 and holds §2.1.")
probe("c2-else-block-deep", ["§17 item 2"], "the same, two levels deeper",
      L("§1 If false, say 1.", "§2 Otherwise, do the following.", "§2.1 For each i from 1 to 1, do the following.",
        "§2.1.1 If true, we claim that true, by the certificate of §1."), TARGET, "§2 holds §2.1.1, at any depth.")
probe("c2-else-if-inline", ["§17 item 2"], "a claim inline in an else-if arm names the If",
      L("§1 If false, say 1.", "§2 Otherwise, if true, we claim that true, by the certificate of §1."), TARGET,
      "an else-if arm is an Otherwise clause that §1 absorbed (§3).")
probe("c2-third-arm", ["§17 item 2"], "a claim in the third arm names the head of the chain",
      L("§1 If false, say 1.", "§2 Otherwise, if false, say 2.", "§3 Otherwise, we claim that true, by the certificate of §1."), TARGET,
      "§1 absorbed §2 and §3.")
probe("c2-unless-else-inline", ["§17 item 2"], "a claim inline in the Otherwise of an Unless",
      L("§1 Unless true, say 1.", "§2 Otherwise, we claim that true, by the certificate of §1."), TARGET, "\"An If, or an Unless\".")
probe("c2-unless-else-block", ["§17 item 2"], "a claim in the block of the Otherwise of an Unless",
      L("§1 Unless true, say 1.", "§2 Otherwise, do the following.", "§2.1 We claim that true, by the certificate of §1."), TARGET,
      "\"An If, or an Unless\", and the Otherwise holds it.")
probe("c2-names-its-otherwise", ["§11 item 30"], "a claim in an Otherwise's block names that Otherwise",
      L("§1 If false, say 1.", "§2 Otherwise, do the following.", "§2.1 We claim that true, by the certificate of §2."), TARGET,
      "an absorbed clause was no target before §17 either.", "§11")
probe("c2-the-chain-beside", ["§17 item 2", "§3"], "two Ifs; the claim in the second one's Otherwise names the first",
      L("§1 If false, say 1.", "§2 If false, say 2.", "§3 Otherwise, we claim that true, by the certificate of §1."),
      RUN(ops=3, events=1, claims=["claim 0 3 1 1 0 1 1"]),
      "§3 attaches to §2, the sibling just before it, so §1 did not absorb it. §1: 1; §2's arm 1; the claim 1. §1's counter 1.")
probe("c2-the-chain-beside-unless", ["§17 item 2", "§3"], "an If, an Unless with a block, and the claim in the Unless's Otherwise",
      L("§1 If true, say 1.", "§2 Unless true, do the following.", "§2.1 Say 2.",
        "§3 Otherwise, do the following.", "§3.1 We claim that true, by the certificate of §1."),
      RUN(out="1\n", ops=5, events=2, claims=["claim 0 5 1 1 0 1 2"]),
      "§1: arm 1, Say 1: counter 2. §2's arm 1, its not 1 (§11 item 15): not true = false. The Otherwise adds none; the claim 1. "
      "2+2+1 = 5. Events S, C. Clause ids: §2.1 3, §3 4, §3.1 5.")
probe("c2-behind-the-chain", ["§17 item 2", "§7"], "a claim behind a chain names its head",
      L("§1 If false, say 1.", "§2 Otherwise, say 2.", "§3 We claim that true, by the certificate of §1."),
      RUN(out="2\n", ops=3, events=2, claims=["claim 0 3 1 1 0 1 2"]),
      "§1's arm 1, the Otherwise's Say 1: the chain is one statement, its counter 2. The claim 1. Events S, C.")
probe("c2-inside-an-earlier-arm", ["§17 item 2"], "a claim in the Otherwise names a clause in the first arm, which did not run",
      L("§1 If false, do the following.", "§1.1 Let y be 1.", "§2 Otherwise, we claim that true, by the certificate of §1.1."),
      RUN(ops=2, events=1, claims=["claim 0 3 1 1 0 2 0"]),
      "§17 names this target as allowed. Arm 1, claim 1; the Let never ran, its counter is 0.")
probe("c2-earlier-arm-earlier-turn", ["§17 item 2", "§7"], "the same in a loop: the first arm ran a turn before",
      L("§1 For each i from 1 to 2, do the following.", "§1.1 If i is 1, do the following.", "§1.1.1 Let y be i times 2.",
        "§1.2 Otherwise, we claim that true, by the certificate of §1.1.1."),
      RUN(ops=10, events=4, claims=["claim 0 4 1 1 0 3 2"]),
      "For 1. Turn 1: 1, arm 1+1, Let 1+1: 5. Turn 2: 1, arm 1+1, claim 1: 4. Sum 10. Events A, A, A, C. The Let (id 3) has 2.")
probe("c2-chain-in-an-earlier-arm", ["§17 item 2"], "the target is itself an If with an Otherwise, inside the first arm",
      L("§1 If false, do the following.", "§1.1 If true, say 1.", "§1.2 Otherwise, say 2.",
        "§2 Otherwise, we claim that true, by the certificate of §1.1."),
      RUN(ops=2, events=1, claims=["claim 0 4 1 1 0 2 0"]),
      "§1.1 absorbed §1.2, which is not the claim's clause and does not hold it. Arm 1, claim 1; §1.1 never ran: 0.")
probe("c2-earlier-in-the-otherwise", ["§17 item 2"], "an earlier clause of the Otherwise's own block",
      L("§1 If false, say 1.", "§2 Otherwise, do the following.", "§2.1 Let y be 1 plus 1.",
        "§2.2 We claim that y is 2, by the certificate of §2.1."),
      RUN(ops=5, events=2, claims=["claim 0 4 1 1 1 3 2"]), "arm 1; Let 1+1; claim 1+1. Events A, C. The Let (id 3) has 2.")
probe("c2-target-holds-another", ["§17 item 2"], "the target holds a claim, but not this one",
      L("§1 For each i from 1 to 2, do the following.", "§1.1 We claim that true.", "§2 We claim that true, by the certificate of §1."),
      RUN(ops=6, events=5, claims=["claim 0 2 2 2 0 0 0", "claim 1 3 1 1 0 1 5"]),
      "For 1, a turn 1 and its claim 1: 5, the counter. The claim 1. Events A, C, A, C, C.")
probe("c2-target-has-inline-claim", ["§17 item 2", "§11 item 30"], "the target is an If with another claim inline",
      L("§1 If true, we claim that true.", "§2 We claim that true, by the certificate of §1."),
      RUN(ops=3, events=2, claims=["claim 0 1 1 1 0 0 0", "claim 1 2 1 1 0 1 2"]),
      "an If is not a claim clause (its own statement is an If, §11 item 32). Arm 1, claim 1: counter 2; claim 1.")
probe("c2-agreement-of-the-holder", ["§17 item 2", "§11 item 31"], "an agreement may name the For that holds the claim",
      L("§1 For each i from 1 to 1, do the following.", "§1.1 We claim that true, by agreement of §1 and §1."),
      RUN(ops=3, events=2, claims=["claim 0 2 1 1 0 0 0"]), "§17 speaks of certificates only. For 1, turn 1, claim 1. Events A, C.")
probe("c2-procedure-loop-holds", ["§17 item 2"], "a loop inside a procedure holds the claim",
      L("§1 To go, do the following.", "§1.1 For each i from 1 to 1, do the following.",
        "§1.1.1 We claim that true, by the certificate of §1.1.", "§2 Go."), TARGET, "§1.1.1 stands below §1.1.")
probe("c2-procedure-earlier", ["§17 item 2", "§11 item 30"], "an earlier clause of the same procedure, performed twice",
      L("§1 To go, do the following.", "§1.1 Let y be 1 plus 1.", "§1.2 We claim that y is 2, by the certificate of §1.1.",
        "§2 Go.", "§3 Go."),
      RUN(ops=10, events=4, claims=["claim 0 3 2 2 2 2 4"]),
      "a call: 1, Let 1+1, claim 1+1: 5; twice 10. Events A, C, A, C. The Let's counter is 4 at the second evaluation.")
probe("c2-procedure-called-in-a-loop", ["§17 item 2"], "a claim in a procedure names a clause before the procedure; a loop calls it",
      L("§1 Let x be 1.", "§2 To go, do the following.", "§2.1 We claim that x is 1, by the certificate of §1.",
        "§3 For each i from 1 to 2, do the following.", "§3.1 Go."),
      RUN(ops=10, events=5, claims=["claim 0 3 2 2 2 1 1"]),
      "Let 1; For 1; a turn: 1, the call 1, the claim 1+1: 4; 1+1+8 = 10. Events A, then A, C twice. The Let's counter stays 1.")
probe("c2-names-the-call", ["§17 item 2"], "a claim names an earlier call of a procedure that holds another claim",
      L("§1 To go, do the following.", "§1.1 We claim that true.", "§2 Go.", "§3 We claim that true, by the certificate of §2."),
      RUN(ops=3, events=2, claims=["claim 0 2 1 1 0 0 0", "claim 1 4 1 1 0 3 2"]),
      "the call 1, its claim 1: the counter of §2 (id 3) is 2; the claim 1. Events C, C.")
probe("c2-names-the-call-round-it", ["§11 item 30"], "a claim in a procedure names the call that performs it",
      L("§1 To go, do the following.", "§1.1 We claim that true, by the certificate of §2.", "§2 Go."), TARGET,
      "a call always stands after the definition, so it is a later clause: refused before §17 too.", "§11")
probe("c2-to-holds", ["§11 item 30"], "a claim in a procedure names its To",
      L("§1 To go, do the following.", "§1.1 We claim that true, by the certificate of §1."), TARGET, "a To is no target by its kind.",
      "§11")
probe("c2-own-clause", ["§11 item 30"], "an inline claim names the If it is written in",
      L("§1 If true, we claim that true, by the certificate of §1."), TARGET, "its own clause is not an earlier one.", "§11")
probe("c2-condition-first", ["§17 item 2", "§13 phase 6"], "the condition is UNDECLARED, the target holds the claim",
      L("§1 For each i from 1 to 1, do the following.", "§1.1 We claim that y, by the certificate of §1."), R("UNDECLARED"),
      "a claim checks its condition, then its oracle's targets, then its premises.", "§13")
probe("c2-target-before-premise", ["§17 item 2", "§13 phase 6"], "the target holds the claim, the premise names no clause",
      L("§1 If false, say 1.", "§2 Otherwise, we claim that true, by the certificate of §1, given §9."), TARGET,
      "the targets come before the premises, and the new condition is checked with the target.")
probe("c2-earlier-fault-first", ["§17 item 2", "§13 phase 6"], "UNDECLARED in the clause before the claim",
      L("§1 For each i from 1 to 1, do the following.", "§1.1 Let x be y.", "§1.2 We claim that true, by the certificate of §1."),
      R("UNDECLARED"), "document walk order.", "§13")
probe("c2-later-fault-second", ["§17 item 2", "§13 phase 6"], "UNDECLARED in the clause behind the claim",
      L("§1 If false, say 1.", "§2 Otherwise, do the following.", "§2.1 We claim that true, by the certificate of §1.",
        "§2.2 Let x be y."), TARGET, "document walk order.")
probe("c2-define-place-first", ["§17 item 2", "§13 G3"], "a nested Define behind the claim",
      L("§1 For each i from 1 to 1, do the following.", "§1.1 We claim that true, by the certificate of §1.", "§1.2 Define r as 1."),
      R("DEFINE-PLACE"), "phase 5 before phase 6.", "§13")
probe("c2-before-cycle-and-seal", ["§17 item 2", "§13 G3"], "a priority cycle before it and a wrong Sealed line behind it",
      L("§1 Notwithstanding §2, define r as 1.", "§2 Notwithstanding §1, define r as 2.",
        "§3 For each i from 1 to 1, do the following.", "§3.1 We claim that true, by the certificate of §3.",
        "Sealed: %s." % SEAL), TARGET, "phase 6 before phases 7 and 8.")

# ------------------------------------------------------------------ item 3: what the full bound can show
section("Item 3: a literal too long for any run (the neighbours; the edge itself is in bound4.py)")
probe("c3-copies-over-the-bound", ["§17 item 3", "§4", "§7"], "`a list of N copies` with a written N one over the bound",
      L("§1 Let x be a list of 16777217 copies of 0."), RUN(status="REFUSED LIST-TOO-LONG 1", ops=2, events=1),
      "it is no list literal (§4 \"List literals\"), so the run refuses it: Let 1, the list's making 1; event R.", "§4, RUNTIME-SPEC §8")
probe("c3-copies-over-not-run", ["§17 item 3", "§4"], "the same in an arm that is not taken",
      L("§1 If false, say a list of 16777217 copies of 0.", "§2 Say 1."), RUN(out="1\n", ops=2, events=1),
      "nothing is refused when compiling, and the arm does not run: If 1, Say 1.", "§4, RUNTIME-SPEC §8")
probe("c3-items-then-type", ["§17 item 3"], "items of two types, then an undeclared item",
      L("§1 Say the list true, 1, y."), R("UNDECLARED"), "all the items first, then their common type.")
probe("c3-item-order", ["§17 item 3", "§5"], "an Int too large, then an undeclared item",
      L("§1 Say the list 1, 9223372036854775808, y."), R("LITERAL-RANGE"), "the items in written order; 2^63 is over the largest Int.")
probe("c3-text-item-first", ["§17 item 3", "§14 item 9"], "a Text item, then an undeclared one",
      L("§1 Say the list \"a\", y."), R("UNDECLARED"), "NOTES-4 point 15: a Text is judged with the common type, after all items.",
      "twin reading", "TYPE, if \"a list holds Int, Fix, Float or Bool\" is a requirement on each item, checked when the item is "
      "reached", "list-item-type", R("TYPE"))


def main():
    os.makedirs(PROBES, exist_ok=True)
    manifest = {}
    expected = {}
    names = set()
    for p in P:
        assert p["name"] not in names, p["name"]
        names.add(p["name"])
        data = p["text"].encode("utf-8")
        assert data.endswith(b"\n") and b"\r" not in data and b"\t" not in data
        assert not any(line.endswith(b" ") for line in data.split(b"\n")), p["name"]
        with open(os.path.join(PROBES, p["name"] + ".orl"), "wb") as fh:
            fh.write(data)
        manifest[p["name"]] = {"law_seal": "UNKNOWN", "seal_words": "UNKNOWN",
                               "text_seal": hashlib.sha256(data).hexdigest(), "items": p["items"]}
        e = finish(dict(p["expect"]))
        for k in ("items", "what", "basis", "work"):
            e[k] = p[k]
        if p["alt"]:
            e["alt"] = p["alt"]
        if p["note"]:
            e["note"] = p["note"]
        if p["alt_key"]:
            e["alt_key"] = p["alt_key"]
            e["alt_expect"] = finish(dict(p["alt_expect"]))
        expected[p["name"]] = e
    with open(os.path.join(PROBES, "manifest.json"), "wb") as fh:
        fh.write((json.dumps(manifest, indent=1, sort_keys=True) + "\n").encode("utf-8"))
    with open(os.path.join(PROBES, "expected.json"), "wb") as fh:
        fh.write((json.dumps(expected, indent=1, sort_keys=True) + "\n").encode("utf-8"))
    write_md(expected)
    print("%d probes (%d on a twin reading)" % (len(P), sum(1 for p in P if p["basis"] == "twin reading")))


def finish(e):
    if "output" in e:
        out = e["output"].encode("utf-8")
        e["output_bytes"] = len(out)
        e["output_sha256"] = hashlib.sha256(out).hexdigest()
    return e


def show(e):
    if "refused" in e:
        return "refused **%s**" % e["refused"]
    parts = ["`status %s`" % e["status"]]
    parts.append("output `%s`" % e["output"].replace("\n", "\\n") if e["output"] else "no output")
    parts.append("`events %d`" % e["events"])
    parts.append("`ops %d`" % e["ops"])
    parts += ["`%s`" % c for c in e["claims"]]
    return ", ".join(parts)


def shown_text(text):
    lines = []
    for line in text.rstrip("\n").split("\n"):
        lines.append(line if len(line) <= 150 else line[:70] + " … " + line[-60:])
    return lines


def write_md(expected):
    M = ["# §17 probes: expected outcomes and their working", "",
         "Written by the clean-room twin's author from SPEC.md alone. Every expectation was worked before the twin ran on the "
         "probe; the working stands with it. `python twin/probe_run.py --check --dir probes4` checks the twin against them, "
         "`--alts` the other readings. `expected.json` holds the same for a machine. The edge of the bound of 2^24 is in "
         "`twin/bound4.py`, with a small bound. The open points are in `twin/NOTES-4.md`.", "",
         "- **refused CODE** is a compile refusal, so there is no receipt.",
         "- Otherwise: the receipt lines that do not depend on the law's seal. How runs are counted stands at the head of "
         "`twin/make_probes4.py`.",
         "- **basis** is the section that decides; cases that an older section decides stand here as neighbours, so that §17 is "
         "seen to change nothing beside it.", ""]
    starts = dict((i, t) for t, i in SECTIONS)
    for i, p in enumerate(P):
        if i in starts:
            M += ["## " + starts[i], ""]
        e = expected[p["name"]]
        M += ["### %s" % p["name"], "", p["what"][0].upper() + p["what"][1:] + ".", "", "```"] + shown_text(p["text"]) + ["```", "",
              "- expected: %s" % show(e), "- basis: %s (%s)" % (p["basis"], ", ".join(p["items"])), "- working: %s" % p["work"]]
        if p["alt_key"]:
            M.append("- other reading (`--alt %s`): %s → %s" % (p["alt_key"], p["alt"], show(e["alt_expect"])))
        if p["note"]:
            M.append("- **corrected after the first run**: %s" % p["note"])
        M.append("")
    M += ["## Slips of the hand", ""]
    slips = ["- `%s`: %s" % (p["name"], p["note"]) for p in P if p["note"]]
    M += slips if slips else ["None: no expectation of this folder was changed after the twin first ran on it."]
    M.append("")
    with open(os.path.join(PROBES, "EXPECTED.md"), "wb") as fh:
        fh.write("\n".join(M).encode("utf-8"))


if __name__ == "__main__":
    main()

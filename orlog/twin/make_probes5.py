#!/usr/bin/env python3
"""Write the round-5 cases for SPEC §18: twin/probes5/NAME.orl, manifest.json, expected.json and EXPECTED.md.

Every expectation below was worked by hand from SPEC.md (§18, and the older sections where §18 leans on them);
"work" is that working. The first 197 were worked, and expected.json was frozen (sha256 a5f9e6f1c47fe77e...),
before twin.py was changed for §18. The others carry "added": they came later, when a plant was missed or a reading
of the text showed a gap, and each was worked before it was run itself. The twin is checked against them (python
probe_run.py --check --dir probes5), never the other way round. "basis" names the section that decides the
outcome, or is "twin reading" where no sentence does (twin/NOTES-5.md, the points marked open or thin); then
"alt" says the other reading, "alt_key" is the twin's --alt switch for it and "alt_expect" the outcome under it.

A run's expectation is its count of operations and its whole list of events: kind, clause and payload. The
payloads are encoded here from RUNTIME-SPEC §5, not by the twin. Status and output follow from the events (the
R event, the S events), so they are not written twice.

How the runs are counted (SPEC §7, §18). A statement 1; an operator, a predicate, a `not`, a conversion or a
promotion 1; `and`, `or` 1; `item … of`, `the length of`, a list made 1; k parts joined k-1; a literal, a
variable 0; an arm of an If 1 and its condition; a For 1 and its bounds, then 1 a turn. New: a loop over a
list 1 and 1 an item; `the sum of the items of` 1 and 1 an item; a case asked 1 and its condition; `to N
decimals` 1, and 1 for the division of whole numbers under it; a value handed to a procedure 1, its own, and 1
if it is promoted; a rule's use: its value's own, 1 if promoted, then 1.
Clause ids count clause lines from 1; variables count from 0 in the order of the text, the names of a To's
values and of a Define's value among them.
"""
import hashlib
import json
import os
import struct

HERE = os.path.dirname(os.path.abspath(__file__))
PROBES = os.path.join(HERE, "probes5")


# ---------------------------------------------------------------- values and events (RUNTIME-SPEC §5)
def hx(n, digits):
    n &= (1 << (4 * digits)) - 1                      # two's complement for a negative
    return format(n, "0%dx" % digits)


def raw(num, den=1):
    """A Fix as its raw 64-bit value; num/den must be a multiple of 2^-32."""
    assert (num << 32) % den == 0
    return (num << 32) // den


def I(v):
    return "49" + hx(v, 16), "%d" % v


def X(num, den=1):
    return "58" + hx(raw(num, den), 16), ("%d/%d fixed" % (num, den)) if den != 1 else ("%d.0 fixed" % num)


def F(x):
    return "46" + struct.pack(">d", x).hex(), "%r float" % x


def B(v):
    return "42" + ("01" if v else "00"), "true" if v else "false"


def T(s):
    b = s.encode("utf-8")
    return "54" + hx(len(b), 8) + b.hex(), '"%s"' % s


def LI(*vs):
    return "4c49" + hx(len(vs), 8) + "".join(hx(v, 16) for v in vs), "[%s]" % ", ".join("%d" % v for v in vs)


def LX(*vs):
    return "4c58" + hx(len(vs), 8) + "".join(hx(raw(*v), 16) for v in vs), "[%s] fixed" % ", ".join("%d/%d" % v for v in vs)


def LF(*vs):
    return "4c46" + hx(len(vs), 8) + "".join(struct.pack(">d", v).hex() for v in vs), "%r float" % (list(vs),)


def LB(*vs):
    return "4c42" + hx(len(vs), 8) + "".join("01" if v else "00" for v in vs), "%s" % ", ".join("true" if v else "false" for v in vs)


def A(c, var, v):
    return "A", c, hx(var, 8) + v[0], "#%d = %s" % (var, v[1])


def E(c, var, k, v):
    return "E", c, hx(var, 8) + hx(k, 16) + v[0], "#%d item %d = %s" % (var, k, v[1])


def P(c, var, v):
    return "P", c, hx(var, 8) + v[0], "#%d gets %s" % (var, v[1])


def Q(c, var, n):
    return "Q", c, hx(var, 8) + hx(n, 16), "#%d has %d left" % (var, n)


def S(c, line):
    return "S", c, (line + "\n").encode("utf-8").hex(), "says %s" % line


def C(c, claim, res):
    return "C", c, hx(claim, 8) + ("01" if res else "00"), "claim %d %s" % (claim, "holds" if res else "fails")


def M(c, must, res):
    return "M", c, hx(must, 8) + ("01" if res else "00"), "must %d %s" % (must, "holds" if res else "fails")


def STOP(c, code):
    return "R", c, code.encode("ascii").hex(), code


def RUN(ops, events, claims=()):
    out = "".join(bytes.fromhex(e[2]).decode("utf-8") for e in events if e[0] == "S")
    status = "COMPLETED"
    if events and events[-1][0] == "R":
        status = "REFUSED %s %d" % (events[-1][3], events[-1][1])
    assert all(e[0] != "R" for e in events[:-1])
    return {"status": status, "output": out, "ops": ops, "events": len(events), "claims": list(claims),
            "trace": [list(e[:3]) for e in events], "shown": ["%s %d %s" % (e[0], e[1], e[3]) for e in events]}


def R(code):
    return {"refused": code}


# ---------------------------------------------------------------- the list of cases
CASES = []
SECTIONS = []
PART = [""]


def section(title, part):
    SECTIONS.append((title, len(CASES)))
    PART[0] = part


def case(name, items, what, text, expect, work, basis=None, alt=None, alt_key=None, alt_expect=None, note=None,
         added=None):
    """note: the working was corrected after a run; added: the case came after the first run, and why."""
    CASES.append(dict(name=name, items=items, what=what, text=text, expect=expect, work=work, basis=basis or PART[0],
                      alt=alt, alt_key=alt_key, alt_expect=alt_expect, note=note, added=added))


def L(*lines):
    return "".join(l + "\n" for l in lines)


def par(n, inner):
    return "(" * n + inner + ")" * n


def plus(n, first="1"):
    """n terms joined by plus: a tree n levels deep (the first term a leaf)."""
    return " plus ".join([first] + ["1"] * (n - 1))


def times(n, first="1"):
    return " times ".join([first] + ["1"] * (n - 1))


def nested(n, inner, base=1, first=None):
    """n loops with a block, each inside the one before, and the clause inner inside the last."""
    lines = []
    label = "§%d" % base
    for k in range(1, n + 1):
        head = first if (first and k == 1) else "For each i%d from 1 to 1" % k
        lines.append("%s %s, do the following." % (label, head))
        label += ".1"
    lines.append("%s %s." % (label, inner))
    return lines


SYN = R("SYNTAX")
DEEP = R("EXPRESSION-DEPTH")
TYPE = R("TYPE")
RANGE = R("LITERAL-RANGE")
UNDECLARED = R("UNDECLARED")
REDECLARED = R("REDECLARED")
READONLY = R("LOOP-VARIABLE")
COUNT = R("VALUE-COUNT")
NAME = R("VALUE-NAME")

# ================================================================ 18.1
section("18.1 A loop with one statement", "§18.1")
case("a-plain", ["18.1 items 1, 2"], "the plain case",
     L("§1 For each i from 1 to 3, say i."),
     RUN(7, [A(1, 0, I(1)), S(1, "1"), A(1, 0, I(2)), S(1, "2"), A(1, 0, I(3)), S(1, "3")]),
     "the For 1; a turn 1 and its Say 1: 3 times 2. All events name the loop's clause.")
case("a-let-each-turn", ["18.1 item 2", "point 11"], "a Let as the statement; both names are free behind the clause",
     L("§1 For each i from 1 to 2, let y be i times 2.", "§2 Let y be 5.", "§3 Let i be y."),
     RUN(9, [A(1, 0, I(1)), A(1, 1, I(2)), A(1, 0, I(2)), A(1, 1, I(4)), A(2, 2, I(5)), A(3, 3, I(5))]),
     "For 1; a turn 1, Let 1, times 1: 2 times 3; then two Lets: 1+6+2. Numbers: i 0, y 1 (one number for all turns), y 2, i 3.")
case("a-bounds", ["18.1 items 2, 3", "point 4"], "bounds that are worked out once; a loop with no turn; the counter's name used again",
     L("§1 Let xs be a list of 0 copies of 1.", "§2 For each i from 1 plus 1 to the larger of 2 and 3, append i to xs.",
       "§3 For each i from 2 to 1, say i.", "§4 Say xs."),
     RUN(11, [A(1, 0, LI()), A(2, 1, I(2)), P(2, 0, I(2)), A(2, 1, I(3)), P(2, 0, I(3)), S(4, "[2, 3]")]),
     "Let 1, the list 1. For 1, plus 1, larger 1, two turns of 1 and Append 1: 7. The second For 1, no turn. Say 1. 2+7+1+1.")
case("a-claim-inline", ["18.1 item 2", "§11 item 30", "point 9"], "a claim as the statement; then a certificate that names the loop",
     L("§1 Let n be 3.", "§2 For each i from 1 to 2, we claim that i is less than n, by the certificate of §1.",
       "§3 We claim that true, by the certificate of §2."),
     RUN(9, [A(1, 0, I(3)), A(2, 1, I(1)), C(2, 0, 1), A(2, 1, I(2)), C(2, 0, 1), C(3, 1, 1)],
         ["claim 0 2 2 2 2 1 1", "claim 1 3 1 1 0 2 7"]),
     "Let 1. For 1; a turn 1, claim 1, comparison 1: 1+6 = 7, which is the loop's cost counter. The last claim 1. The first claim's own "
     "clause is the loop (2): evaluated twice at cost 1 each. The loop is an earlier clause for §3 and holds another claim, not that one.")
case("a-claim-own-loop", ["18.1 item 2", "§11 item 30", "point 9"], "the claim in the loop names the loop itself",
     L("§1 For each i from 1 to 2, we claim that true, by the certificate of §1."), R("CERTIFICATE-TARGET"),
     "the claim's own clause is §1, which is not earlier than itself.")
case("a-must-fails", ["18.1 item 2", "point 10"], "the statement refuses in the second turn",
     L("§1 Say 0.", "§2 For each i from 1 to 3, it must hold that i is less than 2."),
     RUN(8, [S(1, "0"), A(2, 0, I(1)), M(2, 0, 1), A(2, 0, I(2)), M(2, 0, 0), STOP(2, "MUST-FAILED")]),
     "Say 1; For 1; two turns of 1, must 1, comparison 1. Refusal and events name the loop's clause.")
case("a-nested", ["18.1 item 2", "point 10"], "the form in a procedure, in a loop in an If, and called from an Otherwise",
     L("§1 To count, do the following.", "§1.1 For each i from 1 to 2, say i.", "§2 If true, do the following.",
       "§2.1 For each i from 1 to 2, do the following.", "§2.1.1 For each j from i to 2, say i times 10 plus j.",
       "§3 If false, say 0.", "§4 Otherwise, do the following.", "§4.1 Count."),
     RUN(25, [A(4, 1, I(1)), A(5, 2, I(1)), S(5, "11"), A(5, 2, I(2)), S(5, "12"), A(4, 1, I(2)), A(5, 2, I(2)), S(5, "22"),
              A(2, 0, I(1)), S(2, "1"), A(2, 0, I(2)), S(2, "2")]),
     "§2's arm 1, §2.1 1; i=1: 1, the inner loop 1, two turns of 1, Say 1, times 1, plus 1: 10; i=2: 1, 1, 4: 6. That is 18. §3's arm 1. "
     "The call 1, its loop 1, two turns of 2: 6. Clause ids: §1.1 2, §2.1 4, §2.1.1 5. Numbers: i 0 (in the procedure), i 1, j 2.")
case("a-children", ["18.1 item 1"], "a clause below the loop with a statement",
     L("§1 For each i from 1 to 2, say i.", "§1.1 Say 3."), R("UNEXPECTED-CHILDREN"), "the form has no children.")
case("a-unknown-procedure", ["18.1 item 1", "§13", "point 12"], "an unknown procedure as the statement, behind an unknown bound",
     L("§1 For each i from y to 2, go."), R("UNKNOWN-PROCEDURE"), "UNKNOWN-PROCEDURE is phase 3, over every statement of a clause, S too; "
     "UNDECLARED is phase 6.", "§18.1, §13", added="the second pass over §18: whoever walks over the inline statements has to know S")
case("a-inline-otherwise", ["18.1 item 1", "point 7"], "the If's `; otherwise` behind the statement",
     L("§1 For each i from 1 to 2, say i; otherwise, say 3."), SYN, "the form ends with S.")
case("a-then", ["18.1 item 1", "point 6"], "the If's `then` before the statement",
     L("§1 For each i from 1 to 2, then say i."), SYN, "the form has no `then`; as a reserved word it begins no call either.")
case("a-loop-in-if", ["18.1 item 1", "§3", "point 8"], "the loop itself where an inline statement is asked for",
     L("§1 If true, for each i from 1 to 2, say i."), SYN, "§3's list of inline statements has no loop, and §18 adds none.")
case("a-counter-read-only", ["18.1 item 2", "§5"], "the statement changes the counter",
     L("§1 For each i from 1 to 2, increase i by 1."), READONLY, "the counter is read-only in S as in a block.")
case("a-let-counter", ["18.1 item 2", "§5", "point 11"], "the statement declares the counter's name",
     L("§1 For each i from 1 to 2, let i be 3."), REDECLARED, "S's scope lies inside the counter's, where i is visible.",
     added="its plant was noticed for another reason only")
case("a-bounds-are-sums", ["18.5 item 1", "§3", "point 4"], "a comparison as the upper bound",
     L("§1 For each i from 1 to 2 is 2, say i."), SYN,
     "§3: the bounds are sums, and 18.5 item 1 counts them among the places below a part, though §18's grammar writes E, an expression. "
     "Read so, `2 is 2` would be the bound, and TYPE.", "§3, §18.5",
     added="the second pass over §18: the grammar's E misleads here, and no case showed it")
case("a-order-bound-first", ["18.1 item 3", "point 12"], "a bound that is no Int, a counter that is visible already, an unknown name in S",
     L("§1 Let i be 1.", "§2 For each i from 1 to 2.5, say y."), TYPE, "A, B, the counter, S: B is the first fault.")
case("a-order-counter-before-s", ["18.1 item 3", "point 12"], "the same with good bounds",
     L("§1 Let i be 1.", "§2 For each i from 1 to 2, say y."), REDECLARED, "the counter before S.")
case("a-nesting-16", ["18.1 item 3", "§12"], "the form as the sixteenth loop",
     L(*nested(15, "For each j from 1 to 1, say 1")),
     RUN(33, [A(k, k - 1, I(1)) for k in range(1, 16)] + [A(16, 15, I(1)), S(16, "1")]),
     "16 loops of one turn, 2 each, and the Say 1. Sixteen are allowed.", "§18.1, §12")
case("a-nesting-17", ["18.1 item 3", "§12", "§14 item 8", "point 12"], "the form as the seventeenth loop, its first bound an unknown name",
     L(*nested(16, "For each j from y to 1, say 1")), R("LOOP-NESTING"), "the loop's place is checked before its bounds.", "§18.1, §12")
case("a-tree-62", ["18.1 item 3", "point 13"], "a statement whose expression is 62 levels deep",
     L("§1 For each i from 1 to 1, say %s." % plus(62)), RUN(64, [A(1, 0, I(1)), S(1, "62")]),
     "the loop is level 1, S 2, the 62 terms 62 more: 64, allowed. For 1, turn 1, Say 1, 61 additions.", "§18.1, §13")
case("a-tree-63", ["18.1 item 3", "point 13"], "one term more", L("§1 For each i from 1 to 1, say %s." % plus(63)), DEEP, "65 levels.",
     "§18.1, §13")

# ================================================================ 18.2
section("18.2 A loop over a list", "§18.2")
case("b-plain", ["18.2 items 1, 2, 4"], "with a statement, over whole numbers and over truth values",
     L("§1 Let xs be the list 3, 1 and 2.", "§2 For each x in xs, say x.", "§3 Let bs be the list true, false.",
       "§4 For each b in bs, say not b."),
     RUN(18, [A(1, 0, LI(3, 1, 2)), A(2, 1, I(3)), S(2, "3"), A(2, 1, I(1)), S(2, "1"), A(2, 1, I(2)), S(2, "2"),
              A(3, 2, LB(1, 0)), A(4, 3, B(1)), S(4, "false"), A(4, 3, B(0)), S(4, "true")]),
     "Let 1, the list 1. The loop 1, an item 1 and its Say 1: 7. Let 2. The loop 1, an item 1, Say 1, not 1: 7. Sum 18.")
case("b-block", ["18.2 items 1, 2, 4"], "with a block, `the` before both names, over Fix; then over an empty list",
     L("§1 Let xs be the list 2.5, 0.5.", "§2 For each the x in the xs, do the following.", "§2.1 Let y be x times 2.",
       "§2.2 Say y.", "§3 Let none be a list of 0 copies of 1.", "§4 For each x in none, say x."),
     RUN(16, [A(1, 0, LX((5, 2), (1, 2))), A(2, 1, X(5, 2)), A(3, 2, X(5)), S(4, "5.0"), A(2, 1, X(1, 2)), A(3, 2, X(1)), S(4, "1.0"),
              A(5, 3, LI())]),
     "Let 2. The loop 1; an item 1, Let 1, the 2 promoted 1, times 1, Say 1: 11. Let 2. The empty loop 1. Sum 16. x has the items' type.")
case("b-floats", ["18.2 items 2, 4"], "over Floats", L("§1 Let fs be the list 1.5 as a float, 2 as a float.", "§2 For each f in fs, say f."),
     RUN(9, [A(1, 0, LF(1.5, 2.0)), A(2, 1, F(1.5)), S(2, "1.5"), A(2, 1, F(2.0)), S(2, "2.0")]),
     "Let 1, two conversions, the list 1; the loop 1, an item 1, Say 1: 4 + 1 + 2 times 2.",
     added="the last look over the list of cases: no loop over Floats")
case("b-snapshot-append", ["18.2 item 2", "point 16"], "the body appends to the list",
     L("§1 Let xs be the list 1, 2.", "§2 For each x in xs, append x times 10 to xs.", "§3 Say xs."),
     RUN(10, [A(1, 0, LI(1, 2)), A(2, 1, I(1)), P(2, 0, I(10)), A(2, 1, I(2)), P(2, 0, I(20)), S(3, "[1, 2, 10, 20]")]),
     "Let 2; the loop 1, two items of 1, Append 1, times 1: 7; Say 1. The appended items do not come.")
case("b-snapshot-set-item", ["18.2 item 2", "point 16"], "the body sets an item that has not come yet",
     L("§1 Let xs be the list 1, 2, 3.", "§2 For each x in xs, do the following.", "§2.1 Set item 3 of xs to 9.", "§2.2 Say x."),
     RUN(12, [A(1, 0, LI(1, 2, 3)), A(2, 1, I(1)), E(3, 0, 3, I(9)), S(4, "1"), A(2, 1, I(2)), E(3, 0, 3, I(9)), S(4, "2"),
              A(2, 1, I(3)), E(3, 0, 3, I(9)), S(4, "3")]),
     "Let 2; the loop 1, three items of 1, Set 1, Say 1: 10. The third item is 3 as it was, not 9.")
case("b-snapshot-remove", ["18.2 item 2", "point 16"], "the body removes the items",
     L("§1 Let xs be the list 1, 2, 3.", "§2 For each x in xs, remove the last item of xs.", "§3 Say the length of xs."),
     RUN(11, [A(1, 0, LI(1, 2, 3)), A(2, 1, I(1)), Q(2, 0, 2), A(2, 1, I(2)), Q(2, 0, 1), A(2, 1, I(3)), Q(2, 0, 0), S(3, "0")]),
     "Let 2; the loop 1, three items of 1, Remove 1: 7; Say 1, length 1. All three turns take place.")
case("b-unknown-procedure", ["18.2 item 1", "§13", "point 18"], "an unknown procedure as the statement, behind an unknown list",
     L("§1 For each x in y, go."), R("UNKNOWN-PROCEDURE"), "as in 18.1: phase 3 before phase 6.", "§18.2, §13",
     added="the second pass over §18, as a-unknown-procedure")
case("b-names-in", ["18.2 item 1", "point 14"], "`in` as the name of the item, then as the name of the list",
     L("§1 Let xs be the list 4, 5.", "§2 For each in in xs, say in.", "§3 Let in be the list 7.", "§4 For each x in in, say x."),
     RUN(12, [A(1, 0, LI(4, 5)), A(2, 1, I(4)), S(2, "4"), A(2, 1, I(5)), S(2, "5"), A(3, 2, LI(7)), A(4, 3, I(7)), S(4, "7")]),
     "no word becomes reserved; the word after X decides. Let 2, loop 1+4, Let 2, loop 1+2.")
case("b-in-from", ["18.2 item 1", "§3", "point 14"], "a text of today: a counter named `in`",
     L("§1 For each in from 1 to 2, do the following.", "§1.1 Say in."),
     RUN(5, [A(1, 0, I(1)), S(2, "1"), A(1, 0, I(2)), S(2, "2")]), "the word after X is `from`: the loop of §3. For 1, two turns of 2.", "§3")
case("b-literal-list", ["18.2 item 1", "point 15"], "a list literal where the list's name is asked for",
     L("§1 For each x in the list 1, 2, say x."), SYN, "L is a name; `list` is reserved.")
case("b-empty-block", ["18.2 item 1"], "`do the following` with nothing below",
     L("§1 Let xs be the list 1.", "§2 For each x in xs, do the following."), R("EMPTY-BLOCK"), "the first form must have children.")
case("b-children", ["18.2 item 1"], "a clause below the loop with a statement",
     L("§1 Let xs be the list 1.", "§2 For each x in xs, say x.", "§2.1 Say 3."), R("UNEXPECTED-CHILDREN"), "\"the second none\".",
     added="the second pass over §18: only the loop of 18.1 had this case")
case("b-rule-name", ["18.2 item 3", "point 19"], "a rule's name as the list", L("§1 Define r as 1.", "§2 For each x in r, say x."), UNDECLARED,
     "a rule is no variable (§13, item 48).")
case("b-list-before-name", ["18.2 item 3", "point 18"], "the item's name visible already, the list unknown",
     L("§1 Let x be 1.", "§2 For each x in y, say 1."), UNDECLARED, "L is checked before X, though X is written first.")
case("b-type-before-name", ["18.2 item 3", "point 18"], "one name for both, and it is no list",
     L("§1 Let x be 1.", "§2 For each x in x, say 1."), TYPE, "L: a variable that is no list. X's fault would come after it.")
case("b-name-before-body", ["18.2 item 3", "point 18"], "the list's own name as the item's, and an unknown name in S",
     L("§1 Let xs be the list 1.", "§2 For each xs in xs, say y."), REDECLARED, "L is good; then X; S comes last.")
case("b-read-only", ["18.2 item 2", "18.10", "point 17"], "the statement increases the item",
     L("§1 Let xs be the list 1.", "§2 For each x in xs, increase x by 1."), READONLY, "X is as a counter is.")
case("b-append-to-item", ["18.2 item 2", "§13", "point 17"], "the statement appends to the item",
     L("§1 Let xs be the list 1.", "§2 For each x in xs, append 1 to x."), TYPE,
     "§13's ruling on a counter: Append and Remove on it are TYPE, not LOOP-VARIABLE.", "§18.2, §13")
case("b-nesting-17", ["18.2 items 1, 3", "§12"], "the seventeenth loop, over an unknown list; the first of the sixteen round it goes over a list too",
     L("§1 Let xs be the list 1.", *nested(16, "For each z in y, say 1", base=2, first="For each x in xs")), R("LOOP-NESTING"),
     "a loop over a list counts like any other, round others and inside them, and its place is checked before L.", "§18.2, §12")
case("b-tree-63", ["18.2 item 1", "18.1 item 3", "point 13"], "a statement whose expression is 63 levels deep",
     L("§1 Let xs be the list 1.", "§2 For each x in xs, say %s." % plus(63)), DEEP, "the loop 1, S 2, 63 below it: 65, as in 18.1.",
     "§18.2, §13", added="the third pass over §18: S's depth was asked for the loop of 18.1 only")
case("b-refusal", ["18.2 item 4", "point 20"], "the statement refuses at the second item",
     L("§1 Let xs be the list 3, 0.", "§2 For each x in xs, say 6 divided by x."),
     RUN(9, [A(1, 0, LI(3, 0)), A(2, 1, I(3)), S(2, "2"), A(2, 1, I(0)), STOP(2, "DIVISION-BY-ZERO")]),
     "Let 2; the loop 1; two items of 1, Say 1, division 1. The refusal names the loop's clause.")

# ================================================================ 18.3
section("18.3 The sum of a list", "§18.3")
case("c-plain", ["18.3 items 1, 5", "point 26"], "alone, with a conversion behind it, inside a sum",
     L("§1 Let xs be the list 3, 1, 2.", "§2 Say the sum of the items of xs.", "§3 Say the sum of the items of the xs as a float.",
       "§4 Say the sum of the items of xs plus the length of xs."),
     RUN(20, [A(1, 0, LI(3, 1, 2)), S(2, "6"), S(3, "6.0"), S(4, "9")]),
     "Let 2. The sum is 1 and 3 additions: 4. Say 1+4; Say 1+4 and the conversion 1; Say 1+4, length 1, plus 1. 2+5+6+7.")
case("c-empty", ["18.3 item 3"], "of empty lists of whole and of fixed numbers",
     L("§1 Let xs be a list of 0 copies of 1.", "§2 Let ys be a list of 0 copies of 1.5.", "§3 Say the sum of the items of xs.",
       "§4 Say the sum of the items of ys."),
     RUN(8, [A(1, 0, LI()), A(2, 1, LX()), S(3, "0"), S(4, "0.0")]), "each Let 2, each Say 1 and the sum 1. 0 of the items' type.")
case("c-floats", ["18.3 item 3", "point 28"], "the Float -0.0 alone; and an order of additions that shows",
     L("§1 Decimals are floats.", "§2 Let zs be the list -0.0.", "§3 Say item 1 of zs.", "§4 Say the sum of the items of zs.",
       "§5 Let fs be the list 9007199254740992.0, 1.0, 1.0.", "§6 Say the sum of the items of fs."),
     RUN(15, [A(2, 0, LF(-0.0)), S(3, "-0.0"), S(4, "0.0"), A(5, 1, LF(9007199254740992.0, 1.0, 1.0)), S(6, "9007199254740992.0")]),
     "0.0 + -0.0 is 0.0. 2^53 + 1 lies between two Floats and goes to the even one, 2^53, twice; an exact sum would give ...994. Let 1, "
     "minus 1, list 1; Say 1, item 1; Say 1, sum 1+1; Let 2; Say 1, sum 1+3. 3+2+3+2+5.")
case("c-overflow", ["18.3 item 3", "point 28", "point 29"], "an overflow at the second item, though all three together would fit",
     L("§1 Let xs be the list 9223372036854775807, 1, -1.", "§2 Say the sum of the items of xs."),
     RUN(7, [A(1, 0, LI(9223372036854775807, 1, -1)), STOP(2, "OVERFLOW")]),
     "Let 1, the minus 1, the list 1. Say 1, the sum 1, the first addition 1, the second 1, refused there. 3+4.")
case("c-and-three", ["18.3 item 1", "point 25"], "a trap: `and 3` behind the list's name",
     L("§1 Let xs be the list 1, 2.", "§2 Say the sum of the items of xs and 3."), TYPE,
     "the form ends with xs; `and` joins two truth values, and neither is one.")
case("c-old-items-name", ["18.3 item 2", "point 23"], "a text of today: the sum of a variable named `items` and 1",
     L("§1 Let items be 4.", "§2 Say the sum of the items and 1."), RUN(3, [A(1, 0, I(4)), S(2, "5")]),
     "no `of` behind `the items`: the phrase of §4. Let 1, Say 1, sum 1.", "§4")
case("c-rule-items", ["18.3 item 2", "18.8", "points 23, 24"], "a rule named `items` beside the form",
     L("§1 Define items of n as n times 2.", "§2 Say the sum of (the items of 3) and 4.", "§3 Say the sum of items of 3 and 4.",
       "§4 Say the product of the items of 3 and 4.", "§5 Let xs be the list 1, 2.", "§6 Say the sum of the items of xs."),
     RUN(18, [S(2, "10"), S(3, "10"), S(4, "24"), A(5, 1, LI(1, 2)), S(6, "3")]),
     "§2 to §4: Say 1, the use 1, times 1, sum or product 1. The words are `the items of`, so without the second `the`, and behind "
     "`product`, it is the rule. §5 2. §6: Say 1, sum 1+2; the form, though the rule exists. 4+4+4+2+4. The rule's n has number 0, xs 1.")
case("c-rule-items-bare", ["18.3 item 2", "point 24"], "the rule without its parentheses",
     L("§1 Define items of n as n times 2.", "§2 Say the sum of the items of 3 and 4."), SYN, "it is the form, and 3 is no name.")
case("c-items-capital", ["18.3 item 2", "§2", "point 3"], "a rule named `Items`, with a capital letter",
     L("§1 Define Items of n as n times 2.", "§2 Say the sum of the Items of 3 and 4."), SYN,
     "§2: keywords match case-insensitively, and here the word is one.", "twin reading",
     "it runs, if only `items` spelled so is the form's word", "items-as-spelled", RUN(4, [S(2, "10")]))
case("c-rule-name", ["18.3 item 4", "18.2 item 3"], "a rule's name as the list", L("§1 Define r as 1.", "§2 Say the sum of the items of r."),
     UNDECLARED, "L as in 18.2: a rule is no variable.")
case("c-literal-list", ["18.3 item 1", "point 27"], "a list literal where the name is asked for",
     L("§1 Say the sum of the items of the list 1, 2."), SYN, "\"L is the name of a list of numbers.\"",
     added="its plant was missed")
case("c-truth-values", ["18.3 item 4"], "a list of truth values", L("§1 Let bs be the list true, false.", "§2 Say the sum of the items of bs."),
     TYPE, "it is a list, but not of numbers.")
case("c-in-an-index", ["18.3 item 1", "point 88"], "the form as the N of `item N of X`, without parentheses",
     L("§1 Let xs be the list 1, 1.", "§2 Let ys be the list 7, 8, 9.", "§3 Say item the sum of the items of xs of ys."),
     RUN(9, [A(1, 0, LI(1, 1)), A(2, 1, LI(7, 8, 9)), S(3, "8")]),
     "a name takes no `of` there, but this `of` is the form's. Two Lets of 2; Say 1, sum 1+2, item 1.")
case("c-nesting-24", ["18.3 item 1", "§13", "point 30"], "the form at the twenty-fourth place",
     L("§1 Let xs be the list 1, 2.", "§2 Say %s." % par(23, "the sum of the items of xs")),
     RUN(6, [A(1, 0, LI(1, 2)), S(2, "3")]), "23 parentheses and one atom: 24. Read as `the sum of` over `the items` it would be 25. 2+1+3.",
     "§18.3, §13")
case("c-nesting-25", ["18.3 item 1", "§13", "point 30"], "one parenthesis more",
     L("§1 Let xs be the list 1, 2.", "§2 Say %s." % par(24, "the sum of the items of xs")), DEEP, "25.", "§18.3, §13")

case("c-tree-63", ["18.3 item 1", "§14 item 7", "point 30"], "the form as the first of 63 terms",
     L("§1 Let xs be the list 1, 2.", "§2 Say %s." % plus(63, "the sum of the items of xs")),
     RUN(68, [A(1, 0, LI(1, 2)), S(2, "65")]), "Say 1, 62 additions, the form: 64 levels, for L is part of its node; as a node of its own it would "
     "be the 65th. Let 2; Say 1, sum 1+2, 62 additions.", "§18.3, §13", added="the third pass over §18: `L is part of its node` had no case")

# ================================================================ 18.4
section("18.4 A value by cases", "§18.4")
case("d-three-ways", ["18.4 items 1, 2, 5", "point 33"], "the first, the second and the last value; a value that is itself an `or`",
     L("§1 Let a be 1 if true, 2 if true, otherwise 3.", "§2 Let b be 1 if false, 2 if true, otherwise 3.",
       "§3 Let c be 1 if false, 2 if false, otherwise 3.", "§4 Let d be a is 1 or b is 9 if c is 3, otherwise false.",
       "§5 Say a times 100 plus b times 10 plus c followed by d."),
     RUN(19, [A(1, 0, I(1)), A(2, 1, I(2)), A(3, 2, I(3)), A(4, 3, B(1)), S(5, "123true")]),
     "§1: Let 1, one condition asked 1. §2, §3: Let 1, two asked 2. §4: Let 1, asked 1, its comparison 1, the value: comparison 1, or 1. "
     "§5: Say 1, two times, two plus, one joining. 2+3+3+5+6.")
case("d-lazy", ["18.4 item 2", "point 41"], "divisions by zero in values and conditions that are not reached",
     L("§1 Let x be 1 divided by 0 if false, otherwise 2 plus 3.",
       "§2 Let y be 1 if true, 2 if 1 divided by 0 is 1, otherwise 1 divided by 0.", "§3 Say x plus y."),
     RUN(7, [A(1, 0, I(5)), A(2, 1, I(1)), S(3, "6")]), "Let 1, asked 1, plus 1; Let 1, asked 1; Say 1, plus 1.")
case("d-refusal-in-condition", ["18.4 item 5", "point 40"], "the second condition refuses",
     L("§1 Let x be 1 if false, 2 if 1 divided by 0 is 1, otherwise 3."), RUN(4, [STOP(1, "DIVISION-BY-ZERO")]),
     "Let 1, asked 1, asked 1, division 1.")
case("d-set-promotes", ["18.4 items 3, 5", "point 40"], "a Set of a fixed variable to one of two whole numbers",
     L("§1 Let x be 1.5.", "§2 Set x to 1 if false, otherwise 2.", "§3 Say x."),
     RUN(5, [A(1, 0, X(3, 2)), A(2, 0, X(2)), S(3, "2.0")]), "Let 1; Set 1, asked 1, the promotion of the chosen value 1; Say 1.")
case("d-mixed-types", ["18.4 item 3", "18.10", "point 39"], "a whole number beside a fixed one", L("§1 Let fee be 0 if true, otherwise 2.50."), TYPE,
     "no promotion between the values; 18.10's own example.")
case("d-list-goes-on", ["18.4 item 3", "18.9", "point 35"], "18.9's lists",
     L("§1 Let ok be true.", "§2 Let ys be the list 1, 2 if ok, otherwise the list 4.", "§3 Say ys."),
     RUN(5, [A(1, 0, B(1)), A(2, 1, LI(1, 2)), S(3, "[1, 2]")]),
     "the list goes on over its comma and ends before `if`. Let 1; Let 1, asked 1, the list 1; Say 1.")
case("d-condition-swallows", ["18.4 item 1", "§11 item 34", "point 35"], "a trap: a condition that ends with a list literal",
     L("§1 Let s be \"[1]\".", "§2 Let t be \"a\" if s is \"\" followed by the list 1, \"b\" if true, otherwise \"c\"."), SYN,
     "the list goes on over the comma before a text, so \"b\" is its second item; then an `if` stands where a comma must.", "§11 item 34")
case("d-condition-parentheses", ["18.4 item 1", "point 35"], "the same with the list in parentheses",
     L("§1 Let s be \"[1]\".", "§2 Let t be \"a\" if s is \"\" followed by (the list 1), \"b\" if true, otherwise \"c\".", "§3 Say t."),
     RUN(7, [A(1, 0, T("[1]")), A(2, 1, T("a")), S(3, "a")]), "Let 1; Let 1, asked 1, the list 1, joined 1, compared 1; Say 1.")
case("d-inline-if", ["18.4 item 8", "point 32"], "18.4's own If, once with its arm and once with its otherwise",
     L("§1 Let x be 0.", "§2 If x is 0, set x to 1 if x is 5, otherwise 2; otherwise, set x to 3.",
       "§3 If x is 0, set x to 1 if x is 5, otherwise 2; otherwise, set x to 3.", "§4 Say x."),
     RUN(10, [A(1, 0, I(0)), A(2, 0, I(2)), A(3, 0, I(3)), S(4, "3")]),
     "Let 1. §2: arm 1, comparison 1, Set 1, asked 1, comparison 1. §3: arm 1, comparison 1, false; Set 1. Say 1.")
case("d-otherwise-clause", ["18.4 item 1", "§11 item 18", "point 36"], "the form in an Otherwise clause",
     L("§1 If false, say 1.", "§2 Otherwise, let y be 1 if false, otherwise 2."), RUN(3, [A(2, 0, I(2))]),
     "§1's arm 1; Let 1, asked 1. The event names the Otherwise clause.")
case("d-comma-behind-otherwise", ["18.4 item 1", "point 32"], "a comma behind `otherwise`", L("§1 Let x be 1 if true, otherwise, 2."), SYN,
     "\"No comma stands behind `otherwise`.\"")
case("d-semicolon", ["18.4 items 1, 8", "point 32"], "an If whose Set has a case and no `otherwise` of its own",
     L("§1 Let x be 1.", "§2 If true, set x to 1 if true; otherwise, set x to 2."), SYN,
     "behind the case a comma must stand; the semicolon belongs to the If and comes too early.")
case("d-semicolon-in-let", ["18.4 item 1", "point 32"], "a semicolon before `otherwise`", L("§1 Let x be 1 if true; otherwise 2."), SYN,
     "the form has a comma there.", added="its plant was missed: the text above has a comma behind `otherwise` too")
case("d-lists-of-two-types", ["18.4 item 3", "point 39"], "a list of whole and a list of fixed numbers",
     L("§1 Let xs be the list 1 if true, otherwise the list 2.5."), TYPE, "two types as they are written; no promotion between the values.",
     added="the second pass over §18: \"a value may be a list\" had no refused neighbour")
case("d-otherwise-chain", ["18.4 item 1", "point 34"], "a second case behind `otherwise`",
     L("§1 Let x be 1 if false, otherwise 2 if true, otherwise 3."), SYN, "behind `otherwise` stands an E, no new V.")
case("d-set-item", ["18.4 item 1", "point 37"], "the form behind `Set item`",
     L("§1 Let xs be the list 1.", "§2 Set item 1 of xs to 1 if true, otherwise 2."), SYN, "named in item 1 among the places that take none.")
case("d-say", ["18.4 item 1", "point 37"], "the form behind Say", L("§1 Say 1 if true, otherwise 2."), SYN, "named in item 1.")
case("d-parentheses", ["18.4 item 1", "point 37"], "the form inside parentheses", L("§1 Let x be (1 if true, otherwise 2)."), SYN,
     "\"a value inside another\" takes none.")
case("d-define", ["18.4 item 1", "point 37"], "the form as a rule's definition", L("§1 Define r as 1 if true, otherwise 2.", "§2 Say r."), SYN,
     "named in item 1.")
case("d-order-condition-first", ["18.4 item 4", "point 38"], "a condition that is no truth value, then an unknown value",
     L("§1 Let x be 1 if 2, y if true, otherwise 3."), TYPE, "the condition's type is checked at that condition, before the next value.")
case("d-order-value-type", ["18.4 item 4", "point 38"], "a second value of another type, with an unknown condition",
     L("§1 Let x be 1 if true, 2.5 if y, otherwise 3."), TYPE, "that a value has the first one's type is checked at that value, before its condition.")
case("d-order-set-fit-last", ["18.4 item 3", "§13", "point 38"], "texts for a whole-number variable, with an unknown condition",
     L("§1 Let x be 1.", "§2 Set x to \"a\" if y, otherwise \"b\"."), UNDECLARED,
     "whether the value fits x is asked when the whole form has its type.")
case("d-order-counter-first", ["18.4 item 4", "§11 item 29", "point 38"], "a Set of a counter, with a condition that is no truth value",
     L("§1 For each i from 1 to 2, set i to 1 if 2, otherwise 3."), READONLY, "Set checks its variable before its value.")
case("d-not-chosen-is-checked", ["18.4 item 4", "point 41"], "a literal too large in a value that no run reaches",
     L("§1 Let x be 1 if true, otherwise 9223372036854775808."), RANGE, "all parts are compiled.")
case("d-tree-62", ["18.4 item 6", "point 42"], "a first value 62 levels deep",
     L("§1 Let x be %s if true, otherwise 1." % plus(62)), RUN(63, [A(1, 0, I(62))]),
     "Let 1, the form 1, 62: 64, allowed. Let 1, asked 1, 61 additions.", "§18.4, §13")
case("d-tree-63", ["18.4 item 6", "point 42"], "one term more", L("§1 Let x be %s if true, otherwise 1." % plus(63)), DEEP,
     "65 levels; without the form a Let may hold 63.", "§18.4, §13")
case("d-nesting-24", ["18.4 item 6", "§13", "point 42"], "a first value whose number is the twenty-fourth atom",
     L("§1 Let x be %s if true, otherwise 2." % par(23, "1")), RUN(2, [A(1, 0, I(1))]),
     "23 parentheses and the 1: 24. The form itself is no atom position. Let 1, asked 1.", "§18.4, §13",
     added="the third pass over §18: `the form is no atom position` had no case")
case("d-hundred-cases", ["18.4 item 6"], "a hundred cases",
     L("§1 Let x be %s, otherwise 101." % ", ".join("%d if false" % k for k in range(1, 101))), RUN(101, [A(1, 0, I(101))]),
     "one node, however many cases. Let 1, a hundred asked.", "§18.4, §13")

# ================================================================ 18.5
section("18.5 A number as a text with N decimals", "§18.5")
case("e-table", ["18.5's table", "18.5 item 4", "point 49"], "the rows of the table that run, and two more Fix",
     L("§1 Say 1250 divided by 100 to 2 decimals.", "§2 Say 2 divided by 3 to 2 decimals.", "§3 Say -1 divided by 8 to 2 decimals.",
       "§4 Say 0.125 to 2 decimals.", "§5 Say 7 to 1 decimals.", "§6 Say the quotient of 7 by 2 to 1 decimals.",
       "§7 Say 2.675 to 2 decimals.", "§8 Say 0.95 to 1 decimals."),
     RUN(21, [S(1, "12.50"), S(2, "0.67"), S(3, "-0.13"), S(4, "0.13"), S(5, "7.0"), S(6, "3.0"), S(7, "2.68"), S(8, "0.9")]),
     "Say 1, the text 1; the division 1 in §1 to §3, the minus 1 in §3, the quotient 1 in §6: 3, 3, 4, 2, 2, 3, 2, 2. The Fix 2.675 is "
     "11489037517/2^32, above 2.675 (11489037516.8), so 2.68; the Fix 0.95 is 4080218931/2^32, below 0.95 (4080218931.2), so 0.9.")
case("e-table-refused", ["18.5 item 7", "point 51"], "the table's row with a division inside a sum",
     L("§1 Say 1 plus 1 divided by 3 to 2 decimals."), RUN(2, [STOP(1, "INEXACT-DIVISION")]),
     "the outermost construct is the sum; the division in it is today's. Say 1, division 1.")
case("e-ties-and-carries", ["18.5 items 4, 5, 7", "points 49, 50"], "halves go away from zero on both sides; a carry through the point",
     L("§1 Say 1 divided by 4 to 1 decimals.", "§2 Say 3 divided by 4 to 1 decimals.", "§3 Say -5 divided by 4 to 1 decimals.",
       "§4 Say 1 divided by -8 to 2 decimals.", "§5 Say -3 divided by -8 to 2 decimals.", "§6 Say 999 divided by 1000 to 2 decimals.",
       "§7 Say 9.96 to 1 decimals.", "§8 Say -999 divided by 1000 to 2 decimals."),
     RUN(28, [S(1, "0.3"), S(2, "0.8"), S(3, "-1.3"), S(4, "-0.13"), S(5, "0.38"), S(6, "1.00"), S(7, "10.0"), S(8, "-1.00")]),
     "0.25, 0.75, -1.25, -0.125, 0.375, 0.999, 9.9599999999627…, -0.999. Say, division, text: 3, and 1 for each minus: 3, 3, 4, 4, 5, 3; "
     "§7 has no division: 2; §8 4.")
case("e-near-ties", ["18.5 items 4, 7", "point 52"], "just below and above a half; and the same quotient of whole numbers and of a Fix",
     L("§1 Say 1249999999 divided by 10000000000 to 2 decimals.", "§2 Say 1250000001 divided by 10000000000 to 2 decimals.",
       "§3 Say 1 divided by 2000000000 to 9 decimals.", "§4 Say 1.0 divided by 2000000000 to 9 decimals.",
       "§5 Say 1 divided by 4.0 to 1 decimals."),
     RUN(17, [S(1, "0.12"), S(2, "0.13"), S(3, "0.000000001"), S(4, "0.000000000"), S(5, "0.3")]),
     "0.1249999999 and 0.1250000001. 0.0000000005 is a half at the ninth place. As a Fix it is 2^32/2000000000 = 2.147 rounded to 2, "
     "that is 2/2^32 = 0.00000000046…, below the half. 1/4.0 is the Fix 0.25. 3, 3, 3, and with one promotion 4, 4.")
case("e-floats", ["18.5 items 4, 5", "18.5's table", "points 49, 50"], "Floats as they are stored; the Float -0.0",
     L("§1 Decimals are floats.", "§2 Say 2.675 to 2 decimals.", "§3 Say 0.25 to 1 decimals.", "§4 Say 1.005 to 2 decimals.",
       "§5 Say 100000000000000000000000.0 to 1 decimals.", "§6 Say -0.0 to 2 decimals.", "§7 Say -0.0."),
     RUN(13, [S(2, "2.67"), S(3, "0.3"), S(4, "1.00"), S(5, "99999999999999991611392.0"), S(6, "0.00"), S(7, "-0.0")]),
     "2.67499999999999982…, 0.25, 1.00499999999999989…; 10^23 = 2^23 * 5^23 lies half way between two Floats, the even one is "
     "99999999999999991611392. Say 1, text 1; §6 and §7 one minus.")
case("e-sign-of-zero", ["18.5 item 5", "point 50"], "results whose digits are all 0, and neighbours that keep a sign",
     L("§1 Say -0.001 to 2 decimals.", "§2 Say -0.006 to 2 decimals.", "§3 Say -1 divided by 200 to 2 decimals.",
       "§4 Say -1 divided by 201 to 2 decimals.", "§5 Say 0 divided by -5 to 2 decimals."),
     RUN(18, [S(1, "0.00"), S(2, "-0.01"), S(3, "-0.01"), S(4, "0.00"), S(5, "0.00")]),
     "-0.005 is a half and goes to -0.01; -1/201 = -0.004975… goes to 0. Say, minus, text: 3, 3; with the division 4, 4, 4.")
case("e-extremes", ["18.5 item 7", "point 52"], "the smallest whole number, alone and divided by -1; nothing overflows",
     L("§1 Let low be -9223372036854775807 minus 1.", "§2 Say low to 1 decimals.", "§3 Say low divided by -1 to 2 decimals.",
       "§4 Say 9223372036854775807 divided by 9223372036854775807 to 9 decimals."),
     RUN(12, [A(1, 0, I(-9223372036854775808)), S(2, "-9223372036854775808.0"), S(3, "9223372036854775808.00"), S(4, "1.000000000")]),
     "2^63 is no whole number of the language, but the text is made of the exact quotient. Let 1, minus 1, minus 1; Say 1, text 1; Say 1, "
     "minus 1, division 1, text 1; Say 1, division 1, text 1.")
case("e-division-by-zero", ["18.5 items 7, 9", "§11 G4", "point 54"], "a whole number divided by 0",
     L("§1 Say 5 divided by 0 to 2 decimals."), RUN(2, [STOP(1, "DIVISION-BY-ZERO")]),
     "Say 1, the division 1, which refuses; the text's 1 is never reached.", "twin reading",
     "the digits are made in one step behind both counts", "quotient-refused-late", RUN(3, [STOP(1, "DIVISION-BY-ZERO")]))
case("e-infinity", ["18.5 items 6, 9", "point 55"], "an infinity",
     L("§1 Decimals are floats.", "§2 Say 1.0 divided by 0.0.", "§3 Say 1.0 divided by 0.0 to 2 decimals."),
     RUN(5, [S(2, "Infinity"), STOP(3, "NOT-FINITE")]), "Say 1, division 1; Say 1, division 1, the text 1 and the refusal behind it.")
case("e-nan", ["18.5 items 6, 9", "point 55"], "a NaN", L("§1 Decimals are floats.", "§2 Say 0.0 divided by 0.0 to 1 decimals."),
     RUN(3, [STOP(2, "NOT-FINITE")]), "Say 1, division 1, text 1.")
case("e-outermost", ["18.5 item 7", "points 51, 58"], "divisions that stand on top",
     L("§1 Let a be 7.", "§2 Let b be 3.", "§3 Say a times 2 divided by b to 2 decimals.", "§4 Say ((a divided by b)) to 2 decimals.",
       "§5 Say -a divided by b to 2 decimals.", "§6 Say the negation of a divided by b to 2 decimals.", "§7 Say a / b to 2 decimals.",
       "§8 Say (a divided by b to 2 decimals).", "§9 Say 6 divided by 3 divided by 4 to 2 decimals."),
     RUN(27, [A(1, 0, I(7)), A(2, 1, I(3)), S(3, "4.67"), S(4, "2.33"), S(5, "-2.33"), S(6, "-2.33"), S(7, "2.33"), S(8, "2.33"), S(9, "0.50")]),
     "14/3, 7/3, -7/3, -7/3, 7/3, 7/3 and 2/4. Two Lets; Say, division, text: 3; one more each for the times, the minus, the negation and "
     "the first division of §9, which is exact: 2+4+3+4+4+3+3+4.")
case("e-minus-outside", ["18.5 item 7", "point 51"], "the minus outside the parentheses",
     L("§1 Say -(1 divided by 3) to 2 decimals."), RUN(2, [STOP(1, "INEXACT-DIVISION")]),
     "the outermost construct is the minus. Say 1, division 1.")
case("e-first-of-two", ["18.5 item 7", "point 51"], "two divisions, the first not exact",
     L("§1 Say 1 divided by 3 divided by 2 to 2 decimals."), RUN(2, [STOP(1, "INEXACT-DIVISION")]),
     "(1/3)/2: the first division is A, \"one inside E\". Say 1, division 1.")
case("e-converted-division", ["18.5 item 7", "point 51"], "a conversion on top of the division",
     L("§1 Say (1 divided by 3) as a fixed to 2 decimals."), RUN(2, [STOP(1, "INEXACT-DIVISION")]),
     "the outermost construct is the conversion. Say 1, division 1.")
case("e-reach", ["18.5 item 1", "points 43, 60"], "how far the form reaches",
     L("§1 Say 1 plus 2 to 1 decimals.", "§2 Say \"a\" followed by 1 plus 2 to 1 decimals.",
       "§3 Say 5 to 1 decimals followed by 6 to 2 decimals followed by 7.", "§4 Say 5 to 1 decimals is \"5.0\".",
       "§5 Say \"5.0\" is 5 to 1 decimals and not 5 to 1 decimals is \"5.00\".", "§6 Say the larger of 1 and 2 to 1 decimals."),
     RUN(25, [S(1, "3.0"), S(2, "a3.0"), S(3, "5.06.007"), S(4, "true"), S(5, "true"), S(6, "2.0")]),
     "§1: Say, plus, text. §2: the same and one joining. §3: Say, two texts, two joinings. §4: Say, text, comparison. §5: Say, text, "
     "comparison, and, text, comparison, not. §6: Say, larger, text. 3+4+5+3+7+3.")
case("e-set", ["18.5 item 1", "point 44"], "two `to` in one Set",
     L("§1 Let t be \"\".", "§2 Set t to 3 to 2 decimals.", "§3 Say t."),
     RUN(4, [A(1, 0, T("")), A(2, 0, T("3.00")), S(3, "3.00")]), "the first `to` is Set's, the second the form's. Let 1; Set 1, text 1; Say 1.",
     added="the second pass over §18: the only two `to` that can stand in a text that runs")
case("e-append", ["18.5 item 1", "point 44"], "two `to` in one Append", L("§1 Let xs be the list 1.", "§2 Append 2 to 2 decimals to xs."), TYPE,
     "the first `to` is the form's, the second Append's: a Text for a list of whole numbers.")
case("e-loop-bound", ["18.5 item 1", "point 44"], "the form as a loop's bound without parentheses",
     L("§1 For each i from 1 to 2 decimals, say i."), SYN, "the bounds are 1 and 2; `decimals` is left over.")
case("e-loop-bound-upper", ["18.5 item 1", "point 44"], "the form as the upper bound without parentheses",
     L("§1 For each i from 1 to 2 to 2 decimals, say i."), SYN, "the bounds are 1 and 2; the second `to` is left over.",
     added="its plant was missed: with the text above both readings end in SYNTAX")
case("e-list-item", ["18.5 item 1", "point 44"], "the form as a list's item without parentheses",
     L("§1 Say the list 1 to 2 decimals, 3."), SYN,
     "the list ends before `to`, the form takes the whole sum, which is the list, and the comma is left over.",
     added="the second pass over §18: of the three places named only two had a case")
case("e-operand", ["18.5 item 1"], "the form as an operand without parentheses", L("§1 Say the sum of 1 to 2 decimals and 3."), SYN,
     "behind the first operand of `the sum of` an `and` must stand.")
case("e-twice", ["18.5 item 1", "point 48"], "the form twice", L("§1 Say 1 to 2 decimals to 1 decimals."), SYN, "\"A part takes it once.\"")
case("e-n-zero", ["18.5 item 3", "point 46"], "no decimals", L("§1 Say 1 to 0 decimals."), RANGE, "N is from 1 to 9.")
case("e-n-ten", ["18.5 item 3", "point 46"], "ten decimals", L("§1 Say 1 to 10 decimals."), RANGE, "N is from 1 to 9.")
case("e-n-with-a-point", ["18.5 item 3", "point 45"], "N with a point, behind an unknown name", L("§1 Say y to 2.0 decimals."), SYN,
     "SYNTAX is phase 3, before UNDECLARED.")
case("e-n-zero-in-front", ["18.5 item 3", "point 47"], "N written 02", L("§1 Say 1 to 02 decimals."), RUN(2, [S(1, "1.00")]),
     "02 is the number 2, as everywhere. Say 1, text 1.", "twin reading", "as written it is none of 1 to 9", "n-one-digit", RANGE)
case("e-order-type-before-n", ["18.5 item 8", "point 56"], "a text for E, and no decimals", L("§1 Say \"a\" to 0 decimals."), TYPE,
     "E, then that it is a number, then N.")
case("e-order-n-before-next", ["18.5 item 8", "§13", "point 56"], "no decimals, then an unknown name", L("§1 Say 1 to 0 decimals followed by y."), RANGE,
     "the first part completely before the second.")
case("e-tree-62", ["18.5 item 10"], "an E 62 levels deep", L("§1 Say %s to 1 decimals." % plus(62)), RUN(63, [S(1, "62.0")]),
     "Say 1, the form 1, 62: 64, allowed. Say 1, 61 additions, text 1.", "§18.5, §13")
case("e-tree-63", ["18.5 item 10"], "one term more", L("§1 Say %s to 1 decimals." % plus(63)), DEEP, "65 levels.", "§18.5, §13")
case("e-tree-division-62", ["18.5 item 10", "point 57"], "a division of whole numbers whose A is 62 levels deep",
     L("§1 Say %s divided by 2 to 1 decimals." % times(62)), RUN(64, [S(1, "0.5")]),
     "in case 7 one node stands over A and B: 1, 1, 62. With a level for the division it would be 65. Say 1, 61 products, division 1, text 1.",
     "§18.5, §13")
case("e-tree-division-63", ["18.5 item 10", "point 57"], "one factor more", L("§1 Say %s divided by 2 to 1 decimals." % times(63)), DEEP,
     "65 levels.", "§18.5, §13")
case("e-tree-division-fixed", ["18.5 item 10", "§14 item 7", "point 57"], "the same depth with a Fix on top of A",
     L("§1 Say %s divided by 2 to 1 decimals." % times(62, "1.0")), RUN(126, [S(1, "0.5")]),
     "the parse cannot know the types: one node over A and B wherever the outermost construct is written as a division. Say 1; 61 products, "
     "each with a promotion: 122; the 2 promoted 1, division 1, text 1.", "twin reading",
     "a node over E and the division's own below it: 65 levels", "decimals-over-division", DEEP)
case("e-tree-parentheses", ["18.5 item 7", "§14 item 7", "point 58"], "parentheses round the whole of the deep division",
     L("§1 Say (%s divided by 2) to 1 decimals." % times(62)), RUN(64, [S(1, "0.5")]),
     "they change nothing: 64 levels still. (24 nested atoms are far off.) Counted as before.", "§18.5, §14")
case("e-nesting-24", ["18.5 item 3", "§13", "point 59"], "E at the twenty-fourth place", L("§1 Say %s to 2 decimals." % par(23, "1")),
     RUN(2, [S(1, "1.00")]), "23 parentheses and the 1. Neither the form nor N is an atom. Say 1, text 1.", "§18.5, §13")

# ================================================================ 18.6
section("18.6 A procedure with values", "§18.6")
BILL = ["§1 To bill the item with the text name, quantity and price, do the following."]
case("f-example", ["18.6's example", "18.6 item 5"], "the section's own example",
     L(*(BILL + ["§1.1 Say name followed by \": \" followed by quantity followed by \" at \" followed by price.",
                 "§2 Bill the item with \"Coffee\", quantity: 3 and price: 280."])),
     RUN(9, [A(3, 0, T("Coffee")), A(3, 1, I(3)), A(3, 2, I(280)), S(2, "Coffee: 3 at 280")]),
     "the call 1, three values of 1; Say 1, five parts joined 4. The values' events name the call's clause, the Say its own.")
case("f-callers-names", ["18.6 items 3, 5", "points 69, 75"], "a caller's variable of the same name; the bare name and Perform",
     L("§1 To double with n, do the following.", "§1.1 Say n times 2.", "§2 Let n be 5.", "§3 Double with n plus 1.",
       "§4 Perform double with n.", "§5 Say n."),
     RUN(11, [A(3, 1, I(5)), A(4, 0, I(6)), S(2, "12"), A(5, 0, I(5)), S(2, "10"), S(6, "5")]),
     "Let 1. §3: call 1, value 1, plus 1, Say 1, times 1. §4: call 1, value 1, Say 1, times 1. Say 1. The value's n has number 0, the "
     "Let's 1, and it stays 5.")
case("f-all-kinds", ["18.6 items 1, 5", "§5", "points 62, 76"], "the five kinds, two promotions, an `and` in parentheses",
     L("§1 To show with the integer a, the fixed b, the float c, the truth value d and the text e, do the following.",
       "§1.1 Say a followed by \" \" followed by b followed by \" \" followed by c followed by \" \" followed by d followed by \" \" "
       "followed by e.", "§2 Show with a: 1, b: 2, c: 3, (true and false) and e: \"x\"."),
     RUN(18, [A(3, 0, I(1)), A(3, 1, X(2)), A(3, 2, F(3.0)), A(3, 3, B(0)), A(3, 4, T("x")), S(2, "1 2.0 3.0 false x")]),
     "call 1; a 1; b 1 and promoted 1; c 1 and promoted 1; d 1 and its `and` 1; e 1: 9. Say 1, nine parts joined 8. The numbers are one "
     "group of three and are named; the one truth value need not be.")
case("f-second-value-refuses", ["18.6 item 5", "point 74"], "the first value is stored before the second is worked out",
     L("§1 To go with a and b, do the following.", "§1.1 Say a.", "§2 Go with a: 1 and b: 1 divided by 0."),
     RUN(4, [A(3, 0, I(1)), STOP(3, "DIVISION-BY-ZERO")]), "call 1, a 1, b 1, division 1. The refusal names the call.")
case("f-promotion-refuses", ["18.6 item 5", "§5"], "a whole number too large for a fixed one",
     L("§1 To go with the fixed x, do the following.", "§1.1 Say x.", "§2 Go with 3000000000."), RUN(3, [STOP(3, "OVERFLOW")]),
     "3000000000 is over 2^31. Call 1, value 1, promotion 1, refused there; no event A.")
case("f-inline", ["18.6 item 5", "§11 item 18", "point 74"], "calls in both arms of an If and in an Otherwise clause",
     L("§1 To show with n, do the following.", "§1.1 Say n.", "§2 If true, show with 1; otherwise, show with 2.", "§3 If false, say 0.",
       "§4 Otherwise, show with 3."),
     RUN(8, [A(3, 0, I(1)), S(2, "1"), A(5, 0, I(3)), S(2, "3")]),
     "§2: arm 1, call 1, value 1, Say 1. §3: arm 1; §4: call 1, value 1, Say 1. The value of §4 names clause 5, the arm's own.")
case("f-call-in-a-body", ["18.6 items 3, 5"], "a procedure that hands its value on",
     L("§1 To show with the text line, do the following.", "§1.1 Say line.", "§2 To greet with the text name, do the following.",
       "§2.1 Show with \"Hello \" followed by name.", "§3 Greet with \"Ada\"."),
     RUN(6, [A(5, 1, T("Ada")), A(4, 0, T("Hello Ada")), S(2, "Hello Ada")]),
     "call 1, value 1; call 1, value 1, joined 1; Say 1. The inner value names §2.1, clause 4.")
case("f-with-in-names", ["18.6 items 1, 2, 3, 8", "18.7 item 1", "points 61, 67"], "names that begin with `with`, a value named `with`, a value "
     "named as its procedure",
     L("§1 To with care, do the following.", "§1.1 Say 1.", "§2 To pay with with, do the following.", "§2.1 Say with.",
       "§3 To with with n, do the following.", "§3.1 Say n.", "§4 To go with go, do the following.", "§4.1 Say go.", "§5 With care.",
       "§6 With with 3.", "§7 Pay with with: 4.", "§8 Go with 5."),
     RUN(11, [S(2, "1"), A(10, 1, I(3)), S(6, "3"), A(11, 0, I(4)), S(4, "4"), A(12, 2, I(5)), S(8, "5")]),
     "the name ends at the first `with` behind its first word: \"with care\", \"pay\", \"with\", \"go\". §5 2; the others call 1, value 1, Say 1. "
     "Procedure \"go\" is defined when its body ends, so its value may be named go. (§2 stands before §3, else its value would have "
     "the name of a procedure already defined.)")
case("f-with-and-no-name", ["18.6 item 1", "point 61"], "`with` and no value's name", L("§1 To pay with, do the following.", "§1.1 Say 1."), SYN,
     "\"one at least\". Today it is a procedure named \"pay with\".")
case("f-text-and-truth-as-names", ["18.6 item 1", "point 62"], "`text` and `truth` as names, then `text` as both",
     L("§1 To add with text, truth and n, do the following.", "§1.1 Say text plus truth plus n.",
       "§2 To show with the text text, do the following.", "§2.1 Say text.", "§3 Add with text: 1, truth: 2 and n: 3.", "§4 Show with \"a\"."),
     RUN(10, [A(5, 0, I(1)), A(5, 1, I(2)), A(5, 2, I(3)), S(2, "6"), A(6, 3, T("a")), S(4, "a")]),
     "behind the first `text` stands a comma, behind `truth` an `and`: three whole numbers. Call 1, three values, Say 1, two additions; "
     "call 1, value 1, Say 1.")
case("f-kind-for-one-name", ["18.6 item 1", "point 63"], "a trap: a kind holds for its own name only",
     L("§1 To show with the fixed width and height, do the following.", "§1.1 Say height.", "§2 Show with width: 1.5 and height: 2.5."), TYPE,
     "height is a whole number, and 2.5 does not fit.")
case("f-the-behind-the-kind", ["18.6 item 1", "§11 item 26", "point 5"], "`the` once more behind the kind",
     L("§1 To show with the integer the n, do the following.", "§1.1 Say n.", "§2 Show with 4."), RUN(3, [A(3, 0, I(4)), S(2, "4")]),
     "X is an identifier with `the` before it where item 26 allows it, and it allows it at any identifier position. Call, value, Say.",
     "twin reading", "the grammar's own `the` is the only one", "kind-bare-name", SYN)
case("f-the-the", ["18.6 item 1", "§4", "point 5"], "`the` twice before a name without a kind",
     L("§1 To show with the the n, do the following.", "§1.1 Say n.", "§2 Show with 4."), SYN,
     "§4: `the` is a filler only where the next word is not reserved, and `the` is.", "§4")
case("f-call-two-ands", ["18.6 item 2", "point 65"], "three values joined by two `and`s",
     L("§1 To add with a, b and c, do the following.", "§1.1 Say a.", "§2 Add with a: 1 and b: 2 and c: 3."), SYN,
     "`h (\",\" h)* [\"and\" h]`: the second `and` is left over.")
case("f-definition-comma-and", ["18.6 item 1", "point 64"], "a comma before the `and` of the definition",
     L("§1 To add with a, and b, do the following.", "§1.1 Say a."), SYN, "`p (\",\" p)* [\"and\" p]`.")
case("f-and-of-the-sum", ["18.6 item 2", "18.9", "point 65"], "18.9's sum in a value; then a list in parentheses",
     L(*(BILL + ["§1.1 Say name followed by \" \" followed by quantity times price.",
                 "§2 Bill the item with \"x\", quantity: the sum of 1 and 2 and price: 3.",
                 "§3 Bill the item with \"x\" followed by (the list 1, 2), quantity: 2 and price: 3."])),
     RUN(19, [A(3, 0, T("x")), A(3, 1, I(3)), A(3, 2, I(3)), S(2, "x 9"), A(4, 0, T("x[1, 2]")), A(4, 1, I(2)), A(4, 2, I(3)), S(2, "x[1, 2] 6")]),
     "§2: call 1, values 3, the sum 1; Say 1, times 1, joined 2. §3: call 1, values 3, the list 1, joined 1; the Say 4 again. 9+10.")
case("f-list-swallows-a-name", ["18.6 item 2", "§11 item 34", "point 66"], "a trap: a list literal before the next value's name",
     L("§1 To show with the text line and price, do the following.", "§1.1 Say line.",
       "§2 Show with \"x\" followed by the list 1, 2 and price: 3."), SYN,
     "the list goes on over `and` before a word that is not reserved, so price is its third item, and the `:` is left over.", "§11 item 34")
case("f-and-is-two-values", ["18.6 items 2, 4", "point 65"], "a trap: `true and false` for one truth value",
     L("§1 To check with the truth value ok, do the following.", "§1.1 Say ok.", "§2 Check with true and false."), COUNT,
     "an `and` between values divides them; as a condition it stands in parentheses.")
case("f-comparison", ["18.6 item 2"], "a comparison as a value without parentheses",
     L("§1 To check with the truth value ok, do the following.", "§1.1 Say ok.", "§2 Check with 1 is 1."), SYN, "a value is a `cat`; `is` is left over.")
case("f-visible-name", ["18.6 items 3, 4", "points 67, 71"], "a value named as a variable before it, and an unknown name in the body",
     L("§1 Let n be 1.", "§2 To show with n, do the following.", "§2.1 Say y."), REDECLARED, "the values before the body.")
case("f-name-of-a-later-rule", ["18.6 item 3", "§11 item 47", "point 67"], "a value named as a rule defined further on",
     L("§1 To show with r, do the following.", "§1.1 Say r.", "§2 Define r as 1."), REDECLARED, "rules are collected first, wherever they stand.")
case("f-name-of-a-procedure", ["18.6 item 3", "§13", "point 67"], "a value named as an earlier procedure, in other letters",
     L("§1 To go, do the following.", "§1.1 Say 1.", "§2 To show with Go, do the following.", "§2.1 Say 2."), REDECLARED,
     "a procedure's name is compared lowercased.")
case("f-one-name-twice", ["18.6 item 3", "18.6 item 5", "point 68"], "two values of one name",
     L("§1 To go with n and n, do the following.", "§1.1 Say 1."), REDECLARED, "\"as in a Let\": the second Let of a name is.")
case("f-body-sets-it", ["18.6 item 3", "point 69"], "the body sets a value", L("§1 To go with n, do the following.", "§1.1 Set n to 2."), READONLY,
     "read-only, as a counter is.")
case("f-let-in-the-body", ["18.6 item 3", "point 69"], "the body declares a value's name", L("§1 To go with n, do the following.", "§1.1 Let n be 2."),
     REDECLARED, "the name is seen in the body.", added="its plant was missed")
case("f-one-name-two-counts", ["18.6 item 4", "§13", "point 73"], "a second procedure of the same name, with a value",
     L("§1 To go, do the following.", "§1.1 Say 1.", "§2 To go with n, do the following.", "§2.1 Say n."), REDECLARED,
     "both are named \"go\": the name ends before `with`. Nothing chooses by the number of values.", "§18.6, §13", added="its plant was missed")
case("f-list-is-no-value", ["18.6 item 1", "point 76"], "a list handed over", L("§1 To go with n, do the following.", "§1.1 Say n.",
     "§2 Let xs be the list 1.", "§3 Go with xs."), TYPE, "\"A list is no value.\"",
     added="the second pass over §18: the sentence had no case")
case("f-numbers", ["18.6 items 1, 3", "point 70"], "numbers of values, of the body's names, of later ones; commas alone between the values",
     L("§1 To go with a, b, do the following.", "§1.1 Let c be a plus b.", "§1.2 Say c.", "§2 Let d be 1.", "§3 Go with a: d, b: 2."),
     RUN(7, [A(4, 3, I(1)), A(5, 0, I(1)), A(5, 1, I(2)), A(2, 2, I(3)), S(3, "3")]),
     "a 0, b 1, c 2, d 3. Let 1; call 1, two values; Let 1, plus 1; Say 1.")
case("f-order-place-first", ["18.6 item 4", "§13", "point 71"], "a To inside an If, its value's name visible already",
     L("§1 Let n be 1.", "§2 If true, do the following.", "§2.1 To go with n, do the following.", "§2.1.1 Say n."), R("PROCEDURE-PLACE"),
     "a To checks its place first.")
case("f-procedure-name", ["18.6 item 1", "§3", "§11 item 20"], "a To with a value whose name is a statement word",
     L("§1 To say with n, do the following.", "§1.1 Say n."), R("PROCEDURE-NAME"),
     "the name is what stands before `with`: \"say\", a reserved word.", "§18.6, §11", added="the last look over the list of cases: no line with values asked for this code")
case("f-unknown-procedure", ["18.6 items 2, 4", "§13", "point 72"], "an unknown name in the first clause, then a call with a value of a procedure "
     "that nobody defines", L("§1 Say z.", "§2 Fly with y."), R("UNKNOWN-PROCEDURE"),
     "that the procedure is known is phase 3, over the whole text; `z` and `y` are phase 6.", "§18.6, §13", added="the last look over the list of cases: no line with values asked for this code")
case("f-unknown-after-syntax", ["18.6 item 2", "§13"], "the same with a value that does not parse", L("§1 Fly with 1 plus."), SYN,
     "§13: UNKNOWN-PROCEDURE \"only once the whole clause has parsed\"; the values are part of the clause.", "§18.6, §13",
     added="as f-unknown-procedure")
case("f-order-definition-first", ["18.6 item 4", "point 72"], "a call before the definition, with one value too many",
     L("§1 Go with 1 and 2.", "§2 To go with n, do the following.", "§2.1 Say n."), R("PERFORM-BEFORE-DEFINITION"),
     "the name before the number of values. (That both are numbers without names would be VALUE-NAME, later still.)")
case("f-one-too-many", ["18.6 item 4", "point 72"], "two values for one name, the second unknown",
     L("§1 To go with n, do the following.", "§1.1 Say n.", "§2 Go with 1 and y."), COUNT, "the number before the values.")
case("f-none-given", ["18.6 item 4"], "a call without values", L("§1 To go with n, do the following.", "§1.1 Say n.", "§2 Go."), COUNT,
     "\"also where one side has none\".")
case("f-none-wanted", ["18.6 item 4"], "a value, an unknown name, for a procedure without values",
     L("§1 To go, do the following.", "§1.1 Say 1.", "§2 Go with y."), COUNT, "\"also where one side has none\".")
case("f-order-value-by-value", ["18.6 item 4", "18.7 item 2", "points 72, 81"], "a first value that does not fit, a second that is unknown",
     L("§1 To go with the text a and b, do the following.", "§1.1 Say a.", "§2 Go with 1 and y."), TYPE,
     "each value and whether it fits, one after the other. One text and one number: no names are asked for.")
case("f-tree-63", ["18.6 item 6", "point 77"], "a value 63 levels deep", L("§1 To go with n, do the following.", "§1.1 Say n.", "§2 Go with %s." % plus(63)),
     RUN(65, [A(3, 0, I(63)), S(2, "63")]), "the call 1, its value below it 63: 64, allowed. Call 1, value 1, 62 additions, Say 1.", "§18.6, §13")
case("f-tree-64", ["18.6 item 6", "point 77"], "one term more", L("§1 To go with n, do the following.", "§1.1 Say n.", "§2 Go with %s." % plus(64)), DEEP,
     "65 levels.", "§18.6, §13")
case("f-premise", ["18.6 item 7", "§11 items 30, 32", "point 78"], "premises that name calls with values, one of them later; a certificate of a call",
     L("§1 To go with n, do the following.", "§1.1 Say n.", "§2 Go with 1.", "§3 We claim that true, by the certificate of §2, given §2 and §4.",
       "§4 Go with 2."),
     RUN(7, [A(3, 0, I(1)), S(2, "1"), C(4, 0, 1), A(5, 0, I(2)), S(2, "2")], ["claim 0 4 1 1 0 3 3"]),
     "a call 1, its value 1, its Say 1: 3, the certificate's cost. The claim 1. 3+1+3. The claim refers to clause 3.")
case("f-premise-no-values", ["18.6 item 7", "point 78"], "a premise that names a call without values",
     L("§1 To go, do the following.", "§1.1 Say 1.", "§2 Go.", "§3 We claim that true, given §2."), R("PREMISE-TARGET"), "\"as today\".")
case("f-premise-inline", ["18.6 item 7", "§13", "point 78"], "a premise that names an If with a call with values in it",
     L("§1 To go with n, do the following.", "§1.1 Say n.", "§2 If true, go with 1.", "§3 We claim that true, given §2."), R("PREMISE-TARGET"),
     "the clause's own statement is an If (§13: \"whatever it holds inline\").", "§18.6, §13")
case("f-today-refused", ["18.6 item 8", "point 79"], "a text of today that is refused now",
     L("§1 To pay with care, do the following.", "§1.1 Say 1.", "§2 Pay with care."), UNDECLARED, "care is a value now, and nothing has this name.")
case("f-today-new-law", ["18.6 item 8", "point 79"], "a text of today that runs on, with a longer record",
     L("§1 To pay with care, do the following.", "§1.1 Say 1.", "§2 Let care be 9.", "§3 Pay with care."),
     RUN(4, [A(3, 1, I(9)), A(4, 0, I(9)), S(2, "1")]), "Let 1, call 1, value 1, Say 1; without §18 it was 3 and two events.")
case("f-today-rule-refuses", ["18.6 item 8", "§6", "point 79"], "the word that is a value now is a rule, and it refuses",
     L("§1 Define n as 1, provided that false.", "§2 To go with N, do the following.", "§2.1 Say 1.", "§3 Go with n."),
     RUN(3, [STOP(4, "RULE-UNDEFINED")]), "call 1, value 1, the rule's use 1; its proviso is false. N is another name than n, so §2 is good.")

# ================================================================ 18.7
section("18.7 Names at a call", "§18.7")
QP = ["§1 To bill with quantity and price, do the following.", "§1.1 Say quantity times price."]
case("g-minus", ["18.7 items 1, 5", "18.6 item 3", "point 80"], "item 5's two good values",
     L(*(QP + ["§2 Let price be 9.", "§3 Bill with quantity: 3 and price: price - 3.", "§4 Bill with quantity: 3 and price: -3."])),
     RUN(13, [A(3, 2, I(9)), A(4, 0, I(3)), A(4, 1, I(6)), S(2, "18"), A(5, 0, I(3)), A(5, 1, I(-3)), S(2, "-9")]),
     "Let 1. Each call: 1, two values, the minus 1, Say 1, times 1: 6. A name counts nothing. quantity 0, price 1, the Let's price 2.")
case("g-minus-no-name", ["18.7 item 5", "point 80"], "item 5's bad one", L(*(QP + ["§2 Let price be 9.", "§3 Bill with quantity: 3 and price - 3."])), NAME,
     "`price - 3` is a value without a name.")
case("g-one-of-two", ["18.7 item 2", "point 81"], "two numbers, only the first named", L(*(QP + ["§2 Bill with quantity: 3 and 4."])), NAME,
     "\"a call names each value of that group\".")
case("g-only-the-second", ["18.7 item 2", "point 81"], "two numbers, only the second named", L(*(QP + ["§2 Bill with 3 and price: 4."])), NAME,
     "each value of the group, the first too.", added="its plant was missed")
case("g-exchanged", ["18.7 item 2", "point 83"], "both names, in the other order", L(*(QP + ["§2 Bill with price: 3 and quantity: 4."])), NAME,
     "a name is compared with the one at its place; it moves nothing.")
case("g-not-needed", ["18.7 items 1, 2", "points 80, 82"], "a group of two texts named, the only number not; single ones with and without a name",
     L("§1 To show with the text head, the text line and n, do the following.", "§1.1 Say head followed by line followed by n.",
       "§2 To note with the text line and n, do the following.", "§2.1 Say line followed by n.",
       "§3 Show with head: \"x\", line: \"y\" and 3.", "§4 Note with the line: \"a\" and 2.", "§5 Note with \"b\" and n: 3."),
     RUN(17, [A(5, 0, T("x")), A(5, 1, T("y")), A(5, 2, I(3)), S(2, "xy3"), A(6, 3, T("a")), A(6, 4, I(2)), S(4, "a2"), A(7, 3, T("b")),
              A(7, 4, I(3)), S(4, "b3")]),
     "§3: call 1, three values, Say 1, joined 2. §4, §5: call 1, two values, Say 1, joined 1. 7+5+5.")
case("g-as-spelled", ["18.7 item 1", "point 82"], "a name that need not stand, with a capital letter",
     L("§1 To note with the text line and n, do the following.", "§1.1 Say n.", "§2 Note with Line: \"a\" and 2."), NAME,
     "compared as spelled; a name that stands must be right.")
case("g-kinds-of-numbers", ["18.7 item 2", "point 81"], "a whole and a fixed number without names",
     L("§1 To go with a and the fixed b, do the following.", "§1.1 Say a.", "§2 Go with 1 and 2.5."), NAME, "whole, fixed and float are one group.")
case("g-truth-values", ["18.7 item 2", "point 81"], "two truth values without names",
     L("§1 To go with the truth value a and the truth value b, do the following.", "§1.1 Say a.", "§2 Go with true and false."), NAME,
     "truth values are a group too.")
case("g-order-count-first", ["18.7 item 3", "point 72"], "one value for two, and its name wrong", L(*(QP + ["§2 Bill with cost: 1."])), COUNT,
     "names are checked behind VALUE-COUNT.")
case("g-order-names-first", ["18.7 item 3", "point 72"], "an unknown name in the first value, no name before the second",
     L(*(QP + ["§2 Bill with quantity: y and 2."])), NAME, "all names before the first value.")
case("g-nesting-24", ["18.7 item 4", "point 84"], "a named value at the twenty-fourth place",
     L("§1 To go with n, do the following.", "§1.1 Say n.", "§2 Go with n: %s." % par(23, "1")), RUN(3, [A(3, 0, I(1)), S(2, "1")]),
     "23 parentheses and the 1; the name is no atom. Call, value, Say.", "§18.7, §13")

case("g-tree-63", ["18.7 item 4", "18.6 item 6", "point 84"], "a named value 63 levels deep",
     L("§1 To go with n, do the following.", "§1.1 Say n.", "§2 Go with n: %s." % plus(63)), RUN(65, [A(3, 0, I(63)), S(2, "63")]),
     "the call 1, its value 63: 64. The name is no level. Call 1, value 1, 62 additions, Say 1.", "§18.7, §13",
     added="the third pass over §18: `no trace in the tree` had no case")

# ================================================================ 18.8
section("18.8 A rule with one value", "§18.8")
case("h-example", ["18.8's example"], "the section's own example",
     L("§1 Define the money of amount as the quotient of amount by 100 followed by \" dollars\".", "§2 Say the money of 1250."),
     RUN(4, [S(2, "12 dollars")]), "Say 1, the use 1, the quotient 1, joined 1. The value leaves no event.")
case("h-reach", ["18.8 items 2, 5", "point 86"], "how much of what follows is the rule's value",
     L("§1 Define the double of n as n times 2.", "§2 Say the double of 3 plus 4.", "§3 Say the double of -3.",
       "§4 Say the double of the double of 3.", "§5 Say the double of (3 plus 4).", "§6 Say double of 5."),
     RUN(20, [S(2, "10"), S(3, "-6"), S(4, "12"), S(5, "14"), S(6, "10")]),
     "a use is 1 and its times 1. Say 1+2 and plus 1; Say 1, minus 1, 2; Say 1, 2, 2; Say 1, plus 1, 2; Say 1, 2.")
case("h-conversion", ["18.8 items 2, 5", "§4", "point 87"], "a trap: a conversion behind the value; and a promoted value",
     L("§1 Define half of the fixed x as x divided by 2.", "§2 Say the half of 2.5 rounded to an integer.", "§3 Say the half of 3.",
       "§4 Say (the half of 2.5) rounded to an integer."),
     RUN(16, [S(2, "1.0"), S(3, "1.5"), S(4, "1")]),
     "§2: 2.5 is rounded to 2 first, then promoted: Say, conversion, promotion, use, the 2 of the rule promoted, division: 6. §3: Say, promotion, "
     "use, promotion, division: 5. §4: Say, use, promotion, division, conversion of 1.25: 5.")
case("h-two-defines", ["18.8 items 1, 5", "§6", "points 95, 99"], "two Defines with names of their own, one before the other; a name free again behind them",
     L("§1 Define fee of n as 5.", "§2 Notwithstanding §1, define fee of amount as 0, provided that amount is greater than 100.",
       "§3 Let n be 7.", "§4 Say the fee of n.", "§5 Say the fee of 101."),
     RUN(7, [A(3, 2, I(7)), S(4, "5"), S(5, "0")]),
     "n 0, amount 1, so the Let's n is 2. Let 1; each Say 1, the use 1, the proviso's comparison 1.")
case("h-unless", ["18.8 items 1, 5", "§6"], "a proviso with `unless` over the value; no Define left at 0",
     L("§1 Define fee of n as 5, unless n is zero.", "§2 Say the fee of 1.", "§3 Say the fee of 0."),
     RUN(8, [S(2, "5"), STOP(3, "RULE-UNDEFINED")]), "each: Say 1, use 1, zero 1, its not 1.")
case("h-truth-value", ["18.8 item 1", "18.6 item 1", "§6"], "two Defines that take a truth value, one for each",
     L("§1 Define word of the truth value b as \"yes\", provided that b.", "§2 Define word of the truth value c as \"no\", unless c.",
       "§3 Say the word of (1 is 2).", "§4 Say the word of (1 is 1)."),
     RUN(8, [S(3, "no"), S(4, "yes")]), "each: Say 1, the comparison 1, use 1, the not of `unless` 1.",
     added="the last look over the list of cases: no rule that takes a truth value ran")
case("h-conflict", ["18.8 item 5", "§6", "point 97"], "two Defines that agree at 1 and not at 2; the value is worked out once",
     L("§1 Define f of n as n.", "§2 Define f of m as m times m.", "§3 Say the f of (0 plus 1).", "§4 Say the f of 2."),
     RUN(7, [S(3, "1"), STOP(4, "RULE-CONFLICT")]), "§3: Say 1, plus 1 (once for two Defines), use 1, times 1. §4: Say 1, use 1, times 1.")
case("h-value-refuses", ["18.8 item 5", "point 96"], "the value refuses", L("§1 Define f of n as n.", "§2 Say the f of (1 divided by 0)."),
     RUN(2, [STOP(2, "DIVISION-BY-ZERO")]), "the value first: Say 1, division 1; the use is not counted yet.")
case("h-promotion-refuses", ["18.8 item 5", "§11 item 40", "point 96"], "a whole number that no Float holds",
     L("§1 Define f of the float x as x.", "§2 Say the f of 9007199254740993."), RUN(2, [STOP(2, "INEXACT-CONVERSION")]),
     "2^53+1. Say 1, the promotion 1; the use behind it is not counted yet.")
case("h-reads-at-use", ["18.8 item 3", "point 98"], "a variable that changes between two uses",
     L("§1 Let rate be 10.", "§2 Define tax of amount as the quotient of amount times rate by 100.", "§3 Say the tax of 200.",
       "§4 Set rate to 20.", "§5 Say the tax of 200."),
     RUN(10, [A(1, 0, I(10)), S(3, "20"), A(4, 0, I(20)), S(5, "40")]), "Let 1; Say 1, use 1, times 1, quotient 1; Set 1; the Say 4 again.")
case("h-in-an-index", ["18.8 item 2", "point 88"], "a use in parentheses as an index, read and written",
     L("§1 Define place of n as n plus 1.", "§2 Let prices be the list 5, 6, 7.", "§3 Say item (the place of 2) of prices.",
       "§4 Set item (the place of 0) of prices to 9.", "§5 Say prices."),
     RUN(10, [A(2, 1, LI(5, 6, 7)), S(3, "7"), E(4, 1, 1, I(9)), S(5, "[9, 6, 7]")]),
     "Let 2; Say 1, use 1, plus 1, item 1; Set 1, use 1, plus 1; Say 1.")
case("h-index-bare", ["18.8 item 2", "point 88"], "the same without parentheses",
     L("§1 Define place of n as n plus 1.", "§2 Let prices be the list 5, 6, 7.", "§3 Say item the place of 2 of prices."), SYN,
     "`place` takes no `of` there, so `of` is the item's, and 2 is no name.")
case("h-index-without-of", ["18.8 items 2, 4", "point 89"], "a rule that takes a value as an index, `of` going to the item; the list unknown",
     L("§1 Define place of n as n plus 1.", "§2 Say item place of zs."), COUNT, "the index is `place` without a value, and it is checked before the list.")
case("h-index-of-today", ["18.8 item 2", "§4", "point 88"], "texts of today: a name before the `of` of an item",
     L("§1 Let n be 2.", "§2 Let xs be the list 4, 5.", "§3 Say item n of xs.", "§4 Set item n of xs to 1.", "§5 Increase item n of xs by 1.",
       "§6 Say item the larger of n and 1 of xs.", "§7 Say item item n of xs of xs."),
     RUN(15, [A(1, 0, I(2)), A(2, 1, LI(4, 5)), S(3, "5"), E(4, 1, 2, I(1)), E(5, 1, 2, I(2)), S(6, "2"), S(7, "2")]),
     "1; 2; Say 1, item 1; Set 1; Increase 1, read 1, add 1; Say 1, larger 1, item 1; Say 1, item 1, item 1.", "§4, §7")
case("h-index-in-an-index", ["18.8 item 2", "§4", "point 88"], "a text of today: behind an inner item, a name before the outer item's `of`",
     L("§1 Let n be 2.", "§2 Let xs be the list 3, 1, 2.", "§3 Say item the larger of item n of xs and n of xs."),
     RUN(7, [A(1, 0, I(2)), A(2, 1, LI(3, 1, 2)), S(3, "1")]),
     "item 2 is 1, the larger of 1 and 2 is 2, item 2 is 1. Let 1; Let 1, list 1; Say 1, item 1, larger 1, item 1.", "§4, §7",
     added="its plant was missed")
case("h-no-value-given", ["18.8 item 4"], "a rule that takes a value, used without", L("§1 Define f of n as n.", "§2 Say f."), COUNT,
     "VALUE-COUNT, as at a call.")
case("h-no-value-wanted", ["18.8 item 4", "point 92"], "a rule without a value, used with an unknown one", L("§1 Define f as 1.", "§2 Say the f of y."), COUNT,
     "\"or the other way round\", and before the value.")
case("h-variable-of", ["18.8 item 4", "point 93"], "a variable with `of`", L("§1 Let v be 1.", "§2 Say the v of 3."), UNDECLARED, "a variable is no rule.")
case("h-order-definition-first", ["18.8 item 4", "§5", "point 92"], "a use before the Define, with a value it does not take, itself unknown",
     L("§1 Say the f of y.", "§2 Define f as 1."), R("RULE-BEFORE-DEFINITION"), "that it is a rule; RULE-BEFORE-DEFINITION; VALUE-COUNT; the value.")
case("h-one-with-one-without", ["18.8 items 1, 4"], "two Defines, one with a value and one without", L("§1 Define f of n as 1.", "§2 Define f as 2."), TYPE,
     "all have a value of one kind, or none has one.")
case("h-own-name", ["18.8 item 1", "18.6 item 3", "point 94"], "the value named as its rule", L("§1 Define f of f as 1."), REDECLARED,
     "a rule's name, and rules are collected first.")
case("h-order-name-before-value", ["18.8 item 4", "point 91"], "a visible name, and an unknown one in the definition",
     L("§1 Let n be 1.", "§2 Define f of n as y."), REDECLARED, "the value's name, then as today.")
case("h-order-kind-before-name", ["18.8 item 4", "point 91"], "a second Define of another kind whose name is visible",
     L("§1 Define f of n as 1.", "§2 Let m be 1.", "§3 Define f of the text m as 2."), TYPE, "agreement with the Defines before it, then the name.")
case("h-label", ["18.7 item 6", "point 80"], "a name at a rule's value", L("§1 Define f of n as n.", "§2 Say the f of n: 3."), SYN,
     "\"A rule takes one value and gets no name.\"", "§18.7")
case("h-text-is-a-name", ["18.8 item 1", "18.6 item 1", "point 85"], "a trap: `of the text as` names a whole number",
     L("§1 Define loud of the text as text plus 1.", "§2 Say the loud of \"hi\"."), TYPE,
     "`as` is reserved, so `text` is the name; the Define is good, and \"hi\" does not fit.")
case("h-nesting-23", ["18.8 item 2", "§13", "point 90"], "23 uses, one inside the other", L("§1 Define f of n as n.", "§2 Say %s1." % ("the f of " * 23)),
     RUN(24, [S(2, "1")]), "23 atom positions and the 1: 24. Say 1, 23 uses.", "§18.8, §13")
case("h-nesting-24", ["18.8 item 2", "§13", "point 90"], "24 uses", L("§1 Define f of n as n.", "§2 Say %s1." % ("the f of " * 24)), DEEP, "25.", "§18.8, §13")
case("h-tree-62", ["18.8 item 2", "§14 item 7"], "a use as the first of 62 terms", L("§1 Define f of n as n.", "§2 Say %s." % plus(62, "the f of 1")),
     RUN(63, [S(2, "62")]), "Say 1, 61 additions, the use 1, its value 1: 64 levels. Say 1, use 1, 61 additions.", "§18.8, §13")
case("h-tree-63", ["18.8 item 2", "§14 item 7"], "as the first of 63", L("§1 Define f of n as n.", "§2 Say %s." % plus(63, "the f of 1")), DEEP,
     "65: the value is a child of the use's node. (63 plain terms would be 64.)", "§18.8, §13")
case("h-rules-in-rules", ["18.8 items 1, 2, 5"], "rules with values inside a rule with a value, used in a procedure with one",
     L("§1 Define double of n as n times 2.", "§2 Define loud of the text t as t followed by \"!\".",
       "§3 Define both of k as the loud of (the double of the double of k followed by \"\").", "§4 To show with m, do the following.",
       "§4.1 Say the both of m.", "§5 Show with 3."),
     RUN(11, [A(6, 3, I(3)), S(5, "12!")]),
     "call 1, value 1. Say 1, both 1; two doubles of 1 and times 1; joined 1; loud 1, joined 1. n 0, t 1, k 2, m 3.")

# ================================================================ 18.9
section("18.9 Where two of them meet, and 18.10", "§18.9")
case("m-loop-and-call", ["18.9 row 1", "points 65, 100"], "18.9's bill for each price",
     L(*(BILL + ["§1.1 Say name followed by \" \" followed by quantity times price.", "§2 Let prices be the list 250, 300.",
                 "§3 For each price in prices, bill the item with \"x\", quantity: 2 and price: price."])),
     RUN(21, [A(3, 3, LI(250, 300)), A(4, 4, I(250)), A(4, 0, T("x")), A(4, 1, I(2)), A(4, 2, I(250)), S(2, "x 500"),
              A(4, 4, I(300)), A(4, 0, T("x")), A(4, 1, I(2)), A(4, 2, I(300)), S(2, "x 600")]),
     "Let 2; the loop 1; an item 1, the call 1, three values, Say 1, times 1, joined 2: 9. The item is number 4, the value price number 2; both "
     "events name the loop's clause.")
case("m-rule-to-decimals", ["18.9 row 3", "18.10", "point 101"], "a rule's number with decimals; a rule that gives the text; the division itself",
     L("§1 Let total be 10.", "§2 Define share of n as total divided by n to 2 decimals.", "§3 Define tax of x as x times 0.19.",
       "§4 Say the tax of 80 to 2 decimals.", "§5 Say the share of 3.", "§6 Say total divided by 3 to 2 decimals."),
     RUN(13, [A(1, 0, I(10)), S(4, "15.20"), S(5, "3.33"), S(6, "3.33")]),
     "0.19 is stored as 816043786/2^32, times 80 that is 15.199999995…: 15.20. Let 1; Say 1, use 1, promotion 1, times 1, text 1; Say 1, use 1, "
     "division 1, text 1; Say 1, division 1, text 1.")
case("m-sum-to-decimals", ["18.9 row 4", "18.5 item 7"], "the sum of a list with decimals, and a mean",
     L("§1 Let xs be the list 1, 2, 2.", "§2 Say the sum of the items of xs to 2 decimals.",
       "§3 Say the sum of the items of xs divided by the length of xs to 2 decimals."),
     RUN(16, [A(1, 0, LI(1, 2, 2)), S(2, "5.00"), S(3, "1.67")]), "Let 2; Say 1, sum 1+3, text 1; Say 1, sum 4, length 1, division 1, text 1.")
case("m-cases-with-rules", ["18.9 row 5", "18.5 item 1", "point 60"], "a case that uses a rule; a case with decimals",
     L("§1 Define the money of amount as amount followed by \" dollars\".", "§2 Let vip be true.",
       "§3 Let fee be the money of 3 if vip, otherwise \"none\".", "§4 Let x be 2.25.",
       "§5 Let t be x to 1 decimals if x is less than 10, otherwise \"many\".", "§6 Say fee followed by \", \" followed by t."),
     RUN(14, [A(2, 1, B(1)), A(3, 2, T("3 dollars")), A(4, 3, X(9, 4)), A(5, 4, T("2.3")), S(6, "3 dollars, 2.3")]),
     "Let 1; Let 1, asked 1, use 1, joined 1; Let 1; Let 1, asked 1, the 10 promoted 1, comparison 1, text 1; Say 1, joined 2.")
case("m-cases-in-a-value", ["18.9 row 7", "18.4 item 1", "point 102"], "cases in a value handed over",
     L(*(BILL + ["§1.1 Say name.", "§2 Let vip be true.", "§3 Bill the item with \"x\", quantity: 1 if vip, otherwise 2 and price: 3."])), SYN,
     "18.9 says so.")
case("m-division-in-a-rule", ["18.10", "18.5 item 7", "point 53"], "18.10's average, a division inside a rule",
     L("§1 Let total be 10.", "§2 Define average of n as total divided by n.", "§3 Say the average of 3 to 2 decimals."),
     RUN(4, [A(1, 0, I(10)), STOP(3, "INEXACT-DIVISION")]), "Let 1; Say 1, use 1, division 1, refused as today.", "§18.10")
case("m-values-of-a-call", ["18.3 item 1", "18.5 item 1", "18.6 item 2", "point 25"], "the `and` behind the sum of a list divides two values; a value with decimals",
     L("§1 To show with n and the text line, do the following.", "§1.1 Say line followed by n.", "§2 Let xs be the list 1, 2.",
       "§3 Show with the sum of the items of xs and 2 divided by 3 to 2 decimals.",
       "§4 Show with the length of xs and the length of xs followed by \"\"."),
     RUN(20, [A(3, 2, LI(1, 2)), A(4, 0, I(3)), A(4, 1, T("0.67")), S(2, "0.673"), A(5, 0, I(2)), A(5, 1, T("2")), S(2, "22")]),
     "Let 2. §3: call 1; n 1, sum 1+2; line 1, division 1, text 1; Say 1, joined 1: 10. §4: call 1; n 1, length 1; line 1, length 1, joined 1; "
     "Say 1, joined 1: 8.", "§18.3, §18.5, §18.6")
case("m-loop-with-cases", ["18.1", "18.4", "point 36"], "a value by cases as the statement of a loop",
     L("§1 Let x be 0.", "§2 For each i from 1 to 3, set x to i if i is even, otherwise x."),
     RUN(14, [A(1, 0, I(0)), A(2, 1, I(1)), A(2, 0, I(0)), A(2, 1, I(2)), A(2, 0, I(2)), A(2, 1, I(3)), A(2, 0, I(2))]),
     "Let 1; For 1; a turn 1, Set 1, asked 1, even 1.", "§18.1, §18.4")
case("m-loop-with-sum", ["18.2 item 2", "18.3"], "the sum of the list that the loop goes over and lengthens",
     L("§1 Let xs be the list 1, 2.", "§2 For each x in xs, append the sum of the items of xs to xs.", "§3 Say xs."),
     RUN(15, [A(1, 0, LI(1, 2)), A(2, 1, I(1)), P(2, 0, I(3)), A(2, 1, I(2)), P(2, 0, I(6)), S(3, "[1, 2, 3, 6]")]),
     "the loop keeps the old list, the sum reads the new one. Let 2; the loop 1; item 1, Append 1, sum 1+2; item 1, Append 1, sum 1+3; Say 1.",
     "§18.2, §18.3")
case("m-uses-everywhere", ["18.8 item 2", "§4"], "uses as bounds, as items of a list, as count and value of copies",
     L("§1 Define low of n as n minus 1.", "§2 Define high of m as m plus 1.", "§3 For each i from the low of 3 to the high of 3, say i.",
       "§4 Say the list the low of 1, the high of 1 and 3.", "§5 Say a list of the high of 1 copies of the low of 2."),
     RUN(23, [A(3, 2, I(2)), S(3, "2"), A(3, 2, I(3)), S(3, "3"), A(3, 2, I(4)), S(3, "4"), S(4, "[0, 2, 3]"), S(5, "[1, 1]")]),
     "For 1, two uses of 2, three turns of 2: 11. Say 1, 2, 2, the list 1. Say 1, 2, 2, the list 1.", "§18.8")
case("m-loop-in-a-procedure", ["18.2 item 2", "18.6 item 5", "points 10, 16"], "a loop over a list in a procedure with a value; the call in it lengthens the list",
     L("§1 Let xs be the list 1, 2.", "§2 To add with n, do the following.", "§2.1 Append n to xs.", "§3 To scale with factor, do the following.",
       "§3.1 For each x in xs, add with x times factor.", "§4 Scale with 10.", "§5 Say xs."),
     RUN(16, [A(1, 0, LI(1, 2)), A(6, 2, I(10)), A(5, 3, I(1)), A(5, 1, I(10)), P(3, 0, I(10)), A(5, 3, I(2)), A(5, 1, I(20)), P(3, 0, I(20)),
              S(7, "[1, 2, 10, 20]")]),
     "Let 2; call 1, value 1; the loop 1; an item 1, call 1, value 1, times 1, Append 1: 10; Say 1. Clause ids: §2.1 3, §3.1 5, §4 6, §5 7.",
     "§18.2, §18.6")

# ================================================================ texts of today
section("Texts of today that look like a new form and are none", "§18")
case("t-names-of-today", ["§18", "§2", "point 2"], "`with`, `in`, `items`, `text`, `truth` as names, in a procedure's name, and the forms' words in a text",
     L("§1 To look for items in the text to the end, do the following.", "§1.1 Say \"x to 2 decimals if y, otherwise z\".", "§2 Let with be the list 1.",
       "§3 Let in be 2.", "§4 Let items be 3.", "§5 Let text be 4.", "§6 Let truth be 5.", "§7 Append in plus items plus text to with.",
       "§8 Say item (truth minus 3) of with.", "§9 Look for items in the text to the end."),
     RUN(14, [A(3, 0, LI(1)), A(4, 1, I(2)), A(5, 2, I(3)), A(6, 3, I(4)), A(7, 4, I(5)), P(8, 0, I(9)), S(9, "9"),
              S(2, "x to 2 decimals if y, otherwise z")]),
     "Let 2, four Lets; Append 1, plus 2; Say 1, minus 1, item 1; call 1, Say 1.", "§2, §3")
case("t-to-and-a-number", ["18.5 item 1", "point 44"], "a `to` with a number and no `decimals`", L("§1 Say 1 to 2."), SYN,
     "\"not this form\", and nothing else either.")


# ---------------------------------------------------------------- writing
def main():
    os.makedirs(PROBES, exist_ok=True)
    manifest = {}
    expected = {}
    names = set()
    for p in CASES:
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
        if p["added"]:
            e["added"] = p["added"]
        if p["alt_key"]:
            e["alt_key"] = p["alt_key"]
            e["alt_expect"] = finish(dict(p["alt_expect"]))
        expected[p["name"]] = e
    with open(os.path.join(PROBES, "manifest.json"), "wb") as fh:
        fh.write((json.dumps(manifest, indent=1, sort_keys=True) + "\n").encode("utf-8"))
    with open(os.path.join(PROBES, "expected.json"), "wb") as fh:
        fh.write((json.dumps(expected, indent=1, sort_keys=True) + "\n").encode("utf-8"))
    write_md(expected)
    ran = sum(1 for p in CASES if "status" in p["expect"])
    print("%d cases: %d run, %d refused when compiling; %d on a twin reading" % (
        len(CASES), ran, len(CASES) - ran, sum(1 for p in CASES if p["basis"] == "twin reading")))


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


def events_shown(e):
    evs = e["shown"]
    if len(evs) > 14:
        evs = evs[:6] + ["…"] + evs[-6:]
    return "; ".join("`%s`" % x for x in evs)


def shown_text(text):
    lines = []
    for line in text.rstrip("\n").split("\n"):
        lines.append(line if len(line) <= 170 else line[:80] + " … " + line[-70:])
    return lines


def write_md(expected):
    M = ["# §18 cases: expected outcomes and their working", "",
         "Written by the clean-room twin's author from SPEC.md alone. The first %d expectations were worked before the "
         "twin was changed for §18; the %d marked *added* came later, each worked before it was run itself. The working stands with each. `python twin/probe_run.py --check --dir probes5` checks the twin against them, "
         "`--alts` the other readings. `expected.json` holds the same for a machine, with every event's payload. The points are "
         "those of `twin/NOTES-5.md`." % (sum(1 for p in CASES if not p["added"]), sum(1 for p in CASES if p["added"])), "",
         "- **refused CODE** is a compile refusal, so there is no receipt.",
         "- Otherwise: the receipt lines that do not depend on the law's seal, then the events: kind, clause id, what it holds (`#0` is "
         "the variable with number 0). How runs are counted stands at the head of `twin/make_probes5.py`.",
         "- **basis** is the section that decides, or *twin reading* where none does; cases that an older section decides stand here as "
         "neighbours, so that §18 is seen to change nothing beside it.", ""]
    starts = dict((i, t) for t, i in SECTIONS)
    for i, p in enumerate(CASES):
        if i in starts:
            M += ["## " + starts[i], ""]
        e = expected[p["name"]]
        M += ["### %s" % p["name"], "", p["what"][0].upper() + p["what"][1:] + ".", "", "```"] + shown_text(p["text"]) + ["```", "",
              "- expected: %s" % show(e)]
        if "shown" in e:
            M.append("- events: %s" % events_shown(e))
        M += ["- basis: %s (%s)" % (p["basis"], ", ".join(p["items"])), "- working: %s" % p["work"]]
        if p["alt_key"]:
            M.append("- other reading (`--alt %s`): %s → %s" % (p["alt_key"], p["alt"], show(e["alt_expect"])))
        if p["note"]:
            M.append("- **corrected after the first run**: %s" % p["note"])
        if p["added"]:
            M.append("- added after the first run, worked before it was run itself: %s" % p["added"])
        M.append("")
    M += ["## Slips of the hand", ""]
    slips = ["- `%s`: %s" % (p["name"], p["note"]) for p in CASES if p["note"]]
    M += slips if slips else ["None: no expectation of this folder was changed after the twin first ran on it."]
    late = [p for p in CASES if p["added"]]
    M += ["", "## Added after the first run", "",
          "%d of the %d cases. The others were worked, and their `expected.json` frozen, before the twin was changed at all "
          "(sha256 `a5f9e6f1c47fe77e9dbce481d898e3e3f675bd172626aae11fc00204ed04d952`)." % (len(late), len(CASES)), ""]
    M += ["- `%s`: %s" % (p["name"], p["added"]) for p in late]
    M.append("")
    with open(os.path.join(PROBES, "EXPECTED.md"), "wb") as fh:
        fh.write("\n".join(M).encode("utf-8"))


if __name__ == "__main__":
    main()

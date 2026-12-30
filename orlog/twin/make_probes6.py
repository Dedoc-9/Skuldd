#!/usr/bin/env python3
"""Write the round-6 cases for SPEC §19: twin/probes6/NAME.orl, manifest.json, expected.json and EXPECTED.md.

Every expectation below was worked by hand from SPEC.md (§19, and the older sections where §19 leans on them);
"work" is that working. The cases without "added" were worked, and expected.json was frozen (its sha256 is FROZEN
below), before twin.py was changed for §19. Those with "added" came later, for the reason given there, and each was
worked before it was run itself. The twin is checked against them (python probe_run.py --check --dir probes6), never
the other way round. "basis" names the section that decides the outcome, or is "twin reading" where two sentences pull
apart or none decides (twin/NOTES-6.md, the points marked thin or open); then "alt" says the other reading,
"alt_key" is the twin's --alt switch for it and "alt_expect" the outcome under it.

A run's expectation is its count of operations and its whole list of events: kind, clause and payload. The
payloads are encoded here from RUNTIME-SPEC §5, not by the twin. Status and output follow from the events (the
R event, the S events), so they are not written twice.

How the runs are counted (SPEC §7, §18, §19). A statement 1; an operator, a predicate, a `not`, a conversion or a
promotion 1; `item … of`, `the length of`, a list made 1, for a text as for a list; k parts joined k-1; a literal, a
variable 0; an arm of an If 1 and its condition; a For 1 and its bounds, then 1 a turn; a loop over a list or a text
1, then 1 an item; `to N decimals` 1, and 1 for the division of whole numbers under it; a value handed to a procedure
1 and its own; a rule's use its value's own, then 1. New: a loop over rows 1, then for each row 1 for each value and
1 more for each `-`, and nothing for the row itself.
Clause ids count clause lines from 1; variables count from 0 in the order of the text, the names in the head of a
loop over rows among them.
"""
import hashlib
import json
import os
import struct

HERE = os.path.dirname(os.path.abspath(__file__))
PROBES = os.path.join(HERE, "probes6")
FROZEN = "82943574a16fbf0a5566ebeff864cb187495d1ea94f18814237295da3884d758"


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


def A(c, var, v):
    return "A", c, hx(var, 8) + v[0], "#%d = %s" % (var, v[1])


def E(c, var, k, v):
    return "E", c, hx(var, 8) + hx(k, 16) + v[0], "#%d item %d = %s" % (var, k, v[1])


def P(c, var, v):
    return "P", c, hx(var, 8) + v[0], "#%d gets %s" % (var, v[1])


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
PREMISE = R("PREMISE-TARGET")
BIG = "9223372036854775808"                 # 2^63, one more than the largest whole number

E1 = "\u00e9"                               # e with its accent as one character, two bytes
E2 = "e\u0301"                              # the letter and the accent as two characters, one byte and two
CENT = "\u00a2"                             # two bytes
EURO = "\u20ac"                             # three bytes
GRIN = "\U0001f600"                         # four bytes

# ================================================================ 19.1 the form, running
section("19.1 A loop over rows of data: texts that run", "§19.1")
case("a-plain", ["19.1 items 1, 5, 7"], "the plain case, the first example of the section",
     L('§1 For each day and hour of the rows ("Mo", 9), ("Tu", 14) and ("We", 9), say day followed by " " followed by hour.'),
     RUN(16, [A(1, 0, T("Mo")), A(1, 1, I(9)), S(1, "Mo 9"), A(1, 0, T("Tu")), A(1, 1, I(14)), S(1, "Tu 14"),
              A(1, 0, T("We")), A(1, 1, I(9)), S(1, "We 9")]),
     "the loop 1; a row two values of 1, Say 1, three parts joined 2: 3 times 5. Nothing for the row itself. Numbers: day 0, hour 1.")
case("a-block", ["19.1 items 1, 3, 7"], "with a block, the second example of the section",
     L('§1 For each name, count and price of the rows ("Tea", count: 2, price: 240) and ("Rye", count: 1, price: 95), do the following.',
       '§1.1 Say name followed by ": " followed by count times price.'),
     RUN(15, [A(1, 0, T("Tea")), A(1, 1, I(2)), A(1, 2, I(240)), S(2, "Tea: 480"),
              A(1, 0, T("Rye")), A(1, 1, I(1)), A(1, 2, I(95)), S(2, "Rye: 95")]),
     "the loop 1; a row 3, Say 1, joined 2, times 1: 2 times 7. The values' events name the loop, the Say's its own clause.")
case("a-one-name", ["19.1 items 2, 7", "points 32, 33"], "one name, one value with a minus",
     L("§1 For each x of the rows (3) and (-3), say x."),
     RUN(6, [A(1, 0, I(3)), S(1, "3"), A(1, 0, I(-3)), S(1, "-3")]), "the loop 1; 1 and Say 1; 1, the negation 1 and Say 1.")
case("a-same-value", ["19.1 item 7"], "the same value in two rows, one after the other", L("§1 For each x of the rows (1) and (1), say x."),
     RUN(5, [A(1, 0, I(1)), S(1, "1"), A(1, 0, I(1)), S(1, "1")]), "the loop 1; two rows of 1 and Say 1. Each value is stored and leaves its event, the second 1 too.",
     added="a plant that writes an event only where the value changes was missed")
case("a-fixed", ["19.1 items 1, 2, 4"], "fixed numbers; rows with a comma and no `and`",
     L("§1 For each p of the rows (2.50), (-0.25), say p to 2 decimals."),
     RUN(8, [A(1, 0, X(5, 2)), S(1, "2.50"), A(1, 0, X(-1, 4)), S(1, "-0.25")]),
     "the loop 1; 1, Say 1, the text 1; 1, the negation 1, Say 1, the text 1.")
case("a-floats", ["19.1 items 2, 4", "point 19"], "Floats, a zero with a minus, truth values in capitals",
     L("§1 Decimals are floats.", '§2 For each x and ok of the rows (-0.0, TRUE) and (2.5, False), say x followed by " " followed by ok.'),
     RUN(12, [A(2, 0, F(-0.0)), A(2, 1, B(1)), S(2, "-0.0 true"), A(2, 0, F(2.5)), A(2, 1, B(0)), S(2, "2.5 false")]),
     "the loop 1; 1 and the negation 1, 1, Say 1, joined 2: 6; then 1, 1, 1, 2: 5. The negation of 0.0 is -0.0 (§8).")
case("a-words", ["19.1 items 1, 3", "§2", "points 2, 3, 5"], "every word of the form in other capitals, `the` before the names",
     L("§1 FOR Each the Day, The hour AND n Of The ROWS (The Day: 1, hour: 2, the n: 3), Say Day plus hour plus n."),
     RUN(7, [A(1, 0, I(1)), A(1, 1, I(2)), A(1, 2, I(3)), S(1, "6")]),
     "the loop 1, three values, Say 1, plus 2. `rows` is read in either case, a name as it is spelled.")
case("a-spaces", ["19.1 items 1, 2", "§2", "points 5, 10"], "no blanks where none are needed, and some where they do nothing; commas only, in the head and between the rows",
     L('§1 For each a,b of the rows( - 3 ,"a"),(4,b:"c"),say a followed by b.'),
     RUN(10, [A(1, 0, I(-3)), A(1, 1, T("a")), S(1, "-3a"), A(1, 0, I(4)), A(1, 1, T("c")), S(1, "4c")]),
     "the loop 1; 1, the negation 1, 1, Say 1, joined 1: 5; 1, 1, 1, 1: 4. The comma behind the second row begins the body, since no `(` follows.")
case("a-texts", ["19.1 item 2", "§2"], "texts that look like rows, and a doubled quote",
     L('§1 For each s of the rows ("(1), (2) and (3)") and ("say ""x"""), say s.'),
     RUN(5, [A(1, 0, T("(1), (2) and (3)")), S(1, "(1), (2) and (3)"), A(1, 0, T('say "x"')), S(1, 'say "x"')]),
     "the loop 1; a row 1 and Say 1. A text is one token.")
case("a-name-rows", ["§19, `rows` is no reserved word", "points 2, 57"], "`rows` as a name in the head, then as a list",
     L("§1 For each rows of the rows (2), say rows.", "§2 Let rows be the list 7, 8.", "§3 For each x of the rows (2) and (1), say item x of rows.",
       "§4 For each x in rows, say x."),
     RUN(17, [A(1, 0, I(2)), S(1, "2"), A(2, 1, LI(7, 8)), A(3, 2, I(2)), S(3, "8"), A(3, 2, I(1)), S(3, "7"),
              A(4, 3, I(7)), S(4, "7"), A(4, 3, I(8)), S(4, "8")]),
     "§1 1+1+1; §2 Let 1, the list 1; §3 1 and two rows of 1, Say 1, item 1; §4 1 and two items of 1 and Say 1: 3+2+7+5.")
case("a-name-in", ["19.1 item 1", "point 4"], "`in` as the first name, and as the second",
     L("§1 For each in of the rows (1) and (2), say in.", "§2 For each x and in of the rows (x: 3, in: 4), say x times in."),
     RUN(10, [A(1, 0, I(1)), S(1, "1"), A(1, 0, I(2)), S(1, "2"), A(2, 1, I(3)), A(2, 2, I(4)), S(2, "12")]),
     "what follows the first name decides: `of`, and `and`. 1 and two rows of 1 and Say 1; 1, 2, Say 1, times 1.")
case("a-names-may-stand", ["19.1 item 3", "point 17"], "names that need not stand, one in each row",
     L('§1 For each day and hour of the rows (day: "Mo", 9) and ("Tu", hour: 14), say day followed by hour.'),
     RUN(9, [A(1, 0, T("Mo")), A(1, 1, I(9)), S(1, "Mo9"), A(1, 0, T("Tu")), A(1, 1, I(14)), S(1, "Tu14")]),
     "the loop 1; a row 2, Say 1, joined 1. A name in a row counts nothing and leaves no event.")
case("a-free-again", ["19.1 item 5", "points 30, 31"], "the names behind the loop, and a Let as the statement",
     L("§1 For each x and y of the rows (1, true), say x.", '§2 For each x of the rows ("a"), let y be x.', "§3 Let x be 5.", "§4 Let y be x."),
     RUN(9, [A(1, 0, I(1)), A(1, 1, B(1)), S(1, "1"), A(2, 2, T("a")), A(2, 3, T("a")), A(3, 4, I(5)), A(4, 5, I(5))]),
     "1+2+1; 1+1+1; two Lets. The names are seen in the body only, so each may come again, with a number and a type of its own.")
case("a-nested", ["19.1 items 5, 7", "18.1 item 2", "points 31, 35"], "in a procedure, one in another, in an If, in an Otherwise",
     L("§1 To count, do the following.", '§1.1 For each a and s of the rows (1, "p") and (2, "q"), do the following.',
       "§1.1.1 For each b of the rows (10), (20), say s followed by a plus b.", "§2 If true, do the following.",
       "§2.1 For each a of the rows (7), do the following.", "§2.1.1 Let d be a.", "§2.1.2 If d is 7, count.",
       "§3 If false, say 0.", "§4 Otherwise, do the following.", "§4.1 For each z of the rows (true), say z."),
     RUN(34, [A(5, 3, I(7)), A(6, 4, I(7)),
              A(2, 0, I(1)), A(2, 1, T("p")), A(3, 2, I(10)), S(3, "p11"), A(3, 2, I(20)), S(3, "p21"),
              A(2, 0, I(2)), A(2, 1, T("q")), A(3, 2, I(10)), S(3, "q12"), A(3, 2, I(20)), S(3, "q22"),
              A(10, 5, B(1)), S(10, "true")]),
     "§2's arm 1, the loop 1, its value 1, Let 1, the arm 1, the comparison 1, the call 1: 7. In the procedure: 1; a row 2, the inner loop 1, two rows "
     "of 1, Say 1, joined 1, plus 1: 11; twice: 23. §3's arm 1; §4.1 1, 1, Say 1. Numbers: a 0, s 1, b 2 in the procedure, a 3, d 4, z 5.")
case("a-must-fails", ["19.1 item 7", "point 36"], "the statement refuses in the second row; the third does not come",
     L("§1 Say 0.", "§2 For each x and ok of the rows (1, true), (2, false) and (3, true), it must hold that ok."),
     RUN(8, [S(1, "0"), A(2, 0, I(1)), A(2, 1, B(1)), M(2, 0, 1), A(2, 0, I(2)), A(2, 1, B(0)), M(2, 0, 0), STOP(2, "MUST-FAILED")]),
     "Say 1; the loop 1; two rows of 2 and must 1. Both values of the second row are stored before the body runs.")
case("a-certificate", ["19.1 item 7", "§7", "point 41"], "a certificate that names the loop",
     L("§1 For each x of the rows (1) and (-2), let y be x.", "§2 We claim that true, by the certificate of §1."),
     RUN(7, [A(1, 0, I(1)), A(1, 1, I(1)), A(1, 0, I(-2)), A(1, 1, I(-2)), C(2, 0, 1)], ["claim 0 2 1 1 0 1 6"]),
     "the loop 1; 1 and Let 1; 1, the negation 1 and Let 1: its cost counter is 6. The claim 1.")
case("a-premise", ["19.1 item 9", "§11 item 32", "point 40"], "premises that name loops over rows, from before, from behind and from inside",
     L("§1 We claim that true, given §2 and §3.", "§2 For each x of the rows (1) and (2), we claim that x is less than 3, given §2.",
       "§3 For each x of the rows (5), do the following.", "§3.1 We claim that x is 5, given §3.", "§4 We claim that true, by the owner, given §2."),
     RUN(13, [C(1, 0, 1), A(2, 0, I(1)), C(2, 1, 1), A(2, 0, I(2)), C(2, 1, 1), A(3, 1, I(5)), C(4, 2, 1), C(5, 3, 1)],
         ["claim 0 1 1 1 0 0 0", "claim 1 2 2 2 2 0 0", "claim 2 4 1 1 1 0 0", "claim 3 5 1 1 0 0 0"]),
     "the claim 1; the loop 1, two rows of 1, claim 1, comparison 1; the loop 1, 1, claim 1, comparison 1; the claim 1: 1+7+4+1. A premise may "
     "stand behind the claim or be the claim's own clause (item 32), and item 9 sets no condition on it.", "§19.1, §11")
case("a-nesting-16", ["19.1 item 6", "§12", "point 39"], "the form as the sixteenth loop",
     L(*nested(15, "For each j of the rows (1), say 1")),
     RUN(33, [A(k, k - 1, I(1)) for k in range(1, 16)] + [A(16, 15, I(1)), S(16, "1")]),
     "16 loops of one turn, 2 each, and Say 1. Sixteen are allowed.", "§19.1, §12")
case("a-tree-62", ["19.1 item 8", "point 37"], "a statement whose expression is 62 levels deep",
     L("§1 For each i of the rows (1), say %s." % plus(62)), RUN(64, [A(1, 0, I(1)), S(1, "62")]),
     "the loop is level 1, S 2, the 62 terms 62 more: 64, allowed. The loop 1, the value 1, Say 1, 61 additions.", "§19.1, §13")

# ================================================================ 19.1 phases 3 and 4
section("19.1 A loop over rows of data: what is no such loop", "§19.1")
case("b-no-the", ["19.1 item 1"], "`of rows` without `the`", L("§1 For each x of rows (1), say x."), SYN, "the head goes on to `of the rows`.")
case("b-empty-row", ["19.1 grammar", "point 9"], "a row with nothing in it", L("§1 For each x of the rows (), say 1."), SYN,
     "R has one value at least. Not VALUE-COUNT: the text does not parse.")
case("b-no-parentheses", ["19.1 item 1", "point 9"], "values without parentheses", L("§1 For each x of the rows 1 and 2, say x."), SYN,
     "a row stands in parentheses, also with one value.")
case("b-name-in-row", ["19.1 item 2", "point 10"], "a variable as a value", L("§1 Let y be 1.", "§2 For each x of the rows (y), say x."), SYN,
     "no name stands there. Not UNDECLARED, not a value read from y.")
case("b-date", ["19.1 item 2", "point 10"], "a date", L("§1 For each d of the rows (2026-12-29), say d."), SYN,
     "one token is a value; elsewhere this is 2026 less 12 less 29.")
case("b-deep-parentheses", ["19.1 item 2", "point 11"], "a value in 25 more pairs of parentheses",
     L("§1 For each x of the rows %s, say x." % par(26, "1")), SYN,
     "\"no parentheses stand there\": the second `(` is the fault, read from left to right, however many follow. No expression begins here, so nothing is counted "
     "towards EXPRESSION-DEPTH.")
case("b-two-minuses", ["19.1 item 2", "point 10"], "two minuses", L("§1 For each x of the rows (--3), say x."), SYN, "with or without one `-`.")
case("b-minus-text", ["19.1 item 2", "point 10"], "a minus before a text", L('§1 For each x of the rows (-"a"), say x.'), SYN,
     "the `-` belongs to a number. SYNTAX and not TYPE, for the text has no such form.")
case("b-comma-and-rows", ["19.1 grammar", "19.3", "point 6"], "a comma in front of the `and` between rows",
     L("§1 For each x of the rows (1), and (2), say x."), SYN, "19.3: \"never in front of `and`\".")
case("b-two-ands-rows", ["19.1 grammar", "point 6"], "two `and` between rows", L("§1 For each x of the rows (1) and (2) and (3), say x."), SYN,
     "`[\"and\" R]` stands once.")
case("b-row-behind-and", ["19.1 item 1", "19.1 grammar", "point 7"], "one more row behind the row that `and` brought",
     L("§1 For each x of the rows (1) and (2), (3), say x."), SYN,
     "the grammar has the body there and nothing else; S begins with no `(`.", "twin reading",
     "item 1 to the letter: \"A comma behind a row goes on to the next row if `(` follows it\". Then three rows: 1, and each 1 and Say 1.",
     "rows-after-and", RUN(7, [A(1, 0, I(1)), S(1, "1"), A(1, 0, I(2)), S(1, "2"), A(1, 0, I(3)), S(1, "3")]))
case("b-comma-and-head", ["19.1 grammar", "point 5"], "a comma in front of the `and` of the head",
     L("§1 For each a, b, and c of the rows (a: 1, b: 2, c: 3), say a."), SYN, "`X (\",\" X)* [\"and\" X]`.")
case("b-two-names-in", ["19.1 item 1", "19.3", "point 4"], "two names over a list", L("§1 Let xs be the list 1, 2.", "§2 For each x and y in xs, say x."), SYN,
     "a list gives one name (19.3).")
case("b-two-names-from", ["19.1 item 1", "point 4"], "two names with bounds", L("§1 For each x, y from 1 to 2, say x."), SYN,
     "`from` stands behind the first name only.")
case("b-label-reserved", ["19.1 grammar", "point 12"], "a reserved word before the `:`", L("§1 For each x of the rows (sum: 1), say x."), SYN,
     "X is an identifier, so this is no name of a value: phase 3, not VALUE-NAME.")
case("b-unknown-procedure", ["19.1 item 1", "§13", "point 22"], "an unknown procedure as the statement, behind a row that is too long",
     L("§1 For each x of the rows (1, 2), go."), R("UNKNOWN-PROCEDURE"), "UNKNOWN-PROCEDURE is phase 3, over S too; VALUE-COUNT is phase 6.", "§19.1, §13")
case("b-empty-block", ["19.1 item 1", "point 22"], "`do the following` with nothing below, and a row that is too long",
     L("§1 For each x of the rows (1, 2), do the following."), R("EMPTY-BLOCK"), "the first form must have children; that is phase 4, before the rows are looked at.", "§19.1, §13")
case("b-children", ["19.1 item 1", "point 22"], "a clause below the loop with a statement",
     L("§1 For each x of the rows (1, 2), say x.", "§1.1 Say 3."), R("UNEXPECTED-CHILDREN"), "\"and the second none\": phase 4.", "§19.1, §13")

# ================================================================ 19.1 phase 6
section("19.1 A loop over rows of data: names, types and the order of checks", "§19.1")
case("c-count", ["19.1 item 6", "19.3"], "two values for one name", L("§1 For each x of the rows (1, 2), say x."), COUNT, "that is one row with two values (19.3).")
case("c-count-second-row", ["19.1 item 6"], "too few values in the second row", L('§1 For each x and s of the rows (1, "a") and (2), say x.'), COUNT,
     "each row has as many values as there are names.")
case("c-count-before-names", ["19.1 item 6", "point 23"], "one value too few, and a wrong name", L("§1 For each a and b of the rows (c: 1), say a."), COUNT,
     "first how many values stand there, then their names.")
case("c-name-wrong", ["19.1 item 3", "point 17"], "another name than the one at that place", L("§1 For each x of the rows (1) and (y: 2), say x."), NAME, "\"another name is VALUE-NAME\".")
case("c-name-capitals", ["19.1 item 3", "§14 item 11", "point 17"], "the name in other capitals", L("§1 For each day of the rows (Day: 1), say day."), NAME, "compared as spelled.")
case("c-name-order", ["19.1 item 3", "point 17"], "the right names in the wrong order", L("§1 For each a and b of the rows (b: 1, a: 2), say a."), NAME,
     "X is the name at that place; a name does not move a value.")
case("c-name-numbers", ["19.1 item 3", "point 14"], "a whole and a fixed number without names", L("§1 For each a and b of the rows (1, 2.5), say a."), NAME,
     "both are numbers: one group of two.")
case("c-name-one-of-two", ["19.1 item 3", "point 16"], "one of two texts named", L('§1 For each a and b of the rows (a: "p", "q"), say a.'), NAME, "each value of the group is named.")
case("c-name-truths", ["19.1 item 3", "point 14"], "two truth values without names", L("§1 For each a, n and b of the rows (true, 1, false), say a."), NAME,
     "a and b are one group; n is alone in its own.")
case("c-name-later-row", ["19.1 item 3", "point 15"], "names in the first row only", L("§1 For each a and b of the rows (a: 1, b: 2) and (3, 4), say a."), NAME,
     "\"every row names each value of that group\".")
case("c-group-first-row", ["19.1 item 3", "point 15"], "a second number that only the second row has", L('§1 For each a and b of the rows (1, "x") and (2, 3), say a.'), TYPE,
     "the groups come from the first row: a is a number, b a text, so no name is asked for. The 3 is no text.")
case("c-group-by-place", ["19.1 items 3, 6", "point 15"], "a text without a name where the first row has the first of two numbers",
     L('§1 For each a and b of the rows (a: 1, b: 2) and ("x", b: 3), say a.'), NAME, "a is in the group of numbers, so its value is named in every row; the names come before the types.")
case("c-name-before-range", ["19.1 item 6", "point 23"], "a number too large, and no names", L("§1 For each a and b of the rows (%s, 2), say a." % BIG), NAME,
     "the names of all values, then the values.")
case("c-names-before-values", ["19.1 item 6", "point 23"], "a number too large with its name, and behind it a number without",
     L("§1 For each a and b of the rows (a: %s, 2), say a." % BIG), NAME, "the names of all values of a row come before its first value.",
     added="a plant that asks for each name just before its value was missed: in c-name-before-range the first value lacks its name, too")
case("c-range-before-later-names", ["19.1 item 6", "point 23"], "a number too large in the first row, no names in the second",
     L("§1 For each a and b of the rows (a: %s, b: 1) and (2, 3), say a." % BIG), RANGE, "the first row is checked whole, its values too, before the second row's names.",
     added="a plant that asks for the names of all rows first was missed")
case("c-type", ["19.1 item 4", "19.3", "point 19"], "a fixed number under a whole one", L("§1 For each x of the rows (1) and (2.5), say x."), TYPE, "nothing is promoted.")
case("c-type-other-way", ["19.1 item 4", "point 19"], "a whole number under a fixed one", L("§1 For each x of the rows (2.5) and (-1), say x."), TYPE,
     "nor here, though a fixed variable would take a 1.")
case("c-type-floats", ["19.1 item 4", "19.3", "point 19"], "the same after `Decimals are floats`", L("§1 Decimals are floats.", "§2 For each x of the rows (2.5) and (1), say x."), TYPE,
     "19.3: \"That holds after `Decimals are floats.` too.\"")
case("c-range-minus", ["19.1 item 6", "§11 item 36", "point 21"], "the least whole number written out", L("§1 For each x of the rows (-%s), say x." % BIG), RANGE,
     "the number behind the `-` is 2^63, one too large.")
case("c-range-before-next-row", ["19.1 item 6", "point 23"], "a number too large in the first row, a value too many in the second",
     L("§1 For each x of the rows (%s) and (1, 2), say x." % BIG), RANGE, "all checks of a row come before the next row.")
case("c-name-before-next-row", ["19.1 item 6", "point 23"], "no names in the first row, a value missing in the second",
     L("§1 For each a and b of the rows (1, 2) and (1), say a."), NAME, "the first row is checked whole.")
case("c-type-before-next-row", ["19.1 item 6", "point 23"], "a wrong type in the second row, a value too many in the third",
     L('§1 For each x of the rows (1), ("a") and (1, 2), say x.'), TYPE, "the types of a row, too, come before the next row.")
case("c-range-before-type", ["19.1 item 6", "point 24"], "a number too large where a text is asked for", L('§1 For each x of the rows ("a") and (%s), say x.' % BIG), RANGE,
     "each with its own check and then its type.")
case("c-type-before-next-value", ["19.1 item 6", "point 24"], "a wrong type, and behind it a number too large",
     L('§1 For each a and b of the rows ("a", 1) and (2, %s), say a.' % BIG), TYPE, "the first value is done, its type included, before the second.")
case("c-redeclared-before-rows", ["19.1 items 5, 6", "point 26"], "a name that is visible, and a row that is too long", L("§1 Let x be 1.", "§2 For each x of the rows (1, 2), say x."), REDECLARED,
     "the names, then the rows: not as in the loops of §3 and 18.2, whose names come last.")
case("c-redeclared-twice", ["19.1 item 5", "point 29"], "one name twice in the head", L("§1 For each x and x of the rows (x: 1, x: 2), say 1."), REDECLARED, "\"also where it stands twice in the head\".")
case("c-redeclared-rule", ["19.1 item 5", "§11 item 47", "point 29"], "the name of a rule that is defined later", L("§1 For each a and r of the rows (true, 1), say a.", "§2 Define r as 2."), REDECLARED,
     "rules are collected first, wherever they are defined.", "§19.1, §11")
case("c-rows-before-body", ["19.1 item 6", "point 23"], "a wrong type in a row, and an unknown name in the statement", L("§1 For each x of the rows (1) and (true), say y."), TYPE, "S comes last.")
case("c-read-only", ["19.1 item 5", "point 28"], "the statement increases the name", L("§1 For each x of the rows (1), increase x by 1."), READONLY, "as a counter is.")
case("c-let-in-body", ["19.1 item 5", "point 30"], "the statement declares the name", L("§1 For each x of the rows (1), let x be 2."), REDECLARED, "the name is visible in the body.")
case("c-behind", ["19.1 item 5", "point 30"], "the name behind the loop", L("§1 For each x of the rows (1), say x.", "§2 Say x."), UNDECLARED, "seen in the body only.")
case("c-decimals-behind", ["§3", "point 20"], "`Decimals are floats` behind a row with a decimal", L("§1 For each x of the rows (1.5), say x.", "§2 Decimals are floats."), R("DECIMALS-PLACE"),
     "it stands before any decimal literal, and the 1.5 is one.", "§3")
case("c-nesting-17", ["19.1 item 6", "§12", "point 39"], "the seventeenth loop, with a name that is visible; the first of the sixteen round it goes over rows too",
     L(*nested(16, "For each i2 of the rows (1), say 1", first="For each x of the rows (1)")), R("LOOP-NESTING"),
     "the loop's place comes before its names; and a loop over rows counts for those inside it.", "§19.1, §12")
case("c-tree-63", ["19.1 item 8", "point 37"], "a statement whose expression is 63 levels deep", L("§1 For each i of the rows (1), say %s." % plus(63)), DEEP,
     "the loop 1, S 2, 63 more: 65.", "§19.1, §13")
case("c-premise-bounds", ["19.1 item 9", "point 40"], "a premise that names a loop with bounds", L("§1 For each i from 1 to 2, say i.", "§2 We claim that true, given §1."), PREMISE, "it stays PREMISE-TARGET.")
# ================================================================ 19.2
section("19.2 A text is read as the list of its characters", "§19.2")
case("d-length", ["19.2 items 1, 2", "point 42"], "the lengths of the section's table, and of the empty text",
     L('§1 Let a be "Tea".', '§2 Let b be "%s 5".' % CENT, '§3 Let c be "n%s".' % E1, '§4 Let d be "n%s".' % E2, '§5 Let e be "".',
       "§6 Say the list the length of a, the length of b, the length of c, the length of d, the length of e."),
     RUN(12, [A(1, 0, T("Tea")), A(2, 1, T(CENT + " 5")), A(3, 2, T("n" + E1)), A(4, 3, T("n" + E2)), A(5, 4, T("")), S(6, "[3, 3, 2, 3, 0]")]),
     "five Lets; Say 1, five lengths of 1, the list 1. In bytes they would be 3, 4, 3, 4 and 0. In §4 the accent is a character of its own (U+0301).")
case("d-widths", ["19.2 items 1, 2, 4", "point 43"], "characters at the edges of one, two, three and four bytes",
     L('§1 Let t be "~\u00a1\u07ff\u0800\ue000\ufffd\U00010000\U0010fffd".', "§2 Say the length of t.", "§3 For each c in t, say c."),
     RUN(20, [A(1, 0, T("~\u00a1\u07ff\u0800\ue000\ufffd\U00010000\U0010fffd")), S(2, "8")] +
         [e for c in "~\u00a1\u07ff\u0800\ue000\ufffd\U00010000\U0010fffd" for e in (A(3, 1, T(c)), S(3, c))]),
     "U+007E; U+00A1, U+07FF; U+0800, U+E000, U+FFFD; U+10000, U+10FFFD: 1+2+2+3+3+3+4+4 = 22 bytes, 8 characters. Let 1; Say 1, length 1; the loop 1, "
     "a character 1 and Say 1.")
case("d-signs", ["19.2 item 1", "19.3", "point 42"], "a flag and a family: more characters than a reader sees",
     L('§1 Let flag be "\U0001f1f3\U0001f1f4".', '§2 Let family be "\U0001f468\u200d\U0001f469\u200d\U0001f467".',
       '§3 Say the length of flag followed by " " followed by the length of family.'),
     RUN(7, [A(1, 0, T("\U0001f1f3\U0001f1f4")), A(2, 1, T("\U0001f468\u200d\U0001f469\u200d\U0001f467")), S(3, "2 5")]),
     "two letters of a flag; three faces and two joiners. Two Lets; Say 1, two lengths, joined 2.")
case("d-quote", ["19.2 item 1", "§2", "point 42"], "a doubled quote, and a backslash", L('§1 Let t be "a""b\\n".', "§2 Say the length of t followed by item 2 of t."),
     RUN(5, [A(1, 0, T('a"b\\n')), S(2, '5"')]), "a, one quote, b, the backslash, n: 5. Let 1; Say 1, length 1, item 1, joined 1.")
case("d-joined", ["19.2 item 1", "point 42"], "a letter joined to an accent", L('§1 Let t be "e" followed by "\u0301".', "§2 Say the length of t."),
     RUN(4, [A(1, 0, T(E2)), S(2, "2")]), "nothing is composed: two characters. Let 1, joined 1; Say 1, length 1.")
case("d-printed-number", ["19.3", "19.2 item 2"], "how many characters a number prints", L("§1 Let n be -12.5.", '§2 Let s be "" followed by n.', "§3 Say the length of s."),
     RUN(6, [A(1, 0, X(-25, 2)), A(2, 1, T("-12.5")), S(3, "5")]), "Let 1, the negation 1; Let 1, joined 1; Say 1, length 1.", "§19.2, §19.3")
case("d-length-is-an-int", ["19.2 item 2", "§4", "18.5 item 7", "point 46"], "a conversion and `to 1 decimals` behind a length",
     L('§1 Let t be "T%s".' % E1, "§2 Say the length of t as a fixed.", "§3 Say the length of t to 1 decimals.", "§4 Say the length of t divided by 4 to 1 decimals."),
     RUN(11, [A(1, 0, T("T" + E1)), S(2, "2.0"), S(3, "2.0"), S(4, "0.5")]), "Let 1; Say 1, length 1, conversion 1; Say 1, length 1, the text 1; Say 1, length 1, the "
     "division of two whole numbers 1, the text 1.")
case("d-item", ["19.2 item 3", "point 43"], "characters of one to four bytes by their numbers", L('§1 Let t be "n%s%s%s".' % (E1, EURO, GRIN), "§2 For each i from 1 to 4, say item i of t."),
     RUN(14, [A(1, 0, T("n" + E1 + EURO + GRIN))] + [e for i, c in enumerate(("n", E1, EURO, GRIN), 1) for e in (A(2, 1, I(i)), S(2, c))]),
     "Let 1; For 1, four turns of 1, Say 1, item 1.")
case("d-item-last", ["19.2 item 3", "§4", "point 46"], "the last character, and the one before it", L('§1 Let t be "n%s%s".' % (E1, EURO), "§2 Say item the length of t of t.", "§3 Say item (the length of t minus 1) of t."),
     RUN(8, [A(1, 0, T("n" + E1 + EURO)), S(2, EURO), S(3, E1)]), "Let 1; Say 1, length 1, item 1; Say 1, length 1, minus 1, item 1.")
case("d-item-too-far", ["19.2 item 3", "point 47"], "a number between the characters and the bytes", L('§1 Let t be "n%s".' % E1, "§2 Let i be 3.", "§3 Say item i of t."),
     RUN(4, [A(1, 0, T("n" + E1)), A(2, 1, I(3)), STOP(3, "INDEX-OUT-OF-RANGE")]), "two characters in three bytes. Two Lets, Say 1, item 1: the refused one is counted.")
case("d-item-zero", ["19.2 item 3", "point 47"], "item 0", L('§1 Let t be "ab".', "§2 Say item 0 of t."),
     RUN(3, [A(1, 0, T("ab")), STOP(2, "INDEX-OUT-OF-RANGE")]), "the first character is item 1. Let 1, Say 1, item 1.")
case("d-item-negative", ["19.2 item 3", "point 47"], "a number below 1", L('§1 Let t be "ab".', "§2 Say item -1 of t."),
     RUN(4, [A(1, 0, T("ab")), STOP(2, "INDEX-OUT-OF-RANGE")]), "nothing is counted from the end. Let 1; Say 1, the negation 1, item 1.",
     added="the second reading of §19: many languages take the last one here, and no case showed it")
case("d-item-is-a-text", ["19.2 item 3", "19.3", "point 54"], "characters compared and joined", L('§1 Let t be "305".', '§2 Say item 1 of t is "3".', "§3 Say item 2 of t followed by item 1 of t."),
     RUN(8, [A(1, 0, T("305")), S(2, "true"), S(3, "03")]), "Let 1; Say 1, item 1, comparison 1; Say 1, two items, joined 1.")
case("d-digit-no-number", ["19.3", "point 54"], "a digit of a text compared with a number", L('§1 Let t be "305".', "§2 Say item 1 of t is 3."), TYPE, "a digit in a text is a text.", "§19.3")
case("d-item-order", ["19.2 item 7", "§13", "point 50"], "an unknown name as the number, and no text", L("§1 Let n be 5.", "§2 Say item y of n."), UNDECLARED, "I, then T.", "§19.2, §13")
case("d-number", ["19.3"], "the length of a number", L("§1 Let n be 305.", "§2 Say the length of n."), TYPE, "a number is no list and no text.", "§19.3")
case("d-rule-name", ["§13, item 48", "point 45"], "the length of what a rule gives", L('§1 Define r as "abc".', "§2 Say the length of r."), UNDECLARED, "a rule is no variable.", "§13")
case("d-literal-length", ["19.2 item 6", "point 44"], "the length of a text that is written there", L('§1 Say the length of "abc".'), SYN, "T is a name.")
case("d-literal-loop", ["19.2 item 6", "point 44"], "a loop over a text that is written there", L('§1 For each x in "abc", say x.'), SYN, "T is a name.")
case("d-literal-item", ["19.2 item 6", "19.3", "point 44"], "an item of a text that is written there", L('§1 Say item 1 of "305".'), SYN,
     "T is a name, says item 6; it leaves this form out of its list.", "twin reading",
     "19.3 writes \"`item 1 of \"305\"` is `\"3\"`\", as if it could stand in a text. Then Say 1, item 1.", "item-of-literal", RUN(2, [S(1, "3")]))
case("d-loop", ["19.2 item 4"], "a loop over a text, `the` before both names", L('§1 Let t be "n%s".' % E2, '§2 For each the letter in the t, say letter followed by ".".'),
     RUN(11, [A(1, 0, T("n" + E2)), A(2, 1, T("n")), S(2, "n."), A(2, 1, T("e")), S(2, "e."), A(2, 1, T("\u0301")), S(2, "\u0301.")]),
     "Let 1; the loop 1; three characters of 1, Say 1, joined 1. The accent is the third.")
case("d-loop-empty", ["19.2 item 4", "18.2 item 4"], "a loop over the empty text", L('§1 Let t be "".', "§2 For each c in t, say c.", "§3 Say t."),
     RUN(3, [A(1, 0, T("")), S(3, "")]), "Let 1, the loop 1 and no turn, Say 1.")
case("d-loop-nested", ["19.2 items 4, 6", "point 52"], "two loops over one text, and one over the character of a loop", L('§1 Let t be "a%s".' % E1, "§2 For each c in t, do the following.",
     "§2.1 For each d in t, say c followed by d.", "§2.2 For each d in c, say the length of d."),
     RUN(26, [A(1, 0, T("a" + E1))] + [e for c in ("a", E1) for e in
              (A(2, 1, T(c)), A(3, 2, T("a")), S(3, c + "a"), A(3, 2, T(E1)), S(3, c + E1), A(4, 3, T(c)), S(4, "1"))]),
     "Let 1; the loop 1; a character 1, then 1 and twice 1, Say 1, joined 1: 7, then 1 and once 1, Say 1, length 1: 4. So 1+1+2 times 12.")
case("d-loop-text-grows", ["19.2 item 4", "point 49"], "the statement makes the loop's text longer", L('§1 Let t be "n%s".' % E1, "§2 For each c in t, set t to t followed by c.", "§3 Say t."),
     RUN(9, [A(1, 0, T("n" + E1)), A(2, 1, T("n")), A(2, 0, T("n" + E1 + "n")), A(2, 1, T(E1)), A(2, 0, T("n" + E1 + "n" + E1)), S(3, "n" + E1 + "n" + E1)]),
     "Let 1; the loop 1, two characters of 1, Set 1, joined 1; Say 1. The new characters do not come.")
case("d-loop-text-emptied", ["19.2 item 4", "point 49"], "the block empties the loop's text", L('§1 Let t be "abc".', "§2 For each c in t, do the following.", '§2.1 Set t to "".', "§2.2 Say c."),
     RUN(11, [A(1, 0, T("abc"))] + [e for c in "abc" for e in (A(2, 1, T(c)), A(3, 0, T("")), S(4, c))]), "Let 1; the loop 1; three characters of 1, Set 1, Say 1.")
case("d-loop-order", ["19.2 item 7", "18.2 item 3", "point 55"], "a name that is visible, over a number", L("§1 Let x be 1.", "§2 For each x in x, say y."), TYPE, "T, then X, then S; a number is neither a list nor a text.",
     "§19.2, §18.2")
case("d-loop-name-visible", ["19.2 item 7", "18.2 item 3", "point 55"], "the text's own name as the character's", L('§1 Let t be "a".', "§2 For each t in t, say y."), REDECLARED, "t is good as the text; then the new name; S last.",
     "§19.2, §18.2")
case("d-read-only", ["19.2 item 4", "18.2 item 2", "point 52"], "the statement sets the character", L('§1 Let t be "a".', '§2 For each c in t, set c to "b".'), READONLY, "X is as a counter is.", "§19.2, §18.2")
case("d-nesting-17", ["19.2 item 7", "§12", "point 55"], "the seventeenth loop, over an unknown name; the first of the sixteen round it goes over a text",
     L('§1 Let t be "a".', *nested(16, "For each z in y, say 1", base=2, first="For each c in t")), R("LOOP-NESTING"), "a loop over a text counts like any other, and its place is checked first.", "§19.2, §12")
case("d-premise", ["19.1 item 9", "point 40"], "a premise that names a loop over a text", L('§1 Let t be "a".', "§2 For each c in t, say c.", "§3 We claim that true, given §2."), PREMISE, "it stays PREMISE-TARGET.", "§19.1")
case("d-certificate", ["19.2 item 7", "§7"], "the cost of a loop over a text", L('§1 Let t be "a%s".' % E1, "§2 For each c in t, say c.", "§3 We claim that the length of t is 2, by the certificate of §2."),
     RUN(9, [A(1, 0, T("a" + E1)), A(2, 1, T("a")), S(2, "a"), A(2, 1, T(E1)), S(2, E1), C(3, 0, 1)], ["claim 0 3 1 1 2 2 5"]),
     "Let 1; the loop 1, two characters of 1 and Say 1: 5; the claim 1, length 1, comparison 1, so its own cost is 2.")
case("d-set-item", ["19.2 item 5", "point 50"], "an item of a text set, to an unknown name", L('§1 Let t be "ab".', "§2 Set item 1 of t to y."), TYPE, "the number, T, then what is stored: T is the first fault.")
case("d-set-item-order", ["19.2 item 5", "§13", "point 50"], "an item of a text set, at an unknown number", L('§1 Let t be "ab".', '§2 Set item y of t to "x".'), UNDECLARED, "the number comes before T.", "§19.2, §13")
case("d-increase-item", ["19.2 item 5", "point 50"], "an item of a text increased", L('§1 Let t be "12".', "§2 Increase item 1 of t by 1."), TYPE, "it stays TYPE.")
case("d-append", ["19.2 item 5", "point 50"], "a text appended to a text", L('§1 Let t be "ab".', '§2 Append "c" to t.'), TYPE, "a text is built with `followed by`.")
case("d-append-order", ["19.2 item 5", "§13", "point 50"], "an unknown name appended to a text", L('§1 Let t be "ab".', "§2 Append y to t."), UNDECLARED, "E, then T.", "§19.2, §13")
case("d-remove", ["19.2 item 5", "point 50"], "the last item of a text removed", L('§1 Let t be "ab".', "§2 Remove the last item of t."), TYPE, "it stays TYPE.")
case("d-sum", ["19.2 item 5", "point 50"], "the sum of the items of a text", L('§1 Let t be "12".', "§2 Say the sum of the items of t."), TYPE, "it stays TYPE.")
case("d-set-item-of-character", ["19.2 items 5, 6", "§11 item 29", "point 51"], "an item of a loop's character set", L('§1 Let t be "ab".', '§2 For each c in t, set item 1 of c to "x".'), READONLY,
     "a read-only name is LOOP-VARIABLE, item forms included, \"checked before the list type\" (§11 item 29); \"stay\" keeps what was.", "twin reading",
     "item 5 to the letter: `Set item I of T` is TYPE, T being any of the names of item 6.", "text-item-type", TYPE)
case("d-list-of-texts", ["§5", "19.4", "point 53"], "characters in a list", L('§1 Let t be "ab".', "§2 Let xs be the list item 1 of t, item 2 of t."), TYPE, "there is no list of texts.", "§5, §19.4")

# ================================================================ where they meet
section("Where the new forms meet each other and those of §18", "§19")
case("e-rows-and-characters", ["19.1 item 7", "19.2 items 2, 4, 6"], "the characters of a text in a row, and its length in a claim",
     L('§1 For each word and n of the rows ("n%s", 2) and ("", 0), do the following.' % E1, "§1.1 We claim that the length of word is n.", "§1.2 For each c in word, say c followed by n."),
     RUN(19, [A(1, 0, T("n" + E1)), A(1, 1, I(2)), C(2, 0, 1), A(3, 2, T("n")), S(3, "n2"), A(3, 2, T(E1)), S(3, E1 + "2"),
              A(1, 0, T("")), A(1, 1, I(0)), C(2, 0, 1)], ["claim 0 2 2 2 4 0 0"]),
     "the loop 1; a row 2, claim 1, length 1, comparison 1, the inner loop 1; in the first row two characters of 1, Say 1, joined 1: 12; in the second 6.")
case("e-set-item-of-row", ["19.1 item 5", "19.2 item 5", "point 51"], "an item of a row's text increased", L('§1 For each w of the rows ("a"), increase item 1 of w by 1.'), READONLY,
     "as for a loop's character.", "twin reading", "item 5 to the letter.", "text-item-type", TYPE)
case("e-call", ["19.1 item 7", "18.6 item 5", "18.7", "point 56"], "a call with values as the statement",
     L("§1 To bill the item with the text name, quantity and price, do the following.", '§1.1 Say name followed by ": " followed by quantity times price.',
       '§2 For each what, n and cents of the rows ("Tea", n: 2, cents: 240) and ("Rye", n: 1, cents: 95), bill the item with what, quantity: n and price: cents.'),
     RUN(23, [e for w, n, c in (("Tea", 2, 240), ("Rye", 1, 95)) for e in
              (A(3, 3, T(w)), A(3, 4, I(n)), A(3, 5, I(c)), A(3, 0, T(w)), A(3, 1, I(n)), A(3, 2, I(c)), S(2, "%s: %d" % (w, n * c)))]),
     "the loop 1; a row 3, the call 1, its values 3, Say 1, joined 2, times 1: 11. The procedure's names are 0 to 2, the loop's 3 to 5; all six events of a row name the "
     "loop's clause.", "§19.1, §18.6")
case("e-procedure-text", ["19.2 item 6", "18.6 item 3"], "the characters of a text handed to a procedure",
     L("§1 To spell with the text word, do the following.", "§1.1 For each c in word, say c.", "§1.2 Say item the length of word of word.", '§2 Spell with "n%s".' % E1),
     RUN(10, [A(4, 0, T("n" + E1)), A(2, 1, T("n")), S(2, "n"), A(2, 1, T(E1)), S(2, E1), S(3, E1)]), "the call 1, its value 1; the loop 1, two characters of 1 and Say 1; Say 1, length 1, item 1.")
case("e-rule-text", ["19.2 item 6", "18.8"], "the first character by a rule, with a proviso", L("§1 Define the first of the text t as item 1 of t, provided that the length of t is greater than 0.",
     '§2 Say the first of "%sa".' % E1, '§3 Say the first of "".'),
     RUN(9, [S(2, E1), STOP(3, "RULE-UNDEFINED")]), "Say 1, the use 1, length 1, comparison 1, item 1; Say 1, the use 1, length 1, comparison 1, and no Define is left.", "§19.2, §18.8")
case("e-rule-refuses", ["19.2 item 3", "§6", "18.8"], "the first character of nothing, inside a rule", L("§1 Define the head of the text t as item 1 of t.", '§2 Say the head of "".'),
     RUN(3, [STOP(2, "INDEX-OUT-OF-RANGE")]), "Say 1, the use 1, item 1. A refusal inside a rule names the clause that used it.", "§19.2, §6")
case("e-cases", ["18.4", "19.2 items 2, 3", "point 56"], "a value by cases as the statement, then with a text's items in it",
     L("§1 For each a and ok of the rows (1, true) and (2, false), let y be a if ok, otherwise 0.", '§2 Let t be "%s".' % EURO, '§3 Let c be item 1 of t if the length of t is positive, otherwise "-".', "§4 Say c."),
     RUN(16, [A(1, 0, I(1)), A(1, 1, B(1)), A(1, 2, I(1)), A(1, 0, I(2)), A(1, 1, B(0)), A(1, 2, I(0)), A(2, 3, T(EURO)), A(3, 4, T(EURO)), S(4, EURO)]),
     "the loop 1; a row 2, Let 1, the condition 1: 9. Let 1. Let 1, the condition 1, length 1, positive 1, item 1. Say 1.", "§19, §18.4")
case("e-lengths-summed", ["18.3", "18.5", "19.2 item 2"], "the lengths of the texts of the rows, summed", L("§1 Let xs be a list of 0 copies of 1.", '§2 For each w of the rows ("a"), ("n%s"), append the length of w to xs.' % E1,
     "§3 Say the sum of the items of xs to 1 decimals."),
     RUN(14, [A(1, 0, LI()), A(2, 1, T("a")), P(2, 0, I(1)), A(2, 1, T("n" + E1)), P(2, 0, I(2)), S(3, "3.0")]),
     "Let 1, the list 1; the loop 1, two rows of 1, Append 1, length 1; Say 1, the sum 1 and 2, the text 1.", "§19, §18")
case("e-length-as-index", ["19.2 item 2", "§11 item 27", "point 46"], "the length of a text as the number of a list's item", L('§1 Let t be "n%s".' % E1, "§2 Let xs be the list 1, 2, 3.", "§3 Set item the length of t of xs to 9.", "§4 Say xs."),
     RUN(6, [A(1, 0, T("n" + E1)), A(2, 1, LI(1, 2, 3)), E(3, 1, 2, I(9)), S(4, "[1, 9, 3]")]), "Let 1; Let 1, the list 1; Set 1, length 1; Say 1.", "§19.2, §3")
# ================================================================ texts of today
section("Texts of today that look like a new form", "§3")
case("t-procedure-name", ["§13", "point 58"], "the words of the form in a procedure's name and in a text", L("§1 To print each name of the rows, do the following.", '§1.1 Say "for each x of the rows (1) and (2), say x".',
     "§2 Print each name of the rows."), RUN(2, [S(2, "for each x of the rows (1) and (2), say x")]), "the call 1, Say 1. A name may hold any words behind its first.", "§13")
case("t-in-the-rows", ["§19, `rows` is no reserved word", "18.2", "point 57"], "a list named `rows` with `the` before it", L("§1 Let rows be the list 1, 2.", "§2 For each x in the rows, say x."),
     RUN(7, [A(1, 0, LI(1, 2)), A(2, 1, I(1)), S(2, "1"), A(2, 1, I(2)), S(2, "2")]), "`in` begins a loop over a list; `rows` is its name. Let 1, the list 1; the loop 1, two items of 1 and Say 1.",
     "§18.2", added="the second reading of §19: `in the rows` stands one word beside the form")
case("t-rule-rows", ["18.8", "point 57"], "a rule named `rows` that takes a value, beside the form", L("§1 Define the rows of n as n times 2.", "§2 Say the rows of 3.", "§3 For each x of the rows (1) and (2), say the rows of x.",
     "§4 For each i from 1 to the rows of 1, say i."),
     RUN(19, [S(2, "6"), A(3, 1, I(1)), S(3, "2"), A(3, 1, I(2)), S(3, "4"), A(4, 2, I(1)), S(4, "1"), A(4, 2, I(2)), S(4, "2")]),
     "Say 1, the use 1, times 1; the loop 1, two rows of 1, Say 1, the use 1, times 1; For 1, the use 1, times 1, two turns of 1 and Say 1: 3+9+7.", "§18.8, §19")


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
        for k in ("alt", "note", "added"):
            if p[k]:
                e[k] = p[k]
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
    print("%d cases: %d run, %d refused when compiling; %d on a twin reading; %d added later" % (
        len(CASES), ran, len(CASES) - ran, sum(1 for p in CASES if p["basis"] == "twin reading"),
        sum(1 for p in CASES if p["added"])))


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
        lines.append(line if len(line) <= 200 else line[:90] + " … " + line[-80:])
    return lines


def write_md(expected):
    early = [p for p in CASES if not p["added"]]
    late = [p for p in CASES if p["added"]]
    M = ["# §19 cases: expected outcomes and their working", "",
         "Written by the clean-room twin's author from SPEC.md alone. %d expectations were worked, and their `expected.json` frozen (sha256 `%s`), before the twin was "
         "changed for §19; %d marked *added* came later, each worked before it was run itself. The working stands with each. `python twin/probe_run.py --check --dir probes6` checks "
         "the twin against them, `--alts` the other readings. `expected.json` holds the same for a machine, with every event's payload. The points are those of "
         "`twin/NOTES-6.md`." % (len(early), FROZEN, len(late)), "",
         "- **refused CODE** is a compile refusal, so there is no receipt.",
         "- Otherwise: the receipt lines that do not depend on the law's seal, then the events: kind, clause id, what it holds (`#0` is "
         "the variable with number 0). How runs are counted stands at the head of `twin/make_probes6.py`.",
         "- **basis** is the section that decides, or *twin reading* where two sentences pull apart or none decides; cases that an older section decides stand here as "
         "neighbours, so that §19 is seen to change nothing beside it.",
         "- Some letters here are made of two characters, `e` and U+0301; an editor that composes them changes the case.", ""]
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
    M += ["", "## Added after the first run", ""]
    M += ["- `%s`: %s" % (p["name"], p["added"]) for p in late] if late else ["None."]
    M.append("")
    with open(os.path.join(PROBES, "EXPECTED.md"), "wb") as fh:
        fh.write("\n".join(M).encode("utf-8"))


if __name__ == "__main__":
    main()

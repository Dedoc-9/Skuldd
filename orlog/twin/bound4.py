#!/usr/bin/env python3
"""The edge of SPEC §17 item 3 (a literal too long for any run) with a small bound.

usage: python bound4.py

A list of 2^24 items is too large to run here, so the twin's two bounds, LIST_MAX and TEXT_MAX at
the top of twin.py, are first checked to be 2^24 and then set to 5 items and 6 bytes for the cases
below. Each bound is one constant for the literal and for the run, as §17 says ("the run's own bound
is the same"). Every expectation was worked by hand from SPEC.md before the twin ran on it; the
working stands beside it. The last cases run two of the texts again at the bound of 2^24, where both
must run: that shows the small bound is what refuses them.

What this shows: the twin's comparison and its order at the edge. What it does not: that a program can
hold a literal of 2^24 items.
Exit status 0, or 1 when a case differs.
"""
import importlib.util
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FULL = 1 << 24
ITEMS = 5
BYTES = 6
LAW = "0" * 64


def load_twin(path):
    spec = importlib.util.spec_from_file_location("twin_under_test", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def L(*lines):
    return "".join(l + "\n" for l in lines)


def ran(out="", ops=0, events=0, status="COMPLETED"):
    return "%s ops %d events %d output %r" % (status, ops, events, out)


C = []


def case(name, bounds, text, expect, work, alt=None):
    C.append((name, bounds, text, expect, work, alt))


FIVE_ITEMS = (ITEMS, FULL)
SIX_BYTES = (FULL, BYTES)
LONG = "LITERAL-RANGE"
SIX = "the list 1, 2, 3, 4, 5, 6"

# ---- lists, the bound being 5 items
case("list-exactly", FIVE_ITEMS, L("§1 Let x be the list 1, 2, 3, 4, 5.", "§2 Say the length of x."), ran("5\n", 4, 2),
     "Let 1, the list 1; Say 1, length 1; events A, S")
case("list-exactly-and", FIVE_ITEMS, L("§1 Say the list 1, 2, 3, 4 and 5."), ran("[1, 2, 3, 4, 5]\n", 2, 1), "Say 1, the list 1")
case("list-exactly-promoted", FIVE_ITEMS, L("§1 Say the list 1, 2.5, 3, 4, 5."), ran("[1.0, 2.5, 3.0, 4.0, 5.0]\n", 6, 1),
     "Say 1, four Ints promoted to Fix 4, the list 1")
case("list-one-more", FIVE_ITEMS, L("§1 Let x be %s." % SIX, "§2 Say the length of x."), LONG, "six items")
case("list-one-more-and", FIVE_ITEMS, L("§1 Say the list 1, 2, 3, 4, 5 and 6."), LONG, "the item behind `and` counts")
case("list-one-more-promoted", FIVE_ITEMS, L("§1 Say the list 1, 2.5, 3, 4, 5, 6."), LONG,
     "Int with Fix has a common type, Fix; then the number")
case("list-commas-group-nothing", FIVE_ITEMS, L("§1 Say the list 1,000, 2,000, 3,000."), LONG, "§5: `1,000` is two items, so six")
case("list-wrong-before", FIVE_ITEMS, L("§1 Say the list 1, y, 3, 4, 5, 6."), "UNDECLARED", "the items first")
case("list-wrong-is-the-excess", FIVE_ITEMS, L("§1 Say the list 1, 2, 3, 4, 5, y."), "UNDECLARED", "the items first, all of them")
case("list-wrong-after", FIVE_ITEMS, L("§1 Say the list 1, 2, 3, 4, 5, 6, y."), "UNDECLARED",
     "the items first, those behind the sixth as well")
case("list-two-types-before", FIVE_ITEMS, L("§1 Say the list true, 1, 2, 3, 4, 5."), "TYPE", "the common type before the number")
case("list-two-types-after", FIVE_ITEMS, L("§1 Say the list 1, 2, 3, 4, 5, 6, true."), "TYPE", "the common type is that of all items")
case("list-fix-and-float", FIVE_ITEMS, L("§1 Say the list 1.5, 2, 3, 4, 5, 6 as a float."), "TYPE", "Fix with Float is never mixed")
case("list-text-item", FIVE_ITEMS, L("§1 Say the list 1, 2, 3, 4, 5, \"a\"."), "TYPE", "no list holds a Text; before the number either way")
case("list-inner-before-next", FIVE_ITEMS, L("§1 Say the list (((%s) followed by \"\") = \"a\"), y." % SIX), LONG,
     "the first item is checked whole, the list inside it too, before y")
case("list-before-the-let-name", FIVE_ITEMS, L("§1 Let x be 1.", "§2 Let x be %s." % SIX), LONG,
     "the value before the declared name (REDECLARED)")
case("list-after-the-set-name", FIVE_ITEMS, L("§1 Set z to %s." % SIX), "UNDECLARED", "Set checks its variable, then its value")
case("list-before-the-append-target", FIVE_ITEMS, L("§1 Append %s to z." % SIX), LONG, "Append checks its value, then its variable")
case("list-before-the-fit", FIVE_ITEMS, L("§1 Let x be the list true.", "§2 Set x to %s." % SIX), LONG,
     "a part completely before the relation (List of Int into List of Bool, TYPE)")
case("list-before-a-rule-is-no-list", FIVE_ITEMS, L("§1 Define r as %s." % SIX, "§2 Say 1."), LONG,
     "the value before what the Define asks of its type; the rule is never used")
case("list-left-operand", FIVE_ITEMS, L("§1 Say (%s) plus y." % SIX), LONG, "operands in written order")
case("list-right-operand", FIVE_ITEMS, L("§1 Say y plus (%s)." % SIX), "UNDECLARED", "operands in written order")
case("list-in-an-arm-not-taken", FIVE_ITEMS, L("§1 If false, say %s." % SIX, "§2 Say 1."), LONG, "a compile refusal")
case("list-in-a-procedure-not-performed", FIVE_ITEMS, L("§1 To go, do the following.", "§1.1 Say %s." % SIX, "§2 Say 1."), LONG,
     "a compile refusal")
case("list-later-syntax-first", FIVE_ITEMS, L("§1 Say %s." % SIX, "§2 Say 1 +."), "SYNTAX", "phase 3 before phase 6")
case("list-later-static-second", FIVE_ITEMS, L("§1 Say %s." % SIX, "§2 Say y."), LONG, "document walk order")
case("list-earlier-static-first", FIVE_ITEMS, L("§1 Say y.", "§2 Say %s." % SIX), "UNDECLARED", "document walk order")
case("list-then-append", FIVE_ITEMS, L("§1 Let x be the list 1, 2, 3, 4, 5.", "§2 Append 6 to x."),
     ran("", 3, 2, "REFUSED LIST-TOO-LONG 2"), "a full list is a list; the Append is refused in the run: Let 1+1, Append 1; events A, R")
case("copies-exactly", FIVE_ITEMS, L("§1 Say a list of 5 copies of 0."), ran("[0, 0, 0, 0, 0]\n", 2, 1), "Say 1, the list 1")
case("copies-one-more", FIVE_ITEMS, L("§1 Say a list of 6 copies of 0."), ran("", 2, 1, "REFUSED LIST-TOO-LONG 1"),
     "no list literal: the run refuses it; event R")

# ---- texts, the bound being 6 bytes (say no longer line than that)
case("text-exactly", SIX_BYTES, L("§1 Say \"abcdef\"."), ran("abcdef\n", 1, 1), "Say 1")
case("text-one-more", SIX_BYTES, L("§1 Say \"abcdefg\"."), LONG, "seven bytes")
case("text-empty", SIX_BYTES, L("§1 Say \"\"."), ran("\n", 1, 1), "no byte")
case("text-quotes-exactly", SIX_BYTES, L("§1 Say \"a\"\"b\"\"cd\"."), ran("a\"b\"cd\n", 1, 1), "`\"\"` is one byte: a \" b \" c d")
case("text-quotes-one-more", SIX_BYTES, L("§1 Say \"a\"\"b\"\"cde\"."), LONG, "seven bytes")
case("text-bytes-exactly", SIX_BYTES, L("§1 Say \"\u00e9\u00e9\u00e9\"."), ran("\u00e9\u00e9\u00e9\n", 1, 1), "three letters of two bytes")
case("text-bytes-one-more", SIX_BYTES, L("§1 Say \"\u00e9\u00e9\u00e9a\"."), LONG, "four letters, but seven bytes")
case("text-left-operand", SIX_BYTES, L("§1 Say \"abcdefg\" followed by y."), LONG, "the parts in written order")
case("text-right-operand", SIX_BYTES, L("§1 Say y followed by \"abcdefg\"."), "UNDECLARED", "the parts in written order")
case("text-before-the-operator", SIX_BYTES, L("§1 Say \"abcdefg\" plus 1."), LONG, "the operand before the operator's own check (TYPE)")
case("text-in-a-list", SIX_BYTES, L("§1 Say the list \"abcdefg\", y."), LONG, "item 1 is checked first")
case("text-in-a-list-second", SIX_BYTES, L("§1 Say the list y, \"abcdefg\"."), "UNDECLARED", "item 1 is checked first")
case("text-in-a-list-before-type", SIX_BYTES, L("§1 Say the list 1, \"abcdefg\"."), LONG, "the items before their common type (TYPE)")
case("text-in-an-arm-not-taken", SIX_BYTES, L("§1 If false, say \"abcdefg\".", "§2 Say 1."), LONG, "a compile refusal")
case("text-in-a-rule-not-used", SIX_BYTES, L("§1 Define r as \"abcdefg\".", "§2 Say 1."), LONG, "a compile refusal")
case("text-later-syntax-first", SIX_BYTES, L("§1 Say \"abcdefg\".", "§2 Say 1 +."), "SYNTAX", "phase 3 before phase 6")
case("text-joined", SIX_BYTES, L("§1 Say \"abcd\" followed by \"efg\"."), ran("", 2, 1, "REFUSED TEXT-TOO-LONG 1"),
     "neither literal is too long; the run refuses the joining: Say 1, one joining 1; event R")
case("text-title-and-note", SIX_BYTES, L("Title: a title is no literal", "Note: nor is a note", "§1 Say 1."), ran("1\n", 1, 1), "Say 1")
case("name-theorem", SIX_BYTES, L("§1 We claim that true, by the theorem \"abcdefg\"."), ran("", 1, 1),
     "NOTES-4 point 14, open: a theorem's name is not bounded; claim 1, event C")
case("name-theorem-other-reading", SIX_BYTES, L("§1 We claim that true, by the theorem \"abcdefg\"."), LONG,
     "the other way of point 14", "text-names")
case("name-under", SIX_BYTES, L("§1 Let x be 1.", "§2 We claim that true, by the certificate of §1 under the theorem \"abcdefg\"."),
     ran("", 2, 2), "the same; Let 1, claim 1, events A, C")
case("name-under-other-reading", SIX_BYTES,
     L("§1 If false, say 1.", "§2 Otherwise, we claim that true, by the certificate of §1 under the theorem \"abcdefg\"."),
     "CERTIFICATE-TARGET", "the other way: the parts in written order, the target before the name", "text-names")

# ---- the same texts at the bound of 2^24: what refused them above was the bound
case("full-bound-list", (FULL, FULL), L("§1 Let x be %s." % SIX, "§2 Say the length of x."), ran("6\n", 4, 2),
     "Let 1, the list 1; Say 1, length 1")
case("full-bound-text", (FULL, FULL), L("§1 Say \"abcdefg\"."), ran("abcdefg\n", 1, 1), "Say 1")


def outcome(twin, text):
    try:
        prog = twin.compile_text(text, LAW)
    except twin.CompileRefusal as e:
        return e.code
    rt, status = twin.execute(prog, LAW)
    return ran(bytes(rt.out).decode("utf-8"), rt.ops, rt.events, status)


def main(argv):
    twin = load_twin(argv[1] if len(argv) > 1 else os.path.join(HERE, "twin.py"))
    bad = 0
    for name in ("LIST_MAX", "TEXT_MAX"):
        ok = getattr(twin, name) == FULL
        bad += 0 if ok else 1
        print("%-36s %s" % (name, "2^24" if ok else "DIFFERS: %r" % getattr(twin, name)))
    seen = set()
    for name, (items, size), text, expect, work, alt in C:
        assert name not in seen, name
        seen.add(name)
        twin.LIST_MAX, twin.TEXT_MAX = items, size
        twin.ALT.clear()
        if alt:
            if alt not in twin.ALT_READINGS:
                got = "the twin has no reading %s" % alt
            else:
                twin.ALT.add(alt)
                got = outcome(twin, text)
        else:
            got = outcome(twin, text)
        twin.ALT.clear()
        if got != expect:
            bad += 1
        print("%-36s %s%s" % (name, got, "" if got == expect else "   DIFFERS: expected %s (%s)" % (expect, work)))
    print("%d cases at a small bound or beside it, 2 constants; %d differ" % (len(C), bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

#!/usr/bin/env python3
"""The bound of SPEC §19.1 item 6 (more than 2^24 rows) with a small bound, after bound4.py.

usage: python bound6.py

A loop over 2^24 rows is too large to run here, so the twin's LIST_MAX, first checked to be 2^24, is set to 3 for the cases
below: "as the items of a list are (§17 item 3)", so it is the bound of a list literal. TEXT_MAX is set to 3 for two cases on
a text in a row, whose own check it is. Every expectation was worked by hand
from SPEC.md before the twin ran on it; the working stands beside it. The last case is the first refused one again at 2^24,
where it must run: that shows the small bound is what refuses it.
Exit status 0, or 1 when a case differs. plants6.py runs these cases too.
"""
import importlib.util
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FULL = 1 << 24
ROWS = 3
BYTES = 3
LAW = "0" * 64


def L(*lines):
    return "".join(l + "\n" for l in lines)


CASES = [
    ("three rows", ROWS, L("§1 For each x of the rows (1), (2) and (3), say x."), "COMPLETED ops 7 '1\\n2\\n3\\n'",
     "as many as the bound: accepted. 1, and three rows of 1 and Say 1"),
    ("three rows of two values", ROWS, L('§1 For each x and s of the rows (1, "a"), (2, "b"), (3, "c"), say s.'), "COMPLETED ops 10 'a\\nb\\nc\\n'",
     "rows are counted, not values. 1, and three rows of 2 and Say 1"),
    ("four rows", ROWS, L("§1 For each x of the rows (1), (2), (3) and (4), say x."), "LITERAL-RANGE", "one more than the bound"),
    ("four rows, the fourth of a wrong type", ROWS, L("§1 For each x of the rows (1), (2), (3) and (true), say x."), "TYPE",
     "the rows are counted behind the last row, so its own faults come first"),
    ("four rows, an unknown name in the statement", ROWS, L("§1 For each x of the rows (1), (2), (3) and (4), say y."), "LITERAL-RANGE",
     "the statement comes behind the number of rows"),
    ("four rows, a name that is visible", ROWS, L("§1 Let x be 1.", "§2 For each x of the rows (1), (2), (3) and (4), say x."), "REDECLARED",
     "the names come before the rows"),
    ("four characters", ROWS, L('§1 Let t be "abcd".', "§2 For each c in t, say c."), "COMPLETED ops 10 'a\\nb\\nc\\nd\\n'",
     "no bound is set on the characters of a text but the text's own, 2^24 bytes. Let 1; 1, and four characters of 1 and Say 1"),
    ("a text of three bytes in a row", ROWS, L('§1 For each s of the rows ("n\u00e9"), say s.'), "COMPLETED ops 3 'n\u00e9\\n'",
     "two characters, three bytes: a text literal is counted in bytes (§17 item 3). 1, 1, Say 1"),
    ("a text of four bytes in the second row, a value too many in the third", ROWS, L('§1 For each s of the rows ("a"), ("n\u00e9e") and ("a", "b"), say s.'), "LITERAL-RANGE",
     "three characters, four bytes; the value's own check, before the next row"),
    ("four rows at the full bound", FULL, L("§1 For each x of the rows (1), (2), (3) and (4), say x."), "COMPLETED ops 9 '1\\n2\\n3\\n4\\n'",
     "far below 2^24"),
]


def outcome(twin, text):
    try:
        prog = twin.compile_text(text, LAW)
    except twin.CompileRefusal as e:
        return e.code
    rt, status = twin.execute(prog, LAW)
    return "%s ops %d %r" % (status, rt.ops, rt.out.decode("utf-8"))


def differing(twin):
    """The cases that this twin does not meet, as (name, got, expected); the bounds are put back afterwards."""
    full = twin.LIST_MAX, twin.TEXT_MAX
    out = []
    for name, bound, text, exp, work in CASES:
        twin.LIST_MAX, twin.TEXT_MAX = bound, BYTES if "bytes" in name else full[1]
        got = outcome(twin, text)
        if got != exp:
            out.append((name, got, exp))
    twin.LIST_MAX, twin.TEXT_MAX = full
    return out


def main():
    spec = importlib.util.spec_from_file_location("twin_under_test", os.path.join(HERE, "twin.py"))
    twin = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(twin)
    bad = differing(twin)
    if (twin.LIST_MAX, twin.TEXT_MAX) != (FULL, FULL):
        bad.append(("the bounds", (twin.LIST_MAX, twin.TEXT_MAX), (FULL, FULL)))
    for b in bad:
        print("DIFFERS: %s: got %s, expected %s" % b)
    print("%d cases at a small bound or beside it, 2 constants; %d differ" % (len(CASES), len(bad)))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

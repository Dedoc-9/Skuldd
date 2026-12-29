"""The deepest law line that the front end writes with SPEC §18's forms, beside depth_probe.py, which has none of them.

Run from the repository's root: PYTHONHASHSEED=0 PYTHONUTF8=1 python -B research/rust-core/depth_probe_18.py

The count is depth_probe.py's, W14(c)'s, and so are two of its families. The third is a chain of uses of a rule that
takes a Fix and gives an Int, so a promotion stands at each use. The forms are those in which SPEC §18 puts an
expression where the older sentences have none.

What it does not show: that no text makes a deeper line. It is a search, and its result a witness. The upper bound is
the argument of LAW-FORMAT-0 draft 11, section 8. A line deeper than 91 is reported, and the probe fails. A review met
92 on the sources before they were committed: a Set's promotion then stood over the whole `choose`, conditions and
all."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from depth_probe import alternating, alternating_open, chain, depth  # noqa: E402
from orlog.front import compile_bytes  # noqa: E402

HEAD = """Title: Depth.
§1 Let w be 1.5.
§2 Let k be 2.
§3 Let b be true.
§4 Let xs be the list 1, 2.
§5 Define the whole of the fixed x as x rounded to an integer.
§6 To note with the fixed x, do the following.
§6.1 Say x.
"""


def uses(levels, tail):
    e = "(%s)" % chain(tail)
    for _ in range(levels):
        e = "the whole of " + e
    return "w plus " + e if levels else chain(tail)


FAMILIES = [("closed", alternating), ("open", alternating_open), ("uses", uses)]
FORMS = [
    ("a Let, a case's condition", "Let y be 1 if w is less than %s, otherwise 2."),
    ("a Let, a case's value", "Let y be %s if b, otherwise w."),
    ("a Set of a Fix, a condition", "Set w to 1 if w is less than %s, otherwise 2."),
    ("a Set of a Fix, a condition of an Int", "Set w to 1 if w is less than (%s) as an integer, otherwise 2."),
    ("a Set of a Fix, a whole number's case", "Set w to (%s) as an integer if b, otherwise 2."),
    ("a Set of a Fix, the last value", "Set w to 1 if b, otherwise (%s) as an integer."),
    ("the condition, in an If's arm", "If b, set w to 1 if w is less than (%s) as an integer, otherwise 2."),
    ("the case, in an If's arm", "If b, set w to (%s) as an integer if b, otherwise 2."),
    ("the condition, in a loop's statement", "For each i in xs, set w to 1 if w is less than (%s) as an integer, "
                                             "otherwise 2."),
    ("a call's value, promoted", "Note with (%s) as an integer."),
    ("a call's value, in an If's arm", "If b, note with (%s) as an integer."),
    ("a call's value, in a loop's statement", "For each i in xs, note with (%s) as an integer."),
    ("a use's value, promoted", "Say the whole of ((%s) as an integer)."),
    ("a number with decimals, in an If's arm", "If b, say %s to 2 decimals."),
    ("a quotient with decimals, in an If's arm", "If b, say (%s) as an integer divided by k to 2 decimals."),
    ("a Define's proviso", "Define the size of the fixed x as 1, unless x is less than %s."),
]


def main():
    deepest = (0, "", "")
    for name, form in FORMS:
        best = (0, "", 0, 0)
        for family, build in FAMILIES:
            for levels in range(16, 25):
                for tail in range(48):
                    c = compile_bytes((HEAD + "§7 " + form % build(levels, tail) + "\n").encode("utf-8"))
                    if c.ok:
                        d = max(depth(line) for line in c.law.decode("utf-8").split("\n"))
                        best = max(best, (d, family, levels, tail))
        print("  %-42s %3d  (%s, levels %d, chain %d)" % ((name,) + best), flush=True)
        deepest = max(deepest, (best[0], name, best[1]))
    print("SPEC §18: the deepest law line met is %d, in %s (%s); W14(c) is 91%s" % (
        deepest + ("" if deepest[0] <= 91 else ": DEEPER, it goes to the owner",)))
    return 0 if 0 < deepest[0] <= 91 else 1


if __name__ == "__main__":
    sys.exit(main())

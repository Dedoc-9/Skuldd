"""gen_law.py, "the law-writer": numbers the clauses of the ray-line law from an indented outline (pioneer1, scratch).

Orlog clauses carry hierarchical numbers; this writes them so a moved line cannot leave a wrong number behind.
The law itself is the outline below: every word of it is the assistant's (Fable 5.2), 2026-12-13.

  python -B gen_law.py OUT.orl [--maxpts N] [--plant z3]
--maxpts N   grow to N points (default 9)
--plant z3   one extra clause that declares + + + a cancelling triple (a wrong table): the lines must differ
"""
import sys

OUTLINE = """
Let maxpts be MAXPTS
Let z3 be a list of 27 copies of 0
Let rx be 0
Let ry be 0
Let rz be 0
For each ux from 1 to 6, do the following
  Set rx to the quotient of the remainder of ux times ux by 7 by 2
  For each uy from 1 to 6, do the following
    Set ry to the quotient of the remainder of uy times uy by 7 by 2
    For each uz from 1 to 6, do the following
      Set rz to the quotient of the remainder of uz times uz by 7 by 2
      If the remainder of ux plus uy plus uz by 7 is 0, set item (rx times 9 plus ry times 3 plus rz plus 1) of z3 to 1
PLANTLINE
Let add4 be the list 0, 1, 2, 3, 1, 0, 3, 2, 2, 3, 0, 1, 3, 2, 1 and 0
Let pow3 be a list of 1 copies of 1
For each i3 from 1 to 28, do the following
  Append 3 times item i3 of pow3 to pow3
Let pow8 be a list of 1 copies of 1
For each i8 from 1 to 9, do the following
  Append 8 times item i8 of pow8 to pow8
Let tbl be a list of 36 copies of 0
Let words be a list of 1 copies of 0
Let k7s be a list of 1 copies of 8
Let k4s be a list of 1 copies of 8
Let lo be 1
Let hi be 1
Let lo8 be 1
Let hi8 be 0
Let wd be 0
Let k7 be 0
Let k4 be 0
Let tp be 0
Let op be 0
Let base be 0
Let rows be 0
Let tb be 0
Let ob be 0
Let tc be 0
Let ok be 0
Let x1 be 0
Let x2 be 0
Let x3 be 0
Let g7 be 0
Let g4 be 0
Let fits be 0
Let xa be 0
Let dd be 0
Let rd be 0
Let ss be 0
Let c7 be 0
Let c4 be 0
Let c0 be 0
Let total be 0
Say "ray lines over H7, grown one point at a time"
For each np from 3 to maxpts minus 1, do the following
  Set tp to the quotient of np times (np minus 1) by 2
  Set op to (the quotient of (np minus 1) times (np minus 2) by 2) minus 1
  Set base to item (op plus 1) of pow3
  Set rows to item np of pow3
  Set hi to the length of words
  For each ix from lo to hi, do the following
    Set wd to item ix of words
    Set k7 to item ix of k7s
    Set k4 to item ix of k4s
    For each b1 from 3 to np minus 1, do the following
      Set tb to the quotient of b1 times (b1 minus 1) by 2
      Set ob to (the quotient of (b1 minus 1) times (b1 minus 2) by 2) minus 1
      For each a1 from 1 to b1 minus 1, do the following
        Set item (tb plus a1 plus 1) of tbl to the remainder of (the quotient of wd by item (ob plus a1) of pow3) by 3
    For each row from 0 to rows minus 1, do the following
      For each a2 from 1 to np minus 1, do the following
        Set item (tp plus a2 plus 1) of tbl to the remainder of (the quotient of row by item a2 of pow3) by 3
      Set ok to 1
      For each ic from 2 to np minus 1, do the following
        If ok is 1, do the following
          Set tc to the quotient of ic times (ic minus 1) by 2
          For each ib from 1 to ic minus 1, do the following
            If ok is 1, do the following
              Set tb to the quotient of ib times (ib minus 1) by 2
              For each ia from 0 to ib minus 1, do the following
                Set x1 to the remainder of item (tb plus ia plus 1) of tbl plus item (tp plus ic plus 1) of tbl by 3
                Set x2 to the remainder of item (tc plus ia plus 1) of tbl plus item (tp plus ib plus 1) of tbl by 3
                Set x3 to the remainder of item (tp plus ia plus 1) of tbl plus item (tc plus ib plus 1) of tbl by 3
                If item (x1 times 9 plus x2 times 3 plus x3 plus 1) of z3 is 0, set ok to 0
      If ok is 1, do the following
        Append wd plus row times base to words
        Set g7 to -1
        If k7 is at least 0, do the following
          For each x7 from 0 to 6, do the following
            If g7 is less than 0, do the following
              Set fits to 1
              For each a7 from 1 to np minus 1, do the following
                Set xa to the remainder of (the quotient of k7 by item a7 of pow8) by 8
                Set dd to the remainder of xa minus x7 by 7
                Set rd to the quotient of the remainder of dd times dd by 7 by 2
                If dd is 0 or rd is not item (tp plus a7 plus 1) of tbl, set fits to 0
              If fits is 1, set g7 to k7 plus x7 times item np of pow8
        Append g7 to k7s
        Set g4 to -1
        If k4 is at least 0, do the following
          For each x4 from 0 to 3, do the following
            If g4 is less than 0, do the following
              Set fits to 1
              For each a4 from 1 to np minus 1, do the following
                Set xa to the remainder of (the quotient of k4 by item a4 of pow8) by 8
                Set ss to item (xa times 4 plus x4 plus 1) of add4
                If ss is 0 or ss minus 1 is not item (tp plus a4 plus 1) of tbl, set fits to 0
              If fits is 1, set g4 to k4 plus x4 times item np of pow8
        Append g4 to k4s
  Set lo to hi plus 1
  Set hi to the length of words
  Set c7 to 0
  Set c4 to 0
  Set c0 to 0
  For each jx from lo to hi, do the following
    If item jx of k7s is at least 0, increase c7 by 1
    Otherwise, if item jx of k4s is at least 0, increase c4 by 1
    Otherwise, increase c0 by 1
  Say "points " followed by np plus 1 followed by ": lines " followed by hi minus lo plus 1 followed by ", from F7 " followed by c7 followed by ", from F4 only " followed by c4 followed by ", from neither " followed by c0
  We claim that c0 is 0, by the theorem "RL7_LIFT: a table over H7 that passes the four-point test comes from points over F7 or over F4"
  If np plus 1 is 8, do the following
    Set lo8 to lo
    Set hi8 to hi
  If np plus 1 is 9, do the following
    We claim that hi minus lo plus 1 is 0, by the theorem "RL7_NINE: no table over H7 passes the four-point test on nine things"
For each j8 from lo8 to hi8, do the following
  Say "word " followed by item j8 of words
  Increase total by item j8 of words
Say "sum of the eight-point words: " followed by total
"""

HEAD = [
    "Title: The Ray Line over H7.",
    "Note: Tables of three rays (0 is +, 1 is -, 2 is |) on the pairs of n things. A table passes when every four "
    "things pass the three-term test of H7, the field of seven elements with its cubes divided out.",
    "Note: Lines are grown one point at a time in normal form, 20 trits for eight points. Each carries the "
    "coordinates of its points over F7 and over F4 as base-8 digits, or -1 when it has none.",
    "Note: The two claims cite theorems proved in Coq in scratch (RAYLINE7, a candidate); the run also checks them.",
]


def main():
    out, maxpts, plant = sys.argv[1], "9", ""
    args = sys.argv[2:]
    while args:
        a = args.pop(0)
        if a == "--maxpts":
            maxpts = args.pop(0)
        elif a == "--plant":
            plant = args.pop(0)
    text = OUTLINE.replace("MAXPTS", maxpts)
    text = text.replace("PLANTLINE\n", "Set item 1 of z3 to 1\n" if plant == "z3" else "")
    lines, counters = list(HEAD), [0]
    for raw in text.split("\n"):
        if not raw.strip():
            continue
        depth = (len(raw) - len(raw.lstrip(" "))) // 2
        del counters[depth + 1:]
        while len(counters) < depth + 1:
            counters.append(0)
        counters[depth] += 1
        lines.append("§" + ".".join(str(c) for c in counters) + " " + raw.strip() + ".")
    open(out, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    print("wrote %s: %d clauses, maxpts %s%s" % (out, len(lines) - len(HEAD), maxpts, ", PLANT " + plant if plant else ""))


if __name__ == "__main__":
    sys.exit(main())

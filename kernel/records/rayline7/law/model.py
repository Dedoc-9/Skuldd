"""model.py: the Python model of the ray line over H_7 (pioneer1, scratch). Standard library only.

Written by the assistant (Fable 5.2), 2026-12-13. Mirrors RAYLINE7_Statement.v's definitions (ray7 from x*x mod 7,
zero3 from sums in F_7, F_4 by tables) and the law's algorithm (classes grown one point at a time, each carrying its
coordinates), and prints the lines the law prints.

A table on n points in normal form (chi(0,j) = +, chi(1,2) = +) is a word: the entry chi(a,j), 1 <= a < j, j >= 3,
is the trit at position off(j) + a - 1, off(j) = (j-1)(j-2)/2 - 1. Eight points are 20 trits: a word below 3^20.

  python -B model.py            the law's lines
  python -B model.py words8     the 120 eight-point words, one per line, ascending (for the sweep)
  python -B model.py audit      independent checks of the growth, the coordinates and the Coq proof's candidates
PLANT=nof4 forgets the F_4 coordinates (the audit and the law's lines must then differ or fail).
"""
import itertools
import os
import sys

PLANT = os.environ.get("PLANT", "")


def rmul(x, y):
    return (x + y) % 3


def ray7(x):
    return {1: 0, 2: 1, 4: 2}.get((x * x) % 7)


Z3 = {(a, b, c): any((x + y + z) % 7 == 0 and ray7(x) == a and ray7(y) == b and ray7(z) == c
                     for x in range(1, 7) for y in range(1, 7) for z in range(1, 7))
      for a in range(3) for b in range(3) for c in range(3)}

LOG4, EXP4 = {1: 0, 2: 1, 3: 2}, {0: 1, 1: 2, 2: 3}


def add4(x, y):
    return x ^ y


def mul4(x, y):
    return 0 if x == 0 or y == 0 else EXP4[(LOG4[x] + LOG4[y]) % 3]


def ray4(x):
    return None if x == 0 else x - 1


def off(j):
    return (j - 1) * (j - 2) // 2 - 1


def entry(w, a, b):
    if a == 0 or b < 3:
        return 0
    return (w // 3 ** (off(b) + a - 1)) % 3


def test4(w, a, b, c, d):
    return Z3[(rmul(entry(w, a, b), entry(w, c, d)), rmul(entry(w, a, c), entry(w, b, d)),
               rmul(entry(w, a, d), entry(w, b, c)))]


def ext_ok(w, p):
    return all(test4(w, a, b, c, p) for c in range(p) for b in range(c) for a in range(b))


def digit(k, j):
    return (k // 8 ** (j - 1)) % 8


def ext7(w, k, p):
    if k < 0:
        return -1
    for x in range(7):
        if all(ray7(digit(k, a) - x) == entry(w, a, p) for a in range(1, p)):
            return k + x * 8 ** (p - 1)
    return -1


def ext4(w, k, p):
    if k < 0 or PLANT == "nof4":
        return -1
    for x in range(4):
        if all(ray4(add4(digit(k, a), x)) == entry(w, a, p) for a in range(1, p)):
            return k + x * 8 ** (p - 1)
    return -1


def levels(pmax=9):
    """{n: [(word, F_7 coordinates or -1, F_4 coordinates or -1)]} for n = 3..pmax points."""
    out = {3: [(0, 8, -1 if PLANT == "nof4" else 8)]}       # x_1 = 0, x_2 = 1 in both fields
    for p in range(3, pmax):
        base, nxt = 3 ** off(p), []
        for (w, k7, k4) in out[p]:
            for r in range(3 ** (p - 1)):
                w2 = w + r * base
                if ext_ok(w2, p):
                    nxt.append((w2, ext7(w2, k7, p), ext4(w2, k4, p)))
        out[p + 1] = nxt
    return out


def lines():
    lv = levels()
    out = ["ray lines over H7, grown one point at a time"]
    for n in range(4, 10):
        f7 = sum(1 for (_, k7, _) in lv[n] if k7 >= 0)
        f4 = sum(1 for (_, k7, k4) in lv[n] if k7 < 0 and k4 >= 0)
        none = sum(1 for (_, k7, k4) in lv[n] if k7 < 0 and k4 < 0)
        out.append("points %d: lines %d, from F7 %d, from F4 only %d, from neither %d" % (n, len(lv[n]), f7, f4, none))
    for (w, _, _) in lv[8]:
        out.append("word %d" % w)
    out.append("sum of the eight-point words: %d" % sum(w for (w, _, _) in lv[8]))
    return out


def audit():
    bad = 0
    lv = levels()
    counts = [len(lv[n]) for n in range(4, 10)]
    print("growth counts, 4 to 9 points:", counts)
    bad += counts != [5, 22, 60, 120, 120, 0]
    # 1. brute force, no growth: every word on n <= 6 points, every four points tested
    for n in (4, 5, 6):
        allw = [w for w in range(3 ** off(n))
                if all(test4(w, a, b, c, d) for a, b, c, d in itertools.combinations(range(n), 4))]
        same = sorted(allw) == sorted(w for (w, _, _) in lv[n])
        print("brute force n=%d: %d passing words; equal to the grown level: %s" % (n, len(allw), same))
        bad += not same
    # 2. the Coq proof's candidates: exact brackets of fixed point lists
    c7 = [[(1, 0), (0, 1), (1, 1)] + [(x, 1) for x in perm] for perm in itertools.permutations([2, 3, 4, 5, 6])]
    c4 = [[(1, 0), (0, 1), (1, 1), (2, 1), (3, 1)], [(1, 0), (0, 1), (1, 1), (3, 1), (2, 1)]]

    def m7(w, n, ps):
        return all(ray7(ps[a][0] * ps[b][1] - ps[b][0] * ps[a][1]) == entry(w, a, b)
                   for b in range(n) for a in range(b))

    def m4(w, n, ps):
        return n <= 5 and all(ray4(add4(mul4(ps[a][0], ps[b][1]), mul4(ps[b][0], ps[a][1]))) == entry(w, a, b)
                              for b in range(n) for a in range(b))
    for n in range(3, 9):
        miss = both = only4 = 0
        for (w, k7, k4) in lv[n]:
            h7, h4 = any(m7(w, n, ps) for ps in c7), any(m4(w, n, ps) for ps in c4)
            miss += not (h7 or h4)
            only4 += (h4 and not h7)
            bad += (h7 != (k7 >= 0)) or (PLANT != "nof4" and h4 != (k4 >= 0))
        print("candidates n=%d: %d lines, without a candidate %d, F4 only %d" % (n, len(lv[n]), miss, only4))
        bad += miss
    # 3. one changed entry of an eight-point table (any of the 28 pairs, rescaled back is not needed: the test
    #    is invariant under rescaling) never passes
    passed = 0
    quads = list(itertools.combinations(range(8), 4))
    for (w, _, _) in lv[8]:
        tab = {(a, b): entry(w, a, b) for b in range(8) for a in range(b)}
        for pr in list(tab):
            for delta in (1, 2):
                t2 = dict(tab)
                t2[pr] = (tab[pr] + delta) % 3
                if all(Z3[(rmul(t2[(a, b)], t2[(c, d)]), rmul(t2[(a, c)], t2[(b, d)]), rmul(t2[(a, d)], t2[(b, c)]))]
                       for a, b, c, d in quads):
                    passed += 1
    print("one changed entry of an eight-point table: %d of %d changes still pass" % (passed, 120 * 28 * 2))
    bad += passed != 0
    print("zero3 table (rays 0,1,2 = +,-,|), true triples:", sorted(k for k, v in Z3.items() if v))
    print("MODEL AUDIT %s (%d bad)" % ("HELD" if bad == 0 else "RED", bad))
    return 0 if bad == 0 else 1


def main():
    sys.stdout.reconfigure(newline="\n")
    mode = sys.argv[1] if len(sys.argv) > 1 else "lines"
    if mode == "audit":
        return audit()
    if mode == "words8":
        for w in sorted(w for (w, _, _) in levels(8)[8]):
            print(w)
        return 0
    print("\n".join(lines()))
    return 0


if __name__ == "__main__":
    sys.exit(main())

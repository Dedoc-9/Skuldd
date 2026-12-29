#!/usr/bin/env python3
"""Check the twin's 'to N decimals' (SPEC §18.5) against two other ways to work it out.

The twin works with whole numbers only (decimals_text and exact_ratio in twin.py; that is checked here too, on
their syntax trees). This script may use fractions and decimal, and works every value out twice more:

  by text      item 4 word for word: the exact decimal value as `Say` prints it, zeros behind it, N digits kept,
               one added if the next digit is 5 or more; for a quotient the digits of the long division;
  by decimal   for a stored number, its exact Decimal value quantized with ROUND_HALF_UP; for a quotient the
               Fraction A/B, |x| * 10^N + 1/2 and its floor.

Three kinds of values and quotients, each random, at the edges, on ties and beside ties; then whole programs that go
through the twin's parser, compiler and run. Every tie is asserted to be one, so the ties are not there by name only.

usage: python round5.py [--n COUNT]        (COUNT random values of each of the four sorts, default 20000)
Exit status 0 when nothing differs, else 1. Ends by itself in well under two minutes.
"""
import ast
import hashlib
import importlib.util
import math
import os
import random
import struct
import sys
from decimal import ROUND_HALF_UP, Context, Decimal
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("orlog_twin", os.path.join(HERE, "twin.py"))
twin = importlib.util.module_from_spec(spec)
spec.loader.exec_module(twin)

TWO32 = 1 << 32
BIG = Context(prec=1400)          # a Float has at most 309 digits before the point and 1074 behind it
LOW, HIGH = -(1 << 63), (1 << 63) - 1


# ---------------------------------------------------------------- the two other ways
def add_one(digits):
    """One added to a string of decimal digits, with its carries, by the school's method."""
    out = list(digits)
    i = len(out) - 1
    while i >= 0:
        if out[i] == "9":
            out[i] = "0"
            i -= 1
        else:
            out[i] = str(int(out[i]) + 1)
            return "".join(out)
    return "1" + "".join(out)


def cut(neg, whole, frac, n):
    """Items 4 and 5 on digit strings: whole and frac are the digits before and behind the point."""
    frac = frac + "0" * (n + 1)
    kept = whole + frac[:n]
    if int(frac[n]) >= 5:
        kept = add_one(kept)
    kept = kept.lstrip("0").rjust(n + 1, "0")
    return ("-" if neg and kept.strip("0") else "") + kept[:-n] + "." + kept[-n:]


def by_text(t, v, n):
    s = twin.to_text(t, v).decode("ascii")          # what Say prints (RUNTIME-SPEC §3)
    neg = s.startswith("-")
    whole, _, frac = s.lstrip("-").partition(".")
    return cut(neg, whole, frac, n)


def by_text_quotient(a, b, n):
    whole, rest = divmod(abs(a), abs(b))
    frac = []
    for _ in range(n + 1):                          # long division, one digit at a time
        d, rest = divmod(rest * 10, abs(b))
        frac.append(str(d))
    return cut((a < 0) != (b < 0), str(whole), "".join(frac), n)


def by_decimal(t, v, n):
    if t == "X":
        d = BIG.divide(Decimal(v), Decimal(TWO32))
    else:
        d = Decimal(v)                              # exact for a whole number and for a Float
    q = d.quantize(Decimal(1).scaleb(-n), rounding=ROUND_HALF_UP, context=BIG)
    s = format(q, "f")
    return s.lstrip("-") if not q else s


def by_fraction(a, b, n):
    x = Fraction(a, b)
    k = math.floor(abs(x) * 10 ** n + Fraction(1, 2))
    s = str(k).rjust(n + 1, "0")
    return ("-" if x < 0 and k else "") + s[:-n] + "." + s[-n:]


# ---------------------------------------------------------------- the values
def floats_near(x):
    return [x, math.nextafter(x, math.inf), math.nextafter(x, -math.inf)]


def stored_values(rng, count):
    """(type, value, n, sort) for the three types."""
    out = []

    def every_n(t, v, sort):
        for n in range(1, 10):
            out.append((t, v, n, sort))
    # the edges, with every N
    for v in (0, 1, -1, 9, 10, -10, HIGH, LOW, HIGH - 1, LOW + 1):
        every_n("I", v, "edge")
        every_n("X", v, "edge")
    for v in (0.0, -0.0, 5e-324, -5e-324, 2.2250738585072014e-308, 1.7976931348623157e308, -1.7976931348623157e308,
              0.1, 0.5, 2.675, 1.005, 0.95, 1e23, 9007199254740993.0, 0.045, 0.055, 1e-9, 5e-10, 4.9e-10):
        for w in (v, -v):
            every_n("F", w, "edge")
    # random ones of every size
    for _ in range(count):
        size = rng.randrange(1, 64)
        v = rng.getrandbits(size) - (rng.getrandbits(size) if rng.random() < 0.5 else 0)
        out.append(("I", max(LOW, min(HIGH, v)), rng.randrange(1, 10), "random"))
        v = rng.getrandbits(size) * rng.choice((1, -1))
        out.append(("X", max(LOW, min(HIGH, v)), rng.randrange(1, 10), "random"))
        bits = rng.getrandbits(64)
        if (bits >> 52) & 0x7FF != 0x7FF:
            out.append(("F", struct.unpack(">d", struct.pack(">Q", bits))[0], rng.randrange(1, 10), "random"))
        out.append(("F", rng.uniform(-1000, 1000), rng.randrange(1, 10), "random"))
    # ties: j / 2^(n+1) with j odd has exactly n+1 digits behind the point, and the last one is 5
    for _ in range(count):
        n = rng.randrange(1, 10)
        j = (rng.getrandbits(rng.randrange(1, 33)) | 1) * rng.choice((1, -1))      # below 2^32, so its Fix is below 2^62
        out.append(("X", j << (31 - n), n, "tie"))
        out.append(("F", math.ldexp(j, -(n + 1)), n, "tie"))
        out.append(("X", (j << (31 - n)) + rng.choice((1, -1)), n, "beside"))
        out.append(("F", rng.choice(floats_near(math.ldexp(j, -(n + 1)))[1:]), n, "beside"))
        # numbers written with a 5 behind the last kept digit, as somebody would write them
        k = rng.randrange(0, 10 ** rng.randrange(1, 9))
        exact = Fraction(2 * k + 1, 2 * 10 ** n)
        raw = math.floor(exact * TWO32)
        if raw + 1 <= HIGH:
            out.append(("X", raw * rng.choice((1, -1)), n, "beside"))
            out.append(("X", (raw + 1) * rng.choice((1, -1)), n, "beside"))
        for w in floats_near(float(exact)):
            out.append(("F", w * rng.choice((1, -1)), n, "beside"))
    return out


def quotients(rng, count):
    out = []
    edge = (1, -1, 2, 3, -7, 8, 9, 10, HIGH, LOW, LOW + 1)
    for a in edge + (0,):
        for b in edge:
            for n in range(1, 10):
                out.append((a, b, n, "edge"))
    for _ in range(count):
        n = rng.randrange(1, 10)
        a = rng.getrandbits(rng.randrange(1, 64)) * rng.choice((1, -1))
        b = (rng.getrandbits(rng.randrange(1, 64)) or 1) * rng.choice((1, -1))
        out.append((a, b, n, "random"))
        # ties: (2k+1) m / (2 * 10^n m), and the same with one more and one less above
        m = rng.randrange(1, 10 ** rng.randrange(1, 9))
        b = 2 * 10 ** n * m
        k = rng.randrange(0, max(1, min(10 ** rng.randrange(1, 9), HIGH // (2 * m) - 1)))
        a = (2 * k + 1) * m
        if b <= HIGH and a < HIGH:
            s, z = rng.choice((1, -1)), rng.choice((1, -1))
            out.append((s * a, z * b, n, "tie"))
            out.append((s * (a + 1), z * b, n, "beside"))
            out.append((s * (a - 1), z * b, n, "beside"))
    return out


# ---------------------------------------------------------------- the twin's own code: whole numbers only
def whole_numbers_only():
    """decimals_text and exact_ratio: no float constant, no '/', none of the named helpers. Returns what is wrong."""
    with open(os.path.join(HERE, "twin.py"), "rb") as fh:
        tree = ast.parse(fh.read().decode("utf-8"))
    bad = []
    found = 0
    for fn in ast.walk(tree):
        if isinstance(fn, ast.FunctionDef) and fn.name in ("decimals_text", "exact_ratio"):
            found += 1
            for x in ast.walk(fn):
                if isinstance(x, ast.Constant) and isinstance(x.value, float):
                    bad.append("%s: the float %r" % (fn.name, x.value))
                if isinstance(x, ast.Div):
                    bad.append("%s: a '/'" % fn.name)
                if isinstance(x, ast.Name) and x.id in ("Decimal", "Fraction", "decimal", "fractions", "round", "format",
                                                        "float", "math"):
                    bad.append("%s: %s" % (fn.name, x.id))
                if isinstance(x, ast.Attribute) and x.attr in ("format", "fmt_f", "fmt_x", "fmt_i", "to_text"):
                    bad.append("%s: .%s" % (fn.name, x.attr))
    if found != 2:
        bad.append("%d of 2 functions found" % found)
    return bad


# ---------------------------------------------------------------- whole programs
def run_program(lines):
    text = "".join("§%d %s\n" % (i, l) for i, l in enumerate(lines, 1))
    prog = twin.compile_text(text, "0" * 64)
    rt, status = twin.execute(prog, "0" * 64)
    assert status == "COMPLETED", status
    return rt.out.decode("utf-8").split("\n")[:-1]


def programs(rng, count):
    """Texts whose Say lines are written numbers and divisions; returns (lines, what each line must print)."""
    out = []
    lines, want = [], []
    for _ in range(count):
        n = rng.randrange(1, 10)
        k = rng.randrange(4)
        neg = rng.random() < 0.4
        if k == 0:
            v = rng.getrandbits(rng.randrange(1, 63))
            lines.append("Say %s%d to %d decimals." % ("-" if neg else "", v, n))
            want.append(by_text("I", -v if neg else v, n))
        elif k == 1:                                # a Fix: the literal goes half to even into 2^-32 (§5)
            digits = "%d.%0*d" % (rng.randrange(0, 1000), rng.randrange(1, 12), rng.randrange(0, 10 ** 6))
            x = Fraction(digits) * TWO32
            raw = math.floor(x)
            rest = x - raw
            if rest > Fraction(1, 2) or (rest == Fraction(1, 2) and raw % 2):
                raw += 1
            lines.append("Say %s%s to %d decimals." % ("-" if neg else "", digits, n))
            want.append(by_text("X", -raw if neg else raw, n))
        else:
            a = rng.getrandbits(rng.randrange(1, 63)) if k == 2 else rng.randrange(0, 2000)
            b = (rng.getrandbits(rng.randrange(1, 63)) or 1) if k == 2 else rng.choice((8, 16, 40, 200, 2000, 3, 7))
            minus = rng.random() < 0.3
            lines.append("Say %s%d divided by %s%d to %d decimals." % ("-" if neg else "", a, "-" if minus else "", b, n))
            want.append(by_text_quotient(-a if neg else a, -b if minus else b, n))
        if len(lines) == 500:
            out.append((lines, want))
            lines, want = [], []
    if lines:
        out.append((lines, want))
    return out


def main(argv):
    count = int(argv[argv.index("--n") + 1]) if "--n" in argv else 20000
    rng = random.Random(185)
    bad = 0
    tally = {}
    digest = hashlib.sha256()

    def note(kind, sort, ok, what):
        nonlocal bad
        tally[(kind, sort)] = tally.get((kind, sort), 0) + 1
        if not ok:
            bad += 1
            if bad <= 20:
                print("DIFFERS: " + what)

    for t, v, n, sort in stored_values(rng, count):
        assert t == "F" or LOW <= v <= HIGH, (t, v)
        num, den = twin.exact_ratio(t, v)
        assert den > 0
        got = twin.decimals_text(num, den, n)
        want1, want2 = by_text(t, v, n), by_decimal(t, v, n)
        if sort == "tie" and v:
            twice = Fraction(num, den) * 10 ** n * 2
            assert twice.denominator == 1 and twice.numerator % 2 == 1, (t, v, n)
        digest.update(got.encode("ascii") + b"\n")
        note({"I": "Int", "X": "Fix", "F": "Float"}[t], sort, got == want1 == want2,
             "%s %r to %d: %s, by text %s, by decimal %s" % (t, v, n, got, want1, want2))
    for a, b, n, sort in quotients(rng, count):
        assert LOW <= a <= HIGH and LOW <= b <= HIGH and b, (a, b)
        got = twin.decimals_text(a, b, n)
        want1, want2 = by_text_quotient(a, b, n), by_fraction(a, b, n)
        if sort == "tie":
            twice = Fraction(a, b) * 10 ** n * 2
            assert twice.denominator == 1 and twice.numerator % 2 == 1, (a, b, n)
        digest.update(got.encode("ascii") + b"\n")
        note("quotient", sort, got == want1 == want2,
             "%d/%d to %d: %s, by text %s, by fraction %s" % (a, b, n, got, want1, want2))
    for lines, want in programs(rng, count // 2):
        got = run_program(lines)
        assert len(got) == len(want)
        for l, g, w in zip(lines, got, want):
            note("program", "line", g == w, "%s gives %s, by text %s" % (l, g, w))
    for t in ("F",):                                # infinities and NaN have no ratio (item 6)
        for x in (math.inf, -math.inf, math.nan):
            note("Float", "not finite", twin.exact_ratio(t, x) is None, "%r has a ratio" % x)
    wrong = whole_numbers_only()
    for w in wrong:
        print("NOT WHOLE NUMBERS ONLY: " + w)
    for key in sorted(tally):
        print("%-9s %-10s %7d" % (key[0], key[1], tally[key]))
    print("%d values, each worked out in two other ways; %d differ; the twin's two functions use whole numbers only: %s; "
          "sha256 of the twin's texts %s" % (sum(tally.values()), bad, "no" if wrong else "yes", digest.hexdigest()[:16]))
    return 1 if (bad or wrong) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

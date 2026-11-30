"""Generate the conformance vectors of 'the binary exponent of X' (f_logb) and 'X scaled by 2 to the power N'
(f_scaleb) from the reference (numeric_ref), into vectors/runtime-vectors-scale.txt.

A file of its own, so that vectors/runtime-vectors.txt and its published digest stay byte for byte as they are.
Same line format as src/gen_vectors.py. The cases are chosen by class, not at random, except the last block:
  f_logb   every biased exponent 0..2047 with the smallest and the largest significand, both signs; every
           subnormal with one bit set and with all bits below it set; the zeros, the infinities, NaN payloads.
  f_scaleb edge values of x (zeros, subnormals, tie patterns, the extremes) against edge values of n (around 0,
           53, the subnormal boundary 1022..1076, the overflow boundary, 2098..2100, the clamp 2200 and 3000, and
           the i64 extremes), then seeded pairs whose results fall in the subnormal range, then designed pairs
           that a scaling rounding twice, or rounding a tie away from zero, would print differently (see below).
"""
import hashlib
import os
import random
import sys
from fractions import Fraction

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from orlog import numeric_ref as N  # noqa: E402

F = N.f_from_bits
out = []


def fb(x):
    return "f:%016X" % N.f_bits(x)


def emit(op, args, fn):
    try:
        r = fn()
    except N.Refusal as e:
        out.append("%s %s => !%s" % (op, " ".join(args), e.code))
        return
    out.append("%s %s => %s" % (op, " ".join(args), r))


SPECIAL = [0x0000000000000000, 0x8000000000000000, 0x7FF0000000000000, 0xFFF0000000000000,
           0x7FF8000000000000, 0xFFF8000000000000, 0x7FF0000000000001, 0x7FF4000000000000, 0xFFFFFFFFFFFFFFFF]

logb_bits = list(SPECIAL)
for be in range(2048):
    for s in (0, 1):
        for frac in (0, 0xFFFFFFFFFFFFF):
            logb_bits.append((s << 63) | (be << 52) | frac)
for k in range(52):
    for s in (0, 1):
        logb_bits.append((s << 63) | (1 << k))
        logb_bits.append((s << 63) | ((1 << (k + 1)) - 1))
seen = set()
for b in logb_bits:
    if b in seen:
        continue
    seen.add(b)
    x = F(b)
    emit("f_logb", ["f:%016X" % b], lambda: "i:%d" % N.f_logb(x))

XS = SPECIAL + [0x3FF0000000000000, 0x3FF8000000000000, 0xBFF8000000000000, 0x3FF0000000000001, 0x3FFFFFFFFFFFFFFF,
                0x0010000000000000, 0x8010000000000000, 0x0010000000000001, 0x0018000000000000, 0x001FFFFFFFFFFFFF,
                0x000FFFFFFFFFFFFF, 0x0008000000000000, 0x0000000000000001, 0x8000000000000001, 0x0000000000000003,
                0x0000000000000002, 0x0000000000000005, 0x7FEFFFFFFFFFFFFF, 0xFFEFFFFFFFFFFFFF, 0x7FE0000000000000,
                0x4340000000000001, 0x3CB0000000000000, 0x3FE8000000000000, 0x4008000000000000, 0x3FF4000000000000,
                0x3FFC000000000000, 0x3FF0000000000003]
NS = [0, 1, -1, 2, -2, 52, -52, 53, -53, 54, -54, 1022, -1022, 1023, -1023, 1024, -1024, 1025, -1025,
      1074, -1074, 1075, -1075, 1076, -1076, 1077, -1077, 2046, -2046, 2047, -2047, 2097, -2097, 2098, -2098,
      2099, -2099, 2100, -2100, 2199, -2199, 2200, -2200, 2201, -2201, 2999, -2999, 3000, -3000, 3001, -3001,
      1 << 31, -(1 << 31), 1 << 62, -(1 << 62), N.I64_MAX, N.I64_MIN]
for b in XS:
    x = F(b)
    for n in NS:
        emit("f_scaleb", ["f:%016X" % b, "i:%d" % n], lambda: fb(N.f_scaleb(x, n)))
rng = random.Random(20261130)
for _ in range(1500):
    b = rng.getrandbits(63) | (rng.getrandbits(1) << 63)
    x = F(b)
    if x != x or x in (float("inf"), float("-inf")) or x == 0.0:
        continue
    e = N.f_logb(x)
    n = -1074 - e + rng.randint(-56, 56)           # results around and inside the subnormal range
    emit("f_scaleb", ["f:%016X" % b, "i:%d" % n], lambda: fb(N.f_scaleb(x, n)))
    n2 = 1023 - e + rng.randint(-2, 2)             # results around the overflow threshold
    emit("f_scaleb", ["f:%016X" % b, "i:%d" % n2], lambda: fb(N.f_scaleb(x, n2)))


# Designed pairs, after the lines above so that those keep their places. Each result lies in the subnormal range,
# where a rounding defect prints a different line, and a pair is kept only when the reference's one rounding and
# the defect's rounding differ, both computed here from numeric_ref and exact rationals:
#   twice  x * 2^-1022 rounded first and the rest rounded again: a scaling without guard bits (double rounding);
#   away   a tie rounded away from zero instead of to even.
# The candidates are walked in a fixed order and every k-th one kept, at most DESIGNED_MAX of each kind.
DESIGNED_MAX = 500


def twice(x, n):
    return N.f_scaleb(N.f_scaleb(x, -1022), n + 1022)


def away(x, n):
    v = abs(Fraction(x)) * Fraction(2) ** (n + 1074)       # the result in units of 2^-1074; below 2^52 here
    q = v.numerator // v.denominator
    return F(((N.f_bits(x) >> 63) << 63) | (q + (1 if v - q >= Fraction(1, 2) else 0)))


def bits_of(sign, e, m):                               # m * 2^(e - 52), 2^52 <= m < 2^53, e a normal exponent
    return (sign << 63) | ((e + 1023) << 52) | (m - (1 << 52))


def designed(cands, defect):
    keep = [(b, n) for b, n in cands if N.f_bits(N.f_scaleb(F(b), n)) != N.f_bits(defect(F(b), n))]
    if not keep:
        sys.exit("REFUSED: no '%s' candidate of %d rounds differently from the reference, so the designed "
                 "pairs would be empty; check the reference's rounding first (nothing written)"
                 % (defect.__name__, len(cands)))
    step = -(-len(keep) // DESIGNED_MAX)
    for b, n in keep[::step]:
        x = F(b)
        emit("f_scaleb", ["f:%016X" % b, "i:%d" % n], lambda: fb(N.f_scaleb(x, n)))
    return len(keep[::step]), len(keep), len(cands)


# twice: the bit 2^j of m sits at the result's half quantum and bit 0 is the only bit below it; the first rounding
# (at x * 2^-1022, which drops the low -e bits) erases bit 0, and the second then sees a tie it rounds to even.
# The self-test's own case (0x3FE0000000000001, -1074) and its negative come first, so the stride keeps them.
cands = [(0x3FE0000000000001, -1074), (0xBFE0000000000001, -1074)]
for e in range(-1, -53, -1):
    for j in range(-e, 53):
        for sign in (0, 1):
            m = (1 << 52) | (1 << j) | 1 if j < 52 else (1 << 52) | 1
            cands.append((bits_of(sign, e, m), -1023 - e - j))
n_twice = designed(cands, twice)
# away: exact ties whose lower neighbour is even (bit 2^j of m at the half quantum, nothing below it, the bit above
# it clear), for x across the exponents and the result across the subnormal range.
cands = []
for e in list(range(-60, 61)) + [-1022, -1021, -1000, -700, 500, 1000, 1022, 1023]:
    for j in range(0, 53):
        for sign in (0, 1):
            m = (1 << 52) | (1 << j) if j < 52 else 1 << 52
            cands.append((bits_of(sign, e, m), -1023 - e - j))
n_away = designed(cands, away)

body ="\n".join(out) + "\n"
dst = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "vectors")
with open(os.path.join(dst, "runtime-vectors-scale.txt"), "wb") as fh:
    fh.write(body.encode("ascii"))
print("designed: twice %d of %d kept (%d candidates), away %d of %d kept (%d candidates)" % (n_twice + n_away))
print("vectors:", len(out), "sha256:", hashlib.sha256(body.encode("ascii")).hexdigest())

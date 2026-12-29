"""Generate the conformance vectors of 'E to N decimals' (SPEC §18.5) from the reference (interp.fmt_places), into
vectors/runtime-vectors-places.txt.

A file of its own, so that the other two vector files and their digests stay byte for byte as they are. Same line
format as src/gen_vectors.py. i_places, x_places and f_places take a value and N; q_places takes a dividend, a
divisor that is not 0 (the lowered program refuses a 0 before the call) and N. The cases are chosen by class:
  ties       values whose next digit is a 5 with nothing behind it, for every N, and their neighbours one unit of the
             type below and above: what a half away from zero and a half to even print differently;
  carries    values that round up through nines into the digits before the point;
  signs      small negative values that print as zero, the Float -0.0, both signs of everything else;
  edges      the ends of Int and Fix, quotients whose remainder times ten passes 64 bits, a Float at every power of
             two from 2^-90 to 2^70 (where the C and Rust runtimes change their method), subnormals, the largest;
  refused    infinities and NaNs;
then seeded values of all four."""
import hashlib
import os
import random
import struct
import sys
from fractions import Fraction

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from orlog.interp import fmt_places  # noqa: E402

I64_MIN, I64_MAX = -(1 << 63), (1 << 63) - 1
NS = range(1, 10)
out, seen = [], set()


def emit(op, args, n, value):
    line = "%s %s i:%d" % (op, args, n)
    if line not in seen:
        seen.add(line)
        out.append("%s => %s" % (line, "!NOT-FINITE" if value is None else "s:" + fmt_places(value, n).decode("ascii")))


def ints(v, ns=NS):
    for n in ns:
        emit("i_places", "i:%d" % v, n, Fraction(v))


def fixes(raw, ns=NS):
    for n in ns:
        for r in (raw, -raw):
            if I64_MIN <= r <= I64_MAX:
                emit("x_places", "x:%d" % r, n, Fraction(r, 1 << 32))


def floats(bits, ns=NS):
    for n in ns:
        for b in (bits, bits | 1 << 63):
            x = struct.unpack("<d", struct.pack("<Q", b))[0]
            emit("f_places", "f:%016X" % b, n, None if (b >> 52) & 0x7FF == 0x7FF else Fraction(x))


def quotients(a, b, ns=NS):
    for n in ns:
        if b != 0:
            emit("q_places", "i:%d i:%d" % (a, b), n, Fraction(a, b))


def bits_of(q):                                         # of a Fraction that a binary64 holds, or the nearest below
    return struct.unpack("<Q", struct.pack("<d", float(q)))[0]


for v in (0, 1, -1, 7, -7, 10, 99, -100, 123456789, I64_MAX, I64_MIN, I64_MIN + 1):
    ints(v)
for n in NS:                                            # ties: an odd number of halves of the last digit
    unit = Fraction(1, 2 * 10 ** n)
    for k in [1, 3, 5, 7, 9, 19, 199, 2 * 10 ** n - 1] + [5 ** (n + 1) * j for j in (1, 3, 5, 7, 9)]:
        raw = k * unit * (1 << 32)                      # exact only where k holds enough fives; else its two neighbours
        low = raw.numerator // raw.denominator
        for r in (low - 1, low, low + 1):
            fixes(r, (n,))
        b = bits_of(k * unit)
        for x in (b - 1, b, b + 1):
            floats(x, (n,))
        quotients(k, 2 * 10 ** n, (n,))
        quotients(-k, 2 * 10 ** n, (n,))
        quotients(k * 10 ** 6 - 1, 2 * 10 ** (n + 6), (n,))
        quotients(k * 10 ** 6 + 1, -2 * 10 ** (n + 6), (n,))
for raw in (0, 1, 2, (1 << 31) - 1, 1 << 31, (1 << 31) + 1, (1 << 32) - 1, 1 << 32, (9 << 32) + (1 << 32) - 1, I64_MAX,
            I64_MAX - 1, 1 << 63):
    fixes(raw)
for e in range(-90, 71):
    for m in (1 << 52, (1 << 53) - 1, 0x15555555555555):
        floats((e + 1023) << 52 | (m - (1 << 52)), (1, 2, 5, 9))
for b in (0, 1, 2, 0x000FFFFFFFFFFFFF, 0x0010000000000000, 0x7FEFFFFFFFFFFFFF, 0x7FF0000000000000, 0x7FF0000000000001,
          0x7FF8000000000000, 0x7FFFFFFFFFFFFFFF, 0x4005666666666666, 0x3FDCCCCCCCCCCCCD, 0x3FF0147AE147AE14):
    floats(b)
for a in range(-12, 13):
    for b in list(range(-9, 0)) + list(range(1, 10)):
        quotients(a, b, (1, 2, 3))
for a in (I64_MIN, I64_MIN + 1, -1, 1, 5, I64_MAX - 1, I64_MAX, I64_MAX // 2, 10 ** 18):
    for b in (I64_MIN, I64_MIN + 1, -3, -1, 1, 3, 7, I64_MAX - 1, I64_MAX, 1 << 62, 10 ** 18 + 9):
        quotients(a, b, (1, 2, 9))
rng = random.Random(20261229)
for _ in range(400):
    n = (rng.randint(1, 9),)
    ints(rng.getrandbits(rng.randint(1, 63)) * rng.choice((1, -1)), n)
    fixes(rng.getrandbits(rng.randint(1, 63)), n)
    floats(rng.randint(1023 - 95, 1023 + 60) << 52 | rng.getrandbits(52), n)
    quotients(rng.getrandbits(rng.randint(1, 63)) * rng.choice((1, -1)),
              (rng.getrandbits(rng.randint(1, 63)) + 1) % (1 << 63) * rng.choice((1, -1)), n)

body = "\n".join(out) + "\n"
dst = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "vectors", "runtime-vectors-places.txt")
with open(dst, "wb") as fh:
    fh.write(body.encode("ascii"))
print("vectors:", len(out), "sha256:", hashlib.sha256(body.encode("ascii")).hexdigest())

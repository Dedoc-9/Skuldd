# SPDX-License-Identifier: AGPL-3.0-only
"""Two 32-bit floating-point numbers x and y: which 32-bit number is nearest to the length sqrt(x*x + y*y)?

    python3 try_hypot.py                         one pair, about 20,000 built to be hard, 200,000 random ones
    python3 try_hypot.py 0.1 0.2                 two numbers of your own, as decimals (inf and nan too)
    python3 try_hypot.py 0x4B000072 0x45350544   or as their 32 bits: 0x and 8 hex digits
    python3 try_hypot.py --self-test             wrong functions and wrong judges, which must be noticed

Three are asked: the plain formula, this computer's C library, and hypot32c, the function of a theorem. Whole numbers,
which are never rounded, decide.

The theorem, HYPOT32C_CR in kernel/coq/hypot32c/HYPOT32C_Statement.v, says that hypot32c gives the nearest 32-bit
number for every two finite ones (2**128 or more, if the length is too large), and what it gives for infinities and
NaN. It is about a function in Coq: this file repeats that function's steps and is not itself proved. The C standard
does not ask hypotf for the nearest number: where a C library gives another one, that is no fault. Exactly on the
middle of two 32-bit numbers, "nearest" means the one whose last bit is 0: IEEE 754's rule for ties.

Python 3.8 or later and nothing else; no network, no file written. The last line is the verdict: HELD (exit code 0),
or NOT HELD or NOT RUN (exit code 1). To check the verdict, read parts 1, 2, 5 and 7."""
import decimal
import math
import random
import re
import struct
import sys

# ---- 1. The function of the theorem -------------------------------------------------------------------------------
# Python's floats are 64-bit numbers. These are the operations of the Coq text on them, in its order, with its names:
# G_narrow of kernel/coq/ieee64/IEEE64_Statement.v, G_hypot32c_fin and G_hypot32c of HYPOT32C_Statement.v.
KK, MM, TT, HH = 536870913.0, 3.0 * 2.0 ** -98, 2.0 ** -126, 2.0 ** -150


def narrow(v):
    """The 32-bit number nearest to v, for abs(v) below 2**994. An answer of 2**128 or more stands for infinity."""
    if abs(v) <= HH:
        return v * 0.0
    if abs(v) < TT:
        return (v + MM) - MM
    return KK * v - (KK * v - v)          # KK is 2**29 + 1: what is left is v rounded to its first 24 bits


def hypot32c_fin(x, y):
    """For finite x and y."""
    xx = x * x                            # exact: 24 bits times 24 bits fit into the 53 that a 64-bit number holds
    yy = y * y                            # exact
    hi = xx + yy                          # rounded
    rr = math.sqrt(hi)                    # rounded
    k = narrow(rr)                        # the plain formula's answer
    k2 = rr + (rr - k)                    # as far from rr as k is, on the other side
    n2 = narrow(k2)                       # k2 itself only if rr is a 32-bit number or the middle between two
    bb = hi - xx
    lo = (xx - (hi - bb)) + (yy - bb)     # what rounding took from the sum: hi + lo is xx + yy exactly
    w = (hi - rr * rr) + lo               # where n2 is k2, its sign says on which side of rr the exact length lies
    up = k2 if k < k2 else k              # the larger of the two
    dn = k if k < k2 else k2              # the smaller
    cor = up if 0.0 < w else dn if w < 0.0 else k
    return cor if n2 <= k2 <= n2 else k


def hypot32c(x, y):
    """For every two 32-bit numbers, infinities and NaN included. No comparison with a NaN holds."""
    fx, fy = x * 0.0, y * 0.0             # 0 for a finite number, NaN for an infinity and for a NaN
    ax, ay, nn = abs(x), abs(y), x + y
    if fx <= 0.0:
        if fy <= 0.0:
            return hypot32c_fin(x, y)
        return ay if ay <= ay else nn     # y is an infinity, or a NaN
    if ax <= ax:
        return ax                         # x is an infinity
    if ay <= ay:
        return nn if fy <= 0.0 else ay    # x is a NaN; y is finite, or an infinity
    return nn


# ---- 2. The judge -------------------------------------------------------------------------------------------------
def stored(v):
    """The 64-bit number v stored in 32 bits: the nearest 32-bit number, or an infinity if v is too large."""
    try:
        return struct.unpack("<f", struct.pack("<f", v))[0]
    except OverflowError:
        return math.copysign(math.inf, v)


def judge(x, y):
    """The right answer. For finite x and y: by whole numbers, as every 32-bit number is so many steps of 2**-149."""
    if math.isinf(x) or math.isinf(y):
        return math.inf
    if math.isnan(x) or math.isnan(y):
        return math.nan
    square = int(math.ldexp(x, 149)) ** 2 + int(math.ldexp(y, 149)) ** 2    # of the exact length, and exact itself
    length = math.isqrt(square)                     # the length without its fraction
    s = max(0, length.bit_length() - 24)            # a 32-bit number holds 24 bits, so the length lies between the
    m = length >> s                                 # neighbours m * 2**s and (m + 1) * 2**s
    side = 4 * square - ((2 * m + 1) << s) ** 2     # above 0: beyond the middle of the two; 0: exactly on it
    if side > 0 or (side == 0 and m % 2 == 1):      # on the middle, the one whose last bit is 0
        m = m + 1
    return stored(math.ldexp(m, s - 149))


def right(answer, best):
    if best != best:
        return answer != answer
    if best == math.inf:
        return answer >= 2.0 ** 128
    return answer == best and math.copysign(1.0, answer) > 0.0      # a zero must be +0


# ---- 3. The other two that are asked ------------------------------------------------------------------------------
def plain(x, y):
    return stored(math.sqrt(x * x + y * y))


def c_library():
    """hypotf of this computer's C library, or the reason why it cannot be asked."""
    for name in {"win32": ["ucrtbase"], "linux": ["libm.so.6", None]}.get(sys.platform, [None]):
        try:                              # None: the library on which this Python itself runs
            import ctypes
            f = getattr(ctypes.CDLL(name), "_hypotf" if name == "ucrtbase" else "hypotf")
            f.argtypes, f.restype = [ctypes.c_float, ctypes.c_float], ctypes.c_float
            if f(3.0, 4.0) == 5.0:
                return f
            reason = "its answer to 3 and 4 is not 5"
        except (ImportError, OSError, AttributeError) as e:
            reason = str(e)
    return reason


# ---- 4. The pairs -------------------------------------------------------------------------------------------------
def number(pattern):
    """The 32-bit number whose 32 bits, read as a whole number, are the pattern."""
    return struct.unpack("<f", struct.pack("<I", pattern))[0]


def near_middle(step=7, width=1 << 18):
    """x is a whole number of 24 bits, so its upper neighbour is x + 1. y*y is within 1/64 of x + 1/4, so x*x + y*y
    is within 1/64 of (x + 1/2)**2: the length lies next to the middle, x + 1/2, or exactly on it. How near: less
    than 1/64 / 2**24 away, so its distances to x and to x + 1 differ by less than 2 billionths."""
    for n in range(11863364, 1 << 24, step):                  # from the first n at which the plain formula misses
        x, rest = divmod(n * n, 1 << 24)                      # y = n / 4096, and y*y = x + rest / 2**24
        if abs(rest - (1 << 22)) < width:
            yield float(x), n / 4096.0


def random_pairs():
    draw = random.Random(1).randint
    for _ in range(200000):                                   # the patterns of 1 and 8388608, and all between them
        yield number(draw(0x3F800000, 0x4B000000)), number(draw(0x3F800000, 0x4B000000))


# ---- 5. What the visitor sees -------------------------------------------------------------------------------------
def line(name, text):
    print("   %-24s%s" % (name, text))


def write(v):
    return "nan" if v != v else "%.17g (0x%s)" % (v, struct.pack(">f", v).hex().upper())


def show(x, y, asked):
    """One pair. Was hypot32c, asked last, right?"""
    best = judge(x, y)
    if math.isfinite(x) and math.isfinite(y):
        decimal.getcontext().prec = 400
        a, b = decimal.Decimal(x), decimal.Decimal(y)
        line("the length, 25 digits", "{:.25g}".format((a * a + b * b).sqrt()))
    name, words = ("nearest in 32 bits", "nearest") if math.isfinite(best) else ("the right answer", "right")
    line(name, write(best))
    for name, f in asked.items():
        ok = right(f(x, y), best)
        line(name, "%s, %s%s" % (write(stored(f(x, y))), "" if ok else "not ", words))
    return ok


def count(title, pairs, asked):
    """Many pairs. How many are they, and how many did hypot32c, asked last, miss?"""
    pairs = [(x, y, judge(x, y)) for x, y in pairs]
    print("\n" + title.format(len(pairs)))
    for name, f in asked.items():
        missed = [(x, y) for x, y, best in pairs if not right(f(x, y), best)]
        words = "missed the nearest on {:,}, the last on {:.17g} and {:.17g}"
        line(name, words.format(len(missed), *missed[-1]) if missed else "the nearest on every one")
    return len(pairs), len(missed)


def end(held, claim):
    if not held:
        print("That should not happen. Was this file changed? Does this Python compute in 64 bits, to nearest?")
    print(("HELD: " if held else "NOT HELD: ") + claim)
    return 0 if held else 1


# ---- 6. The self-test ---------------------------------------------------------------------------------------------
# A plant is the text of this file above this line with one piece changed, run as a program of its own. There the
# function and the judge must disagree on some pair; in the text as it stands, on none.
PLANTS = (
    ("a function without the correction", "return cor if n2 <= k2 <= n2 else k", "return k"),
    ("a function that corrects the wrong way", "(hi - rr * rr) + lo", "(rr * rr - hi) - lo"),
    ("a function that forgets what the sum lost", "(hi - rr * rr) + lo", "hi - rr * rr"),
    ("a function that says -0 for a zero", "return v * 0.0", "return v * -0.0"),
    ("a function that says NaN beside an infinity", "return nn if fy <= 0.0 else ay", "return nn"),
    ("a function that says 0 where NaN is due", "abs(x), abs(y), x + y", "abs(x), abs(y), 0.0"),
    ("a function that never says infinity", "return KK * v - (KK * v - v)",
     "return min(KK * v - (KK * v - v), 2.0 ** 128 - 2.0 ** 104)"),              # the largest 32-bit number
    ("a judge that rounds every tie up", "(side == 0 and m % 2 == 1)", "side == 0"),
    ("a judge that rounds every tie down", "(side == 0 and m % 2 == 1)", "False"),
    ("a judge that works in 64-bit numbers", "square = int(math", "return plain(x, y); square = int(math"),
)


def self_test():
    with open(__file__, encoding="utf-8-sig") as f:
        text = f.read().split("\n# ---- 6.")[0]
    pairs = list(near_middle(101, 1 << 20))                                  # next to the middle, or near it
    pairs += [(3.0 * q, 4.0 * q) for q in range(3355445, 5592405, 2222)]     # on it: 5 * q is odd and has 25 bits
    pairs += [(12091519.0, 31300080.0)]                                      # on it; times 2**103 it is infinity
    pairs += [(y * size, -x * size) for x, y in pairs for size in (2.0 ** -137, 2.0 ** 103)]
    pairs += [(number(p), number(p ^ 0x2AAAAA)) for p in range(1, 0x7F800000, 1000003)]      # of every size
    pairs += [(number(p), number(p ^ 0x2AAAAA)) for p in range(1, 1 << 24, 10007)]           # and the smallest
    ends = [number(p) for p in (0, 1, 2, 3, 0x7FFFFF, 0x800000, 0x3F800000, 0x7F7FFFFF, 0x7F800000)]
    ends += [-v for v in ends] + [math.nan]
    pairs += [(x, y) for x in ends for y in ends]
    rows = []

    def row(ok, what):
        rows.append(ok)
        print(("ok     " if ok else "FAIL   ") + what)

    def disagree(piece="", change=""):
        plant = {}
        exec(text.replace(piece, change), plant)
        return sum(not plant["right"](plant["hypot32c"](x, y), plant["judge"](x, y)) for x, y in pairs)

    row(disagree() == 0, "this file: the function and the judge agree on {:,} pairs".format(len(pairs)))
    row(all(2 * math.sqrt(x * x + y * y) == 2 * x + 1 for x, y in near_middle()),
        "this file: in 64 bits the length of every pair built to be hard is exactly the middle")
    for what, piece, change in PLANTS:
        seen = disagree(piece, change)
        row(text.count(piece) == 1 and seen > 0, "{}: noticed on {:,} pairs".format(what, seen))
    return end(all(rows), "the self-test, %d of %d rows" % (sum(rows), len(rows)))


# ---- 7. The program -----------------------------------------------------------------------------------------------
def read(word):
    """0x and 8 hex digits are the 32 bits of a number. Anything else is a decimal, which is stored in 32 bits."""
    if re.fullmatch("0[xX][0-9a-fA-F]{8}", word):
        return number(int(word, 16)), "the 32 bits " + word
    return stored(float(word.encode("ascii"))), word


def main(words):
    if words == ["--self-test"]:
        return self_test()
    try:
        own = [read(word) for word in words]
    except ValueError:
        own = [None]
    if len(own) not in (0, 2):
        print((__doc__ or "") + "\n\nNOT RUN: give two numbers, or --self-test, or nothing")
        return 1

    print("Which 32-bit floating-point number is nearest to the length sqrt(x*x + y*y)? Whole numbers decide.")
    print("The plain formula is computed in 64 bits and stored in 32. hypot32c: the steps of the theorem's function.")
    print("In brackets: the 32 bits of a number, as 8 hex digits.")
    asked = {"the plain formula": plain, "this computer's hypotf": c_library(), "hypot32c": hypot32c}
    if isinstance(asked["this computer's hypotf"], str):
        print("This computer's C library cannot be asked: " + asked.pop("this computer's hypotf"))
    if own:
        print()
        for name, (v, source) in zip("xy", own):
            print("%s = %s, from %s" % (name, write(v), source))
        return end(show(own[0][0], own[1][0], asked), "the steps of hypot32c gave the right answer")

    hard = near_middle()
    x, y = next(hard)
    print("\n1. One pair: x = %s, y = %s" % (write(x), write(y)))
    ok = show(x, y, asked)
    print("   At this size the 32-bit numbers are the whole numbers. The length is a hair above the middle of two.")
    n2, missed2 = count("2. {:,} more pairs like it, the length next to the middle or exactly on it", hard, asked)
    print("   In 64 bits each length becomes the middle itself, and the plain formula takes the even neighbour,")
    print("   right or not. hypot32c works out what was rounded away, and so on which side the exact length lies.")
    print("   A miss is tiny: the wrong neighbour is farther away by less than 2 billionths of their gap.")
    n3, missed3 = count("3. {:,} random pairs, x and y from 1 to 8,388,608", random_pairs(), asked)
    print("   Random pairs hardly ever come so near to the middle: such a test alone would pass the plain formula.")
    print("\nThe theorem covers every pair, about 1.8 x 10^19 finite ones. It is about the function in Coq; this")
    print("file repeats its steps and is not proved. The C standard does not ask hypotf for the nearest number.")
    n, missed = 1 + n2 + n3, (not ok) + missed2 + missed3
    claim = "the steps of hypot32c gave the nearest number on {:,} of {:,} pairs"
    return end(not missed, claim.format(n - missed, n))


if __name__ == "__main__":
    if sys.version_info < (3, 8):
        sys.exit("NOT RUN: this needs Python 3.8 or later")
    sys.exit(main(sys.argv[1:]))

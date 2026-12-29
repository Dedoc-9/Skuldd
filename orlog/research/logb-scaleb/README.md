# The binary exponent and scaling by a power of two (SPEC §16, proposed)

Written 2026-11-30 by the assistant. This is a proposal: it governs nothing until the owner merges it.

`the binary exponent of X` is IEEE 754-2019's logB with an integer result, and `X scaled by 2 to the power N` is its
scaleB. SPEC §16 and RUNTIME-SPEC §2a give their meaning. [`PRIOR-ART.md`](PRIOR-ART.md) sets them against IEEE 754,
C99, Fortran, Java, CUDA, GLSL, HLSL, Common Lisp and Python. No novelty is claimed.

## Why a law needs them

Ørlǫg has no bit reinterpretation, so a law cannot read a Float's exponent. Before this pair:

- a law that needed the exponent searched a table of powers of two with a tree of comparisons;
- a law that scaled by 2^k indexed a table it had built.

An external binary32 prototype's log2_32 was 619 clauses: a comparison tree with 278 leaves, and two 279-item
tables. Written with the phrases it is 57 clauses, and it prints the same bits. That figure was measured outside this
repository; see below.

## The choices

- **Scaling never refuses.** It is Float to Float, and Float operations in Ørlǫg follow IEEE: overflow gives ±∞, and
  a result below 2^−1022 is rounded into the subnormals.
- **The binary exponent refuses.** It is a Float-to-Int crossing:
  - a NaN or an infinity refuses `NOT-FINITE`, as `integer part of` does;
  - a zero refuses `NO-EXPONENT`, a new runtime code, because Ørlǫg has no out-of-range Int to return.
- **There is no significand phrase.** `X scaled by 2 to the power -e` is exact.
- **The four executions are apart where they can be:**
  - the reference on exact rationals, with an explicit rounding and no `frexp` or `ldexp`;
  - the Python backend through CPython's `math.frexp` (exact) for the exponent, and CPython's int / int true division
    of the exact rational for the scaling (`rt_py.py` calls no `ldexp` for scaleB; CPython rounds the quotient on
    integers, and any later scaling of it is exact);
  - C from the bits, its scaling by the text of musl's `scalbn` (MIT licence; the notice is in `rt_c/orlog_rt.h`);
  - Rust from the bits, by integer rounding.

## Evidence in this repository

| claim | grade | where | what it does not show |
|---|---|---|---|
| Each runtime meets the new vectors at both optimization levels, and `runtime-vectors.txt` still passes 20015 / 20015 | MEASURED | `evidence/logb-scaleb-checks.txt` | The vectors come from the reference, so they hold the runtimes to the reference and nothing more |
| The self-test's new rows pass: a probe law runs byte-identically four ways and equals a derivation that never imports `numeric_ref` (`float.hex`; int / int division); TYPE and SYNTAX refusals; one operation for each phrase, each in its own law; NO-EXPONENT stops all four at one event; a scaleB plant in each backend is caught | MEASURED | `evidence/logb-scaleb-checks.txt` | Only 37 cases go through the derivation |
| COMPAT-0 HELD, the corpus seals unchanged, the probes unchanged, the court monotone | MEASURED | `evidence/logb-scaleb-checks.txt` | COMPAT-0 does not see the backends (`tests/compat/README.md`) |
| No `.orl` file and no COMPAT-0 text uses the four new reserved words | MEASURED | `evidence/logb-scaleb-reserved-words.txt` (`reserved_words.py`) | Names in texts outside this repository |

## Evidence outside this repository (a scratch gate, OBSERVED here only)

A scratch gate outside this repository ran with frozen predictions. It compared five computations of each function:
the four executions and an oracle (logB from `float.hex`, scaleB from CPython's correctly rounded division).

- 16,691 class representatives of binary64 for logB: every biased exponent, every subnormal bit position, and the
  specials.
- 6,660 edge pairs and 20,000 seeded pairs for scaleB.
- A probe law through the arbiter.
- The refusal, compile and counting laws.
- log2_32 and exp2_32 written with the phrases, bit for bit against an external binary32 prototype in C on its
  173-input corpus.

Every row passed on the implementation. In a first series of nine runs, each of seven plants made the rows it
targets fail, as predicted: the reference, the Python backend, C twice, Rust, the front end and the lowering. Two
rows (the refusal law and the prototype's own laws) had not been seen to fail, and some cells had no plant. A
second series of six runs, by a separate reviewer with its own frozen predictions on a copy of the gate, closed
those gaps: plants in the binary exponent of the Python backend and of Rust, in the reference's scaling and in the
C runtime's refusal code for a NaN, and a planted prototype law, each made the rows it targets fail. Every row of
the gate has now been seen to fail.

The gate's oracle computes scaleB by CPython's int / int division, which the Python backend's scaling now uses as
well, so for scaleB that oracle is apart from the reference, C and Rust but not from the Python backend. The
reviewer also ran an oracle of integer arithmetic on the bit patterns, which shares neither.

The gate's scripts depend on that prototype, which is kept outside this repository, so the gate's records stay
outside it too and are not evidence here.

## Not shown

- **The twin has not read §16.** No clean-room second reading of the text exists yet.
- **`tests/vectors_independent.py` has no derivation for `runtime-vectors-scale.txt`.**
- **Nothing here is a proof.** The C runtime's scaling relies on the host's IEEE multiply under
  `-ffp-contract=off`, which was measured on this host only.
- **No timing was taken.**
- **Every part comes from one model family:** the implementations, the gate and the oracle alike.

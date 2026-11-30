# Prior art: the binary exponent and scaling by a power of two

Written 2026-11-30 by the assistant for the proposal in SPEC §16 (v0.5, proposed). Every landing documents what it
lands against its nearest prior work. **No novelty is claimed.** The pair is IEEE 754's logB and scaleB, and every
language below has some form of it. What is particular to Ørlǫg is how the pair meets the checked-operation model
(refusal codes, not sentinels or flags) and how it is held across four executions.

How each claim is graded:

- **READ** means it was read in a search engine's summary of the cited page this session. The page itself was not
  opened.
- **DECLARED** means it comes from the writer's knowledge and was not checked this session.
- **MEASURED** means it was run on this branch, here.

Six searches were made, in standard mode.

## The sources, side by side

| source | exponent of x | significand | scaling | zero | inf / NaN | overflow of the scaling |
|---|---|---|---|---|---|---|
| IEEE 754-2019 §5.3.3 | logB(x): e with 1 ≤ \|x\|/2^e < 2 (DECLARED) | none | scaleB(x, N): x·2^N, one rounding (DECLARED) | logB(0) = −∞ with divideByZero, in the 1985 text's recommended functions (READ: NetBSD and Digital Unix manual pages); in an integer format, a value out of range and invalid (DECLARED; the 2019 text was not found) | logB(∞) = +∞ (READ, 1985) | ±∞, overflow flag (DECLARED) |
| C99 / POSIX | `logb` (floating), `ilogb` (int) | `frexp`: [0.5, 1) (DECLARED) | `scalbn`, `scalbln`, `ldexp` | `logb(±0)` = −∞ and FE_DIVBYZERO, a pole error (READ, cppreference); `ilogb(0)` = FP_ILOGB0 (DECLARED) | `ilogb` gives FP_ILOGBNAN or INT_MAX (DECLARED) | ±HUGE_VAL, range error (DECLARED) |
| Fortran | `EXPONENT(x)`: the model's e, with fraction in [0.5, 1), which is logB + 1 (DECLARED) | `FRACTION(x)` | `SCALE(x, i)`, `SET_EXPONENT(x, i)` | `SET_EXPONENT(0, i)` = 0 (READ: gfortran, Intel, Cray pages); `EXPONENT(0)` = 0 (DECLARED) | processor-dependent (DECLARED) | processor-dependent (DECLARED) |
| Java | `Math.getExponent`: unbiased; a subnormal gives MIN_EXPONENT − 1 (DECLARED: the search did not confirm it) | none | `Math.scalb(d, n)`: "rounded as if performed by a single correctly rounded floating-point multiply"; precision may be lost at a subnormal result (READ, Javadoc) | getExponent(0) = MIN_EXPONENT − 1 (DECLARED) | MAX_EXPONENT + 1 (DECLARED) | ±∞ (DECLARED) |
| CUDA | `ilogb`, `logb` | `frexp` | `scalbn`, `ldexp` | as C (DECLARED) | as C (DECLARED) | as C (DECLARED). NVIDIA's table lists all four in double precision at 0 ulp over the full range, a bound from "extensive but not exhaustive testing" (READ) |
| GLSL | — | `frexp`: [0.5, 1); zero gives a significand and an exponent of 0 (READ, Khronos reference page) | `ldexp`: "If this product is too large to be represented in the floating point type, the result is undefined" (READ) | zero: both 0 (READ) | `frexp` of an infinity or a NaN: undefined (READ) | undefined (READ). A Mesa thread says GLSL ES requires overflow handling and GLSL does not, and a driver flushed denormals (READ) |
| HLSL | — | `frexp` (DECLARED) | `ldexp` (DECLARED) | NOT_MEASURED (no source found) | NOT_MEASURED | NOT_MEASURED |
| Common Lisp | `decode-float`: significand, exponent, sign | significand in [1/b, 1) (DECLARED) | `scale-float`: float × radix^integer (READ, HyperSpec) | `integer-decode-float` of zero returns 0 first (READ) | not floats in the standard (DECLARED) | implementation-dependent (DECLARED). The product of the three results "is exactly equal to" the float (READ) |
| Python | — | `math.frexp`: [0.5, 1) | `math.ldexp`: raises OverflowError past the range; it calls the host C library's `ldexp`, so the rounding of a subnormal result is that library's (DECLARED) | `frexp(0.0)` = (0.0, 0) | frexp returns them as given (DECLARED) | OverflowError (DECLARED) |
| musl `scalbn` | | | multiplies by 2^1023 or by 2^−1022·2^53 first, then by 2^n, so a subnormal result is rounded once (DECLARED) | | | ±∞ |

## What lands, against the nearest prior work

- **The exponent's convention is IEEE logB's,** the [1, 2) normalisation that C's `ilogb` and Java's `getExponent`
  also use. It is not the [0.5, 1) of `frexp`, Fortran's `EXPONENT` or Lisp's `decode-float`, which run one higher.
  A subnormal gets its true exponent, down to −1074. Java's getExponent gives −1023 there (DECLARED).
- **Zero, infinity and NaN refuse instead of returning a sentinel or raising a flag.** A NaN or an infinity refuses
  NOT-FINITE, the code every Float-to-Int crossing in Ørlǫg already uses. A zero refuses NO-EXPONENT. The nearest
  prior work is IEEE's integer-format logB, which signals invalid for these inputs (DECLARED). Ørlǫg has no flags
  and no out-of-range Int, so the signal becomes a refusal.
- **Scaling is IEEE scaleB and Java's scalb:** one rounding, to nearest even, ±∞ past the range, a correctly rounded
  subnormal below it, and no refusal, because Float operations in Ørlǫg never refuse. GLSL leaves overflow undefined;
  Ørlǫg defines it. The exponent N is any i64, where C takes an int or a long.
- **No significand phrase.** frexp's fraction is `X scaled by 2 to the power -e`, exact. Fortran and Lisp keep a
  separate operation for it.
- **The four executions are held to one another on the bits, and to an oracle outside them.** The reference
  computes on exact rationals with an explicit rounding. The Python backend reads the exponent with CPython's
  `frexp`, which is exact, and scales by CPython's int / int true division of the exact rational: `rt_py.py` calls
  no `ldexp` for scaleB; CPython rounds the quotient on integers, and any later scaling of it is exact (DECLARED:
  CPython's source was not read here).
  The C runtime uses musl's multiplication method, and the Rust runtime does integer rounding. The self-test adds a
  derivation that never imports the reference: logB read from `float.hex`, and scaleB as CPython's int / int
  division. The self-test's scaling row: 15 binary exponents and 22 scalings, the four executions byte-identical
  and every line equal to that derivation (MEASURED, `evidence/logb-scaleb-checks.txt`). For scaleB
  that division is the one the Python backend uses, so the derivation is apart from the reference, C and Rust, and
  not from the Python backend. CUDA's 0-ulp figures are tested bounds, not proofs (READ). These checks are tests too,
  not proofs.

## What was not read

- The text of IEEE 754-2019 itself.
- C11 Annex F.
- The Fortran 2018 standard's EXPONENT(0).
- Java's getExponent page.
- Microsoft's HLSL reference.

## Sources

- [NetBSD logb(3)](https://man.netbsd.org/logb.3), [Digital Unix math reference](https://www.cs.auckland.ac.nz/references/unix/digital/APUBXCTK/DOCU_056.HTM), [cppreference: logb (C)](https://www.fi.muni.cz/~xvaclav/cppreference/en/c/numeric/math/logb.html), [cppreference: std::logb](https://www.fi.muni.cz/~xvaclav/cppreference/en/cpp/numeric/math/logb.html)
- [gfortran SET_EXPONENT](https://gcc.gnu.org/onlinedocs/gfortran/SET_005fEXPONENT.html), [Intel Fortran floating-point inquiry intrinsics](https://www.intel.com/content/www/us/en/docs/fortran-compiler/developer-guide-reference/2025-1/intrinsic-funcs-for-fp-inquiry-and-control.html), [Cray set_exponent](https://cpe.ext.hpe.com/docs/24.11/cce/man3/set_exponent.3i.html), [M_intrinsics set_exponent](https://urbanjost.github.io/M_intrinsics/set_exponent.3fortran.html)
- [Java SE 7 Math](https://docs.oracle.com/javase//7/docs/api/java/lang/Math.html), [Java SE 8 StrictMath](https://docs.oracle.com/javase/8/docs/api/java/lang/StrictMath.html), [OpenJDK IeeeRecommendedTests](https://cr.openjdk.org/~darcy/8078334.0/test/java/lang/Math/IeeeRecommendedTests.java.html)
- [CUDA Math API, double precision](https://docs.nvidia.com/cuda/cuda-math-api/cuda_math_api/group__CUDA__MATH__DOUBLE.html), [NVIDIA math accuracy table (Chinese)](https://developer.nvidia.com/zh-cn/blog/cuda-math-method-cn), [CUDA vs OpenCL builtin precision](https://intel.github.io/llvm/cuda/cuda-vs-opencl-math-builtin-precisions.html)
- [Khronos frexp](https://registry.khronos.org/OpenGL-Refpages/gl4/html/frexp.xhtml), [Khronos ldexp (Arch man page)](https://man.archlinux.org/man/ldexp.3G.en), [Mesa-dev ldexp/frexp thread](https://lists.freedesktop.org/archives/mesa-dev/2017-September/170965.html)
- [CLHS decode-float, scale-float](https://www.lispworks.com/documentation/HyperSpec/Body/f_dec_fl.htm), [lisp-docs reference](https://lisp-docs.github.io/cl-language-reference/chap-12/bc-c-dictionary/decode-float_scale-float_float-radix_float-sign_float-digits_float-precision_integer-decode-float_function)

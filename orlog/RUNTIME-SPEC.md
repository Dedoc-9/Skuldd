# ØRLǪG OL-0 runtime contract (C99 and Rust)

Status: DECLARED, 2026-10-25. This is the contract every backend runtime implements. The numeric meaning of
every function is defined by `src/orlog/numeric_ref.py` (exact rationals, one rounding at the end); a runtime
implements the same rule with integer and IEEE operations and is held to it by `vectors/runtime-vectors.txt`
(20,015 lines, sha256 `841240b72cb580414483d217928b2794e033eb3745fd99b13946de1ef107f204`). Where this text and
`numeric_ref.py` disagree, `numeric_ref.py` is the definition and the disagreement is a finding to report.
The four functions of §2b are defined in the same way by `fmt_places` in `src/orlog/interp.py`, with vectors of their
own.

The runtime never decides anything about operation counting, evaluation order or which events happen: the
generated code does. The runtime supplies checked arithmetic, exact printing, the event hash chain, the
output file, the receipt and refusals.

## 1. Hard constraints

- **C:** one header `orlog_rt.h`, every function `static`, ISO C99 only. It must compile warning-free with
  `clang -std=c99 -pedantic -Wall -Wextra -O2 -ffp-contract=off -fno-fast-math`. No compiler extensions:
  no `__int128`, no `__builtin_*`, no `#pragma` other than `STDC FP_CONTRACT OFF`. Only the standard library
  (`stdint.h stdio.h stdlib.h string.h math.h float.h limits.h`). Include `<float.h>` first, then
  `#if FLT_EVAL_METHOD != 0` → `#error` (before `<float.h>` the macro is undefined and the test passes vacuously),
  and `#pragma STDC FP_CONTRACT OFF`. A 32-bit x86 build without SSE2 is an `#error` too: with SSE1 alone clang gives
  `FLT_EVAL_METHOD` 0 while double operations run on the x87 stack. 128-bit products and quotients are
  built from `uint64_t` halves. Signed overflow must never occur (it is undefined in C): test before you add.
  `INT64_MIN % -1` and `INT64_MIN / -1` are undefined in C: never evaluate them. The floating-point check at entry
  (below) is the one exception to the headers and extensions named here.
- **Rust:** one file `orlog_rt.rs`, standard library only, no crates, no `unsafe` (one exception: the floating-point
  check at entry, below). It must compile warning-free
  with `rustc --edition 2021 -O`. It is pasted at the top of a generated program (`mod rt { ... }` is NOT used:
  the generated `main` follows in the same file), so it must not define `main`. `i128`/`u128` are allowed.
- **Both:** files opened in binary mode; output and receipt written with LF only; no locale, no clock, no
  environment variable read, no randomness. Exit status 0 for a completed or refused run. Otherwise, with a message
  on stderr: 2 when a file cannot be opened or written (both runtimes), and in Rust also for wrong usage or a seal
  argument that is not 64 hex digits; 3 in C for a misuse of the runtime by the generated code; 4 in both when the
  floating-point state at entry is refused (below); 6 in C and in the generated Python program when the host refuses it
  memory, with the one line `orlog: out of memory` on stderr. None of these is a refusal of the
  contract, and none writes a receipt that claims one. (Amended 2026-10-25 to what both runtimes do: prosecutor F29.
  Amended 2026-12-01 for status 4: DH-4. Added 2026-12-24: the generated Python program gives status 2 when a file
  cannot be opened or written, and for wrong usage; it does not look at the form of a seal argument. Amended 2026-12-28
  for status 6: until then C gave 3 for it, as for a misuse, and Python ended in a traceback with 1. The Python program
  has it from its first lines on. Before that CPython reads and compiles the program. Where it gets no memory for this
  and has enough left to say so, as is usual with a long program, it ends with 1 and the one line `MemoryError`, and the
  arbiter reads that as the host's stop too. Where less is left, as is usual with a short one, it writes out the error
  object or crashes; and a C program that gets too little to start crashes. Both are still reported as dissenting, and
  so is a program that the system kills instead of refusing it memory, as Linux mostly does when its memory or a
  container's limit runs out: that program says nothing. A Rust program that gets no memory is ended by
  Rust's library with the status of an abort. The line which that library writes is not one that Rust promises, and we
  do not read it, so there is no such status. Status 6 says that the host refused memory, not why: a program that by a
  fault of its own asks for more than any host has, one that lost a list's bound say, ends with it too.
  Whatever such a program had written by then is compared with nothing.)
- **The floating-point state at entry (DH-4, added 2026-12-01).** `orl_init` and `Rt::init` check, before anything
  else and before any file is opened, that the state is the one the arithmetic assumes: rounding to nearest, ties to
  even; no flush-to-zero; no denormals-are-zero; no multiply and add fused; every floating-point exception masked.
  The logic is Skuldd's `kernel/runtime/mk_fpenv.c`: the processor's register where it can be read (x86-64 MXCSR,
  AArch64 FPCR), then known-answer probes on operands the compiler cannot fold (C `volatile`, Rust
  `std::hint::black_box`), run with every exception masked and the register restored after; C also reads
  `fegetround`. Any problem ends the run with status 4 and one line on stderr: `orlog: FPENV-BROKEN`, then each
  failing bit in the order `ROUNDING FTZ DAZ CONTRACT TRAPS`, separated by spaces. No output, receipt or trace is
  written. For this check, and only for it: C includes `<fenv.h>`, and `<xmmintrin.h>` on x86-64
  (`_mm_getcsr`, `_mm_setcsr`), and reads and writes FPCR with `__asm__` on AArch64; Rust uses `unsafe` in one
  function, `orl_fpenv_reg` (`std::arch::asm!`). The test switches `ORL_FPENV_PROBES_ONLY` (C) and
  `--cfg orl_fpenv_probes_only` (Rust) leave only the probes. What it does not show: a state changed after the entry
  (caught only at the next entry); contraction outside the program's own unit; the register on a processor other
  than x86-64 and AArch64 (there only the probes run, and C's `fegetround`, and traps are not read). The Python
  backends read no register. A GPU computation is a separate control and is never evidence that this check ran.

## 2. Numeric functions

Names are given in C (`orl_` prefix); the Rust names drop the prefix and are methods of `Rt` when they can
refuse (they take `&mut self`), associated functions when they cannot. `c` is the clause id (`uint32_t` / `u32`)
passed to `refuse`. A refusal code is one of: `OVERFLOW DIVISION-BY-ZERO INEXACT-DIVISION NEGATIVE-SQRT
INEXACT-CONVERSION NOT-FINITE NO-EXPONENT INDEX-OUT-OF-RANGE EMPTY-LIST NEGATIVE-LENGTH LIST-TOO-LONG TEXT-TOO-LONG
OUTPUT-TOO-LONG` (and the generated code's own `CLAIM-REFUTED MUST-FAILED FUEL-EXHAUSTED RULE-CONFLICT
RULE-UNDEFINED`).

| C | Rust | vector op | meaning (`numeric_ref.py`) |
|---|---|---|---|
| `int64_t orl_i_add(a,b,c)` / `_sub` / `_mul` | `rt.i_add(a,b,c)` … | `i_add` … | checked; `OVERFLOW` |
| `orl_i_neg(a,c)`, `orl_i_abs(a,c)` | `rt.i_neg(a,c)`, `rt.i_abs(a,c)` | `i_neg`, `i_abs` | checked |
| `orl_i_div(a,b,c)` | `rt.i_div` | `i_div` | exact quotient: `DIVISION-BY-ZERO`, then `INEXACT-DIVISION`, then `OVERFLOW` |
| `orl_i_quot(a,b,c)`, `orl_i_rem(a,b,c)` | `rt.i_quot`, `rt.i_rem` | `i_quot`, `i_rem` | Euclidean: a = b·q + r, 0 ≤ r < |b| |
| `orl_i_isqrt(a,c)` | `rt.i_isqrt` | `i_isqrt` | floor square root; `NEGATIVE-SQRT` |
| `orl_i_max(a,b)`, `orl_i_min(a,b)` | `Rt::i_max`, `Rt::i_min` | `i_max`, `i_min` | `a > b ? a : b`, `a < b ? a : b` |
| `orl_x_from_i(n,c)` | `rt.x_from_i` | `x_from_i` | raw = n·2³², checked |
| `orl_x_add/_sub(a,b,c)`, `orl_x_neg/_abs(a,c)` | | `x_add` … | checked |
| `orl_x_mul(a,b,c)` | | `x_mul` | round-half-even(a·b / 2³²), checked |
| `orl_x_div(a,b,c)` | | `x_div` | `DIVISION-BY-ZERO`; round-half-even(a·2³² / b), checked |
| `orl_x_sqrt(a,c)` | | `x_sqrt` | isqrt(a·2³²); `NEGATIVE-SQRT` |
| `orl_x_trunc(a)`, `orl_x_round(a)` | `Rt::x_trunc`, `Rt::x_round` | | to Int: toward zero; half-even |
| `orl_x_max/_min(a,b)` | `Rt::x_max/_min` | | as Int |
| `double orl_x_to_f(a, rounded, c)` | `rt.x_to_f(a, rounded: bool, c)` | `x_to_f a b:r` | exact or `INEXACT-CONVERSION`; rounded = nearest-even |
| `int64_t orl_f_to_x(x, rounded, c)` | `rt.f_to_x` | `f_to_x` | `NOT-FINITE`; x·2³² exact or `INEXACT-CONVERSION` (rounded: half-even); `OVERFLOW` |
| `double orl_f_canon(x)` | `Rt::f_canon` | | any NaN → bits `0x7FF8000000000000` |
| `orl_f_add/_sub/_mul/_div(a,b)` | `Rt::f_add` … | `f_add` … | native IEEE op, then canon (division by ±0 is IEEE: ±inf or NaN) |
| `orl_f_neg(a)`, `orl_f_abs(a)`, `orl_f_sqrt(a)` | | `f_neg` … | native, then canon; sqrt of negative → NaN |
| `orl_f_max/_min(a,b)` | | `f_max`, `f_min` | `a > b ? a : b`, `a < b ? a : b` (NOT `fmax`) |
| `double orl_f_from_i(n, rounded, c)` | `rt.f_from_i` | `f_from_i` | exact or `INEXACT-CONVERSION`; rounded = nearest-even |
| `int64_t orl_f_trunc(x,c)`, `orl_f_round(x,c)` | `rt.f_trunc`, `rt.f_round` | | `NOT-FINITE`, `OVERFLOW`; toward zero / half-even |
| `int64_t orl_f_bits(x)`, `double orl_bits_f(i)` | `Rt::f_bits`, `Rt::bits_f` | | bit casts (memcpy / to_bits) |
| `int64_t orl_f_logb(x,c)` | `rt.f_logb(x,c)` | `f_logb` | logB: e with 2^e ≤ \|x\| < 2^(e+1), exact; `NOT-FINITE`, then `NO-EXPONENT` for ±0 (§2a) |
| `double orl_f_scaleb(x,n)` | `Rt::f_scaleb(x,n)` | `f_scaleb` | scaleB: x·2^n rounded once, nearest even; ±inf past the range, subnormal or ±0 below; canonical NaN; never refuses (§2a) |
| `orl_text orl_i_places(a,n,c)`, `orl_x_places(a,n,c)` | `rt.i_places(a,n,c)`, `rt.x_places` | `i_places`, `x_places` | an Int, a Fix (by its raw value) with n decimals, n in 1…9; nearest, a half away from zero; never refuses (§2b) |
| `orl_text orl_f_places(x,n,c)` | `rt.f_places(x,n,c)` | `f_places` | the same for the exact value of x; `NOT-FINITE` (§2b) |
| `orl_text orl_q_places(a,b,n,c)` | `rt.q_places(a,b,n,c)` | `q_places` | the same for the exact quotient a/b of two Ints, b ≠ 0; never refuses (§2b) |

Amendments of 2026-10-25, from the runtimes' authors (the vectors are unchanged):
- **Decide NaN on the bits.** With optimization, LLVM may fold a floating-point test such as `is_nan(x) ? CANON : x`
  or `a < 0 ? NaN : sqrt(a)` into the bare operation. This is legal for LLVM, because it treats the NaN bits an
  operation produces as unspecified. The result then carries the hardware's default NaN (`0xFFF8…` on x86-64).
  - Both runtimes therefore test NaN with integer operations on the bit pattern.
  - The C runtime tests through `memcpy`; the Rust runtime through `black_box`.
  - This is a hazard managed, not removed. A future optimizer could fold the bit test too. The arbiter's trace
    comparison would then catch the difference; nothing prevents it.
- **Every Float slot in every payload is canonical**: in `'A'`, `'E'`, `'P'` and inside `'L'`. Values inside a
  program are canonical already, so this only matters for runtime functions called directly.
- **Table gaps.**
  - `x_trunc`, `x_round`, `x_max`, `x_min`, `f_trunc` and `f_round` have vectors under those op names.
  - `f_lt` and `f_eq` are the native comparisons.
  - `i_quot` and `i_rem` refuse `DIVISION-BY-ZERO`; `i_quot` also refuses `OVERFLOW`.

Notes the vectors enforce:
- Conversions int→double and fix→double must NOT rely on the C cast's implementation-defined rounding:
  compute the exactness test and the rounded value with integer operations, then build the double exactly
  (for example `ldexp` of an integer of at most 53 bits, which is exact).
- `f_lt`, `f_eq` vectors are the native IEEE comparisons (`<`, `==`); NaN compares false.
- Vectors give doubles by their bits; arguments may be signalling NaNs or NaNs with payloads.

### 2a. logB and scaleB (added 2026-11-30; SPEC §16)

- **`orl_f_logb(x, c)` / `rt.f_logb(x, c)`.**
  - It refuses `NOT-FINITE` when the exponent field is all ones, then `NO-EXPONENT` for ±0.
  - Otherwise it returns the exponent: the biased exponent − 1023 for a normal, and for a subnormal the position of
    its highest set bit − 1074.
  - Its pure forms are `orl__f_logb(x, &e)` and `orl_f_logb(x) -> OrlR<i64>`.
- **`orl_f_scaleb(x, n)` / `Rt::f_scaleb(x, n)`.**
  - It is pure: it never refuses.
  - A NaN, decided on the bits, gives the canonical NaN. ±0 and ±inf return x. Any other x gives x·2^n rounded once,
    to nearest even.
  - n is an i64. A runtime may first clamp it to [−3000, 3000], which changes no result.
  - The C runtime multiplies by exact powers of two. Its two branches are the text of musl's `scalbn` (MIT licence; the
    notice stands above the function in `rt_c/orlog_rt.h`). When n < −1022, the first factor 2^−969 leaves the final
    factor below 2^−53, so a subnormal result is rounded once.
  - The Rust runtime rounds the integer significand itself.
  - The Python backend's runtime (`rt_py.py`) reads |x|·2^n as m·2^s from the bits, and CPython's int / int true
    division rounds that rational once; an `OverflowError` gives the infinity with x's sign.
  - `rt_py.py` calls no `ldexp` for scaleB; CPython rounds the quotient on integers, and any later scaling of it is
    exact. The C and Rust runtimes call no `ldexp` for scaleB either: a library's rounding of a subnormal result is
    not part of this contract.
- **Vectors.** `vectors/runtime-vectors-scale.txt` holds 14,390 lines (8,400 `f_logb` and 5,990 `f_scaleb`), with
  sha256 `d70aba7bb7f7e5486aa92e4184ed9f3462ff1303ae008f792b696a608691f27c`. `src/gen_vectors_scale.py` generates it
  from `numeric_ref.py`.
  - `f_logb` lines cover every biased exponent with both extreme significands and both signs, every subnormal bit
    position, the zeros, the infinities and NaN payloads.
  - `f_scaleb` lines cover edge values of x against edge values of n (the subnormal boundary, overflow, the clamps
    and the i64 extremes), plus 2,998 seeded pairs around the subnormal range and the overflow threshold.
  - The last 940 `f_scaleb` lines are designed: 443 pairs that a scaling rounding twice (by 2^−1022 first, without
    guard bits) would print differently, and 497 exact ties that rounding away from zero would print differently.
    The generator keeps a pair only when the reference's one rounding and the defect's rounding differ.
  - `vectors/runtime-vectors.txt` and its digest are unchanged.
  - These vectors are generated by the reference, so they hold the runtimes to it, and nothing more.
    `tests/vectors_independent.py` does not yet derive them independently.

### 2b. A number with n decimals (added 2026-12-29; SPEC §18.5)

- **What the four return.** The text of a number q with exactly n digits behind the point, n from 1 to 9: the nearest
  such decimal to the exact value of q, a half away from zero. At least one digit stands before the point. `-` stands in
  front if q < 0 and a digit of the result is not 0, so no zero has a sign. In Rust the result is a `Vec<u8>`; in C an
  `orl_text` that the temp stack owns (§4a).
- **q** is a for `i_places`, a / 2³² for `x_places`, the exact value of the binary64 x for `f_places`, a / b for
  `q_places`.
- **What is refused.** `f_places` refuses `NOT-FINITE` for an infinity or a NaN, decided on the bits. The generated code
  refuses `DIVISION-BY-ZERO` before it calls `q_places`, so b = 0 never reaches it.
- **How.** Everything is done in integers: the remainder times 10^n, divided, and the half decided on what is left. A
  binary64 is m / 2^s, and m · 10^n is less than 2^83, so for s > 84 nothing is left to round. The C runtime builds the
  128-bit product and quotient itself (C99 has no such type). A library's `printf` is not used: how it treats a half is
  not part of this contract.
- **Vectors.** `vectors/runtime-vectors-places.txt` holds 10,211 lines (489 `i_places`, 1,664 `x_places`, 5,582
  `f_places` and 2,476 `q_places`), with sha256 `72cf907d860264f37a003d2969ff2a836b5d9df3e9e6f08afe00b631b18fb64c`.
  `src/gen_vectors_places.py` generates it from `fmt_places` in `src/orlog/interp.py`.
  - `fmt_places` stands there and not in `numeric_ref.py`, since the clean-room twin reads `numeric_ref.py` and wrote
    this rounding itself.
  - `tests/vectors_independent.py` derives every line a second way (`tests/numeric_oracle.py`: digit by digit, from
    integers), and holds hand-worked cases against both.

## 3. Printing (exact decimals; `fmt_i`, `fmt_x`, `fmt_f` vectors)

- Int: decimal, `-` for negatives (handle INT64_MIN).
- Fix: sign, the integer part of |raw|/2³², then `.` and every fraction digit until the remainder is zero
  (at most 32), or `.0` when the fraction is zero. Computed exactly: `frac*10` fits in 64 bits.
- Float: `NaN`, `Infinity`, `-Infinity`; otherwise sign (from the sign bit, so `-0.0`), then the EXACT decimal
  value of the binary64 with the same rule as Fix (`.0` when integral; every digit, trailing zeros removed).
  The smallest subnormal prints 1074 fraction digits. Use a small bignum (base 10⁹ limbs in `uint32_t`):
  for value m·2^e with e ≥ 0 multiply by 2 e times; for e < 0 compute m·5^(−e) and place the point (−e)
  digits from the right. Both runtimes must reproduce every `fmt_f` vector byte for byte.
- Bool: `true` / `false`. List: `[` elements printed by their type, separated by `, `, `]`.

## 4. Text builder, output, Say

One builder per runtime. `orl_s_reset()`, `orl_s_lit(p, n)` (raw UTF-8 bytes), `orl_s_i(v)`, `orl_s_x(raw)`,
`orl_s_f(x)`, `orl_s_b(v)`, `orl_s_t(orl_text)`, `orl_s_list(tag, const int64_t *slots, uint64_t n)` (tag `I X F B`;
floats stored as their bits). Each append refuses `TEXT-TOO-LONG` (clause = the clause given to the last
`orl_s_reset(c)`, so `orl_s_reset` takes `c`) if the builder would exceed 2²⁴ bytes. `orl_text orl_s_take(void)`
returns a heap copy owned by the temp stack (§4a). Rust: `rt.s_reset(c)`, `rt.s_lit(&[u8])`, `rt.s_i(i64)`,
`rt.s_x(i64)`, `rt.s_f(f64)`, `rt.s_b(bool)`, `rt.s_t(&[u8])`, `rt.s_list(tag: u8, &[i64])`, `rt.s_take() -> Vec<u8>`.

`orl_say(c)`: the line is the builder's bytes plus one LF (0x0A). Refuse `OUTPUT-TOO-LONG` if total output would
exceed 2³⁰ bytes. Write the line to the output file, add it to the running SHA-256 of all output, then emit event
`'S'` with the line as payload.

C type: `typedef struct { const uint8_t *p; uint32_t n; } orl_text;` with `orl_text orl_t_lit(const char *p,
uint32_t n)` (wraps, no copy) and `int orl_t_eq(orl_text a, orl_text b)` (byte equality).

## 4a. Ownership (C; red team E21 and rt_c finding 8, added 2026-10-25)

Before E21's repair, a text made by `followed by` and every list made or copied stayed on the heap until the run
ended. Now every heap text and list the C runtime makes has exactly one owner, a variable's slot or the temp stack:
- **The temp stack.** `size_t orl_tmp_mark(void)` and `void orl_tmp_release(size_t mark)`. `orl_s_take`, `orl_l_new`
  and `orl_l_from` (and so `orl_l_copy`) push what they make onto it, and so do the four `orl_*_places` of §2b and
  `orl_t_keep` of §4c. The generated code takes a mark before each clause statement, each While iteration and each turn of a loop that holds one
  statement (SPEC §18.1, §18.2, §19), and releases back to it after.
- **A text variable** owns one buffer, its slot: `typedef struct { uint8_t *p; uint32_t cap; } orl_tslot;` and
  `void orl_t_store(orl_text *var, orl_tslot *slot, orl_text v)`. A store copies the value into the slot, reusing the
  buffer while the value fits, and frees the old buffer only after the copy, so storing a variable's own text is safe.
- **A list variable** owns its buffer: `void orl_l_store(orl_list *var, orl_list t)` copies the items in. A list read
  from a variable is always a copy, so the source is never the destination's buffer.
- **Slots are static**, one per variable id. That is sound because the language refuses recursion, so each variable
  has at most one live instance, and lists hold only numbers and truth values.
- **A rule's text value has no slot** (SPEC §18.8; 2026-12-29). It is lent: the variable is the caller's text itself,
  which lives until the statement that uses the rule has ended. One live instance is not enough here, since a rule may
  give its value back and one statement may use the rule twice. With a slot the first result would be a view of a
  buffer that the second use writes over or frees, as with C's `inet_ntoa`, whose result lies in one static buffer. The
  C generator did that while SPEC §18 was being made, and `Say (the echo of "abc") followed by the echo of "defg".`
  printed freed memory, in C alone. `tests/backends_many.py --plant` holds it.
- **The bound.** Live heap text is at most (text variables + the text temporaries along one chain of active statements
  + the builder) × 2²⁴ bytes, and live list memory at most (list variables + the list temporaries along that chain) ×
  2²⁴ × 8 bytes, however long the run. DECLARED in general; measured on two programs (`evidence/e21-*.txt`).
- **Rule.** Never let a store free before it copies, and never add a maker of heap texts or lists that does not push
  onto the temp stack, and never store into a slot in the middle of an expression. None of this is visible in an output
  or a receipt.
- **Known fault (named 2026-12-28, not repaired).** A rule's body takes no mark of its own. So what a rule makes stays
  on the C program's temp stack until the statement that uses the rule ends, once for every use, where the Rust and the
  Python program let go of all but the rule's own value when the rule returns. The bound above counts a temporary once,
  so it does not hold for a statement that uses a text-making rule many times. No output and no receipt changes; the run
  may need more memory than the host has.

Rust and Python own their values by scope (`Vec<u8>`, `Vec<i64>`, Python objects), and the scope of what a statement
makes is the statement. The Rust program has a block between the mark and the release that declares the statement's
temporaries, and the Python program lets go of its texts and lists at the release.

## 4b. How deep a generated Python program is (red team E10; 2026-12-29)

CPython refuses a program with 100 levels of indentation and takes one with 99. The bounds of SPEC §12 were chosen for
that, and what the generator writes has to fit under them. It is counted so: 1 for the function; at most 2 for each of
the 24 parts of a label (`Otherwise, if` takes 2, every other statement and a loop 1); at most 2 for each of the 24
nestings of an expression (`or`, and `and` in it); 1 for a value by cases (SPEC §18.4); 1 for the sum of a list (§18.3).
That is 99. So an instruction that an expression can end in adds no level: a check with a refusal is one line. The
self-test has a law that reaches 99, and two plants that add one level each. A new form that adds a level needs one
taken away somewhere else, or a bound of its own.

## 4c. A text by its characters (added 2026-12-29; SPEC §19.2)

Every text in a run is UTF-8: a literal is, `followed by` joins whole texts, and these functions give whole characters.
So a character ends where the next byte does not continue one (10xxxxxx), or where the text ends, and nothing is
decoded.

| C | Rust | meaning |
|---|---|---|
| `int64_t orl_t_count(orl_text t)` | `Rt::t_count(&t)` | how many characters: the bytes that continue none |
| `orl_text orl_t_char(orl_text t, int64_t k, c)` | `rt.t_char(&t, k, c)` | the k-th character, from 1; `INDEX-OUT-OF-RANGE` |
| `orl_text orl_t_next(orl_text t, int64_t *k)` | `Rt::t_next(&t, &mut k)` | the character that begins at byte k, counted from 1; k is then the byte where it ends |
| `orl_text orl_t_keep(orl_text t)` | `t.clone()` | the text as it is now, for a loop whose body may set the variable |

- **In C** `orl_t_char` and `orl_t_next` give a view of the text's own bytes, as a variable read gives one, and
  `orl_t_keep` a copy that the temp stack owns (§4a). The generated loop keeps a copy first and then goes through it, so
  no view outlives what it shows. In Rust each result is a `Vec<u8>`.
- **The cost.** `orl_t_count` and `orl_t_char` go through the text from its first byte; the loop goes through it once.
  Both count one operation all the same (SPEC §19.3).
- **Rows** (SPEC §19.1) need no function. The generated program holds one table for each name and one counter; a text of
  a row is a view of its table in C.
- **What holds them.** They have no vectors of their own. `tests/backends_many.py` holds the generated programs to the
  reference on random texts of one to four bytes a character, with a fault planted in each of these functions, and
  `tests/said_twice.py` holds the reference to the characters that a text was put together from.

## 5. The event hash chain

`head0 = SHA-256("orlog-trace-0" (13 ASCII bytes) || law_seal (32 raw bytes))`. Each event:
`head = SHA-256(head (32) || kind (1 byte) || clause (u32 big-endian) || len (u32 big-endian) || payload)`,
then `events += 1`. If a trace path was given, append the line
`<events> <kind as ASCII char> <clause> <payload as lowercase hex, or - if empty> <head lowercase hex>\n`.

Value encodings (all integers big-endian): Int `'I'` + 8 bytes two's complement; Fix `'X'` + 8 bytes raw;
Float `'F'` + 8 bytes of the canonical bits; Bool `'B'` + 1 byte (0/1); Text `'T'` + u32 length + bytes;
List `'L'` + element tag + u32 count + elements (8 bytes each for I/X/F, 1 byte each for B).

| kind | function (C) | payload |
|---|---|---|
| `'A'` | `orl_ev_assign_i/_x/_f/_b(c, var, v)`, `orl_ev_assign_t(c, var, orl_text)`, `orl_ev_assign_l(c, var, tag, slots, n)` | u32 var + value encoding |
| `'E'` | `orl_ev_item(c, var, uint64_t index, tag, int64_t slot)` | u32 var + u64 index + value encoding of the slot under tag |
| `'P'` | `orl_ev_push(c, var, tag, slot)` | u32 var + value encoding |
| `'Q'` | `orl_ev_pop(c, var, uint64_t newlen)` | u32 var + u64 newlen |
| `'S'` | (inside `orl_say`) | the line bytes incl. LF |
| `'C'` | (inside `orl_claim`) | u32 claim id + 1 byte result |
| `'M'` | (inside `orl_must`) | u32 must id + 1 byte result |
| `'R'` | (inside `orl_refuse`) | the ASCII code |

Rust: `rt.ev_assign_i(c, var, v)` and so on; lists as `&[i64]`.

## 6. Claims, musts, refusal, finish, init

- `orl_init(int argc, char **argv, const char *backend, const char *law_hex, const char *text_hex,
  uint32_t n_claims, const uint32_t *claim_clause)`: argv[1] output path, argv[2] receipt path, optional argv[3]
  trace path. Rust: `Rt::init(backend: &str, law_hex: &str, text_hex: &str, claim_clause: &[u32]) -> Rt`
  (reads `std::env::args_os()`).
- `orl_claim(id, c, int result, uint64_t cost, uint32_t ref_clause, uint64_t ref_cost)`: emit `'C'`; accumulate per
  claim id (ids are 0-based): evaluations += 1, trues += result, cost += cost, and store ref_clause and ref_cost
  (latest). If result is 0, `orl_refuse("CLAIM-REFUTED", c)`.
- `orl_must(id, c, result)`: emit `'M'`; if result is 0, `orl_refuse("MUST-FAILED", c)`.
- `orl_refuse(code, c)` (never returns): emit `'R'` with the code, write the receipt with
  `status REFUSED <code> <c>`, flush and close the files, `exit(0)`. Rust: `rt.refuse(code, c) -> !`.
- `orl_finish()` (never returns): receipt with `status COMPLETED`, close, `exit(0)`.
- Ops: a plain public counter `uint64_t orl_ops` (Rust `rt.ops: u64`) that only the generated code changes.

## 7. The receipt (byte-identical across backends except the `backend` line)

```
orlog-receipt 0
backend <name>
law-seal <64 lowercase hex>
text-seal <64 lowercase hex>
status COMPLETED                  (or: status REFUSED <CODE> <clause>)
output-bytes <decimal>
output-sha256 <64 lowercase hex>
events <decimal>
trace-head <64 lowercase hex>
ops <decimal>
claims <n_claims>
claim <id> <clause> <evaluations> <trues> <cost> <ref-clause> <ref-cost>     (one line per declared claim, id order)
end
```

## 8. Lists (slots are `int64_t`; floats as bits; bools as 0/1)

C: `typedef struct { int64_t *v; uint64_t len, cap; } orl_list;` `orl_list orl_l_new(int64_t n, int64_t fill, c)`
(`NEGATIVE-LENGTH`, `LIST-TOO-LONG` above 2²⁴), `orl_list orl_l_from(uint64_t n, const int64_t *slots)`,
`orl_list orl_l_copy(const orl_list *)`, `int64_t orl_l_get(const orl_list *, int64_t k, c)` (1-based;
`INDEX-OUT-OF-RANGE`), `void orl_l_set(orl_list *, int64_t k, int64_t v, c)`, `void orl_l_push(orl_list *, int64_t v,
c)` (`LIST-TOO-LONG`), `void orl_l_pop(orl_list *, c)` (`EMPTY-LIST`), `int64_t orl_l_len(const orl_list *)`.
Rust: `Vec<i64>` with `rt.l_new(n, fill, c)`, `rt.l_get(&v, k, c)`, `rt.l_set(&mut v, k, x, c)`, `rt.l_push(&mut v,
x, c)`, `rt.l_pop(&mut v, c)`; length via `v.len() as i64`.

## 9. Required tests (each runtime ships them)

A harness (`test_rt.c` / `test_rt.rs`) that reads `vectors/runtime-vectors.txt`, runs every line through the
runtime (a refusal is observed by the harness, e.g. by a test hook that records the code instead of exiting), and
prints `RUNTIME VECTORS <passed> / <total>` and every failing line. Pass means 20015 / 20015, 14390 / 14390 on
`vectors/runtime-vectors-scale.txt` (§2a), and 10211 / 10211 on `vectors/runtime-vectors-places.txt` (§2b). Plus an
event-chain
check: law seal = SHA-256("law"); events `'S'` clause 1 payload `hello\n`, `'A'` clause 2 payload var 0 + Int 42,
`'R'` clause 3 payload `OVERFLOW`; print head0 and the head after each event, four heads in all. The reference values
are produced by `src/check_chain.py`.

# SPDX-License-Identifier: AGPL-3.0-only
"""check_fpenv.py: mk_fpenv's gate. One command, one verdict:

    python3 -B kernel/runtime/check_fpenv.py [--cc clang] [--cc gcc] ...

A command line that holds anything else is refused (exit 2); a compiler that is not there is a failed check.
For each C compiler (by default whichever of clang, gcc and cc are on the PATH; at least one is required):
  build the self-test at -O0 and -O2, once with the register reads and once with the probes alone, and require
  "FPENV SELFTEST n/n" with n of at least 5 (the admitted state, three rounding modes, the state again);
  compile-time plants: -ffast-math and -ffinite-math-only must each be refused with mk_fpenv's own #error; a build for
  x87 (excess precision), one for a 32-bit x86 processor with SSE and no SSE2 (its binary64 is x87's) and one for x86-64
  without SSE2 must each be refused for that reason where the compiler can target it (skipped, and said, where it
  cannot);
  contraction plants, built with -ffp-contract=fast (and -mfma on x86-64): in a GNU dialect the run-time canary must
  make the self-test's first row fail and name contraction; in ISO C99 the build must be refused at compile time (GCC
  announces contraction there by setting __GCC_IEC_559 to 0) or the canary must report it;
  the pairs: the same GNU-dialect build with -DMK_FPENV_EXPECT_CONTRACT, where every row of the self-test but FPCR.FZ's
  requires contraction beside its own problem, must hold; on x86-64 it must hold the row of an unmasked inexact
  exception, which is then reported as both; where one small program built the same way shows that nothing can fuse here
  (it ends as an illegal instruction, or, on neither x86-64 nor AArch64, rounds twice), a contraction plant that would
  have to run is skipped, and said;
  mutants: mk_fpenv.c with one check disabled at a time must make the self-test fail; a mutant whose plant does not
  exist on this processor is equivalent here and is skipped, and said; when the self-test with the register reads did
  not hold, every mutant is a failed row, never a skip. The mutant that runs the probes with the exceptions as found
  makes a probe trap: its row requires only that the self-test did not hold (no "n/n" line, a non-zero exit).
On POSIX systems the self-test is linked with -lm (glibc keeps fegetround and fesetround in libm).
Then the other parts of fast-math, and contraction: where the compiler sets a macro that the header refuses (asked with
-dM -E), the build must be refused, one row each; where it sets none, a note says so.

Everything is built in a temporary folder outside the tree. Last line: "FPENV CHECK HELD: n of n rows" (exit 0) or
"FPENV CHECK FAILED: k of n rows failed" (exit 1); skipped rows are named on that line and never counted as passes.
What it does not show: that the kernel's operations are deterministic; anything on a compiler, flag set or processor
it did not run on; that a program which does not call mk_fpenv_check is protected.
"""
import argparse
import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
STRICT = ['-std=c99', '-pedantic', '-Wall', '-Wextra', '-ffp-contract=off', '-fno-fast-math']
LIBS = [] if os.name == 'nt' else ['-lm']  # glibc keeps fegetround and fesetround in libm
X86 = platform.machine().lower() in ('amd64', 'x86_64')
MUST_FUSE = X86 or platform.machine().lower() in ('aarch64', 'arm64')  # with the plants' flags every compiler does
# (label, text to disable, its replacement, extra flags, the self-test's plant row that must catch it)
MUTANTS = [
    ('rounding probes disabled', 'p |= MK_FPENV_ROUNDING;\n    /* flush-to-zero:', ';\n    /* flush-to-zero:',
     ['-DMK_FPENV_PROBES_ONLY'], 'rounding upward is reported'),
    ('flush-to-zero probe disabled', 'p |= MK_FPENV_FTZ;\n    /* denormals-are-zero:', ';\n    /* denormals-are-zero:',
     ['-DMK_FPENV_PROBES_ONLY'], 'flush-to-zero is reported'),
    ('denormals-are-zero probe disabled', 'p |= MK_FPENV_DAZ;\n    if (bits64(fused)', ';\n    if (bits64(fused)',
     ['-DMK_FPENV_PROBES_ONLY'], 'denormals-are-zero is reported'),
    ('MXCSR rounding read disabled', 'if (csr & 0x6000u) p |= MK_FPENV_ROUNDING;', ';',
     [], None),
    ('MXCSR trap-mask read disabled', 'if ((csr & 0x1F80u) != 0x1F80u) p |= MK_FPENV_TRAPS;', ';',
     [], 'unmasked MXCSR exception is reported'),
    ('FPCR trap read disabled', 'if (fpcr & 0x9F00ul) p |= MK_FPENV_TRAPS;', ';',
     [], 'enabled FPCR trap is reported'),
    ('probes run with the exceptions as found', '_mm_setcsr(csr | 0x1F80u);', ';',
     [], 'MXCSR inexact unmasked'),
    ('MXCSR not put back after the probes', '_mm_setcsr(csr);', ';',
     [], 'the register as planted'),
]
# A mutant that lets a probe trap: the self-test ends at the trap, so its row requires only that it did not hold.
TRAPPING = ('probes run with the exceptions as found',)
PART_FLAGS = ['-fassociative-math -fno-signed-zeros -fno-trapping-math', '-freciprocal-math', '-fno-signed-zeros',
              '-fno-honor-nans', '-funsafe-math-optimizations', '-ffp-contract=fast']
# The macros that mk_fpenv.h refuses, as a compiler prints them (_M_FP_CONTRACT is not one: the canary reports it).
REFUSED = re.compile(r'(?m)^#define (__FAST_MATH__|__FINITE_MATH_ONLY__ [1-9]|__ASSOCIATIVE_MATH__|__RECIPROCAL_MATH__|'
                     r'__NO_SIGNED_ZEROS__|__GCC_IEC_559 0|_M_FP_FAST|__ARM_FP_FAST)\b')
# Exit 0 when a * b - c was fused (-2^-54), 3 when it was rounded twice (0): mk_fpenv.c's canary on its own.
ONE_FMA = '''int main(void)
{
    static volatile double a = 0x1.0000002p0, b = 0x1.ffffffcp-1, c = 1.0;
    return a * b - c != 0.0 ? 0 : 3;
}
'''
ILLEGAL = (-4, 0xC000001D)  # a program that met an instruction its processor lacks: SIGILL; Windows' status
rows = []
skipped = []


def row(ok, name, detail=''):
    rows.append(bool(ok))
    print('  %-70s %s  %s' % (name, 'ok' if ok else 'FAIL', detail))


def skip(name, why):
    skipped.append(name)
    print('  %-70s skip  %s' % (name, why))


def run(cmd, cwd):
    p = subprocess.run(cmd, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=300)
    return p.returncode, p.stdout.decode('utf-8', 'replace')


def selftest(cc, work, sources, flags, base=None):
    """(exit code, last line, whole output) of the self-test, or (None, why, build output) when it does not build."""
    exe = os.path.join(work, 'test_fpenv.exe' if os.name == 'nt' else 'test_fpenv')
    if os.path.exists(exe):
        os.remove(exe)
    code, out = run([cc] + (STRICT if base is None else base) + flags + sources + ['-o', exe] + LIBS, work)
    if code != 0:
        return None, 'build exit %d: %s' % (code, out.strip().splitlines()[-1] if out.strip() else ''), out
    code, out = run([exe], work)
    return code, (out.strip().splitlines()[-1] if out.strip() else ''), out


def cannot_fuse(cc, work, flags):
    """Why no contraction plant can run here; '' where it can, or where it must."""
    exe = os.path.join(work, 'one_fma.exe' if os.name == 'nt' else 'one_fma')
    with open(os.path.join(work, 'one_fma.c'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(ONE_FMA)
    code, _ = run([cc] + flags + ['one_fma.c', '-o', exe], work)
    code = run([exe], work)[0] if code == 0 else None
    if code in ILLEGAL:
        return 'this processor has no fused multiply-add'
    if code == 3 and not MUST_FUSE:
        return 'this compiler does not fuse for this processor'
    return ''


def counts(last):
    m = re.match(r'FPENV SELFTEST (\d+)/(\d+)$', last)
    return (int(m.group(1)), int(m.group(2))) if m else None


def main(argv):
    ap = argparse.ArgumentParser(prog='check_fpenv.py', allow_abbrev=False, add_help=False)
    ap.add_argument('--cc', action='append', metavar='COMPILER')
    ccs = ap.parse_args(argv).cc or [c for c in ('clang', 'gcc', 'cc') if shutil.which(c)]
    if not ccs:
        print('FPENV CHECK FAILED: no C compiler (clang, gcc or cc) on the PATH')
        return 1
    absent = [c for c in ccs if not shutil.which(c)]
    if absent:
        print('FPENV CHECK FAILED: no such compiler: %s' % ', '.join(repr(c) for c in absent))
        return 1
    ccs = [os.path.abspath(c) if os.path.dirname(c) else c for c in ccs]  # the builds run in another folder
    print('processor: %s' % platform.machine())
    work = tempfile.mkdtemp(prefix='fpenv-')
    try:
        for name in ('mk_fpenv.h', 'mk_fpenv.c', 'test_fpenv.c'):
            shutil.copy(os.path.join(HERE, name), os.path.join(work, name))
        src = open(os.path.join(work, 'mk_fpenv.c'), encoding='utf-8').read()
        for cc in ccs:
            code, ver = run([cc, '--version'], work)
            print('%s: %s' % (cc, ver.strip().splitlines()[0] if ver.strip() else 'exit %d' % code))
            planted, ran = '', False
            for opt in ('-O0', '-O2'):
                for mode, extra in (('registers', []), ('probes alone', ['-DMK_FPENV_PROBES_ONLY'])):
                    code, last, out = selftest(cc, work, ['mk_fpenv.c', 'test_fpenv.c'], [opt] + extra)
                    c = counts(last)
                    held = code == 0 and c and c[0] == c[1] and c[1] >= 5
                    row(held, '%s %s, %s: the self-test holds' % (cc, opt, mode), last)
                    if mode == 'registers' and held and not ran:
                        planted, ran = out, True
            for flag, msg in (('-ffast-math', 'mk_fpenv: compiled with fast-math'),
                              ('-ffinite-math-only', 'mk_fpenv: compiled assuming finite math only')):
                code, out = run([cc, '-std=c99', flag, '-c', 'mk_fpenv.c', '-o', 'x.o'], work)
                row(code != 0 and msg in out, 'plant %s %s: refused at compile time' % (cc, flag),
                    'exit %d%s' % (code, '' if msg in out else ', without mk_fpenv\'s message'))
            m32 = '--target=i686-linux-gnu' if 'clang' in os.path.basename(cc) else '-m32'
            m64 = '--target=x86_64-linux-gnu' if 'clang' in os.path.basename(cc) else '-m64'
            for what, flags, msg in (('x87', [m32, '-mfpmath=387', '-mno-sse'], 'mk_fpenv: excess precision'),
                                     ('SSE without SSE2', [m32, '-march=pentium3', '-mfpmath=sse'],
                                      'mk_fpenv: x87 may compute'),
                                     ('x86-64 without SSE2', [m64, '-mno-sse2'], 'mk_fpenv: ')):
                code, out = run([cc, '-std=c99', '-ffreestanding', '-fsyntax-only'] + flags + ['-x', 'c', 'mk_fpenv.h'],
                                work)
                if code == 0 or 'mk_fpenv:' in out:
                    row(code != 0 and msg in out, 'plant %s %s: refused at compile time' % (cc, what),
                        '%s%s' % (' '.join(flags), '' if msg in out else ', exit %d without that message' % code))
                else:
                    skip('plant %s %s' % (cc, what), 'this compiler cannot target it here (exit %d)' % code)
            fma = ['-ffp-contract=fast'] + (['-mfma'] if X86 else [])
            # The run-time canary is built in a GNU dialect: in ISO C, GCC announces -ffp-contract=fast by setting
            # __GCC_IEC_559 to 0, and the header then refuses the build (the next row).
            gnu = ['-std=gnu99' if f == '-std=c99' else f for f in STRICT]
            why = cannot_fuse(cc, work, gnu + ['-O2'] + fma)
            name = 'plant %s -std=gnu99 %s: the run-time canary reports contraction' % (cc, ' '.join(fma))
            if why:
                skip(name, why)
            else:
                code, last, out = selftest(cc, work, ['mk_fpenv.c', 'test_fpenv.c'], ['-O2'] + fma, base=gnu)
                first = out.splitlines()[0] if code is not None and out else last
                row(code == 1 and first.startswith('[FAIL] the admitted state') and 'contraction' in first, name,
                    first[:90])
            code, last, out = selftest(cc, work, ['mk_fpenv.c', 'test_fpenv.c'], ['-O2'] + fma)
            if code is None:
                ok = 'mk_fpenv:' in out
                how = 'refused at compile time' if ok else last
            else:
                first = out.splitlines()[0] if out else last
                ok = code == 1 and first.startswith('[FAIL] the admitted state') and 'contraction' in first
                how = 'reported at run time' if ok else first[:90]
            name = 'plant %s -std=c99 %s: refused or reported' % (cc, ' '.join(fma))
            if why and code is not None:
                skip(name, why)
            else:
                row(ok, name, how)
            name = ('plant %s -std=gnu99 %s, every row but FPCR FZ expecting contraction: the pairs hold'
                    % (cc, ' '.join(fma)))
            if why:
                skip(name, why)
            else:
                code, last, out = selftest(cc, work, ['mk_fpenv.c', 'test_fpenv.c'],
                                           ['-O2', '-DMK_FPENV_EXPECT_CONTRACT'] + fma, base=gnu)
                c = counts(last)
                pair = not X86 or '[PASS] plant: MXCSR inexact unmasked' in out
                row(code == 0 and c and c[0] == c[1] and c[1] >= 5 and pair, name,
                    last + ('' if pair else ', without the inexact pair'))
            for label, old, new, flags, plant in MUTANTS:
                name = 'mutant %s, %s' % (cc, label)
                if old not in src:
                    row(False, name, 'the text to disable is not in mk_fpenv.c')
                    continue
                if not ran:
                    row(False, name, 'not judged: the self-test with the register reads did not hold at -O0 or -O2')
                    continue
                if plant is None:
                    skip(name, 'equivalent mutant: fegetround and the probes report the same rounding plants')
                    continue
                if plant not in planted:
                    skip(name, 'equivalent mutant here: the self-test has no such plant on this processor')
                    continue
                with open(os.path.join(work, 'mutant.c'), 'w', encoding='utf-8', newline='\n') as f:
                    f.write(src.replace(old, new, 1))
                code, last, out = selftest(cc, work, ['mutant.c', 'test_fpenv.c'], ['-O2'] + flags)
                c = counts(last)
                if label in TRAPPING:
                    ok = code is not None and code != 0 and not (c and c[0] == c[1])
                    if code is not None and not c:
                        last = 'exit %d, no count line' % code
                else:
                    ok = code == 1 and c and c[0] < c[1]
                row(ok, '%s: the self-test fails' % name, last or 'did not build')
            open(os.path.join(work, 'empty.h'), 'w').close()
            for flag in PART_FLAGS:
                code, out = run([cc, '-std=c99'] + flag.split() + ['-dM', '-E', '-x', 'c', 'empty.h'], work)
                macros = REFUSED.findall(out) if code == 0 else []
                code, out = run([cc, '-std=c99'] + flag.split() + ['-c', 'mk_fpenv.c', '-o', 'x.o'], work)
                if macros:
                    row(code != 0 and 'mk_fpenv:' in out, 'plant %s %s: refused at compile time' % (cc, flag),
                        ', '.join(macros))
                    continue
                if code != 0:
                    said = 'not judged: this compiler does not accept the option'
                else:
                    said = 'NOT refused: this compiler sets no macro that the header refuses'
                print('  note %s %s: %s' % (cc, flag, said))
    finally:
        shutil.rmtree(work, ignore_errors=True)
    n, k = len(rows), sum(rows)
    tail = ' (%d skipped: %s)' % (len(skipped), '; '.join(skipped)) if skipped else ''
    if k == n and n:
        print('FPENV CHECK HELD: %d of %d rows%s' % (k, n, tail))
        return 0
    print('FPENV CHECK FAILED: %d of %d rows failed%s' % (n - k, n, tail))
    return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

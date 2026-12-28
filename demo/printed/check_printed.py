# SPDX-License-Identifier: AGPL-3.0-only
"""check_printed.py: compiles and runs the program texts that Coq printed, and compares what they give (standard library
only; no network; it writes in a temporary folder only).

    python3 -B demo/printed/check_printed.py --cc gcc --cc clang --rustc rustc

The texts: kernel/coq/sf64c/printed/sfx64.inc (C: 64-bit add, subtract, multiply, divide, square root, two changes of
sign, comparison and two conversions, in 32-bit whole numbers), and kernel/coq/mulhi128/printed/pc_s1_1.{c,rs,py}.txt
(the high half of a product of two 128-bit numbers). Rows, each ok or FAIL:
  text       each of the four files has the sha256 written below, and its copy in Coq, a string, holds the same bytes
  sfx64      for each C compiler, at -O2 and at -O0: the text builds with no warning but on two unused names and two
             names assigned to themselves, and gives the bits of this computer's own 64-bit arithmetic on N
             pseudo-random inputs for each of ten functions (a tenth of N at -O0); of the change to 32 bits only the
             word that holds the result is compared, and of the other one the theorem says nothing either
  mulhi128   for each C compiler, with rustc if it is named, and in this Python: the text gives, on the 202 rows of
             printed/rows.txt and on M random ones, the high half that Python's whole numbers give for the low 16
             bits of each input (the theorem names a high half for inputs below 2^16 only)
  plant      five copies of the texts with one change each, and a sixth, of the Rust text, if rustc is named: the
             comparison above must see each
Every build writes a file of its own, so a compiler that writes nothing leaves nothing to run.
Last line: PRINTED CHECK HELD: n of n rows, or PRINTED CHECK FAILED: k of n rows failed.
What it does not show: any other input, compiler, flag or processor. What the texts give on every input, by a meaning
of each language that is written down in Coq, is proved in the two folders (the high half: for numbers handed over in
16-bit parts); that a compiler or an interpreter keeps to that meaning is not."""
import argparse
import hashlib
import os
import random
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
HERE = os.path.join(ROOT, 'demo', 'printed')
COQ = os.path.join(ROOT, 'kernel', 'coq')
TEXTS = [
    ('sf64c/printed/sfx64.inc', 'SFX_File.v', 'e3e9e0520cba18f12357e524f91ddb829eb104863759135f825c7461e2d9d257'),
    ('mulhi128/printed/pc_s1_1.c.txt', 'PC_File_c.v',
     'dacd181f745132c75020305430730354af444699dfd5aa59218f95f4ebdd4452'),
    ('mulhi128/printed/pc_s1_1.rs.txt', 'PC_File_rs.v',
     '8b86b56fa3c275fa99c196f00bf84951676645d8cee84ae6b41fada7dd2b6847'),
    ('mulhi128/printed/pc_s1_1.py.txt', 'PC_File_py.v',
     '5bc32034763c285936ce04c4cf292e39480cf936a0236a07658030bfe108d733')]
SFX, MC, MR, MP = [os.path.join(COQ, *t[0].split('/')) for t in TEXTS]
FLAGS = ['-std=c99', '-Wall', '-Wextra', '-Wno-unused-variable', '-Wno-self-assign', '-ffp-contract=off']
STEPS = ['add', 'sub', 'mul', 'div', 'sqrt', 'flip', 'mag', 'cmp3', 'narrow', 'widen']
# (name, text, old, new, the functions of sfx64 that must differ)
PLANTS = [
    ('the borrow lost', SFX, '((ah - bh) - U32(al < bl))', '(ah - bh)', ['add', 'sub']),
    ('a turn less in the division', SFX, 'sfx_i < 55u', 'sfx_i < 54u', ['div']),
    ('the sign only ever set', SFX, '(hi ^ (1u << (s - 32u)))', '(hi | (1u << (s - 32u)))', ['sub', 'flip']),
    ('one sum from the wrong place (C)', MC, ' = v352 + v389;', ' = v350 + v389;', None),
    ('one sum from the wrong place (Python)', MP, ' = (v352 + v389) ', ' = (v350 + v389) ', None),
    ('a difference for one sum (Rust)', MR, ' = v352.wrapping_add(v389);', ' = v352.wrapping_sub(v389);', None)]
rows = []


def row(name, ok, detail):
    rows.append(bool(ok))
    print('  %-46s %-4s %s' % (name, 'ok' if ok else 'FAIL', detail), flush=True)


def read(path):
    with open(path, 'rb') as fh:
        return fh.read()


def run(argv, feed=b'', env=None):
    try:
        p = subprocess.run(argv, input=feed, capture_output=True, env=env)
    except OSError as e:                      # no such compiler, or a program that was not built
        return 127, '', str(e)
    return p.returncode, p.stdout.decode('utf-8', 'replace').replace('\r\n', '\n'), p.stderr.decode('utf-8', 'replace')


def in_coq(folder, name):
    """The bytes of the string that the folder's file <name> defines: between its first quote and its last."""
    text = read(os.path.join(COQ, folder, name))
    return text[text.index(b'"') + 1:text.rindex(b'"')].replace(b'""', b'"')


def build_rust(rustc, text, exe):
    # -D warnings makes rustc itself refuse a warning
    code, out, err = run([rustc, '--edition', '2021', '-O', '-D', 'warnings', '-o', exe,
                          os.path.join(HERE, 'mulhi128.rs')], env=dict(os.environ, PRINTED=text))
    return code == 0, err[-110:]


def build_c(cc, level, source, text, exe):
    here = ['-DPRINTED="%s"' % text.replace('\\', '/'), os.path.join(HERE, source), '-o', exe]
    code, out, err = run([cc] + FLAGS + [level] + here + ([] if os.name == 'nt' else ['-lm']),
                         env=dict(os.environ, LC_ALL='C'))   # so that the word 'warning' stays English
    return code == 0 and 'warning' not in err, (err.strip().split('\n') or [''])[0][-110:]


def sfx64(exe, n):
    """{function: how many results differ}, or None when the program did not run to its end."""
    code, out, err = run([exe, str(n)])
    lines = [x.split() for x in out.splitlines()]
    if [x[0] for x in lines] != STEPS or any(x[1] != str(n) for x in lines) or code not in (0, 1):
        return None
    off = {x[0]: int(x[2]) for x in lines}
    return off if (code == 1) == any(off.values()) else None


def high_half(x):
    """The eight limbs of the product's high half, by Python's whole numbers; each input counts by its low 16 bits."""
    a, b = [sum((v & 65535) << (16 * i) for i, v in enumerate(x[k:k + 8])) for k in (0, 8)]
    return [(a * b >> 128 >> (16 * i)) & 65535 for i in range(8)]


def python_text(path, data):
    space = {}
    exec(compile(read(path), path, 'exec'), space)
    return [space['pc_s1_1'](x) for x in data]


def table(out):
    return [[int(w) for w in line.split()] for line in out.splitlines()]


def compared(name, ok, got, want, why):
    off = sum(a != b for a, b in zip(got, want)) + abs(len(got) - len(want))
    row(name, ok and off == 0, '%d rows, %d differ' % (len(want), off) if ok else why)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--cc', action='append', required=True)
    ap.add_argument('--rustc')
    ap.add_argument('-n', type=int, default=2000000)
    ap.add_argument('-m', type=int, default=20000)
    args = ap.parse_args()
    for path, copy, want in TEXTS:
        text = read(os.path.join(COQ, *path.split('/')))
        have = hashlib.sha256(text).hexdigest()
        row('text %s' % path.split('/')[-1], have == want and in_coq(path.split('/')[0], copy) == text,
            'sha256 %s..., in Coq %s' % (have[:16], copy))
    given = [[int(w) for w in line.split()] for line in
             read(os.path.join(COQ, 'mulhi128', 'printed', 'rows.txt')).decode('ascii').splitlines()]
    dice = random.Random(20261228)
    data = given + [[dice.getrandbits(32) if k % 4 == 0 else dice.choice((0, 1, 65535, 65536, 4294967295))
                     if k % 4 == 1 else dice.getrandbits(16) for _ in range(16)] for k in range(args.m)]
    want = [high_half(x) for x in data]
    feed = ''.join(' '.join(map(str, x)) + '\n' for x in data).encode('ascii')
    with tempfile.TemporaryDirectory() as tmp:
        def fresh():                          # a path that no build has written to
            made.append(os.path.join(tmp, 'program%d.exe' % len(made)))
            return made[-1]
        made = []
        for cc in args.cc:
            tag = os.path.basename(cc)
            for level, n in (('-O2', args.n), ('-O0', max(1, args.n // 10))):
                exe = fresh()
                ok, why = build_c(cc, level, 'sfx64.c', SFX, exe)
                off = sfx64(exe, n) if ok else None
                row('sfx64: %s %s' % (tag, level), off is not None and not any(off.values()), why if not ok else
                    'did not run' if off is None else '%d inputs for each of %d functions, %d differ'
                    % (n, len(STEPS), sum(off.values())))
                exe = fresh()
                ok, why = build_c(cc, level, 'mulhi128.c', MC, exe)
                code, out, err = run([exe], feed) if ok else (127, '', why)
                compared('mulhi128: %s %s' % (tag, level), code == 0, table(out), want, err[-110:] or 'did not run')
        if args.rustc:
            exe = fresh()
            ok, why = build_rust(args.rustc, MR, exe)
            code, out, err = run([exe], feed) if ok else (127, '', why)
            compared('mulhi128: rustc -O', code == 0, table(out), want, err[-110:] or 'did not run')
        compared('mulhi128: this Python', True, python_text(MP, data), want, '')
        for k, (name, text, old, new, steps) in enumerate(PLANTS):
            if text == MR and not args.rustc:
                continue
            exe = fresh()
            whole = read(text).decode('ascii')
            planted = os.path.join(tmp, 'plant%d.txt' % k)
            with open(planted, 'wb') as fh:
                fh.write(whole.replace(old, new).encode('ascii'))
            one = whole.count(old) == 1
            if text == SFX:
                ok, why = build_c(args.cc[0], '-O2', 'sfx64.c', planted, exe)
                off = sfx64(exe, 200000) if ok else None
                seen = [s for s in STEPS if off and off[s]]
                row('plant: %s' % name, one and off is not None and set(steps) <= set(seen),
                    'differs in: %s' % ', '.join(seen))
            else:
                if text != MP:
                    ok, why = (build_c(args.cc[0], '-O2', 'mulhi128.c', planted, exe) if text == MC else
                               build_rust(args.rustc, planted, exe))
                    got = table(run([exe], feed)[1]) if ok else []
                else:
                    got = python_text(planted, data)
                off = sum(a != b for a, b in zip(got, want))
                row('plant: %s' % name, one and len(got) == len(want) and off > 0,
                    '%d of %d rows differ' % (off, len(data)))
    bad = len(rows) - sum(rows)
    print('PRINTED CHECK FAILED: %d of %d rows failed' % (bad, len(rows)) if bad else
          'PRINTED CHECK HELD: %d of %d rows' % (len(rows), len(rows)))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.dont_write_bytecode = True
    sys.exit(main())

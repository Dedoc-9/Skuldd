# SPDX-License-Identifier: AGPL-3.0-only
"""check_page.py: holds the usage page, its example file and what the program prints together (standard library only).

    python3 -B demo/sincos32c/check_page.py --cc gcc --cc clang

Rows, each ok or FAIL:
  page      docs/USING-CRQL.md holds one block of C, equal to demo/sincos32c/turn.c byte for byte, and one of output
  command   the page's two blocks of commands are, word for word, the two written below, with the flags used here
  list      kernel/records/sincos32c/blocks-512.txt has the sha256 written below
  <cc> ...  for each compiler: turn.c and blocks.c build without a warning; turn prints the page's output, byte for
            byte; blocks finds blocks 148, 255 and 404 equal to the list (they cost almost nothing)
  plant     with one compiler: a copy of the constants with one part of 2 pi changed gives another check sum
Last line: PAGE CHECK HELD: n of n rows, or PAGE CHECK FAILED: k of n rows failed. It writes in a temporary folder only.
What it does not show: any input beyond the example's and those three blocks; another compiler, flag or processor; that
the page's sentences are right; that its commands run as they stand (they are compared as text)."""
import argparse
import hashlib
import os
import subprocess
import sys
import tempfile
import time

LIST_SHA256 = '18fc81aa4432fc59f218450eab0ff09866d91990c96153f4f5dc429e90e7b8b9'
FLAGS = ['-std=c99', '-O2']
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KERNEL = os.path.join(ROOT, 'kernel', 'coq', 'sincos32c')
HERE = os.path.join(ROOT, 'demo', 'sincos32c')
LIST = os.path.join(ROOT, 'kernel', 'records', 'sincos32c', 'blocks-512.txt')
rows = []


def row(name, ok, detail):
    rows.append(bool(ok))
    print('  %-28s %-4s %s' % (name, 'ok' if ok else 'FAIL', detail), flush=True)


def read(path):
    with open(path, 'rb') as fh:
        return fh.read()


def fenced(text):
    """[(language, content)] of the page's fenced blocks."""
    out, cur, lang = [], None, ''
    for line in text.split('\n'):
        if cur is None and line.startswith('```'):
            lang, cur = line[3:].strip(), []
        elif cur is not None and line == '```':
            out.append((lang, ''.join(x + '\n' for x in cur)))
            cur = None
        elif cur is not None:
            cur.append(line)
    return out


def run(argv):
    try:
        p = subprocess.run(argv, stdin=subprocess.DEVNULL, capture_output=True)
    except OSError as e:                      # no such compiler, or a program that was not built
        return 127, '', str(e)
    return p.returncode, p.stdout.decode('utf-8', 'replace').replace('\r\n', '\n'), p.stderr.decode('utf-8', 'replace')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--cc', action='append', required=True)
    args = ap.parse_args()
    blocks = fenced(read(os.path.join(ROOT, 'docs', 'USING-CRQL.md')).decode('utf-8'))
    code = [b for k, b in blocks if k == 'c']
    want = [b for k, b in blocks if k == 'text']
    row('page', len(code) == 1 and len(want) == 1 and code[0].encode('utf-8') == read(os.path.join(HERE, 'turn.c')),
        '%d block(s) of C, %d of output' % (len(code), len(want)))
    cmd = 'cc %s -I kernel/coq/sincos32c demo/sincos32c/turn.c -o turn && ./turn\n' % ' '.join(FLAGS)
    more = ('cc %s -I kernel/coq/sincos32c demo/sincos32c/blocks.c -o blocks\n'
            './blocks kernel/records/sincos32c/blocks-512.txt 0 126 383\n' % ' '.join(FLAGS))
    row('command', [b for k, b in blocks if k == 'sh'] == [cmd, more], cmd.strip())
    row('list', hashlib.sha256(read(LIST)).hexdigest() == LIST_SHA256, 'sha256 %s...' % LIST_SHA256[:16])
    with tempfile.TemporaryDirectory() as tmp:
        bad = os.path.join(tmp, 'plant')
        os.mkdir(bad)
        consts = read(os.path.join(KERNEL, 'crql_consts.inc'))
        planted = consts.replace(b'0x7ed5u', b'0x7ed6u')
        for name, data in (('crql.h', read(os.path.join(KERNEL, 'crql.h'))), ('crql_consts.inc', planted)):
            with open(os.path.join(bad, name), 'wb') as fh:
                fh.write(data)
        for cc in args.cc:
            tag = os.path.basename(cc)
            prog = {}
            for name, src, inc in (('turn', 'turn.c', KERNEL), ('blocks', 'blocks.c', KERNEL),
                                   ('plant', 'turn.c', bad))[:3 if cc == args.cc[0] else 2]:
                prog[name] = os.path.join(tmp, name + '.exe')
                code_, out, err = run([cc] + FLAGS + ['-Wall', '-Wextra', '-I', inc, os.path.join(HERE, src),
                                                      '-o', prog[name]])
                if name != 'plant':
                    row('%s: build %s.c' % (tag, name), code_ == 0 and 'warning' not in err,
                        err.split('\n')[0][-90:] or 'no warning')
            t0 = time.time()
            code_, out, err = run([prog['turn']])
            row('%s: the page\'s output' % tag, code_ == 0 and out == want[0],
                '%s, %.0f s' % (out.strip().split('\n')[-1], time.time() - t0))
            t0 = time.time()
            code_, out, err = run([prog['blocks'], LIST, '148', '255', '404'])
            row('%s: blocks 148, 255, 404' % tag, code_ == 0,
                '%s, %.0f s' % (out.strip().split('\n')[-1], time.time() - t0))
            if 'plant' not in prog:
                continue
            code_, out, err = run([prog['plant']])
            row('%s: the plant is seen' % tag, consts.count(b'0x7ed5u') == 1 and code_ == 0 and
                out.startswith('0.100000001 of a turn') and out.split('\n')[-2] != want[0].split('\n')[-2],
                out.strip().split('\n')[-1])
    bad_rows = len(rows) - sum(rows)
    print('PAGE CHECK FAILED: %d of %d rows failed' % (bad_rows, len(rows)) if bad_rows else
          'PAGE CHECK HELD: %d of %d rows' % (len(rows), len(rows)))
    return 1 if bad_rows else 0


if __name__ == '__main__':
    sys.dont_write_bytecode = True
    sys.exit(main())

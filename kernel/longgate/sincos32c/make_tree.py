# make_tree.py ROOT TREE: makes the long gate's tree of sincos32c (ruling CR-L4 (a)) from the repository at ROOT,
# in the folder TREE, which must not exist, and checks the generator's outputs against the list that lands.
#   1. FILES.txt (this folder's): the 19 sources in compile order. sincos32c/X.v is copied from
#      kernel/coq/sincos32c/X.v (the gated folder: the long gate compiles the very files CI gates), and
#      sincos32c_clear/X.v from this folder. FILES.txt itself and the runner lg_in.sh are copied to the tree's root.
#   2. mk_slices.py (this folder's) is run with TREE as both the tree it reads (only sincos32c/CRQ_Consts.v) and the
#      output root: 161 .v files in sincos32c_clear/ (160 slices and the assembly CRQ_Slices.v) and its three lists.
#   3. The tree's SLICES-SHA256.txt must equal this folder's byte for byte, and each of the 161 files must have the
#      sha256 the list gives it; the folder must then hold 164 .v files (the 161 and the 3 written by hand).
# Prints one line per step and ONE verdict line, the last: "LONG GATE TREE MADE: ..." (exit 0) or
# "LONG GATE TREE REFUSED: ..." (exit 1). It compiles nothing: the tree is then compiled in the pinned image by
# lg_in.sh (see README.md), whose console is the record. Standard library only; files are copied as bytes.
# Ported from the scratch tool that made the tree of the run lg2-long-1 (its mode "full"), reading the repository's
# layout in place of the scratch folders. Written by the assistant, 2026-12-07 (UTC).
import hashlib
import os
import subprocess
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
SUB = 'sincos32c_clear'
GATED = 'kernel/coq/sincos32c'


def read(p):
    with open(p, 'rb') as f:
        return f.read()


def write(p, b):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'wb') as f:
        f.write(b)


def sha(b):
    return hashlib.sha256(b).hexdigest()


def main():
    if len(sys.argv) != 3:
        print('usage: python3 -B make_tree.py ROOT TREE')
        return 2
    root, tree = sys.argv[1], sys.argv[2]
    if os.path.exists(tree):
        print('LONG GATE TREE REFUSED: the tree exists already: %s' % tree)
        return 1
    bad = []
    files = read(os.path.join(HERE, 'FILES.txt')).decode('ascii').split()
    for f in files:
        top, name = f.split('/')
        src = os.path.join(root, GATED, name) if top == 'sincos32c' else os.path.join(HERE, name)
        if top not in ('sincos32c', SUB) or not os.path.isfile(src):
            bad.append('%s: no source at %s' % (f, src))
            continue
        write(os.path.join(tree, f), read(src))
    write(os.path.join(tree, 'FILES.txt'), read(os.path.join(HERE, 'FILES.txt')))
    write(os.path.join(tree, 'lg_in.sh'), read(os.path.join(HERE, 'lg_in.sh')))
    print('sources: %d of FILES.txt copied; FILES.txt %s; lg_in.sh %s'
          % (len(files) - len(bad), sha(read(os.path.join(HERE, 'FILES.txt'))), sha(read(os.path.join(HERE, 'lg_in.sh')))))
    if not bad:
        env = dict(os.environ, PYTHONHASHSEED='0', PYTHONUTF8='1', PYTHONDONTWRITEBYTECODE='1')
        r = subprocess.run([sys.executable, '-B', os.path.join(HERE, 'mk_slices.py'), tree, tree], env=env,
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        print('generator: exit %d; %s' % (r.returncode, ' '.join(r.stdout.decode('utf-8', 'replace').split())[:300]))
        if r.returncode != 0:
            bad.append('the generator exited %d' % r.returncode)
        want = read(os.path.join(HERE, 'SLICES-SHA256.txt'))
        got = os.path.join(tree, 'SLICES-SHA256.txt')
        if not os.path.isfile(got) or read(got) != want:
            bad.append('the generated SLICES-SHA256.txt is not this folder\'s')
        n = 0
        for line in want.decode('ascii').splitlines():
            s, rel = line.split('  ', 1)
            p = os.path.join(tree, rel)
            if not os.path.isfile(p):
                bad.append(rel + ' absent')
            elif sha(read(p)) != s:
                bad.append(rel + ' differs from the list')
            else:
                n += 1
        nv = len([x for x in os.listdir(os.path.join(tree, SUB)) if x.endswith('.v')])
        print('generated files equal to the list: %d of %d; .v files in %s: %d (the list\'s and the 3 written by hand)'
              % (n, len(want.decode('ascii').splitlines()), SUB, nv))
        if nv != n + 3:
            bad.append('%d .v files in %s, not %d' % (nv, SUB, n + 3))
    for b in bad:
        print('MISMATCH: ' + b)
    if bad:
        print('LONG GATE TREE REFUSED: %d mismatches' % len(bad))
        return 1
    print('LONG GATE TREE MADE: %d sources, the generator\'s outputs equal the list (SLICES-SHA256.txt %s)'
          % (len(files), sha(read(os.path.join(HERE, 'SLICES-SHA256.txt')))))
    return 0


if __name__ == '__main__':
    sys.exit(main())

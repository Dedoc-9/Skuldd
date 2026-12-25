# SPDX-License-Identifier: AGPL-3.0-only
# tools/ci/tests/test_check_split.py: kernel/longgate/sincos32c/check_split.py, the script that gives the verdict of the
# long gate of sincos32c run in parts, held on an honest set of consoles and seen to fail on each of its plants.
# Standard library only (Python 3.12 or later). It writes only in a temporary folder, which it removes. No Coq runs.
#
#   python3 -B tools/ci/tests/test_check_split.py
#
# The consoles are made up here, in the form that lg_part.sh and lg_in.sh print: one per slice family and the
# assembly's, with the sha256 that check_split.py expects of each file (from the tree's own lists and sources) and a
# made-up compiled file for each slice. Each plant changes one thing of that set. The words of a case's Print
# Assumptions output are Coq 8.20.1's own, copied from its output for a theorem that rests on them (T1, T2, T4).
#
# Cases, one line each, held to tools/ci/tests/PREDICTIONS-check_split.txt (frozen before the first run):
# "<case> | <outcome> | <rows that fail, or -> | <what>". HELD: exit 0, the last line "LONG GATE SPLIT HELD: ...", no row
# fails; RED: exit 1, the last line "LONG GATE SPLIT RED: ..." and exactly the rows named fail; REFUSED: exit 2, the
# last line "LONG GATE SPLIT REFUSED: ...". The file's mutant lines ("mutant | ...") are not read here.
# What a pass shows: the script tells each planted set from the honest one, as predicted. What it does not show: the
# script on real consoles (the long gate's workflow runs it there), or that lg_part.sh and lg_in.sh print these forms.
# Last line: "TEST check_split HELD: n of n cases" (exit 0) or "TEST check_split FAILED: k of n cases failed" (exit 1);
# exit 2 on a usage error (this test takes no option).
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
try:
    sys.stdout.reconfigure(encoding='utf-8', errors='replace', newline='\n')
except (AttributeError, ValueError):
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
LG = os.path.join(ROOT, 'kernel', 'longgate', 'sincos32c')
CHECK = os.path.join(LG, 'check_split.py')
PRED = os.path.join(HERE, 'PREDICTIONS-check_split.txt')
ENV = dict(os.environ, PYTHONHASHSEED='0', PYTHONUTF8='1', PYTHONDONTWRITEBYTECODE='1')
ROWLINE = re.compile(r'  ([A-Z]+) +(ok|FAIL) ')
VERDICT = re.compile(r'LONG GATE SPLIT (HELD|RED|REFUSED): ')
CODES = {'HELD': 0, 'RED': 1, 'REFUSED': 2}
IMAGE = 'host-image-id sha256:' + 'a' * 64
VERSION = 'coqc-version The Coq Proof Assistant, version 8.20.1 compiled with OCaml 4.14.2 '
BEGIN, END = '==== CRQ_Slices.v output begins', '==== CRQ_Slices.v output ends'
ASSEMBLED = 'coqc sincos32c_clear/CRQ_Slices.v exit 0 secs 3 peak-kB 444112'


def sha(b):
    return hashlib.sha256(b).hexdigest()


def rd(*parts):
    with open(os.path.join(*parts), 'rb') as fh:
        return fh.read()


class Fixture:
    """The honest set: the expected files' sha256, the slices and their families, and each console's lines."""

    def __init__(self):
        self.files = rd(LG, 'FILES.txt').decode('ascii').split()
        self.tree = {m.group(2): m.group(1) for m in re.finditer(r'([0-9a-f]{64})  (\S+)',
                                                                 rd(LG, 'SLICES-SHA256.txt').decode('ascii'))}
        self.slices = sorted(p[len('sincos32c_clear/'):-2] for p in self.tree if not p.endswith('/CRQ_Slices.v'))
        for f in self.files:
            name = f.split('/')[1]
            self.tree[f] = sha(rd(LG, name) if f.startswith('sincos32c_clear/') else
                               rd(ROOT, 'kernel', 'coq', 'sincos32c', name))
        for f in ('FILES.txt', 'lg_in.sh', 'SLICES-SHA256.txt'):
            self.tree[f] = sha(rd(LG, f))
        self.vo = {n: ('compiled ' + n).encode() for n in self.slices}
        self.ndefs = sha(b'ndefs')
        self.families = sorted({n.split('_')[0] for n in self.slices})
        axioms = rd(ROOT, 'kernel', 'coq', 'gate', 'expected-pa-flocq4.txt').decode('utf-8').splitlines()
        self.axioms = [x for x in axioms if x.strip()]
        self.output = ['Axioms:']
        for x in self.axioms:   # a long type goes on over the next line, two blanks before it, as Coq breaks it
            name, _, kind = x.partition(' : ')
            self.output += [name + ' :', '  ' + kind] if len(x) > 78 else [x]

    def block(self, name, more=None):
        files = dict(self.tree, **(more or {}))
        return [name + ' begin'] + ['%s  ./%s' % (files[k], k) for k in sorted(files)] + [name + ' end']

    def part(self, fam):
        mine = [n for n in self.slices if n.split('_')[0] == fam]
        return ([IMAGE, 'part-begin family %s parallel 2 processors 4 slice-cap 3600 at x' % fam, VERSION] +
                self.block('tree-start') + ['coqc %s exit 0 secs 1' % f for f in self.files] +
                ['files-end exit 0 at x', 'part-slices %d listed at x' % len(mine)] +
                ['slice %s exit 0 secs 100 peak-kB 1000' % n for n in mine] +
                ['part-slices-end at x', 'vo sincos32c_clear/CRQ_NDefs.vo ' + self.ndefs] +
                ['vo sincos32c_clear/%s.vo %s' % (n, sha(self.vo[n])) for n in mine] + ['part-end at x'])

    def assembly(self):
        vos = {'sincos32c_clear/%s.vo' % n: sha(self.vo[n]) for n in self.slices}
        return ([IMAGE, 'lg-begin root /work parallel 1 processors 4 caps 600 1800 900 poll 1 at x', VERSION] +
                self.block('tree-start', vos) + ['coqc %s exit 0 secs 1 peak-kB 2164' % f for f in self.files] +
                ['files-end exit 0 at x', 'slices-begin %d listed at x' % len(self.slices)] +
                ['slice %s kept' % n for n in self.slices] + ['slices-end at x', BEGIN] + self.output +
                [END, ASSEMBLED, 'probe LG2_Probe exit 0', 'probe LG2_ProbeNeg exit 1', 'canary true exit 0',
                 'canary false exit 1'] +
                self.block('tree-final', dict(vos, **{'sincos32c_clear/CRQ_NDefs.vo': self.ndefs})) + ['lg-end at x'])


def swap(old, *new):
    """An edit of a console: its one line old becomes the lines new."""
    def edit(con):
        if con.count(old) != 1:
            raise ValueError('the line %r stands %d times, not once' % (old[:50], con.count(old)))
        i = con.index(old)
        return con[:i] + list(new) + con[i + 1:]
    return edit


def cases(fx):
    """{id: spec}: asm and part are edits of the assembly's and of family G's console; vo: that slice's uploaded bytes
    become others; gone: that part folder is taken away; args: options in place of the honest ones; crlf."""
    fam = 'G'
    mine = [n for n in fx.slices if n.startswith(fam + '_')]
    one, last = mine[0], fx.output[-1]
    first = fx.files[0]
    after = lambda *more: {'asm': swap(last, last, *more)}
    return fam, {
        'H01': {},
        'H02': {'part': lambda con: [x + '\r' for x in con]},
        # the assembly's Print Assumptions output
        'T1': after('Theory:', 'Type hierarchy is collapsed (logic is inconsistent)'),
        'T2': after('CRQ_Narrow.loop is assumed to be guarded.'),
        'T3': after('CRQ_Narrow.loop is assumed to be guarded.', 'CRQ_Narrow.cheat : False'),
        'T4': after('CRQ_Narrow.T relies on an unsafe hierarchy.'),
        'T5': after('CRQ_Narrow.cheat : False'),
        'T6': {'asm': swap('Axioms:', 'Section Variables:', 'cheat : False', 'Axioms:')},
        'T7': {'asm': swap(last)},
        'T8': {'asm': lambda con: con[:con.index(BEGIN) + 1] + ['Closed under the global context'] +
               con[con.index(END):]},
        # who ran it, and the two controls
        'V1': {'part': swap(VERSION)},
        'V2': {'part': swap(VERSION, VERSION.replace('8.20.1', '8.19.2'))},
        'V3': {'part': swap(IMAGE, IMAGE[:-1] + 'b')},
        'V4': {'asm': swap('canary false exit 1', 'canary false exit 124')},
        'V5': {'asm': swap('canary false exit 1', 'canary false exit 0')},
        'V6': {'asm': swap('probe LG2_ProbeNeg exit 1', 'probe LG2_ProbeNeg exit 137')},
        'V7': {'asm': swap('probe LG2_Probe exit 0', 'probe LG2_Probe exit 1')},
        # the consoles and the compiled files
        'C01': {'asm': lambda con: con[:con.index(BEGIN)]},
        'C02': {'asm': lambda con: con[:-1]},
        'C03': {'part': lambda con: con[:-3]},
        'C04': {'part': swap('slice %s exit 0 secs 100 peak-kB 1000' % one, 'slice %s timeout yes' % one,
                             'slice %s exit 143 secs 3600 peak-kB 1000' % one)},
        'C05': {'part': swap('coqc %s exit 0 secs 1' % first, 'coqc %s exit 1 secs 1' % first)},
        'C06': {'part': swap('%s  ./%s' % (fx.tree[first], first), '%s  ./%s' % (sha(b'other'), first))},
        'C07': {'part': swap('tree-start end', '%s  ./sincos32c_clear/Extra.v' % sha(b'extra'), 'tree-start end')},
        'C08': {'vo': one},
        'C09': {'gone': True},
        'C10': {'asm': swap('slice %s kept' % one, 'slice %s exit 0 secs 100 peak-kB 1000' % one)},
        'C11': {'asm': swap(ASSEMBLED, ASSEMBLED.replace('exit 0', 'exit 1'))},
        'C12': {'part': swap('vo sincos32c_clear/CRQ_NDefs.vo ' + fx.ndefs,
                             'vo sincos32c_clear/CRQ_NDefs.vo ' + sha(b'other'))},
        'R1': {'args': ['--root', ROOT, '--parts', 'no-such-folder', '--assembly', 'assembly.txt']},
        'R2': {'args': ['--root', ROOT, '--parts', 'parts', '--assembly', 'no-such-file.txt']},
    }


def predictions():
    out = {}
    for line in rd(PRED).decode('utf-8').split('\n'):
        if not line.strip() or line.startswith('#') or line.startswith('mutant |'):
            continue
        parts = [x.strip() for x in line.split(' | ')]
        if len(parts) != 4 or parts[0] in out or parts[1] not in CODES:
            raise ValueError('a predictions line that is not "<case> | <outcome> | <rows> | <what>": %r' % line[:80])
        out[parts[0]] = (parts[1], [] if parts[2] == '-' else sorted(x.strip() for x in parts[2].split(',')))
    return out


def wb(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as fh:
        fh.write(data)


def text(con):
    return ('\n'.join(con) + '\n').encode('utf-8')


def run_case(tmp, fx, fam, spec, pred):
    """The honest set lies in tmp; what the case changes is written before the run and put back after it."""
    console = os.path.join(tmp, 'parts', 'part-' + fam, 'console.txt')
    assembly = os.path.join(tmp, 'assembly.txt')
    folder, away = os.path.join(tmp, 'parts', 'part-' + fam), os.path.join(tmp, 'away')
    if 'part' in spec:
        wb(console, text(spec['part'](fx.part(fam))))
    if 'asm' in spec:
        wb(assembly, text(spec['asm'](fx.assembly())))
    if 'vo' in spec:
        wb(os.path.join(folder, 'vo', spec['vo'] + '.vo'), b'other bytes')
    if spec.get('gone'):
        os.rename(folder, away)
    try:
        args = spec.get('args') or ['--root', ROOT, '--parts', 'parts', '--assembly', 'assembly.txt']
        p = subprocess.run([sys.executable, '-B', CHECK] + args, cwd=tmp, env=ENV, stdin=subprocess.DEVNULL,
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=600)
    finally:
        if spec.get('gone'):
            os.rename(away, folder)
        if 'part' in spec:
            wb(console, text(fx.part(fam)))
        if 'asm' in spec:
            wb(assembly, text(fx.assembly()))
        if 'vo' in spec:
            wb(os.path.join(folder, 'vo', spec['vo'] + '.vo'), fx.vo[spec['vo']])
    lines = p.stdout.decode('utf-8', 'replace').replace('\r', '').rstrip('\n').split('\n')
    verdicts = [m.group(1) for m in (VERDICT.match(x) for x in lines) if m]
    failing = sorted(m.group(1) for m in (ROWLINE.match(x) for x in lines) if m and m.group(2) == 'FAIL')
    outcome, rows = pred
    ok = verdicts == [outcome] and VERDICT.match(lines[-1]) and p.returncode == CODES[outcome] and failing == rows
    return bool(ok), 'exit %d; failed rows: %s; %s' % (p.returncode, ', '.join(failing) or 'none', lines[-1][:110])


def main(argv):
    if argv:
        sys.stderr.write('test_check_split.py: usage error: this test takes no option\n')
        return 2
    try:
        pred = predictions()
        fx = Fixture()
        fam, defined = cases(fx)
    except (OSError, ValueError) as e:
        print('TEST check_split FAILED: the test could not start: %s: %s' % (type(e).__name__, e))
        return 1
    results = [(cid, False, 'no prediction' if cid in defined else 'predicted, but no such case')
               for cid in sorted(set(defined) ^ set(pred))]
    tmp = tempfile.mkdtemp(prefix='test-check-split-')
    try:
        for f in fx.families:
            wb(os.path.join(tmp, 'parts', 'part-' + f, 'console.txt'), text(fx.part(f)))
        for n in fx.slices:
            wb(os.path.join(tmp, 'parts', 'part-' + n.split('_')[0], 'vo', n + '.vo'), fx.vo[n])
        wb(os.path.join(tmp, 'assembly.txt'), text(fx.assembly()))
        for cid, spec in defined.items():
            if cid not in pred:
                continue
            try:
                ok, detail = run_case(tmp, fx, fam, spec, pred[cid])
            except Exception as e:  # a defect of the case itself is a failed case, never a crash of the test
                ok, detail = False, 'the case could not run: %s: %s' % (type(e).__name__, e)
            results.append((cid, ok, detail))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    for cid, ok, detail in results:
        print('  %-4s %-4s %s' % (cid, 'ok' if ok else 'FAIL', detail))
    k = sum(1 for r in results if not r[1])
    if k:
        print('TEST check_split FAILED: %d of %d cases failed' % (k, len(results)))
        return 1
    print('TEST check_split HELD: %d of %d cases' % (len(results), len(results)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

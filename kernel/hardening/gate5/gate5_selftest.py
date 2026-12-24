# SPDX-License-Identifier: AGPL-3.0-only
# gate5_selftest.py: mutation tests of kernel/coq/gate/gate5.py's own rows, in the manner of the fourth form's
# verdandi/mathkernel/F32/gate/gate4_selftest.py. Written by an agent (Claude Opus 5.6), 2026-12-24 (UTC). Standard
# library only. Run inside ONE container of an image with Coq 8.20.1, with kernel/ of the tree mounted read-only:
#   docker run --rm --network none -v <tree>/kernel:/k:ro <image> timeout 1800 \
#     python3 -B /k/hardening/gate5/gate5_selftest.py [CASE...]
#
# Why it stands here and not in kernel/coq/gate/: tools/ci/inventory.py holds that folder to its eight files (its row
# "gate dir"), and freezes nothing here. No byte of the gate changes, so no anchor changes.
#
# WHAT IT DOES. It copies the smallest folder of the noaxiom tier, cubesum7, with the gate's four files of the fifth
# form to /tmp/g5st, compiles the folder there and leaves the honest compiled files beside the sources, so every run
# also shows that nothing compiled is taken from the tree. Then, a case a run of the gate on a copy of its own:
#   honest     the copy as it is, given the anchor: it must hold. Its freeze list, written by freeze5.py, must be the
#              tree's own cubesum7/FROZEN5.txt byte for byte, so the anchor is the one kernel/coq/ANCHORS.md records.
#   mutants    one fault each. The gate must refuse, and the rows that fail must be EXACTLY the ones that
#              PREDICTIONS-gate5_selftest.txt names for the case, the row meant for the fault first. Two of them are
#              faults of the tier: there the gate must stop before any row (exit 2) with the message named.
#   forged     the library log claims "0 clean" for a library under another hash: the run must hold, check that library
#              itself and log its true line.
# The predictions were frozen before the first run of this file (their sha256 is printed at the start of each run). A
# case whose result differs from its line stays red and is explained.
# A run's reading is believed only if it agrees with the gate's own count, verdict and exit status.
#
# WHAT IT DOES NOT SHOW. That the gate refuses every fault of these kinds; that its rows are the right ones; anything
# about gate4.py, whose own test is named above, or about a folder with dependencies ("deps"): cubesum7 has none. The
# row "fresh root holds only the listed sources" fails here only together with a row on the list: the gate makes that
# root itself, so no copy of the tree can put a file there.
# It writes only under /tmp and, for the cases that need it, one library in the container's own Coq library root, which
# it removes afterwards. Names given as arguments run only those cases (and honest); the last line then says PARTIAL.
# Last line: "GATE5 SELFTEST HELD: n of n cases" (exit 0) or "GATE5 SELFTEST FAILED: k of n cases failed" (exit 1).
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import time

sys.dont_write_bytecode = True
try:
    sys.stdout.reconfigure(encoding='utf-8', errors='replace', newline='\n')
except (AttributeError, ValueError):
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
COQ = os.path.join(os.path.dirname(os.path.dirname(HERE)), 'coq')
PRED = os.path.join(HERE, 'PREDICTIONS-gate5_selftest.txt')
T = '/tmp/g5st'
CWD = os.path.join(T, 'cwd')
F = 'cubesum7'
GATE = ('gate5.py', 'freeze5.py', 'strict_read5.py', 'expected-pa-noaxiom.txt')
STMT, PROOF, CLOSED = F + '/CUBESUM7_Statement.v', F + '/CubeSum7.v', F + '/Closed.v'
LIST, CONF, LOG = F + '/FROZEN5.txt', F + '/gate.json', 'libcache/checked4.log'
IGNORED = shutil.ignore_patterns('out*', 'FROZEN5.txt', '*.vo', '*.vok', '*.vos', '*.glob', '*.aux', '.*.aux',
                                 '__pycache__')
ROW = re.compile(r'^  (.+?) +(ok|FAIL)  (.*)$')
NOT_A_ROW = ('  checked in this run:', '  sources judged:', '  libcache/checked4.log:')
VERDICT = re.compile(r'^(\S+) GATE5 (HELD|FAILED): (\d+) of (\d+)  \[anchor ([0-9a-f]{16}|none)\]$')
STOPPED = 'GATE5 FAILED: the gate could not start (no row was judged)'
R_ANCHOR = 'freeze list is the anchored one'
R_OUTSIDE = 'closure: every outside library passed coqchk -norec, unsafe <none>'
FIX = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.'
CUBE = 'Lemma cube_mod : forall x, '


def say(s):
    print(s)
    sys.stdout.flush()


def sh(cmd, env=None):
    p = subprocess.run(cmd, cwd=CWD, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                       stderr=subprocess.STDOUT)
    return p.returncode, p.stdout.decode('utf-8', 'replace')


def rb(path):
    with open(path, 'rb') as f:
        return f.read()


def rd(d, p):
    return rb(os.path.join(d, p)).decode('utf-8')


def wr(d, p, text):
    with open(os.path.join(d, p), 'wb') as f:
        f.write(text.encode('utf-8'))


def sha(d, p):
    return hashlib.sha256(rb(os.path.join(d, p))).hexdigest()


def sub(d, p, old, new):
    """old, which occurs once, becomes new; the file keeps its number of lines (the plants name a line)."""
    t = rd(d, p)
    assert t.count(old) == 1 and old.count('\n') == new.count('\n'), (p, old[:60], t.count(old))
    wr(d, p, t.replace(old, new))


def line_of(d, p):
    lines = rd(d, LIST).split('\n')
    hit = [i for i, x in enumerate(lines) if x.endswith('  ' + p)]
    assert len(hit) == 1, (p, hit)
    return lines, hit[0]


def rehash(d, *paths):
    """each path's line of the freeze list gets the file's present sha256"""
    for p in paths:
        lines, i = line_of(d, p)
        lines[i] = '%s  %s' % (sha(d, p), p)
        wr(d, LIST, '\n'.join(lines))


def refreeze(d):
    code, text = sh(['python3', '-B', os.path.join(d, 'gate', 'freeze5.py'), F, '--replace'])
    assert code == 0, text


def conf(d, change):
    g = json.loads(rd(d, CONF))
    change(g)
    wr(d, CONF, json.dumps(g))


class Run(object):
    """One run of the copy d's own gate, read as its rows; sound when the reading agrees with the gate's own words."""

    def __init__(self, d, anchor=None, recheck=False):
        env = {k: v for k, v in os.environ.items() if k != 'ANCHOR'}
        if anchor is not None:
            env['ANCHOR'] = anchor
        t0 = time.time()
        cmd = ['python3', '-B', os.path.join(d, 'gate', 'gate5.py'), F] + (['--recheck'] if recheck else [])
        self.code, self.text = sh(cmd, env)
        self.seconds = time.time() - t0
        lines = self.text.splitlines()
        hits = [ROW.match(x) for x in lines if not x.startswith(NOT_A_ROW)]
        self.rows = [(m.group(1), m.group(2) == 'ok', m.group(3)) for m in hits if m]
        self.failing = [n for n, ok, _ in self.rows if not ok]
        self.checked = [x.split()[4] for x in lines if x.startswith('  checked in this run: ')]
        self.last = lines[-1] if lines else '(no output)'
        v = VERDICT.match(self.last)
        self.verdict = v.group(2) if v else 'STOPPED' if self.last == STOPPED else None
        self.anchor16 = v.group(5) if v else None
        said_none = 'not anchored: no ANCHOR given' in lines
        has_row = any(n == R_ANCHOR for n, _, _ in self.rows)
        if self.verdict == 'STOPPED':
            self.sound = self.code == 2 and not self.rows
        else:
            self.sound = bool(v) and int(v.group(4)) == len(self.rows) \
                and int(v.group(3)) == sum(1 for _, ok, _ in self.rows if ok) \
                and (self.verdict == 'HELD') == (not self.failing) == (self.code == 0) and self.code in (0, 1) \
                and said_none == (anchor is None) and has_row == (anchor is not None)

    def detail(self, name):
        return ' | '.join(d for n, _, d in self.rows if n == name)


# the faults
def weaken(d):
    """the statement's second part asks 0 < z, so it covers fewer numbers; the proof is adjusted and still compiles"""
    sub(d, STMT, 'forall x y z : Z, x * x * x + y * y * y = z * z * z -> ',
        'forall x y z : Z, 0 < z -> x * x * x + y * y * y = z * z * z -> ')
    sub(d, PROOF, '- intros x y z E. apply residue_form.', '- intros x y z _ E. apply residue_form.')


def proof_of(d, head, new):
    """the proof of the lemma that starts with head becomes new, padded to as many lines"""
    t = rd(d, PROOF)
    assert t.count(head) == 1
    a = t.index('Proof.', t.index(head))
    b = t.index('Qed.', a) + len('Qed.')
    wr(d, PROOF, t[:a] + new + '\n' * (t[a:b].count('\n') - new.count('\n')) + t[b:])


def f_edited(d, c):
    weaken(d)


def f_rehashed(d, c):
    weaken(d)
    rehash(d, STMT, PROOF)


def f_line_removed(d, c):
    weaken(d)
    rehash(d, PROOF)
    lines, i = line_of(d, STMT)
    del lines[i]
    wr(d, LIST, '\n'.join(lines))


def f_uppercase(d, c):
    f_rehashed(d, c)
    lines, i = line_of(d, STMT)
    h, p = lines[i].split('  ', 1)
    assert h.upper() != h
    lines[i] = h.upper() + '  ' + p
    wr(d, LIST, '\n'.join(lines))


def f_twice(d, c):
    lines, i = line_of(d, STMT)
    lines.insert(i, lines[i])
    wr(d, LIST, '\n'.join(lines))


def f_admitted(d, c):
    proof_of(d, CUBE, 'Admitted.')
    rehash(d, PROOF)
    assert sha(d, F + '/CubeSum7.vo') == sha(c['base'], F + '/CubeSum7.vo')    # the honest compiled proof is there


def f_axiom(d, c):
    sub(d, CLOSED, 'From MKF.cubesum7 Require Import CUBESUM7_Statement CubeSum7.\n',
        'From Coq Require Import Classical_Prop. From MKF.cubesum7 Require Import CUBESUM7_Statement CubeSum7.\n')
    sub(d, CLOSED, '  exact cubesum7.\n', '  destruct (classic CUBESUM7) as [H | _]; [exact H | exact cubesum7].\n')
    rehash(d, CLOSED)


def f_guard(d, c):
    sub(d, PROOF, CUBE, FIX + ' ' + CUBE)
    proof_of(d, CUBE, 'Proof. intros. exact (False_ind _ (loop 0%nat)). Qed.')
    rehash(d, PROOF)


def unused(line):
    """a definition that no theorem uses, in Closed.v"""
    def fault(d, c):
        sub(d, CLOSED, 'Theorem cubesum7_holds : CUBESUM7.', line + ' Theorem cubesum7_holds : CUBESUM7.')
        rehash(d, CLOSED)
    return fault


def f_broken(d, c):
    sub(d, CLOSED, '  exact cubesum7.\n', '  exact I.\n')
    rehash(d, CLOSED)


def f_reader_yes(d, c):
    sub(d, 'gate/strict_read5.py', '    return (not viol), entries, viol', '    return True, entries, []')
    rehash(d, 'gate/strict_read5.py')


def f_reader_no(d, c):
    sub(d, 'gate/strict_read5.py', '    return (not viol), entries, viol', '    return False, entries, ["no"]')
    rehash(d, 'gate/strict_read5.py')


def generator(more):
    """the statement gets a listed generator, which prints it and then does more"""
    def fault(d, c):
        wr(d, F + '/gen_stmt.py', 'import os, sys\nhere = os.path.dirname(os.path.abspath(__file__))\n'
           "sys.stdout.buffer.write(open(os.path.join(here, 'CUBESUM7_Statement.v'), 'rb').read())\n" + more)
        conf(d, lambda g: g.update(generated={STMT: [F + '/gen_stmt.py']}))
        refreeze(d)
    return fault


def install(c, top, rel, text):
    """one library, compiled and put in the container's own Coq library root; uninstall removes it"""
    src = os.path.join(T, 'lib-' + top)
    path = os.path.join(src, rel + '.v')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w') as f:
        f.write(text + '\n')
    code, text = sh(['coqc', '-R', src, top, path])
    assert code == 0, text
    dst = os.path.join(c['coqlib'], 'user-contrib', top)
    assert not os.path.exists(dst), dst
    os.makedirs(os.path.dirname(os.path.join(dst, rel)))
    c['installed'] = dst
    shutil.copyfile(os.path.join(src, rel + '.vo'), os.path.join(dst, rel + '.vo'))
    return hashlib.sha256(rb(os.path.join(dst, rel + '.vo'))).hexdigest()


def uninstall(c):
    if 'installed' in c:
        shutil.rmtree(c.pop('installed'), ignore_errors=True)


def required(top, rel, text, logged=False):
    """the proof also requires a library that stands in the image's library root; logged: the library log says that
    the second checker accepted it, under its true hash"""
    def fault(d, c):
        h = install(c, top, rel, text)
        old = 'From MKF.cubesum7 Require Import CUBESUM7_Statement.\n'
        name = '%s.%s' % (top, rel.replace('/', '.'))
        sub(d, PROOF, old, old[:-1] + ' From %s Require %s.\n' % tuple(name.rsplit('.', 1)))
        rehash(d, PROOF)
        if logged:
            wr(d, LOG, rd(d, LOG) + '%s %s 0 clean\n' % (name, h))
    return fault


def f_log_forged(d, c):
    """the log's line for one library of the closure gets another hash; its words stay "0 clean" """
    lines = rd(d, LOG).split('\n')
    i = [n for n, x in enumerate(lines) if x.startswith('Coq.ZArith.ZArith ')][0]
    f = lines[i].split(' ')
    assert len(f) == 4 and f[2:] == ['0', 'clean'], f
    c['lib'], c['true'] = f[0], ' '.join(f)
    f[1] = hashlib.sha256(b'another file').hexdigest()
    lines[i] = ' '.join(f)
    wr(d, LOG, '\n'.join(lines))


def f_plant_no_fault(d, c):
    shutil.copyfile(os.path.join(d, STMT), os.path.join(d, F, 'plants', 'CUBESUM7_Statement_mod_19.v'))
    rehash(d, F + '/plants/CUBESUM7_Statement_mod_19.v')


def f_plant_other_reason(d, c):
    p = F + '/plants/CUBESUM7_Statement_divides_xy.v'
    sub(d, p, 'Definition CUBESUM7 : Prop :=', 'Definition CUBESUM7 : Prop := :=')
    rehash(d, p)


def f_plant_other_place(d, c):
    def change(g):
        x = g['plants']['remainder-6-left-out']
        assert x['text'].count('line 16,') == 1
        x['text'] = x['text'].replace('line 16,', 'line 12,')
    conf(d, change)
    refreeze(d)


def f_tier(d, c):
    conf(d, lambda g: g.update(tier='flocq4'))


def f_axiom_expected(d, c):
    wr(d, 'gate/expected-pa-noaxiom.txt', 'classic : forall P : Prop, P \\/ ~ P\n')
    rehash(d, 'gate/expected-pa-noaxiom.txt')


# {case: the fault}; what each must give is in the predictions file
FAULTS = {
    'statement-edited': f_edited,
    'statement-rehashed': f_rehashed,
    'statement-line-removed': f_line_removed,
    'statement-line-uppercase': f_uppercase,
    'path-listed-twice': f_twice,
    'admitted-beside-honest-vo': f_admitted,
    'axiom-classic-used': f_axiom,
    'guard-bypassed': f_guard,
    'guard-bypassed-unused': unused(FIX),
    'universes-bypassed-unused': unused('#[bypass_check(universes)] Definition big : Set := Set.'),
    'positivity-bypassed-unused': unused('#[bypass_check(positivity)] Inductive neg : Set := mk (f : neg -> neg).'),
    'proof-broken': f_broken,
    'reader-accepts-all': f_reader_yes,
    'reader-refuses-all': f_reader_no,
    'generator-prints-other-bytes': generator("sys.stdout.buffer.write(b' ')\n"),
    'generator-writes-in-the-tree': generator("open(os.path.join(here, 'written.txt'), 'w').write('x')\n"),
    'stray-mkf-library': required('MKF', 'zz/Extra', 'Definition extra : nat := 0.'),
    'unclean-outside-library': required('Evil', 'Loop', FIX),
    'unclean-library-logged-clean': required('Evil', 'Loop', FIX, logged=True),
    'unclean-library-logged-recheck': required('Evil', 'Loop', FIX, logged=True),
    'log-line-forged': f_log_forged,
    'plant-without-a-fault': f_plant_no_fault,
    'plant-refused-elsewhere': f_plant_other_reason,
    'plant-at-another-line': f_plant_other_place,
    'tier-of-the-fourth-form': f_tier,
    'expected-axioms-not-empty': f_axiom_expected,
}
RECHECK = ('unclean-library-logged-recheck',)


def predictions():
    """{case: (ANCHOR given, verdict, [rows or a message])} in the file's order. A line: case | anchor given or no
    anchor | HELD, FAILED or STOPPED | rows separated by " ; " (or "-") | what the fault is."""
    out = {}
    for n, line in enumerate(rb(PRED).decode('utf-8').split('\n'), 1):
        if not line or line.startswith('#'):
            continue
        p = line.split(' | ')
        if len(p) != 5 or p[0] in out or p[1] not in ('anchor given', 'no anchor') \
                or p[2] not in ('HELD', 'FAILED', 'STOPPED') or (p[2] == 'HELD') != (p[3] == '-'):
            raise SystemExit('GATE5 SELFTEST FAILED: %s line %d cannot be read' % (os.path.basename(PRED), n))
        out[p[0]] = (p[1] == 'anchor given', p[2], [] if p[3] == '-' else p[3].split(' ; '))
    return out


def failed(what, text=''):
    say(text[-3000:])
    say('GATE5 SELFTEST FAILED: setup: %s' % what)
    sys.exit(1)


def make_base():
    base = os.path.join(T, 'base')
    shutil.copytree(os.path.join(COQ, F), os.path.join(base, F), ignore=IGNORED)
    for x in ('gate', 'libcache'):
        os.makedirs(os.path.join(base, x))
    for f in GATE:
        shutil.copyfile(os.path.join(COQ, 'gate', f), os.path.join(base, 'gate', f))
    for f in json.loads(rd(base, CONF))['files']:                       # honest compiled files beside the sources
        code, text = sh(['coqc', '-R', base, 'MKF', os.path.join(base, F, f)])
        if code != 0:
            failed('the honest %s does not compile' % f, text)
    code, text = sh(['python3', '-B', os.path.join(base, 'gate', 'freeze5.py'), F])
    if code != 0 or rb(os.path.join(base, LIST)) != rb(os.path.join(COQ, LIST)):
        failed('freeze5.py does not write the tree\'s own %s' % LIST, text)
    return base, sha(base, LIST)


def judge(name, pred, r, d, c):
    """(ok, what was seen) of one case's run against its line"""
    anchored, verdict, rows = pred
    if not r.sound:
        return False, 'the reading does not agree with the gate\'s own words'
    if verdict == 'STOPPED':
        return r.verdict == 'STOPPED' and all(x in r.text for x in rows), 'no row was judged; said: %s' % (
            r.text.splitlines()[-2][:150] if len(r.text.splitlines()) > 1 else '')
    if verdict == 'FAILED':
        return r.verdict == 'FAILED' and r.failing == rows_in_order(r, rows), 'rows that fail: %s' % (
            ' ; '.join(r.failing) or 'none')
    if name == 'log-line-forged':
        again = c['true'] in rd(d, LOG).split('\n')
        return r.verdict == 'HELD' and r.checked == [c['lib']] and ', 1 checked in this run' in r.detail(R_OUTSIDE) \
            and again, 'checked in this run: %s; its true line logged: %s' % (', '.join(r.checked) or 'none', again)
    return r.verdict == 'HELD', 'rows that fail: %s' % (' ; '.join(r.failing) or 'none')


def rows_in_order(r, rows):
    """the predicted rows in the order in which the gate prints its rows (one it never prints stays, and differs)"""
    names = [n for n, _, _ in r.rows]
    return sorted(rows, key=lambda x: names.index(x) if x in names else len(names))


def main():
    pred = predictions()
    only = sys.argv[1:]
    unknown = [x for x in only if x not in FAULTS]
    if unknown:
        say('unknown case: %s' % ', '.join(unknown))
        return 2
    if set(pred) != set(FAULTS) | {'honest'}:
        say('GATE5 SELFTEST FAILED: the predictions name other cases: %s'
            % ', '.join(sorted(set(pred) ^ (set(FAULTS) | {'honest'}))))
        return 1
    shutil.rmtree(T, ignore_errors=True)
    os.makedirs(CWD)
    t0 = time.time()
    for f in (os.path.abspath(__file__), PRED) + tuple(os.path.join(COQ, 'gate', g) for g in GATE):
        say('sha256 %s  %s' % (hashlib.sha256(rb(f)).hexdigest(), os.path.basename(f)))
    base, anchor = make_base()
    c = {'base': base, 'coqlib': sh(['coqc', '-where'])[1].strip()}
    say('setup: %s copied with honest compiled files beside its sources; its freeze list is the tree\'s own, anchor %s'
        % (F, anchor))
    results = []
    for name in pred:
        if only and name not in only and name != 'honest':
            continue
        d = os.path.join(T, name)
        shutil.copytree(base, d)
        try:
            if name != 'honest':
                FAULTS[name](d, c)
            r = Run(d, anchor if pred[name][0] else None, name in RECHECK)
            ok, seen = judge(name, pred[name], r, d, c)
        except (AssertionError, OSError, ValueError, IndexError, KeyError) as e:
            results.append(False)
            say('case %-32s FAIL  not made: %r' % (name, e))
            continue
        finally:
            uninstall(c)
        if name == 'honest':
            ok = ok and r.anchor16 == anchor[:16] and r.detail(R_ANCHOR).startswith('ANCHOR ' + anchor[:16])
            for x in r.text.splitlines():
                if not x.startswith('  checked in this run:'):
                    say('    | ' + x[:300])
            if ok:                                              # so that a mutant need not check them again
                shutil.copyfile(os.path.join(d, LOG), os.path.join(base, LOG))
            seen += '; %d libraries checked in this run' % len(r.checked)
        results.append(ok)
        say('case %-32s %s  %s; %s  (%.0f s)' % (name, 'ok  ' if ok else 'FAIL', seen, r.last, r.seconds))
        for n, good, detail in r.rows:
            if not good:
                say('    | %s: %s' % (n, detail[:240]))
        if not ok:
            for x in r.text.splitlines():
                say('    : ' + x[:400])
            if name == 'honest':
                say('GATE5 SELFTEST FAILED: the honest copy does not hold; no fault was tried')
                return 1
    left = [x for x in ('Evil', 'MKF') if os.path.exists(os.path.join(c['coqlib'], 'user-contrib', x))]
    if left:
        results.append(False)
        say('a library put in the container\'s library root is still there: %s' % ', '.join(left))
    n, bad = len(results), results.count(False)
    say('%d cases in %.0f s' % (n, time.time() - t0))
    if bad:
        say('GATE5 SELFTEST FAILED: %d of %d cases failed' % (bad, n))
    elif only:
        say('GATE5 SELFTEST PARTIAL: only %s, as predicted so far' % ', '.join(only))
    else:
        say('GATE5 SELFTEST HELD: %d of %d cases' % (n, n))
    return 1 if bad or only else 0


if __name__ == '__main__':
    sys.exit(main())

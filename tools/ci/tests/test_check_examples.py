# SPDX-License-Identifier: AGPL-3.0-only
# tools/ci/tests/test_check_examples.py: tools/ci/check_examples.py on honest inputs and on plants, without Coq.
# Standard library only (Python 3.12 or later). It writes only in a temporary folder, which it removes.
#
#   python3 -B tools/ci/tests/test_check_examples.py
#
# The script is loaded as a module and its one function that starts a program (run) is replaced by a stand-in for coqc
# and coqchk, which starts nothing: it reads the file it is given and answers as the case says, with texts that Coq
# 8.20.1 printed. So these cases show what the script makes of a list, of a tree and of Coq's answers; that Coq gives
# those answers is shown only where Coq runs (the examples job of mathkernel-linux.yml, whose planted faults run there).
# Cases, one line each, held to tools/ci/tests/PREDICTIONS-check_examples.txt and PREDICTIONS-check_examples-2.txt, each
# frozen before its first run: the exit code and the rows that fail, no more and no fewer.
#   m..   a whole run on a small tree made here, honest and with one fault each
#   l..   a list that cannot be read, one bad line each: the script must stop at its first row
#   t01   a whole run on this tree and its own list, the stand-in saying yes to everything: the rows that need no Coq
#   t02   the list's refutations are the ones that kernel/hardening/plants/stage3/labels-refuted.json labels, with the
#         same planted files
#   t03   --lines, on a folder the list holds, prints that folder's files, sha256s and results as the list has them
# Last line: "TEST check_examples HELD: n of n cases" (exit 0) or "TEST check_examples FAILED: k of n cases failed"
# (exit 1).
import contextlib
import hashlib
import importlib.util
import io
import json
import os
import re
import shutil
import sys
import tempfile

sys.dont_write_bytecode = True
try:
    sys.stdout.reconfigure(encoding='utf-8', errors='replace', newline='\n')
except (AttributeError, ValueError):
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
PRED = tuple(os.path.join(HERE, x) for x in ('PREDICTIONS-check_examples.txt', 'PREDICTIONS-check_examples-2.txt'))
_spec = importlib.util.spec_from_file_location('mk_check_examples', os.path.join(ROOT, 'tools', 'ci',
                                                                                 'check_examples.py'))
ce = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ce)

CLOSED = 'Closed under the global context\n'
AXIOMS = '''ClassicalDedekindReals.sig_not_dec : forall P : Prop, {~ ~ P} + {~ P}
ClassicalDedekindReals.sig_forall_dec :
  forall P : nat -> Prop,
  (forall n : nat, {P n} + {~ P n}) ->
  {n : nat | ~ P n} + {forall n : nat, P n}
FunctionalExtensionality.functional_extensionality_dep :
  forall (A : Type) (B : A -> Type) (f g : forall x : A, B x),
  (forall x : A, f x = g x) -> f = g
Classical_Prop.classic : forall P : Prop, P \\/ ~ P
'''
FOUR = 'Axioms:\n' + AXIOMS
TWO = 'Axioms:\n' + AXIOMS[:AXIOMS.index('FunctionalExtensionality')]
FIFTH = 'Axioms:\nSum.magic : 0 = 1\n' + AXIOMS
SUMMARY = '''
CONTEXT SUMMARY
===============

* Theory: Set is predicative

* Theory: Rewrite rules are not allowed

* Axioms:%s

* Constants/Inductives relying on type-in-type: <none>

* Constants/Inductives relying on unsafe (co)fixpoints:%s

* Inductives whose positivity is assumed: <none>

'''
NAMES = '''
    Coq.Logic.FunctionalExtensionality.functional_extensionality_dep
    Coq.Reals.ClassicalDedekindReals.sig_not_dec
    Coq.Reals.ClassicalDedekindReals.sig_forall_dec
    Coq.Logic.Classical_Prop.classic'''
CANNOT = 'Error:\nThe term "eq_refl" has type "%s" while it is expected to have type "%s"\n' \
         '(cannot unify "%s" and "%s").\n'


class Coq(object):
    """The stand-in. lines: the text of the list it answers for. planted: {what: answer} of the case."""

    def __init__(self, text, planted):
        self.planted = planted
        self.rule = {'%s.%s' % (s.module(f), name): rule for s in ce.read_list(text)[0] for f in s.files
                     for rule, name, _ in f.results}

    def __call__(self, cmd, cwd, limit=0):
        path = cmd[-1]
        k = re.search(r'fault-(\d+)', cwd.replace('\\', '/'))
        if cmd[0] == 'coqchk':
            if k:
                return 0, SUMMARY % (' <none>', '\n    Fault.F.loop')
            return self.planted.get('coqchk', (0, SUMMARY % (NAMES, ' <none>')))
        with open(path, 'rb') as f:
            text = f.read().decode('utf-8')
        base = os.path.basename(path)
        if k:
            return self.fault(int(k[1]), base, cwd)
        if base == 'Check.v':
            return self.check(text, cwd)
        if base == 'WithoutFail.v':
            if 'fails' in self.planted:
                return self.planted['fails']
            line = self.planted.get('line', 0) + 1 + text[:text.index('Example refused')].count('\n')
            return 1, 'File "./WithoutFail.v", line %d, characters 5-12:\n%s' % (
                line, CANNOT % ('0 = 0', '0 = 1', '0', '1'))
        for what, answer in self.planted.items():
            if what in path.replace('\\', '/'):
                return answer
        return 0, ''

    def check(self, text, cwd):
        if 'check' in self.planted and self.planted['check'][0] in text:
            return self.planted['check'][1]
        for path, name in re.findall(r'^Redirect "([^"\n]*)" Print Assumptions (\S+)\.$', text, re.M):
            if not os.path.isabs(path):                       # so does Coq 8.20.1, and the script takes it as a failure
                return 0, 'Warning: Output directory is unset, using "%s".\n' % cwd
            out = self.planted.get(name, CLOSED if self.rule[name] == 'closed' else FOUR)
            if out is not None:
                with open(path + '.out', 'wb') as f:
                    f.write(out.encode('utf-8'))
        return self.planted.get('check-end', (0, ''))

    def fault(self, k, base, cwd):
        """Coq's answer to the script's own planted fault k"""
        name, row, reason = ce.FAULTS[k][:3]
        if self.planted.get('fault') == name:                          # the case: Coq accepts it, or says another thing
            if base == 'Check.v':
                with open(os.path.join(cwd, 'r0.out'), 'wb') as f:
                    f.write(CLOSED.encode('utf-8'))
            return self.planted.get('answer', (0, ''))
        if row == 'compile':
            return 1, 'Error: %s\n' % reason
        if base == 'WithoutFail.v':
            return 1, 'File "./WithoutFail.v", line 1, characters 12-18:\nError: The reference nosuch was not found\n'
        if base == 'Check.v':
            if row == 'results' and 'type' in reason:
                return 1, 'Error: %s\n' % reason
            with open(os.path.join(cwd, 'r0.out'), 'wb') as f:
                f.write(('Axioms:\nF.a : 0 = 1\n' if row == 'results' else CLOSED).encode('utf-8'))
        return 0, ''


# the small tree
FILES = {
    'THEOREMS.md': 'Coq has also checked 3 examples of a sum, 1 refutation of a planted claim and one probe.\n',
    'kernel/coq/aa/A_Statement.v': '(* (* a *) "From MKF.zz Require Import None." *)\nFrom Coq Require Import ZArith.\n'
                                   'Definition A : Prop := True.\n',
    'kernel/coq/aa/B.v': 'From MKF.aa Require Import A_Statement.\nDefinition B : Prop := A.\n',
    'kernel/coq/aa/plants/A_bad.v': '(* planted *)\nDefinition A : Prop := False.\nDefinition tie := 0.\n',
    'kernel/coq/aa/unused.v': 'Definition unused := 0.\n',
    'kernel/ex/Sum.v': 'From MKF.aa Require Import B.\nLemma helper : True. Proof. exact I. Qed.\n'
                       'Example one : 1 = 1. Proof. reflexivity. Qed.\n#[local] Example two : 2 = 2 := eq_refl.\n'
                       'Theorem three : B.\nProof. exact I. Qed.\n',
    'kernel/pl/Lib.v': 'Definition lib := 0.\n',
    'kernel/pl/t1/S.v': '(* planted *)\nDefinition A : Prop := False.\n',
    'kernel/pl/t1/Refute.v': 'From PL Require Import Lib.\nFrom PL.t1 Require S.\nTheorem refuted : ~ S.A.\n'
                             'Proof. intro H. exact H. Qed.\n',
    'kernel/pr/Probe.v': 'Example same : 0 = 0 := eq_refl.\n\nFail Example refused : 0 = 1 := eq_refl.\n',
    'kernel/old/Old.v': 'not Coq\n',
}
LINES = '''# a small list
set sums kernel/ex EX
@kernel/ex/ Sum.v
closed one
four two three:Sum.CLAIM
says 3 3 examples of a sum

set plants kernel/pl PL
@kernel/pl/ Lib.v
@kernel/pl/ t1/S.v
plant aa/plants/A_bad.v before Definition tie
@kernel/pl/ t1/Refute.v
four refuted:~S.A
says 1 1 refutation of a planted claim

set probe kernel/pr PR
@kernel/pr/ Probe.v
within same
fails cannot unify
says 1 one probe

skip kernel/coq the gates compile these
skip kernel/old a record
'''


def sha(b):
    return hashlib.sha256(b).hexdigest()


def rb(path):
    with open(path, 'rb') as f:
        return f.read()


def wb(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(data)


class Case(object):
    """A small tree and what is planted in it: files changed before the lists are made (made) or after (late)."""

    def __init__(self, tmp, cid, made=None, late=None, lines=None, frozen_late=False, argv=(), coq=None, drop=()):
        self.d = os.path.join(tmp, cid)
        files = dict(FILES, **(made or {}))
        gate = os.path.join('kernel', 'coq', 'gate')
        for name in ('strict_read.py', 'expected-pa-flocq4.txt'):
            wb(os.path.join(self.d, gate, name), rb(os.path.join(ROOT, gate, name)))
        for p, t in files.items():
            wb(os.path.join(self.d, *p.split('/')), t.encode('utf-8'))
        source = FILES if frozen_late else files
        wb(os.path.join(self.d, 'kernel', 'coq', 'aa', 'FROZEN4.txt'), ''.join(
            '%s  %s\n' % (sha(source[p].encode('utf-8')), p[len('kernel/coq/'):]) for p in sorted(source)
            if p.startswith('kernel/coq/aa/')).encode('ascii'))
        text = LINES
        for old, new in lines or ():
            assert text.count(old) == 1, (cid, old)
            text = text.replace(old, new)
        self.text = re.sub(r'(?m)^@(\S+) (\S+)$', lambda m: '%s  %s' % (sha(files[m[1] + m[2]].encode('utf-8')), m[2]),
                           text)
        wb(os.path.join(self.d, 'tools', 'ci', 'EXAMPLES.txt'), self.text.encode('utf-8'))
        for p, t in (late or {}).items():
            wb(os.path.join(self.d, *p.split('/')), t.encode('utf-8'))
        for p in drop:
            os.remove(os.path.join(self.d, *p.split('/')))
        self.argv, self.coq = ['--tree', self.d, '--jobs', '2'] + list(argv), Coq(self.text, coq or {})

    def run(self):
        return run_main(self.argv, self.coq)


def run_main(argv, coq):
    """(exit code, the rows that fail, all the output, the last line)"""
    out, real = io.StringIO(), ce.run
    ce.run = coq
    try:
        with contextlib.redirect_stdout(out):
            code = ce.main(argv)
    finally:
        ce.run = real
    text = out.getvalue()
    rows = re.findall(r'(?m)^  (\S.*?) +(ok|FAIL)  ', text)
    last = text.rstrip('\n').split('\n')[-1]
    m = re.fullmatch(r'EXAMPLES (?:HELD: (\d+) of (\d+) rows|FAILED: (\d+) of (\d+) rows failed)', last)
    if m:                                     # the script's own count agrees with the rows it printed
        n, k = len(rows), sum(1 for _, x in rows if x == 'FAIL')
        if (m[1] and (int(m[1]), int(m[2]), k) != (n, n, 0)) or (m[3] and (int(m[3]), int(m[4])) != (k, n)):
            last = 'the count and the rows differ: %s' % last
    return code, [name for name, x in rows if x == 'FAIL'], text, last


def cases(tmp):
    """[(case, a function that gives (exit code, rows that fail, detail))]"""
    out = []

    def m(cid, want_last=None, **kw):
        def go():
            code, failing, text, last = Case(tmp, cid, **kw).run()
            if want_last and not last.startswith(want_last):
                return -1, failing, 'its last line is not "%s...": %s' % (want_last, last)
            return code, failing, last
        out.append((cid, go))

    def bad(cid, old, new):
        m(cid, 'EXAMPLES FAILED: the list cannot be read', lines=[(old, new)])

    s, p, pr = FILES['kernel/ex/Sum.v'], FILES['kernel/pl/t1/S.v'], FILES['kernel/pr/Probe.v']
    m('m01', 'EXAMPLES HELD: ')
    m('m02', late={'kernel/ex/Sum.v': s + '\n'})
    m('m03', late={'kernel/ex/New.v': s})
    m('m04', late={'kernel/records/examples/New.v': s})
    m('m05', made={'kernel/ex/Sum.v': s + 'Local Theorem four : 4 = 4. Proof. reflexivity. Qed.\n'})
    m('m06', late={'THEOREMS.md': FILES['THEOREMS.md'].replace('3 examples', '4 examples')})
    m('m07', late={'THEOREMS.md': FILES['THEOREMS.md'] * 2})
    m('m08', lines=[('says 3 3 examples', 'says 4 3 examples')])
    m('m09', made={'kernel/pl/t1/S.v': p.replace('False', 'True')})
    m('m10', made={'kernel/pl/t1/S.v': p + 'Definition tie := 0.\n'})
    m('m11', made={'kernel/pl/t1/S.v': p.replace('False', '(0 = 1)'),
                   'kernel/coq/aa/plants/A_bad.v': FILES['kernel/coq/aa/plants/A_bad.v'].replace('False', '(0 = 1)')},
      frozen_late=True)
    m('m12', late={'kernel/coq/aa/A_Statement.v': FILES['kernel/coq/aa/A_Statement.v'].replace('True', '(0 = 0)')})
    m('m13', late={'kernel/coq/aa/unused.v': 'Definition unused := 1.\n'})
    m('m14', drop=['kernel/coq/aa/A_Statement.v'])
    m('m15', coq={'mkf/aa/A_Statement.v': (1, 'Error: a planted error.\n')})
    m('m16', coq={'set-sums/Sum.v': (1, 'Error: a planted error.\n')})
    m('m17', coq={'set-plants/Lib.v': (124, 'stopped after 600 s')})
    m('m18', coq={'EX.Sum.two': FIFTH})
    m('m19', coq={'EX.Sum.one': FOUR})
    m('m20', coq={'EX.Sum.two': CLOSED})
    m('m21', coq={'EX.Sum.three': TWO})
    m('m22', coq={'EX.Sum.two': None})
    m('m23', coq={'EX.Sum.one': CLOSED + CLOSED})
    m('m24', 'EXAMPLES HELD: ', coq={'PR.Probe.same': CLOSED})
    m('m25', 'EXAMPLES HELD: ', coq={'PR.Probe.same': TWO})
    m('m26', coq={'PR.Probe.same': FIFTH})
    m('m27', coq={'check': ('Coq.Init.Logic.not PL.t1.S.A := PL.t1.Refute.refuted.', (1, 'Error: a planted error.\n'))})
    m('m28', coq={'check': (': EX.Sum.CLAIM := EX.Sum.three.', (1, 'Error: a planted error.\n'))})
    m('m29', coq={'check': (': Prop := ltac:(let t := type of EX.Sum.one in exact t).', (0, 'Warning: a note\n'))})
    m('m30', coq={'fails': (0, '')})
    m('m31', coq={'fails': (1, 'File "./WithoutFail.v", line 3, characters 0-5:\nError: Syntax error: x.\n')})
    m('m32', coq={'line': 1})
    m('m33', made={'kernel/pr/Probe.v': pr + 'Fail Example refused2 : 0 = 1 := eq_refl.\n'})
    m('m34', coq={'coqchk': (1, 'Fatal Error: a planted error.\n')})
    m('m35', coq={'coqchk': (0, SUMMARY % (NAMES + '\n    EX.Sum.magic', ' <none>'))})
    m('m36', coq={'coqchk': (0, SUMMARY % (NAMES, '\n    EX.Sum.loop'))})
    m('m37', coq={'coqchk': (0, SUMMARY.split('* Constants')[0] % NAMES)})
    m('m38', coq={'fault': 'a proof left out'})
    m('m39', coq={'fault': 'a wrong number', 'answer': (127, 'coqc: not found')})
    m('m40', 'EXAMPLES PARTIAL: only sums; ', argv=['--only', 'sums'])
    m('m41', 'EXAMPLES FAILED: no set named none', argv=['--only', 'none'])
    m('m42', 'usage: ', argv=['--quick'])
    m('m43', 'usage: ', argv=['--jobs', '0'])
    m('m44', drop=['tools/ci/EXAMPLES.txt'])
    m('m45', lines=[('skip kernel/old a record\n', 'skip kernel/old a record\nskip kernel/none nothing there\n')])
    m('m46', lines=[('skip kernel/old a record\n', 'skip kernel/old a record\nskip kernel/pr a listed folder\n')])
    m('m47', late={'kernel/coq/gate/expected-pa-flocq4.txt': 'magic : 0 = 1\n' + rb(os.path.join(
        ROOT, 'kernel', 'coq', 'gate', 'expected-pa-flocq4.txt')).decode('utf-8')})

    said = 'File "./WithoutFail.v", line 3, characters 5-12:\n%s' % (CANNOT % ('a', 'b', 'a', 'b'))
    m('m48', coq={'fails': (129, said)})
    m('m49', drop=['kernel/ex/Sum.v'])
    m('m50', made={'kernel/ex/Sum.v': s + 'Fail Example no : 1 = 2 := eq_refl.\n'})
    m('m51', made={'kernel/ex/Sum.v': s + 'Lemma yes : True. Proof. exact I. Qed. Fail Check nothing.\n'})
    m('m52', 'EXAMPLES HELD: ', made={'kernel/ex/Sum.v': s + '(* Fail Example no : 1 = 2 := eq_refl. *)\n'})
    m('m53', 'EXAMPLES HELD: ', made={'kernel/ex/Sum.v': s + '(* It was: x. From MKF.none Require Import Gone. *)\n'})
    m('m54', coq={'set-sums/Sum.v': (1, 'Error: a planted error.\n'), 'coqchk': (1, 'Fatal Error: a planted error.\n')})
    m('m55', coq={'fault': 'an axiom too many', 'answer': (1, 'Error: it rests on a.\n')})
    m('m56', coq={'check-end': (137, '')})
    m('m57', coq={'check-end': (0, 'Warning: a note\n')})
    m('m58', coq={'coqchk': (1, SUMMARY % (NAMES, ' <none>'))})

    bad('l01', 'skip kernel/old a record', 'skipp kernel/old a record')
    bad('l02', '# a small list\n', '# a small list\nclosed one\n')
    bad('l03', '# a small list\n', '# a small list\n%s  Sum.v\n' % ('0' * 64))
    bad('l04', 'closed one', 'closed one one')
    bad('l05', 'closed one', 'closed two')
    bad('l06', '@kernel/pl/ Lib.v\n', '@kernel/pl/ Lib.v\n@kernel/pl/ Lib.v\n')
    bad('l07', 'set probe kernel/pr PR', 'set sums kernel/pr PR')
    bad('l08', 'set probe kernel/pr PR', 'set probe kernel/pr EX')
    bad('l09', 'set probe kernel/pr PR', 'set probe kernel/pr MKF.pr')
    bad('l10', 'set probe kernel/pr PR', 'set probe kernel/../kernel/pr PR')
    bad('l11', '@kernel/pr/ Probe.v\n', '%s  Probe.v\n' % ('A' * 64))
    bad('l12', 'closed one', 'closed\tone')
    bad('l13', 'closed one', 'closed one\r')
    bad('l14', 'plant aa/plants/A_bad.v before Definition tie\n', 'plant aa/plants/A_bad.v\nplant aa/plants/A_bad.v\n')
    bad('l15', 'fails cannot unify\n', 'fails cannot unify\nfails x\n')
    bad('l16', 'skip kernel/old a record', 'skip kernel/old')
    bad('l17', 'skip kernel/coq the', 'set empty kernel/empty EMPTY\nskip kernel/coq the')
    bad('l18', 'four refuted:~S.A', 'four refuted:~~S.A')
    bad('l19', 'says 1 one probe', 'says one probe')

    def t01():
        text = rb(os.path.join(ROOT, 'tools', 'ci', 'EXAMPLES.txt')).decode('utf-8')
        said = 'File "./WithoutFail.v", line 16, characters 0-9:\n%s' % (CANNOT % ('a', 'b', 'a', 'b'))
        coq = Coq(text, {'fails': (1, said)})
        code, failing, _, last = run_main(['--tree', ROOT], coq)
        return code, failing, last
    out.append(('t01', t01))

    def t02():
        sets = ce.read_list(rb(os.path.join(ROOT, 'tools', 'ci', 'EXAMPLES.txt')).decode('utf-8'))[0]
        s = [x for x in sets if x.folder == 'kernel/hardening/plants/stage3'][0]
        have = {}
        for f in s.files:
            tag, _, name = f.path.partition('/')
            if name:
                have.setdefault(tag, [None, 0])
                have[tag][0] = f.plant[0] if f.plant else have[tag][0]
                have[tag][1] += sum(1 for r in f.results if r[1] == 'refuted' and r[2])
        labels = json.loads(rb(os.path.join(ROOT, 'kernel', 'hardening', 'plants', 'stage3',
                                            'labels-refuted.json')).decode('utf-8'))
        want = {x['tag']: [x['plant_file'] and '%s/plants/%s' % (x['folder'], x['plant_file']), 1] for x in labels}
        return (0 if have == want and len(labels) == len(want) else 1), [], '%d labels, %d refutations' % (
            len(labels), len(have))
    out.append(('t02', t02))

    def t03():
        text = rb(os.path.join(ROOT, 'tools', 'ci', 'EXAMPLES.txt')).decode('utf-8')
        got, buf = [], io.StringIO()
        with contextlib.redirect_stdout(buf):
            code = ce.main(['--tree', ROOT, '--lines', 'big106', 'kernel/hardening/big106', 'R106'])
        for t in (buf.getvalue(), text):
            s = [x for x in ce.read_list(t)[0] if x.name == 'big106'][0]
            got.append([(f.path, f.sha, [r[1] for r in f.results]) for f in s.files])
        return code or (0 if got[0] == got[1] else 1), [], '%d results' % len(got[0][0][2])
    out.append(('t03', t03))
    return out


def predictions():
    """{case: (exit code, [rows that fail])}. A line: case | exit code | rows separated by " ; ", or - | what."""
    out, problems = {}, []
    for path in PRED:
        for n, line in enumerate(rb(path).decode('utf-8').split('\n'), 1):
            if not line or line.startswith('#'):
                continue
            p = line.split(' | ')
            if len(p) != 4 or p[0] in out or not re.fullmatch(r'[0-9]+', p[1]):
                problems.append('%s line %d cannot be read' % (os.path.basename(path), n))
                continue
            out[p[0]] = (int(p[1]), [] if p[2] == '-' else p[2].split(' ; '))
    return out, problems


def main():
    pred, problems = predictions()
    results = [('predictions', not problems, '; '.join(problems) or '%d cases' % len(pred))]
    tmp = tempfile.mkdtemp(prefix='test-check-examples-')
    try:
        for cid, go in cases(tmp):
            if cid not in pred:
                results.append((cid, False, 'no prediction'))
                continue
            try:
                code, failing, detail = go()
            except Exception as e:                                                  # a case that cannot run has failed
                results.append((cid, False, 'the case could not run: %s: %s' % (type(e).__name__, e)))
                continue
            ok = (code, failing) == pred[cid]
            results.append((cid, ok, 'exit %d; %s; %s' % (code, detail, ' ; '.join(failing) or 'no row fails')))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    for cid in sorted(set(pred) - {r[0] for r in results}):
        results.append((cid, False, 'predicted, not run'))
    for cid, ok, detail in results:
        print('  %-12s %s  %s' % (cid, 'ok  ' if ok else 'FAIL', detail[:400]))
    k = sum(1 for r in results if not r[1])
    print('TEST check_examples %s' % ('FAILED: %d of %d cases failed' % (k, len(results)) if k else
                                      'HELD: %d of %d cases' % (len(results), len(results))))
    return 1 if k else 0


if __name__ == '__main__':
    sys.exit(main())

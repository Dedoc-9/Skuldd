# SPDX-License-Identifier: AGPL-3.0-only
# check_examples.py: the Coq files of the tree that show something and that no folder gate compiles. The gates compile
# the folders of kernel/coq. The examples, the refutations of planted claims and the probe of kernel/hardening/, which
# THEOREMS.md counts as checked by Coq, stand outside them: each was compiled once, and its console kept. This script
# compiles them all again and checks what each must show. tools/ci/EXAMPLES.txt names them, one set a folder; a new
# folder of examples needs lines there and no change here. Written by an agent (Claude Opus 5.6), 2026-12-24 (UTC).
# Standard library only; it needs coqc and coqchk of Coq 8.20.1 and Flocq 4.2.1, so it runs in the gates' image:
#   docker run --rm --network none -v <tree>:/work:ro -w /work <image> python3 -B tools/ci/check_examples.py
#
# THE LIST. A line starting with # is a comment. The others:
#   set NAME FOLDER ROOT     a set: the folder of its files and their logical root
#   SHA256  FILE             a file of the set, from its folder. What follows, up to the next file, is about this file
#   closed NAME[:CLAIM]...   results of the file whose Print Assumptions must say "Closed under the global context"
#   four NAME[:CLAIM]...     the same, exactly the axioms of kernel/coq/gate/expected-pa-flocq4.txt
#   within NAME[:CLAIM]...   the same, no axiom but those (all, some or none)
#                            CLAIM is what the result must prove: a name seen from the file's own folder, or ~ and a
#                            name for its negation. Without it, the result must prove some proposition
#   plant PATH [before TEXT] the file is a gate's planted file, PATH from kernel/coq, byte for byte; or its part before
#                            the line that starts with TEXT
#   fails TEXT               the file holds one command after the word Fail; without that word Coq must refuse the
#                            command, at its line, with a message that holds TEXT
#   says N TEXT              the results of the set so far are N, and THEOREMS.md holds TEXT exactly once
#   skip PATH WHY            the .v files at or below PATH are not compiled here, and why
#
# ROWS, each ok or FAIL:
#   the list can be read; every .v file of the tree is on it, in a set or below a skip line
#   per set: its files are the listed bytes; its Examples and Theorems, and a command after Fail, are on the list; its
#     planted files are the gates' (and on their freeze lists); THEOREMS.md counts it so
#   the files of kernel/coq that the sets use stand on their folders' freeze lists with their present bytes, and compile
#   per set, in a fresh root: every file compiles; every result proves its claim, on the axioms its line allows; the
#     refused command is refused for its reason
#   coqchk, Coq's second checker, accepts every file of the sets and all it needs, from the compiled files: no axiom but
#     the four, nothing with a check switched off
#   planted faults, small files made here: each must be refused, by the row meant for it. So each run shows that these
#     rows can fail
# Last line: "EXAMPLES HELD: n of n rows" (exit 0) or "EXAMPLES FAILED: k of n rows failed" (exit 1). With --only the
# verdict is "EXAMPLES PARTIAL: ..." and exit 1. Exit 2: a usage error.
#
# WHAT IT DOES NOT SHOW. That an example says what its comment, or a document, says of it: the list binds the text of
# each file, and reading it is for people. That the refuted claims are the ones worth refuting. Anything about a file
# under a skip line. Coq, Flocq and the image are trusted; the files of kernel/coq are the gates' to judge.
#
# Usage: check_examples.py [--tree DIR] [--list FILE] [--jobs N] [--only SET]...
#        check_examples.py [--tree DIR] --lines NAME FOLDER ROOT    prints lines for a folder that is not on the list
#          yet, each result under "within", for a person to read, correct and add. It compiles nothing.
import concurrent.futures
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import types

sys.dont_write_bytecode = True
try:
    sys.stdout.reconfigure(encoding='utf-8', errors='replace', newline='\n')
except (AttributeError, ValueError):
    pass

NAME = 'EXAMPLES'
LIST = 'tools/ci/EXAMPLES.txt'
COQ = 'kernel/coq'
COQC, COQCHK = ['coqc'], ['coqchk']                  # the tests put stand-ins here
LIMIT, CHECKER_LIMIT = 600, 1500                     # seconds for one file, for the one run of coqchk
CLOSED = 'Closed under the global context'
FOUR = {'ClassicalDedekindReals.sig_not_dec': 'Coq.Reals.', 'ClassicalDedekindReals.sig_forall_dec': 'Coq.Reals.',
        'FunctionalExtensionality.functional_extensionality_dep': 'Coq.Logic.', 'Classical_Prop.classic': 'Coq.Logic.'}
W, P = r'[A-Za-z0-9_][A-Za-z0-9_.-]*', r"[A-Za-z_][\w']*(?:\.[A-Za-z_][\w']*)*"
PATH = r'%s(?:/%s)*' % (W, W)
RESULT = r"[A-Za-z_][\w']*(?::~?%s)?" % P
SET_LINE = re.compile(r'set ([a-z][a-z0-9-]*) (%s) (%s)' % (PATH, P))
FILE_LINE = re.compile(r'([0-9a-f]{64})  (%s\.v)' % PATH)
RULE_LINE = re.compile(r'(closed|four|within)((?: %s)+)' % RESULT)
PLANT_LINE = re.compile(r'plant (%s\.v)(?: before (\S.*))?' % PATH)
FAILS_LINE = re.compile(r'fails (\S.*)')
SAYS_LINE = re.compile(r'says (\d+) (\S.*)')
SKIP_LINE = re.compile(r'skip (%s) (\S.*)' % PATH)
FROZEN_LINE = re.compile(r'([0-9a-f]{64})  (%s)' % PATH)
RESULT_COMMAND = re.compile(r"(?:#\[[^\]]*\]\s*|(?:Local|Global|Program|Polymorphic|Monomorphic)\s+)*"
                            r"(Example|Theorem)\s+([A-Za-z_][\w']*)\s*(.*)", re.S)


class File(object):
    def __init__(self, sha, path):
        self.sha, self.path = sha, path
        self.results, self.plant, self.fails = [], None, None    # results: [(rule, name, claim or None)]


class Set(object):
    def __init__(self, name, folder, root):
        self.name, self.folder, self.root = name, folder, root
        self.files, self.says = [], []

    def module(self, f):
        return self.root + '.' + f.path[:-2].replace('/', '.')

    def count(self):
        return sum(len(f.results) for f in self.files)


def read_bytes(path):
    try:
        with open(path, 'rb') as f:
            return f.read()
    except OSError:
        return None


def sha256(b):
    return 'missing' if b is None else hashlib.sha256(b).hexdigest()


def read_list(text):
    """(sets, skips [(path, why)], what cannot be read)"""
    sets, skips, bad = [], [], []
    for n, line in enumerate(text.split('\n'), 1):
        if not line or line.startswith('#'):
            continue
        s = sets[-1] if sets else None
        f = s.files[-1] if s and s.files else None
        m = SET_LINE.fullmatch(line)
        if m:
            if any(m[1] == x.name or m[2] == x.folder or m[3] == x.root for x in sets) or m[3].split('.')[0] == 'MKF':
                bad.append('line %d: the set\'s name, folder or root is taken' % n)
            sets.append(Set(*m.groups()))
            continue
        m = SKIP_LINE.fullmatch(line)
        if m:
            skips.append((m[1], m[2]))
            continue
        m = FILE_LINE.fullmatch(line)
        if m and s:
            if any(x.path == m[2] for x in s.files):
                bad.append('line %d: %s twice' % (n, m[2]))
            s.files.append(File(m[1], m[2]))
            continue
        m = SAYS_LINE.fullmatch(line)
        if m and s:
            s.says.append((int(m[1]), m[2], s.count()))
            continue
        m = RULE_LINE.fullmatch(line)
        if m and f:
            for word in m[2].split():
                name, _, claim = word.partition(':')
                if any(name == x[1] for x in f.results):
                    bad.append('line %d: %s twice' % (n, name))
                f.results.append((m[1], name, claim or None))
            continue
        m = PLANT_LINE.fullmatch(line)
        if m and f and f.plant is None:
            f.plant = (m[1], m[2])
            continue
        m = FAILS_LINE.fullmatch(line)
        if m and f and f.fails is None:
            f.fails = m[1]
            continue
        bad.append('line %d: %s' % (n, line[:80]))
    bad += ['set %s has no file' % s.name for s in sets if not s.files]
    if not sets:
        bad.append('it names no set')
    return sets, skips, bad


# Coq's text, as far as this script reads it: comments, sentences, the libraries a file requires
def bare(text):
    """the text without its comments (nested ones too); what a string holds is kept"""
    out, depth, i, quoted = [], 0, 0, False
    while i < len(text):
        two = text[i:i + 2]
        if text[i] == '"':
            quoted = not quoted
        if not quoted and two == '(*':
            depth, i = depth + 1, i + 2
        elif not quoted and two == '*)' and depth:
            depth, i = depth - 1, i + 2
            out.append(' ')
        else:
            if not depth or text[i] == '\n':
                out.append(text[i])
            i += 1
    return ''.join(out)


def sentences(text):
    return [x.strip() for x in re.split(r'\.(?=\s|$)', bare(text)) if x.strip()]


def required(text):
    """the full names a file requires, as written"""
    out = []
    for s in sentences(text):
        m = re.fullmatch(r'(?:From\s+([\w.]+)\s+)?Require\s+(?:Import\s+|Export\s+)?(.*)', s, re.S)
        if m:
            out += [(m[1] + '.' if m[1] else '') + x for x in m[2].split()]
    return out


def result_commands(text):
    """[(name, statement)] of the file's Examples and Theorems; a command after Fail is none"""
    return [(m[2], m[3]) for m in (RESULT_COMMAND.fullmatch(s) for s in sentences(text)) if m]


def frozen(tree, folder):
    """{path: sha256s} of the freeze lists directly in kernel/coq/<folder>"""
    out = {}
    for name in ('FROZEN4.txt', 'FROZEN5.txt'):
        for line in (read_bytes(os.path.join(tree, COQ, folder, name)) or b'').decode('latin-1').split('\n'):
            m = FROZEN_LINE.fullmatch(line)
            if m:
                out.setdefault(m[2], set()).add(m[1])
    return out


def run(cmd, cwd, limit=LIMIT):
    """(exit status, all it printed); 124 for one stopped after the limit"""
    try:
        p = subprocess.run(cmd, cwd=cwd, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           timeout=limit)
        return p.returncode, p.stdout.decode('utf-8', 'replace')
    except subprocess.TimeoutExpired:
        return 124, 'stopped after %d s' % limit
    except OSError as e:
        return 127, str(e)


def short(text, n=260):
    return ' '.join(text.split())[-n:]


class Job(object):
    """One tree of sources in a fresh folder: kernel/coq's files under MKF and each set under its own root."""

    def __init__(self, work, reader, jobs):
        self.work, self.reader, self.jobs = work, reader, jobs
        self.mkf = os.path.join(work, 'mkf')
        self.flags = ['-q', '-R', self.mkf, 'MKF']
        self.where = {}                                # module: path of its source, in the fresh folder
        self.need = {}                                 # module: the modules of this tree it requires
        self.absent = []
        os.makedirs(self.mkf)

    def add_root(self, s):
        d = os.path.join(self.work, 'set-' + s.name)
        os.makedirs(d)
        self.flags += ['-R', d, s.root]
        return d

    def add(self, module, path, data):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'wb') as f:
            f.write(data)
        self.where[module] = path

    def link(self, roots):
        """fills need; a required name under one of the roots that is no file of this tree goes to absent"""
        for module, path in self.where.items():
            names = [x for x in required(read_bytes(path).decode('utf-8', 'replace')) if x.split('.')[0] in roots]
            self.need[module] = [x for x in names if x in self.where]
            self.absent += ['%s, which %s requires' % (x, module) for x in names if x not in self.where]

    def order(self, wanted):
        """the wanted modules and all they need, each after what it needs"""
        out, seen = [], set()

        def visit(m):
            if m not in seen:
                seen.add(m)
                for x in self.need.get(m, ()):
                    visit(x)
                out.append(m)
        for m in wanted:
            visit(m)
        return out

    def compile(self, wanted):
        """{module: (exit status, text, seconds)}. The pool takes the files in the order given, each after its needs,
        so the oldest file not ready waits for none, and the pool cannot come to a stand."""
        order, out = self.order(wanted), {}
        with concurrent.futures.ThreadPoolExecutor(self.jobs) as pool:
            futures = {}

            def one(m):
                bad = [x for x in self.need.get(m, ()) if futures[x].result()[0] != 0]
                if bad:
                    return 1, 'not compiled: %s did not compile' % bad[0], 0.0
                t0 = time.time()
                code, text = run(COQC + self.flags + [self.where[m]], self.work)
                return code, text, time.time() - t0
            for m in order:
                futures[m] = pool.submit(one, m)
            for m in order:
                out[m] = futures[m].result()
        return out


def failures(results, modules):
    return ['%s: exit %d: %s' % (m, results[m][0], short(results[m][1])) for m in modules if results[m][0] != 0]


def check_text(s, f, d):
    """a Coq file that uses each listed result of f as its claim and prints its assumptions, each to a file in d"""
    up = '.'.join([s.root] + f.path.split('/')[:-1])
    lines = ['Require %s.' % s.module(f)]
    for i, (_, name, claim) in enumerate(f.results):
        full = '%s.%s' % (s.module(f), name)
        if claim is None:
            lines.append('Definition p%d : Prop := ltac:(let t := type of %s in exact t).' % (i, full))
        elif claim.startswith('~'):
            lines.append('Definition p%d : Coq.Init.Logic.not %s.%s := %s.' % (i, up, claim[1:], full))
        else:
            lines.append('Definition p%d : %s.%s := %s.' % (i, up, claim, full))
        lines.append('Redirect "%s/r%d" Print Assumptions %s.' % (d, i, full))
    return '\n'.join(lines) + '\n'


def assumptions(rule, text, reader, four):
    """what is wrong with one Print Assumptions output under the rule (None: nothing)"""
    if text is None:
        return 'no output'
    if text.rstrip('\n') == CLOSED:
        return 'closed, but the list says all four axioms' if rule == 'four' else None
    ok, entries, viol = reader.read_pa_only(text, four)
    if rule == 'closed':
        return 'it rests on %s' % ', '.join(e.split(' :')[0] for e in entries) if entries else '; '.join(viol)[:200]
    if rule == 'within':
        viol = [v for v in viol if not v.startswith('expected assumption absent')]
    return '; '.join(viol)[:200] if viol else None


def check_results(job, s, four):
    """(what is wrong, how many results were read) of the set's results, each file's in a run of its own"""
    def one(k_f):
        k, f = k_f
        d = os.path.join(job.work, 'check-%s-%d' % (s.name, k))
        os.makedirs(d)
        with open(os.path.join(d, 'Check.v'), 'wb') as h:
            h.write(check_text(s, f, d).encode('utf-8'))
        code, text = run(COQC + job.flags + [os.path.join(d, 'Check.v')], d)
        if code != 0 or text.strip():
            return ['%s: exit %d: %s' % (f.path, code, short(text))]
        bad = []
        for i, (rule, name, _) in enumerate(f.results):
            b = read_bytes(os.path.join(d, 'r%d.out' % i))
            wrong = assumptions(rule, None if b is None else b.decode('utf-8', 'replace'), job.reader, four)
            if wrong:
                bad.append('%s, %s: %s' % (f.path, name, wrong))
        return bad
    with_results = [f for f in s.files if f.results]
    with concurrent.futures.ThreadPoolExecutor(job.jobs) as pool:
        return [x for bad in pool.map(one, enumerate(with_results)) for x in bad], s.count()


def check_fails(job, s, f):
    """what is wrong with the file's one refused command (None: nothing)"""
    text = read_bytes(job.where[s.module(f)]).decode('utf-8', 'replace')
    hits = [m.start() for m in re.finditer(r'^Fail (?=[A-Z])', text, re.M)]
    if len(hits) != 1:
        return 'it holds %d commands after Fail, not one' % len(hits)
    d = os.path.join(job.work, 'fails-%s-%s' % (s.name, f.path[:-2].replace('/', '.')))
    os.makedirs(d)
    path = os.path.join(d, 'WithoutFail.v')
    with open(path, 'wb') as h:
        h.write((text[:hits[0]] + text[hits[0] + len('Fail '):]).encode('utf-8'))
    code, said = run(COQC + job.flags + [path], d)
    line = text[:hits[0]].count('\n') + 1
    if code != 1 or 'WithoutFail.v", line %d, characters' % line not in said or f.fails not in ' '.join(said.split()):
        return 'line %d without Fail: exit %d: %s' % (line, code, short(said))
    return None


def check_coqchk(job, modules):
    """(what is wrong or None, seconds) of one run of the second checker over the modules and all they need"""
    t0 = time.time()
    code, text = run(COQCHK + ['-silent', '-o'] + job.flags[1:] + modules, job.work, CHECKER_LIMIT)
    known = {p + n for n, p in FOUR.items()}
    _, axioms, viol = job.reader.read_coqchk(text.replace('* Axioms: <none>', '* Axioms:'), known)
    viol = [v for v in viol if not v.startswith('axioms differ')]
    viol += ['an axiom that is not one of the four: %s' % a for a in sorted(axioms - known)]
    if code != 0:
        viol.insert(0, 'exit %d: %s' % (code, short(text)))
    return '; '.join(viol)[:600] or None, time.time() - t0


# The planted faults: (name, the row that must refuse it, words of its reason, the file's text, its lines of the list).
# Each is a set of one file, given to the functions that judge the tree's sets.
LOOP = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'
FAULTS = (
    ('a wrong number', 'compile', 'cannot unify', 'Example x : 2 + 2 = 5 := eq_refl.\n', 'closed x'),
    ('a proof left out', 'results', 'unexpected assumption', 'Example x : 0 = 1. Admitted.\n', 'within x'),
    ('an axiom too many', 'results', 'it rests on', 'Axiom a : 0 = 1. Example x : 0 = 1. Proof. exact a. Qed.\n',
     'closed x'),
    ('a statement for a proof', 'results', 'expected to have type "Prop"', 'Definition x : Prop := 0 = 1.\n',
     'closed x'),
    ('another claim proved', 'results', 'expected to have type "~ F.CLAIM"',
     'Definition CLAIM : Prop := 0 = 0. Theorem x : ~ (0 = 1). Proof. discriminate. Qed.\n', 'closed x:~F.CLAIM'),
    ('a refused command that is accepted', 'compile', 'has not failed', 'Fail Example y : 1 = 1 := eq_refl.\n',
     'fails cannot unify'),
    ('a refused command, another reason', 'fails', 'nosuch', 'Fail Example y : nosuch = 1 := eq_refl.\n',
     'fails cannot unify'),
    ('a check switched off', 'coqchk', 'loop', LOOP + 'Example x : 0 = 0 := eq_refl.\n', 'closed x'),
)


def judge(job, sets, four, rep, chk):
    """the rows that need Coq, for sets whose files are in the job; rep(row kind, set name or None, wrong, detail)"""
    results = job.compile([s.module(f) for s in sets for f in s.files])
    for s in sets:
        mods = [s.module(f) for f in s.files]
        bad = failures(results, mods)
        rep('compile', s, bad, '%d files, %.0f s' % (len(mods), sum(results[m][2] for m in mods)))
        if bad:
            continue
        if s.count():
            bad, n = check_results(job, s, four)
            rep('results', s, bad, '%d results' % n)
        for f in s.files:
            if f.fails is not None:
                wrong = check_fails(job, s, f)
                rep('fails', s, [wrong] if wrong else [], f.fails)
    mods = [s.module(f) for s in sets for f in s.files]
    if chk and not failures(results, mods):
        wrong, seconds = check_coqchk(job, mods)
        rep('coqchk', None, [wrong] if wrong else [], '%d files and all they need, no axiom but the four, %.0f s'
            % (len(mods), seconds))
    return results


def fault_row(k, work, reader, four):
    """(ok, detail) of one planted fault: refused for its reason, by the row meant for it and by no other"""
    _, want, reason, text, line = FAULTS[k]
    s = read_list('set fault kernel/fault Fault\n%s  F.v\n%s\n' % ('0' * 64, line))[0][0]
    job = Job(os.path.join(work, 'fault-%d' % k), reader, 1)
    job.add(s.module(s.files[0]), os.path.join(job.add_root(s), 'F.v'), text.encode('ascii'))
    job.link({s.root})
    seen = []
    judge(job, [s], four, lambda kind, _, bad, detail: seen.append((kind, bad)), want == 'coqchk')
    failing = [(kind, ' '.join(bad)) for kind, bad in seen if bad]
    return [kind for kind, _ in failing] == [want] and reason in failing[0][1], '; '.join(
        '%s: %s' % (kind, short(bad, 150)) for kind, bad in failing) or 'accepted'


def v_files(tree):
    out = []
    for dp, dn, fn in os.walk(tree):
        rel = os.path.relpath(dp, tree).replace(os.sep, '/')
        rel = '' if rel == '.' else rel + '/'
        dn[:] = sorted(d for d in dn if d != '.git')
        out += [rel + f for f in sorted(fn) if f.endswith('.v')]
    return out


def below(path, top):
    return path == top or path.startswith(top + '/')


def main(argv):
    tree, list_path, jobs, only, lines = '.', None, min(4, os.cpu_count() or 1), [], None
    args = list(argv)
    while args:
        a = args.pop(0)
        n = {'--tree': 1, '--list': 1, '--jobs': 1, '--only': 1, '--lines': 3}.get(a)
        if n is None or len(args) < n or a == '--jobs' and not re.fullmatch('[1-9][0-9]?', args[0]):
            print('usage: check_examples.py [--tree DIR] [--list FILE] [--jobs N] [--only SET]... '
                  '| --lines NAME FOLDER ROOT')
            return 2
        v, args = args[:n], args[n:]
        if a == '--tree':
            tree = v[0]
        elif a == '--list':
            list_path = v[0]
        elif a == '--jobs':
            jobs = int(v[0])
        elif a == '--only':
            only += v
        else:
            lines = v
    tree = os.path.abspath(tree)
    if lines:
        return print_lines(tree, *lines)
    rows, t0 = [], time.time()

    def row(name, bad, detail):
        rows.append(not bad)
        print('  %-66s %s  %s' % (name, 'FAIL' if bad else 'ok  ', '; '.join(bad[:6]) if bad else detail))
        sys.stdout.flush()

    raw = read_bytes(list_path or os.path.join(tree, LIST))
    print('check_examples.py %s, its list %s' % (sha256(read_bytes(os.path.abspath(__file__))), sha256(raw)))
    sets, skips, bad = read_list(raw.decode('utf-8', 'replace')) if raw is not None else ([], [], ['no such file'])
    row('the list can be read', bad, '%d sets, %d files, %d results' % (len(sets), sum(len(s.files) for s in sets),
                                                                       sum(s.count() for s in sets)))
    unknown = [x for x in only if x not in [s.name for s in sets]]
    if bad or unknown:
        print('%s FAILED: %s' % (NAME, 'the list cannot be read' if bad else 'no set named %s' % ', '.join(unknown)))
        return 1 if bad else 2

    # the text: every .v file has a place, and the listed files are what the list says
    present = v_files(tree)
    listed = {s.folder + '/' + f.path for s in sets for f in s.files}
    bad = ['%s is in no set and below no skip line' % x for x in present
           if x not in listed and not any(below(x, p) for p, _ in skips)]
    bad += ['%s is listed and below a skip line' % x for x in sorted(listed) if any(below(x, p) for p, _ in skips)]
    bad += ['skip %s: no .v file there' % p for p, _ in skips if not any(below(x, p) for x in present)]
    row('every .v file is compiled here or named with a reason', bad, '%d files, %d of them in the sets'
        % (len(present), len(listed)))
    if only:
        sets = [s for s in sets if s.name in only]
    data, claims = {}, (read_bytes(os.path.join(tree, 'THEOREMS.md')) or b'').decode('utf-8', 'replace')
    for s in sets:
        for f in s.files:
            data[s.name, f.path] = read_bytes(os.path.join(tree, s.folder, f.path))
        other = [f for f in s.files if sha256(data[s.name, f.path]) != f.sha]
        row('%s: its files are the listed bytes' % s.name,
            ['%s is %s' % (f.path, sha256(data[s.name, f.path])[:16]) for f in other], '%d files' % len(s.files))
        bad = []
        for f in s.files:
            text = (data[s.name, f.path] or b'').decode('utf-8', 'replace')
            bad += ['%s: %s is not on the list' % (f.path, n) for n, _ in result_commands(text)
                    if n not in [r[1] for r in f.results]]
            if f.fails is None and any(re.match(r'\W*Fail\b', x) for x in sentences(text)):
                bad.append('%s: a command after Fail, and no fails line' % f.path)
        row('%s: its Examples and Theorems are on the list' % s.name, bad, '%d results' % s.count())
        plants = [f for f in s.files if f.plant]
        if plants:
            bad = [x for x in (planted(tree, f, data[s.name, f.path]) for f in plants) if x]
            row('%s: its planted files are the gates\'' % s.name, bad, '%d files' % len(plants))
        for n, text, have in s.says:
            row('%s: THEOREMS.md counts it so' % s.name, ['the list holds %d results, not %d' % (have, n)] * (have != n)
                + ['THEOREMS.md holds "%s" %d times' % (text, claims.count(text))] * (claims.count(text) != 1), text)

    # the sources, in a fresh folder: the sets' files and the files of kernel/coq that they use
    reader = types.ModuleType('strict_read')
    exec(compile(read_bytes(os.path.join(tree, COQ, 'gate', 'strict_read.py')), 'strict_read.py', 'exec'),
         reader.__dict__)
    four = reader.expected_pa(os.path.join(tree, COQ, 'gate', 'expected-pa-flocq4.txt'))
    bad = [] if {x.split(' :')[0] for x in four} == set(FOUR) else ['the tier\'s axioms are not the four known here']
    work = tempfile.mkdtemp(prefix='examples-')
    try:
        job = Job(os.path.join(work, 'tree'), reader, jobs)
        for s in sets:
            d = job.add_root(s)
            for f in s.files:
                job.add(s.module(f), os.path.join(d, f.path), data[s.name, f.path] or b'')
        todo, lists = [read_bytes(p) for p in job.where.values()], {}
        while todo:
            for x in required(todo.pop().decode('utf-8', 'replace')):
                rel = '/'.join(x.split('.')[1:]) + '.v'
                b = read_bytes(os.path.join(tree, COQ, rel)) if x.startswith('MKF.') and x not in job.where else None
                if b is not None:
                    job.add(x, os.path.join(job.mkf, rel), b)
                    todo.append(b)
                    folder = rel.split('/')[0]
                    if folder not in lists:
                        lists[folder] = frozen(tree, folder)
                    if sha256(b) not in lists[folder].get(rel, ()):
                        bad.append('%s is not on its folder\'s freeze list with these bytes' % rel)
        job.link({'MKF'} | {s.root.split('.')[0] for s in sets})
        ours = [m for m in job.where if m.startswith('MKF.')]
        row('the files of %s that they use are on the freeze lists' % COQ, bad + job.absent, '%d files' % len(ours))
        results = job.compile(ours)
        row('the files of %s that they use compile' % COQ, failures(results, ours), '%d files, %.0f s'
            % (len(ours), sum(results[m][2] for m in ours)))
        if all(r[0] == 0 for r in results.values()):
            job.need = {m: [x for x in v if x not in results] for m, v in job.need.items()}    # those are compiled
            words = {'compile': 'every file compiles', 'results': 'every result proved, on the listed axioms',
                     'fails': 'the refused command is refused for its reason'}
            judge(job, sets, four, lambda kind, s, bad, detail: row(
                '%s: %s' % (s.name, words[kind]) if s else 'coqchk accepts them all', bad, detail), True)

        # the planted faults
        for k in range(len(FAULTS)):
            ok, detail = fault_row(k, work, reader, four)
            row('planted fault refused: %s' % FAULTS[k][0], [] if ok else [detail], detail)
    finally:
        shutil.rmtree(work, ignore_errors=True)
    n, k = len(rows), rows.count(False)
    print('time: %.0f s, %d files at once' % (time.time() - t0, jobs))
    if k:
        print('%s FAILED: %d of %d rows failed' % (NAME, k, n))
    elif only:
        print('%s PARTIAL: only %s; %d of %d rows held' % (NAME, ', '.join(only), n, n))
    else:
        print('%s HELD: %d of %d rows' % (NAME, n, n))
    return 1 if k or only else 0


def planted(tree, f, data):
    """what is wrong with a file that must be a gate's planted file, or its part before a line (None: nothing)"""
    path, before = f.plant
    b = read_bytes(os.path.join(tree, COQ, path))
    if b is None or sha256(b) not in frozen(tree, path.split('/')[0]).get(path, ()):
        return '%s: %s is not on its folder\'s freeze list with these bytes' % (f.path, path)
    if before is not None:
        at = b.find(b'\n' + before.encode('utf-8'))
        if at < 0:
            return '%s: no line of %s starts with %s' % (f.path, path, before)
        b = b[:at + 1]
    return None if data == b else '%s is not %s%s' % (f.path, path, '' if before is None else ' before ' + before)


def print_lines(tree, name, folder, root):
    d = os.path.join(tree, folder)
    files = [x[len(folder) + 1:] for x in v_files(tree) if below(x, folder)]
    if not files or not SET_LINE.fullmatch('set %s %s %s' % (name, folder, root)):
        print('usage: no .v file below %s, or a name or root that the list cannot hold' % d)
        return 2
    print('set %s %s %s' % (name, folder, root))
    for x in files:
        b = read_bytes(os.path.join(d, x))
        print('%s  %s' % (sha256(b), x))
        for n, rest in result_commands(b.decode('utf-8', 'replace')):
            m = re.fullmatch(r":\s*(~?)\s*(%s)" % P, rest.strip())
            print('within %s%s' % (n, ':%s%s.%s' % (m[1], os.path.basename(x)[:-2], m[2]) if m else ''))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

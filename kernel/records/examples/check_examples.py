#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only
"""check_examples.py: one command and one verdict for the plain examples that stand beside this file.

  python3 -B check_examples.py --docker IMAGE [--tree DIR] [--jobs N] [--only NAMES] [--why] [--each SECONDS]
                               [--memory SIZE] [--limit SECONDS]
  python3 -B check_examples.py --coqc PATH    [--tree DIR] [--jobs N] [--only NAMES] [--why] [--each SECONDS]

--docker runs this same script in one container of IMAGE, with the network off. The image needs Coq 8.20.1, Flocq 4.2.1
and Python 3 (ci/mathkernel/Dockerfile makes one). --memory and --limit are the memory and the time of the container.
--coqc uses a Coq 8.20.1 with Flocq 4.2.1 on this machine; outside the container this has not been tried. --tree is the
repository; without it, the nearest folder above this file that holds kernel/coq. --jobs is the number of Coq runs at
the same time, --each the time of one of them. --only takes one statement by its name, for example FLOOR32, or several
with commas. --why adds Coq's reason to each refusal.

An example file Ex_<NAME>.v holds a proposition EX_<NAME>, "the statement implies these facts", and a theorem
ex_<NAME> of it. Beside the example files stand EXAMPLES.md, the page for readers; plants.json, the wrong statements
and the wrong numbers; Numbers.v, small lemmas; console-1.txt, the output of a whole run; and SHA256.txt, the
sha256 of every file but itself and the console. After a change, in this folder:
sha256sum *.v *.json *.md *.py > SHA256.txt

Coq is given the statement files of kernel/coq that THEOREMS.md lists, the definition files that they import, and the
files beside this one. No other .v file of the tree is used. A file of kernel/coq that holds a proof is refused, and so
is one whose sha256 stands in no FROZEN list of its folder. Beside this file only Numbers.v may help. Each statement
file needs an example file, or a reason in plants.json. SHA256.txt must name each file as it is, and EXAMPLES.md must
say how many facts and rows a whole run holds, so that none is lost unseen. All this is looked at with --only too. The
rows:

  a  the theorem rests on the four axioms of Coq's standard library that THEOREMS.md names, or on none
  b  the theorem's type is EX_<NAME>, EX_<NAME> begins with the closing proposition of the statement, no further
     condition stands in the facts (or plants.json says why), each named number is written with numbers only, and every
     lemma and theorem of the file is used further down (a leftover one could be refused in the place of a fact) or
     named in plants.json, and then row a asks for its axioms too
  c  each part of the statement in turn, each line of a part that has several, and each of the two directions of an
     "exactly when" is made to say nothing ("P or True" stands in its place): the example file must be refused. A
     part that is only used as a condition is made impossible instead ("P and False"); plants.json names these parts
  d  each wrong statement of plants.json (a wrong rounding rule, a lost sign, a smaller range) is put in the place of
     the right one: the example file must be refused
  e  two controls: with an unchanged copy of the statement the example file is accepted, and with one wrong number in
     its facts it is refused
  f  where a statement is about a function: Coq is told the type of the function, or of a step of it, and nothing else,
     and the statement is kept. The example file must be accepted, and Coq must name what was hidden among the things
     that it takes on trust. So the facts come from the statement, not from running that function. (CRQ_NOWRAP and
     CRQL_LIMB say that a function gives what crq gives. There crq is not hidden, and Coq runs it)

A refusal counts only if Coq reads the changed statement without an error and then reports an error inside the example
file that is not a slip of the pen or of the set-up (syntax, a missing file, files that do not fit together, no time or
memory left). The last line is EXAMPLES HELD or EXAMPLES FAILED; the exit code is 0 or 1.

What a pass does not show: it is not the proof of a statement, and it does not test a program. A refusal says that the
derivation in the example file, as it is written, does not go through with the changed statement. It does not say that
the facts have no other proof, nor that they are false under the changed statement: a statement that says the same in
another order is refused too, and so may be a smaller range that still holds every fact. A condition can be written in
ways that this script does not see ("not A, or B"), and a fact can be true without the statement: read the facts. No
program reads the comments or compares EXAMPLES.md with the facts.
Standard library only.
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import traceback
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
COQ, FLOCQ = '8.20.1', '40201'
AXIOMS = {'ClassicalDedekindReals.sig_not_dec', 'ClassicalDedekindReals.sig_forall_dec',
          'FunctionalExtensionality.functional_extensionality_dep', 'Classical_Prop.classic'}
# Declare Scope only names a set of notations (mulhi128/PC_W32_Contract.v has one); every other Declare is refused.
PROOF_WORDS = re.compile(r'\b(Lemma|Theorem|Corollary|Proposition|Fact|Remark|Property|Example|Goal|Proof|Qed|Defined|'
                         r'Save|Admitted|Obligations?|Instance|Axioms?|Parameters?|Conjectures?|Hypothes[ie]s|'
                         r'Variables?|Declare(?!\s+Scope\b))\b')
AXIOM_WORDS = re.compile(r'\b(Axioms?|Parameters?|Conjectures?|Hypothes[ie]s|Variables?|Context|Admitted|admit|'
                         r'give_up|Unset|bypass_check|Primitive|Symbols?|Rewrite\s+Rules?|Declare|Load|Redirect)\b')
HELPERS = {'Numbers'}
CONDITION = re.compile(r'->|\b(forall|all|impl)\b')
DEFINES = re.compile(r'\b(?:Definition|Let|(?:Co)?Fixpoint|Function|(?:Co)?Inductive|Variant|Record|Structure|Class|'
                     r"Ltac)\s+([\w']+)")
NUMBER_TYPES = {'R', 'Z', 'N', 'nat', 'b64'}
NUMBER_WORDS = {'bpow', 'radix2', 'B754_finite', 'B754_zero', 'B754_infinity', 'B754_nan', 'true', 'false', 'eq_refl'}
NO_REFUSAL = re.compile(r'Syntax error|Lexer|physical path|locate library|was not found|inconsistent assumptions|'
                        r'Compiled library|Cannot load|No such file|out of memory|Stack overflow|Timeout|Anomaly', re.I)


class Refused(Exception):
    """The run cannot go on; the message goes into the last line."""


# --- reading Coq files ----------------------------------------------------------------------------------------------

def blank(text, strings=True):
    """The text with its comments (and strings) replaced by spaces; every other character keeps its place."""
    out, i, depth = [], 0, 0
    while i < len(text):
        two = text[i:i + 2]
        if two == '(*' or (depth and two == '*)'):
            depth += 1 if two == '(*' else -1
            out.append('  ')
            i += 2
        elif text[i] == '"':
            end = text.find('"', i + 1)
            end = len(text) if end < 0 else end + 1
            piece = text[i:end]
            out.append(re.sub(r'[^\n]', ' ', piece) if depth or strings else piece)
            i = end
        else:
            out.append(text[i] if not depth or text[i] == '\n' else ' ')
            i += 1
    return ''.join(out)


def imports(text):
    """The full names of the files that a Coq file requires."""
    names = []
    for sentence in re.split(r'\.(?=\s|$)', blank(text)):
        m = re.match(r'\s*(?:From\s+([\w.]+)\s+)?Require\s+(?:Import\s+|Export\s+)?([\w.\s]+)$', sentence)
        if m:
            names += [(m.group(1) + '.' if m.group(1) else '') + n for n in m.group(2).split()]
        elif re.search(r'\bRequire\b', sentence):
            raise Refused('a Require that is not read: "%s"' % squeeze(sentence))
    return names


def propositions(text):
    """(name, start of the body, end of the body) for each definition of a proposition."""
    found = re.finditer(r"\bDefinition\s+([\w']+)((?:(?!:=).)*?):\s*Prop\s*:=(.*?)\.(?=\s|$)", blank(text), re.S)
    return [(m.group(1), m.start(3), m.end(3)) for m in found]


def outside(t, a, b, pattern):
    """The places in t[a:b], outside all brackets, where the pattern matches."""
    depth, i, hits = 0, a, []
    while i < b:
        if t[i] in '([{':
            depth += 1
        elif t[i] in ')]}':
            depth -= 1
        elif depth == 0:
            m = pattern.match(t, i, b)
            if m and (not m.group()[0].isalpha() or i == 0 or not (t[i - 1].isalnum() or t[i - 1] in "_'.")):
                hits.append((i, m.group()))
                i = m.end()
                continue
        i += 1
    return hits


BINDER = re.compile(r'(forall|exists|let|fun|if|match)\b')
SIGN = re.compile(r'<->|->|\\/|/\\')


def closing(t, a):
    """The place of the bracket that closes the one at t[a]."""
    depth = 0
    for i in range(a, len(t)):
        depth += (t[i] in '([{') - (t[i] in ')]}')
        if depth == 0:
            return i
    return -1


def lines_of(t, a, b):
    """The lines of a proposition t[a:b]: its conclusion, behind all "forall" and all conditions, cut at each "and"."""
    while a < b and t[a].isspace():
        a += 1
    while a < b and t[b - 1].isspace():
        b -= 1
    if t[a] == '(' and closing(t, a) == b - 1:
        return lines_of(t, a + 1, b - 1)
    m = BINDER.match(t, a, b)
    if m and m.group() in ('forall', 'exists'):
        return lines_of(t, outside(t, a, b, re.compile(','))[0][0] + 1, b)
    if m and m.group() == 'let':
        inner = outside(t, a, b, re.compile(r'in\b'))
        return lines_of(t, inner[0][0] + 2, b) if inner else [(a, b)]
    if m:
        return [(a, b)]
    binders = outside(t, a, b, BINDER)
    signs = outside(t, a, binders[0][0] if binders else b, SIGN)
    for place, sign in signs:
        if sign == '->':
            return lines_of(t, place + 2, b)
    if any(sign != '/\\' for _, sign in signs) or not signs:
        return [(a, b)]
    cuts = [a] + [place + 2 for place, _ in signs]
    ends = [place for place, _ in signs] + [b]
    return [line for x, y in zip(cuts, ends) for line in lines_of(t, x, y)]


def essence(error):
    """Coq's error text without the hypotheses that may stand in front of it."""
    m = re.search(r'^(The|Unable|Cannot|Illegal|Not|No|Nothing|Found|Tactic|Impossible|Wrong|Abstracting|Expected|'
                  r'Attempt|This|Unbound|Anomaly|Syntax|Ltac|In nested)\b', error, re.M)
    return error[m.start():] if m and error.startswith('In environment') else error


def squeeze(text, width=72):
    """One line of plain characters, cut at the width."""
    text = ' '.join(text.split()).encode('ascii', 'replace').decode()
    return text if len(text) <= width else text[:width - 4].rstrip() + ' ...'


# --- the tree and the example files ---------------------------------------------------------------------------------

def read(path):
    with open(path, encoding='utf-8', newline='') as f:
        return f.read().replace('\r\n', '\n')


def sha256(text):
    return hashlib.sha256(text.encode('utf-8')).hexdigest()


def proved_table(tree):
    """THEOREMS.md's table: {statement file: [its closing propositions]}, files as 'folder/File'."""
    table = {}
    for row in read(os.path.join(tree, 'THEOREMS.md')).split('\n'):
        cells = row.split(' | ')
        if not re.match(r'\| `\w+`$', cells[0]) or len(cells) < 4:
            continue
        home = None
        for name in re.findall(r'`([\w.]+)`', cells[1]):
            if '.' in name:
                if name.count('.') != 2:
                    raise Refused('THEOREMS.md: %s is not folder.File.NAME' % name)
                folder, file, name = name.split('.')
                home = folder + '/' + file
            table.setdefault(home, []).append(name)
    if not table:
        raise Refused('THEOREMS.md has no table of proved statements')
    return table


class Sources:
    """The Coq files that may be used. A key is 'MKF/folder/File' (tree) or 'Examples/File' (beside this script)."""

    def __init__(self, tree):
        self.tree, self.text, self.needs = tree, {}, {}
        self.table = proved_table(tree)
        for file in self.table:
            self.add('MKF/' + file, 'THEOREMS.md')
        self.allowed = set(self.text)

    def add(self, key, asked_by):
        """Reads a file of the tree, and the files that it imports."""
        if key in self.text:
            return
        path = os.path.join(self.tree, 'kernel', 'coq', *key.split('/')[1:]) + '.v'
        if not os.path.isfile(path):
            raise Refused('%s names %s.v, which is not in kernel/coq' % (asked_by, key[4:]))
        text = read(path)
        word = PROOF_WORDS.search(blank(text))
        if word:
            raise Refused('%s.v holds "%s": a file with proofs is not used' % (key[4:], word.group()))
        self.text[key], self.needs[key] = text, []
        for name in imports(text):
            if name.startswith('MKF.'):
                self.add(name.replace('.', '/'), key[4:] + '.v')
                self.needs[key].append(name.replace('.', '/'))
            elif not name.startswith(('Coq.', 'Flocq.')):
                raise Refused('%s.v imports %s' % (key[4:], name))

    def frozen(self, key):
        """Does a FROZEN list of its own folder name this file of the tree as it is?"""
        home = os.path.join(self.tree, 'kernel', 'coq', key.split('/')[1])
        own = sha256(self.text[key])
        return any(own in read(os.path.join(home, f)) for f in os.listdir(home) if re.match(r'FROZEN\d*\.txt$', f))

    def unlisted(self):
        """The statement files of the tree that THEOREMS.md's table does not name."""
        coq = os.path.join(self.tree, 'kernel', 'coq')
        found = [d + '/' + f[:-2] for d in sorted(os.listdir(coq)) if os.path.isdir(os.path.join(coq, d))
                 for f in sorted(os.listdir(os.path.join(coq, d))) if f.endswith('_Statement.v')]
        return [f for f in found if f not in self.table]

    def add_example(self, name):
        """Reads a file beside this script. It may import a statement file, a file that one of these imports, and
        other files beside this script."""
        key = 'Examples/' + name
        if key in self.text:
            return key
        path = os.path.join(HERE, name + '.v')
        if not os.path.isfile(path):
            raise Refused('%s.v is not there' % name)
        text = read(path)
        word = AXIOM_WORDS.search(blank(text))
        if word:
            raise Refused('%s.v holds the word "%s"' % (name, word.group()))
        word = re.search(r'\b(Notation|Infix|Coercion|Defined)\b|[^\x00-\x7f]', blank(text))
        if word:
            raise Refused('%s.v holds %s: it can hide what a fact says' % (name, ascii(word.group())))
        self.text[key], self.needs[key] = text, []
        for item in imports(text):
            if item.startswith('Examples.'):
                if item[9:] not in HELPERS:
                    raise Refused('%s.v imports %s: beside the examples only %s.v may help'
                                  % (name, item, '.v, '.join(sorted(HELPERS))))
                self.needs[key].append(self.add_example(item.split('.', 1)[1]))
            elif item.startswith('MKF.'):
                if item.replace('.', '/') not in self.allowed:
                    raise Refused('%s.v imports %s, which is neither a statement file of THEOREMS.md nor a file that '
                                  'one of them imports' % (name, item))
                self.needs[key].append(item.replace('.', '/'))
            elif not item.startswith(('Coq.', 'Flocq.')):
                raise Refused('%s.v imports %s' % (name, item))
        return key

    def order(self, keys):
        """The keys and all that they need, each file after the files that it needs."""
        done = []

        def visit(key):
            if key not in done:
                for need in self.needs[key]:
                    visit(need)
                if key not in done:
                    done.append(key)
        for key in keys:
            visit(key)
        return done


class Pair:
    """A proposition EX_<NAME> of an example file, its conditions, and the statement file that they come from."""

    def __init__(self, sources, key, name, body):
        self.name = name
        self.premises = []
        while True:
            m = re.match(r'\s*([\w.]+)\s*->', body)
            if not m:
                break
            self.premises.append(m.group(1))
            body = body[m.end():]
        if not self.premises:
            raise Refused('EX_%s does not begin with a statement' % name)
        homes = [k for k in sources.needs[key] if k[4:] in sources.table and
                 self.premises[0] in [p[0] for p in propositions(sources.text[k])]]
        if len(homes) != 1:
            raise Refused('EX_%s begins with %s, which no statement file of THEOREMS.md that it imports defines'
                          % (name, self.premises[0]))
        self.home, self.facts = homes[0], body
        text = sources.text[self.home]
        inside = {n: text[a:b] for n, a, b in propositions(text)}
        closing_ones = sources.table[self.home[4:]]
        self.full, self.is_closing, self.extra = [], False, []
        for premise in self.premises:
            if premise in inside:
                self.full.append(self.home.replace('/', '.') + '.' + premise)
                self.is_closing = self.is_closing or premise in closing_ones
            elif any(re.match(r'\s*%s\s*->' % re.escape(premise), blank(inside[p]))
                     for p in self.premises if p in inside):
                owners = [k for k in sources.order([self.home]) if re.search(
                    r'\bDefinition\s+%s\s*:\s*Prop\b' % re.escape(premise), blank(sources.text[k]))]
                self.full.append(owners[0].replace('/', '.') + '.' + premise)
                self.extra.append(premise)
            else:
                raise Refused('EX_%s has the condition %s, which is not in the statement' % (name, premise))


class Example:
    def __init__(self, sources, name):
        self.file = name
        self.key = sources.add_example(name)
        text = blank(sources.text[self.key])
        self.pairs = [Pair(sources, self.key, n[3:], text[a:b])
                      for n, a, b in propositions(text) if n.startswith('EX_')]
        theorems = re.findall(r"\bTheorem\s+ex_([\w']+)\s*:\s*EX_([\w']+)\s*\.", text)
        if not self.pairs or sorted(theorems) != sorted((p.name, p.name) for p in self.pairs):
            raise Refused('%s.v needs a theorem ex_X : EX_X for each definition EX_X' % name)
        if not any(p.is_closing for p in self.pairs):
            raise Refused('%s.v rests on no closing proposition of THEOREMS.md' % name)
        self.name = [p.name for p in self.pairs if p.is_closing][0]
        self.homes = sorted({p.home for p in self.pairs})
        named = re.finditer(r"\b(?:Theorem|Lemma|Fact|Remark|Corollary|Proposition|Property|Example)\s+([\w']+)", text)
        asked = re.sub(r"\bPrint\s+Assumptions\s[^.]*\.", lambda m: ' ' * len(m.group()), text)
        self.unused = [m.group(1) for m in named if m.group(1)[3:] not in [p.name for p in self.pairs]
                       and not re.search(r"(?<![\w'.])%s(?![\w'])" % re.escape(m.group(1)), asked[m.end():])]
        near = '\n'.join(blank(sources.text[k]) for k in sources.order([self.key]) if k.startswith('Examples/'))
        self.conditions = [p.name for p in self.pairs if self.has_condition(near, p.facts)]
        numbers = set()
        for m in re.finditer(r"\bDefinition\s+([\w']+)\s*:\s*([\w.]+)\s*:=(.*?)\.(?=\s|$)", text, re.S):
            if m.group(2) in NUMBER_TYPES:
                body = re.sub(r'%\w+|\b0x[0-9A-Fa-f]+|\b\d+', ' ', m.group(3))
                strange = set(re.findall(r"[A-Za-z_][\w'.]*", body)) - NUMBER_WORDS - numbers
                if strange:
                    raise Refused('%s.v: the number %s is written with %s'
                                  % (name, m.group(1), ', '.join(sorted(strange))))
                numbers.add(m.group(1))

    @staticmethod
    def has_condition(text, facts):
        """Does a condition stand in the facts, or in a definition of the example files that they use?"""
        own, seen, todo = {}, set(), [facts]
        for sentence in re.split(r'\.(?=\s|$)', text):
            m = DEFINES.search(sentence)
            if m:
                own[m.group(1)] = own.get(m.group(1), '') + ' ' + sentence.partition(':=')[2]
        while todo:
            piece = todo.pop()
            if CONDITION.search(piece):
                return True
            for n in own:
                if n not in seen and re.search(r"(?<![\w'])%s(?![\w'])" % re.escape(n), piece):
                    seen.add(n)
                    todo.append(own[n])
        return False


# --- running Coq ----------------------------------------------------------------------------------------------------

class Coq:
    def __init__(self, coqc, sources, work, limit):
        self.coqc, self.sources, self.work, self.limit = coqc, sources, work, limit
        self.base = os.path.join(work, 'base')

    def compile(self, folder, key):
        """Compiles one file. The answer: '' and Coq's output, or what went wrong and Coq's reason."""
        try:
            p = subprocess.run([self.coqc, '-q', '-noglob', '-w', 'none', '-R', 'MKF', 'MKF', '-R', 'Examples',
                                'Examples', key + '.v'], cwd=folder, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                               stdin=subprocess.DEVNULL, timeout=self.limit)
        except subprocess.TimeoutExpired:
            return 'no answer in %d seconds' % self.limit, ''
        out = p.stdout.decode('utf-8', 'replace')
        if p.returncode == 0:
            return '', out
        if p.returncode < 0 or p.returncode > 128:
            return 'Coq was stopped before it answered (no memory left?)', ''
        m = re.search(r'File "([^"]*)", line (\d+), characters [\d-]+:\s*\nError:?\s*(.*)', out, re.S)
        if not m:
            return 'Coq failed without naming a line', squeeze(out, 300)
        reason = squeeze(essence(m.group(3)), 300)
        if NO_REFUSAL.search(reason) or os.path.normpath(m.group(1)).replace('\\', '/') != key + '.v':
            return 'an error that is not a refusal', reason
        return 'refused at line %s' % m.group(2), reason

    def put(self, folder, key, text):
        path = os.path.join(folder, *key.split('/')) + '.v'
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'w', encoding='utf-8', newline='\n') as f:
            f.write(text)

    def build(self, keys, pool):
        """Compiles the unchanged files, each after the files that it needs. The answer: {key: (what went wrong, Coq's
        reason)}."""
        started = {}

        def one(key):
            for need in self.sources.needs[key]:
                result, reason = started[need].result()
                if result:
                    return result if ' did not compile' in result else '%s.v did not compile, %s' % (
                        need.split('/', 1)[1], result), reason
            return self.compile(self.base, key)
        order = self.sources.order(keys)
        for key in order:
            self.put(self.base, key, self.sources.text[key])
        for key in order:
            started[key] = pool.submit(one, key)
        return {key: started[key].result() for key in order}

    def try_example(self, example, changed, unknown=()):
        """Compiles the example file in a folder of its own, with the changed texts {key: text} in place of the right
        ones. Files that depend on a changed one are compiled again; the others are taken from the first run. The
        answer: 'accepted' or what went wrong, and Coq's reason. If unknown names functions, 'accepted' also means that
        Coq names them as axioms."""
        folder = tempfile.mkdtemp(prefix='try-', dir=self.work)
        try:
            again = set()
            for key in self.sources.order([example.key]):
                if key in changed or key == example.key or again & set(self.sources.needs[key]):
                    again.add(key)
                    self.put(folder, key, changed.get(key, self.sources.text[key]))
                    result, reason = self.compile(folder, key)
                    if result:
                        return result if key == example.key else '%s.v did not compile, %s' % (
                            key.split('/', 1)[1], result), reason
                    if key == example.key:
                        named = {name.split('.')[-1] for answer in axioms_of(reason) for name in answer}
                        lost = [name for name in unknown if name not in named]
                        return 'Coq does not name %s as an axiom' % ', '.join(lost) if lost else 'accepted', ''
                else:
                    target = os.path.join(folder, *key.split('/')) + '.vo'
                    os.makedirs(os.path.dirname(target), exist_ok=True)
                    source = os.path.join(self.base, *key.split('/')) + '.vo'
                    try:
                        os.link(source, target)
                    except OSError:
                        shutil.copyfile(source, target)
        finally:
            shutil.rmtree(folder, ignore_errors=True)

    def ask(self, name, text):
        """Compiles a small file that asks Coq something about compiled files."""
        key = 'Examples/' + name
        self.put(self.base, key, text)
        return self.compile(self.base, key)


# --- the rows -------------------------------------------------------------------------------------------------------

def replace_once(text, start, end, old, new, where):
    """The text with one passage replaced. The passage must stand exactly once in text[start:end]."""
    pattern = re.compile(r'\s+'.join(re.escape(word) for word in old.split()))
    hits = list(pattern.finditer(text, start, end))
    if len(hits) != 1:
        raise Refused('plants.json: "%s" stands %d times in %s' % (squeeze(old), len(hits), where))
    return text[:hits[0].start()] + new + text[hits[0].end():]


def apply_changes(text, changes, where):
    """Each change is [part, old, new]; an empty part is the whole file."""
    for part, old, new in changes:
        spans = [(a, b) for n, a, b in propositions(text) if n == part] if part else [(0, len(text))]
        if len(spans) != 1:
            raise Refused('plants.json: %s has no part %s' % (where, part))
        text = replace_once(text, spans[0][0], spans[0][1] + 1, old, new, part or where)
    return text


def without_functions(sources, example, entry):
    """The changed texts {key: text} in which each function of the entry is only a name with a type."""
    changed, used = {}, sources.order([example.key])

    def text_of(file):
        if 'MKF/' + file[:-2] not in used:
            raise Refused('plants.json: %s.v does not rest on %s' % (example.file, file))
        return changed.get('MKF/' + file[:-2], sources.text['MKF/' + file[:-2]])
    for file, name, kind in entry['functions']:
        text = text_of(file)
        found = list(re.finditer(r'\bDefinition\s+%s\b' % re.escape(name), blank(text)))
        if len(found) != 1:
            raise Refused('plants.json: %s defines %s %d times' % (file, name, len(found)))
        changed['MKF/' + file[:-2]] = '%sParameter %s : %s.\nDefinition old_%s%s' % (
            text[:found[0].start()], name, kind, name, text[found[0].end():])
    for file, old, new in entry.get('changes', []):
        text = text_of(file)
        changed['MKF/' + file[:-2]] = replace_once(text, 0, len(text), old, new, file)
    return changed


def statement_rows(sources, example, plants):
    """(letter, what is done, {key: changed text}, what must happen, the functions that are taken away) for the rows
    c, d, e and f of one example file."""
    rows = []
    for home in example.homes:
        text, file = sources.text[home], home[4:] + '.v'
        plain, shown = blank(text), blank(text, strings=False)
        parts = propositions(text)
        names = [n for n, _, _ in parts]
        conditions = plants['conditions'].get(file, {})
        for name in conditions:
            if name not in names:
                raise Refused('plants.json: %s has no part %s' % (file, name))
        for name, a, b in parts:
            if name in sources.table[home[4:]]:
                for x, y in lines_of(plain, a, b):
                    if plain[x:y].strip() in conditions:
                        raise Refused('plants.json: %s is a part of %s, not a condition' % (plain[x:y].strip(), name))
        for name, a, b in parts:
            if name in conditions:
                rows.append(('c', '%s, a condition, can never be met' % name,
                             {home: '%s ((%s) /\\ False)%s' % (text[:a], text[a:b], text[b:])}, 'refused'))
                continue
            rows.append(('c', '%s says nothing' % name,
                         {home: '%s ((%s) \\/ True)%s' % (text[:a], text[a:b], text[b:])}, 'refused'))
            lines = lines_of(plain, a, b)
            for number, (x, y) in enumerate(lines, 1):
                line = name if len(lines) == 1 else '%s, line %d of %d' % (name, number, len(lines))
                if len(lines) > 1 and plain[x:y].strip() not in names:
                    rows.append(('c', '%s, says nothing: %s' % (line, squeeze(shown[x:y])),
                                 {home: '%s((%s) \\/ True)%s' % (text[:x], text[x:y], text[y:])}, 'refused'))
                both = [place for place, sign in outside(plain, x, y, SIGN) if sign == '<->']
                if len(both) == 1 and not outside(plain, x, both[0], BINDER):
                    left, right = text[x:both[0]].strip(), text[both[0] + 3:y].strip()
                    there, back = '((%s) -> (%s))' % (left, right), '((%s) -> (%s))' % (right, left)
                    for way, two in (('left to right', (there, '(%s \\/ True)' % back)),
                                     ('right to left', ('(%s \\/ True)' % there, back))):
                        rows.append(('c', '%s, holds from %s only: %s' % (line, way, squeeze(shown[x:y])),
                                     {home: '%s(%s /\\ %s)%s' % ((text[:x],) + two + (text[y:],))}, 'refused'))
        for w in plants['other_lines']:
            if w['statement'] == file:
                rows.append(('c', w['says'], {home: apply_changes(text, w['changes'], file)}, 'refused'))
        wrong = [w for w in plants['wrong_statements'] if w['statement'] == file]
        if not wrong:
            rows.append(('d', 'plants.json holds no wrong statement for ' + file, None, 'refused'))
        for w in wrong:
            rows.append(('d', w['says'], {home: apply_changes(text, w['changes'], file)}, 'refused'))
        rows.append(('e', 'unchanged copy of ' + file, {home: text}, 'accepted'))
    numbers = [w for w in plants['wrong_numbers'] if w['example'] == example.file + '.v']
    if not numbers:
        rows.append(('e', 'plants.json holds no wrong number for %s.v' % example.file, None, 'refused'))
    for w in numbers:
        text = apply_changes(sources.text[example.key], w['changes'], example.file + '.v')
        rows.append(('e', 'wrong number: ' + w['says'], {example.key: text}, 'refused'))
    rows = [row + ((),) for row in rows]
    for entry in plants['unknown_functions']:
        if example.file + '.v' in entry['examples']:
            names = [name for _, name, _ in entry['functions']]
            says = names[0] if len(names) == 1 else ', '.join(names[:-1]) + ' and ' + names[-1]
            rows.append(('f', 'Coq knows only the type%s of %s' % ('s' * (len(names) > 1), says),
                         without_functions(sources, example, entry), 'accepted', names))
    return rows


def whole_run(examples, changes):
    """What all example files hold: the facts, cut at each "and", and the rows of each letter."""
    pairs = [p for e in examples for p in e.pairs]
    letters = [letter for e in examples for letter, *_ in changes[e.file]]
    count = {'a': len(pairs) + sum(len(e.others) for e in examples), 'b': len(pairs)}
    count.update((letter, letters.count(letter)) for letter in letters)
    return '%d facts, %d rows (%s)' % (sum(len(lines_of(p.facts, 0, len(p.facts))) for p in pairs), sum(count.values()),
                                       ', '.join('%s %d' % (k, count[k]) for k in sorted(count)))


def question(example):
    """A Coq file that asks for the axioms and the type of each theorem of a compiled example file."""
    lines = ['Require Examples.%s.' % example.file]
    for pair in example.pairs:
        there = 'Examples.%s.' % example.file
        lines += ['Print Assumptions %sex_%s.' % (there, pair.name),
                  'Definition type_of_%s : %sEX_%s := %sex_%s.' % (pair.name, there, pair.name, there, pair.name),
                  'Goal exists facts : Prop, %sEX_%s = (%s -> facts).' % (there, pair.name, ' -> '.join(pair.full)),
                  'Proof. eexists. unfold %sEX_%s. reflexivity. Qed.' % (there, pair.name)]
    lines += ['Print Assumptions Examples.%s.%s.' % (example.file, name) for name in example.others]
    return '\n'.join(lines) + '\n'


def axioms_of(output):
    """The answers to Print Assumptions, in order: a set of names for each theorem."""
    answers = []
    for line in output.split('\n'):
        if line.startswith('Closed under the global context'):
            answers.append(set())
        elif line.startswith('Axioms:'):
            answers.append(set())
        elif answers and line.strip() and not line[0].isspace() and not line.startswith('Fetching opaque proofs'):
            m = re.match(r"([A-Za-z_][\w.']*)\s*(:|$)", line)
            answers[-1].add(m.group(1) if m else line.strip())
    return answers


def first_rows(coq, example):
    """The rows a and b of one example file: (letter, name, what was found, held or not)."""
    result, output = coq.ask('Ask_' + example.file, question(example))
    answers = axioms_of(output)
    rows = []
    for number, name in enumerate(example.others, len(example.pairs)):
        found = answers[number] if number < len(answers) else {'no answer to Print Assumptions'}
        rows.append(('a', name, 'a theorem beside the example: rests on ' + (', '.join(sorted(found)) or 'no axiom'),
                     not found - AXIOMS))
    for number, pair in enumerate(example.pairs):
        found = answers[number] if number < len(answers) else None
        if found is None:
            rows.append(('a', pair.name, 'no answer to Print Assumptions', False))
        elif found - AXIOMS:
            rows.append(('a', pair.name, 'rests on ' + ', '.join(sorted(found - AXIOMS)), False))
        else:
            rows.append(('a', pair.name, 'rests on no axiom' if not found else 'rests on %s and on no other axiom'
                         % ('the four axioms' if found == AXIOMS else ', '.join(sorted(found))),
                         True))
        note = ''
        if not pair.is_closing:
            note = ' (%s is not in the table of THEOREMS.md)' % pair.premises[0]
        if pair.extra:
            note += ' (the statement itself is under the condition %s)' % ', '.join(pair.extra)
        what = 'the theorem says: %s -> the facts%s' % (' -> '.join(pair.premises), note)
        if result:
            what = 'the type is not as it must be: %s (%s)' % (result, output)
        elif example.unused:
            what += '; but nothing uses the lemma ' + ', '.join(example.unused)
        hidden = pair.name in example.conditions
        if hidden:
            what += '; "->" or "forall" stands in the facts: ' + (example.why or 'plants.json does not say why')
        rows.append(('b', pair.name, what, not result and not example.unused and not (hidden and not example.why)))
    return rows


def versions(coq):
    """Refuses to go on with another Coq or another Flocq."""
    p = subprocess.run([coq.coqc, '--print-version'], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                       stdin=subprocess.DEVNULL)
    coq_version = (p.stdout.decode('utf-8', 'replace').split() or ['none'])[0]
    result, out = coq.ask('Ask_version', 'From Coq Require Import NArith.\nFrom Flocq Require Import Version.\n'
                                         'Eval compute in Flocq_version.\n')
    flocq = (re.findall(r'=\s*(\d+)', out) or ['none'])[0]
    if coq_version != COQ or result or flocq != FLOCQ:
        raise Refused('Coq %s and Flocq 4.2.1 (%s) are needed; the answers were %s and %s'
                      % (COQ, FLOCQ, squeeze(coq_version, 20), result + ' ' + squeeze(out) if result else flocq))


def check(args, tree, work):
    with open(os.path.join(HERE, 'plants.json'), encoding='utf-8') as f:
        plants = json.load(f)
    sources = Sources(tree)
    names = sorted(f[:-2] for f in os.listdir(HERE) if f.startswith('Ex_') and f.endswith('.v'))
    examples = [Example(sources, n) for n in names]
    for e in examples:
        e.others = sorted(plants['other_theorems'].get(e.file + '.v', {}))
        if set(e.others) - set(e.unused):
            raise Refused('plants.json: %s.v has no theorem %s that nothing uses' % (e.file, ', '.join(e.others)))
        e.unused = [n for n in e.unused if n not in e.others]
        e.why = plants['facts_with_condition'].get(e.file + '.v')
    covered = {home for e in examples for home in e.homes}
    known = {e.file + '.v' for e in examples}
    files = {k[4:] + '.v' for k in covered}
    for w in plants['wrong_statements'] + plants['other_lines']:
        if w['statement'] not in files:
            raise Refused('plants.json: no example file for %s' % w['statement'])
    with_f = {name for entry in plants['unknown_functions'] for name in entry['examples']}
    for name in [w['example'] for w in plants['wrong_numbers']] + sorted(with_f) + sorted(plants['without_function']):
        if name not in known:
            raise Refused('plants.json: there is no %s' % name)
    changes = {e.file: statement_rows(sources, e, plants) for e in examples}
    whole = whole_run(examples, changes)
    used = sorted(k for k in sources.text if k.startswith('MKF/'))
    listed = ''.join('%s  kernel/coq/%s.v\n' % (sha256(sources.text[k]), k[4:]) for k in used)
    print('Coq %s, Flocq 4.2.1. %d example files for %d of the %d statement files of THEOREMS.md: %s.'
          % (COQ, len(examples), len(covered), len(sources.table), whole))
    print('Files of kernel/coq in use: %d; the sha256 of their list, sorted and as sha256sum prints it, is\n%s'
          % (len(used), sha256(listed)))
    rows = held = 0
    letters = {}

    def row(letter, name, what, good):
        nonlocal rows, held
        rows, held = rows + 1, held + bool(good)
        letters[letter] = letters.get(letter, 0) + 1
        print('%-6s  %s  %-28s  %s' % ('HELD' if good else 'FAILED', letter, name, what), flush=True)

    sums = re.findall(r'^([0-9a-f]{64}) [ *](.+)$', read(os.path.join(HERE, 'SHA256.txt')), re.M)
    told = {name: own for own, name in sums}
    for name in sorted(set(os.listdir(HERE)) | set(told)):
        path = os.path.join(HERE, name)
        own = sha256(read(path)) if os.path.isfile(path) else 'not there'
        if name != 'SHA256.txt' and not re.match(r'console-\d+\.txt$', name) and told.get(name) != own:
            row('-', name, 'SHA256.txt does not name this file as it is', False)
        elif name.endswith('.v') and not name.startswith('Ex_') and name[:-2] not in HELPERS:
            row('-', name, 'neither an example file nor one that may help', False)
    if whole not in ' '.join(read(os.path.join(HERE, 'EXAMPLES.md')).split()):
        row('-', 'EXAMPLES.md', 'does not say what a whole run holds: ' + whole, False)
    for key in used:
        if not sources.frozen(key):
            row('-', key[4:], 'no FROZEN list of its folder names this file as it is', False)
    for name in sorted(known - with_f - set(plants['without_function'])):
        row('-', name, 'neither a row f nor a reason in plants.json', False)
    for file in sorted((set(sources.table) | set(sources.unlisted())) - {k[4:] for k in covered}):
        reason = plants['without_example'].get(file + '.v')
        print('No example file for %s.v%s' % (file, ': ' + reason if reason else ''))
        if not reason:
            row('-', file, 'neither an example file nor a reason in plants.json', False)
    for name in sorted(known - with_f):
        print('No row f for %s: %s' % (name, plants['without_function'].get(name, 'plants.json does not say why')))
    if args.only:
        wanted = args.only.split(',')
        named = {n: e for e in examples for n in [p.name for p in e.pairs] + [e.file]}
        for name in wanted:
            if name not in named:
                raise Refused('no example file for ' + name)
        examples = [e for e in examples if e in [named[name] for name in wanted]]
    coq = Coq(args.coqc, sources, work, args.each)
    versions(coq)
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        broken = coq.build([e.key for e in examples], pool)
        todo = []
        for e in examples:
            if broken[e.key][0]:
                todo.append((e, None, None))
                continue
            todo.append((e, pool.submit(first_rows, coq, e),
                         [(letter, what, must, pool.submit(coq.try_example, e, changed, unknown) if changed else None)
                          for letter, what, changed, must, unknown in changes[e.file]]))
        for e, first, others in todo:
            if first is None:
                result, reason = broken[e.key]
                row('-', e.name, '%s.v does not compile: %s%s' % (e.file, result, ' (%s)' % reason if reason else ''),
                    False)
                continue
            for letter, name, what, good in first.result():
                row(letter, name, what, good)
            for letter, what, must, job in others:
                got, reason = job.result() if job else ('nothing to try', '')
                good = got.startswith(must)
                reason = squeeze(reason, 120) if good and args.why else '' if good else reason
                row(letter, e.name, '%s: %s%s' % (what, got, ' (%s)' % reason if reason else ''), good)
    only = ' (only %s)' % args.only if args.only else ''
    print('Rows: ' + ', '.join('%s %d' % (k, letters[k]) for k in sorted(letters)))
    if rows and held == rows:
        print('EXAMPLES HELD: %d of %d rows%s' % (held, rows, only))
        return 0
    print('EXAMPLES FAILED: %d of %d rows%s' % (rows - held, rows, only))
    return 1


def in_container(args, tree):
    """Runs this script in one container, with the tree's statement files and this folder read only."""
    coq = os.path.join(tree, 'kernel', 'coq')
    theorems = os.path.join(tree, 'THEOREMS.md')
    command = ['docker', 'run', '--rm', '--network', 'none', '--memory', args.memory]
    for setting in ('PYTHONSAFEPATH=1', 'PYTHONUTF8=1', 'PYTHONHASHSEED=0', 'PYTHONDONTWRITEBYTECODE=1'):
        command += ['-e', setting]
    for outer, inner in ((coq, '/tree/kernel/coq'), (theorems, '/tree/THEOREMS.md'), (HERE, '/examples')):
        command += ['-v', '%s:%s:ro' % (outer, inner)]
    command += [args.docker, 'timeout', str(args.limit), 'python3', '-B', '/examples/check_examples.py',
                '--tree', '/tree', '--coqc', 'coqc', '--jobs', str(args.jobs), '--each', str(args.each)]
    if args.only:
        command += ['--only', args.only]
    if args.why:
        command += ['--why']
    code = subprocess.run(command, stdin=subprocess.DEVNULL).returncode
    if code == 124:
        print('EXAMPLES FAILED: the container was stopped after %d seconds (see --limit)' % args.limit)
    elif code not in (0, 1):
        print('EXAMPLES FAILED: the container ended with the exit code %d' % code)
    return 0 if code == 0 else 1


def main():
    p = argparse.ArgumentParser(description='Checks the plain examples beside this file. See the text at its top.')
    way = p.add_mutually_exclusive_group(required=True)
    way.add_argument('--docker', metavar='IMAGE')
    way.add_argument('--coqc', metavar='PATH')
    p.add_argument('--tree', metavar='DIR')
    p.add_argument('--jobs', type=int, default=4, metavar='N')
    p.add_argument('--only', metavar='NAMES')
    p.add_argument('--why', action='store_true', help="adds Coq's reason to each refusal")
    p.add_argument('--memory', default='4g', metavar='SIZE', help='the memory limit of the container')
    p.add_argument('--limit', type=int, default=3600, metavar='SECONDS', help='the time limit of the container')
    p.add_argument('--each', type=int, default=300, metavar='SECONDS', help='the time limit of one Coq run')
    args = p.parse_args()
    work = None
    try:
        tree = args.tree
        if tree is None:
            tree = HERE
            while not os.path.isdir(os.path.join(tree, 'kernel', 'coq')):
                if os.path.dirname(tree) == tree:
                    raise Refused('no folder above this file holds kernel/coq; give --tree DIR')
                tree = os.path.dirname(tree)
        tree = os.path.abspath(tree)
        if args.docker:
            return in_container(args, tree)
        work = tempfile.mkdtemp(prefix='examples-')
        return check(args, tree, work)
    except Refused as e:
        print('EXAMPLES FAILED: %s' % e)
        return 1
    except FileNotFoundError as e:
        print('EXAMPLES FAILED: %s is not there' % os.path.basename(e.filename or 'a program'))
        return 1
    except Exception as e:
        traceback.print_exc()
        sys.stderr.flush()
        print('EXAMPLES FAILED: %s: %s' % (type(e).__name__, e))
        return 1
    finally:
        if work:
            shutil.rmtree(work, ignore_errors=True)


if __name__ == '__main__':
    sys.exit(main())

# SPDX-License-Identifier: AGPL-3.0-only
# tools/ci/tests/test_check_manifests.py: tools/check_manifests.py held on honest trees and seen to fail on each of its
# plants. The script's own plants run on the real tree, which is honest; these small trees each hold one fault.
# Standard library only (Python 3.12 or later). It writes only in a temporary folder, which it removes, and starts
# Python only there (tools/ci/read_audit.py does not judge a process started in a run's temporary folder).
#
#   python3 -B tools/ci/tests/test_check_manifests.py
#
# Each case is a tree of its own: a few files, the four manifests that list them, PROVENANCE.md with the manifests'
# sha256, and CHANGES-AFTER-IMPORT.md, which lists one added file. H: honest forms. R: a change that the list, a reason
# or a manifest does not account for. S: a tree that is not what the list says it is now (a file gone, older bytes, a
# file that only a sentence lists). L: a row that a reader sees and a script could miss, or the other way round.
# D: folders with a build folder's name in other places. U: usage errors and inputs that cannot be read. Held to
# tools/ci/tests/PREDICTIONS-check_manifests.txt, -2.txt and -3.txt (each frozen before the first run of its cases):
# "<case> | <outcome> | <rows that fail, or -> | <the output holds, or -> | <it does not hold, or -> | <what>".
#   HELD    exit 0, the last line "MANIFESTS RECONCILED: n of n rows", no row fails
#   RED     exit 1, the last line "MANIFESTS NOT RECONCILED: k of n rows failed", and exactly the rows named fail
#   UNREAD  exit 1, the last line "MANIFESTS NOT RECONCILED: the tree could not be read: ..."
#   USAGE   exit 2, "usage error", and no verdict
# No case may print a traceback. The files' mutant lines ("mutant | ...") are not read here. Three rows besides:
#   rows    the honest tree's output has the script's rows, M1 to M5 and P1 to P11, each once (a plant taken out shows)
#   links   a link is read as the path it holds, whether it leads to a file or to a folder, and a pipe as empty
#           (stand-ins, the same on every system; real links too where this one lets the test make them)
#   closed  a folder that cannot be listed ends the run with UNREAD, not in silence (a stand-in too)
# What a pass shows: the script tells each planted tree from the honest ones, as predicted. What it does not show: the
# real tree (the integrity workflow runs the script on it), or a fault of a form that no case has.
# Last line: "TEST check_manifests HELD: n of n cases" (exit 0) or "TEST check_manifests FAILED: k of n cases failed"
# (exit 1); exit 2 on a usage error (this test takes no option).
import contextlib
import hashlib
import importlib.util
import io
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
TOOL = os.path.join(os.path.dirname(os.path.dirname(HERE)), 'check_manifests.py')
PRED = tuple(os.path.join(HERE, 'PREDICTIONS-check_manifests%s.txt' % n) for n in ('', '-2', '-3'))
ROWS = ['M%d' % n for n in range(1, 6)] + ['P%d' % n for n in range(1, 12)]
ENV = dict(os.environ, PYTHONHASHSEED='0', PYTHONUTF8='1', PYTHONDONTWRITEBYTECODE='1')
ROWLINE = re.compile(r'\[(PASS|FAIL)\] ([MP][0-9]+)\b')
VERDICT = re.compile(r'MANIFESTS (RECONCILED: (\d+) of (\d+) rows|NOT RECONCILED: (\d+) of (\d+) rows failed|'
                     r'NOT RECONCILED: the tree could not be read: .+)')
OUTCOMES = {'HELD': 0, 'RED': 1, 'UNREAD': 1, 'USAGE': 2}

LOG, PROV, TITLE = 'CHANGES-AFTER-IMPORT.md', 'PROVENANCE.md', '<!-- SPDX-License-Identifier: none -->\n# Changes\n\n'
FILES = {'orlog/a.txt': b'oa\n', 'orlog/rec-HOSTX.json': b'or\n', 'verdandi/a.txt': b'va\n',
         'verdandi/b.txt': b'vb\n', 'verdandi/rec-HOSTX.json': b'vr\n', 'kernel/a.txt': b'ka\n',
         'kernel/b.txt': b'kb\n', 'README.md': b'top\n', 'LICENSE': b'words\n'}
X, Y, NEW, PIN = b'x\n', b'y\n', 'docs/new.md', 'c' * 40
SECTION = '\n## Drift classification (SY-2)\n\n| File | sha256 before | sha256 after | Class |\n|---|---|---|---|\n'
ONLY, REPIN = 'SKULDD-ONLY BY RULING C2 (b)', 'RE-PIN ' + PIN


def sha(b):
    return hashlib.sha256(b).hexdigest()


def wb(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as fh:
        fh.write(data)


def row(path, before, after, *cls):
    return '| `%s` |%s\n' % (path, ''.join(' %s |' % c for c in (before, after) + cls))


def listed(path, new=X):
    """The table row of a file changed from its import bytes to new."""
    return row(path, sha(FILES[path]), sha(new))


def reason(path, cls=ONLY, before=None, after=None):
    """The classification row of a copy's file, by default changed from its import bytes to X."""
    return row(path, before or sha(FILES[path]), after or sha(X), cls)


class Trees:
    def __init__(self, tmp):
        self.tmp = tmp

    def make(self, cid, files=None, gone=(), log='', manifest=None, prov=None, rest=None):
        """The tree of one case: files laid over the honest ones, some gone, words added to the list of changes, the
        manifests and PROVENANCE.md passed through a function, and the bytes of any file last of all."""
        now = dict(FILES, **{NEW: b'new\n'})
        now.update(files or {})
        for path in gone:
            del now[path]
        own = {}
        for part in ('orlog', 'verdandi', 'kernel', 'root'):
            mine = sorted(p for p in FILES if (p.split('/')[0] if '/' in p else 'root') == part)
            text = ''.join('%s  %s\n' % (sha(FILES[p]), p) for p in mine)
            text = manifest(part, text) if manifest else text
            own[part] = now['MANIFEST.%s.txt' % part] = text.encode('utf-8')
        text = ''.join('%s %s\n' % (k, sha(v)) for k, v in own.items())
        now[PROV] = (prov(text) if prov else text).encode('utf-8')
        now[LOG] = (TITLE + '| File | sha256 before | sha256 after |\n|---|---|---|\n' + row(NEW, 'absent', sha(
            b'new\n')) + log).encode('utf-8')
        now.update(rest or {})
        root = os.path.join(self.tmp, cid)
        for path, data in now.items():
            if data is not None:
                wb(os.path.join(root, *path.split('/')), data)
        return root


def cases(t):
    """{case id: the script and the arguments of its run, every folder made in the temporary folder}."""
    with open(TOOL, 'rb') as fh:
        tool = fh.read()
    v, o, k, rec = 'verdandi/a.txt', 'orlog/a.txt', 'kernel/a.txt', 'verdandi/rec-HOSTX.json'
    late = row(v, sha(FILES[v]), sha(Y), ONLY)                      # a later row, giving bytes the file does not have
    given = {v: X}
    n = 'kernel/n.txt'
    crlf = t.make('H10', given, log=SECTION + reason(v))
    with open(os.path.join(crlf, LOG), 'rb') as fh:
        data = fh.read()
    wb(os.path.join(crlf, LOG), data.replace(b'\n', b'\r\n'))

    def manifest(part, line):
        return lambda name, text: text + line if name == part else text
    made = {
        'H01': t.make('H01'),
        'H02': t.make('H02', {k: X}, log=listed(k)),
        'H03': t.make('H03', given, log=SECTION + reason(v)),
        'H04': t.make('H04', gone=[o], log=SECTION + reason(o, after='removed')),
        'H05': t.make('H05', gone=[rec], log=SECTION + row('verdandi/rec-<host>.json', sha(FILES[rec]), 'removed',
                                                           ONLY)),
        'H06': t.make('H06', given, log=SECTION + reason(v, REPIN)),
        'H07': t.make('H07', gone=[v], log=SECTION + reason(v, REPIN, after='removed')),
        'H08': t.make('H08', {'orlog/n.txt': X}, log=SECTION + row('orlog/n.txt', 'absent', sha(X), REPIN)),
        'H09': t.make('H09', {v: X, o: X}, log=SECTION + reason(v, 'SENT BACK Verdandi patch 0001-x.patch') + reason(
            o, 'SENT BACK Orlog pull request #12')),
        'H10': crlf,
        'H11': t.make('H11', {p: X for p in (
            '.git/x', 'kernel/gate/__pycache__/x.pyc', 'kernel/coq/libcache/x', 'kernel/coq/bits/out4/x',
            'kernel/coq/bits/out5/x', 'orlog/build/x', 'verdandi/t/out5/x')}),
        'H12': t.make('H12', {'.git': b'gitdir: elsewhere\n'}),
        'H13': t.make('H13', {k: Y}, log=listed(k) + row(k, sha(X), sha(Y))),
        'H14': t.make('H14', {k: X}, log=listed(k).replace(' ', '')),
        'H15': t.make('H15', given, log=SECTION + reason(v) + '\n# Another part\n\n| a | b |\n|---|---|\n| c | d |\n'),
        'H16': t.make('H16', gone=[rec], log=SECTION + row('verdandi/rec-<host>.json', sha(FILES[rec]), 'removed',
                                                           REPIN)),
        'H17': t.make('H17', {'tools/check_manifests.py': tool}, log=row('tools/check_manifests.py', 'absent',
                                                                         sha(tool))),
        'H18': t.make('H18', {'__pycache__/x.pyc': X}),
        'H19': t.make('H19', log=row(PROV, sha(X), sha(Y))),
        'H20': t.make('H20', {k: Y}, log=listed(k) + row(k, sha(X), sha(Y)).replace('` |', '` (again) |')),
        'H21': t.make('H21', {n: X}, log=row(n, 'absent', '`%s`' % sha(X))),
        'H22': t.make('H22', log='\nIt went from 12 --> 34.\n'),
        'R01': t.make('R01', {k: X}),
        'R02': t.make('R02', {k: X}, log=row(k, 'absent', sha(X))),
        'R03': t.make('R03', {k: X}, log=row(k, sha(FILES[k]), 'removed')),
        'R04': t.make('R04', gone=[k]),
        'R05': t.make('R05', {n: X}),
        'R06': t.make('R06', {n: X}, log='`%s`\n%s\n' % (n, sha(X))),
        'R07': t.make('R07', {n: X}, log=row(n, 'absent', sha(X)).replace('`', '')),
        'R08': t.make('R08', given, log=listed(v)),
        'R09': t.make('R09', {o: X}, log=listed(o)),
        'R10': t.make('R10', {'verdandi/n.txt': X}, log=row('verdandi/n.txt', 'absent', sha(X))),
        'R11': t.make('R11', gone=[v], log=row(v, sha(FILES[v]), 'removed')),
        'R12': t.make('R12', given, log=listed(v) + SECTION + reason(v, before=sha(Y))),
        'R13': t.make('R13', given, log=listed(v) + SECTION + reason(v, after=sha(Y))),
        'R14': t.make('R14', given, log=SECTION + reason(v) + late),
        'R15': t.make('R15', given, log=SECTION.replace('Drift classification', 'Another') + reason(v)),
        'R16': t.make('R16', given, log=SECTION + reason(v, ONLY + ' maybe')),
        'R17': t.make('R17', log=SECTION + '| `%s` | x | y |\n' % v),
        'R18': t.make('R18', given, log=SECTION + reason(v, 'SENT BACK Orlog pull request #12')),
        'R19': t.make('R19', {rec: X}, log=listed(rec) + SECTION + row('verdandi/rec-<host>.json', sha(FILES[rec]),
                                                                       sha(X), ONLY)),
        'R20': t.make('R20', manifest=manifest('kernel', 'a' * 63 + '  kernel/x\n')),
        'R21': t.make('R21', manifest=manifest('kernel', 'a' * 64 + ' kernel/x\n')),
        'R22': t.make('R22', manifest=manifest('kernel', 'a' * 64 + '  \n')),
        'R23': t.make('R23', manifest=lambda name, text: text + text if name == 'root' else text),
        'R24': t.make('R24', prov=lambda text: text.replace(text.split()[1], 'f' * 64)),
        'R25': t.make('R25', manifest=lambda name, text: text[:64].upper() + text[64:] if name == 'root' else text),
        'R26': t.make('R26', given, log=SECTION + reason(v) + reason(v, REPIN, after=sha(FILES[v]))),
        'S01': t.make('S01', gone=[NEW]),
        'S02': t.make('S02', log=listed(k)),
        'S03': t.make('S03', {n: X}, log=row(n, 'absent', sha(X)) + row(n, sha(X), sha(Y))),
        'S04': t.make('S04', {k: X}, log='`%s` went from %s to %s.\n' % (k, sha(FILES[k]), sha(X))),
        'S05': t.make('S05', {n: X}, log='\n<!-- %s -->\n' % row(n, 'absent', sha(X)).rstrip('\n')),
        'S06': t.make('S06', log=row(k, sha(FILES[k]), 'removed')),
        'S07': t.make('S07', gone=[k], log=listed(k)),
        'S08': t.make('S08', gone=[rec]),
        'S09': t.make('S09', gone=['orlog/rec-HOSTX.json']),
        'S10': t.make('S10', {n: X}, log='\nThe file `%s` has the sha256 %s.\n' % (n, sha(X))),
        'S11': t.make('S11', {k: X}, log=listed(k) + row(k, sha(X), sha(Y)).replace('` |', '` (again) |')),
        'S12': t.make('S12', {k: X}, log=row(k, sha(FILES[k]), sha(Y))[:-1] + ' <!-- | %s | -->\n' % sha(X)),
        'L01': t.make('L01', given, log='\n<!--\n' + SECTION + reason(v) + '-->\n'),
        'L02': t.make('L02', given, log=SECTION + '\n```\n' + reason(v) + '```\n'),
        'L03': t.make('L03', given, log=SECTION + reason(v) + ' ' + late),
        'L04': t.make('L04', given, log=SECTION + reason(v) + late[2:]),
        'L05': t.make('L05', given, log=SECTION + reason(v) + '\n## Another section\n\n ' + SECTION.lstrip() + late),
        'L06': t.make('L06', log=SECTION + '\n### More\n\n| `%s` | x | y |\n' % v),
        'L07': t.make('L07', given, log='\nwords <!-- and more\n' + SECTION + reason(v) + '-->\n'),
        'L08': t.make('L08', given, log=SECTION + '\n~~~\n' + reason(v) + '~~~\n'),
        'D01': t.make('D01', {'docs/build/x': X}),
        'D02': t.make('D02', {'kernel/runtime/libcache/x': X}),
        'D03': t.make('D03', {'kernel/coq/bits/build/x': X}),
        'D04': t.make('D04', {'kernel/.git/config': X}),
        'D05': t.make('D05', {'.github/x': X}),
        'D06': t.make('D06', {'orlog/builder/x': X}, log=SECTION + row('orlog/builder/x', 'absent', sha(Y), ONLY)),
        'U04': t.make('U04', rest={'MANIFEST.kernel.txt': None}),
        'U05': t.make('U05', rest={LOG: None}),
        'U06': t.make('U06', rest={LOG: b'\xff\xfe\n'}),
        'U07': t.make('U07', manifest=lambda name, text: '' if name == 'root' else text),
        'U08': t.make('U08', {'docs/\u00d8rl\u01ebg.md': X}),
        'U09': t.make('U09', {p: X for p in FILES if '/' in p and not p.startswith('kernel/')}),
    }
    out = {cid: [TOOL, root] for cid, root in made.items()}
    out['H17'] = [os.path.join(made['H17'], 'tools', 'check_manifests.py')]                 # the tree it lies in
    os.makedirs(os.path.join(t.tmp, 'empty'))
    out.update({'U01': [TOOL, '--help'], 'U02': [TOOL, made['H01'], made['H01']],
                'U03': [TOOL, os.path.join(t.tmp, 'empty')]})
    return out


def predictions():
    out, text = {}, ''
    for name in PRED:
        with open(name, 'rb') as fh:
            text += fh.read().decode('utf-8') + '\n'
    for line in text.split('\n'):
        if not line.strip() or line.startswith(('#', 'mutant |')):
            continue
        parts = [x.strip() for x in line.split(' | ')]
        if len(parts) != 6 or parts[0] in out or parts[1] not in OUTCOMES:
            raise ValueError('a predictions line that is not "<case> | <outcome> | <rows> | <holds> | '
                             '<does not hold> | <what>": %r' % line[:60])
        rows = [] if parts[2] == '-' else sorted(x.strip() for x in parts[2].split(','))
        out[parts[0]] = (parts[1], rows, parts[3], parts[4])
    return out


def judge(pred, code, text):
    outcome, want, holds, lacks = pred
    lines = text.replace('\r', '').rstrip('\n').split('\n')
    failing = sorted(m.group(2) for m in (ROWLINE.match(x) for x in lines) if m and m.group(1) == 'FAIL')
    said = [m for m in (VERDICT.fullmatch(x) for x in lines) if m]
    last = VERDICT.fullmatch(lines[-1])
    bad = []
    if code != OUTCOMES[outcome]:
        bad.append('exit %s, not %d' % (code, OUTCOMES[outcome]))
    if failing != want:
        bad.append('failing rows %s, not %s' % (','.join(failing) or '-', ','.join(want) or '-'))
    if outcome == 'USAGE':
        if said or 'usage error' not in text:
            bad.append('no usage error alone')
    elif len(said) != 1 or not last:
        bad.append('no single verdict as the last line')
    elif outcome == 'HELD' and not (last.group(2) and last.group(2) == last.group(3)):
        bad.append('the verdict is not RECONCILED: n of n')
    elif outcome == 'RED' and last.group(4) != str(len(want)):
        bad.append('the verdict does not count %d row(s)' % len(want))
    elif outcome == 'UNREAD' and (last.group(2) or last.group(4)):
        bad.append('the verdict does not say that the tree could not be read')
    if holds != '-' and holds not in text:
        bad.append('the output does not hold "%s"' % holds)
    for word in ['Traceback'] + ([lacks] if lacks != '-' else []):
        if word in text:
            bad.append('the output holds "%s"' % word)
    return not bad, '; '.join(bad) or '%s%s' % (outcome, ' ' + ','.join(want) if want else '')


def load():
    spec = importlib.util.spec_from_file_location('skuldd_check_manifests', TOOL)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def links(mod, tmp):
    """(ok, detail): what the walk makes of a link to a file, a link to a folder and a pipe."""
    top = os.path.join(tmp, 'links')
    for path in ('to-file', 'to-folder/x.txt', 'pipe', 'plain.txt'):
        wb(os.path.join(top, *path.split('/')), b'bytes\n')
    islink, readlink, isfile = os.path.islink, os.readlink, os.path.isfile
    name = os.path.basename
    try:
        os.path.islink = lambda p: name(p) in ('to-file', 'to-folder') or islink(p)
        os.readlink = lambda p: 'there' if name(p) in ('to-file', 'to-folder') else readlink(p)
        os.path.isfile = lambda p: name(p) != 'pipe' and isfile(p)
        got = mod.tree_files(top)
    finally:
        os.path.islink, os.readlink, os.path.isfile = islink, readlink, isfile
    want = {'to-file': sha(b'there'), 'to-folder': sha(b'there'), 'pipe': sha(b''), 'plain.txt': sha(b'bytes\n')}
    if got != want:
        return False, 'stand-ins: %s read otherwise' % ', '.join(sorted(
            p for p in set(got) | set(want) if got.get(p) != want.get(p)))
    real = os.path.join(tmp, 'real-links')
    wb(os.path.join(real, 'folder', 'x.txt'), b'bytes\n')
    try:
        os.symlink('folder/x.txt', os.path.join(real, 'to-file'))
        os.symlink('folder', os.path.join(real, 'to-folder'), target_is_directory=True)
        os.symlink('nowhere', os.path.join(real, 'to-nothing'))
    except OSError:
        return True, 'stand-ins as they should be; this system lets no link be made here'
    want = {'folder/x.txt': sha(b'bytes\n'), 'to-file': sha(b'folder/x.txt'), 'to-folder': sha(b'folder'),
            'to-nothing': sha(b'nowhere')}
    got = {p: h for p, h in mod.tree_files(real).items()}
    return got == want, 'stand-ins and real links' + ('' if got == want else ': the real ones are read otherwise')


def closed(mod, root):
    """(ok, detail): the script's own run on a tree that has a folder nobody may list."""
    wb(os.path.join(root, 'docs', 'closed', 'x.txt'), X)
    scandir, told = os.scandir, io.StringIO()

    def scan(path='.'):
        if os.path.basename(os.fspath(path)) == 'closed':
            raise PermissionError(13, 'Permission denied', path)
        return scandir(path)
    try:
        os.scandir = scan
        with contextlib.redirect_stdout(told):
            code = mod.main([TOOL, root])
    finally:
        os.scandir = scandir
    return judge(('UNREAD', [], 'docs/closed', '-'), code, told.getvalue())


def main(argv):
    if argv:
        sys.stderr.write('test_check_manifests.py: usage error: this test takes no option\n')
        return 2
    results = []
    tmp = os.path.realpath(tempfile.mkdtemp(prefix='test-check-manifests-'))
    try:
        try:
            pred, trees = predictions(), Trees(tmp)
            defined = cases(trees)
        except (OSError, ValueError) as e:
            print('TEST check_manifests FAILED: the test could not start: %s: %s' % (type(e).__name__, e))
            return 1
        for cid in sorted(set(defined) ^ set(pred)):
            results.append((cid, False, 'no prediction' if cid in defined else 'predicted, but no such case'))
        for cid in sorted(set(defined) & set(pred)):
            env = dict(ENV, PYTHONIOENCODING='ascii') if cid == 'U08' else ENV   # U08: a console without its letters
            p = subprocess.run([sys.executable, '-B'] + defined[cid], cwd=tmp, env=env, stdin=subprocess.DEVNULL,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=600)
            text = (p.stderr + p.stdout).decode('utf-8', 'replace').replace('\r', '')
            results.append((cid,) + judge(pred[cid], p.returncode, text))
            if cid == 'H01':
                names = [m.group(2) for m in (ROWLINE.match(x) for x in text.split('\n')) if m]
                results.append(('rows', names == ROWS, ' '.join(names)))
        for name, run in (('links', lambda: links(load(), tmp)), ('closed', lambda: closed(load(), trees.make('V01')))):
            try:
                results.append((name,) + run())
            except Exception as e:  # the script raised where it should have given its verdict
                results.append((name, False, '%s: %s' % (type(e).__name__, str(e)[:80])))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    for cid, ok, detail in results:
        print('  %-6s %-4s %s' % (cid, 'ok' if ok else 'FAIL', detail))
    k = sum(1 for r in results if not r[1])
    if k:
        print('TEST check_manifests FAILED: %d of %d cases failed' % (k, len(results)))
        return 1
    print('TEST check_manifests HELD: %d of %d cases' % (len(results), len(results)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

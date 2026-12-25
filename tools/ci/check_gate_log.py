# SPDX-License-Identifier: AGPL-3.0-only
# check_gate_log.py: holds the console of one folder gate run to the anchor, to the tree it ran on, to the libraries
# CI expects, and to the closure the run wrote. It reads; it writes nothing but the --json record.
#
# THE TWO GATE FORMS (2026-12-14, the ray line's CJ-1 (a) work, on main since its pull request, #12, merged).
# A folder whose gate.json names the tier "noaxiom" is judged in the fifth form: its log is
# that of kernel/coq/gate/gate5.py, its freeze list FROZEN5.txt, its outputs out5/, its verdict word GATE5, and its
# identity row "identity: Print Assumptions is exactly the closed line  ok  Closed under the global context" with
# gate/expected-pa-noaxiom.txt listing no axiom. Every other folder is judged in the fourth form, exactly as before:
# every name, row and line below that says gate4, GATE4, FROZEN4 or out4 says gate5, GATE5, FROZEN5 or out5 for a
# fifth-form folder (FORMS below). Row 2 counts the header and verdict lines of either form, so a log holding both
# forms' lines fails there; rows 3 and 6 accept only the folder's own form. The form is chosen by the tree's
# gate.json, which row 13 holds to the anchored freeze list of that form.
#
#   python3 -B tools/ci/check_gate_log.py --log F --folder f --anchor HEX --root R --expected-libs F [--json OUT]
#
# --log is the output of `kernel/coq/gate/gate4.py <f> --recheck` as tee wrote it, or a saved CI job log. A byte-order
# mark, a GitHub timestamp at the start of a line and a CR before LF are removed. Only the lines from the gate's header
# ("gate4.py <sha256> judges <f> ...") to its verdict line are judged. --root is the repository root; the folder is
# kernel/coq/<f>, <f> a folder name as the inventory finds them ([a-z][a-z0-9_]*; so are gate.json's "deps", or the
# gate.json is not read). --anchor is the owner's sha256 of kernel/coq/<f>/FROZEN4.txt, given from outside the tree.
#
# Rows, in this order (each prints ok or FAIL and why):
#   1 log: the file reads as UTF-8 text.
#   2 one gate run: exactly one header line and one verdict line, the header first.
#   3 header: it judges this folder, with the sources of its gate.json (its "deps", then itself), with --recheck, and
#     the gate4.py that ran has the sha256 of the tree's kernel/coq/gate/gate4.py.
#   4 anchor line: the gate printed the given anchor, all 64 digits.
#   5 the anchored row: "freeze list is the anchored one  ok  ANCHOR <first 16 digits>", once.
#   6 verdict: "<NAME> GATE4 HELD: n of n  [anchor <first 16 digits>]", NAME from gate.json, the two counts equal.
#   7 rows: no row ends in FAIL, there are as many rows as the verdict counts, and no line between the header and
#     the verdict is one gate4 does not print.
#   8 closure row: "N libraries by the sha256 of their files: 0 from the log, N checked in this run", the same N
#     twice. "0 from the log" is CI confirming 0: no library is believed from an earlier run's log.
#   9 library lines: exactly N lines "checked in this run: <lib> <sha256> exit 0 clean", no library twice, none
#     outside the gate's lines.
#  10 expected file: --expected-libs reads, every line a # comment or "<lib> <sha256>", no library twice.
#  11 compatibility: every library logged is in the expected file with an equal sha256. Every difference is listed.
#  12 identity row: it reports exactly as many axioms as kernel/coq/gate/expected-pa-<tier>.txt lists (counted as
#     kernel/coq/gate/strict_read.py counts them: distinct non-blank lines, whitespace normalised).
#  13 tree: the sha256 of kernel/coq/<f>/FROZEN4.txt is the anchor, and that list holds <f>/gate.json, gate/gate4.py
#     and gate/expected-pa-<tier>.txt once each, with the sha256 they have now. So what this check reads from the
#     tree (name, tier, files, deps, axiom list, gate) is what the anchor fixes.
#  14 completeness: kernel/coq/<f>/out4/Closure.out (the gate's "Print Libraries" of the identity) lists
#     MKF.<f>.<stem> for every file of gate.json "files", except the modules ROW14_OUTSIDE names for <f> (now ieee64's
#     P32_IEEE_Check and EXP32_IEEE_Check, which its identity does not load, and dxsqrt32's DXSQRT32_ModelCheck, which
#     its identity does not load either: ruling NP-3 (a), 2026-11-30), each of which this gate run's log must
#     show compiled, row "compile <f>/<stem>" ok between its header and its verdict (ruling RD-2 (a), 2026-11-23).
#     Print Libraries lists the required module itself (seen in a real out4), so the identity's own module
#     MKF.<f>.<identity> is required explicitly, whether or not gate.json "files" lists it, and is never exempt. If
#     out4 is absent this row fails: the gate writes it, so this check runs in the job that ran the gate. A test points
#     --root at a tree that holds one.
#  15 closure file: the outside (not MKF.) libraries of Closure.out are exactly the libraries logged. The gate checks
#     the closure it wrote; this row shows the library lines cover that closure, no more and no less.
#  16 planted copies: each copy of gate.json ("plants") has one row "plant <copy> refused" in the log and one line in
#     kernel/coq/PLANT-REASONS.tsv, and the printed end that this line gives is the one of the row. The gate accepts a
#     refusal when a named text stands somewhere in the output (a copy of a generated file: when it is not the
#     generator's output); this row holds the part of the output that the gate prints: the last words of the error, and
#     its line in the file where the message is short (for a copy that compiles, the first words of the answer of the
#     reader of its assumptions). The gate's folder has a random name (/tmp/gate4-XXXXXXXX): each of its eight
#     characters that stands in a row is read as *, as the list writes it (plain() below); a character outside printable
#     ASCII in a row is read as Python escapes it (\u2026 for an ellipsis), as this row prints it. The list itself must
#     be in order: printable ASCII; each line a # comment or four fields separated by a tab (folder, copy, printed end,
#     reason); no folder but a gated one; no line twice; the lines sorted by folder, then copy; no reason that is empty,
#     has fewer than five words, or is still marked PENDING, TODO, TBD or FIXME (in capitals, or as its first word in
#     any letter case). The whole list is read, so a line of another folder that is not in order fails this row too;
#     that folder's copies and printed ends are held in its own job only. The row prints every fault with its copy or
#     its line and, for a printed end that differs, both texts; of a list with a character outside printable ASCII in
#     more than twenty lines it prints that fault alone. Whether a copy's row says ok is row 7's matter. The list is on
#     no freeze list: it is a file of the CI judge (tools/ci/judge_digest.py), so a change to it is a review event.
# Then it prints LIBRARY MAP DIGEST <hex>: the sha256 of the sorted, distinct "<lib> <sha256>\n" lines logged.
#
# What a pass shows: this console is one complete --recheck run of the anchored folder by the tree's gate; every row
# passed; every outside library was checked in this run, none taken from a log; each was the file CI expects, by
# sha256; the identity has the expected number of axioms; the identity's own module and every file the folder lists
# are in its identity's closure, except the modules ROW14_OUTSIDE names, each compiled in this run (ruling RD-2 (a));
# each planted copy was refused with the printed end that the list gives, and the list holds a reason for it.
# What a pass does not show: that the console is the real output of a real run (a forged console can be made to
# pass; in CI the check reads the file tee wrote in the same job); that the image is sound (the expected file
# records what four CI image builds loaded, not that it is right); that a reason in the list is right (no program
# compares it with the printed end), or what the gate leaves out of a refusal (it prints 170 characters at most, the
# last ones of coqc's output or the first ones of the reader's answer); anything a gate row itself does not show.
#
# Output: one line per row, then the digest line, then one verdict line, GATE LOG HELD: n of n rows or GATE LOG
# FAILED: k of n rows failed. Exit 0 only if HELD, 1 if FAILED, 2 on a usage error (--json naming the log or the
# expected-libraries file, which it would overwrite, among them). A missing input is a FAIL row; so
# is a gate.json that does not parse (nested too deep included) or whose "tier" is not a plain name.
# Standard library only; Python 3.12 or later.
import argparse
import hashlib
import json
import os
import re
import sys

try:
    sys.stdout.reconfigure(encoding='utf-8', errors='replace', newline='\n')   # the same bytes on Windows as on Linux
except Exception:
    pass

SCHEMA = 'skuldd-gate-log-check/1'
TS = re.compile(r'\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{1,9}Z ')
FOLDER = re.compile(r'[a-z][a-z0-9_]*')   # the inventory's folder names
HEADER_ANY = re.compile(r'gate[45]\.py \S+ judges ')   # either form's header, counted in row 2
VERDICT_ANY = re.compile(r'(?:\S+ )?GATE[45] (?:HELD|FAILED)')   # either form's verdict, counted in row 2
# The two gate forms (see the header). The fourth is every folder's but a "noaxiom" one's.
TIER5 = 'noaxiom'
FORMS = {4: {'gate': 'gate4.py', 'frozen': 'FROZEN4.txt', 'out': 'out4', 'word': 'GATE4'},
         5: {'gate': 'gate5.py', 'frozen': 'FROZEN5.txt', 'out': 'out5', 'word': 'GATE5'}}
CLOSED = 'Closed under the global context'
IDENTITY5 = 'identity: Print Assumptions is exactly the closed line'
ROW = re.compile(r'  (\S.*?) +(ok|FAIL)(?:  (.*))?')
LIB_PREFIX = '  checked in this run: '
LIB = re.compile(r'  checked in this run: ([A-Za-z_][\w.]*) ([0-9a-f]{64}) exit (-?\d+) (clean|notclean)')
KNOWN = (re.compile(r'not anchored: no ANCHOR given'), re.compile(r'  sources judged: .*'),
         re.compile(r'  libcache/checked4\.log: \d+ lines not of the form .*'))
ANCHORED = 'freeze list is the anchored one'
CLOSURE = 'closure: every outside library passed coqchk -norec, unsafe <none>'
# a count has nine digits at most: a longer one is no count (int() refuses 4301 digits and more)
CLOSURE_COUNTS = re.compile(r'(?<!\d)(\d{1,9}) libraries by the sha256 of their files: (\d{1,9}) from the log, '
                            r'(\d{1,9}) checked in this run')
IDENTITY = 'identity: Print Assumptions is exactly the '
FROZEN_LINE = re.compile(r'([0-9a-f]{64})  ([A-Za-z0-9_][A-Za-z0-9_.+-]*(?:/[A-Za-z0-9_][A-Za-z0-9_.+-]*)*)')
CLOSURE_ENTRY = re.compile(r' +[A-Za-z_][\w.]*')
# Row 14 (ruling RD-2 (a), 2026-11-23): the only own modules allowed outside the identity's Closure.out, per folder,
# each only when this gate run's log holds its row "compile <folder>/<stem>" with ok. A name added here is a judge
# change, reviewed as one; it moves MK_ANCHOR_CI. Each value is a frozenset of whole stems (a set display, so a lost
# comma cannot turn a value into one string matched by substring).
ROW14_OUTSIDE = {'ieee64': frozenset({'P32_IEEE_Check', 'EXP32_IEEE_Check'}),
                 'dxsqrt32': frozenset({'DXSQRT32_ModelCheck'})}
EXPECTED_LINE = re.compile(r'([A-Za-z_][\w.]*) ([0-9a-f]{64})')
V_FILE = re.compile(r'[A-Za-z_]\w*\.v')
# Row 16: the list of what the gates print for their planted copies, and why each copy is refused.
REASONS = 'PLANT-REASONS.tsv'
PLANT = re.compile(r'plant (.*) refused')
NOT_PLAIN = re.compile(rb'[^\t -~]')   # a byte that the list may not hold (its lines are split at LF first)
MANY = 20   # lines with such a byte: with more, the file has another encoding or line end and is read no further
# The mark of a reason still to be written: in capitals, or as the first word ("there are pending proofs" is none).
OPEN = re.compile(r'(?:^\W*(?i:(pending|todo|tbd|fixme))|\b(PENDING|TODO|TBD|FIXME))\b')
FEWEST = 5   # words of a reason: a shorter text ("?", "see above") keeps a place free and gives no reason

NAMES4 = (
    'log: read as UTF-8 text',
    'log: one gate4 run, its header before its verdict',
    "header: this folder and sources, --recheck, the tree's gate4",
    'anchor line: the given anchor, all 64 digits',
    'freeze list is the anchored one: ok, ANCHOR <16>',
    'verdict: <NAME> GATE4 HELD: n of n [anchor <16>]',
    'every gate row ok, as many as the verdict, no other line',
    'closure row: N libraries, 0 from the log, N checked',
    'library lines: N, each exit 0 clean, none twice',
    'expected-libraries file: read, one hash per library',
    'every library logged is expected, with the expected hash',
    'identity row: as many axioms as expected-pa-<tier> lists',
    "tree: FROZEN4 is the anchor's; gate.json, gate4, PA as listed",
    'out4/Closure.out: every own module of the folder',
    'out4/Closure.out: its outside libraries are those logged',
    'each planted copy refused as PLANT-REASONS.tsv lists',
)
NAMES5 = tuple(n.replace('gate4', 'gate5').replace('GATE4', 'GATE5').replace('FROZEN4', 'FROZEN5')
               .replace('out4', 'out5') for n in NAMES4[:11]) + (
    'identity row: the closed line, expected-pa-noaxiom lists none',) + tuple(
    n.replace('gate4', 'gate5').replace('GATE4', 'GATE5').replace('FROZEN4', 'FROZEN5').replace('out4', 'out5')
    for n in NAMES4[12:])
NAMES = NAMES4   # the fourth form's names; a run judging a fifth-form folder prints NAMES5


def read_bytes(path):
    try:
        with open(path, 'rb') as f:
            return f.read()
    except (OSError, ValueError):   # ValueError: a path holding a NUL character
        return None


def sha(b):
    return hashlib.sha256(b).hexdigest()


def same_file(p, q):
    try:
        return os.path.samefile(p, q)
    except (OSError, ValueError):
        return False


def short(items, k=6):
    items = list(items)
    return ', '.join(items[:k]) + ('' if len(items) <= k else ' and %d more' % (len(items) - k))


def load_cfg(path):
    """The folder's gate.json: (cfg, '') or (None, why)."""
    b = read_bytes(path)
    if b is None:
        return None, 'gate.json cannot be read'
    try:
        c = json.loads(b.decode('utf-8'))
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        return None, 'gate.json does not parse: %s' % str(e)[:80]
    if not isinstance(c, dict):
        return None, 'gate.json is not an object'
    for k in ('name', 'tier', 'identity'):
        if not isinstance(c.get(k), str) or not c[k]:
            return None, 'gate.json has no "%s"' % k
    if not re.fullmatch(r'[A-Za-z0-9_]+', c['tier']):
        return None, 'gate.json "tier" is not a plain name (letters, digits, underscore)'
    files, deps = c.get('files'), c.get('deps', [])
    if not isinstance(files, list) or not files or not all(isinstance(f, str) and V_FILE.fullmatch(f) for f in files):
        return None, 'gate.json "files" is not a list of plain .v names'
    if not isinstance(deps, list) or not all(isinstance(d, str) and FOLDER.fullmatch(d) for d in deps):
        return None, 'gate.json "deps" is not a list of folder names'
    return c, ''


def plain(det, copy, form):
    """The detail of a planted copy's row with each character of the gate's random folder name written as *.

    The gate works in tempfile.mkdtemp(prefix='gate4-', dir='/tmp') (gate5.py: 'gate5-'): after the prefix stand eight
    characters of a-z, 0-9 and _, other ones in every run. The copy stands in plant/<copy>/ of that folder. The row
    ends with the last 170 characters of coqc's output, after "<module> exit <n>: ": where they start inside the
    folder's path, the name (or what is left of it) stands before the first /plant/<copy>/ and after no blank."""
    det = re.sub('(?<=/tmp/gate%d-)[a-z0-9_]{8}(?=/)' % form, '*' * 8, det)
    m = re.match(r'(\S+ exit \S+: [^ "]*?)([a-z0-9_]{1,8})(/plant/%s/.*)' % re.escape(copy), det)
    return m.group(1) + '*' * len(m.group(2)) + m.group(3) if m else det


def quoted(t):
    """t in double quotes, a character outside printable ASCII as Python escapes it."""
    return '"%s"' % ''.join(c if ' ' <= c <= '~' else ascii(c)[1:-1] for c in t)


def read_reasons(b):
    """PLANT-REASONS.tsv, given its bytes: ({(folder, copy): printed end}, [its faults]); (None, [why]) when it cannot
    be read as a list. A byte that it may not hold is a fault and is read on as ?, so one run names the others too."""
    if b is None:
        return None, ['kernel/coq/%s cannot be read' % REASONS]
    lines, out, bad, last = b.split(b'\n'), {}, [], None
    if lines[-1] == b'':
        lines.pop()
    odd = [str(n) for n, x in enumerate(lines, 1) if NOT_PLAIN.search(x)]
    if odd:
        bad.append('a character outside printable ASCII in line %s of the list%s' % (
            odd[0], ' and in %d more: %s' % (len(odd) - 1, short(odd[1:])) if odd[1:] else ''))
    if len(odd) > MANY:
        return None, bad
    for n, x in enumerate(lines, 1):
        if x.startswith(b'#'):
            continue
        f = NOT_PLAIN.sub(b'?', x).decode('ascii').split('\t')
        if len(f) != 4:
            bad.append('%d field%s, not 4, in line %d of the list%s' % (
                len(f), '' if len(f) == 1 else 's', n, ' (%s/%s)' % (f[0], f[1]) if len(f) > 1 else ''))
            continue
        key, who = (f[0], f[1]), '%s/%s' % (f[0], f[1])
        if key in out:
            bad.append('%s: stands twice in the list (line %d)' % (who, n))
        elif last is not None and key < last:
            bad.append('%s: out of order in the list (line %d)' % (who, n))
        words, mark = len(f[3].split()), OPEN.search(f[3])
        if not words:
            bad.append('%s: no reason in the list (line %d)' % (who, n))
        elif mark:
            bad.append('%s: the reason is still %s (line %d)' % (who, mark.group(mark.lastindex).upper(), n))
        elif words < FEWEST:
            bad.append('%s: a reason of %d word%s, fewer than %d (line %d)' % (
                who, words, '' if words == 1 else 's', FEWEST, n))
        out.setdefault(key, f[2])
        last = key
    return out, bad


def main():
    ap = argparse.ArgumentParser(prog='check_gate_log.py', allow_abbrev=False, add_help=False,
                                 description='Check one folder gate log (see the header).')
    ap.add_argument('--log', required=True)
    ap.add_argument('--folder', required=True)
    ap.add_argument('--anchor', required=True)
    ap.add_argument('--root', required=True)
    ap.add_argument('--expected-libs', required=True)
    ap.add_argument('--json')
    a = ap.parse_args()
    if not FOLDER.fullmatch(a.folder):
        ap.error('--folder must be a folder name under kernel/coq (a lower-case letter, then lower-case letters, '
                 'digits or underscores)')
    if not re.fullmatch(r'[0-9a-f]{64}', a.anchor):
        ap.error('--anchor must be exactly 64 lower-case hex digits')
    if a.json and not os.path.isdir(os.path.dirname(os.path.abspath(a.json))):
        ap.error('--json: the folder of %s does not exist' % a.json)
    if a.json and any(same_file(a.json, p) for p in (a.log, a.expected_libs)):
        ap.error('--json names an input file, which it would overwrite')
    F, A, A16 = a.folder, a.anchor, a.anchor[:16]
    coq = os.path.join(a.root, 'kernel', 'coq')
    rows = []

    # The tree's inputs: gate.json, the form's gate, the expected axioms, its freeze list, its Closure.out.
    cfg, cfg_why = load_cfg(os.path.join(coq, F, 'gate.json'))
    form = 5 if cfg and cfg['tier'] == TIER5 else 4
    FM = FORMS[form]
    names = NAMES5 if form == 5 else NAMES4
    GW, GP, FZ, OUT = FM['word'], FM['gate'], FM['frozen'], FM['out']
    HEADER = re.compile(re.escape(GP) + r' ([0-9a-f]{64}) judges (\S+) \(identity (\S+); sources of ([^)]*)\) '
                        r'in (.*?)(  --recheck)?')
    VERDICT_COUNTS = re.compile(GW + r' (?:HELD|FAILED): (\d{1,9}) of (\d{1,9})(?!\d)')

    def rep(ok, detail):
        rows.append((names[len(rows)], bool(ok), detail))

    gate4 = read_bytes(os.path.join(coq, 'gate', GP))
    epa_rel = 'gate/expected-pa-%s.txt' % cfg['tier'] if cfg else None
    epa = read_bytes(os.path.join(coq, *epa_rel.split('/'))) if cfg else None

    # 1. the log
    logb = read_bytes(a.log)
    text, why = None, 'cannot be read'
    if logb is not None:
        try:
            text = logb.decode('utf-8')
        except UnicodeDecodeError as e:
            why = 'not UTF-8 at byte %d' % e.start
    lines, stamped = [], 0
    if text is not None:
        if text.startswith('\ufeff'):
            text = text[1:]
        raw = text.split('\n')
        if raw and raw[-1] == '':
            raw.pop()
        for line in raw:
            if line.endswith('\r'):
                line = line[:-1]
            m = TS.match(line)
            if m:
                line, stamped = line[m.end():], stamped + 1
            lines.append(line)
    rep(text is not None, '%d lines, %d GitHub timestamps removed' % (len(lines), stamped) if text is not None else why)

    # 2. one gate run: the section from the header to the first verdict after it
    heads = [i for i, x in enumerate(lines) if HEADER_ANY.match(x)]
    verds = [i for i, x in enumerate(lines) if VERDICT_ANY.match(x)]
    h0 = heads[0] if heads else None
    after = [i for i in verds if h0 is None or i > h0]
    v0 = after[0] if after else None
    one = len(heads) == 1 and len(verds) == 1 and v0 is not None
    late = '' if v0 is not None or not verds else ', no verdict after the header'
    rep(one, 'header at line %d, verdict at line %d' % (h0 + 1, v0 + 1) if one else
        '%d header lines, %d verdict lines%s' % (len(heads), len(verds), late))
    lo = h0 + 1 if h0 is not None else 0
    hi = v0 if v0 is not None else len(lines)
    body = lines[lo:hi]
    outside = lines[:lo] + lines[hi + 1:]
    rowl, libl, anch, unknown = [], [], [], []
    for x in body:
        if x.startswith(LIB_PREFIX):
            libl.append(x)
        elif x.startswith('anchor '):
            anch.append(x)
        elif any(k.fullmatch(x) for k in KNOWN):
            continue
        else:
            m = ROW.fullmatch(x)
            if m:
                rowl.append((m.group(1), m.group(2), m.group(3) or '', x))
            else:
                unknown.append(x)

    # 3. the header
    bad = []
    hm = HEADER.fullmatch(lines[h0]) if h0 is not None else None
    if h0 is None:
        bad.append('no line "%s <sha256> judges <folder> ..."' % GP)
    elif not hm:
        bad.append('the header is not in the form %s prints' % GP[:-3])
    else:
        if hm.group(2) != F:
            bad.append('it judges %s, not %s' % (hm.group(2)[:40], F))
        if cfg is None:
            bad.append(cfg_why)
        else:
            if hm.group(3) != '%s.%s' % (F, cfg['identity']):
                bad.append('identity %s, gate.json says %s.%s' % (hm.group(3)[:60], F, cfg['identity']))
            want = ', '.join([d.strip('/') for d in cfg.get('deps', [])] + [F])
            if hm.group(4) != want:
                bad.append('sources of "%s", gate.json says "%s"' % (hm.group(4)[:120], want))
        if not hm.group(6):
            bad.append('run without --recheck')
        if gate4 is None:
            bad.append('kernel/coq/gate/%s cannot be read' % GP)
        elif hm.group(1) != sha(gate4):
            bad.append('the %s that ran is %s, the tree\'s is %s' % (GP, hm.group(1)[:16], sha(gate4)[:16]))
    rep(not bad, '; '.join(bad) if bad else 'judges %s, sources of %s, --recheck, %s %s'
        % (F, hm.group(4), GP, hm.group(1)[:16]))

    # 4. the anchor line
    if len(anch) != 1:
        rep(False, '%d anchor lines between the header and the verdict' % len(anch))
    else:
        rep(anch[0] == 'anchor ' + A, 'anchor %s..., all 64 digits equal' % A16 if anch[0] == 'anchor ' + A else
            'the gate printed "%s", the given anchor is %s' % (anch[0][:80], A))

    # 5. the anchored row
    ar = [r for r in rowl if r[0] == ANCHORED]
    ok = len(ar) == 1 and re.fullmatch(r'  freeze list is the anchored one +ok  ANCHOR %s' % A16, ar[0][3])
    rep(ok, 'ANCHOR %s' % A16 if ok else '%d such rows%s' % (len(ar), '' if len(ar) != 1 else
                                                            ': "%s"' % ' '.join(ar[0][3].split())[:120]))

    # 6. the verdict line
    vline = lines[v0] if v0 is not None else None
    vc = VERDICT_COUNTS.search(vline) if vline is not None else None
    total = int(vc.group(2)) if vc else None
    if vline is None:
        rep(False, 'no verdict line after the header')
    elif cfg is None:
        rep(False, cfg_why)
    else:
        m = re.fullmatch(re.escape(cfg['name']) + r' ' + GW + r' HELD: (\d{1,9}) of (\d{1,9})  \[anchor ' + A16 +
                         r'\]', vline)
        ok = m and m.group(1) == m.group(2) and int(m.group(2)) >= 1
        rep(ok, vline if ok else '"%s" is not "%s %s HELD: n of n  [anchor %s]"' % (vline[:120], cfg['name'], GW, A16))

    # 7. every row ok, as many as the verdict counts, nothing else
    fails = [r[0] for r in rowl if r[1] == 'FAIL']
    bad = []
    if fails:
        bad.append('%d rows FAIL: %s' % (len(fails), short(fails, 4)))
    if total is None:
        bad.append('no verdict count to compare %d rows with' % len(rowl))
    elif len(rowl) != total:
        bad.append('%d rows, the verdict counts %d' % (len(rowl), total))
    if unknown:
        bad.append('%d lines %s does not print, first: "%s"' % (len(unknown), GP[:-3], unknown[0][:100]))
    rep(not bad, '; '.join(bad) if bad else '%d rows ok, none FAIL, no other line' % len(rowl))

    # 8. the closure row: CI confirms 0
    cr = [r for r in rowl if r[0] == CLOSURE]
    counts = CLOSURE_COUNTS.search(cr[0][3]) if len(cr) == 1 else None
    N, FL, M = (int(counts.group(1)), int(counts.group(2)), int(counts.group(3))) if counts else (None, None, None)
    if len(cr) != 1:
        rep(False, '%d closure rows for the outside libraries' % len(cr))
    else:
        m = re.fullmatch(r'  ' + re.escape(CLOSURE) + r' +ok  (\d{1,9}) libraries by the sha256 of their files: '
                         r'0 from the log, (\d{1,9}) checked in this run', cr[0][3])
        ok = m and m.group(1) == m.group(2) and int(m.group(1)) >= 1
        rep(ok, '%d libraries: 0 from the log, %d checked in this run' % (N, M) if ok else
            '"%s"' % ' '.join(cr[0][3].split())[:200])

    # 9. the library lines
    parsed, unread = [], []
    for x in libl:
        m = LIB.fullmatch(x)
        if m:
            parsed.append((m.group(1), m.group(2), m.group(3), m.group(4)))
        else:
            unread.append(x)
    seen, twice = set(), set()
    for p in parsed:
        (twice if p[0] in seen else seen).add(p[0])
    notclean = ['%s exit %s %s' % (p[0], p[2], p[3]) for p in parsed if p[2] != '0' or p[3] != 'clean']
    outl = [x for x in outside if x.startswith(LIB_PREFIX)]
    bad = []
    if unread:
        bad.append('%d lines not "checked in this run: <lib> <sha256> exit <n> <clean|notclean>"' % len(unread))
    if notclean:
        bad.append('%d not exit 0 clean: %s' % (len(notclean), short(notclean, 4)))
    if twice:
        bad.append('twice: %s' % short(sorted(twice)))
    if outl:
        bad.append('%d library lines outside the gate\'s lines' % len(outl))
    if N is None:
        bad.append('no closure row to count %d library lines against' % len(libl))
    elif len(libl) != N or len(libl) != M:
        bad.append('%d library lines, the closure row says %d libraries, %d checked in this run' % (len(libl), N, M))
    rep(not bad, '; '.join(bad) if bad else '%d lines, each exit 0 clean, none twice' % len(libl))

    # 10. the expected file
    eb = read_bytes(a.expected_libs)
    expected, ebad, etwice, etext = {}, [], [], None
    if eb is not None:
        try:
            etext = eb.decode('utf-8')
        except UnicodeDecodeError:
            etext = None
    if etext is not None:
        el = etext.split('\n')
        if el and el[-1] == '':
            el.pop()
        for n, x in enumerate(el, 1):
            if x == '' or x.startswith('#'):
                continue
            m = EXPECTED_LINE.fullmatch(x)
            if not m:
                ebad.append('line %d' % n)
            elif m.group(1) in expected:
                etwice.append(m.group(1))
            else:
                expected[m.group(1)] = m.group(2)
    if etext is None:
        rep(False, 'cannot be read' if eb is None else 'not UTF-8')
    else:
        bad = (['not "<lib> <sha256>": %s' % short(ebad)] if ebad else []) + \
              (['twice: %s' % short(etwice)] if etwice else []) + ([] if expected else ['no library in it'])
        rep(not bad, '; '.join(bad) if bad else '%d libraries' % len(expected))

    # 11. compatibility: every library logged is expected, by sha256
    pairs = sorted(set((p[0], p[1]) for p in parsed))
    diffs = []
    for lib, h in pairs:
        e = expected.get(lib)
        if e != h:
            diffs.append({'library': lib, 'expected': e, 'logged': h})
    if not expected:
        rep(False, 'no expected library to compare with')
    elif not pairs:
        rep(False, 'no library logged')
    else:
        txt = ['%s: %s, logged %s' % (d['library'], 'not expected' if d['expected'] is None else
                                      'expected ' + d['expected'][:16], d['logged'][:16]) for d in diffs]
        rep(not diffs, '%d differences: %s' % (len(diffs), '; '.join(txt)) if diffs else
            '%d of %d libraries expected, every sha256 equal' % (len(pairs), len(pairs)))

    # 12. the identity row's axiom count
    ir = [r for r in rowl if r[0].startswith(IDENTITY)]
    if cfg is None:
        rep(False, cfg_why)
    elif epa is None:
        rep(False, 'kernel/coq/%s cannot be read' % epa_rel)
    else:
        try:
            want = len(set(' '.join(x.split()) for x in epa.decode('utf-8').splitlines() if x.strip()))
        except UnicodeDecodeError:
            want = None
        if form == 5:   # the fifth form: the closed line, and an expected list that holds no axiom
            m = (re.fullmatch(r'  ' + re.escape(IDENTITY5) + r' +ok  ' + re.escape(CLOSED), ir[0][3])
                 if len(ir) == 1 else None)
            ok = m and want == 0
        else:
            m = (re.fullmatch(r'  ' + re.escape(IDENTITY + cfg['tier']) + r' list +ok  (\d{1,9}) axioms', ir[0][3])
                 if len(ir) == 1 else None)
            ok = m and want is not None and int(m.group(1)) == want
        rep(ok, ('the closed line, %s lists none' % epa_rel[5:] if form == 5 else
                 '%d axioms, as %s lists' % (want, epa_rel[5:])) if ok else
            '%d identity rows; %s lists %s axioms%s' % (len(ir), epa_rel[5:], want,
                                                       '' if len(ir) != 1 else
                                                       '; the row: "%s"' % ' '.join(ir[0][3].split())[:120]))

    # 13. the tree's inputs are the anchored ones
    fz = read_bytes(os.path.join(coq, F, FZ))
    bad = [] if cfg else [cfg_why]
    if fz is None:
        bad.append('kernel/coq/%s/%s cannot be read' % (F, FZ))
    else:
        if sha(fz) != A:
            bad.append('kernel/coq/%s/%s is %s, not the anchor' % (F, FZ, sha(fz)[:16]))
        listed = {}
        for x in fz.decode('latin-1').split('\n'):
            m = FROZEN_LINE.fullmatch(x)
            if m:
                listed.setdefault(m.group(2), []).append(m.group(1))
        for p in ['%s/gate.json' % F, 'gate/' + GP] + ([epa_rel] if epa_rel else []):
            hs, now = listed.get(p, []), read_bytes(os.path.join(coq, *p.split('/')))
            if len(hs) != 1:
                bad.append('%s is on the list %d times' % (p, len(hs)))
            elif now is None:
                bad.append('%s cannot be read' % p)
            elif sha(now) != hs[0]:
                bad.append('%s is %s, the list holds %s' % (p, sha(now)[:16], hs[0][:16]))
    rep(not bad, '; '.join(bad) if bad else '%s is the anchor; %s/gate.json, gate/%s, %s as listed'
        % (FZ, F, GP, epa_rel))

    # 14 and 15. the closure the run wrote
    co_rel = 'kernel/coq/%s/%s/Closure.out' % (F, OUT)
    co = read_bytes(os.path.join(coq, F, OUT, 'Closure.out'))
    absent = '%s cannot be read: the gate writes it, so this check runs in the job that ran the gate' % co_rel
    entries = set()
    if co is not None:
        entries = set(x.strip() for x in co.decode('utf-8', 'replace').splitlines() if CLOSURE_ENTRY.fullmatch(x))
    if co is None:
        rep(False, absent)
    elif cfg is None:
        rep(False, cfg_why)
    else:
        ident = 'MKF.%s.%s' % (F, cfg['identity'])   # required whether or not "files" lists it; never exempt
        own = ['MKF.%s.%s' % (F, f[:-2]) for f in cfg['files']]
        own += [] if ident in own else [ident]
        compiled = set(r[0] for r in rowl if r[1] == 'ok')   # rows between this run's header and its verdict
        notin = [o for o in own if o not in entries]
        missing = [o for o in notin if o == ident or o.split('.', 2)[2] not in ROW14_OUTSIDE.get(F, frozenset()) or
                   'compile %s/%s' % (F, o.split('.', 2)[2]) not in compiled]
        rep(not missing, 'missing: %s' % short(missing) if missing else
            '%d of %d own modules in the closure, %s.%s among them%s' % (
                len(own) - len(notin), len(own), F, cfg['identity'],
                '; %d on the list of ruling RD-2 (a), each compiled by the gate: %s' % (len(notin), short(notin))
                if notin else ''))
    ext = set(e for e in entries if not e.startswith('MKF.'))
    logged = set(p[0] for p in parsed)
    if co is None:
        rep(False, absent)
    else:
        a_only, l_only = sorted(ext - logged), sorted(logged - ext)
        ok = ext and not a_only and not l_only
        rep(ok, '%d outside libraries, the same as logged' % len(ext) if ok else
            '%d in Closure.out, %d logged; not logged: %s; not in Closure.out: %s'
            % (len(ext), len(logged), short(a_only) or 'none', short(l_only) or 'none'))

    # 16. the planted copies: the list in order, and each copy's row as its line says
    listed, bad = read_reasons(read_bytes(os.path.join(coq, REASONS)))
    plants = cfg.get('plants', {}) if cfg else None
    if cfg is None:
        bad.append(cfg_why)
    elif not isinstance(plants, dict):
        bad.append('gate.json "plants" is not an object')
    elif listed is not None:
        for f in sorted(set(k[0] for k in listed) - {F}):
            if not FOLDER.fullmatch(f) or read_bytes(os.path.join(coq, f, 'gate.json')) is None:
                bad.append('%s: on the list, but no gated folder of the tree' % f)
        want = dict((c, t) for (f, c), t in listed.items() if f == F)
        said = {}
        for r in rowl:
            m = PLANT.fullmatch(r[0])
            if m:
                said.setdefault(m.group(1), []).append(plain(r[2], m.group(1), form))
        for c in sorted(set(plants) | set(want) | set(said)):
            who, got = '%s/%s' % (F, c), said.get(c, [])
            if c not in plants:
                bad += ['%s: a line in the list, no copy in gate.json' % who] if c in want else []
                bad += ['%s: a row in the log, no copy in gate.json' % who] if got else []
                continue
            if len(got) != 1:
                bad.append('%s: %d rows in the log' % (who, len(got)))
            if c not in want:
                bad.append('%s: no line in the list%s' % (who, '; the log prints %s' % quoted(got[0]) if got else ''))
            elif len(got) == 1 and quoted(got[0]) != quoted(want[c]):
                bad.append('%s: the log prints %s, the list holds %s' % (who, quoted(got[0]), quoted(want[c])))
    rep(not bad, '%d fault%s: %s' % (len(bad), '' if len(bad) == 1 else 's', '; '.join(bad)) if bad else
        '%d planted copies, each with the printed end and a reason that the list gives' % len(plants))

    digest = sha(''.join(sorted(set('%s %s\n' % (lib, h) for lib, h in pairs))).encode('utf-8'))
    failed = sum(1 for r in rows if not r[1])
    held = failed == 0
    verdict = ('GATE LOG HELD: %d of %d rows' % (len(rows), len(rows)) if held else
               'GATE LOG FAILED: %d of %d rows failed' % (failed, len(rows)))
    for name, ok, det in rows:
        print('  %-62s %s  %s' % (name, 'ok' if ok else 'FAIL', det))
    print('LIBRARY MAP DIGEST %s' % digest)
    if a.json:
        obj = {'schema': SCHEMA, 'folder': F, 'anchor': A, 'name': cfg['name'] if cfg else None,
               'gate_log_sha256': sha(logb) if logb is not None else None, 'gate_verdict_line': vline,
               'gate_rows': len(rowl), 'library_count': len(pairs), 'library_map_digest': digest,
               'libraries': dict(pairs), 'differences': diffs,
               'rows': [{'name': n, 'ok': o, 'detail': d} for n, o, d in rows], 'verdict': verdict, 'held': held}
        try:
            with open(a.json, 'w', encoding='utf-8', newline='\n') as f:
                f.write(json.dumps(obj, sort_keys=True, indent=1, ensure_ascii=False) + '\n')
        except OSError as e:
            print('check_gate_log: cannot write --json: %s' % e, file=sys.stderr)
            return 2
    print(verdict)
    return 0 if held else 1


if __name__ == '__main__':
    sys.exit(main())

r"""gate_crql.py: the DXIL gate for the shaders of crql.h, the limb build of the turns kernel crq (written by the
assistant, 2026-12-19). It follows ../dxsqrt32/gate2.py and differs from it in these rules: this kernel has no
floating-point operation and no intrinsic of its own, so both are refused outright; a variable index is refused
outside the two constant tables; a listing with more than one function is refused; an integer type other than i1, i8
and i32 is refused; an undef value is refused but for one stated case. Standard library only.
    python -B gate_crql.py pin <run> | check <run> | selftest <run> | diag <run> <src> <name> <opt>
A row compiles <src>.hlsl with DXC (-T cs_6_0 -E main -HV 2021 -WX -Gis -O0), disassembles the exact blob and refuses:
a compile error or warning; nsw, nuw or exact; any division or remainder; any floating-point type, conversion or
fast-math flag; a DXIL intrinsic outside the four the wrapper needs; a shift amount that is not a constant in [0, 31]
or the result of `and x, 31` (LLVM 3.7: 32 or more is undefined); an index that is not a constant, except into the two
constant tables; in main, an integer type other than i1, i8 and i32; a line of main that holds undef, unless it is the
buffer store call and each undef is one of its last three value operands with that operand's bit of the call's write
mask clear (the wrapper stores one word a call); the DisableOptimizations bit; a container whose validator digest is
zeroed or a bypass; more than one function in the listing; an operation list other than the name's pinned list. The
lint refuses a function of crql.h without the crql_ prefix (an HLSL intrinsic silently wins over a user function of
the same name), and a crql.h in which it finds no function; it does not expand macros.
The pinned lists count operations and nothing else. So neither they nor the rules see a compare predicate, a changed
constant that is no shift amount and no index, a changed word of the two tables, swapped operands, or a read of memory
that nothing wrote. For these the check compares crql_k's blob with the recorded one (BLOBS below) when DXC is the
release that made it; with another release the verdict line says that it did not. A crql.h or crql_consts.inc beside the
shaders is refused unless it is the kernel's: DXC would take such a crql.h, and a crql_consts.inc along with it.
The self-test (18 rows) has one plant for each of these refusals: an unmasked shift amount, the DisableOptimizations
bit, a nuw flag, a variable index, a 64-bit integer, an undef operand, a division, a floating-point type, a zeroed
digest, a bypass digest, an unprefixed function with FN and one without, a text without functions, another blob, another
crql.h beside the shaders. It has no plant for these: a compile error or warning, nsw, exact, a fast-math flag, an
intrinsic outside the four, a constant shift amount outside [0, 31], a second function, an undef in the store call
where the rule forbids it, a file without the DXBC mark, a listing without a main body, one without entry-point flags,
and a missing pinned list. The check's rows show a list other than the pinned one refused.
What it says nothing on: anything outside the listing and the blob: a device, a driver, another release of the compiler,
or speed.
Output: out-<run>/ beside this file, or under the folder the environment variable GATE_OUT names."""
# Named by sha256: the kernel text this gate lints and the shaders include (the gate reads it in place and does not
# compare this value), the kernel shader, one of the three its self-test compiles (the controls crql_c0.hlsl and
# crql_c1.hlsl are not named), and the two pinned lists. DXC is the program that the environment variable DXC names;
# the pins in pins/ were made with release 1.8.2502.11.
#   dc805105590eb7103e87863161bbebbd1ce5b1a61853d7cfe40ae40c88971281  ../../kernel/coq/sincos32c/crql.h
#   df239f2f552cea0f0b2b8f72c6adb2c3d753432443e9ac4a591b2bccae98f970  crql_k.hlsl
#   8d4becdaeb0f23ef92a9ec4261b6e6d3aaf20f944442a0dcce76462adada7319  pins/K-O0.txt
#   3d216712961e48d5ec0a562447b99609442a93e8303e7c58519056b7436664b4  pins/ONE-O0.txt
import collections
import hashlib
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = HERE
KDIR = os.path.join(os.path.dirname(os.path.dirname(HERE)), 'kernel', 'coq', 'sincos32c')
HDR = os.path.join(KDIR, 'crql.h')
OUT = os.environ.get('GATE_OUT') or HERE
DXC = os.environ.get('DXC') or sys.exit('gate_crql: set the environment variable DXC to the path of dxc.exe')
PINS = os.path.join(HERE, 'pins')
ALLOWED_DXOP = {'dx.op.threadId.i32#93', 'dx.op.cbufferLoadLegacy.i32#59', 'dx.op.createHandle#57',
                'dx.op.bufferStore.i32#69'}
KERNEL = ('crql.h', 'crql_consts.inc')
BLOBS = {'crql_k-O0': 'ac3049fe2b9e7876e13a41566e0c77a2839592f78565c119d912a4f177b2a464'}  # SINCOS32C.md records it
RELEASE = ('dxcompiler.dll: 1.8 - 1.8.2502.11', 'dxil.dll: 1.8(1.8.2502.11)')     # the release of DXC that made it
TABLES = ('@CRQL_A.1dim', '@CRQL_B.1dim')
ROWS = [('crql_k', 'K', 'O0', 'ACCEPT'), ('crql_one', 'ONE', 'O0', 'ACCEPT'),
        ('crql_c0', 'K', 'O0', 'REFUSE: forbidden operation'), ('crql_c1', 'K', 'O0', 'REFUSE: floating-point type'),
        ('crql_one', 'K', 'O0', 'REFUSE: operation list differs'),
        ('crql_k', 'K', 'Od', 'REFUSE: DisableOptimizations bit')]
MODES = {'pin': 3, 'check': 3, 'selftest': 3, 'diag': 6}     # the number of words on the command line
FORBIDDEN_OPS = {'udiv', 'urem', 'sdiv', 'srem', 'fptrunc', 'fpext', 'sitofp', 'uitofp', 'fptosi', 'fptoui', 'fdiv',
                 'frem', 'fadd', 'fsub', 'fmul', 'fcmp'}
INT_WIDTHS = {'1', '8', '32'}
STORE = re.compile(r'call void @dx\.op\.bufferStore\.i32\(i32 69, %dx\.types\.Handle %[\w.]+, i32 ([^\s,]+), '
                   r'i32 ([^\s,]+), i32 ([^\s,]+), i32 ([^\s,]+), i32 ([^\s,]+), i32 ([^\s,]+), i8 (\d+)\)')


def lines(folder, name):
    return open(os.path.join(folder, name), 'rb').read().splitlines()


def other_copy(folder):      # DXC takes a file beside the shader before the one that -I names
    return ['compile: the %s beside the shaders is not the one this gate lints' % f for f in KERNEL
            if os.path.exists(os.path.join(folder, f)) and lines(folder, f) != lines(KDIR, f)]


def blob_problem(src, opt, blob):
    want, got = BLOBS.get('%s-%s' % (src, opt)), sha(blob)
    return ['the blob is not the recorded one of %s-%s' % (src, opt)] if want not in (None, got) else []


def compile_one(src, opt, outdir):
    os.makedirs(outdir, exist_ok=True)
    if other_copy(SRC):
        return None, None, other_copy(SRC)[0]
    with tempfile.TemporaryDirectory() as tmp:     # this row's own, so another run of this name cannot swap the blob
        cso = os.path.join(tmp, '%s-%s.cso' % (src, opt))
        args = [DXC, '-nologo', '-T', 'cs_6_0', '-E', 'main', '-HV', '2021', '-WX', '-Gis', '-' + opt, '-Fo', cso,
                '-I', KDIR, os.path.join(SRC, src + '.hlsl')]
        c = subprocess.run(args, capture_output=True, text=True)
        if c.returncode != 0 or c.stderr.strip() or not os.path.exists(cso):
            return None, None, 'compile: exit %d %s' % (c.returncode, (c.stderr or c.stdout).strip()[:200])
        listing = subprocess.run([DXC, '-nologo', '-dumpbin', cso], capture_output=True, text=True).stdout
        blob = open(cso, 'rb').read()
    open(os.path.join(outdir, '%s-%s.cso' % (src, opt)), 'wb').write(blob)
    open(os.path.join(outdir, '%s-%s.dis' % (src, opt)), 'w', encoding='utf-8', newline='\n').write(listing)
    return blob, listing, None


def container_problems(blob):
    if blob[:4] != b'DXBC':
        return ['container: no DXBC magic']
    d = blob[4:20]
    return ['container: validator digest is all 0x%02x (zeroed or bypass)' % d[0]] if len(set(d)) == 1 else []


def undef_allowed(s):    # the store call alone: only its last three value operands, each left out by the write mask
    m = STORE.fullmatch(s)
    if not m or 'undef' in m.group(1, 2):
        return False
    mask = int(m.group(7))
    return all(v != 'undef' or (j > 0 and not mask >> j & 1) for j, v in enumerate(m.group(3, 4, 5, 6)))


def analyse(listing):
    m = re.search(r'(?ms)^define void @main\(\) \{\n(.*?)^\}', listing)
    if not m:
        return None, ['no main body in the disassembly'], None
    if len(re.findall(r'(?m)^define ', listing)) != 1:
        return None, ['more than one function is defined'], None
    body = m.group(1)
    defs = {}
    for raw in body.splitlines():
        mm = re.match(r'\s+(%[\w.]+) = (.*)', raw.split(';')[0])
        if mm:
            defs[mm.group(1)] = mm.group(2).strip()
    ops, problems = collections.Counter(), []
    for raw in body.splitlines():
        line = re.sub(r', !\S+ !\d+', '', raw.split(';')[0].rstrip())
        if not line.strip() or line.strip().endswith(':') or re.match(r'^\S', line):
            continue
        s = line.strip()
        mm = re.match(r'%[\w.]+ = (\w+)', s)
        op = mm.group(1) if mm else s.split()[0]
        key = op
        if op == 'call':
            c = re.search(r'@([\w.]+)\(i32 (\d+)', s)
            key = 'call %s#%s' % (c.group(1), c.group(2)) if c else 'call ?'
            if not c or '%s#%s' % (c.group(1), c.group(2)) not in ALLOWED_DXOP:
                problems.append('intrinsic not allowed: %s' % s[:90])
        ops[key] += 1
        if re.search(r'\b(nsw|nuw|exact)\b', s):
            problems.append('flag: %s' % s[:90])
        if re.search(r'\b(fast|nnan|ninf|nsz|arcp|contract|afn|reassoc)\b', s):
            problems.append('fast-math flag: %s' % s[:90])
        if op in FORBIDDEN_OPS:
            problems.append('forbidden operation: %s' % s[:90])
        if re.search(r'\b(float|double|half)\b', s):
            problems.append('floating-point type: %s' % s[:90])
        wide = sorted(set(re.findall(r'(?<![%@.\w])i(\d+)\b', s)) - INT_WIDTHS, key=int)
        if wide:     # a type token, not a value or function name: those follow %, @ or a dot
            problems.append('integer width not allowed (i%s): %s' % (', i'.join(wide), s[:80]))
        if re.search(r'\bundef\b', s) and not undef_allowed(s):
            problems.append('undef value: %s' % s[:90])
        if op in ('shl', 'lshr', 'ashr'):
            amt = s.rsplit(',', 1)[1].strip()
            if re.fullmatch(r'-?\d+', amt):
                if not 0 <= int(amt) <= 31:
                    problems.append('shift amount out of range: %s' % s[:90])
            elif not re.fullmatch(r'and i32 (%[\w.]+, 31|31, %[\w.]+)', defs.get(amt, '')):
                problems.append('shift amount not masked to 31: %s (%s = %s)' % (s[:60], amt, defs.get(amt, '?')[:40]))
        if op == 'getelementptr':
            idx = [a.strip() for a in s.split(',')[2:]]
            if any(not re.fullmatch(r'i32 \d+', a) for a in idx) and not any(t + ',' in s for t in TABLES):
                problems.append('index not constant outside the tables: %s' % s[:90])
    ep = re.search(r'(?m)^!\d+ = !\{i32 0, i64 (\d+)', listing)
    flags = int(ep.group(1)) if ep else None
    if flags is None:
        problems.append('no entry-point shader flags found')
    elif flags & 1:
        problems.append('DisableOptimizations bit set (entry-point flags %d)' % flags)
    return ops, problems, flags


def functions(text):     # the functions a header defines, with or without FN; macros are not expanded
    text = re.sub(r'(?s)/\*.*?\*/|//[^\n]*', ' ', text)
    text = re.sub(r'(?m)^[ \t]*#(?:[^\n\\]|\\.|\\\n)*', ' ', text)     # directives with their continued lines
    n = 1
    while n:                                                          # a body, the innermost first, becomes a mark
        text, n = re.subn(r'\{[^{}]*\}', '\0', text)
    n = 1
    while n:                                                          # and so does a pair of brackets
        text, n = re.subn(r'\([^()]*\)', '\x01', text)
    return re.findall(r'(\w+)\s*\x01\s*(?::\s*\w+\s*)?\0', text)


def lint(text):
    names = functions(text)
    bad = ['crql.h defines %s without the crql_ prefix' % n for n in names if not n.startswith('crql_')]
    return names, bad if names else ['no function found in crql.h']


def row(src, name, opt, run, mode, listing_override=None):
    blob, listing, err = compile_one(src, opt, os.path.join(OUT, 'out-' + run))
    if err:
        return 'REFUSE', [err], None, None, None
    if listing_override:
        listing = listing_override(listing)
    ops, problems, flags = analyse(listing)
    problems = container_problems(blob) + problems
    if ops is None:
        return 'REFUSE', problems, blob, None, flags
    text = ''.join('%s %d\n' % (k, v) for k, v in sorted(ops.items()))
    pin = os.path.join(PINS, '%s-%s.txt' % (name, opt))
    if mode == 'check':
        if not os.path.exists(pin):
            problems.append('no pinned list for %s at -%s' % (name, opt))
        elif open(pin, encoding='utf-8').read() != text:
            old = dict(l.rsplit(' ', 1) for l in open(pin, encoding='utf-8').read().splitlines() if ' ' in l)
            diff = sorted(set(old) ^ set(ops)) or sorted(k for k in ops if str(ops[k]) != old.get(k))
            problems.append('operation list differs from the pinned %s-%s.txt: %s'
                            % (name, opt, diff[:6] or 'in its lines only'))
        problems += blob_problem(src, opt, blob) if recorded_release() else []
    return ('REFUSE' if problems else 'ACCEPT'), problems, blob, text, flags


def sha(b):
    return hashlib.sha256(b).hexdigest()


def versions():
    v = subprocess.run([DXC, '--version'], capture_output=True, text=True)
    return ' '.join((v.stdout or v.stderr).split())


def recorded_release():
    return all(r in versions() for r in RELEASE)


def selftest(run):   # each rule must refuse its plant, and the clean kernel must pass the same rules
    global SRC
    rows = []

    def drop_mask(l):    # replace the first `and x, 31` with a plain copy of x
        m = re.search(r'(?m)^  (%[\w.]+) = and i32 (%[\w.]+), 31$', l)
        return l.replace(m.group(0), '  %s = or i32 %s, 0' % (m.group(1), m.group(2)), 1)

    def set_bit(l):
        return re.sub(r'(?m)^(!\d+ = !\{i32 0, i64 )(\d+)', lambda m: m.group(1) + str(int(m.group(2)) | 1), l, count=1)

    def add_flag(l):     # the first multiply gains nuw
        return re.sub(r'(?m)^(  %[\w.]+ = mul )i32', r'\1nuw i32', l, count=1)

    def move_index(l):   # the first constant index into a local array becomes a value
        return re.sub(r'(?m)^(  %[\w.]+ = getelementptr inbounds \[8 x i32\], \[8 x i32\]\* %[\w.]+, i32 0, )i32 \d+',
                      r'\1i32 %3', l, count=1)

    def widen_mul(l):    # the first 32-bit multiply becomes a 64-bit one
        return re.sub(r'(?m)^(  %[\w.]+ = mul )i32', r'\1i64', l, count=1)

    def put_undef(l):    # the first operand of the first add becomes undef
        return re.sub(r'(?m)^(  %[\w.]+ = add i32 )[^\s,]+,', r'\1undef,', l, count=1)

    clean = row('crql_k', 'K', 'O0', run, 'selftest')
    rows.append(('the clean kernel passes every rule', clean[0] == 'ACCEPT', clean[1][:3]))
    for label, fn, word in (('an unmasked shift amount is refused', drop_mask, 'not masked'),
                            ('the DisableOptimizations bit is refused', set_bit, 'DisableOptimizations'),
                            ('a nuw flag is refused', add_flag, 'flag:'),
                            ('a variable index into a local array is refused', move_index, 'index not constant'),
                            ('a 64-bit multiply is refused', widen_mul, 'integer width'),
                            ('an undef operand of an add is refused', put_undef, 'undef value')):
        r = row('crql_k', 'K', 'O0', run, 'selftest', listing_override=fn)
        rows.append((label, any(word in w for w in r[1]), r[1][:2]))
    for src, word in (('crql_c0', 'forbidden operation'), ('crql_c1', 'floating-point type')):
        r = row(src, 'K', 'O0', run, 'selftest')
        rows.append(('%s is refused (%s)' % (src, word), any(word in w for w in r[1]), r[1][:2]))
    blob = bytearray(clean[2])
    rows.append(('a zeroed digest is refused', bool(container_problems(bytes(blob[:4]) + bytes(16) + bytes(blob[20:]))),
                 None))
    rows.append(('a bypass digest is refused',
                 bool(container_problems(bytes(blob[:4]) + b'\x01' * 16 + bytes(blob[20:]))), None))
    rows.append(('the clean digest passes', not container_problems(bytes(blob)), blob[4:20].hex()))
    keep, BLOBS['crql_k-O0'] = BLOBS['crql_k-O0'], '0' * 64     # the check's own row, with another blob on record
    why = row('crql_k', 'K', 'O0', run, 'check')[1] if recorded_release() else blob_problem('crql_k', 'O0', blob)
    BLOBS['crql_k-O0'] = keep
    rows.append(('a blob other than the recorded one is refused', any('not the recorded' in w for w in why), why[:2]))
    text = open(HDR, encoding='utf-8').read()
    names, bad = lint(text)
    rows.append(('the lint is clean (%d functions)' % len(names), not bad and len(names) >= 12, bad))
    fn = 'uint normalize(uint b) { return b; }\n'
    for label, new in (('an unprefixed function is refused by the lint', text + '\nFN ' + fn),
                       ('one without FN is refused by the lint', text + '\nstatic ' + fn),
                       ('a text without functions is refused by the lint', '#define FN static inline\n')):
        bad = lint(new)[1]
        rows.append((label, bool(bad), bad))
    got = []
    for f in ('crql.h', 'crql_consts.inc'):     # a folder of shaders that holds another copy of f
        with tempfile.TemporaryDirectory() as SRC:
            open(os.path.join(SRC, f), 'wb').write(b'\n' + open(os.path.join(KDIR, f), 'rb').read())
            got.append(compile_one('crql_k', 'O0', os.path.join(OUT, 'out-' + run))[2])
    SRC = HERE
    rows.append(('another crql.h or crql_consts.inc beside the shaders is refused',
                 all('beside' in str(w) for w in got), got))
    bad = 0
    for n, ok, info in rows:
        print('%-4s %s%s' % ('ok' if ok else 'FAIL', n, '' if ok else '  ' + repr(info)))
        bad += not ok
    print('GATE-CRQL SELFTEST %s: %d of %d rows' % ('PASSED' if not bad else 'FAILED', len(rows) - bad, len(rows)))
    return 1 if bad else 0


def main(argv):
    if len(argv) < 2 or MODES.get(argv[1]) != len(argv):
        print('usage: gate_crql.py pin <run> | check <run> | selftest <run> | diag <run> <src> <name> <opt>')
        return 2
    mode, run = argv[1], argv[2]
    if mode == 'diag':
        res, why, blob, _, flags = row(argv[3], argv[4], argv[5], run, 'diag')
        print('GATE-CRQL DIAG %s as %s [-%s]: %s flags %s%s%s' % (argv[3], argv[4], argv[5], res, flags,
              ' sha256 ' + sha(blob) if blob else '', ''.join('\n    ' + w for w in why[:12])))
        return 0
    if mode == 'selftest':
        return selftest(run)
    print('GATE-CRQL tools: %s' % versions())
    names, problems = lint(open(HDR, encoding='utf-8').read())
    print('GATE-CRQL LINT: %s (%d functions)%s' % ('ACCEPT' if not problems else 'REFUSE', len(names),
                                                  ''.join('\n    ' + w for w in problems)))
    bad = len(problems) > 0
    for src, name, opt, expect in ROWS:
        if mode == 'pin':
            if expect != 'ACCEPT':
                continue
            res, why, blob, text, flags = row(src, name, opt, run, 'pin')
            pin = os.path.join(PINS, '%s-%s.txt' % (name, opt))
            os.makedirs(PINS, exist_ok=True)
            if res != 'ACCEPT':
                print('REFUSED: %s is refused: %s' % (src, why[:3]))
                return 3
            if os.path.exists(pin):      # a pinned list is never rewritten
                print('KEPT %s as %s [-%s]: pins sha256 %s' % (src, name, opt, sha(open(pin, 'rb').read())))
                continue
            open(pin, 'w', encoding='utf-8', newline='\n').write(text)
            print('PINNED %s as %s [-%s]: %d operations, pins sha256 %s, blob sha256 %s' % (
                src, name, opt, sum(int(l.rsplit(' ', 1)[1]) for l in text.splitlines()),
                sha(open(pin, 'rb').read()), sha(blob)))
            continue
        res, why, blob, text, flags = row(src, name, opt, run, 'check')
        verdict, _, rule = expect.partition(': ')     # a refusal counts only when it is the rule's that the row is for
        ok = res == verdict and any(rule in w for w in why or [''])
        bad += not ok
        print('GATE-CRQL ROW %-8s as %-3s [-%s]: %s (expected %s) flags %s%s%s' % (
            src, name, opt, res, expect, flags, ' sha256 ' + sha(blob) if blob else '',
            ''.join('\n    ' + w for w in why[:4])))
    if mode == 'check':
        print('GATE-CRQL VERDICT: %s%s' % ('PASS' if not bad else 'FAIL', '' if recorded_release() else
              ' (operation counts only: the blob is recorded for DXC 1.8.2502.11 and was not compared)'))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))

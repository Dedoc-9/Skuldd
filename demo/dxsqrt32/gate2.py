"""gate2.py: the S1 DXIL gate, second version (written by the assistant, 2026-11-18). gate.py, the first version, is
not in this tree. Standard library only. Changes from gate.py, from the research agent's report (REPORTED there,
checked here):
  - production blobs are compiled at -O0: the same code as -Od without -Od's DisableOptimizations bit (MEASURED: the
    entry-point flags are 17 at -Od and 16 at -O0, the instructions identical); a blob with that bit is refused;
  - every shl/lshr/ashr amount must be a constant in [0, 31] or the result of `and x, 31` (LLVM 3.7: 32 or more is
    undefined);
  - the container must start "DXBC" with a validator digest that is not all one byte (refuses zeroed and bypass hashes);
  - dxsqrt32_core.h lint: every function it defines carries the s1_ prefix (DXC issue #7971: HLSL intrinsics
    silently win over user functions, -Wshadow has no effect; the normalize substitution was seen here);
  - the DXC and dxil.dll versions are printed with the verdict.
The rows are gate3.py's, so pin and check run through it and are refused here:
    python -B gate2.py selftest <run> | diag <run> <src> <name> <opt>"""
# Named by sha256: the header this gate lints (it does not include it) and the shader its self-test compiles. DXC is the
# program that the environment variable DXC names; the pins in pins3/ were made with release 1.8.2502.11.
#   3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8  ../../kernel/coq/dxsqrt32/dxsqrt32_core.h
#   bf366dbae1eed44f005061894b116f6784c9638430f707194c5e20600ba380e7  k1b.hlsl
import collections
import hashlib
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = HERE
HDR = os.path.join(os.path.dirname(os.path.dirname(HERE)), 'kernel', 'coq', 'dxsqrt32', 'dxsqrt32_core.h')
DXC = os.environ.get('DXC') or sys.exit('gate2: set the environment variable DXC to the path of dxc.exe')
PINS = os.path.join(HERE, 'pins2')
ALLOWED_DXOP = {'dx.op.threadId.i32#93', 'dx.op.cbufferLoadLegacy.i32#59', 'dx.op.createHandle#57',
                'dx.op.bufferStore.i32#69', 'dx.op.unaryBits.i32#33', 'dx.op.unary.f32#24'}
FLOATS = {'K1': {}, 'P1': {}, 'K2': {'bitcast i32>float': 1, 'call dx.op.unary.f32#24': 1, 'bitcast float>i32': 1}}
ROWS = []  # the rows are gate3.py's
BLOBS = {}  # the recorded blobs' sha256 by shader and level, gate3.py's; compared when DXC is the release RELEASE names
RELEASE = ('dxcompiler.dll: 1.8 - 1.8.2502.11', 'dxil.dll: 1.8(1.8.2502.11)')
MODES = {'pin': 3, 'check': 3, 'selftest': 3, 'diag': 6}     # the number of words on the command line
C_BRANCH = ('static inline uint2 MK2(uint a, uint b) {', 'static inline uint firstbithigh(uint v) {')     # C alone
FORBIDDEN_OPS = {'udiv', 'urem', 'sdiv', 'srem', 'fptrunc', 'fpext', 'sitofp', 'uitofp', 'fptosi', 'fptoui', 'fdiv',
                 'frem'}


def compile_one(src, opt, outdir, srcdir=SRC):
    os.makedirs(outdir, exist_ok=True)
    beside = os.path.join(srcdir, os.path.basename(HDR))     # DXC takes a header beside the shader before -I's
    if os.path.exists(beside) and open(beside, 'rb').read().splitlines() != open(HDR, 'rb').read().splitlines():
        return None, None, 'compile: the dxsqrt32_core.h beside %s.hlsl is not the one this gate lints' % src
    with tempfile.TemporaryDirectory() as tmp:     # this row's own, so another run of this name cannot swap the blob
        cso = os.path.join(tmp, '%s-%s.cso' % (src, opt))
        args = [DXC, '-nologo', '-T', 'cs_6_0', '-E', 'main', '-HV', '2021', '-WX', '-Gis', '-' + opt, '-Fo', cso,
                '-I', os.path.dirname(HDR), os.path.join(srcdir, src + '.hlsl')]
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


def analyse(listing):
    m = re.search(r'(?ms)^define void @main\(\) \{\n(.*?)^\}', listing)
    if not m:
        return None, None, ['no main body in the disassembly'], None
    body = m.group(1)
    defs = {}
    for raw in body.splitlines():
        mm = re.match(r'\s+(%[\w.]+) = (.*)', raw.split(';')[0])
        if mm:
            defs[mm.group(1)] = mm.group(2).strip()
    ops, floats, problems = collections.Counter(), collections.Counter(), []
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
        if op in ('shl', 'lshr', 'ashr'):
            amt = s.rsplit(',', 1)[1].strip()
            if re.fullmatch(r'-?\d+', amt):
                if not 0 <= int(amt) <= 31:
                    problems.append('shift amount out of range: %s' % s[:90])
            elif not re.fullmatch(r'and i32 (%[\w.]+, 31|31, %[\w.]+)', defs.get(amt, '')):
                problems.append('shift amount not masked to 31: %s (%s = %s)' % (s[:60], amt, defs.get(amt, '?')[:40]))
        if re.search(r'\b(float|double|half)\b', s):
            if op == 'bitcast':
                fk = 'bitcast i32>float' if re.search(r'bitcast i32 \S+ to float', s) else \
                     'bitcast float>i32' if re.search(r'bitcast float \S+ to i32', s) else 'bitcast ?'
            else:
                fk = key if op == 'call' else op + ' float'
            floats[fk] += 1
    ep = re.search(r'(?m)^!\d+ = !\{i32 0, i64 (\d+)', listing)
    flags = int(ep.group(1)) if ep else None
    if flags is None:
        problems.append('no entry-point shader flags found')
    elif flags & 1:
        problems.append('DisableOptimizations bit set (entry-point flags %d)' % flags)
    return ops, floats, problems, flags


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


def lint_core(path):
    text = open(path, encoding='utf-8').read()
    for f in C_BRANCH:     # each once: another function of that name counts
        text = text.replace(f, '{', 1)
    names = functions(text)
    bad = [n for n in names if not n.startswith('s1_')]
    if not names:
        return names, ['no function found in dxsqrt32_core.h']
    return names, ['dxsqrt32_core.h defines %s without the s1_ prefix' % n for n in bad]


def row(src, name, opt, run, mode, srcdir=SRC, listing_override=None):
    blob, listing, err = compile_one(src, opt, os.path.join(HERE, 'out2-' + run), srcdir)
    if err:
        return 'REFUSE', [err], None, None, None
    if listing_override:
        listing = listing_override(listing)
    ops, floats, problems, flags = analyse(listing)
    problems = container_problems(blob) + problems
    if ops is None:
        return 'REFUSE', problems, blob, None, flags
    want = FLOATS.get(name)
    if want is not None and dict(floats) != want:
        problems.append('float operations %s, %s expects %s' % (dict(floats), name, want))
    text = ''.join('%s %d\n' % (k, v) for k, v in sorted(ops.items()))
    pin = os.path.join(PINS, '%s-%s.txt' % (name, opt))
    if mode == 'check':
        if not os.path.exists(pin):
            problems.append('no pinned list %s/%s-%s.txt' % (os.path.basename(PINS), name, opt))
        elif open(pin, encoding='utf-8').read() != text:
            old = dict(l.rsplit(' ', 1) for l in open(pin, encoding='utf-8').read().splitlines() if ' ' in l)
            diff = sorted(set(old) ^ set(ops)) or sorted(k for k in ops if str(ops[k]) != old.get(k))
            problems.append('operation list differs from %s/%s-%s.txt: %s'
                            % (os.path.basename(PINS), name, opt, diff[:6] or 'in its lines only'))
        want = BLOBS.get('%s-%s' % (src, opt))
        if want and recorded_release() and sha(blob) != want:
            problems.append("the blob is not the %s-%s.cso that the recorded runs ran" % (src, opt))
    return ('REFUSE' if problems else 'ACCEPT'), problems, blob, text, flags


def sha(b):
    return hashlib.sha256(b).hexdigest()


def versions():
    v = subprocess.run([DXC, '--version'], capture_output=True, text=True)
    return ' '.join((v.stdout or v.stderr).split())


def recorded_release():
    return all(r in versions() for r in RELEASE)


def main(argv):
    if len(argv) < 2 or MODES.get(argv[1]) != len(argv):
        print('usage: gate3.py pin <run> | check <run> | selftest <run> | diag <run> <src> <name> <opt>')
        return 2
    mode, run = argv[1], argv[2]
    if mode in ('pin', 'check') and not ROWS:
        print('GATE2 REFUSED: gate2.py has no rows, so nothing would be compiled; run gate3.py %s %s' % (mode, run))
        return 2
    if mode == 'diag':
        res, why, blob, _, flags = row(argv[3], argv[4], argv[5], run, 'diag')
        print('GATE2 DIAG %s as %s [-%s]: %s flags %s%s%s' % (argv[3], argv[4], argv[5], res, flags,
              ' sha256 ' + sha(blob) if blob else '', ''.join('\n    ' + w for w in why[:12])))
        return 0
    if mode == 'selftest':   # each new rule must refuse its plant, and the clean K1b must pass the same rules
        rows = []
        def drop_mask(l):    # replace the first `and x, 31` that feeds a shift with a plain copy of x
            m = re.search(r'(?m)^  (%[\w.]+) = and i32 (%[\w.]+), 31$', l)
            return l.replace(m.group(0), '  %s = or i32 %s, 0' % (m.group(1), m.group(2)), 1)
        def set_bit(l):
            return re.sub(r'(?m)^(!\d+ = !\{i32 0, i64 )(\d+)', lambda m: m.group(1) + str(int(m.group(2)) | 1), l, 1)
        clean = row('k1b', 'K1B', 'O0', run, 'selftest')
        rows.append(('clean K1b passes the new rules', clean[0] == 'ACCEPT', clean[1][:3]))
        r = row('k1b', 'K1B', 'O0', run, 'selftest', listing_override=drop_mask)
        rows.append(('an unmasked shift amount is refused', any('not masked' in w for w in r[1]), r[1][:2]))
        r = row('k1b', 'K1B', 'O0', run, 'selftest', listing_override=set_bit)
        rows.append(('the DisableOptimizations bit is refused', any('DisableOptimizations' in w for w in r[1]),
                     r[1][:2]))
        blob = bytearray(clean[2])
        rows.append(('a zeroed digest is refused',
                     bool(container_problems(bytes(blob[:4]) + b'\0' * 16 + bytes(blob[20:]))), None))
        rows.append(('a bypass digest is refused',
                     bool(container_problems(bytes(blob[:4]) + b'\x01' * 16 + bytes(blob[20:]))), None))
        rows.append(('the clean digest passes', not container_problems(bytes(blob)), blob[4:20].hex()))
        names, bad = lint_core(HDR)
        rows.append(('dxsqrt32_core.h lint clean (%d functions)' % len(names), not bad, bad))
        tmp = os.path.join(HERE, 'out2-' + run, 'core-plant.h')
        open(tmp, 'w', encoding='utf-8', newline='\n').write(open(HDR, encoding='utf-8').read() +
                                                            '\nFN uint normalize(uint b) { return b; }\n')
        rows.append(('an unprefixed function is refused by the lint', bool(lint_core(tmp)[1]), lint_core(tmp)[1]))
        bad = 0
        for n, ok, info in rows:
            print('%-4s %s%s' % ('ok' if ok else 'FAIL', n, '' if ok else '  ' + repr(info)))
            bad += not ok
        print('GATE2 SELFTEST %s: %d of %d rows' % ('PASSED' if not bad else 'FAILED', len(rows) - bad, len(rows)))
        return 1 if bad else 0
    print('GATE2 tools: %s' % versions())
    names, lint = lint_core(HDR)
    print('GATE2 LINT dxsqrt32_core.h: %s (%d functions)%s'
          % ('ACCEPT' if not lint else 'REFUSE', len(names), ''.join('\n    ' + w for w in lint)))
    bad = len(lint) > 0
    for src, name, opt, expect in ROWS:
        if mode == 'pin':
            if expect != 'ACCEPT':
                continue
            res, why, _, text, flags = row(src, name, opt, run, 'pin')
            pin = os.path.join(PINS, '%s-%s.txt' % (name, opt))
            os.makedirs(PINS, exist_ok=True)
            if os.path.exists(pin) or res != 'ACCEPT':
                print('REFUSED: %s exists or %s is refused: %s' % (pin, src, why[:3]))
                return 3
            open(pin, 'w', encoding='utf-8', newline='\n').write(text)
            print('PINNED %s as %s [-%s]: %d operations, pins sha256 %s'
                  % (src, name, opt, sum(int(l.rsplit(' ', 1)[1]) for l in text.splitlines()),
                     sha(open(pin, 'rb').read())))
            continue
        res, why, blob, text, flags = row(src, name, opt, run, 'check')
        verdict, _, rule = expect.partition(': ')     # a refusal counts only when it is the rule's that the row is for
        ok = res == verdict and any(rule in w for w in why or [''])
        bad += not ok
        print('GATE2 ROW %-3s as %s [-%s]: %s (expected %s) flags %s%s%s' % (src, name, opt, res, expect, flags,
              ' sha256 ' + sha(blob) if blob else '', ''.join('\n    ' + w for w in why[:4])))
    if mode == 'check':
        print('GATE2 VERDICT: %s%s' % ('PASS' if not bad else 'FAIL', '' if recorded_release() else
              ' (operation counts only: the blobs are recorded for DXC 1.8.2502.11 and were not compared)'))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))

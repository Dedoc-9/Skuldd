# check_g1v3.py RUN: the container-free checks of G1 (g1.py, the header and the Coq kernel it prints), a step
# a reader runs on Windows with Python, clang and DXC. CI runs neither it nor blob_check4.py. It runs the
# dxc.exe that the environment variable DXC names, and clang from PATH. Standard library only. How it works:
#   - it names every file it reads by FULL sha256 (PINS below); a row fails when a file read differs from its pin, and
#     the console prints the full values;
#   - it writes only its console and its run folder, both beside this script;
#   - every plant is a whole copy of g1.py (or of the header) with one text replaced, the old text required to occur
#     exactly once; the copy is written to the run folder with its sha256 and run as a script in its own folder, and
#     what it prints is written beside it (v2 changed a loaded module in memory);
#   - the refusal plant (R12): DXC compiling the demo's k2b.hlsl with the header beside it at -HV 2018 must
#     refuse with the header's #error message, and at -HV 2021 must compile; a copy of the header without its HLSL
#     check, at -HV 2018, must not give that message (so the refusal seen is the check's).
# It refuses a RUN whose console or run folder exists, and runs only when PREDICTIONS-dx-g1v3.txt exists beside it (not
# in this tree: write there what you expect before the run; the sha256 of it and of every PREDICTIONS-dx-g1v3*.txt
# beside it goes into the console). Its run folder keeps a copy of the script that ran. Rows:
#   R0  each file read is its pin (g1.py, the kernel DXSQRT32_Kernel.v, the header, k2b.hlsl);
#   R1  g1.py coq is DXSQRT32_Kernel.v byte for byte, and its pin;
#   R4  both prints are ASCII, LF, lines within 120 (the S1_STEP define line excepted); no private word in the header;
#   R5  the table mode prints every field of every row of ROWS and CONSTRUCTS, every printer rule, the legend, CMP_WRAP
#       and HINTED;
#   R6  g1.py imports re and sys only and calls no builtin open, exec, eval, compile, __import__ or input;
#   R7  plants by copy: four description changes change both prints; a radix change changes the header only; four
#       one-sided table changes change one print only; control: a copy with one comment changed prints both files
#       unchanged (an equivalent change by design: it shows that running a copy by itself changes nothing);
#   R8  every function the header defines with FN carries the s1_ prefix; a copy whose FN form drops it is seen;
#   R9  a copy with a number outside [0, 2^32), loop bounds outside 12..27 or an ifw test that is not a call is refused
#       by printer rule P6 in both modes, with nothing printed;
#   R10 by clang, on the header as the tree holds it: without S1_HINT it stops with its own message; with S1_HINT it
#       compiles clean under -std=c99 and -std=c11, -Wall -Wextra -Werror -pedantic, also after <stdlib.h>, <stdio.h>;
#   R11 the header as the tree holds it is g1.py's print and its pin;
#   R12 by DXC at the recorded options (blob_check4.py's) with only -HV changed, as described above, and a
#       control: the copy without the HLSL check compiles at -HV 2021;
#   R13 at the end, every pinned file is still its pin, and kernel/coq/dxsqrt32 holds the same files and
#       bytes as at the start.
# What a pass shows: the files named by these hashes are tied to each other as the rows say, on this host's Python,
# clang and DXC. What it does not show: anything about the Coq proofs, another DXC or clang, a driver or a device.
import hashlib, io, os, re, subprocess, sys, tokenize, types
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); R = os.path.dirname(os.path.dirname(HERE))
HDIR = os.path.join(R, 'kernel', 'coq', 'dxsqrt32')
G1 = os.path.join(HDIR, 'g1.py')
KERNEL4 = os.path.join(HDIR, 'DXSQRT32_Kernel.v')
TREEH = os.path.join(HDIR, 'dxsqrt32_core.h')
K2B = os.path.join(HERE, 'k2b.hlsl')
PREDICTIONS = os.path.join(HERE, 'PREDICTIONS-dx-g1v3.txt')
PINS = [('g1.py', G1, '710b3b7d3aa5ed76519c092eaf2c319c13b587308fdc29088bc5c2bac0291e25'),
        ('DXSQRT32_Kernel.v', KERNEL4, '28ddc239a1c1e7efd06a07c8295bf2614467d111b721b6bfe74cc305a54614c8'),
        ('dxsqrt32_core.h as the tree holds it', TREEH,
         '3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8'),
        ('k2b.hlsl (the demo)', K2B, '928afc170b2d489c6c30adefab62e32087f90c4a36c841aa333c866c8db2805c')]
PIN = dict((p, h) for _, p, h in PINS)
WATCH = [HDIR]
DXC = os.environ.get('DXC') or sys.exit('check_g1v3: set the environment variable DXC to the path of dxc.exe')
def opts(hv): return ['-nologo', '-T', 'cs_6_0', '-E', 'main', '-HV', hv, '-WX', '-Gis', '-O0']
REG_K2B = '5d4bd61f2dce52e5ffd9fd6f78316780c3b3b1847a387e20568f4915f7eff5c3'   # the recorded runs' K2b blob
MSG = 'dxsqrt32_core.h needs HLSL 2021 (DXC -HV 2021): select, and a scalar ?: that evaluates one arm'
HLSL_CHECK = ('#if __HLSL_VERSION < 2021\n#error "%s"\n#endif\n' % MSG).encode('ascii')
ENV = dict(os.environ, PYTHONHASHSEED='0', PYTHONUTF8='1', PYTHONDONTWRITEBYTECODE='1')
PRIVATE = re.compile(r'(?i)[A-Za-z]:[\\/]|AppData|/Users/|\bthe assistant\b|\bPRIVATE\b|'
                     r'\bS\d{3}-\d+\b|correctly[\s-]+rounded')
# The plants: (id, what, old text, new text, which print must change). Each old text occurs once in g1.py.
DESC = [('d1', 'description plant 1 (ulo = rlo + 5Q - 3)', b"('mul', k(3), Q), k(3))", b"('mul', k(5), Q), k(3))",
         'both'),
        ('d2', 'description plant 2 (Q below 2^23 goes to 0x800001)',
         b"('ltu', v('Qh'), k(0x800000, 'x')), k(0x800000, 'x'),",
         b"('ltu', v('Qh'), k(0x800000, 'x')), k(0x800001, 'x'),", 'both'),
        ('d3', 'description plant 3 (fold lo = 13)', b"hi=23, lo=12,", b"hi=23, lo=13,", 'both'),
        ('d4', 'description plant 4 (norm3 E: 13 for 14)', b"('shr', v('Eb'), k(1)), k(13))",
         b"('shr', v('Eb'), k(1)), k(14))", 'both'),
        ('d5', 'description plant 5 (a radix)', b"('fr', ('band', B, k(0x7FFFFF, 'x')))",
         b"('fr', ('band', B, k(0x7FFFFF, 'd')))", 'header')]
TABLE = [('t11', 'table plant: row 11 header > written <', b"('cmp', '>', 'C')", b"('cmp', '<', 'C')", 'header'),
         ('t14', 'table plant: row 14 Coq arms exchanged', b"'if {0} =? {1} then 0 else 1'",
          b"'if {0} =? {1} then 1 else 0'", 'coq'),
         ('t25', 'table plant: row 25 header first and second exchanged', b"'first': '%(p)s.x', 'second': '%(p)s.y'",
          b"'first': '%(p)s.y', 'second': '%(p)s.x'", 'header'),
         ('t28', 'table plant: row 28 header loop bound > for >=', b"i >= %(lo)du", b"i > %(lo)du", 'header'),
         ('c0', 'control: one comment changed', b"    # number, node, app, Coq form, header form",
          b"    # Number, node, app, Coq form, header form", 'none')]
PREFIX = ('p8', b"'header': 'FN %(ct)s s1_%(f)s(%(cparams)s) {'", b"'header': 'FN %(ct)s x_%(f)s(%(cparams)s) {'")
REFUSE = [('r1', 'a number 2^32', b"('fr', ('band', B, k(0x7FFFFF, 'x')))",
           b"('fr', ('band', B, k(0x100000000, 'x')))"),
          ('r2', 'a number -1', b"('fr', ('band', B, k(0x7FFFFF, 'x')))", b"('fr', ('band', B, k(-1)))"),
          ('r3', 'lo = 11', b"hi=23, lo=12,", b"hi=23, lo=11,"),
          ('r4', 'hi = 28', b"hi=23, lo=12,", b"hi=28, lo=12,"),
          ('r5', 'an ifw test that is a name',
           b"result=('ifw', ('call', 'is_core', B), ('call', 'k1b_core', B), ('call', 'policy', B))",
           b"result=('ifw', B, ('call', 'k1b_core', B), ('call', 'policy', B))")]
OUTNAME = {'coq': 'DXSQRT32_Kernel.v', 'header': 'dxsqrt32_core.h'}


def rd(p):
    with open(p, 'rb') as f: return f.read()
def sha(b): return hashlib.sha256(b).hexdigest()
def rel(p): return os.path.relpath(p, R)
SCRUB = [(R, '<root>'), (R.replace('\\', '/'), '<root>'), (os.path.expanduser('~'), '<home>'),
         (os.path.expanduser('~').replace('\\', '/'), '<home>')]
def asc(s):
    """ASCII, and no home path in the console (a tool's message can name the absolute path of a file it read)."""
    for a, b in SCRUB: s = s.replace(a, b)
    return ''.join(c if 32 <= ord(c) < 127 else '?' for c in s)


def module_from(b):
    """g1.py's pinned bytes, run as a module (read only: R5 reads its description and its table)."""
    m = types.ModuleType('g1v3_subject'); m.__file__ = G1
    exec(compile(b, G1, 'exec'), m.__dict__)
    return m


def snap(dirs):
    d = {}
    for top in dirs:
        for root, _, files in os.walk(top):
            for n in files:
                p = os.path.join(root, n); d[rel(p)] = sha(rd(p))
    return d


def main(a):
    if len(a) != 1 or not re.fullmatch(r'dx-g1v3-[a-z0-9-]+',
                                       a[0]): print('usage: check_g1v3.py dx-g1v3-<run>'); return 2
    run = a[0]; con = os.path.join(HERE, run + '-console.txt'); rdir = os.path.join(HERE, run)
    if os.path.exists(con) or os.path.exists(rdir): print('check_g1v3: %s or its run folder exists' % con); return 2
    if not os.path.exists(PREDICTIONS): print('check_g1v3: write %s first' % PREDICTIONS); return 2
    me = rd(os.path.abspath(__file__))
    preds = sorted(n for n in os.listdir(HERE) if re.fullmatch(r'PREDICTIONS-dx-g1v3[A-Za-z0-9-]*\.txt', n))
    os.makedirs(rdir)
    written = []
    def put(p, b):
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'xb') as f: f.write(b)
        written.append((rel(p), sha(b)))
    put(os.path.join(rdir, 'check_g1v3-as-run.py'), me)
    before = snap(WATCH)
    out, res = [], []
    def row(name, ok, detail):
        res.append(bool(ok)); out.append('  %-64s %s  %s' % (name, 'ok' if ok else 'FAIL', asc(detail)))
    def info(text): out.append('      ' + asc(text))
    vdxc = subprocess.run([DXC, '--version'], capture_output=True, text=True, timeout=60).stdout.strip()
    vcl = subprocess.run(['clang', '--version'], capture_output=True, text=True,
                         timeout=60).stdout.split('\n')[0].strip()
    out.append('G1 V3 CHECKS, run %s' % run)
    info('check_g1v3.py sha256 %s' % sha(me))
    for n in preds: info('%s sha256 %s' % (n, sha(rd(os.path.join(HERE, n)))))
    info('python %s; %s; dxc %s, dxc.exe sha256 %s' % (sys.version.split()[0], vcl, vdxc, sha(rd(DXC))))
    data = {}
    for name, p, pin in PINS:
        b = rd(p); data[p] = b
        row('R0 %s is its pin' % name, sha(b) == pin, '%s sha256 %s%s' % (rel(p), sha(b), '' if sha(b) == pin else
                                                                           ' (pin %s)' % pin))
    g, k4, th, k2 = (data[p] for p in (G1, KERNEL4, TREEH, K2B))

    def script(path, mode, cwd):
        p = subprocess.run([sys.executable, '-B', path, mode], env=ENV, capture_output=True, cwd=cwd, timeout=60)
        return p.returncode, p.stdout, p.stderr
    rc, coq, err = script(G1, 'coq', HERE)
    row('R1 g1.py coq is DXSQRT32_Kernel.v byte for byte and its pin', rc == 0 and coq == k4 and
        sha(coq) == PIN[KERNEL4], '%d bytes, sha256 %s%s' % (len(coq), sha(coq), '' if not err else '; stderr ' +
                                                              err.decode('utf-8', 'replace')[:80]))
    rc2, hdr, err2 = script(G1, 'header', HERE)
    m = module_from(g)
    def form(b, allow):
        bad = sorted(set(x for x in b if not (x == 10 or 32 <= x <= 126)))
        long = [i + 1 for i, l in enumerate(b.split(b'\n')) if len(l) > 120 and not allow(l)]
        return bad, long
    hb, hl = form(hdr, lambda l: l.startswith(b'#define S1_STEP'))
    kb, kl = form(coq, lambda l: False)
    priv = [mm.group(0) for mm in PRIVATE.finditer(hdr.decode('ascii', 'replace'))]
    row('R4 ASCII, LF, within 120; no private word anywhere in the header', not hb and not hl and not kb and not kl
        and not priv and b'\r' not in hdr + coq, 'header print %d lines, sha256 %s; private words %s'
        % (hdr.count(b'\n'), sha(hdr), priv or 'none'))
    rc3, tab, _ = script(G1, 'table', HERE)
    t = tab.decode('ascii', 'replace')
    missing = []
    for num, node, app, cf, hf, why in m.ROWS:
        for piece in ('%2d  %-6s app=%-5s coq: %s' % (num, node, app, cf),
                      'header: kind %s, text %s, class %s' % hf, 'why: %s' % why):
            if piece not in t: missing.append('row %d: %s' % (num, piece[:40]))
    for num, name, forms, why in m.CONSTRUCTS:
        if ('%2d  %s' % (num, name)) not in t or ('why: %s' % why) not in t: missing.append('construct %d' % num)
        for key, val in forms.items():
            vals = [', '.join('%s -> %s' % kv for kv in sorted(val.items()))] if isinstance(val, dict) else \
                (val if isinstance(val, list) else [val])
            for line in vals:
                if ('%-14s %s' % (key, line)) not in t: missing.append('construct %d %s' % (num, key))
    for rid, text in m.PRINTER_RULES:
        if ('%s  %s' % (rid, text)) not in t: missing.append(rid)
    for line in m.LEGEND:
        if line not in t: missing.append('legend')
    if m.CMP_WRAP not in t or ', '.join(m.HINTED) not in t: missing.append('CMP_WRAP or HINTED')
    row('R5 the table prints every field of every row, rule and legend', rc3 == 0 and not missing,
        '%d rows, %d constructs, %d printer rules' % (len(m.ROWS), len(m.CONSTRUCTS), len(m.PRINTER_RULES))
        if not missing else 'missing: %s' % '; '.join(missing[:6]))
    src = g.decode('ascii')
    imports = sorted(set(re.findall(r'(?m)^\s*(?:import|from)\s+([\w.]+)', src)))
    toks = [x for x in tokenize.generate_tokens(io.StringIO(src).readline)
            if x.type not in (tokenize.COMMENT, tokenize.STRING, tokenize.NL, tokenize.NEWLINE)]
    calls = [toks[i].string for i in range(1, len(toks) - 1) if toks[i].type == tokenize.NAME
             and toks[i + 1].string == '('
             and toks[i - 1].string != '.'
                 and toks[i].string in ('open', 'exec', 'eval', 'compile', '__import__', 'input')]
    row('R6 imports re and sys only; no builtin open, exec, eval, compile, input',
        imports == ['re', 'sys'] and not calls,
        'imports %s; calls %s' % (imports, calls or 'none'))

    pdir = os.path.join(rdir, 'plants')
    def plant(pid, base, old, new, fname):
        """A whole copy of base with old (which must occur exactly once) replaced by new, written to the run folder."""
        n = base.count(old)
        if n != 1: return None, 'the old text occurs %d times' % n
        b = base.replace(old, new)
        p = os.path.join(pdir, pid, fname); put(p, b)
        return p, 'copy %s sha256 %s' % (rel(p), sha(b))
    def run_plant(p):
        r = {}
        for mode in ('coq', 'header'):
            rc_, o, e = script(p, mode, os.path.dirname(p))
            if rc_ == 0: put(os.path.join(os.path.dirname(p), OUTNAME[mode]), o)
            else: put(os.path.join(os.path.dirname(p), 'refusal-%s.txt' % mode), e)
            r[mode] = (rc_, o, e)
        return r
    def show(r):
        return '; '.join('%s print %s' % (mode, ('sha256 %s' % sha(r[mode][1])) if r[mode][0] == 0 else
                                          'refused (exit %d)' % r[mode][0]) for mode in ('coq', 'header'))
    for pid, what, old, new, side in DESC + TABLE:
        p, note = plant(pid, g, old, new, 'g1.py')
        if p is None:
            row('R7 %s' % what, False, note); continue
        r = run_plant(p)
        okrun = r['coq'][0] == 0 and r['header'][0] == 0
        dc, dh = r['coq'][1] != coq, r['header'][1] != hdr
        want = {'both': (True, True), 'header': (False, True), 'coq': (True, False), 'none': (False, False)}[side]
        label = {'both': 'changes both prints', 'header': 'changes the header only',
                 'coq': 'changes the Coq print only',
                 'none': 'prints both files unchanged'}[side]
        row('R7 %s %s' % (what, label), okrun and (dc, dh) == want, 'Coq changed %s, header changed %s' % (dc, dh))
        info(note); info(show(r))
    def lint(h):
        names = re.findall(r'(?m)^FN\s+\w+\s+(\w+)\s*\(', h.decode('ascii', 'replace'))
        return names, [x for x in names if not x.startswith('s1_')]
    names, bad = lint(hdr)
    p, note = plant(PREFIX[0], g, PREFIX[1], PREFIX[2], 'g1.py')
    if p is None:
        row('R8 every FN function carries s1_; a copy without it is seen', False, note)
    else:
        r = run_plant(p)
        _, pbad = lint(r['header'][1]) if r['header'][0] == 0 else (None, [])
        row('R8 every FN function carries s1_; a copy without it is seen', names and not bad and pbad,
            '%d FN functions in the print, %d without the prefix; the copy: %d without the prefix'
            % (len(names), len(bad), len(pbad)))
        info(note); info(show(r))
    for pid, what, old, new in REFUSE:
        p, note = plant(pid, g, old, new, 'g1.py')
        if p is None:
            row('R9 the printer refuses %s' % what, False, note); continue
        r = run_plant(p)
        ok = all(r[mode][0] != 0 and r[mode][1] == b'' and b'printer rule P6' in r[mode][2]
                 for mode in ('coq', 'header'))
        row('R9 the printer refuses %s in both modes, printing nothing' % what, ok,
            r['coq'][2].decode('utf-8', 'replace').strip()[:90] or 'not refused')
        info(note); info(show(r))

    cdir = os.path.join(rdir, 'c')
    put(os.path.join(cdir, 'dxsqrt32_core.h'), th)
    tus = {'nohint.c': '#include "dxsqrt32_core.h"\nint main(void) { return (int)s1_sqrt32_k1b(1u); }\n',
           'plain.c': '#define S1_HINT(p) (p)\n#include "dxsqrt32_core.h"\nint main(void) { return '
               '(int)(s1_sqrt32_k1b(1u) ^ s1_sqrt32_k2b(1u)); }\n',
           'libs.c': '#include <stdlib.h>\n#include <stdio.h>\n#define S1_HINT(p) (p)\n#include "dxsqrt32_core.h"\nint '
               'main(void) { printf("%u", (unsigned)s1_sqrt32_k2b(4u)); return 0; }\n'}
    for n, src_ in tus.items(): put(os.path.join(cdir, n), src_.encode('ascii'))
    def cc(std, n):
        p = subprocess.run(['clang', '-std=' + std, '-Wall', '-Wextra', '-Werror', '-pedantic', '-fsyntax-only', n],
                           cwd=cdir, capture_output=True, text=True, timeout=120)
        return p.returncode, (p.stderr or p.stdout)
    r0, e0 = cc('c11', 'nohint.c')
    row('R10 without S1_HINT the header stops with its own message',
        r0 != 0 and 'define S1_HINT(p) before including' in e0,
        'clang exit %d' % r0)
    fails = []
    for std in ('c99', 'c11'):
        for n in ('plain.c', 'libs.c'):
            rr, ee = cc(std, n)
            if rr != 0: fails.append('%s %s: %s' % (std, n, ee.strip().split('\n')[0][:80]))
    row('R10 with S1_HINT: clean under c99 and c11, -Werror -pedantic, with and without libc headers', not fails,
        '4 compiles' if not fails else '; '.join(fails))

    row('R11 the header as the tree holds it is g1.py\'s print and its pin', rc2 == 0 and th == hdr and
        sha(th) == PIN[TREEH], '%s sha256 %s; the print sha256 %s' % (rel(TREEH), sha(th), sha(hdr)))

    def dxc(d, hv):
        cso = os.path.join(d, 'k2b-hv%s.cso' % hv)
        p = subprocess.run([DXC] + opts(hv) + ['-Fo', os.path.basename(cso), 'k2b.hlsl'], cwd=d, capture_output=True,
                           timeout=120)
        put(os.path.join(d, 'dxc-hv%s.txt' % hv), p.stdout + p.stderr)
        blob = rd(cso) if os.path.exists(cso) else None
        if blob is not None: written.append((rel(cso), sha(blob)))
        text = (p.stdout + p.stderr).decode('utf-8', 'replace')
        first = next((l.strip() for l in text.split('\n') if 'error' in l),
                     text.strip().split('\n')[0] if text.strip() else '')
        return p.returncode, p.stderr.decode('utf-8', 'replace'), text, blob, first
    def blob_note(blob):
        return 'blob sha256 %s, %d bytes; the recorded runs\' K2b blob: %s' % (sha(blob), len(blob),
                                                                            'yes' if sha(blob) == REG_K2B else 'no')
    true_blob = None
    for hv in ('2021', '2018'):
        d = os.path.join(rdir, 'hlsl', 'hv' + hv)
        put(os.path.join(d, 'k2b.hlsl'), k2); put(os.path.join(d, 'dxsqrt32_core.h'), th)
        rc_, err_, text, blob, first = dxc(d, hv)
        if hv == '2021':
            true_blob = blob
            row('R12 k2b.hlsl with the header beside it compiles at -HV 2021', rc_ == 0 and blob is not None
                and not err_.strip(),
                    ('dxc exit %d; ' % rc_) + (blob_note(blob) if blob else 'no blob; ' + first[:120]))
        else:
            row('R12 the same at -HV 2018 refuses with the header\'s #error message', rc_ != 0 and blob is None
                and MSG in text, 'dxc exit %d, %s; message %s; first error: %s'
                % (rc_, 'no blob' if blob is None else 'a blob', 'given' if MSG in text else 'absent', first[:160]))
    p, note = plant('no-hlsl-check', th, HLSL_CHECK, b'', 'dxsqrt32_core.h')
    if p is None:
        row('R12 plant on the row: the header without its HLSL check, at -HV 2018, gives no such message', False, note)
        row('R12 control: that copy compiles at -HV 2021', False, note)
    else:
        d = os.path.dirname(p); put(os.path.join(d, 'k2b.hlsl'), k2)
        rc_, err_, text, blob, first = dxc(d, '2018')
        row('R12 plant on the row: the header without its HLSL check, at -HV 2018, gives no such message',
            MSG not in text, 'dxc exit %d, %s; message %s; first error: %s'
            % (rc_, 'no blob' if blob is None else (blob_note(blob) + '; the true header\'s -HV 2021 blob: %s'
                                                    % ('yes' if true_blob is not None and blob == true_blob else 'no')),
               'given' if MSG in text else 'absent', first[:160] or 'none'))
        info(note)
        rc_, err_, text, blob, first = dxc(d, '2021')
        row('R12 control: that copy compiles at -HV 2021', rc_ == 0 and blob is not None and not err_.strip(),
            ('dxc exit %d; ' % rc_) + ((blob_note(blob) + '; the true header\'s -HV 2021 blob: %s'
                                         % ('yes' if true_blob is not None and blob == true_blob else 'no'))
                                        if blob else 'no blob; ' + first[:120]))

    changed = [name for name, p_, pin in PINS if sha(rd(p_)) != pin]
    row('R13 every pinned file is its pin at the end of the run', not changed,
        ', '.join(changed) or '%d files' % len(PINS))
    after = snap(WATCH)
    diff = sorted(k for k in set(before) | set(after) if before.get(k) != after.get(k))
    row('R13 kernel/coq/dxsqrt32 is as at the start', not diff,
        '%d files' % len(after) if not diff else 'changed: %s' % ', '.join(diff[:6]))

    manifest = ''.join('%s  %s\n' % (h, n) for n, h in written).encode('ascii')
    mp = os.path.join(rdir, 'MANIFEST.txt')
    with open(mp, 'xb') as f: f.write(manifest)
    info('%s: %d files written by this run, sha256 %s' % (rel(mp), len(written), sha(manifest)))
    bad_n = res.count(False)
    out.append('G1 V3 CHECKS %s: %d of %d rows' % ('FAILED' if bad_n else 'HELD', len(res) - bad_n, len(res)))
    text = '\n'.join(out) + '\n'
    with open(con, 'xb') as f: f.write(text.encode('ascii'))
    sys.stdout.write(text)
    return 1 if bad_n else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

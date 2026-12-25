# blob_check4.py RUN: the blob comparison of the dxsqrt32 demo, a step a reader runs on Windows with DXC. CI
# runs neither it nor check_g1v3.py. It runs the dxc.exe that the environment variable DXC names, and writes
# only under <RUN>/ beside this script: copies of the pinned inputs, .cso blobs, their -dumpbin listings, the
# planted files, and <RUN>-console.txt. Refuses a RUN that exists. Standard library only.
# Does DXC, at the options of the recorded runs, compile the demo's two kernels over the generated header
# dxsqrt32_core.h to the blobs whose sha256 the recorded exhaustive runs name?
# The files it is about, named by full sha256 in PIN: dxsqrt32_core.h and g1.py of kernel/coq/dxsqrt32/
# (C3 plants by changing g1.py's description), and this folder's k1b.hlsl and k2b.hlsl. Each is read once, in
# P0; every later row uses those bytes or the run folder's copies of them, never the tree again.
# Rows:
#   P0  pin: the four files' full sha256 are PIN's; on any difference the check refuses (exit 3) and compiles nothing;
#   V   DXC is release 1.8.2502.11 (dxcompiler and dxil), the release of the registry's blobs;
#   P1  plant of P0: for each of the four files, a whole copy with one bit changed (P1\, sha256 recorded) is refused
#       by P0's comparison, and only that file is named;
#   C1  the demo's k1b.hlsl and k2b.hlsl with the pinned header copied beside them: the registry's two blobs?
#   C2  the same with the pinned header copied into the run folder's C2\inc\, reached by -I there (as the
#       demo reaches it): the registry's blobs?
#   C2n control of C2: without -I, C2's k1b does not compile (the header is not beside it), so C2's blobs came
#       through -I;
#   C3a control of C3: the pinned g1.py's description prints the pinned header byte for byte; DECIDE['lets'][13] is
#       ulo = rlo + (3Q - 3); the index check refuses a fresh copy with lets[13] and lets[14] exchanged;
#   C3  plant: the header printed after ulo = rlo + (5Q - 3), written as a whole file (C3\, full sha256 recorded):
#       it differs from the pinned header in one line, K2b's blob differs from the registry's and K1b's does not
#       (K1b does not call the decision);
#   C5  every copy of a pinned file in the run folder still holds the pinned bytes after the compiles.
# What a pass shows: the shipped header, named by sha256, gives the same DXIL container, byte for byte, as the header
# the recorded exhaustive device and WARP runs compiled, so those runs ran the DXIL that the shipped text compiles to
# under this DXC.
# What it does not show: anything about another DXC release, the driver's compiler or a device.
import hashlib, os, re, shutil, subprocess, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); R = os.path.dirname(os.path.dirname(HERE))
DXC = os.environ.get('DXC') or sys.exit('blob_check4: set the environment variable DXC to the path of dxc.exe')
OPTS = ['-nologo', '-T', 'cs_6_0', '-E', 'main', '-HV', '2021', '-WX', '-Gis', '-O0']
REL = ('dxcompiler.dll: 1.8 - 1.8.2502.11', 'dxil.dll: 1.8(1.8.2502.11)')
REG = {'k1b': 'd0395a872413fc5c379cd4d7ca86fa79325c668c6f52b54cf04bbded3bf033da',
       'k2b': '5d4bd61f2dce52e5ffd9fd6f78316780c3b3b1847a387e20568f4915f7eff5c3'}
HDIR = os.path.join(R, 'kernel', 'coq', 'dxsqrt32')
SRC = {'dxsqrt32_core.h': os.path.join(HDIR, 'dxsqrt32_core.h'),
       'k1b.hlsl': os.path.join(HERE, 'k1b.hlsl'),
       'k2b.hlsl': os.path.join(HERE, 'k2b.hlsl'),
       'g1.py': os.path.join(HDIR, 'g1.py')}
PIN = {'dxsqrt32_core.h': '3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8',
       'k1b.hlsl': 'bf366dbae1eed44f005061894b116f6784c9638430f707194c5e20600ba380e7',
       'k2b.hlsl': '928afc170b2d489c6c30adefab62e32087f90c4a36c841aa333c866c8db2805c',
       'g1.py': '710b3b7d3aa5ed76519c092eaf2c319c13b587308fdc29088bc5c2bac0291e25'}
NAMES = ('dxsqrt32_core.h', 'k1b.hlsl', 'k2b.hlsl', 'g1.py')


def rd(p):
    with open(p, 'rb') as f: return f.read()
def sha(b): return hashlib.sha256(b).hexdigest()


def put(p, b):
    # a whole file, written once, read back and compared
    with open(p, 'xb') as f: f.write(b)
    back = rd(p)
    if back != b: raise SystemExit('blob_check3: the copy %s does not read back' % os.path.basename(p))
    return back


def pin_diff(files):
    # P0's comparison: the names whose bytes do not hash to their pin
    return [n for n in NAMES if sha(files[n]) != PIN[n]]


def clean(s):
    for r in (R, R.replace('\\', '/')): s = s.replace(r, '<root>')
    return ' '.join(s.split())[:200].encode('ascii', 'replace').decode()     # the console file is ASCII


def dxc(src, cso, cwd, inc=None):
    args = [DXC] + OPTS + (['-I', inc] if inc else []) + ['-Fo', cso, src]
    p = subprocess.run(args, capture_output=True, text=True, errors='replace', timeout=120, cwd=cwd)
    if p.returncode != 0 or p.stderr.strip() or not os.path.exists(cso):
        return None, 'exit %d %s' % (p.returncode, clean(p.stderr or p.stdout))
    lst = subprocess.run([DXC, '-nologo', '-dumpbin', cso], capture_output=True, text=True, errors='replace',
                         timeout=120, cwd=cwd).stdout
    with open(cso[:-4] + '.dis', 'x', encoding='utf-8', newline='\n') as f: f.write(lst)
    return rd(cso), lst


def load_g1(gb, path):
    # the pinned bytes of g1.py, run as a fresh module namespace (g1.py imports re and sys; it writes nothing)
    ns = {'__name__': 'g1plant'}
    exec(compile(gb, path, 'exec'), ns)
    return ns


def ulo_ok(ns):
    # C3's index check: DECIDE['lets'][13] is ulo = rlo + (3Q - 3), the operation the plant replaces
    v, k, Q = ns['v'], ns['k'], ns['Q']
    lets = ns['DECIDE']['lets']
    return len(lets) > 13 and lets[13] == ('ulo', ('add', v('rlo'), ('sub', ('mul', k(3), Q), k(3))))


def main(a):
    if len(a) != 1 or not re.fullmatch(r'dx-blob[0-9]+', a[0]): print('usage: blob_check4.py dx-blob<N>'); return 2
    run = a[0]; out_dir = os.path.join(HERE, run)
    if os.path.exists(out_dir): print('blob_check3: run %s exists' % run); return 2
    os.makedirs(out_dir)
    ver = ' '.join(subprocess.run([DXC, '--version'], capture_output=True, text=True).stdout.split())
    out, res = ['DX BLOB CHECK v3, run %s; %s; options %s' % (run, ver, ' '.join(OPTS))], []
    def row(name, ok, detail):
        res.append(bool(ok)); out.append('  %-66s %s  %s' % (name, 'ok' if ok else 'FAIL', detail))
    def info(s): out.append('      ' + s)
    def finish(verdict, code):
        out.append(verdict)
        text = '\n'.join(out) + '\n'
        with open(os.path.join(out_dir, run + '-console.txt'), 'xb') as f: f.write(text.encode('ascii'))
        sys.stdout.write(text)
        return code
    # P0, the pins: each file read once; nothing below reads the tree's copies again
    got = dict((n, rd(SRC[n])) for n in NAMES)
    bad = pin_diff(got)
    row('P0 the four domain files hash to their pins (full sha256)', not bad,
        'all four equal' if not bad else 'differ: ' + ', '.join(bad))
    for n in NAMES: info('%-16s sha256 %s %s' % (n, sha(got[n]), 'pinned' if n not in bad else 'PIN ' + PIN[n]))
    if bad:
        return finish('DX BLOB CHECK REFUSED: the pinned inputs differ (P0); nothing compiled', 3)
    d_in = os.path.join(out_dir, 'in'); os.makedirs(d_in)
    for n in NAMES: put(os.path.join(d_in, n), got[n])
    # V, the release
    row('V DXC is release 1.8.2502.11 (dxcompiler and dxil)', all(r in ver for r in REL), ver[:90])
    # P1, the plant of P0: one bit changed in a whole copy of each file
    d = os.path.join(out_dir, 'P1'); os.makedirs(d)
    named, ph = [], []
    for n in NAMES:
        b = bytearray(got[n]); b[len(b) // 2] ^= 0x01
        pb = put(os.path.join(d, n), bytes(b))
        named.append(pin_diff(dict(got, **{n: pb})) == [n]); ph.append((n, sha(pb), len(b) // 2))
    row('P1 plant of P0: each file with one bit changed is refused, by name', all(named),
        '%d of 4 refused naming that file only' % named.count(True))
    for n, h, off in ph: info('P1 planted %-16s (bit 0 of byte %d) sha256 %s' % (n, off, h))
    # C1, C2
    blobs = {}
    for tag in ('C1', 'C2'):
        d = os.path.join(out_dir, tag); os.makedirs(d)
        inc = None
        srcdir = d
        for n in ('k1b.hlsl', 'k2b.hlsl'): put(os.path.join(d, n), got[n])
        if tag == 'C1':
            put(os.path.join(d, 'dxsqrt32_core.h'), got['dxsqrt32_core.h'])
        else:
            inc = os.path.join(d, 'inc'); os.makedirs(inc)
            put(os.path.join(inc, 'dxsqrt32_core.h'), got['dxsqrt32_core.h'])
        for kname in ('k1b', 'k2b'):
            blob, lst = dxc(os.path.join(srcdir, kname + '.hlsl'), os.path.join(d, kname + '-O0.cso'), out_dir, inc)
            blobs[(tag, kname)] = (blob, lst)
            label = {'C1': 'demo %s, pinned header copied beside it: the registry\'s blob',
                     'C2': 'demo %s, pinned header copied to C2\\inc, -I there: registry\'s'}[tag] % kname
            if blob is None:
                row('%s %s' % (tag, label), False, lst); continue
            row('%s %s' % (tag, label), sha(blob) == REG[kname], 'sha256 %s, %d bytes' % (sha(blob), len(blob)))
    # C2n, the control of C2's route: no -I, no header beside the shader
    d = os.path.join(out_dir, 'C2')
    cso = os.path.join(d, 'k1b-noI.cso')
    p = subprocess.run([DXC] + OPTS + ['-Fo', cso, os.path.join(d, 'k1b.hlsl')], capture_output=True, text=True,
                       errors='replace', timeout=120, cwd=out_dir)
    m = re.search(r"(fatal error: [^\n]*)", p.stderr or '')
    msg = m.group(1) if m else clean(p.stderr or p.stdout)
    row('C2n control: without -I, C2\'s k1b does not compile', p.returncode != 0 and not os.path.exists(cso)
        and 'dxsqrt32_core.h' in msg and 'not found' in msg, 'exit %d; %s' % (p.returncode, clean(msg)))
    # C3a and C3, the plant: the pinned g1.py, its description changed in one operation
    d = os.path.join(out_dir, 'C3'); os.makedirs(d)
    gpath = os.path.join(d_in, 'g1.py')
    ns = load_g1(got['g1.py'], gpath)
    base = ns['emit_header']().encode('ascii')
    ULO = b"('ulo', ('add', v('rlo'), ('sub', ('mul', k(3), Q), k(3)))),"
    UHI = b"('uhi', ('add', v('rhi'), ('ltu', v('ulo'), v('rlo')))),"
    g = got['g1.py']; one = g.count(ULO) == 1 and g.count(UHI) == 1 and b'\x00' not in g
    xg = g.replace(ULO, b'\x00').replace(UHI, ULO).replace(b'\x00', UHI) if one else g
    dxa = os.path.join(out_dir, 'C3a'); os.makedirs(dxa); xpath = os.path.join(dxa, 'g1.py'); put(xpath, xg)
    info('C3a planted g1.py (the lines of lets 13 and 14 exchanged) sha256 %s, %d bytes' % (sha(xg), len(xg)))
    ns_x = load_g1(rd(xpath), xpath)
    idx_ok, idx_refuses = ulo_ok(ns), not ulo_ok(ns_x)
    row('C3a control: g1.py prints the pinned header; lets[13] is ulo (checked)', base == got['dxsqrt32_core.h']
        and idx_ok and idx_refuses, 'print %s; lets[13] ulo %s; exchanged copy refused %s' % (
            'equal' if base == got['dxsqrt32_core.h'] else 'DIFFERS (sha256 %s)' % sha(base), idx_ok, idx_refuses))
    if not idx_ok:
        row('C3 plant (ulo = rlo + (5Q - 3))', False, 'not run: lets[13] is not ulo = rlo + (3Q - 3)')
    else:
        pg = g.replace(ULO, ULO.replace(b"k(3), Q", b"k(5), Q"))
        ppath = os.path.join(d, 'g1.py'); put(ppath, pg)
        info('C3 planted g1.py (ulo = rlo + (5Q - 3)) sha256 %s, %d bytes' % (sha(pg), len(pg)))
        ns_p = load_g1(rd(ppath), ppath)
        planted = put(os.path.join(d, 'dxsqrt32_core.h'), ns_p['emit_header']().encode('ascii'))
        pl, tl = planted.split(b'\n'), got['dxsqrt32_core.h'].split(b'\n')
        lines = [i + 1 for i in range(max(len(pl), len(tl))) if i >= len(pl) or i >= len(tl) or pl[i] != tl[i]]
        for n in ('k1b.hlsl', 'k2b.hlsl'): put(os.path.join(d, n), got[n])
        b1, _ = dxc(os.path.join(d, 'k1b.hlsl'), os.path.join(d, 'k1b-O0.cso'), out_dir)
        b2, _ = dxc(os.path.join(d, 'k2b.hlsl'), os.path.join(d, 'k2b-O0.cso'), out_dir)
        ok = (len(pl) == len(tl) and len(lines) == 1 and b1 is not None and b2 is not None
              and sha(b2) != REG['k2b'] and sha(b1) == REG['k1b'])
        w2 = 'differs' if b2 and sha(b2) != REG['k2b'] else 'SAME/none'
        w1 = 'registry\'s' if b1 and sha(b1) == REG['k1b'] else 'OTHER/none'
        row('C3 plant (ulo = rlo + (5Q - 3)): K2b\'s blob differs, K1b\'s does not', ok,
            'header lines changed %s; k2b %s; k1b %s' % (lines, w2, w1))
        info('C3 planted dxsqrt32_core.h sha256 %s, %d bytes' % (sha(planted), len(planted)))
        info('C3 k2b-O0.cso sha256 %s' % (sha(b2) if b2 else 'none'))
        info('C3 k1b-O0.cso sha256 %s' % (sha(b1) if b1 else 'none'))
    # C5, the copies after the compiles
    copies = [(os.path.join(d_in, n), n) for n in NAMES]
    copies += [(os.path.join(out_dir, t, n), n) for t in ('C1', 'C2', 'C3') for n in ('k1b.hlsl', 'k2b.hlsl')]
    copies += [(os.path.join(out_dir, 'C1', 'dxsqrt32_core.h'), 'dxsqrt32_core.h'),
               (os.path.join(out_dir, 'C2', 'inc', 'dxsqrt32_core.h'), 'dxsqrt32_core.h')]
    same = [os.path.exists(p_) and sha(rd(p_)) == PIN[n] for p_, n in copies]
    row('C5 every copy of a pinned file in the run still holds its pinned bytes', all(same),
        '%d of %d copies' % (same.count(True), len(same)))
    nbad = res.count(False)
    return finish('DX BLOB CHECK v3 %s: %d of %d rows' % ('FAILED' if nbad else 'HELD', len(res) - nbad, len(res)),
                  1 if nbad else 0)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

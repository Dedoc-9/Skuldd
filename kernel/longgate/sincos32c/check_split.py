"""check_split.py --root ROOT --parts DIR --assembly CONSOLE: the verdict of the long gate of sincos32c run in parts.

Rulings HT-1 (a) of 2026-12-14 and HL-2 (a) of 2026-12-15. Written by the assistant (Opus 5.5), 2026-12-14
(UTC). Standard library only; reads only.

ROOT is a checkout of the repository. DIR holds one folder per part, each named part-<FAMILY> and holding
console.txt (lg_part.sh's output, after one line "host-image-id ID" written by the job) and vo/<NAME>.vo, the
part's compiled slices. CONSOLE is the assembly job's console: one line "host-image-id ID", then lg_in.sh's output
on a fresh tree holding the 160 compiled slices of the parts and nothing else compiled.

What the expected bytes are: the 19 sources of FILES.txt from ROOT (sincos32c/X.v from kernel/coq/sincos32c,
sincos32c_clear/X.v from kernel/longgate/sincos32c), FILES.txt, lg_in.sh and SLICES-SHA256.txt from
kernel/longgate/sincos32c, and the generator's 161 outputs as SLICES-SHA256.txt lists them. The slices are the 160
names of that list other than CRQ_Slices; a family is a name's part before its "_".

Rows (each "ok" or "FAIL" with its detail), then one verdict line, the last:
  PARTS     one part folder per family of the list, and no other; each console is lg_part.sh's for that family
  START     every part's tree-start, and the assembly's, gives each expected file its expected sha256 and holds no
            other source; no part starts with a compiled file; the assembly starts with exactly the 160 compiled
            slices and no other compiled file
  FILES     every console compiled the 19 sources in FILES.txt's order, each with exit 0
  SLICES    each part compiled exactly its family's slices, each once, exit 0, no time cap reached
  NDEFS     CRQ_NDefs.vo has one sha256 in every part, and the assembly's tree-final gives it the same
  VO        each slice's compiled file, as uploaded, has the sha256 its part printed, and the assembly's tree-start
            gives it the same
  IMAGE     every console names one and the same image id, and one coqc version
  KEPT      the assembly printed "kept" for each of the 160 slices and compiled none
  ASM       the assembly's CRQ_Slices.v compiled with exit 0
  PA        its output holds one Axioms block naming exactly the axioms of kernel/coq/gate/expected-pa-flocq4.txt
  PROBE     LG2_Probe exit 0 and LG2_ProbeNeg exit not 0
  CANARY    canary true exit 0 and canary false exit not 0
  END       every part printed part-end and the assembly lg-end
Last line: "LONG GATE SPLIT HELD: n of n rows" (exit 0) or "LONG GATE SPLIT RED: k of n rows failed" (exit 1);
"LONG GATE SPLIT REFUSED: ..." (exit 2) on a missing input.

What a HELD does not show: that CRQ_CLEAR is what SINCOS32_CR needs (the gated folder's implication, in CI); that
the virtual machine, which closes each slice's check at coqc's Qed, computes what Coq's kernel would (coqchk is a
separate run); anything about a host or image but the one named.
"""
import argparse
import hashlib
import os
import re
import sys

sys.dont_write_bytecode = True
COMPILED = ('.vo', '.vos', '.vok', '.glob', '.aux')
NAME_RE = re.compile(r"^([A-Za-z_][A-Za-z0-9_.']*) :(.*)$")
LG = 'kernel/longgate/sincos32c'


def sha(b):
    return hashlib.sha256(b).hexdigest()


def read(p):
    with open(p, 'rb') as f:
        return f.read()


def lines(p):
    return read(p).decode('utf-8', 'replace').splitlines()


def block(con, name):
    b = [i for i, l in enumerate(con) if l == name + ' begin']
    e = [i for i, l in enumerate(con) if l == name + ' end']
    if len(b) != 1 or len(e) != 1 or e[0] < b[0]:
        return None
    d = {}
    for l in con[b[0] + 1:e[0]]:
        m = re.match(r'^([0-9a-f]{64})  \./(\S+)$', l)
        if not m or m.group(2) in d:
            return None
        d[m.group(2)] = m.group(1)
    return d


def norm(s):
    return ' '.join(s.split())


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', required=True)
    ap.add_argument('--parts', required=True)
    ap.add_argument('--assembly', required=True)
    a = ap.parse_args()
    try:
        files = [l for l in lines(os.path.join(a.root, LG, 'FILES.txt')) if l.strip()]
        listed = {}
        for l in lines(os.path.join(a.root, LG, 'SLICES-SHA256.txt')):
            m = re.match(r'^([0-9a-f]{64})  (sincos32c_clear/[A-Za-z0-9_]+\.v)$', l)
            if not m:
                raise ValueError('SLICES-SHA256.txt line not read: %r' % l[:80])
            listed[m.group(2)] = m.group(1)
        expect = dict(listed)
        for f in files:
            src = f.replace('sincos32c_clear/', LG + '/') if f.startswith('sincos32c_clear/') else 'kernel/coq/' + f
            expect[f] = sha(read(os.path.join(a.root, src)))
        for f in ('FILES.txt', 'lg_in.sh', 'SLICES-SHA256.txt'):
            expect[f] = sha(read(os.path.join(a.root, LG, f)))
        asm = lines(a.assembly)
    except (OSError, ValueError) as e:
        print('LONG GATE SPLIT REFUSED: %s' % e)
        sys.exit(2)
    slices = sorted(p[len('sincos32c_clear/'):-2] for p in listed if not p.endswith('/CRQ_Slices.v'))
    fams = {}
    for n in slices:
        fams.setdefault(n.split('_')[0], []).append(n)
    rows = []

    def row(name, ok, detail):
        rows.append((name, bool(ok), detail))

    # PARTS
    parts, bad = {}, []
    for d in sorted(os.listdir(a.parts)):
        if not d.startswith('part-'):
            continue
        fam = d[len('part-'):]
        try:
            con = lines(os.path.join(a.parts, d, 'console.txt'))
        except OSError:
            bad.append('%s: no console' % d)
            continue
        head = [l for l in con if l.startswith('part-begin ')]
        if len(head) != 1 or not head[0].startswith('part-begin family %s ' % fam):
            bad.append('%s: its console is not the part of %s' % (d, fam))
        parts[fam] = con
    miss = sorted(set(fams) - set(parts))
    extra = sorted(set(parts) - set(fams))
    row('PARTS', not bad and not miss and not extra,
        '%d parts for %d families; missing %s; extra %s%s' % (
            len(parts), len(fams), ','.join(miss) or 'none', ','.join(extra) or 'none',
            ('; ' + '; '.join(bad[:3])) if bad else ''))
    consoles = [('part-' + f, parts[f]) for f in sorted(parts)] + [('assembly', asm)]

    # START
    bad = []
    starts = {}
    for name, con in consoles:
        st = block(con, 'tree-start')
        if st is None:
            bad.append('%s: no readable tree-start' % name)
            continue
        starts[name] = st
        for p, h in expect.items():
            if st.get(p) != h:
                bad.append('%s: %s %s' % (name, p, 'absent' if p not in st else 'differs'))
        srcs = [p for p in st if p.endswith('.v') and p not in expect]
        if srcs:
            bad.append('%s: other sources %s' % (name, ','.join(srcs[:3])))
        comp = sorted(p for p in st if p.endswith(COMPILED))
        if name == 'assembly':
            want = sorted('sincos32c_clear/%s.vo' % n for n in slices)
            if comp != want:
                bad.append('assembly: %d compiled files at the start, not the 160 slices' % len(comp))
        elif comp:
            bad.append('%s: %d compiled files at the start' % (name, len(comp)))
    row('START', not bad, '%d consoles read; %s' % (len(starts), '; '.join(bad[:4]) or 'every expected file as listed'))

    # FILES
    bad = []
    for name, con in consoles:
        got = []
        for l in con:
            m = re.match(r'^coqc (\S+) exit (\d+) secs \d+( peak-kB \d+)?$', l)
            if m and m.group(1) != 'sincos32c_clear/CRQ_Slices.v':
                got.append((m.group(1), m.group(2)))
        if [g[0] for g in got] != files or any(g[1] != '0' for g in got):
            bad.append('%s: %d compile lines, not the 19 with exit 0' % (name, len(got)))
    row('FILES', not bad, '; '.join(bad[:4]) or '%d consoles, 19 sources each, exit 0' % len(consoles))

    # SLICES and VO (the part's side)
    bad, vobad, ndefs, printed = [], [], {}, {}
    for fam in sorted(parts):
        con = parts[fam]
        seen = []
        for l in con:
            m = re.match(r'^slice (\S+) (exit (\d+) secs \d+ peak-kB \d+|timeout yes|kept|absent)$', l)
            if m:
                seen.append(m.group(1))
                if m.group(3) != '0':
                    bad.append('%s: slice %s %s' % (fam, m.group(1), m.group(2)))
        if sorted(seen) != sorted(fams.get(fam, [])):
            bad.append('%s: compiled %d slices, not its %d' % (fam, len(seen), len(fams.get(fam, []))))
        for l in con:
            m = re.match(r'^vo (sincos32c_clear/\S+\.vo) ([0-9a-f]{64}|absent)$', l)
            if not m:
                continue
            if m.group(1) == 'sincos32c_clear/CRQ_NDefs.vo':
                ndefs[fam] = m.group(2)
                continue
            n = m.group(1)[len('sincos32c_clear/'):-3]
            printed[n] = m.group(2)
            try:
                up = sha(read(os.path.join(a.parts, 'part-' + fam, 'vo', n + '.vo')))
            except OSError:
                up = 'not uploaded'
            if up != m.group(2):
                vobad.append('%s: %s.vo %s' % (fam, n, up if up == 'not uploaded' else 'uploaded bytes differ'))
    row('SLICES', not bad, '; '.join(bad[:4]) or '%d slices, each once, exit 0' % sum(len(v) for v in fams.values()))
    ast = starts.get('assembly', {})
    for n in slices:
        if n not in printed:
            vobad.append('%s.vo: no part printed it' % n)
        elif ast.get('sincos32c_clear/%s.vo' % n) != printed[n]:
            vobad.append('%s.vo: the assembly started with other bytes' % n)
    row('VO', not vobad, '; '.join(vobad[:4]) or '160 compiled slices, uploaded and loaded as printed')

    # NDEFS
    fin = block(asm, 'tree-final') or {}
    vals = set(ndefs.values())
    afin = fin.get('sincos32c_clear/CRQ_NDefs.vo')
    row('NDEFS', len(ndefs) == len(parts) and len(vals) == 1 and afin in vals,
        'parts %d of %d, %d distinct values; the assembly\'s %s' % (
            len(ndefs), len(parts), len(vals), (afin or 'absent')[:16]))

    # IMAGE
    ids, vers = set(), set()
    for name, con in consoles:
        ids.update(l.split(' ', 1)[1] for l in con if l.startswith('host-image-id '))
        vers.update(l for l in con if l.startswith('coqc-version '))
    n_id = sum(1 for _, con in consoles if sum(1 for l in con if l.startswith('host-image-id ')) == 1)
    row('IMAGE', n_id == len(consoles) and len(ids) == 1 and len(vers) == 1,
        '%d of %d consoles name one image; distinct ids %d, coqc versions %d' % (
            n_id, len(consoles), len(ids), len(vers)))

    # KEPT
    kept = [l.split()[1] for l in asm if re.match(r'^slice \S+ kept$', l)]
    other = [l for l in asm if re.match(r'^slice \S+ (exit|timeout|absent)', l)]
    row('KEPT', sorted(kept) == slices and not other,
        '%d kept, %d compiled or absent' % (len(kept), len(other)))

    # ASM
    asm_ok = [l for l in asm if re.match(r'^coqc sincos32c_clear/CRQ_Slices\.v exit 0 secs \d+ peak-kB \d+$', l)]
    row('ASM', len(asm_ok) == 1, asm_ok[0] if asm_ok else 'no "exit 0" line for CRQ_Slices.v')

    # PA
    want = sorted(norm(l) for l in lines(os.path.join(a.root, 'kernel/coq/gate/expected-pa-flocq4.txt')) if l.strip())
    b = [i for i, l in enumerate(asm) if l == '==== CRQ_Slices.v output begins']
    e = [i for i, l in enumerate(asm) if l == '==== CRQ_Slices.v output ends']
    got, nblk = [], 0
    if len(b) == 1 and len(e) == 1 and b[0] < e[0]:
        part = asm[b[0] + 1:e[0]]
        nblk = part.count('Axioms:')
        cur = None
        on = False
        for l in part:
            if l == 'Axioms:':
                on = True
                continue
            if not on:
                continue
            m = NAME_RE.match(l)
            if m:
                if cur:
                    got.append(norm(cur))
                cur = l
            elif l.startswith('  ') and cur:
                cur += ' ' + l
            else:
                if cur:
                    got.append(norm(cur))
                cur = None
                on = False
        if cur:
            got.append(norm(cur))
    row('PA', nblk == 1 and sorted(got) == want,
        '%d Axioms blocks; %d axioms named, %d expected; %s' % (
            nblk, len(got), len(want), 'equal' if sorted(got) == want else 'not equal'))

    # PROBE and CANARY
    def code(pat):
        v = [l.rsplit(' ', 1)[1] for l in asm if re.match(pat, l)]
        return v[0] if len(v) == 1 else None
    p1, p2 = code(r'^probe LG2_Probe exit \d+$'), code(r'^probe LG2_ProbeNeg exit \d+$')
    row('PROBE', p1 == '0' and p2 not in (None, '0'), 'probe exit %s, its negative twin exit %s' % (p1, p2))
    c1, c2 = code(r'^canary true exit \d+$'), code(r'^canary false exit \d+$')
    row('CANARY', c1 == '0' and c2 not in (None, '0'), 'canary true exit %s, false exit %s' % (c1, c2))

    # END
    nend = sum(1 for f in parts if any(l.startswith('part-end at ') for l in parts[f]))
    aend = any(l.startswith('lg-end at ') for l in asm)
    row('END', nend == len(parts) and aend, '%d of %d parts ended; assembly %s' % (
        nend, len(parts), 'ended' if aend else 'did not end'))

    for name, ok, detail in rows:
        print('  %-7s %-4s %s' % (name, 'ok' if ok else 'FAIL', detail[:300]))
    nf = sum(1 for r in rows if not r[1])
    if nf:
        print('LONG GATE SPLIT RED: %d of %d rows failed' % (nf, len(rows)))
        sys.exit(1)
    print('LONG GATE SPLIT HELD: %d of %d rows' % (len(rows), len(rows)))
    sys.exit(0)


if __name__ == '__main__':
    main()

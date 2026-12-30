# mk_slices.py TREE OUT: writes the slices of the all-classes run for CRQ_CLEAR (LG-1 a), version 2 of the
# statements, FLAT (no subfolder: the tier's checks refuse a .v file in a subfolder):
#   OUT/sincos32c_clear/NAME.v       one file a slice: one or more lemmas "all_range CHECK depth lo = true", each
#                                    closed by the virtual machine once at Qed
#   OUT/sincos32c_clear/CRQ_Slices.v the assembly: the five family statements of CRQ_Narrow.clear_of_families from
#                                    the slices, then CRQ_CLEAR_proved : CRQ_CLEAR, and from it the last theorem,
#                                    SINCOS32_CR_proved : SINCOS32_CR, the kernel's statement with no condition
#   OUT/SLICE-LIST.txt               the slice names in run order (longest first)
#   OUT/SLICE-PLAN.txt               every lemma: file, name, check, lo, hi, how many numerators
#   OUT/SLICES-SHA256.txt            the sha256 of the 161 .v files written (160 slices and the assembly), sorted
# It reads TREE/sincos32c/CRQ_Consts.v for the kernel's constants (to choose how many series terms each slice
# uses; the choice affects only the run time, never soundness: a check that does not say yes falls back to the
# kernel's own). Deterministic: the same CRQ_Consts.v gives the same bytes. Standard library only.
# Ported from version 1's pfgate/mk_slices.py (sha256 d534ef0d58c5261bcd704e32bf30002613ca360c0c93c9cb12a9f5c3d920367b).
# What changed: the output paths (flat folder sincos32c_clear, logical path MKF.sincos32c_clear, a working name;
# an output root apart from the tree read), the import lines of the two kinds of file written (no file of the
# outside reviewer: its import, which opened Z_scope and then R_scope, is replaced by those two scope lines;
# CRQ_Clear.v added), the header comments, and the list of sha256. The choice of slices and lemmas is version 1's.
# Since 2026-12-29 the assembly ends with SINCOS32_CR_proved again, as version 1's did: CRQ_CLEAR_proved given to
# CRQ_Main.SINCOS32_CR_OF_CLEAR_proved, then Print Assumptions of the result. Before, it ended with CRQ_CLEAR_proved
# and its Print Assumptions. The 160 slices keep their bytes.
# Written by the assistant, 2026-11-27, 2026-11-29 and 2026-12-29 (UTC).
import hashlib
import os
import re
import sys

tree = sys.argv[1]
out = sys.argv[2]
SUB = 'sincos32c_clear'

text = open(tree + '/sincos32c/CRQ_Consts.v', encoding='utf-8').read()


def consts(name):
    m = re.search(r'Definition ' + name + r' : list Z :=\s*\[(.*?)\]\.', text, flags=re.S)
    return [int(x) for x in re.findall(r'\d+', m.group(1))]


A48 = [c >> 72 for c in consts('CRQ_A')]
B48 = [c >> 72 for c in consts('CRQ_B')]


def rem48(cs, n, j):
    h = cs[n] if n < len(cs) else 0
    return ((h + 2) >> ((6 + 2 * j) * n)) + 1


def pick(cs, j, limit):
    n = 1
    while rem48(cs, n, j) > limit:
        n += 1
    return n


def ns(j):
    return pick(A48, j, 1 << 16)


def nc(j):
    return pick(B48, j, 1 << 13)


M23 = 1 << 23
M20 = 1 << 20

files = []      # (name, [lemma dict], estimated milliseconds)
families = {}   # family -> [lemma dict], in increasing lo


def lemma(kind, d, lo, **kw):
    it = {'kind': kind, 'd': d, 'lo': lo, 'hi': lo + (1 << d)}
    it.update(kw)
    return it


def check_text(it):
    if it['kind'] == 'both':
        return '(both_ok %d%%nat %d%%nat %d %d)' % (it['ns'], it['nc'], it['j'], it['k'])
    if it['kind'] == 'sin':
        return '(sin_ok %d%%nat %d %d)' % (it['n'], it['j'], it['k'])
    return 'grp'


def cost(it):
    n = 1 << it['d']
    if it['kind'] == 'both':
        return n * (0.06 + 0.022 * (it['ns'] + it['nc']))
    if it['kind'] == 'sin':
        return n * (0.04 + 0.011 * it['n'])
    return n * 0.065


def add_file(name, fam, items):
    for i, it in enumerate(items):
        it['file'] = name
        it['name'] = 'sl%d' % i
        families.setdefault(fam, []).append(it)
    files.append((name, items, sum(cost(it) for it in items)))


def low_ranges(make):
    """the ranges [2^d, 2^(d+1)) for d = 0..22 as eight files' worth of lemmas"""
    res = [[make(d, 1 << d) for d in range(20)]]
    res.append([make(20, 1 << 20)])
    for d in (21, 22):
        for i in range(1 << (d - 20)):
            res.append([lemma_split(make, d, (1 << d) + i * M20)])
    return res


def lemma_split(make, d, lo):
    it = make(d, lo)
    it['d'] = 20
    it['hi'] = lo + M20
    it['lo'] = lo
    return it


# family 26: the classes of exponents 3 to 26, as numerators 1 .. 2^23 at exponent 26
def make26(d, lo):
    j = 22 - d
    return lemma('both', d, lo, ns=ns(j), nc=nc(j), j=j, k=26)


groups = low_ranges(make26)
groups[0].append(lemma('both', 0, M23, ns=ns(0), nc=nc(0), j=0, k=26))
for i, items in enumerate(groups):
    add_file('F26_%02d' % i, 'f26', items)

# exponents 27 to 39: both functions, eight slices an exponent
for k in range(27, 40):
    j = k - 27
    for i in range(8):
        add_file('K%d_%d' % (k, i), 'k%d' % k,
                 [lemma('both', 20, M23 + i * M20, ns=ns(j), nc=nc(j), j=j, k=k)])

# exponents 40 to 43: the sine alone (the cosine is CRQ_Narrow.cos_far)
for k in range(40, 44):
    j = k - 27
    for i in range(8):
        add_file('S%d_%d' % (k, i), 's%d' % k, [lemma('sin', 20, M23 + i * M20, n=ns(j), j=j, k=k)])

# exponents 44 to 149: one check a mantissa
for i in range(8):
    add_file('G_%d' % i, 'g', [lemma('grp', 20, M23 + i * M20)])

# the subnormal inputs: exponent 149, numerators 1 .. 2^23 - 1, the sine alone
groups = low_ranges(lambda d, lo: lemma('sin', d, lo, n=1, j=30, k=149))
for i, items in enumerate(groups):
    add_file('U_%02d' % i, 'sub', items)

for fam, items in families.items():
    items.sort(key=lambda it: it['lo'])
    for a, b in zip(items, items[1:]):
        assert a['hi'] == b['lo'], (fam, a, b)
assert families['f26'][0]['lo'] == 1 and families['f26'][-1]['hi'] == M23 + 1
assert families['sub'][0]['lo'] == 1 and families['sub'][-1]['hi'] == M23
for fam in families:
    if fam not in ('f26', 'sub'):
        assert families[fam][0]['lo'] == M23 and families[fam][-1]['hi'] == 2 * M23, fam

HEAD = ('(* generated by gen/mk_slices.py (version 2 of the statements); do not edit. One slice of the all-classes\n'
        '   run for CRQ_CLEAR (LG-1 a): each lemma is one computation in the virtual machine, checked once at Qed.\n'
        '   A proof file in scratch. *)\n'
        'From Coq Require Import ZArith Bool.\n'
        'From MKF.sincos32c_clear Require Import CRQ_NDefs.\n'
        'Local Open Scope Z_scope.\n')

written = {}    # relative path -> bytes


def write(rel, body):
    data = body.encode('ascii')
    path = out + '/' + rel
    d = os.path.dirname(path)
    if d:
        os.makedirs(d, exist_ok=True)
    with open(path, 'wb') as f:
        f.write(data)
    written[rel] = data


for name, items, _ in files:
    body = HEAD
    for it in items:
        body += ('Lemma %s : all_range %s %d%%nat %d = true.\n'
                 'Proof. vm_cast_no_check (eq_refl true). Qed.\n' % (it['name'], check_text(it), it['d'], it['lo']))
    write('%s/%s.v' % (SUB, name), body)


def term(it, var, cl):
    ref = '%s.%s' % (it['file'], it['name'])
    if it['kind'] == 'both':
        return ('(range_both %d%%nat %d%%nat %d %d %d%%nat %d %d ltac:(discriminate) ltac:(discriminate)\n'
                '       ltac:(lia) eq_refl %s %s ltac:(lia) %s)'
                % (it['ns'], it['nc'], it['j'], it['k'], it['d'], it['lo'], it['hi'], ref, var, cl))
    if it['kind'] == 'sin':
        return ('(range_sin %d%%nat %d %d %d%%nat %d %d ltac:(discriminate) ltac:(lia) eq_refl\n'
                '       %s %s ltac:(lia) %s)'
                % (it['n'], it['j'], it['k'], it['d'], it['lo'], it['hi'], ref, var, cl))
    return '(range_plain grp %d%%nat %d %d eq_refl %s %s ltac:(lia))' % (it['d'], it['lo'], it['hi'], ref, var)


def chain(items, var, cl):
    res = ''
    for i, it in enumerate(items[:-1]):
        res += ('  destruct (Z_lt_le_dec %s %d) as [H%d|H%d];\n    [exact %s|].\n'
                % (var, it['hi'], i, i, term(it, var, cl)))
    res += '  exact %s.\n' % term(items[-1], var, cl)
    return res


names = [name for name, _, _ in files]
req = ''
line = 'From MKF.%s Require' % SUB
for n in names:
    if len(line) + 1 + len(n) > 110:
        req += line + '\n'
        line = ' '
    line += ' ' + n
req += line + '.\n'

asm = ('(* generated by gen/mk_slices.py (version 2 of the statements); do not edit. The assembly of the all-classes\n'
       '   run for CRQ_CLEAR (LG-1 a): the five family statements of CRQ_Narrow.clear_of_families from the %d slices\n'
       '   of sincos32c_clear, then CRQ_CLEAR_proved : CRQ_CLEAR, and with the implication that sincos32c proves the\n'
       '   last theorem, SINCOS32_CR_proved : SINCOS32_CR, which has no condition. It compiles only when every slice\n'
       '   has been compiled. *)\n'
       'From Coq Require Import ZArith Reals Lia Bool List.\n'
       'From MKF.sincos32c Require Import CRQ_Consts CRQ_Kernel CRQ_Clear SINCOS32_CR_Statement CRQ_Format.\n'
       'From MKF.sincos32c Require Import CRQ_Fold CRQ_Main.\n'
       'From MKF.%s Require Import CRQ_Check CRQ_NDefs CRQ_Narrow.\n' % (len(files), SUB))
asm += req
asm += ('Local Open Scope Z_scope.\n'
        'Local Open Scope R_scope.\n'
        'Local Open Scope Z_scope.\n\n'
        'Lemma class26 : forall m : Z, 0 < m <= 8388608 -> crq_class m 26.\n'
        'Proof. intros m H. left. split; [lia|]. split; [lia|]. change (2 ^ 26) with 67108864. lia. Qed.\n\n'
        'Lemma classK : forall k un : Z, 27 <= k <= 149 -> 8388608 <= un < 16777216 -> crq_class un k.\n'
        'Proof. intros k un Hk Hun. right. left. split; assumption. Qed.\n\n'
        'Lemma classSub : forall un : Z, 0 < un < 8388608 -> crq_class un 149.\n'
        'Proof. intros un H. right. right. split; [reflexivity | exact H]. Qed.\n\n')

asm += ('Lemma fam_26 : forall m : Z, 0 < m <= 8388608 -> clear_at m 26.\nProof.\n'
        '  intros m Hm. pose proof (class26 m Hm) as Hcl.\n' + chain(families['f26'], 'm', 'Hcl') + 'Qed.\n\n')

for k in range(27, 40):
    asm += ('Lemma fam_%d : forall un : Z, 8388608 <= un < 16777216 -> clear_at un %d.\nProof.\n'
            '  intros un Hun. pose proof (classK %d un ltac:(lia) Hun) as Hcl.\n' % (k, k, k)
            + chain(families['k%d' % k], 'un', 'Hcl') + 'Qed.\n\n')
asm += ('Lemma fam_k : forall k un : Z, 27 <= k <= 39 -> 8388608 <= un < 16777216 -> clear_at un k.\nProof.\n'
        '  intros k un Hk Hun.\n')
for k in range(27, 40):
    asm += '  destruct (Z.eq_dec k %d) as [E%d|E%d]; [subst k; exact (fam_%d un Hun)|].\n' % (k, k, k, k)
asm += '  exfalso; lia.\nQed.\n\n'

for k in range(40, 44):
    asm += ('Lemma fam_s%d : forall un : Z, 8388608 <= un < 16777216 -> sin_clear un %d.\nProof.\n'
            '  intros un Hun. pose proof (classK %d un ltac:(lia) Hun) as Hcl.\n' % (k, k, k)
            + chain(families['s%d' % k], 'un', 'Hcl') + 'Qed.\n\n')
asm += ('Lemma fam_s : forall k un : Z, 40 <= k <= 43 -> 8388608 <= un < 16777216 -> sin_clear un k.\nProof.\n'
        '  intros k un Hk Hun.\n')
for k in range(40, 44):
    asm += '  destruct (Z.eq_dec k %d) as [E%d|E%d]; [subst k; exact (fam_s%d un Hun)|].\n' % (k, k, k, k)
asm += '  exfalso; lia.\nQed.\n\n'

asm += ('Lemma fam_g : forall un : Z, 8388608 <= un < 16777216 -> grp un = true.\nProof.\n'
        '  intros un Hun.\n' + chain(families['g'], 'un', '') + 'Qed.\n\n')

asm += ('Lemma fam_sub : forall un : Z, 0 < un < 8388608 -> sin_clear un 149.\nProof.\n'
        '  intros un Hun. pose proof (classSub un Hun) as Hcl.\n' + chain(families['sub'], 'un', 'Hcl') + 'Qed.\n\n')

asm += ('Theorem CRQ_CLEAR_proved : CRQ_CLEAR.\n'
        'Proof. exact (clear_of_families fam_26 fam_k fam_s fam_g fam_sub). Qed.\n\n'
        '(* the statement of sincos32c/SINCOS32_CR_Statement.v, all four clauses, with nothing left to assume *)\n'
        'Theorem SINCOS32_CR_proved : SINCOS32_CR.\n'
        'Proof. exact (SINCOS32_CR_OF_CLEAR_proved CRQ_CLEAR_proved). Qed.\n\n'
        'Print Assumptions SINCOS32_CR_proved.\n')
write(SUB + '/CRQ_Slices.v', asm)

order = sorted(files, key=lambda f: (-f[2], f[0]))
listing = ''.join(name + '\n' for name, _, _ in order)

plan = '# file lemma check depth lo hi numerators\n'
total = 0
for name, items, _ in files:
    for it in items:
        plan += '%s %s %s %d %d %d %d\n' % (name, it['name'], check_text(it).replace('%nat', ''), it['d'],
                                             it['lo'], it['hi'], 1 << it['d'])
        total += 1 << it['d']
plan += '# %d files, %d lemmas, %d numerators checked\n' % (
    len(files), sum(len(items) for _, items, _ in files), total)

sums = ''.join('%s  %s\n' % (hashlib.sha256(written[rel]).hexdigest(), rel) for rel in sorted(written))
assert len(written) == 161, len(written)
write('SLICE-LIST.txt', listing)
write('SLICE-PLAN.txt', plan)
write('SLICES-SHA256.txt', sums)
print('%d files, %d lemmas, %d numerators; estimated %.0f processor-seconds; %d .v files; SLICES-SHA256.txt %s' % (
    len(files), sum(len(items) for _, items, _ in files), total, sum(f[2] for f in files) / 1000.0,
    len(sums.splitlines()), hashlib.sha256(written['SLICES-SHA256.txt']).hexdigest()))

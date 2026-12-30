# The plants of walk64's gate and the folder's gate.json, from one table (2026-12-29). Author: the assistant.
#   python3 -B walk64/plants/make_plants.py json          prints gate.json
#   python3 -B walk64/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B walk64/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B walk64/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B walk64/plants/make_plants.py list          one line per plant
# The form is raise32/plants/make_plants.py's; the folder's tier is noaxiom, so its gate is gate5.py. A plant is one source of the folder with ONE change, put in place of that
# source; the gate must refuse it for the reason its entry states:
#   "fails": M, "text": T    every file before M compiles, M does not, and M's output holds T;
#   "reader": T              every file compiles and the reading of Print Assumptions holds a violation with T.
# gate.json names this script as the generator of itself and of every plant file, so the gate runs it and compares
# byte for byte. The text to change must occur exactly once in its source. A refusal is pinned to a line of a proof file
# by that line's text, which must occur exactly once there; if it is gone, this script stops and says where.
# WHAT A PLANT SHOWS: that the gate read the new code and refuses that one defect. WHAT IT DOES NOT: a plant on a model
# or a statement is refused where the proof script no longer fits it. That is not a proof that the changed file is wrong;
# each entry's "what" says which are known wrong and why. The rows that hold the statement files themselves are the
# gate's hash rows, not plants.
import hashlib, json, os, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); DIR = os.path.dirname(HERE)

FOLDER = 'walk64'
TIER = 'noaxiom'
ME = 'walk64/plants/make_plants.py'
DEPS = []
# the statement and definition files, with the sha256 that the owner computed: the first on 2026-12-29, the second on
# 2026-12-30, when words of its head comment were narrowed (../FROZEN.txt)
STATEMENTS = [
    ('PC_W64_Contract.v', 'a26816144029a03fcf2c3711d3423bf5572d72ce66bb4ae350dcec12383e649e'),
    ('WALK64_Statement.v', 'ecf1d0403a20c477f79612f32ae93de74f3e7664b5845fd8d8f806ada5c3cac4'),
]
FILES = ['PC_W64_Contract.v', 'WALK64_Statement.v', 'WALK64_Proof.v', 'Closed.v', 'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'rest-at-the-divisor': ('WALK64_Proof.v', '- destruct (floor_rest ((n + s) * t) den (q1 + q2) (r1 + r2)) as [A B]', 0),
    'compare-turned': ('WALK64_Proof.v', '- rewrite Z.sub_diag, Z.land_0_r, Z.lor_0_r, land_mask by lia. change ', 0),
    'rests-exchanged': ('WALK64_Proof.v', '- rewrite Z.sub_diag, Z.land_0_r, Z.lor_0_r, land_mask by lia. change ', 0),
    'carry-of-two': ('WALK64_Proof.v', 'rewrite Z.add_0_r, Z.mod_mod by discriminate. reflexivity.', 0),
    'sum-not-cut': ('WALK64_Proof.v', 'assert (E : (e + de) mod W = e + de) by (apply Z.mod_small; unfold W; ', 0),
    'cell-of-half': ('WALK64_Proof.v', '{ unfold fast_cell. rewrite Z.shiftr_div_pow2 by lia. change (2 ^ 8) w', 0),
    'tile-bit-lost': ('WALK64_Proof.v', 'change 255 with (Z.ones 8) at 1. rewrite Z.land_ones by lia. change (2', 0),
    'cell-before-first': ('WALK64_Proof.v', 'rewrite F. replace (0 <=? x) with false by (symmetry; apply Z.leb_gt; ', 0),
    'fits-in-57': ('WALK64_Proof.v', 'unfold fits, fits128. lia.', 0),
    'divisor-to-2-64': ('WALK64_Proof.v', '+ apply step_eval; lia.', 0),
    'no-step': ('WALK64_Proof.v', '- rewrite iter_S, IH, one_step by exact H. replace (n0 + Z.of_nat (S j', 1),
    'other-statement': ('Identity.v', 'Definition identity_check : MKF.walk64.WALK64_Statement.WALK64 := MKF.', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) the walker, its program or the word language changed
    ('rest-at-the-divisor', 'a function', 'WALK64_Statement.v', [('if snd me + de <? den then', 'if snd me + de <=? den then')],
     ('fails', 'WALK64_Proof', 'rest-at-the-divisor'), 'a walker that keeps a rest that has reached the divisor. Known wrong: from 0 in two steps of 1 / 2 it stays at 0'),
    ('compare-turned', 'a function', 'WALK64_Statement.v', [('; LtuMask 5 4', '; LtuMask 4 5')],
     ('fails', 'WALK64_Proof', 'compare-turned'), 'the program compares the divisor with the sum of the rests in place of the sum with the divisor'),
    ('rests-exchanged', 'a function', 'WALK64_Statement.v', [('; Sel 6 5 7', '; Sel 6 7 5')],
     ('fails', 'WALK64_Proof', 'rests-exchanged'), 'the program takes the reduced rest where the sum should stay, and the sum where it should be reduced'),
    ('carry-of-two', 'a function', 'WALK64_Statement.v', [('; Const 1 ', '; Const 2 ')],
     ('fails', 'WALK64_Proof', 'carry-of-two'), 'the program carries 2, or 1 where nothing is to be carried'),
    ('sum-not-cut', 'a function', 'PC_W64_Contract.v', [('| Add a b => (get env a + get env b) mod W', '| Add a b => get env a + get env b')],
     ('fails', 'WALK64_Proof', 'sum-not-cut'), 'a meaning of the addition that keeps the bits above the word. Not what a 64-bit register does'),
    # (b) the conclusion changed
    ('cell-of-half', 'b conclusion', 'WALK64_Statement.v', [('Z.shiftr m 8', 'Z.shiftr m 7')],
     ('fails', 'WALK64_Proof', 'cell-of-half'), 'the fast text\'s cell taken one bit too low. Known false: a point in cell 1 is then said to lie in cell 2 or 3'),
    ('tile-bit-lost', 'b conclusion', 'WALK64_Statement.v', [('Z.land m 255', 'Z.land m 127')],
     ('fails', 'WALK64_Proof', 'tile-bit-lost'), 'the fast text\'s texel with its highest bit cut off. Known false: texel 128 becomes 0'),
    ('cell-before-first', 'b conclusion', 'WALK64_Statement.v', [('ref_inside (x w : Z) : bool := (0 <=? x) &&', 'ref_inside (x w : Z) : bool := (-1 <=? x) &&')],
     ('fails', 'WALK64_Proof', 'cell-before-first'), 'the cell -1 counted as inside the level. Known false: the fast text\'s one unsigned comparison says no there'),
    ('fits-in-57', 'b conclusion', 'WALK64_Statement.v', [('fits (z : Z) : Prop := - 2 ^ 63 <= z < 2 ^ 63', 'fits (z : Z) : Prop := - 2 ^ 56 <= z < 2 ^ 56')],
     ('fails', 'WALK64_Proof', 'fits-in-57'), 'every number of the set-up said to fit in 57 bits. Known false: at row 0, with C = 2^33 - 1, tn = 2^14 - 1 and td = 1, the walker starts at -151846481378296759'),
    # (c) a premise weakened
    ('divisor-to-2-64', 'c premise', 'WALK64_Statement.v', [('de < den /\\ den <= 2 ^ 63', 'de < den /\\ den <= 2 ^ 64')],
     ('fails', 'WALK64_Proof', 'divisor-to-2-64'), 'divisors up to 2^64. Known false: two rests of 2^64 - 2 under the divisor 2^64 - 1 add up to more than a word holds'),
    # (d) a step of a proof left out
    ('no-step', 'd step', 'WALK64_Proof.v', [('rewrite iter_S, IH, one_step by exact H.', 'rewrite iter_S, IH.')],
     ('fails', 'WALK64_Proof', 'no-step'), 'the walker after j + 1 steps without the lemma on one step'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-fits', 'e proof', 'WALK64_Proof.v', [('Theorem wall_fits : WALL_FITS.', 'Theorem wall_fits : WALL_FITS.\nProof.\nAdmitted.\nTheorem wall_fits_real : WALL_FITS.')],
     ('reader', 'WALK64_Proof.wall_fits :', ['Admitted']), 'the theorem on the sizes of the wall\'s numbers ends with Admitted'),
    ('axiom-pixel', 'f axiom', 'WALK64_Proof.v', [('Theorem wall_pixel : WALL_PIXEL.', 'Axiom wall_pixel : WALL_PIXEL.\nTheorem wall_pixel_real : WALL_PIXEL.')],
     ('reader', 'WALK64_Proof.wall_pixel :', ['Axiom']), 'the theorem on the wall\'s texel is an Axiom. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'Closed.v', [('Theorem walk64_holds : WALK64.', 'Definition WALK64 : Prop := True.\nTheorem walk64_holds : WALK64.\nProof. exact I. Qed.\nTheorem walk64_real : WALK64_Statement.WALK64.')],
     ('fails', 'Identity', 'other-statement'), 'Closed.v states, under the name WALK64, the proposition True and proves that'),
    ('guard', 'h guard', 'Closed.v', [('Theorem walk64_holds : WALK64.', GUARD + 'Theorem walk64_holds : WALK64.\nProof. exact (False_ind _ (loop 0%nat)). Qed.\nTheorem walk64_real : WALK64.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'WALK64 from False, by a recursion whose termination check is switched off'),
]
NAMES = [p[0] for p in PLANTS]

class Stop(Exception): pass

def raw(f):
    with open(os.path.join(DIR, f), 'rb') as fh: return fh.read()
def plant_path(name, src): return 'plants/%s_%s.v' % (src[:-2], name.replace('-', '_'))

def at(pin):
    """the place a refusal names: the file and the line, found in the folder's own file (no plant below moves a line)"""
    f, text, more = PINS[pin]
    n = [i for i, l in enumerate(raw(f).decode('utf-8').split('\n'), 1) if text in l]
    if len(n) != 1: raise Stop('%s: %d lines hold %r (pin %s)' % (f, len(n), text, pin))
    return '%s/%s", line %d, characters' % (FOLDER, f, n[0] + more)

def plant_bytes(name):
    _, _, src, changes, _, _ = PLANTS[NAMES.index(name)]
    text = raw(src).decode('utf-8')
    for old, new in changes:
        if text.count(old) != 1: raise Stop('plant %s: the text to change occurs %d times in %s' % (name, text.count(old), src))
        text = text.replace(old, new)
    return text.encode('utf-8')

def gate_json():
    if len(set(NAMES)) != len(NAMES): raise Stop('a plant name is used twice')
    for f, h in STATEMENTS:
        if hashlib.sha256(raw(f)).hexdigest() != h: raise Stop('%s is not the frozen file %s' % (f, h))
    d = json.dumps
    L = ['{"name": %s, "tier": "%s", "deps": %s,' % (d(FOLDER.upper()), TIER, d(DEPS)),
         ' "files": %s,' % d(FILES),
         ' "identity": "Identity",',
         ' "statements": [%s],' % ',\n  '.join('{"file": %s, "sha256": %s}' % (d(f), d(h)) for f, h in STATEMENTS),
         ' "generated": {', '  "%s/gate.json": %s,' % (FOLDER, d([ME, 'json']))]
    L += ['  %s: %s%s' % (d(FOLDER + '/' + plant_path(n, p[2])), d([ME, 'plant', n]), ',' if n != NAMES[-1] else '')
          for n, p in zip(NAMES, PLANTS)]
    L += [' },', ' "plants": {']
    for name, cls, src, _, exp, what in PLANTS:
        e = {'replace': {src: plant_path(name, src)}}
        if exp[0] == 'fails':
            e['fails'] = exp[1]
            e['text'] = at(exp[2]) if exp[2] in PINS else exp[2]
        else: e['reader'] = exp[1]; e['words'] = exp[2]
        e['class'] = cls; e['what'] = what
        L.append('  %s: %s%s' % (d(name), d(e), ',' if name != NAMES[-1] else ''))
    L.append(' }}')
    text = '\n'.join(L) + '\n'
    json.loads(text)
    return text.encode('ascii')

def everything():
    out = {'gate.json': gate_json()}
    for name, p in zip(NAMES, PLANTS): out[plant_path(name, p[2])] = plant_bytes(name)
    return out

def main():
    a = sys.argv[1:]
    try:
        if a == ['json']: sys.stdout.buffer.write(gate_json())
        elif len(a) == 2 and a[0] == 'plant' and a[1] in NAMES: sys.stdout.buffer.write(plant_bytes(a[1]))
        elif a == ['write']:
            for path, b in sorted(everything().items()):
                with open(os.path.join(DIR, path), 'wb') as fh: fh.write(b)
                print('wrote %s/%s %s' % (FOLDER, path, hashlib.sha256(b).hexdigest()))
        elif a == ['check']:
            bad = []
            for path, b in sorted(everything().items()):
                try: same = raw(path) == b
                except OSError: same = False
                if not same: bad.append(path)
            have = sorted(f for f in os.listdir(HERE) if f.endswith('.v'))
            want = sorted(os.path.basename(plant_path(n, p[2])) for n, p in zip(NAMES, PLANTS))
            if have != want: bad.append('plants/ holds other .v files than the table\'s: %s' % sorted(set(have) ^ set(want)))
            print('PLANT FILES %s: gate.json and %d plants%s' % ('AS WRITTEN HERE' if not bad else 'DIFFER', len(NAMES), '' if not bad else '; not the same: %s' % ', '.join(bad)))
            return 1 if bad else 0
        elif a == ['list']:
            for name, cls, src, _, exp, what in PLANTS:
                print('%-16s %-13s %-22s %s' % (name, cls, src, what))
        else:
            print('usage: make_plants.py json | plant NAME | write | check | list'); return 2
    except Stop as e:
        sys.stderr.write('make_plants: %s\n' % e); return 1
    return 0

if __name__ == '__main__':
    sys.exit(main())

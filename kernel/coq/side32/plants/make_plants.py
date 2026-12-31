# The plants of side32's gate and the folder's gate.json, from one table (2026-12-30). Author: the assistant.
#   python3 -B side32/plants/make_plants.py json          prints gate.json
#   python3 -B side32/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B side32/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B side32/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B side32/plants/make_plants.py list          one line per plant
# The form is raise32/plants/make_plants.py's. A plant is one source of the folder with ONE change, put in place of that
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

FOLDER = 'side32'
TIER = 'flocq4'
ME = 'side32/plants/make_plants.py'
DEPS = ['f32', 'p32', 'p32r', 'exp32', 'exp32r', 'ieee64', 'sin32', 'cos32',
        'sincos32', 'sincos32i', 'floor32', 'ceil32', 'log32', 'hypot32c', 'sqrt32cr', 'rsqrt32cr',
        'raise32', 'sf64', 'sf64f', 'every32']
# the statement and definition files, with their sha256
STATEMENTS = [
    ('SD_Model.v', '4d4d1037261d67d95e49d0605cbcb2a9bfecb7333348a062d2eec01c4526c7d4'),
    ('SIDE32_Statement.v', 'e3aa40e876b99fc7d379ec3e6f9bf249a3c0410c9a1cb63ec5b95412541d0b56'),
]
FILES = ['SD_Model.v', 'SIDE32_Statement.v', 'Near.v', 'Exact.v', 'Pair.v',
         'Roots.v', 'Waves.v', 'Nowhere.v', 'ExpTight.v', 'ExpSide.v',
         'SIDE32_Proof.v', 'Closed.v', 'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'small-side': ('Waves.v', '* right. left. split; [reflexivity | exact (sin_lt_x _ S)].', 0),
    'last-of-exp': ('ExpSide.v', 'assert (A : ask exp_sides u = None) by (clear - K N0 N1; table).', 0),
    'low-part-sign': ('Roots.v', 'destruct (against_ok _ _ _ _ _ _ ND (n_neg _ _ _ NLY)) as [[-> K] | [[', 0),
    'down-goes-up': ('Near.v', 'assert (L : real32 (next_down q) < real32 q) by (apply key_lt; [exact ', 1),
    'half-lost': ('Roots.v', 'destruct (against_ok _ _ _ _ _ _ D T) as [[-> K] | [[-> K] | [-> K]]];', 0),
    'below-is-above': ('Near.v', '- right. left. split; [reflexivity | left; exact (conj F H)].', 0),
    'never-exact': ('Near.v', '+ apply Rnot_lt_le. intro C. pose proof (U2 _ (proj1 (real_in (next_do', 0),
    'root-at-zero': ('Roots.v', 'intros u F P. destruct EV_RSQRT_proved as (_ & _ & _ & _ & R). special', 0),
    'half-apart': ('ExpTight.v', '+ rewrite E. set (v := exp (IZR (Z.of_nat j) * L) * exp (x - IZR N * L', 3),
    'no-step': ('ExpSide.v', '-- rewrite V. apply rest_one. apply generic_format_round; [exact v64 |', 0),
    'other-statement': ('Identity.v', 'MKF.side32.Closed.side32.', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) a step changed under the same statement
    ('small-side', 'a function', 'SD_Model.v', [('by_sign u ABOVE BELOW', 'by_sign u BELOW ABOVE')], ('fails', 'Waves', 'small-side'),
     'the sine of a very small number put on the wrong side. Known false: x itself is above sin x for a small positive x'),
    ('last-of-exp', 'a function', 'SD_Model.v', [('(1118925336, 2139095039, Give ABOVE)', '(1118925335, 2139095039, Give ABOVE)')], ('fails', 'ExpSide', 'last-of-exp'),
     'the last input of exp\'s range given the side that belongs to an answer of infinity'),
    ('low-part-sign', 'a function', 'SD_Model.v', [('(wneg (wmul l y))', '(wmul l y)')], ('fails', 'Roots', 'low-part-sign'),
     'in the side of 1/sqrt, the low part of a product taken with the other sign'),
    ('down-goes-up', 'a function', 'SD_Model.v', [('ABOVE then next_down (fst p)', 'ABOVE then next_up (fst p)')], ('fails', 'Near', 'down-goes-up'),
     'rounding down, which steps down from an answer above the true value, steps up. Known false'),
    ('half-lost', 'a function', 'SD_Model.v', [('wadd (wsub a (wsub s r)) (wsub b r)', 'wsub b r')], ('fails', 'Roots', 'half-lost'),
     'in the side of hypot, half of what a sum lost is left out'),
    # (b) the conclusion changed
    ('below-is-above', 'b conclusion', 'SIDE32_Statement.v', [('(s = BELOW /\\ lies_below q r)', '(s = BELOW /\\ lies_above q r)')], ('fails', 'Near', 'below-is-above'),
     'the word BELOW given to an answer above the true value. Known false'),
    ('never-exact', 'b conclusion', 'SIDE32_Statement.v', [('fin32 p /\\ real32 p <= r /\\', 'fin32 p /\\ real32 p < r /\\')], ('fails', 'Near', 'never-exact'),
     'rounding down asked to stay strictly below the true value. Known false where the answer is exact, as at the root of 4'),
    # (c) a premise changed
    ('root-at-zero', 'c premise', 'SIDE32_Statement.v', [('0 < real32 u -> sided (/ sqrt', '0 <= real32 u -> sided (/ sqrt')], ('fails', 'Roots', 'root-at-zero'),
     '1/sqrt asked to have a side at zero too, where it has no finite value'),
    ('half-apart', 'c premise', 'SIDE32_Statement.v', [('Rmin (bpow radix2 (-57))', 'Rmin (bpow radix2 (-58))')], ('fails', 'ExpTight', 'half-apart'),
     'exp\'s side claimed when the true value is only half as far from the answer. Not said to be false: the proof does not give it'),
    # (d) a step of the proof left out
    ('no-step', 'd step', 'ExpSide.v', [(' rewrite <- Ec in V.', '')], ('fails', 'ExpSide', 'no-step'),
     'one rewriting taken out of the proof on exp\'s side'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-same', 'e proof', 'Nowhere.v', [('Theorem SD_SAME_proved : SD_SAME.', 'Theorem SD_SAME_proved : SD_SAME.\nAdmitted.\nTheorem SD_SAME_real : SD_SAME.')],
     ('reader', 'Nowhere.SD_SAME_proved :', ['Admitted']), 'the theorem that the answers are those of EV_Model.v ends with Admitted'),
    ('axiom-all', 'f axiom', 'SIDE32_Proof.v', [('Theorem SD_ALL_proved : SD_ALL.', 'Axiom SD_ALL_proved : SD_ALL.\nTheorem SD_ALL_real : SD_ALL.')],
     ('reader', 'SIDE32_Proof.SD_ALL_proved :', ['Axiom']),
     'the part on all inputs at once is an Axiom. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'Closed.v', [('Definition side32 : SIDE32 := SIDE32_Proof.SIDE32_proved.', 'Definition SIDE32 : Prop := True.\nDefinition side32 : SIDE32 := I.')],
     ('fails', 'Identity', 'other-statement'), 'Closed.v states, under the name SIDE32, the proposition True and proves that'),
    ('guard', 'h guard', 'Closed.v', [('Definition side32 : SIDE32 := SIDE32_Proof.SIDE32_proved.', GUARD + 'Definition side32 : SIDE32 := False_ind _ (loop 0%nat).')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'SIDE32 from False, by a recursion whose termination check is switched off'),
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

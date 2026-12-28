# The plants of sf64f's gate and the folder's gate.json, from one table (2026-12-28). Author: the assistant.
#   python3 -B sf64f/plants/make_plants.py json          prints gate.json
#   python3 -B sf64f/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B sf64f/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B sf64f/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B sf64f/plants/make_plants.py list          one line per plant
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

FOLDER = 'sf64f'
TIER = 'flocq4'
ME = 'sf64f/plants/make_plants.py'
DEPS = ['f32', 'p32', 'p32r', 'exp32', 'exp32r', 'ieee64', 'sin32', 'cos32', 'sincos32', 'sincos32i', 'floor32', 'ceil32', 'sf64']
# the statement and model files, with the sha256 that the owner computed for each on 2026-12-28
STATEMENTS = [
    ('SFC_Model.v', '4f711e1884d69ab35aca6f71e259649ec41b9d74bc501fcd94809aad6999f956'),
    ('SFC_Statement.v', 'f37c57eef3a7bf412ba1b39a67aa7554bde93f56915a54e20312f2f65be6f315'),
]
FILES = ['SFC_Model.v', 'SFC_Statement.v', 'SFC_Carry.v', 'SFC_Round.v', 'SFC_Proof.v', 'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'at-most': ('SFC_Proof.v', '- exact s_sqrt.', 3),
    'sign-lost': ('SFC_Proof.v', '- exact s_neg.', 0),
    'ends-cut': ('SFC_Proof.v', 'rewrite <- Ep. exact (N p Pp).', 0),
    'round-turned': ('SFC_Proof.v', '- exact (dec_enc 32 11 52 lim64 P64 E64 X64 f).', 0),
    'any-record': ('SFC_Carry.v', 'Proof. intros A rel oa H e ea eb F. exact (c_text rel oa ieee_ops H e ', 0),
    'eleven-squares': ('SFC_Carry.v', 'Proof. intros a b E. unfold G_exp32. apply (c_narrow rel oa ob H). do ', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) a step changed under the same statement
    ('at-most', 'a function', 'SFC_Model.v', [('  o_sel_lt := fun a b c d => if wlt a b then c else d;', '  o_sel_lt := fun a b c d => if wle a b then c else d;')], ('fails', 'SFC_Proof', 'at-most'),
     'a record whose second choice asks "at most" instead of "less". Known wrong: on two equal numbers it takes the other value'),
    ('sign-lost', 'a function', 'SFC_Model.v', [('t_neg := wneg;', 't_neg := wabs;')], ('fails', 'SFC_Proof', 'sign-lost'),
     'a record whose change of sign is the absolute value. Known wrong at 1'),
    ('ends-cut', 'a function', 'SFC_Model.v', [('narrow_run honest32 32 11 52 8 23 p', 'narrow_run (Cfg 16384 false true false false (clz_steps 16777216)) 32 11 52 8 23 p')], ('fails', 'SFC_Proof', 'ends-cut'),
     'a last conversion whose rounding never looks at the bits below. Not said to be wrong on a named input; refused where the conversion is taken over'),
    # (b) the conclusion changed
    ('round-turned', 'b conclusion', 'SFC_Statement.v', [('Definition SFC_ROUND : Prop := forall f : b64, stands (enc 11 52 f) f.', 'Definition SFC_ROUND : Prop := forall f : b64, stands (enc 11 52 f) (BinarySingleNaN.Bopp f).')], ('fails', 'SFC_Proof', 'round-turned'),
     'a pattern asked to stand for the number of the other sign. Known false at 1'),
    # (c) a premise dropped
    ('any-record', 'c premise', 'SFC_Statement.v', [('(oa : OPS A), MATCH rel oa ieee_ops ->\n', '(oa : OPS A),\n')], ('fails', 'SFC_Carry', 'any-record'),
     'any text over any record, without the premise that the record\'s steps match. Known false: take a record whose sum is always its first number'),
    # (d) a step of the proof left out
    ('eleven-squares', 'd step', 'SFC_Carry.v', [('do 12 apply (c_sq rel oa ob H).', 'do 11 apply (c_sq rel oa ob H).')], ('fails', 'SFC_Carry', 'eleven-squares'),
     'the proof carries eleven of exp32\'s twelve squarings'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-path', 'e proof', 'SFC_Proof.v', [('Theorem SFC_PATH_proved : SFC_PATH.\n', 'Theorem SFC_PATH_proved : SFC_PATH.\nAdmitted.\nTheorem SFC_PATH_real : SFC_PATH.\n')],
     ('reader', 'SFC_Proof.SFC_PATH_proved :', ['Admitted']), 'the theorem on 32-bit patterns ends with Admitted'),
    ('axiom-match', 'f axiom', 'SFC_Proof.v', [('Theorem SFC_MATCH_proved : SFC_MATCH.', 'Axiom SFC_MATCH_proved : SFC_MATCH.\nTheorem SFC_MATCH_real : SFC_MATCH.')],
     ('reader', 'SFC_Proof.SFC_MATCH_proved :', ['Axiom']),
     'that the first record matches is an Axiom of the same statement, used by the rest. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'SFC_Carry.v', [('Theorem SFC_CARRY_proved : SFC_CARRY.', 'Definition SFC_CARRY : Prop := True.\nTheorem SFC_CARRY_proved : SFC_CARRY.\nProof. exact I. Qed.\nTheorem SFC_CARRY_real : SFC_Statement.SFC_CARRY.')],
     ('fails', 'Identity', 'SFC_Carry.SFC_CARRY /\\'), 'SFC_Carry.v states, under the name SFC_CARRY, the proposition True and proves that'),
    ('guard', 'h guard', 'SFC_Proof.v', [('Theorem SFC_ROUND_proved : SFC_ROUND.', GUARD + 'Theorem SFC_ROUND_proved : SFC_ROUND.\nProof. exact (False_ind _ (loop 0%nat)). Qed.\nTheorem SFC_ROUND_real : SFC_ROUND.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'SFC_ROUND from False, by a recursion whose termination check is switched off'),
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

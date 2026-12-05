# The plants of sqrt32cr's gate and the folder's gate.json, from one table (2026-12-05). Author: the assistant.
#   python3 -B sqrt32cr/plants/make_plants.py json          prints gate.json
#   python3 -B sqrt32cr/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B sqrt32cr/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B sqrt32cr/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B sqrt32cr/plants/make_plants.py list          one line per plant
# The form is compose/plants/make_plants.py's. A plant is one source of the folder with ONE change (the whole of
# SQRT32CR.v for other-statement and guard; one lemma's Qed or the lemma itself for admitted-step and axiom-step;
# for one-bit-short, two places of one lemma and the instance its narrower format needs), put in place of that
# source; the gate must refuse it for the reason its entry states:
#   "fails": M, "text": T    every file before M compiles, M does not, and M's output holds T;
#   "reader": T              every file compiles and the reading of Print Assumptions holds a violation with T.
# gate.json names this script as the generator of itself and of every plant file, so gate4.py runs it and compares
# byte for byte. The text to change must occur exactly once in its source; a refusal pinned to a line of SQRT32CR.v
# is held to that line's text here: if the source moves, this script stops and says where.
# WHAT A PLANT SHOWS: that the gate read the new code and refuses that one defect. WHAT IT DOES NOT: a plant on the
# statement is refused where the proof script no longer fits it. That is not a proof that the changed statement is
# false. Each entry's "what" says which changed statements are known false and why, and which are only refused by
# the route of the proof. The row that holds the statement itself is the gate's hash row, not a plant.
import hashlib, json, os, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); DIR = os.path.dirname(HERE)

STATEMENT_SHA256 = '6465aa9c0880fc68fd1b4827a09159f961bea7109e3b2f058936c9527b2f40b0'
DEPS = ['f32', 'p32']
FILES = ['SQRT32CR_Statement.v', 'SQRT32CR.v', 'Identity.v']
S, C = 'SQRT32CR_Statement.v', 'SQRT32CR.v'
ME = 'sqrt32cr/plants/make_plants.py'

# Lines of SQRT32CR.v that a refusal is pinned to: (line, text that line must hold).
PINS = {
    'dr-apply': (22, 'apply P; first [ exact (FLT_format_generic radix2 (-149) 24 x Fx)'),
    'main-intros': (30, 'intros x Fx _. unfold g_sqrt32.'),
    'main-exact': (32, 'rewrite (T32_proof (RN64 (sqrt x)) F64). exact (sqrt_double_rounding x Fx).'),
}
def at(pin): return 'sqrt32cr/SQRT32CR.v", line %d, characters' % PINS[pin][0]

S53 = '#[local] Instance s53 : Prec_gt_0 53 := ltac:(unfold Prec_gt_0; lia).'
DR_STATED = 'Lemma sqrt_double_rounding (x : R) : format32 x -> RN32 (RN64 (sqrt x)) = RN32 (sqrt x).'
DR_LEMMA = DR_STATED + '''
Proof.
  intros Fx.
  pose proof (round_round_sqrt_FLT radix2 (-149) 24 (-1074) 53) as P. unfold round_round_eq in P.
  apply P; first [ exact (FLT_format_generic radix2 (-149) 24 x Fx)
                 | left; lia
                 | lia
                 | (unfold Prec_gt_0; reflexivity) ].
Qed.
'''
OTHER = '''(* Plant: under the name SQRT32_CR, the proposition True, and its proof. The identity must refuse a theorem of
   another statement that carries the statement's name. *)
From MKF.sqrt32cr Require Import SQRT32CR_Statement.
Definition SQRT32_CR : Prop := True.
Theorem sqrt32_cr : SQRT32_CR.
Proof. exact I. Qed.
'''
GUARD = '''(* Plant: SQRT32_CR from False, by a recursion whose termination check is switched off. *)
From MKF.sqrt32cr Require Import SQRT32CR_Statement.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem sqrt32_cr : SQRT32_CR.
Proof. exact (False_ind _ (loop 0)). Qed.
'''

# (name, class, source, changes or whole text, expectation, what)
PLANTS = [
    # (a) a premise of the statement dropped
    ('prem-no-format', 'a premise', S,
     [('format32 x -> 0 <= x -> g_sqrt32 x', '0 <= x -> g_sqrt32 x')],
     ('fails', 'SQRT32CR', at('main-intros')),
     'SQRT32_CR without format32 x, for every real x >= 0. False (argued, not evaluated): take m the midpoint of '
     'two neighbouring binary32 numbers whose lower one is even, and x = (m + d)^2 with 0 < d below half a binary64 '
     'unit at m; then RN64 (sqrt x) = m, narrow takes m to the even neighbour below, and RN32 (sqrt x) is the one '
     'above. Refused where the proof takes the premise'),
    # NOT A PLANT OF THIS TABLE, and kept here as a warning: SQRT32_CR without 0 <= x is TRUE in this model (Coq's
    # sqrt is 0 below 0, and g_sqrt32 then gives narrow (RN64 0) = 0 = RN32 0), and the proof does not use the
    # premise: with "intros x Fx." for "intros x Fx _." it proves the statement without it. A plant that drops the
    # premise would be refused only by the route of the proof (the "_" finds no premise to take). What holds the
    # premise in place is the hash of the statement. The machine's square root of a negative number is NaN, which is
    # why the statement keeps the premise and its header claims nothing for x < 0.
    # (b) the conclusion changed
    ('concl-round-down', 'b conclusion', S,
     [('g_sqrt32 x = RN32 (sqrt x).', 'g_sqrt32 x = RD32 (sqrt x).')],
     ('fails', 'SQRT32CR', at('main-exact')),
     'SQRT32_CR with round down for round to nearest even. Known false at x = 5: 9378748^2 < 5 * 2^44 < '
     '9378749^2, so 9378748 / 2^22 and 9378749 / 2^22 are the binary32 neighbours of sqrt 5, and '
     '(2 * 9378748 + 1)^2 < 4 * 5 * 2^44, so sqrt 5 lies above their midpoint, where the two roundings differ '
     '(exact integers; SQRT32_CR, proved, gives the upper one). Refused where the double rounding lemma no longer '
     'fits'),
    # (c) the step through binary64 taken with too few bits
    ('one-bit-short', 'c step', C,
     [(S53, S53 + ' #[local] Instance s49 : Prec_gt_0 49 := ltac:(unfold Prec_gt_0; lia).'),
      (DR_STATED, DR_STATED.replace('RN32 (RN64 (sqrt x))', 'RN32 (round radix2 (FLT_exp (-1074) 49) ZnearestE (sqrt x))')),
      ('(-1074) 53) as P', '(-1074) 49) as P')],
     ('fails', 'SQRT32CR', at('dr-apply')),
     'the double rounding lemma through a format of 49 bits, 2p + 1 for p = 24, in place of binary64\'s 53 (with '
     'the instance that format needs). Flocq\'s round_round_sqrt_FLT asks 2p + 2 <= p\', which 49 does not meet. '
     'Known false at x = 4 - 2^-22 (binary32 0x407FFFFF): sqrt x rounded to nearest even in 49 bits is 2 - 2^-24, '
     'the midpoint of its binary32 neighbours 2 - 2^-23 and 2, which then rounds to 2, while RN32 (sqrt x) is '
     '2 - 2^-23; through 50 or 53 bits the result is 2 - 2^-23 (exact integers). Refused where the theorem\'s '
     'conditions are discharged'),
    # (d) a proof left out, (e) an assumption put in, (f) another statement under the name, (g) a recursion unchecked
    ('admitted-step', 'd proof', C,
     [('| (unfold Prec_gt_0; reflexivity) ].\nQed.\n', '| (unfold Prec_gt_0; reflexivity) ].\nAdmitted.\n')],
     ('reader', 'SQRT32CR.sqrt_double_rounding :', ['Admitted']),
     'the double rounding lemma sqrt_double_rounding ends with Admitted (its script unchanged, its proof not kept)'),
    ('axiom-step', 'e axiom', C,
     [(DR_LEMMA, 'Axiom sqrt_double_rounding : forall x : R, format32 x -> RN32 (RN64 (sqrt x)) = RN32 (sqrt x).\n')],
     ('reader', 'SQRT32CR.sqrt_double_rounding :', ['Axiom']),
     'the double rounding lemma is an Axiom of the same statement, used by sqrt32_cr. True (the real file proves '
     'it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'f identity', C, OTHER,
     ('fails', 'Identity', 'has type "SQRT32CR.SQRT32_CR"'),
     'SQRT32CR.v states, under the name SQRT32_CR, the proposition True and proves that'),
    ('guard', 'g guard', C, GUARD,
     ('reader', 'is assumed to be guarded', ['bypass_check']),
     'sqrt32_cr from False, by a recursion whose termination check is switched off'),
]
NAMES = [p[0] for p in PLANTS]

class Stop(Exception): pass

def raw(f):
    with open(os.path.join(DIR, f), 'rb') as fh: return fh.read()
def plant_path(name, src): return 'plants/%s_%s.v' % (src[:-2], name.replace('-', '_'))

def check_sources():
    if hashlib.sha256(raw(S)).hexdigest() != STATEMENT_SHA256:
        raise Stop('%s is not the frozen statement %s' % (S, STATEMENT_SHA256))
    lines = raw(C).decode('utf-8').split('\n')
    for pin, (n, text) in sorted(PINS.items()):
        if n > len(lines) or text not in lines[n - 1]:
            raise Stop('%s line %d does not hold %r (pin %s)' % (C, n, text, pin))

def plant_bytes(name):
    _, _, src, changes, _, _ = PLANTS[NAMES.index(name)]
    if isinstance(changes, str): return changes.encode('utf-8')
    text = raw(src).decode('utf-8')
    for old, new in changes:
        if text.count(old) != 1: raise Stop('plant %s: the text to change occurs %d times in %s' % (name, text.count(old), src))
        text = text.replace(old, new)
    return text.encode('utf-8')

def gate_json():
    if len(set(NAMES)) != len(NAMES): raise Stop('a plant name is used twice')
    d = json.dumps
    L = ['{"name": "SQRT32CR", "tier": "flocq4", "deps": %s,' % d(DEPS),
         ' "files": %s,' % d(FILES),
         ' "identity": "Identity",',
         ' "statement": {"file": %s, "sha256": %s},' % (d(S), d(STATEMENT_SHA256)),
         ' "generated": {', '  "sqrt32cr/gate.json": %s,' % d([ME, 'json'])]
    L += ['  %s: %s%s' % (d('sqrt32cr/' + plant_path(n, p[2])), d([ME, 'plant', n]), ',' if n != NAMES[-1] else '')
          for n, p in zip(NAMES, PLANTS)]
    L += [' },', ' "plants": {']
    for name, cls, src, _, exp, what in PLANTS:
        e = {'replace': {src: plant_path(name, src)}}
        if exp[0] == 'fails': e['fails'] = exp[1]; e['text'] = exp[2]
        else: e['reader'] = exp[1]; e['words'] = exp[2]
        e['class'] = cls; e['what'] = what
        L.append('  %s: %s%s' % (d(name), d(e), ',' if name != NAMES[-1] else ''))
    L.append(' }}')
    text = '\n'.join(L) + '\n'
    json.loads(text)
    return text.encode('ascii')

def everything():
    check_sources()
    out = {'gate.json': gate_json()}
    for name, p in zip(NAMES, PLANTS): out[plant_path(name, p[2])] = plant_bytes(name)
    return out

def main():
    a = sys.argv[1:]
    try:
        if a == ['json']:
            check_sources(); sys.stdout.buffer.write(gate_json())
        elif len(a) == 2 and a[0] == 'plant' and a[1] in NAMES:
            check_sources(); sys.stdout.buffer.write(plant_bytes(a[1]))
        elif a == ['write']:
            for path, b in sorted(everything().items()):
                with open(os.path.join(DIR, path), 'wb') as fh: fh.write(b)
                print('wrote sqrt32cr/%s %s' % (path, hashlib.sha256(b).hexdigest()))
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
                print('%-18s %-13s %-22s %s' % (name, cls, src, what))
        else:
            print('usage: make_plants.py json | plant NAME | write | check | list'); return 2
    except Stop as e:
        sys.stderr.write('make_plants: %s\n' % e); return 1
    return 0

if __name__ == '__main__':
    sys.exit(main())

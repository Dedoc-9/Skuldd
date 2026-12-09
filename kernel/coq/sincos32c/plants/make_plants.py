# The plants of sincos32c's gate and the folder's gate.json, from one table (2026-12-06). Author: the assistant.
#   python3 -B sincos32c/plants/make_plants.py json          prints gate.json
#   python3 -B sincos32c/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B sincos32c/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B sincos32c/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B sincos32c/plants/make_plants.py list          one line per plant
# The form is sqrt32cr/plants/make_plants.py's. A plant is one source of the folder with ONE change (one text,
# found exactly once, replaced), put in place of that source; the gate must refuse it for the reason its entry states:
#   "fails": M, "text": T    every file before M compiles, M does not, and M's output holds T;
#   "reader": T              every file compiles and the reading of Print Assumptions holds a violation with T.
# gate.json names this script as the generator of itself and of every plant file, so gate4.py runs it and compares
# byte for byte. A refusal pinned to a line of a proof file is held to that line's text here: if the source moves,
# this script stops and says where. The eight files of the statement set are held to their sha256 here.
# WHAT A PLANT SHOWS: that the gate read the new code and refuses that one defect. WHAT IT DOES NOT: a plant on a
# statement is refused where the proof script no longer fits it. That is not a proof that the changed statement is
# false. Each entry's "what" says which changed statements are known false and why, and which are only refused by
# the route of the proof. What holds a statement itself is its sha256 in the freeze list, not a plant. Where a plant's
# refusal was measured: the probe runs of 2026-12-06 and 2026-12-07 in the landing's scratch, before this table was
# written. Version 2 (2026-12-07): two candidates whose changed statements agreed with crq on 2,007 sample patterns
# (17 zero columns in the limb product; the carry out of seven low columns, not eight) were not taken; the class c
# plant is sub-borrow, and prem-nonfinite is added, both with Coq refutations of the changed statement. The
# constants generator's three outputs are named under "generated".
import hashlib, json, os, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); DIR = os.path.dirname(HERE)

# The statement set: the four statements the identity names and the four files they build on.
STATEMENTS = [
    ('CRQ_Consts.v', '3144f95ebfac66d557981de721e2c79c9b7f6bd95e5042e7c662ce2eb54d9842'),
    ('CRQ_Kernel.v', 'fc95f005faae6da25c988b7b5261950aa72d2a72319dded3baee24d72630cce4'),
    ('CRQ_Clear.v', '11b0050517d1fdc839c9057ba8c275284e606e9be22ce17e55f2bec1483d57fd'),
    ('CRQ_Guard.v', '272186c7c3b278ead2c2f82fc92f51d62dbf92b2e5fbfcfc9f262a7a808414fc'),
    ('SINCOS32_CR_Statement.v', '42f909c6a2c510fcfa833e44afb1ba4fc4581c7e2750b2e7413c857e4e783bd5'),
    ('CRQ_NoWrap_Statement.v', '39b76cc868a986056224be7970065c2ec7bd95020ceaec14c937032b9ea125a6'),
    ('CRQL_Limb_Statement.v', 'f544e13f1f51c4d321617d4ad64db81465dea01c782fbf53d7b1dd0b8510fe2d'),
    ('CRQ_Value_Statement.v', '5afda6fdeeee6f278d94c88cd179915c36907407ac5c66acfd9bc5818d0db377'),
]
FILES = ['CRQ_Consts.v', 'CRQ_Kernel.v', 'CRQ_Clear.v', 'CRQ_Guard.v', 'SINCOS32_CR_Statement.v',
         'CRQ_NoWrap_Statement.v', 'CRQL_Limb_Statement.v', 'CRQ_Format.v', 'CRQ_Round.v', 'CRQ_Transfer.v',
         'CRQ_Horner.v', 'CRQ_Pi.v', 'CRQ_Series.v', 'CRQ_KErr.v', 'CRQ_Fold.v', 'CRQ_Main.v', 'CRQ_FoldInt.v',
         'CRQ_NoWrap.v', 'CRQ_Unfold.v', 'CRQL_Unfold.v', 'CRQL_Words.v', 'CRQL_Ops.v', 'CRQL_Limb.v',
         'CRQ_Value_Statement.v', 'CRQ_Value.v', 'Closed.v', 'Identity.v']
ME = 'sincos32c/plants/make_plants.py'
# The constants generator of crql.h and CRQ_Consts.v (ruling CR-L6 (a)): gate4.py compares each output with the tree.
CONSTS = 'sincos32c/mk_consts.py'
CONSTS_OUT = [('CRQ_Consts.v', 'coq'), ('crql_consts.inc', 'limbs'), ('crql.h', 'crql')]

# Lines of the proof files that a refusal is pinned to: pin -> (file, line, text that line must hold).
PINS = {
    'format-refl': ('CRQ_Format.v', 142, '  reflexivity.'),
    'main-mag': ('CRQ_Main.v', 317, 'apply mag_point with (err := IZR un * b2 (- k) * b2 (-95)); assumption.'),
    'nowrap-div': ('CRQ_NoWrap.v', 625, 'assert (H1 : p / 2147483648 < 2) by (apply Z.div_lt_upper_bound; lia).'),
    'main-nearest': ('CRQ_Main.v', 342, 'intros p Hf. destruct (crq_point Hclear p Hf) as (H1 & H2 & _).'),
    'unfold-sub': ('CRQL_Unfold.v', 73, 'Proof. intros x y a b bo. reflexivity. Qed.'),
    'value-apply': ('CRQ_Value.v', 171, '  apply cv_cond.'),
    'identity-conj': ('Identity.v', 9, '  conj MKF.sincos32c.Closed.sincos32_cr_of_clear_holds'),
}
def at(pin): f, n, _ = PINS[pin]; return 'sincos32c/%s", line %d, characters' % (f, n)

UNFOLD_STATED = ('Lemma horner_c_cons : forall (c c2 : Z) (rest : list Z) (W : Z), horner_c (c :: c2 :: rest) W =\n'
                 '  bind (horner_c (c2 :: rest) W) (fun g => bind (mulhi_c g W) (fun t => sub 128 c t)).\n')
UNFOLD_PROOF = 'Proof. intros c c2 rest W. reflexivity. Qed.'
NOWRAP_CLOSED = ('Theorem crq_nowrap_holds : MKF.sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP.\nProof.\n'
                 '  exact MKF.sincos32c.CRQ_NoWrap.CRQ_NOWRAP_proved.\nQed.')

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) a premise changed
    ('prem-margin', 'a premise', 'CRQ_Clear.v',
     [('b2 (-95)) /\\', 'b2 (-96)) /\\')],
     ('fails', 'CRQ_Main', at('main-mag')),
     'CRQ_CLEAR with half the margin it asks of each slice\'s distance from a tie (2^-96 for 2^-95), so '
     'SINCOS32_CR_OF_CLEAR from a weaker premise. True (argued): SINCOS32_CR holds, from CRQ_CLEAR as stated, '
     'which the long gate checked, so any premise gives it. Refused by the route of the proof only, where the '
     'margin is taken from the premise; kept as the one plant on CRQ_Clear.v'),
    ('prem-nonfinite', 'a premise', 'SINCOS32_CR_Statement.v',
     [('  forall p : Z, finite_pattern32 p ->\n    nearest_rounding32 (crq_sin p)',
       '  forall p : Z, pattern32 p ->\n    nearest_rounding32 (crq_sin p)')],
     ('fails', 'CRQ_Main', at('main-nearest')),
     'CRQ_NEAREST over every pattern, not every finite one. The changed CRQ_NEAREST is false, proved in Coq in '
     'the landing\'s scratch (closed under the reals\' axioms): at the pattern 7F800000, crq_sin computes '
     '7FC00000, whose biased exponent is 255, so it is not a finite pattern. So SINCOS32_CR_OF_CLEAR changed is '
     'false given CRQ_CLEAR, which the long gate checked. Refused where the proof takes the premise'),
    ('nowrap-domain', 'a premise', 'CRQ_NoWrap_Statement.v',
     [('4294967296 -> crqc p', '8589934592 -> crqc p')],
     ('fails', 'CRQ_NoWrap', at('nowrap-div')),
     'CRQ_NOWRAP over every integer below 2^33 for 2^32. False, proved in Coq in the landing\'s scratch (closed '
     'under the global context): crqc 4294967296 computes None, where crq gives a pair. Refused where a bound on '
     'the pattern is taken from the premise'),
    # (b) a conclusion changed
    ('concl-subnormal-exp', 'b conclusion', 'SINCOS32_CR_Statement.v',
     [('if Z.eqb (biased32 p) 0 then (-149)%Z else', 'if Z.eqb (biased32 p) 0 then (-148)%Z else')],
     ('fails', 'CRQ_Format', at('format-refl')),
     'value32 reads a subnormal pattern at twice its value (exponent -148 for -149). With it the identity is false '
     '(argued, not evaluated): its part CRQ_VALUE_FLOCQ fails at the pattern 1, where value32 gives 2^-148 and '
     'Flocq\'s B2R of b32_of_bits 1 gives 2^-149. Whether SINCOS32_CR alone is false with it is not argued. '
     'Refused where the reading of a pattern is tied to Flocq\'s format'),
    ('tie-negated', 'b conclusion', 'CRQ_Value_Statement.v',
     [('value32 p = @Binary.B2R 24 128 (Bits.b32_of_bits p).',
       'value32 p = Rdefinitions.Ropp (@Binary.B2R 24 128 (Bits.b32_of_bits p)).')],
     ('fails', 'CRQ_Value', at('value-apply')),
     'CRQ_VALUE_FLOCQ with Flocq\'s value negated. Known false at the pattern 3F800000, which value32 reads as 1 '
     '(mantissa 2^23, exponent 127 - 150) and Flocq as 1, not -1. Refused where its proof no longer fits'),
    # (c) a step of the modelled computation changed
    ('sub-borrow', 'c step', 'CRQL_Limb_Statement.v',
     [('do t <- add32 x 65536;', 'do t <- add32 x 65535;')],
     ('fails', 'CRQL_Unfold', at('unfold-sub')),
     'the limb subtraction sub_l adds 0xFFFF before subtracting, not 0x10000. CRQL_LIMB changed is false, proved in '
     'Coq in the landing\'s scratch (closed under the global context): it fails at 1,156 of 2,007 sample patterns, '
     'the first the pattern 1. Refused where sub_l is unfolded'),
    # (d) a proof left out, (e) an assumption put in, (f) another statement under the name, (g) a recursion unchecked
    ('admitted-step', 'd proof', 'CRQ_Unfold.v',
     [(UNFOLD_STATED + UNFOLD_PROOF, UNFOLD_STATED + 'Proof. Admitted.')],
     ('reader', 'CRQ_Unfold.horner_c_cons :', ['Admitted']),
     'the unfolding lemma horner_c_cons ends with Admitted (its proof not kept)'),
    ('axiom-step', 'e axiom', 'CRQ_Unfold.v',
     [(UNFOLD_STATED + UNFOLD_PROOF, 'Axiom' + UNFOLD_STATED[len('Lemma'):].rstrip('\n'))],
     ('reader', 'CRQ_Unfold.horner_c_cons :', ['Axiom']),
     'the unfolding lemma horner_c_cons is an Axiom of the same statement. True (the real file proves it by '
     'reflexivity): refused as an assumption, not as a falsehood'),
    ('other-statement', 'f identity', 'Closed.v',
     [(NOWRAP_CLOSED, 'Definition CRQ_NOWRAP : Prop := True.\nTheorem crq_nowrap_holds : CRQ_NOWRAP.\nProof.\n'
                      '  exact I.\nQed.')],
     ('fails', 'Identity', at('identity-conj')),
     'Closed.v states, under the name CRQ_NOWRAP, the proposition True and proves that as crq_nowrap_holds; the '
     'identity\'s type names the statement file\'s CRQ_NOWRAP and refuses it'),
    ('guard', 'g guard', 'Closed.v',
     [(NOWRAP_CLOSED, '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'
                      'Theorem crq_nowrap_holds : MKF.sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP.\nProof.\n'
                      '  exact (False_ind _ (loop 0)).\nQed.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']),
     'crq_nowrap_holds from False, by a recursion whose termination check is switched off'),
]
NAMES = [p[0] for p in PLANTS]

class Stop(Exception): pass

def raw(f):
    with open(os.path.join(DIR, f), 'rb') as fh: return fh.read()
def plant_path(name, src): return 'plants/%s_%s.v' % (src[:-2], name.replace('-', '_'))

def check_sources():
    for f, h in STATEMENTS:
        if hashlib.sha256(raw(f)).hexdigest() != h: raise Stop('%s is not the frozen statement %s' % (f, h))
    for pin, (f, n, text) in sorted(PINS.items()):
        lines = raw(f).decode('utf-8').split('\n')
        if n > len(lines) or text not in lines[n - 1]:
            raise Stop('%s line %d does not hold %r (pin %s)' % (f, n, text, pin))

def plant_bytes(name):
    _, _, src, changes, _, _ = PLANTS[NAMES.index(name)]
    text = raw(src).decode('utf-8')
    for old, new in changes:
        if text.count(old) != 1: raise Stop('plant %s: the text to change occurs %d times in %s' % (name, text.count(old), src))
        text = text.replace(old, new)
    return text.encode('utf-8')

def gate_json():
    if len(set(NAMES)) != len(NAMES): raise Stop('a plant name is used twice')
    d = json.dumps
    L = ['{"name": "SINCOS32C", "tier": "flocq4", "deps": [],',
         ' "files": %s,' % d(FILES),
         ' "identity": "Identity",',
         ' "statements": [%s],' % ', '.join('{"file": %s, "sha256": %s}' % (d(f), d(h)) for f, h in STATEMENTS),
         ' "generated": {', '  "sincos32c/gate.json": %s,' % d([ME, 'json'])]
    L += ['  %s: %s,' % (d('sincos32c/' + f), d([CONSTS, mode])) for f, mode in CONSTS_OUT]
    L += ['  %s: %s%s' % (d('sincos32c/' + plant_path(n, p[2])), d([ME, 'plant', n]), ',' if n != NAMES[-1] else '')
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
                print('wrote sincos32c/%s %s' % (path, hashlib.sha256(b).hexdigest()))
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
                print('%-20s %-13s %-24s %s' % (name, cls, src, what))
        else:
            print('usage: make_plants.py json | plant NAME | write | check | list'); return 2
    except Stop as e:
        sys.stderr.write('make_plants: %s\n' % e); return 1
    return 0

if __name__ == '__main__':
    sys.exit(main())

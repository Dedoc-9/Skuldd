# The plants of sf64's gate and the folder's gate.json, from one table (2026-12-28). Author: the assistant.
#   python3 -B sf64/plants/make_plants.py json          prints gate.json
#   python3 -B sf64/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B sf64/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B sf64/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B sf64/plants/make_plants.py list          one line per plant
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

FOLDER = 'sf64'
TIER = 'flocq4'
ME = 'sf64/plants/make_plants.py'
DEPS = []
# the statement and model files, with the sha256 that the owner computed for each on 2026-12-28
STATEMENTS = [
    ('SFW_Model.v', '58f53a2c8f9f8da72a3a7a7090d95ed8e8ba0e2c66c394bb80312088b5e1d4eb'),
    ('SFW_Statement.v', '2d8c0df1c8fbf56cc28ba945152e91096b9e7bd8b18625aeaf1ce2c91f01e5b4'),
    ('SFW_Join_Statement.v', '5cefd290fba188486ac37b27e121277c41cc6e8ea0f56891c521c98410e0a91d'),
    ('SFS_Model.v', 'c0134f3dd4ad89b31a4bd784d637750e8f0ac8adcb1e18fcbbf6acddaede0bc1'),
    ('SFS_Statement.v', '0b3daf5610b8f4fbe257adb4315de00aba341e28b01c582b959a96ebe7f6d83c'),
    ('SFM_Model.v', 'd0b9d832220fef6ca76d659b630634bdebae226e9c402e2d4500d294d0a255da'),
    ('SFM_Statement.v', 'e6e6ad27f1e05ab1d4a33290b2e749d2fde525f57400eca542af37173329bc37'),
    ('SFQ_Model.v', '5a4c8cf43448958a2b983e65eedf0a35684efff3e8842e3b5f99967dce6e92b1'),
    ('SFQ_Statement.v', '8f4d0dd4e189cb1568cc497edf5081a847333b3ca1d5a3d91bb6976c678211c7'),
]
FILES = ['SFW_Model.v', 'SFW_Statement.v', 'SFW_Join_Statement.v', 'SFS_Model.v', 'SFS_Statement.v', 'SFM_Model.v',
         'SFM_Statement.v', 'SFQ_Model.v', 'SFQ_Statement.v', 'SFP_Proof.v', 'SFA_Pairs.v', 'SFA_Round.v',
         'SFA_Fin.v', 'SFA_Unp.v', 'SFA_Pack.v', 'SFA_Flocq.v', 'SFA_Sum.v', 'SFA_Main.v',
         'SFS_Vals.v', 'SFS_Range.v', 'SFS_Conv.v', 'SFS_Norm.v', 'SFS_Main.v', 'SFQ_Steps.v',
         'SFR_Real.v', 'SFR_Two.v', 'SFM_Words.v', 'SFM_Proof.v', 'SFQ_Out.v', 'SFQ_Div.v',
         'SFQ_Root.v', 'SFQ_Proof.v', 'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'add-no-mark': ('SFA_Main.v', 'exact (add_right w eb fb L Hfb Heb Hmax (model w) a b (fair_model w) H', 0),
    'sign-set': ('SFS_Vals.v', 'rewrite flip_bit by (unfold word in Wh; lia). rewrite H3.', 0),
    'order-turned': ('SFS_Vals.v', 'destruct (_ <? _); [reflexivity |]. destruct (negb _); reflexivity.', 0),
    'carry-lost': ('SFM_Words.v', 'assert (CC : wadd w c1 c2 = c1 + c2) by (unfold wadd; apply Z.mod_smal', 0),
    'turn-less': ('SFQ_Div.v', 'change (count fair_q (fb + 3)) with (Z.to_nat (fb + 3)).', 0),
    'root-place': ('SFQ_Root.v', 'rewrite (stick_mark w eb fb L) by assumption. set (t := negb (val w (s', 0),
    'ties-away': ('SFA_Main.v', 'symmetry. apply (plus_pat w eb fb L Hfb Heb Hmax); try assumption; try', 0),
    'no-fourth-answer': ('SFS_Main.v', '- rewrite Va. rewrite (proj2 (Z.ltb_lt _ _)) by exact Ma. reflexivity.', 0),
    'narrow-any': ('SFS_Main.v', 'exact (narrow_at w eb fb L H1 H2 H3 eb2 fb2 L2 K1 K3 (model w) (fair_m', 0),
    'no-step': ('SFM_Words.v', 'assert (OR : Z.lor (r2 * A) r0 = r2 * A + r0) by (apply (lor_disj r2 r', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) a step changed under the same statement
    ('add-no-mark', 'a function', 'SFW_Model.v', [('Definition honest (w : Z) : cfg := Cfg 16384 false false false false (clz_mean w).', 'Definition honest (w : Z) : cfg := Cfg 16384 false false true false (clz_mean w).')],
     ('fails', 'SFA_Main', 'add-no-mark'),
     'an addition that forgets which bits it shifted out. Known wrong: on one computed 64-bit sum its last place is 1 too high or too low'),
    ('sign-set', 'a function', 'SFS_Model.v', [('    ret (Z.lxor hi t, lo)', '    ret (Z.lor hi t, lo)')], ('fails', 'SFS_Vals', 'sign-set'),
     'a change of sign that only ever sets the sign. Known wrong: it leaves -1 as it is'),
    ('order-turned', 'a function', 'SFS_Model.v', [('ret (if negb (sa =? 0) then 2 else 0)', 'ret (if negb (sa =? 0) then 0 else 2)')], ('fails', 'SFS_Vals', 'order-turned'),
     'a comparison that turns the order of two sizes round. Known wrong: it says that 1 is greater than 2'),
    ('carry-lost', 'a function', 'SFM_Model.v', [('Definition fair_mul : mcfg := Mcfg false false.', 'Definition fair_mul : mcfg := Mcfg true false.')], ('fails', 'SFM_Words', 'carry-lost'),
     'a product of two pairs of words that loses one inner carry. Not said to be wrong on a named input; refused where the words are added up'),
    ('turn-less', 'a function', 'SFQ_Model.v', [('Definition fair_q : qcfg := Qcfg false false.', 'Definition fair_q : qcfg := Qcfg false true.')], ('fails', 'SFQ_Div', 'turn-less'),
     'loops of the division and of the square root that make one turn less. Not said to be wrong on a named input; refused where the turns are counted'),
    ('root-place', 'a function', 'SFQ_Model.v', [('let! n := ex 729 (2 * w - 3 - fb) in', 'let! n := ex 729 (2 * w - 4 - fb) in')], ('fails', 'SFQ_Root', 'root-place'),
     'a square root put one place too low. Known wrong: every nonzero root then has half its size or loses its form'),
    # (b) the conclusion changed
    ('ties-away', 'b conclusion', 'SFW_Statement.v', [('Hmax BinarySingleNaN.mode_NE', 'Hmax BinarySingleNaN.mode_NA')], ('fails', 'SFA_Main', 'ties-away'),
     'the sum rounded with ties away from zero. Known false: 2^53 + 1 lies half-way between two 64-bit numbers, and the even one is the smaller'),
    ('no-fourth-answer', 'b conclusion', 'SFS_Statement.v', [('None => 3 end.', 'None => 2 end.')], ('fails', 'SFS_Main', 'no-fourth-answer'),
     'a comparison with a NaN asked to answer "greater". Known false: the model answers 3'),
    # (c) a premise dropped
    ('narrow-any', 'c premise', 'SFS_Statement.v', [('limits w eb2 fb2 -> 1 + eb2 + fb2 <= w ->', 'limits w eb2 fb2 ->')], ('fails', 'SFS_Main', 'narrow-any'),
     'the narrowing without the condition that its answer fits one word. Not known false; not proved. Refused where the condition is taken'),
    # (d) a step of the proof left out
    ('no-step', 'd step', 'SFM_Words.v', [('  rewrite Z.mul_mod_distr_r by lia.\n', '\n')], ('fails', 'SFM_Words', 'no-step'),
     'the product of two words without one rewriting'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-64', 'e proof', 'SFA_Main.v', [('Theorem SFW_ADD_64_proved : SFW_ADD_64.\n', 'Theorem SFW_ADD_64_proved : SFW_ADD_64.\nAdmitted.\nTheorem SFW_ADD_64_real : SFW_ADD_64.\n')],
     ('reader', 'SFA_Main.SFW_ADD_64_proved :', ['Admitted']), 'the theorem on the 64-bit addition ends with Admitted'),
    ('axiom-count', 'f axiom', 'SFP_Proof.v', [('Theorem SFW_CLZ_proved : SFW_CLZ.', 'Axiom SFW_CLZ_proved : SFW_CLZ.\nTheorem SFW_CLZ_real : SFW_CLZ.')],
     ('reader', 'SFP_Proof.SFW_CLZ_proved :', ['Axiom']),
     'the count of leading zeros is an Axiom of the same statement, used by the rest. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'SFM_Proof.v', [('Theorem SFM_RANGE_proved : SFM_RANGE.', 'Definition SFM_RANGE : Prop := True.\nTheorem SFM_RANGE_proved : SFM_RANGE.\nProof. exact I. Qed.\nTheorem SFM_RANGE_real : SFM_Statement.SFM_RANGE.')],
     ('fails', 'Identity', 'SFM_Proof.SFM_RANGE /\\'), 'SFM_Proof.v states, under the name SFM_RANGE, the proposition True and proves that'),
    ('guard', 'h guard', 'SFQ_Proof.v', [('Theorem SFQ_DIV_proved : SFQ_DIV.', GUARD + 'Theorem SFQ_DIV_proved : SFQ_DIV.\nProof. exact (False_ind _ (loop 0%nat)). Qed.\nTheorem SFQ_DIV_real : SFQ_DIV.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'SFQ_DIV from False, by a recursion whose termination check is switched off'),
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

# The plants of every32's gate and the folder's gate.json, from one table (2026-12-30). Author: the assistant.
#   python3 -B every32/plants/make_plants.py json          prints gate.json
#   python3 -B every32/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B every32/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B every32/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B every32/plants/make_plants.py list          one line per plant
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

FOLDER = 'every32'
TIER = 'flocq4'
ME = 'every32/plants/make_plants.py'
DEPS = ['f32', 'p32', 'p32r', 'exp32', 'exp32r', 'ieee64', 'sin32', 'cos32',
        'sincos32', 'sincos32i', 'floor32', 'ceil32', 'log32', 'hypot32c', 'sqrt32cr', 'rsqrt32cr',
        'raise32', 'sf64', 'sf64f']
# the statement and definition files, with their sha256
STATEMENTS = [
    ('EV_Model.v', '534a26d55f2c4c36dde200ebb322aea1108f959dd0a1cbaca249c01223d6b10b'),
    ('EVERY32_Statement.v', 'e63cd0152d167adaed649c6ff8e26db51f69fe018998148e3d6613aab97f6d26'),
    ('DOT_Model.v', '1d3501e33c3cb4b231a366a185950cbbfa755b396822878bc0432043d69a35a8'),
    ('DOT32_Statement.v', '1ff67cf6c94cefb3e1825acf4214d0afcaa60dcf549007095f8659d629365c67'),
]
# the folder's other files that a script prints, each with that script
MADE = [
    ('dot32.h', ['every32/print_dot.py', 'text']),
]
FILES = ['EV_Model.v', 'EVERY32_Statement.v', 'DOT_Model.v', 'DOT32_Statement.v', 'Trunc.v',
         'Three.v', 'Same.v', 'Number.v', 'Convert.v', 'Plain.v',
         'Raised.v', 'EVERY32_Proof.v', 'Closed.v', 'Dot16.v', 'DotTerm.v',
         'DotSum.v', 'DotEnd.v', 'DOT32_Proof.v', 'ClosedDot.v', 'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'range-end': ('Raised.v', '- pose proof (exp_in u F K) as D. unfold W_exp32d. rewrite by_core by ', 0),
    'table-place': ('Trunc.v', 'intros [Pp Ep] F H. subst f. change (Z.to_nat (wtrunc p) = Z.to_nat (B', 0),
    'middle-twice': ('DotTerm.v', 'Proof. reflexivity. Qed.', 0),
    'carry-double': ('DotEnd.v', 'unfold digit in Dg. split; [lia |]. set (q := (w + c) / 65536) in *. s', 0),
    'half-distance': ('Raised.v', 'destruct (in_range sine_range wave_clear sin (@G_sin32c) u (neg32 u) S', 0),
    'floor-up': ('Plain.v', '+ rewrite V2. split; [exact E2 | rewrite E1; apply floor_in; exact Bd]', 1),
    'root-of-minus-zero': ('Plain.v', '[reflexivity |]]]].', 0),
    'bad-is-infinity': ('DOT32_Proof.v', 'destruct (Z.eqb_spec (cnt l 74) 0) as [E | E]; [exfalso; apply N; appl', 0),
    'more-terms': ('DotSum.v', 'pose proof (cnt_range l i W) as R. change (2 ^ 32) with 4294967296. sp', 0),
    'any-order-any-list': ('DotSum.v', 'Proof. intros l k H. rewrite !sum_is. apply map_ext. intro i. rewrite ', 0),
    'no-step': ('Convert.v', 'pose proof fmax_lt. lra.', 0),
    'other-statement': ('Identity.v', 'conj MKF.every32.Closed.every32 MKF.every32.ClosedDot.dot32.', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) a step changed under the same statement
    ('range-end', 'a function', 'EV_Model.v', [('(1118925336, PINF32', '(1118925335, PINF32')], ('fails', 'Raised', 'range-end'),
     'exp answered with infinity one input too early. Known false: the last input of its range has a finite value'),
    ('table-place', 'a function', 'EV_Model.v', [('Z.to_nat (wtrunc a)', 'Z.to_nat (wtrunc a + 1)')], ('fails', 'Trunc', 'table-place'),
     'the place in a table read one too far. Refused where the place is worked out'),
    ('middle-twice', 'a function', 'DOT_Model.v', [('wcut (wcut (xl * yh) + wcut (xh * yl))', 'wcut (wcut (xl * yh) + wcut (xl * yh))')], ('fails', 'DotTerm', 'middle-twice'),
     'a product of two numbers with one of its two middle parts taken twice. Known false for two numbers with different halves'),
    ('carry-double', 'a function', 'DOT_Model.v', [('(Z.shiftr v 16, snd st', '(Z.shiftr v 15, snd st')], ('fails', 'DotEnd', 'carry-double'),
     'the carry from one digit to the next taken twice as large. Known false'),
    # (b) the conclusion changed
    ('half-distance', 'b conclusion', 'EVERY32_Statement.v', [('9 * bpow radix2 (-59)', '9 * bpow radix2 (-60)')], ('fails', 'Raised', 'half-distance'),
     'sine and cosine said to be right when the true value is only half as far from a tie. Not said to be false: the proof does not give it'),
    ('floor-up', 'b conclusion', 'EVERY32_Statement.v', [('IZR (Zfloor (real32 u))', 'IZR (Zceil (real32 u))')], ('fails', 'Plain', 'floor-up'),
     'floor asked to give the next whole number above. Known false at 1/2'),
    ('root-of-minus-zero', 'b conclusion', 'EVERY32_Statement.v', [('W_rsqrt32 MZERO32 = NINF32', 'W_rsqrt32 MZERO32 = PINF32')], ('fails', 'Plain', 'root-of-minus-zero'),
     '1/sqrt of minus zero asked to be plus infinity. Known false: it is minus infinity'),
    ('bad-is-infinity', 'b conclusion', 'DOT32_Statement.v', [('W_dot32 l = QNAN32', 'W_dot32 l = PINF32')], ('fails', 'DOT32_Proof', 'bad-is-infinity'),
     'a dot product with an infinity or a NaN in it asked to be infinity. Known false: it is the NaN'),
    # (c) a premise changed
    ('more-terms', 'c premise', 'DOT32_Statement.v', [('<= 65535)%Z.', '<= 70000)%Z.')], ('fails', 'DotSum', 'more-terms'),
     'a dot product of up to 70,000 terms in place of 65,535. The words of the sum could then pass 32 bits'),
    ('any-order-any-list', 'c premise', 'DOT32_Statement.v', [('Permutation l k ->', 'length l = length k ->')], ('fails', 'DotSum', 'any-order-any-list'),
     'two lists of one length asked to give one sum, without the premise that they hold the same terms. Known false'),
    # (d) a step of the proof left out
    ('no-step', 'd step', 'Convert.v', [('pose proof (rn_le _ _ L) as M. rewrite ovf_up in M.', 'pose proof (rn_le _ _ L) as M.')], ('fails', 'Convert', 'no-step'),
     'one rewriting taken out of the proof on numbers too large for 32 bits'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-one', 'e proof', 'Number.v', [('Theorem EV_ONE_proved : EV_ONE.', 'Theorem EV_ONE_proved : EV_ONE.\nAdmitted.\nTheorem EV_ONE_real : EV_ONE.')],
     ('reader', 'Number.EV_ONE_proved :', ['Admitted']), 'the theorem that a table gives each input one answer ends with Admitted'),
    ('axiom-bad', 'f axiom', 'DOT32_Proof.v', [('Theorem DOT_BAD_proved : DOT_BAD.', 'Axiom DOT_BAD_proved : DOT_BAD.\nTheorem DOT_BAD_real : DOT_BAD.')],
     ('reader', 'DOT32_Proof.DOT_BAD_proved :', ['Axiom']),
     'that an infinity or a NaN gives the NaN is an Axiom. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'ClosedDot.v', [('Definition dot32 : DOT32 := DOT32_Proof.DOT32_proved.', 'Definition DOT32 : Prop := True.\nDefinition dot32 : DOT32 := I.')],
     ('fails', 'Identity', 'other-statement'), 'ClosedDot.v states, under the name DOT32, the proposition True and proves that'),
    ('guard', 'h guard', 'Closed.v', [('Definition every32 : EVERY32 := EVERY32_Proof.EVERY32_proved.', GUARD + 'Definition every32 : EVERY32 := False_ind _ (loop 0%nat).')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'EVERY32 from False, by a recursion whose termination check is switched off'),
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
    L += ['  %s: %s,' % (d(FOLDER + '/' + f), d(g)) for f, g in MADE]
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

# The plants of raise32's gate and the folder's gate.json, from one table (2026-12-24). Author: the assistant.
#   python3 -B raise32/plants/make_plants.py json          prints gate.json
#   python3 -B raise32/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B raise32/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B raise32/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B raise32/plants/make_plants.py list          one line per plant
# The form is sqrt32cr/plants/make_plants.py's. A plant is one source of the folder with ONE change (the whole of Final.v
# for other-statement and guard), put in place of that source; the gate must refuse it for the reason its entry states:
#   "fails": M, "text": T    every file before M compiles, M does not, and M's output holds T;
#   "reader": T              every file compiles and the reading of Print Assumptions holds a violation with T.
# gate.json names this script as the generator of itself and of every plant file, so gate4.py runs it and compares
# byte for byte. The text to change must occur exactly once in its source. A refusal is pinned to a line of a proof file
# by that line's text, which must occur exactly once there; if it is gone, this script stops and says where.
# WHAT A PLANT SHOWS: that the gate read the new code and refuses that one defect. WHAT IT DOES NOT: a plant on the
# statement is refused where the proof script no longer fits it. That is not a proof that the changed statement is
# false; each entry's "what" says which are known false and why. The row that holds the statement itself is the gate's
# hash row, not a plant.
import hashlib, json, os, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); DIR = os.path.dirname(HERE)

STATEMENT_SHA256 = 'fc956eed16c2b363c10eae264a30941486e791364561d1ee934d478eb06e6fc0'
DEPS = ['f32', 'p32', 'p32r', 'exp32', 'exp32r', 'ieee64', 'log32', 'hypot32c']
FILES = ['Steps.v', 'RAISE32_Statement.v', 'Round64.v', 'Sums.v', 'ExpGoals.v', 'LogGoals.v', 'SinGoals.v', 'CosGoals.v',
         'OneRound.v', 'ExpSums.v', 'LogSums.v', 'TrigSums.v', 'ExpReduce.v', 'ExpBound.v', 'ExpProof.v', 'LogParts.v', 'LogErr.v',
         'LogProof.v', 'TrigPoly.v', 'TrigCore.v', 'SinProof.v', 'CosProof.v', 'Walk.v', 'Link.v', 'Lands.v', 'Final.v', 'Identity.v']
S, G, F = 'RAISE32_Statement.v', 'Steps.v', 'Final.v'
ME = 'raise32/plants/make_plants.py'

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'exp-lists': ('ExpSums.v', 'Lemma lists_ok : forallb list_ok (seq 0 32) = true.', 0),
    'log-lists': ('LogSums.v', 'Lemma ln_lists_ok : forallb ln_list_ok (seq 0 23) = true.', 0),
    'sine-graph': ('SinProof.v', 'change ((if Rlt_dec x zero then - a else a,', 0),
    'faith': ('Lands.v', 'Proof. intros A B b Fb Hb. destruct (A b Fb Hb) as [_ [F _]].', 0),
    'by-clear': ('Lands.v', 'Proof. intros A C b Fb Hb. destruct (A b Fb Hb) as [_ [_ N]].', 0),
    'clear-all': ('Lands.v', 'intros E L S C [CE [CL [CS CC]]].', 0),
    'small': (F, 'destruct (SinProof.SIN32C_TINY_proved _ F H) as [E1 E2]. split; [| exact E2].', 0),
    'ends': (F, 'Proof. exact ExpProof.EXP32D_ENDS_proved. Qed.', 0),
    'gap-rel': ('LogSums.v', 'set (v := Rabs r * u) in *. set (w := Rabs r * Rabs r * Rabs r) in *. pw. lra.', 0),
    'root-up': ('Sums.v', 'destruct (quot (v * v) D HD) as [_ L]. unfold su. rewrite plus_IZR.', 0),
}
OTHER = '''(* Plant: under the name RAISE32, the proposition True, and its proof. The identity must refuse a theorem of another
   statement that carries the statement's name. *)
From MKF.raise32 Require Import RAISE32_Statement.
Definition RAISE32 : Prop := True.
Theorem RAISE32_proved : RAISE32.
Proof. exact I. Qed.
'''
GUARD = '''(* Plant: RAISE32 from False, by a recursion whose termination check is switched off. *)
From MKF.raise32 Require Import RAISE32_Statement.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem RAISE32_proved : RAISE32.
Proof. exact (False_ind _ (loop 0)). Qed.
'''
END = '    (conj (lands_of E L S C) (cr_of_clear E L S C)))))))).\nQed.'

# (name, class, source, changes or whole text, expectation, what)
PLANTS = [
    # (a) a function changed under the same statement
    ('sine-sign', 'a function', G, [('sel_lt2 s x (k (0, 0)) (turn s p) p.', 'sel_lt2 s x (k (0, 0)) p (turn s p).')],
     ('fails', 'SinProof', 'sine-graph'),
     'sin32c with the sign turned for positive x instead of negative. Known false: it gives a negative number at x = 1. Refused '
     'where the proof reads the expression'),
    ('exp-list', 'a function', G, [('(1150553904472413, -50)', '(1150553904472414, -50)')], ('fails', 'ExpSums', 'exp-lists'),
     'one entry of exp32d\'s list with its last digit changed. Not said to be false; refused where the list is compared with '
     'the powers of two'),
    ('log-list', 'a function', G, [('(3426319415799089, -98)', '(-3426319415799089, -98)')], ('fails', 'LogSums', 'log-lists'),
     'one entry of log32c\'s list with the wrong sign. Not said to be false; refused where the list is compared with ln'),
    # (b) the conclusion changed
    ('round-down', 'b conclusion', S, [('(clear32 e (f (B2R b)) -> B2R (G b) = RN32 (f (B2R b))).', '(clear32 e (f (B2R b)) -> B2R (G b) = RD32 (f (B2R b))).')],
     ('fails', 'Lands', 'by-clear'),
     'the number below asked in place of the nearest. Known false: at x = 2 the nearest binary32 number to e^x lies above it. Refused where the nearest number is drawn from it'),
    ('ends-early', 'b conclusion', S, [('exp x < bpow radix2 (-150)', 'exp x < bpow radix2 (-151)')], ('fails', 'Final', 'ends'),
     'below exp\'s range, e^x asked under a quarter of the smallest binary32 number. Known false: at the first input below the '
     'range, -13627829 / 2^17, e^x lies between 2^-151 and 2^-150. Refused where the ends are taken over'),
    ('lands-half', 'b conclusion', S, [('range (B2R b) -> finite32 (B2R (G b)).', 'range (B2R b) -> finite32 (B2R (G b)) /\\ Rabs (B2R (G b)) <= bpow radix2 127.')],
     ('fails', 'Lands', 'faith'),
     'the results asked to stay below 2^127 as well. Known false: at the upper end of exp\'s range, 11629079 / 2^17, e^x is above 3 10^38 and 2^127 is below 2 10^38. Refused where the bound is drawn from the faithful result'),
    # (c) a premise dropped or widened
    ('no-clear', 'c premise', S, [('(clear32 e (f (B2R b)) -> B2R (G b) = RN32 (f (B2R b))).', '(B2R (G b) = RN32 (f (B2R b))).')],
     ('fails', 'Lands', 'by-clear'),
     'the nearest number without the condition that the value is clear. Not known false: two measurements found every input clear. It is not proved, and the plant shows that the gate does not let it pass as proved'),
    ('clear-three', 'c premise', S, [('  all_clear sine_range (9 * bpow radix2 (-59)) sin /\\ all_clear cosine_range (9 * bpow radix2 (-59)) cos.', '  all_clear sine_range (9 * bpow radix2 (-59)) sin.')],
     ('fails', 'Lands', 'clear-all'),
     'CLEAR without its part on the cosine, while the conclusion still speaks of the cosine. Not known false; not proved. Refused where the four parts are taken'),
    ('any-input', 'c premise', S, [('  forall b : b64, is_finite b = true -> range (B2R b) ->\n  is_finite (G b) = true', '  forall b : b64, range (B2R b) ->\n  is_finite (G b) = true')],
     ('fails', 'Lands', 'faith'),
     'the four functions without the premise that the input is finite. Known false: a NaN has the real value 0 in Flocq, 0 is in '
     'exp\'s range, and exp32d of a NaN is no finite number. Refused where the proof takes the premise'),
    ('small-wide', 'c premise', S, [('Rabs (B2R b) <= bpow radix2 (-12) ->', 'Rabs (B2R b) <= bpow radix2 (-4) ->')],
     ('fails', 'Final', 'small'),
     'the sine\'s small inputs taken up to 2^-4. Known false at 2^-5: its sine is not 2^-5. Refused where the premise is used'),
    # (d) a step of the proof left out
    ('no-step', 'd step', 'LogSums.v', [('rewrite !Rabs_mult in G. ', '')], ('fails', 'LogSums', 'gap-rel'),
     'the bound on what ten terms of ln (1 + z) leave out, without one rewriting'),
    ('root-down', 'd step', 'Sums.v', [('(v * v / D + 1)%Z', '(v * v / D)%Z')], ('fails', 'Sums', 'root-up'),
     'the upper of the two sequences of squares rounded down like the lower one'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-top', 'e proof', F, [(END, END[:-4] + 'Admitted.')], ('reader', 'Final.RAISE32_proved :', ['Admitted']),
     'the theorem ends with Admitted'),
    ('axiom-bound', 'f axiom', 'LogProof.v',
     [('Theorem LOG32C_BOUND_proved : LOG32C_BOUND.', 'Theorem LOG32C_BOUND_real : LOG32C_BOUND.'),
      ('(* the answer is the sum, rounded once *)', 'Axiom LOG32C_BOUND_proved : LOG32C_BOUND.\n(* the answer is the sum, rounded once *)')],
     ('reader', 'LogProof.LOG32C_BOUND_proved :', ['Axiom']),
     'log32c\'s error bound is an Axiom of the same statement, used by the rest. True (the real file proves it): refused as an '
     'assumption, not as a falsehood'),
    ('other-statement', 'g identity', F, OTHER, ('fails', 'Identity', 'has type "Final.RAISE32"'),
     'Final.v states, under the name RAISE32, the proposition True and proves that'),
    ('guard', 'h guard', F, GUARD, ('reader', 'is assumed to be guarded', ['bypass_check']),
     'RAISE32 from False, by a recursion whose termination check is switched off'),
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
    return 'raise32/%s", line %d, characters' % (f, n[0] + more)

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
    if hashlib.sha256(raw(S)).hexdigest() != STATEMENT_SHA256: raise Stop('%s is not the frozen statement %s' % (S, STATEMENT_SHA256))
    d = json.dumps
    L = ['{"name": "RAISE32", "tier": "flocq4", "deps": %s,' % d(DEPS),
         ' "files": %s,' % d(FILES),
         ' "identity": "Identity",',
         ' "statement": {"file": %s, "sha256": %s},' % (d(S), d(STATEMENT_SHA256)),
         ' "generated": {', '  "raise32/gate.json": %s,' % d([ME, 'json'])]
    L += ['  %s: %s%s' % (d('raise32/' + plant_path(n, p[2])), d([ME, 'plant', n]), ',' if n != NAMES[-1] else '')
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
                print('wrote raise32/%s %s' % (path, hashlib.sha256(b).hexdigest()))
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

# The plants of hypot32c's gate and the folder's gate.json, from one table (2026-12-24). Author: the assistant.
#   python3 -B hypot32c/plants/make_plants.py json          prints gate.json
#   python3 -B hypot32c/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B hypot32c/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B hypot32c/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B hypot32c/plants/make_plants.py list          one line per plant
# The form is sqrt32cr/plants/make_plants.py's. A plant is one source of the folder with ONE change (the whole of IEEE.v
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

STATEMENT_SHA256 = '28e7008a5222cf0a2ff8e9a6c1b208bf335043156e73d1ce6898ca9ba07398aa'
DEPS = ['f32', 'p32', 'p32r', 'exp32', 'exp32r', 'ieee64']
FILES = ['HYPOT32C_Statement.v', 'Model.v', 'IEEE.v', 'Identity.v']
S, M, I = 'HYPOT32C_Statement.v', 'Model.v', 'IEEE.v'
ME = 'hypot32c/plants/make_plants.py'

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'shape-cor': (M, 'rewrite !T32_proof by (apply generic_format_round; typeclasses eauto).', 0),
    'shape-end': (M, 'rewrite !T32_proof by (apply generic_format_round; typeclasses eauto).', 1),
    'below-mid': (M, 'fold p. pose proof (succ_above p F P0). lra.', 0),
    'fin-sign': (I, 'destruct s1, s2; vm_compute; reflexivity.', 0),
    'fin-over': (I, 'intros H. rewrite Vh, <- ovf_up.', 0),
    'nan-start': (I, 'intros b1 b2 I1 I2 H. destruct (finite_or b1 I1) as [F1 | E1].', 0),
}
OTHER = '''(* Plant: under the name HYPOT32C_CR, the proposition True, and its proof. The identity must refuse a theorem of
   another statement that carries the statement's name. *)
From MKF.hypot32c Require Import HYPOT32C_Statement.
Definition HYPOT32C_CR : Prop := True.
Theorem HYPOT32C_CR_proved : HYPOT32C_CR.
Proof. exact I. Qed.
'''
GUARD = '''(* Plant: HYPOT32C_CR from False, by a recursion whose termination check is switched off. *)
From MKF.hypot32c Require Import HYPOT32C_Statement.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem HYPOT32C_CR_proved : HYPOT32C_CR.
Proof. exact (False_ind _ (loop 0)). Qed.
'''
END = 'Proof. exact (conj HYPOT32C_FINITE_proved (conj HYPOT32C_INF_proved HYPOT32C_NAN_proved)). Qed.'

# (name, class, source, changes or whole text, expectation, what)
PLANTS = [
    # (a) the function changed under the same statement
    ('no-correction', 'a function', S, [('  o_sel_le o n2 k2 (o_sel_le o k2 n2 cor k) k.', '  k.')],
     ('fails', 'Model', 'shape-cor'),
     'the function without its correction, which is the graph of p32\'s hypot32. Known false: at the binary32 patterns '
     '4B000072 and 45350544 it gives 4B000072, and the number nearest to the root is 4B000073 (exact integers). Refused '
     'where the proof reads the graph'),
    ('wrong-way', 'a function', S, [('let up := o_sel_lt o k k2 k2 k in', 'let up := o_sel_lt o k k2 k k2 in')],
     ('fails', 'Model', 'shape-end'),
     'the function with the neighbour below taken for the one above. Refused where the proof reads the graph'),
    # (b) the conclusion changed
    ('overflow-late', 'b conclusion', S, [('(OVF32 <= r -> bpow radix2 128 <= B2R h)', '(OVF32 <= r -> bpow radix2 129 <= B2R h)')],
     ('fails', 'IEEE', 'fin-over'),
     'a result of at least 2^129 asked where the root reaches the overflow threshold. Known false at the largest '
     'binary32 number twice: that root is above the threshold and below 2^129 - 2^105, so its rounding is below 2^129 '
     '(exact integers). Refused where the clause is proved'),
    ('sign-minus', 'b conclusion', S, [('is_finite h = true /\\ Bsign h = false /\\', 'is_finite h = true /\\ Bsign h = true /\\')],
     ('fails', 'IEEE', 'fin-sign'),
     'a negative sign asked of every finite result. Known false at (0, 0), where the result is +0 (computed by the proof). '
     'Refused there'),
    # (c) a premise dropped
    ('nan-any', 'c premise', S, [('is_inf64 b1 = false -> is_inf64 b2 = false -> is_nan b1', 'is_inf64 b1 = false -> is_nan b1')],
     ('fails', 'IEEE', 'nan-start'),
     'a NaN asked for a NaN and any other input. False at (NaN, infinity), where the infinity clause gives +infinity. '
     'Refused where the proof takes the premise'),
    # (d) a step of the proof left out
    ('no-step', 'd step', M, [('fold p. pose proof (succ_above p F P0). lra.', 'fold p. lra.')],
     ('fails', 'Model', 'below-mid'),
     'the proof without the fact that a number lies below its midpoint with the next one'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-top', 'e proof', I, [(END, END[:-4] + 'Admitted.')],
     ('reader', 'IEEE.HYPOT32C_CR_proved :', ['Admitted']), 'the theorem ends with Admitted'),
    ('axiom-model', 'f axiom', M,
     [('Theorem graph_correct (x y : R)', 'Theorem graph_correct_real (x y : R)'),
      ('Theorem HYPOT32C_MODEL_proved', 'Axiom graph_correct : forall x y : R, format32 x -> format32 y -> '
       'G_hypot32c_fin R model_ops x y = RN32 (sqrt (x * x + y * y)).\nTheorem HYPOT32C_MODEL_proved')],
     ('reader', 'Model.graph_correct :', ['Axiom']),
     'the theorem about the model is an Axiom of the same statement, used by the rest. True (the real file proves it): '
     'refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', I, OTHER, ('fails', 'Identity', 'has type "IEEE.HYPOT32C_CR"'),
     'IEEE.v states, under the name HYPOT32C_CR, the proposition True and proves that'),
    ('guard', 'h guard', I, GUARD, ('reader', 'is assumed to be guarded', ['bypass_check']),
     'HYPOT32C_CR from False, by a recursion whose termination check is switched off'),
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
    return 'hypot32c/%s", line %d, characters' % (f, n[0] + more)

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
    L = ['{"name": "HYPOT32C", "tier": "flocq4", "deps": %s,' % d(DEPS),
         ' "files": %s,' % d(FILES),
         ' "identity": "Identity",',
         ' "statement": {"file": %s, "sha256": %s},' % (d(S), d(STATEMENT_SHA256)),
         ' "generated": {', '  "hypot32c/gate.json": %s,' % d([ME, 'json'])]
    L += ['  %s: %s%s' % (d('hypot32c/' + plant_path(n, p[2])), d([ME, 'plant', n]), ',' if n != NAMES[-1] else '')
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
                print('wrote hypot32c/%s %s' % (path, hashlib.sha256(b).hexdigest()))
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

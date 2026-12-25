# The plants of rsqrt32cr's gate and the folder's gate.json, from one table (2026-12-24). Author: the assistant.
#   python3 -B rsqrt32cr/plants/make_plants.py json          prints gate.json
#   python3 -B rsqrt32cr/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B rsqrt32cr/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B rsqrt32cr/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B rsqrt32cr/plants/make_plants.py list          one line per plant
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

STATEMENT_SHA256 = '474d4478e71a28f8ede26f53b189631753644d8033ae220979371adaec2704d6'
DEPS = ['f32', 'p32']
FILES = ['RSQRT32CR_Statement.v', 'Walk.v', 'Scale.v', 'Base.v', 'Part0.v', 'Part1.v', 'Part2.v', 'Part3.v', 'Part4.v', 'Part5.v',
         'Part6.v', 'Part7.v', 'Final.v', 'Identity.v']
S, W, B, F = 'RSQRT32CR_Statement.v', 'Walk.v', 'Base.v', 'Final.v'
ME = 'rsqrt32cr/plants/make_plants.py'

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'walk-step': (W, 'split; [split; [exact S | split; [rewrite E2; ring | split; [rewrite E3; ring | exact R]]] |].', 0),
    'part-1': ('Part1.v', 'Proof. vm_cast_no_check (eq_refl true). Qed.', 0),
    'part-3': (F, 'exact (run_far _ _ Part3.part _ J).', 0),
    'scale-use': ('Scale.v', 'intros B x F Hx. destruct (split_4 x F Hx) as (r & k & Fr & Hr & Hk & ->).', 0),
    'scale-end': ('Scale.v', 'rewrite (graph_scales r k Hr Hk), (answer_scales r k Hr Hk), (B r Fr Hr). reflexivity.', 0),
    'near-end': (B, 'apply Rabs_le_inv in E1. pw. lra.', 0),
}
OTHER = '''(* Plant: under the name RSQRT32_CR, the proposition True, and its proof. The identity must refuse a theorem of
   another statement that carries the statement's name. *)
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement.
Definition RSQRT32_CR : Prop := True.
Theorem RSQRT32_CR_proved : RSQRT32_CR.
Proof. exact I. Qed.
'''
GUARD = '''(* Plant: RSQRT32_CR from False, by a recursion whose termination check is switched off. *)
From MKF.rsqrt32cr Require Import RSQRT32CR_Statement.
#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.
Theorem RSQRT32_CR_proved : RSQRT32_CR.
Proof. exact (False_ind _ (loop 0)). Qed.
'''
END = 'Proof. exact (RSQRT32_SPLIT_proved RSQRT32_BASE_proved). Qed.'
LAST = 'g_rsqrt32 x = RN32 (/ sqrt x).'

# (name, class, source, changes or whole text, expectation, what)
PLANTS = [
    # (a) the computed check changed
    ('twice-as-far', 'a check', W,
     [('2 ^ 73 = q * (m * m) + r /\\ 4194304 < r < m * m - 4194304.', '2 ^ 73 = q * (m * m) + r /\\ 8388608 < r < m * m - 8388608.'),
      ('St ((4194304 <? r1) && (r1 <? s1 - 4194304))', 'St ((8388608 <? r1) && (r1 <? s1 - 8388608))'),
      ('far m -> 4194304 < Z.abs', 'far m -> 8388608 < Z.abs')],
     ('fails', 'Part1', 'part-1'),
     'the walk asked for a distance of 2^23 in place of 2^22. Known false at m = 19677501, whose square has a multiple 5034742 '
     'away from 2^73; that is the least distance of all. Refused where the kernel computes the part that holds this m'),
    ('short-part', 'a check', 'Part3.v', [('1048576 = true', '1048575 = true')], ('fails', 'Final', 'part-3'),
     'one part of the walk that stops one number early. True as it stands, but one odd number is left unchecked; refused where '
     'the parts are put together'),
    # (b) the conclusion changed
    ('round-down', 'b conclusion', S, [(LAST, LAST.replace('RN32', 'RD32'))], ('fails', 'Scale', 'scale-end'),
     'the number below asked in place of the nearest. Known false: at x = 6 the nearest binary32 number to 1 / sqrt x lies above it. Refused where the scaling is put together'),
    # (c) a premise dropped
    ('any-real', 'c premise', S, [('forall x : R, format32 x -> 0 < x < bpow radix2 128 ->', 'forall x : R, 0 < x < bpow radix2 128 ->')],
     ('fails', 'Scale', 'scale-use'),
     'every real number asked, not the binary32 ones alone. Known false: where 1 / sqrt x crosses a halfway point, two real '
     'numbers that the first rounding cannot tell apart have different nearest answers. Refused where the premise is taken'),
    # (d) a step of the proof
    ('closer', 'd step', B, [('Rabs (RN64 (1 / RN64 s) * s - 1) <= 8 / 5 * b2 (-53).', 'Rabs (RN64 (1 / RN64 s) * s - 1) <= 7 / 5 * b2 (-53).')],
     ('fails', 'Base', 'near-end'),
     'the error before the last rounding claimed below 1.4 units; the proof gives 1.5 and a little. Not said to be false'),
    ('wrong-step', 'd step', W, [('(p + 8 * q1 - d1 * w)', '(p + 4 * q1 - d1 * w)')], ('fails', 'Walk', 'walk-step'),
     'the walk with a wrong step for p = q w. Refused where the step is proved'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-top', 'e proof', F, [(END, END[:-4] + 'Admitted.')], ('reader', 'Final.RSQRT32_CR_proved :', ['Admitted']),
     'the theorem ends with Admitted'),
    ('axiom-part', 'f axiom', 'Part5.v', [('Lemma part :', 'Axiom part :'), ('\nProof. vm_cast_no_check (eq_refl true). Qed.', '')],
     ('reader', 'Part5.part :', ['Axiom']),
     'one part of the walk is an Axiom of the same statement. True (the real file computes it): refused as an assumption, not as '
     'a falsehood'),
    ('other-statement', 'g identity', F, OTHER, ('fails', 'Identity', 'has type "Final.RSQRT32_CR"'),
     'Final.v states, under the name RSQRT32_CR, the proposition True and proves that'),
    ('guard', 'h guard', F, GUARD, ('reader', 'is assumed to be guarded', ['bypass_check']),
     'RSQRT32_CR from False, by a recursion whose termination check is switched off'),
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
    return 'rsqrt32cr/%s", line %d, characters' % (f, n[0] + more)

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
    L = ['{"name": "RSQRT32CR", "tier": "flocq4", "deps": %s,' % d(DEPS),
         ' "files": %s,' % d(FILES),
         ' "identity": "Identity",',
         ' "statement": {"file": %s, "sha256": %s},' % (d(S), d(STATEMENT_SHA256)),
         ' "generated": {', '  "rsqrt32cr/gate.json": %s,' % d([ME, 'json'])]
    L += ['  %s: %s%s' % (d('rsqrt32cr/' + plant_path(n, p[2])), d([ME, 'plant', n]), ',' if n != NAMES[-1] else '')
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
                print('wrote rsqrt32cr/%s %s' % (path, hashlib.sha256(b).hexdigest()))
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

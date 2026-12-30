# The plants of onewall's gate and the folder's gate.json, from one table (2026-12-29). Author: the assistant.
#   python3 -B onewall/plants/make_plants.py json          prints gate.json
#   python3 -B onewall/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B onewall/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B onewall/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B onewall/plants/make_plants.py list          one line per plant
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

FOLDER = 'onewall'
TIER = 'reals2'
ME = 'onewall/plants/make_plants.py'
DEPS = []
# the statement and definition files, with the sha256 that the owner computed for each on 2026-12-29
STATEMENTS = [
    ('ONEWALL_Statement.v', '86e063484ff526d5fd48f3f8eefda51bd30ea864d919804f7851727ec4e01c2f'),
]
FILES = ['ONEWALL_Statement.v', 'Plane.v', 'Words.v', 'Line.v', 'Closed.v',
         'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'hidden-by-one': ('Words.v', 'assert (H1 : cr v e w <= al v e w - gB v e) by lia. assert (H2 : betwe', 0),
    'free-with-the-margin': ('Words.v', 'unfold says_free in H. assert (D : cr v e w - al v e w - gB v e > 0 \\/', 0),
    'between-the-far-side': ('Words.v', 'Proof. unfold is_box, between, btw. lia. Qed.', 0),
    'smaller-box': ('Words.v', 'fold (gU v e) (gV v e). lia. }', 0),
    'line-number-side': ('Line.v', 'destruct (A u y0 y1 Y) as [(-> & -> & ->)|(-> & -> & ->)]; destruct (A', 0),
    'touch-is-free': ('Line.v', '|lia]. destruct D2 as [(? & -> & ->)|(? & ? & ?)]; [|lia]. split; lia.', 0),
    'end-at-the-wall': ('Line.v', '& C2); split; [lia|] ]).', 0),
    'wall-of-one-side': ('Line.v', 'unfold wall, bx, by_, ba, bb in *; rewrite ?mult_IZR, ?plus_IZR, ?minu', 0),
    'example-elsewhere': ('Closed.v', '- exists (Box 0 0 1 1), (Box 100 100 1 1), (Box 70 30 1 1). vm_compute', 0),
    'no-step': ('Words.v', 'pose proof (abs_prod V (d1 - w1) (IZR (ba w) + IZR mx)). pose proof (a', 1),
    'other-statement': ('Identity.v', 'Definition identity_check : MKF.onewall.ONEWALL_Statement.ONEWALL := M', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) one of the words that give an answer changed
    ('hidden-by-one', 'a function', 'ONEWALL_Statement.v', [('- cr v e w + 1) (between', '- cr v e w + 2) (between')],
     ('fails', 'Words', 'hidden-by-one'), 'the word "hidden" given one unit too early. Known false: it is then also said of two boxes with a line that just passes the wall\'s corner'),
    ('free-with-the-margin', 'a function', 'ONEWALL_Statement.v', [('Z.max (cr v e w - al v e w - gB v e) (beyond', 'Z.max (cr v e w - al v e w + gB v e) (beyond')],
     ('fails', 'Words', 'free-with-the-margin'), 'the word "free" with the margin of the two boxes added in place of taken off. Known false'),
    ('between-the-far-side', 'a function', 'ONEWALL_Statement.v', [('Z.min (lo - Z.min (c + h) (z + r)) (Z', 'Z.min (lo - Z.min (c - h) (z + r)) (Z')],
     ('fails', 'Words', 'between-the-far-side'), 'a wall said to lie between two boxes when it is only past the first one\'s near side. Known false: lines then pass beside a wall that is said to stop them all'),
    ('smaller-box', 'a function', 'ONEWALL_Statement.v', [('Z.abs (gU v e) * Z.max (bb v) (bb e) +', 'Z.abs (gU v e) * Z.min (bb v) (bb e) +')],
     ('fails', 'Words', 'smaller-box'), 'the margin taken from the smaller of the two boxes. Known false: a point far out in the larger one is then forgotten'),
    ('line-number-side', 'a function', 'ONEWALL_Statement.v', [('- Z.abs u * bb w - Z.abs v * ba w)', '- Z.abs u * bb w - Z.abs u * ba w)')],
     ('fails', 'Line', 'line-number-side'), 'the number of a line with one side of the wall weighed by the wrong direction. Known false: it is then 0 for some lines that miss the wall'),
    # (b) the conclusion changed
    ('touch-is-free', 'b conclusion', 'ONEWALL_Statement.v', [('(dy * x1) - k >= 0.', '(dy * x1) - k > 0.')],
     ('fails', 'Line', 'touch-is-free'), 'a line that only touches the wall\'s corner said not to meet it. Known false: the wall\'s border belongs to it'),
    ('end-at-the-wall', 'b conclusion', 'ONEWALL_Statement.v', [('~ (Z.max px qx < x0 \\/', '~ (Z.max px qx <= x0 \\/')],
     ('fails', 'Line', 'end-at-the-wall'), 'a line that ends on the wall\'s side said not to meet it. Known false, as for touch-is-free'),
    ('wall-of-one-side', 'b conclusion', 'ONEWALL_Statement.v', [('Box (x0 + x1) (y0 + y1) (x1 - x0) (y1 - y0).', 'Box (x0 + x1) (y0 + y1) (x1 - x0) (x1 - x0).')],
     ('fails', 'Line', 'wall-of-one-side'), 'a wall as wide as it is high. Known false for every wall that is not a square'),
    ('example-elsewhere', 'b conclusion', 'ONEWALL_Statement.v', [('beyond v e w <= 0 /\\ says_free', 'beyond v e w > 0 /\\ says_free')],
     ('fails', 'Closed', 'example-elsewhere'), 'the second example asked to be free because the wall lies to one side. Its boxes do not show that'),
    # (d) a step of a proof left out
    ('no-step', 'd step', 'Words.v', [(' pose proof (abs_prod U (d2 - w2) (IZR (bb w) + IZR my)).\n        lra. }', '\n        lra. }')],
     ('fails', 'Words', 'no-step'), 'one bound of a product taken out of the proof of FREE'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-turned', 'e proof', 'Line.v', [('Theorem turned_ok : TURNED.', 'Theorem turned_ok : TURNED.\nProof.\nAdmitted.\nTheorem turned_real : TURNED.')],
     ('reader', 'Line.turned_ok :', ['Admitted']), 'the theorem on a line read from its other end ends with Admitted'),
    ('axiom-meets', 'f axiom', 'Line.v', [('Theorem meets_ok : MEETS.', 'Axiom meets_ok : MEETS.\nTheorem meets_real : MEETS.')],
     ('reader', 'Line.meets_ok :', ['Axiom']), 'the theorem on the test of one line is an Axiom. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'Closed.v', [('Theorem onewall_holds : ONEWALL.', 'Definition ONEWALL : Prop := True.\nTheorem onewall_holds : ONEWALL.\nProof. exact I. Qed.\nTheorem onewall_real : ONEWALL_Statement.ONEWALL.')],
     ('fails', 'Identity', 'other-statement'), 'Closed.v states, under the name ONEWALL, the proposition True and proves that'),
    ('guard', 'h guard', 'Closed.v', [('Theorem onewall_holds : ONEWALL.', GUARD + 'Theorem onewall_holds : ONEWALL.\nProof. exact (False_ind _ (loop 0%nat)). Qed.\nTheorem onewall_real : ONEWALL.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'ONEWALL from False, by a recursion whose termination check is switched off'),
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

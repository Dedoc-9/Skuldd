# The plants of sightline's gate and the folder's gate.json, from one table (2026-12-29). Author: the assistant.
#   python3 -B sightline/plants/make_plants.py json          prints gate.json
#   python3 -B sightline/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B sightline/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B sightline/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B sightline/plants/make_plants.py list          one line per plant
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

FOLDER = 'sightline'
TIER = 'reals2'
ME = 'sightline/plants/make_plants.py'
DEPS = []
# the statement and definition files, with the sha256 that the owner computed for each on 2026-12-29
STATEMENTS = [
    ('SIGHTLINE_Statement.v', 'd7eb30ce35df072d6279b1b1b2939480b8c8f97d3fcc2cda28a0cca160d1700b'),
]
FILES = ['Plane.v', 'Keep.v', 'Move.v', 'SIGHTLINE_Statement.v', 'Meaning.v',
         'Sees.v', 'Closed.v', 'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'no-hair': ('Sees.v', 'replace (IZR (-1) * e) with (- e) by ring. replace (IZR 1 * e) with e ', 0),
    'square-cut-off': ('Meaning.v', 'Proof. unfold ev, ev2, hmul. rewrite plus_IZR, !mult_IZR. ring. Qed.', 0),
    'backwards': ('Meaning.v', 'replace (r * (- ev e d * ev e m)) with (- (r * ev e d) * ev e m) by ri', 1),
    'wall-with-border': ('Meaning.v', '* destruct (hlt lo u) eqn:A1, (hlt u hi) eqn:A2; cbn [andb];', 1),
    'earlier-beginning': ('Meaning.v', 'destruct strict; split; intros; lra.', 0),
    'any-order': ('Meaning.v', 'rewrite !andb_true_iff, !negb_true_iff in H. destruct H as [[[H1 H2] H', 0),
    'no-single-corner': ('Sees.v', '- destruct H as ([x y] & I & H). apply in_prod_iff in I. exists x, y. ', 0),
    'no-wall-corners': ('Sees.v', '- destruct H as ([x y] & I & H). apply in_prod_iff in I. exists x, y. ', 0),
    'ends-not-asked': ('Sees.v', '- intros (px & py & qx & qy & CP & CQ & F). destruct (keeps_off_all px', 0),
    'no-step': ('Sees.v', 'set (e := Rmin E (c / 2)). assert (He : 0 < e /\\ e <= E /\\ e < c) by (', 0),
    'other-statement': ('Identity.v', 'Definition identity_check : MKF.sightline.SIGHTLINE_Statement.SIGHTLIN', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) the program changed
    ('no-hair', 'a function', 'SIGHTLINE_Statement.v', [('HBox (xmin r, -1) (ymin r, -1) (xmax r, 1) (ymax r, 1).', 'HBox (xmin r, 0) (ymin r, 0) (xmax r, 0) (ymax r, 0).')],
     ('fails', 'Sees', 'no-hair'), 'the walls as they are in place of a hair larger. Known wrong: a line may then run along a wall\'s side, which touches it'),
    ('square-cut-off', 'a function', 'SIGHTLINE_Statement.v', [('snd a * fst b, snd a * snd b).', 'snd a * fst b, 0).')],
     ('fails', 'Meaning', 'square-cut-off'), 'a product of two numbers with a hair that forgets the square of the hair'),
    ('backwards', 'a function', 'SIGHTLINE_Statement.v', [('FromTo (hmul (hsub u hi) m) (hmul (hsub u lo) m)', 'FromTo (hmul (hsub u lo) m) (hmul (hsub u hi) m)')],
     ('fails', 'Meaning', 'backwards'), 'the part of a line that runs backwards with its two ends exchanged'),
    ('wall-with-border', 'a function', 'SIGHTLINE_Statement.v', [('if strict then hlt else hle in', 'if strict then hle else hle in')],
     ('fails', 'Meaning', 'wall-with-border'), 'a line along the side of a larger wall counted as inside it'),
    ('earlier-beginning', 'a function', 'SIGHTLINE_Statement.v', [('(if lt2 a0 b0 then b0 else a0)', '(if lt2 a0 b0 then a0 else b0)')],
     ('fails', 'Meaning', 'earlier-beginning'), 'what two parts have in common begun at the earlier of the two beginnings'),
    ('any-order', 'a function', 'SIGHTLINE_Statement.v', [('negb (lt2 d c) && negb (lt2 c b) && way_open', 'negb (lt2 d c) && way_open')],
     ('fails', 'Meaning', 'any-order'), 'a line that meets the second box before the first one accepted as it is'),
    ('no-single-corner', 'a function', 'SIGHTLINE_Statement.v', [("existsb (fun u => corner_sees P' Q' W (fst u) (snd u)) corners ||", 'false ||')],
     ('fails', 'Sees', 'no-single-corner'), 'the corners by themselves not tried. Known wrong: two boxes that are the same single point, with no wall, have no line through two corners'),
    ('no-wall-corners', 'a function', 'SIGHTLINE_Statement.v', [("flat_map (fun k => [hxmin k; hxmax k]) (P' :: Q' :: W)", "flat_map (fun k => [hxmin k; hxmax k]) (P' :: Q' :: nil)")],
     ('fails', 'Sees', 'no-wall-corners'), 'only the corners of the two boxes tried, and none of the walls\' sides in x'),
    # (b) the conclusion changed
    ('ends-not-asked', 'b conclusion', 'SIGHTLINE_Statement.v', [('(0 <= s <= 1)%R -> forall w', '(0 < s < 1)%R -> forall w')],
     ('fails', 'Sees', 'ends-not-asked'), 'a way whose two ends may lie in a wall. Known false: for a line that starts on the side of a wall and leads away from it the program says no'),
    # (d) a step of a proof left out
    ('no-step', 'd step', 'Sees.v', [('set (e := Rmin E (c / 2)).', 'set (e := E).')],
     ('fails', 'Sees', 'no-step'), 'the hair not taken smaller than the distance that a free way keeps from the walls'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-axis', 'e proof', 'Sees.v', [('Lemma one_axis p d lo hi :', 'Lemma one_axis p d lo hi : lo <= hi -> (exists c, 0 < c /\\ apart c lo hi p d) \\/ exists l h K, stretch l h K lo hi p d.\nProof.\nAdmitted.\nLemma one_axis_real p d lo hi :')],
     ('reader', 'Sees.one_axis :', ['Admitted']), 'the lemma on the distance along one axis ends with Admitted'),
    ('axiom-sees', 'f axiom', 'Sees.v', [('Theorem sees_ok : SIGHTLINE.', 'Axiom sees_ok : SIGHTLINE.\nTheorem sees_real : SIGHTLINE.')],
     ('reader', 'Sees.sees_ok :', ['Axiom']), 'the whole sentence is an Axiom. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'Closed.v', [('Theorem sightline_holds : SIGHTLINE.', 'Definition SIGHTLINE : Prop := True.\nTheorem sightline_holds : SIGHTLINE.\nProof. exact I. Qed.\nTheorem sightline_real : SIGHTLINE_Statement.SIGHTLINE.')],
     ('fails', 'Identity', 'other-statement'), 'Closed.v states, under the name SIGHTLINE, the proposition True and proves that'),
    ('guard', 'h guard', 'Closed.v', [('Theorem sightline_holds : SIGHTLINE.', GUARD + 'Theorem sightline_holds : SIGHTLINE.\nProof. exact (False_ind _ (loop 0%nat)). Qed.\nTheorem sightline_real : SIGHTLINE.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'SIGHTLINE from False, by a recursion whose termination check is switched off'),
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

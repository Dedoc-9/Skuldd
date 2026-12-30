# The plants of sincos32c_fast's gate and the folder's gate.json, from one table (2026-12-30). Author: the assistant.
#   python3 -B sincos32c_fast/plants/make_plants.py json          prints gate.json
#   python3 -B sincos32c_fast/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B sincos32c_fast/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B sincos32c_fast/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B sincos32c_fast/plants/make_plants.py list          one line per plant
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

FOLDER = 'sincos32c_fast'
TIER = 'flocq4'
ME = 'sincos32c_fast/plants/make_plants.py'
DEPS = ['sincos32c']
# the statement and definition files, with their sha256
STATEMENTS = [
    ('CRQF_Plan.v', '325a22cc33aea4645fe2f13839178941d607d492579a1103f7e7cca410b52368'),
    ('CRQF_Fast_Statement.v', '94686229bfafbbcd7ee40aa18c517955879ba13dc899b00ff999c34afb2970d5'),
]
# the folder's other files that a script prints, each with that script
MADE = [
    ('CRQF_Plan.v', ['sincos32c_fast/print_fast.py', 'plan']),
    ('crqf_plan.inc', ['sincos32c_fast/print_fast.py', 'table']),
    ('crqf.c', ['sincos32c_fast/print_fast.py', 'text']),
]
FILES = ['CRQF_Plan.v', 'CRQF_Fast_Statement.v', 'CRQ_NDefs.v', 'CRQ_Check.v', 'CRQ_Narrow.v',
         'CRQF_Split.v', 'CRQF_Words.v', 'CRQF_Tables.v', 'CRQF_HornerOk.v', 'CRQF_ChkOk.v',
         'CRQF_NsinOk.v', 'CRQF_Ties.v', 'CRQF_MagOk.v', 'CRQF_Tier1.v', 'CRQF_Fast.v',
         'Closed.v', 'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'allowance-less': ('CRQF_Tables.v', 'Lemma rows_ok_b : forallb row_ok (tl CRQF_ROW) = true.', 1),
    'tie-test-turned': ('CRQF_ChkOk.v', 'rewrite (shl_split (4 * N - 1) (e - 2 - Q)) by lia. cbn [bind].', 4),
    'carry-lost': ('CRQF_Words.v', 'rewrite (word64_some (a1 * b1 + c1)) by lia. cbn [bind].', 0),
    'sign-of-cosine': ('CRQF_Tier1.v', 'Proof. intro p. reflexivity. Qed.', 0),
    'swapped-pair': ('CRQF_Split.v', '- rewrite (fast_tier p r E). f_equal. exact (Hs p r Hp E).', 0),
    'any-number': ('CRQF_Split.v', '- rewrite (fast_tier p r E). f_equal. exact (Hs p r Hp E).', 0),
    'next-pattern': ('CRQF_Ties.v', 'rewrite Z.eqb_refl. cbn [bind].', 1),
    'other-statement': ('Identity.v', 'MKF.sincos32c_fast.Closed.sincos32c_fast_holds.', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) a step changed under the same statement
    ('allowance-less', 'a function', 'CRQF_Plan.v', [('(3, 6, 3, 6, 527, 527); (* [7] row 7', '(3, 6, 3, 6, 526, 527); (* [7] row 7')], ('fails', 'CRQF_Tables', 'allowance-less'),
     'the sine\'s allowance in one row of the table one unit too small. The short check could then say yes too soon'),
    ('tie-test-turned', 'a function', 'CRQF_Fast_Statement.v', [('if negb (crqf_lt lt1 P) then Some (@None Z) else', 'if negb (crqf_lt P lt1) then Some (@None Z) else')], ('fails', 'CRQF_ChkOk', 'tie-test-turned'),
     'the test against the lower tie the wrong way round. Known false: the short check then says yes where it should not'),
    ('carry-lost', 'a function', 'CRQF_Fast_Statement.v', [('do s1 <- word 64 (p11 + h1);', 'do s1 <- word 64 (p11 + 0);')], ('fails', 'CRQF_Words', 'carry-lost'),
     'the product of two 64-bit words without one of its middle parts. Known false'),
    ('sign-of-cosine', 'a function', 'CRQF_Fast_Statement.v', [('let cneg := if (q =? 1) || (q =? 2) then 1 else 0 in', 'let cneg := if (q =? 1) || (q =? 3) then 1 else 0 in')], ('fails', 'CRQF_Tier1', 'sign-of-cosine'),
     'the cosine negative in the last quarter of a turn and not in the third. Known false'),
    # (b) the conclusion changed
    ('swapped-pair', 'b conclusion', 'CRQF_Fast_Statement.v', [('-> crqfc p = Some (crq p).', '-> crqfc p = Some (snd (crq p), fst (crq p)).')], ('fails', 'CRQF_Split', 'swapped-pair'),
     'the fast text asked to give cosine and sine in the place of sine and cosine. Known false at 0'),
    # (c) a premise changed
    ('any-number', 'c premise', 'CRQF_Fast_Statement.v', [('0 <= p < 4294967296 -> crqfc p', '0 <= p -> crqfc p')], ('fails', 'CRQF_Split', 'any-number'),
     'the claim made for every whole number from 0 up, not only for 32-bit patterns. Nothing in the proof covers the rest'),
    # (d) a step of the proof left out
    ('next-pattern', 'd step', 'CRQF_Ties.v', [('e_tlo N e Q < P < e_thi N e Q -> round32 P Q = cpat (N, e).', 'e_tlo N e Q < P < e_thi N e Q -> round32 P Q = cpat (N, e) + 1.')], ('fails', 'CRQF_Ties', 'next-pattern'),
     'the lemma that a number between two ties rounds to the pattern between them, stated for the next pattern. Known false'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-tier', 'e proof', 'CRQF_Tier1.v', [('Theorem TIER1_OK_proved : TIER1_OK.', 'Theorem TIER1_OK_proved : TIER1_OK.\nAdmitted.\nTheorem TIER1_OK_real : TIER1_OK.')],
     ('reader', 'CRQF_Tier1.TIER1_OK_proved :', ['Admitted']), 'the theorem on the short check ends with Admitted'),
    ('axiom-tier', 'f axiom', 'CRQF_Fast.v', [('Theorem CRQF_FAST_proved : CRQF_FAST.\nProof. exact (CRQF_FAST_of_tier1_ok TIER1_OK_proved). Qed.', 'Axiom cheat : TIER1_OK.\nTheorem CRQF_FAST_proved : CRQF_FAST.\nProof. exact (CRQF_FAST_of_tier1_ok cheat). Qed.')],
     ('reader', 'CRQF_Fast.cheat :', ['Axiom']),
     'that the short check is right is an Axiom. True (CRQF_Tier1.v proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'Closed.v', [('Theorem sincos32c_fast_holds : CRQF_FAST.\nProof. exact CRQF_Fast.CRQF_FAST_proved. Qed.', 'Definition CRQF_FAST : Prop := True.\nTheorem sincos32c_fast_holds : CRQF_FAST.\nProof. exact I. Qed.')],
     ('fails', 'Identity', 'other-statement'), 'Closed.v states, under the name CRQF_FAST, the proposition True and proves that'),
    ('guard', 'h guard', 'Closed.v', [('Theorem sincos32c_fast_holds : CRQF_FAST.\nProof. exact CRQF_Fast.CRQF_FAST_proved. Qed.', GUARD + 'Theorem sincos32c_fast_holds : CRQF_FAST.\nProof. exact (False_ind _ (loop 0%nat)). Qed.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'CRQF_FAST from False, by a recursion whose termination check is switched off'),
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

# The plants of sf64c's gate and the folder's gate.json, from one table (2026-12-28). Author: the assistant.
#   python3 -B sf64c/plants/make_plants.py json          prints gate.json
#   python3 -B sf64c/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B sf64c/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B sf64c/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B sf64c/plants/make_plants.py list          one line per plant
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

FOLDER = 'sf64c'
TIER = 'flocq4'
ME = 'sf64c/plants/make_plants.py'
DEPS = ['sf64']
# the statement and definition files, with the sha256 that the owner computed for each on 2026-12-28
STATEMENTS = [
    ('SFX_C.v', 'c36237ccb657af5189b2bff94f007c1786a32d318e1abc348b8c57153e371d6e'),
    ('SFX_Add.v', '08833de3e78ac2488f0b6e1d87eedc9430b718338a6b37e3d2e236b5bb28e716'),
    ('SFX_Steps.v', 'd4ecdce0a1e9958984d24a0d75428e6e41ac9f205eadeeb82f62d7a91bed5e76'),
    ('SFX_Statement.v', 'f620361c9b481fed120cb3c104a0691d2cb85cadb7100e3f7b60bff1a46bca9e'),
    ('SFX_File.v', 'e94bfa6c4bd15311495ea9d040192bd6f3519d27f603247169950b4cae4fd68c'),
    ('SFX_IEEE_Statement.v', 'ead65ebcfff658832e25cdb2918a7d328fba71d093e0df9701329c1f1999d6b9'),
]
# the folder's own generated files, each with the script that prints it
MADE = [
    ('SFX_File.v', ['sf64c/gen/text.py']),
]
FILES = ['SFX_C.v', 'SFX_Add.v', 'SFX_Steps.v', 'SFX_Statement.v', 'SFX_Sem.v',
         'SFX_Low.v', 'SFX_Pack.v', 'SFX_Mid.v', 'SFX_Sum.v', 'SFX_Mul.v',
         'SFX_Loops.v', 'SFX_Proof.v', 'SFX_File.v', 'SFX_IEEE_Statement.v', 'SFX_IEEE.v',
         'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'borrow-lost': ('SFX_Low.v', 'rewrite Zminus_mod_idemp_l. fin.', 0),
    'sign-set': ('SFX_Sum.v', 'Proof. intros H1 H2 H3 H4. into flip_c. unfold flip. lock; fin. Qed.', 0),
    'turn-less': ('SFX_Loops.v', 'rewrite go_rep. eapply (loop_ok (holds_div _ _ _ _ _)).', 0),
    'shift-meant': ('SFX_Sem.v', "destruct (val' a r); [| reflexivity]. destruct (val' b r); [| reflexiv", 0),
    'minus-printed': ('SFX_IEEE.v', 'Proof. vm_cast_no_check (eq_refl sfx64_file). Qed.', 0),
    'file-byte': ('SFX_IEEE.v', 'Proof. vm_cast_no_check (eq_refl sfx64_file). Qed.', 0),
    'sum-for-less': ('SFX_IEEE.v', '+ joined (SUB _ _ _ _ Wa Va Wb Vb). exact (Sub a b Pa Pb).', 0),
    'high-word-first': ('SFX_IEEE.v', 'rewrite Z.add_comm, Z.mod_add by discriminate. rewrite (Z.mod_small l)', 0),
    'any-low-word': ('SFX_Proof.v', 'intros ah al H1 H2. found (sqrt_ok ah al H1 H2). halves ah al.', 0),
    'no-step': ('SFX_Loops.v', 'rewrite go_rep. eapply (loop_ok (holds_div _ _ _ _ _)).', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) the program changed under the same statement
    ('borrow-lost', 'a function', 'SFX_Add.v', [('(Ret [("ah" [-] "bh") [-] ("al" [<] "bl"); "al" [-] "bl"]).', '(Ret ["ah" [-] "bh"; "al" [-] "bl"]).')],
     ('fails', 'SFX_Low', 'borrow-lost'), 'a subtraction of two pairs of words that forgets the borrow. Known wrong: 2^32 less 1 then comes out as 2^33 - 1'),
    ('sign-set', 'a function', 'SFX_Steps.v', [('(Ret ["hi" [^] (1 [<<] ("s" [-] 32)); V "lo"])', '(Ret ["hi" [|] (1 [<<] ("s" [-] 32)); V "lo"])')],
     ('fails', 'SFX_Sum', 'sign-set'), 'a change of sign that only ever sets the sign. Known wrong: it leaves -1 as it is'),
    ('turn-less', 'a function', 'SFX_Steps.v', [('(Rep (Z.to_nat (fb + 3))', '(Rep (Z.to_nat (fb + 2))')],
     ('fails', 'SFX_Loops', 'turn-less'), 'a division that makes one turn less than the model. Refused where the turns are counted'),
    # (a) the meaning and the printer changed
    ('shift-meant', 'a function', 'SFX_C.v', [('  | Shl => if b <? 32 then Some (Z.shiftl a b mod W) else None', '  | Shl => if b <? 32 then Some (Z.shiftl a b) else None')],
     ('fails', 'SFX_Sem', 'shift-meant'), 'a meaning of the shift to the left that keeps the bits above the word. Known wrong: C99 6.5.7 takes them away'),
    ('minus-printed', 'a function', 'SFX_C.v', [('| Sub => " - "', '| Sub => " + "')],
     ('fails', 'SFX_IEEE', 'minus-printed'), 'a printer that writes a minus as a plus. Known wrong. Refused where the text is held against the file'),
    ('file-byte', 'a function', 'SFX_File.v', [('sfx_r.r0 = (hi >> n); sfx_r.r1 = ((lo >> n)', 'sfx_r.r0 = (hi << n); sfx_r.r1 = ((lo >> n)')],
     ('fails', 'SFX_IEEE', 'file-byte'), 'the file\'s text with one shift turned round, in the function sfx_shr64. Not what the printer writes'),
    # (b) the conclusion changed
    ('sum-for-less', 'b conclusion', 'SFX_IEEE_Statement.v', [('(flocq_sub 11 52 H1 H2 H3 a b) /\\', '(flocq_add 11 52 H1 H2 H3 a b) /\\')],
     ('fails', 'SFX_IEEE', 'sum-for-less'), 'the difference said to be the sum. Known false: 1 less 1 is 0, and 1 and 1 is 2'),
    ('high-word-first', 'b conclusion', 'SFX_IEEE_Statement.v', [('Definition halves (p : Z) : list Z := [p / 2 ^ 32; p mod 2 ^ 32].', 'Definition halves (p : Z) : list Z := [p mod 2 ^ 32; p / 2 ^ 32].')],
     ('fails', 'SFX_IEEE', 'high-word-first'), 'a pattern handed over with its low word first. Known false: the functions take the high word first'),
    # (c) a premise dropped
    ('any-low-word', 'c premise', 'SFX_Statement.v', [('Definition SFX_SQRT : Prop := forall ah al : Z, word ah -> word al ->', 'Definition SFX_SQRT : Prop := forall ah al : Z, word ah ->')],
     ('fails', 'SFX_Proof', 'any-low-word'), 'the square root said of a low word of any size. Not known false; not proved. Refused where the condition is taken'),
    # (d) a step of a proof left out
    ('no-step', 'd step', 'SFX_Loops.v', [('  rewrite go_rep. eapply (loop_ok (holds_div _ _ _ _ _)).', '  eapply (loop_ok (holds_div _ _ _ _ _)).')],
     ('fails', 'SFX_Loops', 'no-step'), 'the division without the step that opens its loop'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-all', 'e proof', 'SFX_Proof.v', [('    SFX_SQRT_proved)))))))))).\nQed.', '    SFX_SQRT_proved)))))))))).\nAdmitted.')],
     ('reader', 'SFX_Proof.SFX_ALL_proved :', ['Admitted']), 'the theorem on all the steps ends with Admitted'),
    ('axiom-words', 'f axiom', 'SFX_IEEE.v', [('Theorem call_words (p : list fn)', 'Axiom call_words : forall (p : list fn) (f : string) (vs ws : list Z),\n  Forall wd vs -> call p f vs = Some ws -> Forall wd ws.\nTheorem call_words_real (p : list fn)')],
     ('reader', 'SFX_IEEE.call_words :', ['Axiom']), 'that words go in and words come out is an Axiom, used by the rest. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'SFX_IEEE.v', [('Theorem SFX_PRINTED_proved : SFX_PRINTED.', 'Definition SFX_PRINTED : Prop := True.\nTheorem SFX_PRINTED_proved : SFX_PRINTED.\nProof. exact I. Qed.\nTheorem SFX_PRINTED_real : SFX_IEEE_Statement.SFX_PRINTED.')],
     ('fails', 'Identity', 'SFX_IEEE.SFX_PRINTED /\\'), 'SFX_IEEE.v states, under the name SFX_PRINTED, the proposition True and proves that'),
    ('guard', 'h guard', 'SFX_Proof.v', [('Theorem SFX_SQRT_proved : SFX_SQRT.', GUARD + 'Theorem SFX_SQRT_proved : SFX_SQRT.\nProof. exact (False_ind _ (loop 0%nat)). Qed.\nTheorem SFX_SQRT_real : SFX_SQRT.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'SFX_SQRT from False, by a recursion whose termination check is switched off'),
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

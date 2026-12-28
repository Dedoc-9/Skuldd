# The plants of mulhi128's gate and the folder's gate.json, from one table (2026-12-28). Author: the assistant.
#   python3 -B mulhi128/plants/make_plants.py json          prints gate.json
#   python3 -B mulhi128/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B mulhi128/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B mulhi128/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B mulhi128/plants/make_plants.py list          one line per plant
# The form is raise32/plants/make_plants.py's; the folder's tier is noaxiom, so its gate is gate5.py. A plant is one source of the folder with ONE change, put in place of that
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

FOLDER = 'mulhi128'
TIER = 'noaxiom'
ME = 'mulhi128/plants/make_plants.py'
DEPS = []
# the statement and definition files. The owner computed the sha256 of each on 2026-12-28, but for PC_W32_Contract.v: that is
# the word language's contract, held at the bytes whose sha256 the heads of the four printed files name
STATEMENTS = [
    ('PC_W32_Contract.v', 'c1ec02e3ac56427f772606a91f3424c4bc41f4840cce05b49eb62d5744bb6830'),
    ('PC_Mulhi_Statement.v', '228775ba5727abc39e1814ee5305b773b0d39002e64351e9ba9c987d1cc3c5f0'),
    ('PC_Print.v', '665d158a368bed03030ff624cf2ff996c2dedaaf40b1401208622b9d59eab3b4'),
    ('PC_Print_Law2.v', 'c2ca64cdc5201f10aad0b2675ca8f29163cfdc9190fb56f150a90d07e3f32e08'),
    ('PC_Read.v', 'c98b37fa056a96626734523eefa1dde1fbda79139e37fe2cf6be7e4c3df6e00d'),
    ('PC_Read_C.v', 'ed77f804bc5178fdfaac686a43232383bb252b51321a7d1303bb4af081c3013e'),
    ('PC_Read_RP.v', 'c253a22c3a7efc3fd10200c23b588a0565d6b0c1446f5aac6e867f0a71189a06'),
    ('PC_Read_L.v', '97467b553f2c6cd6eaf6ef60c6473cdc71e67af763e5a729a049512bc3d02255'),
    ('PC_Program.v', 'f853b87a250f25474a0504b190f54582c4bc06790f1883197c7a87f2b3e401ce'),
    ('PC_File_w32.v', '71b72cf3ae3bbc5bbe511b2444dadf1c8e9aef11698943b9b158d2e8e57f43fe'),
    ('PC_File_c.v', '48a17f2daa0fe671d8bcddac3d25df617c277d5708176168add276b7883909f7'),
    ('PC_File_rs.v', '7613ba764f8e741d4911c19d70a661f10c090bc2d189e03d8a17bb2b93390251'),
    ('PC_File_py.v', '43e7ecd399135f34d657e13561d5445b23644772d6490da18799320ad5087e9a'),
    ('PC_File_orl.v', '700b5457007206e501a149beb73f6f630f16bb1e4e5ba31aaf61579788aa3ff7'),
    ('MULHI128_Statement.v', 'e3f79ad0a6369b00e9714afe6848afda266db63c16b89963d0a18dec5675155d'),
]
# the folder's own generated files, each with the script that prints it
MADE = [
    ('PC_Program.v', ['mulhi128/gen/texts.py', 'program']),
    ('PC_File_w32.v', ['mulhi128/gen/texts.py', 'w32']),
    ('PC_File_c.v', ['mulhi128/gen/texts.py', 'c']),
    ('PC_File_rs.v', ['mulhi128/gen/texts.py', 'rs']),
    ('PC_File_py.v', ['mulhi128/gen/texts.py', 'py']),
    ('PC_File_orl.v', ['mulhi128/gen/texts.py', 'orl']),
]
FILES = ['PC_W32_Contract.v', 'PC_W32_Unfold.v', 'PC_W32_Words.v', 'PC_Mulhi_Statement.v', 'PC_Print.v',
         'PC_Print_Law2.v', 'PC_Read.v', 'PC_Read_C.v', 'PC_Read_RP.v', 'PC_Read_L.v',
         'PC_Program.v', 'PC_File_w32.v', 'PC_File_c.v', 'PC_File_rs.v', 'PC_File_py.v',
         'PC_File_orl.v', 'MULHI128_Statement.v', 'PC_Check.v', 'PC_Sym.v', 'PC_Mulhi_Steps.v',
         'PC_Mulhi_Kernel.v', 'PC_Mulhi_Cut.v', 'PC_Back.v', 'PC_Back_C.v', 'PC_Back_RP.v',
         'PC_Back_L.v', 'MULHI128_Proof.v', 'Identity.v',]

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'sum-place': ('MULHI128_Proof.v', 'Lemma program_formulas : seval (repeat MASK 16) mulhi128_program = Som', 1),
    'half-kept': ('MULHI128_Proof.v', 'Lemma program_checked : check mulhi128_program (repeat MASK 16) = true', 1),
    'shift-less': ('MULHI128_Proof.v', 'Lemma program_formulas : seval (repeat MASK 16) mulhi128_program = Som', 1),
    'head-digit': ('MULHI128_Proof.v', 'Proof. vm_cast_no_check (eq_refl file_c). Qed.', 0),
    'file-byte': ('MULHI128_Proof.v', 'Proof. vm_cast_no_check (eq_refl file_rs). Qed.', 0),
    'minus-printed': ('PC_Back_C.v', 'destruct o; cbn [c_rhs_tree c_txt cterm_rect c_rhs c_sign]; unfold bin', 0),
    'shift-meant': ('PC_Back_C.v', '- destruct (get vs a <? get vs b); reflexivity.', 0),
    'product-meant': ('PC_Back_L.v', 't sv]. rewrite !look_nm by assumption. cbn [l_bin]. apply chk_ok. lia.', 0),
    'half-too-low': ('PC_Mulhi_Steps.v', 'rewrite Vl, Ea, Eb in E. exact E.', 0),
    'any-words': ('MULHI128_Proof.v', 'intros ins H. exact (r_tree_ok mulhi128_program ins program_scoped H (', 0),
    'no-step': ('PC_Mulhi_Cut.v', 'apply map_ext. intro e. apply scut_den.', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) the program changed under the same statement
    ('sum-place', 'a function', 'PC_Program.v', [('   Add 352%nat 389%nat;\n', '   Add 350%nat 389%nat;\n')], ('fails', 'MULHI128_Proof', 'sum-place'),
     'arithmetic: the last sum of the program takes a number of the column before. Known wrong: seen on test rows. Refused where its formulas are held against the steps\''),
    ('half-kept', 'a function', 'PC_Program.v', [('   Trunc16 387%nat;\n', '   Zext16 387%nat;\n')], ('fails', 'MULHI128_Proof', 'half-kept'),
     'width: the seventh result is not cut to its low 16 bits. Known wrong: seen on test rows. Refused by the check of the program, which finds no reason why it is below 2^16'),
    ('shift-less', 'a function', 'PC_Program.v', [('   Shr 384%nat (mk_amt 16%nat eq_refl);\n', '   Shr 384%nat (mk_amt 15%nat eq_refl);\n')], ('fails', 'MULHI128_Proof', 'shift-less'),
     'shift: one carry is taken by 15 places in place of 16. Known wrong: that carry then is twice the right one, or one more'),
    # (a) the names in the heads, a printed file, a printer, a meaning
    ('head-digit', 'a function', 'PC_Program.v', [('to_lb "848b3a4d', 'to_lb "848b3a4c')], ('fails', 'MULHI128_Proof', 'head-digit'),
     'provenance: one digit of the program\'s sha256 changed. The heads that the printers write are then not those of the files'),
    ('file-byte', 'a function', 'PC_File_rs.v', [('= v16.wrapping_mul(v24);', '= v16.wrapping_mul(v25);')], ('fails', 'MULHI128_Proof', 'file-byte'),
     'serialization: one digit of the printed Rust text changed'),
    ('minus-printed', 'a function', 'PC_Print.v', [('  | Add a b => bin a (to_lb " + "%bytes) b', '  | Add a b => bin a (to_lb " - "%bytes) b')],
     ('fails', 'PC_Back_C', 'minus-printed'), 'printer: the C printer writes a sum as a difference. Known wrong. Refused where its text is held against the tree of C statements'),
    ('shift-meant', 'a function', 'PC_Read_C.v', [('      if (0 <=? k) && (k <? 32) then Some (VU (x / 2 ^ k)) else None', '      if (0 <=? k) && (k <? 32) then Some (VU (x / 2 ^ (k + 1))) else None')],
     ('fails', 'PC_Back_C', 'shift-meant'), 'a meaning of C\'s shift to the right that shifts one place too far. Known wrong: C99 6.5.7'),
    ('product-meant', 'a function', 'PC_Read_L.v', [('SLetV i (LBin LTimes (LV a) (LV b))]', 'SLetV i (LBin LPlus (LV a) (LV b))]')], ('fails', 'PC_Back_L', 'product-meant'),
     'widening: the tree of the law adds the two halves where the program takes their wide product. Known wrong'),
    # (b) the conclusion changed
    ('half-too-low', 'b conclusion', 'PC_Mulhi_Statement.v', [('(val a * val b / 2 ^ 128)', '(val a * val b / 2 ^ 112)')], ('fails', 'PC_Mulhi_Steps', 'half-too-low'),
     'the steps said to give the product from its bit 112 on. Known false: of 2^112 times 1 they give 0 and not 1'),
    # (c) a premise dropped
    ('any-words', 'c premise', 'MULHI128_Statement.v', [('  forall ins, words16 ins -> r_run (r_tree mulhi128_program) ins = Some (result ins).', '  forall ins, r_run (r_tree mulhi128_program) ins = Some (result ins).')],
     ('fails', 'MULHI128_Proof', 'any-words'), 'the printed Rust text said to do what the program does on any list of numbers. Known false: on an empty list its meaning gives nothing'),
    # (d) a step of a proof left out
    ('no-step', 'd step', 'PC_Mulhi_Cut.v', [('    apply map_ext. intro e. apply scut_den.\n', '    intro e. apply scut_den.\n')], ('fails', 'PC_Mulhi_Cut', 'no-step'),
     'the theorem on a program\'s formulas without the step that goes from the lists to their members'),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-value', 'e proof', 'MULHI128_Proof.v', [('Theorem MULHI128_VALUE_proved : MULHI128_VALUE.\nProof. exact mulhi_value. Qed.', 'Theorem MULHI128_VALUE_proved : MULHI128_VALUE.\nAdmitted.')],
     ('reader', 'MULHI128_Proof.MULHI128_VALUE_proved :', ['Admitted']), 'the theorem on the value of the steps ends with Admitted'),
    ('axiom-total', 'f axiom', 'MULHI128_Proof.v', [('Theorem program_total : implements mulhi128_program (fun _ => True) (fun ins => mulhi_spec (map cut ins)).', 'Axiom program_total : implements mulhi128_program (fun _ => True) (fun ins => mulhi_spec (map cut ins)).\nTheorem program_total_real : implements mulhi128_program (fun _ => True) (fun ins => mulhi_spec (map cut ins)).')],
     ('reader', 'MULHI128_Proof.program_total :', ['Axiom']), 'what the program gives on any words is an Axiom, used by the rest. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'MULHI128_Proof.v', [('Theorem MULHI128_proved : MULHI128.', 'Definition MULHI128 : Prop := True.\nTheorem MULHI128_proved : MULHI128.\nProof. exact I. Qed.\nTheorem MULHI128_real : MULHI128_Statement.MULHI128.')],
     ('fails', 'Identity', '"MULHI128_Proof.MULHI128"'), 'MULHI128_Proof.v states, under the name MULHI128, the proposition True and proves that'),
    ('guard', 'h guard', 'PC_Mulhi_Steps.v', [('Theorem mulhi_value : Mulhi_Value_Statement.', GUARD + 'Theorem mulhi_value : Mulhi_Value_Statement.\nProof. exact (False_ind _ (loop 0%nat)). Qed.\nTheorem mulhi_value_real : Mulhi_Value_Statement.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'the value of the steps from False, by a recursion whose termination check is switched off'),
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

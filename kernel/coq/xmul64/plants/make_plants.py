# The plants of xmul64's gate and the folder's gate.json, from one table (2026-12-31). Author: the assistant.
#   python3 -B xmul64/plants/make_plants.py json          prints gate.json
#   python3 -B xmul64/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B xmul64/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B xmul64/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B xmul64/plants/make_plants.py list          one line per plant
# The form is walk64/plants/make_plants.py's; the folder's tier is noaxiom, so its gate is gate5.py. A plant is one
# source of the folder with ONE change, put in place of that source; the gate must refuse it for the reason its entry
# states:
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

FOLDER = 'xmul64'
TIER = 'noaxiom'
ME = 'xmul64/plants/make_plants.py'
DEPS = ['walk64']
# the statement file, with the sha256 that the owner computed on 2026-12-31 (UTC), before the proof (../FROZEN.txt)
STATEMENTS = [
    ('XMUL64_Statement.v', '364459a686054c8e3796865f320c7db18c7bf76bfb2d968428b635773dbd3ffe'),
]
FILES = ['XMUL64_Statement.v', 'XMUL64_Proof.v', 'Closed.v', 'Identity.v']

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'tie-goes-up': ('XMUL64_Proof.v', '+ apply Z.eqb_eq in B. destruct (Z.odd (n / d)) eqn:O; [right | left]; (split;', 0),
    'tie-either-side': ('XMUL64_Proof.v', 'destruct P as [(_ & _ & P) | (_ & P & _)]; [exact P |]. destruct C as [C | [_ C]]', 0),
    'reference-not-reduced': ('XMUL64_Proof.v', 'rewrite <- (half_even_scale g u v P Q). f_equal; lia.', 0),
    'python-sign': ('XMUL64_Proof.v', 'replace (rhe_shift (Z.abs a * Z.abs b) 32) with (half_even (Z.abs a * Z.abs b) (2 ^ 32)); [reflexivity |].', 0),
    'rust-tie-to-odd': ('XMUL64_Proof.v', 'destruct (Z.odd (a * b / 2 ^ 32)); reflexivity.', 0),
    'c-carry-lost': ('XMUL64_Proof.v', 'destruct ((q + 1) mod W =? 0); [apply Z.mod_small; unfold W in *; lia | reflexivity].', 0),
    'c-middle-bit-lost': ('XMUL64_Proof.v', 'rewrite A0, A1, B0, B1, P00, P01, P10, P11, W0, W1, W2, W3, U, M, L, T, S, HI. reflexivity.', 0),
    'c-refuses-lowest': ('XMUL64_Proof.v', '- destruct (Z.ltb_spec (2 ^ 63) m); [rewrite chk_none by lia; reflexivity |]. rewrite chk_some by lia.', 0),
    'carry-turned': ('XMUL64_Proof.v', 'step (m mod W). step (if m mod W <? (n / 2 ^ 32) mod W then MASK else 0). step (m / W).', 0),
    'wrong-half': ('XMUL64_Proof.v', 'step (p00 / 2 ^ 32). step (p01 mod 2 ^ 32). step (p10 mod 2 ^ 32). step u. step mid.', 0),
    'half-is-one': ('XMUL64_Proof.v', 'step (n mod 2 ^ 32 + Z.land ((n / 2 ^ 32) mod W) 1). step (2 ^ 31). step (if up then MASK else 0); [rewrite UP;', 0),
    'refused-not-cleared': ('XMUL64_Proof.v', 'step (Z.land ((Z.lxor (m mod W) (if neg then MASK else 0) - (if neg then MASK else 0)) mod W) (MASK - big)).', 0),
    'upper-border-accepted': ('XMUL64_Proof.v', 'specialize (K1 O). clear - K1. lia.', 0),
    'lower-border-refused': ('XMUL64_Proof.v', '- intro N. apply chk_none. apply K2. clear - N. lia.', 0),
    'never-half-a-step': ('XMUL64_Proof.v', 'exact A.', 0),
    'factor-below-zero': ('XMUL64_Proof.v', "- intros a a' b z z' B L H H'. apply chk_inv in H as [-> _]. apply chk_inv in H' as [-> _].", 0),
    'two-to-63-fits': ('XMUL64_Proof.v', '- intros a H. unfold is_i64 in H. rewrite <- (chk_some a H). f_equal. apply half_even_is; [lia |].', 0),
    'no-carry-lemma': ('XMUL64_Proof.v', 'destruct ((q + 1) mod W =? 0); [apply Z.mod_small; unfold W in *; lia | reflexivity].', 0),
    'other-statement': ('Identity.v', 'Definition identity_check : MKF.xmul64.XMUL64_Statement.XMUL64 := MKF.', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # (a) the rounding, one of the four texts or the program changed
    ('tie-goes-up', 'a function', 'XMUL64_Statement.v', [('if (d <? 2 * r) || ((2 * r =? d) && Z.odd q) then', 'if (d <? 2 * r) || (2 * r =? d) then')],
     ('fails', 'XMUL64_Proof', 'tie-goes-up'), 'a rounding in which every tie goes up. Known wrong: 1 / 2 would be 1'),
    ('reference-not-reduced', 'a function', 'XMUL64_Statement.v', [('fix_chk (half_even (a * b / g) (2 ^ 32 / g))', 'fix_chk (half_even (a * b / g) (2 ^ 32))')],
     ('fails', 'XMUL64_Proof', 'reference-not-reduced'), 'the reference divides the reduced product by 2^32 not reduced. Known wrong: one times one would be 2^-32'),
    ('python-sign', 'a function', 'XMUL64_Statement.v', [('then m else - m)', 'then - m else m)')],
     ('fails', 'XMUL64_Proof', 'python-sign'), 'the Python text with its sign the wrong way round. Known wrong: one times one would be - 1'),
    ('rust-tie-to-odd', 'a function', 'XMUL64_Statement.v', [('(Z.land q 1 =? 1)', '(Z.land q 1 =? 0)')],
     ('fails', 'XMUL64_Proof', 'rust-tie-to-odd'), 'the Rust text sends a tie to the odd number. Known wrong: a half times the smallest number above zero would be that number, not 0'),
    ('c-carry-lost', 'a function', 'XMUL64_Statement.v', [("let qh' := if up && (ql' =? 0) then wrap (qh + 1) else qh in", "let qh' := qh in")],
     ('fails', 'XMUL64_Proof', 'c-carry-lost'), 'the C text without the line that carries the rounding over the top of a word. Known wrong: (2^48 - 1)(2^48 + 1) would be accepted as 0'),
    ('c-middle-bit-lost', 'a function', 'XMUL64_Statement.v', [('Z.land p10 (2 ^ 32 - 1)', 'Z.land p10 (2 ^ 31 - 1)')],
     ('fails', 'XMUL64_Proof', 'c-middle-bit-lost'), "one bit lost in the C text's middle sum"),
    ('c-refuses-lowest', 'a function', 'XMUL64_Statement.v', [('if 2 ^ 63 <? m then None', 'if 2 ^ 63 - 1 <? m then None')],
     ('fails', 'XMUL64_Proof', 'c-refuses-lowest'), 'the C text refuses - 2^63. Known wrong: - 2^63 times one fits'),
    ('carry-turned', 'a function', 'XMUL64_Statement.v', [('; LtuMask 43 36', '; LtuMask 36 43')],
     ('fails', 'XMUL64_Proof', 'carry-turned'), 'the program looks for the carry of its rounding the wrong way round'),
    ('wrong-half', 'a function', 'XMUL64_Statement.v', [('; MulW32 12 14', '; MulW32 12 13')],
     ('fails', 'XMUL64_Proof', 'wrong-half'), 'the program takes a wrong half for its highest product'),
    ('half-is-one', 'a function', 'XMUL64_Statement.v', [('; Shl 38 k31', '; Shl 38 k32')],
     ('fails', 'XMUL64_Proof', 'half-is-one'), 'the program compares the rest with one in place of a half'),
    ('refused-not-cleared', 'a function', 'XMUL64_Statement.v', [('; Not 51', '; Not 50')],
     ('fails', 'XMUL64_Proof', 'refused-not-cleared'), 'the program does not set every refused answer to 0'),
    # (b) the conclusion changed
    ('tie-either-side', 'b conclusion', 'XMUL64_Statement.v', [('Z.even q = true).', 'true = true).')],
     ('fails', 'XMUL64_Proof', 'tie-either-side'), 'the nearest number, where a tie may stay on either side. Known false: 1 / 2 then has two nearest numbers, and the statement says one'),
    ('upper-border-accepted', 'b conclusion', 'XMUL64_Statement.v', [('2 ^ 95 - 2 ^ 31 <= a * b', '2 ^ 95 - 2 ^ 31 < a * b')],
     ('fails', 'XMUL64_Proof', 'upper-border-accepted'), 'the upper border itself said to be accepted. Known false at 2^31 times (2^64 - 1)'),
    ('lower-border-refused', 'b conclusion', 'XMUL64_Statement.v', [('a * b < - 2 ^ 95 - 2 ^ 31', 'a * b <= - 2 ^ 95 - 2 ^ 31')],
     ('fails', 'XMUL64_Proof', 'lower-border-refused'), 'the lower border itself said to be refused. Known false at - 2^31 times (2^64 + 1)'),
    ('never-half-a-step', 'b conclusion', 'XMUL64_Statement.v', [('<= 2 ^ 32) /\\', '< 2 ^ 32) /\\')],
     ('fails', 'XMUL64_Proof', 'never-half-a-step'), 'the answer never off by as much as half a step. Known false at every tie'),
    # (c) a premise weakened
    ('factor-below-zero', 'c premise', 'XMUL64_Statement.v', [("z z', 0 <= b -> a <= a'", "z z', a <= a'")],
     ('fails', 'XMUL64_Proof', 'factor-below-zero'), 'a larger number gives no smaller product, for a factor below zero too. Known false: one is below two, and times - 1 it is the other way round'),
    ('two-to-63-fits', 'c premise', 'XMUL64_Statement.v', [('Definition is_i64 (z : Z) : Prop := - 2 ^ 63 <= z < 2 ^ 63.', 'Definition is_i64 (z : Z) : Prop := - 2 ^ 63 <= z <= 2 ^ 63.')],
     ('fails', 'XMUL64_Proof', 'two-to-63-fits'), '2^63 counted among the numbers of 64 bits. Known false: times one it is refused'),
    # (d) a step of a proof left out
    ('no-carry-lemma', 'd step', 'XMUL64_Proof.v', [('specialize (C3 eq_refl). rewrite C3 in C2.', 'specialize (C3 eq_refl).')],
     ('fails', 'XMUL64_Proof', 'no-carry-lemma'), "the C text's proof without the step that says when the carry comes"),
    # (e) a proof left out, (f) an assumption put in, (g) another statement under the name, (h) a recursion unchecked
    ('admitted-refused', 'e proof', 'XMUL64_Proof.v', [('Theorem refused_ok : REFUSED.', 'Theorem refused_ok : REFUSED.\nProof.\nAdmitted.\nTheorem refused_real : REFUSED.')],
     ('reader', 'XMUL64_Proof.refused_ok :', ['Admitted']), 'the theorem on the borders ends with Admitted'),
    ('axiom-program', 'f axiom', 'XMUL64_Proof.v', [('Theorem program_ok : PROGRAM.', 'Axiom program_ok : PROGRAM.\nTheorem program_real : PROGRAM.')],
     ('reader', 'XMUL64_Proof.program_ok :', ['Axiom']), 'the theorem on the program is an Axiom. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'Closed.v', [('Theorem xmul64_holds : XMUL64.', 'Definition XMUL64 : Prop := True.\nTheorem xmul64_holds : XMUL64.\nProof. exact I. Qed.\nTheorem xmul64_real : XMUL64_Statement.XMUL64.')],
     ('fails', 'Identity', 'other-statement'), 'Closed.v states, under the name XMUL64, the proposition True and proves that'),
    ('guard', 'h guard', 'Closed.v', [('Theorem xmul64_holds : XMUL64.', GUARD + 'Theorem xmul64_holds : XMUL64.\nProof. exact (False_ind _ (loop 0%nat)). Qed.\nTheorem xmul64_real : XMUL64.')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'XMUL64 from False, by a recursion whose termination check is switched off'),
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

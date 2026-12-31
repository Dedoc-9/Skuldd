# The plants of basic32's gate and the folder's gate.json, from one table (2026-12-31). Author: the assistant.
#   python3 -B basic32/plants/make_plants.py json          prints gate.json
#   python3 -B basic32/plants/make_plants.py plant NAME    prints the plant NAME's file
#   python3 -B basic32/plants/make_plants.py write         writes gate.json and every plant file (binary, LF)
#   python3 -B basic32/plants/make_plants.py check         exit 0 only if gate.json and every plant file are these
#   python3 -B basic32/plants/make_plants.py list          one line per plant
# The form is xmul64/plants/make_plants.py's; the folder's tier is flocq4, so its gate is gate4.py. A plant is one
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

FOLDER = 'basic32'
TIER = 'flocq4'
ME = 'basic32/plants/make_plants.py'
DEPS = ['f32', 'p32', 'p32r', 'exp32', 'exp32r', 'ieee64', 'sin32', 'cos32', 'sincos32', 'sincos32i', 'floor32', 'ceil32', 'log32', 'hypot32c', 'sqrt32cr', 'rsqrt32cr', 'raise32', 'sf64', 'sf64f', 'every32']
# the statement file, with the sha256 that the owner computed on 2026-12-31 (UTC), before the proof (../FROZEN.txt)
STATEMENTS = [
    ('BASIC32_Statement.v', 'ec54226d0ea40002f77fdf93c93aefac2aeed160c42a288ef0796bd12496473c'),
]
FILES = ['BASIC32_Statement.v', 'Ops.v', 'Cores.v', 'Arith.v', 'Bits.v', 'Rest.v', 'BASIC32_Proof.v', 'Closed.v', 'Identity.v']

# The line a refusal is pinned to: (file, text that exactly one of its lines holds, how many lines further).
PINS = {
    'plus-a-nan-gives-infinity': ('Arith.v', 'intros a b Wa Wb. rewrite (add_is a b Wa Wb). split; [| split; [| split; [| split]]].', 1),
    'plus-two-infinities-the-other-way-round': ('Arith.v', 'intros a b Wa Wb. rewrite (add_is a b Wa Wb). split; [| split; [| split; [| split]]].', 3),
    'plus-infinity-and-a-number-gives-the-number': ('Arith.v', 'intros a b Wa Wb. rewrite (add_is a b Wa Wb). split; [| split; [| split; [| split]]].', 4),
    'plus-sign-of-a-zero-by-or': ('Arith.v', 'split; [exact C1 | split; [exact C2 |]]. intro Z0. rewrite C3, (sum_zero _ _ (num_format _) (num_format _) Z0).', 1),
    'minus-sign-of-the-infinity-taken-away': ('Arith.v', '- intros [_ Fa] Ib. destruct (inf_ex b Ib) as (s & _ & -> & ->). rewrite <- e32_inf.', 1),
    'minus-sign-of-a-zero-as-for-plus': ('Arith.v', 'apply (sum_zero _ _ (num_format _) (neg_format _ (num_format _))) in Z0. rewrite C3. unfold Rminus. rewrite Z0.', 1),
    'minus-two-infinities-the-other-way-round': ('Arith.v', 'intros a b Wa Wb. rewrite (sub_is a b Wa Wb). split; [| split; [| split; [| split]]].', 3),
    'times-infinity-times-one-is-a-nan': ('Arith.v', '+ rewrite (zero_num _ Fb H). reflexivity.', 0),
    'times-the-sign-turned': ('Arith.v', '+ rewrite Rlt_bool_true in C by exact H. destruct C as (C1 & C2 & C3). rewrite Fa, Fb in C2.', 1),
    'divide-infinity-by-infinity-is-infinity': ('Arith.v', '- intros Ia Ib. destruct (inf_ex a Ia) as (s & _ & -> & _). destruct (inf_ex b Ib) as (t & _ & -> & _). reflexivity.', 0),
    'divide-a-number-by-infinity-is-always-0': ('Arith.v', '- intros [_ Fa] Ib. destruct (inf_ex b Ib) as (s & _ & -> & ->). unfold neg32. rewrite <- e32_zero.', 0),
    'divide-a-zero-by-a-zero-is-infinity': ('Arith.v', '- intros [_ Fa] [_ Fb] Zb. unfold real32, neg32 in *. rewrite (zero_num _ Fb Zb). case Req_bool_spec; intro H.', 0),
    'divide-right-for-the-divisor-zero-too': ('Arith.v', '- intros [_ Fa] [_ Fb] Nb. unfold real32, neg32 in *.', 0),
    'root-minus-infinity-gives-infinity': ('Arith.v', 'split; [exact E | split; [exact B | split; [exact root_fin |]]].', 0),
    'root-right-below-zero-too': ('Arith.v', 'split; [exact E | split; [exact B | split; [exact root_fin |]]].', 0),
    'compare-never-3': ('Bits.v', 'all: split; [split; discriminate |].', 0),
    'compare-2-means-before': ('Bits.v', 'all: first [exact H | discriminate Q | discriminate (K0 Q) | discriminate (K1 Q) | discriminate (K2 Q)', 0),
    'compare-before-means-at-most': ('Bits.v', '- rewrite (cmp_fin a b Fa Fb), (cmp_fin b a Fb Fa), (Rcompare_Lt _ _ L), (Rcompare_Gt _ _ L). split; reflexivity.', 0),
    'compare-two-like-infinities-are-not-level': ('Bits.v', 'intros Wa Wb [(Fa & Fb & E) | (I & ->)].', 0),
    'sign-the-constant-one-lower': ('Bits.v', 'intros u W. split; [exact (neg_bits u W) |]. destruct (neg_is u W) as [Wn En]. split.', 0),
    'sign-the-constant-one-higher': ('Bits.v', 'intros u W. split; [exact (neg_bits u W) |]. destruct (neg_is u W) as [Wn En]. split.', 0),
    'sign-the-number-keeps-its-sign': ('Bits.v', 'split; [reflexivity |]. apply Bsign_Bopp. destruct (num32 u); try reflexivity; discriminate F.', 0),
    'size-the-constant-one-lower': ('Bits.v', 'intros u W. split; [exact (abs_bits u W) |]. destruct (abs_is u W) as [Wn En]. split.', 0),
    'size-the-constant-one-higher': ('Bits.v', 'intros u W. split; [exact (abs_bits u W) |]. destruct (abs_is u W) as [Wn En]. split.', 0),
    'size-the-number-as-it-is': ('Bits.v', 'split; [reflexivity |]. destruct (num32 u); try reflexivity; discriminate F.', 0),
    'to-64-bits-another-nan': ('Bits.v', '- intros u W N. rewrite (to64_is u W), (up_nan u N). reflexivity.', 0),
    'to-64-bits-infinity-one-lower': ('Bits.v', 'Theorem BA_TO64_proved : BA_TO64.', 2),
    'to-64-bits-minus-infinity-one-higher': ('Bits.v', 'Theorem BA_TO64_proved : BA_TO64.', 2),
    'to-32-bits-infinity-gives-a-nan': ('Bits.v', 'Theorem BA_TO32_proved : BA_TO32.', 2),
    'to-32-bits-the-sign-turned': ('Bits.v', '- intros p [W F]. rewrite (to32_is p W). exact (down_right (num64 p) F).', 0),
    'there-and-back-a-nan-too': ('Bits.v', "intros u W N. destruct (sorts u W) as [N' | [[-> | ->] | F]]; [contradiction | | |].", 0),
    'rest-the-border-at-2-103': ('Rest.v', '- exact (Cores.times_pair _ _ (fmt a) (fmt b) S).', 0),
    'rest-plus-without-a-finite-answer': ('Rest.v', 'Proof. exact (conj pair_plus (conj pair_minus (conj pair_times (conj pair_divide pair_root)))). Qed.', 0),
    'rest-times-without-a-border': ('Rest.v', 'Proof. exact (conj pair_plus (conj pair_minus (conj pair_times (conj pair_divide pair_root)))). Qed.', 0),
    'rest-divide-times-the-wrong-number': ('Rest.v', 'Proof. exact (conj pair_plus (conj pair_minus (conj pair_times (conj pair_divide pair_root)))). Qed.', 0),
    'steps-minus-runs-the-steps-of-plus': ('Ops.v', 'Proof. exact (SFS_Main.sub_at 32 8 23 lim32 P32 E32 X32 honest32 SFA_Main.fair_model32 a b). Qed.', 0),
    'steps-the-size-runs-the-steps-of-the-sign': ('Ops.v', 'Proof. exact (SFS_Main.abs_at 32 8 23 lim32 P32 E32 X32 a). Qed.', 0),
    'widths-64-bits-fit-in-32': ('Bits.v', '- intros u W. rewrite (to64_is u W). apply e64_word.', 0),
    'other-statement': ('Identity.v', 'Definition identity_check : MKF.basic32.BASIC32_Statement.BASIC32 := MKF.', 0),
}
GUARD = '#[bypass_check(guard)] Fixpoint loop (n : nat) {struct n} : False := loop n.\n'

# (name, class, source, changes, expectation, what)
PLANTS = [
    # the statement changed at one place: a step, a constant, a conclusion or a premise
    ('plus-a-nan-gives-infinity', 'b conclusion', 'BASIC32_Statement.v', [('W_add32 a b = QNAN32) /\\\n', 'W_add32 a b = PINF32) /\\\n')],
     ('fails', 'Arith', 'plus-a-nan-gives-infinity'), 'plus: a NaN gives infinity'),
    ('plus-two-infinities-the-other-way-round', 'b conclusion', 'BASIC32_Statement.v', [('W_add32 a b = if (a =? b)%Z then a else QNAN32', 'W_add32 a b = if (a =? b)%Z then QNAN32 else a')],
     ('fails', 'Arith', 'plus-two-infinities-the-other-way-round'), 'plus: two infinities the other way round'),
    ('plus-infinity-and-a-number-gives-the-number', 'b conclusion', 'BASIC32_Statement.v', [('fin32 b -> W_add32 a b = a)', 'fin32 b -> W_add32 a b = b)')],
     ('fails', 'Arith', 'plus-infinity-and-a-number-gives-the-number'), 'plus: infinity and a number gives the number'),
    ('plus-sign-of-a-zero-by-or', 'b conclusion', 'BASIC32_Statement.v', [('(neg32 a && neg32 b) (W_add32', '(neg32 a || neg32 b) (W_add32')],
     ('fails', 'Arith', 'plus-sign-of-a-zero-by-or'), 'plus: sign of a zero by or'),
    ('minus-sign-of-the-infinity-taken-away', 'b conclusion', 'BASIC32_Statement.v', [('inf_of (negb (neg32 b))', 'inf_of (neg32 b)')],
     ('fails', 'Arith', 'minus-sign-of-the-infinity-taken-away'), 'minus: sign of the infinity taken away'),
    ('minus-sign-of-a-zero-as-for-plus', 'b conclusion', 'BASIC32_Statement.v', [('(neg32 a && negb (neg32 b))', '(neg32 a && neg32 b)')],
     ('fails', 'Arith', 'minus-sign-of-a-zero-as-for-plus'), 'minus: sign of a zero as for plus'),
    ('minus-two-infinities-the-other-way-round', 'b conclusion', 'BASIC32_Statement.v', [('if (a =? b)%Z then QNAN32 else a', 'if (a =? b)%Z then a else QNAN32')],
     ('fails', 'Arith', 'minus-two-infinities-the-other-way-round'), 'minus: two infinities the other way round'),
    ('times-infinity-times-one-is-a-nan', 'b conclusion', 'BASIC32_Statement.v', [('W_mul32 a b = if Req_bool (real32 b) 0', 'W_mul32 a b = if Req_bool (real32 b) 1')],
     ('fails', 'Arith', 'times-infinity-times-one-is-a-nan'), 'times: infinity times one is a NaN'),
    ('times-the-sign-turned', 'b conclusion', 'BASIC32_Statement.v', [('(unlike a b) (W_mul32 a b)', '(negb (unlike a b)) (W_mul32 a b)')],
     ('fails', 'Arith', 'times-the-sign-turned'), 'times: the sign turned'),
    ('divide-infinity-by-infinity-is-infinity', 'b conclusion', 'BASIC32_Statement.v', [('infinite32 b -> W_div32 a b = QNAN32', 'infinite32 b -> W_div32 a b = PINF32')],
     ('fails', 'Arith', 'divide-infinity-by-infinity-is-infinity'), 'divide: infinity by infinity is infinity'),
    ('divide-a-number-by-infinity-is-always-0', 'b conclusion', 'BASIC32_Statement.v', [('zero_of (unlike a b)', 'zero_of false')],
     ('fails', 'Arith', 'divide-a-number-by-infinity-is-always-0'), 'divide: a number by infinity is always +0'),
    ('divide-a-zero-by-a-zero-is-infinity', 'b conclusion', 'BASIC32_Statement.v', [('W_div32 a b = if Req_bool (real32 a) 0 then QNAN32 else inf_of (unlike a b)', 'W_div32 a b = inf_of (unlike a b)')],
     ('fails', 'Arith', 'divide-a-zero-by-a-zero-is-infinity'), 'divide: a zero by a zero is infinity'),
    ('divide-right-for-the-divisor-zero-too', 'c premise', 'BASIC32_Statement.v', [('real32 b <> 0 -> right32', 'right32')],
     ('fails', 'Arith', 'divide-right-for-the-divisor-zero-too'), 'divide: right for the divisor zero too'),
    ('root-minus-infinity-gives-infinity', 'b conclusion', 'BASIC32_Statement.v', [('ends W_root32 PINF32 QNAN32', 'ends W_root32 PINF32 PINF32')],
     ('fails', 'Arith', 'root-minus-infinity-gives-infinity'), 'root: minus infinity gives infinity'),
    ('root-right-below-zero-too', 'c premise', 'BASIC32_Statement.v', [('fin32 u -> 0 <= real32 u -> right32', 'fin32 u -> right32')],
     ('fails', 'Arith', 'root-right-below-zero-too'), 'root: right below zero too'),
    ('compare-never-3', 'b conclusion', 'BASIC32_Statement.v', [('<= 3)%Z', '<= 2)%Z')],
     ('fails', 'Bits', 'compare-never-3'), 'compare: never 3'),
    ('compare-2-means-before', 'b conclusion', 'BASIC32_Statement.v', [('= 2%Z <-> before32 b a', '= 2%Z <-> before32 a b')],
     ('fails', 'Bits', 'compare-2-means-before'), 'compare: 2 means before'),
    ('compare-before-means-at-most', 'a function', 'BASIC32_Statement.v', [('real32 a < real32 b', 'real32 a <= real32 b')],
     ('fails', 'Bits', 'compare-before-means-at-most'), 'compare: before means at most'),
    ('compare-two-like-infinities-are-not-level', 'a function', 'BASIC32_Statement.v', [(' \\/ (infinite32 a /\\ b = a)', '')],
     ('fails', 'Bits', 'compare-two-like-infinities-are-not-level'), 'compare: two like infinities are not level'),
    ('sign-the-constant-one-lower', 'a function', 'BASIC32_Statement.v', [('Z.lxor u 2147483648', 'Z.lxor u 2147483647')],
     ('fails', 'Bits', 'sign-the-constant-one-lower'), 'sign: the constant one lower'),
    ('sign-the-constant-one-higher', 'a function', 'BASIC32_Statement.v', [('Z.lxor u 2147483648', 'Z.lxor u 2147483649')],
     ('fails', 'Bits', 'sign-the-constant-one-higher'), 'sign: the constant one higher'),
    ('sign-the-number-keeps-its-sign', 'b conclusion', 'BASIC32_Statement.v', [('= - real32 u', '= real32 u')],
     ('fails', 'Bits', 'sign-the-number-keeps-its-sign'), 'sign: the number keeps its sign'),
    ('size-the-constant-one-lower', 'a function', 'BASIC32_Statement.v', [('Z.land u 2147483647', 'Z.land u 2147483646')],
     ('fails', 'Bits', 'size-the-constant-one-lower'), 'size: the constant one lower'),
    ('size-the-constant-one-higher', 'a function', 'BASIC32_Statement.v', [('Z.land u 2147483647', 'Z.land u 2147483648')],
     ('fails', 'Bits', 'size-the-constant-one-higher'), 'size: the constant one higher'),
    ('size-the-number-as-it-is', 'b conclusion', 'BASIC32_Statement.v', [('= Rabs (real32 u)', '= real32 u')],
     ('fails', 'Bits', 'size-the-number-as-it-is'), 'size: the number as it is'),
    ('to-64-bits-another-nan', 'a constant', 'BASIC32_Statement.v', [('9221120237041090560', '9221120237041090561')],
     ('fails', 'Bits', 'to-64-bits-another-nan'), 'to 64 bits: another NaN'),
    ('to-64-bits-infinity-one-lower', 'a constant', 'BASIC32_Statement.v', [('9218868437227405312', '9218868437227405311')],
     ('fails', 'Bits', 'to-64-bits-infinity-one-lower'), 'to 64 bits: infinity one lower'),
    ('to-64-bits-minus-infinity-one-higher', 'a constant', 'BASIC32_Statement.v', [('18442240474082181120', '18442240474082181121')],
     ('fails', 'Bits', 'to-64-bits-minus-infinity-one-higher'), 'to 64 bits: minus infinity one higher'),
    ('to-32-bits-infinity-gives-a-nan', 'b conclusion', 'BASIC32_Statement.v', [('W_to32 PINF64 = PINF32', 'W_to32 PINF64 = QNAN32')],
     ('fails', 'Bits', 'to-32-bits-infinity-gives-a-nan'), 'to 32 bits: infinity gives a NaN'),
    ('to-32-bits-the-sign-turned', 'b conclusion', 'BASIC32_Statement.v', [('(neg64 p) (W_to32 p)', '(negb (neg64 p)) (W_to32 p)')],
     ('fails', 'Bits', 'to-32-bits-the-sign-turned'), 'to 32 bits: the sign turned'),
    ('there-and-back-a-nan-too', 'c premise', 'BASIC32_Statement.v', [('~ nan32 u -> ', '')],
     ('fails', 'Bits', 'there-and-back-a-nan-too'), 'there and back: a NaN too'),
    ('rest-the-border-at-2-103', 'c premise', 'BASIC32_Statement.v', [('(-102)', '(-103)')],
     ('fails', 'Rest', 'rest-the-border-at-2-103'), 'rest: the border at 2^-103'),
    ('rest-plus-without-a-finite-answer', 'c premise', 'BASIC32_Statement.v', [('fin32 b -> fin32 (W_add32 a b) ->', 'fin32 b ->')],
     ('fails', 'Rest', 'rest-plus-without-a-finite-answer'), 'rest: plus without a finite answer'),
    ('rest-times-without-a-border', 'c premise', 'BASIC32_Statement.v', [('low_free (real32 a * real32 b) ->', '')],
     ('fails', 'Rest', 'rest-times-without-a-border'), 'rest: times without a border'),
    ('rest-divide-times-the-wrong-number', 'b conclusion', 'BASIC32_Statement.v', [('(real32 (W_div32 a b) * real32 b)', '(real32 (W_div32 a b) * real32 a)')],
     ('fails', 'Rest', 'rest-divide-times-the-wrong-number'), 'rest: divide times the wrong number'),
    ('steps-minus-runs-the-steps-of-plus', 'a function', 'BASIC32_Statement.v', [('fst (sub_run honest32 32 8 23 a b)', 'add_pat honest32 32 8 23 a b')],
     ('fails', 'Ops', 'steps-minus-runs-the-steps-of-plus'), 'steps: minus runs the steps of plus'),
    ('steps-the-size-runs-the-steps-of-the-sign', 'a function', 'BASIC32_Statement.v', [('fst (abs_run 32 8 23 a)', 'fst (neg_run 32 8 23 a)')],
     ('fails', 'Ops', 'steps-the-size-runs-the-steps-of-the-sign'), 'steps: the size runs the steps of the sign'),
    ('widths-64-bits-fit-in-32', 'b conclusion', 'BASIC32_Statement.v', [('word32 u -> word64 (W_to64 u)', 'word32 u -> word32 (W_to64 u)')],
     ('fails', 'Bits', 'widths-64-bits-fit-in-32'), 'widths: 64 bits fit in 32'),
    # a proof left out, an assumption put in, another statement under the name, a recursion unchecked
    ('admitted-compare', 'e proof', 'Bits.v', [('Theorem BA_COMPARE_proved : BA_COMPARE.', 'Theorem BA_COMPARE_proved : BA_COMPARE.\nProof.\nAdmitted.\nTheorem BA_COMPARE_real : BA_COMPARE.')],
     ('reader', 'Bits.BA_COMPARE_proved :', ['Admitted']), 'the theorem on comparison ends with Admitted'),
    ('axiom-divide', 'f axiom', 'Arith.v', [('Theorem BA_DIVIDE_proved : BA_DIVIDE.', 'Axiom BA_DIVIDE_proved : BA_DIVIDE.\nTheorem BA_DIVIDE_real : BA_DIVIDE.')],
     ('reader', 'Arith.BA_DIVIDE_proved :', ['Axiom']), 'the theorem on divide is an Axiom. True (the real file proves it): refused as an assumption, not as a falsehood'),
    ('other-statement', 'g identity', 'Closed.v', [('Definition basic32 : BASIC32 := BASIC32_Proof.BASIC32_proved.', 'Definition BASIC32 : Prop := True.\nDefinition basic32 : BASIC32 := I.\nDefinition basic32_real : BASIC32_Statement.BASIC32 := BASIC32_Proof.BASIC32_proved.')],
     ('fails', 'Identity', 'other-statement'), 'Closed.v states, under the name BASIC32, the proposition True and proves that'),
    ('guard', 'h guard', 'Closed.v', [('Definition basic32 : BASIC32 := BASIC32_Proof.BASIC32_proved.', GUARD + 'Definition basic32 : BASIC32 := False_ind _ (loop 0%nat).')],
     ('reader', 'is assumed to be guarded', ['bypass_check']), 'BASIC32 from False, by a recursion whose termination check is switched off'),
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

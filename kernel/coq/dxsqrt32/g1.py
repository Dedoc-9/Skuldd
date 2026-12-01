# g1.py: the Direct3D sqrt32 kernels K1b and K2b written once and printed twice: as DXSQRT32_Kernel.v, their Coq
# model, and as dxsqrt32_core.h, their core header for DXC (HLSL) and for a C compiler.
#   python3 -B g1.py coq      prints DXSQRT32_Kernel.v
#   python3 -B g1.py header   prints dxsqrt32_core.h
#   python3 -B g1.py table    prints the rendering table: the part of this file that is trusted, one row a line
# Standard library only. Nothing is read and nothing is written but the standard output: ASCII, LF line ends.
# The gate compares each printed file with the file in the tree, byte for byte.
#
# HOW TO READ IT. Section 2 describes the kernels: functions over expression trees. The two printers (sections 3 and
# 4) read section 2 for what to print, section 1 for how to print it, and section 5 for the text they copy. Every
# rendering decision is a field of a row of section 1 (ROWS for the nodes, CONSTRUCTS for a let, a pair, a function,
# the step, the loop and the branch) or one of the printer rules that section 1's PRINTER_RULES names; `g1.py table`
# prints all three, field by field. A row is right when its Coq text and its header text mean the same on 32-bit
# words: that is read, not proved, and each row says why it holds and under what condition. The printers refuse a
# description that breaks a condition they can test (a number outside [0, 2^32), a loop bound, an ifw test that is
# not a call).
# WHAT THE BYTE COMPARISON SHOWS: the two files come from one description through this table. WHAT IT DOES NOT SHOW:
# that a row is right. A row that is wrong on one side only still gives two files that are "what g1.py prints". The
# checks that can catch it are the sampled model check (modelcheck.c and DXSQRT32_ModelCheck.v: the header compiled
# as C, compared by Coq with the model on fixed cases) and the runs of the compiled kernels on every input.
# Version 2 (2026-11-29): the same printed Coq file; the header's text changes in its comments and two preprocessor
# checks only (its function text is version 1's); the table, its print and the printers' refusals are what changed.
import re
import sys

# ---- 1. The rendering table ----------------------------------------------------------------------------------------
# An expression is a tuple whose first item is its node: ('v', name), ('k', number, 'd' or 'x'), ('call', function,
# operand ...), or (node, operand ...) for the other nodes below.
# SLOTS. A Coq form writes operand i as {i} (bracketed unless it is a name, a number or h), {it} (never bracketed),
# or {ie} (the left side of =?: bracketed unless it is a name, a number, h, or a node whose row is marked app, that
# is, whose Coq text is an application). A header form is one of
#   ('infix', symbol, class)   operand, symbol, operand; each operand bracketed by the rule of row 30;
#   ('cmp', symbol)            the same, of class C, written U32( ... ) unless it stands in a cond position;
#   ('form', text, class)      text with {i} operand i at top level, {ic} operand i in a cond position, {ib} operand i
#                              in a cond position and bracketed unless its class is atom.
# The cond positions are exactly the {ic} and {ib} slots and the result of a function whose header type is bool; a
# comparison anywhere else (an operand of ||, of &, ...) is written U32( ... ).
# CLASSES. The class is what row 30 reads when the result is itself an operand: 'atom' (never bracketed), 'A' (+ -),
# 'M' (*), 'S' (<< >>), 'B' (& |), 'C' (a comparison), 'L' (||), 'T' (?:). Names, numbers and calls are atoms.
ROWS = [
    # number, node, app, Coq form, header form, why the two agree on 32-bit words, and under what condition
    (1, 'k:d', False, '{n}', ('lit', '{n}u', 'atom'),
     'the same number, in decimal on both sides; the header marks it unsigned. Condition: the number is in'
     ' [0, 2^32) (the printer refuses any other: a negative one would read as a binary minus in Coq)'),
    (2, 'k:x', False, '{n}', ('lit', '0x{N}u', 'atom'),
     'the same number; the header writes it in upper-case hexadecimal (Python %X), with no leading zero.'
     ' Condition: as row 1'),
    (3, 'add', True, 'add {0} {1}', ('infix', '+', 'A'),
     'Coq: u32 (a + b). C (uint32_t) and HLSL (uint): unsigned addition modulo 2^32. Condition, C: int is no'
     ' wider than 32 bits, so that uint32_t operands are not promoted to a signed int'),
    (4, 'sub', True, 'sub {0} {1}', ('infix', '-', 'A'),
     'Coq: u32 (a - b), which is in [0, 2^32) for a below b too. C and HLSL: unsigned subtraction modulo 2^32.'
     ' Condition: as row 3'),
    (5, 'mul', True, 'mul {0} {1}', ('infix', '*', 'M'),
     'Coq: u32 (a * b). C and HLSL: the low 32 bits of the product. Condition: as row 3 (a wider int would make'
     ' a product of two large uint32_t a signed overflow in C)'),
    (6, 'shl', True, 'shl {0} {1}', ('infix', '<<', 'S'),
     'Coq: the amount taken modulo 32, the low 32 bits kept. HLSL: the amount masked to 5 bits. C: defined for'
     ' amounts below 32 only. Condition, C: every amount is below 32 where the kernels use it: eighteen are numbers'
     ' below 32, the twelve of row 28 are 2 i - 24 in [0, 22], and on core inputs the three that depend on the'
     ' input are norm3\'s z in [0, 23] and 2 - par and canon\'s 1 + hi in {1, 2} (DXSQRT32_Statement.v states the'
     ' last three for core inputs; the rest is read)'),
    (7, 'shr', True, 'shr {0} {1}', ('infix', '>>', 'S'),
     'as row 6, a logical shift right (the operands are unsigned). Condition: as row 6'),
    (8, 'band', True, 'band {0} {1}', ('infix', '&', 'B'), 'bitwise AND, on words'),
    (9, 'bor', True, 'bor {0} {1}', ('infix', '|', 'B'), 'bitwise OR, on words'),
    (10, 'ltu', True, 'ltu {0} {1}', ('cmp', '<', 'C'),
     'the word 1 when a < b, else 0: Coq if a <? b; header U32 of the comparison (HLSL (uint)(bool), C ?: 1u : 0u)'),
    (11, 'gtu', False, 'ltu {1} {0}', ('cmp', '>', 'C'),
     'a > b is b < a: the operands are exchanged on the Coq side only'),
    (12, 'geu', True, 'geu {0} {1}', ('cmp', '>=', 'C'), 'the word 1 when a >= b, else 0: Coq if b <=? a'),
    (13, 'eqw', True, 'eqw {0} {1}', ('cmp', '==', 'C'), 'the word 1 when a = b, else 0'),
    (14, 'neu', False, 'if {0} =? {1} then 0 else 1', ('cmp', '!=', 'C'),
     'the word 1 when a <> b, else 0: Coq has no operation for it and writes the if'),
    (15, 'sel', False, 'sel {0} {1} {2}', ('form', 'SEL({0c}, {1}, {2})', 'atom'),
     'a when c is not 0, else b: Coq tests the word c; the header passes the comparison itself (HLSL select, which'
     ' evaluates both arms, both total here; C ?:, which treats any word that is not 0 as true)'),
    (16, 'fbh', False, 'fbh {0}', ('form', 'firstbithigh({0})', 'atom'),
     'the index of the highest set bit; Coq gives 2^32 - 1 for 0, HLSL gives 0xFFFFFFFF, the C shim (GCC\'s or'
     ' Clang\'s __builtin_clz) is undefined there. Condition: the argument is not 0; the kernels call it on core'
     ' inputs only, where it is not (DXSQRT32_Statement.v states it of the word that stands for the argument)'),
    (17, 'call', False, '{f}{a}{h}', ('form', 's1_{f}({a})', 'atom'),
     'a call of a function of this description: Coq writes each argument in {i} form and adds h when the function'
     ' is one of HINTED (printer rule P2); the header writes each argument at top level, comma separated, and'
     ' prefixes s1_ (no argument is a comma expression)'),
    (18, 'hint', False, 'h', ('form', 'S1_HINT({0})', 'atom'),
     'the one floating-point site: Coq takes its result as the argument h and does not print the operand. The'
     ' operand is checked by the sampled model check (it records what S1_HINT was given and compares it with the'
     ' model\'s canon P) and by reading'),
    (19, 'pair', False, '({0t}, {1t})', ('form', 'MK2({0}, {1})', 'atom'),
     'a pair of words; in Coq the form carries its own brackets and is never bracketed again (printer rule P4)'),
    (20, 'eqb', False, '{0e} =? {1}', ('infix', '==', 'C'), 'equality as a truth value (in s1_policy)'),
    (21, 'orb', False, 'orb {0} {1}', ('infix', '||', 'L'),
     'or of two truth values; both sides are total, so that C evaluates the right one only sometimes changes nothing'),
    (22, 'ifb', False, 'if {0t} then {1t} else {2t}', ('form', '{0b} ? {1} : {2}', 'T'),
     'a choice on a truth value (in s1_policy)'),
    (23, 'ifw', False, 'if {0t} =? 0 then {2t} else {1t}', ('form', '{0b} ? {1} : {2}', 'T'),
     'a choice on a word 0 or 1 in Coq, on the bool s1_is_core returns in the header: the arms exchanged with the'
     ' test. Condition: the test is a call (its Coq text stands bare on the left of =?, as an application may);'
     ' the printer refuses any other test'),
]
# The constructs. Each is printed from its forms here; %(name)s is a piece the printer fills in.
CONSTRUCTS = [
    (24, 'let', {'coq': '  let %(x)s := %(e)s in', 'header': '%(x)s = %(e)s',
                 'header_line': '    uint %(decls)s;', 'header_inline': 'uint %(x)s = %(e)s; '},
     'one value bound once; on a function\'s own lines several lets share one "uint ...;" line as the'
     ' description\'s layout (cl) says, joined by ", "'),
    (25, 'pairlet', {'coq': "  let '(%(x)s, %(y)s) := %(e)s in", 'header': 'uint2 %(p)s = %(e)s',
                     'header_line': '    %(decl)s;', 'header_inline': '%(decl)s; ',
                     'first': '%(p)s.x', 'second': '%(p)s.y'},
     'a pair bound to two names: in the header the pair gets its own name and the first component is read as'
     ' first, the second as second (MK2 fills .x then .y); an exchange here is not seen by the byte comparison'),
    (26, 'function', {'coq': 'Definition %(f)s (%(params)s : Z) : %(t)s :=',
                      'header': 'FN %(ct)s s1_%(f)s(%(cparams)s) {', 'param': 'uint %(p)s', 'ret': 'return %(e)s;'},
     'a function of words. Coq: on one line when it has no let and that line fits 120 characters. Header: on one'
     ' line when the description gives no layout (cl is None); a function whose header type is bool returns its'
     ' result in a cond position (printer rule P3)'),
    (27, 'step', {'coq': ['Definition step (st : Z * Z) (pair : Z) : Z * Z :=', "  let '(Y, rem0) := st in",
                          '%(lets)s', '  (%(ny)s, %(nr)s).'],
                  'header': ['#define S1_STEP(pair) { rem = %(l0)s; uint t_ = %(l1)s; uint ge_ = %(l2)s; \\',
                             '                        rem = %(nr)s; Y = %(ny)s; }'],
                  'names': {'rem0': 'rem', 'rem1': 'rem', 't': 't_', 'ge': 'ge_', 'pair': '(pair)'}},
     'one restoring step on (Y, rem). The header updates rem and Y in place: rem0 and rem1 are both rem (rem0 is not'
     ' read after rem1 is written) and Y is written last (neither new word reads the other); the macro\'s parameter'
     ' is written (pair), bracketed as a macro parameter must be'),
    (28, 'fold', {'coq': ['Definition pairs_of (P : Z) : list Z :=', '  map (fun i => %(pair)s) [%(idx)s]',
                          '  ++ [%(zeros)s].', 'Definition %(f)s (P : Z) : Z :=',
                          "  let '(Y, _) := fold_left step (pairs_of P) (%(iy)s, %(ir)s) in", '  %(res)s.'],
                  'header': ['FN uint s1_%(f)s(uint P) {', '    uint Y = %(iy)s, rem = %(ir)s;',
                             '    UNROLL for (uint i = %(hi)du; i >= %(lo)du; i--) { S1_STEP(%(pair)s) }',
                             '    UNROLL for (uint k = 0u; k < %(nz)du; k++) { S1_STEP(0u) }',
                             '    return %(res)s;', '}']},
     'the steps: the pairs i = hi down to lo of P, then nz zero pairs; the Coq lists and the two loop bounds come'
     ' from the same three numbers. Condition: 12 <= lo <= hi <= 27, so that the loop with an unsigned i ends and'
     ' every amount 2 i - 24 is in [0, 31] (the printer refuses any other)'),
    (29, 'override', {'coq': ['Definition %(f)s (%(params)s h : Z) : Z :=', '%(lets)s',
                              '  if %(t)s =? 0 then %(a)s else %(b)s.'],
                      'header': ['FN uint s1_%(f)s(%(cparams)s) {', '%(decls)s', '    uint r = %(b)s;',
                                 '    BRANCH if (%(t)s == 0u) { r = %(a)s; }', '    return r;', '}']},
     'the decision\'s result unless its ok bit is 0, then K1b\'s'),
    (30, 'brackets', {'coq': 'an operand in a {i} slot is bracketed unless it is a name, a number or h; in a {it} slot'
                             ' (the components of a pair, the test and arms of an if) it is never bracketed; in the'
                             ' {ie} slot (the left side of =?) it is bracketed unless it is a name, a number, h or an'
                             ' app node; a pair is never bracketed again',
                      'header': 'under + and - a product stands bare and so does a sum on the left; under a'
                                ' comparison a sum or a product on the right stands bare; a comparison stands bare'
                                ' under ||; every other operand that is an operation is bracketed'},
     'Coq: application binds tighter than =? and than the arguments of if, so the bare cases parse as the tree.'
     ' C: precedence parses each bare case as the tree: * over + and -, + and - left to right, + - * over'
     ' comparisons, comparisons over ||'),
]
CMP_WRAP = 'U32(%s)'      # how a ('cmp', ...) form is written outside a cond position
# The printers' rules that are not a form of a row above; `g1.py table` prints them.
PRINTER_RULES = [
    ('P1', 'a name is printed as itself, but where row 25 (a pair\'s components) or row 27 (the step\'s names)'
           ' renames it'),
    ('P2', 'the functions that take the proposal h are section 2\'s HINTED; row 17 adds h to every call of them,'
           ' and their Coq definitions take h as their last parameter'),
    ('P3', 'the cond positions are the {ic} and {ib} slots and the result of a function whose header type is bool;'
           ' a comparison there is written bare, anywhere else as CMP_WRAP'),
    ('P4', 'Coq: a pair is never bracketed again, a name, a number and h never; the header: a name, a number, a'
           ' call and every form of class atom are never bracketed'),
    ('P5', 'the order of the printed parts is the order of emit_coq and emit_header: policy, norm3, the step, the'
           ' loop and k1b_core, canon, the decision, k2b_core, the two kernels; the comment lines of section 2 stand'
           ' before their function'),
    ('P6', 'refusals: a number outside [0, 2^32), a loop bound outside 12 <= lo <= hi <= 27, and an ifw test that'
           ' is not a call stop the printer (SystemExit) and nothing is printed'),
]
LEGEND = [
    'SLOTS of a Coq form: {i} operand i, bracketed unless a name, a number or h; {it} never bracketed; {ie} the left'
    ' side of =?, bracketed unless a name, a number, h or an app node (app: its Coq text is an application)',
    'SLOTS of a header form: {i} operand i at top level; {ic} in a cond position; {ib} in a cond position, bracketed'
    ' unless its class is atom',
    'HEADER FORM KINDS: infix (a symbol b, operands by row 30), cmp (the same, class C, CMP_WRAP outside a cond'
    ' position), form (a text with slots), lit (a number)',
    'CLASSES: atom never bracketed; A + -; M *; S << >>; B & |; C a comparison; L ||; T ?:',
]
ROW = dict((r[1], r) for r in ROWS)
CON = dict((c[1], c[2]) for c in CONSTRUCTS)


def v(n): return ('v', n)
def k(n, radix='d'): return ('k', n, radix)


# ---- 2. The description of the kernels ------------------------------------------------------------------------------
# A function: its parameters, Coq result type and header type, its lets (a word, or a pair bound to two names: in the
# header the pair's name, then .x and .y), its result; 'cl' tells which lets share a header line (None: the whole
# function on one header line); 'qc' and 'hc' are the comment lines before it in each file.
B = v('b'); P = v('P'); E = v('E'); Q = v('Q'); Y = v('Y')

IS_CORE = dict(name='is_core', params=['b'], rt='Z', ct='bool', lets=[], cl=None,
               result=('ltu', ('sub', B, k(1)), k(0x7F7FFFFF, 'x')))
POLICY = dict(name='policy', params=['b'], rt='Z', ct='uint', lets=[], cl=None,
              result=('ifb', ('orb', ('eqb', ('band', B, k(0x7FFFFFFF, 'x')), k(0)), ('eqb', B, k(0x7F800000, 'x'))),
                      B, k(0x7FC00000, 'x')))
NORM3 = dict(name='norm3', params=['b'], rt='Z * Z', ct='uint2',
             lets=[('ex', ('band', ('shr', B, k(23)), k(0xFF, 'x'))),
                   ('fr', ('band', B, k(0x7FFFFF, 'x'))),
                   ('nz', ('neu', v('ex'), k(0))),
                   ('m0', ('bor', v('fr'), ('shl', v('nz'), k(23)))),
                   ('z', ('sub', k(23), ('fbh', v('m0')))),
                   ('M', ('shl', v('m0'), v('z'))),
                   ('Eb', ('sub', ('sub', ('add', v('ex'), k(151)), v('nz')), v('z'))),
                   ('par', ('band', v('Eb'), k(1)))],
             cl=[['ex', 'fr'], ['nz'], ['m0'], ['z'], ['M'], ['Eb'], ['par']],
             result=('pair', ('shl', v('M'), ('sub', k(2), v('par'))),
                     ('add', ('sub', ('shr', v('Eb'), k(1)), k(13)), v('par'))),
             qc=['(* a core input as (P, E) *)'],
             hc=['// (P, E): P in [2^24, 2^26), the result is (E << 23) + Q* with Q* carrying the hidden bit. '
                 'Core inputs only.'])
STEP = dict(lets=[('rem1', ('bor', ('shl', v('rem0'), k(2)), v('pair'))),
                  ('t', ('bor', ('shl', Y, k(2)), k(1))),
                  ('ge', ('geu', v('rem1'), v('t')))],
            new_y=('bor', ('shl', Y, k(1)), v('ge')),
            new_rem=('sub', v('rem1'), ('band', v('t'), ('sub', k(0), v('ge')))),
            qc=['(* one restoring step on the state (Y, rem) *)'])
FOLD = dict(name='k1b_q', init_y=k(1), init_rem=('sub', ('shr', P, k(24)), k(1)),
            hi=23, lo=12, pair=('band', ('shr', P, ('sub', ('mul', k(2), v('i')), k(24))), k(3)), zeros=12,
            result=('shr', ('add', Y, k(1)), k(1)),
            qc=['(* K1b: the pairs i = %d .. %d of P, then %d zero pairs *)'])
K1B_CORE = dict(name='k1b_core', params=['b'], rt='Z', ct='uint',
                lets=[(('P', 'E'), 'pe', ('call', 'norm3', B))], cl=None,
                result=('add', ('shl', E, k(23)), ('call', 'k1b_q', P)))
CANON = dict(name='canon', params=['P'], rt='Z', ct='uint', lets=[('hi', ('shr', P, k(25)))], cl=None,
             result=('add', ('shr', P, ('add', k(1), v('hi'))), ('shl', ('add', k(172), v('hi')), k(23))),
             qc=['(* the pattern whose square root the proposal is *)'],
             hc=['// The binary32 pattern of P * 2^22, exact.'])
DECIDE = dict(name='k2b_decide', params=['P', 'h'], rt='Z * Z', ct='uint2',
              lets=[('Qh', ('sub', v('h'), k(0x4A800000, 'x'))),
                    ('Q', ('sel', ('ltu', v('Qh'), k(0x800000, 'x')), k(0x800000, 'x'),
                           ('sel', ('gtu', v('Qh'), k(0xFFFFFF, 'x')), k(0xFFFFFF, 'x'), v('Qh')))),
                    ('q0', ('band', Q, k(0xFFFF, 'x'))),
                    ('q1', ('shr', Q, k(16))),
                    ('p00', ('mul', v('q0'), v('q0'))),
                    ('p01', ('mul', v('q0'), v('q1'))),
                    ('p11', ('mul', v('q1'), v('q1'))),
                    ('slo', ('add', v('p00'), ('shl', v('p01'), k(17)))),
                    ('shi', ('add', ('add', v('p11'), ('shr', v('p01'), k(15))), ('ltu', v('slo'), v('p00')))),
                    ('xlo', ('shl', P, k(22))),
                    ('xhi', ('shr', P, k(10))),
                    ('rlo', ('sub', v('xlo'), v('slo'))),
                    ('rhi', ('sub', ('sub', v('xhi'), v('shi')), ('ltu', v('xlo'), v('slo')))),
                    ('ulo', ('add', v('rlo'), ('sub', ('mul', k(3), Q), k(3)))),
                    ('uhi', ('add', v('rhi'), ('ltu', v('ulo'), v('rlo')))),
                    ('ok', ('band', ('eqw', v('uhi'), k(0)), ('ltu', v('ulo'), ('mul', k(6), Q))))],
              cl=[['Qh'], ['Q'], ['q0', 'q1'], ['p00', 'p01', 'p11'], ['slo'], ['shi'], ['xlo', 'xhi'], ['rlo'],
                  ['rhi'], ['ulo'], ['uhi'], ['ok']],
              result=('pair', ('sub', ('add', Q, ('geu', v('ulo'), ('sub', ('mul', k(4), Q), k(2)))),
                               ('ltu', v('ulo'), ('sub', ('mul', k(2), Q), k(2)))), v('ok')),
              qc=['(* the integer test of a proposal h: (the result, 1 when h is accepted and 0 when not) *)'],
              hc=['// The decision alone: (Q*, ok) for a proposal h; ok = 0 means the proposal is more than one step '
                  'away.'])
K2B_CORE = dict(name='k2b_core', params=['b'],
                lets=[(('P', 'E'), 'pe', ('call', 'norm3', B)),
                      (('q', 'ok'), 'd', ('call', 'k2b_decide', P, ('hint', ('call', 'canon', P))))],
                test='ok', when_zero=('add', ('shl', E, k(23)), ('call', 'k1b_q', P)),
                otherwise=('add', ('shl', E, k(23)), v('q')),
                qc=['(* K2b on a core input: the proposal h is an argument *)'])
K1B = dict(name='sqrt32_k1b', params=['b'], rt='Z', ct='uint', lets=[], cl=None,
           result=('ifw', ('call', 'is_core', B), ('call', 'k1b_core', B), ('call', 'policy', B)),
           qc=['(* the two kernels *)'])
K2B = dict(name='sqrt32_k2b', params=['b'], rt='Z', ct='uint', lets=[], cl=None,
           result=('ifw', ('call', 'is_core', B), ('call', 'k2b_core', B), ('call', 'policy', B)))
HINTED = ('k2b_core', 'sqrt32_k2b')     # printer rule P2: the functions that take the proposal h


# ---- 3. The Coq printer: section 2 says what to print, section 1 how; section 5 is copied ---------------------------
SLOT = re.compile(r'\{(\d)([tecb]?)\}')


def refuse_number(e):
    if not (0 <= e[1] < 2 ** 32):
        raise SystemExit('g1: the number %d is outside [0, 2^32) (rows 1 and 2, printer rule P6)' % e[1])


def refuse_ifw(e):
    if e[0] == 'ifw' and e[1][0] != 'call':
        raise SystemExit('g1: an ifw whose test is not a call (row 23, printer rule P6)')


def refuse_fold(f):
    if not (12 <= f['lo'] <= f['hi'] <= 27):
        raise SystemExit('g1: loop bounds lo %d, hi %d outside 12 <= lo <= hi <= 27 (row 28, printer rule P6)'
                         % (f['lo'], f['hi']))


def coq(e, arg=False):
    """The Coq text of an expression; arg: it stands in a {i} slot, so anything but a name, a number or h is
    bracketed (row 30; a pair keeps its own brackets, printer rule P4)."""
    t = e[0]
    if t == 'v':
        return e[1]
    if t == 'k':
        refuse_number(e)
        return ROW['k:' + e[2]][3].replace('{n}', str(e[1]))
    if t == 'hint':
        return ROW['hint'][3]
    if t == 'call':
        s = ROW['call'][3].replace('{f}', e[1]).replace('{a}', ''.join(' ' + coq(a, True) for a in e[2:])) \
                          .replace('{h}', ' h' if e[1] in HINTED else '')
    else:
        refuse_ifw(e)
        s = SLOT.sub(lambda m: coq_slot(e[1 + int(m.group(1))], m.group(2)), ROW[t][3])
        if t == 'pair':
            return s
    return '(%s)' % s if arg else s


def coq_slot(op, mode):
    if mode == 't':
        return coq(op)
    if mode == 'e':
        return coq(op, not (op[0] in ('v', 'k', 'hint') or (op[0] in ROW and ROW[op[0]][2])))
    return coq(op, True)


def coq_lets(lets):
    out = []
    for let in lets:
        if isinstance(let[0], tuple):
            out.append(CON['pairlet']['coq'] % {'x': let[0][0], 'y': let[0][1], 'e': coq(let[2])})
        else:
            out.append(CON['let']['coq'] % {'x': let[0], 'e': coq(let[1])})
    return out


def coq_fun(f):
    params = f['params'] + (['h'] if f['name'] in HINTED else [])
    head = CON['function']['coq'] % {'f': f['name'], 'params': ' '.join(params), 't': f['rt']}
    if not f['lets'] and len(head) + 2 + len(coq(f['result'])) <= 120:
        return [head + ' ' + coq(f['result']) + '.']
    return [head] + coq_lets(f['lets']) + ['  ' + coq(f['result']) + '.']


def emit_coq():
    L = KERNEL_HEADER[1:].split('\n')[:-1] + COQ_OPS.split('\n')[:-1]
    L += ['', '(* which inputs the core takes; the output on every other input *)'] + coq_fun(IS_CORE) + coq_fun(POLICY)
    L += [''] + NORM3['qc'] + coq_fun(NORM3)
    s = STEP
    L += [''] + s['qc']
    for line in CON['step']['coq']:
        if line == '%(lets)s':
            L += coq_lets(s['lets'])
        else:
            L.append(line % {'ny': coq(s['new_y']), 'nr': coq(s['new_rem'])})
    f = FOLD
    refuse_fold(f)
    vals = {'pair': coq(f['pair']), 'idx': '; '.join(str(i) for i in range(f['hi'], f['lo'] - 1, -1)),
            'zeros': '; '.join(['0'] * f['zeros']), 'f': f['name'], 'iy': coq(f['init_y']),
            'ir': coq(f['init_rem']), 'res': coq(f['result'])}
    L += [''] + [f['qc'][0] % (f['hi'], f['lo'], f['zeros'])] + [line % vals for line in CON['fold']['coq']]
    L += coq_fun(K1B_CORE)
    L += [''] + CANON['qc'] + coq_fun(CANON)
    L += [''] + DECIDE['qc'] + coq_fun(DECIDE)
    o = K2B_CORE
    L += [''] + o['qc']
    for line in CON['override']['coq']:
        if line == '%(lets)s':
            L += coq_lets(o['lets'])
        else:
            L.append(line % {'f': o['name'], 'params': ' '.join(o['params']), 't': o['test'],
                             'a': coq(o['when_zero']), 'b': coq(o['otherwise'])})
    L += [''] + K1B['qc'] + coq_fun(K1B) + coq_fun(K2B)
    return '\n'.join(L) + '\n'


# ---- 4. The header printer: section 2 says what to print, section 1 how; section 5 is copied ------------------------
def hdr(e, cn, cond=False):
    """(text, class) of an expression in the header. cn: the header's name for a name of the description (printer rule
    P1). cond: the expression stands in a cond position, so a comparison is written bare (printer rule P3)."""
    t = e[0]
    if t == 'v':
        return cn.get(e[1], e[1]), 'atom'
    if t == 'k':
        refuse_number(e)
        lit = ROW['k:' + e[2]][4]
        return lit[1].replace('{n}', str(e[1])).replace('{N}', '%X' % e[1]), lit[2]
    if t == 'call':
        form = ROW['call'][4]
        return form[1].replace('{f}', e[1]).replace('{a}', ', '.join(hdr(a, cn)[0] for a in e[2:])), form[2]
    refuse_ifw(e)
    form = ROW[t][4]
    if form[0] == 'form':
        return SLOT.sub(lambda m: hdr_slot(e[1 + int(m.group(1))], m.group(2), cn), form[1]), form[2]
    cls = form[2]
    s = '%s %s %s' % (wrap(e[1], cn, cls, 'l'), form[1], wrap(e[2], cn, cls, 'r'))
    if form[0] == 'cmp' and not cond:
        return CMP_WRAP % s, 'atom'
    return s, cls


def hdr_slot(op, mode, cn):
    if mode == 'c':
        return hdr(op, cn, True)[0]
    if mode == 'b':
        s, cls = hdr(op, cn, True)
        return s if cls == 'atom' else '(%s)' % s
    return hdr(op, cn)[0]


def wrap(e, cn, parent, side):
    """An operand, bracketed by row 30."""
    s, cls = hdr(e, cn)
    bare = (cls == 'atom' or (parent == 'A' and (cls == 'M' or (cls == 'A' and side == 'l')))
            or (parent == 'C' and side == 'r' and cls in ('M', 'A')) or (parent == 'L' and cls == 'C'))
    return s if bare else '(%s)' % s


def hdr_decl(let, cn):
    if isinstance(let[0], tuple):
        return CON['pairlet']['header'] % {'p': let[1], 'e': hdr(let[2], cn)[0]}
    return CON['let']['header'] % {'x': let[0], 'e': hdr(let[1], cn)[0]}


def hdr_inline(let, cn):
    if isinstance(let[0], tuple):
        return CON['pairlet']['header_inline'] % {'decl': hdr_decl(let, cn)}
    return CON['let']['header_inline'] % {'x': let[0], 'e': hdr(let[1], cn)[0]}


def hdr_names(lets):
    cn = {}
    for let in lets:
        if isinstance(let[0], tuple):
            cn[let[0][0]] = CON['pairlet']['first'] % {'p': let[1]}
            cn[let[0][1]] = CON['pairlet']['second'] % {'p': let[1]}
    return cn


def hdr_params(params):
    return ', '.join(CON['function']['param'] % {'p': p} for p in params)


def hdr_fun(f):
    cn = hdr_names(f['lets'])
    head = CON['function']['header'] % {'ct': f['ct'], 'f': f['name'], 'cparams': hdr_params(f['params'])}
    ret = CON['function']['ret'] % {'e': hdr(f['result'], cn, f['ct'] == 'bool')[0]}
    if f['cl'] is None:
        return ['%s %s%s }' % (head, ''.join(hdr_inline(let, cn) for let in f['lets']), ret)]
    by = dict((let[0], let) for let in f['lets'])
    if [n for line in f['cl'] for n in line] != [let[0] for let in f['lets']]:
        raise SystemExit('g1: %s: the header lines do not hold the lets in order' % f['name'])
    if any(isinstance(let[0], tuple) for let in f['lets']):
        raise SystemExit('g1: %s: a pair let in a function with a layout (row 24)' % f['name'])
    return [head] + [CON['let']['header_line'] % {'decls': ', '.join(hdr_decl(by[n], cn) for n in line)}
                     for line in f['cl']] + ['    ' + ret, '}']


def header_policy():
    """The two functions of the policy, as header lines."""
    return hdr_fun(IS_CORE) + hdr_fun(POLICY)


def header_body():
    """The header lines from s1_norm3's comment to s1_sqrt32_k2b."""
    L = NORM3['hc'] + hdr_fun(NORM3)
    s = STEP
    if [n for n, _ in s['lets']] != ['rem1', 't', 'ge']:
        raise SystemExit('g1: the step is not the three lets rem1, t, ge')
    sn = CON['step']['names']
    vals = {'l0': hdr(s['lets'][0][1], sn)[0], 'l1': hdr(s['lets'][1][1], sn)[0], 'l2': hdr(s['lets'][2][1], sn)[0],
            'nr': hdr(s['new_rem'], sn)[0], 'ny': hdr(s['new_y'], sn)[0]}
    L += [''] + [line % vals for line in CON['step']['header']]
    f = FOLD
    refuse_fold(f)
    vals = {'f': f['name'], 'iy': hdr(f['init_y'], {})[0], 'ir': hdr(f['init_rem'], {})[0], 'hi': f['hi'],
            'lo': f['lo'], 'pair': hdr(f['pair'], {})[0], 'nz': f['zeros'], 'res': hdr(f['result'], {})[0]}
    L += [''] + [line % vals for line in CON['fold']['header']]
    L += hdr_fun(K1B_CORE)
    L += [''] + CANON['hc'] + hdr_fun(CANON)
    L += [''] + DECIDE['hc'] + hdr_fun(DECIDE)
    o = K2B_CORE
    cn = hdr_names(o['lets'])
    vals = {'f': o['name'], 'cparams': hdr_params(o['params']),
            'b': hdr(o['otherwise'], cn)[0], 't': cn[o['test']], 'a': hdr(o['when_zero'], cn)[0]}
    for line in CON['override']['header']:
        if line == '%(decls)s':
            for let in o['lets']:
                if isinstance(let[0], tuple):
                    L.append(CON['pairlet']['header_line'] % {'decl': hdr_decl(let, cn)})
                else:
                    L.append(CON['let']['header_line'] % {'decls': hdr_decl(let, cn)})
        else:
            L.append(line % vals)
    L += [''] + hdr_fun(K1B) + hdr_fun(K2B)
    return L


def emit_header():
    L = HEADER_TOP[1:].split('\n')[:-1] + [''] + HEADER_POLICY_COMMENT + header_policy() + [''] + header_body()
    return '\n'.join(L + ['#endif']) + '\n'


def emit_table():
    out = ['THE RENDERING TABLE OF g1.py, printed from its data (section 1), field by field', '', 'LEGEND']
    out += ['  ' + line for line in LEGEND]
    out += ['', 'OPERATION ROWS: number, node, app, Coq form; header form (kind, text, class); why, and the condition']
    for num, node, app, cf, hf, why in ROWS:
        out.append('%2d  %-6s app=%-5s coq: %s' % (num, node, app, cf))
        out.append('        header: kind %s, text %s, class %s' % (hf[0], hf[1], hf[2]))
        out.append('        why: %s' % why)
    out += ['', 'CMP_WRAP (a cmp form outside a cond position): %s' % CMP_WRAP]
    out += ['', 'CONSTRUCT ROWS: number, construct; every form, by its key; why, and the condition']
    for num, name, forms, why in CONSTRUCTS:
        out.append('%2d  %s' % (num, name))
        for key in sorted(forms):
            val = forms[key]
            if isinstance(val, dict):
                out.append('        %-14s %s' % (key, ', '.join('%s -> %s' % kv for kv in sorted(val.items()))))
            else:
                for line in (val if isinstance(val, list) else [val]):
                    out.append('        %-14s %s' % (key, line))
        out.append('        why: %s' % why)
    out += ['', 'PRINTER RULES']
    out += ['  %s  %s' % r for r in PRINTER_RULES]
    out += ['  HINTED (section 2, read by P2): %s' % ', '.join(HINTED)]
    out += ['', 'COPIED, NOT RENDERED: the Coq file\'s header comment and its fourteen definitions W ... fbh; the'
            ' header\'s opening comment, its guard, its two preprocessor checks, its macro block for HLSL and for C,'
            ' the policy\'s comment, and every comment line before a function.']
    return '\n'.join(out) + '\n'


# ---- 5. Copied text -------------------------------------------------------------------------------------------------
KERNEL_HEADER = '''
(* DXSQRT32_Kernel.v. The model of the Direct3D sqrt32 kernels K1b and K2b on 32-bit unsigned words, for the folder
   dxsqrt32. Definitions only: no proof script, nothing assumed. A draft (2026-11-28, the assistant; its header
   revised on 2026-11-29 after one in-family review and its follow-up looks): it is part of a statement only under
   the owner's sha256 of DXSQRT32_Statement.v, whose header names this file's sha256 (R1).

   WHAT IT IS. A model of the functions of the kernels' core header: the K1b and K2b text of the study's core3.h,
   with s1_is_core and s1_policy of its core.h; this file pins neither. is_core, policy, norm3, k1b_q, k1b_core,
   canon, k2b_decide, k2b_core, sqrt32_k1b and sqrt32_k2b follow s1_is_core, s1_policy, s1_norm3, s1_k1b_q,
   s1_k1b_core, s1_canon, s1_k2b_decide, s1_k2b_core, s1_sqrt32_k1b and s1_sqrt32_k2b; step follows the macro
   S1_STEP; pairs_of is the list of the operands of s1_k1b_q's two loops. A word is an integer in [0, 2^32). The
   operations, in the order of their definitions below, as they act on words:
     u32 z            z modulo 2^32;
     add, sub, mul    the sum, the difference and the product modulo 2^32;
     shl a s          a shifted left by s modulo 32, the low 32 bits kept;
     shr a s          a shifted right by s modulo 32;
     band, bor        bitwise AND and OR;
     ltu, geu, eqw    an unsigned comparison (below, not below, equal) as the word 1 or 0;
     sel c a b        a when c is not 0, b when c is 0;
     fbh v            the index of the highest set bit of v, and 2^32 - 1 when v is 0.
   They are defined on every integer. The results of u32, add, sub, mul and shl are reduced modulo 2^32; no
   argument is reduced before it is used, except a shift amount, which is taken modulo 32. Outside the words they
   are whatever their definitions give.
   How the source is written here. Its +, -, *, <<, >>, & and | are add, sub, mul, shl, shr, band and bor; its SEL
   (select under HLSL, ?: under C) is sel and its firstbithigh is fbh; its uint2, MK2, .x and .y are Coq pairs,
   built with ( , ) and taken apart with a pair let. A comparison that the source turns into the word 1 or 0,
   passes to SEL, or returns from s1_is_core is ltu, geu or eqw (a > b is ltu b a). Written with Coq's own if, =?
   and orb instead: the source's != ; the ==, || and ?: of s1_policy; the ?: of the two kernels and the branch of
   s1_k2b_core, which in this model test a word against 0 (in the source the kernels' ?: tests s1_is_core's truth
   value and has its arms in the other order). The two loops of s1_k1b_q are fold_left over pairs_of.
   What each function is for: is_core and policy (which inputs the core takes, and the output on every other
   input); norm3 (a core input as the pair P, E); step, pairs_of and k1b_q (K1b's restoring square root,
   twenty-four steps); k1b_core; canon (the pattern whose square root the proposal is; no function of this model
   calls it); k2b_decide (the integer test of a proposal h) and k2b_core; sqrt32_k1b and sqrt32_k2b, the two
   kernels.
   K2b's one 32-bit floating-point operation is not modelled. Its result is the argument h of k2b_decide,
   k2b_core and sqrt32_k2b, with no property at all: the source applies the device's square root to the pattern
   canon P and passes the result where this model takes h.

   WHERE ITS TEXT COMES FROM. The definitions are those of S2_Kernel.v (sha256
   86b4c9e62e83601590654f0469930d916f57662faf67c531d2a20e3f50ad7448), token for token outside comments; that file
   stays as it is. The owner's ruling S280-16 (a) asks that this file and the kernels' HLSL and C core header be
   two renderings of one description, compared byte for byte by a gate. Whether they are is that gate's row;
   this file does not say it.

   WHAT IT DOES NOT SHOW. That the core header's text has these meanings. For the study's core3.h, which was
   assembled by hand, that rests on reading the two texts side by side; for the header the ruling asks for, on
   the rendering table of its generator, which is read and not proved; in both cases also on comparisons of the
   compiled header with this model on chosen inputs, which are measurements. That a shader compiler, a C
   compiler, a driver or a device runs the header as written. The model gives a value where the source languages
   may leave one open (a shift amount is taken modulo 32; fbh 0 is 2^32 - 1). DXSQRT32_Statement.v states, for
   core inputs only, of the words that stand for the argument of fbh and for the three shift amounts that depend
   on the input: the first is not 0 and the others are below 32. That those words are that argument and those
   amounts is read by comparing this text with the statement's; that every other shift amount is below 32 is read
   in this text; neither is stated anywhere. Eighteen amounts are numbers written here, and the twelve of
   pairs_of are 2 i - 24 for i from 23 down to 12. *)
'''
COQ_OPS = '''From Coq Require Import ZArith List.
Import ListNotations.
Open Scope Z_scope.

Definition W : Z := 4294967296.
Definition u32 (z : Z) : Z := z mod W.
Definition add (a b : Z) : Z := u32 (a + b).
Definition sub (a b : Z) : Z := u32 (a - b).
Definition mul (a b : Z) : Z := u32 (a * b).
Definition shl (a s : Z) : Z := u32 (Z.shiftl a (s mod 32)).
Definition shr (a s : Z) : Z := Z.shiftr a (s mod 32).
Definition band (a b : Z) : Z := Z.land a b.
Definition bor (a b : Z) : Z := Z.lor a b.
Definition ltu (a b : Z) : Z := if a <? b then 1 else 0.
Definition geu (a b : Z) : Z := if b <=? a then 1 else 0.
Definition eqw (a b : Z) : Z := if a =? b then 1 else 0.
Definition sel (c a b : Z) : Z := if c =? 0 then b else a.
Definition fbh (v : Z) : Z := if v =? 0 then W - 1 else Z.log2 v.
'''
HEADER_TOP = '''
/* dxsqrt32_core.h: the core of the Direct3D sqrt32 kernels K1b and K2b, one text compiled as HLSL 2021 by DXC
   (-HV 2021) and as C, C99 or later, by GCC or Clang (the C branch uses __builtin_clz). Printed by g1.py
   (python3 -B g1.py header) from the description that also gives DXSQRT32_Kernel.v, the Coq model of these
   functions; the gate compares both files with what g1.py prints. Do not edit this file: edit the description and
   print both files again. Its function text is rendered from the description; its comments, its guard, its two
   preprocessor checks and its macro blocks are copied text.

   The including file defines S1_HINT(p) before it includes this file, also when it uses K1b only: the proposal for
   the square root of the binary32 value whose pattern is p. In HLSL it is asuint(sqrt(asfloat(p))), K2b's one
   floating-point operation (K1b has none); in C, any function of p. All arithmetic is on unsigned 32-bit integers,
   truth values aside: no signed arithmetic, no division, no remainder. s1_norm3, s1_k1b_q, s1_k1b_core, s1_canon,
   s1_k2b_decide and s1_k2b_core are for core inputs only, as s1_sqrt32_k1b and s1_sqrt32_k2b call them. There the
   argument of firstbithigh is not 0 and every shift amount is below 32: DXSQRT32_Statement.v states it of the model
   for that argument and for the three amounts that depend on the input; the other amounts are numbers below 32 or
   the loop's 2 i - 24, read in the text. This header defines uint, uint2, MK2 and, in C, firstbithigh itself, so it
   cannot share a translation unit with another header that defines them.

   What is stated, and of what. DXSQRT32_Statement.v is about the Coq model, not about this text. It states that the
   model's sqrt32_k1b and sqrt32_k2b, on the core (the positive finite patterns that are not zero, 0x00000001 to
   0x7F7FFFFF), return the pattern whose value equals Flocq's binary32 round-to-nearest-even of the exact square
   root of b's value, for every proposal h; that +0, -0 and +infinity are returned as they are; and that every NaN,
   -infinity and negative non-zero pattern gives 0x7FC00000, so a NaN's sign and payload are not kept. That this
   text has the model's meanings rests on g1.py's rendering table, which is read and not proved; on a comparison of
   this header compiled as C with the model on fixed cases (modelcheck.c, DXSQRT32_ModelCheck.v), which is a
   sample; and, for HLSL, on the blobs DXC compiles the demo's kernels to, compared with the blobs of the recorded
   runs on every input.

   How (argued here; the statements are DXSQRT32_Statement.v's). Every positive finite x is X * 4^k with
   X = P * 2^22 in [2^46, 2^48) and P below 2^26 a multiple of the 24-bit significand (s1_norm3). Then sqrt(X) lies
   in [2^23, 2^24 - 1/2), where the binary32 grid is the integers, so the rounded root is the integer Q* nearest to
   sqrt(X) (there is no tie: sqrt(X) is an integer or irrational), and the result is Q* * 2^k, a normal binary32.
     K1b: Y = floor(sqrt(4X)) by restoring steps, the first folded into the start and 24 run; Q* = (Y + 1) >> 1.
     K2b: the proposal's pattern less 0x4A800000, modulo 2^32, is clamped to Q in [2^23, 2^24 - 1] (a proposal from
          2^22 up to 2^23 goes to the bottom of that range; every other one outside [2^23, 2^24), a negative one or
          a NaN included, to the top), and R = X - Q^2 decides: Q* = Q when -Q < R <= Q, Q + 1 when
          Q < R <= 3Q + 2, Q - 1 when -3Q + 2 < R <= -Q, and otherwise K1b's steps run. With U = R + 3Q - 3 modulo
          2^64 the proposal is accepted exactly when 0 <= U < 6Q; then the result is Q - 1 when U < 2Q - 2, Q + 1
          when U >= 4Q - 2, and Q otherwise. */
#ifndef S1_HINT
#error "dxsqrt32_core.h: define S1_HINT(p) before including this file"
#endif
#ifndef DXSQRT32_CORE_H
#define DXSQRT32_CORE_H
#ifdef __HLSL_VERSION
#if __HLSL_VERSION < 2021
#error "dxsqrt32_core.h needs HLSL 2021 (DXC -HV 2021): select, and a scalar ?: that evaluates one arm"
#endif
#define FN
#define MK2(a, b) uint2(a, b)
#define UNROLL [unroll]
#define SEL(c, a, b) select((c), (a), (b))
#define BRANCH [branch]
#define U32(c) ((uint)(c))
#else
#include <stdint.h>
#include <stdbool.h>
typedef uint32_t uint;
typedef struct { uint x, y; } uint2;
static inline uint2 MK2(uint a, uint b) { uint2 r; r.x = a; r.y = b; return r; }
#define FN static inline
#define UNROLL
#define SEL(c, a, b) ((c) ? (a) : (b))
#define BRANCH
#define U32(c) ((uint)((c) ? 1u : 0u))
static inline uint firstbithigh(uint v) { return 31u - (uint)__builtin_clz(v); }   /* v != 0 only */
#endif
'''
HEADER_POLICY_COMMENT = [
    '// Which inputs the core takes (0x00000001 to 0x7F7FFFFF), and the output on every other input.']


def main(a):
    modes = {'coq': emit_coq, 'header': emit_header, 'table': emit_table}
    if len(a) != 1 or a[0] not in modes:
        sys.stderr.write('usage: g1.py coq | header | table\n')
        return 2
    sys.stdout.buffer.write(modes[a[0]]().encode('ascii'))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

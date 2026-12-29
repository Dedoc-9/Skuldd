# The Coq files of mulhi128 that hold a file's bytes, and the one that holds the program (2026-12-28). Author: the assistant.
#   python3 -B mulhi128/gen/texts.py w32|c|rs|py|orl     prints PC_File_w32.v, PC_File_c.v, PC_File_rs.v, PC_File_py.v, PC_File_orl.v
#   python3 -B mulhi128/gen/texts.py program             prints PC_Program.v
# Each PC_File_*.v is the file printed/pc_s1_1.*.txt, a list of bytes to Coq, as one string. A file of more than LONG
# characters stands there as several strings, cut at line ends and joined: on one string of 175,985 characters the Linux
# CI's Coq, built with OCaml 4.14.2, overflowed its stack on 2026-12-28. PC_Program.v is the program as
# a term, read from printed/pc_s1_1.w32.txt; the name and the sha256 of the four files that the printed heads name,
# computed here from those files; and the rows of printed/rows.txt, on which the printed law calls its procedure.
# gate.json names this script as the generator of these six files, so the gate runs it and compares byte for byte.
# Nothing here is trusted for the proof: that the term's text is the file pc_s1_1.w32.txt, and that the printers give the
# other four files, are parts of MULHI128_Statement.v, and Coq proves them.
import hashlib, os, sys, textwrap
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); DIR = os.path.dirname(HERE)
KIND = {'w32': 'the program\'s own text', 'c': 'the printed C text', 'rs': 'the printed Rust text',
        'py': 'the printed Python text', 'orl': 'the printed Orlog law'}
OP = {'const': 'Const', 'add': 'Add', 'sub': 'Sub', 'mul': 'Mul', 'mulw16': 'MulW16', 'shl': 'Shl', 'shr': 'Shr',
      'and': 'And', 'or': 'Or', 'xor': 'Xor', 'not': 'Not', 'ltumask': 'LtuMask', 'sel': 'Sel', 'trunc16': 'Trunc16',
      'zext16': 'Zext16'}

def raw(*p):
    with open(os.path.join(DIR, *p), 'rb') as fh: return fh.read()
def sha(*p): return hashlib.sha256(raw(*p)).hexdigest()
def printed(k): return raw('printed', 'pc_s1_1.%s.txt' % k).decode('ascii')

LONG, PIECE = 16000, 4000
def pieces(s):
    out = ['']
    for l in s.splitlines(True):
        if out[-1] and len(out[-1]) + len(l) > PIECE: out.append('')
        out[-1] += l
    return out

def file_v(k):
    if len(printed(k)) > LONG: return long_v(k, pieces(printed(k)))
    return ('(* PC_File_%s.v: %s, printed/pc_s1_1.%s.txt, sha256\n   %s,\n   as one string. gen/texts.py writes this file; '
            'the gate compares it with what that script prints. *)\nFrom MKF.mulhi128 Require Import PC_W32_Contract.\nOpen Scope Z_scope.\n\n'
            'Definition file_%s : list Byte.byte := to_lb "%s"%%bytes.\n'
            % (k, KIND[k], k, sha('printed', 'pc_s1_1.%s.txt' % k), k, printed(k).replace('"', '""')))

def long_v(k, ps):
    names = ['file_%s_%d' % (k, i + 1) for i in range(len(ps))]
    return ('(* PC_File_%s.v: %s, printed/pc_s1_1.%s.txt, sha256\n   %s,\n   as %d strings, cut at line ends and joined. gen/texts.py writes this file; '
            'the gate compares it with what\n   that script prints. *)\nFrom Coq Require Import List.\nFrom MKF.mulhi128 Require Import PC_W32_Contract.\nImport ListNotations.\nOpen Scope Z_scope.\n\n'
            % (k, KIND[k], k, sha('printed', 'pc_s1_1.%s.txt' % k), len(ps))
            + ''.join('Definition %s : list Byte.byte := to_lb "%s"%%bytes.\n' % (n, p.replace('"', '""')) for n, p in zip(names, ps))
            + '\nDefinition file_%s : list Byte.byte :=\n  (%s)%%list.\n' % (k, textwrap.fill(' ++ '.join(names), 112, subsequent_indent='   ')))

def term():
    lines = printed('w32').rstrip('\n').split('\n')
    if lines[0] != 'w32-program 1' or not lines[1].startswith('inputs ') or not lines[-1].startswith('outputs '):
        sys.exit('texts: pc_s1_1.w32.txt is not a program text')
    v = lambda x: x[1:] + '%nat'; body = []
    for s in lines[2:-1]:
        o, *a = s.split(' = ')[1].split()
        body.append(' '.join([OP[o]] + ([a[0]] if o == 'const' else [v(a[0]), '(mk_amt %s%%nat eq_refl)' % a[1]] if o in ('shl', 'shr')
                                        else [v(x) for x in a])))
    return 'mk_program %s%%nat\n  [%s]\n  [%s]' % (lines[1].split()[1], ';\n   '.join(body), '; '.join(v(x) for x in lines[-1].split()[1:]))

def program_v():
    h = lambda name, what, value: '(* %s *)\nDefinition %s : list Byte.byte := to_lb "%s"%%bytes.\n' % (what, name, value)
    rows = [l.split() for l in raw('printed', 'rows.txt').decode('ascii').splitlines()]
    return ('(* PC_Program.v: the program of the wide multiply, the names that the printed files\' heads carry, and the rows of the\n'
            '   printed law. gen/texts.py writes this file; the gate compares it with what that script prints. *)\n'
            'From Coq Require Import ZArith List.\nFrom MKF.mulhi128 Require Import PC_W32_Contract.\nImport ListNotations.\nOpen Scope Z_scope.\n\n'
            '(* sixteen inputs, %d instructions, eight outputs *)\nDefinition mulhi128_program : program := %s.\n\n' % (printed('w32').count('\n') - 3, term())
            + h('prog_name', 'the name of the printed functions', 'pc_s1_1')
            + h('sha_program', 'the sha256 of the program\'s text, printed/pc_s1_1.w32.txt', sha('printed', 'pc_s1_1.w32.txt'))
            + h('sha_contract', 'of PC_W32_Contract.v', sha('PC_W32_Contract.v'))
            + h('sha_printer', 'of PC_Print.v', sha('PC_Print.v'))
            + h('sha_law_printer', 'of PC_Print_Law2.v', sha('PC_Print_Law2.v'))
            + '\n(* the %d rows on which the printed law calls its procedure *)\nDefinition law_rows : list (list Z) :=\n  [%s].\n'
            % (len(rows), ';\n   '.join('[%s]' % '; '.join(r) for r in rows)))

if __name__ == '__main__':
    a = sys.argv[1:]
    if a == ['program']: out = program_v()
    elif len(a) == 1 and a[0] in KIND: out = file_v(a[0])
    else: print('usage: texts.py w32 | c | rs | py | orl | program'); sys.exit(2)
    sys.stdout.buffer.write(out.encode('ascii'))

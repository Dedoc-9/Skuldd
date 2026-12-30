# print_fast.py: prints, on the standard output, the three files of this folder that no hand should change. gate.json
# names it as their generator, so the gate runs it and compares byte for byte. Written by the assistant, 2026-12-30.
#   python3 -B sincos32c_fast/print_fast.py plan     CRQF_Plan.v, made by crqf_plan_v.py from the table crqf_plan.inc
#   python3 -B sincos32c_fast/print_fast.py table    crqf_plan.inc, only if its sha256 is the one below
#   python3 -B sincos32c_fast/print_fast.py text     crqf.c, only if its sha256 is the one below
# The last two are pins, not generations: crqf.c is written by hand, and the script that made the table reads files
# that are not in this tree. What the table's numbers have to be is proved in CRQF_Tables.v.
import hashlib
import os
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import crqf_plan_v  # noqa: E402

PIN = {'table': ('crqf_plan.inc', '9bd5d8b3dfbd3be65594e30854c9cad4734a1117a29cda6c7164a7ed5181d161'),
       'text': ('crqf.c', 'bea2db756544a728295c73d95fdcd8854521176749261ec16fa0c7cf8e043679')}


def raw(name):
    with open(os.path.join(HERE, name), 'rb') as f:
        return f.read()


def main(a):
    if len(a) != 1 or a[0] not in ('plan', 'table', 'text'):
        print('usage: print_fast.py plan | table | text')
        return 2
    if a[0] == 'plan':
        inc = raw('crqf_plan.inc')
        out = crqf_plan_v.render(crqf_plan_v.parse(inc.decode('ascii')), hashlib.sha256(raw('crqf_plan_v.py')).hexdigest(),
                                 hashlib.sha256(inc).hexdigest())
    else:
        name, want = PIN[a[0]]
        out = raw(name)
        if hashlib.sha256(out).hexdigest() != want:
            sys.stderr.write('print_fast: %s is not the pinned file\n' % name)
            return 1
    sys.stdout.buffer.write(out)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

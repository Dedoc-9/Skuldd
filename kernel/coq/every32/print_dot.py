# print_dot.py: prints dot32.h, the C text that DOT_Model.v follows, on the standard output, only if its sha256 is the
# one that DOT_Model.v names. gate.json names this script as the file's generator, so the gate runs it and compares byte
# for byte. It is a pin and not a generation: dot32.h is written by hand. Written by the assistant, 2026-12-30.
#   python3 -B every32/print_dot.py text
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
WANT = 'f85e65bda8673a60eac1cb331cf39fe634a8144bf479b78bd3ee76bab81ecc5c'


def main(a):
    if a != ['text']:
        print('usage: print_dot.py text')
        return 2
    with open(os.path.join(HERE, 'dot32.h'), 'rb') as f:
        b = f.read()
    with open(os.path.join(HERE, 'DOT_Model.v'), 'rb') as f:
        named = WANT.encode('ascii') in f.read()
    if hashlib.sha256(b).hexdigest() != WANT or not named:
        sys.stderr.write('print_dot: dot32.h is not the file that DOT_Model.v names\n')
        return 1
    sys.stdout.buffer.write(b)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))

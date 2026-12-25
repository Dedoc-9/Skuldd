r"""gate3.py: the S1 DXIL gate for v3 (written by the assistant, 2026-11-18). It runs gate2.py's rules with v3's
names, pins in pins3/, and the s1_ lint over dxsqrt32_core.h.
    python -B gate3.py pin <run> | check <run> | selftest <run> | diag <run> <src> <name> <opt>"""
# Named by sha256: the header (linted, not included), the rules it runs, the shaders its rows compile and the pins they
# are checked against. DXC is the program that the environment variable DXC names (gate2.py).
#   3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8  ../../kernel/coq/dxsqrt32/dxsqrt32_core.h
#   493f07b2ace48b93e72451c934f043720ac8e9a69d1ca143170d993fd00671c1  gate2.py
#   bf366dbae1eed44f005061894b116f6784c9638430f707194c5e20600ba380e7  k1b.hlsl
#   928afc170b2d489c6c30adefab62e32087f90c4a36c841aa333c866c8db2805c  k2b.hlsl
#   abf55230b4315367969a18d386bbb716f80d8f522a02c2f7515ea4b24b7fb4c2  p1b.hlsl
#   079fba77c2ad81e514af3a296621364701655661bb11a1b182684f4673ccfcd9  c0.hlsl
#   77db88cd8b1351d728e7bf1e9ea62cb0f99a5f38f6721102c8a8a280c083ba53  p2b.hlsl
#   de1ceb529d55334e9f254007be1211e1ba1e675cdf872f6d987eb5152b40744c  pins3/K1B-O0.txt
#   3037312032a7b35e9dd4827524f7fdad38587fdcfc76adf0640a848d4951b413  pins3/K2B-O0.txt
#   804fdd6ebda89482db3687e63d4fab01a961a5283b7ab7662268c184e9a9d2b9  pins3/P1B-O0.txt
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gate2 as g  # noqa: E402

g.PINS = os.path.join(g.HERE, 'pins3')
K2LIKE = {'bitcast i32>float': 1, 'call dx.op.unary.f32#24': 1, 'bitcast float>i32': 1}
g.FLOATS.update({'K1B': {}, 'K2B': dict(K2LIKE), 'P1B': dict(K2LIKE)})
g.ROWS = [('k1b', 'K1B', 'O0', 'ACCEPT'), ('k2b', 'K2B', 'O0', 'ACCEPT'), ('p1b', 'P1B', 'O0', 'ACCEPT'),
          ('c0', 'K2B', 'O0', 'REFUSE: operation list differs'), ('p2b', 'K2B', 'O0', 'REFUSE: operation list differs'),
          ('k2b', 'K2B', 'Od', 'REFUSE: DisableOptimizations bit')]
# the pins count operations, not their constants or order, so the kernels' blobs are compared too: those of
# BLOB-AND-STREAM-SHA256.txt, which the recorded exhaustive runs ran
g.BLOBS = {'k1b-O0': 'd0395a872413fc5c379cd4d7ca86fa79325c668c6f52b54cf04bbded3bf033da',
           'k2b-O0': '5d4bd61f2dce52e5ffd9fd6f78316780c3b3b1847a387e20568f4915f7eff5c3'}

if __name__ == '__main__':
    sys.exit(g.main(sys.argv))

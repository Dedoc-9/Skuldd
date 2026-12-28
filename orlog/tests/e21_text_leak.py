"""Does the C backend leak texts (red team E21)? A 16 MiB text is rebuilt N times, and the generated program's peak
memory is read for N = 5, 20 and 40. A measurement, not a test.

  PYTHONHASHSEED=0 python -B tests/e21_text_leak.py

The red team's program, whose own script (court/redteam-eng/memleak.py) made the figures in evidence/e21-memleak-*.txt.
It takes the built program from a cache that no run leaves behind since DH-3, and so ends in an IndexError; the program
is built here instead, as tests/e21_list_leak.py builds its own.
"""
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "src"))
sys.path.insert(0, os.path.join(ROOT, "tests"))
import selftest  # noqa: E402
from orlog.arbiter import generate  # noqa: E402
from orlog.front import compile_bytes  # noqa: E402
from orlog.lower import Lowered  # noqa: E402

for n in (5, 20, 40):
    lines = ["§1 Let t be \"x\".", "§2 For each i from 1 to 24, do the following.", "§2.1 Set t to t followed by t.",
             "§3 Let n be 0.", "§4 While n is less than %d, at most %d times, do the following." % (n, n + 1),
             "§4.1 Increase n by 1.", "§4.2 Set t to t followed by \"\".", "§5 Say n."]
    comp = compile_bytes(("\n".join(lines) + "\n").encode("utf-8"))
    assert comp.ok, comp.error
    tmp = tempfile.mkdtemp(prefix="orlog-textleak-")
    try:
        with open(os.path.join(tmp, "p.c"), "wb") as fh:
            fh.write(generate("c99", Lowered(comp)).encode("utf-8"))
        subprocess.run(["clang"] + selftest.C_FLAGS + ["p.c", "-o", "p.exe"], cwd=tmp, check=True, capture_output=True)
        rc, pk = selftest.child_peak([os.path.join(tmp, "p.exe"), "out.bin", "receipt.txt"], tmp)
        print("texts: N=%-3d exit %d  c99 peak commit %4d MiB" % (n, rc, pk >> 20))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

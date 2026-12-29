"""The use-case review's race: two different programs arbitrated many times at once in one shared work folder. Before
each arbitration had a run folder of its own, this gave false dissents. A measurement, not a test; the self-test
holds a smaller form of it as a row. It also prints how many starts were tried again because the program was busy
(ETXTBSY; Arbiter.run's busy_starts), which does not change its exit.

  PYTHONHASHSEED=0 python -B tests/race_arbiter.py [N] [THREADS]
"""
import concurrent.futures
import os
import shutil
import sys
import traceback

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "src"))
from orlog.arbiter import Arbiter  # noqa: E402

WD = os.path.join(ROOT, "build", "race")
A = "§1 Let x be 6.\n§2 Say x times 7.\n".encode("utf-8")
B = "§1 Let y be 5.\n§2 Say y plus 1.\n".encode("utf-8")


def one(k):
    """One arbitration: (its outcome, the starts it tried again because the program was busy)."""
    a = None
    try:
        a = Arbiter(WD)
        comp, w, ref = a.arbitrate(A if k % 2 else B, "case")
        out = w["dissent_kind"]
        if w["build_failed"] or w["stopped"]:       # with its reason
            out += ": " + " ".join(w["mismatch_notes"][0]["detail"][:160].split())
    except Exception:
        out = "TRACEBACK " + traceback.format_exc().splitlines()[-1]
    return out, (a.busy_starts if a is not None else 0)


def main(n=48, threads=16):
    shutil.rmtree(WD, ignore_errors=True)
    os.makedirs(WD)
    with concurrent.futures.ThreadPoolExecutor(max_workers=threads) as ex:
        results = list(ex.map(one, range(n)))
    counts = {}
    for o, _ in results:
        counts[o] = counts.get(o, 0) + 1
    print("%d concurrent arbitrations (%d threads) in one work folder: %s" % (n, threads, counts))
    print("starts tried again because the program was busy (ETXTBSY):", sum(b for _, b in results))
    left = [x for x in os.listdir(WD) if x.startswith("arb-")]
    print("run folders left behind:", len(left))
    return 0 if counts == {"NONE": n} and not left else 1


if __name__ == "__main__":
    sys.exit(main(*[int(x) for x in sys.argv[1:3]]))

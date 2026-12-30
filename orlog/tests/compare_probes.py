"""Run the clean-room twin's 163 probes (twin/probes/, expectations worked by hand from SPEC v0.1 §11) through the
reference implementation, and print every difference. The probes and their expectations were written by the twin's
author, who never read this implementation.

Where SPEC §13 settled a reading against the twin's, twin/probes/settled.json says so, probe by probe, with the
settled code and the reason; the twin's expected.json is left as its author wrote it. A settled probe is reported by
name and counted apart; it passes only if the reference gives the settled code. One more, the length of a text, was
refused as the twin worked it until SPEC §19.2 gave it a meaning, and stands there as a run.

Round 3's 128 probes (twin/probes3/, worked by hand from SPEC v0.3 §12 and §13) run the same way, with their own
settled.json when there is one. So do round 4's 70 (twin/probes4/, from SPEC §17, worked before the reference had it)
and round 5's 222 (twin/probes5/, from SPEC §18, worked before the reference had it), whose event records are compared
too, and round 6's 124 (twin/probes6/, from SPEC §19, worked while the reference was given it, each author without the
other's work), with their event records.

  python tests/compare_probes.py                 round 2: twin/probes/
  python tests/compare_probes.py --dir probes3   round 3: twin/probes3/
  python tests/compare_probes.py --dir probes4   round 4: twin/probes4/
  python tests/compare_probes.py --dir probes5   round 5: twin/probes5/
  python tests/compare_probes.py --dir probes6   round 6: twin/probes6/
"""
import hashlib
import json
import os
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "src"))
from orlog.front import compile_bytes  # noqa: E402
from orlog.interp import Interp  # noqa: E402

def compare(expected=None, settled=None, folder="probes"):
    """(same, kept, diffs, total, error): probes identical, settled probes the reference meets, the differences, and
    a message when settled.json does not match the twin's own expectations (or None)."""
    probes = os.path.join(ROOT, "twin", folder)
    if expected is None:
        with open(os.path.join(probes, "expected.json"), "rb") as fh:
            expected = json.loads(fh.read().decode("utf-8"))
    if settled is None:
        path = os.path.join(probes, "settled.json")
        settled = {}
        if os.path.exists(path):
            with open(path, "rb") as fh:
                settled = json.loads(fh.read().decode("utf-8"))
    for name, s in settled.items():
        if expected[name].get("refused") != s["twin"]:
            return 0, [], [], len(expected), ("SETTLED %s: the twin's expectation is %r, not the %r settled.json says "
                                              "it is" % (name, expected[name].get("refused"), s["twin"]))
    diffs, same, kept = [], 0, []
    for name, exp in sorted(expected.items()):
        if name in settled:
            if settled[name]["settled"] is None:        # settled as a run: its worked fields, in "run"
                exp = dict({k: v for k, v in exp.items() if k != "refused"}, **settled[name]["run"])
            else:
                exp = dict(exp, refused=settled[name]["settled"])
        with open(os.path.join(probes, name + ".orl"), "rb") as fh:
            raw = fh.read()
        comp = compile_bytes(raw)
        got = {}
        if not comp.ok:
            got["refused"] = comp.error.code
        else:
            it = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal)
            it.trace = [] if folder in ("probes5", "probes6") else None    # the events as chained (kind, clause, text)
            it.run()
            rec = it.receipt().decode("ascii").splitlines()
            out = bytes(it.out)
            got = {"status": it.status, "ops": it.ops, "events": it.events, "output": out.decode("utf-8"),
                   "output_bytes": len(out), "output_sha256": hashlib.sha256(out).hexdigest(),
                   "claims": [l for l in rec if l.startswith("claim ")]}
            if it.trace is not None:
                got["trace"] = [[e[1], int(e[2]), e[3]] for e in (l.split(" ") for l in it.trace)]
        keys = ["refused"] if "refused" in exp else [k for k in ("status", "ops", "events", "output", "output_bytes",
                                                                 "output_sha256", "claims") if k in exp]
        keys += ["trace"] if "trace" in exp and "trace" in got else []
        bad = [(k, exp.get(k), got.get(k)) for k in keys if exp.get(k) != got.get(k)]
        if bad:
            diffs.append((name, exp.get("items"), exp.get("what"), bad))
        elif name in settled:
            kept.append(name)
        else:
            same += 1
    return same, kept, diffs, len(expected), None


def main():
    folder = sys.argv[sys.argv.index("--dir") + 1] if "--dir" in sys.argv else "probes"
    path = os.path.join(ROOT, "twin", folder, "settled.json")
    settled = {}
    if os.path.exists(path):
        with open(path, "rb") as fh:
            settled = json.loads(fh.read().decode("utf-8"))
    same, kept, diffs, total, error = compare(settled=settled, folder=folder)
    if error:
        print(error)
        return 1
    for name in kept:
        s = settled[name]
        print("SETTLED %s: the twin read %s; %s settles %s, which the reference gives" %
              (name, s["twin"], s["amendment"], s["settled"] or "a run (%s)" % s["run"]["status"]))
    for name, items, what, bad in diffs:
        print("DIFF %s (items %s): %s" % (name, items, what))
        for k, e, g in bad:
            print("     %s: %s %r, reference gives %r" % (k, "settled" if name in settled else "twin expects", e, g))
    print("PROBES %s %d/%d identical between the twin's hand-worked expectations and the reference; %d settled "
          "against the twin's reading; %d different" % (folder, same, total, len(kept), len(diffs)))
    return 0 if not diffs else 1


if __name__ == "__main__":
    sys.exit(main())

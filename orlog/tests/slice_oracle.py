"""The reference oracle for R10's slices (DH-6 (a), the owner's ruling SL-1 (a)): a measurement, never an input to a
verdict, and one-sided.

  PYTHONHASHSEED=0 python -B tests/slice_oracle.py [--pilot] [--compat]

For every program of the corpus and every claim k whose slice S(k) is RESOLVED, each literal written in a clause
outside S(k) (found with the language's own token rule, syntax.TOKEN_RE: number and text tokens and the words true and
false, by position on the clause's line of the door's text) is changed to each value of a stated set, one at a time,
and the changed text goes through the reference pipeline (the door, parse, analysis, interp.Interp with its trace)
under a budget of ten times the unchanged run's counted operations plus 100,000. Where both runs evaluate k, the
values of k's condition (its C events) are compared over the evaluations both runs made. A difference is a slicer or
lowering defect: it is printed with its program, claim, clause, token, value and the two sequences, and it stops the
landing. A changed text the front end refuses, a run the budget stops and a run that ends before evaluating k are
counted by outcome, never compared.

Values: an integer n: 0, 1, n+1, 2n+1, 1000003, leaving out n and repeats; a decimal a.b: that set applied to a with b
kept, and a.b with b's last digit changed (to 1 if it is 0, else to 0); true and false swapped; a text: the empty
text, and the text with x appended.

Recorded, not graded: for each claim k and literal inside S(k), whether any of its changes ever changed k (an upper
bound on the slice's false dependences: a literal that never changes k is a false dependence or a value not tried).

The corpus: examples/ (with its spellings), the court's fixtures (tests/fixtures/court, tests/fixtures/r8) and the
DH-6 programs (tests/dh6_programs.py, as written and with their constants declared); with --compat, COMPAT-0's frozen
texts that hold a claim (section 8.1 of the design note: only if the pilot shows the run fits one heavy run, here
taken as one hour). --pilot runs nothing but each unchanged program: it counts the changed texts the run and --compat
would make and times them from the unchanged runs.

Three plants, each in a copy made in memory (tests/plants.py):
  O1  slice.py without control dependence (the self-test's M1), on S3's program: must show a difference;
  O2  lower.py lowering a read of a variable that has a Let of a number literal as that literal, on S1's program: a
      lowering defect the slicer cannot see, which the reference sees: must show a difference;
  O3  this oracle with its comparison forced to "equal": O1 and O2 must then show none (the comparison, not something
      around it, decides both).

What it does not show: dependences no tried value reaches, programs outside the corpus, anything about the backends
(it runs the reference only). Its grade is MEASURED, one-sided.
"""
import argparse
import base64
import gzip
import json
import os
import sys
import time

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "src"))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from orlog.front import compile_bytes  # noqa: E402
from orlog.interp import HostStop, Interp  # noqa: E402
from orlog.syntax import LABEL_RE, CHECK_RE, TOKEN_RE  # noqa: E402
from orlog import slice as SLICE  # noqa: E402
from plants import planted  # noqa: E402
import dh6_programs  # noqa: E402

CORPUS_BUDGET, OTHER_BUDGET = 10 ** 7, 10 ** 6
EXTRA = 100000
FITS = 3600                 # seconds: one heavy run
M1 = [("        self.deps[n] |= ctrl\n        if op == \"if\":\n", "        if op == \"if\":\n")]
O2_LOWER = [('            vi = self.var_ref(e.var)\n            t = self.temp(e.type)\n'
             '            self.emit("read", t, vi)\n            return t\n',
             '            vi = self.var_ref(e.var)\n            t = self.temp(e.type)\n'
             '            lit = [c.stmt.expr for c in self.prog.clauses if isinstance(c.stmt, Let)\n'
             '                   and c.stmt.var is vi and isinstance(c.stmt.expr, Num)]\n'
             '            if lit and lit[0].type == e.type:\n'
             '                self.emit("const", t, e.type, lit[0].value)\n'
             '            else:\n'
             '                self.emit("read", t, vi)\n'
             '            return t\n')]
O3_EQUAL = [("    return a[:m] == b[:m]\n", "    return True\n")]


def same(a, b):
    """The comparison: k's condition values over the evaluations both runs made."""
    m = min(len(a), len(b))
    return a[:m] == b[:m]


def values_for(kind, text):
    if kind == "num":
        if "." in text:
            a, b = text.split(".")
            out = ["%d.%s" % (v, b) for v in (0, 1, int(a) + 1, 2 * int(a) + 1, 1000003) if v != int(a)]
            out.append("%s.%s%s" % (a, b[:-1], "1" if b[-1] == "0" else "0"))
        else:
            n = int(text)
            out = [str(v) for v in (0, 1, n + 1, 2 * n + 1, 1000003) if v != n]
    elif kind == "str":
        out = ['""', text[:-1] + 'x"']
    else:
        swap = "false" if text.lower() == "true" else "true"
        out = [swap.capitalize() if text[0].isupper() else swap]
    seen, res = set(), []
    for v in out:
        if v != text and v not in seen:
            seen.add(v)
            res.append(v)
    return res


def literals(text, clause):
    """(start, end, kind, token) for each literal on the clause's line, as offsets into the whole text."""
    lines = text.split("\n")
    line = lines[clause.line - 1]
    off = sum(len(x) + 1 for x in lines[:clause.line - 1])
    cm = CHECK_RE.match(line)
    body_line = cm.group(1) if cm else line
    m = LABEL_RE.match(body_line)
    if m is None:
        return []
    out, pos, end = [], m.start(3), len(body_line)
    while pos < end:
        t = TOKEN_RE.match(body_line, pos, end)
        if t is None:
            pos += 1
            continue
        kind = t.lastgroup
        tok = t.group(kind)
        if kind in ("num", "str") or (kind == "word" and tok.lower() in ("true", "false")):
            out.append((off + t.start(), off + t.end(), kind, tok))
        pos = t.end()
    return out


def claim_values(comp, budget):
    """claim id -> [condition values in order], and the run's counted operations; (None, None) if the host stopped
    it."""
    it = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal, trace=True, budget=budget)
    try:
        it.run()
    except HostStop:
        return None, None
    seq = {}
    for ev in it.trace:
        parts = ev.split(" ")
        if parts[1] == "C":
            payload = bytes.fromhex(parts[3])
            seq.setdefault(int.from_bytes(payload[:4], "big"), []).append(payload[4])
    return seq, it.ops


def changes(comp):
    """[(clause, start, end, kind, token, value)]: every changed text the oracle makes of one program."""
    return [(c, s, e, kind, tok, v) for c in comp.prog.clauses for s, e, kind, tok in literals(comp.text, c)
            for v in values_for(kind, tok)]


def measure(name, raw, base_budget, slicer=None, lower_mod=None, compare=same):
    """One program: counts by outcome, and every difference."""
    res = {"claims": 0, "unresolved": 0, "runs": 0, "refused": 0, "budget": 0, "ended_before_k": 0, "compared": 0,
           "inside_ended": 0, "differences": [], "inside": {}, "skipped": None}
    comp = compile_bytes(raw)
    if not comp.ok or not comp.an.claims:
        res["skipped"] = "refused" if not comp.ok else "no claim"
        return res
    slicer = slicer or SLICE.slice_claims
    sl = slicer(comp, lower_mod=lower_mod) if lower_mod is not None else slicer(comp)
    base, ops = claim_values(comp, base_budget)
    if base is None:
        res["skipped"] = "the unchanged run passed its budget"
        return res
    budget = 10 * ops + EXTRA
    claims = [s.stmt.id for s in comp.an.claims]
    res["claims"] = len(claims)
    reach = {k: set(sl[k]["reaches"]) for k in claims if sl[k]["slice"] == "RESOLVED"}
    res["unresolved"] = len(claims) - len(reach)
    label = {c.id: c.label for c in comp.prog.clauses}          # by clause id
    claim_label = {s.stmt.id: s.label for s in comp.an.claims}  # by claim id (a claim's own number)
    for c, start, end, kind, tok, v in changes(comp):
        mutated = comp.text[:start] + v + comp.text[end:]
        res["runs"] += 1
        mc = compile_bytes(mutated.encode("utf-8"))
        if not mc.ok:
            res["refused"] += 1
            continue
        got, _ = claim_values(mc, budget)
        if got is None:
            res["budget"] += 1
            continue
        for k in claims:
            if k not in reach:
                continue
            a, b = base.get(k, []), got.get(k, [])
            inside = c.id in reach[k]
            if not a or not b:
                res["inside_ended" if inside else "ended_before_k"] += 1
                continue
            differs = not compare(a, b)
            if inside:
                key = (k, start)
                res["inside"][key] = res["inside"].get(key, False) or differs
                continue
            res["compared"] += 1
            if differs:
                res["differences"].append((name, "§" + claim_label[k], "§" + label[c.id], tok, v, a[:8], b[:8]))
    return res


def corpus():
    """[(name, bytes, budget)]: section 8.1's corpus."""
    out = []
    ex = os.path.join(ROOT, "examples")
    for dirpath, dirnames, filenames in sorted(os.walk(ex)):
        dirnames.sort()
        for fn in sorted(filenames):
            if fn.endswith(".orl"):
                p = os.path.join(dirpath, fn)
                with open(p, "rb") as fh:
                    out.append((os.path.relpath(p, ROOT).replace(os.sep, "/"), fh.read(), CORPUS_BUDGET))
    for d in ("court", "r8"):
        folder = os.path.join(ROOT, "tests", "fixtures", d)
        for fn in sorted(os.listdir(folder)):
            with open(os.path.join(folder, fn), "rb") as fh:
                out.append(("tests/fixtures/%s/%s" % (d, fn), fh.read(), OTHER_BUDGET))
    for name, raw in dh6_programs.texts().items():
        out.append(("dh6/" + name, raw, OTHER_BUDGET))
    return out


def compat_texts():
    """[(name, bytes, budget)]: COMPAT-0's frozen texts that compile and hold a claim."""
    with open(os.path.join(ROOT, "tests", "compat", "baseline-v0.jsonl"), "rb") as fh:
        budgets = json.loads(fh.read().decode("utf-8").split("\n", 1)[0])["budgets"]
    with open(os.path.join(ROOT, "tests", "compat", "texts-v0.json.gz"), "rb") as fh:
        doc = json.loads(gzip.decompress(fh.read()).decode("utf-8"))
    out = []
    for t in doc["texts"]:
        raw = base64.b64decode(t["b64"])
        comp = compile_bytes(raw)
        if comp.ok and comp.an.claims:
            out.append(("compat/" + t["id"], raw, budgets[t["kind"]]))
    return out


def pilot(items):
    """(changed texts, estimated seconds): each unchanged program timed once; a changed text is estimated at its
    program's time (the budget lets one run ten times longer: the estimate is not a bound)."""
    texts, secs = 0, 0.0
    for name, raw, budget in items:
        comp = compile_bytes(raw)
        if not comp.ok or not comp.an.claims:
            continue
        t0 = time.perf_counter()
        claim_values(comp, budget)
        one = time.perf_counter() - t0 + 0.002     # the front end, roughly, for each changed text
        n = len(changes(comp))
        texts += n
        secs += n * one
    return texts, secs


def summary(results):
    tot = {x: sum(r[x] for r in results.values()) for x in ("claims", "unresolved", "runs", "refused", "budget",
                                                            "ended_before_k", "compared", "inside_ended")}
    tot["differences"] = [d for r in results.values() for d in r["differences"]]
    inside = [v for r in results.values() for v in r["inside"].values()]
    tot["inside"] = (sum(inside), len(inside))
    tot["programs"] = sum(1 for r in results.values() if r["skipped"] is None)
    return tot


def plants(oracle=None):
    """O1 and O2 as the given oracle module (this one, or a planted copy) reads them: their differences."""
    o = oracle or sys.modules[__name__]
    progs = {n: (lines, given) for n, lines, k, names, given in dh6_programs.PROGRAMS}
    s3 = dh6_programs.text(progs["S3-control"][0])
    s1 = dh6_programs.text(progs["S1-assignment"][0])
    o1 = o.measure("S3-control", s3, OTHER_BUDGET, slicer=planted("src/orlog/slice.py", M1).slice_claims)
    o2 = o.measure("S1-assignment", s1, OTHER_BUDGET, lower_mod=planted("src/orlog/lower.py", O2_LOWER))
    return o1["differences"], o2["differences"]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--pilot", action="store_true")
    ap.add_argument("--compat", action="store_true")
    a = ap.parse_args(argv)
    items = corpus()
    if a.pilot:
        t0 = time.perf_counter()
        n, est = pilot(items)
        comp_items = compat_texts()
        cn, cest = pilot(comp_items)
        print("PILOT corpus: %d programs, %d changed texts, estimated %.0f s" % (len(items), n, est))
        print("PILOT COMPAT-0: %d frozen texts hold a claim, %d changed texts, estimated %.0f s" % (
            len(comp_items), cn, cest))
        print("PILOT together: estimated %.0f s; %s one heavy run (%d s); the pilot took %.1f s" % (
            est + cest, "fits" if est + cest <= FITS else "does not fit", FITS, time.perf_counter() - t0))
        return 0
    if a.compat:
        items = items + compat_texts()
    t0 = time.perf_counter()
    results = {}
    for name, raw, budget in items:
        results[name] = r = measure(name, raw, budget)
        print("%-52s %s" % (name, r["skipped"] or "claims %d (unresolved %d); changed texts %d (refused %d, budget "
                            "%d); outside S(k), (text, claim) pairs compared %d, ended before k %d; differences "
                            "%d" % (r["claims"], r["unresolved"], r["runs"], r["refused"], r["budget"],
                                    r["compared"], r["ended_before_k"], len(r["differences"]))))
    tot = summary(results)
    for d in tot["differences"]:
        print("DIFFERENCE %s claim %s: clause %s token %s -> %s: %s, then %s" % d)
    print("inside S(k), recorded and not graded: %d of %d (claim, literal) pairs ever changed their claim over the "
          "evaluations both runs made; %d (text, claim) pairs inside S(k) ended before k" % (
              tot["inside"] + (tot["inside_ended"],)))
    o1, o2 = plants()
    copy = planted("tests/slice_oracle.py", O3_EQUAL)
    e1, e2 = plants(copy)
    print("plant O1 (slice.py without control dependence, S3): %s, %d difference(s)" % (
        "CAUGHT" if o1 else "NOT CAUGHT", len(o1)))
    for d in o1[:3]:
        print("  O1 DIFFERENCE %s claim %s: clause %s token %s -> %s: %s, then %s" % d)
    print("plant O2 (lower.py lowering a constant's read as its literal, S1): %s, %d difference(s)" % (
        "CAUGHT" if o2 else "NOT CAUGHT", len(o2)))
    for d in o2[:3]:
        print("  O2 DIFFERENCE %s claim %s: clause %s token %s -> %s: %s, then %s" % d)
    o3 = not e1 and not e2
    print("plant O3 (the comparison forced to equal): O1 then %d, O2 then %d difference(s): %s" % (
        len(e1), len(e2), "the comparison decides both" if o3 else "SOMETHING ELSE DECIDES"))
    ok = not tot["differences"] and o1 and o2 and o3
    line = ("%d differences over %d comparisons (%d programs%s, %d claims, %d unresolved; %d changed texts, refused "
            "%d, budget %d; outside S(k), %d (text, claim) pairs ended before k); %.0f s" % (
                len(tot["differences"]), tot["compared"], tot["programs"], " with COMPAT-0" if a.compat else "",
                tot["claims"], tot["unresolved"], tot["runs"], tot["refused"], tot["budget"], tot["ended_before_k"],
                time.perf_counter() - t0))
    print(("SLICE ORACLE HELD: " if ok else "SLICE ORACLE RED: ") + line)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())

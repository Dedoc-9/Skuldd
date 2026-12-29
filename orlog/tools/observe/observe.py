"""Compare what two texts of a closed law show when run: python -B tools/observe/observe.py OLD.orl NEW.orl

A law takes no input today, so one run is its whole behaviour and this comparison is exact, not a sample. Exact is the
owner's ruled relation for closed laws (RULINGS.md); prefix and subsequence are reported for reference. It reports and enforces nothing.
Exit: 0 reported, 1 a text refused at compile, 2 usage (a file that cannot be read too), 3 the tool or compiler raised (no comparison). python -B tools/observe/observe.py --selftest checks the comparison."""
import difflib
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "src"))
from orlog.arbiter import Arbiter  # noqa: E402

PLANT = None


def exact(old, new):
    return old == new


def prefix(old, new):
    if PLANT == "prefix-is-subsequence":
        return subsequence(old, new)
    return new[:len(old)] == old


def subsequence(old, new):
    it = iter(new)
    return all(line in it for line in old)


RELATIONS = (("exact", exact), ("prefix", prefix), ("subsequence", subsequence))


def changed(old, new):
    """Only the lines that differ, "- " old and "+ " new, aligned so that one inserted line reads as one line."""
    if PLANT == "diff-positional":
        out = []
        for i in range(max(len(old), len(new))):
            a, b = old[i:i + 1], new[i:i + 1]
            if a != b:
                out += ["- " + x for x in a] + ["+ " + x for x in b]
        return out
    out = []
    for op, i, j, k, m in difflib.SequenceMatcher(None, old, new, autojunk=False).get_opcodes():
        if op != "equal":
            out += ["- " + x for x in old[i:j]] + ["+ " + x for x in new[k:m]]
    return out


def status_of(status):
    """-> (class, code). The location is printed for a reader and never returned: RULINGS.md."""
    if status.startswith("NO VERDICT"):
        return "NO VERDICT", None
    if status == "COMPLETED":
        return "COMPLETED", None
    parts = status.split(" ")
    if parts[0] == "REFUSED" and len(parts) >= 2:
        return "REFUSED", " ".join(parts[1:]) if PLANT == "location-compared" else parts[1]
    raise ValueError("a status this tool does not know")


def status_rows(old, new):
    """same class and same code. NO VERDICT on either side is undetermined, so neither can read as a pass."""
    (a, x), (b, y) = status_of(old), status_of(new)
    if "NO VERDICT" in (a, b):
        return {"same class": "undetermined", "same code": "undetermined"}
    return {"same class": "yes" if a == b else "no", "same code": ("yes" if x == y else "no") if a == b == "REFUSED" else "n.a."}


def lines_of(out):
    """The output's lines. A last line with no LF is kept: an output is never shortened to fit the split."""
    lines = bytes(out).decode("utf-8").split("\n")
    if PLANT == "final-line-dropped":
        return lines[:-1]
    if lines[-1] == "":
        lines.pop()
    return lines


def run(raw, wd):
    """-> (law bytes, status, output lines), or (None, refusal, None) when the text does not compile."""
    if PLANT == "compiler-raises":
        raise ValueError("planted: the compiler raises")
    comp, w, ref = Arbiter(wd, backends=()).arbitrate(raw, "t")
    if not comp.ok:
        return None, "%s at line %s" % (w["refusal"]["code"], w["refusal"]["line"]), None
    if ref is None:
        return comp.law, "NO VERDICT: " + w["mismatch_notes"][0]["detail"], None      # the budget, or the memory
    r = w["reference"]
    status = r["status"] + (" " + str(r["code"]) if r.get("code") else "")
    return comp.law, status, lines_of(ref.out)


def compare(old, new):
    with tempfile.TemporaryDirectory() as wd:
        a, b = run(old, wd), run(new, wd)
    if a[0] is None or b[0] is None:
        return {"refused": (a[1] if a[0] is None else None, b[1] if b[0] is None else None)}
    rows = {"same law": a[0] == b[0], "old status": a[1], "new status": b[1], "old lines": a[2], "new lines": b[2]}
    rows.update(status_rows(a[1], b[1]))
    rows["law diff"] = changed(a[0].decode("utf-8").split("\n"), b[0].decode("utf-8").split("\n"))
    if a[2] is not None and b[2] is not None:
        for name, f in RELATIONS:
            rows[name] = f(a[2], b[2])
        rows["output diff"] = changed(a[2], b[2])
    return rows


def src(*lines):
    return "".join("§%d %s\n" % (i + 1, x) for i, x in enumerate(lines)).encode("utf-8")


# hand-worked before the first run: (name, old, new, exact, prefix, subsequence)
CASES = (
    ("unchanged", src("Say 1.", "Say 2."), src("Say 1.", "Say 2."), True, True, True),
    ("output added at the end", src("Say 1."), src("Say 1.", "Say 2."), False, True, True),
    ("output added at the start", src("Say 2."), src("Say 1.", "Say 2."), False, False, True),
    ("output changed", src("Say 1."), src("Say 2."), False, False, False),
    ("output removed", src("Say 1.", "Say 2."), src("Say 1."), False, False, False),
    ("output reordered", src("Say 1.", "Say 2."), src("Say 2.", "Say 1."), False, False, False),
    ("another law, the same output", src("Say 1 + 1."), src("Say 2."), True, True, True),
)


def selftest():
    global PLANT
    bad = 0
    for name, old, new, *want in CASES:
        r = compare(old, new)
        got = [r.get(n) for n, _ in RELATIONS]
        ok = got == want
        bad += not ok
        print("%s %s" % ("PASS" if ok else "FAIL", name))
    r = compare(src("Say 1 + 1."), src("Say 2."))
    ok = r["same law"] is False
    bad += not ok
    print("%s the law is reported apart from the output" % ("PASS" if ok else "FAIL"))
    # the lines are equal and every relation holds on them, while the run now refuses: why the status is reported apart
    r = compare(src("Say 1."), src("Say 1.", "Say 1 / 0."))
    ok = r["old status"] == "COMPLETED" and r["new status"].startswith("REFUSED") and r["exact"] is True
    bad += not ok
    print("%s a run's refusal is reported apart from its lines: %s" % ("PASS" if ok else "FAIL", r["new status"]))
    r = compare(src("Say x."), src("Say 1."))
    ok = "refused" in r and r["refused"][1] is None and "exact" not in r
    bad += not ok
    print("%s a text refused at compile has no comparison" % ("PASS" if ok else "FAIL"))
    # hand-worked: one line added at the start is one line of diff; one literal changed is one clause of the law
    r = compare(src("Say 2."), src("Say 1.", "Say 2."))
    ok = r["output diff"] == ["+ 1"]
    bad += not ok
    print("%s one inserted line reads as one line" % ("PASS" if ok else "FAIL"))
    r = compare(src("Say 1.", "Say 2."), src("Say 1.", "Say 3."))
    d = r["law diff"]
    ok = len(d) == 2 and d[0].startswith("- ") and d[1].startswith("+ ") and "2" in d[0] and "3" in d[1] and r["output diff"] == ["- 2", "+ 3"]
    bad += not ok
    print("%s the law diff names the one changed clause" % ("PASS" if ok else "FAIL"))
    r = compare(src("Say 1 + 1."), src("Say 2."))
    ok = r["output diff"] == [] and r["law diff"] != [] and r["same class"] == "yes"
    bad += not ok
    print("%s another law, the same output: a law diff and no output diff" % ("PASS" if ok else "FAIL"))
    r = compare(src("Say 1."), src("Say 1.", "Say 1 / 0."))
    ok = r["same class"] == "no" and r["same code"] == "n.a." and r["output diff"] == []
    bad += not ok
    print("%s a status that changed with no output diff is said" % ("PASS" if ok else "FAIL"))
    # hand-worked: what each output's lines must be
    want = ((b"", []), (b"1\n", ["1"]), (b"1", ["1"]), (b"1\n2", ["1", "2"]), (b"1\n\n", ["1", ""]))
    ok = all(lines_of(o) == w for o, w in want)
    bad += not ok
    print("%s a last line with no LF is kept" % ("PASS" if ok else "FAIL"))
    # hand-worked from the ruling: (old, new, same class, same code)
    D, N = "REFUSED DIVISION-BY-ZERO 2", "NO VERDICT: STOPPED-BY-HOST after 9 counted operations (budget 8)"
    want = (("COMPLETED", "COMPLETED", "yes", "n.a."), (D, "REFUSED DIVISION-BY-ZERO 3", "yes", "yes"),
            (D, "REFUSED RULE-CONFLICT 2", "yes", "no"), ("COMPLETED", D, "no", "n.a."), (D, "COMPLETED", "no", "n.a."),
            (N, "COMPLETED", "undetermined", "undetermined"), (D, N, "undetermined", "undetermined"),
            (N, N, "undetermined", "undetermined"))
    ok = all(list(status_rows(o, n).values()) == [c, k] for o, n, c, k in want)
    bad += not ok
    print("%s class and code apart, location not compared, no verdict undetermined" % ("PASS" if ok else "FAIL"))
    class NoMemory(Arbiter):
        def reference(self, comp, trace=None):
            raise MemoryError
    saved, globals()["Arbiter"] = Arbiter, NoMemory
    r = compare(src("Say 1."), src("Say 1."))
    globals()["Arbiter"] = saved
    ok = r["old status"] == "NO VERDICT: STOPPED-BY-HOST: the reference ran out of memory" and r["same class"] == "undetermined"
    bad += not ok
    print("%s a run the host stopped gives the host's reason: %s" % ("PASS" if ok else "FAIL", r["old status"]))
    try:
        status_of("HALTED")
        ok = False
    except ValueError:
        ok = True
    bad += not ok
    print("%s a status the tool does not know is an error" % ("PASS" if ok else "FAIL"))
    PLANT = "location-compared"
    caught = status_rows(D, "REFUSED DIVISION-BY-ZERO 3")["same code"] != "yes"
    PLANT = None
    bad += not caught
    print("%s plant location-compared caught" % ("PASS" if caught else "FAIL"))
    PLANT = "final-line-dropped"
    caught = lines_of(b"1") != ["1"]
    PLANT = None
    bad += not caught
    print("%s plant final-line-dropped caught" % ("PASS" if caught else "FAIL"))
    with tempfile.TemporaryDirectory() as wd:
        good, ref = (os.path.join(wd, n) for n in ("g.orl", "r.orl"))
        for path, raw in ((good, src("Say 1.")), (ref, src("Say x."))):
            with open(path, "wb") as fh:
                fh.write(raw)
        codes = main([good, good]), main([ref, good]), main([good, os.path.join(wd, "none.orl")])
        PLANT = "compiler-raises"     # no text is known to do it since a numeral of 5,000 digits is read
        codes += (main([good, good]),)
        PLANT = None
        with open(ref, "wb") as fh:   # printed whole in the law diff, on an output that has no such letter
            fh.write(src('Say "\u4e2d".'))
        p = subprocess.run([sys.executable, "-B", os.path.abspath(__file__), good, ref], stdout=subprocess.PIPE,
                           stderr=subprocess.DEVNULL, env=dict(os.environ, PYTHONUTF8="0", PYTHONIOENCODING="ascii"))
        start = "import runpy, sys; sys.stdout = None; sys.argv = sys.argv[1:]; runpy.run_path(sys.argv[0], run_name='__main__')"
        q = subprocess.run([sys.executable, "-B", "-c", start, os.path.abspath(__file__), good, good], stderr=subprocess.PIPE)
    ok = codes == (0, 1, 2, 3)
    bad += not ok
    print("%s exits: compared 0, refused 1, a file that is not there 2, raised 3: %s" % ("PASS" if ok else "FAIL", codes))
    ok = p.returncode == 0 and b"\\u4e2d" in p.stdout
    bad += not ok
    print("%s a letter the output lacks is shown by its number: exit %d" % ("PASS" if ok else "FAIL", p.returncode))
    ok = (q.returncode, q.stderr) == (0, b"")
    bad += not ok
    print("%s started without an output stream, compared 0 as with one: exit %d" % ("PASS" if ok else "FAIL", q.returncode))
    PLANT = "diff-positional"
    caught = compare(src("Say 2."), src("Say 1.", "Say 2."))["output diff"] != ["+ 1"]
    PLANT = None
    bad += not caught
    print("%s plant diff-positional caught" % ("PASS" if caught else "FAIL"))
    PLANT = "prefix-is-subsequence"
    caught = compare(src("Say 2."), src("Say 1.", "Say 2."))["prefix"] is not False
    PLANT = None
    bad += not caught
    print("%s plant prefix-is-subsequence caught" % ("PASS" if caught else "FAIL"))
    print("OBSERVE SELFTEST %s" % ("FAILED" if bad else "PASSED"))
    return 1 if bad else 0


def main(argv):
    if argv == ["--selftest"]:
        return selftest()
    if len(argv) != 2:
        print(__doc__)
        return 2
    try:
        old, new = (open(p, "rb").read() for p in argv)
    except OSError as e:
        print("cannot read %s: %s" % (e.filename, e.strerror))
        return 2
    try:
        r = compare(old, new)
    except Exception as e:      # never read as a refusal: a raised compile is not a refusal code (T10 is one such)
        print("INTERNAL %s: no comparison" % type(e).__name__)
        return 3
    if "refused" in r:
        for label, code in zip(("old", "new"), r["refused"]):
            if code:
                print("%s REFUSED %s" % (label, code))
        return 1
    for k in ("same law", "old status", "new status", "same class", "same code"):
        print("%-12s %s" % (k, r[k]))
    for line in r["law diff"]:
        print("  law    " + line)
    if "exact" not in r:
        print("no output comparison: a run had no output to compare")
        return 0
    print("%-12s %d, %d" % ("lines", len(r["old lines"]), len(r["new lines"])))
    print("the old output under each relation (exact is the ruled one for closed laws; this reports and enforces nothing):")
    for n, _ in RELATIONS:
        print("  %-12s %s" % (n, "holds" if r[n] else "does not hold"))
    for line in r["output diff"]:
        print("  output " + line)
    return 0


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):      # as in orl.py: a letter the console lacks; None without an output stream
        sys.stdout.reconfigure(errors="backslashreplace")
    sys.exit(main(sys.argv[1:]))

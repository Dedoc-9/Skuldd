#!/usr/bin/env python3
"""Many laws on the generated programs: the reference against C99, Rust and Python, a batch of laws in one build.

  PYTHONHASHSEED=0 python -B tests/backends_many.py [--n 400] [--seed 1] [--batch 60] [--on c99,rust,python]
  python -B tests/backends_many.py --probes twin/probes6      the cases of a probe folder that compile, in place of --n
  python -B tests/backends_many.py --plant                    one fault at a time, each on its law: CAUGHT

tests/random_laws.py and the probes hold the reference to the twin, and no generated program runs there. The self-test
gave the generated programs whole texts, few and written by hand. Between the two a fault in one generator has room: a
rule that takes a text and gives it back, used twice in one statement, printed freed memory in C alone, and every row
was green (RUNTIME-SPEC §4a). Here the random laws and the probes run on the generated programs. The cases of the last
two probe folders, the laws of FAULTS and the faults themselves run in the self-test too, without the sanitizers.

One build a law would take hours, so the laws of a batch share one copy of the runtime, and each keeps its own part of
the generated program: in C with a prefix before its names, in Rust as a module, in Python as a file of its own. Every
law runs in a process of its own. C is built with -fsanitize=address,undefined, Rust without -O, so with its overflow
checks.
Output, receipt without its backend line, exit status 0 and an empty error stream are held to the reference's. A law
that differs is written to work/backends-many/.

What this does not show: the program as the arbiter builds it (its own flags, one law in one file: the self-test has
that), the optimizer's work, and a law that the reference stops for its budget, which is left out and counted.
"""
import argparse
import contextlib
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path[:0] = [os.path.join(ROOT, "src"), os.path.join(ROOT, "tests")]
from asan_c import run_env                                          # noqa: E402
from orlog.arbiter import C_LIBS, C_RT, RS_RT, generate, receipt_core    # noqa: E402
from orlog.front import compile_bytes                               # noqa: E402
from orlog.gen_rs import ATTRS                                      # noqa: E402
from orlog.interp import HostStop, Interp                           # noqa: E402
from orlog.lower import Lowered                                     # noqa: E402

BUDGET = 400000         # counted operations; a law that needs more is left out
CC = ["clang", "-std=c99", "-O1", "-fsanitize=address,undefined", "-fno-sanitize-recover=undefined",
      "-fno-omit-frame-pointer", "-ffp-contract=off", "-fno-fast-math", "-Wall", "-Wextra", "-Wno-unused"]
PLAIN = [x for x in CC if "sanitize" not in x]      # the self-test's: a sanitizer is not on every host
OWN = re.compile(r"\b(g_v\d+|g_ts\d+|g_cost\d+|proc_\d+|rule_\d+|orl_main(?:_\d+)?|orl_cf|ORL_CLAIM_CLAUSE)\b")
QUIET = {"stdin": subprocess.DEVNULL, "capture_output": True}


def own_part(backend, lowered, runtime):
    """What the generator wrote for this law alone: all behind the runtime, which has to stand there once and whole."""
    src = generate(backend, lowered)
    if src.count(runtime) != 1:
        raise SystemExit("the generated %s program does not hold the runtime once" % backend)
    return src.split(runtime)[1]


def c_batch(laws):
    with open(C_RT, encoding="utf-8") as fh:
        runtime = fh.read().rstrip("\n")
    out = [runtime]
    for k, (_, low, _) in enumerate(laws):
        part = OWN.sub(lambda m, k=k: "l%d_%s" % (k, m.group(1)), own_part("c99", low, runtime))
        out.append(part.replace("int main(int argc, char **argv) {",
                                "static int l%d_main(int argc, char **argv) {" % k))
    cases = "".join("    case %d: return l%d_main(argc - 1, argv + 1);\n" % (k, k) for k in range(len(laws)))
    out.append("int main(int argc, char **argv) {\n    switch (atoi(argv[1])) {\n%s    }\n    return 99;\n}\n" % cases)
    return "\n".join(out)


def rust_batch(laws):
    with open(RS_RT, encoding="utf-8") as fh:
        runtime = fh.read().rstrip("\n")
    out = [ATTRS, runtime]
    for k, (_, low, _) in enumerate(laws):
        part = own_part("rust", low, runtime).replace("fn main() {", "pub fn main() {")
        out.append("mod l%d {\nuse super::*;\n%s\n}\n" % (k, part))
    cases = "".join("        %d => l%d::main(),\n" % (k, k) for k in range(len(laws)))
    out.append("fn main() {\n    match std::env::var(\"LAW\").unwrap().parse::<usize>().unwrap() {\n%s        _ => "
               "std::process::exit(99),\n    }\n}\n" % cases)
    return "\n".join(out)


def build(backend, laws, tmp, cc):
    """The command that runs law k of the batch, as a function of k."""
    if backend == "python":
        for k, (_, low, _) in enumerate(laws):
            with open(os.path.join(tmp, "l%d.py" % k), "wb") as fh:
                fh.write(generate("python", low).encode("utf-8"))
        return lambda k: [sys.executable, "-I", "-B", "-W", "error", os.path.join(tmp, "l%d.py" % k), "o", "r"]
    name, text = ("b.c", c_batch(laws)) if backend == "c99" else ("b.rs", rust_batch(laws))
    with open(os.path.join(tmp, name), "wb") as fh:
        fh.write(text.encode("utf-8"))
    exe = os.path.join(tmp, backend + ".exe")
    cmd = cc + [name, "-o", exe] + C_LIBS if backend == "c99" else ["rustc", "--edition", "2021", name, "-o", exe]
    b = subprocess.run(cmd, cwd=tmp, text=True, **QUIET)
    said = [line for line in (b.stdout + b.stderr).splitlines() if "lld-link" not in line and line.strip()]
    if b.returncode or said:
        kept = os.path.join(ROOT, "work", "backends-many", name)
        os.makedirs(os.path.dirname(kept), exist_ok=True)
        shutil.copy(os.path.join(tmp, name), kept)
        raise SystemExit("the %s batch does not build without a word (%s): %s" % (
            backend, kept, "\n".join(said)[:1500]))
    return (lambda k: [exe, str(k), "o", "r"]) if backend == "c99" else (lambda k: [exe, "o", "r"])


def one(cmd, k, tmp, env, ref):
    """What is wrong with this run, or nothing."""
    for f in ("o", "r"):
        if os.path.exists(os.path.join(tmp, f)):
            os.remove(os.path.join(tmp, f))
    try:
        r = subprocess.run(cmd, cwd=tmp, env=dict(env, LAW=str(k)), timeout=120, **QUIET)
    except subprocess.TimeoutExpired:
        return "no end in 120 seconds"
    err = r.stderr.decode("utf-8", "replace")
    if r.returncode or err.strip():
        lines = [x for x in err.splitlines() if "ERROR: Addr" in x or "runtime error" in x or "panicked" in x]
        last = [x for x in err.splitlines() if x.strip()][-1:]     # a traceback's other lines hold this host's paths
        return "exit %d: %s" % (r.returncode, (lines or last or [""])[0][:200])
    got = []
    for f in ("o", "r"):
        with open(os.path.join(tmp, f), "rb") as fh:
            got.append(fh.read())
    if got[0] != bytes(ref.out):
        return "output %r, the reference's %r" % (got[0][:80], bytes(ref.out)[:80])
    return "" if receipt_core(got[1]) == receipt_core(ref.receipt()) else "another receipt"


def hold(texts, on, size, cc=CC):
    """(laws run, their ends, refused, left out, [(name, backend, what, text)]) for the (name, bytes) pairs in texts."""
    env, ran, ends, refused, over, bad = run_env(), 0, {}, 0, 0, []
    env["ASAN_OPTIONS"] = "detect_leaks=0"
    laws = []

    def flush():
        tmp = tempfile.mkdtemp(prefix="orlog-many-")
        try:
            for backend in on:
                command = build(backend, laws, tmp, cc)
                for k, (name, _, ref) in enumerate(laws):
                    what = one(command(k), k, tmp, env, ref)
                    if what:
                        bad.append((name[0], backend, what, name[1]))
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
        laws.clear()

    for name, raw in texts:
        comp = compile_bytes(raw)
        if not comp.ok:
            refused += 1
            continue
        ref = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal, budget=BUDGET)
        try:
            ref.run()
        except HostStop:
            over += 1
            continue
        end = ref.status.split()[0] if ref.status == "COMPLETED" else ref.status.split()[1]
        ends[end] = ends.get(end, 0) + 1
        ran += 1
        laws.append(((name, raw), Lowered(comp), ref))
        if len(laws) == size:
            flush()
    if laws:
        flush()
    return ran, ends, refused, over, bad


def random_texts(n, seed):
    from random_laws import Law
    return (("random %s/%d" % (seed, k), Law("%s/%d" % (seed, k)).text().encode("utf-8")) for k in range(n))


def probe_texts(folder):
    paths = sorted(glob.glob(os.path.join(ROOT, folder, "**", "*.orl"), recursive=True))
    for p in paths:
        with open(p, "rb") as fh:
            yield os.path.relpath(p, ROOT).replace(os.sep, "/"), fh.read()


# One fault at a time, each with the smallest law that shows it (SPEC §18; found by a review that planted them and ran
# the self-test's texts of that section: none showed one of these). Where: "lower" is the shared lowering, "c99" and
# so on that generator, "rt-c99" and so on that runtime. A lowering's fault is run in Python, which needs no build.
FLOATS = "Decimals are floats."
HUGE = [FLOATS, "Let h be 1.0.", "For each i from 1 to 12, set h to (h plus 1.0) times (h plus 1.0).",
        "Say h times h to 2 decimals."]
TICK = '                self.emit("tick")\n'
EURO, LONG = ['Let t be "5€".', "For each c in t, say c."], ['Let t be "5€".', "Say the length of t."]
FAULTS = [
    ("stores-a-rule's-text", "c99", [
        ('self.w(d, "%s = %s;" % (self.var(ins[1]), ins[2]))      # use the rule twice',
         'self.w(d, ("orl_t_store(&%s, &g_ts" + str(ins[1].id) + ", %s);" if ins[1].type == "text" else "%s = %s;") '
         '% (self.var(ins[1]), ins[2]))      # use the rule twice'),
        ('if v.type == "text" and v.id not in lent:', 'if v.type == "text":')],
     ["Define the echo of the text s as s.", 'Say (the echo of "abc") followed by the echo of "defg".',
      'Say (the echo of "abc") is the echo of "abd".']),
    ("a-rule's-value-for-its-first-Define-only", "lower",
     [("for d in self.an.rules[e.rule]:\n                        self.emit(\"lend\"",
       "for d in self.an.rules[e.rule][:1]:\n                        self.emit(\"lend\"")],
     ["Define the pick of n as 1, provided that n is 1.", "Define the pick of m as m times 10, unless m is 1.",
      "Say the pick of 5."]),
    ("a-quotient-by-zero-not-refused", "lower",
     [('            self.emit("refuse_unless", some, "DIVISION-BY-ZERO", cid)\n            fn, args = "q_places"',
       '            fn, args = "q_places"')],
     ["Let n be 0.", "Say 1 divided by n to 2 decimals."]),
    ("a-call-counts-a-value-behind-it", "lower",
     [(TICK + '                self.emit("write", vi, self.expr(cid, e))\n',
       '                self.emit("write", vi, self.expr(cid, e))\n' + TICK)],
     ["Let xs be the list 1.", "To note with n, do the following.", ["Say n."], "Note with item 9 of xs."]),
    ("decimals-count-behind-a-refusal", "lower",
     [('        self.emit("tick")\n        t = self.temp("text")\n        self.emit("places", t,',
       '        t = self.temp("text")\n        self.emit("places", t,'),
      ('fn, e.digits, args, cid)\n', 'fn, e.digits, args, cid)\n        self.emit("tick")\n')],
     HUGE),
    ("a-sum-that-begins-with-minus-zero", "lower",
     [('total, e.type, 0.0 if e.type == "float"', 'total, e.type, -0.0 if e.type == "float"')],
     [FLOATS, "Let xs be the list -0.0.", "Say the sum of the items of xs."]),
    ("a-sum-counts-an-addition-behind-it", "lower",
     [(TICK + "                x, new = ", "                x, new = "),
      ('ARITH[e.type]["+"], [total, x], cid)\n', 'ARITH[e.type]["+"], [total, x], cid)\n' + TICK)],
     ["Let xs be the list 9223372036854775807, 1.", "Say the sum of the items of xs."]),
    ("whole-numbers-as-fixed-ones", "lower", [('PLACES = {"int": "i_places"', 'PLACES = {"int": "x_places"')],
     ["Say 7 to 2 decimals."]),
    ("float-items-as-whole-numbers", "c99", [
        ('self.from_slot(self.low_type(items)[1], "%s.v[%s - 1]" % (items, k))',
         'self.from_slot("int", "%s.v[%s - 1]" % (items, k))')],
     [FLOATS, "Let xs be the list 1.5.", "For each x in xs, say x."]),
    ("float-items-as-whole-numbers", "rust", [
        ('self.from_slot(self.types[items][1], "%s[(%s - 1) as usize]" % (items, k))',
         '(self.from_slot("int", "%s[(%s - 1) as usize]" % (items, k)) + (" as f64" if self.types[items][1] == "float" '
         'else ""))')],
     [FLOATS, "Let xs be the list 1.5.", "For each x in xs, say x."]),
    ("whole-numbers-lose-their-minus", "rt-c99",
     [("orl__fmt_places(buf, a < 0, orl__mag(a), 0, n)", "orl__fmt_places(buf, 0, orl__mag(a), 0, n)")],
     ["Say -7 to 2 decimals."]),
    ("fixed-numbers-lose-their-minus", "rt-c99",
     [("orl__ratio_places(buf, a < 0, u >> 32", "orl__ratio_places(buf, 0, u >> 32")], ["Say -1.25 to 1 decimals."]),
    ("quotients-lose-their-minus", "rt-c99",
     [("orl__ratio_places(buf, (a < 0) != (b < 0), u / d", "orl__ratio_places(buf, 0, u / d")],
     ["Say -1 divided by 8 to 2 decimals."]),
    ("a-carry-forgotten", "rt-c99", [
        ("if (rem >= d - rem) q += 1;\n    if (q == ten) { q = 0; ip += 1; }",
         "if (rem >= d - rem) q += 1;\n    if (q == ten) { q = 0; }")],
     ["Say 0.999 to 2 decimals."]),
    ("a-float's-carry-forgotten", "rt-c99", [
        ("((lo >> (s - 1)) & 1u);\n    if (q == ten) { q = 0; ip += 1; }",
         "((lo >> (s - 1)) & 1u);\n    if (q == ten) { q = 0; }")],
     [FLOATS, "Say 0.999 to 2 decimals."]),
    ("an-infinity-printed", "rt-c99",
     [("orl_refuse(ORL_NOT_FINITE, c);\n    return orl__t_own(buf, orl__float_places",
       "(void)c;\n    return orl__t_own(buf, orl__float_places")], HUGE),
    ("whole-numbers-lose-their-minus", "rt-rust",
     [("orl_ratio_places(a < 0, a.unsigned_abs(), 0, 1, n", "orl_ratio_places(false, a.unsigned_abs(), 0, 1, n")],
     ["Say -7 to 2 decimals."]),
    ("quotients-lose-their-minus", "rt-rust",
     [("orl_ratio_places((a < 0) != (b < 0), m / d", "orl_ratio_places(false, m / d")],
     ["Say -1 divided by 8 to 2 decimals."]),
    ("fixed-numbers-lose-their-minus", "rt-python",
     [("def x_places(self, a, n, c): return Rt._places(a < 0,",
       "def x_places(self, a, n, c): return Rt._places(False,")],
     ["Say -1.25 to 1 decimals."]),
    ("whole-numbers-lose-their-minus", "rt-python",
     [("def i_places(self, a, n, c): return Rt._places(a < 0,",
       "def i_places(self, a, n, c): return Rt._places(False,")],
     ["Say -7 to 2 decimals."]),
    # SPEC §19: rows and the characters of a text
    ("rows-count-once", "lower", [("if len(set(costs)) > 1 else None", "if False else None")],
     ["For each n of the rows (1), (-1), say n."]),
    ("a-row's-minus-uncounted", "lower",
     [("costs = [len(row) + sum(ops for _, ops in row) for row in table]", "costs = [len(row) for row in table]")],
     ["For each n of the rows (-1), say n."]),
    ("the-text-as-it-becomes", "c99", [
        ('self.w(d, "%s = orl_t_keep(%s);" % (ins[1], self.var(ins[2])))',
         'self.w(d, "%s = %s;" % (ins[1], self.var(ins[2])))')],
     ['Let t be "abc".', "For each c in t, do the following.", ['Set t to c followed by "xy".', "Say c."]]),
    ("a-character-is-a-byte", "rt-c99",
     [("    while (e < t.n && (t.p[e] & 0xC0u) == 0x80u) ++e;\n", "")], EURO),
    ("a-character-has-two-bytes-at-most", "rt-c99",
     [("while (e < t.n && (t.p[e] & 0xC0u) == 0x80u) ++e;", "if (e < t.n && (t.p[e] & 0xC0u) == 0x80u) ++e;")], EURO),
    ("the-length-in-bytes", "rt-c99", [("n += (t.p[i] & 0xC0u) != 0x80u;", "n += t.p[i] != 0;")], LONG),
    ("a-character-past-the-text", "rt-c99", [("== 0x80u) ++e;", "== 0x80u) ++e;\n    if (e == t.n) ++e;")],
     ['Let t be "é".', "For each c in t, say c."]),
    ("item-0-is-the-first", "rt-c99", [("    if (k >= 1 && k <= (int64_t)t.n) {", "    if (k < 1) k = 1;\n    {")],
     ['Let t be "abc".', "Say item 0 of t."]),
    ("a-character-is-a-byte", "rt-rust",
     [("while e < t.len() && (t[e] & 0xC0) == 0x80 {", "while e < t.len() && t[e] == 0 {")], EURO),
    ("the-length-in-bytes", "rt-rust",
     [("t.iter().filter(|b| (**b & 0xC0) != 0x80).count() as i64", "t.len() as i64")], LONG),
    ("item-counts-bytes", "rt-rust",
     [("t.iter().enumerate().filter(|(_, b)| (**b & 0xC0) != 0x80).map(", "t.iter().enumerate().map(")],
     ['Let t be "€5".', "Say item 2 of t."]),
    ("the-length-in-bytes", "rt-python", [('return len(t.decode("utf-8"))', "return len(t)")], LONG),
    ("three-bytes-at-most", "rt-python", [(" + (t[k - 1] >= 0xF0)", "")], ['Let t be "😀".', "For each c in t, say c."]),
]


def law_text(lines):
    """The clauses with their numbers; a list in the list holds the children of the clause before it."""
    out, k = [], 0
    for x in lines:
        if isinstance(x, list):
            out += ["§%d.%d %s" % (k, j + 1, y) for j, y in enumerate(x)]
        else:
            k += 1
            out.append("§%d %s" % (k, x))
    return ("\n".join(out) + "\n").encode("utf-8")


@contextlib.contextmanager
def faulty(where, edits):
    """The generated programs with the fault in, and no file of the repository changed."""
    from orlog import arbiter, gen_py
    from plants import planted
    if where == "lower":
        put = [(globals(), "Lowered", planted("src/orlog/lower.py", edits).Lowered)]
    elif not where.startswith("rt-"):
        name = {"c99": "gen_c", "rust": "gen_rs"}[where]
        put = [(vars(arbiter), name, planted("src/orlog/%s.py" % name, edits))]
    else:
        path = {"rt-c99": C_RT, "rt-rust": RS_RT, "rt-python": os.path.join(gen_py.HERE, "rt_py.py")}[where]
        with open(path, encoding="utf-8", newline="") as fh:
            text = fh.read()
        for old, new in edits:
            if text.count(old) != 1:
                raise AssertionError("plant on %s: its text occurs %d times, not once: %r" % (
                    where, text.count(old), old))
            text = text.replace(old, new)
        tmp = tempfile.mkdtemp(prefix="orlog-fault-")
        new = os.path.join(tmp, os.path.basename(path))
        with open(new, "w", encoding="utf-8", newline="") as fh:
            fh.write(text)
        put = ([(vars(gen_py), "HERE", tmp)] if where == "rt-python" else
               [(space, "C_RT" if where == "rt-c99" else "RS_RT", new) for space in (vars(arbiter), globals())])
    kept = [(space, name, space[name]) for space, name, _ in put]
    try:
        for space, name, value in put:
            space[name] = value
        yield
    finally:
        for space, name, value in kept:
            space[name] = value
        if where.startswith("rt-"):
            shutil.rmtree(tmp, ignore_errors=True)


def witnesses():
    """The laws of FAULTS, each once."""
    return sorted({law_text(x[3]) for x in FAULTS})


def plants(on, cc=CC):
    """(name, what its law does under the fault, or nothing) for each fault that one of these backends can have."""
    for name, where, edits, law in FAULTS:
        backend = "python" if where == "lower" else where.split("-")[-1]
        if backend not in on:
            continue
        with faulty(where, edits):
            bad = hold([(name, law_text(law))], [backend], 1, cc)[4]
        yield "%s-%s" % (where, name), bad[0][2] if bad else ""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--n", type=int, default=400)
    ap.add_argument("--seed", default="1")
    ap.add_argument("--batch", type=int, default=60)
    ap.add_argument("--on", default="c99,rust,python")
    ap.add_argument("--probes")
    ap.add_argument("--plant", action="store_true")
    a = ap.parse_args()
    if a.plant:
        bad = hold([("witness %d" % k, x) for k, x in enumerate(witnesses())], a.on.split(","), a.batch)[4]
        print("%d laws without a fault: %d differ" % (len(witnesses()), len(bad)))
        said = list(plants(a.on.split(",")))
        for name, what in said:
            print("plant %s: %s -- %s" % (name, "CAUGHT" if what else "SURVIVED", what or "no difference"))
        caught = sum(bool(what) for _, what in said)
        print("PLANTS %d of %d CAUGHT" % (caught, len(said)))
        return 0 if caught == len(said) > 0 and not bad else 1
    texts = probe_texts(a.probes) if a.probes else random_texts(a.n, a.seed)
    ran, ends, refused, over, bad = hold(texts, a.on.split(","), a.batch)
    for name, backend, what, raw in bad:
        path = os.path.join(ROOT, "work", "backends-many", re.sub(r"[^\w.-]+", "-", name) + ".orl")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as fh:
            fh.write(raw)
        print("DIFFERS %s on %s: %s" % (name, backend, what))
    print("BACKENDS MANY: %d laws (%s) on [%s], %d refused when compiling, %d over the budget: %d differ" % (
        ran, ", ".join("%s %d" % x for x in sorted(ends.items(), key=lambda x: (-x[1], x[0]))), a.on, refused, over,
        len(bad)))
    return 1 if bad or not ran else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""The new forms of SPEC §18 against the old language: random programs, each written twice.

§18 says of most of its forms what they equal in the language of before:

  loop       18.1 item 2   "does what the loop does whose block holds S alone"; 18.2 item 1 says it of `in` too
  in         18.2 items 2, 4   a loop over the places of a copy of the list, with a Let of the item
  sum        18.3 item 3   "what a loop gives that begins with 0 and increases by each item"
  cases      18.4 item 2   an If chain that sets the variable
  call       18.6 item 5   "the call of today with a Let of each name before the body"; here the names stand above
                           the To and are Set before a call without values, for the body cannot see a later Let
  rule       18.8 item 5   a rule without a value that reads a variable, set just before

Each pair must print the same, end the same (the code of a refusal too), leave the same events once the clause and
variable numbers are matched, and differ in operations by exactly what the two texts differ in: the working stands at
each writer. Both texts are run by the twin, so this shows that the new code agrees with the old code; that the old
code is right was the work of rounds 1 to 4.

usage: python same5.py [--n COUNT]      (COUNT pairs of each sort, default 1500)
Exit status 0 when no pair differs, else 1. Ends by itself.
"""
import importlib.util
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("orlog_twin", os.path.join(HERE, "twin.py"))
twin = importlib.util.module_from_spec(spec)
spec.loader.exec_module(twin)
LAW = "0" * 64


# ---------------------------------------------------------------- random expressions of a wanted type
class Gen(object):
    """vars: name -> type (I, X, B, T, LI, LX). Values stay small, with zeros and the largest number among them, so
    that some programs refuse."""

    def __init__(self, rng, vars_):
        self.r = rng
        self.v = dict(vars_)

    def names(self, t):
        return [n for n, u in self.v.items() if u == t]

    def lit(self, t):
        r = self.r
        if t == "I":
            return str(r.choice((0, 1, 2, 3, 4, 5, 7, 10, 12)) if r.random() < 0.97 else 9223372036854775807)
        if t == "X":
            return r.choice(("0.0", "0.5", "1.0", "1.5", "2.25", "3.1", "10.0"))
        if t == "B":
            return r.choice(("true", "false"))
        return '"%s"' % r.choice(("", "a", "b c", "x, y"))

    def atom(self, t):
        ns = self.names(t)
        if ns and self.r.random() < 0.65:
            return self.r.choice(("", "the ")) + self.r.choice(ns)
        return self.lit(t)

    def e(self, t, d=2):
        """An expression of type t that may stand as an operand: an atom, or something in parentheses."""
        r = self.r
        if d == 0 or r.random() < 0.3:
            return self.atom(t)
        if t in ("I", "X"):
            k = r.randrange(8)
            a, b = self.e(t, d - 1), self.e(t if r.random() < 0.8 or t == "I" else "I", d - 1)
            if k < 5:
                return "(%s %s %s)" % (a, r.choice(("plus", "minus", "times", "times", "divided by")), b)
            if k == 5:
                return "(the %s of %s and %s)" % (r.choice(("larger", "smaller", "sum", "product")), a, b)
            if k == 6 and t == "I":
                ls = self.names("LI") + self.names("LX")
                if ls:
                    return "(the length of %s)" % r.choice(ls)
            if k == 7 or t == "X":
                ls = self.names("L" + t)
                if ls:
                    return "(item %s of %s)" % (r.choice(("1", "2", "1", self.e("I", 0))), r.choice(ls))
            return "(-%s)" % a
        if t == "B":
            k = r.randrange(5)
            if k == 0:
                return "(%s is %s)" % (self.e("I", d - 1), r.choice(("even", "zero", "positive")))
            if k == 1:
                return "(%s %s %s)" % (self.e("B", d - 1), r.choice(("and", "or")), self.e("B", d - 1))
            if k == 2:
                return "(not %s)" % self.e("B", d - 1)
            u = r.choice(("I", "X"))
            return "(%s %s %s)" % (self.e(u, d - 1), r.choice(("is less than", "is at least", "is", "is not")), self.e(u, d - 1))
        return "(%s followed by %s)" % (self.e(r.choice(("T", "I", "X", "B")), d - 1), self.e(r.choice(("T", "I", "X")), d - 1))


def bare(x):
    """Outer parentheses are sometimes left off, where a whole expression may stand."""
    return x[1:-1] if x.startswith("(") and x.endswith(")") and x.count("(") == 1 else x


# ---------------------------------------------------------------- the two runs of a pair
def run(lines):
    text = "".join("%s %s.\n" % p for p in lines)
    try:
        prog = twin.compile_text(text, LAW)
    except twin.CompileRefusal as e:
        return {"text": text, "refused": e.code}
    rt, status = twin.execute(prog, LAW, tracing=True)
    events = []
    for line in rt.trace:
        n, kind, clause, payload, head = line.split(" ")
        events.append((kind, int(clause), "" if payload == "-" else payload))
    parts = status.split(" ")
    return {"text": text, "code": parts[1] if len(parts) > 1 else "COMPLETED", "clause": int(parts[2]) if len(parts) > 2 else 0,
            "ops": rt.ops, "out": bytes(rt.out), "events": events}


def said(res):
    """What a run shows without its numbering: the events that no variable's or clause's number is in."""
    return [(k, p) for k, c, p in res["events"] if k in "SR"]


def values(events, clause, kind="A"):
    """The value encodings of the A events of one clause, without the variable's number."""
    return [p[8:] for k, c, p in events if k == kind and c == clause]


HEAD = [("§1", "Let n be 3"), ("§2", "Let xs be the list 4, 0, 2, 5"), ("§3", "Let ys be the list 0.5, 2.0, 1.25"),
        ("§4", "Let ok be true"), ("§5", 'Let w be "w"'), ("§6", "Let f be 1.5"), ("§7", "Let none be a list of 0 copies of 1")]
VARS = {"n": "I", "xs": "LI", "ys": "LX", "ok": "B", "w": "T", "f": "X", "none": "LI"}


def lists_of(rng):
    return rng.choice(("xs", "ys", "xs", "none"))


def inline(rng, g):
    """A statement that may stand as S and in a block alike."""
    k = rng.randrange(7)
    if k == 0:
        return "say " + bare(g.e(rng.choice(("I", "X", "T", "B"))))
    if k == 1:
        return "let z be " + bare(g.e(rng.choice(("I", "X", "T"))))
    if k == 2:
        return "append %s to xs" % bare(g.e("I", 1))
    if k == 3:
        return "it must hold that " + bare(g.e("B"))
    if k == 4:
        return "%s n by %s" % (rng.choice(("increase", "decrease")), bare(g.e("I", 1)))
    if k == 5:
        return "set f to " + bare(g.e(rng.choice(("X", "I")), 1))
    return rng.choice(("remove the last item of xs", "set item 1 of xs to " + bare(g.e("I", 1)), "say x"))


# ---------------------------------------------------------------- the six sorts; each returns a fault or None
def pair_loop(rng):
    """S against a block that holds S alone. Same operations; the block's clause is one number more, and what stands
    behind it moves by one."""
    g = Gen(rng, VARS)
    if rng.random() < 0.5:
        head = "For each x from %s to %s" % (g.e("I", 1), g.e("I", 1).replace("9223372036854775807", "4"))
        g.v["x"] = "I"
    else:
        src = lists_of(rng)
        head = "For each x in %s" % src
        g.v["x"] = VARS[src][1]
    s = inline(rng, g)
    new = run(HEAD + [("§8", head + ", " + s), ("§9", "Say n")])
    old = run(HEAD + [("§8", head + ", do the following"), ("§8.1", s[0].upper() + s[1:]), ("§9", "Say n")])
    if "refused" in new or "refused" in old:
        return new, old, None if new.get("refused") == old.get("refused") else "refusals"
    moved = [(k, c if c <= 8 else c - 1, p) for k, c, p in old["events"]]
    if (new["events"], new["ops"], new["out"], new["code"]) != (moved, old["ops"], old["out"], old["code"]):
        return new, old, "events, operations or output"
    return new, old, None


def pair_in(rng):
    """new: 1 + a turn (1 + body). old: Let 1, For 1, length 1, a turn (1, Let 1, item 1, body): 2 more and 2 a turn."""
    g = Gen(rng, VARS)
    src = lists_of(rng)
    g.v["x"] = VARS[src][1]
    body = [inline(rng, g) for _ in range(rng.randrange(1, 3))]
    if sum(b.startswith("let z") for b in body) > 1:
        body = body[:1]
    cap = [b[0].upper() + b[1:] for b in body]
    new = run(HEAD + [("§8", "For each x in %s, do the following" % src)] + [("§8.%d" % (i + 1), b) for i, b in enumerate(cap)] + [("§9", "Say n")])
    old = run(HEAD + [("§8", "Let kept be %s" % src), ("§9", "For each k from 1 to the length of kept, do the following"),
                      ("§9.1", "Let x be item k of kept")] + [("§9.%d" % (i + 2), b) for i, b in enumerate(cap)] + [("§10", "Say n")])
    if "refused" in new or "refused" in old:
        return new, old, None if new.get("refused") == old.get("refused") else "refusals"
    turns = len(values(new["events"], 8))
    if values(new["events"], 8) != values(old["events"], 10):
        return new, old, "the items"
    if said(new) != said(old) or new["code"] != old["code"]:
        return new, old, "output or end"
    if old["ops"] - new["ops"] != 2 + 2 * turns:
        return new, old, "operations: %d turns" % turns
    return new, old, None


def pair_sum(rng):
    """new: Let 1, sum 1, 1 an item. old: Let 1, For 1, length 1, an item (1, Increase 1, item 1, its sum 1)."""
    t = rng.choice("IXF")
    k = rng.randrange(0, 6)
    if t == "I":
        items = [str(rng.choice((0, 1, 5, 9223372036854775807, 9223372036854775806, 4611686018427387904))) for _ in range(k)]
    elif t == "X":
        items = [rng.choice(("0.1", "2.5", "2147483647.5", "1073741824.0", "0.0000000001")) for _ in range(k)]
    else:
        items = [rng.choice(("0.1", "0.2", "9007199254740992.0", "1.0", "0.0", "179769313486231570000000000000000000000.0")) for _ in range(k)]
    items = [("-" if rng.random() < 0.3 else "") + x for x in items]
    lst = "the list " + ", ".join(items) if items else "a list of 0 copies of %s" % ("1" if t == "I" else "1.0")
    zero = "0" if t == "I" else "0.0"
    first = [("§1", "Decimals are floats" if t == "F" else "Decimals are fixed"), ("§2", "Let vs be " + lst)]
    new = run(first + [("§3", "Let s be the sum of the items of vs"), ("§4", "Say s")])
    old = run(first + [("§3", "Let s be " + zero), ("§4", "For each k from 1 to the length of vs, do the following"),
                       ("§4.1", "Increase s by item k of vs"), ("§5", "Say s")])
    if (new["out"], new["code"]) != (old["out"], old["code"]):
        return new, old, "output or end"
    begun = len(values(old["events"], 4))               # the turns that were begun: the items that were reached
    if old["ops"] - new["ops"] != 1 + 3 * begun:
        return new, old, "operations: %d items" % begun
    return new, old, None


def pair_cases(rng):
    """new: Let 1, then 1 and the condition for each asked, then the value. old: Let 1, the same, then Set 1 and the
    value; so one more, unless a condition refuses, for then no Set is reached."""
    g = Gen(rng, VARS)
    t = rng.choice(("I", "X", "T", "B"))
    n = rng.randrange(1, 4)
    parts = [(bare(g.e(t)), bare(g.e("B"))) for _ in range(n)]
    last = bare(g.e(t))
    form = rng.choice(("Let", "Set")) if t in ("I", "X") else "Let"
    name = {"I": "n", "X": "f"}[t] if form == "Set" else "z"
    cases = ", ".join("%s if %s" % p for p in parts)
    new = run(HEAD + [("§8", "%s %s %s %s, otherwise %s" % (form, name, "to" if form == "Set" else "be", cases, last)), ("§9", "Say " + name)])
    start = [] if form == "Set" else [("§8", "Let z be " + {"I": "0", "X": "0.0", "T": '""', "B": "true"}[t])]
    k = 8 + len(start)
    chain = []
    for i, (a, c) in enumerate(parts):
        chain += [("§%d" % (k + i), ("If %s, do the following" if i == 0 else "Otherwise, if %s, do the following") % c),
                  ("§%d.1" % (k + i), "Set %s to %s" % (name, a))]
    chain += [("§%d" % (k + n), "Otherwise, do the following"), ("§%d.1" % (k + n), "Set %s to %s" % (name, last)), ("§%d" % (k + n + 1), "Say " + name)]
    old = run(HEAD + start + chain)
    if "refused" in new or "refused" in old:
        return new, old, None if new.get("refused") == old.get("refused") else "refusals"
    if (new["out"], new["code"]) != (old["out"], old["code"]):
        return new, old, "output or end"
    in_condition = old["code"] != "COMPLETED" and "do the following" in old["text"].split("\n")[old["clause"] - 1]
    # Let: 1 for the variable's first Let, and 1 for the Set. Set: the Set itself stands in both.
    want = (1 if form == "Let" else 0) - (1 if in_condition else 0)
    if old["ops"] - new["ops"] != want:
        return new, old, "operations: %d, not %d" % (old["ops"] - new["ops"], want)
    a = [p[8:] for q, c, p in new["events"] if q == "A" and c == 8]
    b = [p[8:] for q, c, p in old["events"] if q == "A" and c > 7][len(start):]
    return new, old, None if a == b else "the value stored"


KIND_WORDS = {"I": ("", "integer "), "X": ("fixed ",), "B": ("truth value ",), "T": ("text ",)}
ZEROS = {"I": "0", "X": "0.0", "B": "true", "T": '""'}


def pair_call(rng):
    """new: the call 1, a value 1 and its own, the body. old: a Let for each name, a Set for each value (1 and its own),
    Perform 1, the body: as many more as there are values; one less where a value refuses, for no Perform is reached."""
    outer = Gen(rng, VARS)
    kinds = [rng.choice("IXBTI") for _ in range(rng.randrange(1, 5))]
    names = ["a%d" % i for i in range(len(kinds))]
    inner = Gen(rng, dict(VARS, **dict(zip(names, kinds))))
    body = [inline(rng, inner).replace("say x", "say a0") for _ in range(2)]
    if sum(b.startswith("let z") for b in body) > 1:
        body = body[:1]
    cap = [b[0].upper() + b[1:] for b in body]
    given = []
    for t in kinds:
        u = "I" if t == "X" and rng.random() < 0.4 else t           # a whole number is promoted
        x = outer.e(u)
        given.append(x if u == "B" else bare(x))
    group = ["N" if t in "IX" else t for t in kinds]
    handed = [("%s: " % a if group.count(q) > 1 or rng.random() < 0.3 else "") + x for a, q, x in zip(names, group, given)]

    def joined(xs):
        return xs[0] if len(xs) == 1 else ", ".join(xs[:-1]) + rng.choice((" and ", ", ")) + xs[-1]
    head = joined([rng.choice(("", "the ")) + rng.choice(KIND_WORDS[t]) + a for a, t in zip(names, kinds)])
    new = run(HEAD + [("§8", "To work with %s, do the following" % head)] + [("§8.%d" % (i + 1), b) for i, b in enumerate(cap)] +
              [("§9", rng.choice(("Work", "Perform work")) + " with " + joined(handed)), ("§10", "Say n")])
    m = len(names)
    old = run(HEAD + [("§%d" % (8 + i), "Let %s be %s" % (a, ZEROS[t])) for i, (a, t) in enumerate(zip(names, kinds))] +
              [("§%d" % (8 + m), "To work, do the following")] + [("§%d.%d" % (8 + m, i + 1), b) for i, b in enumerate(cap)] +
              [("§%d" % (9 + m + i), "Set %s to %s" % (a, x)) for i, (a, x) in enumerate(zip(names, given))] +
              [("§%d" % (9 + 2 * m), "Perform work"), ("§%d" % (10 + 2 * m), "Say n")])
    if "refused" in new or "refused" in old:
        return new, old, None if new.get("refused") == old.get("refused") else "refusals"
    if (new["out"], new["code"]) != (old["out"], old["code"]):
        return new, old, "output or end"
    b = len(cap)
    call = 9 + b                                        # its clause: 7 above, the To, its body, the call
    first_set = 8 + m + b + 1
    in_value = old["code"] != "COMPLETED" and first_set <= old["clause"] < first_set + m
    if in_value and new["clause"] != call:
        return new, old, "the clause of a value's refusal"
    if old["ops"] - new["ops"] != m - (1 if in_value else 0):
        return new, old, "operations"
    stored = [p[8:] for k, c, p in old["events"] if k == "A" and first_set <= c < first_set + m]
    if values(new["events"], call) != stored:
        return new, old, "the values stored"
    return new, old, None


def pair_rule(rng):
    """new: Say 1, the value's own, the use as in §6. old: Let 1, Set 1 and the value's own, Say 1, the use: 2 more; 1 more
    where the value refuses, for no Say is reached."""
    t = rng.choice("IXTB")
    outer = Gen(rng, VARS)
    inner = Gen(rng, dict(VARS, p=t))
    res = rng.choice(("I", "X", "T"))
    k = rng.randrange(1, 4)
    defs = []
    for i in range(k):
        d = bare(inner.e(res))
        u = rng.random()
        proviso = "" if u < 0.4 else ", provided that " + bare(inner.e("B")) if u < 0.8 else ", unless " + bare(inner.e("B"))
        over = "" if i == 0 or rng.random() < 0.5 else "Notwithstanding §%d, define" % rng.randrange(8, 8 + i)
        defs.append((over or "Define", d, proviso, "p" if rng.random() < 0.7 else "q%d" % i))
    u = "I" if t == "X" and rng.random() < 0.4 else t
    x = outer.e(u)
    word = rng.choice(KIND_WORDS[t])

    def renamed(s, name):                               # the names of the Defines may differ (18.8 item 1)
        out, quoted = [], False
        for piece in s.split('"'):
            out.append(piece if quoted else " ".join(name if w == "p" else w for w in
                                                     piece.replace("(", "( ").replace(")", " )").replace("-", "- ").split(" ")))
            quoted = not quoted
        return '"'.join(out).replace("( ", "(").replace(" )", ")").replace("- ", "-")
    new = run(HEAD + [("§%d" % (8 + i), "%s r of %s%s as %s%s" % (o, word, q, renamed(d, q), renamed(pr, q)))
                      for i, (o, d, pr, q) in enumerate(defs)] + [("§%d" % (8 + k), "Say the r of %s" % x)])
    old = run(HEAD + [("§8", "Let p be " + ZEROS[t])] +
              [("§%d" % (9 + i), "%s r as %s%s" % (next_ref(o), d, pr)) for i, (o, d, pr, q) in enumerate(defs)] +
              [("§%d" % (9 + k), "Set p to " + bare(x)), ("§%d" % (10 + k), "Say the r")])
    if "refused" in new or "refused" in old:
        return new, old, None if new.get("refused") == old.get("refused") else "refusals"
    if (new["out"], new["code"]) != (old["out"], old["code"]):
        return new, old, "output or end"
    in_value = old["code"] != "COMPLETED" and old["clause"] == 9 + k
    if old["ops"] - new["ops"] != (1 if in_value else 2):
        return new, old, "operations"
    if len(old["events"]) - len(new["events"]) != (1 if in_value else 2):
        return new, old, "a use leaves an event"
    return new, old, None


def next_ref(o):
    """`Notwithstanding §k, define` where every Define stands one clause later."""
    if "§" not in o:
        return o
    k = int(o.split("§")[1].split(",")[0])
    return "Notwithstanding §%d, define" % (k + 1)


SORTS = [("loop", pair_loop), ("in", pair_in), ("sum", pair_sum), ("cases", pair_cases), ("call", pair_call), ("rule", pair_rule)]


def main(argv):
    count = int(argv[argv.index("--n") + 1]) if "--n" in argv else 1500
    bad = 0
    for sort, fn in SORTS:
        rng = random.Random("round 5 " + sort)
        ends = {}
        differ = 0
        for _ in range(count):
            new, old, fault = fn(rng)
            key = "refused " + new["refused"] if "refused" in new else new["code"]
            ends[key] = ends.get(key, 0) + 1
            if fault:
                differ += 1
                if differ <= 2:
                    print("DIFFERS (%s): %s\n%s---\n%s%s\n%s" % (sort, fault, new["text"], old["text"],
                          dict((k, v) for k, v in new.items() if k != "text"), dict((k, v) for k, v in old.items() if k != "text")))
        bad += differ
        runs = sum(v for k, v in ends.items() if not k.startswith("refused"))
        stopped = runs - ends.get("COMPLETED", 0)
        print("%-6s %5d pairs, %d differ; %d ran to the end, %d stopped (%s), %d refused when compiling (%s)" % (
            sort, count, differ, ends.get("COMPLETED", 0), stopped,
            ", ".join(sorted(k for k in ends if not k.startswith("refused") and k != "COMPLETED")) or "-", count - runs,
            ", ".join(sorted(k[8:] for k in ends if k.startswith("refused"))) or "-"))
    print("%d pairs, %d differ" % (count * len(SORTS), bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

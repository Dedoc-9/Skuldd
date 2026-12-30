#!/usr/bin/env python3
"""SPEC §18's and §19's forms against the older language, in the reference: random programs, each written twice.

The random laws and the probes hold the reference to the twin. Both were written from one page, so a fault that the page
leads both into would not show there. Here one implementation is held to itself: what the page says a form is worth, in
sentences that are older than the form (metamorphic testing; compiler testing calls the same need by that name).

Six sorts are twin/same5.py's, whose author never read this code; that script runs them in the twin. Here they run in
the reference, with its rules unchanged: one output, one end, the events that belong together, and a difference in
operations that the page gives. Three are new here: `places`, a number with N decimals beside its digits worked out one
by one with the whole-number quotient and remainder; `rows`, a loop over rows beside a call for each row; and `chars`, a
text read by its characters beside the characters that it was put together from.

usage: python -B tests/said_twice.py [--n COUNT] [--seed S]      (COUNT pairs of each sort, default 1500)
Exit status 0 when no pair differs, else 1.
"""
import argparse
import importlib.util
import os
import random
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "src"))
from orlog import front as FRONT        # noqa: E402
from orlog.interp import Interp         # noqa: E402

BUDGET = 100000     # counted operations: now and then a pair loops from near the least whole number, and never ends


def run(lines):
    """twin/same5.py's run(), by the reference: the front end is looked up when called, so that a plant is seen."""
    text = "".join("%s %s.\n" % p for p in lines)
    comp = FRONT.compile_bytes(text.encode("utf-8"))
    if not comp.ok:
        return {"text": text, "refused": comp.error.code}
    it = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal, trace=True, budget=BUDGET).run()
    events = []
    for line in it.trace:
        _, kind, clause, payload, _ = line.split(" ")
        events.append((kind, int(clause), "" if payload == "-" else payload))
    parts = it.status.split(" ")
    return {"text": text, "code": parts[1] if len(parts) > 1 else "COMPLETED",
            "clause": int(parts[2]) if len(parts) > 2 else 0, "ops": it.ops, "out": bytes(it.out), "events": events}


def pair_places(rng):
    """`E to N decimals` (§18.5 items 4 to 7) beside its digits from `the quotient of` and `modulo`: a half away from
    zero, no minus sign before a zero. E is a division of whole numbers, or the same value stored as Fix or Float."""
    n, kind = rng.randrange(1, 10), rng.choice(("whole", "fix", "float"))
    a = rng.choice((rng.randrange(-30, 31), rng.randrange(-5000, 5001), rng.randrange(-2 * 10 ** 9, 2 * 10 ** 9)))
    if kind == "whole":
        b = rng.choice((0, 1, 2, 3, 7, 8, 40, 125, 2000, 2 * 10 ** n)) * rng.choice((1, 1, 1, -1))
        e = "a divided by b"
    else:                                               # a power of two below: the stored value is a / b exactly
        b = 2 ** rng.randrange(0, 21)
        e = "(a as a %s) divided by %d.0" % ("fixed" if kind == "fix" else "float", b)
    head = [("§1", "Decimals are " + ("floats" if kind == "float" else "fixed")), ("§2", "Let a be %d" % a),
            ("§3", "Let b be %d" % b)]
    new = run(head + [("§4", "Say %s to %d decimals" % (e, n))])
    old = run(head + [
        ("§4", "Let scale be %d" % 10 ** n),
        ("§5", "Let q be the quotient of 2 times the absolute value of a times scale plus the absolute value of b "
               "by 2 times the absolute value of b"),
        ("§6", 'Let t be ""'),
        ("§7", 'If q is greater than 0 and (a is less than 0) is not (b is less than 0), set t to "-"'),
        ("§8", 'Set t to t followed by the quotient of q by scale followed by "."'),
        ("§9", "For each k from 1 to %d, do the following" % n),
        ("§9.1", "Set scale to the quotient of scale by 10"),
        ("§9.2", "Set t to t followed by ((the quotient of q by scale) modulo 10)"),
        ("§10", "Say t")])
    if "refused" in new or "refused" in old:
        return new, old, "refused when compiling"
    if (new["out"], new["code"]) != (old["out"], old["code"]):
        return new, old, "output or end"
    return new, old, None


CHARS = ("a", "Z", " ", '""', "\\", "0", "é", "¢", "ǫ", "€", "\u0301", "\uffee", "😀", "\U00020000")  # 1 to 4 bytes


def handed_over(new, old, extra):
    """What differs between a loop and the calls that hand over the same values, all of them behind the body: the
    output, the end, the values stored, or a difference in operations that is not `extra`."""
    if "refused" in new or "refused" in old:
        return None if new.get("refused") == old.get("refused") else "refusals"
    if (new["out"], new["code"]) != (old["out"], old["code"]):
        return "output or end"
    if new["ops"] - old["ops"] != extra:
        return "operations"
    stored = [[(k, p) for k, _, p in res["events"] if k in "ASC"] for res in (new, old)]
    return None if stored[0] == stored[1] else "the values stored"


def pair_rows(rng):
    """A loop over rows (§19.1): 1, and for each value 1 and its own. The calls: 1 each, and the same for the values."""
    n, count = rng.randrange(1, 4), rng.randrange(1, 6)
    kinds = [rng.choice(("integer", "fixed", "text", "truth value")) for _ in range(n)]
    names = ["v%d" % k for k in range(n)]
    pool = {"integer": ("0", "7", "-7", "-  12", "9007199254740993"), "fixed": ("0.0", "0.25", "-1.5", "-0.1"),
            "text": ['"%s"' % "".join(rng.choice(CHARS) for _ in range(rng.randrange(4))) for _ in range(4)],
            "truth value": ("true", "false", "TRUE")}

    def row():
        return ", ".join("%s: %s" % (a, rng.choice(pool[t])) for a, t in zip(names, kinds))
    rows = [row() for _ in range(count)]
    body = ["Say %s" % ' followed by "|" followed by '.join(names), "Increase n by 1", "Say n"][:rng.randrange(1, 4)]
    head = ", ".join(names[:-1]) + " and " + names[-1] if n > 1 else names[0]
    listed = "(" + "), (".join(rows[:-1]) + ") and (" + rows[-1] + ")" if count > 1 else "(%s)" % rows[0]
    new = run([("§1", "Let n be 0"), ("§2", "For each %s of the rows %s, do the following" % (head, listed))] +
              [("§2.%d" % (k + 1), b) for k, b in enumerate(body)])
    old = run([("§1", "Let n be 0"), ("§2", "To work with %s, do the following" % ", ".join(
        "%s %s" % x for x in zip(kinds, names)))] + [("§2.%d" % (k + 1), b) for k, b in enumerate(body)] +
        [("§%d" % (3 + k), "Work with " + r) for k, r in enumerate(rows)])
    return new, old, handed_over(new, old, 1 - count)


def pair_chars(rng):
    """The characters of a text (§19.2). The loop: 1, and 1 for each. The calls: 1 each, and 1 for the value. Behind it
    `item k of u` and the length, 1 more each than what they have to be, written out; then one item too many."""
    chars = [rng.choice(CHARS) for _ in range(rng.randrange(9))]
    body = ["Say c", 'Set t to c followed by "!"', "Increase n by 1"]
    rng.shuffle(body)
    text, k = '"%s"' % "".join(chars), rng.randrange(1, 10)
    there = k <= len(chars)
    ends = [("Say item %d of u" % k, 'Say "%s"' % chars[k - 1])] if there else []
    ends += [("Say the length of u", "Say %d" % len(chars)), ("Say item %d of u" % (len(chars) + 1), None)]
    new = run([("§1", "Let n be 0"), ("§2", "Let t be " + text), ("§3", "Let u be t"),
               ("§4", "For each c in t, do the following")] + [("§4.%d" % (i + 1), b) for i, b in enumerate(body)] +
              [("§%d" % (5 + i), a) for i, (a, _) in enumerate(ends)])
    old = run([("§1", "Let n be 0"), ("§2", "Let t be " + text), ("§3", "Let u be t"),
               ("§4", "To work with text c, do the following")] + [("§4.%d" % (i + 1), b) for i, b in enumerate(body)] +
              [("§%d" % (5 + i), 'Work with "%s"' % c) for i, c in enumerate(chars)] +
              [("§%d" % (5 + len(chars) + i), b) for i, (_, b) in enumerate(ends) if b])
    if new.get("code") != "INDEX-OUT-OF-RANGE" or new["clause"] != 7 + len(ends):
        return new, old, "the item behind the last"
    new["code"] = "COMPLETED"
    return new, old, handed_over(new, old, 1 - len(chars) + sum(2 if b is None else 1 for _, b in ends))


def pairs(count, seed="round 5", sorts=None):
    """{sort: (pairs, of them run to their end, too long to judge, [(new text, old text, what differs)])}."""
    spec = importlib.util.spec_from_file_location("same5_in_reference", os.path.join(ROOT, "twin", "same5.py"))
    same5, limit = importlib.util.module_from_spec(spec), sys.getrecursionlimit()
    spec.loader.exec_module(same5)
    sys.setrecursionlimit(limit)        # the twin, which it loads, raises it for the whole process
    same5.run = run
    out = {}
    for sort, fn in same5.SORTS + [("places", pair_places), ("rows", pair_rows), ("chars", pair_chars)]:
        if sorts and sort not in sorts:
            continue
        rng, ended, long, bad = random.Random("%s %s" % (seed, sort)), 0, 0, []
        for _ in range(count):
            try:
                new, old, fault = fn(rng)
            except Exception as e:
                if type(e).__name__ != "HostStop":      # by its name: a planted module has a class of its own
                    raise
                long += 1
                continue
            ended += new.get("code") == "COMPLETED"
            if fault:
                bad.append((new["text"], old["text"], fault))
        out[sort] = count, ended, long, bad
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--n", type=int, default=1500)
    ap.add_argument("--seed", default="round 5")
    a = ap.parse_args()
    res = pairs(a.n, a.seed)
    for sort, (count, ended, long, bad) in res.items():
        print("%-6s %5d pairs, %d ran to the end, %d too long to judge, %d differ" % (sort, count, ended, long,
                                                                                      len(bad)))
        for new, old, fault in bad[:2]:
            print("DIFFERS (%s): %s\n%s---\n%s" % (sort, fault, new, old))
    differ = sum(len(bad) for *_, bad in res.values())
    print("said twice, in the reference: %d pairs, %d differ" % (a.n * len(res), differ))
    return 1 if differ else 0


if __name__ == "__main__":
    sys.exit(main())

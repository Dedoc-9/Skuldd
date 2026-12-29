#!/usr/bin/env python3
"""SPEC §18's forms against the older language, in the reference: random programs, each written twice.

The random laws and the probes hold the reference to the twin. Both were written from one page, so a fault that the page
leads both into would not show there. Here one implementation is held to itself: what the page says a form is worth, in
sentences that are older than the form (metamorphic testing; compiler testing calls the same need by that name).

Six sorts are twin/same5.py's, whose author never read this code; that script runs them in the twin. Here they run in
the reference, with its rules unchanged: one output, one end, the events that belong together, and a difference in
operations that the page gives. The seventh, `places`, is new here: a number with N decimals beside its digits worked
out one by one with the whole-number quotient and remainder.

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


def pairs(count, seed="round 5", sorts=None):
    """{sort: (pairs, of them run to their end, too long to judge, [(new text, old text, what differs)])}."""
    spec = importlib.util.spec_from_file_location("same5_in_reference", os.path.join(ROOT, "twin", "same5.py"))
    same5, limit = importlib.util.module_from_spec(spec), sys.getrecursionlimit()
    spec.loader.exec_module(same5)
    sys.setrecursionlimit(limit)        # the twin, which it loads, raises it for the whole process
    same5.run = run
    out = {}
    for sort, fn in same5.SORTS + [("places", pair_places)]:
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
        print("%-6s %5d pairs, %d ran to the end, %d too long to judge, %d differ" % (sort, count, ended, long, len(bad)))
        for new, old, fault in bad[:2]:
            print("DIFFERS (%s): %s\n%s---\n%s" % (sort, fault, new, old))
    differ = sum(len(bad) for *_, bad in res.values())
    print("said twice, in the reference: %d pairs, %d differ" % (a.n * len(res), differ))
    return 1 if differ else 0


if __name__ == "__main__":
    sys.exit(main())

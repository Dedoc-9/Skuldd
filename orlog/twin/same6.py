#!/usr/bin/env python3
"""The new forms of SPEC §19 against those of §18: random programs, each written twice (after same5.py).

  rows       19.1 item 7   a loop over rows does what a procedure with these names does that is called once for each row
                           (18.6 item 5): the same values stored in the same order, the same body. The loop counts 1
                           for itself, the calls 1 each. The variables have the same numbers in both texts.
  chars      19.2 item 7   a loop over a text against a loop over the places of a copy of it, with a Let of the item;
                           so `the length of T` and `item I of T` are asked too. And the characters are cut a second way,
                           at every byte that is no continuation byte of UTF-8, without decoding anything.

Both texts of a pair are run by the twin, so this shows that the new code agrees with the older code and with itself, and
nothing about the reading. It sees counts, events and refusals while running, not the order of refusals when compiling.

usage: python same6.py [--n COUNT]      (COUNT pairs of each sort, default 1500)
Exit status 0 when no pair differs, else 1. Ends by itself.
"""
import importlib.util
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("same5", os.path.join(HERE, "same5.py"))
same5 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(same5)
HEAD, VARS, run = same5.HEAD, same5.VARS, same5.run

LETTERS = ("a", "Z", " ", "5", "\u00e9", "\u00a2", "\u07ff", "\u0800", "\u0301", "\u20ac", "\u200d", "\uffee", "\U00010000", "\U0001f600",
           "\U0010fffd")
WORDS = {"I": "", "X": "fixed ", "B": "truth value ", "T": "text "}


def some_text(rng, longest=6):
    return "".join(rng.choice(LETTERS) for _ in range(rng.randrange(0, longest)))


def written(rng, t):
    if t == "I":
        return rng.choice(("", "", "-")) + str(rng.choice((0, 1, 2, 3, 7, 9223372036854775807)))
    if t == "X":
        return rng.choice(("", "", "-")) + rng.choice(("0.0", "0.5", "1.0", "2.25", "3.1", "2147483647.5"))
    if t == "B":
        return rng.choice(("true", "false"))
    return '"%s"' % some_text(rng)


def joined(rng, xs):
    """a, b and c; or commas alone. Never a comma before `and`."""
    return xs[0] if len(xs) == 1 else ", ".join(xs[:-1]) + rng.choice((" and ", ", ")) + xs[-1]


def body_of(rng, g, item, text=None):
    """One or two statements; one of them may change the text that the loop goes over."""
    body = [same5.inline(rng, g).replace("say x", "say " + item) for _ in range(rng.randrange(1, 3))]
    if sum(b.startswith("let z") for b in body) > 1:
        body = body[:1]
    if text and rng.random() < 0.4:
        body[0] = "set %s to %s" % (text, rng.choice(('""', "%s followed by %s" % (text, item), "%s followed by %s" % (item, text))))
    return body


def capital(s):
    return s[0].upper() + s[1:]


def pair_rows(rng):
    """new: the loop 1, then a row its values and the body. old: for each row the call 1, its values and the body. So where
    k rows were begun, the old text counts k - 1 more."""
    kinds = [rng.choice("IXBTI") for _ in range(rng.randrange(1, 5))]
    names = ["a%d" % i for i in range(len(kinds))]
    group = ["N" if t in "IX" else t for t in kinds]
    body = body_of(rng, same5.Gen(rng, dict(VARS, **dict(zip(names, kinds)))), "a0")
    rows = []
    for _ in range(rng.randrange(1, 5)):
        rows.append([("%s: " % a if group.count(q) > 1 or rng.random() < 0.3 else "") + written(rng, t) for a, q, t in zip(names, group, kinds)])
    head = "For each %s of the rows %s" % (joined(rng, names), joined(rng, ["(%s)" % ", ".join(r) for r in rows]))
    short = len(body) == 1 and rng.random() < 0.5                       # S, or a block
    if short:
        new = run(HEAD + [("§8", head + ", " + body[0]), ("§9", "Say n")])
    else:
        new = run(HEAD + [("§8", head + ", do the following")] + [("§8.%d" % (i + 1), capital(b)) for i, b in enumerate(body)] + [("§9", "Say n")])
    m, b = len(rows), len(body)
    old = run(HEAD + [("§8", "To work with %s, do the following" % ", ".join(WORDS[t] + a for a, t in zip(names, kinds)))] +
              [("§8.%d" % (i + 1), capital(x)) for i, x in enumerate(body)] +
              [("§%d" % (9 + i), "Work with " + ", ".join(r)) for i, r in enumerate(rows)] + [("§%d" % (9 + m), "Say n")])
    if "refused" in new or "refused" in old:
        return new, old, None if new.get("refused") == old.get("refused") else "refusals"

    def clause(c):                                      # the old text's clause in the new one
        if c < 8:
            return c
        if c <= 8 + b:                                  # the body's
            return 8 if short else c
        return 8 if c <= 8 + b + m else (9 if short else 9 + b)
    moved = [(k, clause(c), p) for k, c, p in old["events"]]
    if (new["events"], new["out"], new["code"], new["clause"]) != (moved, old["out"], old["code"], clause(old["clause"]) if old["clause"] else 0):
        return new, old, "events, output or end"
    begun = len(set(c for k, c, p in old["events"] if 8 + b < c <= 8 + b + m))      # each call stores at least one value
    if old["ops"] - new["ops"] != begun - 1:
        return new, old, "operations: %d rows" % begun
    return new, old, None


def cut(data):
    """The characters of UTF-8 bytes: each begins at a byte that is not 10xxxxxx."""
    starts = [i for i, x in enumerate(data) if x & 0xC0 != 0x80] + [len(data)]
    return [data[i:j] for i, j in zip(starts, starts[1:])]


def pair_chars(rng):
    """new: the loop 1, a character 1 and the body. old: Let 1, For 1, length 1, a turn (1, Let 1, item 1, body): 2 more, and
    2 a turn."""
    text = some_text(rng, 9)
    first = HEAD[:4] + [("§5", 'Let w be "%s"' % text)] + HEAD[5:]
    body = body_of(rng, same5.Gen(rng, dict(VARS, x="T")), "x", text="w")
    cap = [capital(b) for b in body]
    new = run(first + [("§8", "For each x in w, do the following")] + [("§8.%d" % (i + 1), b) for i, b in enumerate(cap)] + [("§9", "Say n")])
    old = run(first + [("§8", "Let kept be w"), ("§9", "For each k from 1 to the length of kept, do the following"),
                       ("§9.1", "Let x be item k of kept")] + [("§9.%d" % (i + 2), b) for i, b in enumerate(cap)] + [("§10", "Say n")])
    if "refused" in new or "refused" in old:
        return new, old, None if new.get("refused") == old.get("refused") else "refusals"
    got = same5.values(new["events"], 8)
    if got != same5.values(old["events"], 10):
        return new, old, "the characters"
    want = ["54%08x%s" % (len(ch), ch.hex()) for ch in cut(text.encode("utf-8"))]
    if got != want[:len(got)] or (new["code"] == "COMPLETED" and len(got) != len(want)):
        return new, old, "the characters, cut a second way"
    if same5.said(new) != same5.said(old) or new["code"] != old["code"]:
        return new, old, "output or end"
    if old["ops"] - new["ops"] != 2 + 2 * len(got):
        return new, old, "operations: %d turns" % len(got)
    return new, old, None


if __name__ == "__main__":
    same5.SORTS[:] = [("rows", pair_rows), ("chars", pair_chars)]
    sys.exit(same5.main(sys.argv))

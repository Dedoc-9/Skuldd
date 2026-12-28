"""Random laws, whole and typed by construction: the reference against the clean-room twin on texts that run.

  PYTHONHASHSEED=0 python -B tests/random_laws.py [--n 2000] [--seed 1]

tests/diff_twin.py changes texts that exist, and nine in ten of its texts are refused, so it compares refusals more
than runs. Here nearly every text compiles: declarations of every type, arithmetic in symbols, words and phrases,
conversions, comparisons, lists, blocks, loops, procedures and claims. An operand stands in parentheses only where
SPEC §4 needs them for the type meant, and one time in ten elsewhere, so the two front ends have to agree on how far
each phrase reaches. A law that differs is written to work/random-laws/.

What this does not show: a reading both share (DOCTRINE T11), and SPEC §16, which the twin, of v0.4, does not have.
"""
import argparse
import os
import random
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
NUMBERS = ("int", "fix", "float")
BIG = ("9223372036854775807", "4611686018427387904", "2147483648", "9007199254740993")
ATOM, POSTFIX, UNARY, TERM, SUM, CAT, CMP, NOT, AND, OR = range(10)     # SPEC §4's levels, the tightest first
FORMS = {"+": ("the sum of %s and %s", " plus ", " + "), "-": (" minus ", " - "), "/": (" divided by ", " / "),
         "*": ("the product of %s and %s", " times ", " * "), "quot": ("the quotient of %s by %s",),
         "rem": ("the remainder of %s by %s", " modulo "), "max": ("the larger of %s and %s",),
         "min": ("the smaller of %s and %s",)}
COMPARE = ("<", ">", "<=", ">=", "=", "!=", "is", "is not", "equals", "is less than", "is not less than",
           "is greater than", "is not greater than", "is at least", "is not at least", "is at most", "is not at most")


class Law:
    """An expression is (its words, its level): at(level, e) writes it where only that level may stand."""

    def __init__(self, seed):
        self.r = random.Random(seed)
        self.decimals = self.r.choice(("fix", "float"))         # what a decimal literal is in this law
        self.risk = self.r.choice((0.0, 0.0, 0.02, 0.1))        # how often a value may well be refused at run time
        self.scopes, self.procs, self.lines, self.count = [{}], [], [], 0

    def names(self, t):
        return [n for scope in self.scopes for n, u in scope.items() if u == t]

    def at(self, level, e):
        return e[0] if e[1] <= level and self.r.random() < 0.9 else "(%s)" % e[0]

    def literal(self, t):
        r = self.r
        if t == "bool":
            return r.choice(("true", "false")), ATOM
        if t == "text":
            return '"%s"' % r.choice(("", "a", "x = ", "Ørlǫg", 'say ""so""', "%d {0}", "\\n")), ATOM
        if t == "int":
            v = r.choice(BIG) if r.random() < self.risk else str(r.choice((0, 1, 2, 3, 7, 10, r.randrange(100000))))
        else:
            v = r.choice(("0.0", "0.5", "1.25", "3.14159", "2.0", "0.1", "1000.0", "12345.678", "0.0000001"))
        e = (v, ATOM) if r.random() < 0.7 else ("-" + v, UNARY)
        return e if t in ("int", self.decimals) else (
            self.at(ATOM, e) + (" as a float" if t == "float" else " rounded to a fixed"), POSTFIX)

    def value(self, t, depth):
        r = self.r
        if isinstance(t, tuple):
            return self.some_list(t, depth)
        if depth <= 0 or r.random() < 0.15:
            known, lists = self.names(t), self.names(("list", t))
            if lists and r.random() < 0.3:
                k = r.randrange(9) if r.random() < self.risk else r.randrange(1, 4)
                return "item %d of %s" % (k, r.choice(lists)), ATOM
            return (r.choice(known), ATOM) if known and r.random() < 0.7 else self.literal(t)
        return getattr(self, "some_" + t)(depth - 1)

    def some_list(self, t, depth):
        r, known = self.r, self.names(t)
        if known and r.random() < 0.3:
            return r.choice(known), ATOM
        if r.random() < 0.3:
            return "a list of %d copies of %s" % (r.randrange(3, 7), self.at(UNARY, self.value(t[1], depth - 1))), ATOM
        items = [self.at(TERM, self.value(t[1], depth - 1)) for _ in range(r.randrange(3, 7))]
        return "the list %s%s%s" % (", ".join(items[:-1]), r.choice((" and ", ", ")), items[-1]), CAT

    def two(self, op, a, b):
        form = self.r.choice(FORMS[op])
        if form.startswith("the"):
            return form % (self.at(SUM, a), self.at(SUM, b)), CAT       # it ends where its second operand does
        level = SUM if op in "+-" else TERM
        return self.at(level, a) + form + self.at(level - 1, b), level

    def one(self, phrase, t, depth):
        return "the %s of %s" % (phrase, self.at(UNARY, self.value(t, depth))), UNARY

    def arithmetic(self, t, depth):
        """Both operands of type t, or the second an integer that is promoted."""
        r = self.r
        op = r.choice(("+", "+", "-", "-", "*", "max", "min") + (("/",) if t != "int" else ()))
        a = self.value(t, depth)
        if op == "/":
            b = ("3.0", ATOM) if t == self.decimals else (
                "3.0 " + ("as a float" if t == "float" else "rounded to a fixed"), POSTFIX)
        elif op == "*" and t != "float" and r.random() >= self.risk:
            b = str(r.randrange(1, 9)), ATOM
        else:
            b = self.value("int" if r.random() < 0.2 else t, depth)
        return self.two(op, a, b)

    def some_int(self, depth):
        r, k = self.r, self.r.randrange(11)
        if k == 0:
            return self.two(r.choice(("quot", "rem")), self.value("int", depth), self.value("int", depth) if
                            r.random() < self.risk else (str(r.choice((1, 2, 3, 7, 10))), ATOM))
        if k == 1:
            return self.one(r.choice(("absolute value", "negation")), "int", depth)
        if k == 2:
            return "-" + self.at(UNARY, self.value("int", depth)), UNARY
        if k == 3:
            return self.one("integer part", r.choice(("fix", "float")), depth)
        if k == 4:
            return self.at(POSTFIX, self.value(r.choice(("fix", "float")), depth)) + " rounded to an integer", POSTFIX
        lists = [n for t in NUMBERS for n in self.names(("list", t))]
        if k == 5 and lists:
            return "the length of " + r.choice(lists), ATOM
        return self.arithmetic("int", depth)

    def some_fix(self, depth):
        k = self.r.randrange(8)
        if k == 0:
            return self.one(self.r.choice(("absolute value", "negation")), "fix", depth)
        if k == 1:
            return "the square root of (%s)" % self.one("absolute value", "fix", depth)[0], UNARY
        if k == 2:
            return self.at(POSTFIX, self.value("int", 0)) + " as a fixed", POSTFIX
        if k == 3:
            return self.at(POSTFIX, self.value("float", 0)) + " rounded to a fixed", POSTFIX
        return self.arithmetic("fix", depth)

    def some_float(self, depth):
        k = self.r.randrange(8)
        if k == 0:
            return self.one(self.r.choice(("absolute value", "negation", "square root")), "float", depth)
        if k == 1:
            return self.at(POSTFIX, self.value(self.r.choice(("int", "fix")), 0)) + " rounded to a float", POSTFIX
        if k == 2:
            return self.at(POSTFIX, self.value("fix", depth)) + " as a float", POSTFIX
        return self.arithmetic("float", depth)

    def some_bool(self, depth):
        r, k = self.r, self.r.randrange(9)
        if k < 4:
            t = r.choice(NUMBERS + NUMBERS + ("text", "bool"))
            sign = r.choice(COMPARE if t in NUMBERS else ("is", "is not", "=", "!=", "equals"))
            u, level = "int" if t in NUMBERS and r.random() < 0.2 else t, ATOM if t == "bool" else SUM
            return "%s %s %s" % (self.at(level, self.value(t, depth)), sign, self.at(level, self.value(u, depth))), CMP
        if k < 6:
            t, what = ("int", ("even", "odd")) if k == 4 else (r.choice(NUMBERS), ("zero", "positive", "negative"))
            return "%s is %s%s" % (self.at(SUM, self.value(t, depth)), r.choice(("", "not ")), r.choice(what)), CMP
        if k == 6:
            return r.choice(("not ", "it is not the case that ")) + self.at(NOT, self.value("bool", depth)), NOT
        a, b = self.value("bool", depth), self.value("bool", depth)
        return (self.at(AND, a) + " and " + self.at(NOT, b), AND) if k == 7 else (
            self.at(OR, a) + " or " + self.at(AND, b), OR)

    def some_text(self, depth):
        parts = [self.value(self.r.choice(NUMBERS + ("bool", "text")), depth) for _ in range(self.r.randrange(1, 4))]
        return " followed by ".join(['"t"'] + [self.at(SUM, p) for p in parts]), CAT

    def inline(self, depth):
        """A statement that may stand after 'If C,'."""
        r, k = self.r, self.r.randrange(8)
        t = r.choice(NUMBERS + ("bool", "text", ("list", r.choice(NUMBERS + ("bool",)))))
        if k < 3 and self.names(t):
            e = self.value(t, depth) if t != "text" else ('"s" followed by ' + self.at(SUM, self.value("int", 1)), CAT)
            return "set %s to %s" % (r.choice(self.names(t)), e[0])
        u = r.choice(NUMBERS)
        if k == 3 and self.names(u):
            return "%s %s by %s" % (r.choice(("increase", "decrease")), r.choice(self.names(u)), self.value(u, 1)[0])
        if k == 4 and self.names(("list", u)):
            xs, e = r.choice(self.names(("list", u))), self.value(u, 1)[0]
            return r.choice(("set item %d of %s to %s" % (r.randrange(1, 4), xs, e), "append %s to %s" % (e, xs)))
        if k == 5 and self.procs:
            return r.choice(("perform ", "")) + r.choice(self.procs)
        if k == 6:
            return "it must hold that %s or true" % self.at(AND, self.value("bool", 1))
        return "say " + self.value(t, depth)[0]

    def let(self, t):
        self.count += 1
        words = "let v%d be %s" % (self.count, self.value(t, 2)[0])
        self.scopes[-1]["v%d" % self.count] = t
        return words

    def body(self, prefix, first, size, depth):
        """Clauses prefix + first and on, at most size of them and one or two more to end a chain."""
        r, k = self.r, first
        while k < first + size:
            label, what = "%s%d" % (prefix, k), r.randrange(10)
            if what < 3:
                self.put(label, self.let(r.choice(NUMBERS + NUMBERS + ("bool", "text", ("list", r.choice(NUMBERS))))))
            elif what == 3 and depth:
                self.put(label, "%s %s, do the following" % (r.choice(("if", "unless")), self.value("bool", 2)[0]))
                self.block(label, depth)
                if r.random() < 0.5:
                    k += 1
                    label = "%s%d" % (prefix, k)
                    self.put(label, r.choice(("otherwise, do the following", "otherwise, if %s, do the following" %
                                              self.value("bool", 1)[0])))
                    self.block(label, depth)
            elif what == 4 and depth:
                self.count += 1
                self.put(label, "for each k%d from %d to %d, do the following" % (self.count, r.randrange(-1, 3),
                                                                                r.randrange(5)))
                self.block(label, depth)
            elif what == 5 and depth:
                self.put(label, self.let("int"))
                n, k = "v%d" % self.count, k + 1
                label = "%s%d" % (prefix, k)
                self.put(label, "while %s < %d, at most 20 times, do the following" % (n, r.randrange(1, 5)))
                self.put(label + ".1", "set %s to the larger of 0 and %s + 1" % (n, n))
                self.block(label, depth, 2)
            elif what == 6:
                self.put(label, "if %s, %s%s" % (self.value("bool", 2)[0], self.inline(1), "; otherwise " +
                                                 self.inline(1) if r.random() < 0.4 else ""))
            elif what == 7:
                self.put(label, "we claim that %s or true, by computation" % self.at(AND, self.value("bool", 1)))
            else:
                self.put(label, self.inline(2))
            k += 1
        return k

    def block(self, label, depth, first=1):
        self.scopes.append({})
        self.body(label + ".", first, self.r.randrange(1, 4), depth - 1)
        self.scopes.pop()

    def put(self, label, words):
        self.lines.append("§%s %s%s." % (label, words[0].upper(), words[1:]))

    def text(self):
        self.put("1", "decimals are " + ("fixed" if self.decimals == "fix" else "floats"))
        k = 2
        for t in NUMBERS + ("bool", "text", ("list", "int"), ("list", self.decimals), ("list", "bool")):
            self.put(str(k), self.let(t))
            k += 1
        for name in ("tidy up", "count it all")[:self.r.randrange(3)]:
            self.put(str(k), "to %s, do the following" % name)
            self.block(str(k), 2)
            self.procs.append(name)
            k += 1
        self.body("", k, self.r.randrange(8, 22), 2)
        return "\n".join(self.lines) + "\n"


def compare(n, seed):
    """(how each law ended on the reference, [(seed, text, what differs)])."""
    sys.path.insert(0, os.path.join(ROOT, "tests"))
    import diff_worker
    limit = sys.getrecursionlimit()
    twin, ends, bad = diff_worker.load_twin(), {}, []
    for k in range(n):
        text = Law("%d/%d" % (seed, k)).text()
        ref, law, text_seal = diff_worker.run_reference(text)
        other = diff_worker.run_twin(twin, text, law, text_seal)
        end = ref["core"].split("\nstatus ")[1].split()[0] if ref.get("core") else next(iter(ref.items()))[1]
        ends[end] = ends.get(end, 0) + 1
        if ref != other:
            bad.append(("%d/%d" % (seed, k), text, {"reference": ref, "twin": other}))
    sys.setrecursionlimit(limit)        # the twin raises it for the whole process, the self-test's later rows too
    return ends, bad


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--n", type=int, default=2000)
    ap.add_argument("--seed", type=int, default=1)
    a = ap.parse_args()
    ends, bad = compare(a.n, a.seed)
    out = os.path.join(ROOT, "work", "random-laws")
    for name, text, what in bad:
        os.makedirs(out, exist_ok=True)
        path = os.path.join(out, name.replace("/", "-") + ".orl")
        with open(path, "wb") as fh:
            fh.write(text.encode("utf-8"))
        print("DIFFERS %s %s" % (os.path.relpath(path, ROOT), str(what)[:300]))
    print("random laws, seed %d: %d, %s; %d differ between the reference and the twin" % (
        a.seed, a.n, ", ".join("%s %d" % (k, v) for k, v in sorted(ends.items(), key=lambda e: -e[1])), len(bad)))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

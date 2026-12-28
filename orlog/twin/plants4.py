#!/usr/bin/env python3
"""Do the round-4 cases notice a twin that reads SPEC §17 wrongly?

usage: python plants4.py

Each plant is twin.py with one passage exchanged for a wrong reading of §17. It is written to
twin/plant4_tmp.py, run in this process on every probe of probes4/ and every case of bound4.py, and
removed. A plant that no case notices is printed as MISSED. The first line runs twin.py unchanged,
which must differ nowhere. Exit status 0 when the twin is clean and every plant is noticed.
"""
import contextlib
import hashlib
import importlib.util
import io
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TMP = os.path.join(HERE, "plant4_tmp.py")


def load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


B = load("bound4")
RUNNER = load("probe_run")
LAW = "0" * 64

BELOW = "return stands_below(cl, tgt) or any(o is cl or stands_below(cl, o) for o in tgt.absorbed)"
NUMBER = '''            if len(items) > LIST_MAX:       # so the run never meets LIST-TOO-LONG here
                self.refuse("LITERAL-RANGE", "a list literal of %d items" % len(items))
'''
LISTS = "            # §17 item 3: the items in written order, then their common type, then their number\n"
TYPES = "            ts = set(t for t, _ in items)\n"
PARTS = '''            if self.op(",") and self.kw("by", 1):
                self.i += 2
                oracle = self.oracle()
            if self.op(",") and self.kw("given", 1):
                self.i += 2
                premises.append(self.ref())
                while self.op(",") and self.peek(1) is not None and self.peek(1).kind == "ref":
                    self.i += 1
                    premises.append(self.ref())
                if self.take("and"):
                    premises.append(self.ref())
'''


def loose(loop):
    """The parts in any order; under loop also several times; the order compared by nobody."""
    body = "".join("    " + l + "\n" for l in PARTS.rstrip("\n").split("\n"))
    return "            for _again in range(%d):\n" % loop + body


PLANTS = [
    ("item 1: a by may follow the given", [(PARTS, loose(2))]),
    ("item 1: a second given", [(PARTS, PARTS + PARTS[PARTS.index('            if self.op(",") and self.kw("given", 1)'):])]),
    ("item 1: the order compared after the whole parse",
     [(PARTS, "            self.late = self.i\n" + loose(2) +
       "            seen = [t.low for t in self.t[self.late:self.i] if t.kind == 'word' and t.low in ('by', 'given')]\n"
       "            self.late = seen not in ([], ['by'], ['given'], ['by', 'given'])\n"),
      ("            st = Parser(toks).statement()\n            check_tree(st)\n",
       "            pp = Parser(toks)\n            pp.late = False\n            st = pp.statement()\n            check_tree(st)\n"
       "            if pp.late:\n                raise SyntaxFail('order')\n")]),
    ("item 2: not checked at all", [(BELOW, "return False")]),
    ("item 2: the parent only", [("        up = up.parent\n    return False\n", "        up = None\n    return False\n")]),
    ("item 2: no Otherwise looked at", [(BELOW, "return stands_below(cl, tgt)")]),
    ("item 2: only a claim inline in the Otherwise", [(BELOW, "return stands_below(cl, tgt) or cl in tgt.absorbed")]),
    ("item 2: only a claim in the Otherwise's block",
     [(BELOW, "return stands_below(cl, tgt) or any(stands_below(cl, o) for o in tgt.absorbed)")]),
    ("item 2: an If only, no Unless's Otherwise", [(BELOW, BELOW + ' and (tgt.stmt[0] == "if" or stands_below(cl, tgt))')]),
    ("item 2: else-if arms forgotten", [("                    head.absorbed.append(cl)\n",
                                         '                    if k == "otherwise":\n                        head.absorbed.append(cl)\n')]),
    ("item 2: only the first arm after the If", [("                    head.absorbed.append(cl)\n",
                                                  "                    if not head.absorbed:\n"
                                                  "                        head.absorbed.append(cl)\n")]),
    ("item 2: the If beside the chain holds too",
     [("                    head.absorbed.append(cl)\n",
       '                    for x in siblings[:siblings.index(cl)]:\n                        x.absorbed.append(cl)\n')]),
    ("item 2: a clause in an earlier arm refused",
     [("return not holds(tgt, cl)\n", "return not holds(tgt, cl) and not (tgt.parent is not None and "
       "any(o is cl for o in tgt.parent.absorbed))\n")]),
    ("item 2: an earlier clause of the block refused",
     [("return not holds(tgt, cl)\n", "return not holds(tgt, cl) and tgt.parent is None\n")]),
    ("item 2: an agreement refused too",
     [("                if tgt.id >= cl.id:\n                    self.refuse(\"AGREEMENT-TARGET\", fmt_ref(r))\n",
       "                if tgt.id >= cl.id or holds(tgt, cl):\n                    self.refuse(\"AGREEMENT-TARGET\", fmt_ref(r))\n")]),
    ("item 2: checked after the premises",
     [("return not holds(tgt, cl)\n", "return True\n"),
      ("            return self.x_claim(c, cid, f, ref_clause)\n",
       "            if ref_clause and holds(self.clauses[ref_clause - 1], cl):\n"
       "                self.refuse(\"CERTIFICATE-TARGET\")\n            return self.x_claim(c, cid, f, ref_clause)\n")]),
    ("item 3: a list not bounded", [(NUMBER, "")]),
    ("item 3: 2^24 items refused", [(NUMBER, NUMBER.replace(">", ">="))]),
    ("item 3: the number before the items",
     [(LISTS, LISTS + '            if len(e[1]) > LIST_MAX:\n                self.refuse("LITERAL-RANGE")\n')]),
    ("item 3: the number before the common type",
     [(TYPES, '            if len(items) > LIST_MAX:\n                self.refuse("LITERAL-RANGE")\n' + TYPES)]),
    ("item 3: the number met while reading the items",
     [("                items.append(self.cexpr(x))\n",
       '                items.append(self.cexpr(x))\n                if len(items) > LIST_MAX:\n'
       '                    self.refuse("LITERAL-RANGE")\n')]),
    ("item 3: refused in the run", [(NUMBER, ""), ("                vals = [f(rt) for f in fs]\n                rt.ops += 1\n",
     "                vals = [f(rt) for f in fs]\n                rt.ops += 1\n                if len(vals) > LIST_MAX:\n"
     "                    raise Refusal(\"LITERAL-RANGE\")\n")]),
    ("item 3: a text not bounded", [("        if len(val) > TEXT_MAX:\n", "        if False:\n")]),
    ("item 3: 2^24 bytes refused", [("        if len(val) > TEXT_MAX:\n", "        if len(val) >= TEXT_MAX:\n")]),
    ("item 3: letters counted, not bytes",
     [("        if len(val) > TEXT_MAX:\n", '        if len(val.decode("utf-8")) > TEXT_MAX:\n')]),
    ('item 3: "" counted as two', [("        if len(val) > TEXT_MAX:\n", "        if len(val) + val.count(b'\"') > TEXT_MAX:\n")]),
    ("item 3: a written count of copies refused",
     [("            tn, fn = self.cexpr(e[1])\n",
       '            if e[1][0] == "num" and "." not in e[1][1] and int(e[1][1]) > LIST_MAX:\n'
       '                self.refuse("LITERAL-RANGE")\n            tn, fn = self.cexpr(e[1])\n')]),
]


def differing(twin):
    """The names of the probes of probes4/ and the cases of bound4.py that this twin does not meet."""
    bad = []
    probes = os.path.join(HERE, "probes4")
    expected = RUNNER.load(os.path.join(probes, "expected.json"))
    twin.ALT.clear()
    for name in sorted(expected):
        text = RUNNER.read_text(os.path.join(probes, name + ".orl"))
        try:
            prog = twin.compile_text(text, LAW)
            rt, status = twin.execute(prog, LAW)
            seal = hashlib.sha256(text.encode("utf-8")).hexdigest()
            got = {"receipt": twin.receipt_text(rt, status, prog, LAW, seal), "output": bytes(rt.out), "trace": ""}
        except twin.CompileRefusal as e:
            got = {"refused": e.code}
        if RUNNER.compare(name, got, expected[name]):
            bad.append(name)
    for name, (items, size), text, expect, work, alt in B.C:
        twin.LIST_MAX, twin.TEXT_MAX = items, size
        twin.ALT.clear()
        if alt:
            twin.ALT.add(alt)
        if B.outcome(twin, text) != expect:
            bad.append(name)
    return bad


def main():
    with open(os.path.join(HERE, "twin.py"), "rb") as fh:
        source = fh.read().decode("utf-8")
    clean = differing(load("twin"))
    print("%-50s %s" % ("the twin as it is", "clean" if not clean else "DIFFERS: " + ", ".join(clean)))
    missed = 0
    for what, changes in PLANTS:
        text = source
        for old, new in changes:
            if text.count(old) != 1:
                raise SystemExit("plant %r: its passage stands %d times in twin.py" % (what, text.count(old)))
            text = text.replace(old, new)
        try:
            with open(TMP, "wb") as fh:
                fh.write(text.encode("utf-8"))
            with contextlib.redirect_stderr(io.StringIO()):
                bad = differing(load("plant4_tmp"))
        finally:
            if os.path.exists(TMP):
                os.remove(TMP)
        missed += 0 if bad else 1
        print("%-50s %s" % (what, ("noticed by %d: %s" % (len(bad), ", ".join(bad[:3]) + (", ..." if len(bad) > 3 else "")))
                            if bad else "MISSED"))
    print("%d plants, %d missed; the twin %s" % (len(PLANTS), missed, "clean" if not clean else "differs"))
    return 1 if (missed or clean) else 0


if __name__ == "__main__":
    sys.exit(main())

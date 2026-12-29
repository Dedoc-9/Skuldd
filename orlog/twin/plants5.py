#!/usr/bin/env python3
"""Do the round-5 cases notice a twin that reads SPEC §18 wrongly?

usage: python plants5.py [--only TEXT]

Each plant is twin.py with one or more passages exchanged for a wrong reading of §18. It is compiled in memory
(nothing is written), and run on every case of probes5/, events and payloads compared. A plant that no case
notices is printed as MISSED; one that is noticed only because the changed program breaks down (a Python
error, not a wrong answer) is printed as ONLY BREAKS and counts as missed too. The list SAME holds changes
that are the same reading in other words: each must be noticed by no case, and its reason stands with it. The
first line runs twin.py unchanged, which must differ nowhere.
Exit status 0 when the twin is clean, every plant is noticed and no change of SAME is.
"""
import contextlib
import hashlib
import io
import os
import sys
import types

HERE = os.path.dirname(os.path.abspath(__file__))
TWIN = os.path.join(HERE, "twin.py")
LAW = "0" * 64


def module(name, path, text=None):
    if text is None:
        with open(path, "rb") as fh:
            text = fh.read().decode("utf-8")
    mod = types.ModuleType(name)
    mod.__file__ = path                 # twin.py finds src/orlog from here
    exec(compile(text, path, "exec"), mod.__dict__)
    return mod


RUNNER = module("probe_run", os.path.join(HERE, "probe_run.py"))

HELPERS = 'BLOCK = ("block",)\n'
FOR = '''        body = self.arm()
        self.need_end()
        return ("for", name, lo, hi, body)
'''
FOR_BODY = "            body = self.loop_body(cl, s[4])\n"
ARM = "[self.compile_arm(cl, part)]"
OVER = "            over = self.lookup_list(s[2])\n"
LET = "            t, f = self.cvalue(s[2])\n            var = self.declare(s[1], t)\n"
ITEMS = '''            for x in list(rt.vars[lvid]):
                rt.ops += 1
                rt.vars[vid] = x
                rt.event(b"A", c, u32(vid) + enc(et, x))
'''
RESERVED_END = "seal computation theorem owner certificate agreement decimals are floats negation increase decrease\n"
SUM_IF = "            if self.items_of():                 # decided by the words, whatever rule there is (§18.3 item 2)\n"
SUM_NODE = '                return ("sumitems", self.ident())\n'
TOTAL = '''            rt.ops += 1
            acc = zero
            for x in rt.vars[vid]:
                rt.ops += 1
                acc = add(acc, x)
            return acc
'''
NO_NUMBERS = '''        if et not in NUMERIC:
            self.refuse("TYPE", "%s holds no numbers" % name)
'''
CHOOSE_END = '                return ("choose", cases, self.expr())\n'
CHOOSE_TYPES = '''            ta, fa = self.cexpr(a)
            if t is not None and ta != t:
                self.refuse("TYPE", "%s beside %s" % (tname(ta), tname(t)))
            t = ta
            cases.append((self.cbool(cond), fa))
        tz, fz = self.cexpr(e[2])
        if tz != t:
            self.refuse("TYPE", "%s beside %s" % (tname(tz), tname(t)))
'''
CHOOSE_RUN = '''            for fc, fa in cases:
                rt.ops += 1                     # §18.4 item 5: before each condition that is asked
                if fc(rt):
                    return fa(rt)
            return fz(rt)
'''
CEXPR_USE = "        if k == \"use\":                          # §18.8 item 4: a variable is no rule\n"
CASES_IN = (CEXPR_USE, '        if k == "choose":\n            return self.cvalue(e)\n' + CEXPR_USE)
HALF = "    if 2 * rest >= abs(den):\n"
SIGN = 'return ("-" if below and kept else "") + digits'
STORED = '''            v = f(rt)
            rt.ops += 1
            ratio = exact_ratio(t, v)
            if ratio is None:
                raise Refusal("NOT-FINITE")
            return decimals_text(ratio[0], ratio[1], n).encode("ascii")
'''
WHOLE = '            whole = ta == "I" and tb == "I"\n'
INNER = "        inner = unparen(e[2])\n        whole = False\n"
QUOTIENT = '''                rt.ops += 2 if late else 1
                if b == 0:
                    raise Refusal("DIVISION-BY-ZERO")
                rt.ops += 0 if late else 1
                return decimals_text(a, b, n).encode("ascii")
'''
N_RANGE = '        if len(n) != 1 or n == "0":\n'
N_TYPE = '''        if t not in NUMERIC:
            self.refuse("TYPE", "%s to N decimals" % tname(t))
'''
N_POINT = '            if "." in nx[1].text:\n                self.fail("a whole number of decimals expected")\n'
PART = '''        a = self.p_sum()
        nx = self.t[self.i:self.i + 3]
'''
TODEC = '            return ("todec", nx[1].text, a)\n'
OWN = "        own = 1\n"
GIVEN = '''            if len(given) != len(proc.params):
                self.refuse("VALUE-COUNT", "'%s' takes %d, %d given" % (name, len(proc.params), len(given)))
            self.check_names(proc.params, given)
'''
VALUES = '''            for p, (label, e) in zip(proc.params, given):
                t, f = self.cexpr(e)
                values.append((p.vid, p.type, self.coerce(t, f, p.type)))
'''
STORE = '''            for vid, t, f in values:            # §18.6 item 5: 1, the value, its store and event, one by one
                rt.ops += 1
                try:
                    v = f(rt)
                except Refusal as e:
                    raise Stop(e.code, c)
                rt.vars[vid] = v
                rt.event(b"A", c, u32(vid) + enc(t, v))
'''
PERFORM = "        def run(rt):\n            rt.ops += 1\n            for vid, t, f in values:"
NAMES = '''            for x, t in s[2]:
                proc.params.append(self.declare(x, t, counter=True))
'''
UNCHECKED = '''                v = Var(x, self.n_vars, t, True)
                self.n_vars += 1
                self.scopes[-1][x] = v
                proc.params.append(v)
'''
TO_WORDS = 'self.peek().kind == "word" and not (words and self.kw("with")):'
CALL_WORDS = 'while not self.at_end() and not self.op(";") and not (words and self.kw("with")):'
PLACE = '''            if len(cl.label) != 1:                      # §13: the place, then the name, then the body
                self.refuse("PROCEDURE-PLACE")
'''
SAVED = "            self.scopes = saved\n"
CAT_VALUE = "        return label, self.p_cat()\n"
PREMISE = 'not (tgt.stmt[0] == "perform" and tgt.stmt[2])'
GROUPS = '        groups = ["N" if p.type in NUMERIC else p.type for p in params]\n'
WRONG = "            if label != p.name and (label is not None or groups.count(g) > 1):\n"
TAKES = '''        if self.rule_takes.setdefault(name, takes) != takes:
            self.refuse("TYPE", "the Define clauses of %s take different values" % name)
'''
OWN_NAME = "        var = self.declare(s[6][0], takes, counter=True) if s[6] is not None else None\n"
POP = "        self.scopes.pop()\n        proviso = make_proviso(provided, unless)          # §11 items 24, 25\n"
PROVIDED = "        provided = self.cbool(s[4]) if s[4] is not None else None\n"
DEF_VALUE = "is not None else None\n        tv, fv = self.cexpr(s[3])\n"
USE_READ = "        self.i += 1\n        x = self.p_unary()\n"
USE_RUN = '''            if fh is not None:                  # the value first, once; handing it over counts nothing
                v = fh(rt)
                for d in defs:
                    rt.vars[d.vid] = v
            rt.ops += 1
'''
USE_TYPES = '''        takes = self.rule_takes[name]
        if (takes is None) != (handed is None):
            self.refuse("VALUE-COUNT", "%s takes %s value" % (name, "no" if takes is None else "one"))
'''
BEFORE = '''        if any(d.id >= pos for d in self.rule_defs[name]):
            self.refuse("RULE-BEFORE-DEFINITION", name)
'''
USE_COERCE = "            fh = self.coerce(th, fh, takes)\n"
USE_OF = '        if self.no_of or not self.kw("of"):\n'
USE_CHILD = "        return (e[2],)            # §18.8 item 2: the value is a child of the use's node\n"
STMT_CHILDREN = "        return [e for _, e in st[2] or ()]\n"
BLOCK_FORM = '                if not needs and cl.children:\n'
NOT_INLINE = '            self.fail("not an inline statement")\n'
CAT_FIRST = '''        parts = [self.p_part()]
        while self.take("followed", "by"):
            parts.append(self.p_part())
        return parts[0] if len(parts) == 1 else ("cat", parts)
'''


def put(old, new):
    return [(old, new)]


def before(old, more):
    return [(old, more + old)]


PLANTS = [
    # ------------------------------------------------------------ 18.1
    ("18.1: a turn with S counts nothing", [(HELPERS, HELPERS + "\n\ndef _uncount(rt):\n    rt.ops -= 1\n"),
                                             (ARM, "[_uncount, self.compile_arm(cl, part)]")]),
    ("18.1: what S leaves names a clause of its own", put(ARM, "[self.compile_arm(Clause(cl.id + 1, cl.label, cl.line, cl.text, cl.stmt), part)]")),
    ("18.1: `then` may stand before S", put(FOR, '        self.take("then")\n' + FOR)),
    ("18.1: `; otherwise` may stand behind S", put(FOR, FOR.replace("        self.need_end()\n", '        if self.take(";"):\n'
     '            self.need("otherwise")\n            self.take(",")\n            self.inline()\n        self.need_end()\n'))),
    ("18.1: the loop is an inline statement itself",
     [(NOT_INLINE, '            if w == "for":\n                self.i += 1\n                return self.st_for()\n' + NOT_INLINE),
      ("        raise AssertionError(k)\n\n    def check_names", '        if k in ("for", "forin"):\n            '
       "return self.compile_stmt(Clause(cl.id, cl.label, cl.line, cl.text, s))\n        raise AssertionError(k)\n\n    def check_names")]),
    ("18.1: clauses may stand below the form", put(BLOCK_FORM, '                if not needs and cl.children and k not in ("for", "forin"):\n')),
    ("18.1: S may change the counter", put('            var = self.declare(s[1], "I", counter=True)\n',
                                          '            var = self.declare(s[1], "I", counter=s[4] is BLOCK)\n')),
    ("18.1: the counter's name before the bounds",
     before("            tlo, flo = self.cexpr(s[2])                 # §13: A, then B, then the counter\n",
            '            if self.find_var(s[1]) is not None:\n                self.refuse("REDECLARED", s[1])\n')),
    ("18.1: S before the counter's name", [(FOR_BODY, "")] + [
        ('            var = self.declare(s[1], "I", counter=True)\n',
         "            hidden = self.scopes\n            self.scopes = [dict((x, y) for x, y in sc.items() if x != s[1]) for sc in self.scopes]\n"
         '            var = self.declare(s[1], "I", counter=True)\n            body = self.loop_body(cl, s[4])\n'
         "            self.scopes = hidden\n            if self.find_var(s[1]) is not None:\n"
         '                self.refuse("REDECLARED", s[1])\n')]),
    ("18.1: the form is no loop for LOOP-NESTING",
     put('        if k == "for":\n            if "loop-parts-first" not in ALT:\n',
         '        if k == "for":\n            if "loop-parts-first" not in ALT and s[4] is BLOCK:\n')),
    ("18.1: S is no child of the loop's node",
     put("    for part in inline_parts(st):\n        if \"tree-inline-root\" in ALT:\n",
         "    for part in ([] if st[0] == \"for\" else inline_parts(st)):\n        if \"tree-inline-root\" in ALT:\n")),
    ("18.2: S is no child of the loop's node",
     put("    for part in inline_parts(st):\n        if \"tree-inline-root\" in ALT:\n",
         "    for part in ([] if st[0] == \"forin\" else inline_parts(st)):\n        if \"tree-inline-root\" in ALT:\n")),
    ("18.1: nobody looks into S for unknown procedures in phase 3",
     put("        for part in [st] + inline_parts(st):\n            if part[0] == \"perform\"",
         "        for part in [st] + ([] if st[0] == \"for\" else inline_parts(st)):\n            if part[0] == \"perform\"")),
    ("18.2: nobody looks into S for unknown procedures in phase 3",
     put("        for part in [st] + inline_parts(st):\n            if part[0] == \"perform\"",
         "        for part in [st] + ([] if st[0] == \"forin\" else inline_parts(st)):\n            if part[0] == \"perform\"")),
    ("18.6: a call with values is not asked for its procedure in phase 3",
     put("            if part[0] == \"perform\" and part[1] not in names:      # §13: the name alone, or Perform\n",
         "            if part[0] == \"perform\" and not part[2] and part[1] not in names:\n")),
    ("18.6: the name before `with` may be a statement word",
     put("        if st[0] == \"to\" and st[1].split(\" \")[0] in RESERVED:", "        if st[0] == \"to\" and not st[2] and st[1].split(\" \")[0] in RESERVED:")),
    ("18.1: a certificate in S may name its own loop",
     [("        if tgt.id >= cl.id:\n            return False\n",
       '        if tgt.id == cl.id and tgt.stmt[0] in ("for", "forin"):\n            return True\n'
       "        if tgt.id >= cl.id:\n            return False\n")]),
    ("18.1: S may declare the counter's name anew",
     put(LET, "            t, f = self.cvalue(s[2])\n            hid = [(sc, sc.pop(s[1])) for sc in self.scopes[-2:] if s[1] in sc and sc[s[1]].counter] "
              "if cl.stmt[0] in (\"for\", \"forin\") else []\n            var = self.declare(s[1], t)\n            for sc, v in hid:\n                sc[s[1]] = v\n")),
    ("18.1: the bounds are whole expressions",
     put("        lo = self.p_sum()\n        self.need(\"to\")\n        hi = self.p_sum()\n",
         "        lo = self.expr()\n        self.need(\"to\")\n        hi = self.expr()\n")),
    # ------------------------------------------------------------ 18.2
    ("18.2: the loop goes over the list as it is", put("            for x in list(rt.vars[lvid]):\n", "            for x in rt.vars[lvid]:\n")),
    ("18.2: only the number of items is kept",
     [(HELPERS, HELPERS + "\n\ndef _live(rt, lvid, c):\n    for i in range(len(rt.vars[lvid])):\n        if i >= len(rt.vars[lvid]):\n"
       '            raise Stop("INDEX-OUT-OF-RANGE", c)\n        yield rt.vars[lvid][i]\n'),
      ("            for x in list(rt.vars[lvid]):\n", "            for x in _live(rt, lvid, c):\n")]),
    ("18.2: X may be changed", put("            var = self.declare(s[1], over.type[1], counter=True)\n",
                                   "            var = self.declare(s[1], over.type[1])\n")),
    ("18.2: X is a whole number", put("            var = self.declare(s[1], over.type[1], counter=True)\n",
                                      '            var = self.declare(s[1], "I", counter=True)\n')),
    ("18.2: X before L", before(OVER, '            if self.find_var(s[1]) is not None:\n                self.refuse("REDECLARED", s[1])\n')),
    ("18.2: L before the loop's place",
     [('        if k == "forin":                                # §18.2 item 3: the place, L, X, then the body\n',
       '        if k == "forin":\n            self.lookup_list(s[2])\n')]),
    ("18.2: an item counts nothing", put(ITEMS, ITEMS.replace("                rt.ops += 1\n", ""))),
    ("18.2: the loop counts nothing before its items", put("            rt.ops += 1\n            for x in list(rt.vars[lvid]):\n",
                                                          "            for x in list(rt.vars[lvid]):\n")),
    ("18.2: keeping the list counts 1", put("            rt.ops += 1\n            for x in list(rt.vars[lvid]):\n",
                                           "            rt.ops += 2\n            for x in list(rt.vars[lvid]):\n")),
    ("18.2: an item leaves no event", put(ITEMS, "".join(ITEMS.splitlines(True)[:3]))),
    ("18.2: the loop is none for LOOP-NESTING",
     put("        self.loop_depth += 1\n        body = self.compile_block(cl.children) if part",
         '        self.loop_depth += 0 if cl.stmt[0] == "forin" else 1\n        body = self.compile_block(cl.children) if part') +
     put(ARM + "\n        self.loop_depth -= 1\n", ARM + '\n        self.loop_depth -= 0 if cl.stmt[0] == "forin" else 1\n')),
    ("18.2: `in` is reserved", put(RESERVED_END, RESERVED_END.rstrip("\n") + " in\n")),
    ("18.2: a rule's name as the list is TYPE",
     put("        v = self.lookup(name)\n        if not is_list(v.type):\n",
         '        if self.find_var(name) is None and name in self.rule_defs:\n            self.refuse("TYPE", name)\n'
         "        v = self.lookup(name)\n        if not is_list(v.type):\n")),
    ("18.2: Append to X is LOOP-VARIABLE",
     put("        v = self.lookup(name)\n        if not is_list(v.type):\n",
         '        v = self.lookup(name)\n        if v.counter:\n            self.refuse("LOOP-VARIABLE", name)\n        if not is_list(v.type):\n')),
    ("18.2: L may be any list",
     [("            over = self.ident()\n", "            over = self.p_sum()\n            over = over[1] if over[0] == \"var\" else over\n"),
      (OVER, "            if isinstance(s[2], tuple):\n                t0, f0 = self.cexpr(s[2])\n                if not is_list(t0):\n"
             "                    self.refuse(\"TYPE\")\n                over = Var(\"\", None, t0, True)\n            else:\n"
             "                over = self.lookup_list(s[2])\n"),
      ("            return self.x_forin(c, over.vid, var.vid, var.type, body)\n",
       "            if over.vid is None:\n                slot0 = self.n_vars\n                self.n_vars += 1\n"
       "                go = self.x_forin(c, slot0, var.vid, var.type, body)\n\n"
       "                def any_list(rt):\n                    rt.vars[slot0] = f0(rt)\n                    go(rt)\n                return any_list\n"
       "            return self.x_forin(c, over.vid, var.vid, var.type, body)\n")]),
    ("18.2: clauses may stand below the form with S", put(BLOCK_FORM, '                if not needs and cl.children and k != "forin":\n')),
    # ------------------------------------------------------------ 18.3
    ("18.3: an addition counts nothing", put(TOTAL, TOTAL.replace("                rt.ops += 1\n", ""))),
    ("18.3: the first item is no addition",
     put(TOTAL, "            rt.ops += 1\n            acc = None\n            for x in rt.vars[vid]:\n                if acc is None:\n"
                "                    acc = x\n                    continue\n                rt.ops += 1\n                acc = add(acc, x)\n"
                "            return zero if acc is None else acc\n")),
    ("18.3: the first item is no addition, but it is counted",
     put(TOTAL, "            rt.ops += 1\n            acc = None\n            for x in rt.vars[vid]:\n                rt.ops += 1\n"
                "                acc = x if acc is None else add(acc, x)\n            return zero if acc is None else acc\n")),
    ("18.3: the sum is exact, its range asked at the end",
     put(TOTAL, "            rt.ops += 1 + len(rt.vars[vid])\n            if et == \"F\":\n                import math\n"
                "                return math.fsum(rt.vars[vid])\n            acc = sum(rt.vars[vid])\n"
                "            if not -I64_MAX - 1 <= acc <= I64_MAX:\n                raise Refusal(\"OVERFLOW\")\n            return acc\n")),
    ("18.3: an overflow is met before the item's count",
     put(TOTAL, TOTAL.replace("                rt.ops += 1\n                acc = add(acc, x)\n", "                acc = add(acc, x)\n                rt.ops += 1\n"))),
    ("18.3: truth values add as 0 and 1",
     put(NO_NUMBERS, '        if et == "B":\n            return "I", (lambda rt: sum(rt.vars[vid]))\n' + NO_NUMBERS)),
    ("18.3: the form only where no rule `items` stands",
     [('    clauses = []\n    for i, ((ln, line, label, text), (st, code, detail)) in enumerate(zip(raws, parsed)):\n',
       '    clauses = []\n    for i, ((ln, line, label, text), (st, code, detail)) in enumerate(zip(raws, parsed)):\n'),
      ("    parsed = []\n    for (ln, line, label, text) in raws:\n",
       '    Parser.rule_items = any("efine items of" in text or "efine the items of" in text for (_, _, _, text) in raws)\n'
       "    parsed = []\n    for (ln, line, label, text) in raws:\n"),
      (SUM_IF, "            if self.items_of() and not self.rule_items:\n")]),
    ("18.3: `the` need not stand before `items`",
     put(SUM_IF, '            if self.take("items", "of"):\n                return ("sumitems", self.ident())\n' + SUM_IF)),
    ("18.3: L is a node of its own", put('        if k == "len" and "tree-name-node" in ALT:\n',
                                         '        if k == "sumitems" or (k == "len" and "tree-name-node" in ALT):\n')),
    ("18.3: two atom positions", put(SUM_NODE, '                self.enter()\n                x = self.ident()\n                self.leave()\n'
                                               '                return ("sumitems", x)\n')),
    ("18.3: `the product of the items of` too",
     put('        if self.take("product", "of"):\n            a = self.p_sum()\n',
         '        if self.take("product", "of"):\n            if self.items_of():\n                self.i += 3\n'
         '                return ("sumitems", self.ident())\n            a = self.p_sum()\n')),
    ("18.3: an `and` behind it adds one more",
     put(SUM_NODE, '                x = ("sumitems", self.ident())\n                if self.kw("and"):\n                    self.i += 1\n'
                   '                    return ("bin", "+", x, self.p_sum())\n                return x\n')),
    ("18.3: L may be a list literal",
     put(SUM_NODE, '                if self.seq("the", "list"):\n                    x = ("num", "0")\n                    for y in self.p_atom()[1]:\n'
                   '                        x = ("bin", "+", x, y)\n                    return x\n' + SUM_NODE)),
    # ------------------------------------------------------------ 18.4
    ("18.4: asking counts nothing", put(CHOOSE_RUN, CHOOSE_RUN.replace(CHOOSE_RUN.splitlines(True)[1], ""))),
    ("18.4: `otherwise` counts 1", put(CHOOSE_RUN, CHOOSE_RUN.replace("            return fz(rt)\n", "            rt.ops += 1\n            return fz(rt)\n"))),
    ("18.4: the form counts 1", put(CHOOSE_RUN, "            rt.ops += 1\n" + CHOOSE_RUN)),
    ("18.4: all conditions are asked",
     put(CHOOSE_RUN, "            held = []\n            for fc, fa in cases:\n                rt.ops += 1\n                held.append(fc(rt))\n"
                     "            for ok, (fc, fa) in zip(held, cases):\n                if ok:\n                    return fa(rt)\n            return fz(rt)\n")),
    ("18.4: all values are worked out",
     put(CHOOSE_RUN, "            vals = []\n            for fc, fa in cases:\n                rt.ops += 1\n                vals.append((fa(rt), fc(rt)))\n"
                     "            z = fz(rt)\n            for v, ok in vals:\n                if ok:\n                    return v\n            return z\n")),
    ("18.4: the last case that holds decides",
     put(CHOOSE_RUN, "            best = fz\n            for fc, fa in cases:\n                rt.ops += 1\n                if fc(rt):\n"
                     "                    best = fa\n            return best(rt)\n")),
    ("18.4: a comma may stand behind `otherwise`", put(CHOOSE_END, '                self.take(",")\n' + CHOOSE_END)),
    ("18.4: cases may follow behind `otherwise`", [(CHOOSE_END, '                return ("choose", cases, self.value())\n'),
                                                  ("        tz, fz = self.cexpr(e[2])\n", "        tz, fz = self.cvalue(e[2])\n")]),
    ("18.4: `;` may stand before `otherwise`",
     put('            cases.append((a, self.expr()))\n            self.need(",")\n',
         '            cases.append((a, self.expr()))\n            if not self.take(";"):\n                self.need(",")\n')),
    ("18.4: whole numbers are promoted beside the others",
     put(CHOOSE_TYPES, "            ta, fa = self.cexpr(a)\n            cases.append((self.cbool(cond), (ta, fa)))\n        tz, fz = self.cexpr(e[2])\n"
                       "        ts = set([x[0] for _, x in cases] + [tz])\n        t = tz if len(ts) == 1 else \"X\" if ts == {\"I\", \"X\"} else \"F\" if ts == {\"I\", \"F\"} else None\n"
                       "        if t is None:\n            self.refuse(\"TYPE\")\n        cases = [(fc, self.coerce(ta, fa, t)) for fc, (ta, fa) in cases]\n"
                       "        fz = self.coerce(tz, fz, t)\n")),
    ("18.4: all lists are of one type",
     put(CHOOSE_TYPES, CHOOSE_TYPES.replace("            if t is not None and ta != t:\n", "            if t is not None and ta != t and not (is_list(ta) and is_list(t)):\n")
         .replace("        if tz != t:\n", "        if tz != t and not (is_list(tz) and is_list(t)):\n"))),
    ("18.4: a condition is compiled before its value",
     put(CHOOSE_TYPES, CHOOSE_TYPES.replace("            ta, fa = self.cexpr(a)\n", "            fc = self.cbool(cond)\n            ta, fa = self.cexpr(a)\n")
         .replace("self.cbool(cond), fa", "fc, fa"))),
    ("18.4: a condition's type is asked behind all parts",
     put(CHOOSE_TYPES, CHOOSE_TYPES.replace("            cases.append((self.cbool(cond), fa))\n", "            tc, fc = self.cexpr(cond)\n"
         "            self._kinds = getattr(self, \"_kinds\", []) + [tc]\n"
         "            cases.append((fc, fa))\n") + "        if any(x != \"B\" for x in self._kinds):\n            self.refuse(\"TYPE\")\n")),
    ("18.4: the values' types are asked behind all parts",
     put(CHOOSE_TYPES, "            ta, fa = self.cexpr(a)\n            t = ta if t is None or t == ta else \"mixed\"\n            cases.append((self.cbool(cond), fa))\n"
                       "        tz, fz = self.cexpr(e[2])\n        if tz != t:\n            self.refuse(\"TYPE\")\n")),
    ("18.4: Set asks at the first value whether it fits",
     put('                self.refuse("LOOP-VARIABLE", s[1])\n            t, f = self.cvalue(s[2])\n',
         '                self.refuse("LOOP-VARIABLE", s[1])\n            if s[2][0] == "choose":\n                t, f = self.cexpr(s[2][1][0][0])\n'
         "                self.coerce(t, f, var.type)\n            t, f = self.cvalue(s[2])\n")),
    ("18.4: Set looks at its variable behind the value",
     put('            var = self.lookup(s[1])\n            if var.counter:\n                self.refuse("LOOP-VARIABLE", s[1])\n',
         '            if s[2][0] == "choose":\n                self.cvalue(s[2])\n            var = self.lookup(s[1])\n            if var.counter:\n'
         '                self.refuse("LOOP-VARIABLE", s[1])\n')),
    ("18.4: every case is one level more in the tree",
     put(OWN, '        if k == "choose":\n            deep = len(e[1]) + memo[id(e[2])]\n            for i, (a, cond) in enumerate(e[1]):\n'
              "                deep = max(deep, i + 1 + max(memo[id(a)], memo[id(cond)]))\n            memo[id(e)] = deep\n            continue\n" + OWN)),
    ("18.4: the form is an atom position over all its parts",
     put(CHOOSE_END, "                last = self.expr()\n                if self.max_seen + 1 > EXPR_NEST_MAX:\n"
                     "                    raise SyntaxFail(\"\", code=\"EXPRESSION-DEPTH\")\n                return (\"choose\", cases, last)\n")),
    ("18.4: the form is no level of the tree", put(OWN, '        own = 0 if k == "choose" else 1\n')),
    ("18.4: `Set item` takes it", [('                return ("setitem", idx, name, self.expr())\n', '                return ("setitem", idx, name, self.value())\n'),
                                  CASES_IN]),
    ("18.4: `Say` takes it", [('            return ("say", self.expr())\n', '            return ("say", self.value())\n'), CASES_IN]),
    ("18.4: parentheses take it", [("                e = self.expr()\n                self.no_of = saved\n",
                                    "                e = self.value()\n                self.no_of = saved\n"), CASES_IN]),
    ("18.4: a rule's definition takes it", [("        value = self.expr()\n        provided = None\n", "        value = self.value()\n        provided = None\n"),
                                           CASES_IN]),
    ("18.4: a value handed over takes it",
     [(CAT_VALUE, '        a = self.p_cat()\n        if self.take("if"):\n            cond = self.expr()\n            self.need(",", "otherwise")\n'
                  '            return label, ("choose", [(a, cond)], self.p_cat())\n        return label, a\n'), CASES_IN]),
    # ------------------------------------------------------------ 18.5
    ("18.5: a half goes to the even digit", put(HALF, "    if 2 * rest > abs(den) or (2 * rest == abs(den) and kept % 2):\n")),
    ("18.5: a half goes towards zero", put(HALF, "    if 2 * rest > abs(den):\n")),
    ("18.5: a half goes up, also below zero", put(HALF, "    if 2 * rest > abs(den) or (2 * rest == abs(den) and not below):\n")),
    ("18.5: the digits behind are cut off", put(HALF, "    if False:\n")),
    ("18.5: a 0 below zero keeps its sign", put(SIGN, 'return ("-" if below else "") + digits')),
    ("18.5: the Float -0.0 keeps its sign",
     put(STORED, STORED.replace('            return decimals_text(ratio[0], ratio[1], n).encode("ascii")\n',
                                '            return (b"-" if t == "F" and v == 0 and NR.f_bits(v) >> 63 else b"") + decimals_text(ratio[0], ratio[1], n).encode("ascii")\n'))),
    ("18.5: the sign is that of A", put("    below = (num < 0) != (den < 0)\n", "    below = num < 0\n")),
    ("18.5: a Float by its shortest text",
     put(STORED, STORED.replace("            return decimals_text(", '            if t == "F":\n                short = Fraction(repr(v))\n'
                                "                ratio = (short.numerator, short.denominator)\n            return decimals_text("))),
    ("18.5: a Fix by the number that was written (4 places)",
     put(STORED, STORED.replace("            return decimals_text(", '            if t == "X":\n                near = round(Fraction(v, ONE) * 10000)\n'
                                "                ratio = (near, 10000)\n            return decimals_text("))),
    ("18.5: a division of whole numbers must be exact", put(WHOLE, "            whole = False\n")),
    ("18.5: a division with a Fix is exact too",
     [(WHOLE, '            whole = ta in "IX" and tb in "IX"\n'),
      ("                a = fa(rt)\n                b = fb(rt)\n                rt.ops += 2 if late else 1\n",
       '                a = fa(rt) * (1 if ta == "X" else ONE)\n                b = fb(rt) * (1 if tb == "X" else ONE)\n'
       '                rt.ops += (ta != tb) + (2 if late else 1)\n')]),
    ("18.5: a quotient of whole numbers is worked out as a Fix first",
     put('                return decimals_text(a, b, n).encode("ascii")\n',
         '                return decimals_text(round(Fraction(a, b) * ONE), ONE, n).encode("ascii")\n')),
    ("18.5: only a division without parentheses", put(INNER, "        inner = e[2]\n        whole = False\n")),
    ("18.5: a minus before the division belongs to it",
     put(INNER, '        inner = unparen(e[2])\n        if inner[0] == "neg" and unparen(inner[1])[:2] == ("bin", "/"):\n            d = unparen(inner[1])\n'
                '            inner = ("bin", "/", ("neg", d[2]), d[3])\n        whole = False\n')),
    ("18.5: a conversion on top of the division is looked through",
     put(INNER, '        inner = unparen(e[2])\n        while inner[0] == "conv":\n            inner = unparen(inner[3])\n        whole = False\n')),
    ("18.5: divisions inside E are not asked to be exact",
     [(INNER, '        inner = unparen(e[2])\n        while inner[0] == "bin" and inner[1] in "+/" and unparen(inner[3])[:2] == ("bin", "/"):\n'
              '            d = unparen(inner[3])\n            inner = ("bin", "/", ("bin", "+", ("bin", "*", inner[2], d[3]), d[2]), d[3])\n        whole = False\n')]),
    ("18.5: `the quotient of` is such a division", put(INNER, '        inner = unparen(e[2])\n        if inner[0] == "quot":\n'
                                                               '            inner = ("bin", "/", inner[1], inner[2])\n        whole = False\n')),
    ("18.5: a rule that ends in a division is one",
     put(INNER, '        inner = unparen(e[2])\n        if inner[0] == "use" and inner[1] in self.rule_defs:\n            inner = ("bin", "/", ("num", "10"), inner[2])\n'
                "        whole = False\n")),
    ("18.5: the quotient of whole numbers may overflow",
     put('                return decimals_text(a, b, n).encode("ascii")\n',
         '                if abs(a) // abs(b) > I64_MAX:\n                    raise Refusal("OVERFLOW")\n                return decimals_text(a, b, n).encode("ascii")\n')),
    ("18.5: N from 0", put(N_RANGE, '        n = n or "0"\n        if len(n) != 1:\n')),
    ("18.5: N without an upper end", put(N_RANGE, "        if not n:\n")),
    ("18.5: an N out of range is SYNTAX", put(N_POINT, '            if "." in nx[1].text or not 1 <= int(nx[1].text) <= 9:\n                self.fail("N")\n')),
    ("18.5: an N with a point is LITERAL-RANGE", put(N_POINT, "")),
    ("18.5: N before the type of E", [(N_TYPE, ""), ("        n = int(n)\n        if whole:\n", "        n = int(n)\n" + N_TYPE + "        if whole:\n")]),
    ("18.5: N behind the rest of the statement's parts",
     [(N_RANGE, '        if len(n) != 1 or n == "0":\n            self._n_late = True\n            n = "1"\n        if False:\n'),
      ("            return self.x_say(c, t, f)\n", "            if getattr(self, \"_n_late\", False):\n                self.refuse(\"LITERAL-RANGE\")\n"
                                                  "            return self.x_say(c, t, f)\n")]),
    ("18.5: the form takes all parts joined before it",
     put(CAT_FIRST, CAT_FIRST.replace("p_part", "p_sum").replace("        return parts[0] if", "        whole = parts[0] if")
         + "        nx = self.t[self.i:self.i + 3]\n        if len(nx) == 3 and nx[0].low == \"to\" and nx[1].kind == \"num\" and nx[2].low == \"decimals\" "
           "and \".\" not in nx[1].text:\n            self.i += 3\n            return (\"todec\", nx[1].text, whole)\n        return whole\n")),
    ("18.5: the form takes the last term only",
     put("            else:\n                return a\n\n    def p_unary(self):\n",
         "            else:\n                nx = self.t[self.i:self.i + 3]\n                if len(nx) == 3 and nx[0].low == \"to\" and nx[1].kind == \"num\" "
         "and nx[2].low == \"decimals\" and \".\" not in nx[1].text:\n                    self.i += 3\n                    return (\"todec\", nx[1].text, a)\n"
         "                return a\n\n    def p_unary(self):\n")),
    ("18.5: an operand takes it without parentheses",
     put('            a = self.p_sum()\n            self.need("and")\n            return ("bin", "+", a, self.p_sum())\n',
         '            a = self.p_part()\n            self.need("and")\n            return ("bin", "+", a, self.p_part())\n')),
    ("18.5: a part takes it more than once", [(PART, "        a = self.p_sum()\n        while True:\n            nx = self.t[self.i:self.i + 3]\n"
     "            if not (len(nx) == 3 and nx[0].low == \"to\" and nx[1].kind == \"num\" and nx[2].low == \"decimals\" and \".\" not in nx[1].text):\n"
     "                break\n            self.i += 3\n            a = (\"todec\", nx[1].text, a)\n        nx = self.t[self.i:self.i + 3]\n")]),
    ("18.5: a loop's bound takes it without parentheses",
     put("        lo = self.p_sum()\n        self.need(\"to\")\n        hi = self.p_sum()\n",
         "        lo = self.p_part()\n        self.need(\"to\")\n        hi = self.p_part()\n")),
    ("18.5: a list's item takes it without parentheses",
     put('            items = [self.p_sum()]\n            while self.op(",") and list_goes_on(self.peek(1)):\n                self.i += 1\n                items.append(self.p_sum())\n',
         '            items = [self.p_part()]\n            while self.op(",") and list_goes_on(self.peek(1)):\n                self.i += 1\n                items.append(self.p_part())\n')),
    ("18.5: `Append … to` keeps the first `to`",
     put('            e = self.expr()\n            self.need("to")\n            return ("append", e, self.ident())\n',
         '            k = self.i\n            e = self.expr()\n            if e[0] == "todec":\n                self.i = k\n                e = self.p_sum()\n'
         '            self.need("to")\n            return ("append", e, self.ident())\n')),
    ("18.5: the division counts nothing", put(QUOTIENT, QUOTIENT.replace("                rt.ops += 2 if late else 1\n", ""))),
    ("18.5: the text counts nothing", put(QUOTIENT, QUOTIENT.replace("                rt.ops += 0 if late else 1\n", "")) +
     put(STORED, STORED.replace("            rt.ops += 1\n", ""))),
    ("18.5: NOT-FINITE before the text's count",
     put(STORED, STORED.replace("            rt.ops += 1\n            ratio = exact_ratio(t, v)\n", "            ratio = exact_ratio(t, v)\n")
         .replace("            return decimals_text(", "            rt.ops += 1\n            return decimals_text("))),
    ("18.5: an infinity is printed", put('                raise Refusal("NOT-FINITE")\n', '                return to_text(t, v)\n')),
    ("18.5: the form is no level of the tree", put(OWN, '        own = 0 if k == "todec" else 1\n')),
    ("18.5: the division is a level of its own", put('        if inner[0] == "bin" and inner[1] == "/" and "decimals-over-division" not in ALT:\n', "        if False:\n")),
    ("18.5: parentheses around E are levels", put("        inner = unparen(e[2])     # §18.5 item 7: parentheses around the whole of E change nothing\n",
                                                 "        inner = e[2]\n")),
    # ------------------------------------------------------------ 18.6
    ("18.6: a value's event names the To", put(STORE, STORE.replace("rt.event(b\"A\", c,", "rt.event(b\"A\", proc.clause.id,"))),
    ("18.6: a refusal in a value names the To", put(STORE, STORE.replace("raise Stop(e.code, c)", "raise Stop(e.code, proc.clause.id)"))),
    ("18.6: a value counts nothing of its own", put(STORE, STORE.replace("                rt.ops += 1\n", ""))),
    ("18.6: a value leaves no event", put(STORE, "".join(STORE.splitlines(True)[:-1]))),
    ("18.6: a call with values counts nothing for itself", put(PERFORM, PERFORM.replace("            rt.ops += 1\n", "            rt.ops += 0 if values else 1\n"))),
    ("18.6: all values are worked out before the first is stored",
     put(STORE, "            done = []\n            for vid, t, f in values:\n                rt.ops += 1\n                try:\n                    done.append(f(rt))\n"
                "                except Refusal as e:\n                    raise Stop(e.code, c)\n            for (vid, t, f), v in zip(values, done):\n"
                "                rt.vars[vid] = v\n                rt.event(b\"A\", c, u32(vid) + enc(t, v))\n")),
    ("18.6: a promotion counts nothing",
     put(VALUES, VALUES.replace("self.coerce(t, f, p.type)", "(lambda rt, f=f, fn=PROMOTE[p.type]: fn(f(rt))) if t == \"I\" and p.type in \"XF\" else self.coerce(t, f, p.type)"))),
    ("18.6: a value fits its own kind only",
     put(VALUES, VALUES.replace("                values.append(", "                if t != p.type:\n                    self.refuse(\"TYPE\")\n                values.append("))),
    ("18.6: the names are seen behind the To", put(SAVED, SAVED + "            for p in proc.params:\n                saved[0][p.name] = p\n")),
    ("18.6: a name may hide a visible one", put(NAMES, "            for x, t in s[2]:\n" + UNCHECKED)),
    ("18.6: a name may be that of a rule defined later",
     put(NAMES, "            for x, t in s[2]:\n                later = self.rule_defs.pop(x) if x in self.rule_defs and x not in self.rule_compiled else None\n"
                "                proc.params.append(self.declare(x, t, counter=True))\n                if later is not None:\n                    self.rule_defs[x] = later\n")),
    ("18.6: a name may be that of a procedure defined before",
     put(NAMES, "            for x, t in s[2]:\n                known, self.proc_defined = self.proc_defined, {}\n"
                "                proc.params.append(self.declare(x, t, counter=True))\n                self.proc_defined = known\n")),
    ("18.6: a name may not be that of its own procedure",
     put(NAMES, NAMES.replace("                proc.params", '                if x.lower() == name:\n                    self.refuse("REDECLARED", x)\n                proc.params'))),
    ("18.6: two values may have one name", put(NAMES, NAMES.replace("                proc.params", "                self.scopes[-1].pop(x, None)\n                proc.params"))),
    ("18.6: the body may change a value", put(NAMES, NAMES.replace("counter=True", "counter=False"))),
    ("18.6: a Let in the body may take a value's name",
     put("            proc.body = self.compile_block(cl.children)\n",
         "            for ch in cl.children:\n                if ch.stmt[0] == \"let\":\n                    self.scopes[-1].pop(ch.stmt[1], None)\n"
         "            proc.body = self.compile_block(cl.children)\n")),
    ("18.6: the values are numbered from right to left",
     put(NAMES, "            for x, t in reversed(s[2]):\n                proc.params.insert(0, self.declare(x, t, counter=True))\n")),
    ("18.6: the names before the To's place",
     before(PLACE, '            if any(self.find_var(x) is not None for x, _ in s[2]):\n                self.refuse("REDECLARED")\n')),
    ("18.6: the body before the names",
     put(NAMES, "            left = (self.n_vars, self.n_musts, list(self.claim_clauses))\n            for x, t in s[2]:\n" + UNCHECKED
                + "            seen = self.scopes\n            self.compile_block(cl.children)\n            self.cur = cl\n"
                "            self.scopes = [seen[0], {}]\n            proc.params = []\n"
                "            self.n_vars, self.n_musts, self.claim_clauses = left\n" + NAMES)),
    ("18.6: a list may be handed over where nothing else is asked for",
     put(VALUES, VALUES.replace("                values.append(", "                if is_list(t):\n                    values.append((p.vid, t, f))\n"
                                "                    continue\n                values.append("))),
    ("18.6: one name, two procedures by their number of values",
     [('            if name in self.proc_defined:\n                self.refuse("REDECLARED", "procedure \'%s\' defined twice" % name)\n',
       '            if name in self.proc_defined and len(self.proc_defined[name].params) == len(s[2]):\n'
       '                self.refuse("REDECLARED", "procedure \'%s\' defined twice" % name)\n')]),
    ("18.6: how many values before PERFORM-BEFORE-DEFINITION",
     put("            proc = self.proc_defined.get(name)\n",
         "            proc = self.proc_defined.get(name)\n            for other in self.clauses:\n                if other.stmt[0] == \"to\" and other.stmt[1] == name "
         "and len(other.stmt[2]) != len(s[2] or []):\n                    self.refuse(\"VALUE-COUNT\", name)\n")),
    ("18.6: the names of a call before their number", put(GIVEN, GIVEN.splitlines(True)[2] + "".join(GIVEN.splitlines(True)[:2]))),
    ("18.6: the number of values behind the values",
     [(GIVEN, "            self.check_names(proc.params, given)\n"),
      (VALUES, "            for _, e in given[len(proc.params):]:\n                self.cexpr(e)\n" + VALUES + "".join(GIVEN.splitlines(True)[:2]))]),
    ("18.6: no value at all is let through", put(GIVEN, GIVEN.replace("            if len(given)", "            if given and len(given)"))),
    ("18.6: values for a procedure without them are let through", put(GIVEN, GIVEN.replace("            if len(given)", "            if proc.params and len(given)"))),
    ("18.6: whether a value fits behind all values",
     put(VALUES, "            typed = [self.cexpr(e) for _, e in given]\n            for p, (t, f) in zip(proc.params, typed):\n"
                 "                values.append((p.vid, p.type, self.coerce(t, f, p.type)))\n")),
    ("18.6: a kind holds for the names behind it too",
     put('            params.append(self.param())\n            while self.op(",") and not self.kw("do", 1):\n                self.i += 1\n                params.append(self.param())\n',
         '            params.append(self.param())\n            while self.op(",") and not self.kw("do", 1):\n                self.i += 1\n                params.append(self.param())\n'
         '                params[-1] = (params[-1][0], params[-2][1] if params[-1][1] == "I" else params[-1][1])\n') +
     put('            if self.take("and"):\n                params.append(self.param())\n',
         '            if self.take("and"):\n                params.append(self.param())\n'
         '                params[-1] = (params[-1][0], params[-2][1] if params[-1][1] == "I" else params[-1][1])\n')),
    ("18.6: without a kind a value is a fixed number", put('        return self.ident(), kind or "I"\n', '        return self.ident(), kind or "X"\n')),
    ("18.6: `text` is always the kind",
     put('            elif tok.low == "text" and nxt is not None and nxt.kind == "word" and nxt.low not in RESERVED:\n', '            elif tok.low == "text":\n')),
    ("18.6: `text` is never the kind before `text`",
     put('            elif tok.low == "text" and nxt is not None and nxt.kind == "word" and nxt.low not in RESERVED:\n',
         '            elif tok.low == "text" and nxt is not None and nxt.kind == "word" and nxt.low not in RESERVED and nxt.low != "text":\n')),
    ("18.6: a name may not begin with `with`", [(TO_WORDS, 'self.peek().kind == "word" and not self.kw("with"):'),
                                               (CALL_WORDS, 'while not self.at_end() and not self.op(";") and not self.kw("with"):')]),
    ("18.6: the name ends at the last `with`",
     [(TO_WORDS, 'self.peek().kind == "word" and not (words and self.kw("with") and self._last_with()):'),
      (CALL_WORDS, 'while not self.at_end() and not self.op(";") and not (words and self.kw("with") and self._last_with()):'),
      ("    def handed(self):\n", "    def _last_with(self):\n        for t in self.t[self.i + 1:]:\n            if t.text == \";\":\n                break\n"
       "            if t.low == \"with\":\n                return False\n        return True\n\n    def handed(self):\n")]),
    ("18.6: a `with` without a value belongs to the name",
     put(TO_WORDS, 'self.peek().kind == "word" and not (words and self.kw("with") and self.peek(1) is not None and self.peek(1).kind == "word"):')),
    ("18.6: `with`, `items`, `text` and `truth` are reserved", put(RESERVED_END, RESERVED_END.rstrip("\n") + " with items text truth\n")),
    ("18.6: a comma may stand before the `and` of a definition",
     put('            while self.op(",") and not self.kw("do", 1):\n', '            while self.op(",") and not self.kw("do", 1) and not self.kw("and", 1):\n') +
     put('            if self.take("and"):\n                params.append(self.param())\n', '            if self.take(",", "and") or self.take("and"):\n                params.append(self.param())\n')),
    ("18.6: a call may have several `and`",
     put('        if self.take("and"):\n            given.append(self.handed())\n', '        while self.take("and"):\n            given.append(self.handed())\n')),
    ("18.6: a value is a whole condition", put(CAT_VALUE, "        return label, self.expr()\n")),
    ("18.6: a value is a sum, no text joined", put(CAT_VALUE, "        return label, self.p_sum()\n")),
    ("18.6: the values are no children in the tree", put(STMT_CHILDREN, "        return []\n")),
    ("18.6: the values are one level below a node of their own",
     put("    for e in stmt_exprs(st):\n        best = max(best, expr_depth(e))\n",
         "    for e in stmt_exprs(st):\n        best = max(best, expr_depth(e) + (1 if st[0] == \"perform\" else 0))\n")),
    ("18.6: a premise may name any call", put(PREMISE, 'not tgt.stmt[0] == "perform"')),
    ("18.6: a premise may name no call", put(PREMISE, "True")),
    ("18.6: a premise may name a clause that holds a call",
     put(PREMISE, 'not any(p[0] == "perform" and p[2] for p in [tgt.stmt] + inline_parts(tgt.stmt))')),
    ("18.6: a premise that is a call stands before the claim", put(PREMISE, 'not (tgt.stmt[0] == "perform" and tgt.stmt[2] and tgt.id < cl.id)')),
    # ------------------------------------------------------------ 18.7
    ("18.7: names are compared without regard to capitals",
     put(WRONG, "            if (label or \"\").lower() != p.name.lower() and (label is not None or groups.count(g) > 1):\n")),
    ("18.7: named values may stand in any order",
     put(GIVEN, "".join(GIVEN.splitlines(True)[:2]) + "            if sorted(x or \"\" for x, _ in given) == sorted(p.name for p in proc.params):\n"
                "                given = [dict((x, (x, e)) for x, e in given)[p.name] for p in proc.params]\n" + GIVEN.splitlines(True)[2])),
    ("18.7: whole, fixed and float are three groups", put(GROUPS, "        groups = [p.type for p in params]\n")),
    ("18.7: only numbers are named", put(WRONG, '            if label != p.name and (label is not None or (g == "N" and groups.count(g) > 1)):\n')),
    ("18.7: the first of a group needs no name",
     put(WRONG, "            if label != p.name and (label is not None or p is not [x for x, h in zip(params, groups) if h == g][0]):\n")),
    ("18.7: one name in a group is enough",
     put(WRONG, "            if label != p.name and (label is not None or (groups.count(g) > 1 and not any(x for (x, _), h in zip(given, groups) if h == g))):\n")),
    ("18.7: a name that need not stand is not compared", put(WRONG, "            if label != p.name and groups.count(g) > 1:\n")),
    ("18.7: a name that need not stand is refused",
     put(WRONG, "            if (label != p.name and groups.count(g) > 1) or (label is not None and groups.count(g) == 1):\n")),
    ("18.7: every value is named", put(WRONG, "            if label != p.name:\n")),
    ("18.7: no name is ever needed", put(WRONG, "            if label != p.name and label is not None:\n")),
    ("18.7: each name just before its value",
     [(GIVEN, "".join(GIVEN.splitlines(True)[:2])),
      (VALUES, "            for i, (p, (label, e)) in enumerate(zip(proc.params, given)):\n                self.check_names(proc.params, given[:i + 1])\n"
               + "".join(VALUES.splitlines(True)[1:]))]),
    ("18.7: a name counts an operation", put(VALUES, VALUES.replace("self.coerce(t, f, p.type)", "self.coerce(t, f, p.type) if label is None else "
                                                                   "(lambda rt, f=self.coerce(t, f, p.type): (setattr(rt, \"ops\", rt.ops + 1), f(rt))[1])"))),
    ("18.7: a name is a level of the tree",
     put(STMT_CHILDREN, "        return [(\"neg\", e) if x is not None else e for x, e in st[2] or ()]\n")),
    ("18.7: a name is an atom position", put(CAT_VALUE, "        if label is not None:\n            self.enter()\n        x = self.p_cat()\n"
                                                        "        if label is not None:\n            self.leave()\n        return label, x\n")),
    ("18.7: `the` may not stand before a name", put('        k = 1 if self.kw("the") else 0\n', "        k = 0\n")),
    ("18.7: a rule's value may have its name", put(USE_READ, '        self.i += 1\n        if self.op(":", 1):\n            self.i += 2\n        x = self.p_unary()\n')),
    # ------------------------------------------------------------ 18.8
    ("18.8: a rule takes no truth value",
     put("        param = self.param() if self.take(\"of\") else None       # §18.8 item 1\n",
         "        param = self.param() if self.take(\"of\") else None\n        if param and param[1] == \"B\":\n"
         "            self.fail(\"\")\n")),
    ("18.8: the use counts before its value", put(USE_RUN, "            rt.ops += 1\n" + "".join(USE_RUN.splitlines(True)[:4]))),
    ("18.8: the value is worked out for each Define", put(USE_RUN, USE_RUN.replace("                v = fh(rt)\n", "").replace("rt.vars[d.vid] = v", "rt.vars[d.vid] = fh(rt)"))),
    ("18.8: handing the value over counts 1", put(USE_RUN, USE_RUN.replace("                v = fh(rt)\n", "                v = fh(rt)\n                rt.ops += 1\n"))),
    ("18.8: the value leaves an event",
     put(USE_RUN, USE_RUN.replace("                    rt.vars[d.vid] = v\n", "                    rt.vars[d.vid] = v\n"
                                  "                    rt.event(b\"A\", d.cid, u32(d.vid) + enc(takes, v))\n"))),
    ("18.8: the names of all Defines are the same",
     put(TAKES, '        if any(d.stmt[6] is not None and s[6] is not None and d.stmt[6][0] != s[6][0] for d in self.rule_defs[name]):\n'
                '            self.refuse("TYPE")\n' + TAKES)),
    ("18.8: the Defines may take different values", put(TAKES, "        self.rule_takes.setdefault(name, takes)\n")),
    ("18.8: the value's name before its agreement", [(TAKES, ""), (OWN_NAME, OWN_NAME + TAKES)]),
    ("18.8: the definition before the value's name",
     put(OWN_NAME, "        if s[6] is not None:\n            self.scopes[-1][s[6][0]] = Var(s[6][0], 0, takes, True)\n            hide, self.scopes = self.scopes, "
                   "[dict((x, v) for x, v in self.scopes[0].items() if x != s[6][0]), self.scopes[-1]]\n            self.cexpr(s[3])\n            self.scopes = hide\n"
                   "            del self.scopes[-1][s[6][0]]\n" + OWN_NAME)),
    ("18.8: the name is seen behind its Define",
     put(POP, "        kept = self.scopes.pop()\n        self.scopes[-1].update(kept)\n        proviso = make_proviso(provided, unless)          # §11 items 24, 25\n")),
    ("18.8: the proviso does not see the value",
     [(PROVIDED, "        self.scopes.pop()\n" + PROVIDED), (POP, POP.replace("        self.scopes.pop()\n", ""))]),
    ("18.8: the value may have its rule's name",
     put(OWN_NAME, "        own = self.rule_defs.pop(name)\n" + OWN_NAME + "        self.rule_defs[name] = own\n")),
    ("18.8: all Defines share one number", put(OWN_NAME, OWN_NAME + "        if var is not None and self.rule_compiled.get(name):\n            var.vid = self.rule_compiled[name][0].vid\n"
                                                                    "            self.n_vars -= 1\n")),
    ("18.8: the value has no number", put(POP, POP + "        if var is not None:\n            self.n_vars -= 1\n            fv = (lambda rt, g=fv: g(rt))\n")),
    ("18.8: a rule with a value may read no variable",
     put(DEF_VALUE, "is not None else None\n        if s[6] is not None:\n            self.scopes[0], kept = {}, self.scopes[0]\n            self.cexpr(s[3])\n"
                    "            self.scopes[0] = kept\n        tv, fv = self.cexpr(s[3])\n")),
    ("18.8: E is a whole sum", put(USE_READ, "        self.i += 1\n        x = self.p_sum()\n")),
    ("18.8: a conversion takes the use, not E",
     put(USE_READ, "        self.i += 1\n        x = self.p_unary() if self.op(\"-\") else self.p_atom()\n")),
    ("18.8: `to N decimals` belongs to E", put(USE_READ, "        self.i += 1\n        x = self.p_unary()\n        nx = self.t[self.i:self.i + 3]\n"
     "        if len(nx) == 3 and nx[0].low == \"to\" and nx[1].kind == \"num\" and nx[2].low == \"decimals\":\n            self.i += 3\n"
     "            x = (\"todec\", nx[1].text, x)\n")),
    ("18.8: an `of` in the N of an item is the name's", put(USE_OF, '        if not self.kw("of"):\n')),
    ("18.8: in the N of an item parentheses change nothing", put("                self.no_of = False              # §18.8 item 2: 'outside parentheses'\n", "")),
    ("18.8: the N of `Set item` is no such N",
     put("                idx = self.index()          # §11 item 27: a unary, as in the atom\n", "                idx = self.p_unary()\n")),
    ("18.8: the N of `Increase item` is no such N", put("                idx = self.index()          # §11 item 27\n", "                idx = self.p_unary()\n")),
    ("18.8: behind the N of an inner item the outer N is left",
     put("        x = self.p_unary()\n        self.no_of = saved\n        return x\n", "        x = self.p_unary()\n        self.no_of = False\n        return x\n")),
    ("18.8: only `the X of E`, never `X of E`", put("        return self.name_atom(tok.text, count)\n", "        self.leaf(count)\n        return (\"var\", tok.text)\n")),
    ("18.8: a variable with `of` is VALUE-COUNT",
     put(CEXPR_USE, '        if k == "use" and self.find_var(e[1]) is not None:\n            self.refuse("VALUE-COUNT", e[1])\n' + CEXPR_USE)),
    ("18.8: VALUE-COUNT before RULE-BEFORE-DEFINITION",
     put(BEFORE, "        if (self.rule_defs[name][0].stmt[6] is None) != (handed is None):\n            self.refuse(\"VALUE-COUNT\", name)\n" + BEFORE)),
    ("18.8: the value before VALUE-COUNT", put(USE_TYPES, "        if handed is not None:\n            self.cexpr(handed)\n" + USE_TYPES)),
    ("18.8: the value before anything about the rule",
     put(CEXPR_USE, '        if k == "use":\n            self.cexpr(e[2])\n' + CEXPR_USE)),
    ("18.8: a use without a value is let through",
     put(USE_TYPES, USE_TYPES.replace("(takes is None) != (handed is None)", "takes is None and handed is not None"))),
    ("18.8: a value too many is let through",
     put(USE_TYPES, USE_TYPES.replace("(takes is None) != (handed is None)", "takes is not None and handed is None") + "        if takes is None:\n            handed = None\n")),
    ("18.8: a refusal in the value names the Define",
     put(USE_RUN, USE_RUN.replace("                v = fh(rt)\n", "                try:\n                    v = fh(rt)\n                except Refusal as e:\n"
                                  "                    raise Stop(e.code, defs[0].cid)\n"))),
    ("18.8: a promotion at a use counts nothing",
     put(USE_COERCE, "            fh = (lambda rt, g=fh, fn=PROMOTE[takes]: fn(g(rt))) if th == \"I\" and takes in \"XF\" else self.coerce(th, fh, takes)\n")),
    ("18.8: a use is no atom position", put("        if count:\n            self.enter()\n" + USE_READ + "        if count:\n            self.leave()\n        return (\"use\", name, x)\n",
                                            USE_READ + "        return (\"use\", name, x)\n")),
    ("18.8: a use is two atom positions", put("        if count:\n            self.enter()\n" + USE_READ + "        if count:\n            self.leave()\n",
                                              "        self.enter()\n        self.enter()\n" + USE_READ + "        self.leave()\n        self.leave()\n")),
    ("18.8: the value is no child of the use", put(USE_CHILD, "        return ()\n")),
    # ------------------------------------------------------------ the code's order
    ("18.8: the use's count behind its Defines' values", put(USE_RUN, "".join(USE_RUN.splitlines(True)[:4]))  +
     put("            vals = [d.value(rt) for d in rem]               # all values before any comparison\n",
         "            vals = [d.value(rt) for d in rem]               # all values before any comparison\n            rt.ops += 1\n")),
]

# The same reading in other words: no text can show the change, and no case may notice it.
SAME = [
    ("18.1: S has no scope of its own", put(ARM, "[self.compile_inline(cl, part)]"),
     "S is one statement; what it declares lives in the counter's scope instead, which ends with the clause as well"),
    ("18.2: the list is kept before the loop's count",
     put("            rt.ops += 1\n            for x in list(rt.vars[lvid]):\n", "            kept = list(rt.vars[lvid])\n            rt.ops += 1\n            for x in kept:\n"),
     "nothing that could refuse or leave an event stands between the two (point 21)"),
    ("18.5: exact numbers instead of the next digit", put(HALF, "    if rest * 10 // abs(den) >= 5:\n"),
     "the next digit is 5 or more exactly when what is cut off is a half or more: item 4 says both"),
    ("18.6: a call without `with` has an empty list of values", put('            return ("perform", name, None)\n', '            return ("perform", name, [])\n'),
     "a call that hands over no value and one that has no `with` are one thing (item 2)"),
    ("18.8: the value is handed only to the Defines that a proviso may still let in",
     put(USE_RUN, USE_RUN.replace("                for d in defs:\n", "                for d in [x for x in defs if x.cid]:\n")),
     "every Define has a clause; a Define's name is read in this one Define only, so who else gets the value is not seen"),
]


def differing(twin):
    """The cases that this twin does not meet: (names with a wrong answer, names where it breaks down)."""
    wrong, broken = [], []
    for name, text, seal, exp in TEXTS:
        try:
            prog = twin.compile_text(text, LAW)
            rt, status = twin.execute(prog, LAW, tracing=True)
            got = {"receipt": twin.receipt_text(rt, status, prog, LAW, seal), "output": bytes(rt.out), "trace": "".join(rt.trace)}
        except twin.CompileRefusal as e:
            got = {"refused": e.code}
        except Exception:                   # a plant may break the program where the wrong reading leads nowhere
            broken.append(name)
            continue
        if RUNNER.compare(name, got, exp):
            wrong.append(name)
    return wrong, broken


def load_texts():
    probes = os.path.join(HERE, "probes5")
    expected = RUNNER.load(os.path.join(probes, "expected.json"))
    out = []
    for name in sorted(expected):
        text = RUNNER.read_text(os.path.join(probes, name + ".orl"))
        out.append((name, text, hashlib.sha256(text.encode("utf-8")).hexdigest(), expected[name]))
    return out


TEXTS = load_texts()


def planted(source, what, changes):
    text = source
    for old, new in changes:
        if text.count(old) != 1:
            raise SystemExit("plant %r: its passage stands %d times in twin.py: %r" % (what, text.count(old), old[:80]))
        text = text.replace(old, new)
    if text == source:
        raise SystemExit("plant %r changes nothing" % what)
    with contextlib.redirect_stderr(io.StringIO()):
        return differing(module("plant5", TWIN, text))


def short(names):
    return ", ".join(names[:3]) + (", ..." if len(names) > 3 else "")


def main(argv):
    only = argv[argv.index("--only") + 1] if "--only" in argv else ""
    with open(TWIN, "rb") as fh:
        source = fh.read().decode("utf-8")
    wrong, broken = differing(module("twin", TWIN, source))
    clean = not wrong and not broken
    print("%-66s %s" % ("the twin as it is", "clean" if clean else "DIFFERS: " + ", ".join(wrong + broken)))
    missed = noticed_same = 0
    caught = {}
    for what, changes in PLANTS:
        if only not in what:
            continue
        wrong, broken = planted(source, what, changes)
        if wrong:
            line = "noticed by %d: %s" % (len(wrong), short(wrong))
            if len(wrong) == 1:
                caught.setdefault(wrong[0], []).append(what)
        else:
            missed += 1
            line = "ONLY BREAKS: " + short(broken) if broken else "MISSED"
        print("%-66s %s" % (what, line))
    for what, changes, why in SAME:
        if only not in what:
            continue
        wrong, broken = planted(source, what, changes)
        noticed_same += 1 if wrong or broken else 0
        print("%-66s %s" % ("same: " + what, "NOTICED by " + short(wrong + broken) if wrong or broken else "not noticed: " + why))
    print("%d plants, %d missed; %d changes that are the same reading, %d noticed; the twin %s; %d cases, %d of them the only one "
          "to notice some plant" % (len(PLANTS), missed, len(SAME), noticed_same, "clean" if clean else "differs", len(TEXTS), len(caught)))
    return 1 if (missed or noticed_same or not clean) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

#!/usr/bin/env python3
"""Do the round-6 cases notice a twin that reads SPEC §19 wrongly? (After plants5.py.)

usage: python plants6.py [--only TEXT]

Each plant is twin.py with one or more passages exchanged for a wrong reading of §19. It is compiled in memory
(nothing is written), and run on every case of probes6/, events and payloads compared, and on the cases of bound6.py
(their names begin with "bound:"). A plant that no case notices is printed as MISSED; one that is noticed only
because the changed program breaks down (a Python error, not a wrong answer) is printed as ONLY BREAKS and counts as
missed too. The list SAME holds changes that are the same reading in other words: each must be noticed by no case, and
its reason stands with it. The first line runs twin.py unchanged, which must differ nowhere.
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
BOUND = module("bound6", os.path.join(HERE, "bound6.py"))

RESERVED_END = "seal computation theorem owner certificate agreement decimals are floats negation increase decrease\n"
# the parser
FIRST = '''        if not self.kw("from"):             # §19.1 item 1: anything else goes on to 'of the rows'
            return self.rows_loop(name)
'''
HEAD = '''        names = [first]
        while self.take(","):
            names.append(self.ident())
        if self.take("and"):
            names.append(self.ident())
        self.need("of", "the", "rows")
'''
ROWS = '''        while self.seq(",", "("):
            self.i += 1
            rows.append(self.row())
        if self.take("and"):
            rows.append(self.row())
'''
AFTER_AND = 'while "rows-after-and" in ALT and self.seq(",", "("):'
ROW = '''        self.need("(")
        values = [self.row_value()]
        while self.take(","):
            values.append(self.row_value())
        self.need(")")
        return values
'''
BODY = '''        s = self.arm()
        self.need_end()
        return ("forrows", names, rows, s)
'''
LABEL = '''        label = self.value_name()
        minus = self.take("-")
        tok = self.peek()
'''
NUM = '        if tok is not None and tok.kind == "num":\n            e = ("num", tok.text)\n'
STR = '        elif tok is not None and tok.kind == "str" and not minus:\n'
RESERVED_LABEL = 'tok.low not in RESERVED and self.op(":", k + 1):'
INLINE = '    elif k == "forrows":\n        out = [stmt[3]]\n'
SHAPE = '''                if needs and not cl.children:
                    self.refuse("EMPTY-BLOCK", clause=cl)
                if not needs and cl.children:
'''
TREE = '            best = max(best, stmt_depth(part, roots))\n'
# the compiler
PLACE = '''        if "loop-parts-first" not in ALT:
            self.loop_place()
        kinds = '''
KINDS = '{"str": "T", "bool": "B"}.get(e[0], "I") for _, e in s[2][0]]\n'
DECLARE = "        names = [self.declare(x, t, counter=True) for x, t in zip(s[1], kinds)]\n"
EACH_ROW = "        for row in s[2]:\n            if len(row) != len(names):\n"
COUNTED = '''            if len(row) != len(names):
                self.refuse("VALUE-COUNT", "%d names, a row of %d" % (len(names), len(row)))
'''
NAMED = "            self.check_names(names, row)\n"
TYPED = '''                t, f = self.cexpr(e)
                if not rows:
                    var.type = t
                elif t != var.type:                     # as it is written, nothing promoted
                    self.refuse("TYPE", "%s under %s" % (tname(t), tname(var.type)))
                values.append((var.vid, t, f))
'''
MANY = '''        if len(rows) > LIST_MAX:
            self.refuse("LITERAL-RANGE", "%d rows" % len(rows))
'''
LOOP = '''        body = self.loop_body(cl, s[3])
        self.scopes.pop()
        return self.x_forrows(cl.id, rows, body)
'''
PREMISE = '''                if tgt.stmt[0] == "forrows":            # §19.1 item 9: a loop over rows, in either form
                    continue
'''
STORE = '''            for row in rows:
                for vid, t, f in row:
                    rt.ops += 1
                    v = f(rt)
                    rt.vars[vid] = v
                    rt.event(b"A", c, u32(vid) + enc(t, v))
                for st in body:
                    st(rt)
'''
# the characters
CHARS = '    return [ch.encode("utf-8") for ch in v.decode("utf-8")]\n'
TAKE_TEXT = '''            if v.type == "T" and text:
                return Var(v.name, v.vid, "LT", v.counter)
'''
ITEM_NAME = '            if "item-of-literal" in ALT and tok is not None and tok.kind == "str":\n'
ITEM = '''                idx = fi(rt)
                rt.ops += 1
                lst = characters(get(rt)) if text else get(rt)
                if idx < 1 or idx > len(lst):
                    raise Refusal("INDEX-OUT-OF-RANGE")
                return lst[idx - 1]
'''
LENGTH = '''                rt.ops += 1
                return len(characters(rt.vars[vid])) if text else len(rt.vars[vid])
'''
LEN_NODE = '            return ("len", self.ident())\n'
LEN_LOOKUP = "            var = self.lookup_list(e[1])     # a list (§11 item 44) or a text (§19.2 item 2)\n"
OVER = "            over = self.lookup_list(s[2])\n"
LIVE = "            for ch in characters(rt.vars[tvid]):\n"
CHAR_LOOP = '''            for ch in characters(rt.vars[tvid]):
                rt.ops += 1
                rt.vars[vid] = ch
                rt.event(b"A", c, u32(vid) + enc("T", ch))
'''
READ_ONLY = '            if var.counter and not self.text_item(var):         # §11 item 29: before the list type\n'
SETITEM = '''            var = self.lookup(s[2])
''' + READ_ONLY + '''                self.refuse("LOOP-VARIABLE", s[2])
'''
INCITEM = '''            var = self.lookup(s[3])
''' + READ_ONLY + '''                self.refuse("LOOP-VARIABLE", s[3])
'''
SET_INDEX = '''            ti, fi = self.cexpr(s[1])                   # §13: I, then X, then E
'''
APPEND = "            var = self.lookup_list(s[2], text=False)\n"
REMOVE = "            var = self.lookup_list(s[1], text=False)\n"
SUM = "        var = self.lookup_list(name, text=False)\n        vid = var.vid\n"
LIST_TYPES = '''            if not ts <= set(ELEM_TYPES):
'''
HELPERS = 'BLOCK = ("block",)\n'
NAMES_OWN = '''            for var, (label, _) in zip(names, row):
                if %s:
                    self.refuse("VALUE-NAME")
'''


def put(old, new):
    return [(old, new)]


def before(old, more):
    return [(old, more + old)]


def named(test):
    """The names of a row asked for by another test; g(v) is the group of a name, `many` those that hold two or more."""
    return put(NAMED, "            def g(v):\n                return \"N\" if v.type in NUMERIC else v.type\n"
               "            gs = [g(v) for v in names]\n            many = set(x for x in gs if gs.count(x) > 1)\n" + NAMES_OWN % test)


PLANTS = [
    # ------------------------------------------------------------ 19.1, the grammar
    ("19.1: `rows` is read only as it is spelled", put(HEAD, HEAD.replace('        self.need("of"', '        if self.peek(2) is None or self.peek(2).text != "rows":\n'
                                                                         '            self.fail("rows")\n        self.need("of"'))),
    ("19: `rows` is a reserved word", put(RESERVED_END, RESERVED_END.rstrip("\n") + " rows\n")),
    ("19.1: `the` may be left out before `rows`", put(HEAD, HEAD.replace('        self.need("of", "the", "rows")\n',
                                                                         '        self.need("of")\n        self.take("the")\n        self.need("rows")\n'))),
    ("19.1: a second name may go on to `in`", put(HEAD, HEAD.replace('        self.need("of"', '        if self.take("in"):\n            over = self.ident()\n            self.need(",")\n'
                                                                     '            return ("forin", first, over, self.arm())\n        self.need("of"'))),
    ("19.1: a second name may go on to `from`", put(HEAD, HEAD.replace('        self.need("of"', '        if self.take("from"):\n            lo = self.p_sum()\n            self.need("to")\n'
                                                                       '            hi = self.p_sum()\n            self.need(",")\n            return ("for", first, lo, hi, self.arm())\n        self.need("of"'))),
    ("19.1: a first name `in` begins the loop over a list", put('        self.need("each")\n        name = self.ident()\n',
                                                                 '        self.need("each")\n        if self.kw("in"):\n            self.fail("a name expected")\n        name = self.ident()\n')),
    ("19.1: the last name of the head needs its `and`", put(HEAD, HEAD.replace('        if self.take("and"):\n', '        if len(names) > 1 and not self.kw("and"):\n            self.fail("and")\n        if self.take("and"):\n'))),
    ("19.1: a comma may stand before the `and` of the head", put(HEAD, HEAD.replace('while self.take(","):', 'while self.op(",") and not self.kw("and", 1) and self.take(","):')
                                                                 .replace('if self.take("and"):', 'if self.take(",", "and") or self.take("and"):'))),
    ("19.1: the last row needs its `and`", put(ROWS, ROWS.replace('        if self.take("and"):\n', '        if len(rows) > 1 and not self.kw("and"):\n            self.fail("and")\n        if self.take("and"):\n'))),
    ("19.1: a comma may stand before the `and` between rows", put(ROWS, ROWS.replace('if self.take("and"):', 'if self.take(",", "and") or self.take("and"):'))),
    ("19.1: `and` may stand between any two rows", put(ROWS, ROWS.replace('if self.take("and"):', 'while self.take("and"):'))),
    ("19.1: a row may follow the row that `and` brought", put(AFTER_AND, 'while self.seq(",", "("):')),
    ("19.1: the comma behind a row always goes on to a row", put(ROWS, ROWS.replace('self.seq(",", "(")', 'self.op(",")'))),
    ("19.1: a row may be empty", put(ROW, ROW.replace('        values = [', '        if self.take(")"):\n            return []\n        values = ['))),
    ("19.1: one value needs no parentheses", put(ROW, '        if not self.op("("):\n            return [self.row_value()]\n' + ROW)),
    ("19.1: a value is any sum", put(LABEL, LABEL.splitlines(True)[0] + "        return label, self.p_sum()\n" + "".join(LABEL.splitlines(True)[1:]))),
    ("19.1: a value is a value of the language, a name excepted",
     put(LABEL, LABEL.splitlines(True)[0] + '        e = self.p_unary()\n        if e[0] == "var":\n            self.fail("a name")\n        return label, e\n' + "".join(LABEL.splitlines(True)[1:]))),
    ("19.1: a value is read as an expression, and looked at afterwards",
     put(LABEL, LABEL.splitlines(True)[0] + '        e = self.p_sum()\n        if e[0] not in ("num", "str", "bool") and not (e[0] == "neg" and e[1][0] == "num"):\n'
         '            self.fail("written out")\n        return label, e\n' + "".join(LABEL.splitlines(True)[1:]))),
    ("19.1: a value may be a name", put(STR, '        elif tok is not None and tok.kind == "word" and tok.low not in RESERVED:\n            e = ("var", tok.text)\n' + STR)),
    ("19.1: a value may be a name, which is TYPE", put(STR, '        elif tok is not None and tok.kind == "word" and tok.low not in RESERVED:\n            e = ("neg", ("str", b""))\n' + STR)),
    ("19.1: a value may have several minuses", put(LABEL, LABEL.replace('        tok = self.peek()\n', '        while self.take("-"):\n            pass\n        tok = self.peek()\n'))),
    ("19.1: a minus may stand before a text, which is TYPE", put(STR, STR.replace(" and not minus", ""))),
    ("19.1: `the` may not stand before a name in a row", before(LABEL, '        if self.kw("the"):\n            self.fail("a value")\n')),
    ("19.1: `true` and `false` are read as they are spelled", put('tok.low in ("true", "false") and not minus:', 'tok.text in ("true", "false") and not minus:')),
    ("19.1: a reserved word before `:` is a wrong name", put(RESERVED_LABEL, 'self.op(":", k + 1):')),
    ("19.1: nobody looks into S for unknown procedures in phase 3", put("        for part in [st] + inline_parts(st):\n            if part[0] == \"perform\"",
                                                                        "        for part in [st] + ([] if st[0] == \"forrows\" else inline_parts(st)):\n            if part[0] == \"perform\"")),
    ("19.1: the block may be empty", put(SHAPE, SHAPE.replace("if needs and not cl.children:", 'if needs and not cl.children and k != "forrows":'))),
    ("19.1: clauses may stand below the form with S", put(SHAPE, SHAPE.replace("if not needs and cl.children:", 'if not needs and cl.children and k != "forrows":'))),
    ("19.1: the shape is asked behind the rows", put(SHAPE, SHAPE.replace("not cl.children:", 'not cl.children and k != "forrows":').replace("and cl.children:", 'and cl.children and k != "forrows":')) +
     put(LOOP, '        if (s[3] is BLOCK) != bool(cl.children):\n            self.refuse("EMPTY-BLOCK" if s[3] is BLOCK else "UNEXPECTED-CHILDREN")\n' + LOOP)),
    ("19.1: S is no child of the loop's node", put("    for part in inline_parts(st):\n        if \"tree-inline-root\" in ALT:\n",
                                                   "    for part in ([] if st[0] == \"forrows\" else inline_parts(st)):\n        if \"tree-inline-root\" in ALT:\n")),
    ("19.1: S stands below the last row in the tree", put(TREE, '            best = max(best, stmt_depth(part, roots) + (1 if st[0] == "forrows" else 0))\n')),
    # ------------------------------------------------------------ 19.1, how many values and their names
    ("19.1: only too many values are VALUE-COUNT", put(COUNTED, COUNTED.replace("!=", ">"))),
    ("19.1: only too few values are VALUE-COUNT", put(COUNTED, COUNTED.replace("!=", "<"))),
    ("19.1: only the first row is counted", put(COUNTED, COUNTED.replace("if len(row)", "if not rows and len(row)"))),
    ("19.1: a wrong number of values is SYNTAX", put(COUNTED, COUNTED.replace("VALUE-COUNT", "SYNTAX"))),
    ("19.1: the names before the number of values", put(COUNTED + NAMED, NAMED + COUNTED)),
    ("19.1: all rows are counted first", put(EACH_ROW, '        for row in s[2]:\n            if len(row) != len(names):\n                self.refuse("VALUE-COUNT")\n' + EACH_ROW)),
    ("19.1: the names of all rows are asked for first",
     put(EACH_ROW, "        for row in s[2]:\n            if len(row) == len(names):\n    " + NAMED + EACH_ROW)),
    ("19.1: names are asked for in the first row only", put(NAMED, "            if not rows:\n    " + NAMED)),
    ("19.1: each row has groups of its own",
     put(NAMED, '            own = [Var(v.name, v.vid, {"str": "T", "bool": "B"}.get(e[0], "I"), True) for v, (_, e) in zip(names, row)]\n            self.check_names(own, row)\n')),
    ("19.1: whole and fixed numbers are two groups", put(KINDS, '{"str": "T", "bool": "B"}.get(e[0], "X" if "." in str(e[1]) else "I") for _, e in s[2][0]]\n') +
     named("label != var.name and (label is not None or [v.type for v in names].count(var.type) > 1)")),
    ("19.1: only numbers are named", named('label != var.name and (label is not None or (g(var) == "N" and "N" in many))')),
    ("19.1: truth values are not named", named('label != var.name and (label is not None or (g(var) != "B" and g(var) in many))')),
    ("19.1: no name is ever needed", named("label != var.name and label is not None")),
    ("19.1: every value is named", named("label != var.name")),
    ("19.1: every value is named where any has to be", named("label != var.name and (label is not None or many)")),
    ("19.1: the first of a group needs no name", named("label != var.name and (label is not None or (g(var) in many and gs.index(g(var)) != names.index(var)))")),
    ("19.1: one name in a group is enough", named("label != var.name and (label is not None or (g(var) in many and not any(x for (x, _), h in zip(row, gs) if h == g(var))))")),
    ("19.1: names are compared without regard to capitals", named('(label or "").lower() != var.name.lower() and (label is not None or g(var) in many)')),
    ("19.1: a name that need not stand is not compared", named("label != var.name and g(var) in many")),
    ("19.1: a name that need not stand is refused", named("(label != var.name and g(var) in many) or (label is not None and g(var) not in many)")),
    ("19.1: named values may stand in any order",
     put(NAMED, '            if sorted(x or "" for x, _ in row) == sorted(v.name for v in names):\n'
         "                row = [dict((x, (x, e)) for x, e in row)[v.name] for v in names]\n" + NAMED)),
    ("19.1: each name just before its value", [(NAMED, ""), (TYPED, "                self.check_names(names[:names.index(var) + 1], row[:names.index(var) + 1])\n"
                                                             "                self.check_names(names, [r if v is var else (v.name, None) for v, r in zip(names, row)])\n" + TYPED)]),
    ("19.1: the values before their names", put(NAMED, "            for _, e in row:\n                self.cexpr(e)\n" + NAMED)),
    # ------------------------------------------------------------ 19.1, the values and their types
    ("19.1: a whole number under a fixed one is promoted",
     put(TYPED, TYPED.replace("                if not rows:\n", '                if rows and t == "I" and var.type in ("X", "F"):\n                    t, f = var.type, promote(f, var.type)\n                if not rows:\n'))),
    ("19.1: the widest type of a column is taken",
     put(DECLARE, DECLARE + "        for j, var in enumerate(names):\n            for row in s[2]:\n                if j < len(row) and \".\" in str(row[j][1][1]):\n"
         "                    var.type = \"X\" if self.decimals == \"fixed\" else \"F\"\n") +
     put(TYPED, TYPED.replace("                if not rows:\n                    var.type = t\n                elif",
                              '                if t == "I" and var.type in ("X", "F"):\n                    t, f = var.type, promote(f, var.type)\n                if'))),
    ("19.1: behind `Decimals are floats` a whole number may stand beside a Float",
     put(TYPED, TYPED.replace("                if not rows:\n", '                if rows and t == "I" and var.type == "F":\n                    t, f = var.type, promote(f, var.type)\n                if not rows:\n'))),
    ("19.1: a name's type is no matter from the second row on", put(TYPED, TYPED.replace("elif t != var.type:", "elif False:"))),
    ("19.1: the type before the value's own check",
     put(TYPED, '                if rows and {"T": "str", "B": "bool"}.get(var.type, "num") != (e[1][0] if e[0] == "neg" else e[0]):\n                    self.refuse("TYPE")\n' + TYPED)),
    ("19.1: the own checks of a whole row before its types", put(NAMED, NAMED + "            for _, e in row:\n                self.cexpr(e)\n")),
    ("19.1: the least whole number may be written out",
     put(TYPED, "                if e == (\"neg\", (\"num\", \"9223372036854775808\")):\n                    e = (\"bin\", \"-\", (\"neg\", (\"num\", \"9223372036854775807\")), (\"num\", \"1\"))\n" + TYPED)),
    ("19.1: a decimal in a row is none for `Decimals are`", put(LOOP, "        self.decimal_seen = False\n" + LOOP)),
    ("19.1: a decimal in a row is Fix in either mode", put(TYPED, TYPED.replace("                t, f = self.cexpr(e)\n",
     '                mode, self.decimals = self.decimals, "fixed"\n                t, f = self.cexpr(e)\n                self.decimals = mode\n'))),
    ("19.1: a text in a row has no bound", put(TYPED, TYPED.replace("self.cexpr(e)", '(("T", const(e[1])) if e[0] == "str" else self.cexpr(e))'))),
    ("19.1: a text in a row is bounded by its characters", put(TYPED, TYPED.replace("self.cexpr(e)", '(("T", const(e[1])) if e[0] == "str" and len(characters(e[1])) <= TEXT_MAX else self.cexpr(e))'))),
    ("19.1: no bound on the rows", put(MANY, "")),
    ("19.1: the bound is on the values", put(MANY, MANY.replace("if len(rows) >", "if sum(map(len, rows)) >"))),
    ("19.1: as many rows as the bound are refused", put(MANY, MANY.replace(">", ">="))),
    ("19.1: the rows are counted before they are looked at", [(MANY, ""), (DECLARE, DECLARE + MANY.replace("len(rows)", "len(s[2])"))]),
    ("19.1: the rows are counted behind S", [(MANY, ""), (LOOP, LOOP.replace("        self.scopes.pop()\n", MANY + "        self.scopes.pop()\n"))]),
    # ------------------------------------------------------------ 19.1, the loop's names, its place, its body
    ("19.1: the names behind the rows",
     put(DECLARE, "        hidden = self.scopes\n        self.scopes = [{}]\n        rules, self.rule_defs = self.rule_defs, {}\n"
                  "        names = []\n        for x, t in zip(s[1], kinds):\n            names.append(Var(x, None, t, True))\n        self.scopes, self.rule_defs = hidden, rules\n") +
     put(LOOP, "        for n, v in enumerate(names):\n            v.vid = self.declare(v.name, v.type, counter=True).vid\n"
               "        rows = [[(v.vid, t, f) for v, (_, t, f) in zip(names, row)] for row in rows]\n" + LOOP)),
    ("19.1: a name may stand twice in the head",
     put(DECLARE, "        names = []\n        for x, t in zip(s[1], kinds):\n            self.scopes[-1].pop(x, None)\n            names.append(self.declare(x, t, counter=True))\n")),
    ("19.1: a name may be that of a rule defined later",
     put(DECLARE, "        rules = self.rule_defs\n        self.rule_defs = dict((k, v) for k, v in rules.items() if v[0].id < cl.id)\n" + DECLARE + "        self.rule_defs = rules\n")),
    ("19.1: a name may be changed", put(DECLARE, DECLARE.replace(", counter=True", ""))),
    ("19.1: the names are seen behind the loop", put(LOOP, LOOP.replace("        self.scopes.pop()\n", "        gone = self.scopes.pop()\n        self.scopes[-1].update(gone)\n"))),
    ("19.1: S may declare a name of the head anew",
     put(LOOP, "        kept = self.scopes[-1]\n        if s[3] is not BLOCK and s[3][0] == \"let\":\n            self.scopes[-1] = dict((x, v) for x, v in kept.items() if x != s[3][1])\n" + LOOP)),
    ("19.1: the names are numbered behind those of the body",
     put(LOOP, LOOP.replace("        self.scopes.pop()\n", "        self.scopes.pop()\n        new = dict((v.vid, self.n_vars + n) for n, v in enumerate(names))\n        self.n_vars += len(names)\n"
                            "        rows = [[(new[vid], t, f) for vid, t, f in row] for row in rows]\n"))),
    ("19.1: the loop's place is not asked", put(PLACE, "        kinds = ")),
    ("19.1: the loop's place behind its names", [(PLACE, "        kinds = "), (DECLARE, DECLARE + "        self.loop_place()\n")]),
    ("19.1: the loop counts nothing for LOOP-NESTING inside it", put(LOOP, "        self.loop_depth -= 1\n" + LOOP.replace("        self.scopes.pop()\n", "        self.loop_depth += 1\n        self.scopes.pop()\n"))),
    ("19.1: S before the rows", put(EACH_ROW, "        n0, c0, m0 = self.n_vars, len(self.claim_clauses), self.n_musts\n        self.loop_body(cl, s[3])\n        self.n_vars, self.n_musts = n0, m0\n"
                                             "        del self.claim_clauses[c0:]\n" + EACH_ROW)),
    # ------------------------------------------------------------ 19.1, running
    ("19.1: a row counts 1 beside its values", put(STORE, STORE.replace("            for row in rows:\n", "            for row in rows:\n                rt.ops += 1\n"))),
    ("19.1: a turn counts 1, however many values", put(STORE, STORE.replace("                for vid, t, f in row:\n                    rt.ops += 1\n", "                rt.ops += 1\n                for vid, t, f in row:\n"))),
    ("19.1: a value counts nothing", put(STORE, STORE.replace("                    rt.ops += 1\n", ""))),
    ("19.1: the loop itself counts nothing", put("            rt.ops += 1\n" + STORE, STORE)),
    ("19.1: a minus counts nothing", put(TYPED, TYPED.replace("                if not rows:\n", '                if e[0] == "neg":\n                    f = (lambda rt, g=f: (g(rt), setattr(rt, "ops", rt.ops - 1))[0])\n                if not rows:\n'))),
    ("19.1: a minus is 0 less the number", put(TYPED, TYPED.replace("self.cexpr(e)", 'self.cexpr(("bin", "-", ("num", "0"), e[1]) if e[0] == "neg" else e)'))),
    ("19.1: a value leaves no event", put(STORE, STORE.replace('                    rt.event(b"A", c, u32(vid) + enc(t, v))\n', ""))),
    ("19.1: only a value that is new leaves an event", put(STORE, STORE.replace("                    rt.vars[vid] = v\n                    rt.event(", "                    old = rt.vars[vid]\n                    rt.vars[vid] = v\n                    if old != v:\n                        rt.event("))),
    ("19.1: the events of a row name the block's first clause", put(LOOP, LOOP.replace("cl.id, rows", "(cl.children[0].id if cl.children else cl.id), rows"))),
    ("19.1: the body runs behind each value", put(STORE, STORE.replace("                for st in body:\n                    st(rt)\n", "                    for st in body:\n                        st(rt)\n"))),
    ("19.1: what S leaves names a clause of its own", put(LOOP, LOOP.replace("self.loop_body(cl, s[3])", "self.loop_body(cl if s[3] is BLOCK else Clause(cl.id + 1, cl.label, cl.line, cl.text, cl.stmt), s[3])"))),
    ("19.1: the rows are taken from the last to the first", put(STORE, STORE.replace("for row in rows:", "for row in rows[::-1]:"))),
    # ------------------------------------------------------------ 19.1, premises
    ("19.1: a premise may not name the loop", put(PREMISE, "")),
    ("19.1: a premise may name the form with a block only", put(PREMISE, PREMISE.replace('== "forrows":', '== "forrows" and tgt.stmt[3] is BLOCK:'))),
    ("19.1: a premise may name the form with S only", put(PREMISE, PREMISE.replace('== "forrows":', '== "forrows" and tgt.stmt[3] is not BLOCK:'))),
    ("19.1: a premise may name the loop only from behind it", put(PREMISE, PREMISE.replace('== "forrows":', '== "forrows" and tgt.id < cl.id and not stands_below(cl, tgt):'))),
    ("19.1: a premise may not name the claim's own loop", put(PREMISE, PREMISE.replace('== "forrows":', '== "forrows" and tgt is not cl:'))),
    ("19.1: a premise may name a loop with bounds", put(PREMISE, PREMISE.replace('== "forrows":', 'in ("forrows", "for"):'))),
    ("19.1: a premise may name a loop over a text", put(PREMISE, PREMISE.replace('== "forrows":', 'in ("forrows", "forin"):'))),
    # ------------------------------------------------------------ 19.2, what a character is
    ("19.2: the length is in bytes", put(LENGTH, LENGTH.replace("len(characters(rt.vars[vid]))", "len(rt.vars[vid])"))),
    ("19.2: the length is in units of 16 bits", put(LENGTH, LENGTH.replace("len(characters(rt.vars[vid]))", 'len(rt.vars[vid].decode("utf-8").encode("utf-16-le")) // 2'))),
    ("19.2: the length leaves out accents typed apart",
     put(LENGTH, LENGTH.replace("len(characters(rt.vars[vid]))", 'sum(0 if __import__("unicodedata").combining(x) else 1 for x in rt.vars[vid].decode("utf-8"))'))),
    ("19.2: the length is that of the composed text", put(LENGTH, LENGTH.replace("len(characters(rt.vars[vid]))", 'len(__import__("unicodedata").normalize("NFC", rt.vars[vid].decode("utf-8")))'))),
    ("19.2: joiners do not count", put(LENGTH, LENGTH.replace("len(characters(rt.vars[vid]))", 'len(rt.vars[vid].decode("utf-8").replace(chr(0x200D), ""))'))),
    ("19.2: a letter takes its accents with it", put(CHARS, '    out = []\n    for ch in v.decode("utf-8"):\n        if out and __import__("unicodedata").combining(ch):\n            out[-1] += ch.encode("utf-8")\n'
                                                            '        else:\n            out.append(ch.encode("utf-8"))\n    return out\n')),
    ("19.2: characters above U+FFFF are two", put(CHARS, '    out = []\n    for ch in v.decode("utf-8"):\n        out += [ch.encode("utf-8")] * (2 if ord(ch) > 0xFFFF else 1)\n    return out\n')),
    ("19.2: a character is a byte", put(CHARS, "    return [v[i:i + 1] for i in range(len(v))]\n")),
    ("19.2: a blank is no character", put(CHARS, '    return [ch.encode("utf-8") for ch in v.decode("utf-8") if ch != " "]\n')),
    # ------------------------------------------------------------ 19.2, length and item
    ("19.2: the length counts nothing", put(LENGTH, LENGTH.replace("                rt.ops += 1\n", "                rt.ops += 0 if text else 1\n"))),
    ("19.2: the length counts 1 for each character", put(LENGTH, LENGTH.replace("                rt.ops += 1\n", "                rt.ops += len(characters(rt.vars[vid])) if text else 1\n"))),
    ("19.2: the length of a number is that of its digits",
     before(LEN_LOOKUP, '            v0 = self.find_var(e[1])\n            if v0 is not None and v0.type in NUMERIC:\n                return "I", (lambda rt: (setattr(rt, "ops", rt.ops + 1), len(to_text(v0.type, rt.vars[v0.vid])))[1])\n')),
    ("19.2: the length of what a rule gives", before(LEN_LOOKUP, '            if self.find_var(e[1]) is None and e[1] in self.rule_defs:\n                fr = self.c_rule(e[1], None)[1]\n                return "I", (lambda rt: len(characters(fr(rt))))\n')),
    ("19.2: the length of a text that is written there",
     put(LEN_NODE, '            if self.peek() is not None and self.peek().kind == "str":\n                return ("num", str(len(self.string().decode("utf-8"))))\n' + LEN_NODE)),
    ("19.2: an item of a text that is written there", put(ITEM_NAME, "            if tok is not None and tok.kind == \"str\":\n")),
    ("19.2: the items are numbered from 0", put(ITEM, ITEM.replace("lst = characters(get(rt)) if text else get(rt)", "lst = characters(get(rt)) if text else get(rt)\n                idx += 1 if text else 0"))),
    ("19.2: item 0 is the last one", put(ITEM, ITEM.replace("if idx < 1 or", "if idx < (0 if text else 1) or"))),
    ("19.2: item -1 is the last one", put(ITEM, ITEM.replace("                if idx < 1", "                if text and -len(lst) <= idx < 0:\n                    return lst[idx]\n                if idx < 1"))),
    ("19.1: `in the rows` is the form too", [(FIRST, ""), ('        if self.take("in"):                 # §18.2 item 1: the word behind X decides\n',
     '        if self.kw("in") and self.kw("the", 1) and self.kw("rows", 2):\n            self.t[self.i] = Tok("word", "of")\n'
     '        if not self.kw("in") and not self.kw("from"):\n            return self.rows_loop(name)\n        if self.take("in"):\n')]),
    ("19.2: the number of an item may go up to the number of bytes",
     put(ITEM, ITEM.replace("                return lst[idx - 1]\n", "                return lst[min(idx, len(lst)) - 1]\n").replace("idx > len(lst)", "idx > len(get(rt))"))),
    ("19.2: an item behind the last one is the empty text", put(ITEM, ITEM.replace("                if idx < 1", "                if text and idx > len(lst):\n                    return b\"\"\n                if idx < 1"))),
    ("19.2: a refused item is not counted", put(ITEM, ITEM.replace('                    raise Refusal("INDEX', '                    rt.ops -= 1 if text else 0\n                    raise Refusal("INDEX'))),
    ("19.2: an item counts as many as the program looks at", put(ITEM, ITEM.replace("                rt.ops += 1\n", "                rt.ops += idx if text and idx > 0 else 1\n"))),
    ("19.2: T before the number of the item", put('        if k == "item":\n', '        if k == "item":\n            self.lookup_list(e[2])\n')),
    ("19.2: a digit is a number beside a number", put("        if ta not in NUMERIC or tb not in NUMERIC:\n", '        if (ta, tb) == ("T", "I"):\n            return "I", (lambda rt, g=fa: int(g(rt))), fb\n        if ta not in NUMERIC or tb not in NUMERIC:\n')),
    ("19.2: there are lists of texts", put(LIST_TYPES, '            if ts == {"T"}:\n                return "LT", (lambda rt: b"".join(f(rt) for _, f in items))\n' + LIST_TYPES)),
    # ------------------------------------------------------------ 19.2, the loop
    ("19.2: the loop goes over a text that is written there",
     put("            over = self.ident()\n", '            if self.peek() is not None and self.peek().kind == "str":\n                chars = [[(None, ("str", ch.encode("utf-8")))] for ch in self.string().decode("utf-8")]\n'
         '                self.need(",")\n                return ("forrows", [name], chars, self.arm())\n            over = self.ident()\n')),
    ("19.2: the loop goes over the text as it is",
     [(HELPERS, HELPERS + "\n\ndef _live(rt, vid):\n    for i in range(20):\n        now = characters(rt.vars[vid])\n        if i >= len(now):\n            return\n        yield now[i]\n"),
      (LIVE, "            for ch in _live(rt, tvid):\n")]),
    ("19.2: the loop stops when its text gets shorter",
     [(HELPERS, HELPERS + "\n\ndef _until(rt, vid):\n    kept = characters(rt.vars[vid])\n    for i, ch in enumerate(kept):\n        if i >= len(characters(rt.vars[vid])):\n            return\n        yield ch\n"),
      (LIVE, "            for ch in _until(rt, tvid):\n")]),
    ("19.2: a character counts nothing", put(CHAR_LOOP, CHAR_LOOP.replace("                rt.ops += 1\n", ""))),
    ("19.2: the loop itself counts nothing", put("            rt.ops += 1\n" + CHAR_LOOP, CHAR_LOOP)),
    ("19.2: a character leaves no event", put(CHAR_LOOP, "".join(CHAR_LOOP.splitlines(True)[:3]))),
    ("19.2: the empty text gives one turn", put(CHAR_LOOP, CHAR_LOOP.replace("characters(rt.vars[tvid]):", 'characters(rt.vars[tvid]) or [b""]:'))),
    ("19.2: the character may be set", put("            var = self.declare(s[1], over.type[1], counter=True)\n", '            var = self.declare(s[1], over.type[1], counter=over.type != "LT")\n')),
    ("19.2: X before T", before(OVER, '            if self.find_var(s[1]) is not None:\n                self.refuse("REDECLARED", s[1])\n')),
    ("19.2: a loop over a text counts nothing for LOOP-NESTING inside it",
     put("            body = self.loop_body(cl, s[3])\n", '            self.loop_depth -= 1 if over.type == "LT" else 0\n            body = self.loop_body(cl, s[3])\n            self.loop_depth += 1 if over.type == "LT" else 0\n')),
    ("19.2: T before the loop's place", put('        if k == "forin":                                # §18.2 item 3: the place, L, X, then the body\n',
                                            '        if k == "forin":\n            self.lookup_list(s[2])\n')),
    # ------------------------------------------------------------ 19.2, only reading
    ("19.2: `Set item I of T` checks what is stored before T", put(SETITEM, "            self.cexpr(s[3])\n" + SETITEM)),
    ("19.2: `Set item I of T` checks T before I", put(SET_INDEX, '            if self.lookup(s[2]).type == "T":\n                self.refuse("TYPE")\n' + SET_INDEX)),
    ("19.2: an item of a loop's or a row's text is TYPE for `Set`", put(SETITEM, SETITEM.replace("not self.text_item(var):", 'var.type != "T":'))),
    ("19.2: an item of a loop's or a row's text is TYPE for `Increase`", put(INCITEM, INCITEM.replace("not self.text_item(var):", 'var.type != "T":'))),
    ("19.2: `Increase item I of T` counts a digit up",
     put(INCITEM, INCITEM + '            if var.type == "T":\n                fd = self.cexpr(s[4])[1]\n\n                def digit(rt):\n                    chs = characters(rt.vars[var.vid])\n'
         '                    chs[fi(rt) - 1] = b"%d" % (int(chs[fi(rt) - 1]) + fd(rt))\n                    return b"".join(chs)\n                return self.x_assign(c, var.vid, "T", digit)\n')),
    ("19.2: `Append E to T` joins", put(APPEND, '            var = self.lookup_list(s[2])\n            if var.type == "LT" and t == "T":\n                return self.x_assign(c, var.vid, "T", lambda rt: rt.vars[var.vid] + f(rt))\n')),
    ("19.2: `Append E to T` checks T before E", put('        if k == "append":\n', '        if k == "append":\n            self.lookup_list(s[2], text=False)\n')),
    ("19.2: `Remove the last item of T` cuts", put(REMOVE, '            var = self.lookup_list(s[1])\n            if var.type == "LT":\n                return self.x_assign(c, var.vid, "T", lambda rt: b"".join(characters(rt.vars[var.vid])[:-1]))\n')),
    ("19.2: the sum of the digits of a text", put(SUM, '        var = self.lookup_list(name)\n        vid = var.vid\n        if var.type == "LT":\n            return "I", (lambda rt: sum(int(x) for x in characters(rt.vars[vid])))\n')),
    ("19.2: a text is no list at all, as before", put(TAKE_TEXT, "")),
]

# The same reading in other words: no text can show the change, and no case may notice it.
SAME = [
    ("19.1: all values of a row are worked out before the first is stored",
     put(STORE, STORE.replace("                for vid, t, f in row:\n                    rt.ops += 1\n                    v = f(rt)\n",
                              "                worked = [(vid, t, f(rt)) for vid, t, f in row]\n                for vid, t, v in worked:\n                    rt.ops += 1\n")),
     "a written value reads no name and refuses nothing (point 33), so no count is seen between two of them"),
    ("19.1: the value's 1 behind its event",
     put(STORE, STORE.replace("                    rt.ops += 1\n", "").replace("enc(t, v))\n", "enc(t, v))\n                    rt.ops += 1\n")), "no value refuses, and no count is in an event"),
    ("19.1: the parentheses of a row are a level of the tree",
     put("        return [e for row in st[2] for _, e in row]\n", '        return [("paren", e) for row in st[2] for _, e in row]\n'),
     "a value is one level or two, so the rows are never the deepest part that comes near 64 (point 37)"),
    ("19.1: a value is an atom position", put(LABEL, "        self.enter()\n        self.leave()\n" + LABEL), "1 of 24 at the most, or 2 with a minus (point 38)"),
    ("19.1: the names are shown to the rows", put(DECLARE, DECLARE + "        assert self.find_var(s[1][0]) is names[0]\n"), "no name stands in a row (point 30)"),
    ("19.2: a character begins at a byte that is no continuation byte",
     put(CHARS, "    at = [i for i, x in enumerate(v) if x & 0xC0 != 0x80] + [len(v)]\n    return [v[i:j] for i, j in zip(at, at[1:])]\n"), "that is where a sequence of UTF-8 begins (point 43)"),
    ("19.2: the text is cut before the loop's 1", put("            rt.ops += 1\n" + LIVE, "            kept = characters(rt.vars[tvid])\n            rt.ops += 1\n            for ch in kept:\n"), "nothing stands between the two"),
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
    try:
        wrong += ["bound: " + b[0] for b in BOUND.differing(twin)]
    except Exception:
        broken.append("bound")
    return wrong, broken


def load_texts():
    probes = os.path.join(HERE, "probes6")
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
        return differing(module("plant6", TWIN, text))


def short(names):
    return ", ".join(names[:3]) + (", ..." if len(names) > 3 else "")


def main(argv):
    only = argv[argv.index("--only") + 1] if "--only" in argv else ""
    with open(TWIN, "rb") as fh:
        source = fh.read().decode("utf-8")
    wrong, broken = differing(module("twin", TWIN, source))
    clean = not wrong and not broken
    print("%-72s %s" % ("the twin as it is", "clean" if clean else "DIFFERS: " + ", ".join(wrong + broken)))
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
        print("%-72s %s" % (what, line))
    for what, changes, why in SAME:
        if only not in what:
            continue
        wrong, broken = planted(source, what, changes)
        noticed_same += 1 if wrong or broken else 0
        print("%-72s %s" % ("same: " + what, "NOTICED by " + short(wrong + broken) if wrong or broken else "not noticed: " + why))
    print("%d plants, %d missed; %d changes that are the same reading, %d noticed; the twin %s; %d cases, %d of them the only one "
          "to notice some plant" % (len(PLANTS), missed, len(SAME), noticed_same, "clean" if clean else "differs", len(TEXTS),
                                    sum(1 for n in caught if not n.startswith("bound: "))))
    return 1 if (missed or noticed_same or not clean) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

"""The typed law -> three-address code, shared by the three backends.

Evaluation order and operation counting are decided here, once: C leaves the order of
operand evaluation unspecified, so a refusal raised by one operand or the other could
differ between compilers if expressions were printed whole. Every operand is put into a
temporary, left to right, and every counted operation is an explicit tick.

The reference interpreter does not use this module: it walks the tree itself. A lowering
mistake therefore shows up as a mismatch against the reference, not as a shared error.
"""
from .syntax import (Num, Str, BoolLit, Var, Bin, Un, Conv, Item, Length, ListOf, ListLit, Seal, Cat, SumItems, Choose,
                     Places, Let, SetS, Change, Say, IfS, While, For, ForIn, ForRows, ProcDef, Perform, Must, Claim,
                     Define, Append, RemoveLast, Decimals, BLOCK)

ARITH = {
    "int": {"+": "i_add", "-": "i_sub", "*": "i_mul", "/": "i_div", "max": "i_max", "min": "i_min"},
    "fix": {"+": "x_add", "-": "x_sub", "*": "x_mul", "/": "x_div", "max": "x_max", "min": "x_min"},
    "float": {"+": "f_add", "-": "f_sub", "*": "f_mul", "/": "f_div", "max": "f_max", "min": "f_min"},
}
UNARY = {"neg": {"int": "i_neg", "fix": "x_neg", "float": "f_neg"},
         "abs": {"int": "i_abs", "fix": "x_abs", "float": "f_abs"},
         "sqrt": {"int": "i_isqrt", "fix": "x_sqrt", "float": "f_sqrt"},
         "trunc": {"fix": "x_trunc", "float": "f_trunc"},
         "logb": {"float": "f_logb"}}
PLACES = {"int": "i_places", "fix": "x_places", "float": "f_places"}       # E to N decimals (SPEC §18.5)
# which runtime functions can refuse (take a clause) -- the rest are pure
REFUSING = {"i_add", "i_sub", "i_mul", "i_div", "i_quot", "i_rem", "i_neg", "i_abs", "i_isqrt",
            "x_from_i", "x_add", "x_sub", "x_mul", "x_div", "x_neg", "x_abs", "x_sqrt",
            "x_to_f", "f_to_x", "f_from_i", "f_trunc", "f_round", "x_as_i", "f_as_i", "f_logb"}


def written(e):
    """(value, counted operations) of a list item that is written out: a literal, a literal's negation, or a whole
    number promoted where the promotion cannot refuse. None for any other item. A negation and a promotion count one
    operation each (SPEC section 7), here as where they are computed at run time. A row's text is one too (§19.1)."""
    if isinstance(e, (Num, BoolLit)):
        return e.value, 0
    if isinstance(e, Str):
        return e.value.encode("utf-8"), 0
    if isinstance(e, Un) and e.op == "neg":
        got = written(e.a)
        return None if got is None else (-got[0], got[1] + 1)      # a literal is at most 2^63 - 1: never out of range
    if isinstance(e, Conv) and e.mode == "promote":
        got = written(e.a)
        if got is not None and e.target == "fix" and -(1 << 31) <= got[0] < (1 << 31):
            return got[0] << 32, got[1] + 1
        if got is not None and e.target == "float" and abs(got[0]) <= 1 << 53:
            return float(got[0]), got[1] + 1
    return None


class Fn:
    def __init__(self, name, kind, ret=None):
        self.name, self.kind, self.ret = name, kind, ret     # kind: main | proc | rule
        self.temps = []                                       # [(name, type)]
        self.locals = {}                                      # var id -> type
        self.body = []


BLOCKS = {"if": (2, 3), "loop": (1,), "for": (3,)}      # which operands of an instruction are blocks of instructions


def temp_scopes(f):
    """Which statement each temporary of f belongs to: {its mark: [(name, type)]}, None for the function itself. It is
    the innermost statement that holds every use of it, so the temporary can end with that statement, as the C
    backend's texts and lists do since E21. A rule's function has no marks: its temporaries are the function's."""
    types, where = dict(f.temps), {}

    def names(x, path):
        if isinstance(x, (list, tuple)):
            for y in x:
                names(y, path)
        elif isinstance(x, str) and x in types:     # a mark lies in one place, so equal marks have equal paths to them
            where[x] = tuple(a for a, b in zip(where.get(x, path), path) if a == b)

    def walk(instrs, path):
        for ins in instrs:
            if ins[0] == "tmark":
                path = path + (ins[1],)
            elif ins[0] == "trelease":
                path = path[:-1]
            for k, x in enumerate(ins[1:], 1):
                (walk if k in BLOCKS.get(ins[0], ()) else names)(x, path)
    walk(f.body, ())
    scopes = {}
    for name, t in f.temps:
        scopes.setdefault((where.get(name) or (None,))[-1], []).append((name, t))
    return scopes


PART = 8        # top-level statements in one part of a program's main function


def parts(f, size=PART):
    """The main function in parts of `size` top-level statements, each a function with the temporaries and the block
    variables it names: both compilers take time that grows with the square of a function's length, and a law may be
    long. A name made inside a statement is seen there alone (SPEC §5), so no part needs another's. The statements,
    their order and what they count stay as they are. A short law is one part, the function itself."""
    starts = [i for i, ins in enumerate(f.body) if ins[0] == "tmark"]
    cuts = [0] + starts[size::size] + [len(f.body)]
    if len(cuts) == 2:
        return [f]
    types, out = dict(f.temps), []
    for k, (a, b) in enumerate(zip(cuts, cuts[1:])):
        p = Fn("%s_%d" % (f.name, k), f.kind)
        p.body = f.body[a:b]
        seen, todo = set(), [p.body]
        while todo:
            x = todo.pop()
            if isinstance(x, (list, tuple)):
                todo.extend(x)
            elif isinstance(x, str) and x in types:
                seen.add(x)
            elif getattr(x, "top", True) is False:
                p.locals[x.id] = f.locals[x.id]
        p.temps = [(t, types[t]) for t in sorted(seen, key=lambda t: int(t[1:]))]
        out.append(p)
    return out


class Lowered:
    def __init__(self, comp):
        self.comp = comp
        self.prog, self.an = comp.prog, comp.an
        self.top_vars = [v for v in self.an.vars if v.top]
        self.cost_clauses = [c.id for c in self.prog.clauses if c.cost_tracked]
        self.procs = []
        self.rules = []
        self.main = Fn("orl_main", "main")
        self.cur = None
        self.clause_id = 0
        self.marks = 0
        # names first: a procedure or a rule may use a rule (red team E2a, E2b: these crashed when assigned late)
        self.rule_fn = {name: "rule_%d" % cls[0].id for name, cls in self.an.rules.items()}
        for c in self.prog.top:
            if isinstance(c.stmt, ProcDef):
                f = Fn("proc_%d" % c.id, "proc")
                self.with_fn(f, lambda c=c: self.seq(c.children))
                self.procs.append((c, f))
        for name, cls in self.an.rules.items():
            f = Fn(self.rule_fn[name], "rule", self.an.rule_types[name])
            self.with_fn(f, lambda name=name: self.rule_body(name))
            self.rules.append((name, f))
        self.proc_fn = {c.id: f.name for c, f in self.procs}
        self.with_fn(self.main, lambda: self.seq(self.prog.top))

    # ---------------------------------------------- plumbing
    def with_fn(self, f, thunk):
        saved = self.cur, getattr(self, "out", None)
        self.cur, self.out = f, f.body
        thunk()
        self.cur, self.out = saved

    def temp(self, typ):
        name = "t%d" % len(self.cur.temps)
        self.cur.temps.append((name, typ))
        return name

    def emit(self, *ins):
        self.out.append(ins)

    def sub(self, thunk):
        saved = self.out
        self.out = []
        thunk()
        block, self.out = self.out, saved
        return block

    def var_ref(self, vi):
        if not vi.top:
            self.cur.locals[vi.id] = vi.type
        return vi

    def mark(self):
        """A mark on the temp stack (red team E21): what a statement made ends with it. The C backend releases its
        texts and lists back to the mark, the Rust backend declares its temporaries in a block of their own, and the
        Python backend lets go of its texts and lists (temp_scopes)."""
        name = "m%d" % self.marks
        self.marks += 1
        self.emit("tmark", name)
        return name

    # ---------------------------------------------- statements
    def seq(self, clauses):
        for c in clauses:
            if c.absorbed or isinstance(c.stmt, (Define, ProcDef, Decimals)):
                continue
            m = self.mark()
            if c.cost_tracked:
                s = self.temp("u64")
                self.emit("snap", s)
                self.stmt(c, c.stmt)
                self.emit("cost_add", c.id, s)
            else:
                self.stmt(c, c.stmt)
            self.emit("trelease", m)

    def body(self, c, b):
        if isinstance(b, tuple) and b[0] == BLOCK:
            self.seq(b[1].children)
        else:
            self.stmt(c, b)

    def stmt(self, c, s):
        cid = c.id
        if isinstance(s, Let) or (isinstance(s, SetS) and s.index is None):
            self.emit("tick")
            t = self.expr(cid, s.expr)
            vi = self.var_ref(s.var)
            self.emit("write", vi, t)
            self.emit("ev_assign", cid, vi)
        elif isinstance(s, SetS):
            self.emit("tick")
            k = self.expr(cid, s.index)
            v = self.expr(cid, s.expr)
            vi = self.var_ref(s.var)
            self.emit("list_set", vi, k, v, cid)
            self.emit("ev_item", cid, vi, k, v)
        elif isinstance(s, Change):
            op = ARITH[s.elem]["+" if s.sign == "+" else "-"]
            vi = self.var_ref(s.var)
            self.emit("tick")
            if s.index is None:
                cur = self.temp(s.elem)
                self.emit("read", cur, vi)
                v = self.expr(cid, s.expr)
                self.emit("tick")
                new = self.temp(s.elem)
                self.emit("call", new, op, [cur, v], cid)
                self.emit("write", vi, new)
                self.emit("ev_assign", cid, vi)
            else:
                k = self.expr(cid, s.index)
                self.emit("tick")
                cur = self.temp(s.elem)
                self.emit("list_get", cur, vi, k, cid)
                v = self.expr(cid, s.expr)
                self.emit("tick")
                new = self.temp(s.elem)
                self.emit("call", new, op, [cur, v], cid)
                self.emit("list_set", vi, k, new, cid)
                self.emit("ev_item", cid, vi, k, new)
        elif isinstance(s, Say):
            self.emit("tick")
            t = self.expr(cid, s.expr)
            self.emit("say", cid, t, s.expr.type)
        elif isinstance(s, IfS):
            self.if_chain(s)
        elif isinstance(s, While):
            n = self.temp("u64")
            self.emit("set_u64", n, 0)

            def loop_body():
                m = self.mark()      # one iteration's temporaries, its condition's among them (E21)
                self.emit("tick")
                cnd = self.expr(cid, s.cond)
                self.emit("break_unless", cnd)
                self.emit("fuel", n, s.fuel, cid)
                self.seq(c.children)
                self.emit("trelease", m)
            self.emit("loop", self.sub(loop_body))
        elif isinstance(s, For):
            self.emit("tick")
            lo = self.expr(cid, s.lo)
            hi = self.expr(cid, s.hi)
            k = self.temp("int")
            self.emit("copy", k, lo)
            vi = self.var_ref(s.var)

            def for_body():
                self.emit("tick")
                self.emit("write", vi, k)
                self.emit("ev_assign", cid, vi)
                self.turn(c, s.body)
                self.emit("break_if_eq", k, hi)
                self.emit("incr", k)
            self.emit("for", k, hi, self.sub(for_body))
        elif isinstance(s, ForIn):
            self.emit("tick")
            src = self.var_ref(s.src)
            text = src.type == "text"
            items = self.temp(src.type)         # the list as it is now, whatever the body does to it
            self.emit("text_keep" if text else "read", items, src)

            def item(k):
                self.emit("tick")
                x = self.temp(s.var.type)
                # of a text k is the byte where the character begins, and then the one where it ends (SPEC §19.2)
                self.emit("text_next" if text else "at", x, items, k)
                self.store(cid, s.var, x)
                self.turn(c, s.body)
            if text:
                n = self.temp("int")
                self.emit("text_size", n, items)
                self.count_to(n, item)
            else:
                self.each_place(src, item)
        elif isinstance(s, ForRows):
            self.rows(c, s)
        elif isinstance(s, Perform):
            self.emit("tick")
            for e, vi in zip(s.args, s.proc.stmt.vars):         # as a Let of each name before the body (SPEC §18.6)
                self.emit("tick")
                self.emit("write", vi, self.expr(cid, e))
                self.emit("ev_assign", cid, vi)
            self.emit("perform", "proc_%d" % s.proc.id)
        elif isinstance(s, Must):
            self.emit("tick")
            t = self.expr(cid, s.cond)
            self.emit("must", s.id, cid, t)
        elif isinstance(s, Claim):
            self.emit("tick")
            snap = self.temp("u64")
            self.emit("snap", snap)
            t = self.expr(cid, s.cond)
            ref = s.ref.id if s.oracle[0] == "certificate" else 0
            self.emit("claim", s.id, cid, t, snap, ref)
        elif isinstance(s, Append):
            self.emit("tick")
            v = self.expr(cid, s.expr)
            vi = self.var_ref(s.var)
            self.emit("list_push", vi, v, cid)
            self.emit("ev_push", cid, vi, v)
        elif isinstance(s, RemoveLast):
            self.emit("tick")
            vi = self.var_ref(s.var)
            self.emit("list_pop", vi, cid)
            self.emit("ev_pop", cid, vi)
        else:
            raise AssertionError(s)

    def turn(self, c, b):
        """What a For does at one turn. A single statement ends its texts and lists itself, as a clause does (E21)."""
        if isinstance(b, tuple):
            self.body(c, b)
        else:
            m = self.mark()
            self.stmt(c, b)
            self.emit("trelease", m)

    def store(self, cid, vi, x):
        """What a loop gives its name at a turn."""
        self.emit("write", self.var_ref(vi), x)
        self.emit("ev_assign", cid, vi)

    def rows(self, c, s):
        """A loop over rows of written values (SPEC §19.1): a table for each name and one counter, so that the body
        stands there once. No value of a row can refuse, so what a row counts is added at its beginning."""
        table = [[written(e) for e in row] for row in s.rows]
        costs = [len(row) + sum(ops for _, ops in row) for row in table]
        self.emit("tick")

        def column(typ, values):                # what gives the value of row k
            if typ == "text":
                return lambda t, k: self.emit("pick", t, values, k)
            whole = self.temp(("list", typ))
            self.emit("const", whole, ("list", typ), values)
            return lambda t, k: self.emit("at", t, whole, k)
        columns = [(vi, column(vi.type, [row[j][0] for row in table])) for j, vi in enumerate(s.vars)]
        cost = column("int", costs) if len(set(costs)) > 1 else None
        n = self.temp("int")
        self.emit("const", n, "int", len(table))

        def turn(k):
            if cost is None:
                self.emit("ops", costs[0])
            else:
                more = self.temp("int")
                cost(more, k)
                self.emit("ops_by", more)
            for vi, value in columns:
                x = self.temp(vi.type)
                value(x, k)
                self.store(c.id, vi, x)
            self.turn(c, s.body)
        self.count_to(n, turn)

    def each_place(self, vi, thunk):
        """thunk(k) for k from 1 to the length that vi has now."""
        n = self.temp("int")
        self.emit("list_len", n, vi)
        self.count_to(n, thunk)

    def count_to(self, n, thunk):
        """thunk(k) for k from 1 to n."""
        k = self.temp("int")
        self.emit("const", k, "int", 1)

        def step():
            thunk(k)
            self.emit("break_if_eq", k, n)
            self.emit("incr", k)
        self.emit("for", k, n, self.sub(step))

    def choose(self, cid, e):
        """A value by cases, one behind the other. A case's value stands beside its condition and not inside it: so a
        value by cases costs one level of nesting, and the bounds hold it under the Python host's 100 (red team E10)."""
        r, done = self.temp(e.type), self.temp("bool")
        self.emit("const", done, "bool", False)

        def take(value):
            self.emit("copy", r, self.expr(cid, value))
            self.emit("const", done, "bool", True)

        def ask(here, cond):
            self.emit("tick")
            self.emit("copy", here, self.expr(cid, cond))

        def unless_done(thunk):
            nd = self.temp("bool")
            self.emit("not", nd, done)
            self.emit("if", nd, self.sub(thunk), [])
        for i, (value, cond) in enumerate(e.cases):
            here = self.temp("bool")
            if i == 0:
                ask(here, cond)
            else:
                self.emit("const", here, "bool", False)
                unless_done(lambda here=here, cond=cond: ask(here, cond))
            self.emit("if", here, self.sub(lambda value=value: take(value)), [])
        unless_done(lambda: take(e.els))
        return r

    def places(self, cid, e):
        a = self.expr(cid, e.a)
        fn, args = PLACES[e.a.type], [a]
        if e.b is not None:                     # the exact quotient of two whole numbers
            b = self.expr(cid, e.b)
            self.emit("tick")
            zero, some = self.temp("int"), self.temp("bool")
            self.emit("const", zero, "int", 0)
            self.emit("cmp", some, "!=", "int", b, zero)
            self.emit("refuse_unless", some, "DIVISION-BY-ZERO", cid)
            fn, args = "q_places", [a, b]
        self.emit("tick")
        t = self.temp("text")
        self.emit("places", t, fn, e.digits, args, cid)
        return t

    def if_chain(self, s):
        """Arms lowered iteratively behind a 'done' flag: constant nesting for a chain of any length. A nested
        else-if chain broke the Python backend at 110 arms and the lowering's own recursion at 3000 (red team E10)."""
        done = self.temp("bool")
        self.emit("const", done, "bool", False)

        def arm(cond, b, ac):
            self.emit("tick")
            t = self.expr(ac.id, cond)

            def taken():
                self.body(ac, b)
                self.emit("const", done, "bool", True)
            self.emit("if", t, self.sub(taken), [])

        def unless_done(thunk):
            nd = self.temp("bool")
            self.emit("not", nd, done)
            self.emit("if", nd, self.sub(thunk), [])

        for i, (cond, b, ac) in enumerate(s.arms):
            if i == 0:
                arm(cond, b, ac)
            else:
                unless_done(lambda cond=cond, b=b, ac=ac: arm(cond, b, ac))
        if s.els is not None:
            unless_done(lambda: self.body(s.els[1], s.els[0]))

    def rule_body(self, name):
        cls = self.an.rules[name]
        beats = self.an.overrides[name]
        rtype = self.an.rule_types[name]
        cid = "CLAUSE"          # the use site's clause, a parameter of the rule's function
        self.emit("tick")
        app = {}
        for c in cls:
            a = self.temp("bool")
            if c.stmt.proviso is None:
                self.emit("const", a, "bool", True)
            else:
                p = self.expr(cid, c.stmt.proviso)
                self.emit("copy", a, p)
            app[c.id] = a
        mx = {}
        for c in cls:
            m = self.temp("bool")
            killers = [app[o.id] for o in cls if o.id != c.id and c.id in beats[o.id]]
            self.emit("maximal", m, app[c.id], killers)
            mx[c.id] = m
        anym = self.temp("bool")
        self.emit("any", anym, [mx[c.id] for c in cls])
        self.emit("refuse_unless", anym, "RULE-UNDEFINED", cid)
        have = self.temp("bool")
        val = self.temp(rtype)
        self.emit("const", have, "bool", False)
        vals = []
        for c in cls:
            def eval_value(c=c):
                v = self.expr(cid, c.stmt.expr)
                vals.append((c.id, v))
                self.emit("rule_keep", have, val, v, rtype)
            self.emit("if", mx[c.id], self.sub(eval_value), [])
        seen = self.temp("bool")          # compare every later maximal value with the first, never the first with itself
        self.emit("const", seen, "bool", False)
        for c in cls:
            v = dict(vals)[c.id]
            later = [("rule_conflict", val, v, rtype, cid)]
            first = [("const", seen, "bool", True)]
            self.emit("if", mx[c.id], [("if", seen, later, first)], [])
        self.emit("return", val)

    # ---------------------------------------------- expressions
    def expr(self, cid, e):
        if isinstance(e, Num):
            t = self.temp(e.type)
            self.emit("const", t, e.type, e.value)
            return t
        if isinstance(e, Str):
            t = self.temp("text")
            self.emit("const", t, "text", e.value.encode("utf-8"))
            return t
        if isinstance(e, BoolLit):
            t = self.temp("bool")
            self.emit("const", t, "bool", e.value)
            return t
        if isinstance(e, Seal):
            t = self.temp("text")
            self.emit("const", t, "text", self.comp.seal_words.encode("ascii"))
            return t
        if isinstance(e, Var):
            if e.rule:
                if e.arg is not None:
                    v = self.expr(cid, e.arg)
                    for d in self.an.rules[e.rule]:
                        self.emit("lend", d.stmt.var, v)    # no store: v outlives the rule and what it gives (§18.8)
                t = self.temp(e.type)
                self.emit("rule", t, self.rule_fn[e.rule], cid)
                return t
            vi = self.var_ref(e.var)
            t = self.temp(e.type)
            self.emit("read", t, vi)
            return t
        if isinstance(e, Bin):
            if e.op in ("and", "or"):
                a = self.expr(cid, e.a)
                self.emit("tick")
                r = self.temp("bool")

                def take_b():
                    b = self.expr(cid, e.b)
                    self.emit("copy", r, b)
                if e.op == "and":
                    self.emit("if", a, self.sub(take_b), [("const", r, "bool", False)])
                else:
                    self.emit("if", a, [("const", r, "bool", True)], self.sub(take_b))
                return r
            a = self.expr(cid, e.a)
            b = self.expr(cid, e.b)
            self.emit("tick")
            if e.op in ("quot", "rem"):
                t = self.temp("int")
                self.emit("call", t, "i_quot" if e.op == "quot" else "i_rem", [a, b], cid)
                return t
            if e.op == "scaleb":
                t = self.temp("float")
                self.emit("call", t, "f_scaleb", [a, b], cid)
                return t
            if e.op in ARITH["int"]:
                t = self.temp(e.type)
                self.emit("call", t, ARITH[e.type][e.op], [a, b], cid)
                return t
            t = self.temp("bool")
            self.emit("cmp", t, e.op, e.a.type, a, b)
            return t
        if isinstance(e, Un):
            a = self.expr(cid, e.a)
            self.emit("tick")
            if e.op == "not":
                t = self.temp("bool")
                self.emit("not", t, a)
                return t
            if e.op in ("even", "odd", "zero", "positive", "negative"):
                t = self.temp("bool")
                self.emit("pred", t, e.op, e.a.type, a)
                return t
            t = self.temp(e.type)
            self.emit("call", t, UNARY[e.op][e.a.type], [a], cid)
            return t
        if isinstance(e, Conv):
            a = self.expr(cid, e.a)
            self.emit("tick")
            t = self.temp(e.type)
            src, tgt, mode = e.a.type, e.target, e.mode
            if mode == "promote":
                if tgt == "fix":
                    self.emit("call", t, "x_from_i", [a], cid)
                else:
                    self.emit("call", t, "f_from_i", [a, ("flag", 0)], cid)
            elif tgt == "int":
                if mode == "rounded":
                    self.emit("call", t, "x_round" if src == "fix" else "f_round", [a], cid)
                else:
                    self.emit("call", t, "x_as_i" if src == "fix" else "f_as_i", [a], cid)
            elif tgt == "fix":
                if src == "int":
                    self.emit("call", t, "x_from_i", [a], cid)
                else:
                    self.emit("call", t, "f_to_x", [a, ("flag", int(mode == "rounded"))], cid)
            else:
                if src == "int":
                    self.emit("call", t, "f_from_i", [a, ("flag", int(mode == "rounded"))], cid)
                else:
                    self.emit("call", t, "x_to_f", [a, ("flag", int(mode == "rounded"))], cid)
            return t
        if isinstance(e, Cat):
            parts = [(self.expr(cid, p), p.type) for p in e.parts]
            self.emit("ops", len(parts) - 1)
            t = self.temp("text")
            self.emit("cat", t, parts, cid)
            return t
        if isinstance(e, Item):
            k = self.expr(cid, e.index)
            self.emit("tick")
            vi = self.var_ref(e.var)
            t = self.temp(e.type)
            self.emit("text_get" if vi.type == "text" else "list_get", t, vi, k, cid)
            return t
        if isinstance(e, Length):
            self.emit("tick")
            vi = self.var_ref(e.var)
            t = self.temp("int")
            self.emit("text_len" if vi.type == "text" else "list_len", t, vi)
            return t
        if isinstance(e, SumItems):
            self.emit("tick")
            vi = self.var_ref(e.var)
            total = self.temp(e.type)
            self.emit("const", total, e.type, 0.0 if e.type == "float" else 0)

            def add(k):
                self.emit("tick")
                x, new = self.temp(e.type), self.temp(e.type)
                self.emit("list_get", x, vi, k, cid)
                self.emit("call", new, ARITH[e.type]["+"], [total, x], cid)
                self.emit("copy", total, new)
            self.each_place(vi, add)
            return total
        if isinstance(e, Choose):
            return self.choose(cid, e)
        if isinstance(e, Places):
            return self.places(cid, e)
        if isinstance(e, ListOf):
            n = self.expr(cid, e.count)
            v = self.expr(cid, e.value)
            self.emit("tick")
            t = self.temp(e.type)
            self.emit("list_new", t, n, v, cid)
            return t
        if isinstance(e, ListLit):
            table = [written(x) for x in e.items]
            if None not in table:               # data written out: one table, not a temporary for each item
                self.emit("ops", 1 + sum(k for _, k in table))
                t = self.temp(e.type)
                self.emit("const", t, e.type, [v for v, _ in table])
                return t
            items = [self.expr(cid, x) for x in e.items]
            self.emit("tick")
            t = self.temp(e.type)
            self.emit("list_lit", t, items)
            return t
        raise AssertionError(e)

"""The court's backward slice (DH-6 (a)): what a claim's condition can depend on, read from the lowered program the
three backends share (lower.py). Ruling DH-6 (a) defines it as a sound over-approximation of the condition's
dependences; here that covers data and control dependence, and its soundness is ARGUED below, not proved.

A may-analysis over every path, per function, joined at calls:
  data       a use depends on every definition that may reach it: both arms of an `if`, a loop to its fixed point;
  lists      a list is one location; setting an item, appending and removing the last are weak updates (they
             define the list and also use its old value), reading an item uses the list and the index;
  control    an operation inside an arm depends on the `if`'s condition; one inside a loop's body on each of the
             loop's exits (a `for`'s own test among them), so a value that leaves a loop depends on its exits
             through the definitions inside it;
  calls      a `perform` defines, weakly, each top-level variable the procedure may modify, from what the
             procedure reads at its end; a `rule` call's value depends on everything the rule's body reads; both
             context-insensitive (one summary for every call site); a claim inside a procedure depends on every
             `perform` of that procedure and on what decides each, since they decide which evaluation is which;
  not        a refusal decides whether a claim is evaluated, not its condition's value; `say` writes output only;
             the counted-operation marks (`snap`, `tick`) feed R4's cost reading only.

A claim's slice is the set of clauses whose operations are reached backward from its condition, its own clause
among them; an operation lowered from the law's seal reaches every clause. It is UNRESOLVED, with its reason, when
an operation kind is outside the table below, when a temporary or a variable is read where no definition reaches
it, when the lowering the slicer reads differs from the lowering the backends run, or when the analysis passes
STEP_BOUND. The bound is checked, never raised to make a reading pass.

Soundness, as the owner's ruling SL-2 (a) states it (ARGUED, not proved; measured one-sided by
tests/slice_oracle.py): for a claim k of a program P, and P' equal to P but for literals in clauses outside S(k),
two reference runs under one budget give k's condition the same value at every evaluation both make. Not shown: a
dependence the lowering drops (the reference never lowers: DOCTRINE T11), or anything about a program not measured.
"""
from .syntax import (BLOCK, Claim, Define, Let, SetS, Change, For, ForIn, ForRows, Append, RemoveLast, Perform, Seal,
                     IfS)
from .court import reads_state

STEP_BOUND = 5000000        # operations visited by the analysis, over the whole program

EMPTY = frozenset()

# Every operation kind lower.py emits (e72060e), by its effect: (temporaries defined, temporaries used, variables
# defined, variables used, weak). Indices are positions in the tuple; a list index is a list of operands.
NONE = ((), (), (), (), False)
TABLE = {
    "tick": NONE, "ops": NONE, "ops_by": NONE, "tmark": NONE, "trelease": NONE, "cost_add": NONE, "snap": NONE,
    "ev_assign": NONE, "ev_item": NONE, "ev_push": NONE, "ev_pop": NONE,
    "say": NONE, "fuel": NONE, "must": NONE, "refuse_unless": NONE, "rule_conflict": NONE,
    "set_u64": ((1,), (), (), (), False),
    "const": ((1,), (), (), (), False),
    "read": ((1,), (), (), (2,), False),
    "write": ((), (2,), (1,), (), False),
    "lend": ((), (2,), (1,), (), False),
    "copy": ((1,), (2,), (), (), False),
    "call": ((1,), ([3],), (), (), False),
    "cmp": ((1,), (4, 5), (), (), False),
    "pred": ((1,), (4,), (), (), False),
    "not": ((1,), (2,), (), (), False),
    "incr": ((1,), (1,), (), (), False),
    "list_get": ((1,), (3,), (), (2,), False),
    "list_len": ((1,), (), (), (2,), False),
    "at": ((1,), (2, 3), (), (), False),
    "pick": ((1,), (3,), (), (), False),
    "text_len": ((1,), (), (), (2,), False),
    "text_get": ((1,), (3,), (), (2,), False),
    "text_keep": ((1,), (), (), (2,), False),
    "text_size": ((1,), (2,), (), (), False),
    "text_next": ((1, 3), (2, 3), (), (), False),
    "places": ((1,), ([4],), (), (), False),
    "list_new": ((1,), (2, 3), (), (), False),
    "list_lit": ((1,), ([2],), (), (), False),
    "cat": ((1,), ([2],), (), (), False),
    "list_set": ((), (2, 3), (1,), (), True),
    "list_push": ((), (2,), (1,), (), True),
    "list_pop": ((), (), (1,), (), True),
    "maximal": ((1,), (2, [3]), (), (), False),
    "any": ((1,), ([2],), (), (), False),
    "rule_keep": ((1, 2), (1, 3), (), (), True),
    "return": ((), (1,), (), (), False),
    "claim": ((), (3,), (), (), False),
    "break_unless": ((), (1,), (), (), False),
    "break_if_eq": ((), (1, 2), (), (), False),
}
COMPOUND = {"if", "loop", "for", "perform", "rule"}
BREAKS = {"break_unless", "break_if_eq"}


class Unresolved(Exception):
    pass


def _operands(ins, spec):
    out = []
    for p in spec:
        if isinstance(p, list):
            for x in ins[p[0]]:
                x = x[0] if isinstance(x, tuple) and len(x) == 2 and x[0] != "flag" else x
                if not (isinstance(x, tuple) and x and x[0] == "flag"):
                    out.append(x)
        else:
            out.append(ins[p])
    return out


class _State:
    """Reaching definitions as an overlay on the state it was opened from: lookups walk the chain, writes stay in the
    innermost overlay, so a branch costs its own writes, not a copy of every location."""
    __slots__ = ("parent", "own")

    def __init__(self, parent=None, own=None):
        self.parent, self.own = parent, ({} if own is None else own)

    def get(self, loc):
        s = self
        while s is not None:
            v = s.own.get(loc)
            if v is not None:
                return v
            s = s.parent
        return None

    def writes_upto(self, stop):
        out = {}
        s = self
        while s is not None and s is not stop:
            for k, v in s.own.items():
                if k not in out:
                    out[k] = v
            s = s.parent
        return out


def _tagged(comp, lower_mod):
    """The lowering with every operation's clause recorded: a statement's operations by its clause, an expression's
    by the clause it was lowered for (a rule's by its Define clause, the rule's scaffolding by every Define clause
    of the rule), and the operations lowered from the law's seal marked. Subclasses lower_mod.Lowered, so a plant in a
    copy of lower.py (tests/slice_oracle.py's O2) is sliced as the backends would run it."""
    base = lower_mod.Lowered
    rule_exprs = {}
    for cls in comp.an.rules.values():
        for c in cls:
            for e in (c.stmt.expr, c.stmt.proviso):
                if e is not None:
                    rule_exprs[id(e)] = (c.id,)

    class Tagged(base):
        def __init__(self, comp):
            self.slice_tags, self.slice_cur, self.slice_seal = {}, [()], set()
            base.__init__(self, comp)

        def emit(self, *ins):
            base.emit(self, *ins)
            self.slice_tags[id(self.out[-1])] = self.slice_cur[-1]

        def stmt(self, c, s):
            self.slice_cur.append((c.id,))
            try:
                return base.stmt(self, c, s)
            finally:
                self.slice_cur.pop()

        def rule_body(self, name):
            self.slice_cur.append(tuple(sorted(c.id for c in self.an.rules[name])))
            try:
                return base.rule_body(self, name)
            finally:
                self.slice_cur.pop()

        def expr(self, cid, e):
            if isinstance(cid, int):
                tag = (cid,)
            else:
                tag = rule_exprs.get(id(e), self.slice_cur[-1])
            self.slice_cur.append(tag)
            try:
                t = base.expr(self, cid, e)
            finally:
                self.slice_cur.pop()
            if isinstance(e, Seal):
                self.slice_seal.add(id(self.out[-1]))
            return t
    return Tagged(comp)


def _functions(low):
    return [low.main] + [f for _, f in low.procs] + [f for _, f in low.rules]


def _walk_ops(block):
    for ins in block:
        yield ins
        op = ins[0]
        if op == "if":
            yield from _walk_ops(ins[2])
            yield from _walk_ops(ins[3])
        elif op == "loop":
            yield from _walk_ops(ins[1])
        elif op == "for":
            yield from _walk_ops(ins[3])


def _loop_breaks(block):
    """The exits of one loop: its break operations, not those of a loop inside it."""
    for ins in block:
        if ins[0] in BREAKS:
            yield ins
        elif ins[0] == "if":
            yield from _loop_breaks(ins[2])
            yield from _loop_breaks(ins[3])


class _Analysis:
    def __init__(self, comp, low, plain):
        self.comp, self.low = comp, low
        self.all_clauses = frozenset(c.id for c in comp.prog.clauses)
        self.deps, self.clauses, self.broken = [], [], []
        self.op_node = {}           # (fn name, id(op)) -> node
        self.writes = {}            # node -> the ids of the variables its operation defines
        self.pseudo = {}            # ("entry"|"exit"|"ret"|"call", fn, loc) -> node
        self.cache = {}             # id(loop body) -> its head at the last fixed point
        self.steps = 0
        self.fn_broken = {}
        self.claim_node = {}        # claim id -> node
        self.clause_nodes = {}      # clause id -> [nodes]
        self.loops = []
        fns = _functions(low)
        self.fns = {f.name: f for f in fns}
        self.rule_clauses = {low.rule_fn[name]: frozenset(c.id for c in cls) for name, cls in comp.an.rules.items()}
        if plain is not None and [(f.name, f.body) for f in fns] != [(f.name, f.body) for f in _functions(plain)]:
            raise Unresolved("the lowering the slicer read differs from the lowering the backends run")
        for f in fns:
            for ins in _walk_ops(f.body):
                if ins[0] not in TABLE and ins[0] not in COMPOUND:
                    self.fn_broken.setdefault(f.name, "an operation kind outside the slicer's table: %r" % (ins[0],))
        self.summaries()

    # ------------------------------------------------ nodes
    def node(self, clauses, broken=None):
        self.deps.append(set())
        self.clauses.append(clauses)
        self.broken.append(broken)
        return len(self.deps) - 1

    def op(self, f, ins, tag, key=None):
        key = (f.name, id(ins)) if key is None else (f.name, key)
        n = self.op_node.get(key)
        if n is None:
            clauses = self.all_clauses if key[1] in self.low.slice_seal else frozenset(tag)
            n = self.node(clauses)
            self.op_node[key] = n
            for c in tag:
                self.clause_nodes.setdefault(c, []).append(n)
        return n

    def pseudo_node(self, kind, fn, loc=None):
        key = (kind, fn, loc)
        n = self.pseudo.get(key)
        if n is None:
            n = self.pseudo[key] = self.node(EMPTY)
        return n

    # ------------------------------------------------ procedure and rule summaries (syntactic, to a fixed point)
    def summaries(self):
        mod, rd, calls = {}, {}, {}
        for name, f in self.fns.items():
            m, r, c = set(), set(), set()
            for ins in _walk_ops(f.body):
                op = ins[0]
                if op in ("write", "lend", "list_set", "list_push", "list_pop") and ins[1].top:
                    m.add(("v", ins[1].id))
                if op in ("read", "list_get", "list_len", "text_get", "text_len", "text_keep") and ins[2].top:
                    r.add(("v", ins[2].id))
                if op in ("list_set", "list_push", "list_pop") and ins[1].top:
                    r.add(("v", ins[1].id))
                if op == "perform":
                    c.add(ins[1])
                elif op == "rule":
                    c.add(ins[2])
            mod[name], rd[name], calls[name] = m, r, c
        for _ in range(len(self.fns) + 1):
            changed = False
            for name in self.fns:
                for g in calls[name]:
                    if g not in self.fns:
                        continue
                    if not mod[g] <= mod[name] or not rd[g] <= rd[name]:
                        mod[name] |= mod[g]
                        rd[name] |= rd[g]
                        changed = True
            if not changed:
                break
        else:
            raise Unresolved("the call summaries passed their bound")
        self.mod, self.rd = mod, rd

    # ------------------------------------------------ the walk
    def lookup(self, f, state, loc):
        d = state.get(loc)
        if d is None and loc[0] == "v" and f.kind != "main":
            return frozenset([self.pseudo_node("entry", f.name, loc)])
        return d

    def use(self, f, state, loc, n):
        d = self.lookup(f, state, loc)
        if not d:
            what = "temporary %s" % loc[1] if loc[0] == "t" else "variable %s" % loc[1]
            self.broken[n] = self.broken[n] or "the %s is read in %s where no definition reaches it" % (what, f.name)
            return
        self.deps[n] |= d

    def block(self, f, block, state, ctrl, tag):
        for ins in block:
            self.steps += 1
            if self.steps > STEP_BOUND:
                raise Unresolved("the analysis passed its bound of %d steps" % STEP_BOUND)
            self.step(f, ins, state, ctrl, self.low.slice_tags.get(id(ins), tag))

    def step(self, f, ins, state, ctrl, tag):
        op = ins[0]
        n = self.op(f, ins, tag)
        self.deps[n] |= ctrl
        if op == "if":
            self.use(f, state, ("t", ins[1]), n)
            arms = []
            for b in (ins[2], ins[3]):
                s = _State(state)
                self.block(f, b, s, ctrl | {n}, tag)
                arms.append(s)
            self.join(f, state, arms)
        elif op == "loop":
            self.loop(f, ins[1], state, ctrl, tag, None)
        elif op == "for":
            self.use(f, state, ("t", ins[1]), n)
            self.use(f, state, ("t", ins[2]), n)
            self.loop(f, ins[3], state, ctrl, tag, n)
        elif op == "perform":
            g = ins[1]
            self.link_entries(f, g, state)
            self.deps[self.pseudo_node("call", g)] |= {n} | self.called(f)      # n holds this call's control
            for loc in sorted(self.mod.get(g, ()), key=repr):
                pd = self.op(f, ins, tag, key=("perform-def", id(ins), loc))
                self.deps[pd] |= ctrl | {self.pseudo_node("exit", g, loc)}
                old = self.lookup(f, state, loc)
                if old:
                    self.deps[pd] |= old
                if g in self.fn_broken:
                    self.broken[pd] = self.fn_broken[g]
                state.own[loc] = frozenset([pd])
        elif op == "rule":
            g = ins[2]
            self.link_entries(f, g, state)
            self.clauses[n] = self.clauses[n] | self.rule_clauses.get(g, EMPTY)
            self.deps[n].add(self.pseudo_node("ret", g))
            if g in self.fn_broken:
                self.broken[n] = self.fn_broken[g]
            state.own[("t", ins[1])] = frozenset([n])
        elif op in TABLE:
            tdef, tuse, vdef, vuse, weak = TABLE[op]
            for x in _operands(ins, tuse):
                self.use(f, state, ("t", x), n)
            for i in vuse:
                self.use(f, state, ("v", ins[i].id), n)
            defs = [("t", ins[i]) for i in tdef] + [("v", ins[i].id) for i in vdef]
            for loc in defs:
                if weak:
                    old = self.lookup(f, state, loc)
                    if old:
                        self.deps[n] |= old
            for loc in defs:
                state.own[loc] = frozenset([n])
            if vdef:
                self.writes[n] = {ins[i].id for i in vdef}
            if op == "claim":
                self.claim_node[ins[1]] = (n, f.name)
                self.deps[n] |= self.called(f)
            elif op == "return":
                self.deps[self.pseudo_node("ret", f.name)].add(n)
            elif op in BREAKS and self.loops:
                entry, exits = self.loops[-1]
                exits.append(state.writes_upto(entry))
        else:
            self.broken[n] = "an operation kind outside the slicer's table: %r" % (op,)

    def called(self, f):
        """What decides whether, and which time, a procedure's body runs: every call of it."""
        return {self.pseudo_node("call", f.name)} if f.kind == "proc" else EMPTY

    def link_entries(self, f, g, state):
        for loc in sorted(self.rd.get(g, ()), key=repr):
            d = self.lookup(f, state, loc)
            if d:
                self.deps[self.pseudo_node("entry", g, loc)] |= d

    def join(self, f, state, arms):
        writes = [a.writes_upto(state) for a in arms]
        for loc in sorted(set().union(*[w.keys() for w in writes]), key=repr):
            base = self.lookup(f, state, loc) or EMPTY
            acc = set()
            for w in writes:
                acc |= w.get(loc, base)
            state.own[loc] = frozenset(acc)

    def loop(self, f, body, state, ctrl, tag, for_node):
        """A loop to its fixed point: its head is its entry joined with its body's end, iterated from the head the
        last fixed point reached (a monotone start below the new least fixed point), and its exit is the join of
        the states at its breaks (and, for a `for`, of its entry: the test before the first iteration)."""
        exits_nodes = {self.op(f, b, self.low.slice_tags.get(id(b), tag)) for b in _loop_breaks(body)}
        body_ctrl = ctrl | exits_nodes | ({for_node} if for_node is not None else set())
        head = {}
        for loc, d in self.cache.get(id(body), {}).items():
            head[loc] = (self.lookup(f, state, loc) or EMPTY) | d
        exits = [{}] if for_node is not None else []
        while True:
            hs = _State(state, dict(head))
            bs = _State(hs)
            self.loops.append((state, exits))
            try:
                self.block(f, body, bs, body_ctrl, tag)
            finally:
                self.loops.pop()
            end = bs.writes_upto(state)
            changed = False
            for loc, d in end.items():
                entry = self.lookup(f, state, loc) or EMPTY
                new = entry | d
                if new != head.get(loc, entry):
                    head[loc] = new
                    changed = True
            if not changed:
                break
        self.cache[id(body)] = head
        self.join_exits(f, state, exits)

    def join_exits(self, f, state, exits):
        for loc in sorted(set().union(*[e.keys() for e in exits]) if exits else (), key=repr):
            base = self.lookup(f, state, loc) or EMPTY
            acc = set()
            for e in exits:
                acc |= e.get(loc, base)
            state.own[loc] = frozenset(acc)

    def run(self):
        for f in self.fns.values():
            state = _State()
            self.block(f, f.body, state, frozenset(), ())
            for loc in self.mod.get(f.name, ()):
                d = self.lookup(f, state, loc)
                if d:
                    self.deps[self.pseudo_node("exit", f.name, loc)] |= d
        for (kind, fn, loc), n in self.pseudo.items():
            if fn in self.fn_broken and not self.broken[n]:
                self.broken[n] = self.fn_broken[fn]
        return self

    def closure(self, starts):
        """(the clauses reached backward from these nodes, the reason one node is broken or None, the nodes)."""
        seen, todo = set(starts), list(starts)
        while todo:
            for d in self.deps[todo.pop()]:
                if d not in seen:
                    seen.add(d)
                    todo.append(d)
        clauses, broken = set(), None
        for n in seen:
            clauses |= self.clauses[n]
            if self.broken[n] and broken is None:
                broken = self.broken[n]
        return clauses, broken, seen


# ------------------------------------------------------------------ coverage (DS-1 (c), DS-2 (a))
def _statements(c):
    """(clause id, statement, whether it is inline) for a clause's own statement and each one inline in its If's arms
    or its For: an absorbed Otherwise's stands under the Otherwise's own clause."""
    out = [(c.id, c.stmt, False)]
    if isinstance(c.stmt, IfS):
        arms = [(b, ac) for _, b, ac in c.stmt.arms] + ([c.stmt.els] if c.stmt.els is not None else [])
        out += [(ac.id, b, True) for b, ac in arms if not (isinstance(b, tuple) and b[0] == BLOCK)]
    elif isinstance(c.stmt, (For, ForIn, ForRows)) and not isinstance(c.stmt.body, tuple):
        out.append((c.id, c.stmt.body, True))
    return out


def definition_kinds(comp):
    """(clause id -> 'constant' or 'rule definition' for the clauses DS-1 (c) asks to be covered: a Let or a Set of a
    variable whose every definition reads no state (reads_state false), and every Define clause; and, of the clauses
    called a constant for a statement inline in an If, which is a definition under the clause it stands in, or for a
    value that a call hands over or a row holds, clause id -> the ids of the variables). When only an inline statement
    makes a variable no constant, its Lets and Sets in clauses of their own are named all the same, as before inline
    statements were read here, and its inline ones are not: that withholds, and whether it should is not settled by
    this code."""
    own, every = {}, {}
    for c in comp.prog.clauses:
        for cid, s, inline in _statements(c):
            made = []
            if isinstance(s, (Let, SetS, Change, For, ForIn, Append, RemoveLast)) and getattr(
                    s, "var", None) is not None:
                made = [(s.var, s)]
            elif isinstance(s, Perform):        # a call defines the names it hands values to, as a Set would
                made = [(vi, SetS(vi.name, None, e)) for e, vi in zip(s.args, s.proc.stmt.vars)]
            elif isinstance(s, ForRows):        # and a loop over rows its own, from each row (SPEC §19.1)
                made = [(vi, SetS(vi.name, None, e)) for row in s.rows for e, vi in zip(row, s.vars)]
            for var, d in made:         # a call's clause is reached by all that its body does: its own write decides,
                for defs in (every,) if inline else (own, every):                       # and so with a loop over rows
                    defs.setdefault(var.id, []).append((cid, d, inline or isinstance(s, (Perform, ForRows))))
    out, within = {}, {}
    for defs in (own, every):
        for var, ds in defs.items():
            if all((isinstance(s, Let) or (isinstance(s, SetS) and s.index is None)) and not reads_state(s.expr)
                   for _, s, _ in ds):
                out.update((cid, "constant") for cid, _, _ in ds)
                for cid, _, inline in ds:
                    if inline:
                        within.setdefault(cid, set()).add(var)
    for c in comp.prog.clauses:
        if isinstance(c.stmt, Define):
            out[c.id] = "rule definition"
    return out, within


def _definitions(a, slice_, kinds, within):
    """The clauses of a slice (what closure returns) that hold one of its definitions. An If's clause is reached by its
    condition too, and by each of its arms, and a call's by whatever its body does, so a constant there counts where
    its own write is reached, as the clause of a Set in a block does; where the law's seal is read, every definition
    counts."""
    clauses, _, seen = slice_
    out = {c for c in clauses if c in kinds}
    if not any(a.clauses[m] is a.all_clauses for m in seen):
        wrote = {(c, v) for m in seen for v in a.writes.get(m, ()) for c in a.clauses[m]}
        out -= {c for c, vs in within.items() if not any((c, v) in wrote for v in vs)}
    return out


def _descendants(c):
    out, todo = [], [c]
    while todo:
        x = todo.pop()
        out.append(x.id)
        todo.extend(x.children)
    return out


def _top(c):
    """The top-level clause that c stands in: for a clause in a procedure, the procedure's own."""
    while c.parent is not None:
        c = c.parent
    return c


def slice_claims(comp, lower_mod=None):
    """claim id -> {"slice": "RESOLVED" | "UNRESOLVED (<reason>)", "reaches": [clause ids], "undeclared": [clause
    ids], "covered_by": {...}}, for every claim of a compiled law. lower_mod: the lowering module (default lower.py);
    a plant passes a copy. Never raises: a failure of the analysis is every claim's UNRESOLVED reason."""
    if lower_mod is None:
        from . import lower as lower_mod
    an = comp.an
    by_id = {c.id: c for c in comp.prog.clauses}
    try:
        low = _tagged(comp, lower_mod)
        plain = lower_mod.Lowered(comp)
        a = _Analysis(comp, low, plain).run()
    except Unresolved as e:
        return {s.stmt.id: {"slice": "UNRESOLVED (%s)" % e} for s in an.claims}
    except Exception as e:      # failing closed: a defect of the slicer is a reason, never a reading
        return {s.stmt.id: {"slice": "UNRESOLVED (the slicer failed: %s)" % type(e).__name__} for s in an.claims}
    kinds, within = definition_kinds(comp)
    slices, defined = {}, {}
    for site in an.claims:
        k = site.stmt.id
        if k not in a.claim_node:
            slices[k] = ("UNRESOLVED (no lowered operation for this claim)", None)
            continue
        n, _ = a.claim_node[k]
        if a.fn_broken:     # in any function: what an unknown operation writes, or which way it turns, is not known
            slices[k] = ("UNRESOLVED (%s)" % next(iter(a.fn_broken.values())), None)
            continue
        got = a.closure([n])
        slices[k] = ("UNRESOLVED (%s)" % got[1], None) if got[1] else ("RESOLVED", got[0])
        defined[k] = _definitions(a, got, kinds, within)
    out = {}
    for site in an.claims:
        s = site.stmt
        k = s.id
        status, reach = slices[k]
        if reach is None:
            out[k] = {"slice": status}
            continue
        named = {site.id}
        covered = set()
        cites = []
        if s.oracle[0] == "certificate":
            cites = [s.ref]
        elif s.oracle[0] == "agreement":
            cites = [comp.prog.by_label[x] for x in s.oracle[1:3]]
        for c in cites:
            sub = _descendants(c)
            named |= set(sub)
            nodes = [m for x in sub for m in a.clause_nodes.get(x, ())]
            if _top(c) is _top(site.clause):    # in one procedure: the calls that evaluate the claim run it too
                nodes += a.called(a.fns[a.claim_node[k][1]])
            covered |= _definitions(a, a.closure(nodes), kinds, within)
        premise_claims, premise_defs = [], []
        for p in s.premises:
            tgt = comp.prog.by_label[p]
            named.add(tgt.id)
            if isinstance(tgt.stmt, Claim):
                premise_claims.append(tgt.stmt.id)
                if slices.get(tgt.stmt.id, (None, None))[1] is not None:
                    covered |= defined[tgt.stmt.id]
            else:
                premise_defs.append(tgt.id)
        undeclared = sorted(defined[k] - named - covered)
        out[k] = {"slice": "RESOLVED", "reaches": sorted(reach), "undeclared": undeclared,
                  "kinds": {c: kinds[c] for c in undeclared},
                  "declared_leaves": sorted(premise_defs)}
    return out

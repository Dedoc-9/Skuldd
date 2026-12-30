"""Canonical text -> clause tree -> statements (untyped AST).

A program is a sequence of clause lines. Blocks are made by legal outline numbering,
never by indentation: the children of §3 are §3.1, §3.2, ... The numbering must run
without a gap or a repeat, so it is itself a structural check: a doubled clause, or a
clause lost from in front of its child or its next sibling, is refused, as a ledger
refuses a sequence break. The last clause of a block can be lost unseen by the numbering:
only a Sealed line tells.
"""
import re

from .seal import line_check, PROQUINT_RE


class OrlogError(Exception):
    """A compile-time refusal: code, line, message."""

    def __init__(self, code, line, msg):
        Exception.__init__(self, "%s at line %s: %s" % (code, line, msg))
        self.code, self.line, self.msg = code, line, msg


# ------------------------------------------------------------------ AST
class Node:
    fields = ()
    open = None             # an 'operator', a 'conversion' or 'followed by' at its top, and no parentheses around it
    doubt = None            # of 'the R of p is q': the note READ-AS to make if q is a truth value too (§18.8)

    def __repr__(self):
        return "%s(%s)" % (type(self).__name__,
                           ", ".join("%s=%r" % (k, getattr(self, k, None)) for k in self.fields))


def node(name, fields):
    def __init__(self, *args):
        for k, v in zip(fields, args):
            setattr(self, k, v)
        for k in fields[len(args):]:
            setattr(self, k, None)
        self.type = None
        self.line = None
    return type(name, (Node,), {"fields": tuple(fields), "__init__": __init__})


# expressions
Num = node("Num", ["text"])
Str = node("Str", ["value"])
BoolLit = node("BoolLit", ["value"])
Var = node("Var", ["name", "arg"])              # arg: the value a rule is used with, or None (§18.8)
Bin = node("Bin", ["op", "a", "b"])            # + - * / quot rem max min == != < > <= >= and or cat
Un = node("Un", ["op", "a"])                   # neg abs sqrt not trunc even odd zero positive negative
Conv = node("Conv", ["mode", "target", "a"])   # mode as|rounded, target int|fix|float
Item = node("Item", ["list", "index"])
Length = node("Length", ["list"])
ListOf = node("ListOf", ["count", "value"])
ListLit = node("ListLit", ["items"])
SumItems = node("SumItems", ["list"])           # the sum of the items of a list (§18.3)
Choose = node("Choose", ["cases", "els"])      # cases: [(value, condition)]; behind 'Let X be' and 'Set X to' (§18.4)
Places = node("Places", ["digits", "a", "b"])  # a to N decimals; with b, the quotient a by b to N decimals (§18.5)
Seal = node("Seal", [])
Cat = node("Cat", ["parts"])                   # a followed by b followed by c
# statements
Let = node("Let", ["name", "expr"])
SetS = node("SetS", ["name", "index", "expr"])          # index None for a plain variable
Change = node("Change", ["sign", "name", "index", "expr"])
Say = node("Say", ["expr"])
IfS = node("IfS", ["arms", "els"])            # arms: [(cond, body)], body: Stmt or ("block", clause)
RawIf = node("RawIf", ["kind", "cond", "then", "els"])  # kind: if|unless|otherwise|otherwise-if
While = node("While", ["cond", "fuel"])
For = node("For", ["name", "lo", "hi", "body"])          # body: BLOCK or one inline statement (§18.1)
ForIn = node("ForIn", ["name", "list", "body"])          # over the items of a list (§18.2) or a text (§19.2)
ForRows = node("ForRows", ["names", "rows", "said", "body"])     # rows: written values; said: as a Perform's (§19.1)
ProcDef = node("ProcDef", ["name", "values"])   # values: [(name, type)] (§18.6)
Perform = node("Perform", ["name", "args", "said"])     # said: the name written before each value, or None (§18.7)
Must = node("Must", ["cond"])
Claim = node("Claim", ["cond", "oracle", "premises"])
Define = node("Define", ["name", "expr", "proviso", "overrides", "value"])     # value: (name, type) or None (§18.8)
Append = node("Append", ["expr", "list"])
RemoveLast = node("RemoveLast", ["list"])
Decimals = node("Decimals", ["mode"])

BLOCK = "block"
NESTING_MAX = 24
EXPR_NEST_MAX = 24      # parentheses, unary minus, not, phrases: the parser's recursion and the Python backend's indent
AST_DEPTH_MAX = 64      # the expression tree's depth: later stages walk it recursively (red team E24, E25)


def ast_depth(root):
    """Depth of the tree of Nodes under root, computed without recursion."""
    best = 0
    stack = [(root, 1)]
    while stack:
        n, d = stack.pop()
        if isinstance(n, Node):
            best = max(best, d)
            for k in n.fields:
                stack.append((getattr(n, k, None), d + 1))
        elif isinstance(n, (list, tuple)):
            for x in n:
                stack.append((x, d))
    return best

RESERVED = set("""
let be set to say if then otherwise unless while at most least times do the following for each from perform it
must hold that we claim by given define as provided notwithstanding append remove last item of length list
copies is not and or plus minus divided quotient remainder modulo equals equal less greater than even odd zero
positive negative true false sum product larger smaller absolute value square root integer part float fixed
rounded followed this law seal computation theorem owner certificate agreement decimals are floats negation
increase decrease binary exponent scaled power
""".split())

TOKEN_RE = re.compile(r"""
    (?P<ws>[ ]+)
  | (?P<ref>§[0-9]+(?:\.[0-9]+)*)
  | (?P<num>[0-9]+(?:\.[0-9]+)?)
  | (?P<str>"[^"]*(?:""[^"]*)*")
  | (?P<word>[A-Za-z][A-Za-z0-9_]*)
  | (?P<op><=|>=|!=|[-+*/(),;:<>='])
""", re.X)

LABEL_RE = re.compile(r"^(?:§([0-9]+(?:\.[0-9]+)*)|([0-9]+(?:\.[0-9]+)*)\.)[ ]([^ ].*)$")
CHECK_RE = re.compile(r"^(.*\.)[ ]\[([a-z]{3})\]$")


class Tok:
    __slots__ = ("kind", "text", "low", "at", "end")

    def __init__(self, kind, text, at):
        self.kind, self.text, self.low, self.at, self.end = kind, text, text.lower(), at, at + len(text)

    def __repr__(self):
        return "%s:%s" % (self.kind, self.text)


# a sign that the language does not have, and what is written in its place
NO_SIGN = {"%": "there is no % sign: 10% is written 0.1, and a remainder 'x modulo y'"}


def lex(s, line):
    toks, pos = [], 0
    while pos < len(s):
        m = TOKEN_RE.match(s, pos)
        if not m:
            raise OrlogError("LEX", line, "cannot read %r%s" % (
                s[pos:pos + 12], ": " + NO_SIGN[s[pos]] if s[pos] in NO_SIGN else ""))
        kind = m.lastgroup
        if kind != "ws":
            toks.append(Tok(kind, m.group(kind), pos))
        pos = m.end()
    return toks


def grouped(toks, at):
    """What to say where the grammar stopped inside a number whose digits commas group, 1,000 or 1,000,000.5: at its
    first comma, or at the group behind it. Else '': two items of a list that was read are no such number, and 0,500 is
    a decimal comma's."""
    def joined(a, b, c):
        return (a.kind == c.kind == "num" and b.text == "," and a.end == b.at and b.end == c.at
                and "." not in a.text and len(c.text.split(".")[0]) == 3)
    for k in (at - 2, at - 1):
        if k < 0 or toks[k].text.startswith("0"):
            continue
        end = k
        while end + 2 < len(toks) and joined(*toks[end:end + 3]):
            end += 2
        if end > k and len(toks[k].text) <= 3:
            parts = [t.text for t in toks[k:end + 1]]
            return "; a comma never groups digits: %s is written %s" % ("".join(parts), "".join(parts[::2]))
    return ""


def whole(digits):
    """The integer a run of digits spells, whatever its length: §2 bounds none. CPython's int() refuses more digits than
    a host setting allows (4300 by default, never under 640), so it is given at most 640 at a time."""
    if len(digits) <= 640:
        return int(digits)
    cut = len(digits) // 2
    return whole(digits[:cut]) * 10 ** (len(digits) - cut) + whole(digits[cut:])


def read_back(text, toks, spans):
    """(what was written, the same with parentheses around each span): a span is (first token, after the last), what the
    grammar took together. Parentheses are not in the law, so both have one law; only at the bound of 24 (§13) can the
    added ones be too many. A long text is cut before the first place and behind the last."""
    marks = sorted([(toks[b - 1].end, 0, ")") for _, b in set(spans)] + [(toks[a].at, 1, "(") for a, _ in set(spans)])
    lo, hi = max(0, marks[0][0] - 80), min(len(text), marks[-1][0] + 80)
    if hi - lo > len(text) - 40:
        lo, hi = 0, len(text)
    out, last = [], lo
    for at, _, mark in marks:
        out += [text[last:at], mark]
        last = at
    dots = "... " * (lo > 0), " ..." * (hi < len(text))
    return dots[0] + text[lo:hi] + dots[1], dots[0] + "".join(out) + text[last:hi] + dots[1]


# ------------------------------------------------------------------ clauses
class Clause:
    __slots__ = ("id", "label", "parts", "line", "text", "stmt", "children", "parent", "check", "absorbed",
                 "cost_tracked", "head")

    def __init__(self, cid, label, line, text):
        self.id, self.label, self.line, self.text = cid, label, line, text
        self.parts = tuple(whole(p) for p in label.split("."))
        self.stmt, self.children, self.parent, self.check = None, [], None, None
        self.absorbed, self.cost_tracked = False, False
        self.head = None           # an absorbed Otherwise's: the clause of the If or the Unless that it belongs to


class Program:
    def __init__(self):
        self.title = None
        self.clauses = []          # document order; clause.id = index + 1
        self.top = []              # top-level clauses
        self.seal = None           # the seal line's proquints, if any
        self.by_label = {}
        self.line_checks = 0
        self.proc_names = set()    # every top-level To clause's name, collected by the lexer before parsing
        self.notes = []            # compile notes the parser makes; the analysis adds its own
        self.takes = {}            # rule -> the type of its value, or None: known when a later clause uses it (§18.8)


def _numbering_next(prev, cur):
    """The legal successors of label prev: next sibling, first child, or an ancestor's next sibling."""
    if prev is None:
        return cur == (1,)
    if cur == prev + (1,):
        return True
    for k in range(len(prev), 0, -1):
        if cur == prev[:k - 1] + (prev[k - 1] + 1,):
            return True
    return False


def parse_program(text):
    prog = Program()
    lines = text.split("\n")
    if lines and lines[-1] == "":
        lines.pop()
    prev = None
    stack = []
    content_seen = False
    for ln, raw in enumerate(lines, 1):
        line = raw
        if line.strip() == "":
            continue
        if line.startswith("Note:"):
            continue
        if line.startswith("Title:"):
            if content_seen or prog.title is not None:
                raise OrlogError("TITLE-PLACE", ln, "a Title is the first line, and only one")
            prog.title = line[len("Title:"):].strip()
            if prog.title.endswith("."):
                prog.title = prog.title[:-1]
            content_seen = True
            continue
        if line.startswith("Sealed: "):        # the exact prefix, its space included: 'Sealed:x' is LINE-FORM (§13)
            m = re.match(r"^Sealed: (%s)\.$" % PROQUINT_RE, line)
            if not m:
                raise OrlogError("SEAL-FORM", ln, "write: Sealed: xxxxx-xxxxx-xxxxx-xxxxx.")
            if prog.seal is not None:          # within a line SEAL-FORM, then SEAL-PLACE (G3)
                raise OrlogError("SEAL-PLACE", ln, "a program has one seal line (red team E13)")
            prog.seal = (m.group(1), ln)
            content_seen = True                # the Sealed line is content: no Title may follow it (§13)
            continue
        content_seen = True
        m = LABEL_RE.match(line)
        cm = CHECK_RE.match(line) if m else None
        lm = LABEL_RE.match(cm.group(1)) if cm else m
        if lm is None or not lm.group(3).endswith("."):     # a clause's statement ends with a period (§1)
            raise OrlogError("LINE-FORM", ln,
                             "a line is a clause (§1 and one space, then words that end with a period), a Note:, a "
                             "Title: or a Sealed: line" +
                             (", and begins without a space" if line[:1] == " " else ""))
        if prog.seal is not None:              # within a line LINE-FORM, then SEAL-PLACE (G3, the twin's n04)
            raise OrlogError("SEAL-PLACE", ln, "nothing but a Note may follow the seal line")
        label = m.group(1) or m.group(2)
        body = m.group(3)
        check = None
        if cm:
            expect = line_check(cm.group(1))
            if expect != cm.group(2):
                raise OrlogError("LINE-CHECK", ln,
                                 "the check syllable is [%s] but the line reads as [%s]: the line changed after "
                                 "it was stamped" % (cm.group(2), expect))
            check = cm.group(2)
            body = LABEL_RE.match(cm.group(1)).group(3)
            prog.line_checks += 1
        c = Clause(len(prog.clauses) + 1, label, ln, body)
        c.check = check
        if len(c.parts) > NESTING_MAX:
            raise OrlogError("NESTING-DEPTH", ln, "clauses nest at most %d deep: every stage recurses by depth and the "
                             "Python backend's host allows 100 indentation levels (red team E10)" % NESTING_MAX)
        if not _numbering_next(prev, c.parts):
            raise OrlogError("NUMBERING", ln, "§%s cannot follow §%s: the outline numbering must run without a gap "
                             "or a repeat" % (label, ".".join(map(str, prev)) if prev else "the start"))
        prev = c.parts
        while stack and len(stack[-1].parts) >= len(c.parts):
            stack.pop()
        if stack:
            c.parent = stack[-1]
            stack[-1].children.append(c)
        else:
            prog.top.append(c)
        stack.append(c)
        prog.clauses.append(c)
        prog.by_label[".".join(str(p) for p in c.parts)] = c     # keyed by integer parts: §02 is §2 (red team E20)
    procs = set()
    for c in prog.top:
        # top level only, and read by the lexer, as the statement parser reads it (red team E16: a regex had missed
        # ",  do", ",do" and "do  the", which the tokens accept)
        if not c.text.endswith("."):
            continue
        try:
            toks = lex(c.text[:-1], c.line)
        except OrlogError:
            continue
        tail = [t.text if t.kind == "op" else t.low for t in toks[-4:]]
        if len(toks) > 5 and toks[0].kind == "word" and toks[0].low == "to" and tail == [",", "do", "the", "following"]:
            words = toks[1:-4]
            cut = next((k for k, t in enumerate(words) if k and t.kind == "word" and t.low == "with"), None)
            words = words[:cut]                             # a procedure's name ends before its values (§18.6)
            if all(t.kind == "word" for t in words):
                procs.add(" ".join(t.low for t in words))
    prog.proc_names = procs
    for c in prog.clauses:
        c.stmt = StmtParser(c, prog, procs).statement()
    _attach_otherwise(prog, prog.top)
    return prog


def _attach_otherwise(prog, siblings):
    last_if = None
    for c in siblings:
        st = c.stmt
        if isinstance(st, RawIf) and st.kind in ("otherwise", "otherwise-if"):
            if last_if is None or last_if.stmt.els is not None:
                raise OrlogError("ORPHAN-OTHERWISE", c.line,
                                 "an Otherwise clause must follow an If or Unless that has no otherwise yet")
            arm_body, c.head = _body(c, st.then), last_if
            if st.kind == "otherwise-if":
                last_if.stmt.arms.append((st.cond, arm_body, c))
            else:
                last_if.stmt.els = (arm_body, c)
                last_if = None
            c.absorbed = True
        elif isinstance(st, RawIf):
            if st.kind == "unless":
                cond = Un("not", st.cond)
                cond.line = c.line
            else:
                cond = st.cond
            c.stmt = IfS([(cond, _body(c, st.then), c)], None)
            c.stmt.line = c.line
            if st.els is not None:
                c.stmt.els = (st.els, c)
                last_if = None
            else:
                last_if = c
        else:
            last_if = None
        if isinstance(st, (For, ForIn, ForRows)):
            st.body = _body(c, st.body)
        _check_children(c)
        _attach_otherwise(prog, c.children)


def _body(c, then):
    if then == BLOCK:
        return (BLOCK, c)
    return then


def _check_children(c):
    st = c.stmt
    wants = isinstance(st, (While, ProcDef)) or (
        isinstance(st, (For, ForIn, ForRows)) and isinstance(st.body, tuple)) or (
        isinstance(st, IfS) and any(isinstance(b, tuple) and b[1] is c for _, b, _ in st.arms)) or (
        isinstance(st, IfS) and st.els is not None and isinstance(st.els[0], tuple) and st.els[0][1] is c) or (
        isinstance(st, RawIf) and st.then == BLOCK)
    if wants and not c.children:
        raise OrlogError("EMPTY-BLOCK", c.line, "§%s says 'do the following' but has no sub-clauses" % c.label)
    if not wants and c.children:
        # absorbed Otherwise clauses obey this too: their children were neither checked nor run (red team E3, E3b)
        raise OrlogError("UNEXPECTED-CHILDREN", c.line,
                         "§%s has sub-clauses but does not say 'do the following'" % c.label)


# ------------------------------------------------------------------ statements and expressions
COMPARES = ("@<", "@<=", "@>", "@>=", "@=", "@!=", "is", "equals")
# the kinds a value's name may have before it, and their types (§18.6); 'truth value' is two words
KINDS = {"text": "text", "integer": "int", "fixed": "fix", "float": "float"}
PHRASE_HEADS = {            # what may follow 'the' and is no name, each with its phrase as it is written
    "sum": "the sum of a and b", "product": "the product of a and b", "quotient": "the quotient of a by b",
    "remainder": "the remainder of a by b", "larger": "the larger of a and b", "smaller": "the smaller of a and b",
    "absolute": "the absolute value of a", "square": "the square root of a", "integer": "the integer part of a",
    "negation": "the negation of a", "length": "the length of xs", "list": "the list 1, 2 and 3",
    "binary": "the binary exponent of a"}
MEANT = {"larger": "a is greater than b", "smaller": "a is less than b", "list": "a list of 3 copies of 0"}


class StmtParser:
    def __init__(self, clause, prog, procs):
        self.c, self.prog, self.procs = clause, prog, procs
        self.line = clause.line
        text = clause.text
        if not text.endswith("."):             # unreachable from parse_program, whose line pass refuses it first
            raise OrlogError("LINE-FORM", self.line, "a clause's statement ends with a period")
        self.t = lex(text[:-1], self.line)
        self.i = 0
        self.depth = 0
        self.bad_name = None                   # PROCEDURE-NAME and UNKNOWN-PROCEDURE wait for the clause to parse:
        self.unknown = []                      # within a clause, SYNTAX comes first (G3, §13)
        self.taken = []                        # operands a reader may take otherwise: (first token, after the last)
        self.listed = None                     # the last list literal read, as such a pair
        self.side = None                       # the last side of an 'and' or an 'or' read, as such a pair
        self.bare = False                      # inside the N of 'item N of X', where a name takes no 'of' (§18.8)
        self.lent = None                       # the last use of a rule that takes a truth value, as such a pair

    def nest(self):
        self.depth += 1
        if self.depth > EXPR_NEST_MAX:
            raise OrlogError("EXPRESSION-DEPTH", self.line, "expressions nest at most %d deep (parentheses, minus, not, "
                             "phrases): red team E24, E25" % EXPR_NEST_MAX)

    def unnest(self):
        self.depth -= 1

    # -- token helpers
    def peek(self, k=0):
        j = self.i + k
        return self.t[j] if j < len(self.t) else None

    def at(self, *words):
        for k, w in enumerate(words):
            tok = self.peek(k)
            if tok is None:
                return False
            if w.startswith("@"):
                if tok.kind != "op" or tok.text != w[1:]:
                    return False
            elif tok.kind != "word" or tok.low != w:
                return False
        return True

    def eat(self, *words, hint=""):
        if not self.at(*words):
            got = " ".join(t.text for t in self.t[self.i:self.i + len(words) + 1]) or "the end"
            raise OrlogError("SYNTAX", self.line, "expected '%s' but read '%s'%s"
                             % (" ".join(w.lstrip("@") for w in words), got, hint))
        self.i += len(words)

    def op(self, o):
        return self.at("@" + o)

    def done(self):
        return self.i >= len(self.t)

    def mk(self, n):
        n.line = self.line
        return n

    def ident(self):
        tok = self.peek()
        if tok is not None and tok.kind == "word" and tok.low == "the":    # it may stand before any name
            self.i += 1
            tok = self.peek()
        if tok is not None and tok.kind == "word" and tok.low in RESERVED:
            raise OrlogError("SYNTAX", self.line, "expected a name, read '%s', a word of the language itself" % tok.text)
        if tok is None or tok.kind != "word":
            raise OrlogError("SYNTAX", self.line, "expected a name, read '%s'" % (tok.text if tok else "the end"))
        self.i += 1
        return tok.text

    def read_name(self, phrase):
        """The list or the text of 'item N of' and 'the length of'."""
        if self.peek() is not None and self.peek().kind == "str":
            raise OrlogError("SYNTAX", self.line,
                             "a text is read by its name: 'Let t be' the text, then '%s t'" % phrase)
        return self.ident()

    def _the_is_filler(self):
        nxt = self.peek(1)
        return nxt is not None and nxt.kind == "word" and nxt.low not in RESERVED

    def ref(self):
        tok = self.peek()
        if tok is None or tok.kind != "ref":
            raise OrlogError("SYNTAX", self.line, "expected a clause reference like §3")
        self.i += 1
        return ".".join(p.lstrip("0") or "0" for p in tok.text[1:].split("."))

    def expect_end(self):
        if not self.done():
            hint = ""
            if self.at("if"):
                hint = ": 'A if C, otherwise B' stands behind 'Let X be' and 'Set X to' alone"
            elif self.at("to") or self.at("rounded", "to"):
                hint = ": a number with N decimals is 'E to N decimals', N in digits, and 'decimals' for 1 too"
            raise OrlogError("SYNTAX", self.line, "unexpected '%s'%s"
                             % (" ".join(t.text for t in self.t[self.i:self.i + 4]), hint))

    # -- statements
    def statement(self):
        try:
            st = self.stmt_head(top=True)
            self.expect_end()
        except OrlogError as e:
            help_ = grouped(self.t, self.i) if e.code == "SYNTAX" else ""
            if not help_:
                raise
            raise OrlogError(e.code, e.line, e.msg + help_)
        if ast_depth(st) > AST_DEPTH_MAX:
            raise OrlogError("EXPRESSION-DEPTH", self.line, "a statement's expression tree is at most %d deep" %
                             AST_DEPTH_MAX)
        if self.bad_name is not None:
            raise OrlogError("PROCEDURE-NAME", self.line, "a procedure's name may not begin with a reserved word "
                             "('%s'; so 'do the following' can never be a name: the twin's notes, 21)" % self.bad_name)
        if self.unknown:
            raise OrlogError("UNKNOWN-PROCEDURE", self.line, "no procedure is defined as 'To %s'" % self.unknown[0])
        if self.taken:
            self.prog.notes.append(self.read_as(self.taken))
        return st

    def read_as(self, taken):
        written, read = read_back(self.c.text, self.t, taken)
        return {"note": "READ-AS", "clause": self.c.label, "literal": written, "stored": read,
                "rule": "what was taken together; parentheses of your own change it"}

    def stmt_head(self, top=False):
        tok = self.peek()
        if tok is None:
            raise OrlogError("SYNTAX", self.line, "an empty statement")
        w = tok.low
        if w == "let":
            self.i += 1
            name = self.ident()
            self.eat("be")
            return self.mk(Let(name, self.cases()))
        if w == "set":
            self.i += 1
            name, index = self.target()
            self.eat("to")
            return self.mk(SetS(name, index, self.cases() if index is None else self.expr()))
        if w in ("increase", "decrease"):
            self.i += 1
            name, index = self.target()
            self.eat("by")
            return self.mk(Change("+" if w == "increase" else "-", name, index, self.expr()))
        if w == "say":
            self.i += 1
            return self.mk(Say(self.expr()))
        if w == "append":
            self.i += 1
            e = self.expr()
            self.eat("to")
            return self.mk(Append(e, self.ident()))
        if w == "remove":
            self.eat("remove", "the", "last", "item", "of")
            return self.mk(RemoveLast(self.ident()))
        if w == "perform":
            self.i += 1
            return self.call()
        if w == "it":
            self.eat("it", "must", "hold", "that")
            return self.mk(Must(self.expr()))
        if w == "we":
            return self.claim()
        if w == "decimals" and top:
            self.eat("decimals", "are")
            if self.at("fixed"):
                self.i += 1
                return self.mk(Decimals("fixed"))
            self.eat("floats")
            return self.mk(Decimals("floats"))
        if w in ("define", "notwithstanding") and top:
            return self.define()
        if not top:
            if tok.kind == "word" and w not in RESERVED:      # the name alone calls the procedure (§3, §13)
                return self.call()
            hint = ""
            if w in ("if", "unless", "for", "while"):
                hint = ": what holds it takes a block, ', do the following'"
            raise OrlogError("SYNTAX", self.line, "'%s' cannot begin an inline statement%s" % (tok.text, hint))
        if w == "if":
            self.i += 1
            cond = self.expr()
            self.eat("@,")
            if self.at("then"):
                self.i += 1
            if self.at("do", "the", "following"):
                self.i += 3
                return self.mk(RawIf("if", cond, BLOCK, None))
            then = self.stmt_head()
            els = None
            if self.op(";"):
                self.i += 1
                self.eat("otherwise")
                if self.op(","):
                    self.i += 1
                els = self.stmt_head()
            return self.mk(RawIf("if", cond, then, els))
        if w == "unless":
            self.i += 1
            cond = self.expr()
            self.eat("@,")
            if self.at("do", "the", "following"):
                self.i += 3
                return self.mk(RawIf("unless", cond, BLOCK, None))
            return self.mk(RawIf("unless", cond, self.stmt_head(), None))
        if w == "otherwise":
            self.i += 1
            self.eat("@,")
            if self.at("if"):
                self.i += 1
                cond = self.expr()
                self.eat("@,")
                if self.at("then"):
                    self.i += 1
                if self.at("do", "the", "following"):
                    self.i += 3
                    return self.mk(RawIf("otherwise-if", cond, BLOCK, None))
                return self.mk(RawIf("otherwise-if", cond, self.stmt_head(), None))
            if self.at("do", "the", "following"):
                self.i += 3
                return self.mk(RawIf("otherwise", None, BLOCK, None))
            return self.mk(RawIf("otherwise", None, self.stmt_head(), None))
        if w == "while":
            self.i += 1
            cond = self.expr()
            self.eat("@,")
            self.eat("at", "most")
            fuel = self.peek()
            if fuel is None or fuel.kind != "num" or "." in fuel.text:
                raise OrlogError("SYNTAX", self.line, "a While states its bound: 'at most N times', N a whole number "
                                 "in digits")
            self.i += 1
            self.eat("times")
            self.eat("@,")
            self.eat("do", "the", "following")
            return self.mk(While(cond, whole(fuel.text)))
        if w == "for":
            self.eat("for", "each")
            name = self.ident()
            if self.at("in"):               # no reserved word: a name never stands here
                self.i += 1
                if self.at("the", "list") or self.at("a", "list", "of"):
                    raise OrlogError("SYNTAX", self.line, "a loop goes over a list that has a name: 'Let xs be' the "
                                     "list, then 'For each x in xs'")
                if self.peek() is not None and self.peek().kind == "str":
                    raise OrlogError("SYNTAX", self.line, "a loop goes over a text that has a name: 'Let t be' the "
                                     "text, then 'For each c in t'")
                src = self.ident()
                return self.mk(ForIn(name, src, self.loop_body()))
            if self.op(",") or self.at("and") or self.at("of"):
                return self.over_rows(name)
            self.eat("from", hint=": a loop goes 'from A to B', over a list or a text, 'in xs', or over rows, 'of the "
                     "rows (1, 2) and (3, 4)'")
            lo = self.sum_expr()
            self.eat("to")
            hi = self.sum_expr()
            return self.mk(For(name, lo, hi, self.loop_body()))
        if w == "to":          # at any depth: sema refuses a nested one PROCEDURE-PLACE (red team E16)
            self.i += 1
            words = []
            while not self.op(",") and not (words and self.at("with")):
                tok = self.peek()
                if tok is None or tok.kind != "word":
                    raise OrlogError("SYNTAX", self.line, "a procedure's name is words, then ', do the following'")
                words.append(tok.low)
                self.i += 1
            if not words:
                raise OrlogError("SYNTAX", self.line, "a procedure's name is words, then ', do the following'")
            if words[0] in RESERVED:
                self.bad_name = " ".join(words)
            values = self.listing(self.value_name)
            self.eat("@,")
            self.eat("do", "the", "following")
            return self.mk(ProcDef(" ".join(words), values))
        if tok.kind == "word" and w not in RESERVED:          # the name alone calls the procedure (§3, §13)
            return self.call()
        raise OrlogError("SYNTAX", self.line, "no statement begins with '%s'" % tok.text)

    def over_rows(self, first):
        """'For each A, B and C of the rows (1, 2, 3) and (4, 5, 6)', the first name read (§19.1). 'rows' is no reserved
        word: a name of a list or of a bound never stands in this place."""
        names, rows, said = [first], [], []
        while self.op(",") and not self.at("@,", "do"):
            self.i += 1
            names.append(self.ident())
        if self.at("and"):
            self.i += 1
            names.append(self.ident())
        self.eat("of", "the", "rows", hint=": rows of written values are 'of the rows (1, 2) and (3, 4)'; over a list "
                 "or a text goes one name, 'For each x in xs'")

        def row():
            self.eat("@(", hint=": a row stands in parentheses, one value as well: 'of the rows (1), (2) and (3)'")
            values, words = [], []
            while True:
                words.append(self.said_name())
                values.append(self.written_value())
                if not self.op(","):
                    break
                self.i += 1
            self.eat("@)", hint=": a row holds written values, and one that is worked out belongs in a list or a call")
            rows.append(values)
            said.append(words)
        row()
        while self.op(",") and self.at("@,", "@("):
            self.i += 1
            row()
        if self.at("and"):
            self.i += 1
            row()
        return self.mk(ForRows(names, rows, said, self.loop_body()))

    def said_name(self):
        """The name written before a value, 'price: 280', of a call (§18.7) and of a row (§19.1); None without one."""
        tok, colon = self.peek(self.at("the")), self.peek(self.at("the") + 1)
        if tok is None or tok.kind != "word" or colon is None or colon.kind != "op" or colon.text != ":":
            return None
        name = self.ident()
        self.i += 1
        return name

    def written_value(self):
        """A number with or without one '-', a text, 'true' or 'false' (§19.1)."""
        minus = self.op("-")
        self.i += minus
        tok = self.peek()
        if tok is None or not (tok.kind == "num" or not minus and (
                tok.kind == "str" or tok.kind == "word" and tok.low in ("true", "false"))):
            raise OrlogError("SYNTAX", self.line, "a row holds written values: a number, a text, true or false, not "
                             "'%s'" % (tok.text if tok else "the end"))
        value = self._atom()
        return self.mk(Un("neg", value)) if minus else value

    def loop_body(self):
        """What a For each does at each turn: its sub-clauses, or one statement as an If takes it (§18.1)."""
        self.eat("@,", hint=": a loop goes on with ', do the following' or with a comma and one statement")
        if self.at("do"):               # no statement begins with it
            self.eat("do", "the", "following")
            return BLOCK
        return self.stmt_head()

    def cases(self):
        """The value behind 'Let X be' and 'Set X to': one value, or 'A if C, B if D, otherwise E' (§18.4)."""
        value, out = self.expr(), []
        if not self.at("if"):
            return value
        while True:
            self.eat("if", hint=": every value but the last stands before its condition, and the last behind "
                     "'otherwise': 'A if C, B if D, otherwise E'")
            out.append((value, self.expr()))
            self.eat("@,", hint=": what is the value in every other case? 'A if C, otherwise B'")
            if self.at("otherwise"):
                self.i += 1
                return self.mk(Choose(out, self.expr()))
            value = self.expr()

    def listing(self, one):
        """'with A, B and C' of a To line and of a call, one() reading each; nothing where no 'with' stands."""
        out = []
        if self.at("with"):
            self.i += 1
            out.append(one())
            while self.op(",") and not self.at("@,", "do", "the", "following"):
                self.i += 1
                out.append(one())
            if self.at("and"):
                self.i += 1
                out.append(one())
        return out

    def value_name(self):
        """A value's name and its type: a kind may stand before it; where none does, it is a whole number (§18.6)."""
        def named(k):                           # a name stands at the k-th token from here, 'the' before it or not
            k += self.peek(k) is not None and self.peek(k).low == "the"
            tok = self.peek(k)
            return tok is not None and tok.kind == "word" and tok.low not in RESERVED
        start = self.i
        self.i += self.at("the")
        tok = self.peek()
        if self.at("truth", "value") and named(2):
            self.i += 2
            return self.ident(), "bool"
        after = self.peek(1)
        if tok is not None and tok.kind == "word" and tok.low in KINDS and named(1) and not (
                tok.low == "text" and after.low in RESERVED):   # 'text' is not reserved: before 'the' it is a name
            self.i += 1
            return self.ident(), KINDS[tok.low]
        if self.at("text", "the") and named(2):
            raise OrlogError("SYNTAX", self.line, "'text' cannot stand before 'the' here: 'the' stands before the "
                             "kind, 'the text %s'" % self.peek(2).text)
        self.i = start
        return self.ident(), "int"

    def call(self):
        """A call of a procedure: its name, and the values it hands over, each with its name before it or not."""
        name, said = self.phrase_rest(), []

        def value():
            said.append(self.said_name())
            return self.cat_expr()
        return self.mk(Perform(name, self.listing(value), said))

    def use(self, start):
        """A name in an expression: a variable, a rule, or a rule with the one value behind its 'of' (§18.8)."""
        v = Var(self.ident(), None)
        if self.at("of") and not self.bare:
            self.i += 1
            operand = self.i
            v.arg = self.unary()                # one value, and the doubts of a phrase that takes one: see one()
            if v.arg.open == "conversion":
                self.taken.append((operand, self.i))
            takes = self.prog.takes.get(v.name)
            if self.arithmetic_follows() or takes == "text" and self.at("followed", "by"):
                self.taken.append((start, self.i))
            if takes == "bool":                 # before 'and', 'or' and a comparison: denied(), cmp_expr()
                self.lent = (start, self.i)
        return self.mk(v)

    def phrase_rest(self):
        """A call's name: its words, to the end of the statement, a ';' or a 'with' behind its first word. A name that
        begins with a reserved word names no procedure and is SYNTAX; a name no To clause defines is recorded and
        refused UNKNOWN-PROCEDURE once the whole clause has parsed (§13)."""
        first = self.peek()
        if first is None or first.kind != "word" or first.low in RESERVED:
            raise OrlogError("SYNTAX", self.line, "a call names a procedure: words that do not begin with a reserved "
                             "word")
        words = []
        while self.peek() is not None and self.peek().kind == "word" and not (words and self.at("with")):
            words.append(self.peek().low)
            self.i += 1
            if " ".join(words) in self.procs and (self.peek() is None or self.op(";")):
                break
        name = " ".join(words)
        if name not in self.procs:
            self.unknown.append(name)
        return name

    def target(self):
        if self.at("item"):
            self.i += 1
            index = self.item_number()
            return self.ident(), index
        return self.ident(), None

    def item_number(self):
        """The N of 'item N of X': one value, the 'of' behind which is the item's."""
        saved, self.bare = self.bare, True
        n = self.unary()
        self.bare = saved
        if self.arithmetic_follows():
            raise OrlogError("SYNTAX", self.line, "an item is written 'item N of xs', and an N that is worked out "
                             "stands in parentheses: item (k + 1) of xs")
        self.eat("of")
        return n

    def claim(self):
        self.eat("we", "claim", "that")
        cond = self.expr()
        oracle = ("computation",)
        named = given = False
        premises = []
        while self.op(","):             # ', by ...', then ', given ...', each at most once (SPEC §17 item 1)
            self.i += 1
            if self.at("by"):
                if named:
                    raise OrlogError("SYNTAX", self.line, "a claim names one oracle (red team E15)")
                if given:
                    raise OrlogError("SYNTAX", self.line, "a claim's ', by ...' stands before its ', given §...' "
                                     "(SPEC §17)")
                self.i += 1
                oracle = self.oracle()
                named = True
            elif self.at("given"):
                if given:
                    raise OrlogError("SYNTAX", self.line, "a claim has one ', given §...', and it names all the "
                                     "premises: ', given §1 and §2' (SPEC §17)")
                given = True
                self.i += 1
                premises.append(self.ref())
                while self.op(",") and self.peek(1) is not None and self.peek(1).kind == "ref":
                    self.i += 1
                    premises.append(self.ref())
                if self.at("and"):
                    self.i += 1
                    premises.append(self.ref())
            else:
                raise OrlogError("SYNTAX", self.line, "a claim continues with ', by ...' or ', given §...'")
        return self.mk(Claim(cond, oracle, premises))

    def oracle(self):
        if self.at("computation"):
            self.i += 1
            return ("computation",)
        if self.at("the", "theorem"):
            self.i += 2
            tok = self.peek()
            if tok is None or tok.kind != "str":
                raise OrlogError("SYNTAX", self.line, "the theorem is named in quotes")
            self.i += 1
            return ("theorem", tok.text[1:-1].replace('""', '"'))
        if self.at("the", "owner"):
            self.i += 2
            return ("owner",)
        if self.at("the", "certificate", "of"):
            self.i += 3
            r = self.ref()
            if self.at("under", "the", "theorem"):
                self.i += 3
                tok = self.peek()
                if tok is None or tok.kind != "str":
                    raise OrlogError("SYNTAX", self.line, "the determinacy theorem is named in quotes")
                self.i += 1
                return ("certificate", r, tok.text[1:-1].replace('""', '"'))
            return ("certificate", r)
        if self.at("agreement", "of"):
            self.i += 2
            a = self.ref()
            self.eat("and")
            return ("agreement", a, self.ref())
        raise OrlogError("SYNTAX", self.line, "an oracle is: computation, the theorem \"...\", the owner, "
                         "the certificate of §k, or agreement of §a and §b")

    def define(self):
        overrides = []
        if self.at("notwithstanding"):
            self.i += 1
            overrides.append(self.ref())
            while self.op(",") and self.peek(1) is not None and self.peek(1).kind == "ref":
                self.i += 1
                overrides.append(self.ref())
            if self.at("and"):
                self.i += 1
                overrides.append(self.ref())
            self.eat("@,")
        self.eat("define")
        name, value = self.ident(), None
        if self.at("of"):
            self.i += 1
            value = self.value_name()
        self.eat("as", hint=": a rule takes one value" if value and (self.at("and") or self.op(",")) else "")
        e = self.expr()
        proviso = None
        if self.op(","):
            self.i += 1
            if self.at("provided", "that"):
                self.i += 2
                proviso = self.expr()
            elif self.at("unless"):
                self.i += 1
                proviso = self.mk(Un("not", self.expr()))
            else:
                raise OrlogError("SYNTAX", self.line, "a definition continues with ', provided that' or ', unless'")
        self.prog.takes[name] = value and value[1]
        return self.mk(Define(name, e, proviso, overrides, value))

    # -- expressions, lowest precedence first
    def expr(self):
        return self.or_expr()

    def or_expr(self):
        a = self.and_expr()
        while self.at("or"):
            self.i += 1
            a = self.mk(Bin("or", a, self.and_expr()))
        return a

    def and_expr(self):
        a = self.denied()
        while self.at("and"):
            self.i += 1
            a = self.mk(Bin("and", a, self.denied()))
        return a

    def denied(self):
        start = self.i
        e = self.not_expr()
        if any(self.at(w) for w in COMPARES):       # cmp_expr took one already, and nothing else begins with one
            raise OrlogError("SYNTAX", self.line, "a comparison has two sides, and '%s' begins a third: (1 <= x and "
                             "x <= 10)" % " ".join(t.text for t in self.t[self.i:self.i + 2]))
        self.side = (start, self.i)
        while self.t[start].low == "not":
            start += 1
        if self.at_from(start - self.i, "it", "is", "not", "the", "case", "that") and (self.at("and") or self.at("or")):
            self.taken.append((start, self.i))
            if self.listed is not None and self.listed[1] == start - 1:     # 'the list 1 and (' reads on where
                self.taken.append(self.listed)                              # 'the list 1 and it' ends (§11 item 34)
        if self.lent is not None and self.lent[1] == self.i and (self.at("and") or self.at("or")):
            self.taken.append(self.lent)
        return e

    def not_expr(self):
        if self.at("not") or self.at("it", "is", "not", "the", "case", "that"):
            self.i += 1 if self.at("not") else 6
            self.nest()
            try:
                return self.mk(Un("not", self.not_expr()))
            finally:
                self.unnest()
        return self.cmp_expr()

    PREDS = ("even", "odd", "zero", "positive", "negative")
    # what begins a condition that lacks its first side
    HALVES = PREDS + ("at", "less", "greater", "is", "equals", "equal", "<", "<=", ">", ">=", "=", "!=")

    def cmp_expr(self):
        start = self.i
        a = self.cat_expr()
        if a.open == "followed by" and (self.at("is") or self.at("equals") or any(
                self.op(o) for o in ("<=", ">=", "!=", "<", ">", "="))):
            self.taken.append((start, self.i))
        lent = self.lent if self.lent is not None and self.lent[1] == self.i else None
        e = self.compared(a)
        if lent is not None and isinstance(e, Bin) and e.op in ("==", "!=") and e is not a:
            e.doubt = self.read_as([lent])
        return e

    def compared(self, a):
        """a, or the comparison that begins with it."""
        for sym, opn in (("<=", "<="), (">=", ">="), ("!=", "!="), ("<", "<"), (">", ">"), ("=", "==")):
            if self.op(sym):
                self.i += 1
                return self.mk(Bin(opn, a, self.cat_expr()))
        if self.at("equals"):
            self.i += 1
            return self.mk(Bin("==", a, self.cat_expr()))
        if self.at("is"):
            self.i += 1
            neg = False
            if self.at("not"):
                self.i += 1
                neg = True
            tok = self.peek()
            if self.at("between") and self._starts_expr(1) and self.peek(1).text != "-":    # else a variable's name
                raise OrlogError("SYNTAX", self.line, "'between' compares nothing: %s(x is at least 1 and x is at most "
                                 "10)" % ("not " if neg else ""))
            if tok is not None and tok.kind == "word" and tok.low in self.PREDS:
                self.i += 1
                e = self.mk(Un(tok.low, a))
                return self.mk(Un("not", e)) if neg else e
            if self.at("less", "than"):
                self.i += 2
                opn = ">=" if neg else "<"
            elif self.at("greater", "than"):
                self.i += 2
                opn = "<=" if neg else ">"
            elif self.at("at", "least"):
                self.i += 2
                opn = "<" if neg else ">="
            elif self.at("at", "most"):
                self.i += 2
                opn = ">" if neg else "<="
            else:
                if self.at("equal", "to"):
                    self.i += 2
                opn = "!=" if neg else "=="
            b = self.cat_expr()
            if neg and opn in ("<", ">", "<=", ">="):
                # 'is not less than' keeps IEEE meaning: not (a < b), which differs from a >= b for NaN
                inner = {"<": ">=", ">": "<=", "<=": ">", ">=": "<"}[opn]
                return self.mk(Un("not", self.mk(Bin(inner, a, b))))
            return self.mk(Bin(opn, a, b))
        return a

    def cat_expr(self):
        a = self.part()
        parts = [a]
        while self.at("followed", "by"):
            self.i += 2
            parts.append(self.part())
        if len(parts) == 1:
            return a
        a = self.mk(Cat(parts))
        a.open = "followed by"
        return a

    def part(self):
        """A part of a text: a sum, or one 'to N decimals' (§18.5). A division that is all of the sum gives its two
        operands to that node: of two whole numbers it is asked for no exact quotient."""
        a = self.sum_expr()
        n = self.peek(1)
        if not (self.at("to") and n is not None and n.kind == "num" and self.at_from(2, "decimals")):
            return a
        if "." in n.text:
            raise OrlogError("SYNTAX", self.line, "'to N decimals' takes a whole number of digits")
        self.i += 3
        both = (a.a, a.b) if isinstance(a, Bin) and a.op == "/" else (a, None)
        return self.mk(Places(whole(n.text), *both))

    def infix(self, start, e):
        """e's right operand began at token start."""
        self.behind(start, e.a, e.b)
        e.open = "operator"
        return e

    def behind(self, start, a, b):
        """b began at token start, behind a and an operator. A conversion at its end took b alone, and may be meant for
        both; not so where a is converted to the same Fix or Float, for then both are one, and to convert one to its own
        type is TYPE (§11 item 43): 'x as a float divided by y as a float' can be read in one way."""
        if b.open == "conversion" and not (isinstance(a, Conv) and a.target == getattr(b, "target", None) != "int"):
            self.taken.append((start, self.i))

    def sum_expr(self):
        a = self.term()
        while True:
            if self.at("plus") or self.op("+"):
                self.i += 1
                a = self.infix(self.i, self.mk(Bin("+", a, self.term(a))))
            elif self.at("minus") or self.op("-"):
                self.i += 1
                a = self.infix(self.i, self.mk(Bin("-", a, self.term(a))))
            else:
                return a

    def term(self, left=None):
        start = self.i
        a = self.unary()
        if left is not None:
            self.behind(start, left, a)
        while True:
            if self.at("times") or self.op("*"):
                self.i += 1
                a = self.infix(self.i, self.mk(Bin("*", a, self.unary())))
            elif self.at("divided", "by"):
                self.i += 2
                a = self.infix(self.i, self.mk(Bin("/", a, self.unary())))
            elif self.op("/"):
                self.i += 1
                a = self.infix(self.i, self.mk(Bin("/", a, self.unary())))
            elif self.at("modulo"):
                self.i += 1
                a = self.infix(self.i, self.mk(Bin("rem", a, self.unary())))
            else:
                return a

    def arithmetic_follows(self):
        return self.at("divided", "by") or any(
            self.at(w) for w in ("plus", "minus", "times", "modulo", "@+", "@-", "@*", "@/"))

    def unary(self):
        if self.op("-"):
            self.i += 1
            self.nest()
            try:
                a = self.mk(Un("neg", self.unary()))
                a.open = a.a.open
                return a
            finally:
                self.unnest()
        return self.postfix()

    def postfix(self):
        start = self.i
        a = self.atom()
        bare = self.i
        while True:
            if self.at("as", "an", "integer"):
                self.i += 3
                a = self.mk(Conv("as", "int", a))
            elif self.at("as", "a", "fixed"):
                self.i += 3
                a = self.mk(Conv("as", "fix", a))
            elif self.at("as", "a", "float"):
                self.i += 3
                a = self.mk(Conv("as", "float", a))
            elif self.at("rounded", "to", "an", "integer"):
                self.i += 4
                a = self.mk(Conv("rounded", "int", a))
            elif self.at("rounded", "to", "a", "fixed"):
                self.i += 4
                a = self.mk(Conv("rounded", "fix", a))
            elif self.at("rounded", "to", "a", "float"):
                self.i += 4
                a = self.mk(Conv("rounded", "float", a))
            elif self.at("scaled", "by") and self._is_num(2, "2") and self.at_from(3, "to", "the", "power"):
                self.i += 6
                a = self.mk(Bin("scaleb", a, self.power_operand()))
                if self.arithmetic_follows():
                    self.taken.append((start, self.i))
            else:
                if self.i > bare:
                    a.open = "conversion"
                return a

    def _is_num(self, k, text):
        tok = self.peek(k)
        return tok is not None and tok.kind == "num" and tok.text == text

    def at_from(self, k, *words):
        return all(self.peek(k + j) is not None and self.peek(k + j).kind == "word"
                   and self.peek(k + j).low == w for j, w in enumerate(words))

    def power_operand(self):
        """The N of 'scaled by 2 to the power N': an atom, or '-' before one, so that scalings chain left."""
        if self.op("-"):
            self.i += 1
            self.nest()
            try:
                return self.mk(Un("neg", self.power_operand()))
            finally:
                self.unnest()
        return self.atom()

    def atom(self):
        self.nest()
        try:
            return self._atom()
        finally:
            self.unnest()

    def _atom(self):
        tok = self.peek()
        if tok is None:
            raise OrlogError("SYNTAX", self.line, "an expression is missing")
        if tok.kind == "num":
            self.i += 1
            return self.mk(Num(tok.text))
        if tok.kind == "str":
            self.i += 1
            for esc, what in (("\\n", "a backslash and an n"), ("\\t", "a backslash and a t")):
                if esc in tok.text:
                    self.prog.notes.append({"note": "NO-ESCAPE", "clause": self.c.label, "literal": esc, "stored": what,
                                            "rule": "a text has no escapes; every Say ends its own line"})
            return self.mk(Str(tok.text[1:-1].replace('""', '"')))
        if self.op("("):
            self.i += 1
            saved, self.bare = self.bare, False
            e = self.expr()
            self.bare = saved
            self.eat("@)")
            e.open = None
            return e
        hint, before = "", self.t[self.i - 1].low if self.i else ""
        if before in ("and", "or") and tok.low in self.HALVES:
            both = "(x is %s 1 %s x is %s 10)" % (("at least", before, "at most") if before == "and" else
                                                  ("less than", before, "greater than"))
            hint = ": each side of '%s' is a whole condition, %s" % (before, both)
            if self.side and self.side[1] == self.i - 1 and "not" in [t.low for t in self.t[slice(*self.side)]]:
                hint += "; a 'not' for both sides stands in front, not %s" % both
        if tok.kind != "word":
            raise OrlogError("SYNTAX", self.line, "cannot begin an expression with '%s'%s" % (tok.text, hint))
        w = tok.low
        if w in ("true", "false"):
            self.i += 1
            return self.mk(BoolLit(w == "true"))
        if self.at("this", "law", "@'", "s", "seal"):
            self.i += 5
            return self.mk(Seal())
        if w == "item":
            self.i += 1
            index = self.item_number()
            return self.mk(Item(self.read_name("item N of"), index))
        if self.at("a", "list", "of"):
            self.i += 3
            n = self.sum_expr()
            self.eat("copies", "of")
            return self.mk(ListOf(n, self.unary()))
        if w == "the":
            two = self.peek(1)
            two = two.low if two is not None and two.kind == "word" else None
            if two in PHRASE_HEADS:
                return self.phrase()
            if self._the_is_filler():
                return self.use(self.i)
            raise OrlogError("SYNTAX", self.line, "cannot read 'the %s'" % (two or ""))
        if w in RESERVED:
            if w in PHRASE_HEADS:
                hint = ": its phrase is '%s'%s" % (PHRASE_HEADS[w], "; or '%s'" % MEANT[w] if w in MEANT else "")
            if w == "if" and before in ("be", "to"):
                hint = ": the value stands before its condition, 'A if C, otherwise B'"
            raise OrlogError("SYNTAX", self.line, "'%s' cannot begin an expression%s" % (tok.text, hint))
        return self.use(self.i)

    def phrase(self):
        start = self.i
        self.eat("the")
        if self.at("sum", "of", "the", "items", "of"):
            self.i += 5
            return self.mk(SumItems(self.ident()))
        if self.at("sum", "of"):
            self.i += 2
            return self.two("+", "and")
        if self.at("product", "of"):
            self.i += 2
            return self.two("*", "and")
        if self.at("quotient", "of"):
            self.i += 2
            return self.two("quot", "by")
        if self.at("remainder", "of"):
            self.i += 2
            return self.two("rem", "by")
        if self.at("larger", "of"):
            self.i += 2
            return self.two("max", "and")
        if self.at("smaller", "of"):
            self.i += 2
            return self.two("min", "and")
        if self.at("absolute", "value", "of"):
            self.i += 3
            return self.one(start, self.i, self.mk(Un("abs", self.unary())))
        if self.at("square", "root", "of"):
            self.i += 3
            return self.one(start, self.i, self.mk(Un("sqrt", self.unary())))
        if self.at("integer", "part", "of"):
            self.i += 3
            return self.one(start, self.i, self.mk(Un("trunc", self.unary())))
        if self.at("binary", "exponent", "of"):
            self.i += 3
            return self.one(start, self.i, self.mk(Un("logb", self.unary())))
        if self.at("negation", "of"):
            self.i += 2
            return self.one(start, self.i, self.mk(Un("neg", self.unary())))
        if self.at("length", "of"):
            self.i += 2
            return self.mk(Length(self.read_name("the length of")))
        if self.at("list"):
            self.i += 1
            if self.done():
                raise OrlogError("SYNTAX", self.line, "a list of written items has one at least: an empty list is "
                                 "'a list of 0 copies of 0'")
            items = [self.sum_expr()]
            while True:
                if self.op(",") and self._starts_expr(1):
                    self.i += 1
                    items.append(self.sum_expr())
                elif self.at("and") and self._starts_expr(1):
                    self.i += 1
                    items.append(self.sum_expr())
                    break
                else:
                    break
            self.listed = (start, self.i)
            return self.mk(ListLit(items))
        raise OrlogError("SYNTAX", self.line, "cannot read this phrase after 'the'")

    def _starts_expr(self, k):
        tok = self.peek(k)
        if tok is None:
            return False
        if tok.kind in ("num", "str"):
            return True
        if tok.kind == "op":
            return tok.text in ("(", "-")
        return tok.low not in RESERVED or tok.low in ("the", "item", "true", "false", "this")

    def two(self, opn, sep):
        a = self.sum_expr()
        self.eat(sep, hint=": of two numbers it is 'the sum of a and b', of a list 'the sum of the items of xs'"
                 if opn == "+" else "")
        start = self.i
        e = self.mk(Bin(opn, a, self.sum_expr()))
        if e.b.open:                    # the second operand goes on as far as arithmetic does
            self.taken.append((start, self.i))
        return e

    def one(self, start, operand, e):
        """e is a phrase of one operand: it takes the next value alone, and an operator after that stands outside. A
        conversion and the absolute value or the negation give the same in either order, but for a zero's sign and at
        the edge of a type: no doubt between the two, and still one with an operator before them."""
        if e.a.open == "conversion":
            if e.op in ("abs", "neg"):
                e.open = "conversion"
            else:
                self.taken.append((operand, self.i))
        if self.arithmetic_follows():
            self.taken.append((start, self.i))
        return e

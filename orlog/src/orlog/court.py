"""The court: standing for claims, by least and greatest fixed points. Never truth.

Two engines, both monotone operators on finite lattices:

  support   G(X) = {c : held(c) and premises(c) <= X}, where held(c) means the claim was evaluated, was true at
            every evaluation, and every backend agreed with the reference byte for byte. lfp(G) is WELL-FOUNDED.
            gfp(G) \\ lfp(G) is CIRCULAR: held claims, all of whose declared support is held, with some support
            chain reaching a cycle (on one, or resting on one). Premises are what the author declared: undeclared
            dependence is invisible to this operator (court finding L10).
            When lfp = gfp, G has exactly one fixed point, and iteration from any assignment reaches it
            (monotonicity and finite height: G^n(empty) <= G^n(X) <= G^n(all)). A closure over an empty lfp, or over
            a run whose backends disagreed, is VACUOUS and is never reported as closed (L10).
  argument  Dung's characteristic function F(S) = {a : every attacker of a is attacked by S}; lfp(F) is the grounded
            extension (IN); OUT is what IN attacks; the rest is UNDECIDED. Used for the court's own record.

Verdicts are computed by one deterministic Kleene schedule. chaotic_lfp exists to test, on fixtures, Cousot's
result (IMAG R.R. 88, 1977: any fair chaotic iteration from below the least fixed point of a monotone system
reaches it); no verdict uses it (L11).

Grounding is bound to the claim: GROUNDED requires a ledger line that ratifies this claim's own seal (its law
statement, claim id and law-seal). A ratified theorem *name* is recorded but grounds nothing by itself, because a
name says nothing about whether this check is the one the theorem characterizes (L4, L8; Urdr L28).
"""
import hashlib
import json
import random
import re

from .sema import law_stmt
from .syntax import RawIf

COURT_RULES = [
    "R1 integrity: a claim is held only if every backend agreed with the reference byte for byte (otherwise the "
    "integrity column reads CONTESTED, INCOMPLETE or REFERENCE-ONLY and no claim is held).",
    "R2 computation: a claim checked by the program's own computation carries no bits about the author's intent "
    "beyond the text; it can be WELL-FOUNDED, never GROUNDED.",
    "R3 agreement: 'by agreement of' is a label the author writes; the court treats it as computation.",
    "R4 certificate: the reading compares the check's counted operations (summed over its evaluations) with the "
    "certified clause's (summed over every execution of the clause before the claim's latest evaluation), at this "
    "input (CHEAPER at most 1/2, NOT CHEAPER above, CLAUSE NOT RUN at 0; NOT READ when R8 withholds the claim, since "
    "the receipt counts only finished evaluations). Counted operations are a unit-cost model, not "
    "time; the reading is not Blum's little-oh (Blum 1988; Wasserman & Blum 1997), which compares with the fastest "
    "program for the task. Difference from the computation must be argued from the check's characterization.",
    "R5 grounding: GROUNDED only if a ledger line ratifies this claim's own seal; nothing in the program can write the "
    "ledger, and nothing authenticates who did.",
    "R6 premises: a claim is WELL-FOUNDED only if it is held and its declared premises are (least fixed point); held "
    "claims whose declared support reaches a cycle are CIRCULAR (gfp minus lfp).",
    "R7 absence: a claim never evaluated is UNREACHED: neither supported nor refuted; a claim citing it is not "
    "supported through it.",
    "R8 a refused evaluation: when the run refuses at a claim's own clause with any code but CLAIM-REFUTED, an "
    "evaluation of the claim began and did not finish; the claim is not held, whatever its finished evaluations read. "
    "A claim inline in another statement shares its clause with a condition or another arm, so the refusal may come "
    "from there; it is not held either (withheld, possibly more than needed: this rule only ever withholds). A plain "
    "Otherwise clause evaluates nothing but its arm, so its claim's refusal is read exactly.",
]
CHEAP_RATIO = (1, 2)


def refusal_in_claim(site, refusal, r8=True):
    """'exact' when the run's refusal fell inside this claim's own evaluation, 'possible' when it may have, None when
    it did not. Every refusal names the clause whose statement is executing, a rule's refusal the clause that used the
    rule (SPEC §6, §7), so a refusal inside a claim's condition names the claim's clause. CLAIM-REFUTED is the claim's
    own verdict, counted before the run refuses, and is never one. A clause whose statement is the claim evaluates
    nothing else, and neither does a plain Otherwise clause whose arm is the claim: the If's condition runs at the
    If's own clause (the reporting pass's finding 15). An inline claim's clause also evaluates an If arm's condition,
    and perhaps another inline claim.

    r8 is the court's R8 (the doppler debate's DP-5, 2026-10-26). It is a parameter, never a module switch, so the
    value orl.py reads is the one every row reads; only the self-test's plant passes False (the reporting pass's
    finding 1: a switch the rows set first was never read at its shipped value)."""
    if not r8 or refusal is None:
        return None
    code, clause = refusal
    if code == "CLAIM-REFUTED" or clause != site.id:
        return None
    st = site.clause.stmt
    if st is site.stmt or (isinstance(st, RawIf) and st.kind == "otherwise" and st.then is site.stmt):
        return "exact"
    return "possible"


def reads_state(expr):
    """Whether an expression reads a variable, a list or a rule (iteratively; the tree is bounded anyway)."""
    from .syntax import Node, Var, Item, Length
    stack = [expr]
    while stack:
        n = stack.pop()
        if isinstance(n, (Var, Item, Length)):
            return True
        if isinstance(n, Node):
            stack.extend(getattr(n, k, None) for k in n.fields)
        elif isinstance(n, (list, tuple)):
            stack.extend(n)
    return False


def grounding_admissible(channel):
    """R2 and R3: the program's own computation, and the author's agreement label, can never be grounded."""
    return channel not in ("computation", "agreement")


def lfp(universe, step):
    x = set()
    while True:
        y = step(x)
        if y == x:
            return x
        x = y


def gfp(universe, step):
    x = set(universe)
    while True:
        y = step(x)
        if y == x:
            return x
        x = y


def chaotic_lfp(universe, member, rng):
    """Single-element updates in a random fair order: add c when member(c, X) holds, until none can be added."""
    x = set()
    pending = list(universe)
    while True:
        rng.shuffle(pending)
        changed = False
        for c in pending:
            if c not in x and member(c, x):
                x.add(c)
                changed = True
        if not changed:
            return x


def support_sets(claims, base, premises):
    """claims: ids; base: id -> bool; premises: id -> set of ids."""
    def step(x):
        return {c for c in claims if base[c] and premises[c] <= x}
    lo = lfp(claims, step)
    hi = gfp(claims, step)
    return lo, hi


def find_cycle(start, premises, within):
    """A premise path from start back to start inside `within`, or [] if start only rests on a cycle.
    Deterministic: premises are explored in sorted order."""
    stack = [(start, [start])]
    seen = set()
    while stack:
        node, path = stack.pop()
        for p in sorted(premises[node], reverse=True):
            if p == start:
                return path + [start]
            if p in within and p not in seen:
                seen.add(p)
                stack.append((p, path + [p]))
    return []


def grounded_extension(args, attacks):
    """Dung 1995. attacks: set of (attacker, target). Returns (IN, OUT, UNDECIDED)."""
    attackers = {a: {x for (x, y) in attacks if y == a} for a in args}

    def step(s):
        return {a for a in args if all(any((d, b) in attacks for d in s) for b in attackers[a])}
    inn = lfp(args, step)
    out = {a for a in args if any((x, a) in attacks for x in inn)}
    return inn, out, set(args) - inn - out


# ------------------------------------------------------------------ the ratification ledger
def claim_seal(law_seal, claim_id, claim_law):
    """A claim's own seal: the law it stands in, its claim id, and its own law statement (L17)."""
    return hashlib.sha256(b"orlog-claim-1" + bytes.fromhex(law_seal) + claim_id.to_bytes(4, "big") +
                          claim_law.encode("ascii")).hexdigest()


class LedgerBroken(Exception):
    """A ledger line that is not one whole JSON object (a write torn by a crash, say). The court then reads nothing:
    it fails closed with LEDGER-BROKEN, never a traceback and never a partial ledger (the foundations review found a
    torn last line raised JSONDecodeError and broke every reading, 2026-10-25)."""

    def __init__(self, line, why):
        Exception.__init__(self, "LEDGER-BROKEN at line %d: %s" % (line, why))
        self.line, self.why = line, why


THEOREM_NAME = re.compile(r"[A-Za-z0-9_.]+")    # a theorem line's canonical name: letters, digits, '_' and '.' only


def read_ledger(path):
    """The ledger, read whole or not at all (DH-1, a draft): every line one JSON object of a known shape ending in its
    newline, no blank line, a theorem's name in canonical form (refused, never normalized), and no two lines of one
    kind with one identity (a claim line's is its claim seal, a theorem line's its exact name). Several claims citing
    one theorem are not duplicates: citations live in the program, not in the ledger."""
    entries = []
    try:
        with open(path, "rb") as fh:
            data = fh.read()
    except FileNotFoundError:
        return entries
    lines = data.split(b"\n")
    last = lines.pop()              # what follows the last newline: nothing, in a ledger written whole
    if last:
        lines.append(last)
    seen = {}
    for i, raw in enumerate(lines, 1):
        if last and i == len(lines):
            raise LedgerBroken(i, "the last line has no final newline (a torn write is never read)")
        if not raw.strip():
            raise LedgerBroken(i, "a blank line (a ledger has none)")
        try:
            e = json.loads(raw.decode("utf-8"))
        except (UnicodeDecodeError, ValueError) as err:
            raise LedgerBroken(i, "%s: %s" % (type(err).__name__, err))
        if not isinstance(e, dict):
            raise LedgerBroken(i, "a line is not a JSON object")
        # its shape too, so that a well-formed object of the wrong shape fails closed here and never reaches the panel
        # as a traceback (the reporting pass's finding 17)
        kind = e.get("kind")
        if kind == "claim":
            s = e.get("claim_seal")
            if not (isinstance(s, str) and len(s) == 64 and all(ch in "0123456789abcdef" for ch in s)):
                raise LedgerBroken(i, "a claim line's claim_seal is not 64 lowercase hex digits")
            ident = ("claim", s)
        elif kind == "theorem":
            if not isinstance(e.get("name"), str):
                raise LedgerBroken(i, "a theorem line's name is not a text")
            if not THEOREM_NAME.fullmatch(e["name"]):
                raise LedgerBroken(i, "a theorem line's name is not in canonical form (letters, digits, '_' and '.' "
                                      "only): it is refused, never normalized")
            ident = ("theorem", e["name"])
        else:
            raise LedgerBroken(i, "a line's kind is neither claim nor theorem")
        if ident in seen:
            raise LedgerBroken(i, "a second %s line with the identity of line %d" % (kind, seen[ident]))
        seen[ident] = i
        e["_line"] = i
        entries.append(e)
    return entries


class ReceiptBroken(Exception):
    """A receipt the court cannot read by its exact grammar (RUNTIME-SPEC section 7), or cannot bind to its run's
    event chain: a torn write, a missing, malformed or extra field, a head that is not its trace's, a receipt moved to
    another backend or run. The court then reads nothing: it fails closed with RECEIPT-BROKEN, never a traceback and
    never a partial reading (DH-2, a draft)."""

    def __init__(self, where, why):
        Exception.__init__(self, "RECEIPT-BROKEN in %s: %s" % (where, why))
        self.where, self.why = where, why


DEC, HEX64 = r"(?:0|[1-9][0-9]*)", r"[0-9a-f]{64}"
RECEIPT_GRAMMAR = [         # RUNTIME-SPEC section 7, line by line in this order; then the claim lines and 'end'
    ("header", re.compile(r"orlog-receipt 0")),
    ("backend", re.compile(r"backend ([a-z0-9]+)")),
    ("law-seal", re.compile(r"law-seal (%s)" % HEX64)),
    ("text-seal", re.compile(r"text-seal (%s)" % HEX64)),
    ("status", re.compile(r"status (COMPLETED|REFUSED [A-Z][A-Z0-9-]* %s)" % DEC)),
    ("output-bytes", re.compile(r"output-bytes (%s)" % DEC)),
    ("output-sha256", re.compile(r"output-sha256 (%s)" % HEX64)),
    ("events", re.compile(r"events (%s)" % DEC)),
    ("trace-head", re.compile(r"trace-head (%s)" % HEX64)),
    ("ops", re.compile(r"ops (%s)" % DEC)),
    ("claims", re.compile(r"claims (%s)" % DEC)),
]
CLAIM_LINE = re.compile(r"claim (%s) (%s) (%s) (%s) (%s) (%s) (%s)" % ((DEC,) * 7))
VERIFIED_LINE = re.compile(r"VERIFIED ([a-z0-9]+) ([A-Za-z0-9_.-]+) (%s) (%s)" % (DEC, HEX64))


def read_receipt(src, where="the reference's receipt"):
    """A receipt by its exact grammar, or ReceiptBroken. src: the receipt's bytes (its final newline, no CR, its
    backend line required), or its lines as parse_receipt gives them (the backend line removed, so optional)."""
    if isinstance(src, (bytes, bytearray)):
        data = bytes(src)
        if not data.endswith(b"\n"):
            raise ReceiptBroken(where, "its last line has no final newline (a torn write is never read)")
        if b"\r" in data:
            raise ReceiptBroken(where, "it holds a CR")
        try:
            lines = data[:-1].decode("ascii").split("\n")
        except UnicodeDecodeError:
            raise ReceiptBroken(where, "it is not ASCII")
        need_backend = True
    else:
        lines = list(src)
        if not all(isinstance(x, str) and "\n" not in x and "\r" not in x for x in lines):
            raise ReceiptBroken(where, "a line is not one line of text")
        need_backend = False
    got, i = {}, 0
    for key, pat in RECEIPT_GRAMMAR:
        if key == "backend" and not need_backend and not (i < len(lines) and lines[i].startswith("backend ")):
            continue
        if i >= len(lines):
            raise ReceiptBroken(where, "it ends before its %s line (a partial receipt)" % key)
        m = pat.fullmatch(lines[i])
        if m is None:
            raise ReceiptBroken(where, "line %d is not its %s line: %r" % (i + 1, key, lines[i][:80]))
        got[key] = m.group(1) if m.groups() else None
        i += 1
    claims = []
    for k in range(int(got["claims"])):
        if i >= len(lines):
            raise ReceiptBroken(where, "it ends before its claim line %d (a partial receipt)" % k)
        m = CLAIM_LINE.fullmatch(lines[i])
        if m is None:
            raise ReceiptBroken(where, "line %d is not a claim line of eight fields, the last seven decimals: %r" % (
                i + 1, lines[i][:80]))
        v = [int(x) for x in m.groups()]
        if v[0] != k:
            raise ReceiptBroken(where, "line %d names claim %d where claim %d stands (id order)" % (i + 1, v[0], k))
        claims.append({"id": v[0], "clause": v[1], "evals": v[2], "trues": v[3], "cost": v[4], "ref": v[5],
                       "ref_cost": v[6]})
        i += 1
    if i >= len(lines) or lines[i] != "end":
        raise ReceiptBroken(where, "no end line after its claim lines (a partial receipt)")
    if i + 1 != len(lines):
        raise ReceiptBroken(where, "%d line(s) after its end line" % (len(lines) - i - 1))
    parts = got["status"].split(" ")
    return {"backend": got.get("backend"), "law_seal": got["law-seal"], "status": got["status"],
            "refusal": (parts[1], int(parts[2])) if parts[0] == "REFUSED" else None, "events": int(got["events"]),
            "trace_head": got["trace-head"], "claims": claims}


def bind_receipts(witness):
    """Every backend receipt the run kept, read by the exact grammar and accepted only if its backend, its run and its
    event-chain head match the line the stand-alone verifier (src/verify_chain.py, its own process, never imported)
    printed after recomputing the head from that backend's trace bytes. A match shows the receipt's integrity relative
    to that trace and the chain algorithm; it does not show the backend computed correctly, which stays the work of
    agreement and the proofs (DH-2, DH-3, drafts). Returns the backends bound."""
    chain = witness.get("chain")
    agreeing = sorted(witness.get("agreeing") or [])
    if chain is None:
        if agreeing:
            raise ReceiptBroken("the run", "backends are named as agreeing, but no receipt of theirs was kept to bind")
        return []
    run, lines = chain.get("run"), list(chain.get("verifier") or [])
    verified = {}
    for line in lines:
        m = VERIFIED_LINE.fullmatch(line)
        if m:
            if m.group(1) in verified:
                raise ReceiptBroken("the verifier's lines", "two lines for %s" % m.group(1))
            verified[m.group(1)] = (m.group(2), int(m.group(3)), m.group(4))
    receipts = chain.get("receipts") or {}
    for b in agreeing:
        if b not in receipts:
            raise ReceiptBroken("the %s receipt" % b, "the backend is named as agreeing, but its receipt was not kept")
    for b in sorted(receipts):
        where, rec = "the %s receipt" % b, receipts[b]
        try:
            data = rec["receipt"].encode("latin-1")
        except (TypeError, KeyError, AttributeError, UnicodeEncodeError):
            raise ReceiptBroken(where, "it is not a receipt record")
        r = read_receipt(data, where)
        if r["backend"] != b or rec.get("backend") != b:
            raise ReceiptBroken(where, "it names the backend %s (its record: %s)" % (r["backend"], rec.get("backend")))
        if rec.get("run") != run:
            raise ReceiptBroken(where, "it names the run %s, not this run %s" % (rec.get("run"), run))
        v = verified.get(b)
        if v is None:
            raise ReceiptBroken(where, "the verifier did not verify its chain: %s" % next(
                (x for x in lines if x.split(" ")[1:2] == [b]), "no line for it"))
        if v[0] != run:
            raise ReceiptBroken(where, "the verifier's line names the run %s, not this run %s" % (v[0], run))
        if (v[1], v[2]) != (r["events"], r["trace_head"]):
            raise ReceiptBroken(where, "its event-chain head %s after %d events is not the head %s after %d events "
                                       "the verifier recomputed from its trace" % (r["trace_head"][:16], r["events"],
                                                                                    v[2][:16], v[1]))
    return sorted(receipts)


def claim_seals(comp):
    """claim id -> its seal."""
    return {site.stmt.id: claim_seal(comp.law_seal, site.stmt.id, law_stmt(site.stmt)) for site in comp.an.claims}


# ------------------------------------------------------------------ the panel
def panel(comp, witness, ref_receipt_lines, ledger=(), r8=True):
    """One row per claim (by claim id), side by side; no scalar. r8: see refusal_in_claim."""
    an = comp.an
    # the receipts first, by their exact grammar, each backend's bound to its chain: a torn, malformed, forged or moved
    # receipt fails closed with RECEIPT-BROKEN before anything is read (DH-2, a draft)
    rc = read_receipt(ref_receipt_lines)
    bind_receipts(witness)
    agreed = witness.get("dissent_kind") == "NONE" and bool(witness.get("backends"))
    if agreed:
        names = sorted(witness.get("agreeing") or [])
        integrity = "AGREED (the reference and %s)" % ", ".join(names) if names else "AGREED"
    elif (witness.get("build_failed") or witness.get("stopped") or witness.get("fpenv_broken")) and not witness.get(
            "dissenting"):
        integrity = "INCOMPLETE (%s)" % "; ".join(
            ["did not build: " + ",".join(witness["build_failed"])] * bool(witness.get("build_failed")) +
            ["stopped by the host: " + ",".join(witness["stopped"])] * bool(witness.get("stopped")) +
            ["refused the floating-point state at entry: " + ",".join(witness["fpenv_broken"])]
            * bool(witness.get("fpenv_broken")))
    else:
        integrity = "CONTESTED" if witness.get("backends") else "REFERENCE-ONLY"
    recs = {c["id"]: c for c in rc["claims"]}
    status, refusal = rc["status"], rc["refusal"]
    # the run's own status, named in the reading: a refusal outside every claim was invisible in it (finding 6)
    clause_label = {c.id: c.label for c in comp.prog.clauses}
    run = ("REFUSED %s at §%s" % (refusal[0], clause_label.get(refusal[1], "?"))) if refusal else (status or "?")
    seals = claim_seals(comp)
    ratified = {e["claim_seal"]: e for e in ledger if e.get("kind") == "claim"}
    theorems = {e["name"]: e for e in ledger if e.get("kind") == "theorem"}

    rows, base, prem, label = {}, {}, {}, {}
    for site in an.claims:
        s = site.stmt
        k = s.id
        label[k] = "§" + site.label + ("" if sum(1 for x in an.claims if x.id == site.id) == 1 else "#%d" % k)
        r = recs.get(k, {"evals": 0, "trues": 0, "cost": 0, "ref": 0, "ref_cost": 0})
        o = s.oracle
        row = {"claim": k, "clause": label[k], "text": site.text}
        if o[0] == "computation":
            row["channel"] = "computation"
        elif o[0] == "agreement":
            row["channel"] = "agreement of §%s and §%s (a label; read as computation)" % (o[1], o[2])
        elif o[0] == "certificate":
            row["channel"] = "certificate of §%s" % o[1] + (" under the theorem \"%s\"" % o[2] if len(o) > 2 else "")
        elif o[0] == "theorem":
            row["channel"] = "theorem \"%s\"" % o[1]
        else:
            row["channel"] = "the owner"
        row["integrity"] = integrity
        hit = refusal_in_claim(site, refusal, r8)
        if hit == "exact":
            row["evaluation"] = "REFUSED at evaluation %d (%s), after %d true: not held (R8)" % (
                r["evals"] + 1, refusal[0], r["trues"])
        elif hit == "possible":
            row["evaluation"] = ("REFUSED at its clause (%s) after %d of %d evaluations true; the refusal may come from "
                                 "the condition or the other arm its clause holds: not held (R8)" % (
                                     refusal[0], r["trues"], r["evals"]))
        elif r["evals"] == 0:
            row["evaluation"] = "UNREACHED"
        elif r["trues"] < r["evals"]:
            row["evaluation"] = "REFUTED at evaluation %d (%s)" % (r["evals"], status)
        else:
            row["evaluation"] = "true in %d of %d evaluations" % (r["trues"], r["evals"])
        held = hit is None and r["evals"] > 0 and r["trues"] == r["evals"] and agreed
        if not reads_state(s.cond):
            row["condition"] = ("CONSTANT: it reads no variable, so it cannot depend on the run (if it always holds it "
                                "is a tautology airlock: Semiotic core TRIAGE, red team E5)")
        row["claim_seal"] = seals[k]
        if o[0] == "certificate":
            row["cost"] = "check %d ops / certified clause %d ops (counted, unit cost)" % (r["cost"], r["ref_cost"])
            if hit is not None:             # the receipt counts finished evaluations only (finding 10)
                row["cost_reading"] = "NOT READ: %s refused (R8); the line counts its %d finished evaluations" % (
                    "evaluation %d" % (r["evals"] + 1) if hit == "exact" else "an evaluation at its clause", r["evals"])
            elif r["ref_cost"] == 0:
                row["cost_reading"] = "CLAUSE NOT RUN"
            elif r["cost"] * CHEAP_RATIO[1] <= r["ref_cost"] * CHEAP_RATIO[0]:
                row["cost_reading"] = "CHEAPER (at most 1/2 of the clause's counted ops, this input)"
            else:
                row["cost_reading"] = "NOT CHEAPER (above 1/2 of the clause's counted ops, this input)"
        cited = o[1] if o[0] == "theorem" else (o[2] if o[0] == "certificate" and len(o) > 2 else None)
        if cited is not None:
            row["theorem"] = ("ratified by name, ledger line %d (grounds nothing alone)" % theorems[cited]["_line"]
                              if cited in theorems else "cited, not ratified")
        e = ratified.get(seals[k])
        if not grounding_admissible(o[0]):
            row["ratification"] = "not admissible for this channel (R2, R3)"
            ext = False
        else:
            row["ratification"] = ("this claim ratified, ledger line %d" % e["_line"]) if e else "this claim not ratified"
            ext = e is not None
        row["external_bits"] = ("none beyond the text" if o[0] in ("computation", "agreement") else
                                "only through a ledger line ratifying this claim")
        base[k] = held
        prem[k] = {comp.prog.by_label[p].stmt.id for p in s.premises}
        rows[k] = (row, held and ext)
    ids = set(rows)
    sup_lo, sup_hi = support_sets(ids, base, prem)
    gr_lo, _ = support_sets(ids, {k: rows[k][1] for k in ids}, prem)
    circular = sup_hi - sup_lo
    out = []
    for k in sorted(rows):
        row = rows[k][0]
        if k in sup_lo:
            row["support"] = "WELL-FOUNDED"
        elif row["evaluation"] == "UNREACHED":
            row["support"] = "UNREACHED"
        elif k in sup_hi:
            cyc = find_cycle(k, prem, circular)
            row["support"] = "CIRCULAR (in gfp, not in lfp)"
            row["cycle"] = " -> ".join(label[x] for x in cyc) if cyc else "rests on a cycle, not on one"
        else:
            row["support"] = "UNSUPPORTED"
        row["grounding"] = "GROUNDED" if k in gr_lo else "UNGROUNDED"
        out.append(row)
    if not agreed and (witness.get("build_failed") or witness.get("stopped") or witness.get("fpenv_broken")) \
            and not witness.get("dissenting"):
        sandwich = "VACUOUS (not every execution finished the run: a backend did not build or was stopped%s)" % (
            ", or refused the floating-point state at its entry" if witness.get("fpenv_broken") else "")
    elif not agreed:
        sandwich = "VACUOUS (the backends did not all agree)"
    elif not sup_lo:
        sandwich = "VACUOUS (no claim is well-founded)"
    else:
        sandwich = "CLOSED" if sup_lo == sup_hi else "OPEN"
    summary = {             # the run and its integrity first, and why a claim is not held counted apart (finding 9)
        "run": run,
        "integrity": integrity,
        "claims": len(out),
        "well_founded": sum(1 for r in out if r["support"] == "WELL-FOUNDED"),
        "circular": sum(1 for r in out if r["support"].startswith("CIRCULAR")),
        "unreached": sum(1 for r in out if r["support"] == "UNREACHED"),
        "unsupported": sum(1 for r in out if r["support"] == "UNSUPPORTED"),
        "refuted": sum(1 for r in out if r["evaluation"].startswith("REFUTED")),
        "refused_evaluation": sum(1 for r in out if r["evaluation"].endswith("(R8)")),
        "grounded": sum(1 for r in out if r["grounding"] == "GROUNDED"),
        "sandwich": sandwich,
        "ledger_entries": len(list(ledger)),
    }
    return {"rules": COURT_RULES, "rows": out, "summary": summary}


def court_artifact(comp, p):
    body = {"data": p, "provenance": {"law_seal": comp.law_seal, "text_seal": comp.text_seal},
            "claim_class": "orlog_court_standing_under_declared_rules_only",
            "validity_scope": {"certifies": ["standing computed by the declared rules from this run's receipts and "
                                             "the ledger as read"],
                               "does_not_certify": ["that any claim is true",
                                                    "that the ledger's ratifications were made by a person (nothing "
                                                    "authenticates a person)",
                                                    "that a cited theorem says what the claim uses it for",
                                                    "dependence the author did not declare as a premise"],
                               "unmeasured": ["time or work: operations are counted at unit cost",
                                              "any input but this one"]},
            "forbidden_interpretations": ["GROUNDED means true", "WELL-FOUNDED means correct",
                                          "CHEAPER means the check is independent of the computation",
                                          "a closed sandwich means the author's premises are complete"]}
    body["chain_hash"] = hashlib.sha256(json.dumps(body, sort_keys=True, ensure_ascii=True).encode()).hexdigest()
    return body


def chaotic_agrees(universe, base, premises, trials=200, seed=7):
    """Cousot's chaotic iteration on one instance: every random fair order reaches Kleene's lfp (a test of
    chaotic_lfp on a fixture, not of any verdict)."""
    lo, _ = support_sets(universe, base, premises)
    rng = random.Random(seed)
    for _ in range(trials):
        if chaotic_lfp(universe, lambda c, x: base[c] and premises[c] <= x, rng) != lo:
            return False
    return True

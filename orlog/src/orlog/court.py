"""The court: standing for claims, by least and greatest fixed points. Never truth.

Two engines, both monotone operators on finite lattices:

  support   G(X) = {c : held(c) and premises(c) <= X}, where held(c) means the claim was evaluated, was true at
            every evaluation, and every backend agreed with the reference byte for byte. lfp(G) is WELL-FOUNDED.
            gfp(G) \\ lfp(G) is CIRCULAR: held claims, all of whose declared support is held, with some support
            chain reaching a cycle (on one, or resting on one). Premises are what the author declared: undeclared
            dependence is invisible to this operator (court finding L10). Grounding sees it: R10 reads each claim's
            backward slice of the lowered program (slice.py, DH-6), and a claim whose slice reaches a constant or a
            rule definition nothing declared, or whose slice cannot be computed, is never GROUNDED.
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
import os
import random
import re

from .sema import law_stmt
from .syntax import Claim, RawIf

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
    "A claim inline in another statement shares its clause with a condition, another arm, a loop's bounds or its list, "
    "so the refusal may come from there; it is not held either (withheld, possibly more than needed: this rule only "
    "ever withholds). A plain Otherwise clause evaluates nothing but its arm, so its claim's refusal is read exactly.",
    "R9 typed terminals: the ledger line ratifying a claim's seal names its kind of ground. Testimony "
    "is a person's ratification (a line that names no ground, as every line written before DH-5, is read as "
    "testimony and the row says so). A theorem-citation cites a published theorem by name, graded below a "
    "certificate. A certificate names a "
    "certificate line of the ledger that binds the statement sha256, the theorem name, the axiom inventory, the "
    "checker's identity, its invocation (the gate's command and the freeze list sha256 it was given) and its run's "
    "console sha256, each equal to a record of the certificate registry, which states its own trust root (the "
    "owner's anchors and the frozen artifacts they hash) and refuses a record not reachable from it. A citation or a "
    "certificate grounds only a claim whose channel cites its theorem. A theorem line naming a theorem alone is a "
    "citation, never a certificate, and grounds nothing alone (R5). A GROUNDED row names its kind, and the kinds of "
    "its premises apart. Nothing authenticates a person; the registry's anchors are stated, not read; a certificate "
    "shows that its line equals a record reachable from the root, not that the recorded run took place nor that the "
    "theorem says what the claim uses it for.",
    "R10 slice: a claim is GROUNDED only if its backward slice of the lowered program (every clause its condition "
    "can depend on, by data or control, through procedures, rules and lists: a sound over-approximation, ARGUED) is "
    "RESOLVED and every constant and rule definition in it is declared: named by the claim's own clause, by the "
    "clause its channel cites (whose own slice it then covers), or by a premise (a premise claim covers its slice; a "
    "premise naming a definition is a declared leaf that grounds nothing by itself). Otherwise it reads "
    "UNDECLARED-DEPENDENCY, or UNRESOLVED with its reason. This rule only withholds, and only GROUNDED: WELL-FOUNDED "
    "is unchanged. The slice reads the lowering, not the reference, so a dependence the lowering drops is not seen "
    "(DOCTRINE T11); a declared constant is not shown to have the value its author meant.",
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
    from .syntax import Node, Var, Item, Length, SumItems
    stack = [expr]
    while stack:
        n = stack.pop()
        if isinstance(n, (Var, Item, Length, SumItems)):
            return True
        if isinstance(n, Node):
            stack.extend(getattr(n, k, None) for k in n.fields)
        elif isinstance(n, (list, tuple)):
            stack.extend(n)
    return False


def grounding_admissible(channel):
    """R2 and R3: the program's own computation, and the author's agreement label, can never be grounded."""
    return channel not in ("computation", "agreement")


def cited_theorem(oracle):
    """The theorem a claim's channel cites, or None: a citation or a certificate grounds it only through that (R9)."""
    return oracle[1] if oracle[0] == "theorem" else (
        oracle[2] if oracle[0] == "certificate" and len(oracle) > 2 else None)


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
SHA256_HEX = re.compile(r"[0-9a-f]{64}")
GROUNDS = ("testimony", "theorem-citation", "certificate")     # R9: the three kinds of terminal (DH-5)
# a ledger line's identity by its kind: read_ledger refuses a second line of one kind with one identity (DH-1), and
# orl.py's ratify commands read the ledger for one before they write (DH-5)
LEDGER_IDENTITY = {"claim": ("claim_seal",), "theorem": ("name",), "certificate": ("statement_sha256", "theorem")}


def _one_each(pairs):
    """A JSON object's members, each name once: json.loads alone keeps the last of a name given twice, so a reader of
    the text could be shown one value and the court read another (DH-5)."""
    obj = {}
    for k, v in pairs:
        if k in obj:
            raise ValueError("a member named twice: %r" % k)
        obj[k] = v
    return obj


def _path_text(x):
    """A non-empty text with no NUL that encodes to UTF-8 (a lone surrogate does not): open() and encode() would raise
    on either, a traceback where the reader owes a refusal (DH-5)."""
    if not (isinstance(x, str) and x and chr(0) not in x):
        return False
    try:
        x.encode("utf-8")
    except UnicodeEncodeError:
        return False
    return True


def _hex64(x):
    return isinstance(x, str) and SHA256_HEX.fullmatch(x) is not None


def _canonical(x):
    return isinstance(x, str) and THEOREM_NAME.fullmatch(x) is not None


def ground_shape(e):
    """None when a claim line's ground fields have their shape (DH-5), else why not. A line that names no ground (as
    every line 'orl.py ratify' wrote before DH-5) is a person's ratification: it is read as testimony and the row says
    the kind was read, not written; it may then name neither a theorem nor a certificate. A ground written as null is
    none of the three kinds."""
    g = e.get("ground")
    if "ground" not in e or g == "testimony":
        if "theorem" in e or "certificate" in e:
            return "a line read as testimony names a theorem or a certificate"
        return None
    if g == "theorem-citation":
        if "certificate" in e:
            return "a theorem-citation line names a certificate"
        return None if _canonical(e.get("theorem")) else "its theorem is not a name in canonical form"
    if g == "certificate":
        c = e.get("certificate")
        if "theorem" in e:
            return "a certificate line names its theorem only inside its certificate"
        if not (isinstance(c, list) and len(c) == 2 and _hex64(c[0]) and _canonical(c[1])):
            return "its certificate is not [statement sha256, theorem name]"
        return None
    return "it is none of %s" % ", ".join(GROUNDS)


CHECKER_KEYS, INVOCATION_KEYS = {"image", "coq", "libraries"}, {"command", "freeze_list_sha256"}


def certificate_shape(e):
    """None when a certificate's fields have their shape, else why not; one shape for a ledger line and a registry
    record (DH-5): the statement sha256, the theorem name, the axiom inventory (distinct canonical names),
    the checker's identity (image, Coq, libraries as names to versions), its invocation (the gate's command and the
    freeze list sha256 it was given) and its run's console sha256."""
    if not _hex64(e.get("statement_sha256")):
        return "its statement_sha256 is not 64 lowercase hex digits"
    if not _canonical(e.get("theorem")):
        return "its theorem is not a name in canonical form"
    ax = e.get("axioms")
    if not (isinstance(ax, list) and all(_canonical(a) for a in ax) and len(set(ax)) == len(ax)):
        return "its axioms are not a list of distinct names in canonical form"
    ch = e.get("checker")
    if not (isinstance(ch, dict) and set(ch) == CHECKER_KEYS and all(isinstance(ch[k], str) and ch[k]
                                                                     for k in ("image", "coq"))
            and isinstance(ch["libraries"], dict)
            and all(isinstance(k, str) and k and isinstance(v, str) and v for k, v in ch["libraries"].items())):
        return "its checker is not image, coq and libraries, each a text (libraries: names to versions)"
    inv = e.get("invocation")
    if not (isinstance(inv, dict) and set(inv) == INVOCATION_KEYS and isinstance(inv["command"], str)
            and inv["command"] and _hex64(inv["freeze_list_sha256"])):
        return "its invocation is not a command and a freeze_list_sha256"
    if not _hex64(e.get("console_sha256")):
        return "its console_sha256 is not 64 lowercase hex digits"
    return None


class RegistryBroken(Exception):
    """A certificate registry that is not one whole JSON object of its shape. The court then reads nothing, as for
    LEDGER-BROKEN (DH-5)."""

    def __init__(self, why):
        Exception.__init__(self, "REGISTRY-BROKEN: %s" % why)
        self.why = why


REGISTRY_FORMAT = "orlog-certificate-registry-1"
CERT_FIELDS = ("statement_sha256", "theorem", "axioms", "checker", "invocation", "console_sha256")


def read_registry(path):
    """The certificate registry (DH-5), read whole or not at all; None when there is no file. It states its
    own trust root: root.anchors, the owner's anchors (folder, variable, the sha256 of the folder's freeze list, and
    where they are listed), stated and not read, since the court cannot read a repository variable; root.frozen, for
    each anchored folder the registry's copy of the frozen artifact its anchor hashes. Each record is reachable from
    the root when (1) its anchor folder is a root anchor and the freeze list sha256 it was given is that anchor, (2)
    the registry holds that folder's frozen artifact and it hashes to the anchor, and (3) the artifact lists the
    record's statement path with the record's statement sha256. A record that is not is refused (in 'refused', with
    why); a certificate line resting on it grounds nothing. Reaching the root binds a record's statement and freeze
    list, not its other fields (its theorem name, axiom inventory, checker identity, command and console sha256 are
    its own statements), nor that the path is the folder's statement file (an artifact also lists plants and the
    gate's files): a record is a person's act (AGENTS.md section 3). The registry's sha256 is returned with it, for
    the court's artifact to name."""
    try:
        with open(path, "rb") as fh:
            data = fh.read()
    except FileNotFoundError:
        return None
    try:
        reg = json.loads(data.decode("utf-8"), object_pairs_hook=_one_each)
    except (UnicodeDecodeError, ValueError) as err:
        raise RegistryBroken("%s: %s" % (type(err).__name__, err))
    except RecursionError:
        raise RegistryBroken("nested past the reader's depth")
    if not (isinstance(reg, dict) and set(reg) == {"format", "root", "records"}):
        raise RegistryBroken("not an object of format, root and records")
    if reg["format"] != REGISTRY_FORMAT:
        raise RegistryBroken("its format is not %s" % REGISTRY_FORMAT)
    root = reg["root"]
    if not (isinstance(root, dict) and set(root) == {"trust", "anchors", "frozen"} and isinstance(root["trust"], str)
            and root["trust"] and isinstance(root["anchors"], list) and isinstance(root["frozen"], dict)):
        raise RegistryBroken("its root is not trust, anchors and frozen")
    anchors = {}
    for a in root["anchors"]:
        if not (isinstance(a, dict) and set(a) == {"folder", "variable", "sha256", "source"} and _canonical(a["folder"])
                and isinstance(a["variable"], str) and a["variable"] and _hex64(a["sha256"])
                and isinstance(a["source"], str) and a["source"]):
            raise RegistryBroken("a root anchor is not folder, variable, sha256 and source")
        if a["folder"] in anchors:
            raise RegistryBroken("two root anchors for the folder %s" % a["folder"])
        anchors[a["folder"]] = a
    for f, rel in root["frozen"].items():
        if not (_canonical(f) and _path_text(rel) and not rel.startswith(("/", "\\"))
                and ".." not in rel.replace("\\", "/").split("/") and ":" not in rel):
            raise RegistryBroken("a frozen artifact's path is not a relative path inside the registry's folder")
    records, refused, idents = {}, {}, set()
    if not isinstance(reg["records"], list):
        raise RegistryBroken("its records are not a list")
    here = os.path.dirname(os.path.abspath(path))
    for r in reg["records"]:
        if not (isinstance(r, dict) and set(r) == {"id", "statement_path", "anchor"} | set(CERT_FIELDS)
                and _canonical(r["id"]) and _path_text(r["statement_path"])
                and _canonical(r["anchor"])):
            raise RegistryBroken("a record is not id, statement_path, anchor and a certificate's fields")
        why = certificate_shape(r)
        if why:
            raise RegistryBroken("record %s: %s" % (r["id"], why))
        if r["id"] in records or (r["statement_sha256"], r["theorem"]) in idents:
            raise RegistryBroken("record %s: a second record with its id or its statement and theorem" % r["id"])
        records[r["id"]] = r
        idents.add((r["statement_sha256"], r["theorem"]))
        a = anchors.get(r["anchor"])
        rel = root["frozen"].get(r["anchor"])
        if a is None:
            refused[r["id"]] = "its anchor folder %s is not a root anchor" % r["anchor"]
        elif r["invocation"]["freeze_list_sha256"] != a["sha256"]:
            refused[r["id"]] = "the freeze list sha256 it was given is not the root anchor of %s" % r["anchor"]
        elif rel is None:
            refused[r["id"]] = "the registry holds no frozen artifact for %s" % r["anchor"]
        else:
            try:
                with open(os.path.join(here, rel), "rb") as fh:
                    art = fh.read()
            except OSError:
                art = None
            if art is None:
                refused[r["id"]] = "the frozen artifact of %s is missing" % r["anchor"]
            elif hashlib.sha256(art).hexdigest() != a["sha256"]:
                refused[r["id"]] = "the frozen artifact of %s does not hash to its anchor" % r["anchor"]
            elif ("%s  %s" % (r["statement_sha256"], r["statement_path"])).encode("utf-8") not in art.split(b"\n"):
                refused[r["id"]] = "the frozen artifact of %s does not list %s with its statement sha256" % (
                    r["anchor"], r["statement_path"])
    return {"root": root, "records": records, "refused": refused, "sha256": hashlib.sha256(data).hexdigest()}


def certificate_admits(line, registry):
    """(record id, None) when a ledger certificate line is one of the registry's reachable records, field for field;
    else (None, why). The five ruled plants are these refusals: a wrong statement hash, a statement absent from the
    registry, an axiom inventory exceeding the registry's, a checker identity not the recorded one, and a record not
    reachable from the root (DH-5)."""
    if registry is None:
        return None, "no certificate registry was read"
    recs = list(registry["records"].values())
    same = [r for r in recs if r["statement_sha256"] == line["statement_sha256"] and r["theorem"] == line["theorem"]]
    if not same:
        if any(r["theorem"] == line["theorem"] for r in recs):
            return None, "a wrong statement hash: the registry records the theorem %s with another statement" % (
                line["theorem"])
        if any(r["statement_sha256"] == line["statement_sha256"] for r in recs):
            return None, "the registry records another theorem for this statement"
        return None, "the statement is absent from the registry"
    r = same[0]
    extra = sorted(set(line["axioms"]) - set(r["axioms"]))
    if extra:
        return None, "the axiom inventory exceeds the registry's (%s)" % ", ".join(extra)
    if sorted(line["axioms"]) != sorted(r["axioms"]):
        return None, "the axiom inventory is not the registry's"
    if line["checker"] != r["checker"]:
        return None, "the checker identity is not the recorded one"
    if line["invocation"] != r["invocation"]:
        return None, "the invocation is not the recorded one"
    if line["console_sha256"] != r["console_sha256"]:
        return None, "the console sha256 is not the recorded one"
    if r["id"] in registry["refused"]:
        return None, "the record %s is not reachable from the root: %s" % (r["id"], registry["refused"][r["id"]])
    return r["id"], None


def terminal(e, cited, certs, registry):
    """R9 (DH-5): the kind of terminal a claim line names and whether it grounds its claim, as (kind or None,
    the row's words). A theorem-citation or a certificate grounds only a claim whose channel cites its theorem."""
    g = e.get("ground")
    if "ground" not in e or g == "testimony":
        return "testimony", "testimony, ledger line %d%s" % (e["_line"], " (no ground written: read as testimony)"
                                                             if "ground" not in e else "")
    thm = e["theorem"] if g == "theorem-citation" else e["certificate"][1]
    if cited != thm:
        return None, "%s of \"%s\", ledger line %d: this claim cites %s, so it is not grounded through it" % (
            g, thm, e["_line"], "\"%s\"" % cited if cited is not None else "no theorem")
    if g == "theorem-citation":
        return g, "theorem-citation of \"%s\", ledger line %d (graded below a certificate)" % (thm, e["_line"])
    c = certs.get(tuple(e["certificate"]))
    if c is None:
        return None, "certificate of \"%s\", ledger line %d: no certificate line of that statement and theorem" % (
            thm, e["_line"])
    rid, why = certificate_admits(c, registry)
    if why:
        return None, "certificate of \"%s\", ledger lines %d and %d: refused (%s)" % (thm, e["_line"], c["_line"], why)
    return g, "certificate of \"%s\", ledger lines %d and %d, registry record %s" % (thm, e["_line"], c["_line"], rid)


class Ledger(list):
    """A ledger's lines as they were read, and the sha256 of the bytes they were read from (None: there was no file)."""
    sha256 = None


def read_ledger(path):
    """The ledger, read whole or not at all (DH-1, a draft): every line one JSON object of a known shape ending in its
    newline, no blank line, a theorem's name in canonical form (refused, never normalized), and no two lines of one
    kind with one identity (a claim line's is its claim seal, a theorem line's its exact name, a certificate line's
    its statement sha256 and theorem name, as DH-1 (a) foresaw). A claim line's ground and a certificate line have
    their shapes (DH-5). Several claims citing one theorem are not duplicates: citations live in the
    program, not in the ledger."""
    entries = Ledger()
    try:
        with open(path, "rb") as fh:
            data = fh.read()
    except FileNotFoundError:
        return entries
    entries.sha256 = hashlib.sha256(data).hexdigest()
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
            e = json.loads(raw.decode("utf-8"), object_pairs_hook=_one_each)
        except (UnicodeDecodeError, ValueError) as err:
            raise LedgerBroken(i, "%s: %s" % (type(err).__name__, err))
        except RecursionError:
            raise LedgerBroken(i, "nested past the reader's depth")
        if not isinstance(e, dict):
            raise LedgerBroken(i, "a line is not a JSON object")
        # its shape too, so that a well-formed object of the wrong shape fails closed here and never reaches the panel
        # as a traceback (the reporting pass's finding 17)
        kind = e.get("kind")
        if kind == "claim":
            s = e.get("claim_seal")
            if not (isinstance(s, str) and len(s) == 64 and all(ch in "0123456789abcdef" for ch in s)):
                raise LedgerBroken(i, "a claim line's claim_seal is not 64 lowercase hex digits")
            why = ground_shape(e)
            if why:
                raise LedgerBroken(i, "a claim line's ground: " + why)
        elif kind == "certificate":
            why = certificate_shape(e)
            if why:
                raise LedgerBroken(i, "a certificate line: " + why)
        elif kind == "theorem":
            if not isinstance(e.get("name"), str):
                raise LedgerBroken(i, "a theorem line's name is not a text")
            if not THEOREM_NAME.fullmatch(e["name"]):
                raise LedgerBroken(i, "a theorem line's name is not in canonical form (letters, digits, '_' and '.' "
                                      "only): it is refused, never normalized")
        else:
            raise LedgerBroken(i, "a line's kind is none of claim, theorem and certificate")
        ident = (kind,) + tuple(e[k] for k in LEDGER_IDENTITY[kind])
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


DEC, HEX64 = r"(?:0|[1-9][0-9]{0,19})", r"[0-9a-f]{64}"     # a count fits in 64 bits: 20 digits at most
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


def bind_receipts(witness, law_seal=None):
    """Every backend receipt the run kept, read by the exact grammar and accepted only if its backend, its run and its
    event-chain head match the line the stand-alone verifier (src/verify_chain.py, its own process, never imported)
    printed after recomputing the head from that backend's trace bytes. A match shows the receipt's integrity relative
    to that trace and the chain algorithm; it does not show the backend computed correctly, which stays the work of
    agreement and the proofs (DH-2, DH-3, drafts). law_seal, when given: the law every receipt must be of. Returns the
    backends bound."""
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
        if law_seal is not None and r["law_seal"] != law_seal:
            raise ReceiptBroken(where, "it is of the law %s, not of this law %s" % (r["law_seal"][:16], law_seal[:16]))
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


def claim_labels(comp):
    """claim id -> the label the court prints of it: its clause's, and #id where the clause holds several claims."""
    clauses = [site.id for site in comp.an.claims]
    return {site.stmt.id: "§" + site.label + ("" if clauses.count(site.id) == 1 else "#%d" % site.stmt.id)
            for site in comp.an.claims}


def premise_closure(k, prem):
    """Every claim k's declared premises reach, k itself included."""
    seen, todo = {k}, [k]
    while todo:
        for p in prem.get(todo.pop(), ()):
            if p not in seen:
                seen.add(p)
                todo.append(p)
    return seen


# ------------------------------------------------------------------ the panel
def panel(comp, witness, ref_receipt_lines, ledger=(), r8=True, registry=None, r10=True):
    """One row per claim (by claim id), side by side; no scalar. r8: see refusal_in_claim. registry: the certificate
    registry as read_registry returns it, or None (no registry: a certificate grounds nothing, R9). r10: the court's
    R10 (DH-6), a parameter like r8 and never a module switch; only tests/court_monotone.py's comparison passes False,
    to measure what R10 withholds."""
    from .slice import slice_claims
    an = comp.an
    # the receipts first, by their exact grammar, each backend's bound to its chain: a torn, malformed, forged or moved
    # receipt fails closed with RECEIPT-BROKEN before anything is read (DH-2, a draft)
    rc = read_receipt(ref_receipt_lines)
    if rc["law_seal"] != comp.law_seal:
        raise ReceiptBroken("the reference's receipt", "it is of the law %s, not of this law %s" % (
            rc["law_seal"][:16], comp.law_seal[:16]))
    bind_receipts(witness, comp.law_seal)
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
    certs = {(e["statement_sha256"], e["theorem"]): e for e in ledger if e.get("kind") == "certificate"}
    slices = slice_claims(comp)             # R10 (DH-6): what each condition can depend on, and what is undeclared
    kind_words = {"constant": "a constant", "rule definition": "a rule definition"}

    rows, base, prem, label, kinds, withheld = {}, {}, {}, claim_labels(comp), {}, {}
    for site in an.claims:
        s = site.stmt
        k = s.id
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
                                 "what else its clause works out (a condition, another arm, a loop's bounds): not held "
                                 "(R8)" % (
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
        cited = cited_theorem(o)
        if cited is not None:
            row["theorem"] = ("ratified by name, ledger line %d (grounds nothing alone)" % theorems[cited]["_line"]
                              if cited in theorems else "cited, not ratified")
        e = ratified.get(seals[k])
        if not grounding_admissible(o[0]):
            row["ratification"] = "not admissible for this channel (R2, R3)"
            ext = False
        else:
            row["ratification"] = ("this claim ratified, ledger line %d" % e["_line"]) if e else "this claim not ratified"
            ext = False
            # the seal binds the law and the claim id; a line whose own words name others would show a person one thing
            # and the court another
            if e is not None and (e.get("law_seal", comp.law_seal), e.get("claim_id", k)) != (comp.law_seal, k):
                row["ratification"] = ("this claim not ratified: ledger line %d holds its seal but names another law "
                                       "or claim" % e["_line"])
            elif e is not None:     # R9: the line names its kind of terminal, and that kind must ground this claim
                kinds[k], row["ground"] = terminal(e, cited, certs, registry)
                ext = kinds[k] is not None
        row["external_bits"] = ("none beyond the text" if o[0] in ("computation", "agreement") else
                                "only through a ledger line ratifying this claim")
        sl = slices.get(k, {"slice": "UNRESOLVED (no slice was computed)"})
        declared = sl["slice"] == "RESOLVED" and not sl["undeclared"]
        if sl["slice"] == "RESOLVED":
            row["slice"] = "RESOLVED"
            row["reaches"] = ", ".join("§" + clause_label[c] for c in sl["reaches"])
            row["undeclared"] = "none" if not sl["undeclared"] else (
                "UNDECLARED-DEPENDENCY: %s: not grounded (R10)" % ", ".join(
                    "§%s (%s)" % (clause_label[c], kind_words[sl["kinds"][c]]) for c in sl["undeclared"]))
            if sl["declared_leaves"]:
                row["declared_leaves"] = "rests on %s: declared by name, not ratified; grounds nothing by itself" % (
                    ", ".join("§" + clause_label[c] for c in sl["declared_leaves"]))
            idle = [c for c in sl["declared_leaves"] if c not in sl["reaches"]]
            if idle:
                row["named_not_reached"] = "%s: named as a premise, and the condition does not depend on it" % (
                    ", ".join("§" + clause_label[c] for c in idle))
        else:
            row["slice"] = sl["slice"] + ": not grounded (R10)"
        base[k] = held
        # a premise naming a definition (DS-2 (a)) is a declared leaf: it enters the slice's coverage, never support
        prem[k] = {comp.prog.by_label[p].stmt.id for p in s.premises if isinstance(comp.prog.by_label[p].stmt, Claim)}
        rows[k] = (row, held and ext and (declared or not r10))
        # the keys of this row that alone keep the claim from standing, whatever its premises do (orl.py court --demand)
        kept = ["integrity"] * (not agreed) + ["evaluation"] * (hit is not None or not 0 < r["evals"] == r["trues"])
        withheld[label[k]] = {"support": kept, "grounding": kept + ["ground" if k in kinds else "ratification"] * (
            not ext) + ["undeclared" if sl["slice"] == "RESOLVED" else "slice"] * (r10 and not declared)}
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
        if k in gr_lo:              # GROUNDED names its kind (R9); its premises' kinds are said apart
            row["grounded_by"] = kinds[k]
            below = premise_closure(k, prem) - {k}
            if below:
                row["ground_premises"] = ", ".join(sorted({kinds[x] for x in below}))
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
        "grounded_by": {g: sum(1 for r in out if r.get("grounded_by") == g) for g in GROUNDS},
        "undeclared_dependency": sum(1 for r in out if r.get("undeclared", "").startswith("UNDECLARED-DEPENDENCY")),
        "slice_unresolved": sum(1 for r in out if r["slice"].startswith("UNRESOLVED")),
        "sandwich": sandwich,
        "ledger_entries": len(list(ledger)),
    }
    # both graphs (DH-6): the declared one, as the author wrote the premises, and the slice, as the lowering reads it
    declared_graph, slice_graph = [], []
    for site in an.claims:
        k = site.stmt.id
        for p in site.stmt.premises:
            declared_graph.append([label[k], "§" + comp.prog.by_label[p].label])
        sl = slices.get(k, {})
        for c in sl.get("reaches", ()):
            slice_graph.append([label[k], "§" + clause_label[c]])
    graphs = {"declared": declared_graph, "slice": slice_graph}
    return {"rules": COURT_RULES, "rows": out, "summary": summary, "graphs": graphs, "withheld": withheld}


STANDINGS = {"GROUNDED": "grounding", "WELL-FOUNDED": "support"}        # what can be demanded, and the row's key of it


def without(p, label, standing):
    """Whether the claim of this label has this standing in the panel's reading p, and why not: (met, [(label, key,
    words)]). The verdict is the row's own and is not worked out again. A reason is a key of a claim's row with its
    words, or 'rests on' with the premises that lack the standing too; each of those follows, once."""
    rows, column = {r["clause"]: r for r in p["rows"]}, STANDINGS[standing]
    met = rows[label][column] == standing
    why, todo, circles = [], [] if met else [label], []
    for at in todo:                         # it grows by every claim below that lacks the standing
        r = rows[at]
        why += [(at, key, r[key]) for key in p["withheld"][at][column] if key != "integrity" or at == label]
        circle = set(r.get("cycle", "").split(" -> ")) & set(rows)
        if circle and circle not in circles:
            why.append((at, "cycle", r["cycle"]))
            circles.append(circle)
        lack = [q for q in dict.fromkeys(q for c, q in p["graphs"]["declared"] if c == at)
                if q in rows and rows[q][column] != standing]
        if set(lack) - circle:
            why.append((at, "rests on", "%s (not %s)" % (", ".join(q for q in lack if q not in circle), standing)))
        todo += [q for q in lack if q not in todo]
    return met, why


def court_artifact(comp, p, registry=None, ledger=None):
    # the registry and the ledger read are named by their sha256 (None: none was read): every grounding rests on the
    # ledger, and a certificate's on the registry too (DH-5)
    # what withheld a standing is said again in the rows: the artifact holds the reading alone, as before --demand
    data = {k: v for k, v in p.items() if k != "withheld"}
    body = {"data": data, "provenance": {"law_seal": comp.law_seal, "text_seal": comp.text_seal,
                                         "registry_sha256": registry["sha256"] if registry else None,
                                         "ledger_sha256": getattr(ledger, "sha256", None)},
            "claim_class": "orlog_court_standing_under_declared_rules_only",
            "validity_scope": {"certifies": ["standing computed by the declared rules from this run's receipts, the "
                                             "ledger and the certificate registry as read"],
                               "does_not_certify": ["that any claim is true",
                                                    "that the ledger's ratifications were made by a person (nothing "
                                                    "authenticates a person)",
                                                    "that a cited theorem says what the claim uses it for",
                                                    "that a registry's anchors are the owner's (it states them; the "
                                                    "court does not read a repository variable)",
                                                    "that a certificate's recorded run took place (its console sha256 "
                                                    "is matched, not its console)",
                                                    "that a registry record's theorem name, axiom inventory, checker "
                                                    "identity, command and console sha256 are what its run used (the "
                                                    "record states them; the root reaches only the anchored freeze "
                                                    "list and its line naming the record's statement path)",
                                                    "that a record's statement path is its folder's statement file "
                                                    "(the root reaches any file its anchored freeze list lists, plant "
                                                    "proofs and the gate's files included)",
                                                    "a dependence the lowering drops: R10's slice reads the lowered "
                                                    "program, not the reference (DOCTRINE T11)",
                                                    "that a declared constant or rule definition has the value its "
                                                    "author meant (R10 shows only that it is named)"],
                               "unmeasured": ["time or work: operations are counted at unit cost",
                                              "any input but this one"]},
            "forbidden_interpretations": ["GROUNDED means true", "WELL-FOUNDED means correct",
                                          "CHEAPER means the check is independent of the computation",
                                          "a closed sandwich means the author's premises are complete",
                                          "a RESOLVED slice with nothing undeclared means the declared constants "
                                          "are right"]}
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

"""ORLOG SELFTEST: every self-claim gets a row; every guard gets a plant that must bite.

A row prints [PASS] or [FAIL]. A plant row names the planted defect and the witness that caught
it: the exact refusal, clause or divergent event the defect caused, not merely "something failed"
(the owner's kill-witness ruling: a catch needs a defect-specific causal witness). A plant that
changes nothing is reported EQUIVALENT and asserted to stay so (an honest miss, never counted caught).

  python tests/selftest.py [--backends python,c99,rust]
"""
import argparse
import contextlib
import functools
import hashlib
import json
import os
import random
import re
import sys
import tempfile

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "src"))

from orlog import canon as CANON  # noqa: E402
from orlog import court as COURT  # noqa: E402
from orlog import numeric_ref as N  # noqa: E402
from orlog import seal as SEAL  # noqa: E402
from orlog import sema as SEMA  # noqa: E402
from orlog import slice as SLICE  # noqa: E402
from orlog import arbiter as ARB  # noqa: E402
from orlog.arbiter import Arbiter, C_FLAGS, C_LIBS, witness_artifact, parse_receipt, receipt_core  # noqa: E402
from orlog.front import compile_bytes  # noqa: E402
from orlog.interp import Interp  # noqa: E402
from plants import planted  # noqa: E402  (tests/plants.py: a module copied with exact edits, in memory)
import dh6_programs as DH6  # noqa: E402  (tests/dh6_programs.py: R10's programs, shared with tests/slice_oracle.py)

ROWS = []


def row(ok, name, detail=""):
    ROWS.append((bool(ok), name))
    print("[%s] %s%s" % ("PASS" if ok else "FAIL", name, (" -- " + detail) if detail else ""))


def plant(name, caught, witness, equivalent=False):
    if equivalent:
        ROWS.append((not caught, "plant %s (declared equivalent)" % name))
        print("[%s] plant %s: EQUIVALENT, as declared%s" % ("PASS" if not caught else "FAIL", name,
                                                         (" -- " + witness) if witness else ""))
        return
    ROWS.append((caught, "plant %s" % name))
    print("[%s] plant %s: %s -- %s" % ("PASS" if caught else "FAIL", name, "CAUGHT" if caught else "SURVIVED",
                                      witness))


def read(p):
    with open(os.path.join(ROOT, p), "rb") as fh:
        return fh.read()


def prog(*lines):
    return ("\n".join(lines) + "\n").encode("utf-8")


# ------------------------------------------------------------------ the door
def door_rows():
    cases = [
        ("clean", b"\xc2\xa71 Let n be 27.\n", [], None),
        ("CRLF + BOM + curly delimiters repaired, inner apostrophe kept",
         b"\xef\xbb\xbf\xc2\xa71 Say \xe2\x80\x9cit\xe2\x80\x99s\xe2\x80\x9d.\r\n",
         ["R-BOM", "R-CRLF", "R-QUOTE-DELIM", "R-QUOTE-DELIM"], "§1 Say \"it’s\".\n"),
        ("NBSP in code repaired", b"\xc2\xa71 Let\xc2\xa0n be 27.\n", ["R-SPACE"], None),
        ("bidi override refused", b"\xc2\xa71 Say 1. \xe2\x80\xae\n", ["BIDI-CONTROL"], None),
        ("Cyrillic letter in code refused", b"\xc2\xa71 Let \xd0\xb0 be 1.\n", ["NON-ASCII-CODE"], None),
        ("joiner inside a literal noted, kept", b"\xc2\xa71 Say \"a\xe2\x80\x8db\".\n", ["JOINER-IN-LITERAL"], None),
        ("non-NFC literal noted, kept byte for byte", b"\xc2\xa71 Say \"e\xcc\x81\".\n", ["LITERAL-NOT-NFC"], None),
        ("non-NFC free text repaired to NFC", b"Note: cafe\xcc\x81\n\xc2\xa71 Say 1.\n", ["R-NFC"], None),
        ("times and minus signs repaired", b"\xc2\xa71 Let n be 3 \xc3\x97 \xe2\x88\x921.\n", ["R-TIMES", "R-MINUS"],
         None),
        ("em dash refused as ambiguous", b"\xc2\xa71 Let n be 3 \xe2\x80\x94 1.\n", ["DASH-AMBIGUOUS"], None),
        ("cp1252 bytes refused, never guessed", b"\xc2\xa71 Say \x93hi\x94.\n", ["BYTES-NOT-UTF8"], None),
        ("unterminated literal refused", b"\xc2\xa71 Say \"abc.\n", ["UNTERMINATED-TEXT"], None),
    ]
    for name, raw, rules, want_text in cases:
        c = CANON.canonicalize(raw)
        got = [e["rule"] for e in c.events if e["rule"] != "R-TRAILING-SPACE"]
        ok = got == rules and (want_text is None or c.text == want_text)
        row(ok, "door: " + name, "" if ok else "got %s" % got)
    # idempotence where it can fail: on texts the door had to repair (court finding L13: the corpus needed none)
    repaired_inputs = [raw for _, raw, rules, _ in cases if any(r.startswith("R-") for r in rules)]
    words = read("examples/spellings/words.orl")
    repaired_inputs.append(b"\xef\xbb\xbf" + words.replace(b"\n", b"\r\n").replace(b"times", b"\xc3\x97"))
    bad, n_rep = [], 0
    for raw in repaired_inputs:
        c = CANON.canonicalize(raw)
        if c.text is None:
            continue
        n_rep += len(c.repairs)
        c2 = CANON.canonicalize(c.text.encode("utf-8"))
        if c2.text != c.text or c2.repairs:
            bad.append(raw[:30])
    row(not bad and n_rep > 0, "door: on %d texts that needed %d repairs, a second pass changes nothing (idempotent "
        "where it could fail; retraction in general is DECLARED)" % (len(repaired_inputs), n_rep), str(bad))
    # court finding L12: a repair may never move a literal's boundary. Since E9 the literal must open with a curly
    # quote: inside a straight-opened literal a curly quote is text, and the case cannot arise (SPEC §12, §13).
    boundary = "§1 Say “a”\"b\".\n".encode("utf-8")
    c = CANON.canonicalize(boundary)
    c2 = CANON.canonicalize("§1 Say “a”“b”.\n".encode("utf-8"))
    row(all(x.text is None and any(e["rule"] == "QUOTE-BOUNDARY" for e in x.events) for x in (c, c2)),
        "door: a curly-opened literal whose closer, repaired, would join the next quote into one literal is refused "
        "QUOTE-BOUNDARY, for a straight and a curly next quote (court L12)")
    CANON.QUOTE_BOUNDARY_CHECK = False
    try:
        c = CANON.canonicalize(boundary)
        caught = c.text is not None
    finally:
        CANON.QUOTE_BOUNDARY_CHECK = True
    plant("door-moves-literal-boundary", caught, "under the plant the door accepts it and the program prints a\"b, "
          "so the QUOTE-BOUNDARY row fails")
    # the plant: a door that forgets bidi controls
    saved = CANON.BIDI
    CANON.BIDI = set()
    try:
        c = CANON.canonicalize(b"\xc2\xa71 Say 1. \xe2\x80\xae\n")
        caught_by_row = not any(e["rule"] == "BIDI-CONTROL" for e in c.events)
    finally:
        CANON.BIDI = saved
    plant("door-forgets-bidi", caught_by_row,
          "the bidi row's expected BIDI-CONTROL refusal is absent under the plant")


def corpus():
    out = []
    for d in ("examples", os.path.join("examples", "spellings")):
        for fn in sorted(os.listdir(os.path.join(ROOT, d))):
            if fn.endswith(".orl"):
                out.append(os.path.join(d, fn))
    return out


# ------------------------------------------------------------------ seals and line checks
def seal_rows():
    row(SEAL.damm_property_exhaustive(), "line check: x o y = 2x + y over GF(2^8) is totally anti-symmetric "
        "(65,536 pairs at 4 values of c)")
    line = "§4.1 If n is even, set n to n divided by 2; otherwise set n to 3 times n plus 1."
    base = line.encode("utf-8")
    ref = SEAL.fold(base)
    subs = trans = missed = 0
    for i in range(len(base)):
        for v in range(0x20, 0x7F):
            if v != base[i]:
                b = bytearray(base)
                b[i] = v
                subs += 1
                missed += SEAL.fold(bytes(b)) == ref
        if i + 1 < len(base) and base[i] != base[i + 1]:
            b = bytearray(base)
            b[i], b[i + 1] = b[i + 1], b[i]
            trans += 1
            missed += SEAL.fold(bytes(b)) == ref
    row(missed == 0, "line check: every single-byte substitution (%d) and adjacent transposition (%d) of a clause "
        "line changes its syllable" % (subs, trans), "missed %d" % missed)
    stamped = SEAL.stamp(read("examples/collatz.orl").decode("utf-8"))
    c = compile_bytes(stamped.encode("utf-8"))
    n_clauses = len(compile_bytes(read("examples/collatz.orl")).prog.clauses)   # derived, never typed (Urdr L16)
    row(c.ok and c.prog.line_checks == n_clauses,
        "line check: a stamped program compiles and verifies every clause stamp (%d of %d)"
        % (c.prog.line_checks if c.ok else -1, n_clauses))
    tampered = stamped.replace("set n to n divided by 2", "set n to n divided by 3", 1)
    c = compile_bytes(tampered.encode("utf-8"))
    row(not c.ok and c.error.code == "LINE-CHECK", "line check: one changed digit is refused LINE-CHECK")
    saved = SEAL.line_check
    SEAL.line_check = lambda s: "bal"
    import orlog.syntax as SYN
    saved_syn = SYN.line_check
    SYN.line_check = SEAL.line_check
    try:
        restamped = "\n".join(l if not l.endswith("]") else l[:-5] + "[bal]" for l in tampered.split("\n"))
        c = compile_bytes(restamped.encode("utf-8"))
        caught = c.ok
    finally:
        SEAL.line_check = saved
        SYN.line_check = saved_syn
    plant("line-check-constant", caught, "under the plant the tampered line compiles; the LINE-CHECK row would fail")
    words = read("examples/spellings/words.orl")
    cw = compile_bytes(words)
    sealed = words + ("Sealed: %s.\n" % cw.seal_words).encode("ascii")
    row(compile_bytes(sealed).ok, "seal: a program sealed with its own law-seal compiles")
    edited = sealed.replace(b"3 times n plus 1", b"3 times n plus 3")
    c = compile_bytes(edited)
    row(not c.ok and c.error.code == "SEAL-MISMATCH", "seal: changing the law after sealing is refused SEAL-MISMATCH")
    noted = sealed.replace(b"Title: One Law", b"Note: a note changes the text, not the law.\nTitle: One Law")
    noted = sealed.replace(b"\xc2\xa71 Let", b"Note: a note changes the text, not the law.\n\xc2\xa71 Let", 1)
    c = compile_bytes(noted)
    row(c.ok and c.text_seal != compile_bytes(sealed).text_seal,
        "seal: adding a note changes the text-seal and keeps the law-seal (the seal still verifies)")


# ------------------------------------------------------------------ spellings
def spelling_rows():
    seals = {p: compile_bytes(read(p)).law_seal for p in ("examples/spellings/words.orl",
                                                          "examples/spellings/symbols.orl",
                                                          "examples/spellings/phrases.orl")}
    texts = {p: compile_bytes(read(p)).text_seal for p in seals}
    row(len(set(seals.values())) == 1 and len(set(texts.values())) == 3,
        "spellings: three spellings (words, symbols, phrases), three text-seals, one law-seal")
    noisy = read("examples/spellings/words.orl").replace(b"\n", b"\r\n").replace(b"times", b"\xc3\x97")
    noisy = b"\xef\xbb\xbf" + noisy.replace(b"\"even: \"", b"\xe2\x80\x9ceven: \xe2\x80\x9d")
    noisy = noisy.replace(b"Let m be", b"Let\xc2\xa0m be")
    c = compile_bytes(noisy)
    rules = sorted(set(e["rule"] for e in c.canon.events))
    row(c.ok and c.law_seal == seals["examples/spellings/words.orl"] and c.raw_seal != compile_bytes(
        read("examples/spellings/words.orl")).raw_seal,
        "spellings: a byte-mangled copy (BOM, CRLF, curly quotes, NBSP, U+00D7) is repaired to the same law-seal, "
        "each repair noted", ",".join(rules))


# ------------------------------------------------------------------ compile-time refusals
COMPILE_REFUSALS = [
    ("UNDECLARED", prog("§1 Say x.")),
    ("TYPE", prog("§1 Let a be 1.", "§2 Let b be a plus \"x\".")),
    ("NUMBERING", prog("§1 Let a be 1.", "§3 Say a.")),
    ("REDECLARED", prog("§1 Let a be 1.", "§2 Let a be 2.")),
    ("PRIORITY-CYCLE", prog("§1 Notwithstanding §2, define r as 1.",
                            "§2 Notwithstanding §1, define r as 2.", "§3 Say r.")),
    ("PERFORM-BEFORE-DEFINITION", prog("§1 To loop forever, do the following.", "§1.1 Loop forever.")),
    ("DECIMALS-PLACE", prog("§1 Let a be 1.5.", "§2 Decimals are floats.")),
    ("RULE-BEFORE-DEFINITION", prog("§1 Say r.", "§2 Define r as 1.")),
    ("EMPTY-BLOCK", prog("§1 While true, at most 3 times, do the following.")),
    ("LOOP-VARIABLE", prog("§1 For each i from 1 to 3, do the following.", "§1.1 Set i to 5.")),
    ("ORPHAN-OTHERWISE", prog("§1 Let a be 1.", "§2 Otherwise, say a.")),
    ("CERTIFICATE-TARGET", prog("§1 Let a be 1.", "§2 We claim that a equals 1, by the certificate of §3.",
                                "§3 Say a.")),
    # found through the clean-room twin's notes (38, 7, 21): each crashed or was accepted before
    ("LITERAL-RANGE", prog("§1 Decimals are floats.", "§2 Let x be 1" + "0" * 400 + ".0.")),
    ("LINE-FORM", prog("§1  Let x be 1.")),
    ("PROCEDURE-NAME", prog("§1 To do the following, do the following.", "§1.1 Say 1.")),
]


def compile_refusal_rows():
    for code, raw in COMPILE_REFUSALS:
        c = compile_bytes(raw)
        row(not c.ok and c.error.code == code, "compile refusal %s" % code,
            "" if (not c.ok and c.error.code == code) else str(c.error))
    # recursion through a second procedure is also refused: a procedure may perform only earlier ones
    c = compile_bytes(prog("§1 To ping, do the following.", "§1.1 Pong.",
                           "§2 To pong, do the following.", "§2.1 Ping."))
    row(not c.ok, "compile refusal: mutual recursion between procedures (UNKNOWN-PROCEDURE or PERFORM-BEFORE-DEFINITION)",
        "" if not c.ok else "compiled")


# ------------------------------------------------------------------ runtime refusals, identical across backends
RUNTIME_REFUSALS = [
    ("OVERFLOW", prog("§1 Let a be 9223372036854775807.", "§2 Set a to a plus 1.")),
    ("DIVISION-BY-ZERO", prog("§1 Let a be 0.", "§2 Say 7 divided by a.")),
    ("INEXACT-DIVISION", prog("§1 Say 7 divided by 2.")),
    ("FUEL-EXHAUSTED", prog("§1 Let a be 0.", "§2 While true, at most 5 times, do the following.",
                            "§2.1 Increase a by 1.")),
    ("RULE-CONFLICT", prog("§1 Let a be true.", "§2 Define r as 1, provided that a.",
                           "§3 Define r as 2, provided that a.", "§4 Say r.")),
    ("RULE-UNDEFINED", prog("§1 Let a be false.", "§2 Define r as 1, provided that a.", "§3 Say r.")),
    ("INDEX-OUT-OF-RANGE", prog("§1 Let xs be the list 1, 2 and 3.", "§2 Say item 4 of xs.")),
    ("EMPTY-LIST", prog("§1 Let xs be a list of 0 copies of 1.", "§2 Remove the last item of xs.")),
    ("CLAIM-REFUTED", prog("§1 Let a be 2.", "§2 We claim that a equals 3.")),
    ("MUST-FAILED", prog("§1 Let a be 2.", "§2 It must hold that a is odd.")),
    ("INEXACT-CONVERSION", prog("§1 Let x be 2.5.", "§2 Say x as an integer.")),
    ("NOT-FINITE", prog("§1 Decimals are floats.", "§2 Let z be 0.0.", "§3 Say (1.0 / z) as an integer.")),
    ("NEGATIVE-SQRT", prog("§1 Let a be -4.", "§2 Say the square root of a.")),
    ("NO-EXPONENT", prog("§1 Decimals are floats.", "§2 Let z be 0.0.", "§3 Say the binary exponent of z.")),
]


def runtime_refusal_rows(arb):
    for code, raw in RUNTIME_REFUSALS:
        comp, w, ref = arb.arbitrate(raw, "refuse-" + code.lower())
        st = w.get("reference", {}).get("status", "")
        # every backend that ran agreeing, not merely none dissenting: a backend that did not build is neither (the
        # reporting pass's finding 8)
        ok = comp.ok and st.startswith("REFUSED %s " % code) and len(w["agreeing"]) == len(arb.backends)
        row(ok, "runtime refusal %s: the reference and [%s] stop at the same event with the same code"
            % (code, ",".join(w.get("agreeing", []))), "" if ok else json.dumps(w.get("mismatch_notes"))[:400])


# ------------------------------------------------------------------ the binary exponent and scaling (SPEC §16)
def _o_logb(x):
    """The binary exponent read from float.hex(): a derivation that never imports numeric_ref."""
    mant, p = x.hex().lstrip("-")[2:].split("p")
    lead, _, digs = mant.partition(".")
    if lead == "1":
        return int(p)
    return (int(digs, 16) * 16 ** (13 - len(digs))).bit_length() - 1 + int(p) - 52


def _o_scaleb(x, n):
    """x * 2^n as CPython's correctly rounded int / int division of the exact rational, not numeric_ref."""
    import math
    from fractions import Fraction
    if x != x:
        return x
    if x in (float("inf"), float("-inf")) or x == 0.0:
        return x
    v = abs(Fraction(x)) * Fraction(2) ** max(-4000, min(4000, n))
    try:
        r = float(v)
    except OverflowError:
        r = float("inf")
    return math.copysign(r, x)


def _f(b):
    return N.f_from_bits(b)


SCALE_LOGB = [0x0000000000000001, 0x0000000000000003, 0x8000000000000001, 0x0008000000000000, 0x000FFFFFFFFFFFFF,
              0x0010000000000000, 0x3FF0000000000000, 0x3FF8000000000000, 0x3FE8000000000000, 0xBFE8000000000000,
              0x7FEFFFFFFFFFFFFF, 0xFFEFFFFFFFFFFFFF, 0x7FE0000000000000, 0x3FB999999999999A, 0x00001D1A94A20000]
SCALE_PAIRS = [(0x4004000000000000, -1074), (0x3FF8000000000000, -1074), (0x7FEFFFFFFFFFFFFF, 1),
               (0xFFEFFFFFFFFFFFFF, 1), (0x3FF0000000000000, 1024), (0x3FE0000000000000, 1024),
               (0x3FF0000000000000, -1075), (0x3FF0000000000000, -1074), (0xBFF0000000000000, -1080),
               (0x3FF0000000000000, 9223372036854775807), (0x3FF0000000000000, -9223372036854775808),
               (0x7FF0000000000000, -5), (0xFFF0000000000000, 7), (0x7FF8000000000000, 3), (0x8000000000000000, 12),
               (0x0000000000000000, -12), (0x3FE0000000000001, -1074), (0x3FE8000000000000, -1073),
               (0x4008000000000000, -1075), (0x000FFFFFFFFFFFFF, 1), (0x0010000000000001, -1), (0x4000000000000000, 1023)]


def _scale_lit(b):
    x = _f(b)
    if x != x:
        return "(0.0 divided by 0.0)"
    if x in (float("inf"), float("-inf")):
        return "(%s1.0 divided by 0.0)" % ("" if x > 0 else "-")
    if x == 0.0:
        return "-0.0" if b >> 63 else "0.0"
    from decimal import Decimal
    t = format(Decimal(x), "f")
    return t if "." in t else t + ".0"


def _scale_int(n):
    return "(-9223372036854775807 minus 1)" if n == -(1 << 63) else str(n)


def scale_probe():
    lx, sp = SCALE_LOGB, SCALE_PAIRS
    return prog("§1 Decimals are floats.",
                "§2 Let xs be the list %s." % (", ".join(_scale_lit(b) for b in lx[:-1]) + " and " + _scale_lit(lx[-1])),
                "§3 For each i from 1 to %d, do the following." % len(lx),
                "§3.1 Say the binary exponent of item i of xs.",
                "§4 Let ys be the list %s." % (", ".join(_scale_lit(b) for b, _ in sp[:-1]) + " and " + _scale_lit(sp[-1][0])),
                "§5 Let ns be the list %s." % (", ".join(_scale_int(n) for _, n in sp[:-1]) + " and " + _scale_int(sp[-1][1])),
                "§6 For each i from 1 to %d, do the following." % len(sp),
                "§6.1 Say item i of ys scaled by 2 to the power item i of ns.")


def _scale_tok(line):
    from fractions import Fraction
    if line in ("NaN", "Infinity", "-Infinity"):
        return line
    if "." not in line:
        return "i:" + line
    v = Fraction(line)
    f = float(v)
    if Fraction(f) != v:
        return "inexact " + line[:24]
    return "f:%016X" % N.f_bits(-0.0 if f == 0.0 and line.startswith("-") else f)


def _scale_want():
    out = ["i:%d" % _o_logb(_f(b)) for b in SCALE_LOGB]
    for b, n in SCALE_PAIRS:
        r = _o_scaleb(_f(b), n)
        out.append("NaN" if r != r else "Infinity" if r == float("inf") else "-Infinity" if r == float("-inf")
                   else "f:%016X" % N.f_bits(r))
    return out


def scale_rows(arb, workdir, backends):
    comp, w, ref = arb.arbitrate(scale_probe(), "scale-probe")
    got = [_scale_tok(l) for l in bytes(ref.out).decode("utf-8").split("\n")[:-1]] if ref is not None else []
    want = _scale_want()
    ok = comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends) and got == want
    row(ok, "scaling: the binary exponent of %d floats and %d scalings by a power of two (subnormal ties, overflow, "
        "signed zeros, a NaN, the infinities, the i64 extremes) run byte-identically on the reference and [%s], every "
        "line equal to a derivation that never imports numeric_ref (float.hex; int / int division) (SPEC §16)"
        % (len(SCALE_LOGB), len(SCALE_PAIRS), ",".join(w.get("agreeing", []))),
        "" if ok else "first difference: %s" % next(("%d: %s vs %s" % (i, g, x) for i, (g, x) in
                                                     enumerate(zip(got, want)) if g != x), "length"))
    for name, text, code in (
            ("an Int's binary exponent", prog("§1 Let n be 8.", "§2 Say the binary exponent of n."), "TYPE"),
            ("a Float power", prog("§1 Decimals are floats.", "§2 Let x be 1.5.", "§3 Say x scaled by 2 to the power 3.0."), "TYPE"),
            ("a base other than 2", prog("§1 Decimals are floats.", "§2 Let x be 1.5.", "§3 Say x scaled by 3 to the power 2."), "SYNTAX")):
        c = compile_bytes(text)
        row(not c.ok and c.error.code == code, "scaling: %s is refused %s at compile time" % (name, code))
    # one law per phrase, each against a law that differs from it only in that phrase, so an operation moved from
    # one phrase to the other fails a row (a sum over both phrases would not see it)
    for phrase, same, a, b in (
            ("'the binary exponent of'", "'the integer part of'",
             prog("§1 Decimals are floats.", "§2 Let x be 0.75.", "§3 Let e be the binary exponent of x.", "§4 Say e."),
             prog("§1 Decimals are floats.", "§2 Let x be 0.75.", "§3 Let e be the integer part of x.", "§4 Say e.")),
            ("'scaled by 2 to the power'", "'times'",
             prog("§1 Decimals are floats.", "§2 Let x be 0.75.", "§3 Let y be x scaled by 2 to the power 3.",
                  "§4 Say y."),
             prog("§1 Decimals are floats.", "§2 Let x be 0.75.", "§3 Let y be x times 2.0.", "§4 Say y."))):
        ra, rb = [dict(l.split(" ", 1) for l in parse_receipt(Interp(c.prog, c.an, c.law_seal, c.text_seal).run()
                                                              .receipt()) if l.startswith(("ops ", "events ")))
                  for c in (compile_bytes(a), compile_bytes(b))]
        row(ra["ops"] == rb["ops"] and ra["events"] == rb["events"], "scaling: %s counts one operation and emits no "
            "event, as %s does, in a law that differs only in that phrase (ops %s and %s, events %s and %s)"
            % (phrase, same, ra["ops"], rb["ops"], ra["events"], rb["events"]))

    def caught_at_say(w, name):
        n = (w["mismatch_notes"] or [{}])[0]
        return w["dissenting"] == [name] and n.get("event_kind") == "S" and n.get("clause") == "§6.1", n

    if "c99" in backends:
        def c_twice(src):   # the scaling without musl's 2^53 guard: x * 2^-1022 rounds, then the rest rounds again
            src = src.replace("= orl_f_scaleb(", "= orlp_scaleb(")
            return src.replace("static double orl_cf(", "static double orlp_scaleb(double x, int64_t n) { if (n < -1022 "
                               "&& n > -2000) return (x * 0x1p-1022) * orl__bf((uint64_t)(0x3FF + n + 1022) << 52); "
                               "return orl_f_scaleb(x, n); }\nstatic double orl_cf(", 1)
        arb2 = Arbiter(workdir, backends=("c99",), mutate=mutate_with("c99", c_twice))
        comp, w, ref = arb2.arbitrate(scale_probe(), "plant-c-scaleb")
        ok, n = caught_at_say(w, "c99")
        plant("c99-scaling-rounds-twice", ok, "first divergent event %s, a Say at %s: reference %s, backend %s" % (
            n.get("first_divergent_event"), n.get("clause"), n.get("reference_payload"), n.get("backend_payload")))
    if "python" in backends:
        def py_sat(src):    # overflow saturates at the largest finite value
            src = src.replace("Rt.f_scaleb(", "_plant_scaleb(")
            return src.replace("LAW_SEAL = ", "def _plant_scaleb(x, n):\n    r = Rt.f_scaleb(x, n)\n    return "
                               "1.7976931348623157e308 if r == float('inf') and x != r else r\n\nLAW_SEAL = ", 1)
        arb2 = Arbiter(workdir, backends=("python",), mutate=mutate_with("python", py_sat))
        comp, w, ref = arb2.arbitrate(scale_probe(), "plant-py-scaleb")
        ok, n = caught_at_say(w, "python")
        plant("python-scaling-saturates", ok, "first divergent event %s, a Say at %s: reference %s, backend %s" % (
            n.get("first_divergent_event"), n.get("clause"), n.get("reference_payload"), n.get("backend_payload")))
    if "rust" in backends:
        def rs_powi(src):   # the scaling as a product with powi: 2^1024 overflows before the product
            src = src.replace("Rt::f_scaleb(", "plant_scaleb(")
            return src.replace("struct St {", "fn plant_scaleb(x: f64, n: i64) -> f64 { if n > -1000 && n < 2000 "
                               "{ x * 2f64.powi(n as i32) } else { Rt::f_scaleb(x, n) } }\nstruct St {", 1)
        arb2 = Arbiter(workdir, backends=("rust",), mutate=mutate_with("rust", rs_powi))
        comp, w, ref = arb2.arbitrate(scale_probe(), "plant-rs-scaleb")
        ok, n = caught_at_say(w, "rust")
        plant("rust-scaling-overflows-early", ok, "first divergent event %s, a Say at %s: reference %s, backend %s"
              % (n.get("first_divergent_event"), n.get("clause"), n.get("reference_payload"), n.get("backend_payload")))


# ------------------------------------------------------------------ the corpus across backends
def corpus_rows(arb):
    for p in corpus():
        name = os.path.splitext(os.path.basename(p))[0]
        comp, w, ref = arb.arbitrate(read(p), name)
        ok = comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends)
        row(ok, "corpus %s: reference and [%s] byte-identical (outputs and receipts)" % (name, ",".join(w["agreeing"])),
            "" if ok else json.dumps(w.get("mismatch_notes"))[:600])
    return True


# ------------------------------------------------------------------ backend plants (each with its causal witness)
def mutate_with(backend_name, fn):
    def m(b, src):
        return fn(src) if b == backend_name else src
    return m


C_PLANT_REM = ("static int64_t orlp_rem(int64_t a, int64_t b, uint32_t c) {"
               " if (b == 0) orl_refuse(\"DIVISION-BY-ZERO\", c); if (b == -1) return 0; return a % b; }\n")


LIBM_PROBE_C = (b"#include <fenv.h>\n#include <math.h>\nint main(void) {\n    volatile double x = 2.0;\n"
                b"    return fegetround() == FE_TONEAREST && sqrt(x) > 1.0 ? 0 : 1;\n}\n")


def libm_whole():
    """Whether this host's C library holds fegetround and sqrt itself: a probe that calls both, linked by clang with
    the arbiter's flags and no library named, builds."""
    import shutil
    import subprocess
    d = tempfile.mkdtemp(prefix="orlog-libm-")
    try:
        with open(os.path.join(d, "m.c"), "wb") as fh:
            fh.write(LIBM_PROBE_C)
        return subprocess.run(["clang"] + C_FLAGS + ["m.c", "-o", "m.exe"], cwd=d, capture_output=True).returncode == 0
    finally:
        shutil.rmtree(d, ignore_errors=True)


def backend_plants(workdir, backends):
    fixture = prog("§1 Let a be -7.", "§2 Let b be 3.", "§3 Say the remainder of a by b.",
                   "§4 Say the quotient of a by -2.")
    if "c99" in backends:
        def c_rem(src):
            # call sites only ("= orl_i_rem("): renaming the runtime's own definition broke the build in the first
            # draft of this plant, and a build failure is not the defect's witness
            src = src.replace("= orl_i_rem(", "= orlp_rem(")
            return src.replace("static double orl_cf(", C_PLANT_REM + "static double orl_cf(", 1)
        arb = Arbiter(workdir, backends=("c99",), mutate=mutate_with("c99", c_rem))
        comp, w, ref = arb.arbitrate(fixture, "plant-c-rem")
        n = (w["mismatch_notes"] or [{}])[0]
        caught = w["dissenting"] == ["c99"] and n.get("clause") == "§3" and n.get("event_kind") == "S"
        plant("c99-remainder-truncates", caught, "first divergent event %s, a Say at %s: reference %s, backend %s" % (
            n.get("first_divergent_event"), n.get("clause"), n.get("reference_payload"), n.get("backend_payload")))

        eq = Arbiter(workdir, backends=("c99",), mutate=mutate_with(
            "c99", lambda s: s.replace("= orl_i_max(", "= ORLP_MAX(").replace(
                "static double orl_cf(", "#define ORLP_MAX(a, b) ((a) > (b) ? (a) : (b))\nstatic double orl_cf(", 1)))
        comp, w, ref = eq.arbitrate(read("examples/collatz.orl"), "plant-c-max-equivalent")
        plant("c99-max-rewritten-as-macro", bool(w["dissenting"]), "same rule (a > b ? a : b), so no witness exists",
              equivalent=True)

        fma_rows(workdir)

        def explicit_fma(src):
            # fuse every "tA = orl_f_mul(P, Q); ... tB = orl_f_sub(tA, R);" into one fma(P, Q, -R)
            import re
            muls = dict((m.group(1), (m.group(2), m.group(3)))
                        for m in re.finditer(r"(t\d+) = orl_f_mul\((t\d+), (t\d+)\);", src))

            def sub(m):
                if m.group(2) in muls:
                    p, q = muls[m.group(2)]
                    return "%s = orl_f_canon(fma(%s, %s, -%s));" % (m.group(1), p, q, m.group(3))
                return m.group(0)
            return re.sub(r"(t\d+) = orl_f_sub\((t\d+), (t\d+)\);", sub, src)
        arb = Arbiter(workdir, backends=("c99",), mutate=mutate_with("c99", explicit_fma))
        comp, w, ref = arb.arbitrate(read("examples/chaos.orl"), "plant-c-explicit-fma")
        n = (w["mismatch_notes"] or [{}])[0]
        caught = w["dissenting"] == ["c99"] and n.get("event_kind") == "A" and n.get("clause") == "§3.1"
        plant("c99-explicit-fma (x*x-2 fused by fma())", caught,
              "first divergent event %s, an assignment at %s: the fused and the twice-rounded x part there" % (
                  n.get("first_divergent_event"), n.get("clause")))

        # The square root of a run-time Float: the generated C calls sqrt (clang keeps the call under -fmath-errno,
        # its default for a glibc target) as well as the runtime's fegetround, and glibc keeps both in libm, which a
        # POSIX link names after the source (C_LIBS). The plant takes the name out of the arbiter's link. Whether it
        # can be caught is a fact of this host's C library, measured here by a probe linked with no library: where
        # the probe links (Windows; argued for macOS and musl), the plant is an equivalent mutant, declared as such.
        sqrt_law = prog("§1 Decimals are floats.", "§2 Let x be 0.1234567.",
                        "§3 For each n from 1 to 3000, do the following.", "§3.1 Set x to x times x minus 2.0.",
                        "§4 Let y be x plus 2.0.", "§5 Say the square root of y.")
        comp, w, ref = Arbiter(workdir, backends=("c99",)).arbitrate(sqrt_law, "c-runtime-sqrt")
        row(comp.ok and w["agreeing"] == ["c99"] and not w["build_failed"] and not w["dissenting"],
            "c99: the square root of a run-time Float builds and agrees with the reference (the link names %s)"
            % (" ".join(C_LIBS) or "no library"),
            "%s agreeing %s build_failed %s" % (w["dissent_kind"], w["agreeing"], w["build_failed"]))
        whole = libm_whole()
        no_libm = planted(ARBITER_PY, [('C_LIBS = [] if os.name == "nt" else ["-lm"]', 'C_LIBS = []')]).Arbiter
        comp, w, ref = no_libm(workdir, backends=("c99",)).arbitrate(sqrt_law, "plant-c-no-libm")
        detail = " ".join(n.get("detail", "") for n in w["mismatch_notes"] or [] if n.get("kind") == "BUILD-FAILED")
        plant("c99-link-without-libm", w["build_failed"] == ["c99"] and "fegetround" in detail,
              "linked without libm, the run reads %s with build_failed %s%s; a probe calling fegetround and sqrt "
              "linked with no library named %s" % (w["dissent_kind"], w["build_failed"],
                                                  ", the link naming fegetround" if "fegetround" in detail else "",
                                                  "here" if whole else "fails here"),
              equivalent=whole)

    if "python" in backends:
        def py_quot(src):
            src = src.replace("rt.i_quot(", "_plant_floor_quot(rt, ")
            return src.replace("LAW_SEAL = ", "def _plant_floor_quot(rt, a, b, c):\n    return a // b\n\nLAW_SEAL = ",
                               1)
        arb = Arbiter(workdir, backends=("python",), mutate=mutate_with("python", py_quot))
        comp, w, ref = arb.arbitrate(fixture, "plant-py-quot")
        n = (w["mismatch_notes"] or [{}])[0]
        caught = w["dissenting"] == ["python"] and n.get("clause") == "§4"
        plant("python-quotient-floors", caught, "first divergent event %s, a Say at %s: reference %s, backend %s" % (
            n.get("first_divergent_event"), n.get("clause"), n.get("reference_payload"), n.get("backend_payload")))

    if "rust" in backends:
        def rs_xmul(src):
            src = src.replace("rt.x_mul(", "plant_xmul_trunc(rt, ")
            return src.replace("struct St {", "fn plant_xmul_trunc(rt: &mut Rt, a: i64, b: i64, c: u32) -> i64 {"
                               " ((a as i128 * b as i128) >> 32) as i64 }\nstruct St {", 1)
        arb = Arbiter(workdir, backends=("rust",), mutate=mutate_with("rust", rs_xmul))
        comp, w, ref = arb.arbitrate(read("examples/leapfrog.orl"), "plant-rs-xmul")
        n = (w["mismatch_notes"] or [{}])[0]
        caught = w["dissenting"] == ["rust"] and n.get("first_divergent_event") is not None
        plant("rust-fixed-multiply-floors", caught, "first divergent event %s (%s at %s)" % (
            n.get("first_divergent_event"), n.get("event_kind"), n.get("clause")))


def fma_rows(workdir):
    """Two measurements on this host: contraction is real for naive C, and absent from Orlog's generated C."""
    import subprocess
    probe = os.path.join(workdir, "fma_probe.c")
    with open(probe, "wb") as fh:
        fh.write(b"#include <stdio.h>\nint main(void){ volatile double x = 0.1234567; double y;"
                 b" for (int i = 0; i < 3000; i++) { double t = x * x; y = t - 2.0; x = y; }"
                 b" printf(\"%.17g\\n\", x); return 0; }\n")
    outs = {}
    for mode, flags in (("fast", ["-ffp-contract=fast", "-march=native"]), ("off", ["-ffp-contract=off"])):
        exe = os.path.join(workdir, "fma_probe_%s.exe" % mode)
        subprocess.run(["clang", "-O2"] + flags + [probe, "-o", exe], capture_output=True)
        r = subprocess.run([exe], capture_output=True, text=True)
        outs[mode] = r.stdout.strip()
    row(outs["fast"] != outs["off"], "fma measured: a naive C loop x*x-2 under -ffp-contract=fast -march=native "
        "ends at %s after 3000 steps, against %s unfused (a fused rounding repeated at every step, which chaos "
        "magnifies)"
        % (outs["fast"], outs["off"]))
    # The source is generated here, not looked up in the build cache: the cache also holds the c99-explicit-fma
    # plant's copy of chaos (same law, an fma() call added), and a reused cache once listed it first, so the row
    # counted the plant's FMA instead of Orlog's (found moving the project into its repository).
    from orlog.arbiter import generate
    from orlog.lower import Lowered
    # DH-4: the runtime's contraction canary is meant to fuse under these flags, so the program's own count is taken
    # with the canary's statement planted out, and the canary's own FMA shows the flags fused where they could.
    canary = "volatile double fused = fx * fy - one;"
    src = generate("c99", Lowered(compile_bytes(read("examples/chaos.orl"))))
    counts = []
    for tag, text_c in (("", src), ("_no_canary", src.replace(canary, "volatile double fused = one;", 1))):
        chaos = os.path.join(workdir, "chaos_generated%s.c" % tag)
        with open(chaos, "wb") as fh:
            fh.write(text_c.encode("utf-8"))
        asm = os.path.join(workdir, "chaos_fast%s.s" % tag)
        subprocess.run(["clang", "-std=c99", "-O2", "-ffp-contract=fast", "-march=native", "-S", chaos, "-o", asm],
                       capture_output=True)
        with open(asm, "rb") as fh:
            text = fh.read().decode("ascii", "replace").lower()
        counts.append(sum(text.count(k) for k in ("vfmadd", "vfmsub", "vfnmadd", "vfnmsub")))
    row(canary in src and counts == [1, 0], "fma measured: Orlog's generated C for chaos.orl has %d FMA "
        "instructions under the same flags with the runtime's contraction canary planted out, and %d with it (the "
        "canary, DH-4, fuses there by design); each rounded intermediate of the program is observed by the NaN "
        "canonicalization, so it cannot be fused" % (counts[1], counts[0]))


@contextlib.contextmanager
def reference_truncates_quotient():
    saved = N.i_quot

    def trunc(a, b):
        if b == 0:
            raise N.Refusal("DIVISION-BY-ZERO")
        q = abs(a) // abs(b)
        return N.chk(q if (a < 0) == (b < 0) else -q)
    N.i_quot = trunc
    try:
        yield
    finally:
        N.i_quot = saved


def reference_dissent_plant(workdir, backends):
    fixture = prog("§1 Say the quotient of -7 by 2.")
    arb = Arbiter(workdir, backends=backends, reference_patch=reference_truncates_quotient)
    comp, w, ref = arb.arbitrate(fixture, "plant-ref-quot")
    ok = w["dissent_kind"] == "REFERENCE-DISSENT" if len(backends) >= 2 else bool(w["dissenting"])
    if len(backends) >= 2:
        witness = "dissent kind %s: [%s] agree with each other against the reference" % (
            w["dissent_kind"], ",".join(w["dissenting"]))
    else:       # one backend cannot agree with another: REFERENCE-DISSENT needs two (prosecutor F56)
        witness = "dissent kind %s: [%s] dissents from the reference; with one backend the kind cannot be " \
                  "REFERENCE-DISSENT, which needs two backends agreeing against it" % (
                      w["dissent_kind"], ",".join(w["dissenting"]))
    plant("reference-quotient-truncates", ok, witness + "; the reference is still kept, by declaration")


# ------------------------------------------------------------------ the court
FIXTURE = "FIXTURE written by the self-test; not a person's act"


def ledger_for(comp, *claim_ids, theorems=()):
    seals = COURT.claim_seals(comp)
    lines = [{"kind": "claim", "claim_seal": seals[k], "note": FIXTURE, "_line": i + 1} for i, k in enumerate(claim_ids)]
    lines += [{"kind": "theorem", "name": t, "note": FIXTURE, "_line": len(lines) + j + 1} for j, t in enumerate(theorems)]
    return lines


def court_rows(arb, workdir):
    raw = read("examples/plankton.orl")
    comp, w, ref = arb.arbitrate(raw, "court-plankton")
    rec = parse_receipt(ref.receipt())
    p = COURT.panel(comp, w, rec, [])
    sup = {r["clause"]: r["support"] for r in p["rows"]}
    gr = {r["clause"]: r["grounding"] for r in p["rows"]}
    want = {"§3": "CIRCULAR", "§4": "CIRCULAR", "§5": "CIRCULAR", "§6": "WELL-FOUNDED"}
    ok = all(sup[k].startswith(v) for k, v in want.items()) and p["summary"]["sandwich"] == "OPEN"
    row(ok, "court: Plankton's three mutually supporting claims are CIRCULAR (gfp, not lfp); the fourth is "
        "WELL-FOUNDED; the sandwich is OPEN", json.dumps(sup))
    cyc = {r["clause"]: r.get("cycle") for r in p["rows"]}
    row(cyc["§3"] == "§3 -> §4 -> §5 -> §3", "court: a CIRCULAR claim names its cycle (%s)"
        % cyc["§3"])
    row(gr["§6"] == "UNGROUNDED", "court: a cited, unratified theorem leaves its claim UNGROUNDED")
    thm6 = comp.an.claims[3].stmt.oracle[1]
    p_name = COURT.panel(comp, w, rec, ledger_for(comp, theorems=[thm6]))
    row({r["clause"]: r["grounding"] for r in p_name["rows"]}["§6"] == "UNGROUNDED",
        "court: a theorem ratified by name alone grounds nothing (court L4: a name is not bound to the claim)")
    # §6 reads two constants nothing names (DOCTRINE T12; R10 withholds it, the DH-6 row): here they are named by
    # given (DS-2 (a)), so the row reads what it read before DH-6, grounding by ratification
    named = read("examples/plankton.orl").replace('is 49".'.encode("utf-8"), 'is 49", given §1 and §2.'.encode("utf-8"))
    comp_n, w_n, ref_n = arb.arbitrate(named, "court-plankton-named")
    p2 = COURT.panel(comp_n, w_n, parse_receipt(ref_n.receipt()), ledger_for(comp_n, 3, 0, 1, 2))
    gr2 = {r["clause"]: r["grounding"] for r in p2["rows"]}
    row(gr2["§6"] == "GROUNDED" and all(gr2[k] == "UNGROUNDED" for k in ("§3", "§4", "§5")),
        "court: with this claim's own seal ratified (fixture) and its constants named (DS-2 (a)), §6 is GROUNDED; "
        "ratifying the circle's computation claims grounds none of them (R2)")
    saved = COURT.support_sets
    COURT.support_sets = lambda claims, base, prem: (saved(claims, base, prem)[1],) * 2
    try:
        pp = COURT.panel(comp, w, rec, [])
        caught = any(r["support"] == "WELL-FOUNDED" for r in pp["rows"] if r["clause"] in ("§3", "§4", "§5"))
    finally:
        COURT.support_sets = saved
    plant("court-accepts-gfp", caught, "under the plant §3-§5 read WELL-FOUNDED, so the CIRCULAR row fails")
    # court finding L5: a well-founded computation claim must never ground, even with its own seal in the ledger
    plain = prog("§1 Let a be 2.", "§2 We claim that a equals 2.", "§3 We claim that a is even, "
                 "by agreement of §1 and §2.")
    comp, w, ref = arb.arbitrate(plain, "court-computation")
    rec = parse_receipt(ref.receipt())
    led = ledger_for(comp, 0, 1)
    p = COURT.panel(comp, w, rec, led)
    honest = [(r["support"], r["grounding"]) for r in p["rows"]]
    row(honest == [("WELL-FOUNDED", "UNGROUNDED")] * 2,
        "court: computation and agreement claims are WELL-FOUNDED and stay UNGROUNDED with their seals ratified (R2, R3)",
        str(honest))
    saved_adm = COURT.grounding_admissible
    COURT.grounding_admissible = lambda channel: True
    try:
        pp = COURT.panel(comp, w, rec, led)
        caught = any(r["grounding"] == "GROUNDED" for r in pp["rows"])
    finally:
        COURT.grounding_admissible = saved_adm
    plant("court-grounds-computation", caught, "under the plant a computation claim reads GROUNDED, so the R2 row fails")
    # certificates: CHEAPER is a counted reading, and grounding needs this claim's seal, not a theorem's name (L8)
    comp, w, ref = arb.arbitrate(read("examples/gcd_certificate.orl"), "court-gcd")
    rec = parse_receipt(ref.receipt())
    p = COURT.panel(comp, w, rec, [])
    r = p["rows"][0]
    row(r["cost_reading"].startswith("CHEAPER") and r["grounding"] == "UNGROUNDED",
        "court: the Bezout certificate reads CHEAPER (%s) and is UNGROUNDED unratified" % r["cost"])
    thm = comp.an.claims[0].stmt.oracle[2]
    p = COURT.panel(comp, w, rec, ledger_for(comp, theorems=[thm]))
    row(p["rows"][0]["grounding"] == "UNGROUNDED", "court: its theorem ratified by name alone does not ground it (L8)")
    p = COURT.panel(comp, w, rec, ledger_for(comp, 0))
    row(p["rows"][0]["grounding"] == "GROUNDED", "court: with this claim's own seal ratified (fixture), GROUNDED")
    weak = read("examples/gcd_certificate.orl").split("§12 ".encode("utf-8"))[0] + (
        "§12 We claim that g is positive, by the certificate of §9 under the theorem \"%s\".\n" % thm).encode("utf-8")
    comp2, w2, ref2 = arb.arbitrate(weak, "court-gcd-weak")
    p = COURT.panel(comp2, w2, parse_receipt(ref2.receipt()), ledger_for(comp2, theorems=[thm]))
    row(p["rows"][0]["grounding"] == "UNGROUNDED",
        "court: the prosecution's D2 (a one-op check under Bezout's name, theorem ratified) stays UNGROUNDED")
    row(ledger_for(comp2, 0)[0]["claim_seal"] != ledger_for(comp, 0)[0]["claim_seal"],
        "court: the weak claim's seal differs from the full certificate's, so the full one's ratification cannot "
        "be lifted onto it")
    costly = prog("§1 Let a be 5.", "§2 We claim that a times a times a plus a equals 130 and a is odd, "
                  "by the certificate of §1.")
    comp, w, ref = arb.arbitrate(costly, "court-costly")
    p = COURT.panel(comp, w, parse_receipt(ref.receipt()), [])
    row(p["rows"][0]["cost_reading"].startswith("NOT CHEAPER"),
        "court: a check costing more than half its clause reads NOT CHEAPER, never 'recomputation' (L7)",
        p["rows"][0]["cost"])
    notrun = prog("§1 Let a be 1.", "§2 If a equals 2, do the following.", "§2.1 Let b be a times 1000.",
                  "§3 We claim that a equals 1, by the certificate of §2.1.")
    comp, w, ref = arb.arbitrate(notrun, "court-notrun")
    p = COURT.panel(comp, w, parse_receipt(ref.receipt()), [])
    row(p["rows"][0]["cost_reading"] == "CLAUSE NOT RUN", "court: a certificate of a clause that never ran reads "
        "CLAUSE NOT RUN (L7)")
    # court finding L17: inline claims, and UNREACHED as its own standing
    inline = prog("§1 Let a be 1.", "§2 If a equals 1, we claim that a is positive; otherwise we claim that "
                  "a is negative.", "§3 If a equals 2, do the following.", "§3.1 We claim that a is odd.",
                  "§4 We claim that a equals 1, given §3.1.")
    comp, w, ref = arb.arbitrate(inline, "court-inline")
    p = COURT.panel(comp, w, parse_receipt(ref.receipt()), [])
    sup = [(r["clause"], r["support"]) for r in p["rows"]]
    row(sup == [("§2#0", "WELL-FOUNDED"), ("§2#1", "UNREACHED"), ("§3.1", "UNREACHED"),
                ("§4", "UNSUPPORTED")] and p["summary"]["unreached"] == 2,
        "court: two inline claims in one clause each get a row; an unreached claim reads UNREACHED, and a claim "
        "resting on it is UNSUPPORTED (L17, R7)", str(sup))
    # court finding L10: a closure over nothing, or over a contested run, is VACUOUS
    empty = prog("§1 Say 1.")
    comp, w, ref = arb.arbitrate(empty, "court-empty")
    p = COURT.panel(comp, w, parse_receipt(ref.receipt()), [])
    row(p["summary"]["sandwich"].startswith("VACUOUS"), "court: with no claim at all the sandwich reads VACUOUS, "
        "never CLOSED (L10)")
    contested = Arbiter(workdir, backends=arb.backends, reference_patch=reference_truncates_quotient)
    comp, w, ref = contested.arbitrate(prog("§1 Let q be the quotient of -7 by 2.",
                                            "§2 We claim that q equals -4."), "court-contested")
    p = COURT.panel(comp, w, parse_receipt(ref.receipt()), [])
    row(w["dissent_kind"] != "NONE" and p["summary"]["sandwich"].startswith("VACUOUS"),
        "court: when the backends disagree the sandwich reads VACUOUS, never CLOSED (L10)", w["dissent_kind"])
    # chaotic iteration and Dung's grounded semantics on fixtures
    rng = random.Random(11)
    ids = set(range(40))
    base = {i: rng.random() < 0.8 for i in ids}
    prem = {i: set(rng.sample(sorted(ids), rng.randint(0, 3))) for i in ids}
    row(COURT.chaotic_agrees(ids, base, prem), "court: 200 random fair single-element schedules reach Kleene's "
        "least fixed point on a 40-claim instance (Cousot 1977, one instance)")
    args = {"a", "b", "c", "d", "e"}
    attacks = {("a", "b"), ("b", "c"), ("d", "e"), ("e", "d")}
    inn, out, und = COURT.grounded_extension(args, attacks)
    row(inn == {"a", "c"} and out == {"b"} and und == {"d", "e"},
        "court: Dung grounded extension: a defends c; a mutual attack between d and e is UNDECIDED")


REDTEAM_RUNS = ["E1_eq_promotion_crash", "E2a_rule_in_procedure", "E2b_rule_uses_rule",
                "E10_python_depth_if_chain_110", "E16a_upper_to", "E13b_note_after_seal",
                "E16b_to_two_spaces", "E16e_to_no_space", "E16f_to_inner_spaces"]
REDTEAM_REFUSALS = [("E3_hidden_children", "UNEXPECTED-CHILDREN"), ("E3b_hidden_children_crash", "UNEXPECTED-CHILDREN"),
                    ("E17a_kelvin_identifier", "NON-ASCII-CODE"), ("E17b_greek_question_mark", "NON-ASCII-CODE"),
                    ("E13_two_seals", "SEAL-PLACE"), ("E15_two_oracles", "SYNTAX"),
                    ("E16c_nested_to", "PROCEDURE-PLACE"), ("E16d_to_named_to", "PROCEDURE-NAME"),
                    ("E14_define_both_provisos", "SYNTAX"),
                    ("E24_python_depth_and_inside_loops", "EXPRESSION-DEPTH"),
                    ("E24b_and_inside_loops_ok", "EXPRESSION-DEPTH"),
                    ("E25_parser_recursion_parens", "EXPRESSION-DEPTH"),
                    ("E25b_parser_recursion_and", "EXPRESSION-DEPTH")]


def redteam_rows(arb):
    """The engineering red team's reproducers (tests/fixtures/redteam/, copied from court/redteam-eng/)."""
    for name in REDTEAM_RUNS:
        comp, w, ref = arb.arbitrate(read("tests/fixtures/redteam/%s.orl" % name), "rt-" + name)
        ok = comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends)
        row(ok, "red team %s: compiles and runs byte-identically on the reference and [%s]" % (
            name, ",".join(w.get("agreeing", []))), "" if ok else str(w.get("refusal") or w.get("mismatch_notes"))[:300])
    for name, code in REDTEAM_REFUSALS:
        c = compile_bytes(read("tests/fixtures/redteam/%s.orl" % name))
        row(not c.ok and c.error.code == code, "red team %s: refused %s" % (name, code),
            "" if (not c.ok and c.error.code == code) else str(c.error))
    deep = ["§" + ".".join(["1"] * k) + " For each i%d from 1 to 1, do the following." % k for k in range(1, 17)]
    deep.append("§" + ".".join(["1"] * 17) + " Say i1 plus i16.")
    comp, w, ref = arb.arbitrate(prog(*deep), "rt-limit-16-loops")
    row(comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends),
        "bounds: 16 nested loops (the LOOP-NESTING limit) run byte-identically on the reference and [%s]"
        % ",".join(w.get("agreeing", [])), "" if comp.ok else str(comp.error))
    over = ["§" + ".".join(["1"] * k) + " For each i%d from 1 to 1, do the following." % k for k in range(1, 18)]
    over.append("§" + ".".join(["1"] * 18) + " Say 1.")
    c = compile_bytes(prog(*over))
    row(not c.ok and c.error.code == "LOOP-NESTING", "bounds: 17 nested loops are refused LOOP-NESTING",
        "" if not c.ok else "compiled")
    at_limit = ["§" + ".".join(["1"] * k) + " If true, do the following." for k in range(1, 24)]
    at_limit.append("§" + ".".join(["1"] * 24) + " Say 1.")
    comp, w, ref = arb.arbitrate(prog(*at_limit), "rt-limit-24-deep")
    ok = comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends) and bytes(ref.out) == b"1\n"
    row(ok, "bounds: clauses 24 deep (the NESTING-DEPTH limit) run byte-identically on the reference and [%s]"
        % ",".join(w.get("agreeing", [])), "" if comp.ok else str(comp.error))
    tall = ["§" + ".".join(["1"] * k) + " If true, do the following." for k in range(1, 25)]
    tall.append("§" + ".".join(["1"] * 25) + " Say 1.")
    c = compile_bytes(prog(*tall))
    row(not c.ok and c.error.code == "NESTING-DEPTH", "bounds: clauses 25 deep are refused NESTING-DEPTH",
        "" if not c.ok else "compiled")
    ok, agreeing = chain_runs(arb)
    row(ok, "bounds: a 600-arm If chain runs byte-identically on the reference and [%s] (constant-depth lowering)"
        % ",".join(agreeing))


CHAIN_600 = ["§1 Let x be 599.", "§2 If x equals 0, say 0."] + [
    "§%d Otherwise, if x equals %d, say %d." % (k + 2, k, k) for k in range(1, 600)]


def chain_runs(a):
    """The chain row's reading: every backend that ran agreeing (E10's class shows as a compiler refusing the chain,
    which 'none dissenting' had read as a pass: the reporting pass's finding 8)."""
    comp, w, ref = a.arbitrate(prog(*CHAIN_600), "rt-chain-600")
    return (comp.ok and len(w["agreeing"]) == len(a.backends) and ref is not None and bytes(ref.out) == b"599\n",
            w.get("agreeing", []))


def redteam_v2_rows(arb, workdir, backends):
    """The red team's findings that held at its report (E7 to E26), each repair held by a row, with a plant where the
    row could pass by accident."""
    # E7: agreement is byte equality of the receipts with their second line, 'backend <name>', removed
    comp, w, ref = arb.arbitrate(read("examples/collatz.orl"), "rt2-e7")
    good = ref.receipt()
    core = receipt_core(good)
    renamed = good.replace(b"\nbackend reference\n", b"\nbackend python\n", 1)
    crlf, nolf = good.replace(b"\n", b"\r\n"), good[:-1]
    extra = good.replace(b"\nend\n", b"\nbackend ops 0 trust me\nend\n")
    checks = [core is not None, receipt_core(renamed) == core, receipt_core(crlf) is None,
              receipt_core(nolf) is None, receipt_core(extra) != core]
    row(all(checks), "arbiter: receipts agree byte for byte without their second line, and only that line: a renamed "
        "backend agrees; a CR LF receipt, one without its final LF and one with an extra line do not (red team E7)",
        str(checks))
    # The plant that stood here ran a stand-in comparison and never reached the verdict (the reporting pass's finding
    # 4); E7's plant is now the pre-E7 comparison put back into the arbiter's verdict, in reporting_rows.
    # E8: a failed build is reported, never counted as a dissent
    if {"python", "c99", "rust"} <= set(backends):
        masking = Arbiter(workdir, backends=("python", "c99", "rust"), reference_patch=reference_truncates_quotient,
                          mutate=mutate_with("rust", lambda src: src + "\nthis is not rust\n"))
        comp, w, ref = masking.arbitrate(prog("§1 Say the quotient of -7 by 2."), "rt2-e8")
        ok = w["dissent_kind"] == "REFERENCE-DISSENT" and w["build_failed"] == ["rust"]
        row(ok, "arbiter: with the reference planted wrong and the Rust source planted not to compile, the kind stays "
            "REFERENCE-DISSENT and build_failed names rust (red team E8)", "%s %s" % (w["dissent_kind"],
                                                                                   w["build_failed"]))
    # E9: curly quotes inside a straight-quoted literal are its text
    comp, w, ref = arb.arbitrate(read("tests/fixtures/redteam/E9_door_curly_in_literal.orl"), "rt2-e9")
    want = "Use “followed by” to join\n".encode("utf-8")
    ok = comp.ok and not comp.canon.events and bytes(ref.out) == want and len(w["agreeing"]) == len(arb.backends)
    row(ok, "door: curly quotes inside a straight-quoted literal are its text: no event, and the reference and [%s] "
        "print them byte for byte (red team E9)" % ",".join(w.get("agreeing", [])),
        "" if ok else repr(bytes(ref.out) if ref is not None else comp.error))
    # E11: a work folder with non-ASCII letters in its name
    odd = os.path.join(ROOT, "build", "selftest-ØRLǪG")
    os.makedirs(odd, exist_ok=True)
    comp, w, ref = Arbiter(odd, backends=backends).arbitrate(read("examples/collatz.orl"), "rt2-e11")
    ok = comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(backends)
    row(ok, "arbiter: a work folder named %s changes nothing: the reference and [%s] agree (red team E11)" % (
        os.path.basename(odd), ",".join(w.get("agreeing", []))), "" if ok else str(w.get("mismatch_notes"))[:300])
    # E19: invisible characters inside a literal, and no false event on the refused line
    c = compile_bytes(read("tests/fixtures/redteam/E19_invisible_in_literal.orl"))
    rules = [e["rule"] for e in c.canon.events]
    ok = not c.ok and c.error.code == "INVISIBLE-CHAR" and "QUOTE-BOUNDARY" not in rules
    row(ok, "door: a Hangul filler, a tag character and a line separator inside a literal are refused, and the refused "
        "line logs no QUOTE-BOUNDARY it did not meet (red team E19; SPEC §13)", str(rules))
    # E20: label spelling never reaches the law
    three = [compile_bytes(read("tests/fixtures/redteam/%s.orl" % n)) for n in
             ("E20a_labels_plain", "E20b_labels_leading_zero", "E20c_label_ref_as_integer")]
    ok = all(x.ok for x in three) and len({x.law_seal for x in three}) == 1
    row(ok, "law: §2, §02, and §02 named by a reference §2 give one law-seal (red team E20; amendment 6)",
        "" if ok else str([x.law_seal[:12] if x.ok else x.error.code for x in three]))
    # E26: no false note on a line with no literal
    c = compile_bytes(read("tests/fixtures/redteam/E26_false_door_note.orl"))
    ev = [(e["cls"], e["rule"]) for e in c.canon.events]
    row(c.ok and ev == [("REPAIR", "R-SPACE")], "door: a typographic space in code is repaired once, with no "
        "LITERAL-NOT-NFC note on a line that has no literal (red team E26)", str(ev))
    # E24: the bounds compose under the Python host's 100 indentation levels, and are exact (SPEC §13)
    e = "true"
    for _ in range(23):
        e = "true and (" + e + ")"
    loops = ["§" + ".".join(["1"] * k) + " For each i%d from 1 to 1, do the following." % k for k in range(1, 17)]
    at = "§" + ".".join(["1"] * 17) + " Say %s."
    comp, w, ref = arb.arbitrate(prog(*(loops + [at % e])), "rt2-bounds-compose")
    ok = comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends) and bytes(ref.out) == b"true\n"
    row(ok, "bounds: 16 nested loops around 23 nested parenthesized 'and's, both bounds at their limits, run "
        "byte-identically on the reference and [%s] (red team E24)" % ",".join(w.get("agreeing", [])),
        "" if ok else str(comp.error if not comp.ok else w.get("mismatch_notes"))[:300])
    c = compile_bytes(prog(*(loops + [at % ("true and (%s)" % e)])))
    row(not c.ok and c.error.code == "EXPRESSION-DEPTH", "bounds: one more parenthesis is refused EXPRESSION-DEPTH, "
        "as SPEC §13 counts it (atoms, minuses and nots on the path, the atom included; over 24 refused)",
        "" if not c.ok else "compiled")
    # the court's CONSTANT reading (red team E5, Semiotic core TRIAGE's tautology airlock)
    comp, w, ref = arb.arbitrate(prog("§1 Let x be 1.", "§2 We claim that 1 equals 1.", "§3 We claim that x equals 1."),
                                 "rt2-constant")
    p = COURT.panel(comp, w, parse_receipt(ref.receipt()), [])
    cond = [r.get("condition", "") for r in p["rows"]]
    row(len(cond) == 2 and cond[0].startswith("CONSTANT") and not cond[1], "court: a claim that reads no variable "
        "is marked CONSTANT and one that reads the run is not (red team E5)", str(cond))


# ------------------------------------------------------------------ what agreement measures (tests of a claim)
def load_twin():
    import importlib.util
    spec = importlib.util.spec_from_file_location("orlog_twin", os.path.join(ROOT, "twin", "twin.py"))
    twin = importlib.util.module_from_spec(spec)
    saved, sys.dont_write_bytecode = sys.dont_write_bytecode, True
    try:
        spec.loader.exec_module(twin)
    finally:
        sys.dont_write_bytecode = saved
    return twin


def flip_plus(node, seen):
    """The front-end plant: every 'plus' the parser built becomes a minus."""
    from orlog.syntax import Node, Bin
    if isinstance(node, Node):
        if id(node) in seen:
            return
        seen.add(id(node))
        if isinstance(node, Bin) and node.op == "+":
            node.op = "-"
        for k in node.fields:
            flip_plus(getattr(node, k, None), seen)
    elif isinstance(node, (list, tuple)):
        for x in node:
            flip_plus(x, seen)


def run_python(*args):
    import subprocess
    env = dict(os.environ, PYTHONHASHSEED="0", PYTHONUTF8="1")
    return subprocess.run([sys.executable, "-B"] + list(args), capture_output=True, text=True, encoding="utf-8",
                          env=env)


def independence_rows(workdir, backends):
    """Tests of a claim, not of the code (README, 'What agreement measures'). Each plant is a defect in a layer that
    some of the executions share, and each row records which executions can see it. A row that expects a defect to
    slip past them guards against anyone later reading four-way agreement as more than it is."""
    from orlog import front, lower
    # the lowering: the three backends share it; the reference does not lower
    saved_emit = lower.Lowered.emit

    def emit(self, *ins):
        saved_emit(self, *ins)
        if ins and ins[0] == "call" and isinstance(ins[2], str) and ins[2].endswith("_mul"):
            saved_emit(self, "tick")                  # one operation too many at every multiplication
    lower.Lowered.emit = emit
    try:
        comp, w, ref = Arbiter(workdir, backends=backends).arbitrate(read("examples/collatz.orl"), "ind-lowering")
    finally:
        lower.Lowered.emit = saved_emit
    m = re.search(rb"\nops (\d+)\n", ref.receipt()) if ref is not None else None
    ref_ops = int(m.group(1)) if m else -1
    ops = sorted({int(w["backends"][b]["ops"]) for b in w["dissenting"]})
    # the witness: traces and outputs equal, and every backend counts exactly one operation more per multiplication
    # executed: collatz's orbit of 27 has 111 steps, 41 of them 3n+1
    witness = ops == [ref_ops + 41] and all(x.get("first_divergent_event") is None for x in w["mismatch_notes"])
    if len(backends) >= 2:
        ok = witness and w["dissent_kind"] == "REFERENCE-DISSENT" and sorted(w["dissenting"]) == sorted(backends)
        moved = "moves [%s] together, %s: they agree with each other against the reference" % (
            ",".join(w["dissenting"]), w["dissent_kind"])
    else:
        ok = witness and w["dissenting"] == list(backends)
        moved = "makes [%s] dissent from the reference, %s (one backend has no other to agree with)" % (
            ",".join(w["dissenting"]), w["dissent_kind"])
    row(ok, "independence: a defect planted in the shared lowering (one operation counted too many at every "
        "multiplication) %s, the one execution that does not lower" % moved,
        "traces and outputs equal; the receipt's ops reads %d in the reference and %s in the backends: 41 more, one "
        "per 3n+1 step of the orbit of 27" % (ref_ops, ",".join(map(str, ops))))
    # the front end: all four executions share it; the clean-room twin has its own
    saved_parse = front.parse_program

    def parse(text):
        p = saved_parse(text)
        seen = set()
        for c in p.clauses:
            flip_plus(c.stmt, seen)
        return p
    front.parse_program = parse
    try:
        comp, w, ref = Arbiter(workdir, backends=backends).arbitrate(read("examples/fall.orl"), "ind-frontend")
    finally:
        front.parse_program = saved_parse
    planted_out = bytes(ref.out) if ref is not None else None
    good = compile_bytes(read("examples/fall.orl"))
    twin = load_twin()
    rt, status = twin.execute(twin.compile_text(read("examples/fall.orl").decode("utf-8"), good.law_seal),
                              good.law_seal)
    clean = Interp(good.prog, good.an, good.law_seal, good.text_seal).run()
    four_agree = comp.ok and w["dissent_kind"] == "NONE" and len(w["agreeing"]) == len(backends)
    twin_sees = bytes(rt.out) != planted_out and bytes(rt.out) == bytes(clean.out)
    row(four_agree and twin_sees, "independence (MONITORED NEGATIVE: it passes when the defect slips past): a defect "
        "planted in the shared front end (every 'plus' read as 'minus') passes all %d executions, which agree "
        "[reference,%s]; only the clean-room twin, whose front end is its own, differs from them, and it equals the "
        "unplanted reference. Their agreement does not test the front end. The day the front end gains real "
        "diversity this row must flip to expect detection; it is not a failure to delete"
        % (len(backends) + 1, ",".join(w["agreeing"])),
        "" if four_agree else "the four executions no longer agree under a front-end defect: if the front end has "
        "gained diversity, flip this row to expect detection (README, 'What agreement measures')")
    # the arithmetic: numeric_ref generated every vector; a derivation that never imports it holds them
    r = run_python(os.path.join(ROOT, "tests", "vectors_independent.py"))
    lines = r.stdout.splitlines()
    planted = [l for l in lines if l.startswith("plant ")]
    caught = [l for l in planted if ": CAUGHT;" in l]
    m1 = re.search(r"^1\. derivation vs the vectors: (\d+) of (\d+) lines derived, (\d+) differ", r.stdout, re.M)
    m2 = re.search(r"^2\. hand table: (\d+) cases", r.stdout, re.M)
    ok = (r.returncode == 0 and bool(lines) and lines[-1].startswith("VECTORS AGREE") and m1 and m2
          and m1.group(3) == "0" and len(planted) == len(caught) == 5)
    row(ok, "independence: the runtime vectors, every one generated by numeric_ref, agree with a second derivation "
        "that never imports it (%s of %s lines derived, 0 differ), with %s hand-worked cases and with two published "
        "SHA-256 digests; its %d plants caught, three of them mistakes that numeric_ref and its vectors would share "
        "(tests/vectors_independent.py)" % (m1.group(1) if m1 else "?", m1.group(2) if m1 else "?",
                                            m2.group(1) if m2 else "?", len(caught)),
        "" if ok else (r.stdout[-600:] + r.stderr[-600:]))


def isolation_rows(backends):
    """The arbiter's purity: arbitrations sharing a work folder cannot see each other's files."""
    import concurrent.futures
    import shutil
    import tempfile
    wd = os.path.join(ROOT, "build", "selftest-isolation")
    shutil.rmtree(wd, ignore_errors=True)
    os.makedirs(wd)
    a_src, b_src = prog("§1 Let x be 6.", "§2 Say x times 7."), prog("§1 Let y be 5.", "§2 Say y plus 1.")
    real = tempfile.mkdtemp

    def run_two(fake, arbiter_cls=Arbiter):
        """The folders each arbitration made, and the folder every one of its runs ran in."""
        used, cwds = [], []

        class Recording(arbiter_cls):
            def run(self, cmd, tag, **kw):
                cwds.append(kw.get("cwd"))
                return arbiter_cls.run(self, cmd, tag, **kw)

        def mk(*args, **kw):
            d = fake(*args, **kw) if kw.get("prefix") == "arb-" else real(*args, **kw)
            if kw.get("prefix") == "arb-":
                used.append(d)
            return d
        tempfile.mkdtemp = mk
        try:
            for src in (a_src, b_src):
                Recording(wd, backends=backends).arbitrate(src, "iso")
        finally:
            tempfile.mkdtemp = real
        return used, cwds

    def isolated(used, cwds):
        """Two folders, distinct, none left, and every run in one of them: a folder made and removed while the runs
        happened in the shared one had passed (the reporting pass's finding 18)."""
        parents = [os.path.dirname(c) for c in cwds if c]
        return (len(used) == 2 and used[0] != used[1] and not any(os.path.exists(d) for d in used) and bool(cwds)
                and len(parents) == len(cwds) and all(p in used for p in parents) and set(parents) == set(used))
    used, cwds = run_two(real)
    ok = isolated(used, cwds)
    # the folders' names are random, so the detail gives counts: a row's text must be the same on every run
    row(ok, "arbiter: each arbitration runs in a folder of its own inside the work folder, every one of its runs "
        "there (each backend in its own folder inside it, DH-3), and the folder is removed afterwards (two "
        "arbitrations, two folders, none left)",
        "" if ok else "%d folder(s) for %d arbitrations, %d distinct, %d left, %d run(s) outside them" % (
            len(used), 2, len(set(used)), sum(1 for d in used if os.path.exists(d)),
            sum(1 for c in cwds if c not in used)))
    shared_runs = planted("src/orlog/arbiter.py", [('        home = os.path.join(rundir, backend)\n',
                                                    '        home = self.workdir\n')])
    used, cwds = run_two(real, shared_runs.Arbiter)
    plant("run-folder-made-but-shared", not isolated(used, cwds),
          "under the plant each arbitration made and removed its own folder while its runs ran in the shared work "
          "folder, so the row's runs are outside the arbitrations' folders")

    def one(k):
        try:
            comp, w, ref = Arbiter(wd, backends=backends).arbitrate(a_src if k % 2 else b_src, "race")
            return "BUILD-FAILED" if w["build_failed"] else w["dissent_kind"]
        except Exception as e:
            return "TRACEBACK " + type(e).__name__
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
        outs = list(ex.map(one, range(16)))
    counts = {}
    for o in outs:
        counts[o] = counts.get(o, 0) + 1
    left = [x for x in os.listdir(wd) if x.startswith("arb-")]
    row(counts == {"NONE": 16} and not left, "arbiter: 16 arbitrations of two different programs at once in one work "
        "folder all agree, and no run folder is left (the use-case review's race, which once gave false dissents)",
        "%s; %d left" % (counts, len(left)))
    shared = os.path.join(wd, "arb-shared")

    def constant(*args, **kw):
        os.makedirs(shared, exist_ok=True)
        return shared
    used, _ = run_two(constant)
    plant("arbiter-shares-a-run-folder", len(used) == 2 and used[0] == used[1],
          "under the plant both arbitrations ran in %s, so the row's two folders are one" % os.path.basename(shared))

    # DH-3: each backend in each run has its own home, cache and temp folders, none left after the run
    def layout(arbiter_cls):
        seen = []

        class Rec(arbiter_cls):
            def dirs(self, rundir, tmproot, backend):
                got = arbiter_cls.dirs(self, rundir, tmproot, backend)
                seen.append((rundir, backend) + tuple(got))
                return got
        for src in (a_src, b_src):
            Rec(wd, backends=backends).arbitrate(src, "dirs")
        return seen

    def separate(seen):
        homes, caches, tmps = ([s[k] for s in seen] for k in (2, 3, 4))
        return (len(seen) == 2 * len(backends) and all(len(set(x)) == len(seen) for x in (homes, caches, tmps))
                and all(os.path.dirname(s[2]) == s[0] for s in seen)
                and not any(os.path.exists(p) for s in seen for p in s[2:]))
    seen = layout(Arbiter)
    row(separate(seen), "arbiter (DH-3): each backend in each run has a folder, a build cache and a temp folder of its "
        "own (two runs of %d backend(s): %d of each, all distinct), and none is left after its run" % (
            len(backends), len(seen)))
    sharing = planted("src/orlog/arbiter.py", [(
        '        cache = os.path.join(home, "cache")\n        tmp = os.path.join(tmproot, backend)\n',
        '        cache = os.path.join(self.workdir, "cache-shared", backend)\n'
        '        tmp = os.path.join(self.workdir, "tmp-shared", backend)\n')])
    plant("runs-share-a-directory", not separate(layout(sharing.Arbiter)), "with two runs forced to share one cache and "
          "one temp folder per backend, the row's folders are not distinct and are left behind")
    for left in ("cache-shared", "tmp-shared"):
        shutil.rmtree(os.path.join(wd, left), ignore_errors=True)


def honesty_rows(workdir, backends):
    """What a run that did not finish may say: a backend that did not build, a run the host stopped, a torn ledger."""
    if "c99" in backends:
        arb = Arbiter(workdir, backends=backends, mutate=mutate_with("c99", lambda s: s + "\nthis is not C\n"))
        comp, w, ref = arb.arbitrate(read("examples/collatz.orl"), "hon-build-failed")
        p = COURT.panel(comp, w, parse_receipt(ref.receipt()), [])
        integ = sorted({r["integrity"] for r in p["rows"]})
        others = sorted(b for b in backends if b != "c99")
        ok = (w["build_failed"] == ["c99"] and "c99" not in w["agreeing"] + w["dissenting"]
              and sorted(w["agreeing"]) == others and w["dissent_kind"] == "BUILD-FAILED"
              and integ == ["INCOMPLETE (did not build: c99)"] and p["summary"]["sandwich"].startswith("VACUOUS"))
        row(ok, "arbiter: a backend that did not build is counted neither agreeing nor dissenting: BUILD-FAILED, every "
            "claim's integrity INCOMPLETE (did not build: c99), the sandwich VACUOUS",
            "%s %s %s %s" % (w["dissent_kind"], w["build_failed"], integ, p["summary"]["sandwich"][:40]))
        # DH-4: a C program that finds rounding set upward at its entry refuses before it writes anything
        main_c = "int main(int argc, char **argv) {\n"
        upward = mutate_with("c99", lambda s: s.replace(main_c, main_c + "    fesetround(FE_UPWARD);\n", 1))
        quiet4 = mutate_with("c99", lambda s: s.replace(main_c, main_c + "    exit(4);\n", 1))

        def fpenv_seen(arbiter_cls):
            comp, w, ref = arbiter_cls(workdir, backends=backends, mutate=upward).arbitrate(
                read("examples/collatz.orl"), "hon-fpenv")
            p = COURT.panel(comp, w, parse_receipt(ref.receipt()), [])
            integ = sorted({r["integrity"] for r in p["rows"]})
            bits = [n.get("bits") for n in w["mismatch_notes"] if n.get("kind") == "FPENV-BROKEN"]
            c = w["backends"].get("c99", {})
            ok = (w.get("fpenv_broken") == ["c99"] and "c99" not in w["agreeing"] + w["dissenting"]
                  and sorted(w["agreeing"]) == others and w["dissent_kind"] == "FPENV-BROKEN"
                  and bits == [["ROUNDING"]] and c.get("exit") == 4 and c.get("status") is None
                  and c.get("output_sha256") is None
                  and integ == ["INCOMPLETE (refused the floating-point state at entry: c99)"]
                  and p["summary"]["sandwich"].startswith("VACUOUS"))
            return ok, "%s %s %s exit %s %s" % (w["dissent_kind"], w.get("fpenv_broken"), bits, c.get("exit"), integ)

        def status_alone_seen(arbiter_cls):
            comp, w, ref = arbiter_cls(workdir, backends=backends, mutate=quiet4).arbitrate(
                read("examples/collatz.orl"), "hon-fpenv-quiet")
            ok = w["dissenting"] == ["c99"] and not w.get("fpenv_broken") and w["dissent_kind"] == "BACKEND-DISSENT"
            return ok, "%s dissenting %s fpenv %s" % (w["dissent_kind"], w["dissenting"], w.get("fpenv_broken"))
        ok, got = fpenv_seen(Arbiter)
        row(ok, "arbiter (DH-4): a C program that finds rounding set upward at its entry refuses FPENV-BROKEN "
            "ROUNDING, exits 4 and writes no output or receipt; the arbiter reports it for c99 alone, neither "
            "agreeing nor dissenting, every claim's integrity INCOMPLETE, the sandwich VACUOUS", got)
        ok, got = status_alone_seen(Arbiter)
        row(ok, "arbiter (DH-4): a program that exits 4 without the FPENV-BROKEN line is a dissent, never FPENV-BROKEN",
            got)
        unread = planted("src/orlog/arbiter.py", [(
            "            fpenv = {b: bits for b, bits in fpenv.items() if bits}\n", "            fpenv = {}\n")])
        ok, got = fpenv_seen(unread.Arbiter)
        plant("fpenv-read-as-dissent", not ok, "with the FPENV-BROKEN reading removed from the arbiter, the refusing "
              "program is a dissent and the row's reading is absent: " + got)
        loose = planted("src/orlog/arbiter.py", [(
            '    m = FPENV_LINE.fullmatch(r.get("stderr") or "")\n    return m.group(1).split() if m else []\n',
            '    return ["TRAPS"]\n')])
        ok, got = status_alone_seen(loose.Arbiter)
        plant("fpenv-read-from-status-alone", not ok, "with FPENV-BROKEN read from the exit status alone, a program "
              "that exits 4 and prints nothing is reported FPENV-BROKEN instead of dissenting: " + got)
    runaway = prog("§1 Let n be 0.", "§2 For each i from 1 to 1000000000, do the following.",
                   "§2.1 Increase n by 1.", "§3 Say n.")
    stops = []
    for _ in range(2):
        comp, w, ref = Arbiter(workdir, backends=backends, ops_budget=10 ** 5).arbitrate(runaway, "hon-runaway")
        stops.append((ref is None, w["dissent_kind"], w.get("stopped"), (w["mismatch_notes"] or [{}])[0].get("detail")))
    comp, w, ref = Arbiter(workdir, backends=backends, ops_budget=10 ** 5).arbitrate(read("examples/collatz.orl"),
                                                                                   "hon-within")
    within = ref is not None and w["dissent_kind"] == "NONE"
    ok = (stops[0] == stops[1] and stops[0][0] and stops[0][1] == "STOPPED-BY-HOST" and stops[0][2] == ["reference"]
          and within)
    row(ok, "host budget: a loop of 10^9 iterations under a budget of 10^5 counted operations is stopped by the host "
        "at the same operation twice (%s): STOPPED-BY-HOST, no receipt, not a refusal; a program within the budget "
        "runs and agrees" % stops[0][3], "" if ok else str(stops))
    torn = os.path.join(workdir, "torn.jsonl")
    with open(torn, "wb") as fh:
        fh.write(b'{"by": "x", "kind": "theorem", "name": "t", "note": "n"}\n{"kind": "claim", "claim_se')
    try:
        COURT.read_ledger(torn)
        refused = None
    except COURT.LedgerBroken as e:
        refused = str(e)
    r = run_python(os.path.join(ROOT, "orl.py"), "court", os.path.join(ROOT, "examples", "collatz.orl"), "--ledger",
                   torn, "--backends", backends[0], "--workdir", workdir)
    ok = (refused is not None and refused.startswith("LEDGER-BROKEN at line 2") and r.returncode == 1
          and r.stdout.startswith("LEDGER-BROKEN at line 2") and not r.stderr.strip())
    row(ok, "ledger: a ledger torn in mid-line is refused whole, LEDGER-BROKEN at line 2, by the reader and by "
        "'orl.py court' (exit 1, no traceback); none of it is read", "" if ok else "%s | exit %s | %s" % (
            refused, r.returncode, (r.stdout + r.stderr)[-300:]))

    def skip_torn(path):            # the other wrong reading: keep what parses, drop the rest without a word
        kept = []
        for line in open(path, "rb").read().split(b"\n"):
            try:
                kept.append(json.loads(line))
            except ValueError:
                pass
        return kept
    kept = skip_torn(torn)
    plant("ledger-skips-torn-lines", len(kept) == 1, "a reader that skips what does not parse returns %d entry and "
          "drops line 2 without a word, so the row's refusal is absent" % len(kept))


# DH-4: the floating-point state at entry. A harness sets x86-64 MXCSR from ORLP_SET and ORLP_CLEAR (hex) before it
# calls the generated program's own main; contraction is a build condition (C: -mfma -ffp-contract=fast).
FPENV_MXCSR = {"ROUNDING": (0x4000, 0), "FTZ": (0x8000, 0), "DAZ": (0x0040, 0), "TRAPS": (0, 0x1000)}
FPENV_C_MAIN = ("\n#undef main\n#include <xmmintrin.h>\n"
                "int main(int argc, char **argv) {\n"
                "    const char *s = getenv(\"ORLP_SET\"), *c = getenv(\"ORLP_CLEAR\");\n"
                "    unsigned set = s ? (unsigned)strtoul(s, NULL, 16) : 0u, clear = c ? (unsigned)strtoul(c, NULL, 16)"
                " : 0u;\n"
                "    if (set | clear) _mm_setcsr((_mm_getcsr() | set) & ~clear);\n"
                "    return orlp_program_main(argc, argv);\n"
                "}\n")
FPENV_RS_MAIN = ("\nfn main() {\n"
                 "    let get = |k: &str| std::env::var(k).ok().and_then(|v| u32::from_str_radix(&v, 16).ok())"
                 ".unwrap_or(0);\n"
                 "    let (set, clear) = (get(\"ORLP_SET\"), get(\"ORLP_CLEAR\"));\n"
                 "    if set | clear != 0 {\n"
                 "        let mut c: u32 = 0;\n"
                 "        unsafe { std::arch::asm!(\"stmxcsr [{}]\", in(reg) &mut c as *mut u32); }\n"
                 "        c = (c | set) & !clear;\n"
                 "        unsafe { std::arch::asm!(\"ldmxcsr [{}]\", in(reg) &c as *const u32); }\n"
                 "    }\n"
                 "    orlp_program_main();\n"
                 "}\n")
FPENV_RS_CANARY = "r(d(0x3FF0_0000_0200_0000) * d(0x3FEF_FFFF_FC00_0000) - one)"


def fpenv_cases(build, cases, home, tag):
    """Each case: (name, build key, conditions, expected bits or None for the admitted state). Returns the misses."""
    import subprocess
    misses = []
    for name, key, conds, want in cases:
        exe = build(key)
        if exe is None:
            misses.append("%s: %s did not build" % (name, key))
            continue
        files = [os.path.join(home, "%s-%s%s" % (tag, key, ext)) for ext in (".out", ".receipt", ".trace")]
        for f in files:
            if os.path.exists(f):
                os.remove(f)
        env = dict(os.environ)
        env["ORLP_SET"] = "%x" % sum(FPENV_MXCSR[c][0] for c in conds if c in FPENV_MXCSR)
        env["ORLP_CLEAR"] = "%x" % sum(FPENV_MXCSR[c][1] for c in conds if c in FPENV_MXCSR)
        r = subprocess.run([exe] + files, capture_output=True, env=env, timeout=120)
        err = r.stderr.decode("ascii", "replace").replace("\r\n", "\n")
        written = [f for f in files if os.path.exists(f)]
        if want is None:
            ok = r.returncode == 0 and len(written) == 3 and not err
        else:
            ok = r.returncode == 4 and err == "orlog: FPENV-BROKEN %s\n" % " ".join(want) and not written
        if not ok:
            misses.append("%s: exit %s, %r, %d file(s)" % (name, r.returncode, err[:80], len(written)))
    return misses


def fpenv_rows(workdir, backends):
    """DH-4: each runtime refuses, at its entry, each condition set alone and each pair, naming exactly those bits."""
    import platform
    import shutil
    import subprocess
    from orlog.arbiter import generate
    from orlog.lower import Lowered
    if platform.machine().lower() not in ("amd64", "x86_64"):
        print("[SKIP] fpenv rows: their harness sets x86-64 MXCSR; this host is %s" % platform.machine())
        return
    home = os.path.join(workdir, "fpenv")
    shutil.rmtree(home, ignore_errors=True)
    os.makedirs(home)
    low = Lowered(compile_bytes(read("examples/collatz.orl")))
    names = ["ROUNDING", "FTZ", "DAZ", "TRAPS"]
    pairs = [["FTZ", "DAZ"], ["ROUNDING", "TRAPS"]]

    def builder(lang, src, flags, tag):
        made = {}

        def build(key):
            if key not in made:
                path = os.path.join(home, "%s-%s%s" % (tag, key, ".c" if lang == "c" else ".rs"))
                with open(path, "wb") as fh:
                    fh.write(src(key).encode("utf-8"))
                exe = path[:-2 if lang == "c" else -3] + ".exe"
                cmd = (["clang"] + C_FLAGS + flags[key] if lang == "c" else ["rustc", "--edition", "2021", "-O"]
                       + flags[key]) + [path, "-o", exe] + (C_LIBS if lang == "c" else [])
                r = subprocess.run(cmd, capture_output=True, cwd=home)
                made[key] = exe if r.returncode == 0 and os.path.exists(exe) else None
            return made[key]
        return build

    def c_build(gen, tag):
        flags = {"reg": [], "fma": ["-mfma", "-ffp-contract=fast"], "on": ["-mfma", "-ffp-contract=on"],
                 "po": ["-DORL_FPENV_PROBES_ONLY"], "pofma": ["-DORL_FPENV_PROBES_ONLY", "-mfma", "-ffp-contract=fast"]}
        return builder("c", lambda key: "#define main orlp_program_main\n" + gen + FPENV_C_MAIN, flags, tag)

    def rs_build(gen, tag):
        flags = {"reg": [], "po": ["--cfg", "orl_fpenv_probes_only"], "native": ["-C", "target-cpu=native"],
                 "fused": ["-C", "target-feature=+fma"],
                 "fma": ["-C", "llvm-args=-fp-contract=fast", "-C", "target-feature=+fma"]}
        fused = gen.replace(FPENV_RS_CANARY, "r(d(0x3FF0_0000_0200_0000).mul_add(d(0x3FEF_FFFF_FC00_0000), -one))")
        return builder("rs", lambda key: (fused if key == "fused" else gen).replace(
            "fn main() {", "fn orlp_program_main() {", 1) + FPENV_RS_MAIN, flags, tag)

    alone = [(n, "reg", [n], [n]) for n in names] + [("+".join(p), "reg", p, p) for p in pairs]
    if "c99" in backends:
        gen = generate("c99", low)
        cases = ([("admitted", "reg", [], None)] + alone + [
            ("CONTRACT", "fma", [], ["CONTRACT"]), ("CONTRACT+TRAPS", "fma", ["TRAPS"], ["CONTRACT", "TRAPS"]),
            ("all five", "fma", names, ["ROUNDING", "FTZ", "DAZ", "CONTRACT", "TRAPS"]),
            ("-ffp-contract=on under the header's pragma", "on", [], None)]
            + [("probes alone: " + n, "po", [n], [n]) for n in names[:3]]
            + [("probes alone: CONTRACT", "pofma", [], ["CONTRACT"])])
        misses = fpenv_cases(c_build(gen, "c"), cases, home, "c")
        row(not misses, "runtime (DH-4): a C program refuses FPENV-BROKEN at its entry, exit 4, no output, receipt or "
            "trace written, for each condition set alone (MXCSR rounding upward, FZ, DAZ, the inexact exception "
            "unmasked; -mfma -ffp-contract=fast), naming exactly that bit; FTZ+DAZ, ROUNDING+TRAPS, CONTRACT+TRAPS and "
            "all five name each; the admitted state, and -ffp-contract=on under the header's pragma, run; the probes "
            "alone name ROUNDING, FTZ, DAZ and CONTRACT (%d cases)" % len(cases), "; ".join(misses))
        reg_only = [c for c in cases if c[1] == "reg"]
        unchecked = gen.replace("    orl__fpenv_enter();\n", "", 1)
        missed = fpenv_cases(c_build(unchecked, "c-unchecked"), reg_only, home, "c-unchecked")
        plant("fpenv-check-not-called-c", unchecked != gen and len(missed) == len(reg_only) - 1,
              "with orl_init's call to the check removed, %d of the %d register cases are not refused"
              % (len(missed), len(reg_only) - 1))
        unmasked = gen.replace("    _mm_setcsr(csr | 0x1F80u);", "    _mm_setcsr(csr);", 1)
        trap = [c for c in cases if c[0] == "TRAPS"]
        missed = fpenv_cases(c_build(unmasked, "c-unmasked"), trap, home, "c-unmasked")
        plant("fpenv-probes-unmasked", unmasked != gen and bool(missed), "with the probes run under the exceptions "
              "as found (no masking, the order the check was taken from), the TRAPS case is not a refusal: "
              + "; ".join(missed))
    if "rust" in backends:
        gen = generate("rust", low)
        cases = ([("admitted", "reg", [], None)] + alone + [
            ("all four", "reg", names, names), ("admitted, built for the native CPU", "native", [], None),
            ("CONTRACT", "fma", [], ["CONTRACT"]), ("CONTRACT+TRAPS", "fma", ["TRAPS"], ["CONTRACT", "TRAPS"]),
            ("the canary fused by hand (mul_add)", "fused", [], ["CONTRACT"])]
            + [("probes alone: " + n, "po", [n], [n]) for n in names[:3]])
        misses = fpenv_cases(rs_build(gen, "rs"), cases, home, "rs")
        row(not misses, "runtime (DH-4): a Rust program refuses FPENV-BROKEN at its entry, exit 4, nothing written, "
            "for each register condition set alone, naming exactly that bit; FTZ+DAZ, ROUNDING+TRAPS and all four name "
            "each; the admitted state runs, built for the native CPU too (rustc does not contract by default); "
            "-C llvm-args=-fp-contract=fast with FMA names CONTRACT, and with TRAPS both; the canary fused by hand "
            "names CONTRACT; the probes alone name ROUNDING, FTZ and DAZ (%d cases)" % len(cases),
            "; ".join(misses))
        reg_only = [c for c in cases if c[1] == "reg"]
        unchecked = gen.replace("        orl_fpenv_enter();\n", "", 1)
        missed = fpenv_cases(rs_build(unchecked, "rs-unchecked"), reg_only, home, "rs-unchecked")
        plant("fpenv-check-not-called-rust", unchecked != gen and len(missed) == len(reg_only) - 1,
              "with Rt::init's call to the check removed, %d of the %d register cases are not refused"
              % (len(missed), len(reg_only) - 1))


def e18_e22_rows(workdir):
    """Two repairs from the red team's report that had no row (prosecutor F6)."""
    raw = read("tests/fixtures/redteam/E18_door_not_idempotent.raw")
    c = CANON.canonicalize(raw)
    ok = c.text is None and any(e["rule"] == "QUOTE-BOUNDARY" for e in c.events)
    row(ok, "door: the red team's E18 bytes (an NBSP, 'Note:', a quote, an NBSP, a quote) are refused QUOTE-BOUNDARY; "
        "the door once repaired them into a text that a second pass repaired again (red team E18)",
        "" if ok else str([e["rule"] for e in c.events]))
    CANON.QUOTE_BOUNDARY_CHECK = False
    try:
        p1 = CANON.canonicalize(raw)
        p2 = CANON.canonicalize(p1.text.encode("utf-8")) if p1.text is not None else None
    finally:
        CANON.QUOTE_BOUNDARY_CHECK = True
    caught = p2 is not None and (p2.text != p1.text or bool(p2.repairs))
    plant("door-not-idempotent-on-E18", caught, "without the QUOTE-BOUNDARY check the door accepts E18 as %r, and a "
          "second pass makes it %r with %s" % (p1.text, p2.text if p2 else None,
                                               [e["rule"] for e in p2.events] if p2 else None))
    led = os.path.join(workdir, "e22.jsonl")
    if os.path.exists(led):
        os.remove(led)
    orl = os.path.join(ROOT, "orl.py")
    r1 = run_python(orl, "ratify", os.path.join(ROOT, "tests", "fixtures", "redteam", "E22_ratify_non_claim.orl"),
                    "--claim", "§1", "--note", "self-test", "--ledger", led)
    refused = r1.returncode == 1 and "no claim there" in r1.stdout and not os.path.exists(led)
    control = os.path.join(workdir, "e22_control.orl")
    with open(control, "wb") as fh:
        fh.write(prog("§1 Let x be 1.", "§2 We claim that x equals 1."))
    r2 = run_python(orl, "ratify", control, "--claim", "§2", "--note", "self-test control", "--ledger", led)
    entries = COURT.read_ledger(led) if os.path.exists(led) else []
    wrote = r2.returncode == 0 and len(entries) == 1 and entries[0].get("kind") == "claim"
    row(refused and wrote, "ratify: --claim §1 on the red team's E22 file (a Say whose text holds '(claim y') is "
        "refused and writes nothing, while --claim §2 on a real claim writes one entry (red team E22)",
        "" if refused and wrote else "%s | %s | %d entries" % (r1.stdout.strip(), r2.stdout.strip(), len(entries)))


def compat_rows():
    """COMPAT-0 (tests/compat.py): every text version 0 accepted keeps its law and its run; a refused one may later be
    accepted, and any other change is declared in tests/compat/settled.json or fails."""
    gate = os.path.join(ROOT, "tests", "compat.py")
    r = run_python(gate, "check", "--jobs", "8")
    m = re.search(r"^  same (\d+), newly accepted (\d+), settled (\d+), skipped (\d+), differ (\d+), input changed (\d+)",
                  r.stdout, re.M)
    n = re.search(r"; (\d+) texts;", r.stdout)
    ok = r.returncode == 0 and "COMPAT-0 HELD" in r.stdout and m is not None and n is not None
    row(ok, "compat: each of the %s texts frozen at version 0 gives the result it gave then (law seal, text seal and "
        "reference receipt, or refusal code and line): %s same, %s newly accepted, %s settled (COMPAT-0)" % (
            n.group(1) if n else "?", m.group(1) if m else "?", m.group(2) if m else "?", m.group(3) if m else "?"),
        "" if ok else (r.stdout[-600:] + r.stderr[-400:]))
    s = run_python(gate, "selftest")
    k = re.search(r"^COMPAT SELFTEST (\d+)/(\d+)", s.stdout, re.M)
    ok = s.returncode == 0 and k is not None and k.group(1) == k.group(2)
    row(ok, "compat: the gate's plants are caught (a word newly reserved, a law line respelled, a change only the "
        "receipts see, a frozen text altered, a declared change without its reason, a baseline row removed) and a "
        "declared change passes only with its exact new result (COMPAT SELFTEST %s/%s)" % (
            k.group(1) if k else "?", k.group(2) if k else "?"),
        "" if ok else (s.stdout[-600:] + s.stderr[-400:]))


R8_EXPECTED = {         # the court's R8 (the doppler debate's DP-5): fixture -> {clause label: (evaluation starts, grounding)}
    "omit.orl": {"§2.1": ("REFUSED at evaluation 17 (INDEX-OUT-OF-RANGE), after 16 true: not held", "UNGROUNDED")},
    "transitive.orl": {"§2": ("true in 1 of 1 evaluations", "UNGROUNDED"),
                       "§3.1": ("REFUSED at evaluation 2 (INDEX-OUT-OF-RANGE), after 1 true: not held", "UNGROUNDED")},
    "inline_claim.orl": {"§2.1": ("REFUSED at its clause (INDEX-OUT-OF-RANGE) after 16 of 16", "UNGROUNDED")},
    "inline_condition.orl": {"§2.1": ("REFUSED at its clause (INDEX-OUT-OF-RANGE) after 16 of 16", "UNGROUNDED")},
    # a plain Otherwise clause evaluates nothing but its arm: read exactly (the reporting pass's finding 15)
    "otherwise_claim.orl": {"§2.2": ("REFUSED at evaluation 17 (INDEX-OUT-OF-RANGE), after 16 true: not held",
                                     "UNGROUNDED")},
    # two claims that support each other, the second refusing at its second evaluation (finding 12)
    "cycle_refusal.orl": {"§2": ("true in 1 of 1 evaluations", "UNGROUNDED"),
                          "§3.1": ("REFUSED at evaluation 2 (INDEX-OUT-OF-RANGE), after 1 true: not held",
                                   "UNGROUNDED")},
}
OTHERWISE_EXACT = ('    if st is site.stmt or (isinstance(st, RawIf) and st.kind == "otherwise" and st.then is site.stmt'
                   '):\n', "    if st is site.stmt:\n")


def r8_rows(arb):
    """The court's R8: an evaluation that refused is not held, and the rule only ever withholds. Every row reads R8 at
    panel's shipped default, the value orl.py reads; only the plant passes r8=False (the reporting pass's finding 1)."""
    def readings(name, off=False, court=COURT, text=None):
        comp, w, ref = arb.arbitrate(read("tests/fixtures/r8/" + name) if text is None else text, "r8-" + name[:-4])
        seals = court.claim_seals(comp)
        ledger = [{"kind": "claim", "claim_seal": s, "note": FIXTURE, "_line": i + 1}
                  for i, s in enumerate(seals.values())]
        rec = parse_receipt(ref.receipt())
        p = court.panel(comp, w, rec, ledger, r8=False) if off else court.panel(comp, w, rec, ledger)
        return w, {r["clause"]: r for r in p["rows"]}
    for name, want in R8_EXPECTED.items():
        w, rows = readings(name)
        got = {k: (rows[k]["evaluation"], rows[k]["grounding"]) for k in want if k in rows}
        ok = (len(w["agreeing"]) == len(arb.backends) and all(
            k in got and got[k][0].startswith(v[0]) and got[k][1] == v[1] for k, v in want.items()))
        row(ok, "court R8: %s, every claim's seal ratified, agreed on [%s]: %s" % (
            name, ",".join(w["agreeing"]), "; ".join("%s %s, %s" % (k, got[k][0], got[k][1]) for k in sorted(got))),
            "" if ok else str(got))
    # the claim's list (§1) named by given (DS-2 (a)), so that R10 does not withhold what this plant must see
    named = read("tests/fixtures/r8/omit.orl").replace(b"by the owner.", "by the owner, given §1.".encode("utf-8"))
    w, rows = readings("omit.orl", off=True, text=named)
    plant("court-counts-only-finished-evaluations (R8 off)", rows["§2.1"]["grounding"] == "GROUNDED",
          "with R8 off, omit.orl's claim (its list named) reads %s, %s over a run REFUSED at that claim" % (
              rows["§2.1"]["evaluation"], rows["§2.1"]["grounding"]))
    w, rows = readings("otherwise_claim.orl", court=planted("src/orlog/court.py", [OTHERWISE_EXACT]))
    plant("r8-otherwise-read-as-possible", rows["§2.2"]["evaluation"].startswith("REFUSED at its clause"),
          "under the predicate before finding 15, the Otherwise clause's claim reads 'REFUSED at its clause ... the "
          "refusal may come from the condition or the other arm', which that clause does not have")
    r = run_python(os.path.join(ROOT, "tests", "court_monotone.py"), "--jobs", "8")
    m = re.search(r"^COURT R8 ONE-SIDED: (\d+) gained, (\d+) lost \(frozen texts (\d+), fixtures (\d+); "
                  r"cycle_refusal.orl (\d+)\)", r.stdout, re.M)
    plants_caught = [re.search(r"^plant %s .*: CAUGHT," % n, r.stdout, re.M) is not None
                     for n in ("standing-without-circular", "court-grants-a-refuted-claim")]
    ok = r.returncode == 0 and m is not None and m.group(1) == "0" and all(plants_caught)
    row(ok, "court R8 is one-sided: over COMPAT-0's frozen texts and the court's fixtures, %s standings gained, %s lost "
        "(frozen texts %s, a coverage gap: none refuses inside a claim; fixtures %s, cycle_refusal.orl's two moves out "
        "of CIRCULAR among them), every changed reading counted, and both plants caught: a comparator blind to "
        "CIRCULAR, and a court that grants (tests/court_monotone.py)" % (
            m.group(1) if m else "?", m.group(2) if m else "?", m.group(3) if m else "?", m.group(4) if m else "?"),
        "" if ok else (r.stdout[-600:] + r.stderr[-300:]))
    m = re.search(r"^COURT R10 ONE-SIDED: (\d+) gained, (\d+) lost \(frozen texts (\d+), fixtures (\d+); "
                  r"unresolved (\d+)\)", r.stdout, re.M)
    plants_caught = [re.search(r"^plant %s .*: CAUGHT," % n, r.stdout, re.M) is not None
                     for n in ("standing-without-grounding", "court-r10-base-reads-channel-only")]
    ok = r.returncode == 0 and m is not None and m.group(1) == "0" and all(plants_caught)
    row(ok, "court R10 is one-sided (DH-6): from the same runs, %s standings gained, %s lost (frozen texts %s, "
        "fixtures %s; %s for an UNRESOLVED slice), every changed reading counted, and both plants caught: a "
        "comparator blind to grounding, and a court whose grounding base reads the claim's channel alone "
        "(tests/court_monotone.py)" % tuple(m.groups() if m else "?????"),
        "" if ok else (r.stdout[-600:] + r.stderr[-300:]))


ORDER_CASES = [         # SPEC §13, within a statement: each text holds two faults, the first written is reported
    ("Let: its expression before its name", ["§1 Let x be 1.", "§2 Let x be y."], "UNDECLARED"),
    ("item I of X: I before X", ["§1 Define r as 1.", "§2 Say item \"a\" of r."], "TYPE"),
    ("Set item I of X: I before X", ["§1 Set item \"a\" of nothere to 2."], "TYPE"),
    ("Set item I of X: X before the value", ["§1 For each i from 1 to 2, do the following.",
                                             "§1.1 Set item 1 of i to nothere."], "LOOP-VARIABLE"),
    ("Append E to X: E before X", ["§1 For each i from 1 to 2, do the following.", "§1.1 Append nothere to i."],
     "UNDECLARED"),
    ("While: the condition before the bound", ["§1 While nothere, at most 0 times, do the following.", "§1.1 Say 1."],
     "UNDECLARED"),
    ("For: from before to", ["§1 For each i from nothere to 2.5, do the following.", "§1.1 Say i."], "UNDECLARED"),
    ("For: the bounds before the counter", ["§1 Let i be 1.", "§2 For each i from 1 to nothere, do the following.",
                                            "§2.1 Say 1."], "UNDECLARED"),
    ("Define: the references before the value", ["§1 Notwithstanding §9, define r as nothere."], "UNKNOWN-CLAUSE"),
    ("Define: the name before the value", ["§1 Define go as nothere.", "§2 To go, do the following.", "§2.1 Say 1."],
     "REDECLARED"),
    ("Define: the value before the proviso", ["§1 Define r as nothere, provided that alsonot."], "UNDECLARED"),
    ("and: both operands before its check", ["§1 Say \"a\" and nothere."], "UNDECLARED"),
    ("quotient: both operands before its check", ["§1 Say the quotient of \"a\" by nothere."], "UNDECLARED"),
    ("a claim: the condition before the target", ["§1 We claim that nothere, by the certificate of §9."],
     "UNDECLARED"),
    ("To: the place before the name", ["§1 Let go be 1.", "§2 If true, do the following.",
                                       "§2.1 To go, do the following.", "§2.1.1 Say 1."], "PROCEDURE-PLACE"),
]


def order_misses():
    bad = []
    for what, lines, want in ORDER_CASES:
        c = compile_bytes(prog(*lines))
        got = "accepted" if c.ok else c.error.code
        if got != want:
            bad.append("%s: %s, not %s" % (what, got, want))
    return bad


def order_rows():
    bad = order_misses()
    row(not bad, "spec: within a statement, written order, post-order (SPEC §13): %d texts of two faults each report "
        "the one written first" % len(ORDER_CASES), "; ".join(bad))
    # the plant: the order before §13, which looked up X before typing I in 'item I of X'
    saved = SEMA.Analysis._expr

    def old_item_order(self, c, e):
        if isinstance(e, SEMA.Item):
            vi = self.lookup_var(c, e.list)
            if not SEMA.is_list(vi.type):
                self.err("TYPE", c, "'%s' is not a list" % e.list)
            e.var = vi
            self.want(c, e.index, "int")
            return vi.type[1]
        return saved(self, c, e)
    SEMA.Analysis._expr = old_item_order
    try:
        planted = order_misses()
    finally:
        SEMA.Analysis._expr = saved
    plant("item-target-before-index", bool(planted), "under the pre-§13 order: %s" % "; ".join(planted))


E21_GROW = ["§1 Let t be \"x\".", "§2 For each i from 1 to 22, do the following.", "§2.1 Set t to t followed by t.",
            "§3 For each k from 1 to %d, do the following.", "§3.1 Set t to t followed by \"\".", "§4 Say \"done\"."]
E21_LISTS = ["§1 Let xs be a list of 1000000 copies of 1.", "§2 Let ys be a list of 1 copies of 0.",
             "§3 For each k from 1 to %d, do the following.", "§3.1 Set ys to xs.", "§4 Say the length of ys."]
E21_UNRELEASED = "while (orl__tmp_n > mark) free(orl__tmp[--orl__tmp_n]);"


PEAK_STARTER = ("import os, sys\n"
                "pid = os.fork()\n"
                "if pid == 0:\n"
                "    try:\n"
                "        os.chdir(sys.argv[1])\n"
                "        fd = os.open(os.devnull, os.O_RDWR)\n"
                "        os.dup2(fd, 1)\n"
                "        os.dup2(fd, 2)\n"
                "        os.execv(sys.argv[2], sys.argv[2:])\n"
                "    finally:\n"
                "        os._exit(127)\n"
                "_, status, ru = os.wait4(pid, 0)\n"
                "print(os.waitstatus_to_exitcode(status), ru.ru_maxrss)\n")


def child_peak(cmd, cwd):
    """(exit status, peak memory in bytes) of one child process: peak commit on Windows; elsewhere the child's peak
    resident size, read by os.wait4 in a small fresh interpreter (PEAK_STARTER) that starts it: at least the starter's
    own size at its fork (about 6 MiB on Linux), never this process's. Linux counts a process's peak from the resident
    size of the process it was forked from, so a child started by this large process would read at least this
    process's size; and RUSAGE_CHILDREN, read before, is a maximum over every child so far. The row "the peak
    instrument reads collatz under 32 MiB" and its plant hold this (program_rows). A program that is not there raises
    FileNotFoundError, and one that cannot be executed here PermissionError, before anything is started."""
    import errno
    import subprocess
    path = cmd[0] if os.path.isabs(cmd[0]) else os.path.join(cwd, cmd[0])
    if not os.path.exists(path):
        raise FileNotFoundError(errno.ENOENT, "no program to start here", path)
    if not os.access(path, os.X_OK):
        raise PermissionError(errno.EACCES, "the program cannot be executed here", path)
    if os.name == "nt":
        import ctypes
        import ctypes.wintypes as wt

        class PMC(ctypes.Structure):
            _fields_ = [("cb", wt.DWORD), ("PageFaultCount", wt.DWORD), ("PeakWorkingSetSize", ctypes.c_size_t),
                        ("WorkingSetSize", ctypes.c_size_t), ("QuotaPeakPagedPoolUsage", ctypes.c_size_t),
                        ("QuotaPagedPoolUsage", ctypes.c_size_t), ("QuotaPeakNonPagedPoolUsage", ctypes.c_size_t),
                        ("QuotaNonPagedPoolUsage", ctypes.c_size_t), ("PagefileUsage", ctypes.c_size_t),
                        ("PeakPagefileUsage", ctypes.c_size_t)]
        p = subprocess.Popen(cmd, cwd=cwd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        p.wait()
        pmc = PMC()
        pmc.cb = ctypes.sizeof(PMC)
        ok = ctypes.windll.psapi.GetProcessMemoryInfo(wt.HANDLE(int(p._handle)), ctypes.byref(pmc), pmc.cb)
        return p.returncode, (pmc.PeakPagefileUsage if ok else -1)
    r = subprocess.run([sys.executable, "-I", "-S", "-c", PEAK_STARTER, cwd] + list(cmd), capture_output=True,
                       text=True)
    parts = r.stdout.split()
    if r.returncode != 0 or len(parts) != 2:
        raise RuntimeError("the peak starter failed (exit %d): %s" % (r.returncode, r.stderr[-500:]))
    rc, kb = (int(x) for x in parts)
    return rc, kb if sys.platform == "darwin" else kb * 1024


def e21_peaks(plant, template):
    """Peak memory of the C backend on a program run with 4, then 32 rebuilds (red team E21, rt_c finding 8)."""
    import shutil
    import subprocess
    from orlog.arbiter import generate
    from orlog.lower import Lowered
    peaks = []
    for n in (4, 32):
        lines = [l % n if "%d" in l else l for l in template]
        src = generate("c99", Lowered(compile_bytes(prog(*lines))))
        if plant:
            assert E21_UNRELEASED in src
            src = src.replace(E21_UNRELEASED, "(void)mark;")
        tmp = tempfile.mkdtemp(prefix="orlog-e21-")
        try:
            with open(os.path.join(tmp, "p.c"), "wb") as fh:
                fh.write(src.encode("utf-8"))
            b = subprocess.run(["clang"] + C_FLAGS + ["p.c", "-o", "p.exe"] + C_LIBS, cwd=tmp, capture_output=True,
                               text=True)
            if b.returncode != 0:
                raise RuntimeError("E21: the build failed, nothing measured:\n" + (b.stdout + b.stderr)[-2000:])
            rc, pk = child_peak([os.path.join(tmp, "p.exe"), "out.bin", "receipt.txt"], tmp)
            peaks.append((rc, pk))
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
    return peaks


def e21_rows(arb, backends):
    """The C runtime's text ownership (red team E21): the fixtures agree four ways, and memory stays flat."""
    for p in sorted(os.listdir(os.path.join(ROOT, "tests", "fixtures", "e21"))):
        comp, w, ref = arb.arbitrate(read("tests/fixtures/e21/" + p), "e21-" + p)
        ok = comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends)
        row(ok, "E21 %s: runs byte-identically on the reference and [%s]" % (p, ",".join(w.get("agreeing", []))),
            "" if ok else str(w.get("refusal") or w.get("mismatch_notes"))[:300])
    if "c99" not in backends:
        return
    MB = 1 << 20
    (r1, a), (r2, b) = e21_peaks(False, E21_GROW)
    (r3, c), (r4, e) = e21_peaks(False, E21_LISTS)
    ok = r1 == r2 == r3 == r4 == 0 and 0 < a and 0 < c and b - a < 16 * MB and e - c < 16 * MB
    row(ok, "memory: the C backend's peak is flat as a run rebuilds a 4 MiB text 4 and then 32 times (%d and %d MiB) "
        "and stores a 1,000,000-item list 4 and then 32 times (%d and %d MiB); red team E21 and rt_c finding 8: it "
        "grew by every text and list a run made" % (a // MB, b // MB, c // MB, e // MB),
        "exit %d, %d, %d, %d" % (r1, r2, r3, r4))
    (r1, a), (r2, b) = e21_peaks(True, E21_GROW)
    (r3, c), (r4, e) = e21_peaks(True, E21_LISTS)
    caught = r1 == r2 == r3 == r4 == 0 and b - a >= 16 * MB and e - c >= 16 * MB
    plant("c99-temporaries-never-released", caught, "with the temporaries never released, as before the repair, "
          "the text run's peak grows from %d to %d MiB and the list run's from %d to %d MiB"
          % (a // MB, b // MB, c // MB, e // MB))


def program_rows(workdir, backends):
    """A built program on POSIX (its execute bit, the path it is started by, a start refused as busy) and the peak
    instrument. Each row is meant to hold on every host (run: Debian 13 and Windows); each plant is caught where its
    defect can happen and declared equivalent where it cannot, by a fact measured or read on this host: a mode with
    no execute bit that os.access still finds executable, or a mode that keeps its execute bit whatever chmod does
    (Windows: a file's mode follows its name; measured by the rows); a relative program path resolved against the
    caller's folder (Windows; Python's subprocess documentation, READ); a program held open for writing that starts
    at once (measured by the row); and a peak read from the program's own commit (Windows). Each plant is caught
    when its row's own test fails on the planted code."""
    if "c99" not in backends:
        return
    import shutil
    import stat
    from orlog.lower import Lowered
    src = ARB.generate("c99", Lowered(compile_bytes(read("examples/collatz.orl"))))
    nt = os.name == "nt"

    def fresh(tag):
        home = os.path.join(workdir, tag + "-home")
        shutil.rmtree(home, ignore_errors=True)
        return home

    def start(a, home, tag):
        """Build into home, then start the program: (how, 'exit N'), or (how, 'raised ErrorName')."""
        try:
            cmd, how, _ = a.build("c99", src, home)
        except RuntimeError as e:
            return "build raised RuntimeError: %s" % str(e)[:160], "not started"
        try:
            r = a.run(cmd, tag, cwd=home)
            return how, "exit %s" % r["exit"]
        except OSError as e:
            return how, "raised %s" % type(e).__name__

    def bit_off(home):
        """A first build, then the program's execute bits taken off, as a build before this change left it; whether
        this host still finds it executable."""
        cmd = Arbiter(workdir, backends=("c99",)).build("c99", src, home)[0]
        exe = os.path.join(home, cmd[0])
        os.chmod(exe, 0o644)
        return os.access(exe, os.X_OK)

    # (1) a cached program found without its execute bit is built again
    home = fresh("prog-bit")
    kept = bit_off(home)
    how, res = start(Arbiter(workdir, backends=("c99",)), home, "prog-bit")

    def rebuilt_ok(how, res, kept):
        want = "cached" if kept else "built again (the cached program had no execute bit)"
        return how == want and res == "exit 0"
    row(rebuilt_ok(how, res, kept), "arbiter: a cached program whose execute bits were taken off starts: built "
        "again with its bit where the mode holds one, cached where it holds none (Windows)", "%s; %s" % (how, res))
    served = planted(ARBITER_PY, [
        ('                    if os.access(exe_abs, os.X_OK):\n'
         '                        return [exe_rel], "cached", key\n',
         '                    return [exe_rel], "cached", key\n')]).Arbiter
    home = fresh("plant-prog-bit")
    kept = bit_off(home)
    how, res = start(served(workdir, backends=("c99",)), home, "plant-prog-bit")
    plant("cached-program-served-without-bit", not rebuilt_ok(how, res, kept), "with a matching record served as "
          "cached whatever its bits, the build reads %s and the start %s" % (how, res), equivalent=kept)
    modeless = planted(ARBITER_PY, [("            os.chmod(tmp, mode)\n", "            pass\n")]).Arbiter
    home = fresh("plant-prog-mode")
    kept = bit_off(home)
    how, res = start(modeless(workdir, backends=("c99",)), home, "plant-prog-mode")
    plant("publish-without-mode", not rebuilt_ok(how, res, kept), "with no mode set by publish, the build reads %s "
          "and the start %s" % (how, res), equivalent=kept)

    # (2) the compiler's output without its owner's execute bit (a umask such as 0177; made here in memory, by a
    # chmod before the check) fails the build, and says so
    nobit = [("            mode = stat.S_IMODE(os.stat(built).st_mode)\n",
              "            os.chmod(built, 0o600)      # the row's condition, made in memory\n"
              "            mode = stat.S_IMODE(os.stat(built).st_mode)\n")]
    fd, probe = tempfile.mkstemp(suffix=".exe")     # where build() makes its temporary folder (tmp=None)
    os.close(fd)
    os.chmod(probe, 0o600)
    bitless = not stat.S_IMODE(os.stat(probe).st_mode) & stat.S_IXUSR
    os.remove(probe)
    how, res = start(planted(ARBITER_PY, nobit).Arbiter(workdir, backends=("c99",)), fresh("prog-nobit"), "prog-nobit")

    def nobit_ok(how, res):
        return ("no execute bit for its owner" in how and res == "not started") if bitless else (
            how == "built" and res == "exit 0")
    row(nobit_ok(how, res), "arbiter: a compiler's output with no execute bit for its owner (mode 600) fails the "
        "build, which names "
        "the umask; where a mode keeps the bit whatever chmod does (Windows) the program builds and starts",
        "%s; %s" % (how, res))
    pre = planted(ARBITER_PY, nobit + [("            if not mode & stat.S_IXUSR:", "            if False:")]).Arbiter
    how, res = start(pre(workdir, backends=("c99",)), fresh("plant-prog-nobit"), "plant-prog-nobit")
    plant("compiler-output-bit-unchecked", not nobit_ok(how, res), "with no check of the compiler's output, the "
          "build reads %s; the start %s" % (how, res), equivalent=not bitless)

    # (3) a copy kept without its bit when the rename is refused fails the build, never the start
    refusing = [('def publish(path, data, mode=None):',
                 'def _refused_replace(tmp, path):\n    if path.endswith(".exe"):\n'
                 '        raise PermissionError(13, "the rename is refused (a row\'s condition, made in memory)",\n'
                 '                              path)\n'
                 '    os.replace(tmp, path)\n\n\ndef publish(path, data, mode=None):'),
                ('        os.replace(tmp, path)\n', '        _refused_replace(tmp, path)\n')]
    home = fresh("prog-kept")
    kept = bit_off(home)
    how, res = start(planted(ARBITER_PY, refusing).Arbiter(workdir, backends=("c99",)), home, "prog-kept")

    def kept_ok(how, res, kept):
        return (how == "cached" and res == "exit 0") if kept else (
            "cannot be executed (a rename refused" in how and res == "not started")
    row(kept_ok(how, res, kept), "arbiter: when the rename is refused and a copy without its execute bit stays in "
        "place, the build fails (the arbitration reads a failed build as BUILD-FAILED), and nothing is started; "
        "where the mode holds no execute bit (Windows) the copy is cached and starts", "%s; %s" % (how, res))
    unchecked = planted(ARBITER_PY, refusing + [('            if not os.access(exe_abs, os.X_OK):     # POSIX: a '
                                                 'rename refused', '            if False:     # POSIX: a rename '
                                                 'refused')]).Arbiter
    home = fresh("plant-prog-kept")
    kept = bit_off(home)
    how, res = start(unchecked(workdir, backends=("c99",)), home, "plant-prog-kept")
    plant("kept-copy-without-bit-unchecked", not kept_ok(how, res, kept), "with no check after the copy is put in "
          "place, the build reads %s and the start %s" % (how, res), equivalent=kept)

    # (4) a relative work folder: the program is started by its absolute path
    def from_relative(a, tag):
        """Build into a fresh folder named relative to this process's folder, and run there: (folder, outcome)."""
        home = fresh(tag)
        try:
            rel = os.path.relpath(home)
        except ValueError:          # Windows: another drive has no relative path; the plant is equivalent there
            rel = home
        cmd = a.build("c99", src, rel)[0]
        try:
            return rel, "exit %s" % a.run(cmd, tag, cwd=rel)["exit"]
        except OSError as e:
            return rel, "raised %s" % type(e).__name__
    rel, res = from_relative(Arbiter(workdir, backends=("c99",)), "prog-rel")

    def rel_ok(rel, res):
        return res == "exit 0" and (nt or not os.path.isabs(rel))
    row(rel_ok(rel, res), "arbiter: a program built into a relative folder and "
        "run there starts (its path is given absolute)", "work folder %s; %s" % (rel, res))
    joined = planted(ARBITER_PY, [("prog = os.path.abspath(os.path.join(cwd, cmd[0]))",
                                   "prog = os.path.join(cwd, cmd[0])")]).Arbiter
    rel, res = from_relative(joined(workdir, backends=("c99",)), "plant-prog-rel")
    plant("program-path-relative", not rel_ok(rel, res), "with the program's path joined to the relative folder, "
          "as on main, the start %s" % res, equivalent=nt)

    # (5) a start the system refuses because the program is open for writing somewhere (ETXTBSY) is tried again.
    # Whether this host refuses such a start that way is measured first, by starting the program once while this
    # process holds it open.
    import errno
    import subprocess
    import threading
    import time
    home = fresh("prog-busy")
    cmd = Arbiter(workdir, backends=("c99",)).build("c99", src, home)[0]
    exe = os.path.abspath(os.path.join(home, cmd[0]))
    with open(exe, "ab"):
        try:
            subprocess.run([exe, "busy.out", "busy.receipt"], cwd=home, capture_output=True)
            seen = "started"
        except OSError as e:
            seen = errno.errorcode.get(e.errno, str(e.errno))
    busy = seen == "ETXTBSY"

    def outcome(a, tag, out):
        try:
            out["res"] = "exit %s" % a.run(cmd, tag, cwd=home)["exit"]
        except OSError as e:
            out["res"] = "raised %s (%s)" % (type(e).__name__, errno.errorcode.get(e.errno, e.errno))

    def held_start(arbiter_cls, tag):
        """Where the host refuses a start as busy, start the program while this process holds it open for writing,
        until the arbiter has tried a start again or given up (10 s at most), then close it; else start it at once.
        (outcome, the starts tried again)."""
        a, out = arbiter_cls(workdir, backends=("c99",)), {}
        if not busy:
            outcome(a, tag, out)
            return out["res"], a.busy_starts
        with open(exe, "ab") as fh:
            t = threading.Thread(target=outcome, args=(a, tag, out))
            t.start()
            limit = time.time() + 10
            while a.busy_starts == 0 and t.is_alive() and time.time() < limit:
                time.sleep(0.002)
            fh.close()
            t.join()
        return out.get("res", "no outcome"), a.busy_starts

    def busy_ok(res, again):
        return res == "exit 0" and (again >= 1 or not busy)
    res, again = held_start(Arbiter, "prog-busy")
    if busy:
        row(busy_ok(res, again), "arbiter: a program the system finds busy at its start (ETXTBSY: this "
            "process holds it open for writing until a start has been refused and tried again) starts once it is "
            "free", "%s; starts tried again: %d" % (res, again))
    else:
        row(busy_ok(res, again), "arbiter: the busy-start row holds nothing here: this host reports %s, not "
            "ETXTBSY, for a program open for writing; the program starts" % seen, res)
    once = planted(ARBITER_PY, [("START_TRIES = 20 ", "START_TRIES = 1 ")]).Arbiter
    res, again = held_start(once, "plant-prog-busy")
    plant("busy-start-not-tried-again", not busy_ok(res, again), "with one try, under the row's hold, the start %s "
          "(starts tried again: %d)" % (res, again), equivalent=not busy)

    # (6) the peak instrument does not read this process's peak: a program that allocates little, started while this
    # process holds 128 MiB it has written, reads under 32 MiB. The plant is main's reading on POSIX, planted in a
    # copy of this module (d1cf4aa, tests/selftest.py: the children's peak, read after a start from this process).
    MB = 1 << 20
    home = fresh("prog-peak")
    cmd = Arbiter(workdir, backends=("c99",)).build("c99", src, home)[0]
    exe = os.path.abspath(os.path.join(home, cmd[0]))
    mains = planted("tests/selftest.py", [(
        "    r = subprocess.run([sys.executable, \"-I\", \"-S\", \"-c\", PEAK_STARTER, cwd] + list(cmd), "
        "capture_output=True,\n"
        "                       text=True)\n"
        "    parts = r.stdout.split()\n"
        "    if r.returncode != 0 or len(parts) != 2:\n"
        "        raise RuntimeError(\"the peak starter failed (exit %d): %s\" % (r.returncode, r.stderr[-500:]))\n"
        "    rc, kb = (int(x) for x in parts)\n"
        "    return rc, kb if sys.platform == \"darwin\" else kb * 1024\n",
        "    import resource\n"
        "    r = subprocess.run(cmd, cwd=cwd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)\n"
        "    kb = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss\n"
        "    return r.returncode, kb if sys.platform == \"darwin\" else kb * 1024\n")]).child_peak
    ballast = b"\x01" * (128 * MB)
    try:
        rc, pk = child_peak([exe, "p.out", "p.receipt"], home)
        prc, ppk = mains([exe, "p.out", "p.receipt"], home)
    finally:
        del ballast
    def peak_ok(rc, pk):
        return rc == 0 and 0 < pk < 32 * MB
    row(peak_ok(rc, pk), "memory: the peak instrument reads collatz under 32 MiB, started while this "
        "process held 128 MiB more (%.1f MiB: the program's peak, or on POSIX the starter's own size if larger)"
        % (pk / MB), "exit %d" % rc)
    plant("peak-read-from-the-parent", not peak_ok(prc, ppk), "with main's reading planted (the children's peak "
          "after a start from this process, which also holds every earlier child's peak) the same program reads "
          "%.1f MiB" % (ppk / MB), equivalent=nt)


SPEC_CODE_RE = re.compile(r"`([A-Z][A-Z0-9-]+)`")


def spec_phase_codes():
    """The codes in SPEC.md §13's phase table (its third column)."""
    with open(os.path.join(ROOT, "SPEC.md"), "rb") as fh:
        text = fh.read().decode("utf-8")
    sec = text[text.index("\n## 13."):]
    sec = sec[:sec.index("\n## ", 1)]
    codes = set()
    for line in sec.split("\n"):
        cells = line.split("|")
        if line.startswith("| ") and len(cells) == 5 and not line.startswith("| phase "):
            codes.update(SPEC_CODE_RE.findall(cells[3]))
    return codes


def source_codes(extra=""):
    """The compile refusal codes the front end can raise, read from its source: the door's REFUSE events, and every
    OrlogError and err call with a literal code. sema's err(code) passes its code through (callers are scanned)."""
    codes = set()
    with open(os.path.join(ROOT, "src", "orlog", "canon.py"), "rb") as fh:
        codes.update(re.findall(r'ev\("REFUSE", "([A-Z0-9-]+)"', fh.read().decode("utf-8")))
    texts = [extra]
    for name in ("syntax.py", "sema.py", "front.py"):
        with open(os.path.join(ROOT, "src", "orlog", name), "rb") as fh:
            texts.append(fh.read().decode("utf-8"))
    for t in texts:
        codes.update(re.findall(r'(?:OrlogError|err)\("([A-Z][A-Z0-9-]+)"', t))
    return codes


def spec_rows():
    """The specification held to the code: the twin's hand-worked probes, and SPEC §13's phase table."""
    sys.path.insert(0, os.path.join(ROOT, "tests"))
    import compare_probes
    same, kept, diffs, total, error = compare_probes.compare()
    row(error is None and not diffs and same + len(kept) == total, "spec: the twin's %d hand-worked probes: %d met "
        "as the twin worked them, %d as SPEC §13 settled them against the twin's reading (twin/probes/settled.json), "
        "%d different" % (total, same, len(kept), len(diffs)), error or "; ".join(d[0] for d in diffs))
    same, kept, diffs, total, error = compare_probes.compare(folder="probes3")
    row(error is None and not diffs and same + len(kept) == total, "spec: the twin's %d round-3 probes (SPEC §12, §13): "
        "%d met as the twin worked them, %d as SPEC §14 settled them against the twin's reading "
        "(twin/probes3/settled.json), %d different" % (total, same, len(kept), len(diffs)),
        error or "; ".join(d[0] for d in diffs))
    table, raised = spec_phase_codes(), source_codes()
    row(table == raised and len(raised) > 40, "spec: SPEC §13's phase table lists exactly the %d compile refusal codes "
        "the front end can raise" % len(raised), "only in the table: %s; only in the code: %s" % (
            sorted(table - raised), sorted(raised - table)))
    planted = source_codes(extra='raise OrlogError("STATEMENT-PERIOD", self.line, "")')
    plant("front-end-raises-an-unlisted-code", planted != table, "a front end raising STATEMENT-PERIOD (as the line "
          "pass did before §13) differs from the table by %s" % sorted(planted - table))


def law_plants(arb):
    """Plants in the law itself: the claims must discriminate, not merely run."""
    src = read("examples/gcd_certificate.orl")
    planted = src.replace("§10 Let g be old_r.".encode("utf-8"), "§10 Let g be old_r times 2.".encode("utf-8"))
    comp, w, ref = arb.arbitrate(planted, "plant-law-gcd")
    st = w.get("reference", {}).get("status", "")
    cid = comp.prog.by_label["12"].id if comp.ok else -1
    plant("law-gcd-wrong-answer (g doubled)", comp.ok and st == "REFUSED CLAIM-REFUTED %d" % cid and
          len(w["agreeing"]) == len(arb.backends),
          "the Bezout certificate refuses at §12 in the reference and [%s]: %s" % (",".join(w.get("agreeing", [])), st))
    src = read("examples/leapfrog.orl")
    old = "§9.1.1 Set item i of x to item i of x plus item i of v times h.".encode("utf-8")
    new = "§9.1.1 Set item i of x to item i of x plus (item i of v plus 0.0000000003) times h.".encode("utf-8")
    planted = src.replace(old, new)
    comp, w, ref = arb.arbitrate(planted, "plant-law-leapfrog")
    st = w.get("reference", {}).get("status", "")
    cid = comp.prog.by_label["17"].id if comp.ok else -1
    plant("law-leapfrog-asymmetric-drift (a bias not symmetric under negation)",
          planted != src and comp.ok and st == "REFUSED CLAIM-REFUTED %d" % cid and
          len(w["agreeing"]) == len(arb.backends),
          "exact return fails and the reversibility claim refuses at §17 in the reference and [%s]: %s"
          % (",".join(w.get("agreeing", [])), st))


CODEGEN_PROBE = r'''
import hashlib, os, sys
sys.path.insert(0, os.path.join(sys.argv[1], "src"))
from orlog.front import compile_bytes
from orlog.lower import Lowered
from orlog.arbiter import generate
h = hashlib.sha256()
for p in sys.argv[2:]:
    comp = compile_bytes(open(p, "rb").read())
    low = Lowered(comp)
    for b in ("python", "c99", "rust"):
        h.update(generate(b, low).encode("utf-8"))
    h.update(comp.law)
print(h.hexdigest())
'''


def codegen_rows():
    import subprocess
    paths = [os.path.join(ROOT, p) for p in corpus()]
    digests = []
    for seed in ("0", "424242"):
        env = dict(os.environ, PYTHONHASHSEED=seed, PYTHONUTF8="1")
        r = subprocess.run([sys.executable, "-B", "-c", CODEGEN_PROBE, ROOT] + paths, capture_output=True, text=True,
                           env=env)
        digests.append(r.stdout.strip() or r.stderr.strip()[-200:])
    row(digests[0] == digests[1] and len(digests[0]) == 64,
        "codegen: the law bytes and all three generated sources for the corpus are identical under PYTHONHASHSEED "
        "0 and 424242 (sha256 %s)" % digests[0][:16])


def firewall_rows():
    try:
        witness_artifact({"valid": True})
        row(False, "firewall: a verdict-shaped key in a witness is refused")
    except ValueError:
        row(True, "firewall: a verdict-shaped key in a witness is refused (executable-epistemics)")


# ------------------------------------------------------------------ the reporting layer (the reporting pass, 2026-10-26)
ORL = planted("orl.py", [])                    # orl.py as a module, so its printed reading can be read in process
COURT_PY, ARBITER_PY = "src/orlog/court.py", "src/orlog/arbiter.py"
HELD = '        held = hit is None and r["evals"] > 0 and r["trues"] == r["evals"] and agreed\n'
AGREE_CORE = 'ok = (r.get("receipt") is not None and receipt_core(r["receipt"]) == ref_core and ref_core is not None'
AGREE_COND = 'and r.get("out") == bytes(ref.out) and r.get("exit") == 0)'
PY_RECEIPT = r'fh.write(("\n".join(lines) + "\n").encode("ascii"))'
PY_FINISH = '        self._receipt("COMPLETED")\n        _sys.exit(0)'
PY_CLOSE = '        self.out.close()\n        if self.trace is not None:\n            self.trace.close()'
PY_MUTANTS = {          # a Python backend that breaks one agreement condition, made through the arbiter's mutate hook
    "a CR LF receipt": (PY_RECEIPT, r'fh.write(("\r\n".join(lines) + "\r\n").encode("ascii"))'),
    "a receipt without its final LF": (PY_RECEIPT, r'fh.write(("\n".join(lines)).encode("ascii"))'),
    "a receipt with a second backend line": (
        PY_RECEIPT, r'fh.write(("\n".join(lines[:2] + ["backend extra"] + lines[2:]) + "\n").encode("ascii"))'),
    "an exit status of 5 after a whole run": (PY_FINISH, '        self._receipt("COMPLETED")\n        _sys.exit(5)'),
    "bytes added to its output after the receipt": (PY_CLOSE, '        self.out.write(b"planted extra bytes\\n")\n' +
                                                    PY_CLOSE),
}
STAND_IN_C = (b'#include <stdio.h>\n#include <string.h>\nint main(int argc, char **argv) {\n'
              b'    for (int i = 1; i < argc; i++) if (strcmp(argv[i], "--version") == 0) {\n'
              b'        puts("clang version 0.0.0 (a self-test stand-in that builds nothing)"); return 0; }\n'
              b'    return 1;\n}\n')


def py_mutant(old, new):
    def m(b, src):
        if b != "python":
            return src
        if src.count(old) != 1:
            raise AssertionError("a mutant's anchor occurs %d times in the generated source" % src.count(old))
        return src.replace(old, new)
    return m


def orl_cli(*args, orl=None, court=None):
    """orl.py's main in this process: (its exit status, or 'TRACEBACK <type>', and what it printed). orl: a planted
    copy of orl.py; court: a planted court module whose panel and ledger reader the command uses."""
    import io
    m = orl or ORL
    saved = (m.panel, m.read_ledger, m.LedgerBroken, m.ReceiptBroken)
    if court is not None:
        m.panel, m.read_ledger, m.LedgerBroken, m.ReceiptBroken = (court.panel, court.read_ledger, court.LedgerBroken,
                                                                   court.ReceiptBroken)
    buf = io.StringIO()
    try:
        with contextlib.redirect_stdout(buf):
            code = m.main([str(x) for x in args])
    except SystemExit as e:                 # argparse's own exit
        code = e.code
    except Exception as e:
        code = "TRACEBACK " + type(e).__name__
    finally:
        m.panel, m.read_ledger, m.LedgerBroken, m.ReceiptBroken = saved
    return code, buf.getvalue()


def all_ratified(comp):
    return [{"kind": "claim", "claim_seal": s, "note": FIXTURE, "_line": i + 1}
            for i, s in enumerate(COURT.claim_seals(comp).values())]


def reporting_rows(arb, workdir, backends):
    """The reporting pass's findings (research/reporting-pass/FINDINGS.md): each reporter that said more than its run
    is held by a row, and each row by the plant that is the regression the pass planted (2026-10-26)."""
    fixture = lambda name: os.path.join(ROOT, "tests", "fixtures", "court", name)
    collatz = os.path.join(ROOT, "examples", "collatz.orl")
    every, first = ",".join(backends), backends[0]
    wd = ["--workdir", workdir]

    # 1. R8 at panel's shipped default, as orl.py reads it
    def r8_cli(court=None):
        code, out = orl_cli("court", os.path.join(ROOT, "tests", "fixtures", "r8", "omit.orl"), "--backends", every,
                            *wd, court=court)
        return code == 0 and "REFUSED at evaluation 17 (INDEX-OUT-OF-RANGE), after 16 true: not held (R8)" in out
    row(r8_cli(), "court R8 as orl.py reads it: omit.orl's claim reads REFUSED at evaluation 17 at panel's shipped "
        "default, which no row sets (the reporting pass's finding 1)")
    plant("r8-default-off", not r8_cli(planted(COURT_PY, [("ledger=(), r8=True, registry=None, r10=True):",
                                                           "ledger=(), r8=False, registry=None, r10=True):")])),
          "with panel's default flipped, orl.py court reads omit.orl's claim true in 16 of 16 evaluations, so the "
          "row's REFUSED at evaluation 17 is absent")

    # 2. R1: no claim held unless every backend agreed, and the sandwich says why
    contested = Arbiter(workdir, backends=backends, reference_patch=reference_truncates_quotient)
    comp_c, w_c, ref_c = contested.arbitrate(read(fixture("contested_true.orl")), "rep-contested")
    rec_c, led_c = parse_receipt(ref_c.receipt()), all_ratified(comp_c)

    def contested_ok(court):
        p = court.panel(comp_c, w_c, rec_c, led_c)
        return (w_c["dissent_kind"] != "NONE" and p["summary"]["sandwich"] == "VACUOUS (the backends did not all "
                "agree)" and all(r["support"] == "UNSUPPORTED" and r["grounding"] == "UNGROUNDED" for r in p["rows"]))
    row(contested_ok(COURT), "court R1: a claim true in every execution, its seal ratified, reads UNSUPPORTED and "
        "UNGROUNDED when the backends dissent (%s), and the sandwich says the backends did not all agree (finding 2)"
        % w_c["dissent_kind"])
    incomplete_ok = None
    if "c99" in backends:
        unbuilt = Arbiter(workdir, backends=backends, mutate=mutate_with("c99", lambda s: s + "\nthis is not C\n"))
        comp_i, w_i, ref_i = unbuilt.arbitrate(read(fixture("contested_true.orl")), "rep-incomplete")
        rec_i, led_i = parse_receipt(ref_i.receipt()), all_ratified(comp_i)

        def incomplete_ok(court):
            p = court.panel(comp_i, w_i, rec_i, led_i)
            return (w_i["build_failed"] == ["c99"] and p["summary"]["sandwich"].startswith("VACUOUS (not every")
                    and all(r["support"] == "UNSUPPORTED" and r["grounding"] == "UNGROUNDED" for r in p["rows"]))
        row(incomplete_ok(COURT), "court R1: the same claim reads UNSUPPORTED and UNGROUNDED when a backend did not "
            "build (integrity INCOMPLETE) (finding 2)")
    unguarded = planted(COURT_PY, [(HELD, HELD.replace(" and agreed\n", "\n"))])
    plant("held-ignores-integrity", not contested_ok(unguarded) and (incomplete_ok is None or
                                                                      not incomplete_ok(unguarded)),
          "with integrity dropped from 'held', the claim reads WELL-FOUNDED and GROUNDED over a run whose backends "
          "did not all agree, so the R1 row%s fail%s" % (("s", "") if incomplete_ok else ("", "s")))
    blind = planted(COURT_PY, [('    elif not agreed:\n        sandwich = "VACUOUS (the backends did not all agree)"\n',
                                "")])
    plant("sandwich-ignores-dissent", not contested_ok(blind), "without its dissent branch the sandwich reads 'VACUOUS "
          "(no claim is well-founded)', a reason that is not the run's, so the R1 row fails")

    # 3. a refuted claim is not held
    comp_r, w_r, ref_r = arb.arbitrate(read(fixture("refuted_claim.orl")), "rep-refuted")
    rec_r, led_r = parse_receipt(ref_r.receipt()), all_ratified(comp_r)

    def refuted_ok(court):
        p = court.panel(comp_r, w_r, rec_r, led_r)
        r = p["rows"][0]
        return (len(w_r["agreeing"]) == len(backends) and r["evaluation"].startswith("REFUTED at evaluation 1 ")
                and r["support"] == "UNSUPPORTED" and r["grounding"] == "UNGROUNDED"
                and p["summary"]["sandwich"].startswith("VACUOUS") and p["summary"]["refuted"] == 1)
    row(refuted_ok(COURT), "court: a refuted claim, its seal ratified, reads UNSUPPORTED and UNGROUNDED and the sandwich "
        "VACUOUS, the reference and [%s] agreeing (finding 3)" % ",".join(w_r["agreeing"]))
    plant("held-ignores-refutation", not refuted_ok(planted(COURT_PY, [(HELD, HELD.replace(
        ' and r["trues"] == r["evals"]', ""))])), "with refutation dropped from 'held', the refuted claim reads "
          "WELL-FOUNDED and GROUNDED beside its REFUTED evaluation, so the row fails")

    # 4, 5 and 16. the arbiter's four agreement conditions, each through a backend that breaks only it, and the witness
    if "python" in backends:
        def arbitrate_mutant(arbiter_cls, mutant):
            a = arbiter_cls(workdir, backends=("python",), mutate=py_mutant(*PY_MUTANTS[mutant]))
            return a.arbitrate(read("examples/collatz.orl"), "rep-agree")[1]
        mutants = {m: arbitrate_mutant(Arbiter, m) for m in PY_MUTANTS}
        for m, w in mutants.items():
            row(w["dissent_kind"] == "BACKEND-DISSENT" and w["dissenting"] == ["python"],
                "arbiter: a Python backend with %s reads BACKEND-DISSENT, in the verdict itself (findings 4, 5)" % m,
                w["dissent_kind"])
        lenient = planted(ARBITER_PY, [(AGREE_CORE, 'ok = (r.get("receipt") is not None and parse_receipt(r["receipt"]'
                                                    ') == parse_receipt(ref.receipt())')]).Arbiter
        framing = ("a CR LF receipt", "a receipt without its final LF", "a receipt with a second backend line")
        passed = [m for m in framing if arbitrate_mutant(lenient, m)["dissent_kind"] == "NONE"]
        plant("arbiter-lenient-receipts (in the verdict)", len(passed) == 3, "with the pre-E7 comparison (lines split "
              "on any line end, every backend line dropped) put back in the verdict, %d of the 3 framing mutants read "
              "NONE, so their rows fail" % len(passed))
        no_exit = planted(ARBITER_PY, [(AGREE_COND, 'and r.get("out") == bytes(ref.out))')]).Arbiter
        plant("agreement-ignores-exit", arbitrate_mutant(no_exit, "an exit status of 5 after a whole run")[
            "dissent_kind"] == "NONE", "without the exit condition the backend that exits 5 reads NONE, so its row "
              "fails")
        no_out = planted(ARBITER_PY, [(AGREE_COND, 'and r.get("exit") == 0)')]).Arbiter
        plant("agreement-ignores-output", arbitrate_mutant(no_out, "bytes added to its output after the receipt")[
            "dissent_kind"] == "NONE", "without the output condition the backend whose output grew after its receipt "
              "reads NONE, so its row fails")

        def hashes_ok(w):
            h = w["reference"].get("receipt_core_sha256")
            return h is not None and bool(w["agreeing"]) and all(
                w["backends"][b].get("receipt_core_sha256") == h for b in w["agreeing"])
        comp_h, w_h, ref_h = arb.arbitrate(read("examples/collatz.orl"), "rep-hashes")
        crlf = mutants["a CR LF receipt"]
        note = (crlf["mismatch_notes"] or [{}])[0].get("detail", "")
        ok = hashes_ok(w_h) and crlf["backends"]["python"].get("receipt_core_sha256") is None and "frame" in note
        row(ok, "arbiter: the witness's receipt hashes are of the receipt's core, the reference's equal to [%s]'s, a "
            "CR LF dissent's none, and its note names the receipt's frame (finding 16)" % ",".join(w_h["agreeing"]),
            "" if ok else note)
        parsed = planted(ARBITER_PY, [('"receipt_core_sha256": sha(core) if core is not None else None}',
                                       '"receipt_core_sha256": sha("\\n".join(rec).encode()) if rec else None}')])
        w_old = parsed.Arbiter(workdir, backends=backends).arbitrate(read("examples/collatz.orl"), "rep-hashes")[1]
        plant("witness-hashes-parsed-lines", not hashes_ok(w_old), "with a backend's hash taken over its parsed lines, "
              "an agreeing run's hashes differ from the reference's, so the row fails")

    # 6. the run's own status in the printed reading, and the exit status over a failed build
    def status_ok(orl=None):
        code1, out1 = orl_cli("court", fixture("must_after_claim.orl"), "--backends", every, *wd, orl=orl)
        code2, out2 = orl_cli("court", fixture("hoisted_omit.orl"), "--backends", every, *wd, orl=orl)
        return (code1 == 0 and out1.startswith("run REFUSED MUST-FAILED at §3\n") and code2 == 0
                and out2.startswith("run REFUSED INDEX-OUT-OF-RANGE at §2.1\n"))
    row(status_ok(), "orl.py court prints the run's status first: REFUSED MUST-FAILED at §3 after a claim held, and "
        "REFUSED INDEX-OUT-OF-RANGE at §2.1, one clause before a claim that held 16 times (finding 6; whether such a "
        "claim stays held, and what a law's own refusal exits with, are the owner's to rule)")
    plant("court-prints-no-run-status", not status_ok(planted("orl.py", [('    print("run %s" % p["summary"]["run"])\n',
                                                                          "")])),
          "without its first line the reading of a refused run names no refusal, so the row fails")
    if "c99" in backends:
        def unbuilt_court(orl=None):
            saved = ARB.C_FLAGS
            ARB.C_FLAGS = saved + ["--orlog-no-such-flag"]
            try:
                return orl_cli("court", collatz, "--backends", "c99", *wd, orl=orl)
            finally:
                ARB.C_FLAGS = saved
        code, out = unbuilt_court()
        row(code == 2 and "integrity INCOMPLETE (did not build: c99)" in out, "orl.py court exits 2, as 'run' does, "
            "when a backend did not build, and prints integrity INCOMPLETE (did not build: c99) (finding 6)", str(code))
        exit_line = ('    return 2 if (w["dissenting"] or w.get("build_failed") or w.get("stopped") '
                     'or w.get("fpenv_broken")) else 0\n')
        code, _ = unbuilt_court(planted("orl.py", [(exit_line, "    return 0\n")]))
        plant("court-exits-0-over-a-failed-build", code == 0, "with the exit before the repair, orl.py court exits 0 "
              "over an INCOMPLETE reading, so the row fails")

    # 7. a warm build cache never answers for a compiler that cannot build
    if "c99" in backends:
        standin = os.path.join(workdir, "stand-in")
        exe = os.path.join(standin, "clang.exe" if os.name == "nt" else "clang")
        if not os.path.exists(exe):
            os.makedirs(standin, exist_ok=True)
            with open(os.path.join(standin, "stand_in.c"), "wb") as fh:
                fh.write(STAND_IN_C)
            import subprocess
            subprocess.run(["clang", "-O0", "stand_in.c", "-o", os.path.basename(exe)], cwd=standin,
                           capture_output=True)

        def under_stand_in(arbiter_cls):
            """The arbitration under the stand-in after a warm one, and a build into a cache found warm in a backend's
            own folder (since DH-3 no cache outlives its run, so the row warms that folder itself)."""
            from orlog.lower import Lowered
            import shutil
            arbiter_cls(workdir, backends=("c99",)).arbitrate(read("examples/collatz.orl"), "rep-cache")  # warm
            a = arbiter_cls(workdir, backends=("c99",))
            home = os.path.join(workdir, "rep-cache-home")
            shutil.rmtree(home, ignore_errors=True)
            src = ARB.generate("c99", Lowered(compile_bytes(read("examples/collatz.orl"))))
            a.build("c99", src, home)                                                                       # warm
            saved = os.environ.get("PATH", "")
            os.environ["PATH"] = standin + os.pathsep + saved
            try:
                w = arbiter_cls(workdir, backends=("c99",)).arbitrate(read("examples/collatz.orl"), "rep-cache")[1]
                try:
                    how = a.build("c99", src, home)[1]
                except (RuntimeError, OSError) as e:
                    how = "FAILED (%s)" % type(e).__name__
                w["warm_build"] = how
                return w
            finally:
                os.environ["PATH"] = saved
        w = under_stand_in(Arbiter)
        row(os.path.exists(exe) and w["build_failed"] == ["c99"] and not w["agreeing"]
            and w["warm_build"].startswith("FAILED"), "arbiter: with a stand-in compiler first on PATH that builds "
            "nothing, a warm cache does not answer for it: BUILD-FAILED, as from an empty folder, and a build into a "
            "cache found warm in the backend's folder fails too (finding 7; since DH-3 no cache outlives its run)",
            "%s; warm build %s" % (w["dissent_kind"], w["warm_build"]))
        keyless = planted(ARBITER_PY, [
            ('key = sha((src + "\\0" + " ".join(flags) + ("\\0" + tool if tool else "")).encode("utf-8"))[:24]',
             'key = sha((src + "\\0" + " ".join(flags)).encode("utf-8"))[:24]'),
            ('if rec.get("toolchain") == tool and rec.get("exe_sha256") == file_sha(exe_abs):',
             'if rec.get("exe_sha256") == file_sha(exe_abs):')]).Arbiter
        w = under_stand_in(keyless)
        plant("cache-ignores-toolchain", w["warm_build"] == "cached", "with the toolchain out of the key and the "
              "record, the binary another compiler built answers for the stand-in from the warm cache (the build reads "
              "%s), so the row fails" % w["warm_build"])
    if "python" in backends:
        from orlog.lower import Lowered
        src = ARB.generate("python", Lowered(compile_bytes(read("examples/collatz.orl"))))
        home = os.path.join(workdir, "rep-pycache-home")        # since DH-3 a cache lives in a backend's own folder
        cached = os.path.join(home, "cache", "python-%s.py" % ARB.sha((src + "\0").encode("utf-8"))[:24])
        other = ARB.generate("python", Lowered(compile_bytes(read("examples/fall.orl")))).encode("utf-8")

        def tampered(arbiter_cls):
            """A cached source of another law found in a backend's cache: what the build makes of it, and the run."""
            os.makedirs(os.path.dirname(cached), exist_ok=True)
            with open(cached, "wb") as fh:
                fh.write(other)
            a = arbiter_cls(workdir, backends=("python",))
            cmd, how, _ = a.build("python", src, home)
            out = a.run(cmd, "rep-pycache", cwd=home).get("out")
            ref = Interp(*(lambda c: (c.prog, c.an, c.law_seal, c.text_seal))(compile_bytes(
                read("examples/collatz.orl")))).run()
            return {"build": how, "same": out == bytes(ref.out)}
        w = tampered(Arbiter)
        row(w["same"] and w["build"].startswith("rewritten"), "arbiter: a cached Python source that is not this law's "
            "source, found in a backend's cache, is written again before it runs, and the run's output is the "
            "reference's (finding 7)", w["build"])
        trusting = planted(ARBITER_PY, [('        elif backend == "python":\n            with open(srcpath, "rb") as fh:',
                                         '        elif False:\n            with open(srcpath, "rb") as fh:')]).Arbiter
        w = tampered(trusting)
        plant("python-cache-runs-as-found", not w["same"], "without the check, the cached file runs another law's "
              "program and its output is not the reference's (build: %s), so the row fails" % w["build"])
        Arbiter(workdir, backends=("python",)).build("python", src, home)  # left whole

    # 8. E10's class: both compilers refusing the 600-arm chain must fail the chain row
    if {"c99", "rust"} & set(backends):
        refusing = Arbiter(workdir, backends=backends, mutate=lambda b, s: s + "\n#error the E10 class\n" if b == "c99"
                           else (s + '\ncompile_error!("the E10 class");\n' if b == "rust" else s))
        ok, agreeing = chain_runs(refusing)
        plant("chain-600-refused-by-compilers", not ok, "with the compilers refusing the chain, it agrees on [%s] of "
              "[%s], so the chain row fails (finding 8)" % (",".join(agreeing), every))

    # 9. the summary counts each reason a claim is not held apart, and every count is its rows'
    texts = [("examples/plankton.orl", False), ("tests/fixtures/court/refuted_claim.orl", True),
             ("tests/fixtures/r8/omit.orl", True), ("tests/fixtures/r8/transitive.orl", True),
             ("tests/fixtures/r8/cycle_refusal.orl", True), ("tests/fixtures/court/unreached.orl", True)]
    runs = []
    for path, ratify in texts:
        comp, w, ref = arb.arbitrate(read(path), "rep-sum")
        runs.append((comp, w, parse_receipt(ref.receipt()), all_ratified(comp) if ratify else []))

    def summary_ok(court):
        sums = []
        for comp, w, rec, led in runs:
            p = court.panel(comp, w, rec, led)
            rows, s = p["rows"], p["summary"]
            want = {"claims": len(rows), "well_founded": sum(r["support"] == "WELL-FOUNDED" for r in rows),
                    "circular": sum(r["support"].startswith("CIRCULAR") for r in rows),
                    "unreached": sum(r["support"] == "UNREACHED" for r in rows),
                    "unsupported": sum(r["support"] == "UNSUPPORTED" for r in rows),
                    "refuted": sum(r["evaluation"].startswith("REFUTED") for r in rows),
                    "refused_evaluation": sum(r["evaluation"].endswith("(R8)") for r in rows),
                    "grounded": sum(r["grounding"] == "GROUNDED" for r in rows)}
            if any(s.get(k) != v for k, v in want.items()):
                return False
            sums.append(s)
        return sums[1]["refuted"] == 1 and sums[2]["refused_evaluation"] == 1 and sums[1] != sums[2]
    row(summary_ok(COURT), "court: the summary counts a refuted claim and an R8-withheld one apart (refuted, "
        "refused_evaluation), and every count equals its rows' on six texts (finding 9)")
    plant("summary-grounded-counts-all", not summary_ok(planted(COURT_PY, [
        ('"grounded": sum(1 for r in out if r["grounding"] == "GROUNDED"),', '"grounded": len(out),')])),
        "a summary counting every claim grounded differs from its rows, so the row fails")
    plant("summary-well-founded-counts-unsupported", not summary_ok(planted(COURT_PY, [
        ('"well_founded": sum(1 for r in out if r["support"] == "WELL-FOUNDED"),',
         '"well_founded": sum(1 for r in out if r["support"] in ("WELL-FOUNDED", "UNSUPPORTED")),')])),
        "a summary counting unsupported claims well-founded differs from its rows, so the row fails")

    # 10. a certificate's cost is not read over an evaluation R8 names
    comp_k, w_k, ref_k = arb.arbitrate(read(fixture("certificate_refused.orl")), "rep-cost")

    def cost_reading(court):
        return court.panel(comp_k, w_k, parse_receipt(ref_k.receipt()), [])["rows"][0]
    r = cost_reading(COURT)
    row(r["cost_reading"].startswith("NOT READ: evaluation 17 refused (R8)"), "court R4 over R8: a certificate whose "
        "17th evaluation refused reads NOT READ, not CHEAPER, since its line (%s) counts only the 16 finished "
        "evaluations (finding 10)" % r["cost"], r["cost_reading"])
    r = cost_reading(planted(COURT_PY, [("            if hit is not None:             # the receipt counts finished "
                                         "evaluations only (finding 10)\n", "            if False:\n")]))
    plant("cost-read-over-a-refused-evaluation", r["cost_reading"].startswith("CHEAPER"), "without the guard the "
          "withheld certificate reads %s from its finished evaluations, so the row fails" % r["cost_reading"][:7])

    # 13, 14. what orl.py court prints: the CONSTANT note, and the backends that agreed
    def constant_ok(orl=None):
        code, out = orl_cli("court", fixture("constant_claim.orl"), "--backends", first, *wd, orl=orl)
        blocks = re.split(r"\n(?=§)", out)
        b2 = [b for b in blocks if b.startswith("§2 ")]
        b3 = [b for b in blocks if b.startswith("§3 ")]
        return code == 0 and len(b2) == 1 and len(b3) == 1 and "CONSTANT" in b2[0] and "CONSTANT" not in b3[0]
    row(constant_ok(), "orl.py court prints the CONSTANT note for a claim that reads no variable, and not for one that "
        "reads the run (finding 13)")
    plant("court-prints-no-condition", not constant_ok(planted("orl.py", [('"evaluation", "condition", "theorem"',
                                                                            '"evaluation", "theorem"')])),
          "with the printed keys before the repair, the CONSTANT note is in the row and not on the screen")

    def names_ok(court=None):
        code, out = orl_cli("court", collatz, "--backends", first, *wd, court=court)
        line = next((l for l in out.splitlines() if l.startswith("integrity ")), "")
        others = [b for b in ("python", "c99", "rust") if b != first]
        return code == 0 and line == "integrity AGREED (the reference and %s)" % first and not any(
            b in line for b in others)
    row(names_ok(), "orl.py court names the backends that agreed: --backends %s reads AGREED (the reference and %s) and "
        "names no other (finding 14)" % (first, first))
    plant("integrity-names-no-backend", not names_ok(planted(COURT_PY, [
        ('        integrity = "AGREED (the reference and %s)" % ", ".join(names) if names else "AGREED"\n',
         '        integrity = "AGREED"\n')])), "an integrity of AGREED alone reads the same over one backend and "
          "three, so the row fails")

    # 17. a ledger line of the wrong shape fails closed, by the reader and by orl.py court
    shapes = [b'{"kind": "claim"}\n', b'{"kind": "theorem"}\n', b'{"kind": "claim", "claim_seal": ["x"]}\n']

    def ledger_ok(court):
        for i, body in enumerate(shapes):
            path = os.path.join(workdir, "rep-ledger-%d.jsonl" % i)
            with open(path, "wb") as fh:
                fh.write(body)
            try:
                court.read_ledger(path)
                return False
            except court.LedgerBroken as e:
                if not str(e).startswith("LEDGER-BROKEN at line 1"):
                    return False
            except Exception:
                return False
            code, out = orl_cli("court", collatz, "--ledger", path, "--backends", first, *wd, court=court)
            if code != 1 or not out.startswith("LEDGER-BROKEN at line 1"):
                return False
        return True
    row(ledger_ok(COURT), "ledger: a line that is a JSON object of the wrong shape (a claim without its seal, a "
        "theorem without its name, a seal that is a list) is refused LEDGER-BROKEN at line 1 by the reader and by "
        "'orl.py court' (exit 1, no traceback) (finding 17)")
    plant("ledger-reads-any-object", not ledger_ok(planted(COURT_PY, [(
        "        # its shape too, so that", '        e["_line"] = i\n        entries.append(e)\n        continue\n'
        "        # its shape too, so that")])), "a reader that keeps any object hands the panel a claim without its "
          "seal, so the row fails")


# ------------------------------------------------------------------ defensive hardening DH-1 to DH-3 (drafts)
LEDGER_CLAIM_A = b'{"kind": "claim", "claim_seal": "' + b"a" * 64 + b'", "note": "FIXTURE"}\n'
LEDGER_CLAIM_B = b'{"kind": "claim", "claim_seal": "' + b"b" * 64 + b'", "note": "FIXTURE"}\n'
LEDGER_THM = b'{"kind": "theorem", "name": "Nat.gcd_comm", "note": "FIXTURE"}\n'


def thm_line(name):
    return b'{"kind": "theorem", "name": ' + json.dumps(name).encode("ascii") + b', "note": "FIXTURE"}\n'


LEDGER_REFUSALS = {     # refusal: [(case, ledger bytes, the line refused)]; the guard's line in court.py, and the plant
    "no-final-newline": [("the last line without its newline", LEDGER_THM + LEDGER_CLAIM_A + LEDGER_CLAIM_B[:-1], 3),
                         ("one line without its newline", LEDGER_THM[:-1], 1)],
    "blank-line": [("a blank line between two lines", LEDGER_THM + b"\n" + LEDGER_CLAIM_A, 2),
                   ("a blank line at the end", LEDGER_THM + LEDGER_CLAIM_A + b"\n", 3),
                   ("a line of spaces", LEDGER_THM + b"   \n" + LEDGER_CLAIM_A, 2)],
    "theorem-name": [("a space in the name", thm_line("Nat gcd_comm"), 1), ("a hyphen", thm_line("gcd-comm"), 1),
                     ("a letter outside ASCII", thm_line("gcd_commé"), 1), ("an empty name", thm_line(""), 1),
                     ("a name with a trailing space", LEDGER_CLAIM_A + thm_line("Nat.gcd_comm "), 2)],
    "duplicate": [("two claim lines with one claim seal", LEDGER_CLAIM_A + LEDGER_THM + LEDGER_CLAIM_A, 3),
                  ("two theorem lines with one name", LEDGER_THM + LEDGER_CLAIM_A + LEDGER_THM, 3)],
}
LEDGER_GUARDS = {
    "no-final-newline": ('        if last and i == len(lines):\n', '        if False:\n'),
    "blank-line": ('        if not raw.strip():\n            raise LedgerBroken(i, "a blank line (a ledger has none)")\n',
                   '        if not raw.strip():\n            continue\n'),
    "theorem-name": ('            if not THEOREM_NAME.fullmatch(e["name"]):\n', '            if False:\n'),
    "duplicate": ('        if ident in seen:\n', '        if False:\n'),
}


def ledger_refused(court, path, body, line):
    """'' when the reader refuses the ledger whole, LEDGER-BROKEN at that line; else what it did."""
    with open(path, "wb") as fh:
        fh.write(body)
    try:
        got = court.read_ledger(path)
        return "read %d entries" % len(got)
    except court.LedgerBroken as e:
        return "" if str(e).startswith("LEDGER-BROKEN at line %d:" % line) else str(e)
    except Exception as e:
        return "TRACEBACK " + type(e).__name__


def ledger_rows(workdir, backends):
    """DH-1 (a draft): the ledger read whole or not at all, by the reader and by orl.py court."""
    path = os.path.join(workdir, "dh1-ledger.jsonl")
    with open(path, "wb") as fh:
        fh.write(LEDGER_THM + LEDGER_CLAIM_A + LEDGER_CLAIM_B)
    got = COURT.read_ledger(path)
    row([e["_line"] for e in got] == [1, 2, 3], "ledger: a ledger of one theorem line and two claim lines, each ending "
        "in its newline, is read whole (DH-1 control)", "%d entries" % len(got))
    first = "python" if "python" in backends else backends[0]
    collatz = os.path.join(ROOT, "examples", "collatz.orl")
    for kind, cases in LEDGER_REFUSALS.items():
        misses = [c for c, body, line in cases if ledger_refused(COURT, path, body, line)]
        c, body, line = cases[0]
        with open(path, "wb") as fh:
            fh.write(body)
        code, out = orl_cli("court", collatz, "--ledger", path, "--backends", first, "--workdir", workdir)
        cli = code == 1 and out.startswith("LEDGER-BROKEN at line %d:" % line)
        row(not misses and cli, "ledger (DH-1): %s is refused LEDGER-BROKEN at its line by the reader, never read in "
            "part (%d case(s)), and by orl.py court (exit 1, no traceback)" % (kind, len(cases)),
            "" if not misses and cli else "missed %s; orl.py court: %s %s" % (misses, code, out[:120]))
        bare = planted(COURT_PY, [LEDGER_GUARDS[kind]])
        survived = [c for c, body, line in cases if ledger_refused(bare, path, body, line)]
        plant("ledger-accepts-" + kind, bool(survived), "without its guard the reader keeps %d of %d case(s) (%s), so "
              "the row fails" % (len(survived), len(cases), "; ".join(survived[:2])))
    with open(path, "wb") as fh:
        fh.write(LEDGER_THM + LEDGER_THM.replace(b"Nat.gcd_comm", b"Nat.gcd_comm2"))
    row(len(COURT.read_ledger(path)) == 2, "ledger (DH-1): two theorem lines with different canonical names are two "
        "lines, not duplicates")

    def ratify_names(orl=None):
        """(refused, written): orl.py ratify-theorem with names the ledger refuses, each into a fresh ledger, and with a
        canonical name."""
        refused = []
        for name in ("Nat gcd_comm", "gcd-comm", "OEIS A006577: the stopping time of 27 is 111", ""):
            led = os.path.join(workdir, "dhf4-ledger.jsonl")
            if os.path.exists(led):
                os.remove(led)
            code, out = orl_cli("ratify-theorem", name, "--note", FIXTURE, "--ledger", led, orl=orl)
            refused.append(code == 1 and out.startswith("not a canonical theorem name") and not os.path.exists(led))
        led = os.path.join(workdir, "dhf4-ledger.jsonl")
        if os.path.exists(led):
            os.remove(led)
        code, out = orl_cli("ratify-theorem", "Nat.gcd_comm", "--note", FIXTURE, "--ledger", led, orl=orl)
        written = code == 0 and [e["name"] for e in COURT.read_ledger(led)] == ["Nat.gcd_comm"]
        return refused, written
    refused, written = ratify_names()
    row(all(refused) and written, "ratify-theorem (DHF-4): a name the ledger would refuse (a space, a hyphen, a prose "
        "citation, an empty name) is refused and writes nothing; a canonical name is written and read back",
        "" if all(refused) and written else "%s %s" % (refused, written))
    lax = planted("orl.py", [("    if not THEOREM_NAME.fullmatch(a.name):", "    if False:")])
    refused, _ = ratify_names(lax)
    plant("ratify-theorem-writes-any-name", not any(refused), "without the check ratify-theorem writes %d of 4 refused "
          "names into the ledger, which the reader then refuses whole, so the row fails" % refused.count(False))


def receipt_refused(fn):
    """'' when fn raises RECEIPT-BROKEN; else what it did."""
    try:
        fn()
        return "accepted"
    except COURT.ReceiptBroken:
        return ""
    except Exception as e:
        return "TRACEBACK " + type(e).__name__


def with_receipt(w, b, new):
    """A copy of witness w whose backend b's receipt record is new."""
    w2 = json.loads(json.dumps(w))
    w2["chain"]["receipts"][b] = new
    return w2


def receipt_rows(arb, workdir, backends):
    """DH-2 (a draft): receipts read by their exact grammar; each backend's bound to its run's event chain."""
    raw = read("examples/collatz.orl")
    comp, w, ref = arb.arbitrate(raw, "dh2")
    rb = ref.receipt()
    bound = COURT.bind_receipts(w)
    p = COURT.panel(comp, w, rb, [])
    lines_form = COURT.panel(comp, w, parse_receipt(rb), [])
    ok = (bound == sorted(backends) and w["chain"]["verifier_exit"] == 0 and p["summary"]["run"] == "COMPLETED"
          and p["rows"] == lines_form["rows"])
    row(ok, "court (DH-2): every backend's receipt is read by its exact grammar and bound to the head the stand-alone "
        "verifier recomputed from its trace (%s), and the reading from the receipt's bytes equals the reading from its "
        "lines" % ",".join(bound), "" if ok else str(w["chain"]["verifier"])[:300])
    b0 = sorted(backends)[0]
    rec = w["chain"]["receipts"][b0]
    text = rec["receipt"]
    claim_at = text.index("\nclaim ") + 1
    torn_bytes = rb[:rb.index(b"\nend\n") - 3]
    torn_lines = parse_receipt(rb)
    k = max(i for i, l in enumerate(torn_lines) if l.startswith("claim "))
    torn_lines[k] = " ".join(torn_lines[k].split(" ")[:4])
    misses = [m for m in (
        receipt_refused(lambda: COURT.panel(comp, w, torn_bytes, [])),
        receipt_refused(lambda: COURT.panel(comp, w, torn_lines, [])),
        receipt_refused(lambda: COURT.panel(comp, with_receipt(w, b0, dict(rec, receipt=text[:claim_at + 9])), rb,
                                            []))) if m]
    plant("receipt-torn-line", not misses, "a receipt torn mid-line (the reference's bytes, its parsed lines with its "
          "last claim line cut to four fields, and the %s receipt cut inside its first claim line) is refused "
          "RECEIPT-BROKEN, never a traceback%s" % (b0, (": " + "; ".join(misses)) if misses else ""))
    extra = text[:text.index("\n", claim_at)] + " 0" + text[text.index("\n", claim_at):]
    lines_x = parse_receipt(rb)
    lines_x[k] = lines_x[k] + " 0"
    misses = [m for m in (
        receipt_refused(lambda: COURT.panel(comp, w, lines_x, [])),
        receipt_refused(lambda: COURT.panel(comp, with_receipt(w, b0, dict(rec, receipt=extra)), rb, [])),
        receipt_refused(lambda: COURT.panel(comp, w, rb.replace(b"\nops ", b"\nops 0 "), []))) if m]
    plant("receipt-extra-field", not misses, "a claim line with an eighth number (the reference's lines and the %s "
          "receipt) and an ops line with a second field are refused RECEIPT-BROKEN%s" % (
              b0, (": " + "; ".join(misses)) if misses else ""))
    head = text.split("\ntrace-head ")[1][:64]
    forged = text.replace("\ntrace-head " + head, "\ntrace-head " + hashlib.sha256(head.encode()).hexdigest())
    w_forged = with_receipt(w, b0, dict(rec, receipt=forged))
    miss = receipt_refused(lambda: COURT.panel(comp, w_forged, rb, []))
    plant("receipt-forged-head", not miss, "the %s receipt with another well-formed trace-head is refused "
          "RECEIPT-BROKEN: its head is not the one the verifier recomputed from its trace%s" % (b0, miss and ": " + miss))
    if len(backends) > 1:
        b1 = sorted(backends)[1]
        miss = receipt_refused(lambda: COURT.panel(comp, with_receipt(w, b0, w["chain"]["receipts"][b1]), rb, []))
        miss2 = receipt_refused(lambda: COURT.panel(comp, with_receipt(w, b0, dict(w["chain"]["receipts"][b1],
                                                                                    backend=b0)), rb, []))
        plant("receipt-moved-to-another-backend", not miss and not miss2, "the %s receipt in %s's place (its record "
              "as it was, and relabelled %s) is refused RECEIPT-BROKEN: it names the backend %s%s" % (
                  b1, b0, b0, b1, (": " + miss + miss2) if miss or miss2 else ""))
    w2 = arb.arbitrate(raw, "dh2")[1]
    miss = receipt_refused(lambda: COURT.panel(comp, with_receipt(w, b0, w2["chain"]["receipts"][b0]), rb, []))
    plant("receipt-moved-to-another-run", not miss and w2["chain"]["run"] != w["chain"]["run"], "the %s receipt of "
          "the arbiter's next run of the same law (its bytes identical, its run counter one more) is refused "
          "RECEIPT-BROKEN: it names that run%s" % (b0, miss and ": " + miss))
    unbound = planted(COURT_PY, [("    bind_receipts(witness)\n    agreed =", "    agreed =")])
    plant("court-skips-receipt-binding", unbound.panel(comp, w_forged, rb, [])["summary"]["run"] == "COMPLETED",
          "without the binding the court reads the run over the forged head, so the forged-head row fails")
    if "python" in backends:
        torn_py = py_mutant(PY_RECEIPT, r'fh.write(("\n".join(lines)).encode("ascii"))')

        class Tearing(Arbiter):
            def __init__(self, wd, backends=None, **kw):
                Arbiter.__init__(self, wd, backends=("python",), mutate=torn_py)
        saved = ORL.Arbiter
        ORL.Arbiter = Tearing
        try:
            code, out = orl_cli("court", os.path.join(ROOT, "examples", "collatz.orl"), "--backends", "python",
                                "--workdir", workdir)
        finally:
            ORL.Arbiter = saved
        row(code == 1 and out.startswith("RECEIPT-BROKEN in the python receipt: its last line has no final newline"),
            "orl.py court over a Python backend whose receipt has no final newline prints RECEIPT-BROKEN and exits 1, "
            "no traceback and no reading (DH-2)", "%s %s" % (code, out[:160]))


def chain_rows(arb, workdir, backends):
    """DH-3 (a draft): the stand-alone verifier, its known answers, and each backend's own folders in each run."""
    import subprocess
    cc = run_python(os.path.join(ROOT, "src", "check_chain.py"))
    ka = run_python(os.path.join(ROOT, "src", "verify_chain.py"), "--known-answers")
    ref_heads = cc.stdout.splitlines()
    ok = (cc.returncode == 0 and len(ref_heads) == 4 and ka.returncode == 0 and ka.stdout.splitlines()[:4] == ref_heads
          and ka.stdout.splitlines()[4:] == ["KNOWN ANSWERS 4/4"])
    row(ok, "verifier (DH-3): src/verify_chain.py, run as its own process, recomputes src/check_chain.py's four "
        "reference heads (RUNTIME-SPEC section 9) as its known answers", "" if ok else " | ".join(
            ka.stdout.splitlines())[-200:])
    imp = re.compile(r"^\s*(?:import|from)\s+verify_chain\b|import_module\(\s*['\"]verify_chain", re.M)

    def importers(extra=""):
        found = [n for n in ("orl.py",) if imp.search(open(os.path.join(ROOT, n), encoding="utf-8").read() + extra)]
        for fn in sorted(os.listdir(os.path.join(ROOT, "src", "orlog"))):
            if fn.endswith(".py") and imp.search(open(os.path.join(ROOT, "src", "orlog", fn), encoding="utf-8").read()):
                found.append(fn)
        return found
    runs_it = "VERIFY_PY = os.path.join(ROOT, \"src\", \"verify_chain.py\")" in open(
        os.path.join(ROOT, "src", "orlog", "arbiter.py"), encoding="utf-8").read()
    row(not importers() and runs_it, "verifier (DH-3): nothing in orl.py or src/orlog/ imports verify_chain; the arbiter "
        "runs it by its path as a process", str(importers()))
    plant("harness-imports-the-verifier", bool(importers("\nfrom verify_chain import chain\n")), "an orl.py that "
          "imports the verifier is found by the row's scan")
    comp, w, ref = arb.arbitrate(read("examples/fall.orl"), "dh3")
    v = w["chain"]["verifier"]
    ok = (w["chain"]["verifier_exit"] == 0 and len(v) == len(backends)
          and all(x.split(" ")[:3] == ["VERIFIED", b, w["chain"]["run"]] for x, b in zip(v, backends)))
    row(ok, "verifier (DH-3): every backend's run wrote its trace, and the verifier recomputed each head from the "
        "trace's bytes and found it equal to the receipt's, in this run (%d lines VERIFIED)" % len(v),
        "" if ok else str(v)[:300])

    def witness_bytes(arbiter_cls):
        """Two runs of one arbitration (a fresh arbiter each, so one run counter): their witness files' bytes."""
        out = []
        for _ in range(2):
            w2 = arbiter_cls(workdir, backends=backends).arbitrate(read("examples/collatz.orl"), "dhf2")[1]
            out.append(json.dumps(witness_artifact(w2), indent=1, sort_keys=True, ensure_ascii=True).encode("ascii"))
        return out
    wa, wb = witness_bytes(Arbiter)
    row(wa == wb and b'"run": "' in wa, "arbiter (DHF-2): two runs of one arbitration give byte-identical witnesses: "
        "the run id is the sha256 of the law seal, the backend set and the run counter, never the random folder's "
        "name (%d bytes)" % len(wa))
    randomized = planted(ARBITER_PY, [("        run_id = self.run_id(comp.law_seal)\n",
                                       "        run_id = os.path.basename(rundir)\n")])
    wa, wb = witness_bytes(randomized.Arbiter)
    plant("run-id-random", wa != wb, "with the run folder's random name as the run id, the two witnesses differ "
          "(%d bytes and %d), so the row fails" % (len(wa), len(wb)))
    d = os.path.join(workdir, "dh3-verify")
    os.makedirs(d, exist_ok=True)
    it = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal, trace=True).run()
    trace = ("\n".join(it.trace) + "\n").encode("ascii")
    receipt = it.receipt("reference")

    def verdict(tr, rc):
        with open(os.path.join(d, "t.trace"), "wb") as fh:
            fh.write(tr)
        with open(os.path.join(d, "t.receipt"), "wb") as fh:
            fh.write(rc)
        r = subprocess.run([sys.executable, "-I", "-B", os.path.join(ROOT, "src", "verify_chain.py"), comp.law_seal,
                            "plant", "reference", "t.trace", "t.receipt"], capture_output=True, cwd=d)
        return r.returncode, r.stdout.decode("ascii", "replace").strip()
    code, out = verdict(trace, receipt)
    row(code == 0 and out.startswith("VERIFIED reference plant %d " % it.events), "verifier (DH-3): the reference's own "
        "trace and receipt for the same law verify (%d events)" % it.events, out[:120])
    mid = trace.index(b"\n", len(trace) // 2) + 1
    sp = trace.index(b" ", trace.index(b" ", trace.index(b" ", mid) + 1) + 1) + 1
    flipped = trace[:sp] + (b"0" if trace[sp:sp + 1] != b"0" else b"1") + trace[sp + 1:]
    code, out = verdict(flipped, receipt)
    plant("verifier-trace-byte-changed", code == 1 and out.startswith("BROKEN reference plant trace line"),
          "one byte of a trace line's payload changed: %s" % out[:140])
    end = trace.index(b"\n", mid)
    other = trace[:end - 64] + hashlib.sha256(trace[end - 64:end]).hexdigest().encode("ascii") + trace[end:]
    code1, out1 = verdict(other, receipt)
    forged = receipt.replace(b"\ntrace-head " + it.head.hex().encode(), b"\ntrace-head " + b"0" * 64)
    code2, out2 = verdict(trace, forged)
    plant("verifier-head-changed", code1 == 1 and code2 == 1 and "its head is not the chain" in out1
          and "is not the trace's" in out2, "a trace line's head changed (%s) and the receipt's head changed (%s)" % (
              out1[:80], out2[:80]))


# DH-5: typed ledger terminals and the certificate registry. Every registry, frozen artifact and ledger
# below is a fixture the self-test writes; none is a person's act or a real certificate.
DH5_THM, DH5_PATH = "Nat.even_six", "fix/FIX_Statement.v"
DH5_PROG = prog("§1 Let a be 6.", "§2 We claim that a is even, by the theorem \"%s\", given §1." % DH5_THM,
                "§3 We claim that a is positive, by the theorem \"Nat.pos_six\", given §2.")


def dh5_sha(b):
    return hashlib.sha256(b).hexdigest()


def dh5_registry(home, edit=None):
    """Writes a fixture registry under home (REGISTRY.json and frozen/fix-FROZEN4.txt); edit(record, root, frozen
    bytes) may change them first and returns the frozen bytes. Returns (registry path, the record as written)."""
    os.makedirs(os.path.join(home, "frozen"), exist_ok=True)
    stmt = dh5_sha(b"FIXTURE statement")
    frozen = ("# FIXTURE frozen list\n%s  %s\n" % (stmt, DH5_PATH)).encode("ascii")
    rec = {"id": "fix1", "statement_path": DH5_PATH, "anchor": "fix", "statement_sha256": stmt, "theorem": DH5_THM,
           "axioms": ["Classical_Prop.classic"],
           "checker": {"image": "FIXTURE-image", "coq": "8.20.1", "libraries": {"flocq": "4.2.1"}},
           "invocation": {"command": "python3 -B gate/gate4.py fix", "freeze_list_sha256": dh5_sha(frozen)},
           "console_sha256": dh5_sha(b"FIXTURE console")}
    root = {"trust": "FIXTURE: the self-test's own anchor", "frozen": {"fix": "frozen/fix-FROZEN4.txt"},
            "anchors": [{"folder": "fix", "variable": "MK_ANCHOR_FIX", "sha256": dh5_sha(frozen), "source": FIXTURE}]}
    if edit is not None:
        frozen = edit(rec, root, frozen)
    with open(os.path.join(home, "frozen", "fix-FROZEN4.txt"), "wb") as fh:
        fh.write(frozen)
    path = os.path.join(home, "REGISTRY.json")
    with open(path, "wb") as fh:
        fh.write(json.dumps({"format": COURT.REGISTRY_FORMAT, "root": root, "records": [rec]}, indent=1,
                            sort_keys=True).encode("ascii"))
    return path, rec


def dh5_lines(comp, cert, ground=None, claim=0, extra=None):
    """A claim line for one claim (its ground as given) and, if cert, a certificate line copied from it."""
    e = {"kind": "claim", "claim_seal": COURT.claim_seals(comp)[claim], "note": FIXTURE, "_line": 1}
    e.update(ground or {})
    out = [e]
    if cert is not None:
        c = {"kind": "certificate", "note": FIXTURE, "_line": 2}
        c.update({k: json.loads(json.dumps(cert[k])) for k in COURT.CERT_FIELDS})
        c.update(extra or {})
        out.append(c)
    return out


def dh5_ground(rec):
    return {"ground": "certificate", "certificate": [rec["statement_sha256"], rec["theorem"]]}


def dh5_rows(arb, workdir, backends):
    """DH-5: a claim line names its kind of terminal; a certificate is checked against the registry."""
    home = os.path.join(workdir, "dh5")
    comp, w, ref = arb.arbitrate(DH5_PROG, "dh5-even")
    rec_lines = parse_receipt(ref.receipt())
    reg_path, rec = dh5_registry(os.path.join(home, "good"))
    reg = COURT.read_registry(reg_path)

    def first(court, ledger, registry):
        p = court.panel(comp, w, rec_lines, ledger, registry=registry)
        r = p["rows"][0]
        return r["grounding"], r.get("grounded_by"), r.get("ground", ""), p

    g, by, words, p = first(COURT, dh5_lines(comp, rec, dh5_ground(rec)), reg)
    ok = (g == "GROUNDED" and by == "certificate" and "registry record fix1" in words and not reg["refused"]
          and p["summary"]["grounded_by"]["certificate"] == 1)
    row(ok, "court (DH-5): a claim line naming a certificate, with a certificate line equal field for field to a "
        "registry record reachable from the registry's root, grounds its claim: GROUNDED, named certificate",
        "" if ok else "%s %s %s %s" % (g, by, words, reg["refused"]))
    g, by, words, _ = first(COURT, dh5_lines(comp, None), reg)
    g2, by2, words2, _ = first(COURT, dh5_lines(comp, None, {"ground": "testimony"}), reg)
    ok = (g, by, g2, by2) == ("GROUNDED", "testimony") * 2 and "read as testimony" in words and "read as" not in words2
    row(ok, "court (DH-5): a claim line that names no ground (as every line written before DH-5) is read as testimony "
        "and its row says the kind was read; a line written as testimony is testimony",
        "" if ok else "%s | %s" % (words, words2))
    g, by, words, _ = first(COURT, dh5_lines(comp, None, {"ground": "theorem-citation", "theorem": DH5_THM}), reg)
    g2, _, words2, _ = first(COURT, dh5_lines(comp, None, {"ground": "theorem-citation", "theorem": "Nat.odd_six"}),
                             reg)
    ok = g == "GROUNDED" and by == "theorem-citation" and g2 == "UNGROUNDED" and "so it is not grounded" in words2
    row(ok, "court (DH-5): a theorem-citation of the theorem the claim cites grounds it, named theorem-citation; a "
        "citation of another theorem does not", "" if ok else "%s %s | %s %s" % (g, by, g2, words2))
    loose = planted(COURT_PY, [("    if cited != thm:\n", "    if False:\n")])
    g, _, _, _ = first(loose, dh5_lines(comp, None, {"ground": "theorem-citation", "theorem": "Nat.odd_six"}), reg)
    plant("terminal-ignores-the-cited-theorem", g == "GROUNDED", "with the check removed a citation of another "
          "theorem grounds the claim, so the row fails")
    g, _, words, _ = first(COURT, dh5_lines(comp, rec, dh5_ground(rec)), None)
    g2, _, words2, _ = first(COURT, dh5_lines(comp, None, dh5_ground(rec)), reg)
    g3, _, _, _ = first(COURT, [dict(dh5_lines(comp, rec, dh5_ground(rec))[1], _line=1)], reg)
    ok = (g, g2, g3) == ("UNGROUNDED",) * 3 and "no certificate registry" in words and "no certificate line" in words2
    row(ok, "court (DH-5): a certificate grounds nothing with no registry read, nor with no certificate line of its "
        "statement and theorem; a certificate line alone ratifies no claim", "" if ok else "%s | %s" % (words, words2))
    # the five ruled plants: each case is refused by the court, and the court without that check grounds it
    other = dh5_sha(b"FIXTURE another statement")

    def absent(r, root, frozen):
        r["theorem"], r["statement_sha256"] = "Nat.odd_seven", other
        return frozen.replace(dh5_sha(b"FIXTURE statement").encode("ascii"), other.encode("ascii"))

    def unlisted(r, root, frozen):
        frozen = frozen.replace(DH5_PATH.encode("ascii"), b"fix/OTHER.v")
        root["anchors"][0]["sha256"] = r["invocation"]["freeze_list_sha256"] = dh5_sha(frozen)
        return frozen

    def unhashed(r, root, frozen):
        return frozen + b"# a line added after the anchor was taken\n"

    def unanchored(r, root, frozen):
        r["invocation"]["freeze_list_sha256"] = other
        return frozen

    def lone(r, root, frozen):
        r["anchor"] = "nofolder"
        return frozen
    wrong = dict(rec, statement_sha256=other)
    cases = {
        "wrong-statement-hash": ([(None, dh5_lines(comp, wrong, dh5_ground(wrong)))], "a wrong statement hash",
                                 [('    same = [r for r in recs if r["statement_sha256"] == line["statement_sha256"] and '
                                   'r["theorem"] == line["theorem"]]\n',
                                   '    same = [r for r in recs if r["theorem"] == line["theorem"]]\n')]),
        "statement-absent": ([(absent, dh5_lines(comp, rec, dh5_ground(rec)))], "absent from the registry",
                             [('        return None, "the statement is absent from the registry"\n',
                               '        return recs[0]["id"], None\n')]),
        "axioms-exceed": ([(None, dh5_lines(comp, rec, dh5_ground(rec), extra={
            "axioms": rec["axioms"] + ["Extra.axiom"]}))], "exceeds the registry's",
            [('    extra = sorted(set(line["axioms"]) - set(r["axioms"]))\n', '    extra = []\n'),
             ('    if sorted(line["axioms"]) != sorted(r["axioms"]):\n', '    if False:\n')]),
        "checker-not-recorded": ([(None, dh5_lines(comp, rec, dh5_ground(rec), extra={"checker": dict(
            rec["checker"], image="FIXTURE-other-image")})), (None, dh5_lines(comp, rec, dh5_ground(rec), extra={
                "checker": dict(rec["checker"], libraries={"flocq": "4.1.0"})}))], "checker identity",
            [('    if line["checker"] != r["checker"]:\n', '    if False:\n')]),
        "invocation-not-recorded": ([(None, dh5_lines(comp, rec, dh5_ground(rec), extra={"invocation": dict(
            rec["invocation"], command="python3 -B gate/gate4.py other")}))], "invocation is not the recorded one",
            [('    if line["invocation"] != r["invocation"]:\n', '    if False:\n')]),
        "console-not-recorded": ([(None, dh5_lines(comp, rec, dh5_ground(rec), extra={"console_sha256": other}))],
                                 "console sha256 is not the recorded one",
                                 [('    if line["console_sha256"] != r["console_sha256"]:\n', '    if False:\n')]),
        "record-unreachable": ([(unlisted, None), (unhashed, dh5_lines(comp, rec, dh5_ground(rec))),
                                (unanchored, None), (lone, None)], "not reachable from the root",
                               [('    if r["id"] in registry["refused"]:\n', '    if False:\n')]),
    }
    for name, (subs, why, edits) in cases.items():
        refused, granted = [], []
        bare = planted(COURT_PY, edits)
        for j, (edit, ledger) in enumerate(subs):
            path, r = dh5_registry(os.path.join(home, "%s-%d" % (name, j)), edit)
            if ledger is None:          # the line copies the edited record: only the registry's root refuses it
                ledger = dh5_lines(comp, r, dh5_ground(r))
            g, _, words, _ = first(COURT, ledger, COURT.read_registry(path))
            refused.append(g == "UNGROUNDED" and why in words)
            g, _, _, _ = first(bare, ledger, bare.read_registry(path))
            granted.append(g == "GROUNDED")
        row(all(refused), "court (DH-5): %s is refused (%d case(s)): the certificate grounds nothing and the row says "
            "why ('%s')" % (name, len(subs), why), "" if all(refused) else str(refused))
        plant("certificate-accepts-" + name, all(granted), "without its check the court grounds %d of %d case(s), so "
              "the row fails" % (granted.count(True), len(granted)))
    # the reading of a grounded claim whose premise rests on another kind
    led = dh5_lines(comp, rec, dh5_ground(rec)) + [{"kind": "claim", "claim_seal": COURT.claim_seals(comp)[1],
                                                    "note": FIXTURE, "_line": 3, "ground": "testimony"}]
    p = COURT.panel(comp, w, rec_lines, led, registry=reg)
    r2 = p["rows"][1]
    ok = (r2["grounding"], r2.get("grounded_by"), r2.get("ground_premises")) == ("GROUNDED", "testimony", "certificate")
    row(ok, "court (DH-5): a GROUNDED claim names its own kind, and the kinds its premises rest on apart (§3: testimony; "
        "its premise §2: certificate)", "" if ok else json.dumps(r2)[:200])
    # shapes: the ledger and the registry, each read whole or not at all
    path = os.path.join(home, "dh5-ledger.jsonl")
    seal = COURT.claim_seals(comp)[0]
    cert_line = json.dumps(dict({k: rec[k] for k in COURT.CERT_FIELDS}, kind="certificate", note="FIXTURE"),
                           sort_keys=True).encode("ascii") + b"\n"
    claim_line = lambda **g: json.dumps(dict(g, kind="claim", claim_seal=seal, note="FIXTURE"),
                                        sort_keys=True).encode("ascii") + b"\n"
    bad = [("a ground none of the three", claim_line(ground="oath"), 1),
           ("a certificate ground without its pair", claim_line(ground="certificate"), 1),
           ("a citation naming no canonical theorem", claim_line(ground="theorem-citation", theorem="Nat even"), 1),
           ("testimony naming a theorem", claim_line(ground="testimony", theorem=DH5_THM), 1),
           ("a certificate line with a short statement hash", cert_line.replace(rec["statement_sha256"].encode(), b"ab"),
            1),
           ("a certificate line with no checker", json.dumps(dict({k: rec[k] for k in COURT.CERT_FIELDS if k !=
                                                                    "checker"}, kind="certificate")).encode() + b"\n", 1),
           ("a ground written as null", claim_line(ground=None), 1),
           ("a theorem-citation naming a certificate", claim_line(ground="theorem-citation", theorem=DH5_THM,
                                                                  certificate=[rec["statement_sha256"], DH5_THM]), 1),
           ("a certificate ground naming a theorem outside its pair",
            claim_line(ground="certificate", certificate=[rec["statement_sha256"], DH5_THM], theorem=DH5_THM), 1),
           ("two certificate lines of one statement and theorem", cert_line + cert_line, 2)]
    misses = [c for c, body, line in bad if ledger_refused(COURT, path, body, line)]
    with open(path, "wb") as fh:
        fh.write(claim_line(ground="certificate", certificate=[rec["statement_sha256"], DH5_THM]) + cert_line)
    whole = [e["kind"] for e in COURT.read_ledger(path)] == ["claim", "certificate"]
    row(not misses and whole, "ledger (DH-5): a claim line's ground and a certificate line have their shapes or the "
        "ledger is refused LEDGER-BROKEN at the line (%d cases); a well-formed pair is read" % len(bad),
        "" if not misses and whole else "missed %s; read %s" % (misses, whole))
    lax = planted(COURT_PY, [("    why = ground_shape(e)\n", "    why = None\n"),
                             ("            why = certificate_shape(e)\n            if why:\n                raise "
                              "LedgerBroken(i, \"a certificate line: \" + why)\n", "            pass\n")])
    kept = [c for c, body, line in bad if ledger_refused(lax, path, body, line)]
    plant("ledger-accepts-any-ground", len(kept) >= len(bad) - 1, "without the shape checks the reader keeps %d of %d "
          "cases (the duplicate stays refused by identity), so the row fails" % (len(kept), len(bad)))
    broken = os.path.join(home, "broken", "REGISTRY.json")
    os.makedirs(os.path.dirname(broken), exist_ok=True)
    reg_cases = [b'{"format": "orlog-certificate-registry-1", "root": {', b'[]',
                 json.dumps({"format": "other", "root": {}, "records": []}).encode(),
                 open(reg_path, "rb").read().replace(b'"MK_ANCHOR_FIX"', b'""'),
                 open(reg_path, "rb").read().replace(b'"frozen/fix-FROZEN4.txt"', b'"frozen/fix-FROZEN4.txt\\u0000"'),
                 open(reg_path, "rb").read().replace(b'"fix/FIX_Statement.v"', b'"fix/FIX\\ud800_Statement.v"')]

    def reg_missed(court):
        """The registry cases a reader does not refuse REGISTRY-BROKEN (read, or a traceback)."""
        missed = []
        for j, body in enumerate(reg_cases):
            with open(broken, "wb") as fh:
                fh.write(body)
            try:
                court.read_registry(broken)
                missed.append(j)
            except court.RegistryBroken:
                pass
            except Exception as e:
                missed.append("%d TRACEBACK %s" % (j, type(e).__name__))
        return missed
    misses = reg_missed(COURT)
    first_b = "python" if "python" in backends else backends[0]
    cli = []
    for j in (0, 4, 5):                 # the torn registry, the NUL and the lone surrogate
        with open(broken, "wb") as fh:
            fh.write(reg_cases[j])
        code, out = orl_cli("court", os.path.join(ROOT, "examples", "collatz.orl"), "--registry", broken, "--ledger",
                            os.path.join(home, "none.jsonl"), "--backends", first_b, "--workdir", workdir)
        cli.append(code == 1 and out.startswith("REGISTRY-BROKEN"))
    ok = not misses and all(cli)
    row(ok, "registry (DH-5): a registry torn, not an object, of another format, with an empty anchor variable, a "
        "frozen path holding a NUL or a statement path that is not UTF-8 text is refused REGISTRY-BROKEN whole by the "
        "reader, and the torn, NUL and surrogate ones by orl.py court too (exit 1, no traceback)",
        "" if ok else "%s | %s" % (misses, cli))
    open_reader = planted(COURT_PY, [('        raise RegistryBroken("%s: %s" % (type(err).__name__, err))\n',
                                      '        return None\n')])
    with open(broken, "wb") as fh:
        fh.write(reg_cases[0])
    try:
        read_open = open_reader.read_registry(broken) is None
    except open_reader.RegistryBroken:
        read_open = False
    plant("registry-torn-read-as-none", read_open, "a reader that reads a torn registry as no registry refuses "
          "nothing, so the row fails")
    any_text = planted(COURT_PY, [("def _path_text(x):\n",
                                   "def _path_text(x):\n    return isinstance(x, str) and x != ''\n")])
    plant("registry-reads-any-path-text", len(reg_missed(any_text)) == 2, "a reader that takes any text for a path "
          "raises on the NUL and the lone surrogate (a traceback, not REGISTRY-BROKEN), so the row fails")
    # a JSON object naming one member twice: json.loads alone keeps the last value, here a well-formed one
    twice_ledger = claim_line(ground="testimony").replace(b'"ground": "testimony"',
                                                         b'"ground": "oath", "ground": "testimony"')
    twice_reg = open(reg_path, "rb").read().replace(b'"anchor": "fix"', b'"anchor": "nofolder", "anchor": "fix"')

    def both_refused(court, led_body, reg_body):
        """(ledger refused at line 1, registry refused) for a ledger and a registry, each read by court's readers."""
        led_ok = ledger_refused(court, path, led_body, 1) == ""
        with open(broken, "wb") as fh:
            fh.write(reg_body)
        try:
            court.read_registry(broken)
            reg_ok = False
        except court.RegistryBroken:
            reg_ok = True
        except Exception:
            reg_ok = False
        return led_ok, reg_ok
    led_ok, reg_ok = both_refused(COURT, twice_ledger, twice_reg)
    row(led_ok and reg_ok, "ledger and registry (DH-5): a JSON object naming one member twice (a claim line's ground, "
        "a record's anchor) is refused whole, LEDGER-BROKEN or REGISTRY-BROKEN, where json.loads alone keeps the last",
        "" if led_ok and reg_ok else "%s %s" % (led_ok, reg_ok))
    last_wins = planted(COURT_PY, [('            raise ValueError("a member named twice: %r" % k)\n',
                                    '            pass\n')])
    plant("json-keeps-the-last-member", both_refused(last_wins, twice_ledger, twice_reg) == (False, False),
          "a reader that keeps the last of a name given twice reads both, so the row fails")
    # a text nested past the parser's depth: json.loads raises RecursionError, which is not a ValueError
    deep = b"[" * 200000
    led_ok, reg_ok = both_refused(COURT, deep + b"\n", deep)
    row(led_ok and reg_ok, "ledger and registry (DH-5): a JSON text nested past the parser's depth is refused whole, "
        "LEDGER-BROKEN or REGISTRY-BROKEN, not a traceback", "" if led_ok and reg_ok else "%s %s" % (led_ok, reg_ok))
    shallow = planted(COURT_PY, [('    except RecursionError:\n        raise RegistryBroken("nested past the reader\'s '
                                  'depth")\n', ''),
                                 ('        except RecursionError:\n            raise LedgerBroken(i, "nested past the '
                                  'reader\'s depth")\n', '')])
    plant("readers-crash-on-deep-nesting", both_refused(shallow, deep + b"\n", deep) == (False, False), "readers "
          "that do not catch RecursionError raise a traceback on both, so the row fails")
    # end to end: a person's acts through orl.py, then orl.py court reads the claim GROUNDED by its certificate
    src = os.path.join(home, "even.orl")
    with open(src, "wb") as fh:
        fh.write(DH5_PROG)
    led = os.path.join(home, "e2e.jsonl")
    if os.path.exists(led):
        os.remove(led)
    c1, o1 = orl_cli("ratify-certificate", "--record", "fix1", "--note", FIXTURE, "--registry", reg_path,
                     "--ledger", led)
    c2, o2 = orl_cli("ratify", src, "--claim", "§2", "--note", FIXTURE, "--ground", "certificate", "--certificate",
                     "%s:%s" % (rec["statement_sha256"], DH5_THM), "--ledger", led)
    c3, o3 = orl_cli("ratify", src, "--claim", "§3", "--note", FIXTURE, "--ground", "certificate", "--ledger", led)
    art = os.path.join(home, "e2e-court.json")

    def court_names_registry(orl=None):
        """orl.py court on the e2e ledger with --json: (exit, output, its artifact names the registry's sha256)."""
        if os.path.exists(art):
            os.remove(art)
        code, out = orl_cli("court", src, "--ledger", led, "--registry", reg_path, "--backends", first_b, "--workdir",
                            workdir, "--json", art, orl=orl)
        if not os.path.exists(art):
            return code, out, False
        with open(art, "rb") as fh:
            prov = json.loads(fh.read().decode("ascii"))["provenance"]
        with open(reg_path, "rb") as fh:
            return code, out, prov.get("registry_sha256") == dh5_sha(fh.read())
    c4, o4, named = court_names_registry()
    lines = [ln.strip() for ln in o4.split("\n")]
    ok = ((c1, c2, c3) == (0, 0, 1) and "nothing written" in o3 and c4 == 0 and "grounded_by   certificate" in lines
          and len(COURT.read_ledger(led)) == 2 and named)
    row(ok, "orl.py (DH-5): ratify-certificate copies a registry record into the ledger, ratify --ground certificate "
        "names it, a ground the ledger would refuse writes nothing, and orl.py court reads §2 GROUNDED by certificate, "
        "its artifact naming the registry read by its sha256",
        "" if ok else "%s %s %s %s %s | %s" % (c1, c2, c3, c4, named, o4[-300:]))
    _, _, named = court_names_registry(planted("orl.py", [("court_artifact(comp, p, registry)",
                                                          "court_artifact(comp, p)")]))
    plant("artifact-names-no-registry", not named, "an artifact written without the registry names none, so the row "
          "fails")
    lax_orl = planted("orl.py", [("    why = ground_shape(entry)", "    why = None")])
    led2 = os.path.join(home, "e2e-lax.jsonl")
    if os.path.exists(led2):
        os.remove(led2)
    c5, _ = orl_cli("ratify", src, "--claim", "§3", "--note", FIXTURE, "--ground", "certificate", "--ledger", led2,
                    orl=lax_orl)
    try:
        COURT.read_ledger(led2)
        broke = False
    except COURT.LedgerBroken:
        broke = True
    plant("ratify-writes-any-ground", c5 == 0 and broke, "without the check ratify writes a ground the ledger then "
          "refuses whole (LEDGER-BROKEN), so the row fails")

    # a ratification reads the ledger first: a second line of one identity, or a line onto a torn ledger, would leave
    # a ledger the court refuses whole
    def second_writes(orl=None):
        """orl.py's three ratify commands, each twice into one fresh ledger, then each once onto a torn ledger:
        (their exit codes, the first ledger reads with 3 lines, the torn ledger's bytes unchanged)."""
        led3 = os.path.join(home, "e2e-twice.jsonl")
        if os.path.exists(led3):
            os.remove(led3)
        codes = []
        cmds = (("ratify-certificate", "--record", "fix1", "--registry", reg_path), ("ratify", src, "--claim", "§2"),
                ("ratify-theorem", DH5_THM))
        for args in cmds:
            for _ in range(2):
                codes.append(orl_cli(*(args + ("--note", FIXTURE, "--ledger", led3)), orl=orl)[0])
        try:
            reads = len(COURT.read_ledger(led3)) == 3
        except COURT.LedgerBroken:
            reads = False
        torn = os.path.join(home, "e2e-torn.jsonl")
        with open(torn, "wb") as fh:
            fh.write(b'{"kind": "theorem"')
        for args in cmds:
            codes.append(orl_cli(*(args + ("--note", FIXTURE, "--ledger", torn)), orl=orl)[0])
        with open(torn, "rb") as fh:
            kept = fh.read() == b'{"kind": "theorem"'
        return codes, reads, kept
    codes, reads, kept = second_writes()
    ok = codes == [0, 1, 0, 1, 0, 1, 1, 1, 1] and reads and kept
    row(ok, "orl.py (DH-5): ratify-certificate, ratify and ratify-theorem read the ledger before they write: a second "
        "line of one identity (a certificate's statement and theorem, a claim's seal, a theorem's name) and a line "
        "onto a torn ledger, from each of the three, write nothing, and the ledger still reads",
        "" if ok else "%s %s %s" % (codes, reads, kept))
    unread = planted("orl.py", [("def ledger_admits(path, entry):\n",
                                 "def ledger_admits(path, entry):\n    return None\n")])
    codes, reads, kept = second_writes(unread)
    plant("ratify-writes-unread", not reads and not kept, "without the read each second line is written, the ledger "
          "is then refused whole (LEDGER-BROKEN) and the torn ledger is written onto, so the row fails")


# ------------------------------------------------------------------ DH-6: the backward slice (R10)
# M1 to M4: slice.py without one part of the relation (design note v2 section 3), each in a copy made in memory, and
# the program whose row it must fail
DH6_MUTANTS = {
    "M1-no-control-dependence": ("S3-control", [("        self.deps[n] |= ctrl\n        if op == \"if\":\n",
                                                 "        if op == \"if\":\n")]),
    "M2-no-weak-list-update": ("S9-list", [("                if weak:\n", "                if False:\n")]),
    "M3-no-procedure-summary": ("S8-procedure", [("            for loc in sorted(self.mod.get(g, ()), key=repr):\n",
                                                  "            for loc in ():\n")]),
    "M4-no-loop-fixed-point": ("S10-loop", [("            if not changed:\n                break\n        self.cache",
                                             "            break\n        self.cache")]),
}
# S6 and S7: a lowering the slicer cannot read, in a copy of lower.py made in memory
DH6_S6 = [('            self.emit("claim", s.id, cid, t, snap, ref)\n',
           '            self.emit("mystery", t)\n            self.emit("claim", s.id, cid, t, snap, ref)\n')]
DH6_S7 = [('            t = self.expr(cid, s.cond)\n            ref = s.ref.id if',
           '            self.expr(cid, s.cond)\n            t = self.temp("bool")\n            ref = s.ref.id if')]


def dh6_run(arb, name, text):
    comp, w, ref = arb.arbitrate(text, "dh6-" + name)
    return comp, w, parse_receipt(ref.receipt()), all_ratified(comp)


def dh6_rows_of(run, slice_fn=None):
    """The shipped court's rows over one run (every claim's seal ratified), by clause. slice_fn replaces the slicer
    the court calls (a plant): the panel imports slice_claims from orlog.slice when it reads, as under orl.py."""
    comp, w, rec, led = run
    saved = SLICE.slice_claims
    if slice_fn is not None:
        SLICE.slice_claims = slice_fn
    try:
        p = COURT.panel(comp, w, rec, led)
    finally:
        SLICE.slice_claims = saved
    return p, {r["clause"]: r for r in p["rows"]}


def dh6_undeclared(r, names):
    """The row reads held, a RESOLVED slice, UNDECLARED-DEPENDENCY naming each clause of names, and UNGROUNDED."""
    u = r.get("undeclared", "")
    return (r["evaluation"].startswith("true in") and r["slice"] == "RESOLVED" and u.startswith(
        "UNDECLARED-DEPENDENCY") and all(n + " (" in u for n in names) and r["grounding"] == "UNGROUNDED")


def dh6_rows(arb, workdir, backends):
    """DH-6 (a): R10 reads each claim's backward slice; an undeclared constant or rule definition withholds
    GROUNDED, and a slice the slicer cannot compute is UNRESOLVED and never GROUNDED."""
    runs, declared = {}, {}
    for name, lines, k, names, given in DH6.PROGRAMS:
        runs[name] = dh6_run(arb, name, DH6.text(lines))
        declared[name] = dh6_run(arb, name + "-n1", DH6.text(lines, given))
        _, rows = dh6_rows_of(runs[name])
        ok = dh6_undeclared(rows[k], names)
        row(ok, "court R10 (DH-6 %s): with its seal ratified, %s reads UNDECLARED-DEPENDENCY naming %s and "
            "UNGROUNDED" % (name.split("-")[0], k, " and ".join(names)),
            "" if ok else json.dumps({x: rows[k].get(x) for x in ("evaluation", "slice", "undeclared", "grounding")}))
    _, rows = dh6_rows_of(dh6_run(arb, "S5-premise", DH6.text(DH6.S5)))
    ok = (dh6_undeclared(rows["§3"], ["§1"]) and rows["§4"]["undeclared"] == "none"
          and rows["§4"]["support"] == "WELL-FOUNDED" and rows["§4"]["grounding"] == "UNGROUNDED")
    row(ok, "court R10 (DH-6 S5): a premise's undeclared constant is named where it enters (§3), and the claim "
        "resting on it, its own slice covered by the premise's, reads nothing undeclared and is not GROUNDED",
        "" if ok else json.dumps({x: (rows[x].get("undeclared"), rows[x]["grounding"]) for x in ("§3", "§4")}))
    # N1: each program with its constant named by given (a declared leaf, DS-2 (a)), or covered by a premise (S5)
    got = {}
    for name, lines, k, names, given in DH6.PROGRAMS:
        r = dh6_rows_of(declared[name])[1][k]
        got[name] = (r.get("undeclared"), r["grounding"], r.get("declared_leaves", ""))
    rows5 = dh6_rows_of(dh6_run(arb, "S5-premise-n1", DH6.text(DH6.S5, ", given §1")))[1]
    got["S5-premise"] = (rows5["§4"].get("undeclared"), rows5["§4"]["grounding"], rows5["§3"]["grounding"])
    ok = (all(v[0] == "none" and v[1] == "GROUNDED" for v in got.values())
          and all(v[2].startswith("rests on §1") for n, v in got.items() if n != "S5-premise")
          and got["S5-premise"][2] == "GROUNDED")
    row(ok, "court R10 (DH-6 N1): each program with its constant named by given (a declared leaf, DS-2 (a)), or "
        "covered by a grounded premise, reads nothing undeclared and GROUNDED (%d programs): a slicer that always "
        "flags fails here" % len(got), "" if ok else json.dumps(got))
    # S6, S7: what the slicer cannot analyse is UNRESOLVED and never GROUNDED, on a fully declared program
    for sname, edits, why in (("S6", DH6_S6, "an operation kind outside the slicer's table"),
                              ("S7", DH6_S7, "where no definition reaches it")):
        low = planted("src/orlog/lower.py", edits)
        _, rows = dh6_rows_of(declared["S1-assignment"], functools.partial(SLICE.slice_claims, lower_mod=low))
        r = rows["§4"]
        ok = (r["slice"].startswith("UNRESOLVED") and why in r["slice"] and r["grounding"] == "UNGROUNDED"
              and r["evaluation"].startswith("true in"))
        row(ok, "court R10 (DH-6 %s): a lowering %s (a copy made in memory) reads UNRESOLVED (%s) and is never "
            "GROUNDED" % (sname, "with an operation the slicer does not know" if sname == "S6" else
                          "that reads a temporary no definition reaches", why), "" if ok else r["slice"])
    # M1 to M4: each mutant of slice.py fails the row of the part of the relation it drops
    for mname, (target, edits) in DH6_MUTANTS.items():
        mutant = planted("src/orlog/slice.py", edits)
        name, lines, k, names, given = next(x for x in DH6.PROGRAMS if x[0] == target)
        _, rows = dh6_rows_of(runs[target], mutant.slice_claims)
        plant("slice-" + mname, not dh6_undeclared(rows[k], names), "under the mutant %s reads %s, so the %s row "
              "fails" % (k, rows[k].get("undeclared"), target.split("-")[0]))
    # DOCTRINE T12's own case: plankton's §6 rests on two constants nothing names
    plank = read("examples/plankton.orl")
    plank_run = dh6_run(arb, "plankton", plank)
    _, rows = dh6_rows_of(plank_run)
    ok = dh6_undeclared(rows["§6"], ["§1", "§2"]) and rows["§6"]["reaches"] == "§1, §2, §6"
    row(ok, "court R10 (DH-6, DOCTRINE T12): plankton's §6, its seal ratified, reaches §1, §2 and §6, reads "
        "UNDECLARED-DEPENDENCY on §1 and §2 (two constants nothing names) and UNGROUNDED",
        "" if ok else "%s / %s" % (rows["§6"].get("reaches"), rows["§6"].get("undeclared")))
    # DS-2 (a): a premise may name a definition; any other clause is still PREMISE-TARGET
    named = compile_bytes(prog("§1 Let k be 7.", "§2 Define twice as k times 2.", "§3 Increase k by 1.",
                               "§4 We claim that twice equals 16, given §1, §2 and §3."))
    other = compile_bytes(prog("§1 Say 1.", "§2 We claim that true, given §1."))
    ok = named.ok and not other.ok and other.error.code == "PREMISE-TARGET"
    row(ok, "sema (DH-6, DS-2 (a)): a premise may name a Let, a rule definition or a Change, and one naming a Say is "
        "refused PREMISE-TARGET", "" if ok else "%s %s" % (named.error, other.error))
    # orl.py court, at panel's shipped default: both graphs (the declared one first) and R10 withholding GROUNDED
    first = backends[0]
    wd = ("--workdir", os.path.join(workdir, "dh6-cli"))
    src = os.path.join(workdir, "dh6-plankton.orl")
    led = os.path.join(workdir, "dh6-plankton-ledger.jsonl")
    with open(src, "wb") as fh:
        fh.write(plank)
    with open(led, "wb") as fh:
        for s in COURT.claim_seals(plank_run[0]).values():
            fh.write(('{"kind": "claim", "claim_seal": "%s", "note": "FIXTURE"}\n' % s).encode("ascii"))

    def cli(court=None):
        code, out = orl_cli("court", src, "--ledger", led, "--backends", first, *wd, court=court)
        lines = out.splitlines()
        heads = ("graph declared (premises, as written)", "graph slice (what each condition can depend on, R10)")
        pos = [lines.index(x) if x in lines else -1 for x in heads]
        graphs = (code == 0 and -1 < pos[0] < pos[1] and "    §3 -> §4" in lines and "    §6 -> §1, §2, §6" in lines
                  and any(x.startswith("    undeclared    UNDECLARED-DEPENDENCY: §1 (a constant), §2 (a constant)")
                          for x in lines))
        return graphs, out.count("    grounding     GROUNDED\n"), out
    graphs, grounded, out = cli()
    ok = graphs and grounded == 0
    row(ok, "orl.py court (DH-6): over plankton with every seal ratified, it prints both graphs, the declared one "
        "first, and §6's two undeclared constants, and grounds no claim (R10 at panel's shipped default)",
        "" if ok else "%d grounded; %s" % (grounded, out[-600:]))
    off = planted("src/orlog/court.py", [("ledger=(), r8=True, registry=None, r10=True):",
                                         "ledger=(), r8=True, registry=None, r10=False):")])
    plant("r10-default-off", cli(off)[1] > 0, "with R10 off at panel's default orl.py court grounds %d of plankton's "
          "ratified claims, so the row fails" % cli(off)[1])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--backends", default="python,c99,rust")
    a = ap.parse_args()
    backends = tuple(a.backends.split(","))
    workdir = os.path.join(ROOT, "build", "selftest")
    os.makedirs(workdir, exist_ok=True)
    arb = Arbiter(workdir, backends=backends)
    door_rows()
    seal_rows()
    spelling_rows()
    compile_refusal_rows()
    spec_rows()
    order_rows()
    firewall_rows()
    codegen_rows()
    corpus_rows(arb)
    runtime_refusal_rows(arb)
    scale_rows(arb, workdir, backends)
    court_rows(arb, workdir)
    redteam_rows(arb)
    redteam_v2_rows(arb, workdir, backends)
    e18_e22_rows(workdir)
    honesty_rows(workdir, backends)
    fpenv_rows(workdir, backends)
    isolation_rows(backends)
    independence_rows(workdir, backends)
    compat_rows()
    r8_rows(arb)
    reporting_rows(arb, workdir, backends)
    e21_rows(arb, backends)
    law_plants(arb)
    backend_plants(workdir, backends)
    program_rows(workdir, backends)
    reference_dissent_plant(workdir, backends)
    ledger_rows(workdir, backends)
    dh5_rows(arb, workdir, backends)
    dh6_rows(arb, workdir, backends)
    receipt_rows(arb, workdir, backends)
    chain_rows(arb, workdir, backends)
    passed = sum(1 for ok, _ in ROWS if ok)
    print("ORLOG SELFTEST %d/%d  (backends: %s)" % (passed, len(ROWS), ",".join(backends)))
    return 0 if passed == len(ROWS) else 1


if __name__ == "__main__":
    sys.exit(main())

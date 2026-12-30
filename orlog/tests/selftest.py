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
import io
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
from orlog import interp as INTERP  # noqa: E402
from orlog import numeric_ref as N  # noqa: E402
from orlog import seal as SEAL  # noqa: E402
from orlog import sema as SEMA  # noqa: E402
from orlog import slice as SLICE  # noqa: E402
from orlog import front as FRONT  # noqa: E402
from orlog import syntax as SYNTAX  # noqa: E402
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
# (name, the file's bytes, what must be said: a door event's rule, line and column, or a part of the refusal's text; a
# list is all that may be said)
PLACES = [
    ("a byte that is not UTF-8, behind a byte-order mark", b"\xef\xbb\xbfNote: ab\xff\n", ("BYTES-NOT-UTF8", 0, 12)),
    ("a bidi control behind a decomposed letter", "Note: cafe\u0301 \u202e.\n".encode("utf-8"),
     ("BIDI-CONTROL", 1, 13)),
    ("a trailing blank behind a sign that is read as two characters", "§1 Say 1 ≤ 2. \n".encode("utf-8"),
     ("R-TRAILING-SPACE", 1, 14)),
    ("a missing final line end behind blank lines", b"\n\n\xc2\xa71 Say 1.", ("R-FINAL-NEWLINE", 3, 0)),
    ("the first line that ends at a lone CR", b"Title: Pay\nNote: old rate\r\xc2\xa71 Say 1.\r\xc2\xa72 Say 2.\n",
     ("R-CR", 2, 15)),
    ("a blank in front of a refused sign", "§1 Say 1. \u200b\n".encode("utf-8"), [("INVISIBLE-CHAR", 1, 11)]),
    ("a last line of one blank", b"\xc2\xa71 Say 1.\n ", [("R-TRAILING-SPACE", 2, 1), ("R-TRAILING-BLANK", 0, 0)]),
    ("an undeclared name behind blank lines", b"\n\n\xc2\xa71 Say 1.\n\xc2\xa72 Say x.\n", "line 4 of the file"),
]
PLACE_PLANTS = [
    ("door-byte-behind-the-mark", "src/orlog/canon.py", [("off = len(raw) - len(data)", "off = 0")]),
    ("door-composes-before-it-looks", "src/orlog/canon.py", [(
        "    for kind, seg, start in segs:\n        first = len(res)\n",
        "    for kind, seg, start in segs:\n        first = len(res)\n"
        "        seg = unicodedata.normalize(\"NFC\", seg) if kind == \"free\" else seg\n")]),
    ("door-counts-in-the-repaired-line", "src/orlog/canon.py", [("len(line.rstrip(BLANKS)) + 1", "len(t) + 1")]),
    ("door-hides-where-a-lone-CR-is", "src/orlog/canon.py", [('"R-CR", cr_at[0], cr_at[1],', '"R-CR", 0, 0,')]),
    ("door-names-the-last-lone-CR", "src/orlog/canon.py", [("cr_at = cr_at or (", "cr_at = (")]),
    ("door-trims-what-a-refused-sign-follows", "src/orlog/canon.py", [
        ("    if t != s and c.refused == refused_before:", "    if t != s:")]),
    ("door-adds-a-line-end-that-is-there", "src/orlog/canon.py", [(" and out_lines and not trail:",
                                                                   " and out_lines:")]),
    ("door-forgets-the-blank-lines", "src/orlog/canon.py", [("    c.lead = lead\n", "")]),
    ("refusal-counts-from-the-first-clause", "src/orlog/front.py", [("if self.canon.lead:", "if False:")]),
]


def misplaced(raw, want, front=None):
    """None when the text's door events or its refusal say `want`, else what they say."""
    comp = (front or FRONT).compile_bytes(raw)
    if isinstance(want, str):
        return None if comp.error is not None and want in comp.error.msg else str(comp.error)
    got = [(e["rule"], e["line"], e["col"]) for e in comp.canon.events]
    return None if got == want or want in got else str(got)


NESTED = "§1 Say “Use “followed by” to join”.\n§2 Say “The word “is” is short”.\n".encode("utf-8")


# Unicode's Default_Ignorable_Code_Point (they show nothing of their own), then every blank but U+0020
UNSEEN = ("00AD 034F 061C 115F-1160 17B4-17B5 180B-180F 200B-200F 202A-202E 2060-206F 3164 FE00-FE0F FEFF FFA0 "
          "FFF0-FFF8 1BCA0-1BCA3 1D173-1D17A E0000-E0FFF 00A0 1680 2000-200A 202F 205F 2800 3000")
UNSEEN_SAID = {"BIDI-CONTROL": 12, "INVISIBLE-CHAR": 128, "JOINER-IN-LITERAL": 2, "INVISIBLE-IN-LITERAL": 4032,
               "SPACE-IN-LITERAL": 17, "LITERAL-NOT-NFC": 2}       # U+2000 and U+2001, which NFC writes otherwise


def unseen_said(door):
    """{a rule: how many of UNSEEN the door says it of inside a text}, and the neighbours it says it is unseen of."""
    ranges = [[int(x, 16) for x in r.split("-")] for r in UNSEEN.split(" ")]
    every = {cp for r in ranges for cp in range(r[0], r[-1] + 1)}
    said = {}
    for cp in sorted(every | {cp for r in ranges for cp in (r[0] - 1, r[-1] + 1)}):
        for e in door.canonicalize(("§1 Say \"a%sb\".\n" % chr(cp)).encode("utf-8")).events:
            if cp in every or e["rule"].endswith("-IN-LITERAL"):
                said[e["rule"]] = said.get(e["rule"], 0) + 1
    return said


def refusal_reads(mod, n):
    """How often the door goes through its whole list of events for a text of n lines, each with two repairs."""
    class Watched(mod.Canon):
        reads = 0

        @property
        def refusals(self):
            Watched.reads += 1
            return super().refusals
    saved, mod.Canon = mod.Canon, Watched
    try:
        mod.canonicalize("".join("§%d Say “a”.\n" % k for k in range(1, n + 1)).encode("utf-8"))
    finally:
        mod.Canon = saved
    return Watched.reads


def door_table(spec):
    """SPEC section 12's typographic table as (its characters by code point, what it says of any other of category Cf,
    of any other that is not ASCII), each a triple: in code, in a text literal, in a Note or a Title. A cell is read as
    ("REFUSE", code), ("NOTE", code), ("READ", what the character is read as) or None where it is kept."""
    def cell(text):
        said = re.findall("`([^`]+)`", text)
        if text.startswith("kept"):
            return ("NOTE", said[0]) if said else None
        if text == "a blank":
            return "READ", " "
        return ("REFUSE", said[0]) if said[0].isupper() else ("READ", said[0])
    at, others = {}, {}
    for line in spec.split("**The typographic table**")[1].split("\n|---|---|---|---|\n")[1].split("\n\n")[0].split("\n"):
        name, *cells = [x.strip() for x in line.strip("|").split(" | ")]
        cells = tuple(cell(x) for x in cells)
        if name.startswith("every other"):
            others["Cf" if "Cf" in name else "any"] = cells
        for a, b in re.findall("U\\+([0-9A-F]+)(?:–U\\+([0-9A-F]+))?", name):
            for cp in range(int(a, 16), int(b or a, 16) + 1):
                if cp in at:
                    raise AssertionError("U+%04X stands twice in the table" % cp)
                at[cp] = cells
    return at, others["Cf"], others["any"]


def door_table_misses(spec, door, cps):
    """The code points of which the door, in one of the three places, does not do what the table says."""
    import unicodedata
    at, formats, others = door_table(spec)
    door._name = lambda ch: ""                      # a character's Unicode name goes into the event's words alone
    plain, did, out = (None, None, None), [], []
    c = door.Canon(b"")
    c.ev = lambda cls, rule, line, col, raw, canon, reason: did.append((cls, rule))
    for cp in cps:
        if 0xD800 <= cp < 0xE000:
            continue
        ch, want = chr(cp), at.get(cp)
        if want is None:
            want = plain if cp < 0x80 or ch == "§" else formats if unicodedata.category(ch) == "Cf" else others
        for kind, w in zip(("code", "lit", "free"), want):
            did.clear()
            res = []
            door._scan_char(c, 1, 1, ch, kind, res)
            res = "".join(res)
            if w is None:
                ok = res == ch and not did
            elif w[0] == "READ":
                ok = res == w[1] and [x[0] for x in did] == ["REPAIR"]
            else:
                ok = did == [w] and res == ("" if w[0] == "REFUSE" else ch)
            if not ok:
                out.append(cp)
                break
    return out


def door_place_misses(spec, door):
    """The table once more, through the whole door: each character that it names, below U+10000, between two letters of a
    clause, of a text, of a Note and of a Title. The four that open or close a text are left to rows of their own."""
    door._name, out = lambda ch: "", []
    for cp, want in sorted(door_table(spec)[0].items()):
        if cp > 0xFFFF or cp in (0x0A, 0x0D) or 0x201C <= cp <= 0x201F:
            continue
        for k, text in ((0, "§1 Say a%sb.\n"), (0, "§1 Say Note: a%sb.\n"), (1, "§1 Say \"a%sb\".\n"),
                        (2, "Note: a%sb.\n§1 Say 1.\n"), (2, "Title: a%sb.\n§1 Say 1.\n")):
            c, w = door.canonicalize((text % chr(cp)).encode("utf-8")), want[k]
            got = [(e["cls"], e["rule"]) for e in c.events if e["rule"] != "LITERAL-NOT-NFC"]     # of its spelling
            if w is None:
                ok = (c.text, got) == (text % chr(cp), [])
            elif w[0] == "READ":
                ok = c.text == text % w[1] and [x[0] for x in got] == ["REPAIR"]
            else:
                ok = got == [w] and c.text == (None if w[0] == "REFUSE" else text % chr(cp))
            if not ok:
                out.append("U+%04X in %r" % (cp, text[:text.index("%")]))
    one, two = (door.canonicalize(b"\xef\xbb\xbf" * n + "§1 Say 1.\n".encode("utf-8")) for n in (1, 2))
    if one.text != "§1 Say 1.\n" or two.text is not None or two.events[-1]["rule"] != "INVISIBLE-CHAR":
        out.append("the byte-order mark")
    return out


def door_table_rows():
    """SPEC section 12's table is the door's: no character is read, kept or refused otherwise than it says."""
    spec = read("SPEC.md").decode("utf-8")
    missed = door_table_misses(spec, planted("src/orlog/canon.py", []), range(0x110000))
    row(not missed, "door: SPEC section 12's typographic table says what the door does with each of the 1,112,064 "
        "characters there are, in code, in a text literal and in free text", "%d not, the first U+%04X" % (
            len(missed), missed[0]) if missed else "")
    bad = door_place_misses(spec, planted("src/orlog/canon.py", []))
    row(not bad, "door: the characters that the table names are read so through the whole door too, in a clause, a text, a "
        "Note and a Title, and a file's first byte-order mark is taken away, a second one refused", "%d not: %s" % (
            len(bad), bad[:3]) if bad else "")
    for name, old, new in (
            ("a-title-read-as-code", '    for m in ("Note:", "Title:"):', '    for m in ("Note:",):'),
            ("a-note-that-begins-anywhere", "        if stripped.startswith(m):\n            return len(line) - "
             "len(stripped) + len(m)", "        if m in stripped:\n            return line.index(m) + len(m)"),
            ("every-byte-order-mark-taken-away", '    if data.startswith(b"\\xef\\xbb\\xbf"):',
             '    while data.startswith(b"\\xef\\xbb\\xbf"):')):
        bad = door_place_misses(spec, planted("src/orlog/canon.py", [(old, new)]))
        plant(name, bool(bad), "under the plant %d places differ, %s first" % (len(bad), bad[:1]))
    near = list(range(0x3200)) + [0xFE0F, 0xFEFF, 0xFFA0, 0xE0001, 0xE0041]
    for name, edits, want in (
            ("a-blank-the-table-does-not-know", [("SPACES = {0x00A0, 0x1680, ", "SPACES = {0x00A0, 0x1680, 0x2800, ")],
             [0x2800]),
            ("a-prime-no-longer-an-apostrophe", [("0x201B, 0x2032}", "0x201B}")], [0x2032]),
            ("a-control-character-let-through", [(" or cp == 0x7F or ", " or ")], [0x7F]),
            ("a-dash-read-as-a-minus", [("REFUSE_DASH = {0x2013, ", "CODE_MAP[0x2013] = CODE_MAP[0x2212]\n"
                                         "REFUSE_DASH = {")], [0x2013])):
        got = door_table_misses(spec, planted("src/orlog/canon.py", edits), near)
        plant(name, got == want, "under the plant the door and the table differ on %s" % ", ".join(
            "U+%04X" % x for x in got))
    short = spec.replace("U+202F U+205F U+3000, the other blanks", "U+205F U+3000, the other blanks")
    got = door_table_misses(short, planted("src/orlog/canon.py", []), near)
    plant("a-blank-left-out-of-the-table", short != spec and got == [0x202F], "with U+202F struck from the table the row "
          "fails on it")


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
        ("a no-break blank inside a literal noted, kept", "§1 Say \"a\u00a0b\".\n".encode("utf-8"),
         ["SPACE-IN-LITERAL"], "§1 Say \"a\u00a0b\".\n"),
        ("a variation selector, a grapheme joiner and a hidden letter inside a literal noted, kept",
         "§1 Say \"\u2714\ufe0f a\u034fb\U000e0131\".\n".encode("utf-8"), ["INVISIBLE-IN-LITERAL"] * 3,
         "§1 Say \"\u2714\ufe0f a\u034fb\U000e0131\".\n"),
        ("letters, signs and an emoji inside a literal kept without a note", "§1 Say \"é € 法 😀\".\n".encode("utf-8"),
         [], "§1 Say \"é € 法 😀\".\n"),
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
    # a place that the door or a refusal names is a place of the file, where a person looks for it
    lost = {n: why for n, why in ((n, misplaced(raw, want)) for n, raw, want in PLACES) if why}
    row(not lost, "door: a refusal and a repair name the file's own line, column and byte: behind a byte-order mark, "
        "blank lines at the top, decomposed letters and signs that the door rewrites (%d texts)" % len(PLACES),
        "; ".join("%s: %s" % x for x in lost.items()))
    for name, rel, edits in PLACE_PLANTS:
        mod = planted(rel, edits)
        saved = FRONT.canonicalize
        FRONT.canonicalize = mod.canonicalize if rel.endswith("canon.py") else saved
        try:
            lost = [n for n, raw, want in PLACES if misplaced(raw, want, mod if rel.endswith("front.py") else FRONT)]
        finally:
            FRONT.canonicalize = saved
        plant(name, bool(lost), "under the plant the row fails on: %s" % ", ".join(lost))
    # its work grows with the text, not with its square
    n, reads = 400, refusal_reads(CANON, 400)
    row(reads <= 1, "door: over %d lines that each need repairs it goes through its list of events at most once, not at "
        "every line" % n, "%d times" % reads)
    mod = planted("src/orlog/canon.py", [("    refused_before = c.refused\n", "    refused_before = len(c.refusals)\n")])
    plant("door-rereads-its-events", refusal_reads(mod, n) > 1, "under the plant it goes through the list %d times, so "
          "the row fails" % refusal_reads(mod, n))
    # a quotation inside curly quotes ends the text and its words become code (SPEC §12): the door says so, once each
    n = [(e["cls"], e["line"], e["col"], re.search("opened at column ([0-9]+)", e["reason"]).group(1))
         for e in CANON.canonicalize(NESTED).events if e["rule"] == "LEFT-QUOTE-CLOSES"]
    runs = compile_bytes(NESTED)
    out = bytes(Interp(runs.prog, runs.an, runs.law_seal, runs.text_seal).run().out)
    plain = CANON.canonicalize("§1 Say “a” followed by “b”.\n§2 Say \"the word “is” is\".\n".encode("utf-8")).events
    ok = (n == [("NOTE", 1, 13, "8"), ("NOTE", 2, 18, "8")] and out == b"Use  to join\nfalse\n"
          and all(e["rule"] == "R-QUOTE-DELIM" for e in plain))
    row(ok, "door: where a left quotation mark closes a text that a left quotation mark opened (a quotation inside "
        "curly quotes, whose words are then read as code), a note says so; for curly quotes side by side and for a "
        "quotation inside straight quotes there is none", "" if ok else "%s %r %s" % (n, out, plain))
    mod = planted("src/orlog/canon.py", [("    _left_quote_closes(c, ln, segs)\n", "")])
    n = [e["rule"] for e in mod.canonicalize(NESTED).events]
    plant("door-silent-on-a-nested-quotation", "LEFT-QUOTE-CLOSES" not in n, "under the plant the door says only %s of "
          "two laws that print other words than they show, so the row fails" % ", ".join(sorted(set(n))))
    mod = planted("src/orlog/canon.py", [("elif cp in SPACES or cp == 0x2800:", "elif False:"),
                                         ("elif cp in IGNORABLE:", "elif False:")])
    said = [mod.canonicalize(raw).events for name, raw, rules, _ in cases if rules and "IN-LITERAL" in rules[0]
            and "JOINER" not in rules[0]]
    plant("door-silent-on-unseen-text", len(said) == 2 and not any(said), "under the plant the door says nothing of a "
          "no-break blank, a variation selector, a grapheme joiner and a hidden letter in a text, so two rows fail")
    said = unseen_said(CANON)
    row(said == UNSEEN_SAID, "door: inside a text each of the 4,174 characters that Unicode has shown as nothing is "
        "refused or noted, and each of the 17 blanks beside U+0020; none of their neighbours is", str(said))
    for name, old, new in (("door-knows-three-unseen-characters", "elif cp in IGNORABLE:",
                            "elif cp in (0x34F, 0xFE0F, 0xE0131):"),
                           ("door-knows-one-blank", "elif cp in SPACES or cp == 0x2800:", "elif cp == 0xA0:")):
        said = unseen_said(planted("src/orlog/canon.py", [(old, new)]))
        plant(name, said != UNSEEN_SAID, "under the plant it says %s" % said)
    # a refusal says only what is so: an Arabic number sign can be seen, and the second line has no typographic quote
    said = [compile_bytes(t.encode("utf-8")).error for t in
            ("§1 Say \"\u0600\".\n", "Note: \u0600\n", "\tNote: he said \"hi\".\n§1 Say 1.\n")]
    ok = ([e.code for e in said] == ["INVISIBLE-CHAR", "INVISIBLE-CHAR", "QUOTE-BOUNDARY"]
          and not any(w in e.msg for e, w in zip(said, ("unseen", "is invisible", "typographic quote here"))))
    row(ok, "door: a refused format character is not said to be invisible when it can be seen, and a line whose repaired "
        "tab moved a literal's boundary is not said to have a typographic quote", "" if ok else "; ".join(
            e.msg for e in said))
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


# ------------------------------------------------------------------ the grammar's phrases
# One line for each way SPEC §4 has of writing a value, worked by hand from §4 to §8. A phrase read wrongly in the front
# end is read wrongly by every execution alike (independence_rows says why), so only a text that uses the phrase can
# show it: with the misreadings below planted, all but the first at once, every row here, COMPAT-0 and the probes held.
PHRASES = {
    "fixed": (["§1 Decimals are fixed."], [
        ("0.5 plus 0.25", "0.75"), ("0.1", "0.1000000000931322574615478515625"), ("7 minus 9", "-2"),
        ("3 times 4", "12"), ("6 divided by 3", "2"), ("7 modulo 3", "1"), ("-7 modulo 3", "2"),
        ("the sum of 2 and 3", "5"), ("the product of 2 and 3", "6"), ("the quotient of -7 by 3", "-3"),
        ("the remainder of -7 by 3", "2"), ("the larger of 2 and 3", "3"), ("the smaller of 2 and 3", "2"),
        ("the negation of 2", "-2"), ("the absolute value of -2", "2"), ("the square root of 17", "4"),
        ("the integer part of 2.75", "2"), ("the integer part of (-2.75)", "-2"), ("4.0 as an integer", "4"),
        ("3 as a fixed", "3.0"), ("2.5 as a float", "2.5"), ("2.75 rounded to an integer", "3"),
        ("2.5 rounded to an integer", "2"), ("3 rounded to a fixed", "3.0"), ("0.5 rounded to a float", "0.5"),
        ("1 is 1", "true"), ("1 is not 1", "false"), ("1 equals 2", "false"), ("1 is equal to 1", "true"),
        ("1 is not equal to 1", "false"), ("1 is less than 1", "false"), ("1 is not less than 1", "true"),
        ("1 is greater than 1", "false"), ("1 is not greater than 1", "true"), ("1 is at least 1", "true"),
        ("1 is not at least 1", "false"), ("1 is at most 1", "true"), ("1 is not at most 1", "false"),
        ("3 is even", "false"), ("3 is not even", "true"), ("3 is odd", "true"), ("3 is not odd", "false"),
        ("0 is zero", "true"), ("0 is not zero", "false"), ("1 is positive", "true"), ("1 is not positive", "false"),
        ("-1 is negative", "true"), ("-1 is not negative", "false"), ("not true", "false"),
        ("it is not the case that true", "false"), ("true and false", "false"), ("true or false", "true"),
        ("1 followed by 2", "12"), ("the list 1, 2 and 3", "[1, 2, 3]"), ("a list of 2 copies of 5", "[5, 5]")]),
    "floats": (["§1 Decimals are floats.", "§2 Let nan be 0.0 divided by 0.0."], [
        ("0.1", "0.1000000000000000055511151231257827021181583404541015625"),
        ("the binary exponent of 10.0", "3"), ("1.5 scaled by 2 to the power 3", "12.0"),
        ("0.1 rounded to a fixed", "0.1000000000931322574615478515625"),
        ("9007199254740993 rounded to a float", "9007199254740992.0"), ("nan is nan", "false"),
        ("nan is not nan", "true"), ("nan is less than 1.0", "false"), ("nan is not less than 1.0", "true"),
        ("nan is greater than 1.0", "false"), ("nan is not greater than 1.0", "true"),
        ("nan is at least 1.0", "false"), ("nan is not at least 1.0", "true"), ("nan is at most 1.0", "false"),
        ("nan is not at most 1.0", "true")]),
}
# 'as' refuses what 'rounded to' rounds (§8)
PHRASES_REFUSED = ("0.1 as a fixed", "9007199254740993 as a float")
MISREADINGS = [     # (the phrase, its reading in syntax.py, a wrong one)
    ("is not less than, of a NaN", 'if neg and opn in ("<", ">", "<=", ">="):', 'if neg and opn in ("<", ">", "<="):'),
    ("is not greater than", 'opn = "<=" if neg else ">"', 'opn, neg = ">", False'),
    ("is not at least", 'opn = "<" if neg else ">="', 'opn, neg = ">=", False'),
    ("is not at most", 'opn = ">" if neg else "<="', 'opn, neg = "<=", False'),
    ("is not odd, zero, positive or negative", 'return self.mk(Un("not", e)) if neg else e',
     'return self.mk(Un("not", e)) if neg and tok.low == "even" else e'),
    ("it is not the case that", 'return self.mk(Un("not", self.not_expr()))',
     'return self.not_expr() if self.t[self.i - 1].low == "that" else self.mk(Un("not", self.not_expr()))'),
    ("modulo", 'Bin("rem", a, self.unary())', 'Bin("quot", a, self.unary())'),
    ("the integer part of", 'self.mk(Un("trunc", self.unary()))', 'self.mk(Conv("rounded", "int", self.unary()))'),
    ("as a fixed", 'Conv("as", "fix", a)', 'Conv("rounded", "fix", a)'),
    ("as a float", 'Conv("as", "float", a)', 'Conv("rounded", "float", a)'),
    ("rounded to an integer", 'Conv("rounded", "int", a)', 'Un("trunc", a)'),
    ("rounded to a fixed", 'Conv("rounded", "fix", a)', 'Conv("as", "fix", a)'),
    ("rounded to a float", 'Conv("rounded", "float", a)', 'Conv("as", "float", a)'),
    ("Decimals are fixed", 'Decimals("fixed")', 'Decimals("floats")'),
]


def misreading(old, new):
    """parse_program of a copy of the parser made in memory with one exact edit; it builds the front end's own nodes."""
    mod = planted("src/orlog/syntax.py", [(old, new)])
    for k, v in vars(SYNTAX).items():
        if isinstance(v, type) and k != "StmtParser":
            setattr(mod, k, v)
    return mod.parse_program


def phrase_rows(arb):
    laws = {m: prog(*top, *["§%d Say %s." % (k, e) for k, (e, _) in enumerate(table, len(top) + 1)])
            for m, (top, table) in PHRASES.items()}

    def said_of(raw):
        comp = compile_bytes(raw)
        if not comp.ok:
            return comp.error.code, []
        ref = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal).run()
        return ref.status, bytes(ref.out).decode("utf-8").splitlines()

    def misread():
        """[(phrase, what it gave, what it must give)], on the reference."""
        out = []
        for m, (_, table) in PHRASES.items():
            status, said = said_of(laws[m])
            out += [(e, g, v) for (e, v), g in zip(table, said + [status] * len(table)) if g != v]
        for e in PHRASES_REFUSED:
            status, said = said_of(prog("§1 Decimals are floats.", "§2 Say %s." % e))
            out += [] if status.startswith("REFUSED INEXACT-CONVERSION") else [(e, (said or [status])[0], "a refusal")]
        return out
    n, bad = sum(len(table) for _, table in PHRASES.values()) + len(PHRASES_REFUSED), misread()
    for m in laws:
        comp, w, ref = arb.arbitrate(laws[m], "phrases-" + m)
        if not comp.ok or len(w["agreeing"]) != len(arb.backends):
            bad.append((m, str(w.get("refusal") or w.get("mismatch_notes"))[:300], "agreement"))
    row(not bad, "front end: %d phrases, one for each way SPEC §4 has of writing a value but `this law's seal`, give "
        "what they were worked to by hand, on the reference and [%s]" % (n, ",".join(arb.backends)),
        "; ".join("%s: %s, not %s" % b for b in bad[:6]))
    parse = FRONT.parse_program
    for phrase, old, new in MISREADINGS:
        FRONT.parse_program = misreading(old, new)
        try:
            bad = misread()
        finally:
            FRONT.parse_program = parse
        plant("misread-" + re.sub("[^a-z]+", "-", phrase.lower()), bool(bad), "under the plant %s, so the row fails" % (
            "; ".join("'%s' gives %s, not %s" % b for b in bad[:2])))

    # the one phrase whose value is another in each law: the seal's words, worked here from the digest's digits by §9's
    # table and not by seal.py
    law, cons, vows = prog("§1 Say this law's seal."), "bdfghjklmnprstvz", "aiou"
    comp, w, ref = arb.arbitrate(law, "phrases-seal")
    parts = [int(comp.law_seal[k:k + 4], 16) for k in range(0, 16, 4)] if comp.ok else []
    words = "-".join(cons[v // 4096] + vows[v // 1024 % 4] + cons[v // 64 % 16] + vows[v // 16 % 4] + cons[v % 16]
                     for v in parts)
    said = said_of(law)
    ok = said == ("COMPLETED", [words]) and len(w["agreeing"]) == len(arb.backends)
    row(ok, "front end: `this law's seal` gives the seal's four words, worked apart from its digest, on the reference "
        "and [%s]" % ",".join(arb.backends), "" if ok else "%s, not %s; agree %s" % (said, words, w.get("agreeing")))
    FRONT.parse_program = misreading("return self.mk(Seal())", 'return self.mk(Str(""))')
    try:
        said = said_of(law)
    finally:
        FRONT.parse_program = parse
    plant("misread-this-law-s-seal", said != ("COMPLETED", [words]), "under the plant it gives %s" % (said,))


def reading_note_rows():
    """What a person writes as one number and the grammar reads as several says so (orl.py check prints it)."""
    law = prog("§1 Let pay be the list 1,000, 2,500 and 3.", "§2 Say pay.", "§3 If the length of pay is 3, say 1.",
               "§4 Otherwise, say 2026-12-24.", "§5 Say \"1,000 on 2026-12-24\".",
               "§6 Say the list 1, 200 and 2026 - 12.", "§7 Say the list 1,000.50, 1,000,007.25, 80.00.",
               "§8 Say 24-12-2026.")
    want = [("1", "1,000", "1, 0"), ("1", "2,500", "2, 500"), ("4", "2026-12-24", "2026 minus 12 minus 24"),
            ("7", "1,000.50", "1, 0.50"), ("7", "1,000,007.25", "1, 0, 7.25"),
            ("8", "24-12-2026", "24 minus 12 minus 2026")]

    def noted():
        comp = compile_bytes(law)
        out = bytes(Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal).run().out)
        return [(n["clause"], n["literal"], n["stored"]) for n in comp.an.notes
                if n["note"] == "NUMERAL-READ-APART"], out
    got, out = noted()
    ok = got == want and out == (b"[1, 0, 2, 500, 3]\n1990\n1,000 on 2026-12-24\n[1, 200, 2014]\n"
                                 b"[1.0, 0.5, 1.0, 0.0, 7.25, 80.0]\n-2014\n")
    row(ok, "front end: 1,000 in a list (two items), 1,000.50, 2026-12-24 (1990, a subtraction) and 24-12-2026 are "
        "noted whole and where they stand, in an Otherwise clause too, with what is stored; the same in a text, and "
        "numbers written apart, are not", "" if ok else "%s %r" % (got, out))
    kept = SEMA.READ_APART
    for name, pattern, left in (("sema-silent-on-1,000", "(?!)", 0),
                                ("sema-silent-on-cents-and-the-year-last", kept.pattern.replace(
                                    r"(?:\.[0-9]+)?", "").replace("|[0-9]{2}-[0-9]{2}-[0-9]{4}", ""), 4)):
        SEMA.READ_APART = re.compile(pattern)
        try:
            got, _ = noted()
        finally:
            SEMA.READ_APART = kept
        plant(name, got != want and len(got) == left, "under the plant the notes are %s, so the row fails" % got)


def label_rows(workdir):
    """ratify finds a claim by the label that the court prints: §02 is §2 (SPEC §12, E20)."""
    wd = os.path.join(workdir, "label")
    os.makedirs(wd, exist_ok=True)
    src = os.path.join(wd, "law.orl")
    with open(src, "wb") as fh:
        fh.write(prog("§01 Let x be 1.", "§02 If true, do the following.", "§02.01 We claim that x is positive."))

    def ratified(orl=None):
        out = {}
        for k, label in enumerate(("§02.01", "2.1", "§2.01", "§3")):
            led = os.path.join(wd, "%d.jsonl" % k)
            if os.path.exists(led):
                os.remove(led)
            out[label] = orl_cli("ratify", src, "--claim", label, "--note", FIXTURE, "--ledger", led, orl=orl)[0]
        return out
    want = {"§02.01": 0, "2.1": 0, "§2.01": 0, "§3": 1}
    got = ratified()
    row(got == want, "orl.py ratify finds a claim by the label the court prints, §02.01, and by 2.1, which is the same "
        "clause; for a label with no claim it writes nothing and exits 1", "" if got == want else str(got))
    raw = planted("orl.py", [(".get(numbers(written))", ".get(written.lstrip(\"§\"))")])
    got = ratified(raw)
    plant("ratify-reads-a-label-as-letters", got != want, "under the plant §02.01, as the court prints it, exits %s, so "
          "the row fails" % got["§02.01"])
    # a claim that is part of another statement: alone in its clause, and beside a second one
    within = os.path.join(wd, "within.orl")
    with open(within, "wb") as fh:
        fh.write(prog("§1 Let x be 1.", "§2 If true, we claim that x is odd, by the owner.",
                      "§03 If true, we claim that x is 1, by the owner; otherwise, we claim that x is 2, by the owner.",
                      "§4 We claim that x is positive, by the owner."))

    def as_printed(orl=None):
        lines = orl_cli("court", within, "--backends", "python", "--workdir", wd)[1].splitlines()
        labels = [l.split("  ")[0] for l in lines if re.match(r"§[0-9.#]+  ", l)]
        told = []
        for k, label in enumerate(labels + ["§3"]):
            led = os.path.join(wd, "within.jsonl")
            if os.path.exists(led):
                os.remove(led)
            code, out = orl_cli("ratify", within, "--claim", label, "--note", FIXTURE, "--ledger", led, orl=orl)
            told.append((label, code, out.startswith("ratified claim %d " % k)))
        return told
    want = [("§2", 0, True), ("§03#1", 0, True), ("§03#2", 0, True), ("§4", 0, True), ("§3", 1, False)]
    got = as_printed()
    row(got == want, "orl.py ratify takes each label that orl.py court prints, of a claim inside another statement too, "
        "and names the claim it stood before; a clause that holds two is not one of them", "" if got == want else str(got))
    got = as_printed(planted("orl.py", [("for k, label in claim_labels(comp).items()}", "for k, label in "
                                         "claim_labels(comp).items() if type(comp.prog.by_label.get(numbers(label), "
                                         "comp.prog.clauses[0]).stmt).__name__ == \"Claim\"}")]))
    plant("ratify-finds-only-a-clause-that-is-a-claim", [c for _, c, _ in got] == [1, 1, 1, 0, 1], "as it was before: %s"
          % got)


def heard_rows(workdir, backends):
    """A law that is not what its text looks like says so where it is run, not only to a person who asks orl.py check."""
    texts = [("no-clause", "Title: Collatz. §1 Let n be 27. §2 Say n.\n".encode("utf-8"), ["NO-CLAUSE"]),
             ("nested", NESTED, ["LEFT-QUOTE-CLOSES at line 1, column 13", "LEFT-QUOTE-CLOSES at line 2, column 18"]),
             ("thousand", prog("§1 Say the list 1,000 and 0.1."), ["NUMERAL-READ-APART at §1: 1,000"]),
             ("hearts", prog('§1 Say "%s".' % ("\u2764\ufe0f" * 11), "§2 Say the list 1,000 and 2."),
              ["INVISIBLE-IN-LITERAL at line 1, column %d: " % c for c in (10, 12, 14)] + [
                  "NUMERAL-READ-APART at §2: 1,000", "and 8 INVISIBLE-IN-LITERAL more: orl.py check prints each"]),
             ("plain", prog("Note: caf\u200de", "§1 Say 0.1."), [])]
    wd = os.path.join(workdir, "heard")
    os.makedirs(wd, exist_ok=True)

    def wrong(orl=None, texts=texts):
        out = []
        for name, raw, want in texts:
            path = os.path.join(wd, name + ".orl")
            with open(path, "wb") as fh:
                fh.write(raw)
            for cmd in ("run", "court"):
                code, said = orl_cli(cmd, path, "--backends", backends[0], "--workdir", wd, orl=orl)
                lines = said.splitlines()
                got = [k for k, l in enumerate(lines) if l.startswith("    NOTE ")]
                first = 1 if cmd == "run" else 2        # after the run's own line; court has the integrity in a second
                if code != 0 or got != list(range(first, first + len(want))) or not all(
                        lines[k].startswith("    NOTE " + x) for k, x in zip(got, want)):
                    out.append("%s %s: exit %s, %s" % (cmd, name, code, [l[:60] for l in lines[:4]]))
        return out
    bad = wrong()
    row(not bad, "orl.py run and court say, right after the run's status and integrity, that a text has no clause, that a "
        "quotation inside curly quotes ended a text, and that 1,000 was read as two items, behind eleven emoji too, of "
        "which they say three and count eight; of a joiner in a Note and of a rounded decimal they say nothing (check "
        "does)", "; ".join(bad))
    silent = planted("orl.py", [("        if seen[kind] <= 3:\n", "        if False:\n")])
    bad = wrong(silent)
    plant("run-silent-on-what-check-notes", len(bad) == 8, "under the plant %d of 10 runs say nothing: %s" % (
        len(bad), "; ".join(b[:70] for b in bad[:2])))
    for name, old, new in (("ten-emoji-hide-a-number", "if seen[kind] <= 3:", "if sum(seen.values()) <= 10:"),
                           ("the-rest-uncounted", "    if more:\n", "    if False:\n")):
        bad = wrong(planted("orl.py", [(old, new)]), texts[3:4])
        plant(name, len(bad) == 2, "; ".join(bad)[:240])
    integrity = '    print("integrity %s" % p["summary"]["integrity"])\n'
    bad = wrong(planted("orl.py", [(integrity + "    say_notes(comp)\n", "    say_notes(comp)\n" + integrity)]))
    plant("notes-before-the-integrity", len(bad) == 4, "with the notes put before the court's integrity: " + bad[0][:150])


# ------------------------------------------------------------------ rules that every other test would miss
# Each rule below but the premises with a comma could be taken away from the front end, all twelve at once, and every
# other row here, COMPAT-0, the probes and the differential run passed as before; one probe, n23-given-three, has such
# premises. So each has a text of its own, worked by hand from the clause named: the code and line of its refusal, or
# what it prints (a str), or what stands in its law (bytes: §9 leaves them to sema.py, and they are versioned).
RULES = [
    ("§5: a procedure's name is declared once, in any letter case", ("REDECLARED", 3),
     ["§1 To ping, do the following.", "§1.1 Say 1.", "§2 To PING, do the following.", "§2.1 Say 2."]),
    ("§5: a definition's type is not a list", ("TYPE", 1), ["§1 Define r as the list 1, 2 and 3."]),
    ("§5: a Fix is not stored in a Float", ("TYPE", 2), ["§1 Let f be 1.5 as a float.", "§2 Set f to 2.5."]),
    ("§5: a rule is used after all of its Defines, so in none of them", ("RULE-BEFORE-DEFINITION", 2),
     ["§1 Define r as 1.", "§2 Notwithstanding §1, define r as r plus 1.", "§3 Say r."]),
    ("§5: modulo takes Int only", ("TYPE", 1), ["§1 Say 7.5 modulo 2."]),
    ("§5: '=' does not compare lists", ("TYPE", 2), ["§1 Let xs be the list 1 and 2.", "§2 Say xs equals xs."]),
    ("§5: '=' does not compare a Bool with a Text", ("TYPE", 1), ["§1 Say true equals \"true\"."]),
    ("§5: 'not' takes a Bool", ("TYPE", 1), ["§1 Say not 1."]),
    ("§5: a list holds no Text", ("TYPE", 1), ["§1 Let xs be a list of 2 copies of \"a\"."]),
    ("§13: the tree counts inside a list", ("EXPRESSION-DEPTH", 1),
     ["§1 Let xs be the list 1 and %s." % " plus ".join(["1"] * 70)]),
    ("§3: nothing follows 'do the following'", ("SYNTAX", 2),
     ["§1 If false, say 1.", "§2 Otherwise, if true, do the following now.", "§2.1 Say 2."]),
    ("§3: Otherwise, if C, then S", "2\n",
     ["§1 Let x be 2.", "§2 If x equals 1, say 1.", "§3 Otherwise, if x equals 2, then say 2."]),
    ("§3: premises with a comma alone between them", b"(given 1 2)",
     ["§1 We claim that true.", "§2 We claim that true.", "§3 We claim that true, given §1, §2."]),
    ("§9: a quotation mark and a backslash in a theorem's name", b'(theorem "a \\"b\\" c\\\\d")',
     ["§1 We claim that true, by the theorem \"a \"\"b\"\" c\\d\"."]),
]
RULES_AWAY = [      # (the plant, its module, the rule in it, the same without the rule)
    ("a-procedure-twice", "sema", "if s.name in self.procs:", "if False:"),
    ("a-list-as-definition", "sema", "if is_list(t):\n                self.err(\"TYPE\", c, \"a definition's",
     "if False:\n                self.err(\"TYPE\", c, \"a definition's"),
    ("a-fix-in-a-float", "sema", 'if got == "int" and t in ("fix", "float"):', 'if t in ("fix", "float"):'),
    ("a-rule-in-its-own-define", "sema", "if last >= at or e.name", "if last > at or e.name"),
    ("modulo-of-a-fix", "sema", 'if ta != "int" or tb != "int":', "if False:"),
    ("lists-compared", "sema", 'elif ta != tb or ta not in ("bool", "text"):',
     'elif ta != tb and ta not in ("bool", "text"):'),
    ("not-of-a-number", "sema", 'if e.op == "not":\n                if ta != "bool":',
     'if e.op == "not":\n                if False:'),
    ("copies-of-a-text", "sema", "if tv not in ELEMS:", "if False:"),
    ("a-name-unescaped", "sema", "if ch in '\"\\\\':", "if False:"),
    ("a-tree-under-a-list", "syntax", "elif isinstance(n, (list, tuple)):", "elif False:"),
    ("a-word-after-the-block", "syntax",
     'if self.at("do", "the", "following"):\n                    self.i += 3',
     'if self.at("do", "the", "following"):\n                    self.i = len(self.t)'),
    ("otherwise-if-then", "syntax", 'self.eat("@,")\n                if self.at("then"):',
     'self.eat("@,")\n                if False:'),
    ("premises-with-a-comma", "syntax",
     'while self.op(",") and self.peek(1) is not None and self.peek(1).kind == "ref":\n'
     "                    self.i += 1\n                    premises",
     "while False:\n                    self.i += 1\n                    premises"),
]


def rule_rows():
    def misjudged():
        """[(the rule, what its text gave, what it must give)]; a text that must be refused is never run."""
        out = []
        for rule, want, lines in RULES:
            comp = compile_bytes(prog(*lines))
            if not comp.ok:
                got = (comp.error.code, comp.error.line)
            elif isinstance(want, tuple):
                got = "accepted"
            elif isinstance(want, bytes):
                got = want if want in comp.law else comp.law
            else:
                got = bytes(Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal).run().out).decode("utf-8")
            out += [(rule, got, want)] if got != want else []
        return out
    bad = misjudged()
    row(not bad, "front end: %d texts, one or two for each rule that every other test would miss, come out as they "
        "were worked to by hand" % len(RULES), "; ".join("%s: %r, not %r" % b for b in bad[:6]))
    saved = FRONT.parse_program, FRONT.Analysis, FRONT.law_bytes
    for name, module, old, new in RULES_AWAY:
        if module == "syntax":
            FRONT.parse_program = misreading(old, new)
        else:
            mod = planted("src/orlog/sema.py", [(old, new)])
            FRONT.Analysis, FRONT.law_bytes = mod.Analysis, mod.law_bytes
        try:
            bad = misjudged()
        finally:
            FRONT.parse_program, FRONT.Analysis, FRONT.law_bytes = saved
        plant("rule-away-" + name, bool(bad), "under the plant %s, so the row fails" % (
            "; ".join("(%s) gives %s, not %r" % (b[0], str(b[1])[:60], b[2]) for b in bad[:2])))


# ------------------------------------------------------------------ the door, sign by sign
# What the door says of each class of character in code, in free text and inside a text literal (SPEC §10 and §12; the
# control characters are canon.py's own): the rule of its event, or "" where it keeps the character without a word. The
# door is shared by all four executions and the twin has none: with nine of the ten faults below planted at once (≥ read
# as >, control characters let through, ...) every other row here, COMPAT-0 and the door's fuzzer passed as before. With
# the tenth, ≤ read as <, the plant door-counts-in-the-repaired-line survives: it needs two characters for that sign.
SIGNS = [
    ("\x07\x1b\x7f\x85", "CONTROL-CHAR", "CONTROL-CHAR", "CONTROL-CHAR"),
    ("\u2028\u2029", "NON-ASCII-CODE", "CONTROL-CHAR", "CONTROL-CHAR"),
    ("\u061c\u200f\u202e\u2066", "BIDI-CONTROL", "BIDI-CONTROL", "BIDI-CONTROL"),
    ("\u00ad\u200b\u2060\ufeff", "INVISIBLE-CHAR", "INVISIBLE-CHAR", "INVISIBLE-CHAR"),
    ("\u115f\u3164\uffa0\U000e0041", "NON-ASCII-CODE", "INVISIBLE-CHAR", "INVISIBLE-CHAR"),
    ("\u200c\u200d", "INVISIBLE-CHAR", "JOINER-IN-FREE-TEXT", "JOINER-IN-LITERAL"),
    ("\t", "R-SPACE", "R-SPACE", "CONTROL-CHAR"), ("\u00a0", "R-SPACE", "R-SPACE", "SPACE-IN-LITERAL"),
    ("\u2013\u2014\u2015", "DASH-AMBIGUOUS", "", ""), ("\u2033\u0430", "NON-ASCII-CODE", "", ""),
    ("\u2019", "R-APOSTROPHE", "", ""), ("\u2212", "R-MINUS", "", ""), ("\u2010\u2011", "R-HYPHEN", "", ""),
    ("\u00d7", "R-TIMES", "", ""), ("\u00f7", "R-DIVIDE", "", ""), ("\u2264", "R-LEQ", "", ""),
    ("\u2265", "R-GEQ", "", ""), ("\u2260", "R-NEQ", "", ""),
]
SIGN_VALUES = [("3 \u2264 3", "true"), ("3 \u2265 3", "true"), ("3 \u2260 3", "false"), ("6 \u00f7 2", "3"),
               ("6 \u00d7 2", "12"), ("6 \u2212 2", "4"), ("6 \u2010 2", "4"), ("6 \u2011 2", "4")]
DOOR_FAULTS = [     # (the plant, a line of canon.py, the same line wrong)
    ("at-most-read-as-less", '0x2264: ("<=",', '0x2264: ("<",'),
    ("at-least-read-as-greater", '0x2265: (">=",', '0x2265: (">",'),
    ("is-not-read-as-is", '0x2260: ("!=",', '0x2260: ("=",'),
    ("division-read-as-times", '0x00F7: ("/",', '0x00F7: ("*",'),
    ("a-hyphen-read-as-plus", '0x2010: ("-",', '0x2010: ("+",'),
    ("a-non-breaking-hyphen-read-as-plus", '0x2011: ("-",', '0x2011: ("+",'),
    ("control-characters-let-through", 'if (cp < 0x20 and ch != "\\t") or cp == 0x7F or 0x80 <= cp <= 0x9F:',
     "if False:"),
    ("line-separators-in-free-text", '        if cat in ("Zl", "Zp"):', "        if False:"),
    ("line-separators-in-a-text", '        elif cat in ("Zl", "Zp"):', "        elif False:"),
    ("a-tab-in-a-text", '        if ch == "\\t":', "        if False:"),
]


def sign_rows():
    def misread():
        """[(the character and where it stands, what the door said, what it must say)]"""
        out = []
        for chars, *want in SIGNS:
            for ch in chars:
                for where, w in zip(("§1 Say 6 %s 2.", "Note: a%sb", '§1 Say "a%sb".'), want):
                    got = [e["rule"] for e in FRONT.canonicalize((where % ch + "\n").encode("utf-8")).events]
                    out += [("%s in '%s'" % (CANON._name(ch), where), got, w)] if got != ([w] if w else []) else []
        for e, value in SIGN_VALUES:
            comp = compile_bytes(prog("§1 Say %s." % e))
            got = "refused %s" % comp.error.code if not comp.ok else bytes(Interp(
                comp.prog, comp.an, comp.law_seal, comp.text_seal).run().out).decode("utf-8").rstrip("\n")
            out += [(ascii(e), got, value)] if got != value else []
        return out
    bad = misread()
    row(not bad, "door: %d characters, each in code, in a Note and inside a text, are repaired, noted, refused or kept "
        "as SPEC §10 and §12 say, and %d operator signs give their values" % (
            sum(len(s[0]) for s in SIGNS), len(SIGN_VALUES)), "; ".join("%s: %s, not %r" % b for b in bad[:6]))
    saved = FRONT.canonicalize
    for name, old, new in DOOR_FAULTS:
        FRONT.canonicalize = planted("src/orlog/canon.py", [(old, new)]).canonicalize
        try:
            bad = misread()
        finally:
            FRONT.canonicalize = saved
        plant("door-" + name, bool(bad), "under the plant %s, so the row fails" % (
            "; ".join("%s gives %s, not %r" % b for b in bad[:2])))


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


# ------------------------------------------------------------------ how far a phrase reaches
# SPEC §4 decides what a phrase or a conversion takes when an operator stands beside it, where a person may expect
# another reading. The four executions share the front end (independence_rows), so only a sentence with such a neighbour
# can show a wrong reach: with a phrase of one operand taking a whole sum, this self-test, COMPAT-0, both probe sets and
# the differential run all held. Worked by hand from §4, §7 and §8; the reading not taken gives another value or a
# refusal in every line.
REACHES = {
    "fixed": [
        ("the absolute value of -7 plus 7", "14"), ("the absolute value of -7 minus 7", "0"),
        ("the absolute value of -7 modulo 4", "3"), ("the negation of 7 plus 7", "0"),
        ("the negation of 7 minus 7", "-14"), ("the negation of 7 modulo 2", "1"),
        ("the square root of 9 plus 7", "10"), ("the square root of 9 minus 7", "-4"),
        ("the square root of 9 times 7", "21"), ("the square root of 16 divided by 4", "1"),
        ("the square root of 9 modulo 7", "3"), ("the integer part of 7.5 minus 12", "-5"),
        ("the integer part of 7.5 times 7", "49"), ("the square root of 2.25 rounded to an integer", "1"),
        ("the sum of 7 and 2 times 4", "15"), ("the sum of 7 and 4 divided by 2", "9"),
        ("the sum of 7 and 2 modulo 4", "9"), ("the product of 7 and 2 plus 4", "42"),
        ("the product of 7 and 2 minus 4", "-14"), ("the product of 7 and 2 modulo 4", "14"),
        ("the quotient of 7 by 2 plus 4", "1"), ("the quotient of 7 by 2 minus 4", "-3"),
        ("the quotient of 7 by 2 times 4", "0"), ("the quotient of 7 by 4 divided by 2", "3"),
        ("the quotient of 7 by 2 modulo 3", "3"), ("the remainder of 7 by 2 plus 4", "1"),
        ("the remainder of 7 by 2 minus 4", "1"), ("the remainder of 7 by 2 times 4", "7"),
        ("the remainder of 7 by 4 divided by 2", "1"), ("the larger of 7 and 2 plus 4", "7"),
        ("the larger of 7 and 2 minus 4", "7"), ("the larger of 7 and 2 times 4", "8"),
        ("the larger of 7 and 4 divided by 2", "7"), ("the larger of 7 and 2 modulo 4", "7"),
        ("the smaller of 7 and 2 plus 12", "7"), ("the smaller of 7 and 12 minus 2", "7"),
        ("the smaller of 7 and 2 times 4", "7"), ("the smaller of 7 and 12 divided by 2", "6"),
        ("the smaller of 7 and 12 modulo 2", "0"), ("the sum of 2.75 and 1.25 rounded to an integer", "3.75"),
        ("the product of 2.75 and 1.25 rounded to an integer", "2.75"),
        ("the larger of 2.75 and 1.25 rounded to an integer", "2.75"),
        ("the smaller of 2.75 and 1.25 rounded to an integer", "1.0"),
        ("0.5 plus 0.5 rounded to an integer", "0.5"), ("10 times 0.5 rounded to an integer", "0"),
        ("7.0 minus 2 as a fixed divided by 2", "6.0"), ("it is not the case that true and false", "false"),
        ("not true and false", "false"), ('"a" followed by "b" is "b"', "false")],
    "floats": [
        ("the binary exponent of 8.0 times 2", "6"), ("1.0 scaled by 2 to the power 2 plus 1.0", "5.0"),
        ("the square root of 4.0 scaled by 2 to the power 2", "4.0"),
        ("the larger of 4.0 and 3.0 scaled by 2 to the power 1", "6.0")],
}
WRONG_REACHES = [       # (what is read wrongly, its reading in syntax.py, the other one)
    ("a phrase of two operands ends as soon as it can", "self.mk(Bin(opn, a, self.sum_expr()))",
     "self.mk(Bin(opn, a, self.power_operand()))"),
    ("the absolute value of takes a whole sum", 'self.mk(Un("abs", self.unary()))',
     'self.mk(Un("abs", self.sum_expr()))'),
    ("the square root of takes a whole sum", 'self.mk(Un("sqrt", self.unary()))',
     'self.mk(Un("sqrt", self.sum_expr()))'),
    ("the integer part of takes a whole sum", 'self.mk(Un("trunc", self.unary()))',
     'self.mk(Un("trunc", self.sum_expr()))'),
    ("the binary exponent of takes a whole sum", 'self.mk(Un("logb", self.unary()))',
     'self.mk(Un("logb", self.sum_expr()))'),
    ("a conversion takes the whole sum before it", "    def sum_expr(self):\n",
     "    def sum_expr(self):\n        e = self.sum_inside()\n"
     "        if not (isinstance(e, Bin) and e.op in '+-*/' and isinstance(e.b, Conv)):\n            return e\n"
     "        b = e.b\n        e.b, b.a = b.a, e\n        return b\n\n    def sum_inside(self):\n"),
    ("it is not the case that denies all that follows", 'return self.mk(Un("not", self.not_expr()))',
     'return self.mk(Un("not", self.and_expr()))'),
]


def random_law_rows():
    """The two front ends on whole laws that run; diff_twin's texts are mostly refused."""
    import random_laws
    ends, bad = random_laws.compare(150, 1)
    row(not bad and set(ends) == {"COMPLETED", "REFUSED"} and ends["COMPLETED"] >= 75, "independence: 150 random laws, "
        "typed by construction (tests/random_laws.py), give one receipt on the reference and the twin; %d complete, %d "
        "refuse at run time" % (ends.get("COMPLETED", 0), ends.get("REFUSED", 0)), "; ".join(n for n, _, _ in bad[:5]))
    what, old, new = next(w for w in WRONG_REACHES if w[0].startswith("the integer part"))
    saved, FRONT.parse_program = FRONT.parse_program, misreading(old, new)
    try:
        bad = random_laws.compare(60, 1)[1]
    finally:
        FRONT.parse_program = saved
    plant("random-laws-misread", bool(bad), "a front end in which %s, on which all four executions would agree: %d of 60 "
          "laws differ from the twin" % (what, len(bad)))


TWICE_SEEN = [("a-half-toward-zero", "places"), ("a-zero-keeps-its-minus", "places"),
              ("an-inexact-quotient-refused", "places"), ("the-list-as-it-becomes", "in"),
              ("a-turn-counts-nothing", "in"), ("no-event-for-an-item", "in"), ("a-sum-from-the-end", "sum"),
              ("every-condition-asked", "cases"), ("a-value-is-a-comparison", "call"),
              ("a-value-worked-out-at-each-definition", "rule"), ("one-statement-counts-twice", "loop"),
              ("rows-from-the-last", "rows"), ("a-value-of-a-row-counts-nothing", "rows"),
              ("no-event-for-a-value-of-a-row", "rows"), ("a-character-is-a-byte", "chars"),
              ("the-text-as-it-becomes", "chars")]


def many_rows(backends):
    """The twin's round-5 and round-6 cases and the laws of tests/backends_many.py on the generated programs, then that
    file's faults, one at a time. Before these rows the self-test ran eighteen texts of SPEC §18 there. One C fault of the
    first builds showed in none of them (RUNTIME-SPEC §4a), and neither did any of nineteen that a review planted."""
    import backends_many as M
    texts = [x for f in ("twin/probes5", "twin/probes6") for x in M.probe_texts(f)] + [
        ("the law of a fault", x) for x in M.witnesses()]
    try:
        ran, _, _, over, bad = M.hold(texts, backends, 60, M.PLAIN)
        said = "; ".join("%s on %s: %s" % x[:3] for x in bad[:4])
    except SystemExit as e:                                         # a batch that does not build
        ran, over, said = 0, 0, str(e)[:600]
    row(ran > 170 and not over and not said, "the twin's round-5 and round-6 cases that compile and the laws of "
        "tests/backends_many.py, %d laws, run on [%s] as on the reference: output, end and record" % (
            ran, ",".join(sorted(backends))), said)
    for name, what in M.plants(backends, M.PLAIN):
        freed = name.startswith("c99-stores")       # it prints freed memory: other bytes in every run
        plant("many-" + name, bool(what), "another output" if what and freed else what or "no difference")


VECTORS = [("runtime-vectors.txt", 20015), ("runtime-vectors-scale.txt", 14390), ("runtime-vectors-places.txt", 10211)]


def vector_rows(workdir, backends):
    """The vector files on the C99 and the Rust runtime, optimized. AGENTS.md §4 runs them without optimization too."""
    import subprocess
    from backends_many import FAULTS

    def run(backend, folder):
        """[(passed, of, exit status)] for the three files, or the compiler's words."""
        exe = os.path.join(folder, "test_rt.exe")
        cmd = (["clang", "-std=c99", "-pedantic", "-Wall", "-Wextra", "-O2", "-ffp-contract=off", "-fno-fast-math",
                os.path.join(folder, "test_rt.c"), "-o", exe] + C_LIBS if backend == "c99" else
               ["rustc", "--edition", "2021", "-O", os.path.join(folder, "test_rt.rs"), "-o", exe])
        b = subprocess.run(cmd, capture_output=True, text=True, stdin=subprocess.DEVNULL)
        if b.returncode:
            return b.stderr[-400:]
        got = []
        for name, _ in VECTORS:
            r = subprocess.run([exe, os.path.join(ROOT, "vectors", name)] + ([folder] if backend == "c99" else []),
                               capture_output=True, text=True, encoding="utf-8", errors="replace",
                               stdin=subprocess.DEVNULL)
            m = re.search(r"^RUNTIME VECTORS (\d+) / (\d+)$", r.stdout, re.M)
            got.append((int(m.group(1)), int(m.group(2)), r.returncode) if m else (-1, -1, r.returncode))
        return got
    good = [(n, n, 0) for _, n in VECTORS]
    for backend, folder, files in (("c99", "rt_c", ("test_rt.c", "orlog_rt.h")),
                                   ("rust", "rt_rs", ("test_rt.rs", "orlog_rt.rs"))):
        if backend not in backends:
            continue
        fault = next(x for x in FAULTS if x[1] == "rt-" + backend and x[0].startswith("quotients"))
        for planted_one in (False, True):
            there = os.path.join(workdir, "vectors-%s%d" % (backend, planted_one))
            os.makedirs(there, exist_ok=True)
            for name in files:
                text = read(folder + "/" + name).decode("utf-8")
                if planted_one and name.startswith("orlog_rt"):
                    for old, new in fault[2]:
                        assert text.count(old) == 1, old
                        text = text.replace(old, new)
                with open(os.path.join(there, name), "wb") as fh:
                    fh.write(text.encode("utf-8"))
            got = run(backend, there)
            if planted_one:
                plant("vectors-%s-%s" % (backend, fault[0]), got[:2] == good[:2] and 0 < got[2][0] < good[2][0]
                      and got[2][2] != 0, "the vectors of 'to N decimals': %s" % (got[2:],))
            else:
                row(got == good, "the %s runtime, optimized, gives all %d vectors of the three files, those of 'to N "
                    "decimals' (SPEC §18.5) among them" % (backend, sum(n for _, n in VECTORS)), "" if got == good
                    else str(got)[:400])


def twice_rows():
    """SPEC §18's and §19's forms and the older sentences that they equal, in the reference alone: no twin is asked."""
    import said_twice
    res = said_twice.pairs(100)
    bad = ["%s: %s" % (s, fault) for s, (*_, misses) in res.items() for _, _, fault in misses]
    least = min(ended for _, ended, *_ in res.values())
    row(not bad and len(res) == 9 and least >= 25 and not any(long for _, _, long, _ in res.values()), "SPEC §18, §19: "
        "900 random pairs, a form and the older sentences that it equals, end alike in the reference (tests/said_twice.py)"
        "; at least %d of each 100 ran to their end" % least, "; ".join(bad[:4]))
    away = {name: rest for name, *rest in SECTION18_AWAY + SECTION19_AWAY}
    away["one-statement-counts-twice"] = ("interp", "        else:\n            self.stmt(c, b)\n",
                                          "        else:\n            self.ops += 1\n            self.stmt(c, b)\n")
    for name, sort in TWICE_SEEN:
        module, old, new = away[name]
        saved = FRONT.parse_program, said_twice.Interp
        if module == "syntax":
            FRONT.parse_program = misreading(old, new)
        else:
            said_twice.Interp = planted("src/orlog/interp.py", [(old, new)]).Interp
        try:
            _, _, long, misses = said_twice.pairs(100, sorts=[sort])[sort]
        finally:
            FRONT.parse_program, said_twice.Interp = saved
        plant("said-twice-" + name, bool(misses or long), "without the twin: %d of 100 pairs '%s' differ, and %d never "
              "end" % (len(misses), sort, long))


def reaches_missed(parse=None):
    """[(sentence, what it gave, what it must give)] on the reference, each sentence alone, by the parser given."""
    saved, out = FRONT.parse_program, []
    FRONT.parse_program = parse or saved
    try:
        for decimals, table in REACHES.items():
            for say, value in table:
                c = compile_bytes(prog("§1 Decimals are %s." % decimals, "§2 Say %s." % say))
                ref = c.ok and Interp(c.prog, c.an, c.law_seal, c.text_seal).run()
                got = c.error.code if not c.ok else ref.status if ref.status != "COMPLETED" else \
                    bytes(ref.out).decode("utf-8").rstrip("\n")
                if got != value:
                    out.append((say, got, value))
    finally:
        FRONT.parse_program = saved
    return out


def reach_rows(arb):
    missed = reaches_missed()
    for decimals, table in REACHES.items():
        w = arb.arbitrate(prog("§1 Decimals are %s." % decimals, *["§%d Say %s." % (k, say) for k, (say, _) in
                                                                   enumerate(table, 2)]), "reach-" + decimals)[1]
        if len(w["agreeing"]) != len(arb.backends):
            missed.append((decimals, str(w.get("refusal") or w.get("mismatch_notes"))[:300], "agreement"))
    row(not missed, "front end: %d sentences with a phrase or a conversion beside an operator give what SPEC §4 was "
        "worked to by hand, on the reference and [%s]" % (sum(map(len, REACHES.values())), ",".join(arb.backends)),
        "; ".join("%s: %s, not %s" % m for m in missed[:6]))
    for what, old, new in WRONG_REACHES:
        missed = reaches_missed(misreading(old, new))
        plant("reach-" + what.replace(" ", "-"), bool(missed), "%d sentence(s) come out otherwise: %s" % (
            len(missed), "; ".join("%s: %s, not %s" % m for m in missed[:2])))


# What SPEC §4 leaves no doubt about, and what parentheses say already: no READ-AS note.
PLAINLY_READ = [
    "the product of 3 and (7 plus 1)", "(the absolute value of -3) minus 5", "the absolute value of (3 minus 5)",
    "(2.5 plus 2.5) rounded to an integer", "2.5 rounded to an integer plus 2", "2.5 plus (2.5 rounded to an integer)",
    "the sum of 1 times 2 and 3", "1 plus 2 times 3", "the larger of the square root of 9 and 2", "-2 plus 3",
    '"v " followed by 2.5 rounded to an integer', '"a" is "b" followed by "c"', "not true and false",
    "it is not the case that true", "not not true or false", "it is not the case that (true and false)",
    "the absolute value of -3 is 3", "the absolute value of -2.5 rounded to an integer", "the list 1, 2 plus 3 and 4",
    "a list of 1 plus 2 copies of 5", "1 as a float divided by 3 as a float", "1 as a fixed minus 2 rounded to a fixed"]
READ_AS = [         # (a sentence, the same as the note reads it back)
    ("the product of 3 and 7 plus 1", "the product of 3 and (7 plus 1)"),
    ("the absolute value of 3 minus 5", "(the absolute value of 3) minus 5"),
    ("the square root of 6.5 rounded to an integer", "the square root of (6.5 rounded to an integer)"),
    ("2.5 plus 2.5 rounded to an integer", "2.5 plus (2.5 rounded to an integer)"),
    ("1.5 plus 2 as a fixed divided by 2", "1.5 plus (2 as a fixed) divided by 2"),
    ("2.5 rounded to an integer plus 2.5 rounded to an integer",
     "2.5 rounded to an integer plus (2.5 rounded to an integer)"),
    ("it is not the case that false and false", "(it is not the case that false) and false"),
    ("not it is not the case that false or false", "not (it is not the case that false) or false"),
    ('"a" followed by "b" is "b"', '("a" followed by "b") is "b"'),
    ('"a" followed by "b" equals "b"', '("a" followed by "b") equals "b"'),
    ('"a" followed by "b" != "b"', '("a" followed by "b") != "b"'),
    ("0.5 plus -0.5 rounded to an integer", "0.5 plus (-0.5 rounded to an integer)"),
    ("0.5 plus the absolute value of 0.5 rounded to an integer",
     "0.5 plus (the absolute value of 0.5 rounded to an integer)"),
    ("the square root of the negation of -6.5 rounded to an integer",
     "the square root of (the negation of -6.5 rounded to an integer)"),
    ('"[true]" is "" followed by the list true and it is not the case that false and true',
     '"[true]" is "" followed by (the list true) and (it is not the case that false) and true')]


def document_rows():
    """Sentences of the documents that the tree can contradict without another row seeing it."""
    said = {p: read(p).decode("utf-8") for p in ("tests/compat/README.md", "twin/twin.py", "SPEC.md", "README.md",
                                                 "AGENTS.md")}
    v04 = set(said["twin/twin.py"].split('RESERVED = frozenset("""')[1].split('"""')[0].split())    # the twin is v0.4's

    def unnamed(text):
        return sorted(w for w in SYNTAX.RESERVED - v04 if "`%s`" % w not in text)
    text = said["tests/compat/README.md"]
    row(not unnamed(text), "documents: each word reserved since v0.4, by which a text that ran is refused, is named where "
        "COMPAT-0 says what it holds", str(unnamed(text)))
    plant("a-new-word-not-named", unnamed(text.replace("`power`", "")) == ["power"], "with one left out the row fails")

    def unquoted(readme):               # recorded again, these files and README's figures change together
        last = {p: read("evidence/selftest-%s.txt" % p).decode("utf-8").splitlines()[-1] for p in ("run", "python-only")}
        quoted = {"run": "reads `%s`" % last["run"], "python-only": "reads `%s`" % last["python-only"].split()[2]}
        return [p for p in sorted(quoted) if quoted[p] not in readme]
    row(not unquoted(said["README.md"]), "documents: README quotes the summaries of the recorded self-tests as the files "
        "have them", str(unquoted(said["README.md"])))
    plant("a-summary-misquoted", unquoted(said["README.md"].replace("reads `ORLOG SELFTEST ", "reads `ORLOG SELFTEST 1"))
          == ["run"], "a digit too many in that sentence alone, whatever the figure is, and the row fails")

    def lists_without(newest):
        return [p for p in ("README.md", "AGENTS.md") if "§%s" % newest not in
                said[p].split("read with its amendments")[1].split("\n- ")[0]]
    newest = re.findall(r"^## (\d+)\. Amendments", said["SPEC.md"], re.M)[-1]
    row(not lists_without(newest), "documents: the lists of SPEC's amendments in README and AGENTS reach the newest, §" +
        newest, str(lists_without(newest)))
    after = str(int(newest) + 1)
    plant("an-amendment-not-listed", lists_without(after) == ["README.md", "AGENTS.md"], "a §%s would be missed in both"
          % after)


def reading_missed():
    """What the READ-AS note gets wrong: a sentence of REACHES unsaid, one read back with another law or another
    doubt, one with no doubt noted."""
    def notes(say, decimals="fixed"):
        c = compile_bytes(prog("§1 Decimals are %s." % decimals, "§2 Say %s." % say))
        return c.law_seal, [n["stored"] for n in c.an.notes if n["note"] == "READ-AS"]
    out = ["%s: noted %s" % (say, notes(say)[1]) for say in PLAINLY_READ if notes(say)[1]]
    for say, back in READ_AS:
        law, got = notes(say)
        if got != ["Say %s." % back] or notes(back) != (law, []):
            out.append("%s: read back %s" % (say, got))
    for decimals, table in REACHES.items():
        for say, _ in table:
            if say in PLAINLY_READ:
                continue
            law, back = notes(say, decimals)
            if len(back) != 1 or notes(back[0][4:-1], decimals) != (law, []):
                out.append("%s: read back %s" % (say, back))
    return out


def reading_rows():
    """SPEC §4 decides how far a phrase or a conversion reaches; the note tells its author where another may be meant."""
    missed = reading_missed()
    row(not missed, "front end: a sentence whose phrase or conversion a reader may take otherwise is read back with "
        "parentheses, by which it keeps its law and loses its doubt; %d sentences without a doubt draw no note" %
        len(PLAINLY_READ), "; ".join(missed)[:600])
    long = "§1 Let xs be the list %sthe absolute value of 3 minus 5%s." % ("1, " * 300, ", 1" * 300)
    n = compile_bytes(prog(long)).an.notes
    row([x["note"] for x in n] == ["READ-AS"] and len(n[0]["stored"]) < 300 and
        "(the absolute value of 3) minus 5" in n[0]["stored"], "front end: in a clause of 2,000 characters the note "
        "shows the place, not the clause", str(n)[:300])
    kept = SYNTAX.StmtParser.arithmetic_follows
    SYNTAX.StmtParser.arithmetic_follows = lambda self: False
    try:
        missed = reading_missed()
    finally:
        SYNTAX.StmtParser.arithmetic_follows = kept
    plant("a-reading-not-said", bool(missed), "with the parser blind to an operator after a phrase of one operand, %d "
          "readings go unsaid: %s" % (len(missed), "; ".join(missed)[:160]))
    for name, old, new in (("a-doubt-lost-in-an-absolute-value", 'e.open = "conversion"', "pass"),
                           ("a-minus-that-ends-the-doubt", "a.open = a.a.open", "pass"),
                           ("a-list-that-reads-on-in-the-note", "self.taken.append(self.listed)", "pass"),
                           ("a-doubt-where-there-is-none", 'getattr(b, "target", None) != "int"', '""'),
                           ("no-doubt-of-two-integers", 'getattr(b, "target", None) != "int"',
                            'getattr(b, "target", None)')):
        saved, FRONT.parse_program = FRONT.parse_program, misreading(old, new)
        try:
            missed = reading_missed()
        finally:
            FRONT.parse_program = saved
        plant(name, bool(missed), "; ".join(missed)[:240])


def escape_rows():
    """A text has no escapes (SPEC §2), and a person used to another language writes one: said, never changed."""
    def noted(text):
        c = compile_bytes(prog('§1 Say "%s".' % text))
        out = bytes(Interp(c.prog, c.an, c.law_seal, c.text_seal).run().out).decode("utf-8")
        return out == text + "\n" and [n["literal"] for n in c.an.notes if n["note"] == "NO-ESCAPE"]
    got = [noted(t) for t in ("one\\ntwo", "a\\tb", "a\\tb\\n", "a/nb", "back\\slash")]
    row(got == [["\\n"], ["\\t"], ["\\n", "\\t"], [], []], "front end: \\n and \\t in a text are printed as they are "
        "written, and a note says so; a slash and another backslash draw none", str(got))
    mod = planted("src/orlog/syntax.py", [("                if esc in tok.text:\n", "                if False:\n")])
    plant("an-escape-not-said", not mod.parse_program('§1 Say "one\\ntwo".\n').notes, "with the parser blind to \\n no "
          "note is made, so the row fails")


# Slips of newcomers who knew other languages: the text, the refusal's code, what its message has to say, and the
# same written as the message has it. "expected ',' but read '<= 10'" had told them what the parser wanted, not that. A
# range stands in parentheses there: put as it is after a 'not' or beside an 'and' or an 'or', it is right.
SLIPS = [
    (["§1 Say 50% of 10."], "LEX", "there is no % sign: 10% is written 0.1, and a remainder 'x modulo y'",
     ["§1 Say 0.5 times 10."]),
    (["§1 Say 17 % 12."], "LEX", "a remainder 'x modulo y'", ["§1 Say 17 modulo 12."]),
    (["§1 Say 1,000 minus 995."], "SYNTAX", "; a comma never groups digits: 1,000 is written 1000",
     ["§1 Say 1000 minus 995."]),
    (["§1 Let n be 5.", "§2 If n is less than 1,000,000.5, say n."], "SYNTAX",
     "; a comma never groups digits: 1,000,000.5 is written 1000000.5",
     ["§1 Let n be 5.", "§2 If n is less than 1000000.5, say n."]),
    (["§1 Let n be 0.", "§2 For each i from 996 to 1,000, do the following.", "§2.1 Increase n by 1.", "§3 Say n."], "SYNTAX",
     "; a comma never groups digits: 1,000 is written 1000",
     ["§1 Let n be 0.", "§2 For each i from 996 to 1000, do the following.", "§2.1 Increase n by 1.", "§3 Say n."]),
    (["§1 Let n be 5.", "§2 If 1 <= n <= 10, say n."], "SYNTAX",
     "a comparison has two sides, and '<= 10' begins a third: (1 <= x and x <= 10)",
     ["§1 Let n be 5.", "§2 If (1 <= n and n <= 10), say n."]),
    (["§1 Let n be 50.", "§2 If not 1 <= n <= 10, say 5."], "SYNTAX", "begins a third: (1 <= x and x <= 10)",
     ["§1 Let n be 50.", "§2 If not (1 <= n and n <= 10), say 5."]),
    (["§1 Let n be 5.", "§2 If n is at least 1 and at most 10, say n."], "SYNTAX",
     "each side of 'and' is a whole condition, (x is at least 1 and x is at most 10)",
     ["§1 Let n be 5.", "§2 If (n is at least 1 and n is at most 10), say n."]),
    (["§1 Let n be 50.", "§2 If n is less than 1 or greater than 10, say 5."], "SYNTAX",
     "each side of 'or' is a whole condition, (x is less than 1 or x is greater than 10)",
     ["§1 Let n be 50.", "§2 If (n is less than 1 or n is greater than 10), say 5."]),
    (["§1 Let n be 50.", "§2 If n is not at least 1 and at most 10, say 5."], "SYNTAX",
     "a 'not' for both sides stands in front, not (x is at least 1 and x is at most 10)",
     ["§1 Let n be 50.", "§2 If not (n is at least 1 and n is at most 10), say 5."]),
    (["§1 Let n be 5.", "§2 If n is 5 and n is not less than 1 or greater than 10, say n."], "SYNTAX",
     "a 'not' for both sides stands in front, not (x is less than 1 or x is greater than 10)",
     ["§1 Let n be 5.", "§2 If n is 5 and not (n is less than 1 or n is greater than 10), say n."]),
    (["§1 Let n be 5.", "§2 If n is between 1 and 10, say n."], "SYNTAX",
     "nothing: (x is at least 1 and x is at most 10)",
     ["§1 Let n be 5.", "§2 If (n is at least 1 and n is at most 10), say n."]),
    (["§1 Let n be 50.", "§2 If n is 50 and n is not between 1 and 10, say 5."], "SYNTAX",
     "nothing: not (x is at least 1 and x is at most 10)",
     ["§1 Let n be 50.", "§2 If n is 50 and not (n is at least 1 and n is at most 10), say 5."]),
    (["§1 Let n be 5.", "§2 If n is larger than 3, say n."], "SYNTAX", "or 'a is greater than b'",
     ["§1 Let n be 5.", "§2 If n is greater than 3, say n."]),
    (["§1 Let xs be list of 3 copies of 5.", "§2 Say item 1 of xs."], "SYNTAX", "or 'a list of 3 copies of 0'",
     ["§1 Let xs be a list of 3 copies of 5.", "§2 Say item 1 of xs."]),
    (["§1 Let xs be the list 4 and 5.", "§2 Say item 1 + 1 of xs."], "SYNTAX", "in parentheses: item (k + 1) of xs",
     ["§1 Let xs be the list 4 and 5.", "§2 Say item (1 + 1) of xs."]),
    (["§1 Let xs be the list 4 and 5.", "§2 Set item 1 + 1 of xs to 5.", "§3 Say item 2 of xs."], "SYNTAX",
     "in parentheses: item (k + 1) of xs",
     ["§1 Let xs be the list 4 and 7.", "§2 Set item (1 + 1) of xs to 5.", "§3 Say item 2 of xs."]),
    (["§1 Let xs be the list 2 and 3.", "§2 Say item 1 plus item 2 of xs."], "SYNTAX",
     "an item is written 'item N of xs'", ["§1 Let xs be the list 2 and 3.", "§2 Say item 1 of xs plus item 2 of xs."]),
    (["§1 Let lo be 1.", "§2 If 5 is between lo and 10, say 5."], "SYNTAX",
     "nothing: (x is at least 1 and x is at most 10)",
     ["§1 Let lo be 1.", "§2 If (5 is at least lo and 5 is at most 10), say 5."]),
    (["§1 If 5 > 1 and < 9, say 5."], "SYNTAX",
     "each side of 'and' is a whole condition, (x is at least 1 and x is at most 10)",
     ["§1 If (5 > 1 and 5 < 9), say 5."]),
    (["§1 If 5 is even or odd, say 5."], "SYNTAX",
     "each side of 'or' is a whole condition, (x is less than 1 or x is greater than 10)",
     ["§1 If (5 is even or 5 is odd), say 5."]),
    (["§1 Say square of 25.0."], "SYNTAX",
     "'square' cannot begin an expression: its phrase is 'the square root of a'", ["§1 Say the square root of 25.0."]),
    (["§1  Say 5."], "LINE-FORM", "§1 and one space", ["§1 Say 5."]),
    (["§1 Let xs be the list.", "§2 Append 5 to xs.", "§3 Say item 1 of xs."], "SYNTAX", "a list of 0 copies of 0",
     ["§1 Let xs be a list of 0 copies of 0.", "§2 Append 5 to xs.", "§3 Say item 1 of xs."]),
    (["§1 Let xs be the list 4 and 5.", "§2 Say length of xs."], "SYNTAX",
     "'length' cannot begin an expression: its phrase is 'the length of xs'",
     ["§1 Let xs be the list 1, 2, 3, 4 and 5.", "§2 Say the length of xs."]),
    (["§1 Let n be 3.", "§2 While n > 0, at most n times, do the following.", "§2.1 Decrease n by 1.", "§3 Say 5."],
     "SYNTAX", "N a whole number in digits",
     ["§1 Let n be 3.", "§2 While n > 0, at most 3 times, do the following.", "§2.1 Decrease n by 1.", "§3 Say 5."]),
    (["§1 If 1 is 1, do the following.", "  §1.1 Say 5."], "LINE-FORM", "begins without a space",
     ["§1 If 1 is 1, do the following.", "§1.1 Say 5."]),
    (["§1 Let power be 5.", "§2 Say power."], "SYNTAX", "read 'power', a word of the language itself",
     ["§1 Let powers be 5.", "§2 Say powers."]),
    (["§1 Let the sum be 5.", "§2 Say the sum."], "SYNTAX", "read 'sum', a word of the language itself",
     ["§1 Let the total be 5.", "§2 Say the total."]),
    (["§1 Let v be 5.", "§2 Set v to 5.0.", "§3 Say v."], "TYPE", "30 is an int, 30.0 is not",
     ["§1 Let v be 4.0.", "§2 Set v to 5.0.", "§3 Say v."]),
    (["§1 Define rate as 0.", "§2 Notwithstanding §1, define rate as 5.0, provided that true.", "§3 Say rate."], "TYPE",
     "one type: fix here, int before",
     ["§1 Define rate as 0.0.", "§2 Notwithstanding §1, define rate as 5.0, provided that true.", "§3 Say rate."]),
    (["§1 Let k be 1.", "§2 If true, set k to 5.", "§3 We claim that k is 5, given §1 and §2.", "§4 Say k."],
     "PREMISE-TARGET", "where it stands in a block, as a clause of its own",
     ["§1 Let k be 1.", "§2 If true, do the following.", "§2.1 Set k to 5.",
      "§3 We claim that k is 5, given §1 and §2.1.", "§4 Say k."]),
    (["§1 Let k be 5.", "§2 We claim that k is 5.", "§3 We claim that k is odd, given §2, by the owner.", "§4 Say k."],
     "SYNTAX", "a claim's ', by ...' stands before its ', given",
     ["§1 Let k be 5.", "§2 We claim that k is 5.", "§3 We claim that k is odd, by the owner, given §2.", "§4 Say k."]),
    (["§1 Let k be 5.", "§2 We claim that k is 5.", "§3 We claim that k is odd.",
      "§4 We claim that k is 5, given §2, given §3.", "§5 Say k."], "SYNTAX", "', given §1 and §2'",
     ["§1 Let k be 5.", "§2 We claim that k is 5.", "§3 We claim that k is odd.",
      "§4 We claim that k is 5, given §2 and §3.", "§5 Say k."]),
    (["§1 Let k be 3.", "§2 While k < 5, at most 9 times, do the following.", "§2.1 Increase k by 1.",
      "§2.2 We claim that k is positive, by the certificate of §2.", "§3 Say k."], "CERTIFICATE-TARGET",
     "§2 holds this claim: its cost is counted when it has ended",
     ["§1 Let k be 3.", "§2 While k < 5, at most 9 times, do the following.", "§2.1 Increase k by 1.",
      "§3 We claim that k is positive, by the certificate of §2.", "§4 Say k."]),
    # with SPEC §18's sentences. A left-out 'otherwise' was common in what 39 people told an assistant (Radensky, Li and
    # Myers, VL/HCC 2018); the others are guesses
    (["§1 Let vip be true.", "§2 Let fee be 5 if vip.", "§3 Say fee."], "SYNTAX",
     "what is the value in every other case? 'A if C, otherwise B'",
     ["§1 Let vip be true.", "§2 Let fee be 5 if vip, otherwise 0.", "§3 Say fee."]),
    (["§1 Let vip be true.", "§2 Let fee be 5 if vip, else 4.", "§3 Say fee."], "SYNTAX",
     "and the last behind 'otherwise'",
     ["§1 Let vip be true.", "§2 Let fee be 5 if vip, otherwise 4.", "§3 Say fee."]),
    (["§1 Let vip be true.", "§2 Let fee be if vip, 5, otherwise 4.", "§3 Say fee."], "SYNTAX",
     "the value stands before its condition, 'A if C, otherwise B'",
     ["§1 Let vip be true.", "§2 Let fee be 5 if vip, otherwise 4.", "§3 Say fee."]),
    (["§1 Let vip be true.", "§2 Say 5 if vip, otherwise 4."], "SYNTAX",
     "stands behind 'Let X be' and 'Set X to' alone",
     ["§1 Let vip be true.", "§2 Let fee be 5 if vip, otherwise 4.", "§3 Say fee."]),
    (["§1 Say 4.96 to 1 decimal."], "SYNTAX", "'E to N decimals', N in digits, and 'decimals' for 1 too",
     ["§1 Say 4.96 to 1 decimals."]),
    (["§1 Say 4.96 rounded to 1 decimals."], "SYNTAX", "a number with N decimals is 'E to N decimals'",
     ["§1 Say 4.96 to 1 decimals."]),
    (["§1 Let xs be the list 2 and 3.", "§2 Say the sum of xs."], "SYNTAX", "of a list 'the sum of the items of xs'",
     ["§1 Let xs be the list 2 and 3.", "§2 Say the sum of the items of xs."]),
    (["§1 For each x in the list 5, say x."], "SYNTAX", "a loop goes over a list that has a name",
     ["§1 Let xs be the list 5.", "§2 For each x in xs, say x."]),
    (["§1 Let xs be the list 5.", "§2 For each x in xs."], "SYNTAX", "or with a comma and one statement",
     ["§1 Let xs be the list 5.", "§2 For each x in xs, say x."]),
    (["§1 For each i from 5 to 5, do the folowing.", "§1.1 Say i."], "SYNTAX",
     "expected 'do the following' but read 'do the folowing'",
     ["§1 For each i from 5 to 5, do the following.", "§1.1 Say i."]),
    (["§1 Let xs be the list 5.", "§2 For each x of xs, say x."], "SYNTAX", "over a list or a text goes one name, 'For "
     "each x in xs'", ["§1 Let xs be the list 5.", "§2 For each x in xs, say x."]),
    (["§1 For each x of the rows 5, say x."], "SYNTAX", "a row stands in parentheses, one value as well",
     ["§1 For each x of the rows (5), say x."]),
    (["§1 For each x of the rows (4 plus 1), say x."], "SYNTAX", "a row holds written values, and one that is worked out "
     "belongs in a list or a call", ["§1 Let xs be the list 4 plus 1.", "§2 For each x in xs, say x."]),
    (["§1 For each x of the rows (5, 5), say x."], "VALUE-COUNT", "2 values in a row for 1 name; two rows are '(1) and "
     "(2)'", ["§1 For each x of the rows (5), say x."]),
    (["§1 For each a and b of the rows (5, 3), say a."], "VALUE-NAME", "a row has 2 numbers, so each has its name before "
     "it: 'a: ' belongs here", ["§1 For each a and b of the rows (a: 5, b: 3), say a."]),
    (["§1 For each a and b of the rows (a: 5, c: 3), say a."], "VALUE-NAME", "a row has 'b' at this place, not 'c'",
     ["§1 For each a and b of the rows (a: 5, b: 3), say a."]),
    (["§1 For each x of the rows (4.5) and (5), say x."], "TYPE", "'x' is int in this row and fix in the first: 2 is an "
     "int, 2.0 is not", ["§1 For each x of the rows (5.0), say x."]),
    (["§1 Let xs be the list 5.", "§2 For each x and y in xs, say x."], "SYNTAX", "rows of written values are 'of the "
     "rows (1, 2) and (3, 4)'", ["§1 Let xs be the list 5.", "§2 For each x in xs, say x."]),
    (['§1 For each c in "5", say c.'], "SYNTAX", "a loop goes over a text that has a name",
     ['§1 Let t be "5".', "§2 For each c in t, say c."]),
    (['§1 Say the length of "abcde".'], "SYNTAX", "a text is read by its name: 'Let t be' the text, then 'the length of "
     "t'", ['§1 Let t be "abcde".', "§2 Say the length of t."]),
    (['§1 Let t be "3".', '§2 Set item 1 of t to "5".', "§3 Say t."], "TYPE", "a text is read by its characters and "
     "built with 'followed by'", ['§1 Let t be "3".', '§2 Set t to "" followed by 5.', "§3 Say t."]),
    (["§1 Let xs be the list 3 and 5.", "§2 For each x in xs, if x is 5, say x."], "SYNTAX",
     "'if' cannot begin an inline statement: what holds it takes a block",
     ["§1 Let xs be the list 3 and 5.", "§2 For each x in xs, do the following.", "§2.1 If x is 5, say x."]),
    (["§1 To greet with text the name, do the following.", "§1.1 Say 5.", '§2 Greet with "a".'], "SYNTAX",
     "'the' stands before the kind, 'the text name'",
     ["§1 To greet with the text name, do the following.", "§1.1 Say 5.", '§2 Greet with "a".']),
    (["§1 Define total of a and b as a plus b.", "§2 Say total of 5."], "SYNTAX", "a rule takes one value",
     ["§1 Define more of a as a plus 1.", "§2 Say more of 4."]),
    (["§1 To pay with count and price, do the following.", "§1.1 Say count.", "§2 Pay with 5 and 3."], "VALUE-NAME",
     "each has its name before it: 'count: ' belongs here",
     ["§1 To pay with count and price, do the following.", "§1.1 Say count.", "§2 Pay with count: 5 and price: 3."]),
]


def slips_missed(compiled):
    bad = []
    for lines, code, words, _ in SLIPS:
        e = compiled(prog(*lines)).error
        if e is None or e.code != code or words not in e.msg:
            bad.append("%r: %s" % (lines[-1], e and e.msg))
    return bad


def slip_rows():
    """The words of a refusal: no part of the contract, and what a newcomer has to go on."""
    bad = slips_missed(compile_bytes)
    row(not bad, "messages: %d slips of newcomers are refused in words that say what to write" % len(SLIPS),
        "; ".join(bad[:3]))
    outs = []
    for _, _, _, lines in SLIPS:
        comp = compile_bytes(prog(*lines))
        outs.append(comp.error.code if not comp.ok else bytes(Interp(comp.prog, comp.an, comp.law_seal,
                                                                     comp.text_seal).run().out).decode())
    row(all(o in ("5\n", "5.0\n") for o in outs), "messages: written as the message has it, each of them runs and "
        "says 5", [o for o in outs if o not in ("5\n", "5.0\n")][:3])
    told = {}
    for w, phrase in SYNTAX.PHRASE_HEADS.items():
        alone = compile_bytes(prog("§1 Let a be 5.0.", "§2 Say %s a." % w)).error
        told[w] = alone is not None and alone.msg.endswith(": its phrase is '%s'%s" % (
            phrase, "; or '%s'" % SYNTAX.MEANT[w] if w in SYNTAX.MEANT else "")) and compile_bytes(prog(
                "§1 Decimals are floats.", "§2 Let a be %s." % ("5" if w in ("quotient", "remainder") else "5.0"),
                "§3 Let b be 2.", "§4 Let xs be the list 1 and 2.", "§5 Say %s." % phrase,
                "§6 Say %s." % SYNTAX.MEANT.get(w, phrase))).ok
    row(all(told.values()), "messages: a word that begins a phrase only after 'the' is refused with its phrase written "
        "out, and each of the %d phrases compiles as it is written there" % len(told), [w for w in told if not told[w]])
    kept, SYNTAX.COMPARES = SYNTAX.COMPARES, ()
    try:
        bad = slips_missed(compile_bytes)
    finally:
        SYNTAX.COMPARES = kept
    plant("a-message-that-does-not-help", len(bad) == 2, "with the parser blind to a second comparison: %s" % bad)
    for name, attr, blind, n in (("a-percent-sign-unexplained", "NO_SIGN", {}, 2),
                                 ("a-grouped-number-unexplained", "grouped", lambda toks, at: "", 3)):
        kept = getattr(SYNTAX, attr)
        setattr(SYNTAX, attr, blind)
        try:
            bad = slips_missed(compile_bytes)
        finally:
            setattr(SYNTAX, attr, kept)
        plant(name, len(bad) == n, "without it: %s" % "; ".join(bad)[:200])
    # and the number is said only where there is one: at the place where the grammar stopped, its groups of three whole
    others = ("Say 10,00", "Say 1, 000", "Say 1 ,000", "Say 1000,000", "Say the length of the list 1,000 and 2, 5", "Say 5 5", "Say 1.5,000",
              "Say 0,500", "Let xs be the list 100,200 300", "Let xs be the list 1,200 foo")

    def told_wrongly():
        told = {x: compile_bytes(prog("§1 %s." % x)).error for x in others}
        return ["%s: %s" % (x, e) for x, e in told.items() if e is None or "groups" in e.msg]
    wrong = told_wrongly()
    row(not wrong, "messages: digits that no comma groups in threes, a decimal comma, and the items of a list before the "
        "place refused are not told of a grouped number", "; ".join(wrong))
    for name, old, new, n in (("a-group-before-the-place-refused", "for k in (at - 2, at - 1):",
                               "for k in range(max(0, at - 3), min(at + 1, len(toks) - 2)):", 2),
                              ("a-decimal-comma-read-as-a-group", ' or toks[k].text.startswith("0"):', ":", 1),
                              ("a-blank-before-the-comma-overlooked", "a.end == b.at and ", "", 1)):
        kept = SYNTAX.grouped
        SYNTAX.grouped = planted("src/orlog/syntax.py", [(old, new)]).grouped
        try:
            wrong = told_wrongly()
        finally:
            SYNTAX.grouped = kept
        plant(name, len(wrong) == n, "; ".join(wrong)[:220])


def tiny_rows():
    """A decimal of which nothing is left has a note of its own among those on rounded decimals, which most programs
    draw."""
    laws = [("fixed", "0.0000000001", "0.0", 1), ("fixed", "0.0000000002", "0.00000000023283064365386962890625", 0),
            ("fixed", "0.0", "0.0", 0), ("floats", "0.%s1" % ("0" * 330), "0.0", 1),
            ("floats", "0.0000000001 > 0.0", "true", 0)]

    def missed():
        out = []
        for decimals, say, prints, notes in laws:
            c = compile_bytes(prog("§1 Decimals are %s." % decimals, "§2 Say %s." % say))
            got = bytes(Interp(c.prog, c.an, c.law_seal, c.text_seal).run().out).decode("utf-8").rstrip("\n")
            if (got, sum(n["note"] == "STORED-AS-ZERO" for n in c.an.notes)) != (prints, notes):
                out.append("%s: %s" % (say[:20], got))
        return out
    row(not missed(), "front end: a decimal other than 0.0 that is stored as 0.0 is noted as such, a Fix and a Float; one "
        "that keeps a digit is not", "; ".join(missed()))
    kept, SEMA.Analysis.gone = SEMA.Analysis.gone, lambda *a: None
    try:
        silent = missed()
    finally:
        SEMA.Analysis.gone = kept
    plant("a-lost-decimal-not-said", len(silent) == 2, "with the analysis silent both go unsaid: " + "; ".join(silent))


def note_kind_rows():
    """Two notes on what is right by the language and seldom meant: the root of a whole number, a loop that counts down."""
    roots = [("Say the square root of 2.", 1), ("Say the square root of 2.0.", 0), ("Say the square root of 2 as a fixed.", 0),
             ("Say the square root of 16 plus 0.5.", 1), ("Say the square root of (4 plus 5).", 1),
             ("Say the square root of the square root of 81.", 2), ("Define r as the square root of 2.", 1)]
    turns = [("from 5 to 1", 1), ("from 1 to 1", 0), ("from 1 to 5", 0), ("from -1 to -3", 1), ("from -3 to -1", 0),
             ("from 1 to -1", 1), ("from n to 1", 0), ("from 3 minus 1 to 1", 0)]

    def missed():
        out = []
        for text, want in roots:
            c = compile_bytes(prog("§1 " + text))
            got = [n for n in c.an.notes if n["note"] == "WHOLE-ROOT"] if c.ok else None
            if got is None or len(got) != want or any("x as a fixed" not in n["rule"] for n in got):
                out.append("%s: %s" % (text, c.error if got is None else len(got)))
        c = compile_bytes(prog("§1 Decimals are floats.", "§2 Say the square root of 2."))
        if [n["rule"].endswith("x as a float") for n in c.an.notes] != [True]:
            out.append("with floats: %s" % c.an.notes)
        for text, want in turns:
            c = compile_bytes(prog("§1 Let n be 7.", "§2 For each i %s, do the following." % text, "§2.1 Say i."))
            it = Interp(c.prog, c.an, c.law_seal, c.text_seal).run()
            got = sum(n["note"] == "NO-TURN" for n in c.an.notes)
            if got != want or want and it.out:      # it says that nothing runs: nothing does
                out.append("%s: %d" % (text, got))
        return out
    row(not missed(), "front end: each square root of a whole number, and a loop whose written bounds give no turn, is "
        "noted; the root of a decimal, a loop that runs and bounds that are not written numbers are not", "; ".join(
            missed()))
    for name, old, new in (
            ("a-whole-root-not-said", 'if e.op == "sqrt" and ta == "int":', "if False:"),
            ("a-loop-without-a-turn-not-said", "if lo is not None and hi is not None and lo > hi:", "if False:"),
            ("a-loop-of-one-turn-said-to-have-none", "hi is not None and lo > hi:", "hi is not None and lo >= hi:")):
        front = sys.modules["orlog.front"]
        kept, front.Analysis = front.Analysis, planted("src/orlog/sema.py", [(old, new)]).Analysis
        try:
            bad = missed()
        finally:
            front.Analysis = kept
        plant(name, bool(bad), "under the plant: " + "; ".join(bad)[:200])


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


# A numeral is as long as its author writes it (SPEC §2), whatever the host's limit on int() is.
BIG, NOUGHTS = "7" * 5000, "0" * 5000
LONG_NUMERALS = [
    ("an integer", ["§1 Say %s." % BIG], "LITERAL-RANGE"),
    ("a one after 5000 zeros", ["§1 Say %s1." % NOUGHTS], "OK"),
    ("a decimal's fraction", ["§1 Say 0.%s." % BIG], "OK"),
    ("a decimal's whole part", ["§1 Say %s.5." % BIG], "LITERAL-RANGE"),
    ("a While's bound", ["§1 While false, at most %s times, do the following." % BIG, "§1.1 Say 1."], "FUEL"),
    ("a label", ["§%s Say 1." % BIG], "NUMBERING"),
    ("a label of zeros and a one", ["§%s1 Say 1." % NOUGHTS], "OK"),
    ("a reference", ["§1 We claim that true, given §%s." % BIG], "UNKNOWN-CLAUSE"),
]


def long_numeral_rows():
    host = sys.get_int_max_str_digits() if hasattr(sys, "get_int_max_str_digits") else None

    def wrong():
        bad = []
        if host is not None:
            sys.set_int_max_str_digits(640)         # the least a host can set
        try:
            for what, lines, want in LONG_NUMERALS:
                try:
                    c = compile_bytes(prog(*lines))
                    got = "OK" if c.ok else c.error.code
                except ValueError:
                    got = "a ValueError"
                if got != want:
                    bad.append("%s: %s, not %s" % (what, got, want))
        finally:
            if host is not None:
                sys.set_int_max_str_digits(host)
        return bad
    bad = wrong()
    row(not bad, "numerals of 5000 digits: %d texts are read, or refused by name, under the least limit a host can set"
        % len(LONG_NUMERALS), "; ".join(bad))
    if host is None:
        return                                      # a CPython without that limit: int() reads them all
    syn, saved = sys.modules["orlog.syntax"], SEMA.whole
    SEMA.whole = syn.whole = int
    try:
        bad = wrong()
    finally:
        SEMA.whole = syn.whole = saved
    plant("numerals-read-by-int", len(bad) == 7 and all("ValueError" in b for b in bad), "with the digits given to "
          "int() whole, %d of the %d texts end in a ValueError (a reference is compared as text)" % (
              len(bad), len(LONG_NUMERALS)))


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
    ("LIST-TOO-LONG", prog("§1 Say 1.", "§2 Let xs be a list of 16777217 copies of 0.", "§3 Say the length of xs.")),
]
# the bound of a list in each runtime, and without it
NO_LIST_BOUND = {"python": ("_LIST_MAX = 1 << 24\n", "_LIST_MAX = 1 << 62\n"),
                 "c99": ("#define ORL_LIST_MAX   ((uint64_t)1 << 24)\n", "#define ORL_LIST_MAX   ((uint64_t)1 << 62)\n"),
                 "rust": ("pub const ORL_LIST_MAX: usize = 1 << 24;\n", "pub const ORL_LIST_MAX: usize = 1 << 62;\n")}


def runtime_refusal_rows(arb):
    for code, raw in RUNTIME_REFUSALS:
        comp, w, ref = arb.arbitrate(raw, "refuse-" + code.lower())
        st = w.get("reference", {}).get("status", "")
        # every backend that ran agreeing, not merely none dissenting: a backend that did not build is neither (the
        # reporting pass's finding 8)
        ok = comp.ok and st.startswith("REFUSED %s " % code) and len(w["agreeing"]) == len(arb.backends)
        row(ok, "runtime refusal %s: the reference and [%s] stop at the same event with the same code"
            % (code, ",".join(w.get("agreeing", []))), "" if ok else json.dumps(w.get("mismatch_notes"))[:400])
    law = prog("§1 Say 1.", "§2 Let xs be a list of %d copies of 0." % (2 ** 61 - 1), "§3 Say the length of xs.")
    for b in arb.backends:                  # so long a list that no host has room for it: nothing is filled
        old, new = NO_LIST_BOUND[b]
        w = Arbiter(arb.workdir, backends=(b,), mutate=mutate_with(b, lambda src: src.replace(old, new))).arbitrate(
            law, "no-bound")[1]
        plant("a-runtime-without-the-bound-of-a-list-%s" % b, w["agreeing"] == [] and b in w["stopped"] + w["dissenting"],
              "it does not agree: %s, %s" % (w["dissent_kind"], w["mismatch_notes"][0].get("detail", "")[:140]))


def list_text_rows():
    """A text past 2^24 bytes is refused (SPEC §7), so the reference writes a list's text no further than that: the
    backends refuse at once, where 2^24 copies of the smallest float would be 18 GB of text."""
    whole = 22 * 800000

    def written(module):
        return len(module.fmt([N.I64_MIN] * 800000, ("list", "int")))
    got = written(INTERP)
    ok = N.TEXT_MAX < got <= N.TEXT_MAX + 22
    row(ok, "a list whose text would pass 2^24 bytes is written on the reference no further than the item that passes "
        "them (%d bytes of %d)" % (got, whole), "" if ok else "past the bound by %d bytes" % (got - N.TEXT_MAX))
    got = written(planted("src/orlog/interp.py", [("                break\n        return bytes(buf",
                                                   "                pass\n        return bytes(buf")]))
    plant("list-text-written-whole", got == whole, "with the stop taken out, all %d bytes are written before the "
          "refusal" % got)


# ------------------------------------------------------------------ chains longer than CPython's nested calls
def chained(n):
    """n rules that each name the one before, then n procedures that each perform the one before."""
    rules = ["§1 Define r1 as 1."] + ["§%d Define r%d as r%d plus 1." % (k, k, k - 1) for k in range(2, n + 1)]
    procs = ["§%d To p1, do the following." % (n + 1), "§%d.1 Say r%d." % (n + 1, n)]
    for k in range(2, n + 1):
        procs += ["§%d To p%d, do the following." % (n + k, k), "§%d.1 Perform p%d." % (n + k, k - 1)]
    return prog(*rules + procs + ["§%d Perform p%d." % (2 * n + 1, n)])


def chain_length_rows(workdir):
    """No sentence bounds a chain (§13 bounds one statement's tree), so the host's limit on nested calls, 1,000 by
    default, must not decide whether a law runs; and a run leaves that limit as it found it. The C and Rust programs
    have no such limit."""
    n, limit = 1200, sys.getrecursionlimit()
    law = chained(n)
    want = "COMPLETED, %r, agreeing ['python']" % (b"%d\n" % n)

    def seen(mutate=None):
        try:
            comp, w, ref = Arbiter(workdir, backends=("python",), mutate=mutate).arbitrate(law, "chained")
            got = "%s, %r, agreeing %s" % (w["reference"]["status"], bytes(ref.out), w["agreeing"])
        except RecursionError as e:
            got = "RecursionError: %s" % e
        if sys.getrecursionlimit() != limit:
            got += "; the host's limit was %d and is now %d" % (limit, sys.getrecursionlimit())
        return got
    got = seen()
    row(got == want, "chains: %d procedures that each perform the one before, over %d rules that each name the one "
        "before, run on the reference and on the Python backend alike" % (n, n), "" if got == want else got)
    got = seen(mutate_with("python", lambda src: src.replace("_sys.setrecursionlimit(", "str(")))
    plant("chain-limit-not-raised-python", got == want.replace("['python']", "[]"), "with the generated program's "
          "limit left at the host's, the program does not agree: " + got)
    comp = compile_bytes(law)

    def alone(edits=(), an=comp.an):
        interp = planted("src/orlog/interp.py", edits).Interp if edits else Interp
        try:
            return interp(comp.prog, an, comp.law_seal, comp.text_seal).run().status
        except (RecursionError, AttributeError) as e:
            return "%s: %s" % (type(e).__name__, e)
    got = alone([("        sys.setrecursionlimit(max(_HOST + _NEEDS))\n    try:\n", "    try:\n")])
    plant("chain-limit-not-raised-reference", got.startswith("RecursionError"), "with the reference's limit left at "
          "the host's, the run ends in a traceback: " + got)
    # A law read back from its bytes (research/law-sufficiency's decoders) comes with its rules, overrides and claims.
    bare = type("ReadBack", (), {k: getattr(comp.an, k) for k in ("rules", "overrides", "claims")})
    got = alone(an=bare)
    row(got == "COMPLETED", "chains: the reference runs them on an analysis that holds only what a law does", got)
    got = alone([("sum(isinstance(c.stmt, ProcDef) for c in self.prog.top)", "len(self.an.procs)")], bare)
    plant("chain-count-not-of-the-law", got.startswith("AttributeError"), "with the chain counted on the front end's "
          "own table, a law read back does not run: " + got)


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
          and m1.group(3) == "0" and len(planted) == len(caught) == 6)
    row(ok, "independence: the runtime vectors and those of 'to N decimals', every one generated by the reference, "
        "agree with a second derivation that never imports it (%s of %s lines derived, 0 differ), with %s hand-worked "
        "cases and with two published SHA-256 digests; its %d plants caught, four of them mistakes that the reference "
        "and its vectors would share "
        "(tests/vectors_independent.py)" % (m1.group(1) if m1 else "?", m1.group(2) if m1 else "?",
                                            m2.group(1) if m2 else "?", len(caught)),
        "" if ok else (r.stdout[-600:] + r.stderr[-600:]))


def x87_rows(workdir, backends):
    """32-bit x86 with SSE1 alone: clang gives FLT_EVAL_METHOD 0, yet every double operation runs on the x87 stack and
    is rounded twice. The header must refuse that build. Only its preprocessing is asked for: no 32-bit library.
    SSE2 is asked for by name: Debian's clang 19 leaves it out of -march=pentium4 for a 32-bit target."""
    if "c99" not in backends:
        return
    import subprocess

    def says(header):
        out = {}
        for name, more in (("pentium3", []), ("pentium3 -msse2", ["-msse2"])):
            r = subprocess.run(["clang"] + C_FLAGS + ["--target=i386", "-march=pentium3"] + more + ["-E", header],
                               cwd=ROOT, capture_output=True, text=True, stdin=subprocess.DEVNULL)
            out[name] = [l.strip()[-80:] for l in r.stderr.splitlines() if ": error: \"orlog_rt.h: " in l]
        return out
    got = says("rt_c/orlog_rt.h")
    ok = len(got["pentium3"]) == 1 and "needs SSE2" in got["pentium3"][0] and not got["pentium3 -msse2"]
    row(ok, "the C header refuses a 32-bit x86 build without SSE2 (-march=pentium3) by its own #error, and does not "
        "refuse one with it (-msse2)", "" if ok else str(got)[:300])
    guard, bare = "#if (defined(__i386__) || defined(_M_IX86)) &&", os.path.join(workdir, "no-sse2-guard.h")
    text = read("rt_c/orlog_rt.h").decode("utf-8")
    with open(bare, "wb") as fh:
        fh.write(text.replace(guard, "#if 0 &&").encode("utf-8"))
    got = says(os.path.relpath(bare, ROOT).replace(os.sep, "/"))
    plant("c-header-trusts-flt-eval-method", text.count(guard) == 1 and not got["pentium3"], "with the guard taken "
          "out the pentium3 build is refused by nothing in the header: %s" % got)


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
    used, cwds = run_two(constant)
    plant("arbiter-shares-a-run-folder", len(used) == 2 and not isolated(used, cwds),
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


def two_compilers(edits=()):
    """A build under a clock of three seconds whose compiler, a stand-in, starts a second process and waits for it; the
    second adds a byte to a file 120 times, one each twentieth of a second. (whether the clock ended them both, what was
    seen): the second had begun, was not let run to its end, and adds nothing after the arbiter's answer."""
    import time
    module = planted(ARBITER_PY, [('cmd = ["clang"] + self.c_flags', "cmd = STAND_IN + self.c_flags")] + list(edits))
    with tempfile.TemporaryDirectory(prefix="orlog-two-", ignore_cleanup_errors=True) as tmp:
        beats, python = os.path.join(tmp, "beats"), [sys.executable, "-I", "-B"]
        for name, text in (("second.py", "import time\nfor _ in range(120):\n    with open(%r, 'ab') as fh:\n"
                                         "        fh.write(b'.')\n    time.sleep(0.05)\n" % beats),
                           ("first.py", "import subprocess\nsubprocess.run(%r)\n" % (
                               python + [os.path.join(tmp, "second.py")]))):
            with open(os.path.join(tmp, name), "wb") as fh:
                fh.write(text.encode("utf-8"))
        module.STAND_IN = python + [os.path.join(tmp, "first.py")]
        w = module.Arbiter(tmp, backends=("c99",), timeout=3).arbitrate(prog("§1 Say 1."), "hon-two")[1]
        seen = []
        for _ in range(2):
            seen.append(os.path.getsize(beats) if os.path.exists(beats) else 0)
            time.sleep(0.5)
    ok = 0 < seen[0] == seen[1] < 120 and w["dissent_kind"] == "BUILD-FAILED" and "stopped after 3 s" in w[
        "mismatch_notes"][0]["detail"]
    return ok, "%s; %d of 120 bytes at the arbiter's answer, %d half a second later" % (w["dissent_kind"], *seen)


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
        # a compiler that works on and on: a stand-in, first on PATH, that takes three seconds and builds nothing
        import subprocess
        slow = os.path.join(workdir, "stand-in-slow")
        os.makedirs(slow, exist_ok=True)
        with open(os.path.join(slow, "slow.c"), "wb") as fh:
            fh.write(SLOW_C)
        subprocess.run(["clang", "slow.c", "-o", "clang.exe" if os.name == "nt" else "clang"], cwd=slow,
                       capture_output=True)

        def slow_build(arbiter_cls):
            saved = os.environ.get("PATH", "")
            os.environ["PATH"] = slow + os.pathsep + saved
            try:
                w = arbiter_cls(workdir, backends=("c99",), timeout=1).arbitrate(prog("§1 Say 1."), "hon-slow")[1]
            finally:
                os.environ["PATH"] = saved
            return w["build_failed"], [n["detail"] for n in w["mismatch_notes"]]
        got = slow_build(Arbiter)
        want = (["c99"], ["RuntimeError: c99 build stopped after 1 s (a wall clock: host-dependent)"])
        row(got == want, "arbiter: a build that passes the wall clock is stopped as a run is, and the note names the "
            "clock: BUILD-FAILED, %s" % want[1][0], "" if got == want else str(got)[:200])
        got = slow_build(planted(ARBITER_PY, [("clocked(cmd, self.timeout, ", "clocked(cmd, None, ")]).Arbiter)
        plant("a-build-without-a-clock", got != want, "with no clock on the build, the arbiter waited for as long as the "
              "compiler worked: " + str(got[1])[:80])
        ok, told = two_compilers()
        row(ok, "arbiter: a compiler that works in a second process, as clang does when it also links, is ended with that "
            "process by the wall clock", "" if ok else told)
        ok, told = two_compilers([("r = clocked(cmd, self.timeout, ", "r = subprocess.run(cmd, capture_output=True, "
                                   "text=True, timeout=self.timeout, ")])
        plant("the-clock-ends-one-process", not ok, "with subprocess.run's own clock the second process goes on: " + told)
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
    # a rule is worked out again at each use, so a chain of rules that each name the one before twice doubles its
    # operations with every rule: this one Say holds 786,431 of them, and the budget is not looked at among them
    lines = ["§1 Define r1 as 1."] + ["§%d Define r%d as the larger of r%d and r%d." % (k, k, k - 1, k - 1)
                                       for k in range(2, 20)] + ["§20 Say r19."]
    got = []
    for last in ([], ["§21 Say 1."]):
        comp = compile_bytes(prog(*lines + last))
        it = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal, budget=10 ** 5)
        try:
            got.append("%s after %d operations" % (it.run().status, it.ops))
        except INTERP.HostStop as e:
            got.append(str(e))
    ok = got == ["COMPLETED after 786431 operations",
                 "STOPPED-BY-HOST after 786431 counted operations (budget 100000)"]
    row(ok, "host budget: the check is made before each statement (SPEC §12): one Say over 19 doubled rules goes past a "
        "budget of 10^5 and ends, and the statement after it is not run", "" if ok else str(got))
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

    def torn_ok(refused, code, out):
        return (refused is not None and refused.startswith("LEDGER-BROKEN at line 2") and code == 1
                and out.startswith("LEDGER-BROKEN at line 2"))
    ok = torn_ok(refused, r.returncode, r.stdout) and not r.stderr.strip()
    row(ok, "ledger: a ledger torn in mid-line is refused whole, LEDGER-BROKEN at line 2, by the reader and by "
        "'orl.py court' (exit 1, no traceback); none of it is read", "" if ok else "%s | exit %s | %s" % (
            refused, r.returncode, (r.stdout + r.stderr)[-300:]))

    # the other wrong reading, planted in the reader itself: a torn last line is dropped without a word
    skips = planted(COURT_PY, [('            raise LedgerBroken(i, "the last line has no final newline (a torn write is '
                                'never read)")\n', "            continue\n")])
    try:
        kept, refused = len(skips.read_ledger(torn)), None
    except skips.LedgerBroken as e:
        kept, refused = 0, str(e)
    code, out = orl_cli("court", os.path.join(ROOT, "examples", "collatz.orl"), "--ledger", torn, "--backends",
                        backends[0], "--workdir", workdir, court=skips)
    plant("ledger-skips-torn-lines", not torn_ok(refused, code, out), "a reader that skips the torn line returns %d "
          "entry and drops line 2 without a word, and orl.py court exits %s, so the row fails" % (kept, code))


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
          "refusal may come from what else its clause works out', and that clause works out nothing else")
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


def run_words_rows(workdir, backends):
    """What orl.py run tells a person whose law is refused: the reason, and at run time the clause by its label. The
    number in a run's status is the receipt's own count of clauses, and is easily taken for a label."""
    laws = {"reserved": (prog("§1 Say 1.", "§2 Let power be 5."), "reserved           REFUSED SYNTAX at line 2\n"
                         "    expected a name, read 'power', a word of the language itself\n"),
            "label": (prog("§1 If true, do the following.", "§1.1 Say 7 divided by 2.", "§2 Say 1."),
                      "    refused at §1.1, line 2: Say 7 divided by 2.\n"),
            "blank": (b"\n\n" + prog("§1 Say 7 divided by 2."), "    refused at §1, line 3: Say 7 divided by 2.\n")}

    def missed(orl=None):
        out = []
        for name, (raw, want) in laws.items():
            path = os.path.join(workdir, name + ".orl")
            with open(path, "wb") as fh:
                fh.write(raw)
            code, said = orl_cli("run", path, "--backends", backends[0], "--workdir", workdir, orl=orl)
            if want not in said or code != (1 if name == "reserved" else 5):
                out.append("%s: %s %r" % (name, code, said))
        return out
    row(not missed(), "orl.py run: a refused text prints its reason, and a run refused at clause 2 names §1.1, line 2 and "
        "its words; blank lines at the head of the file are counted", "; ".join(missed())[:400])
    silent = planted("orl.py", [('            print("    " + w["refusal"]["message"])\n', ""),
                                ('        if ref.status.startswith("REFUSED "):', "        if False:")])
    plant("run-says-code-and-number-only", len(missed(silent)) == 3, "as it was before, neither is said: " +
          "; ".join(missed(silent))[:240])

    noted = {"quote": (b"\n" + prog("§1 Say “a “b” c”.", "§2 Say “a “b” c”."),
                       "LEFT-QUOTE-CLOSES at line 2, column 11: "),
             "read": (b"\n" + prog("§1 Let n be the absolute value of 3 minus 5.",
                                   "§2 Say 7 divided by n rounded to an integer."),
                      "READ-AS at §2: Say 7 divided by n rounded to an integer. read as Say 7 divided by (n rounded")}

    def unsaid(orl=None):
        out = []
        for name, (raw, want) in noted.items():
            path = os.path.join(workdir, name + ".orl")
            with open(path, "wb") as fh:
                fh.write(raw)
            for cmd in ("run", "court", "check"):
                code, said = orl_cli(cmd, path, *(() if cmd == "check" else (
                    "--backends", backends[0], "--workdir", workdir)), orl=orl)
                notes = [x[9:] for x in said.splitlines() if x.startswith("    NOTE ")]
                ok = not notes if (name, cmd) == ("quote", "check") else len(notes) == 1 and notes[0].startswith(want)
                if code != 1 or not ok or cmd != "run" and "REFUSED %s\n" % compile_bytes(raw).error not in said:
                    out.append("%s %s: %s %s" % (cmd, name, code, said[:60] if ok else notes))
        return out
    bad = unsaid()
    row(not bad, "orl.py run, court and check: under a refusal stands what was noted of the refused line, a quotation "
        "that closed a text and how a sentence was read, and nothing of another line; check has said the door's part",
        "; ".join(bad))
    for name, away, n in (
            ("a-refusal-without-its-notes", [
                ("            say_notes(comp)\n            write_witness", "            write_witness"),
                ("        say_notes(comp)\n        return 1\n    if ref", "        return 1\n    if ref")], 4),
            ("a-refused-line-miscounted", [(" + (comp.canon.lead if comp.canon.text is not None else 0)\n", "\n")], 5)):
        bad = unsaid(planted("orl.py", away))
        plant(name, len(bad) == n, "%d of 6: %s" % (len(bad), "; ".join(b[:80] for b in bad[:3])))


def conflict_words_rows(workdir):
    """orl.py run and court: under a RULE-CONFLICT the rule, its two values and the clauses that give them; and in the
    court a premise that is a definition and that the claim does not reach."""
    laws = {
        "two": (["§1 Define the fee as 5.", "§2 Define the fee as 7.", "§3 Say the fee."],
                "'fee' has two values here: 5 by §1 and 7 by §2; "),
        "third": (["§1 Let n be 3.", "§2 Define rate as 0.5.", "§3 Define rate as n divided by 6.0.",
                   "§4 Define rate as 0.25, provided that n is odd.", "§5 Say rate."],
                  "'rate' has two values here: 0.5 by §2 and 0.25 by §4; "),
        "beaten": (["§1 Define word as \"a\".", "§2 Notwithstanding §1, define word as \"%s\"." % ("b" * 70),
                    "§3 Define other as 1.", "§4 Define word as \"c\", unless false.", "§5 Say word."],
                   "'word' has two values here: \"%s\" ... by §2 and \"c\" by §4; " % ("b" * 60)),
        "same": (["§1 Define fee as 5.", "§2 Define fee as 4 plus 1.", "§3 Say fee."], None),
        "behind a block": (["§1 For each i from 1 to 2, do the following.", "§1.1 Let j be i.", "§2 Define fee as 5.",
                            "§3 Define fee as 7.", "§4 Say fee."], "'fee' has two values here: 5 by §2 and 7 by §3; ")}
    like = "b" * 27 + "in "
    for name, one, two, want in (                   # through run alone: the court prints by the same function
            ("alike for 70 letters", '"%sin May"' % ("b" * 70), '"%sin June, %s"' % ("b" * 70, "c" * 70),
             '... "%sMay" by §1 and ... "%sJune, %s" ... by §2; ' % (like, like, "c" * 24)),
            ("longer by one, at 60", '"%s"' % ("b" * 60), '"%s"' % ("b" * 61),
             '... "%s" by §1 and ... "%s" by §2; ' % ("b" * 30, "b" * 31)),
            ("a blank at the end", '"fee"', '"fee "', '"fee" by §1 and "fee " by §2; '),
            ("an empty text", '""', '"fee"', '"" by §1 and "fee" by §2; '),
            ("yes and no", "true", "false", "true by §1 and false by §2; "),
            ("sixty letters, whole", '"%s"' % ("b" * 60), '"c"', '"%s" by §1 and "c" by §2; ' % ("b" * 60))):
        laws[name] = (["§1 Define word as %s." % one, "§2 Define word as %s." % two, "§3 Say word."],
                      "'word' has two values here: " + want, "run")
    for name, one, two, want in (
            ("two floats", "1.5", "2.5", "1.5 by §2 and 2.5 by §3; "),
            ("not a number, twice", "0.0 / 0.0", "the square root of -1.0",
             "NaN by §2 and NaN by §3 (a NaN equals nothing, not itself either); ")):
        laws[name] = (["§1 Decimals are floats.", "§2 Define r as %s." % one, "§3 Define r as %s." % two, "§4 Say r."],
                      "'r' has two values here: " + want, "run")
    five = ("§1 Let a be 1.", "§2 Let b be 2.", "§3 Define c as 3.", "§4 Define d as a.",
            "§5 We claim that a is positive, by computation, given §1.")
    block = ("§1 For each i from 1 to 2, do the following.", "§1.1 Let j be i.", "§2 Let a be 1.", "§3 Let d be 2.")
    premises = [(five, "§6", "§1", "none"), (five, "§6", "§1 and §2", "§2"), (five, "§6", "§2, §3 and §4", "§2, §3"),
                (five, "§6", "§4 and §5", "none"), (block, "§4", "§2 and §3", "none"),
                (block[:3] + ("§3 Let b be 2.", "§4 Define d as 1."), "§5", "§2, §3 and §4", "§3")]
    noted = (["§1 For each i from 1 to 2, do the following.", "§1.1 Say i.", "§2 Say the square root of 2.",
              "§3 For each j from 5 to 1, do the following.", "§3.1 Say j."],
             ["    NOTE WHOLE-ROOT at §2: the root of a whole number read as a whole number, rounded down (",
              "    NOTE NO-TURN at §3: from 5 to 1 read as no turn at all ("])
    told = "    named_not_reached %s: named as a premise, and the condition does not depend on it"

    def missed(orl=None, court=None):
        out = []
        path = os.path.join(workdir, "conflict-words.orl")
        for name, (lines, want, *only) in laws.items():
            with open(path, "wb") as fh:
                fh.write(prog(*lines))
            for cmd in only or ("run", "court"):
                said = orl_cli(cmd, path, "--backends", "python", "--workdir", workdir, orl=orl)[1]
                got = [x for x in said.splitlines() if x.startswith("    the rule ")]
                if len(got) != (want is not None) or got and want not in got[0]:
                    out.append("%s %s: %s" % (cmd, name, got))
        for before, at, given, idle in premises:
            with open(path, "wb") as fh:
                fh.write(prog(*before, "%s We claim that a plus d is at least 2, by computation, given %s." % (at, given)))
            said = orl_cli("court", path, "--backends", "python", "--workdir", workdir, orl=orl, court=court)[1]
            got = [x for x in said.splitlines() if x.startswith("    named_not_reached")]
            if got != ([] if idle == "none" else [told % idle]):
                out.append("given %s: %s" % (given, got))
        with open(path, "wb") as fh:
            fh.write(prog(*noted[0]))
        for cmd in ("run", "court"):
            said = orl_cli(cmd, path, "--backends", "python", "--workdir", workdir, orl=orl, court=court)[1]
            got = [x for x in said.splitlines() if x.startswith("    NOTE ")]
            if sorted(x[:len(y)] for x, y in zip(sorted(got), sorted(noted[1]))) != sorted(noted[1]) or len(got) != 2:
                out.append("%s, two notes: %s" % (cmd, got))
        return out
    bad = missed()
    row(not bad, "orl.py run and court: a conflict names its rule, the first value and the one that differs, each with its "
        "clause, a text in quotes, a long value from shortly before the place where the two differ; the court names a "
        "definition given as a premise that the condition does not depend on, and no other; the "
        "notes on a whole root and on a loop without a turn are printed; each clause by its label", "; ".join(bad)[:500])
    for name, kw, n in (
            ("a-conflict-without-its-values", dict(orl=planted("orl.py", [("    if ref.conflict:\n", "    if False:\n")])), 16),
            ("a-conflict-of-texts-without-quotes", dict(orl=planted("orl.py", [
                ("part if text else part", "part if False else part")])), 7),
            ("a-whole-value-said-to-go-on", dict(orl=planted("orl.py", [("len(v) > at + 60", "len(v) >= at + 60")])), 1),
            ("two-nan-shown-without-a-word", dict(orl=planted("orl.py", [("not itself either)\" if a == b", "not itself either)\" if False")])), 1),
            ("a-long-value-cut-at-its-start", dict(orl=planted("orl.py", [
                ("        at = 0 if differ < 60 else differ - 30\n", "        at = 0\n")])), 2),
            ("a-difference-one-letter-behind-the-cut", dict(orl=planted("orl.py", [
                ("0 if differ < 60 else", "0 if differ <= 60 else")])), 1),
            ("an-idle-premise-not-said", dict(court=planted(COURT_PY, [("            if idle:\n", "            if False:\n")])), 3),
            ("an-idle-premise-by-its-number", dict(court=planted(COURT_PY, [
                ('", ".join("§" + clause_label[c] for c in idle)', '", ".join("§" + str(c) for c in idle)')])), 1),
            ("every-definition-called-idle", dict(court=planted(COURT_PY, [(' if c not in sl["reaches"]]', "]")])), 6),
            ("two-kinds-of-note-not-printed", dict(orl=planted("orl.py", [
                ('             if n["note"] != "LITERAL-ROUNDED" and', '             if n["note"] == "READ-AS" and')])), 2),
            ("two-kinds-of-note-said-to-be-stored", dict(orl=planted("orl.py", [
                ('"read" if n["note"] in ("READ-AS", "WHOLE-ROOT", "NO-TURN") else', '"read" if n["note"] == "READ-AS" else')])),
             2)):
        bad = missed(**kw)
        plant(name, len(bad) == n, "%d answers wrong: %s" % (len(bad), "; ".join(bad)[:200]))
    front = sys.modules["orlog.front"]
    for name, module, attr, old, new in (
            ("a-conflict-by-the-clauses-number", ARB, "Interp", "[(x.label, fmt(y, x.stmt.expr.type))",
             "[(str(x.id), fmt(y, x.stmt.expr.type))"),
            ("a-whole-root-by-the-clauses-number", front, "Analysis", '{"note": "WHOLE-ROOT", "clause": c.label,',
             '{"note": "WHOLE-ROOT", "clause": str(c.id),'),
            ("no-turn-by-the-clauses-number", front, "Analysis", '{"note": "NO-TURN", "clause": c.label,',
             '{"note": "NO-TURN", "clause": str(c.id),')):
        kept = getattr(module, attr)
        rel = "src/orlog/interp.py" if attr == "Interp" else "src/orlog/sema.py"
        setattr(module, attr, getattr(planted(rel, [(old, new)]), attr))
        try:
            bad = missed()
        finally:
            setattr(module, attr, kept)
        plant(name, len(bad) == 2, "%d answers wrong: %s" % (len(bad), "; ".join(bad)[:200]))


def help_rows():
    """orl.py --help: the one place a newcomer can ask for the commands. It had named seven and said nothing of any."""
    def missing(orl=None):
        text = orl_cli("--help", orl=orl)[1]
        # a command's lines run to the next command's or to an empty one; whether they are indented depends on Python
        said = {cmd: re.findall(r"--[a-z-]+", lines) for cmd, lines in re.findall(
            r"(?ms)^ *python orl\.py ([a-z-]+) (.*?)(?=^ *python orl\.py |^ *$)", text)}
        out = []
        for cmd in re.search(r"\{([a-z,-]+)\}", text).group(1).split(","):
            options = set(re.findall(r"--[a-z-]+", orl_cli(cmd, "--help", orl=orl)[1])) - {"--help"}
            out += [cmd] if cmd not in said else ["%s %s" % (cmd, o) for o in sorted(options) if o not in said[cmd]]
        return out
    row(not missing(), "orl.py --help: each command, with every option it takes", "; ".join(missing()))
    bare = planted("orl.py", [("description=__doc__, ", "")])
    plant("a-help-that-names-only", len(missing(bare)) == 7, "without the usage text: " + "; ".join(missing(bare)))
    short = planted("orl.py", [(" [--witness DIR] [--workdir DIR]", " [--witness DIR]"),
                               ("--claim LABEL (or --claim-id N)", "--claim-id N"),
                               ("ratify-theorem NAME --note TEXT [--ledger PATH]", "ratify-theorem NAME --note TEXT")])
    plant("a-help-without-an-option", missing(short) == ["run --workdir", "ratify --claim", "ratify-theorem --ledger"],
          "each taken out where another command, or a longer name, still has it: " + "; ".join(missing(short)))


def console_rows(workdir):
    """orl.py where the console lacks a letter, as an output sent to a file does on Windows without PYTHONUTF8."""
    import io
    path = os.path.join(workdir, "letters.orl")
    with open(path, "wb") as fh:
        fh.write(prog('§1 Say "Ørlǫg" followed by 7 divided by 2.'))

    def second_line(orl):
        out = io.TextIOWrapper(io.BytesIO(), encoding="ascii")
        try:
            with contextlib.redirect_stdout(out):
                orl.main(["run", path, "--backends", "python", "--workdir", workdir])
        except UnicodeEncodeError:
            return "UnicodeEncodeError"
        out.flush()
        return out.buffer.getvalue().decode("ascii").splitlines()[1]
    want = '    refused at \\xa71, line 1: Say "\\xd8rl\\u01ebg" followed by 7 divided by 2.'
    got = second_line(ORL)
    row(got == want, "orl.py: a letter the console lacks is printed by its number, and ends no command", got)
    strict = second_line(planted("orl.py", [('sys.stdout.reconfigure(errors="backslashreplace")', "pass")]))
    plant("a-strict-console", strict == "UnicodeEncodeError", "without that the command ends in " + strict)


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


def e21_peaks(plant, template, lowered=None):
    """Peak memory of the C backend on a program run with 4, then 32 rebuilds (red team E21, rt_c finding 8). lowered: a
    planted lowering in place of lower.py's."""
    import shutil
    import subprocess
    from orlog.arbiter import generate
    from orlog.lower import Lowered
    peaks = []
    for n in (4, 32):
        lines = [l % n if "%d" in l else l for l in template]
        src = generate("c99", (lowered or Lowered)(compile_bytes(prog(*lines))))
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
        """Build into home, then start the program: (how, 'exit N'), or (how, why it was not started)."""
        try:
            cmd, how, _ = a.build("c99", src, home)
        except RuntimeError as e:
            return "build raised RuntimeError: %s" % str(e)[:160], "not started"
        try:
            r = a.run(cmd, tag, cwd=home)
            return how, r.get("stopped") or "exit %s" % r["exit"]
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
            r = a.run(cmd, tag, cwd=rel)
            return rel, r.get("stopped") or "exit %s" % r["exit"]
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
            r = a.run(cmd, tag, cwd=home)
            out["res"] = r.get("stopped") or "exit %s" % r["exit"]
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


E21_STATEMENTS = ["§1 Let t be \"x\".", "§2 For each i from 1 to 22, do the following.", "§2.1 Set t to t followed by t.",
                  "§3 Let xs be a list of 500000 copies of 1.", "§4 Let u be t.", "§5 Let ys be xs.",
                  "§6 For each j from 1 to 1, do the following."]


def statement_peaks(backend, generate):
    """(exit status, peak memory) of one backend's program after 4, then 24 pairs of statements: one reads a text of
    4 MiB, one a list of 500,000 items. They stand in a loop of one turn: a second turn would write over what the first
    had made, and at the top a program may be cut into several functions."""
    import subprocess
    from orlog.arbiter import RS_FLAGS
    from orlog.lower import Lowered
    peaks = []
    for n in (4, 24):
        pairs = ["§6.%d Set %s." % (k + 1, "ys to xs" if k % 2 else "u to t") for k in range(2 * n)]
        src = generate(Lowered(compile_bytes(prog(*E21_STATEMENTS + pairs))))
        with tempfile.TemporaryDirectory(prefix="orlog-e21-") as tmp:
            with open(os.path.join(tmp, "p.src"), "wb") as fh:
                fh.write(src.encode("utf-8"))
            cmd = [sys.executable, "-I", "-B", "p.src"]
            if backend == "rust":
                subprocess.run(["rustc"] + RS_FLAGS + ["--crate-name", "p", "p.src", "-o", "p.exe"], cwd=tmp,
                               capture_output=True)
                cmd = [os.path.join(tmp, "p.exe")]
            peaks.append(child_peak(cmd + ["out.bin", "receipt.txt"], tmp))
    return peaks


def statement_memory_rows(backends):
    """Red team E21 for the two other programs: a statement's texts and lists end with the statement."""
    if not {"python", "rust"} & set(backends):
        return
    from orlog.arbiter import RS_RT
    MB = 1 << 20

    def grown(**gens):
        """The backends whose peak grows, or whose program fails, and what was seen."""
        peaks = {b: statement_peaks(b, gen) for b, gen in sorted(gens.items()) if b in backends}
        grew = [b for b, ((r1, p), (r2, q)) in peaks.items() if r1 or r2 or not p or q - p >= 16 * MB]
        return grew, ", ".join("%s %d and %d MiB" % (b, p // MB, q // MB) for b, ((_, p), (_, q)) in peaks.items())
    grew, said = grown(python=ARB.gen_py.generate, rust=lambda low: ARB.gen_rs.generate(low, RS_RT))
    row(not grew, "memory: the peak of each program that owns its values is flat as 4 and then 24 pairs of statements "
        "each read a 4 MiB text and a 500,000-item list (%s)" % said, "it grows with the statements" if grew else "")
    kept = [("temp_scopes(f)\n", "{None: f.temps}\n")]     # every temporary the function's, as before the repair
    py, rs = planted("src/orlog/gen_py.py", kept), planted("src/orlog/gen_rs.py", kept)
    grew, said = grown(python=py.generate, rust=lambda low: rs.generate(low, RS_RT))
    plant("temporaries-kept-to-the-functions-end", grew == [b for b in ("python", "rust") if b in backends], "with every "
          "temporary the function's own, the peak of each grows with the statements: " + said)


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


# SPEC §17's three refusals, each taken away or misread: (name, module, old, new)
SECTION17_AWAY = [
    ("by-after-given", "syntax", "                if given:\n                    raise OrlogError(\"SYNTAX\", self.line, "
     "\"a claim's", "                if False:\n                    raise OrlogError(\"SYNTAX\", self.line, \"a claim's"),
    ("by-after-two-premises", "syntax", "                if given:\n                    raise OrlogError(\"SYNTAX\", "
     "self.line, \"a claim's", "                if given and len(premises) < 2:\n                    raise "
     "OrlogError(\"SYNTAX\", self.line, \"a claim's"),
    ("a-certificate-after-given", "syntax", "                if given:\n                    raise OrlogError(\"SYNTAX\", "
     "self.line, \"a claim's", "                if given and not self.at(\"by\", \"the\", \"certificate\"):\n"
     "                    raise OrlogError(\"SYNTAX\", self.line, \"a claim's"),
    ("a-second-given", "syntax", "                given = True\n", ""),
    ("a-second-given-behind-a-by", "syntax", "                if given:\n                    raise OrlogError(\"SYNTAX\", "
     "self.line, \"a claim has one", "                if given and not named:\n                    raise "
     "OrlogError(\"SYNTAX\", self.line, \"a claim has one"),
    ("a-holder-is-a-target", "sema", "                if holds(tgt, c):", "                if False:"),
    ("a-holder-under-a-theorem-is-a-target", "sema", "                if holds(tgt, c):",
     "                if len(o) == 2 and holds(tgt, c):"),
    ("holds-one-level-only", "sema", "    while c is not None:\n        if above is c or",
     "    for c in [k for k in (c, c.parent) if k]:\n        if above is c or"),
    ("holds-to-twenty-levels", "sema", "    while c is not None:\n        if above is c or",
     "    n = 0\n    while c is not None and n < 21:\n        n += 1\n        if above is c or"),
    ("holds-without-its-otherwise", "sema", "or above is c.head:",
     "or above is c.head and any(c is arm for _, _, arm in above.stmt.arms):"),
    ("holds-without-its-else-ifs", "sema", "or above is c.head:",
     "or above is c.head and above.stmt.els is not None and above.stmt.els[1] is c:"),
    ("an-if-with-an-otherwise-is-no-target", "sema", "or above is c.head:", "or getattr(above.stmt, \"els\", None):"),
    ("a-list-of-any-length", "sema", "            if len(e.items) > N.LIST_MAX:", "            if False:"),
    ("a-list-of-truth-values-of-any-length", "sema", "            if len(e.items) > N.LIST_MAX:",
     "            if len(e.items) > N.LIST_MAX and target != \"bool\":"),
    ("a-list-of-2^24-refused", "sema", "            if len(e.items) > N.LIST_MAX:",
     "            if len(e.items) >= N.LIST_MAX:"),
    ("the-number-before-the-items", "sema", "            ts = [self.expr(c, x) for x in e.items]",
     "            if len(e.items) > N.LIST_MAX:\n                self.err(\"LITERAL-RANGE\", c, \"\")\n"
     "            ts = [self.expr(c, x) for x in e.items]"),
    ("the-number-before-the-common-type", "sema", "            ts = [self.expr(c, x) for x in e.items]",
     "            ts = [self.expr(c, x) for x in e.items]\n            if len(e.items) > N.LIST_MAX:\n"
     "                self.err(\"LITERAL-RANGE\", c, \"\")"),
    ("a-text-counted-in-letters", "sema", 'len(e.value.encode("utf-8")) > N.TEXT_MAX', "len(e.value) > N.TEXT_MAX"),
]


# beside the twin's cases, and not the twin's: texts that a reader of the change asked for, at a list bound of 5 items
SECTION17_MORE = [
    ("a second given behind a by", ("§1 Let k be 1.", "§2 Let j be 2.", "§3 We claim that true, by the owner, given §1, "
                                    "given §2."), "SYNTAX"),
    ("a second given that names the same", ("§1 Let k be 1.", "§2 We claim that true, by the owner, given §1, given §1."),
     "SYNTAX"),
    ("a by behind two premises", ("§1 Let k be 1.", "§2 Let j be 2.", "§3 We claim that true, given §1 and §2, by the "
                                  "owner."), "SYNTAX"),
    ("a certificate behind a given", ("§1 Let k be 1.", "§2 Say k.", "§3 We claim that true, given §1, by the certificate "
                                      "of §2."), "SYNTAX"),
    ("the parts in their order", ("§1 Let k be 1.", "§2 Let j be 2.", "§3 Say k.", "§4 We claim that true, by the "
                                  "certificate of §3 under the theorem \"t\", given §1 and §2."), None),
    ("a holder named with a theorem", ("§1 For each i from 1 to 2, do the following.", "§1.1 We claim that true, by the "
                                       "certificate of §1 under the theorem \"t\"."), "CERTIFICATE-TARGET"),
    ("a holder 23 levels up", tuple("§%s If true, do the following." % ".".join("1" * k) for k in range(1, 24)) + (
        "§%s We claim that true, by the certificate of §1." % ".".join("1" * 24),), "CERTIFICATE-TARGET"),
    ("five truth values", ("§1 Let xs be the list true, true, true, true, true.",), None),
    ("six truth values", ("§1 Let xs be the list true, true, true, true, true, true.",), "LITERAL-RANGE"),
    ("six texts", ("§1 Let xs be the list \"a\", \"b\", \"c\", \"d\", \"e\", \"f\".",), "TYPE"),
]


def section17_rows(compare_probes):
    """SPEC §17: the twin's round-4 cases, worked by hand before the reference had the three refusals."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("twin_bound4", os.path.join(ROOT, "twin", "bound4.py"))
    bound4 = importlib.util.module_from_spec(spec)          # its cases only: the twin itself is not loaded
    spec.loader.exec_module(bound4)
    cases = [c for c in bound4.C if c[5] is None]           # the others ask for a reading the twin did not take

    def at_the_edge():
        out, kept = [], (N.LIST_MAX, N.TEXT_MAX)
        try:
            for name, bounds, text, want, _, _ in cases:
                N.LIST_MAX, N.TEXT_MAX = bounds
                c = compile_bytes(text.encode("utf-8"))
                if not c.ok:
                    got = c.error.code
                else:
                    it = Interp(c.prog, c.an, c.law_seal, c.text_seal).run()
                    got = bound4.ran(bytes(it.out).decode("utf-8"), it.ops, it.events, it.status)
                if got != want:
                    out.append("%s: %s, not %s" % (name, got, want))
        finally:
            N.LIST_MAX, N.TEXT_MAX = kept
        return out

    def more():
        out, kept = [], N.LIST_MAX
        try:
            N.LIST_MAX = 5
            for name, clauses, want in SECTION17_MORE:
                c = compile_bytes(prog(*clauses))
                got = None if c.ok else c.error.code
                if got != want:
                    out.append("%s: %s, not %s" % (name, got, want))
        finally:
            N.LIST_MAX = kept
        return out

    def worked():
        same, kept, diffs, total, error = compare_probes.compare(folder="probes4")
        return total, ([error] if error else []) + [d[0] for d in diffs]
    total, bad = worked()
    row(total == 70 and not bad, "spec: the twin's %d round-4 probes (SPEC §17) come out as the twin worked them before the "
        "reference had the three refusals" % total, "; ".join(bad))
    edge = at_the_edge()
    row(N.LIST_MAX == N.TEXT_MAX == 1 << 24 and len(cases) == 52 and not edge, "spec: the bound of a list and "
        "of a text literal is 2^24, and at a bound of 5 items or 6 bytes the twin's %d worked cases come out as the twin "
        "worked them (a literal of 2^24 items itself is too large to compile here)" % len(cases), "; ".join(edge[:4]))
    others = more()
    row(not others, "spec: %d more texts on SPEC §17, not the twin's: a second given behind a by, a holder 23 levels up or "
        "named with a theorem, a list of truth values" % len(SECTION17_MORE), "; ".join(others[:4]))
    saved = FRONT.parse_program, FRONT.Analysis
    for name, module, old, new in SECTION17_AWAY:
        if module == "syntax":
            FRONT.parse_program = misreading(old, new)
        else:
            FRONT.Analysis = planted("src/orlog/sema.py", [(old, new)]).Analysis
        try:
            bad = worked()[1] + at_the_edge() + more()
        finally:
            FRONT.parse_program, FRONT.Analysis = saved
        plant("section17-" + name, bool(bad), "under the plant %d cases differ, %s first" % (len(bad), bad[:1]))
    # the claim rewritten in §17's order is the claim it was: its law, its seal and so its ratifications
    old_order = ["§1 Let x be 1.", "§2 We claim that x is 1.", "§3 We claim that x is odd.",
                 "§4 We claim that x is 1, given §2, given §3, by the owner."]
    new_order = old_order[:3] + ["§4 We claim that x is 1, by the owner, given §2 and §3."]
    FRONT.parse_program = misreading(
        "                given = True\n", "")
    try:
        before = compile_bytes(prog(*old_order))
    finally:
        FRONT.parse_program = saved[0]
    now, refused = compile_bytes(prog(*new_order)), compile_bytes(prog(*old_order))
    row(before.ok and now.ok and before.law == now.law and not refused.ok, "spec: a claim that had its parts in another "
        "order, rewritten as SPEC §17 asks, keeps the law's bytes, and with them its seal", str(refused.error))


# SPEC §18, misread: (name, module, old, new). Each front end or reference so changed must differ from the twin's cases
SECTION18_AWAY = [
    ("a-half-toward-zero", "interp", "(size % 1 >= Fraction(1, 2))", "(size % 1 > Fraction(1, 2))"),
    ("a-zero-keeps-its-minus", "interp", 'sign = "-" if q < 0 and digits.strip("0") else ""',
     'sign = "-" if q < 0 else ""'),
    ("an-inexact-quotient-refused", "syntax", 'both = (a.a, a.b) if isinstance(a, Bin) and a.op == "/" else (a, None)',
     "both = (a, None)"),
    ("ten-decimals", "sema", "DIGITS_MAX = 9 ", "DIGITS_MAX = 10 "),
    ("no-decimals", "sema", "if not 1 <= e.digits", "if not 0 <= e.digits"),
    ("the-list-as-it-becomes", "interp", "for x in list(items(self.env[s.src.id])):", "for x in items(self.env[s.src.id]):"),
    ("no-event-for-an-item", "interp",
     "                self.ev(b\"A\", cid, struct.pack(\">I\", s.var.id) + enc_value(x, s.var.type))\n", ""),
    ("a-turn-counts-nothing", "interp", "whatever the body does to it\n                self.ops += 1\n",
     "whatever the body does to it\n"),
    ("a-sum-from-the-end", "interp", "for x in self.env[e.var.id]:", "for x in reversed(self.env[e.var.id]):"),
    ("a-sum-refused-at-its-end", "interp", 'total = self.arith("+", e.type, total, x, cid)', "total = total + x"),
    ("every-condition-asked", "interp", "                if self.eval(cid, cond):\n                    return "
     "self.eval(cid, value)\n", "                if self.eval(cid, cond) and [self.eval(cid, c) for _, c in e.cases]:\n"
     "                    return self.eval(cid, value)\n"),
    ("the-cases-promoted", "sema", "if kind is not None and t != kind:", "if kind is not None and t != kind and not "
     "{t, kind} <= set(NUMERIC):"),
    ("alike-is-one-type", "sema", "or {v.type, vi.type} <= set(NUMERIC)]", "]"),
    ("a-name-is-never-asked-for", "sema", "if said is None and len(alike) > 1:", "if False:"),
    ("any-name-will-do", "sema", "if said is not None and said != vi.name:", "if False:"),
    ("a-value-may-be-set", "sema", "vi = self.declare(c, name, typ, loop=True)", "vi = self.declare(c, name, typ)"),
    ("a-call-is-no-target", "sema", "isinstance(tgt.stmt, Perform) and tgt.stmt.args", "False"),
    ("any-call-is-a-target", "sema", "isinstance(tgt.stmt, Perform) and tgt.stmt.args",
     "isinstance(tgt.stmt, Perform)"),
    ("definitions-of-two-kinds", "sema", "if self.rule_takes.setdefault(s.name, takes) != takes:",
     "if self.rule_takes.setdefault(s.name, takes) and False:"),
    ("an-item-of-a-rule", "syntax", 'if self.at("of") and not self.bare:', 'if self.at("of"):'),
    ("bare-inside-parentheses", "syntax", "saved, self.bare = self.bare, False", "saved = self.bare"),
    ("a-value-is-a-comparison", "syntax", "            said.append(self.said_name())\n            return "
     "self.cat_expr()", "            said.append(self.said_name())\n            return self.expr()"),
    ("a-value-worked-out-at-each-definition", "interp", "                        self.env[d.stmt.var.id] = v",
     "                        self.env[d.stmt.var.id] = self.eval(cid, e.arg)"),
]

# SPEC §19, misread, as SECTION18_AWAY is for §18
SECTION19_AWAY = [
    ("rows-from-the-last", "interp", "            for row in s.rows:\n", "            for row in reversed(s.rows):\n"),
    ("a-value-of-a-row-counts-nothing", "interp", "                for e, vi in zip(row, s.vars):\n"
     "                    self.ops += 1\n", "                for e, vi in zip(row, s.vars):\n"),
    ("no-event-for-a-value-of-a-row", "interp",
     "                    self.ev(b\"A\", cid, struct.pack(\">I\", vi.id) + enc_value(v, vi.type))\n"
     "                self.body(c, s.body)\n", "                self.body(c, s.body)\n"),
    ("a-character-is-a-byte", "interp", '[ch.encode("utf-8") for ch in v.decode("utf-8")]',
     '[bytes([b]) for b in v]'),
    ("the-text-as-it-becomes", "interp", "            for x in list(items(self.env[s.src.id])):   # the list as it is "
     "now, whatever the body does to it\n", "            for x in (items(self.env[s.src.id])[k] for k in range(100) "
     "if k < len(items(self.env[s.src.id]))):\n"),
    ("a-row's-names-unasked", "sema", "if word is None and kinds.count(kind) > 1:", "if False:"),
    ("any-name-in-a-row", "sema", "if word is not None and word != vi.name:", "if False:"),
    ("a-row-of-any-length", "sema", "        if len(row) != len(names):\n", "        if False:\n"),
    ("a-row's-types-unasked", "sema", "            elif t != vi.type:\n                self.err(\"TYPE\", c, \"'%s' is %s "
     "in this row", "            elif False:\n                self.err(\"TYPE\", c, \"'%s' is %s in this row"),
    ("rows-of-mixed-numbers", "sema", "            elif t != vi.type:\n", "            elif t != vi.type and not {t, "
     "vi.type} <= set(NUMERIC):\n"),
    ("a-row's-name-may-be-set", "sema", "s.vars = [self.declare(c, name, None, loop=True) for name in s.names]",
     "s.vars = [self.declare(c, name, None) for name in s.names]"),
    ("rows-are-no-target", "sema", "(Claim, Let, SetS, Change, Define, ForRows)) and not (",
     "(Claim, Let, SetS, Change, Define)) and not ("),
    ("two-minuses-in-a-row", "syntax", "        self.i += minus\n        tok = self.peek()\n",
     "        self.i += minus\n        while self.op(\"-\"):\n            self.i += 1\n        tok = self.peek()\n"),
    ("a-comma-ends-the-rows", "syntax", 'while self.op(",") and self.at("@,", "@("):', "while False:"),
    ("rows-as-spelled", "syntax", 'self.eat("of", "the", "rows", hint=', 'self.eat("of", "the", *["rows"] * (self.peek('
     '2) is not None and self.peek(2).text == "rows") or ["Rows?"], hint='),
    ("a-text-has-no-items", "sema", 'if not is_list(vi.type) and vi.type != "text":', "if not is_list(vi.type):"),
]

# one law of SPEC §19's sentences, and what it says, worked by hand
SECTION19_LAW = [
    '§1 For each name, count, price and paid of the rows ("Tea", count: 2, price: 240, true), ("Røst", count: -1, '
    'price: 95, false) and ("", count: 0, price: - 7, true), do the following.',
    '§1.1 Say name followed by " " followed by count times price followed by " " followed by paid.',
    "§2 Let total be 0.0.",
    "§3 For each x of the rows (1.5), (-0.25), (0.0), increase total by x.",
    "§4 Say total.",
    '§5 Let word be "né¢€😀x".',                             # 1, 2, 2, 3, 4 and 1 bytes
    "§6 For each c in word, do the following.",             # over the text as it was
    '§6.1 Set word to (item 1 of word) followed by c.',     # n and c: two characters
    '§6.2 Say c followed by "|" followed by the length of word.',
    '§7 Say word followed by " " followed by item 2 of word.',
    '§8 Let turned be "".',
    '§9 For each c in word, set turned to c followed by turned.',
    "§10 Say turned.",
    "§11 To spell with the text t, do the following.",
    "§11.1 Say the length of t.",
    "§11.2 For each c in t, say c.",
    '§12 Spell with "e\u0301".',                             # an e and the accent behind it: two characters
    '§13 Let none be "".',
    '§14 For each c in none, say "never".',
    "§15 Say the length of none.",
    "§16 Define the head of the text t as item 1 of t.",
    '§17 Say (the head of "ðag") followed by the head of "€5".',
    "§18 We claim that total is 1.25, given §2 and §3.",
    '§19 Set word to item 2 of word.',                      # one character of the text that it replaces
    "§20 Say word.",
    "§21 Say item 2 of word.",                              # INDEX-OUT-OF-RANGE
]
SECTION19_SAYS = ("Tea 480 true\nRøst -95 false\n 0 true\n1.25\nn|2\né|2\n¢|2\n€|2\n😀|2\nx|2\nnx x\nxn\n2\ne\n\u0301\n"
                  "0\nð€\nx\n").encode("utf-8")
# the first and the last character of each length in UTF-8 that the door lets into a text, the last one a private one
SECTION19_EDGES = "~\u00a1\u07ff\u0800\ud7fb\ue000\ufffd\U00010000\U000e0100\U0010fffd"

# one law of SPEC §18's sentences, and what it says, worked by hand
SECTION18_LAW = [
    "§1 Let xs be the list 3, 1 and 2.",
    "§2 For each x in xs, append x to xs.",                 # over the list as it was: 3, 1, 2, 3, 1, 2
    "§3 Say the sum of the items of xs.",                   # 12
    "§4 For each x in xs, do the following.",               # each item as it was: 3, 1, 2, 3, 1, 2
    "§4.1 Set item 6 of xs to x plus item 6 of xs.",        # 2 + 12 = 14, for item 6 is read as it is now
    "§5 Say xs.",
    '§6 Let word be "few" if the length of xs is less than 3, "some" if the length of xs is less than 7, "more" if the '
    'length of xs is less than 9, otherwise "many".',       # two of the conditions hold; the first of them decides
    "§7 Say word.",
    '§8 Say 1 divided by 8 to 2 decimals followed by " " followed by 0 minus 0.04 to 1 decimals.',      # 0.125, -0.04
    "§9 To bill with text name, count and truth value paid, do the following.",
    '§9.1 Say name followed by " " followed by count followed by " " followed by paid.',
    '§10 Bill with "Tea", count: 3 and true.',
    "§11 Define the double of n as n times 2.",
    "§12 Say the double of the double of 5.",
    "§13 For each i from 1 to 3, say i.",
]
SECTION18_SAYS = b"12\n[3, 1, 2, 3, 1, 14]\nsome\n0.13 0.0\nTea 3 true\n20\n1\n2\n3\n"
# a rule that takes a text and may give it back, used twice in one statement: each use has a value of its own. The first
# five clauses give the same bytes on every run under the plant that stores the value in one buffer
SECTION18_TWICE = [
    "§1 Define the echo of the text s as s.",
    '§2 Define the title of the text code as "Anna", provided that code is "a".',
    '§3 Define the title of the text code as code, unless code is "a".',
    '§4 Say (the echo of "defg") followed by the echo of "abc".',
    '§5 Say (the echo of "abc") is the echo of "abd".',
    '§6 Say (the title of "b") followed by " meets " followed by the title of "c".',
    '§7 Say (the echo of the echo of "x") followed by (the title of "a") followed by the echo of "yy".',
    '§8 We claim that (the echo of "abc") is not the echo of "abd".',
    '§9 Let t be "one".',
    '§10 Set t to (the echo of t) followed by (the echo of "two") followed by the echo of t.',
    "§11 Say t.",
    "§12 To pair with text left and text right, do the following.",
    '§12.1 Say (the echo of left) followed by "/" followed by the echo of right.',
    '§13 Pair with left: the echo of "p" and right: the echo of "qrs".',
]
SECTION18_TWICE_SAYS = b"defgabc\nfalse\nb meets c\nxAnnayy\nonetwoone\np/qrs\n"
E21_ONE = ["§1 Let t be \"x\".", "§2 For each i from 1 to 22, set t to t followed by t.",
           "§3 For each k from 1 to %d, set t to t followed by \"\".", "§4 Say \"done\"."]


# numbers from what users of Java, C, C#, Rust, Python and JavaScript reported about rounding to decimals, and a few
# beside them: what is written, the decimals, and what has to be said. The last was worked out with exact fractions
# from the binary64 that is stored, a half away from zero.
REPORTED = (
    ("1.005", 2, "1.00"), ("2.675", 2, "2.67"), ("1.245", 2, "1.25"), ("8.345", 2, "8.35"), ("12.465", 2, "12.46"),
    ("0.8055", 3, "0.805"), ("1.45", 1, "1.4"), ("0.15", 1, "0.1"), ("0.25", 1, "0.3"), ("0.35", 1, "0.3"),
    ("0.155", 2, "0.15"), ("0.165", 2, "0.17"), ("1.125", 2, "1.13"), ("0.125", 2, "0.13"), ("2.5", 1, "2.5"),
    ("0.45", 1, "0.5"), ("1.255", 2, "1.25"), ("10.235", 2, "10.23"), ("(-1.005)", 2, "-1.00"),
    ("(-0.0000001)", 2, "0.00"), ("(-0.004)", 2, "0.00"), ("(-0.005)", 2, "-0.01"), ("0.0", 3, "0.000"),
    ("1000000000000000128.0", 1, "1000000000000000128.0"),
    ("123456789012345680000.0", 2, "123456789012345683968.00"), ("0.000001", 7, "0.0000010"), ("0.5", 1, "0.5"),
    ("0.05", 1, "0.1"), ("0.95", 1, "0.9"), ("0.995", 2, "0.99"), ("9.995", 2, "9.99"), ("99.995", 2, "100.00"),
    ("179769313486231570000000000000000000000.0", 1, "179769313486231560513751483725947863040.0"),
    ("5000000000000.05", 1, "5000000000000.0"), ("0.285", 2, "0.28"), ("4.35", 1, "4.3"), ("1.15", 1, "1.1"))


def deepest_law():
    """A text at both bounds of SPEC §12: `Otherwise, if` down to a label of 24 parts, then a value by cases whose
    condition nests 24 deep around a sum. Its Python program has 99 levels of indentation, as many as CPython takes."""
    lines, label = ["§1 Let xs be the list 1, 2.", "§2 Let b be true."], "3"
    for depth in range(1, 25):
        lines.append("§%s If b is false, say 1." % label)
        head, _, last = label.rpartition(".")
        label = (head + "." if head else "") + str(int(last) + 1)
        if depth < 24:
            lines.append("§%s Otherwise, if b, do the following." % label)
            label += ".1"
    e = "false or b and the sum of the items of xs is 3"
    for _ in range(23):
        e = "false or b and (%s)" % e
    return prog(*(lines + ["§%s Otherwise, if b, set b to false if not b, %s if b, otherwise false." % (label, e),
                           "§5 Say b."]))


def twin_cases(folder, count, says, label, away):
    """The cases that the twin's author worked by hand in one round, against the reference; and against the reference
    with each misreading of `away` planted into it, which has to show in a case."""
    import compare_probes

    def worked():
        same, kept, diffs, total, error = compare_probes.compare(folder=folder)
        return total, ([error] if error else []) + [d[0] for d in diffs]
    total, bad = worked()
    row(total == count and not bad, says % total, "; ".join(bad[:6]))
    saved = FRONT.parse_program, FRONT.Analysis, compare_probes.Interp
    for name, module, old, new in away:
        if module == "syntax":
            FRONT.parse_program = misreading(old, new)
        elif module == "sema":
            FRONT.Analysis = planted("src/orlog/sema.py", [(old, new)]).Analysis
        else:
            compare_probes.Interp = planted("src/orlog/interp.py", [(old, new)]).Interp
        try:
            bad = worked()[1]
        except Exception as e:                  # a plant that ends in no verdict is caught by that
            bad = ["%s: %s" % (type(e).__name__, str(e)[:80])]
        finally:
            FRONT.parse_program, FRONT.Analysis, compare_probes.Interp = saved
        plant(label + name, bool(bad), "under the plant %d cases differ, %s first" % (len(bad), bad[:1]))


def section19_rows(arb, workdir, backends):
    """SPEC §19: loops over rows of written data, and texts read by their characters. The twin's round-6 cases were
    worked by hand while the reference was given the section, neither author with a look at the other's work."""
    twin_cases("probes6", 124, "spec: the twin's %d round-6 probes (SPEC §19), their event records too, come out as the "
               "twin worked them without a look at the reference", "section19-", SECTION19_AWAY)
    page = read("research/rust-core/LAW-FORMAT-0-DRAFT-12.md").decode("utf-8").split("```\n")
    text, law = page[-4].encode("utf-8"), page[-2].encode("utf-8")
    row(compile_bytes(text).law == law, "law format: draft 12's worked law, with the forms of SPEC §19, is what the "
        "front end writes for its text", "")
    kept, FRONT.law_bytes = FRONT.law_bytes, planted("src/orlog/sema.py", [(
        '" ".join("(%d %s)" % (vi.id, vi.type) for vi in s.vars)', '" ".join("%d" % vi.id for vi in s.vars)')]).law_bytes
    try:
        wrong = compile_bytes(text).law
    finally:
        FRONT.law_bytes = kept
    plant("law-of-rows-without-types", wrong != law, "the worked law of draft 12 is not what this front end writes")
    law = prog(*SECTION19_LAW)
    comp, w, ref = arb.arbitrate(law, "section19")
    ok = (comp.ok and bytes(ref.out) == SECTION19_SAYS and ref.status == "REFUSED INDEX-OUT-OF-RANGE 26"
          and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends))
    row(ok, "SPEC §19: one law of its sentences says what was worked by hand, on the reference and [%s]" % ",".join(
        w.get("agreeing", [])), "" if ok else str(comp.error if not comp.ok else (ref.status, w.get(
            "mismatch_notes") or bytes(ref.out).decode("utf-8", "replace")))[:400])
    for name, clause, old, new in (
            ("a-row's-values-without-events", "§1", '        self.emit("write", self.var_ref(vi), x)\n        self.emit('
             '"ev_assign", cid, vi)\n', '        self.emit("write", self.var_ref(vi), x)\n'),
            ("rows-begin-at-the-second", "§1", '        self.emit("const", k, "int", 1)\n',
             '        self.emit("const", k, "int", 2)\n'),
            ("a-text-kept-too-late", "§6", '                self.emit("text_next" if text else "at", x, items, k)\n',
             '                if text:\n                    self.emit("text_keep", items, src)\n                self.emit('
             '"text_next" if text else "at", x, items, k)\n')):
        kept, ARB.Lowered = ARB.Lowered, planted("src/orlog/lower.py", [(old, new)]).Lowered
        try:
            _, w, _ = Arbiter(workdir, backends=(backends[0],)).arbitrate(law, "plant-lower-" + name)
        finally:
            ARB.Lowered = kept
        n = (w["mismatch_notes"] or [{}])[0]
        plant("lower-" + name, w["dissenting"] == [backends[0]] and n.get("clause") == clause, "dissenting %s, first "
              "divergent event %s at %s: reference %s, backend %s" % (w["dissenting"], n.get("first_divergent_event"),
                                                                     n.get("clause"), n.get("reference_payload"),
                                                                     n.get("backend_payload")))
    edges = prog('§1 Let t be "%s".' % SECTION19_EDGES, "§2 Say the length of t.", "§3 For each c in t, say c.",
                 "§4 For each k from 1 to the length of t, say item k of t.")
    want = ("10\n" + "".join(c + "\n" for c in SECTION19_EDGES) * 2).encode("utf-8")
    comp, w, ref = arb.arbitrate(edges, "section19-edges")
    ok = comp.ok and bytes(ref.out) == want and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends)
    row(ok, "SPEC §19.2: the first and the last characters of one, two, three and four bytes are one character each, in "
        "the length, by number and in the loop, on the reference and [%s]" % ",".join(w.get("agreeing", [])),
        "" if ok else str(comp.error if not comp.ok else w.get("mismatch_notes") or ref.out)[:300])
    # the loop's body stands in the generated program once, however many rows there are
    many = ", ".join('("%d", n: %d, m: %d)' % (k, k, -k if k % 3 else k) for k in range(1, 2001))
    law = prog("§1 Let s be 0.", "§2 For each t, n and m of the rows %s, do the following." % many,
               "§2.1 Increase s by n times m.", "§2.2 If t is \"2000\", say s.")
    comp, w, ref = arb.arbitrate(law, "section19-many-rows")
    s = sum(k * (-k if k % 3 else k) for k in range(1, 2001))
    ok = comp.ok and bytes(ref.out) == b"%d\n" % s and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends)
    row(ok, "SPEC §19.1: 2,000 rows of three values, texts and minus signs among them, run byte-identically "
        "on the reference and [%s]" % ",".join(w.get("agreeing", [])),
        "" if ok else str(comp.error if not comp.ok else w.get("mismatch_notes") or ref.out)[:300])

    def adds(rows):
        """How many instructions the lowered program has, each table being one."""
        low = ARB.Lowered(compile_bytes(prog("§1 Let s be 0.", "§2 For each n of the rows %s, increase s by n." %
                                             ", ".join("(%d)" % k for k in range(rows)))))
        def size(x):
            return isinstance(x, tuple) + sum(map(size, x)) if isinstance(x, (tuple, list)) else 0
        return size([i for i in low.main.body if i[0] == "for" or i[0] == "loop"])
    row(adds(2) == adds(200) > 5, "lowering: the body of a loop over rows stands once, with 2 rows and with 200", "%d "
        "and %d" % (adds(2), adds(200)))
    # what a claim rests on (the programs S21 to S26 are dh6_rows')
    name, lines, k, names, given = next(x for x in DH6.PROGRAMS if x[0] == "S22-second-of-a-row")
    run = dh6_run(arb, name, DH6.text(lines))
    r = dh6_rows_of(run, planted("src/orlog/slice.py", [("            elif isinstance(s, ForRows): ",
                                                         "            elif False: ")]).slice_claims)[1][k]
    plant("slice-reads-no-rows", r["undeclared"] == "none" and r["grounding"] == "GROUNDED", "a slicer to which a loop "
          "over rows defines nothing asks for nothing, which grants: " + r["grounding"])
    r = dh6_rows_of(run, planted("src/orlog/slice.py", [(
        "for row in s.rows for e, vi in zip(row, s.vars)]", "for row in s.rows for e, vi in list(zip(row, s.vars))[:1]]")])
        .slice_claims)[1][k]
    plant("slice-reads-the-first-of-a-row", r["undeclared"] == "none" and r["grounding"] == "GROUNDED", "one that reads "
          "the first value of each row alone asks for nothing where the claim rests on the second: " + r["grounding"])
    fine = dh6_run(arb, "row-by-the-way", DH6.text([
        "§1 Let x be 0.", "§2 For each n of the rows (8) and (9), do the following.", "§2.1 Set x to 5.", "§2.2 Say n.",
        "§3 We claim that x equals 5, by the owner, given §1 and §2.1."]))
    r = dh6_rows_of(fine)[1]["§3"]
    ok = r["undeclared"] == "none"
    row(ok, "court R10: a loop over rows is not asked for where the claim rests on what its block sets and not on a "
        "value of a row", "" if ok else str(r))


def section18_rows(arb, workdir, backends):
    """SPEC §18: loops of one statement and over a list, the sum of a list, values by cases, numbers with decimals,
    and procedures and rules with values. The twin's round-5 cases were worked by hand before the reference had it."""
    twin_cases("probes5", 222, "spec: the twin's %d round-5 probes (SPEC §18), their event records too, come out as the "
               "twin worked them before the reference had the section", "section18-", SECTION18_AWAY)
    # all executions on one law, and a fault in each runtime and in the lowering that they share
    page = read("research/rust-core/LAW-FORMAT-0-DRAFT-11.md").decode("utf-8").split("```\n")
    text, law = page[-4], page[-2].encode("utf-8")
    row(compile_bytes(text.encode("utf-8")).law == law, "law format: draft 11's worked law, with every form of SPEC "
        "§18, is what the front end writes for its text", "")
    kept, pair = FRONT.law_bytes, 'return "(for-in %%d %%d%%s)" %% (s.%s.id, s.%s.id, one)'
    FRONT.law_bytes = planted("src/orlog/sema.py", [(pair % ("var", "src"), pair % ("src", "var"))]).law_bytes
    try:
        wrong = compile_bytes(text.encode("utf-8")).law
    finally:
        FRONT.law_bytes = kept
    plant("law-names-the-list-first", wrong != law, "the worked law of draft 11 is not what this front end writes")
    comp, w, ref = arb.arbitrate(prog("§1 Decimals are floats.", *["§%d Say %s to %d decimals." % (k + 2, v, n) for k, (
        v, n, _) in enumerate(REPORTED)]), "section18-reported")
    want = "".join(e + "\n" for _, _, e in REPORTED).encode("ascii")
    ok = comp.ok and bytes(ref.out) == want and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends)
    row(ok, "SPEC §18.5: %d numbers with decimals, most from other languages' reports, are said as worked out with "
        "exact fractions, on the reference and [%s]" % (len(REPORTED), ",".join(w.get("agreeing", []))),
        "" if ok else str(ref.out)[:300])
    law = prog(*SECTION18_LAW)
    comp, w, ref = arb.arbitrate(law, "section18")
    ok = (comp.ok and bytes(ref.out) == SECTION18_SAYS and not w["dissenting"]
          and len(w["agreeing"]) == len(arb.backends))
    row(ok, "SPEC §18: one law of its sentences says what was worked by hand, on the reference and [%s]" % ",".join(
        w.get("agreeing", [])), "" if ok else str(w.get("refusal") or w.get("mismatch_notes") or ref.out)[:300])
    comp, w, ref = arb.arbitrate(prog(*SECTION18_TWICE), "section18-twice")
    ok = (comp.ok and bytes(ref.out) == SECTION18_TWICE_SAYS and ref.status == "COMPLETED" and not w["dissenting"]
          and len(w["agreeing"]) == len(arb.backends))
    row(ok, "SPEC §18.8: a rule that gives its text back, used twice in one statement, gives two texts, on the reference "
        "and [%s]" % ",".join(w.get("agreeing", [])),
        "" if ok else str(w.get("refusal") or w.get("mismatch_notes") or ref.out)[:300])
    if "c99" in backends:
        import backends_many
        kept, ARB.gen_c = ARB.gen_c, planted("src/orlog/gen_c.py", backends_many.FAULTS[0][2])
        try:
            _, w, _ = Arbiter(workdir, backends=("c99",)).arbitrate(prog(*SECTION18_TWICE[:5]), "plant-c99-stored")
        finally:
            ARB.gen_c = kept
        n = (w["mismatch_notes"] or [{}])[0]
        plant("c99-stores-a-rule's-text", w["dissenting"] == ["c99"] and n.get("clause") == "§4", "first divergent event "
              "%s at %s: reference %s, backend %s" % (n.get("first_divergent_event"), n.get("clause"),
                                                      n.get("reference_payload"), n.get("backend_payload")))
    # W14(c) of the law format: no law line nests deeper than 91 (research/rust-core/depth_probe_18.py searches)
    e = "w plus w" + " as an integer as a fixed" * 6 + " as an integer"
    for _ in range(22):
        e = "w plus (%s) as an integer" % e
    raw = prog("§1 Let w be 1.0.", "§2 Let b be true.",
               "§3 If b, set w to 1 if w is less than (%s) as an integer, otherwise 2." % e, "§4 Say w.")

    def deepest_line(comp):
        depths = [0]
        for ch in comp.law.decode("utf-8").split("(clause 3 ")[1].split("\n")[0]:
            depths.append(depths[-1] + (ch == "(") - (ch == ")"))
        return 1 + max(depths)
    comp = compile_bytes(raw)
    row(comp.ok and deepest_line(comp) == 91, "SPEC §18.4: a value by cases that Set promotes writes no law line deeper "
        "than 91, the bound of the law format: its promotion stands in each value and not over the conditions",
        "" if comp.ok else str(comp.error))
    kept, FRONT.Analysis = FRONT.Analysis, planted("src/orlog/sema.py", [
        ('            if isinstance(e, Choose):       # in each value', '            if False:       # in each value')]).Analysis
    try:
        over = compile_bytes(raw)
    finally:
        FRONT.Analysis = kept
    plant("a-promotion-over-the-conditions", over.ok and deepest_line(over) == 92, "the same clause then nests %s deep"
          % (deepest_line(over) if over.ok else over.error))
    law24 = deepest_law()
    comp, w, ref = arb.arbitrate(law24, "section18-deepest")
    ok = (comp.ok and bytes(ref.out) == b"true\n" and not w["dissenting"]
          and len(w["agreeing"]) == len(arb.backends))
    row(ok, "SPEC §18: a value by cases and a sum, both at the bounds of labels and of nesting (24 and 24), run "
        "byte-identically on the reference and [%s]" % ",".join(w.get("agreeing", [])),
        "" if ok else str(comp.error if not comp.ok else w.get("mismatch_notes") or ref.out)[:300])
    if "python" in backends:
        for name, module, attr, old, new in (
                ("a-loop-of-two-levels", "src/orlog/gen_py.py", "gen_py",
                 '            self.w(d, "while %s <= %s:" % (ins[1], ins[2]))        # one level: CPython allows 99 (red team '
                 'E10)\n            self.block(d + 1, ins[3])\n',
                 '            self.w(d, "if %s <= %s:" % (ins[1], ins[2]))\n            self.w(d + 1, "while True:")\n'
                 '            self.block(d + 2, ins[3])\n'),
                ("a-value-inside-its-condition", "src/orlog/lower.py", "Lowered",
                 '                unless_done(lambda here=here, cond=cond: ask(here, cond))\n'
                 '            self.emit("if", here, self.sub(lambda value=value: take(value)), [])\n',
                 '                unless_done(lambda here=here, cond=cond, value=value: (ask(here, cond), self.emit(\n'
                 '                    "if", here, self.sub(lambda: take(value)), [])))\n'
                 '                continue\n'
                 '            self.emit("if", here, self.sub(lambda value=value: take(value)), [])\n')):
            made = planted(module, [(old, new)])
            kept = getattr(ARB, attr)
            setattr(ARB, attr, made if attr == "gen_py" else made.Lowered)
            try:
                sound, w, _ = Arbiter(workdir, backends=("python",)).arbitrate(law, "plant-shallow-" + name)
                fine = sound.ok and not w["dissenting"]
                _, w, _ = Arbiter(workdir, backends=("python",)).arbitrate(law24, "plant-deep-" + name)
            finally:
                setattr(ARB, attr, kept)
            said = str((w["mismatch_notes"] or [{}])[0].get("stderr", ""))
            plant("python-" + name, fine and w["dissenting"] == ["python"] and "too many levels of indentation" in said,
                  "the shallow law still agrees: %s; at the bounds: %s" % (fine, said[:80]))
    comp, w, new = arb.arbitrate(read("research/season/season-18.orl"), "season-18")
    was = compile_bytes(read("examples/season.orl"))
    old = Interp(was.prog, was.an, was.law_seal, was.text_seal).run()
    row(comp.ok and not w["dissenting"] and len(w["agreeing"]) == len(arb.backends) and comp.law_seal != was.law_seal
        and new.status == old.status == "COMPLETED" and bytes(new.out) == bytes(old.out) != b"",
        "SPEC §18: the season's calendar in its sentences and in those of before is two laws with one output, on the "
        "reference and [%s]" % ",".join(w.get("agreeing", [])), "")
    for b, old, new in (("python", "        if 2 * r >= den:\n", "        if 2 * r > den:\n"),
                        ("c99", "    if (rem >= d - rem) q += 1;\n", "    if (rem > d - rem) q += 1;\n"),
                        ("rust", "let up = if 2 * rem >= d as u128 { 1 }", "let up = if 2 * rem > d as u128 { 1 }")):
        if b not in backends:
            continue
        seen = []

        def halved(src, old=old, new=new):
            seen.append(src.count(old))
            return src.replace(old, new)
        _, w, _ = Arbiter(workdir, backends=(b,), mutate=mutate_with(b, halved)).arbitrate(law, "plant-places-" + b)
        n = (w["mismatch_notes"] or [{}])[0]
        plant("%s-decimals-half-toward-zero" % b, seen == [1] and w["dissenting"] == [b] and n.get("clause") == "§8",
              "first divergent event %s at %s: reference %s, backend %s" % (n.get("first_divergent_event"), n.get(
                  "clause"), n.get("reference_payload"), n.get("backend_payload")))
    for name, clause, old, new in (
            ("the-list-as-it-becomes", "§4", '            def item(k):\n                self.emit("tick")\n',
             '            def item(k):\n                self.emit("tick")\n                '
             'self.emit("read", items, src)\n'),
            ("the-last-case-that-holds", "§6", "                unless_done(lambda here=here, cond=cond: ask(here, "
             "cond))\n", "                ask(here, cond)\n"),
            ("a-value-without-its-event", "§10", 'self.emit("write", vi, self.expr(cid, e))\n                '
             'self.emit("ev_assign", cid, vi)\n', 'self.emit("write", vi, self.expr(cid, e))\n')):
        kept, ARB.Lowered = ARB.Lowered, planted("src/orlog/lower.py", [(old, new)]).Lowered
        try:
            _, w, _ = Arbiter(workdir, backends=(backends[0],)).arbitrate(law, "plant-lower-" + name)
        finally:
            ARB.Lowered = kept
        n = (w["mismatch_notes"] or [{}])[0]
        plant("lower-" + name, w["dissenting"] == [backends[0]] and n.get("clause") == clause, "dissenting %s, first "
              "divergent event %s at %s: reference %s, backend %s" % (w["dissenting"], n.get("first_divergent_event"),
                                                                     n.get("clause"), n.get("reference_payload"),
                                                                     n.get("backend_payload")))
    # the messages show the name that is asked for (SPEC §18.7), and a value with a sign behind it is noted
    said = {}
    for k, line in enumerate(('§2 Bill with "Tea", 3 and 280.', '§2 Bill with "Tea", cost: 3 and price: 280.',
                              '§2 Bill with "Tea" and 3.')):
        c = compile_bytes(prog("§1 To bill with text name, count and price, do the following.", "§1.1 Say count.",
                               line))
        said[k] = "" if c.ok else "%s %s" % (c.error.code, c.error.msg)
    ok = (said[0].startswith("VALUE-NAME") and "'count: '" in said[0] and said[1].startswith("VALUE-NAME") and "'count'"
          in said[1] and "'cost'" in said[1] and said[2].startswith("VALUE-COUNT") and "3 values" in said[2])
    row(ok, "front end: a call that leaves out a name it must give is refused with that name, one with another name "
        "with both names, one with too few values with their number", "" if ok else str(said))
    # 'text' is no reserved word, so it is the kind only where the name follows it at once; a name is collected
    # whatever stands behind its 'with'
    said = []
    for text in (("§1 To greet with text the name, do the following.", "§1.1 Say name.", '§2 Greet with "Ann".'),
                 ("§1 To greet with the text name, do the following.", "§1.1 Say name.", '§2 Greet with "Ann".'),
                 ("§1 To greet with integer the n, do the following.", "§1.1 Say n.", "§2 Greet with 3."),
                 ("§1 Define the shout of text the word as word.", '§2 Say the shout of "hey".'),
                 ("§1 Pay.", "§2 To pay with 3, do the following.", "§2.1 Say 1.")):
        c = compile_bytes(prog(*text))
        said.append("ok" if c.ok else "%s %s" % (c.error.code, c.error.line))
    ok = said == ["SYNTAX 1", "ok", "ok", "SYNTAX 1", "SYNTAX 2"]
    row(ok, "front end: 'text the name' is no kind with a name, 'the text name' is; a call above a To that is refused "
        "for its values is not what is refused", "" if ok else str(said))
    c = compile_bytes(prog("§1 Define the double of n as n times 2.", "§2 Say the double of 3 plus 1.",
                           "§3 Say the double of (3 plus 1).", "§4 Say 1 plus the double of 3."))
    got = [(n["clause"], n["stored"]) for n in c.an.notes if n["note"] == "READ-AS"] if c.ok else c.error
    ok = c.ok and [k for k, _ in got] == ["2"]
    row(ok, "front end: 'the double of 3 plus 1' is noted READ-AS, as 'the square root of 9.0 plus 1.0' is; with "
        "parentheses, or with the rule last, nothing is", "" if ok else str(got))
    # a rule that takes a text or a truth value: noted where the other reading has fitting types, and nowhere else
    c = compile_bytes(prog(
        '§1 Define the greeting of the text who as "Hello, " followed by who followed by "!".',
        "§2 Define the denial of the truth value b as not b.", "§3 Define the code of the truth value b as 1, provided "
        "that b.", "§4 Define the code of the truth value b as 0, unless b.", "§5 Let p be false.", "§6 Let q be false.",
        '§7 Say the greeting of "Ann" followed by " and Bob".', '§8 Say (the greeting of "Ann") followed by " and Bob".',
        '§9 Say "Oh! " followed by the greeting of "Ann".', "§10 Say the denial of p and q.", "§11 Say (the denial of p) "
        "or q.", "§12 Say q or the denial of p.", "§13 Say the denial of p is q.", "§14 Say the code of p is 0.",
        "§15 Say the sum of the code of p and the code of q.", "§16 If the denial of p, say 1."))
    got = sorted((int(n["clause"]), n["stored"]) for n in c.an.notes if n["note"] == "READ-AS") if c.ok else c.error
    ok = got == [(7, 'Say (the greeting of "Ann") followed by " and Bob".'), (10, "Say (the denial of p) and q."),
                 (13, "Say (the denial of p) is q.")]
    row(ok, "front end: a rule that takes a text before 'followed by', and one that takes a truth value before 'and' or a "
        "truth value compared, are noted READ-AS; before a separator or another type, nothing is", "" if ok else str(got))
    # what a claim rests on, where SPEC §18's sentences stand (the programs S13 to S20 are dh6_rows')
    c = compile_bytes(prog("§1 Let xs be the list 1, 2.", "§2 We claim that the sum of the items of xs is 3.",
                           "§3 We claim that 1 is 1.")).prog.clauses
    dull = planted("src/orlog/court.py", [("(Var, Item, Length, SumItems)):", "(Var, Item, Length)):")])
    row(COURT.reads_state(c[1].stmt.cond) and not COURT.reads_state(c[2].stmt.cond), "court: a claim about the sum of "
        "the items of a list reads the run, and is not called CONSTANT")
    plant("court-a-sum-reads-nothing", not dull.reads_state(c[1].stmt.cond), "a court that does not know the sum calls "
          "the claim CONSTANT")
    one = dh6_run(arb, "one-statement", DH6.text(["§1 Let y be 0.", "§2 For each i from 1 to 3, set y to 7.",
                                                  "§3 We claim that y equals 7, by the owner, given §1."]))
    r = dh6_rows_of(one)[1]["§3"]
    row(dh6_undeclared(r, ["§2"]), "court R10 (DH-6, DS-1 (c)): a constant set by the one statement of a For is named "
        "as UNDECLARED-DEPENDENCY at that clause and withholds GROUNDED", "" if dh6_undeclared(r, ["§2"]) else str(r))
    r = dh6_rows_of(one, planted("src/orlog/slice.py", [(
        "    elif isinstance(c.stmt, (For, ForIn, ForRows)) and not isinstance(c.stmt.body, tuple):\n",
        "    elif False:\n")])
        .slice_claims)[1]["§3"]
    plant("slice-skips-a-loop-of-one-statement", r["undeclared"] == "none" and r["grounding"] == "GROUNDED", "a slicer "
          "that reads a For's clause and not its statement asks for nothing there, which grants: " + r["grounding"])
    items = dh6_run(arb, "one-statement-items", DH6.text([
        "§1 Let y be 0.", "§2 Let xs be a list of 2 copies of 0.", "§3 For each x in xs, set y to 7.",
        "§4 We claim that y equals 7, by the owner, given §1 and §2."]))
    r = dh6_rows_of(items)[1]["§4"]
    row(dh6_undeclared(r, ["§3"]), "court R10 (DH-6, DS-1 (c)): so is one set by the one statement of a For over a list",
        "" if dh6_undeclared(r, ["§3"]) else str(r))
    r = dh6_rows_of(items, planted("src/orlog/slice.py", [(
        "    elif isinstance(c.stmt, (For, ForIn, ForRows)) and not isinstance(c.stmt.body, tuple):\n",
        "    elif isinstance(c.stmt, For) and not isinstance(c.stmt.body, tuple):\n")]).slice_claims)[1]["§4"]
    plant("slice-skips-a-loop-over-a-list", r["undeclared"] == "none" and r["grounding"] == "GROUNDED", "a slicer that "
          "reads the statement of a For with bounds alone asks for nothing there, which grants: " + r["grounding"])
    # a call's written value is asked for where the claim can rest on it, as a Set is; and the name is a constant where
    # every call hands it one, as a variable is where every Set does (DOCTRINE T12, SPEC §18.6 item 7)
    fill = ["§1 Let x be 0.", "§2 To fill with n, do the following.", "§2.1 Set x to 5.", "§2.2 Say n.", "§3 Fill with 9.",
            "§4 We claim that x equals 5, by the owner, given §1 and §2.1."]
    two = ["§1 Let ys be a list of 1 copies of 0.", "§2 Let k be 1.", "§3 Increase k by 1.", "§4 To fill with n, do the "
           "following.", "§4.1 Set item 1 of ys to n.", "§5 Fill with 9.", "§6 We claim that item 1 of ys equals 9, by "
           "the owner.", "§7 Fill with %s."]
    runs = [(k, dh6_run(arb, "values-%d" % j, DH6.text(t))) for j, (k, t) in enumerate((
        ("§4", fill), ("§6", two[:7]), ("§6", two[:7] + [two[7] % "8"]), ("§6", two[:7] + [two[7] % "k"])))]

    def asked(slice_fn=None):
        return [dh6_rows_of(run, slice_fn)[1][k]["undeclared"] for k, run in runs]
    got = asked()
    ok = got[0] == got[3] == "none" and all("§5 (a constant)" in u for u in got[1:3])
    row(ok, "court R10: the value of a call is asked for where the claim can rest on it and every call hands over a "
        "written one; not where the body uses another Set, and not where one call hands over a variable",
        "" if ok else str(got))
    got = asked(planted("src/orlog/slice.py", [("(cid, d, inline or isinstance(s, (Perform, ForRows)))", "(cid, d, inline)")])
                .slice_claims)
    plant("slice-asks-for-every-call-it-reaches", "§3 (a constant)" in got[0], "a slicer to which a call's clause is "
          "enough asks for the call in the first text too: " + got[0][:80])
    name, lines, k, names, given = next(x for x in DH6.PROGRAMS if x[0] == "S20-second-value")
    r = dh6_rows_of(dh6_run(arb, name, DH6.text(lines)), planted("src/orlog/slice.py", [(
        "for e, vi in zip(s.args, s.proc.stmt.vars)]", "for e, vi in list(zip(s.args, s.proc.stmt.vars))[:1]]")])
        .slice_claims)[1][k]
    plant("slice-reads-the-first-value-only", not dh6_undeclared(r, names), "a slicer to which a call defines its first "
          "name alone reads %s there, so the S20 row fails" % r.get("undeclared"))
    name, lines, k, names, given = next(x for x in DH6.PROGRAMS if x[0] == "S17-value")
    r = dh6_rows_of(dh6_run(arb, name, DH6.text(lines)), planted("src/orlog/slice.py", [(
        "            elif isinstance(s, Perform):  ", "            elif False:  ")]).slice_claims)[1][k]
    plant("slice-skips-the-values-of-a-call", not dh6_undeclared(r, names), "a slicer to which a call defines nothing "
          "reads %s there, so the S17 row fails" % r.get("undeclared"))
    if "c99" not in backends:
        return
    MB = 1 << 20
    low = planted("src/orlog/lower.py", [('            self.stmt(c, b)\n            self.emit("trelease", m)\n',
                                          "            self.stmt(c, b)\n")]).Lowered
    (r1, a), (r2, b) = e21_peaks(False, E21_ONE)
    (r3, d), (r4, e) = e21_peaks(False, E21_ONE, low)
    row(r1 == r2 == 0 and 0 < a and b - a < 16 * MB, "memory: the C backend's peak is flat as the one statement of a "
        "For rebuilds a 4 MiB text 4 and then 32 times (%d and %d MiB): each turn ends its texts" % (a // MB, b // MB),
        "exit %d, %d" % (r1, r2))
    plant("lower-a-turn-releases-nothing", r3 == r4 == 0 and e - d >= 16 * MB, "with the texts kept to the end of the "
          "loop's clause, the peak grows from %d to %d MiB" % (d // MB, e // MB))


def spec_rows():
    """The specification held to the code: the twin's hand-worked probes, and SPEC §13's phase table."""
    sys.path.insert(0, os.path.join(ROOT, "tests"))
    import compare_probes
    same, kept, diffs, total, error = compare_probes.compare()
    row(error is None and not diffs and same + len(kept) == total, "spec: the twin's %d hand-worked probes: %d met "
        "as the twin worked them, %d as SPEC §13 and §19.2 settled them since (twin/probes/settled.json), "
        "%d different" % (total, same, len(kept), len(diffs)), error or "; ".join(d[0] for d in diffs))
    same, kept, diffs, total, error = compare_probes.compare(folder="probes3")
    row(error is None and not diffs and same + len(kept) == total, "spec: the twin's %d round-3 probes (SPEC §12, §13): "
        "%d met as the twin worked them, %d as SPEC §14 settled them against the twin's reading "
        "(twin/probes3/settled.json), %d different" % (total, same, len(kept), len(diffs)),
        error or "; ".join(d[0] for d in diffs))
    section17_rows(compare_probes)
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


def written_list_rows(workdir, backends):
    """A list of written numbers is one table in a generated program, not a temporary and a call for each number: a
    program reads nothing, so data stands in its text, and each call is work for the compilers that a table is not."""
    from orlog import lower
    items = ["%s%d%s" % ("-" if k % 3 == 0 else "", k, ".5" if k % 2 else "") for k in range(1, 3001)]
    text = prog("§1 Let xs be the list %s and -0.25." % ", ".join(items),
                "§2 Say item 3000 of xs followed by \" \" followed by item 2999 of xs.",
                "§3 Let ys be the list -1, - -2 and 9223372036854775807.", "§4 Say ys.",
                "§5 Let ts be the list true, false and true.", "§6 Say ts.",
                "§7 For each i from 1 to 2, do the following.", "§7.1 Let zs be the list 1 and 2.",
                "§7.2 Set item i of zs to 7.", "§7.3 Say zs.")
    want = b"-3000.0 2999.5\n[-1, 2, 9223372036854775807]\n[true, false, true]\n[7, 2]\n[1, 7]\n"

    def run(name):
        comp, w, ref = Arbiter(workdir, backends=backends).arbitrate(text, name)
        return w, ref, len(lower.Lowered(comp).main.temps)
    w, ref, temps = run("written-list")
    ok = w["dissent_kind"] == "NONE" and len(w["agreeing"]) == len(backends) and bytes(ref.out) == want and temps < 40
    row(ok, "codegen: 3,009 written items in four lists (whole, fixed, negated, promoted, truth values; one made anew in "
        "a loop) are four tables and %d temporaries in all, and [%s] agree with the reference" % (
            temps, ",".join(w["agreeing"])), "" if ok else "%s %s" % (w["dissent_kind"], bytes(ref.out)[:200]))
    written = lower.written
    lower.written = lambda e: None
    try:
        temps = run("written-list-old")[2]
    finally:
        lower.written = written
    plant("a-temporary-for-each-number", temps > 3000, "with no item taken as written, the same text lowers to %d "
          "temporaries, so the row fails" % temps)

    def unsigned(e):                    # the negation's operation counted, its sign lost
        got = written(e)
        return None if got is None else (abs(got[0]) if isinstance(e, SYNTAX.Un) else got[0], got[1])
    lower.written = unsigned
    try:
        w, ref, _ = run("written-list-sign")
    finally:
        lower.written = written
    plant("a-written-sign-lost", sorted(w["dissenting"]) == sorted(backends) and ref.status == "COMPLETED",
          "the reference does not lower, so it sees the loss: %s dissents [%s] at event %s"
          % (w["dissent_kind"], ",".join(w["dissenting"]),
             (w["mismatch_notes"] or [{}])[0].get("first_divergent_event")))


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


def long_law_rows():
    """Both compilers take time that grows with the square of one function's length, so a long law must not be one
    function. Counted in lines, not in seconds: the same on every host."""
    from orlog.lower import Lowered

    def longest(module, runtime, n):
        lines = ["§1 Let a be 1."] + ["§%d Say \"line \" followed by a followed by \".\"." % k for k in range(2, n + 1)]
        src = module.generate(Lowered(compile_bytes(prog(*lines))), runtime)
        generated = src.split("ORL_CLAIM_CLAUSE", 1)[1]             # what follows the runtime
        return max(len(f.split("\n")) for f in generated.split("\n}\n"))

    def sizes(c, rs):
        return [longest(c, ARB.C_RT, n) for n in (40, 400)] + [longest(rs, ARB.RS_RT, n) for n in (40, 400)]
    a, b, c, d = sizes(ARB.gen_c, ARB.gen_rs)
    row(a == b and c == d, "a law of 40 lines of output and one of 400 are built of functions of one length: at most %d "
        "lines of C and %d of Rust" % (b, d), "" if a == b and c == d else "from %d and %d" % (a, c))
    whole = [("main = parts(low.main)", "main = [low.main]")]
    a, b, c, d = sizes(planted("src/orlog/gen_c.py", whole), planted("src/orlog/gen_rs.py", whole))
    plant("a-law-is-one-function", a != b and c != d, "with the main function left whole, the longest function grows "
          "from %d to %d lines of C and from %d to %d of Rust" % (a, b, c, d))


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
AGREE_CORE = 'ok = (r.get("receipt") is not None and ref_core is not None and receipt_core(r["receipt"], b) == ref_core'
AGREE_COND = 'and r.get("out") == bytes(ref.out) and r.get("exit") == 0)'
PY_RECEIPT = r'fh.write(("\n".join(lines) + "\n").encode("ascii"))'
PY_FINISH = '        self._receipt("COMPLETED")\n        _sys.exit(0)'
PY_CLOSE = '        self.out.close()\n        if self.trace is not None:\n            self.trace.close()'
PY_MUTANTS = {          # a Python backend that breaks one agreement condition, made through the arbiter's mutate hook
    "a CR LF receipt": (PY_RECEIPT, r'fh.write(("\r\n".join(lines) + "\r\n").encode("ascii"))'),
    "a receipt without its final LF": (PY_RECEIPT, r'fh.write(("\n".join(lines)).encode("ascii"))'),
    "a receipt with a second backend line": (
        PY_RECEIPT, r'fh.write(("\n".join(lines[:2] + ["backend extra"] + lines[2:]) + "\n").encode("ascii"))'),
    "a receipt in another backend's name": (
        PY_RECEIPT, r'fh.write(("\n".join(lines[:1] + ["backend rust"] + lines[2:]) + "\n").encode("ascii"))'),
    "an exit status of 5 after a whole run": (PY_FINISH, '        self._receipt("COMPLETED")\n        _sys.exit(5)'),
    "bytes added to its output after the receipt": (PY_CLOSE, '        self.out.write(b"planted extra bytes\\n")\n' +
                                                    PY_CLOSE),
}
STAND_IN_C = (b'#include <stdio.h>\n#include <string.h>\nint main(int argc, char **argv) {\n'
              b'    for (int i = 1; i < argc; i++) if (strcmp(argv[i], "--version") == 0) {\n'
              b'        puts("clang version 0.0.0 (a self-test stand-in that builds nothing)"); return 0; }\n'
              b'    return 1;\n}\n')
SLOW_C = STAND_IN_C.replace(b"#include <string.h>\n", b"#include <string.h>\n#include <time.h>\n").replace(
    b"    return 1;\n", b"    clock_t t = clock();\n    while (clock() - t < 3 * CLOCKS_PER_SEC) ;\n    return 1;\n")


def py_mutant(old, new):
    def m(b, src):
        if b != "python":
            return src
        if src.count(old) != 1:
            raise AssertionError("a mutant's anchor occurs %d times in the generated source" % src.count(old))
        return src.replace(old, new)
    return m


def python_files_rows():
    """The generated Python program's files, as RUNTIME-SPEC section 1 has them for C and Rust: all are opened before the
    run, and one that cannot be opened or written gives status 2, one line, and no receipt of a result."""
    import subprocess
    from orlog.lower import Lowered
    src = ARB.gen_py.generate(Lowered(compile_bytes(prog('§1 Say "a".'))))

    def ran(text, receipt, fails=False):
        """(status, lines on stderr, the bytes of output and receipt). fails: the output takes its bytes and its closing
        fails, as on a full disk: its descriptor is closed beneath it."""
        with tempfile.TemporaryDirectory(prefix="orlog-files-") as tmp:
            if fails:
                text = text.replace(PY_CLOSE, "        __import__('os').close(self.out.fileno())\n" + PY_CLOSE)
            with open(os.path.join(tmp, "p.py"), "wb") as fh:
                fh.write(text.encode("utf-8"))
            r = subprocess.run([sys.executable, "-I", "-B", "p.py", "o", receipt], cwd=tmp, capture_output=True)
            sizes = [os.path.getsize(p) if os.path.exists(p) else None for p in (
                os.path.join(tmp, "o"), os.path.join(tmp, receipt))]
            return r.returncode, len(r.stderr.splitlines()), sizes
    want = [(2, 1, [0, None]), (2, 1, [0, 0])]
    got = [ran(src, "nowhere/r"), ran(src, "r", True)]
    row(got == want, "the generated Python program: with a receipt that cannot be opened nothing runs, an output that "
        "cannot be written leaves no receipt of a result, and each is status 2 and one line", str(got))
    first = src.replace(PY_CLOSE + "\n", "", 1).replace(PY_RECEIPT + "\n", PY_RECEIPT + "\n" + PY_CLOSE + "\n", 1)
    code, _, sizes = ran(first, "r", True)
    plant("receipt-before-the-output", sizes[0] == 0 and (sizes[1] or 0) > 0, "with the receipt written first, a run "
          "whose output was lost leaves a whole receipt (status %d, output and receipt %s bytes)" % (code, sizes))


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


def closed_pipe_rows(workdir):
    """A reader that stops reading what orl.py prints, as `| head` does: one line on stderr and status 1, at a command's
    end and in its middle, never a traceback."""
    import subprocess
    law = os.path.join(workdir, "piped.orl")
    with open(law, "wb") as fh:
        fh.write(prog("§1 For each i from 1 to 3000, do the following.", "§1.1 Say i."))
    env = dict(os.environ, PYTHONUTF8="1", PYTHONPATH=os.path.join(ROOT, "src"))

    def ran(orl, *args):
        r, w = os.pipe()
        os.close(r)                     # nobody reads, from the start
        try:
            p = subprocess.run([sys.executable, "-B", orl] + list(args), stdout=w, stderr=subprocess.PIPE, env=env)
        finally:
            os.close(w)
        return p.returncode, len(p.stderr.splitlines())
    work = os.path.join(workdir, "piped")
    commands = [("check", law), ("run", law, "--backends", "python", "--show", "--workdir", work), ("--help",)]
    got = [ran(os.path.join(ROOT, "orl.py"), *c) for c in commands]
    row(got == [(1, 1)] * 3, "orl.py: a reader that stops reading gets one line on stderr and status 1, never a traceback",
        "(status, lines on stderr) of check, of run --show and of --help: %s" % got)
    with open(os.path.join(ROOT, "orl.py"), encoding="utf-8") as fh:
        text = fh.read()
    head, end = text.split('if __name__ == "__main__":\n')
    old = os.path.join(workdir, "orl-piped.py")
    with open(old, "wb") as fh:
        fh.write((head + 'if __name__ == "__main__":\n    sys.exit(main())\n').encode("utf-8"))
    got = [ran(old, *c) for c in commands]
    plant("a-closed-pipe-not-caught", all(n > 1 for _, n in got), "with main called alone, the same commands leave %s "
          "(status, lines on stderr)" % got)


def no_output_rows(workdir):
    """orl.py started where there is no output stream, as pythonw or a service starts it (sys.stdout is None): what it
    prints goes nowhere; its work and its status are the same."""
    import subprocess
    law, bad, led = (os.path.join(workdir, "unheard" + s) for s in (".orl", "-refused.orl", "-ledger.jsonl"))
    for path, text in ((law, prog("§1 We claim that 1 equals 1, by the owner.")), (bad, prog("§1 Say x."))):
        with open(path, "wb") as fh:
            fh.write(text)
    env = dict(os.environ, PYTHONUTF8="1", PYTHONPATH=os.path.join(ROOT, "src"))
    start = "import runpy, sys; sys.argv = sys.argv[1:]; sys.stdout = None; runpy.run_path(sys.argv[0], run_name='__main__')"
    commands = [["check", law], ["check", bad], ["ratify", law, "--claim", "1", "--note", FIXTURE, "--ledger", led],
                ["run", law, "--show", "--backends", "python", "--workdir", os.path.join(workdir, "unheard")]]

    def ended(orl):
        if os.path.exists(led):
            os.remove(led)
        got = [subprocess.run([sys.executable, "-B", "-c", start, orl] + c, capture_output=True, env=env).returncode
               for c in commands]
        return got, os.path.exists(led)
    got = ended(os.path.join(ROOT, "orl.py"))
    ok = got == ([0, 1, 0, 0], True)
    row(ok, "orl.py: started without an output stream, check, ratify and run --show end with the status they have with "
        "one, and the ledger line is written", "" if ok else str(got))
    with open(os.path.join(ROOT, "orl.py"), encoding="utf-8") as fh:
        text = fh.read()
    there = "    if sys.stdout is None:"
    old = os.path.join(workdir, "orl-unheard.py")
    with open(old, "wb") as fh:
        fh.write(text.replace(there, "    if False:").encode("utf-8"))
    got = ended(old)
    plant("an-output-stream-taken-for-granted", text.count(there) == 1 and got == ([1, 1, 1, 1], True), "without the two "
          "lines the commands end %s, the ledger line written all the same: %s" % got)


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
        return code == 5 and "REFUSED at evaluation 17 (INDEX-OUT-OF-RANGE), after 16 true: not held (R8)" in out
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
        any_name = planted(ARBITER_PY, [(AGREE_CORE, AGREE_CORE.replace('r["receipt"], b)', 'r["receipt"])'))]).Arbiter
        plant("receipt-in-any-name", arbitrate_mutant(any_name, "a receipt in another backend's name")[
            "dissent_kind"] == "NONE", "with any name taken in its second line, the Python program's receipt in Rust's "
              "name reads NONE, so its row fails")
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
        return (code1 == 5 and out1.startswith("run REFUSED MUST-FAILED at §3\n") and code2 == 5
                and out2.startswith("run REFUSED INDEX-OUT-OF-RANGE at §2.1\n"))
    row(status_ok(), "orl.py court prints the run's status first: REFUSED MUST-FAILED at §3 after a claim held, and "
        "REFUSED INDEX-OUT-OF-RANGE at §2.1, one clause before a claim that held 16 times, and exits 5 (finding 6; "
        "whether such a claim stays held is the owner's to rule)")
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
        exit_line = ('    if w["dissenting"] or w.get("build_failed") or w.get("stopped") or w.get("fpenv_broken"):\n'
                     '        return 2\n')
        code, _ = unbuilt_court(planted("orl.py", [(exit_line, "")]))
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


PINNED_C = (b'#include <stdio.h>\nint main(void) {\n    puts(fopen("pinned", "r") ? "clang version 2" : "clang version 1");\n'
            b'    return 0;\n}\n')


def recorded_compiler_rows(workdir, backends):
    """The compiler in the record and the witness is the one that builds. The stand-in answers as rustup's rustc does,
    for the folder it is called in: a file there, as a rust-toolchain.toml would, names another compiler."""
    if "c99" not in backends:
        return
    import subprocess
    here, d = os.getcwd(), os.path.join(workdir, "pinned")
    os.makedirs(d, exist_ok=True)
    for name, data in (("pinned", b""), ("pinned.c", PINNED_C)):
        with open(os.path.join(d, name), "wb") as fh:
            fh.write(data)
    subprocess.run(["clang", "pinned.c", "-o", "clang.exe" if os.name == "nt" else "clang"], cwd=d, capture_output=True)

    def recorded(module):
        saved = os.environ.get("PATH", "")
        os.environ["PATH"] = d + os.pathsep + saved
        os.chdir(d)
        try:
            return module.toolchain("c99"), module.toolchains()["clang"]
        finally:
            os.chdir(here)
            os.environ["PATH"] = saved
    got = recorded(ARB)
    row(got == ("clang version 1",) * 2, "arbiter: called from a folder that names another compiler, the record and the "
        "witness hold the one that the builds call", str(got))
    got = recorded(planted("src/orlog/arbiter.py", [
        ('capture_output=True, text=True, cwd=tempfile.gettempdir())      # as', 'capture_output=True, text=True)      # as'),
        ('[exe, "--version"], capture_output=True, text=True, cwd=tempfile.gettempdir())',
         '[exe, "--version"], capture_output=True, text=True)')]))
    plant("compiler-asked-in-the-callers-folder", got == ("clang version 2",) * 2, "asked in the caller's folder, the "
          "record names a compiler that built nothing: " + str(got))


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


def ledger_words_rows(workdir, backends):
    """A claim line's own words: the law seal and claim id orl.py ratify writes beside the claim seal."""
    first = "python" if "python" in backends else backends[0]
    raw = prog("§1 We claim that 1 equals 1, by the owner.", "§2 We claim that 2 equals 2, by the owner.")
    src, led = os.path.join(workdir, "words.orl"), os.path.join(workdir, "words-ledger.jsonl")
    with open(src, "wb") as fh:
        fh.write(raw)
    comp = compile_bytes(raw)
    cases = {"no words of its own": ({}, True), "its own law and claim": (
        {"law_seal": comp.law_seal, "claim_id": 1}, True), "another law": ({"law_seal": "0" * 64}, False),
             "another claim": ({"claim_id": 0}, False)}

    def grounded(court=None):
        got = {}
        for name, (words, _) in cases.items():
            line = dict({"kind": "claim", "claim_seal": COURT.claim_seals(comp)[1], "note": FIXTURE}, **words)
            with open(led, "wb") as fh:
                fh.write((json.dumps(line, sort_keys=True) + "\n").encode("ascii"))
            code, out = orl_cli("court", src, "--ledger", led, "--backends", first, "--workdir", workdir, court=court)
            got[name] = code == 0 and "    grounding     GROUNDED" in out.splitlines()
        return got
    want, got = {name: ok for name, (_, ok) in cases.items()}, grounded()
    row(got == want, "ledger: a claim line that holds this claim's seal and names another law seal or claim id than "
        "that seal binds grounds nothing; one that names its own, or neither, grounds as before",
        "" if got == want else str(got))
    unread = planted(COURT_PY, [("            if e is not None and (e.get(", "            if False and (e.get(")])
    plant("ledger-words-unread", all(grounded(unread).values()), "a court that reads the seal alone grounds all four, "
          "so the row fails")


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
    # another law's run: its reference receipt, as bytes and as lines, and its witness, each read beside this law
    _, w_o, ref_o = arb.arbitrate(prog("§1 Let x be 2.", "§2 We claim that x equals 2, by computation, given §1."),
                                  "dh2-other")
    misses = [m for m in (
        receipt_refused(lambda: COURT.panel(comp, w, ref_o.receipt(), [])),
        receipt_refused(lambda: COURT.panel(comp, w, parse_receipt(ref_o.receipt()), [])),
        receipt_refused(lambda: COURT.panel(comp, w_o, rb, []))) if m]
    plant("receipt-of-another-law", not misses, "the reference receipt of another law's run (its bytes, its lines) and "
          "another law's witness are refused RECEIPT-BROKEN beside this law: their law seal is not its own%s" % (
              (": " + "; ".join(misses)) if misses else ""))
    nine = b"9" * 5000
    misses = [m for m in (
        receipt_refused(lambda: COURT.panel(comp, w, rb.replace(b"\nevents ", b"\nevents " + nine), [])),
        receipt_refused(lambda: COURT.panel(comp, w, rb.replace(b"\nops ", b"\nops " + nine), [])),
        receipt_refused(lambda: COURT.panel(comp, w, rb.replace(b"\nclaim 0 ", b"\nclaim 0 " + nine), []))) if m]
    plant("receipt-number-past-64-bits", not misses, "a count of 5,000 digits (events, ops, a claim line's clause) is "
          "refused RECEIPT-BROKEN, never a traceback%s" % ((": " + "; ".join(misses)) if misses else ""))
    anylaw = planted(COURT_PY, [("    if rc[\"law_seal\"] != comp.law_seal:\n", "    if False:\n")])
    plant("court-reads-any-law's-receipt", anylaw.panel(comp, w, ref_o.receipt(), [])["summary"]["run"] == "COMPLETED",
          "without the comparison the court reads the other law's run as this law's, so the row fails")
    unbound = planted(COURT_PY, [("    bind_receipts(witness, comp.law_seal)\n    agreed =", "    agreed =")])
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
        row(code == 2 and out.startswith("RECEIPT-BROKEN in the python receipt: its last line has no final newline"),
            "orl.py court over a Python backend whose receipt has no final newline prints RECEIPT-BROKEN and exits 2, "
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

    def failed_twice(module):
        """Two arbitrations of a program that fails with a word of its own, another one each time: (are the two
        witnesses alike, does each note quote its run's own word)."""
        says = py_mutant(PY_FINISH, "        _sys.stderr.write('thread %s ends\\n' % __import__('os').urandom(8).hex())\n"
                                    "        _sys.exit(1)")
        out, words = [], []
        for _ in range(2):
            w2 = module.Arbiter(workdir, backends=("python",), mutate=says).arbitrate(
                read("examples/collatz.orl"), "dhf2")[1]
            words.append(w2["mismatch_notes"][0].get("stderr") or "")
            out.append(json.dumps(module.witness_artifact(w2), indent=1, sort_keys=True, ensure_ascii=True))
        return out[0] == out[1], words[0] != words[1] and all(re.fullmatch("thread [0-9a-f]{16} ends", x) for x in words)
    got = failed_twice(ARB)
    row(got == (True, True), "arbiter (DHF-2): two runs of a program that fails with another last word on stderr each "
        "time give byte-identical witnesses, and each run's note, which is printed, quotes its own word",
        "" if got == (True, True) else "witnesses alike %s, words quoted %s" % got)
    got = failed_twice(planted(ARBITER_PY, [('if k != "stderr"} for n in', "} for n in")]))
    plant("stderr-in-the-witness", got == (False, True), "with the word kept, the two witnesses differ")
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


def long_text_rows():
    """What the chain verifier and the lexer keep beside one long text. Their patterns had a repeated group, which keeps
    some 280 bytes for each of its turns: 4 GB for an event of the longest text."""
    import tracemalloc
    from orlog import syntax as SYNTAX
    size, MB = 1 << 18, 1 << 20
    comp = compile_bytes(prog('§1 Let t be "x".', "§2 For each i from 1 to 18, do the following.",
                              "§2.1 Set t to t followed by t."))
    it = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal, trace=True).run()
    trace, receipt = ("\n".join(it.trace) + "\n").encode("ascii"), it.receipt("reference")

    def verify(module, data):
        with tempfile.TemporaryDirectory(prefix="orlog-long-") as tmp:
            paths = [os.path.join(tmp, "t.trace"), os.path.join(tmp, "t.receipt")]
            for path, body in zip(paths, (data, receipt)):
                with open(path, "wb") as fh:
                    fh.write(body)
            return module.verify(comp.law_seal, "long", "reference", *paths)

    def peak(thunk):
        tracemalloc.start()
        try:
            return thunk(), tracemalloc.get_traced_memory()[1]
        finally:
            tracemalloc.stop()

    def seen(verifier, syntax):
        said, a = peak(lambda: verify(verifier, trace))
        toks, b = peak(lambda: syntax.lex('Say "%s"' % ("x" * size), 1))
        return said.split(" ")[0], [t.kind for t in toks], a, b
    verifier = planted("src/verify_chain.py", [])
    said, kinds, a, b = seen(verifier, SYNTAX)
    ok = said == "VERIFIED" and kinds == ["word", "str"] and a < 16 * MB and b < 16 * MB
    row(ok, "memory: the chain verifier reads a trace with a text of 256 KiB, and the lexer a literal of that length, "
        "with less than 16 MiB", "" if ok else "%s, %s, %d and %d MiB" % (said, kinds, a // MB, b // MB))
    said, kinds, a, b = seen(
        planted("src/verify_chain.py", [("(-|[0-9a-f]+) (", "(-|(?:[0-9a-f]{2})+) (")]),
        planted("src/orlog/syntax.py", [('"[^"]*(?:""[^"]*)*"', '"(?:[^"]|"")*"')]))
    plant("a-pattern-that-keeps-each-turn", a >= 16 * MB and b >= 16 * MB, "with the repeated groups back, the verifier "
          "takes %d MiB and the lexer %d" % (a // MB, b // MB))
    cut = trace.rindex(b" ")                    # the last event's payload, one digit short
    half = verify(verifier, trace[:cut - 1] + trace[cut:])
    row(half.endswith("trace line %d: its payload ends in half a byte" % it.events), "verifier: a payload that ends in "
        "half a byte is BROKEN, at its line", half[:160])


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

    def without_its_certificate(orl=None):
        """The same ratification into a ledger that holds no certificate line: a wrong digit in the sha256 reads so."""
        alone = os.path.join(home, "e2e-alone.jsonl")
        if os.path.exists(alone):
            os.remove(alone)
        return orl_cli("ratify", src, "--claim", "§2", "--note", FIXTURE, "--ground", "certificate", "--certificate",
                       "%s:%s" % (rec["statement_sha256"], DH5_THM), "--ledger", alone, orl=orl)
    until = "it grounds nothing until the ledger holds a certificate line of that statement and theorem (R9)"
    c5, o5 = without_its_certificate()
    row(c5 == 0 and until in o5 and "grounds nothing" not in o2, "orl.py ratify (DH-5): a ground naming a certificate that "
        "the ledger holds no line of is written, and the answer says that it grounds nothing until there is one; where "
        "there is one it does not", "" if c5 == 0 and until in o5 else "%s | %s" % (o5.strip(), o2.strip()))
    _, o5 = without_its_certificate(planted("orl.py", [("    if \"certificate\" in entry and not certificate_held(",
                                                        "    if False and not certificate_held(")]))
    plant("ratify-silent-on-a-missing-certificate", "grounds nothing" not in o5, "without the check the answer is: "
          + o5.strip())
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
    _, _, named = court_names_registry(planted("orl.py", [("court_artifact(comp, p, registry, ledger)",
                                                          "court_artifact(comp, p, None, ledger)")]))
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
# M1 to M6: slice.py without one part of the relation (design note v2 section 3), each in a copy made in memory, and
# the program whose row it must fail
DH6_MUTANTS = {
    "M1-no-control-dependence": ("S3-control", [("        self.deps[n] |= ctrl\n        if op == \"if\":\n",
                                                 "        if op == \"if\":\n")]),
    "M2-no-weak-list-update": ("S9-list", [("                if weak:\n", "                if False:\n")]),
    "M3-no-procedure-summary": ("S8-procedure", [("            for loc in sorted(self.mod.get(g, ()), key=repr):\n",
                                                  "            for loc in ():\n")]),
    "M4-no-loop-fixed-point": ("S10-loop", [("            if not changed:\n                break\n        self.cache",
                                             "            break\n        self.cache")]),
    "M5-no-call-dependence": ("S11-call", [("                self.deps[n] |= self.called(f)\n", "")]),
    "M6-no-call-in-a-procedure": ("S12-call-in-a-procedure", [("|= {n} | self.called(f) ", "|= {n} ")]),
}
# S6 and S7: a lowering the slicer cannot read, in a copy of lower.py made in memory
DH6_S6 = [('            self.emit("claim", s.id, cid, t, snap, ref)\n',
           '            self.emit("mystery", t)\n            self.emit("claim", s.id, cid, t, snap, ref)\n')]
DH6_S6_SAY = [('            self.emit("say",', '            self.emit("mystery", 0)\n            self.emit("say",')]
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
          and all(got[n][2].startswith("rests on " + given[len(", given "):].replace(" and ", ", "))
                  for n, _, _, _, given in DH6.PROGRAMS)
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
    # S6 where the unknown operation (at each Say) stands in another function than the claim's: in the caller of its
    # procedure, or in a procedure performed before it; what it writes is not known there either
    low = planted("src/orlog/lower.py", DH6_S6_SAY)
    apart = {"in the caller": ("§3.1", [
        "§1 Let y be 0.", "§2 Increase y by 1.", "§3 To check, do the following.",
        "§3.1 We claim that y equals 1, by the owner.", "§4 Say 1.", "§5 Perform check."]),
             "in a procedure performed before it": ("§5", [
        "§1 Let y be 0.", "§2 Increase y by 1.", "§3 To show, do the following.", "§3.1 Say 1.", "§4 Perform show.",
        "§5 We claim that y equals 1, by the owner."])}

    def unknown_apart(slicer):
        got = {}
        for where, (k, lines) in apart.items():
            _, rows = dh6_rows_of(dh6_run(arb, "S6-apart", DH6.text(lines)),
                                  functools.partial(slicer.slice_claims, lower_mod=low))
            got[where] = (rows[k]["slice"][:10], rows[k]["grounding"])
        return got
    got = unknown_apart(SLICE)
    ok = all(v == ("UNRESOLVED", "UNGROUNDED") for v in got.values())
    row(ok, "court R10 (DH-6 S6): with the unknown operation in another function than the claim's (the caller of its "
        "procedure; a procedure performed before it), the claim reads UNRESOLVED and is never GROUNDED",
        "" if ok else json.dumps(got))
    got = unknown_apart(planted("src/orlog/slice.py", [("        if a.fn_broken: ",
                                                        "        if a.claim_node[k][1] in a.fn_broken: ")]))
    plant("slice-reads-its-own-function-only", all(v == ("RESOLVED", "GROUNDED") for v in got.values()),
          "a slicer that asks only whether the claim's own function holds an unknown operation reads both RESOLVED and "
          "GROUNDED, so the row fails")
    # what S11's dependence grants: a premise standing in a procedure covers what decides its calls, as the same
    # premise under an If at the top level does (a rule that grants needs a row of its own: AGENTS.md section 4)
    lines = ["§1 Let k be 1.", "§2 Let y be 0.", "§3 Increase y by 1.", "§4 To check, do the following.",
             "§4.1 We claim that y equals 1, by the owner%s.", "§5 If k equals 1, perform check.",
             "§6 We claim that k equals 1, by the owner, given §4.1."]
    top = lines[:3] + ["§4 If k equals 1, do the following.", lines[4], lines[6].replace("§6", "§5")]
    got = []
    for src, last in ((lines, "§6"), (top, "§5")):
        for given in ("", ", given §1"):
            _, rows = dh6_rows_of(dh6_run(arb, "S11-premise", DH6.text(src, given)))
            got.append((rows["§4.1"]["undeclared"][:21], rows["§4.1"]["grounding"], rows[last]["undeclared"],
                        rows[last]["grounding"]))
    want = [("UNDECLARED-DEPENDENCY", "UNGROUNDED", "none", "UNGROUNDED"), ("none", "GROUNDED", "none", "GROUNDED")]
    row(got == want * 2, "court R10 (DH-6 S11): a claim resting on a premise in a procedure is covered by what decides "
        "that procedure's calls, and GROUNDED only when the premise declares it, exactly as without the procedure",
        "" if got == want * 2 else json.dumps(got))
    # and what it asks of a claim by certificate: where the cited clause stands in the claim's own procedure, one call
    # runs both, so what decides the call is in the cited clause's slice, as an If around both is
    cited = {name: dh6_run(arb, "cited-" + name, DH6.text(["§1 Let k be 1.", "§2 Let y be 0."] + x)) for name, x in (
        ("block", ["§3 If k equals 1, do the following.", "§3.1 Set y to 5.",
                   "§3.2 We claim that y equals 5, by the certificate of §3.1."]),
        ("procedure", ["§3 To work, do the following.", "§3.1 Set y to 5.",
                       "§3.2 We claim that y equals 5, by the certificate of §3.1.", "§4 If k equals 1, perform work."]),
        ("two procedures", ["§3 To work, do the following.", "§3.1 Set y to 5.", "§4 To check, do the following.",
                            "§4.1 We claim that y equals 5, by the certificate of §3.1.", "§5 Perform work.",
                            "§6 If k equals 1, perform check."]))}

    def cited_readings(slice_fn=None):
        return {name: [(r["undeclared"] == "none", "§1 (" in r["undeclared"], r["grounding"])
                       for r in dh6_rows_of(run, slice_fn)[1].values()] for name, run in cited.items()}
    want = {"block": [(True, False, "GROUNDED")], "procedure": [(True, False, "GROUNDED")],
            "two procedures": [(False, True, "UNGROUNDED")]}
    got = cited_readings()
    row(got == want, "court R10 (DH-6 S11): a claim by certificate of a clause in its own procedure is covered over what "
        "decides that procedure's calls, as without the procedure; by one of a clause in another procedure it is not",
        "" if got == want else json.dumps(got))
    got = cited_readings(planted("src/orlog/slice.py", [("            if _top(c) is _top(site.clause):", "            if "
                                                         "False:")]).slice_claims)
    plant("slice-cites-without-the-call", got["procedure"] == [(False, True, "UNGROUNDED")] and got["block"] == want["block"],
          "under the plant the claim in the procedure is asked for the constant that decides the call, and the one in the "
          "block is not")
    # M1 to M6: each mutant of slice.py fails the row of the part of the relation it drops
    for mname, (target, edits) in DH6_MUTANTS.items():
        mutant = planted("src/orlog/slice.py", edits)
        name, lines, k, names, given = next(x for x in DH6.PROGRAMS if x[0] == target)
        _, rows = dh6_rows_of(runs[target], mutant.slice_claims)
        plant("slice-" + mname, not dh6_undeclared(rows[k], names), "under the mutant %s reads %s, so the %s row "
              "fails" % (k, rows[k].get("undeclared"), target.split("-")[0]))
    # a constant set inline in an If: every definition counts (DS-1 (c), DOCTRINE T12), under the clause it stands in
    inline = {"§2": ("§3", ["§1 Let k be 7.", "§2 If true, set k to 8.",
                            "§3 We claim that k equals 8, by the owner, given §1."]),
              "§3": ("§4", ["§1 Let k be 7.", "§2 If false, say 1.", "§3 Otherwise, set k to 8.",
                            "§4 We claim that k equals 8, by the owner, given §1."]),
              "§4": ("§5", ["§1 Let k be 7.", "§2 If false, say 1.", "§3 Otherwise, if false, say 2.",
                            "§4 Otherwise, if true, set k to 8.", "§5 We claim that k equals 8, by the owner, given §1."])}
    inline_runs = {name: (k, dh6_run(arb, "inline", DH6.text(lines))) for name, (k, lines) in inline.items()}

    def inline_named(slice_fn=None):
        got = {name: dh6_rows_of(run, slice_fn)[1][k] for name, (k, run) in inline_runs.items()}
        return (all(dh6_undeclared(r, [name]) for name, r in got.items()),
                {name: r.get("undeclared") for name, r in got.items()})
    named, got = inline_named()
    r = dh6_rows_of(dh6_run(arb, "inline-block", DH6.text([
        "§1 Let k be 7.", "§2 If true, do the following.", "§2.1 Set k to 8.",
        "§3 We claim that k equals 8, by the owner, given §1 and §2.1."])))[1]["§3"]
    ok = named and r["undeclared"] == "none" and r["grounding"] == "GROUNDED"
    row(ok, "court R10 (DH-6, DS-1 (c)): a constant set inline in an If, or in its Otherwise, is named as "
        "UNDECLARED-DEPENDENCY at that clause and withholds GROUNDED; the same Set in a block, named by given, grounds",
        "" if ok else "%s; the block: %s %s" % (json.dumps(got), r["undeclared"], r["grounding"]))
    named, got = inline_named(planted("src/orlog/slice.py", [("    for defs in (own, every):\n",
                                                              "    for defs in (own,):\n")]).slice_claims)
    plant("slice-skips-inline-definitions", not named, "a slicer that reads each clause's own statement only calls %s "
          "undeclared there, so the row fails" % " and ".join(sorted(set(got.values()))))
    named, got = inline_named(planted("src/orlog/slice.py", [("for _, b, ac in c.stmt.arms]",
                                                              "for _, b, ac in c.stmt.arms[:1]]")]).slice_claims)
    plant("slice-skips-an-otherwise-if", not named and got["§4"] == "none", "a slicer that reads an If's first arm and its "
          "last Otherwise finds nothing undeclared in an 'Otherwise, if' between them: " + str(got["§4"]))
    # what only an inline statement makes changing keeps its Let named, as before inline statements were read (DS-1 (c)
    # and the code differ there; definition_kinds says so, and that it is not settled)
    kept = dh6_run(arb, "inline-kept", DH6.text(["§1 Let k be 7.", "§2 If true, increase k by 1.",
                                                 "§3 We claim that k equals 8, by the owner."]))
    row(dh6_undeclared(dh6_rows_of(kept)[1]["§3"], ["§1"]), "court R10 (DH-6, DS-1 (c)): the Let of a variable that an "
        "inline statement alone makes changing is named all the same, as before inline statements were read")
    r = dh6_rows_of(kept, planted("src/orlog/slice.py", [("for defs in (every,) if inline else (own, every):",
                                                          "for defs in (every,):")]).slice_claims)[1]["§3"]
    plant("slice-drops-a-kept-let", r["undeclared"] == "none", "a slicer that counts inline statements alike asks for "
          "nothing there, which would grant: " + r["grounding"])
    # and only where the claim can rest on it: the If's condition, or its other arm, is no use of the constant. Each
    # law is read as its block form is, a claim resting on such a claim too, which covers no more than it names
    arms = {}
    for form, lines in (("inline", ["§3 If k is 7, set y to y plus 1; otherwise, set k to 8."]),
                        ("block", ["§3 If k is 7, do the following.", "§3.1 Set y to y plus 1.",
                                   "§4 Otherwise, do the following.", "§4.1 Set k to 8."])):
        n = 4 if form == "inline" else 5
        arms[form] = dh6_run(arb, "arms-" + form, DH6.text(["§1 Let k be 7.", "§2 Let y be 0."] + lines + [
            "§%d We claim that y equals 1, by the owner, given §1 and §2." % n,
            "§%d We claim that k equals 7, by the owner, given §%d." % (n + 1, n)]))
    want = {"inline": [("§4", "none", "GROUNDED"), ("§5", "§3", "UNGROUNDED")],
            "block": [("§5", "none", "GROUNDED"), ("§6", "§4.1", "UNGROUNDED")]}

    def arm_readings(slice_fn=None):
        return {form: [(k, " ".join(re.findall(r"§[0-9.]+", r["undeclared"])) or r["undeclared"], r["grounding"])
                       for k, r in dh6_rows_of(run, slice_fn)[1].items()] for form, run in arms.items()}
    got = arm_readings()
    row(got == want, "court R10 (DH-6, DS-1 (c)): a constant set inline in an arm that a claim cannot rest on is not asked "
        "of it, and a claim that rests on that claim and on the constant has it to name, both as in blocks",
        "" if got == want else json.dumps(got, ensure_ascii=False))
    for name, old, new in (("slice-asks-for-the-other-arm", "    if not any(a.clauses[m] is a.all_clauses for m in seen):\n",
                            "    if False:\n"),
                           ("slice-covers-by-clause", "covered |= defined[tgt.stmt.id]", "covered |= slices[tgt.stmt.id][1]")):
        got = arm_readings(planted("src/orlog/slice.py", [(old, new)]).slice_claims)
        plant(name, got["inline"] != want["inline"] and got["block"] == want["block"], "under the plant the law reads "
              "%s, its block form as before" % json.dumps(got["inline"], ensure_ascii=False))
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


def arbiter_fault_rows(workdir, backends):
    """The arbiter where something goes wrong around a run: a law file with an odd name, a backend that is late, dies,
    does not start or is not the same twice. What the verdict and its note say. The programs run under Python, so most
    rows need no compiler."""
    # 1. a law file's name is its author's: no program sees it
    seen_by = tuple(b for b in backends if b in ("python", "c99")) or backends

    def handed(arbiter_cls, name):
        """(the names the programs' files were given, the dissent kind) for one law in a file of this name."""
        tags = []

        class Recording(arbiter_cls):
            def run(self, cmd, tag, **kw):
                tags.append(tag)
                return arbiter_cls.run(self, cmd, tag, **kw)
        w = Recording(workdir, backends=seen_by).arbitrate(prog("§1 Say 5."), name)[1]
        return tags, w["dissent_kind"]
    odd = ("ørlǫg", "日本", "n" * 160)
    plain = handed(Arbiter, "plain")
    got = {n: handed(Arbiter, n) for n in odd}
    ok = plain[1] == "NONE" and all(g == plain for g in got.values())
    row(ok, "arbiter: a law file named ørlǫg, 日本 or with 160 letters agrees as a plain one does, and the programs' files "
        "are named alike under all of them: a law file's name reaches no program (E11, for the file as for the folder)",
        "" if ok else "; ".join("%s %s" % (n[:8], g[1]) for n, g in got.items()))
    named = planted(ARBITER_PY, [('r = self.run(cmd, "%s-%s" % (RUN_TAG, b),', 'r = self.run(cmd, "%s-%s" % (w["name"], b),')])
    tags, kind = handed(named.Arbiter, odd[0])
    plant("law-name-on-the-command-line", tags != plain[0], "with a run's files named after the law file, a program is "
          "handed the name %s, and the run reads %s" % (tags[:1], kind))

    # what follows spoils the Python backend of one small law, through the arbiter's mutate hook
    five = prog("§1 Let a be 5.", "§2 Let b be 7.", "§3 Say a.", "§4 Say b.", "§5 Say a plus b.")
    say = "        self.out.write(line)\n"
    start = 'if __name__ == "__main__":\n'

    def spoilt(*pairs):
        return lambda b, src: functools.reduce(lambda s, p: py_mutant(*p)(b, s), pairs, src)

    def tried(arbiter_cls, mutate, src=five, **kw):
        """(the witness, its first note) of a spoilt run, or (None, the exception's name)."""
        try:
            w = arbiter_cls(workdir, backends=("python",), mutate=mutate, **kw).arbitrate(src, "fault")[1]
        except Exception as e:
            return None, "TRACEBACK " + type(e).__name__
        return w, (w["mismatch_notes"] or [{}])[0]

    # 2. a program that is not the same twice: its dissent is localized on the run it was read from
    def in_run(k, clause):
        """The text of this clause's Say spoilt in the program's k-th run in one folder, right in every other run."""
        return ("%s        if _run == %d and c == %d:\n            line = b'X' + line[1:]\n" % ("", k, clause))
    count = (start, start + "    _run = 1 + __import__('os').path.exists('seen')\n    open('seen', 'w').close()\n")
    once = spoilt(count, (say, in_run(1, 5) + say))
    twice = spoilt(count, (say, in_run(1, 5) + in_run(2, 3) + say))
    mute = spoilt((PY_CLOSE, PY_CLOSE + "\n        __import__('os').remove(_sys.argv[1])"))

    def own_run_ok(arbiter_cls):
        got = [tried(arbiter_cls, m)[1] for m in (once, twice)]
        got.append(tried(arbiter_cls, mute, prog("§1 Let a be 5."))[1])
        return ([g.get("first_divergent_event") for g in got[:2]] == [5, 5]
                and "its output file is missing" in got[2].get("detail", "")), str([
                    g.get("first_divergent_event") or g.get("detail") for g in got])
    ok, told = own_run_ok(Arbiter)
    row(ok, "arbiter: a dissent is localized on the run it was read from: a program wrong at event 5 in that run is "
        "named there, though its next run is right or wrong at event 3, and one that left no output file is told so",
        "" if ok else told)
    follow = '                seen = Followed({b: os.path.join(homes[b][0], "%s-%s.trace" % (RUN_TAG, b)) for b in dissent})\n'
    again = planted(ARBITER_PY, [(follow, '                for b in dissent:\n                    self.run(results[b]["cmd"], '
                                          '"%s-%s" % (RUN_TAG, b), trace=True, cwd=homes[b][0], tmp=homes[b][2])\n'
                                  + follow)])
    ok, told = own_run_ok(again.Arbiter)
    plant("localized-on-another-run", not ok, "localized on a second run of the program, as it was, the notes read %s"
          % told)

    # 3. a program that dies leaves its trace cut anywhere, and one gone wrong may leave lines that are no events
    comp = compile_bytes(five)
    lines = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal, trace=True).run().trace
    one, two = len(lines[0]) + 1, len(lines[1]) + 1

    def leaves(change):
        """The program writes its trace whole, changes it so, and dies. Its last word stands between a first line and a
        note."""
        return spoilt((PY_FINISH, "        self.trace.close()\n        d = open(_sys.argv[3], 'rb').read()\n"
                                  "        open(_sys.argv[3], 'wb').write(%s)\n"
                                  "        _sys.stderr.write('first\\nplanted: it died\\nnote: more\\n')\n"
                                  "        _sys.exit(1)" % change))
    ends = {"d[:0]": 1, "d[:1]": 1, "d[:5]": 1, "d[:%d]" % (one - 1): 1, "d[:%d]" % one: 2, "d[:%d]" % (one + 5): 2,
            "d[:%d]" % (one + two // 2): 2, "d + b'end\\n'": 6, "d + b'\\xff\\xfe\\n'": 6, "d + b'6 S x 00 00\\n'": 6,
            "d + b'6 S \\xff 00 00\\n'": 6}

    def cut_ok(arbiter_cls):
        got = {c: tried(arbiter_cls, leaves(c)) for c in ends}
        bad = [(c, n if w is None else n.get("first_divergent_event")) for c, (w, n) in got.items() if w is None
               or w["dissent_kind"] != "BACKEND-DISSENT" or n.get("first_divergent_event") != ends[c]
               or (c.startswith("d[") and not n.get("backend_payload", "").startswith("(no "))]
        return not bad, "%d of %d: %s" % (len(bad), len(ends), bad[:3])
    ok, told = cut_ok(Arbiter)
    row(ok, "arbiter: a trace cut at any of %d places, and one with a line after its end that is no event, are read as "
        "a dissent at the event that is not there whole, never as a payload and never as a traceback" % (
            sum(c.startswith("d[") for c in ends)), "" if ok else told)
    halves = planted(ARBITER_PY, [('if b.endswith(b"\\n") and b.count(b" ") == 4 else None', "if b else None")])
    ok, told = cut_ok(halves.Arbiter)
    plant("half-a-line-read-as-an-event", not ok, "with any line read as an event the notes go wrong for " + told)
    strict = planted(ARBITER_PY, [('got = b[:-1].decode("ascii", "replace")', 'got = b[:-1].decode("ascii")')])
    ok, told = cut_ok(strict.Arbiter)
    plant("a-line-of-five-fields-taken-for-text", not ok and "TRACEBACK UnicodeDecodeError" in told, "with the line "
          "decoded as ASCII or not at all, the arbitration ends there: " + told)

    # 4. what a note must say where it shows no two different payloads: how the program ended, or which field differs
    chain = ('        self.head = _hashlib.sha256(self.head + kind + _struct.pack(">II", c, len(payload)) + payload)'
             '.digest()\n')
    fields = {"kind": ("        kind = b'M' if c == 3 else kind\n", ["kind", "chain head"], "M", "§3"),
              "clause": ("        c = 3 if c == 4 else c\n", ["clause", "chain head"], "S", "§3")}

    def told_apart(arbiter_cls):
        bad = []
        w, n = tried(arbiter_cls, leaves("d[:%d]" % (one + two // 2)))
        if (n.get("exit"), n.get("stderr")) != (1, "planted: it died") or "may have failed later" not in n.get(
                "detail", ""):
            bad.append("the end")
        n = tried(arbiter_cls, leaves("d[:%d] + b'junk\\n' + d[%d:]" % (one, one + two)))[1]
        if n.get("first_divergent_event") != 2 or "trace ends" in n.get("detail", "trace ends"):
            bad.append("a line that is no event, with whole ones after it")
        for f, (edit, differs, kind, clause) in fields.items():
            w, n = tried(arbiter_cls, spoilt((chain, edit + chain)))
            if (n.get("differs"), n.get("backend_event_kind"), n.get("backend_clause")) != (differs, kind, clause):
                bad.append(f)
        w, n = tried(arbiter_cls, spoilt(('b"orlog-trace-0" + bytes.fromhex(', 'b"orlog-trace-1" + bytes.fromhex(')))
        if n.get("differs") != ["chain head"]:
            bad.append("the chain's head")
        return not bad, "not told: " + ", ".join(bad)
    ok, told = told_apart(Arbiter)
    row(ok, "arbiter: the note of a program that failed gives its exit status, its last word on stderr, and that it may "
        "have failed later than its trace shows, and says of no trace that goes on that it ends; where two payloads are "
        "equal it names what differs, the kind, the clause or the chain's head", "" if ok else told)
    mute = planted(ARBITER_PY, [('                note["differs"] = [f for f, x, y in zip(TRACE_FIELDS, a, got) if x != y]\n',
                                 "")])
    ok, told = told_apart(mute.Arbiter)
    plant("note-names-no-field", not ok, "without the field, two equal payloads stand side by side, and what differs is "
          + told)
    curt = planted(ARBITER_PY, [('        if run.get("exit") != 0:            # how', '        if False:  # how')])
    ok, told = told_apart(curt.Arbiter)
    plant("note-hides-how-it-ended", not ok, "without the program's end the note names an event and no failure: " + told)
    ends_there = planted(ARBITER_PY, [("its trace has no whole event here: ", "its trace ends here: ")])
    ok, told = told_apart(ends_there.Arbiter)
    plant("a-trace-that-goes-on-said-to-end", not ok, "with the former words the row fails: " + told)
    words = [told_apart(planted(ARBITER_PY, [e]).Arbiter)[0] for e in (
        ("said[-1][:300]", "said[0][:300]"), (' and not x.startswith("note: ")]', "]"))]
    plant("note-quotes-another-word", not any(words), "with the first line of stderr quoted, or the last one though it is "
          "a note, the row fails")

    # 5. two programs that wrote the reference's bytes and then failed do not stand together against it
    def pair(arbiter_cls, mutate):
        """The dissent kind of two backends, both the spoilt Python program, so that no compiler is needed."""
        from orlog.lower import Lowered

        class Pair(arbiter_cls):
            def build(self, backend, *a, **kw):
                return arbiter_cls.build(self, "python", *a, **kw)
        src = mutate("python", ARB.generate("python", Lowered(comp)))
        named = lambda b, s: src.replace('Rt("python", ', 'Rt("%s", ' % b)      # each receipt in its own backend's name
        return Pair(workdir, backends=("python", "c99"), mutate=named).arbitrate(five, "fault")[1]["dissent_kind"]
    fails = spoilt((PY_FINISH, PY_FINISH.replace("_sys.exit(0)", "_sys.exit(7)")))
    wrong = spoilt((say, "        line = line.replace(b'12', b'13')\n" + say))
    kinds = pair(Arbiter, fails), pair(Arbiter, wrong)
    row(kinds == ("BACKEND-DISSENT", "REFERENCE-DISSENT"), "arbiter: two backends that wrote the reference's bytes and "
        "exited 7 are BACKEND-DISSENT; two that agree on another output are REFERENCE-DISSENT", "%s, %s" % kinds)
    loose = planted(ARBITER_PY, [('\n                and all(r.get("exit") == 0 for r in rs.values()))\n', ")\n")])
    kind = pair(loose.Arbiter, fails)
    plant("failed-programs-stand-together", kind == "REFERENCE-DISSENT", "without the exit condition the two failed "
          "programs read %s, though each wrote what the reference wrote" % kind)

    # 6. a program that was built and that the host does not start: removed since, or no program on this machine
    def unstartable(arbiter_cls):
        class Gone(arbiter_cls):
            def build(self, *a, **kw):
                return (["gone.exe"],) + arbiter_cls.build(self, *a, **kw)[1:]
        return tried(Gone, None)
    w, n = unstartable(Arbiter)
    ok = (w is not None and w["dissent_kind"] == "STOPPED-BY-HOST" and w["stopped"] == ["python"]
          and not w["agreeing"] + w["dissenting"] and "did not start it" in n.get("detail", ""))
    row(ok, "arbiter: a program that was built and that the host does not start is STOPPED-BY-HOST with the host's "
        "reason, neither agreeing nor dissenting, never a traceback", "" if ok else str(n)[:300])
    unguarded = planted(ARBITER_PY, [("            except OSError as e:\n                if e.errno == getattr(errno, ",
                                      "            except ZeroDivisionError as e:\n                if e.errno == getattr("
                                      "errno, ")])
    w, n = unstartable(unguarded.Arbiter)
    plant("start-unguarded", w is None, "without the guard the arbitration ends in %s and gives no verdict" % n)

    # 7. memory: a reference that has none left is the host's stop, and a late dissent costs no trace held whole
    def starved(run, clause):
        """The reference has no memory from this clause of its run-th run on."""
        runs = []

        @contextlib.contextmanager
        def patch():
            saved = Interp.stmt
            runs.append(1)

            def stmt(self, c, s):
                if len(runs) == run and c.id >= clause:
                    raise MemoryError
                return saved(self, c, s)
            Interp.stmt = stmt
            try:
                yield
            finally:
                Interp.stmt = saved
        return patch
    w, n = tried(Arbiter, None, reference_patch=starved(1, 1))
    ok = (w is not None and w["dissent_kind"] == "STOPPED-BY-HOST" and w["stopped"] == ["reference"]
          and "ran out of memory" in n["detail"])
    row(ok, "arbiter: a reference that runs out of memory is STOPPED-BY-HOST, as one past its budget is: no receipt, no "
        "refusal, never a traceback", "" if ok else str(n)[:300])
    unheld = planted(ARBITER_PY, [("        except (HostStop, MemoryError) as e:", "        except HostStop as e:")])
    w, n = tried(unheld.Arbiter, None, reference_patch=starved(1, 1))
    plant("reference-memory-unguarded", w is None, "without the guard the arbitration ends in %s" % n)

    def wrong_in(clause):
        return spoilt((say, "        if c == %d:\n            line = b'X' + line[1:]\n" % clause + say))

    def second_run(arbiter_cls):
        """The reference has no memory from clause 4 of its second run on: the notes of a program wrong at event 5, not
        found again, and of one wrong at event 3, found before."""
        got = [tried(arbiter_cls, wrong_in(c), reference_patch=starved(2, 4)) for c in (5, 3)]
        ok = (all(w is not None and w["dissent_kind"] == "BACKEND-DISSENT" and w["dissenting"] == ["python"]
                  for w, _ in got) and [n.get("first_divergent_event") for _, n in got] == [None, 3]
              and "ran out of memory when it ran again" in got[0][1]["detail"] and "first 2 events" in got[0][1]["detail"])
        return ok, "; ".join("%s: %s" % (w and w["dissent_kind"], str(n)[:150]) for w, n in got)
    ok, told = second_run(Arbiter)
    row(ok, "arbiter: a dissent stands though the reference runs out of memory when it runs again to find the place: the "
        "note says so, and a place found before that is named", "" if ok else told)
    once_only = planted(ARBITER_PY, [("                except MemoryError:         # the dissent",
                                      "                except ZeroDivisionError:   # the dissent")])
    ok, told = second_run(once_only.Arbiter)
    plant("second-run-unguarded", not ok, "without the guard the dissent is lost: " + told[:60])

    def unwritten(arbiter_cls):
        """The arbiter has no memory left where it writes a dissent down that it has found."""
        class Short(arbiter_cls):
            def localize(self, *a):
                raise MemoryError
        w, n = tried(Short, wrong_in(3))
        return (w is not None and w["dissent_kind"] == "BACKEND-DISSENT" and w["dissenting"] == ["python"]
                and n["kind"] == "DIVERGENCE" and "the arbiter ran out of memory" in n["detail"]), str(n)[:200]
    ok, told = unwritten(Arbiter)
    row(ok, "arbiter: a dissent stands though the arbiter runs out of memory when it writes the place down", "" if ok else
        told)
    ok, told = unwritten(planted(ARBITER_PY, [("                    except MemoryError:     # here too",
                                               "                    except ZeroDivisionError:   # here too")]).Arbiter)
    plant("a-dissent-lost-in-its-note", not ok, "without the guard: " + told[:120])

    def no_room(b, src):
        raise MemoryError
    w, n = tried(Arbiter, no_room)
    ok = w is not None and (w["dissent_kind"], w["stopped"], n["detail"]) == (
        "STOPPED-BY-HOST", ["arbiter"], "STOPPED-BY-HOST: the arbiter ran out of memory")
    row(ok, "arbiter: memory that runs out after the reference's run, where the outputs are compared, is the host's stop "
        "too, and the arbiter is named", "" if ok else str(n)[:300])
    outside = planted(ARBITER_PY, [("            return self.compared(comp, w, ref)\n", ""), (
        "            return comp, w, None\n\n    def compared(",
        "            return comp, w, None\n        return self.compared(comp, w, ref)\n\n    def compared(")])
    w, n = tried(outside.Arbiter, no_room)
    plant("arbiter-memory-unguarded", w is None, "with the guard around the reference alone it ends in %s" % n)
    long = prog("§1 Let a be 5.", "§2 For each i from 1 to 10000, do the following.", "§2.1 Set a to i.", "§3 Say a.")
    late = spoilt((say, "        line = line.replace(b'10000', b'10001')\n" + say))

    def held(arbiter_cls):
        """(the event the note names, the bytes the arbiter held at most) for a law whose 20,002nd event is wrong."""
        import tracemalloc
        tracemalloc.start()
        try:
            n = tried(arbiter_cls, late, long)[1]
            return n.get("first_divergent_event"), tracemalloc.get_traced_memory()[1]
        finally:
            tracemalloc.stop()
    event, peak = held(Arbiter)
    ok = event == 20002 and peak < 2 * 10 ** 6
    row(ok, "arbiter: a dissent at event 20,002 is named there while the arbiter holds less than 2 MB: the two traces "
        "are compared line by line, never held", "" if ok else "event %s, %d bytes" % (event, peak))
    whole = planted(ARBITER_PY, [("        self.n += 1\n        for b, fh",
                                  "        self.n += 1\n        self.at.setdefault('', []).append(line)\n        for b, fh")])
    event, more = held(whole.Arbiter)
    plant("trace-held-whole", more >= 2 * 10 ** 6, "with the reference's trace kept as a list the arbiter holds more "
          "than 2 MB for the same law")

    # 8. orl.py over a chain verifier that the host stopped or did not start, or that died before it printed its lines
    held_law = os.path.join(workdir, "fault-claim.orl")
    with open(held_law, "wb") as fh:
        fh.write(prog("§1 Let a be 5.", "§2 We claim that a is positive, by computation."))

    def cli(*args, orl=None, arbiter=Arbiter, **kw):
        """orl.py in this process, over the Python backend and this arbiter: (its exit status, what it printed)."""
        m = orl or ORL
        saved, m.Arbiter = m.Arbiter, functools.partial(arbiter, **kw)
        try:
            return orl_cli(*args, "--backends", "python", "--workdir", workdir, orl=m)
        finally:
            m.Arbiter = saved

    @contextlib.contextmanager
    def verifier(fate):
        import subprocess
        real = subprocess.run

        def run(args, *a, **kw):
            if ARB.VERIFY_PY not in args:
                return real(args, *a, **kw)
            if fate == "late":
                raise subprocess.TimeoutExpired(args, kw["timeout"])
            if fate == "not started":
                raise OSError(12, "planted: no memory for it")
            return subprocess.CompletedProcess(args, 1, b"", b"MemoryError\n")
        subprocess.run = run
        try:
            yield
        finally:
            subprocess.run = real

    def unverified(**kw):
        got = []
        for fate in ("late", "dead", "not started"):
            with verifier(fate):
                got.append((cli("run", held_law, **kw), cli("court", held_law, **kw)))
        ok = all(r == 2 and "STOPPED-BY-HOST  stopped by the host [chain verifier]" in ro and c == 2
                 and co.startswith("STOPPED-BY-HOST: the chain verifier ") and "BROKEN" not in ro + co
                 for (r, ro), (c, co) in got)
        return ok, " | ".join("run %s, court %s %s" % (r, c, co.strip()[:90]) for (r, _), (c, co) in got)
    ok, told = unverified()
    row(ok, "orl.py run and court: a chain verifier that ran past the wall clock, that died without its lines, or that "
        "the host did not start is the host's stop, named so with exit 2 by both; no receipt is called broken",
        "" if ok else told)
    needed = planted(ARBITER_PY, [("            except OSError as e:                # no memory",
                                   "            except ZeroDivisionError as e:      # no memory")])
    ok, told = unverified(arbiter=needed.Arbiter)
    plant("verifier-start-unguarded", not ok and "cannot use a file" in told, "without the guard the verdict of the "
          "programs that ran is lost, as over a file that is not there: " + told.split(" | ")[-1])
    silent = planted(ARBITER_PY, [('                stopped.append("chain verifier")\n', "")])
    ok, told = unverified(arbiter=silent.Arbiter)
    plant("run-silent-over-an-unverified-chain", not ok, "without it in the run's stops, 'run' agrees and exits 0 over "
          "receipts that nothing bound to a trace: " + told[:60])
    blaming = planted("orl.py", [('    if w["chain"].get("stopped"):  ', "    if False:  ")])
    ok, told = unverified(orl=blaming)
    plant("late-verifier-read-as-a-broken-receipt", not ok and "RECEIPT-BROKEN" in told, "without the reading the court "
          "blames the receipt: " + told[:120])

    dies = spoilt((PY_FINISH, "        __import__('os')._exit(9)"))

    def dead_ok(arbiter_cls):
        (r, ro), (c, co) = [cli(x, held_law, arbiter=arbiter_cls, mutate=dies) for x in ("run", "court")]
        ok = (r == c == 2 and "dissent [python] BACKEND-DISSENT" in ro and "BROKEN" not in ro + co
              and "integrity CONTESTED" in co)
        return ok, "run %s, court %s %s" % (r, c, co.strip().split("\n")[0][:120])
    ok, told = dead_ok(Arbiter)
    row(ok, "orl.py run and court: a program that died in its run, with its receipt's file opened and empty, is a "
        "dissent, and the court reads CONTESTED: no receipt was written, so none is broken", "" if ok else told)
    empty = planted(ARBITER_PY, [('(open(rec, "rb").read() or None) if', 'open(rec, "rb").read() if')])
    ok, told = dead_ok(empty.Arbiter)
    plant("empty-file-read-as-a-receipt", not ok and "RECEIPT-BROKEN" in told, "with the empty file read as a receipt the "
          "court reads nothing: " + told)

    # 9. the chain verifier itself, over the reference's own files, in this process
    def by_reference(src, name):
        """(the law's seal, the trace's path, the receipt's path) of one law, as the reference would write them."""
        c = compile_bytes(src)
        it = Interp(c.prog, c.an, c.law_seal, c.text_seal, trace=True).run()
        paths = [os.path.join(workdir, name + ext) for ext in (".trace", ".receipt")]
        for path, data in zip(paths, (("\n".join(it.trace) + "\n").encode("ascii"), it.receipt("reference"))):
            with open(path, "wb") as fh:
                fh.write(data)
        return [c.law_seal] + paths

    def verify(module, law, *args):
        import io
        buf = io.StringIO()
        try:
            with contextlib.redirect_stdout(buf):
                code = module.main([law, "fault"] + list(args))
        except Exception as e:
            code = "TRACEBACK " + type(e).__name__
        return code, buf.getvalue().splitlines()

    def verifier_peak(module):
        import tracemalloc
        law, trace, receipt = by_reference(long, "fault-long")
        tracemalloc.start()
        try:
            code, out = verify(module, law, "reference", trace, receipt)
            return code, out, tracemalloc.get_traced_memory()[1]
        finally:
            tracemalloc.stop()
    code, out, peak = verifier_peak(planted("src/verify_chain.py", []))
    ok = code == 0 and out[0].startswith("VERIFIED reference fault 20002 ") and peak < 10 ** 6
    row(ok, "verifier: a trace of 20,002 events is verified while less than 1 MB is held: it is read line by line",
        "" if ok else "exit %s, %d bytes" % (code, peak))
    at_once = planted("src/verify_chain.py", [("chain(bytes.fromhex(law_hex), fh)",
                                               "chain(bytes.fromhex(law_hex), fh.readlines())")])
    code, out, more = verifier_peak(at_once)
    plant("verifier-reads-the-trace-at-once", more >= 10 ** 6, "read at once, the same trace costs more than 1 MB (and "
          "a run near the host's budget many gigabytes)")

    # 10. a number of 5,000 digits in a receipt: Python's int() raises over 4,300, which neither reader had met
    law, trace, receipt = by_reference(five, "fault-digits")
    huge = os.path.join(workdir, "fault-digits-huge.receipt")
    with open(receipt, "rb") as fh:
        good = fh.read()
    with open(huge, "wb") as fh:
        fh.write(re.sub(rb"\nevents [0-9]+\n", b"\nevents " + b"1" * 5000 + b"\n", good))

    def digits_ok(vc, court):
        """The verifier over the huge receipt and then the good one, over no backend at all, and the court's reader."""
        code, out = verify(vc, law, "reference", trace, huge, "reference", trace, receipt)
        none = verify(vc, law)
        try:                    # by this court's own refusal: a planted copy has a class of its own
            with open(huge, "rb") as fh:
                court.read_receipt(fh.read())
            read_by = "accepted"
        except court.ReceiptBroken:
            read_by = ""
        except Exception as e:
            read_by = "TRACEBACK " + type(e).__name__
        return (code == 1 and [x.split(" ")[0] for x in out] == ["BROKEN", "VERIFIED"] and none[0] == 2
                and not read_by), "verifier %s with %d lines, over no backend %s; court %s" % (
                    code, len(out), none[0], read_by or "RECEIPT-BROKEN")
    VC = planted("src/verify_chain.py", [])
    ok, told = digits_ok(VC, COURT)
    row(ok, "verifier and court: a receipt whose event count has 5,000 digits is BROKEN to the one, which goes on to "
        "the next backend, and RECEIPT-BROKEN to the other, no traceback; the verifier given no backend at all "
        "answers with its usage and exit 2, never with 0", "" if ok else told)
    counted = planted("src/verify_chain.py", [('if (r["events"], r["trace-head"]) != (str(n), head):',
                                               'if (int(r["events"]), r["trace-head"]) != (n, head):')])
    ok, told = digits_ok(counted, COURT)
    plant("verifier-counts-with-int", not ok, "with the count read by int() the verifier stops at the first receipt: "
          + told)
    endless = planted(COURT_PY, [('DEC, HEX64 = r"(?:0|[1-9][0-9]{0,19})"', 'DEC, HEX64 = r"(?:0|[1-9][0-9]*)"')])
    ok, told = digits_ok(VC, endless)
    plant("court-reads-any-number", not ok, "with a count of any length read, the court's reader ends in a traceback: "
          + told)
    ok, told = digits_ok(planted("src/verify_chain.py", [("if len(argv) < 5 or (len", "if (len")]), COURT)
    plant("verifier-given-no-backend-passes", not ok, "without the least length of its call it checks nothing and says "
          "so with exit 0: " + told)

    # a trace with two faults: its first line counts wrong, and its last has no newline
    def first_fault(vc):
        try:
            return "none after %d events" % vc.chain(bytes(32), io.BytesIO(b"9 S 1 - " + b"0" * 64 + b"\n2 S 1 -"))[0]
        except ValueError as e:
            return str(e)
    said = first_fault(VC)
    row(said == "trace line 1 counts event 9", "verifier: of two faults of a trace the first is named", said)
    said = first_fault(planted("src/verify_chain.py", [(
        "    for i, line in enumerate(trace, 1):\n", "    trace = trace.read()\n"
        "    if not trace.endswith(b\"\\n\"):\n"
        "        raise ValueError(\"the trace's last line has no final newline\")\n"
        "    for i, line in enumerate(io.BytesIO(trace), 1):\n")]))
    plant("verifier-looks-at-the-end-first", said != "trace line 1 counts event 9", "with the trace read whole it "
          "says: " + said)

    # 11. a temporary folder whose path is outside the machine's code page, as an account's name can make it
    if "rust" in backends:
        import tempfile
        odd_temp = os.path.join(workdir, "temp-ørlǫg")
        os.makedirs(odd_temp, exist_ok=True)

        short = False                   # whether Windows has an ASCII name for the folder: asked here, not of the arbiter
        if os.name == "nt":
            import ctypes
            buf = ctypes.create_unicode_buffer(32768)
            ctypes.windll.kernel32.GetShortPathNameW(os.path.abspath(odd_temp), buf, len(buf))
            short = buf.value != "" and buf.value.isascii()

        def rust_under(module):
            saved, tempfile.tempdir = tempfile.tempdir, odd_temp
            try:
                w = module.Arbiter(workdir, backends=("rust",)).arbitrate(five, "fault")[1]
            finally:
                tempfile.tempdir = saved
            n = (w["mismatch_notes"] or [{}])[0].get("detail", "")
            return w["dissent_kind"] == "NONE" or not short and "set TMP" in n, "%s %s" % (w["dissent_kind"], n[-160:])
        ok, told = rust_under(ARB)
        row(ok, "arbiter: under a temporary folder named temp-ørlǫg the Rust backend builds and agrees; where the folder "
            "has no short name in ASCII, its failed build says to set TMP to an ASCII path", "" if ok else told)
        long_form = planted(ARBITER_PY, [('tmproot = ascii_path(tempfile.mkdtemp(prefix="orlog-run-"))',
                                          'tmproot = tempfile.mkdtemp(prefix="orlog-run-")'),
                                         ('"" if btmp.isascii() else', '"" if True else')])
        ok, told = rust_under(long_form)
        import subprocess               # whether rustc itself builds there: with another linker it may
        with open(os.path.join(odd_temp, "probe.rs"), "wb") as fh:
            fh.write(b"fn main() {}\n")
        bare = subprocess.run(["rustc", "probe.rs", "-o", "probe.exe"], cwd=odd_temp, capture_output=True,
                              env=dict(os.environ, TMP=odd_temp, TEMP=odd_temp, TMPDIR=odd_temp)).returncode == 0
        plant("temp-path-as-it-is", not ok, "with the folder's own path the build reads %s, as a plain rustc there does"
              % told.split(" ")[0], equivalent=bare)
        ok, told = rust_under(planted(ARBITER_PY, [('tmproot = ascii_path(tempfile.mkdtemp(prefix="orlog-run-"))',
                                                    'tmproot = tempfile.mkdtemp(prefix="orlog-run-")')]))
        plant("temp-path-not-shortened", not ok, "with the short name left unused, though there is one, the build reads "
              + told.split(" ")[0], equivalent=bare or not short)

    # 12. what no row had read: six wrong arbiters, each with one of the faults planted here, had passed every row
    want = {"backend": "python", "kind": "DIVERGENCE", "first_divergent_event": 5, "clause": "§5", "event_kind": "S",
            "reference_payload": "31320a", "backend_payload": "31330a", "differs": ["payload", "chain head"],
            "first_output_byte_differing": 5, "replacement": "the reference's bytes are kept (declared authority); "
                                                             "this backend's run is quarantined"}
    n = tried(Arbiter, wrong)[1]
    row(n == want, "arbiter: a last digit wrong in the fifth event is told whole: event 5, §5, S, the reference's 31320a "
        "against 31330a, the payload and the head, output byte 5", "" if n == want else str(n)[:300])
    a_side, b_side = 'note["reference_payload"] = a[3] if a else', 'note["backend_payload"] = got[3] if got else'
    for name, pairs, says in (
            ("note-counts-one-too-many", [('note["first_divergent_event"] = event\n',
                                           'note["first_divergent_event"] = event + 1\n')], "event 6"),
            ("note-changes-the-sides", [(a_side, 'note["backend_payload"] = a[3] if a else'),
                                        (b_side, 'note["reference_payload"] = got[3] if got else')],
             "the backend's payload as the reference's"),
            ("note-loses-the-byte", [('note["first_output_byte_differing"] = off\n',
                                      'note["first_output_byte_differing"] = 0\n')], "output byte 0")):
        n = tried(planted(ARBITER_PY, pairs[::-1]).Arbiter, wrong)[1]
        plant(name, isinstance(n, dict) and n != want, "under the plant the note gives " + says)

    @contextlib.contextmanager
    def clock_at_the_end():
        """The wall clock runs out as a program ends: its files are whole, and the host counts it as stopped."""
        import subprocess
        real = subprocess.run

        def run(args, *a, **kw):
            r = real(args, *a, **kw)
            if "timeout" in kw and ARB.VERIFY_PY not in args:
                raise subprocess.TimeoutExpired(args, kw["timeout"])
            return r
        subprocess.run = run
        try:
            yield
        finally:
            subprocess.run = real

    def late_ok(arbiter_cls):
        with clock_at_the_end():
            w, n = tried(arbiter_cls, None)
        return (w is not None and w["dissent_kind"] == "STOPPED-BY-HOST" and w["stopped"] == ["python"]
                and not w["agreeing"] + w["dissenting"] and n["detail"].startswith("timeout after ")), str(
                    w and (w["dissent_kind"], w["agreeing"]))
    ok, told = late_ok(Arbiter)
    row(ok, "arbiter: a program the wall clock stopped after its last byte is STOPPED-BY-HOST, neither agreeing nor "
        "dissenting, though every file it left is right", "" if ok else told)
    ended = planted(ARBITER_PY, [(
        '                return {"exit": None, "stopped": "timeout after %d s (a wall clock: host-dependent)" % self.timeout,\n'
        '                        "stderr": "", "out": None, "receipt": None, "trace": None}\n',
        '                r = subprocess.CompletedProcess(args, 0, b"", b"")\n                break\n')])
    ok, told = late_ok(ended.Arbiter)
    plant("stopped-program-read-as-ended", not ok, "with the time-out read as the program's end, the run reads " + told)

    class Unbuilt(Arbiter):
        def build(self, *a, **kw):
            raise RuntimeError("planted: no build")
    never = dict(mutate=spoilt((say, "        line = b'X' + line[1:]\n" + say)))

    def said_ok(orl=None):
        """orl.py run over a dissent, a failed build and a stop: exit 2 each time, and the line that says which."""
        talks = os.path.join(workdir, "fault-says.orl")
        with open(talks, "wb") as fh:
            fh.write(five)
        got = [cli("run", talks, orl=orl, **never), cli("run", talks, orl=orl, arbiter=Unbuilt)]
        with clock_at_the_end():
            got.append(cli("run", talks, orl=orl))
        heads = ["agree []  dissent [python] BACKEND-DISSENT\n", "agree []  dissent [] BUILD-FAILED  did not build "
                 "[python]\n", "agree []  dissent [] STOPPED-BY-HOST  stopped by the host [python]\n"]
        return ([c for c, _ in got] == [2, 2, 2] and all(h in o for h, (_, o) in zip(heads, got))), "exits %s; %s" % (
            [c for c, _ in got], got[0][1].split("ref ")[-1].split("\n")[0])
    ok, told = said_ok()
    row(ok, "orl.py run: a dissent, a failed build and a program the host stopped each exit 2, with a line that names "
        "which it is", "" if ok else told)
    for name, old, new in (
            ("run-exits-0-over-a-dissent", '            worst = max(worst, 2)\n    return worst or',
             '            worst = max(worst, 0)\n    return worst or'),
            ("run-prints-a-dissent-as-agreement", '",".join(w["agreeing"]), ",".join(w["dissenting"]),\n            '
             'w["dissent_kind"])', '",".join(w["agreeing"] + w["dissenting"]), "",\n            "NONE")')):
        ok, told = said_ok(planted("orl.py", [(old, new)]))
        plant(name, not ok, "under the plant: " + told)

    # 13. a run that agrees while its chain is broken: agreement does not look at the trace, and the court refuses it
    chains = {"never written": spoilt(('self.trace = open(argv[3], "wb") if len(argv) > 3 else None',
                                       "self.trace = None")),
              "one byte wrong": spoilt((PY_CLOSE, PY_CLOSE + "\n        d = open(_sys.argv[3], 'rb').read()\n        "
                                                            "open(_sys.argv[3], 'wb').write(d[:-2] + b'x\\n')"))}

    def broken_ok(orl=None):
        got = {k: (cli("run", held_law, orl=orl, mutate=m), cli("court", held_law, orl=orl, mutate=m))
               for k, m in chains.items()}
        return all(rc == cc == 2 and "agree [python]" in r and "\n    CHAIN BROKEN python " in r
                   and c.startswith("RECEIPT-BROKEN") for (rc, r), (cc, c) in got.values()), "exits %s; %s" % (
                       [(r[0], c[0]) for r, c in got.values()], got["never written"][0][1].strip())
    ok, told = broken_ok()
    row(ok, "orl.py run and court: where the bytes agree and the verifier finds a trace missing or wrong, the run says "
        "CHAIN BROKEN for that backend, whose receipt the court then refuses, and both exit 2", "" if ok else told)
    ok, told = broken_ok(planted("orl.py", [('            if not x.startswith("VERIFIED "):\n', "            if False:\n")]))
    plant("run-silent-over-a-broken-chain", not ok, "without the line 'run' prints only: " + told)
    ok, told = broken_ok(planted("orl.py", [('                print("    CHAIN %s" % x)\n                worst = max(worst, 2)\n',
                                             '                print("    CHAIN %s" % x)\n')]))
    plant("run-exits-0-over-a-broken-chain", not ok, "as it was before 2026-12-28: " + told.split(";")[0])

    # 14. the witness of a run in which nothing was compared, and an older witness of that name
    class Halting(Arbiter):
        def arbitrate(self, raw, name="program"):
            if name == "fault-last":
                raise RuntimeError("planted: orl.py ends here")
            return Arbiter.arbitrate(self, raw, name)
    wit = os.path.join(workdir, "fault-witness")
    laws = {"fault-refused": prog("§1 Let power be 5."), "fault-runs": five, "fault-last": five}
    for name, src in laws.items():
        with open(os.path.join(workdir, name + ".orl"), "wb") as fh:
            fh.write(src)

    def witnessed(orl=None, module=ARB):
        """[(status, claim class, what the witness certifies)], and whether an older one was left."""
        got = []
        cases = [("fault-refused", {}), ("fault-runs", dict(ops_budget=2)), ("fault-runs", dict(arbiter=Unbuilt)),
                 ("fault-runs", dict(mutate=no_room)), ("fault-runs", {}), ("fault-last", dict(arbiter=Halting)),
                 ("fault-absent", {}), ("fault-runs", dict(and_too=os.path.join(wit, "fault-runs.orl"))),
                 ("fault-runs", never)]
        for name, kw in cases:
            and_too = [kw["and_too"]] if "and_too" in kw else []
            kw = {k: v for k, v in kw.items() if k != "and_too"}
            path = os.path.join(wit, name + ".witness.json")
            os.makedirs(wit, exist_ok=True)
            with open(path, "wb") as fh:
                fh.write(b"{}")
            m = orl or planted("orl.py", [])
            m.witness_artifact = module.witness_artifact
            code = cli("run", os.path.join(workdir, name + ".orl"), *and_too, "--witness", wit, orl=m, **kw)[0]
            if not os.path.exists(path):
                got.append((code, "none", ""))
                continue
            with open(path, "rb") as fh:
                art = json.loads(fh.read().decode("ascii"))
            got.append((code, "an older one", "") if not art else (
                code, art["claim_class"], " | ".join(art["validity_scope"]["certifies"])))
        nothing, some = "orlog_nothing_compared", "orlog_cross_backend_agreement_only"
        compared = ("the receipt and the output of each backend named under agreeing are the reference's, byte for byte, but "
                    "for the receipt's line that names the backend, on this host, in this run; one named under dissenting "
                    "differed there, left one of the two out, named another backend in its receipt, or ended with another "
                    "status than 0")
        want = [
            (1, nothing, "nothing was compared: the text was refused when compiling (SYNTAX), so nothing was run"),
            (3, nothing, "nothing was compared: the host stopped the reference before that"),
            (2, nothing, "nothing was compared: no backend's run was there to compare: each failed to build, was stopped by "
                         "the host or refused its floating-point state"),
            (3, nothing, "no comparison is held: the host stopped the arbiter, and what it had found by then is not kept"),
            (0, some, compared), ("TRACEBACK RuntimeError", "none", ""), (1, "none", ""), (2, "none", ""), (2, some, compared)]
        return got == want, "; ".join("%s" % (g,) for g, x in zip(got, want) if g != x)[:300]
    ok, told = witnessed()
    row(ok, "orl.py run --witness: of a refused text, of a run whose reference the host stopped and of one whose backends "
        "did not build there is a witness, which says that nothing was compared and why; of a dissent there is one too, which "
        "says what was compared; an older witness of that name is gone even where the command itself fails, a file is not "
        "there or two have one name", "" if ok else told)
    for name, away in (("no-witness-of-a-refused-text", ("            write_witness(a, name, w)\n            worst = max("
                                                         "worst, 1)\n", "            worst = max(worst, 1)\n")),
                       ("no-witness-of-a-stopped-run", ("            write_witness(a, name, w)\n            worst = max("
                                                        "worst, 3)\n", "            worst = max(worst, 3)\n")),
                       ("no-witness-of-a-dissent", (
                           '            sys.stdout.write(bytes(ref.out).decode("utf-8"))\n        write_witness(a, name, w)\n',
                           '            sys.stdout.write(bytes(ref.out).decode("utf-8"))\n        if not w["dissenting"]:\n'
                           '            write_witness(a, name, w)\n')),
                       ("an-older-witness-left", ("    for name in dict.fromkeys(names) if a.witness else ():",
                                                  "    for name in ():")),
                       ("an-older-witness-left-by-an-early-end", (
                           "    for name in dict.fromkeys(names) if a.witness else ():", "    for name in names if a.witness "
                           "and all(os.path.isfile(f) for f in a.files) else ():"))):
        ok, told = witnessed(planted("orl.py", [away]))
        plant(name, not ok, "under the plant: " + told[:230])

    def two_older(orl=None):
        """Two older witnesses, and a command that ends before it runs: which are left, which are named, and whether a law
        was run all the same. One that cannot be removed is a folder of that name, on every system."""
        got = []
        for folders, names in ((0, ("fault-runs", "fault-absent")), (1, ("fault-runs", "fault-absent")),
                               (2, ("fault-runs", "fault-last"))):
            there = os.path.join(workdir, "fault-two-%d-%d" % (folders, orl is not None and id(orl)))
            older = [os.path.join(there, n + ".witness.json") for n in names]
            for i, path in enumerate(older):
                os.makedirs(path if i < folders else there, exist_ok=True)
                if i >= folders:
                    with open(path, "wb") as fh:
                        fh.write(b"{}")
            why = []
            for path in older[:folders]:
                try:
                    os.remove(path)
                except OSError as e:
                    why.append("cannot remove the older witness %s: %s" % (path, e.strerror))
            code, out = cli("run", *[os.path.join(workdir, n + ".orl") for n in names], "--witness", there, orl=orl)
            said = out.splitlines()
            got.append((code, [os.path.exists(p) for p in older], said == why + ["nothing was run"] if folders else
                        len(said) == 1 and said[0].startswith("cannot use ")))
        return got == [(1, [False] * 2, True), (1, [True, False], True), (1, [True] * 2, True)], str(got)
    ok, told = two_older()
    row(ok, "orl.py run --witness: with two files both older witnesses are gone where the command fails; each one that cannot "
        "be removed is named, nothing is run, the command ends with 1, and the other is gone all the same", "" if ok else told)
    for name, old, new in (
            ("the-first-older-witness-alone", "        if file_ids([old]) - given:", "        if name == names[0] and "
             "file_ids([old]) - given:"),
            ("one-that-stays-keeps-the-others", "                kept = True\n", "                return 1\n"),
            ("one-that-stays-and-a-run-all-the-same", "    if kept:\n", "    if False:\n"),
            ("nothing-was-run-not-said", '        print("nothing was run")\n', ""),
            ("why-one-stays-not-said", ': %s" % (old, e.strerror))\n                kept', ': %s" % (old, "no"))\n                kept')):
        ok, told = two_older(planted("orl.py", [(old, new)]))
        plant(name, not ok, "under the plant: " + told)

    def given_too(orl=None):
        """A file with a witness's name among the files to be read, spelled in another way: a shell's `laws/*` does that. The
        second spelling is Windows' longer form of the path, the third a link, where this account may make one. Last, a file
        of that name in another folder, which is no reason to keep the older witness."""
        there, away, got = os.path.join(workdir, "fault-given"), os.path.join(workdir, "fault-given-away"), []
        os.makedirs(there, exist_ok=True)
        os.makedirs(away, exist_ok=True)
        first, second = os.path.join(there, "x.orl"), os.path.join(there, "x.witness.json")
        absent, full, link = os.path.join(there, "absent.orl"), os.path.abspath(second), os.path.join(away, "link.orl")
        spelled = [os.path.join(there, ".", "x.witness.json")]
        if os.name == "nt":                 # a network path has a longer form of its own
            spelled.append("\\\\?\\UNC" + full[1:] if full.startswith("\\\\") else "\\\\?\\" + full)
        with open(second, "wb") as fh:
            fh.write(five)
        try:
            if not os.path.lexists(link):
                os.symlink(full, link)
            with open(link, "rb"):          # Windows may make one that it then does not follow
                spelled.append(link)
        except (OSError, NotImplementedError):
            pass
        for said in spelled:
            for path in (first, second):
                with open(path, "wb") as fh:
                    fh.write(five)
            for files in ((first, said, absent), (absent, first, said)):
                code, _ = cli("run", *files, "--witness", there, orl=orl)
                with open(second, "rb") if os.path.exists(second) else io.BytesIO(b"gone") as fh:
                    got.append((code, fh.read() == five))
            for _ in range(2):      # the first run writes x's witness over that law, and the second is given the witness
                code, out = cli("run", first, said, "--witness", there, orl=orl)
                got.append((code, "cannot use" not in out and os.path.exists(second)))
        other = os.path.join(away, "x.witness.json")
        for path in (second, other):
            with open(path, "wb") as fh:
                fh.write(five)
        code, _ = cli("run", first, other, absent, "--witness", there, orl=orl)
        got.append((code, os.path.exists(second), os.path.exists(other)))
        want = [(1, True), (1, True), (0, True), (1, True)] * len(spelled) + [(1, False, True)]
        return got == want, str(got), spelled[1:]
    ok, told, others = given_too()
    row(ok, "orl.py run --witness: a file that it is asked to read is not removed as an older witness, however its path is "
        "written; it is read, and where another file is not there it keeps its bytes; a file of the same name in another "
        "folder saves none", "" if ok else told)
    for name, new in (("a-file-to-be-read-removed", "if file_ids([old]):"),
                      ("a-file-to-be-read-known-by-its-path", "if os.path.exists(old) and os.path.abspath(old) not in map("
                       "os.path.abspath, a.files):"),
                      ("a-file-to-be-read-known-by-its-last-name", "if file_ids([old]) - given and os.path.basename(old) "
                       "not in map(os.path.basename, a.files):")):
        ok, told, _ = given_too(planted("orl.py", [("if file_ids([old]) - given:", new)]))
        plant(name, not ok, "under the plant: " + told, equivalent=name.endswith("by-its-path") and not others)
    for name, old, new, same in (("the-files-behind-a-missing-one-forgotten", "ValueError):\n            continue\n",
                                  "ValueError):\n            break\n", False),
                                 ("a-link-taken-for-a-file-of-its-own", "s = os.stat(p)", "s = os.lstat(p)",
                                  not any(p.endswith("link.orl") for p in others))):
        ok, told, _ = given_too(planted("orl.py", [(old, new)]))
        plant(name, not ok, "under the plant: " + told, equivalent=same)    # no link could be made here

    def unsure(orl=None):
        """What the system does not tell apart is not removed: over a made-up os.stat that numbers every file 0, and one that
        lets nobody look at x.witness.json. That file is once a law to be read, in another spelling, and once an older witness."""
        there, real, got = os.path.join(workdir, "fault-unsure"), os.stat, []
        os.makedirs(there, exist_ok=True)
        first, second = os.path.join(there, "x.orl"), os.path.join(there, "x.witness.json")
        full = os.path.abspath(second)
        if os.name == "nt":
            full = "\\\\?\\UNC" + full[1:] if full.startswith("\\\\") else "\\\\?\\" + full

        def numbered_0(p, *a, **kw):
            r = list(real(p, *a, **kw))[:10]
            return os.stat_result(r[:1] + [0] + r[2:])

        def refused(p, *a, **kw):
            if str(p).endswith("x.witness.json"):
                raise PermissionError(13, "Permission denied", p)
            return real(p, *a, **kw)
        for stat in (numbered_0, refused):
            for files in ((first, full), (first,)):
                for path in (first, second):
                    with open(path, "wb") as fh:
                        fh.write(five)
                os.stat = stat
                try:
                    code, _ = cli("run", *files, os.path.join(there, "absent.orl"), "--witness", there, orl=orl)
                finally:
                    os.stat = real
                got.append((code, os.path.exists(second)))
        return got == [(1, True)] * 4, str(got)
    ok, told = unsure()
    row(ok, "orl.py run --witness: where the system does not say which file one is, none is removed", "" if ok else told)
    for name, old, new in (
            ("a-file-without-a-number-known-by-its-path", "out.add((s.st_dev, s.st_ino))",
             "out.add((s.st_dev, s.st_ino or os.path.normcase(os.path.realpath(p))))"),
            ("one-that-may-not-be-looked-at-removed", "if file_ids([old]) - given:", "if not file_ids([old]) & given:")):
        ok, told = unsure(planted("orl.py", [(old, new)]))
        plant(name, not ok, "under the plant: " + told)
    ok, told = witnessed(module=planted(ARBITER_PY, [("    why = nothing_compared(w)\n", "    why = None\n")]))
    plant("a-witness-that-says-compared", not ok, "with the reason left out it certifies: " + told[told.index(
        "the receipt"):][:60])
    for name, old, new in (
            ("a-dissents-witness-says-nothing-was-compared", '    if w["agreeing"] or w["dissenting"]:\n        return None\n',
             '    if w["agreeing"]:\n        return None\n'),
            ("a-dissenting-program-called-equal", 'each backend named under agreeing are', 'each backend named under dissenting are'),
            ("a-stopped-arbiter-that-kept-all", "and what it had found by then is not kept", "and what it had found by then is kept")):
        ok, told = witnessed(module=planted(ARBITER_PY, [(old, new)]))
        plant(name, not ok, "under the plant: " + told[:230])

    # 14a. a law's own refusal: 5, and behind every 1, 2 and 3 when several files are run (NV-3)
    refusals = {"guard": ("MUST-FAILED", prog("§1 It must hold that 1 = 2.")),
                "claim": ("CLAIM-REFUTED", prog("§1 We claim that 1 = 2, by computation.")),
                "sum": ("OVERFLOW", prog("§1 Say 9223372036854775807 plus 1.")),
                "fuel": ("FUEL-EXHAUSTED", prog("§1 While true, at most 2 times, do the following.", "§1.1 Say 1.")),
                "rule": ("RULE-CONFLICT", prog("§1 Define a as 1.", "§2 Define a as 2.", "§3 Say a."))}
    at = {}
    for name, src in [(k, v[1]) for k, v in refusals.items()] + [
            ("whole", five), ("text", laws["fault-refused"]), ("late guard", five + "§6 It must hold that 1 = 2.\n".encode(
                "utf-8")), ("long", prog(
                "§1 For each i from 1 to 3000, do the following.", "§1.1 Let j be i."))]:
        at[name] = os.path.join(workdir, "own-%s.orl" % name)
        with open(at[name], "wb") as fh:
            fh.write(src)
    spoils = spoilt((say, "        if c == 5:\n            line = b'X' + line[1:]\n" + say))

    def own_ok(orl=None):
        got = {}
        for name, (code, _) in refusals.items():
            (r, ro), (c, co) = cli("run", at[name], orl=orl), cli("court", at[name], orl=orl)
            got[name] = (r, c, "ref REFUSED %s 1  agree [python]" % code in ro or name == "rule" and code in ro,
                         co.startswith("run REFUSED %s at §" % code))
        mixed = [cli("run", *[at[n] for n in names.split(" ")], orl=orl, **kw)[0] for names, kw in (
            ("guard whole", {}), ("whole guard", {}), ("guard text", {}), ("text guard", {}),
            ("guard whole", dict(mutate=spoils)),
            ("guard long", dict(ops_budget=1000)), ("long text", dict(ops_budget=1000)),
            ("long whole", dict(ops_budget=1000, mutate=spoils)),
            ("long whole", dict(ops_budget=1000, mutate=chains["never written"])))]
        courts = [cli("court", at[n], orl=orl, **kw)[0] for n, kw in (
            ("long", dict(ops_budget=1000)), ("late guard", dict(mutate=spoils)))]
        return (all(v == (5, 5, True, True) for v in got.values()) and mixed == [5, 5, 1, 1, 2, 3, 3, 3, 3]
                and courts == [3, 2]), "%s; mixed %s; court %s" % ({k: v[:2] for k, v in got.items()}, mixed, courts)
    ok, told = own_ok()
    row(ok, "orl.py run and court: a law's own refusal on which all agree exits 5, for a guard, a refuted claim, an "
        "overflow, spent fuel and a conflict of rules; with several files a 1, a 2 or a 3 goes before it, and 5 before 0; "
        "a 3 is not lowered by a later file, a refused text, a dissent or a broken chain, and in the court a dissent goes "
        "before the law's refusal", "" if ok else told)
    for name, old, new in (
            ("a-refused-law-exits-0", "    return worst or (LAW_REFUSED if refused else 0)\n", "    return worst\n"),
            ("the-greatest-number-wins", "    return worst or (LAW_REFUSED if refused else 0)\n",
             "    return max(worst, LAW_REFUSED if refused else 0)\n"),
            ("a-refused-text-lowers-the-status", "            worst = max(worst, 1)\n", "            worst = 1\n"),
            ("a-dissent-lowers-the-status", 'w.get("fpenv_broken"):\n            worst = max(worst, 2)\n',
             'w.get("fpenv_broken"):\n            worst = 2\n'),
            ("a-broken-chain-lowers-the-status", '                print("    CHAIN %s" % x)\n                worst = max(worst, 2)\n',
             '                print("    CHAIN %s" % x)\n                worst = 2\n'),
            ("the-court-exits-2-over-a-stopped-reference", '        print(w["mismatch_notes"][0]["detail"])\n        return 3\n',
             '        print(w["mismatch_notes"][0]["detail"])\n        return 2\n'),
            ("the-courts-refusal-before-a-dissent", '    if w["dissenting"] or w.get("build_failed") or w.get("stopped") or '
             'w.get("fpenv_broken"):\n        return 2\n    return LAW_REFUSED', '    if (w["dissenting"] or w.get('
             '"build_failed") or w.get("stopped")\n            or w.get("fpenv_broken")) and not ref.status.startswith('
             '"REFUSED "):\n        return 2\n    return LAW_REFUSED'),
            ("court-exits-0-over-a-refused-law", '    return LAW_REFUSED if ref.status.startswith("REFUSED ") else 0\n',
             "    return 0\n")):
        ok, told = own_ok(planted("orl.py", [(old, new)]))
        plant(name, not ok, "under the plant: " + told)
    exe = Arbiter(workdir, backends=("python",)).arbitrate(refusals["guard"][1], "own-alone")[1]
    row(exe["backends"]["python"]["exit"] == 0 and exe["reference"]["status"].startswith("REFUSED MUST-FAILED"),
        "a generated program whose law refuses still exits 0 by itself (RUNTIME-SPEC section 1)", str(
            exe["backends"]["python"]["exit"]))

    # 15. a program that got no memory: C and Python say so, and that is the host's stop, not a dissent
    none_left = ("        self.out.write(line)\n", "        raise MemoryError\n")
    joins = prog("§1 Let a be \"x\".", "§2 Set a to a followed by \"y\".", "§3 Say a.",
                 "§4 We claim that a is \"xy\", by computation.")
    joins_at = os.path.join(workdir, "fault-joins.orl")
    with open(joins_at, "wb") as fh:
        fh.write(joins)
    c_alloc, c_more = "    void *p = malloc(n ? n : 1);\n", "    void *p = realloc(q, n ? n : 1);\n"

    def c_spoilt(new, old=c_alloc):
        def m(b, src):
            if b != "c99":
                return src
            if src.count(old) != 1:
                raise AssertionError("the allocation's anchor occurs %d times" % src.count(old))
            return src.replace(old, new)
        return m
    spent = [("python", spoilt(none_left))]
    if "c99" in backends:
        spent += [("c99", c_spoilt("    void *p = NULL;\n    (void)n;\n")),
                  ("c99", c_spoilt("    void *p = NULL;\n    (void)q;\n    (void)n;\n", c_more))]

    def no_memory(arbiter_cls=Arbiter, alter=lambda src: src):
        got = []
        for b, m in spent:
            opts = dict(arbiter=lambda wd, backends=None, mutate=None, b=b, m=m, **kw: arbiter_cls(
                wd, backends=(b,), mutate=lambda x, src: alter(m(x, src))))
            (r, ro), (c, co) = cli("run", joins_at, **opts), cli("court", joins_at, **opts)
            got.append((b, r, c, "STOPPED-BY-HOST  stopped by the host [%s]" % b in ro and "the program got no memory" in ro
                        and "integrity INCOMPLETE (stopped by the host: %s)" % b in co, ro.split("dissent ")[1].split("\n")[0]))
        return all((r, c, said) == (2, 2, True) for _, r, c, said, _ in got), str(got)
    ok, told = no_memory()
    row(ok, "arbiter: a %s that got no memory ends with status 6 and one line, and is read as the host's stop, neither "
        "agreeing nor dissenting; run and court exit 2" % ("Python program" if len(spent) == 1 else "Python program, or a C "
                                                           "program at a new block or at more of an old one,"),
        "" if ok else told)
    ok, told = no_memory(planted(ARBITER_PY, [("                if out_of_memory(b, r):\n", "                if False:\n")]).Arbiter)
    plant("no-memory-read-as-a-dissent", not ok, "with its status not read, the run says: " + told)
    ok, told = no_memory(alter=lambda src: src.replace("    if not issubclass(kind, MemoryError):\n", "    if True:\n").replace(
        'fputs("orlog: out of memory\\n", stderr);\n    exit(6);', 'fputs("orlog: out of memory\\n", stderr);\n    exit(3);'))
    plant("no-memory-without-a-status", not ok, "with the status that a misuse has, or a traceback's: " + told)

    early = [spoilt(("\n%s\n" % old, "\n%s\n" % new)) for old, new in (
        ("import hashlib as _hashlib", "raise MemoryError"),
        ('            self.receipt = open(argv[2], "wb")      # at the start, as the C and Rust runtimes do',
         "            raise MemoryError"))]

    def from_the_start(alter=lambda src: src):
        return [Arbiter(workdir, backends=("python",), mutate=lambda b, src, m=m: alter(m(b, src))).arbitrate(
            joins, "fault")[1]["dissent_kind"] for m in early]
    got = from_the_start()
    row(got == ["STOPPED-BY-HOST"] * 2, "arbiter: a Python program that gets no memory for its own imports, or where it opens "
        "its files, says so with status 6 as well", str(got))
    got = from_the_start(lambda src: src.replace("\n_sys.excepthook = _no_memory\n", "\n"))
    plant("no-memory-heard-too-late", got == ["BACKEND-DISSENT"] * 2, "with it heard only once the files are open: %s" % got)

    others = [spoilt((old, new)) for old, new in (
        ("\nimport hashlib as _hashlib\n", "\nraise KeyError('planted')\n"), (none_left[0], "        raise KeyError('planted')\n"))]

    def other_errors(alter=lambda src: src):
        got = []
        for m in others:
            w = Arbiter(workdir, backends=("python",), mutate=lambda b, src, m=m: alter(m(b, src))).arbitrate(joins, "fault")[1]
            got.append((w["dissent_kind"], w["mismatch_notes"][0].get("stderr", "")))
        return got
    want = [("BACKEND-DISSENT", "KeyError: 'planted'")] * 2
    got = other_errors()
    row(got == want, "arbiter: any other error of a Python program, before its files are open and after, is a dissent, and the "
        "note names it", "" if got == want else str(got))
    for name, old, new in (("any-fault-told-as-no-memory", "    if not issubclass(kind, MemoryError):\n", "    if False:\n"),
                           ("other-errors-hidden", "        return _sys.__excepthook__(kind, e, tb)\n", "        return None\n")):
        got = other_errors(lambda src: src.replace(old, new))
        plant(name, all(g != x for g, x in zip(got, want)), "under the plant: %s" % got)

    own = "import os, sys\nsys.__excepthook__(MemoryError, MemoryError(), None)\nsys.stderr.flush()\nos._exit(1)\n"

    def in_colour(arbiter_cls=Arbiter):
        """CPython's own line for an error without a place, as it writes it where it cannot read a program, while the
        host asks for colours."""
        kept = {k: os.environ.pop(k, None) for k in ("FORCE_COLOR", "NO_COLOR")}
        os.environ["FORCE_COLOR"] = "1"
        try:
            w = arbiter_cls(workdir, backends=("python",), mutate=lambda b, src: own).arbitrate(joins, "fault")[1]
        finally:
            os.environ.pop("FORCE_COLOR")
            os.environ.update({k: v for k, v in kept.items() if v is not None})
        return w["dissent_kind"], w["mismatch_notes"][0].get("stderr", "")
    got = in_colour()
    row(got[0] == "STOPPED-BY-HOST", "arbiter: CPython's line MemoryError is read as such where FORCE_COLOR asks for colours "
        "too", str(got))
    got = in_colour(planted(ARBITER_PY, [(', NO_COLOR="1")', ")")]).Arbiter)
    import subprocess                   # whether this CPython colours the line at all
    asked = {k: v for k, v in os.environ.items() if k != "NO_COLOR"}
    bare = subprocess.run([sys.executable, "-I", "-B", "-c", own], env=dict(asked, FORCE_COLOR="1"), capture_output=True,
                          stdin=subprocess.DEVNULL).stderr
    plant("the-line-in-colour", got[0] == "BACKEND-DISSENT", "handed on, the variable colours it: %r" % (got,),
          equivalent=b"\x1b" not in bare)         # a CPython before 3.13 colours nothing

    def unread(module=ARB):
        """Stand-ins for CPython without the memory to read the program and for a program that says it has none, and for
        others that end alike and are neither: how each is read, with its note's words. And the reading by itself, of the
        same end by a C program and of the line with words behind it."""
        alone = "import os\nos.write(2, b'MemoryError\\n')\nos._exit(1)\n"
        said = alone.replace("MemoryError", "orlog: out of memory").replace("_exit(1)", "_exit(6)")
        opened = "import sys\nopen(sys.argv[1], 'wb').close()\n"
        held = "import sys\nwith open(sys.argv[2], 'wb') as fh:\n    fh.write(b'orlog-receipt-0\\n')\n"
        ends = (alone, said, opened + alone, "raise MemoryError\n", held + alone, held + said,
                "import os\nos._exit(6)\n")
        got = []
        for e in ends:
            w = module.Arbiter(workdir, backends=("python",), mutate=lambda b, src, e=e: e).arbitrate(joins, "fault")[1]
            got.append(w["dissent_kind"] + ("" if w["dissenting"] else ": " + w["mismatch_notes"][0]["detail"]))
        by_itself = [module.out_of_memory(b, {"exit": 1, "stderr": s, "out": None, "receipt": None}) for b, s in (
            ("python", "MemoryError\n"), ("c99", "MemoryError\n"), ("rust", "MemoryError\n"),
            ("python", "MemoryError\nand more\n"), ("python", "MemoryError: Parser stack overflowed\n"))]
        return got, by_itself
    stop = "STOPPED-BY-HOST: the program got no memory from the host (exit %d)"
    want = ([stop % 1, stop % 6] + ["BACKEND-DISSENT"] * 5, [True] + [False] * 4)
    got = unread()
    row(got == want, "arbiter: a Python program that CPython had no memory to read (status 1, the line MemoryError alone and "
        "no file) is the host's stop; one that had opened its files, left a traceback or a receipt, or ended with status 6 "
        "and no word is a dissent, and so is a C program with that line; the note names the status", "" if got == want
        else str(got))
    for name, old, new in (("an-unread-program-read-as-a-dissent", '    return (backend == "python" and r.get("exit") == 1',
                            '    return (backend == "none" and r.get("exit") == 1'),
                           ("a-program-that-ran-read-as-unread", ' and r.get("exit") == 1 and r.get("out") is None\n',
                            ' and r.get("exit") == 1\n'),
                           ("no-memory-by-its-status-alone", "        return NOMEM_LINE.fullmatch(said) is not None\n",
                            "        return True\n"),
                           ("no-memory-though-a-receipt", '    if r.get("receipt") is not None:\n        return False\n'
                            '    said =', "    said ="),
                           ("an-unread-program-of-any-backend", '    return (backend == "python" and r.get("exit") == 1',
                            '    return (r.get("exit") == 1'),
                           ("words-behind-the-line-overlooked", "UNREAD_LINE.fullmatch(said)", "UNREAD_LINE.match(said)"),
                           ("a-note-with-another-status", '(exit %d)" % r["exit"]\n', '(exit %d)" % 6\n')):
        got = unread(planted(ARBITER_PY, [(old, new)]))
        plant(name, got != want, "under the plant: %s" % "; ".join(
            str(g) for g, x in zip(got[0] + got[1], want[0] + want[1]) if g != x)[:300])
    if "c99" in backends:
        ok, told = no_memory(alter=lambda src: src.replace("    (void)q;\n    (void)n;\n    if (p == NULL) orl__no_memory();",
                                                           "    (void)n;\n    if (q == NULL) orl__fatal(\"out of memory\");"))
        plant("no-more-memory-as-a-misuse", not ok, "with a misuse's status where a buffer grows: " + told)
        w = Arbiter(workdir, backends=("c99",), mutate=c_spoilt("    void *p = NULL;\n    orl__fatal(\"planted\");\n"
                                                                "    (void)n;\n")).arbitrate(joins, "fault")[1]
        row(w["dissent_kind"] == "BACKEND-DISSENT" and w["backends"]["c99"]["exit"] == 3, "arbiter: a C program that ends "
            "over a misuse of its runtime still exits 3 and is still a dissent", w["dissent_kind"])


def command_rows(workdir):
    """orl.py at its command line: what it refuses, what it writes into a ledger, what it prints of a claim. Every
    ratification here is a fixture. The runs use the Python backend alone, so no compiler is needed."""
    import io
    import shutil
    home = os.path.join(workdir, "commands")
    shutil.rmtree(home, ignore_errors=True)
    os.makedirs(home)
    run_opts = ("--backends", "python", "--workdir", os.path.join(home, "wd"))

    def put(name, *lines):
        path = os.path.join(home, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as fh:
            fh.write(prog(*lines))
        return path

    def said(*args, orl=None):
        """(the exit status, what was printed, what argparse wrote to stderr) of one command in this process."""
        err = io.StringIO()
        with contextlib.redirect_stderr(err):
            code, out = orl_cli(*args, orl=orl)
        return code, out, err.getvalue()

    def fresh(name):
        path = os.path.join(home, name)
        if os.path.exists(path):
            os.remove(path)
        return path
    note = ("--note", FIXTURE)
    owner = put("owner.orl", "§1 Let x be 1.", "§2 We claim that x is positive, by the owner, given §1.",
                "§3 We claim that x equals 1, by the owner, given §1.")

    # 1. ratify names one claim, and says which
    def one_claim(orl=None):
        led = fresh("one.jsonl")
        both = said("ratify", owner, "--claim", "2", "--claim-id", "1", *note, "--ledger", led, orl=orl)
        wrote = os.path.exists(led)
        by_id = said("ratify", owner, "--claim-id", "1", *note, "--ledger", fresh("one.jsonl"), orl=orl)
        return both[0] == 2 and not wrote and by_id[0] == 0 and ", §3, as testimony" in by_id[1], "%s %s | %s" % (
            both[0], both[1].strip(), by_id[1].strip())
    ok, told = one_claim()
    row(ok, "orl.py ratify: --claim and --claim-id together are refused and nothing is written, and what was ratified is "
        "named by its clause as well as its number", "" if ok else told)
    ok, told = one_claim(planted("orl.py", [("    which = p.add_mutually_exclusive_group()\n", "    which = p\n")]))
    plant("ratify-takes-two-claims", not ok, "with both taken, the number wins without a word: " + told.split(" |")[0])

    # and says how the law is read, where that may not be how it looks to the person who signs
    looks = put("looks.orl", "§1 Let x be 3.",
                "§2 We claim that the absolute value of x minus 10 is less than 5, by the owner, given §1.")

    def warned(orl=None):
        code, out, _ = said("ratify", looks, "--claim", "2", *note, "--ledger", fresh("looks.jsonl"), orl=orl)
        lines = out.splitlines()
        return code == 0 and len(lines) == 2 and lines[1].startswith("    NOTE READ-AS at §2: ") and (
            "read as We claim that (the absolute value of x) minus 10 is less than 5, by" in lines[1]), out.strip()
    ok, told = warned()
    row(ok, "orl.py ratify: under the line that it wrote stand the notes that run and court print, so a person who "
        "signs 'the absolute value of x minus 10' is told which value that is", "" if ok else told)
    ok, told = warned(planted("orl.py", [("    say_notes(comp)         # no command", "    pass  # no command")]))
    plant("ratify-silent-on-a-reading", not ok, "without them the answer is: " + told)

    # 2. a ratification that could never ground its claim: no command takes a ledger line back
    cites = put("cites.orl", "§1 Let x be 6.", "§2 We claim that x is even, by the theorem \"Nat.a\", given §1.",
                "§3 We claim that x is positive, by computation, given §1.")

    def by_theorem(name):
        return ("ratify", cites, "--claim", "2", "--ground", "theorem-citation", "--theorem", name) + note

    def of_use(orl=None):
        led = fresh("use.jsonl")
        wrong = said(*by_theorem("Nat.b"), "--ledger", led, orl=orl)
        wrote = os.path.exists(led)
        right = said(*by_theorem("Nat.a"), "--ledger", led, orl=orl)
        idle = said("ratify", cites, "--claim", "3", *note, "--ledger", led, orl=orl)
        return (wrong[0] == 1 and "this claim cites \"Nat.a\"" in wrong[1] and "nothing written" in wrong[1]
                and not wrote and right[0] == 0 and idle[0] == 0 and "it grounds nothing" in idle[1]), " | ".join(
                    "%s %s" % (x[0], x[1].strip()) for x in (wrong, right, idle))
    ok, told = of_use()
    row(ok, "orl.py ratify: a ground naming another theorem than the claim cites is refused and nothing is written, so "
        "the right one still can be; a claim of the computation channel is written as before, and the answer says that "
        "it grounds nothing", "" if ok else told)
    ok, told = of_use(planted("orl.py", [("    if thm is not None and thm != cited:", "    if False:")]))
    plant("ratify-writes-another-theorem", not ok, "without the check the wrong line stands in the right one's way: "
          + " | ".join(told.split(" | ")[:2]))
    ok, told = of_use(planted("orl.py", [("        rest if grounding_admissible(o[0]) else", "        rest if True else")]))
    plant("ratify-says-nothing-of-the-channel", not ok, "without its note the answer reads: " + told.split(" | ")[2])

    # 3. two commands writing one ledger at once
    def at_once(orl=None):
        """One claim's line written twice, the first writer held between its reading and its writing until the second
        is done, or for a second when the second cannot start: (what each was told, the lines the ledger then holds)."""
        import threading
        m = orl or planted("orl.py", [])
        led, real = fresh("race.jsonl"), m.ledger_admits
        reading, done, got = threading.Event(), threading.Event(), []

        def held(path, entry):
            why, first = real(path, entry), not reading.is_set()
            reading.set()
            if first:
                done.wait(1)
            return why
        m.ledger_admits = held

        def write():
            got.append(m.append_ledger(led, {"kind": "claim", "claim_seal": "a" * 64, "note": FIXTURE}))
        one = threading.Thread(target=write)
        two = threading.Thread(target=lambda: (write(), done.set()))
        one.start()
        reading.wait(30)
        two.start()
        one.join(60)
        two.join(60)
        try:
            lines = len(COURT.read_ledger(led))
        except COURT.LedgerBroken as e:
            lines = str(e)
        return sorted(str(x) for x in got), lines
    got, lines = at_once()
    ok = lines == 1 and got == ["None", "a claim line of this identity is already ledger line 1"]
    row(ok, "orl.py: two commands that write one claim's line into one ledger at once leave one line, and the second is "
        "told that it is there", "" if ok else "%s; %s" % (got, lines))
    got, lines = at_once(planted("orl.py", [("            lock_ledger(fh)\n", "            pass\n")]))
    plant("ledger-written-without-a-lock", lines != 1, "without the lock both are told that they wrote, and the ledger "
          "is then refused whole: %s" % lines)

    # 4. the court's artifact names the ledger it read, as it names the registry
    def names_ledger(orl=None):
        got, shas = [], []
        for n in ("a", "b"):
            led, art = fresh("art-%s.jsonl" % n), fresh("art-%s.json" % n)
            said("ratify", owner, "--claim", "2", "--note", FIXTURE + " " + n, "--ledger", led)
            said("court", owner, "--ledger", led, "--json", art, *run_opts, orl=orl)
            with open(led, "rb") as fh:
                shas.append(hashlib.sha256(fh.read()).hexdigest())
            with open(art, "rb") as fh:
                got.append(json.loads(fh.read().decode("ascii"))["provenance"].get("ledger_sha256"))
        return got == shas and shas[0] != shas[1]
    row(names_ledger(), "orl.py court --json: the artifact names by its sha256 the ledger that was read, so two ledgers "
        "that differ in a note alone give two artifacts")
    plant("artifact-names-no-ledger", not names_ledger(planted("orl.py", [(
        "court_artifact(comp, p, registry, ledger)", "court_artifact(comp, p, registry)")])), "without it the two "
          "artifacts are the same bytes")

    # 5. a ledger or a registry that is named and is not there
    def says_missing(orl=None):
        there = fresh("there.jsonl")
        said("ratify", owner, "--claim", "2", *note, "--ledger", there)
        gone = fresh("theer.jsonl")
        found = said("court", owner, "--ledger", there, *run_opts, orl=orl)[1]
        lost = said("court", owner, "--ledger", gone, "--registry", gone, *run_opts, orl=orl)[1].splitlines()
        return "none at" not in found and lost[2:4] == ["ledger none at %s: read as an empty one" % gone,
                                                         "registry none at %s: read as an empty one" % gone]
    row(says_missing(), "orl.py court: a ledger or a registry named on the command line and not there is read as an "
        "empty one, as before, and the reading says so under its first two lines")
    plant("missing-ledger-unsaid", not says_missing(planted("orl.py", [(
        "        if path and not os.path.exists(path):\n", "        if False:\n")])), "without the line a mistyped "
          "ledger reads as 'this claim not ratified' and nothing more")

    def ratified_where(orl=None):
        # each ratify command into a ledger that is not there, ratify again, and a registry that is not there
        led, bad = fresh("begun.jsonl"), []
        for args, new in ((("ratify", owner, "--claim", "2"), True), (("ratify", owner, "--claim", "3"), False)):
            code, out, _ = said(*args, *note, "--ledger", led, orl=orl)
            bad += [] if code == 0 and (", in a new ledger" in out) == new else ["%s: %s" % (args[0], out.strip())]
        code, out, _ = said("ratify-theorem", "Nat.a", *note, "--ledger", fresh("begun.jsonl"), orl=orl)
        bad += [] if code == 0 and ", in a new ledger" in out else [out.strip()]
        code, out, _ = said("ratify-certificate", "--record", "x", *note, "--registry", fresh("theer.json"), "--ledger",
                            fresh("begun.jsonl"), orl=orl)
        return bad + ([] if code == 1 and out.startswith("registry none at ") and not os.path.exists(led) else [out.strip()])
    row(not ratified_where(), "orl.py ratify and ratify-theorem: where the ledger was not there the answer says that it is "
        "a new one; ratify-certificate says so of a registry that is not there, and nothing is written",
        "; ".join(ratified_where())[:300])
    unsaid = ratified_where(planted("orl.py", [("return \"\" if os.path.exists(a.ledger or DEFAULT_LEDGER) else ",
                                                "return \"\" if True else "), ("    if reg is None:", "    if False:"),
                                               ('reg["records"]', '(reg or {"records": {}})["records"]')]))
    plant("a-new-ledger-unsaid", len(unsaid) == 3, "as it was before: " + "; ".join(unsaid)[:240])

    # 6. --backends takes the names there are, each once
    def named_once(orl=None):
        got = {}
        for cmd in ("run", "court"):
            for x in ("python,python", "c", "Python", "python, c99", "python,", "go"):
                code, out, err = said(cmd, owner, "--backends", x, *run_opts[2:], orl=orl)
                if code != 2 or out or repr(x) not in err or "python,c99,rust" not in err:
                    got[cmd + " " + x] = "%s %s" % (code, " ".join(out.split())[-60:])
        return not got, "; ".join("%s: %s" % kv for kv in list(got.items())[:2])
    ok, told = named_once()
    row(ok, "orl.py run and court: --backends takes python, c99 and rust, each once; a name given twice, one that is "
        "none of them, a blank and an empty name are refused with the names to use, and nothing runs", "" if ok else told)
    ok, told = named_once(planted("orl.py", [("    if len(set(names)) != len(names) or ", "    if ")]))
    plant("backend-agrees-with-itself", not ok, "without the check: " + told)

    # 7. a witness is named after its law file, so two files of one name would leave one witness
    pair = put("a/law.orl", "§1 Say 1."), put("b/law.orl", "§1 Say 2.")
    capital = pair[0], put("c/Law.orl", "§1 Say 2.")

    def both_kept(orl=None, pair=pair):
        wit = os.path.join(home, "witnesses")
        shutil.rmtree(wit, ignore_errors=True)
        code, out, _ = said("run", *pair, "--witness", wit, *run_opts, orl=orl)
        left = os.listdir(wit) if os.path.isdir(wit) else []
        free = said("run", *pair, *run_opts, orl=orl)[0]
        return code == 2 and "nothing was run" in out and not left and free == 0, "exit %s, %d witness for 2 laws" % (
            code, len(left))
    ok, told = both_kept()
    row(ok, "orl.py run: two law files of one name are refused with --witness before anything runs, since one witness "
        "would replace the other: the command line is wrong, exit 2; without it they run", "" if ok else told)
    ok, told = both_kept(planted("orl.py", [("    if a.witness and len(set(", "    if False and len(set(")]))
    plant("one-witness-replaces-another", not ok, "without the check: " + told)
    real, os.path.normcase = os.path.normcase, str.lower        # as Windows has it, so that every host runs this
    try:
        ok, told = both_kept(pair=capital)
        plain = both_kept(planted("orl.py", [("set(os.path.normcase(n) for n in names)", "set(names)")]), capital)
    finally:
        os.path.normcase = real
    row(ok, "orl.py run: where capitals make no difference in a file's name, law.orl and Law.orl are such a pair too",
        "" if ok else told)
    plant("a-capital-taken-for-another-name", not plain[0], "with the names compared as they are written: " + plain[1])

    # 8. a file that is not there, or is a folder, or cannot be written: one line that names it, never a traceback
    gone, beyond = os.path.join(home, "gone.orl"), os.path.join(home, "no-such-folder", "x")
    by = ("--claim", "2") + note
    mistakes = [(("check", gone), gone), (("run", gone), gone), (("court", gone), gone), (("stamp", gone), gone),
                (("ratify", gone) + by, gone), (("check", home), home), (("run", owner, gone) + run_opts, gone),
                (("ratify", owner) + by + ("--ledger", home), home), (("court", owner, "--ledger", home) + run_opts, home),
                (("ratify", owner) + by + ("--ledger", beyond), beyond), (("ratify-theorem", "Nat.a", "--ledger", beyond)
                                                                         + note, beyond),
                (("ratify-certificate", "--record", "r", "--registry", home) + note, home),
                (("court", owner, "--registry", home) + run_opts, home),
                (("court", owner, "--json", beyond) + run_opts, beyond),
                (("run", owner, "--witness", owner) + run_opts, owner),
                (("run", owner, "--backends", "python", "--workdir", owner), owner)]

    def told_kindly(orl=None):
        bad = []
        for args, path in mistakes:
            code, out, _ = said(*args, orl=orl)
            last = (out.splitlines() or [""])[-1]
            if code != 1 or not last.startswith("cannot use %s: " % path) or (path == gone and "ref " in out):
                bad.append("%s %s: %s %s" % (args[0], os.path.basename(path), code, last[:60]))
        return not bad, "%d of %d: %s" % (len(bad), len(mistakes), "; ".join(bad[:3]))
    ok, told = told_kindly()
    row(ok, "orl.py: %d ordinary mistakes with a file (not there, a folder, a place that cannot be written) each end in "
        "one line that names it and exit 1, never a traceback, and a missing law file is found before any other runs" %
        len(mistakes), "" if ok else told)
    ok, told = told_kindly(planted("orl.py", [("    except OSError as e:                    # a file",
                                               "    except ZeroDivisionError as e:          # a file")]))
    plant("file-mistake-ends-in-a-traceback", not ok, "without the catch: " + told)

    # 9. a claim is printed whole: cut short it can read as another claim, and a true one as a false one
    long_claim = put("long.orl", "§1 Let first_count be 1.", "§2 Let second_count be 2.", "§3 Let third_count be 3.",
                     "§4 We claim that first_count plus second_count plus third_count plus first_count plus second_count "
                     "plus third_count equals 12, by computation, given §1, §2 and §3.")

    def whole(orl=None):
        out = said("court", long_claim, *run_opts, orl=orl)[1]
        line = next((x for x in out.splitlines() if x.startswith("§4 ")), "")
        return line.endswith(" equals 12, by computation, given §1, §2 and §3."), line[-60:]
    ok, told = whole()
    row(ok, "orl.py court: a claim of more than 110 characters is printed to its end", "" if ok else told)
    ok, told = whole(planted("orl.py", [('print("%s  %s" % (r["clause"], r["text"]))',
                                         'print("%s  %s" % (r["clause"], r["text"][:110]))')]))
    plant("claim-printed-cut", not ok, "cut at 110 characters, with no sign of the cut, it ends: ..." + told)

    # 10. the reading that README.md quotes is the one the command prints
    def quoted(orl=None):
        text = read("README.md").decode("utf-8")
        at = text.index("The court's reading, here (`python -B orl.py court examples/plankton.orl`")
        block = text[at:].split("```\n")[1].splitlines()
        out = said("court", os.path.join(ROOT, "examples", "plankton.orl"), *run_opts, orl=orl)[1]
        out = out.replace("(the reference and python)", "(the reference and c99, python, rust)").splitlines()
        return len(block) > 12 and block == out[:len(block)], next(
            ("%r, printed %r" % (a, b) for a, b in zip(block, out) if a != b), "%d lines" % len(block))
    ok, told = quoted()
    row(ok, "README.md: its quoted reading of examples/plankton.orl is what orl.py court prints first, line for line "
        "(the backends' names aside: this row runs one)", "" if ok else told)
    ok, told = quoted(planted("orl.py", [('"undeclared", "declared_leaves",\n', '"declared_leaves",\n')]))
    plant("quoted-reading-out-of-date", not ok, "when the command no longer prints a line that README quotes: " + told)

    # 11. what README.md says of the ground, beside what the court does with two ratified claims
    bare = put("bare.orl", "§1 Let x be 1.", "§2 We claim that x is positive, by the owner.")
    kinds = []
    for law in (bare, owner):
        led = fresh("ground.jsonl")
        said("ratify", law, "--claim", "2", *note, "--ledger", led)
        out = said("court", law, "--ledger", led, *run_opts)[1].split("\n§3 ")[0]
        kinds.append(tuple(re.findall(r"    (?:grounding|grounded_by) +(.*)\n", out)) + ("UNDECLARED-DEP" in out,))
    does = kinds == [("UNGROUNDED", True), ("GROUNDED", "testimony", False)]

    def says(text):
        part = " ".join(text.split("## Where the ground ends\n")[1].split("\n## ")[0].split())
        return "(R9)" in part and "(R10)" in part and "untyped" not in part and "until a backward slice" not in part
    text = read("README.md").decode("utf-8")
    row(does and says(text), "README.md, 'Where the ground ends': a ratified claim that reaches a constant nothing "
        "names is not grounded, and a grounded one names its kind of ground; the paragraph says both (R10, R9)",
        "" if does and says(text) else "the court %s, the paragraph %s" % (kinds, says(text)))
    head = "Its limits, in the order they matter: "
    plant("ground-paragraph-out-of-date", text.count(head) == 1 and not says(text.replace(
        head, head + "terminals are untyped; ")), "with a limit that R9 has removed put back, the paragraph is false")


def demand_rows(workdir):
    """orl.py court --demand: a claim that does not have the standing asked of it ends the command with 7 and says why.
    Every ratification here is a fixture. The runs use the Python backend alone, so no compiler is needed."""
    home = os.path.join(workdir, "demand")
    os.makedirs(home, exist_ok=True)

    def put(name, text):
        with open(os.path.join(home, name), "wb") as fh:
            fh.write(text)
        return os.path.join(home, name)

    def court(law, *args, orl=None, led=None, **kw):
        """(the exit status, the printed lines) of one reading; kw goes to the arbiter."""
        m = orl or ORL
        saved, m.Arbiter = m.Arbiter, functools.partial(Arbiter, **kw)
        try:
            with contextlib.redirect_stderr(io.StringIO()):
                code, out = orl_cli("court", law, "--backends", "python", "--workdir", os.path.join(home, "wd"),
                                    "--ledger", led or os.path.join(home, "none.jsonl"), *args, orl=m)
        finally:
            m.Arbiter = saved
        return code, out.splitlines()

    def asks(*demands):
        return [x for d in demands for x in ("--demand", d)]

    def bent(*edits):
        """orl.py over a planted court."""
        m, c = planted("orl.py", []), planted("src/orlog/court.py", list(edits))
        m.panel, m.without, m.court_artifact = c.panel, c.without, c.court_artifact
        return m

    # 1. what is asked of eleven claims, and every reason there is
    law = put("eleven.orl", prog(
        "§1 Let x be 1.", "§2 Let y be 2.", "§3 We claim that x is positive, by the owner, given §1.",
        "§4 We claim that y is positive, by the owner.", "§5 We claim that x equals 1, by the owner, given §1 and §3.",
        "§6 We claim that x plus y equals 3, by the owner, given §1, §2, §3, §4 and §5.",
        "§7 We claim that x is odd, by the theorem \"Nat.a\", given §1.",
        "§8 We claim that y is even, by computation, given §9.",
        "§9 We claim that x is less than y, by computation, given §8.",
        "§10 We claim that y is at most 2, by computation, given §8.",
        "§11 If x is 2, we claim that y is 3, by the owner, given §1 and §2."))
    led = os.path.join(home, "eleven.jsonl")
    if os.path.exists(led):
        os.remove(led)
    for claim, *ground in (("3",), ("4",), ("6",), ("7", "--ground", "certificate", "--certificate", "a" * 64 + ":Nat.a")):
        orl_cli("ratify", law, "--claim", claim, *ground, "--note", FIXTURE, "--ledger", led)
    want = """demand §3 GROUNDED: met
demand §4 GROUNDED: NOT MET
    §4 undeclared: UNDECLARED-DEPENDENCY: §2 (a constant): not grounded (R10)
demand §6 GROUNDED: NOT MET
    §6 rests on: §4, §5 (not GROUNDED)
    §4 undeclared: UNDECLARED-DEPENDENCY: §2 (a constant): not grounded (R10)
    §5 ratification: this claim not ratified
demand §7 GROUNDED: NOT MET
    §7 ground: certificate of "Nat.a", ledger line 4: no certificate line of that statement and theorem
demand §9 GROUNDED: NOT MET
    §9 ratification: not admissible for this channel (R2, R3)
    §9 undeclared: UNDECLARED-DEPENDENCY: §1 (a constant): not grounded (R10)
    §9 cycle: §9 -> §8 -> §9
    §8 ratification: not admissible for this channel (R2, R3)
demand §6 WELL-FOUNDED: met
demand §10 WELL-FOUNDED: NOT MET
    §10 rests on: §8 (not WELL-FOUNDED)
    §8 cycle: §8 -> §9 -> §8
demand §11 WELL-FOUNDED: NOT MET
    §11 evaluation: UNREACHED""".split("\n")
    # labels as a person may write them: the same clauses, and the answer names each as the court prints it
    asked = ["§3 GROUNDED", "§04 GROUNDED", "6 GROUNDED", "§7  GROUNDED", "§9 GROUNDED", "§6 WELL-FOUNDED",
             "§10 WELL-FOUNDED", "§11 WELL-FOUNDED"]

    def answered(orl=None):
        code, lines = court(law, *asks(*asked), orl=orl, led=led)
        plain = court(law, orl=orl, led=led)
        met = court(law, *asks("§3 GROUNDED", "§6 WELL-FOUNDED"), orl=orl, led=led)
        got = [x for x in lines[len(plain[1]):]]
        ok = (code == 7 and got == want and plain == (0, lines[:len(plain[1])]) and met[0] == 0
              and met[1] == plain[1] + ["demand §3 GROUNDED: met", "demand §6 WELL-FOUNDED: met"])
        return ok, "exits %s, %s, %s; %s" % (code, plain[0], met[0], next(
            ("%r, not %r" % (a, b) for a, b in zip(got + [""] * 99, want) if a != b), "%d lines" % len(got)))
    ok, told = answered()
    row(ok, "orl.py court --demand: under the reading, which stays as it is, each claim asked about is met or NOT MET with "
        "every reason of its own and of the claims below it that lack the standing (the channel, no ratification, a "
        "ground that is refused, a constant nobody names, a circle, never reached); one not met ends with 7, all met "
        "with 0", "" if ok else told)
    r_of = 'why += [(at, key, r[key]) for key in p["withheld"][at][column] if key != "integrity" or at == label]'
    for name, orl in (
            ("a-demand-not-met-exits-0", planted("orl.py", [("        return NOT_STANDING\n", "        pass\n")])),
            ("a-demand-always-met", bent(("    met = rows[label][column] == standing\n", "    met = True\n"))),
            ("a-reason-left-out", bent((' + ["undeclared" if sl["slice"] == "RESOLVED" else "slice"] * (r10 and not '
                                        'declared)}', '}'))),
            ("a-refused-ground-called-no-ratification", bent(('["ground" if k in kinds else "ratification"]',
                                                              '["ratification"]'))),
            ("the-claims-below-not-followed", bent(("        todo += [q for q in lack if q not in todo]\n", ""))),
            ("a-circle-untold", bent(('            why.append((at, "cycle", r["cycle"]))\n', ""))),
            ("the-reasons-below-untold", bent((r_of, r_of.replace('key != "integrity" or', "False or"))))):
        ok, told = answered(orl)
        plant(name, not ok, "under the plant: " + told[:230])

    # 2. beside the other statuses: 7 goes before a dissent and before the law's own refusal, which are among its reasons
    late = put("late.orl", prog("§1 Let x be 1.", "§2 We claim that x is 1, by computation.", "§3 Say x.",
                                "§4 It must hold that x = 2.", "§5 We claim that x is odd, by computation."))
    wrong = put("wrong.orl", prog("§1 We claim that 1 = 2, by computation."))
    text = put("text.orl", prog("§1 Say nothing at all."))
    long = put("long.orl", prog("§1 For each i from 1 to 3000, do the following.", "§1.1 Let j be i.",
                                "§2 We claim that 1 = 1, by computation."))
    spoilt = py_mutant("        self.out.write(line)\n", "        self.out.write(b'X' + line[1:])\n")

    def beside(orl=None):
        got = [court(x, *asks(d), orl=orl, **kw) for x, d, kw in (
            (late, "§2 WELL-FOUNDED", {}), (late, "§5 WELL-FOUNDED", {}), (wrong, "§1 WELL-FOUNDED", {}),
            (late, "§2 WELL-FOUNDED", dict(mutate=spoilt)), (text, "§2 WELL-FOUNDED", {}),
            (long, "§2 WELL-FOUNDED", dict(ops_budget=1000)))]
        said = [x[1][-1] for x in got[:4]]
        return ([x[0] for x in got] == [5, 7, 7, 7, 1, 3] and said == [
            "demand §2 WELL-FOUNDED: met", "    §5 evaluation: UNREACHED",
            "    §1 evaluation: REFUTED at evaluation 1 (REFUSED CLAIM-REFUTED 1)", "    §2 integrity: CONTESTED"]), "%s %s" % (
                [x[0] for x in got], said)
    ok, told = beside()
    row(ok, "orl.py court --demand: 7 goes before the law's own refusal (5) and before a dissent (2), and names them where "
        "they are the reason; a demand that is met leaves a later refusal its 5, and where there is no reading at all, of "
        "a refused text (1) or a stopped reference (3), nothing changes", "" if ok else told)
    asked_last = planted("orl.py", [("    if unmet:   ", "    if unmet and not w[\"dissenting\"]:   ")])
    ok, told = beside(asked_last)
    plant("a-dissent-hides-the-demand", not ok, "under the plant: " + told[:120])

    # 3. a label without a claim, and words that are no standing, are found before anything runs
    def nothing_run(orl=None):
        got = []
        for d in ("§1 GROUNDED", "§12 GROUNDED", "§3#1 GROUNDED", "§3 UNGROUNDED", "§3 grounded", "§3", "GROUNDED", ""):
            code, lines = court(law, *asks("§3 GROUNDED", d), orl=orl, led=led)
            if code != 2 or not (lines == [] or len(lines) == 1 and lines[0].endswith("; nothing was run")):
                got.append("%r: %s %s" % (d, code, lines[-1:]))
        return not got, "; ".join(got)
    ok, told = nothing_run()
    row(ok, "orl.py court --demand: a clause without a claim, a clause that is not there, a word that is no standing and "
        "a missing half are refused before anything runs, exit 2", "" if ok else told)
    ok, told = nothing_run(planted("orl.py", [("        if lost:\n", "        if False:\n")]))
    plant("a-demand-on-no-claim", not ok, "without the check: " + told[:200])

    # 4. the artifact is the reading's: the same bytes with a demand and without, and no list of what withheld a standing
    def artifact(orl=None):
        got = []
        for args in ((), asks("§6 GROUNDED")):
            path = os.path.join(home, "reading.json")
            court(law, *args, "--json", path, orl=orl, led=led)
            with open(path, "rb") as fh:
                got.append(fh.read())
        keys = sorted(json.loads(got[0].decode("ascii"))["data"])
        return got[0] == got[1] and keys == ["graphs", "rows", "rules", "summary"]
    row(artifact(), "orl.py court --json: a demand changes no byte of the artifact, which holds the rules, the rows, the "
        "graphs and the summary alone")
    plant("the-artifact-grows", not artifact(bent(('if k != "withheld"}', "}"))),
          "with every key of the panel it has one more")

    # 5. over many laws, with no claim ratified and with each: the demand and the row never differ
    names = sorted(n for n in os.listdir(os.path.join(ROOT, "examples")) if n.endswith(".orl"))
    laws = [(n, read("examples/" + n)) for n in names]
    laws += sorted(DH6.texts().items())
    for path in (law, late, wrong):
        with open(path, "rb") as fh:
            laws.append((os.path.basename(path), fh.read()))

    def swept(c=COURT):
        bad, asked, unmet = [], 0, 0
        for name, src in laws:
            comp = compile_bytes(src)
            if not comp.ok or not comp.an.claims:
                continue
            lines = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal).run().receipt()
            for led in ([], ledger_for(comp, *[s.stmt.id for s in comp.an.claims])):
                p = c.panel(comp, {"dissent_kind": "NONE", "backends": {"reference": {}}}, parse_receipt(lines), led)
                rows = {r["clause"]: r for r in p["rows"]}
                for label in rows:
                    for standing, column in (("GROUNDED", "grounding"), ("WELL-FOUNDED", "support")):
                        met, why = c.without(p, label, standing)
                        asked, unmet = asked + 1, unmet + (not met)
                        own = any(k != "rests on" for _, k, _ in why)
                        if met != (rows[label][column] == standing) or own == met or met and why or any(
                                rows[at][column] == standing for at, _, _ in why):
                            bad.append("%s %s %s: %s" % (name, label, standing, why))
        return not bad and 0 < unmet < asked, "%d of %d not met; %s" % (unmet, asked, "; ".join(bad)[:300])
    ok, told = swept()
    row(ok, "court: over the examples, R10's programs and three laws from above, with no claim ratified and with each, a "
        "demand is met exactly where the row has the standing; every other answer names a cause that is not only "
        "another claim, and never a claim that has the standing", told)
    ok, told = swept(planted("src/orlog/court.py", [(
        ' + ["evaluation"] * (hit is not None or not 0 < r["evals"] == r["trues"])\n', "\n")]))
    plant("an-evaluation-that-names-no-cause", not ok, "under the plant: " + told[:200])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--backends", default="python,c99,rust")
    a = ap.parse_args()
    backends = tuple(a.backends.split(","))
    workdir = os.path.join(ROOT, "build", "selftest")
    os.makedirs(workdir, exist_ok=True)
    arb = Arbiter(workdir, backends=backends)
    door_rows()
    door_table_rows()
    seal_rows()
    phrase_rows(arb)
    reading_note_rows()
    label_rows(workdir)
    heard_rows(workdir, backends)
    rule_rows()
    sign_rows()
    spelling_rows()
    compile_refusal_rows()
    long_numeral_rows()
    spec_rows()
    reach_rows(arb)
    random_law_rows()
    twice_rows()
    document_rows()
    reading_rows()
    escape_rows()
    tiny_rows()
    note_kind_rows()
    slip_rows()
    order_rows()
    run_words_rows(workdir, backends)
    conflict_words_rows(workdir)
    help_rows()
    console_rows(workdir)
    firewall_rows()
    written_list_rows(workdir, backends)
    codegen_rows()
    long_law_rows()
    corpus_rows(arb)
    runtime_refusal_rows(arb)
    list_text_rows()
    chain_length_rows(workdir)
    scale_rows(arb, workdir, backends)
    court_rows(arb, workdir)
    redteam_rows(arb)
    redteam_v2_rows(arb, workdir, backends)
    e18_e22_rows(workdir)
    honesty_rows(workdir, backends)
    fpenv_rows(workdir, backends)
    x87_rows(workdir, backends)
    isolation_rows(backends)
    independence_rows(workdir, backends)
    compat_rows()
    r8_rows(arb)
    reporting_rows(arb, workdir, backends)
    e21_rows(arb, backends)
    long_text_rows()
    statement_memory_rows(backends)
    python_files_rows()
    closed_pipe_rows(workdir)
    no_output_rows(workdir)
    law_plants(arb)
    backend_plants(workdir, backends)
    program_rows(workdir, backends)
    reference_dissent_plant(workdir, backends)
    recorded_compiler_rows(workdir, backends)
    ledger_rows(workdir, backends)
    ledger_words_rows(workdir, backends)
    dh5_rows(arb, workdir, backends)
    dh6_rows(arb, workdir, backends)
    section18_rows(arb, workdir, backends)
    section19_rows(arb, workdir, backends)
    many_rows(backends)
    vector_rows(workdir, backends)
    receipt_rows(arb, workdir, backends)
    chain_rows(arb, workdir, backends)
    arbiter_fault_rows(workdir, backends)
    command_rows(workdir)
    demand_rows(workdir)
    passed = sum(1 for ok, _ in ROWS if ok)
    print("ORLOG SELFTEST %d/%d  (backends: %s)" % (passed, len(ROWS), ",".join(backends)))
    return 0 if passed == len(ROWS) else 1


if __name__ == "__main__":
    sys.exit(main())

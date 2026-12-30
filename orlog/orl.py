"""Orlog OL-0 command line.

  python orl.py run FILE... [--show] [--backends python,c99,rust] [--witness DIR] [--workdir DIR]
                        runs each law on the reference and the backends and compares; --show prints what it says;
                        --witness writes DIR/NAME.witness.json for NAME.orl and removes an older one first
  python orl.py check FILE            the door, the law, the seals, the notes on literals and readings; runs nothing
  python orl.py court FILE [--backends LIST] [--ledger PATH] [--registry PATH] [--json FILE] [--workdir DIR]
                      [--demand "LABEL STANDING"]...
                        runs the law, and says of each claim what it rests on; --demand "§7 GROUNDED" (or WELL-FOUNDED)
                        ends with exit status 7, and with the reason, when that claim does not have that standing
  python orl.py stamp FILE            writes FILE.stamped: check syllables and the seal line
  python orl.py ratify FILE --claim LABEL (or --claim-id N) --note TEXT [--ground KIND] [--theorem NAME]
                        [--certificate SHA256:NAME] [--ledger PATH]        a person's act
  python orl.py ratify-theorem NAME --note TEXT [--ledger PATH]            a person's act
  python orl.py ratify-certificate --record ID --note TEXT [--registry PATH] [--ledger PATH]   a person's act

Exit status, for a script that calls it (AGENTS.md section 4a has the table): 0 all agreed; 1 the text is refused, a
file cannot be read, a ledger or a registry is broken, or nothing was written; 2 something did not agree or was not
verified, or the command line is wrong; 3 the host stopped the reference or the comparison; 5 the law refused in its
run, and every execution agreed on it; 7 a claim does not have the standing that --demand asks of it.
"""
import argparse
import errno
import json
import os
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(ROOT, "src"))

from orlog.arbiter import Arbiter, BACKENDS, witness_artifact  # noqa: E402
from orlog.court import (panel, court_artifact, read_ledger, claim_seals, LedgerBroken, ReceiptBroken,  # noqa: E402
                         THEOREM_NAME, GROUNDS, CERT_FIELDS, read_registry, RegistryBroken, ground_shape,
                         LEDGER_IDENTITY, cited_theorem, grounding_admissible, claim_labels, STANDINGS, without)
from orlog.front import compile_bytes  # noqa: E402
from orlog.seal import stamp  # noqa: E402

DEFAULT_LEDGER = os.path.join(ROOT, "ratified.jsonl")
DEFAULT_REGISTRY = os.path.join(ROOT, "court", "certificates", "REGISTRY.json")


def read(path):
    with open(path, "rb") as fh:
        return fh.read()


def backend_list(text):
    """--backends: names the arbiter knows, each once. One given twice had read as two backends that agree."""
    names = tuple(text.split(","))
    if len(set(names)) != len(names) or not set(names) <= set(BACKENDS):
        raise argparse.ArgumentTypeError("%r is not some of %s, each once, with commas and no blanks" % (
            text, ",".join(BACKENDS)))
    return names


def demand(text):
    """--demand: a claim's label and a standing, as (label, standing)."""
    words = text.split()
    if len(words) != 2 or words[1] not in STANDINGS:
        raise argparse.ArgumentTypeError("%r is not a claim's label and one of %s, as in \"§7 GROUNDED\"" % (
            text, " and ".join(STANDINGS)))
    return tuple(words)


def claim_named(comp, written):
    """The id of the claim that a label names, or None: the label the court prints, and §02 is §2, for a label's numbers
    name its clause (SPEC §12, E20)."""
    def numbers(label):
        return ".".join(p.lstrip("0") or p for p in label.lstrip("§").split("."))
    return {numbers(label): k for k, label in claim_labels(comp).items()}.get(numbers(written))


def cmd_check(a):
    comp = compile_bytes(read(a.file))
    for e in comp.canon.events:
        print("door %-6s %-22s L%s C%s %s -> %s  (%s)" % (e["cls"], e["rule"], e["line"], e["col"], e["raw"] or "-",
                                                          e["canon"] or "-", e["reason"]))
    if not comp.ok:
        print("REFUSED %s at line %s: %s" % (comp.error.code, comp.error.line, comp.error.msg))
        say_notes(comp, door=False)
        return 1
    print("raw-seal  %s" % comp.raw_seal)
    print("text-seal %s" % comp.text_seal)
    print("law-seal  %s (%s)" % (comp.law_seal, comp.seal_words))
    for n in comp.an.notes:
        print("note %s §%s: %s" % (n["note"], n["clause"], note_words(n)))
    print("clauses %d, claims %d, line checks verified %d" % (len(comp.prog.clauses), len(comp.an.claims),
                                                               comp.prog.line_checks))
    return 0


def note_words(n):
    """A compile note: what is written, and what the language takes it for."""
    return "%s %s as %s (%s)" % (n["literal"], "read" if n["note"] in ("READ-AS", "WHOLE-ROOT", "NO-TURN") else "stored",
                                 n["stored"], n["rule"])


def say_conflict(ref):
    """Under a RULE-CONFLICT: the rule, and its two values by the clauses that give them, a text in quotes. Of a long value
    60 characters are shown, and the first one that differs is always among them."""
    if ref.conflict:
        name, two, text = ref.conflict
        a, b = (v.decode("utf-8") for _, v in two)
        differ = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        at = 0 if differ < 60 else differ - 30
        said = []
        for (label, _), v in zip(two, (a, b)):
            part = v[at:at + 60]
            said += ["%s%s%s" % ("... " if at else "", '"%s"' % part if text else part, " ..." if len(v) > at + 60 else ""),
                     label]
        print("    the rule '%s' has two values here: %s by §%s and %s by §%s%s; 'notwithstanding' would put one before the "
              "other" % ((name,) + tuple(said) + (" (a NaN equals nothing, not itself either)" if a == b else "",)))


def say_notes(comp, door=True):
    """What can make a law other than its text looks, for a person who runs it and does not ask check: a text without a
    clause, and the notes on its clauses, three of a kind: the first ten had been ten emoji, and hidden a number read as
    two. A rounded decimal and a joiner in free text stay with check. Of a refused text only what was noted of the line
    refused, for how its words were read is often why."""
    prog = getattr(comp, "prog", None)      # a text that the door or the parser refused has none
    notes = comp.an.notes if comp.ok else prog.notes if prog else []
    line = None
    if not comp.ok:                         # the door counts the file's lines, the rest without the blank ones in front
        line = comp.error.line + (comp.canon.lead if comp.canon.text is not None else 0)
    at = {c.label: c.line + comp.canon.lead for c in prog.clauses} if prog else {}
    said = []
    if comp.ok and not prog.clauses:
        said = ["NO-CLAUSE: the text has no clause, so nothing is run; were its line ends lost?"]
    said += ["%s at line %s, column %s: %s" % (e["rule"], e["line"], e["col"], e["reason"]) for e in comp.canon.events
             if e["cls"] == "NOTE" and e["rule"] != "JOINER-IN-FREE-TEXT" and door and line in (None, e["line"])]
    said += ["%s at §%s: %s" % (n["note"], n["clause"], note_words(n)) for n in notes
             if n["note"] != "LITERAL-ROUNDED" and line in (None, at[n["clause"]])]
    seen = {}
    for s in said:
        kind = s.split(" ")[0]
        seen[kind] = seen.get(kind, 0) + 1
        if seen[kind] <= 3:
            print("    NOTE " + s)
    more = ["%d %s" % (n - 3, kind) for kind, n in seen.items() if n > 3]
    if more:
        print("    NOTE and %s more: orl.py check prints each" % ", ".join(more))


LAW_REFUSED = 5         # a law refused in its run, and every execution agreed on it: 4 is a generated program's own
NOT_STANDING = 7        # a claim does not have the standing that --demand asks of it: 6 is a generated program's own


def witness_path(a, name):
    return os.path.join(a.witness, name + ".witness.json")


def file_ids(paths):
    """The files behind these paths as the system knows them, however a path is written: a link, another letter case and
    Windows' longer forms lead to the same one. A path that leads to none, or may not be looked at, is left out."""
    out = set()
    for p in paths:
        try:
            s = os.stat(p)
        except (OSError, ValueError):
            continue
        out.add((s.st_dev, s.st_ino))
    return out


def write_witness(a, name, w):
    """One run's witness, if one was asked for: also of a text that was refused and of a run that the host stopped,
    where it says that nothing was compared."""
    if a.witness:
        art = witness_artifact(w)
        with open(witness_path(a, name), "wb") as fh:
            fh.write(json.dumps(art, indent=1, sort_keys=True, ensure_ascii=True).encode("ascii"))


def cmd_run(a):
    names = [os.path.splitext(os.path.basename(f))[0] for f in a.files]
    given, kept = file_ids(a.files), False
    for name in dict.fromkeys(names) if a.witness else ():  # an older run's must not stand for this one, however it ends
        old = witness_path(a, name)
        if file_ids([old]) - given:         # one that is itself to be read stays, also where the command then fails;
            # and so does one of which the system does not say which file it is
            try:
                os.remove(old)
            except OSError as e:            # the others go all the same
                print("cannot remove the older witness %s: %s" % (old, e.strerror))
                kept = True
    if kept:
        print("nothing was run")
        return 1
    if a.witness and len(set(os.path.normcase(n) for n in names)) != len(names):
        print("two of these files have one name, and a witness is named after its file: nothing was run")
        return 2
    raws = [read(f) for f in a.files]       # all of them first: a file that is not there is found before one runs
    if a.witness:
        os.makedirs(a.witness, exist_ok=True)
    wd = a.workdir or os.path.join(ROOT, "build", "runs")
    os.makedirs(wd, exist_ok=True)
    arb = Arbiter(wd, backends=a.backends or BACKENDS)
    worst, refused = 0, False
    for raw, name in zip(raws, names):
        comp, w, ref = arb.arbitrate(raw, name)
        if not comp.ok:
            print("%-18s REFUSED %s at line %s" % (name, w["refusal"]["code"], w["refusal"]["line"]))
            print("    " + w["refusal"]["message"])
            say_notes(comp)
            write_witness(a, name, w)
            worst = max(worst, 1)
            continue
        if ref is None:                     # the host's budget stopped the reference: no verdict, no receipt
            print("%-18s law %s  %s" % (name, comp.seal_words, w["mismatch_notes"][0]["detail"]))
            write_witness(a, name, w)
            worst = max(worst, 3)
            continue
        line = "%-18s law %s  ref %s  agree [%s]  dissent [%s] %s" % (
            name, comp.seal_words, w["reference"]["status"], ",".join(w["agreeing"]), ",".join(w["dissenting"]),
            w["dissent_kind"]) + ("  did not build [%s]" % ",".join(w["build_failed"]) if w["build_failed"] else "")
        line += "  stopped by the host [%s]" % ",".join(w["stopped"]) if w.get("stopped") else ""
        line += ("  refused the floating-point state at entry [%s]" % ",".join(w["fpenv_broken"])
                 if w.get("fpenv_broken") else "")
        if ref.status.startswith("REFUSED "):       # the receipt names a clause by its number, its author by its label
            refused = True
            c = comp.prog.clauses[int(ref.status.split(" ")[2]) - 1]
            line += "\n    refused at §%s, line %d: %s" % (c.label, c.line + comp.canon.lead, c.text if len(c.text) <= 200
                                                         else c.text[:200] + " ...")
        print(line)
        say_conflict(ref)
        say_notes(comp)
        for n in w["mismatch_notes"]:
            print("    NOTE %s" % json.dumps(n, sort_keys=True))
        for x in w["chain"]["verifier"]:    # agreement does not look at the trace, and the court refuses a broken chain
            if not x.startswith("VERIFIED "):
                print("    CHAIN %s" % x)
                worst = max(worst, 2)
        if a.show:
            sys.stdout.write(bytes(ref.out).decode("utf-8"))
        write_witness(a, name, w)
        if w["dissenting"] or w.get("build_failed") or w.get("stopped") or w.get("fpenv_broken"):
            worst = max(worst, 2)
    return worst or (LAW_REFUSED if refused else 0)


def cmd_court(a):
    wd = a.workdir or os.path.join(ROOT, "build", "runs")
    arb = Arbiter(wd, backends=a.backends or BACKENDS)
    law = read(a.file)
    if a.demand:                            # a label that names no claim is found before anything runs
        comp = compile_bytes(law)
        lost = [label for label, _ in a.demand if comp.ok and claim_named(comp, label) is None]
        if lost:
            print("no claim at %s (give --demand a label as orl.py court prints it, §2 or §2#1); nothing was run" % (
                ", ".join(lost)))
            return 2
    comp, w, ref = arb.arbitrate(law, os.path.splitext(os.path.basename(a.file))[0])
    if not comp.ok:
        print("REFUSED", comp.error)
        say_notes(comp)
        return 1
    if ref is None:
        print(w["mismatch_notes"][0]["detail"])
        return 3
    if w["chain"].get("stopped"):           # no receipt can be read without its chain: the host's stop, no broken one
        print("STOPPED-BY-HOST: %s" % w["chain"]["stopped"])
        return 2
    try:
        ledger = read_ledger(a.ledger or DEFAULT_LEDGER)
    except LedgerBroken as e:               # fail closed: no reading of a broken ledger, never a traceback
        print(str(e))
        return 1
    try:
        registry = read_registry(a.registry or DEFAULT_REGISTRY)
    except RegistryBroken as e:             # fail closed, as for the ledger (DH-5)
        print(str(e))
        return 1
    try:
        # the reference's receipt as its bytes, read by its exact grammar; each backend's bound to its chain (DH-2)
        p = panel(comp, w, ref.receipt(), ledger, registry=registry)
    except ReceiptBroken as e:              # fail closed: no reading over a broken receipt, never a traceback
        print(str(e))
        return 2
    # the run first: a refusal outside every claim, and a backend that did not build, were invisible in the reading
    # and the exit status (the reporting pass's finding 6)
    print("run %s" % p["summary"]["run"])
    say_conflict(ref)
    print("integrity %s" % p["summary"]["integrity"])
    say_notes(comp)
    for what, path in (("ledger", a.ledger), ("registry", a.registry)):     # named, mistyped, and read as empty
        if path and not os.path.exists(path):
            print("%s none at %s: read as an empty one" % (what, path))
    for r in p["rows"]:
        print("%s  %s" % (r["clause"], r["text"]))
        for k in ("channel", "integrity", "evaluation", "condition", "theorem", "ratification", "cost", "cost_reading",
                  "external_bits", "ground", "support", "cycle", "slice", "reaches", "undeclared", "declared_leaves",
                  "named_not_reached",
                  "grounding", "grounded_by", "ground_premises", "claim_seal"):
            if k in r:
                print("    %-13s %s" % (k, r[k]))
    # both graphs (DH-6), the declared one first: premises as the author wrote them, then what each condition can
    # depend on in the lowered program (R10)
    for name, words in (("declared", "premises, as written"), ("slice", "what each condition can depend on, R10")):
        print("graph %s (%s)" % (name, words))
        by = {}
        for claim, reached in p["graphs"][name]:
            by.setdefault(claim, []).append(reached)
        for claim in by:
            print("    %s -> %s" % (claim, ", ".join(by[claim])))
        if not by:
            print("    (none)")
    print("summary", json.dumps(p["summary"], sort_keys=True))
    if a.json:
        with open(a.json, "wb") as fh:
            fh.write(json.dumps(court_artifact(comp, p, registry, ledger), indent=1, sort_keys=True).encode("ascii"))
    unmet = False
    for written, standing in a.demand or ():
        label = claim_labels(comp)[claim_named(comp, written)]
        met, why = without(p, label, standing)
        print("demand %s %s: %s" % (label, standing, "met" if met else "NOT MET"))
        for claim, key, words in why:
            print("    %s %s: %s" % (claim, key, words))
        unmet = unmet or not met
    if unmet:                               # before a dissent and a law's refusal: both are among the reasons
        return NOT_STANDING
    # as 'run' does: a dissent, a backend that did not build, a run the host stopped and a backend that refused the
    # floating-point state at its entry exit 2; then a law's own refusal, 5 (the owner's ruling NV-3)
    if w["dissenting"] or w.get("build_failed") or w.get("stopped") or w.get("fpenv_broken"):
        return 2
    return LAW_REFUSED if ref.status.startswith("REFUSED ") else 0


def cmd_stamp(a):
    comp = compile_bytes(read(a.file))
    if not comp.ok:
        print("REFUSED", comp.error)
        return 1
    text = stamp(comp.text)
    lines = [l for l in text.split("\n") if not l.startswith("Sealed:")]
    while lines and lines[-1] == "":
        lines.pop()
    lines.append("Sealed: %s." % comp.seal_words)
    out = a.file + ".stamped"
    with open(out, "wb") as fh:
        fh.write(("\n".join(lines) + "\n").encode("utf-8"))
    print("wrote", out)
    return 0


def ledger_admits(path, entry):
    """None when the ledger reads whole and holds no line of the entry's kind and identity, else why not: a second
    such line, or any line written onto a broken ledger, would leave a ledger the court refuses whole (LEDGER-BROKEN)
    until it is edited by hand (DH-5)."""
    try:
        old = read_ledger(path)
    except LedgerBroken as e:
        return str(e)
    ident = tuple(entry[k] for k in LEDGER_IDENTITY[entry["kind"]])
    for e in old:
        if e["kind"] == entry["kind"] and tuple(e[k] for k in LEDGER_IDENTITY[e["kind"]]) == ident:
            return "a %s line of this identity is already ledger line %d" % (entry["kind"], e["_line"])
    return None


def lock_ledger(fh):
    """The one writer's lock on an open ledger, given back when the file is closed; OSError when another holds it. On
    Windows it is one byte far past any ledger's end, so that nobody's reading is held up, and is waited for 10 s."""
    if os.name == "nt":
        import msvcrt
        os.lseek(fh.fileno(), 0x7FFFFFF0, os.SEEK_SET)      # the file is open for appending: a write still goes to its end
        msvcrt.locking(fh.fileno(), msvcrt.LK_LOCK, 1)
    else:
        import fcntl
        fcntl.flock(fh.fileno(), fcntl.LOCK_EX)


def append_ledger(path, entry):
    """Writes one line, after reading the ledger (ledger_admits); returns None when written, else why not (DH-5). Both
    under one lock: two commands at once had each read a ledger without the other's line, and then both written."""
    with open(path, "ab") as fh:
        try:
            lock_ledger(fh)
        except OSError as e:
            return "the ledger could not be locked (%s): another command may be writing it" % e.strerror
        why = ledger_admits(path, entry)
        if why:
            return why
        fh.write((json.dumps(entry, sort_keys=True, ensure_ascii=True) + "\n").encode("ascii"))
        fh.flush()
        os.fsync(fh.fileno())
    return None


def begun(a):
    """What a ratification says besides, where its ledger was not there before: a mistyped name begins one too."""
    return "" if os.path.exists(a.ledger or DEFAULT_LEDGER) else ", in a new ledger"


def certificate_held(path, certificate):
    """Whether the ledger holds a certificate line of this statement and theorem; without one R9 grounds nothing."""
    try:
        return any(e["kind"] == "certificate" and [e["statement_sha256"], e["theorem"]] == certificate
                   for e in read_ledger(path))
    except LedgerBroken:                # read once the lock was given back: another command may be writing
        return True


def cmd_ratify(a):
    if not a.note:
        print("a ratification needs --note: say what you checked")
        return 1
    comp = compile_bytes(read(a.file))
    if not comp.ok:
        print("REFUSED", comp.error)
        return 1
    seals = claim_seals(comp)
    if a.claim_id is not None:
        cid = a.claim_id
    else:
        cid = claim_named(comp, a.claim or "")
    if cid not in seals:
        print("no claim there (give --claim LABEL as orl.py court prints it, §2 or §2#1, or --claim-id N)")
        return 1
    entry = {"kind": "claim", "claim_seal": seals[cid], "law_seal": comp.law_seal, "claim_id": cid, "note": a.note,
             "by": "a person at this console", "ground": a.ground or "testimony"}
    if a.theorem is not None:
        entry["theorem"] = a.theorem
    if a.certificate is not None:
        sha, _, name = a.certificate.partition(":")
        entry["certificate"] = [sha, name]
    why = ground_shape(entry)       # the ledger would refuse it whole (DH-1): nothing written
    if why:
        print("not a ground the ledger reads (%s); nothing written" % why)
        return 1
    site = next(s for s in comp.an.claims if s.stmt.id == cid)
    o, thm = site.stmt.oracle, entry.get("theorem") or entry.get("certificate", (None, None))[1]
    cited = cited_theorem(o)
    if thm is not None and thm != cited:    # R9: such a line never grounds this claim, and no command takes it back
        print("this claim cites %s, so a ground naming \"%s\" is not its own (R9); nothing written" % (
            "\"%s\"" % cited if cited is not None else "no theorem", thm))
        return 1
    new = begun(a)
    why = append_ledger(a.ledger or DEFAULT_LEDGER, entry)
    if why:
        print("%s; nothing written" % why)
        return 1
    rest = ""
    if "certificate" in entry and not certificate_held(a.ledger or DEFAULT_LEDGER, entry["certificate"]):
        rest = "; it grounds nothing until the ledger holds a certificate line of that statement and theorem (R9)"
    print("ratified claim %d (%s), §%s, as %s%s%s" % (cid, seals[cid][:16], site.label, entry["ground"], new,
        rest if grounding_admissible(o[0]) else "; it grounds nothing: no ledger line grounds a claim by %s (R2, R3)" % (
            o[0],)))
    say_notes(comp)         # no command takes the line back, and the court would say it after the signature
    return 0


def cmd_ratify_certificate(a):
    """Copies one record of the certificate registry into the ledger as a certificate line (DH-5): a
    person's act, as every ratification is; the court checks the line against the registry when it reads it."""
    if not a.note:
        print("a ratification needs --note: say what you checked")
        return 1
    try:
        reg = read_registry(a.registry or DEFAULT_REGISTRY)
    except RegistryBroken as e:
        print(str(e))
        return 1
    if reg is None:
        print("registry none at %s; nothing written" % (a.registry or DEFAULT_REGISTRY))
        return 1
    rec = reg["records"].get(a.record)
    if rec is None:
        print("no record %r in the registry; nothing written" % a.record)
        return 1
    entry = {"kind": "certificate", "note": a.note, "by": "a person at this console"}
    entry.update({k: rec[k] for k in CERT_FIELDS})
    new = begun(a)
    why = append_ledger(a.ledger or DEFAULT_LEDGER, entry)
    if why:
        print("%s; nothing written" % why)
        return 1
    print("ratified certificate %s (%s, %s)%s%s" % (a.record, rec["statement_sha256"][:16], rec["theorem"], new,
          "" if a.record not in reg["refused"] else "; the registry refuses it: " + reg["refused"][a.record]))
    return 0


def cmd_ratify_theorem(a):
    if not a.note:
        print("a ratification needs --note: say what you checked")
        return 1
    if not THEOREM_NAME.fullmatch(a.name):  # the ledger refuses it whole, never normalizing it (DH-1): nothing written
        print("not a canonical theorem name (letters, digits, '_' and '.' only): %r; nothing written" % a.name)
        return 1
    new = begun(a)
    why = append_ledger(a.ledger or DEFAULT_LEDGER, {"kind": "theorem", "name": a.name, "note": a.note,
                                                     "by": "a person at this console"})
    if why:
        print("%s; nothing written" % why)
        return 1
    print("ratified theorem: %s%s" % (a.name, new))
    return 0


def main(argv=None):
    if hasattr(sys.stdout, "reconfigure"):      # a letter the console's code page lacks is printed by its number
        sys.stdout.reconfigure(errors="backslashreplace")
    ap = argparse.ArgumentParser(prog="orl", description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("check")
    p.add_argument("file")
    p = sub.add_parser("run")
    p.add_argument("files", nargs="+")
    p.add_argument("--backends", type=backend_list)
    p.add_argument("--workdir")
    p.add_argument("--witness")
    p.add_argument("--show", action="store_true")
    p = sub.add_parser("court")
    p.add_argument("file")
    p.add_argument("--backends", type=backend_list)
    p.add_argument("--ledger")
    p.add_argument("--registry")
    p.add_argument("--workdir")
    p.add_argument("--json")
    p.add_argument("--demand", type=demand, action="append", metavar='"LABEL STANDING"')
    p = sub.add_parser("stamp")
    p.add_argument("file")
    p = sub.add_parser("ratify")
    p.add_argument("file")
    which = p.add_mutually_exclusive_group()
    which.add_argument("--claim")
    which.add_argument("--claim-id", type=int, dest="claim_id")
    p.add_argument("--note")
    p.add_argument("--ledger")
    p.add_argument("--ground", choices=GROUNDS)
    p.add_argument("--theorem")
    p.add_argument("--certificate")
    p = sub.add_parser("ratify-theorem")
    p.add_argument("name")
    p.add_argument("--note")
    p.add_argument("--ledger")
    p = sub.add_parser("ratify-certificate")
    p.add_argument("--record", required=True)
    p.add_argument("--note")
    p.add_argument("--registry")
    p.add_argument("--ledger")
    a = ap.parse_args(argv)
    try:
        return {"check": cmd_check, "run": cmd_run, "court": cmd_court, "stamp": cmd_stamp, "ratify": cmd_ratify,
                "ratify-theorem": cmd_ratify_theorem, "ratify-certificate": cmd_ratify_certificate}[a.cmd](a)
    except OSError as e:                    # a file or a folder given on the command line, most often mistyped
        name = "a file" if e.filename is None else e.filename
        print("cannot use %s: %s%s" % (name, e.strerror, " (it is a folder)" if os.path.isdir(name) else ""))
        return 1


if __name__ == "__main__":
    if sys.stdout is None:              # started without an output stream, as pythonw or a service starts it
        sys.stdout = open(os.devnull, "w", encoding="utf-8")
    try:
        try:
            code = main()
        except SystemExit as e:         # argparse ends so, after the help text or a usage error
            code = e.code
        sys.stdout.flush()              # here, not at the interpreter's exit, where it could not be caught
    except OSError as e:                # whoever read the output stopped reading, as `| head` does: EPIPE, and on
        if e.errno not in (errno.EPIPE, errno.EINVAL) or e.filename is not None:       # Windows EINVAL too
            raise
        sys.stderr.write("the output was closed before all of it was printed\n")
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())      # what is still held goes nowhere
        code = 1
    sys.exit(code)

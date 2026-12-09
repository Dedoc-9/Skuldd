"""Orlog OL-0 command line.

  python orl.py run FILE... [--backends python,c99,rust] [--witness DIR]
  python orl.py check FILE            the door, the law, the seals, the literal notes
  python orl.py court FILE [--ledger PATH] [--registry PATH]
  python orl.py stamp FILE            writes FILE.stamped: check syllables and the seal line
  python orl.py ratify FILE --claim LABEL --note TEXT [--ground KIND] [--theorem NAME]
                        [--certificate SHA256:NAME] [--ledger PATH]        a person's act
  python orl.py ratify-theorem NAME --note TEXT [--ledger PATH]            a person's act
  python orl.py ratify-certificate --record ID --note TEXT [--registry PATH] [--ledger PATH]   a person's act
"""
import argparse
import json
import os
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(ROOT, "src"))

from orlog.arbiter import Arbiter, BACKENDS, witness_artifact  # noqa: E402
from orlog.court import (panel, court_artifact, read_ledger, claim_seals, LedgerBroken, ReceiptBroken,  # noqa: E402
                         THEOREM_NAME, GROUNDS, CERT_FIELDS, read_registry, RegistryBroken, ground_shape,
                         LEDGER_IDENTITY)
from orlog.front import compile_bytes  # noqa: E402
from orlog.seal import stamp  # noqa: E402

DEFAULT_LEDGER = os.path.join(ROOT, "ratified.jsonl")
DEFAULT_REGISTRY = os.path.join(ROOT, "court", "certificates", "REGISTRY.json")


def read(path):
    with open(path, "rb") as fh:
        return fh.read()


def cmd_check(a):
    comp = compile_bytes(read(a.file))
    for e in comp.canon.events:
        print("door %-6s %-22s L%s C%s %s -> %s  (%s)" % (e["cls"], e["rule"], e["line"], e["col"], e["raw"] or "-",
                                                          e["canon"] or "-", e["reason"]))
    if not comp.ok:
        print("REFUSED %s at line %s: %s" % (comp.error.code, comp.error.line, comp.error.msg))
        return 1
    print("raw-seal  %s" % comp.raw_seal)
    print("text-seal %s" % comp.text_seal)
    print("law-seal  %s (%s)" % (comp.law_seal, comp.seal_words))
    for n in comp.an.notes:
        print("note %s §%s: %s stored as %s (%s)" % (n["note"], n["clause"], n["literal"], n["stored"], n["rule"]))
    print("clauses %d, claims %d, line checks verified %d" % (len(comp.prog.clauses), len(comp.an.claims),
                                                               comp.prog.line_checks))
    return 0


def cmd_run(a):
    backends = tuple(a.backends.split(",")) if a.backends else BACKENDS
    wd = a.workdir or os.path.join(ROOT, "build", "runs")
    os.makedirs(wd, exist_ok=True)
    arb = Arbiter(wd, backends=backends)
    worst = 0
    for f in a.files:
        name = os.path.splitext(os.path.basename(f))[0]
        comp, w, ref = arb.arbitrate(read(f), name)
        if not comp.ok:
            print("%-18s REFUSED %s at line %s" % (name, w["refusal"]["code"], w["refusal"]["line"]))
            worst = max(worst, 1)
            continue
        if ref is None:                     # the host's budget stopped the reference: no verdict, no receipt
            print("%-18s law %s  %s" % (name, comp.seal_words, w["mismatch_notes"][0]["detail"]))
            worst = max(worst, 3)
            continue
        line = "%-18s law %s  ref %s  agree [%s]  dissent [%s] %s" % (
            name, comp.seal_words, w["reference"]["status"], ",".join(w["agreeing"]), ",".join(w["dissenting"]),
            w["dissent_kind"]) + ("  did not build [%s]" % ",".join(w["build_failed"]) if w["build_failed"] else "")
        line += "  stopped by the host [%s]" % ",".join(w["stopped"]) if w.get("stopped") else ""
        line += ("  refused the floating-point state at entry [%s]" % ",".join(w["fpenv_broken"])
                 if w.get("fpenv_broken") else "")
        print(line)
        for n in w["mismatch_notes"]:
            print("    NOTE %s" % json.dumps(n, sort_keys=True))
        if a.show:
            sys.stdout.write(bytes(ref.out).decode("utf-8"))
        if a.witness:
            os.makedirs(a.witness, exist_ok=True)
            art = witness_artifact(w)
            with open(os.path.join(a.witness, name + ".witness.json"), "wb") as fh:
                fh.write(json.dumps(art, indent=1, sort_keys=True, ensure_ascii=True).encode("ascii"))
        if w["dissenting"] or w.get("build_failed") or w.get("stopped") or w.get("fpenv_broken"):
            worst = max(worst, 2)
    return worst


def cmd_court(a):
    wd = a.workdir or os.path.join(ROOT, "build", "runs")
    arb = Arbiter(wd, backends=tuple(a.backends.split(",")) if a.backends else BACKENDS)
    comp, w, ref = arb.arbitrate(read(a.file), os.path.splitext(os.path.basename(a.file))[0])
    if not comp.ok:
        print("REFUSED", w["refusal"])
        return 1
    if ref is None:
        print(w["mismatch_notes"][0]["detail"])
        return 3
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
        return 1
    # the run first: a refusal outside every claim, and a backend that did not build, were invisible in the reading
    # and the exit status (the reporting pass's finding 6)
    print("run %s" % p["summary"]["run"])
    print("integrity %s" % p["summary"]["integrity"])
    for r in p["rows"]:
        print("%s  %s" % (r["clause"], r["text"][:110]))
        for k in ("channel", "integrity", "evaluation", "condition", "theorem", "ratification", "cost", "cost_reading",
                  "external_bits", "ground", "support", "cycle", "slice", "reaches", "undeclared", "declared_leaves",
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
            fh.write(json.dumps(court_artifact(comp, p, registry), indent=1, sort_keys=True).encode("ascii"))
    # as 'run' does: a dissent, a backend that did not build, a run the host stopped and a backend that refused the
    # floating-point state at its entry exit 2. A law's own refusal exits 0 under both, which is the owner's to rule
    return 2 if (w["dissenting"] or w.get("build_failed") or w.get("stopped") or w.get("fpenv_broken")) else 0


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


def append_ledger(path, entry):
    """Writes one line, after reading the ledger (ledger_admits); returns None when written, else why not (DH-5)."""
    why = ledger_admits(path, entry)
    if why:
        return why
    with open(path, "ab") as fh:
        fh.write((json.dumps(entry, sort_keys=True, ensure_ascii=True) + "\n").encode("ascii"))
        fh.flush()
        os.fsync(fh.fileno())
    return None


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
        c = comp.prog.by_label.get((a.claim or "").lstrip("§"))
        cid = getattr(getattr(c, "stmt", None), "id", None) if c is not None and type(c.stmt).__name__ == "Claim" \
            else None
    if cid not in seals:
        print("no claim there (give --claim LABEL for a clause whose own statement is a claim, or --claim-id N)")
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
    why = append_ledger(a.ledger or DEFAULT_LEDGER, entry)
    if why:
        print("%s; nothing written" % why)
        return 1
    print("ratified claim %d (%s) as %s" % (cid, seals[cid][:16], entry["ground"]))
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
    rec = (reg or {"records": {}})["records"].get(a.record)
    if rec is None:
        print("no record %r in the registry; nothing written" % a.record)
        return 1
    entry = {"kind": "certificate", "note": a.note, "by": "a person at this console"}
    entry.update({k: rec[k] for k in CERT_FIELDS})
    why = append_ledger(a.ledger or DEFAULT_LEDGER, entry)
    if why:
        print("%s; nothing written" % why)
        return 1
    print("ratified certificate %s (%s, %s)%s" % (a.record, rec["statement_sha256"][:16], rec["theorem"],
          "" if a.record not in reg["refused"] else "; the registry refuses it: " + reg["refused"][a.record]))
    return 0


def cmd_ratify_theorem(a):
    if not a.note:
        print("a ratification needs --note: say what you checked")
        return 1
    if not THEOREM_NAME.fullmatch(a.name):  # the ledger refuses it whole, never normalizing it (DH-1): nothing written
        print("not a canonical theorem name (letters, digits, '_' and '.' only): %r; nothing written" % a.name)
        return 1
    why = append_ledger(a.ledger or DEFAULT_LEDGER, {"kind": "theorem", "name": a.name, "note": a.note,
                                                     "by": "a person at this console"})
    if why:
        print("%s; nothing written" % why)
        return 1
    print("ratified theorem:", a.name)
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(prog="orl")
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("check")
    p.add_argument("file")
    p = sub.add_parser("run")
    p.add_argument("files", nargs="+")
    p.add_argument("--backends")
    p.add_argument("--workdir")
    p.add_argument("--witness")
    p.add_argument("--show", action="store_true")
    p = sub.add_parser("court")
    p.add_argument("file")
    p.add_argument("--backends")
    p.add_argument("--ledger")
    p.add_argument("--registry")
    p.add_argument("--workdir")
    p.add_argument("--json")
    p = sub.add_parser("stamp")
    p.add_argument("file")
    p = sub.add_parser("ratify")
    p.add_argument("file")
    p.add_argument("--claim")
    p.add_argument("--claim-id", type=int, dest="claim_id")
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
    return {"check": cmd_check, "run": cmd_run, "court": cmd_court, "stamp": cmd_stamp, "ratify": cmd_ratify,
            "ratify-theorem": cmd_ratify_theorem, "ratify-certificate": cmd_ratify_certificate}[a.cmd](a)


if __name__ == "__main__":
    sys.exit(main())

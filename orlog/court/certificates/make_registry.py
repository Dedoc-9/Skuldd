"""make_registry.py SKULDD_CHECKOUT COMMIT: writes this folder's REGISTRY.json whole (the root and an empty record list)
and frozen/<folder>-FROZEN4.txt (DH-5): the certificate registry's root, read from Skuldd's kernel/coq/ANCHORS.md at
COMMIT (each folder, its Actions variable and the sha256 of its FROZEN4.txt as the owner's table lists them) and each
folder's FROZEN4.txt at that commit, refused unless it hashes to its row. It writes no record: "each record is added
later on its own restatement" (the owner's ruling of 2026-12-05, adopted by his representation), a person's act under
AGENTS.md section 3; run again, it writes the record list empty. It writes; the court only reads (a check that also
writes is not a check). Standard library.
"""
import hashlib
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROW = re.compile(r"\| `([a-z0-9]+)` \| `(MK_ANCHOR_[A-Z0-9]+)` \| `([0-9a-f]{64})` \| [^|]+ \|")


def show(repo, commit, path):
    return subprocess.run(["git", "-C", repo, "show", "%s:%s" % (commit, path)], check=True,
                          stdout=subprocess.PIPE).stdout


def main(repo, commit):
    full = subprocess.run(["git", "-C", repo, "rev-parse", commit], check=True,
                          stdout=subprocess.PIPE).stdout.decode("ascii").strip()
    table = show(repo, full, "kernel/coq/ANCHORS.md").decode("ascii")
    rows = [ROW.fullmatch(ln) for ln in table.split("\n") if ln.startswith("| `")]
    if not rows or not all(rows):
        sys.exit("STOP: a table row of ANCHORS.md is not folder, variable, sha256 and record")
    anchors, frozen = [], {}
    os.makedirs(os.path.join(HERE, "frozen"), exist_ok=True)
    for m in rows:
        folder, var, sha = m.groups()
        art = show(repo, full, "kernel/coq/%s/FROZEN4.txt" % folder)
        if hashlib.sha256(art).hexdigest() != sha:
            sys.exit("STOP: %s's FROZEN4.txt does not hash to its row" % folder)
        rel = "frozen/%s-FROZEN4.txt" % folder
        with open(os.path.join(HERE, rel), "wb") as fh:
            fh.write(art)
        anchors.append({"folder": folder, "variable": var, "sha256": sha,
                        "source": "Skuldd kernel/coq/ANCHORS.md at commit %s" % full})
        frozen[folder] = rel
    reg = {"format": "orlog-certificate-registry-1", "records": [],
           "root": {"trust": "The owner's anchors: the sha256 of each gated folder's FROZEN4.txt as Skuldd's "
                             "kernel/coq/ANCHORS.md lists them, each also set by the owner as a repository Actions "
                             "variable there (stated here, not read: the court cannot read a repository variable), "
                             "and the frozen artifacts they hash, copied under frozen/. A record is reachable from "
                             "this root only through one of these anchors.",
                    "anchors": anchors, "frozen": frozen}}
    data = (json.dumps(reg, indent=1, sort_keys=True, ensure_ascii=True) + "\n").encode("ascii")
    with open(os.path.join(HERE, "REGISTRY.json"), "wb") as fh:
        fh.write(data)
    print("REGISTRY.json %s: %d anchors, 0 records" % (hashlib.sha256(data).hexdigest(), len(anchors)))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])

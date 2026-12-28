"""RUST-CORE-0: the worked example A.4 of LAW-FORMAT-0's draft 10, produced by the reference.

Run from the repository's root: PYTHONHASHSEED=0 PYTHONUTF8=1 python -B research/rust-core/gen_worked_10.py

gen_worked.py wrote the examples of drafts 2 to 9 and stays as it is, since they name its sha256. Its fourth text puts
a claim inside the clause that the claim's certificate names. SPEC §17 item 2 refuses that text since, so gen_worked.py
stops at it. This one writes the example that takes its place, in the same form, to worked-examples-10.md."""
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "src"))
from orlog import interp                  # noqa: E402
from orlog.front import compile_bytes     # noqa: E402
from orlog.seal import seal_words         # noqa: E402

NAME = "a cost counter read between two runs of its clause, and after them (NV-4; REREAD-1's C8 before)"
TEXT = ("§1 Let n be 0.\n§2 For each i from 1 to 2, do the following.\n"
        "§2.1 While n < i, at most 5 times, do the following.\n§2.1.1 Increase n by 1.\n"
        "§2.2 We claim that true, by the certificate of §2.1.\n§3 We claim that true, by the certificate of §2.1.\n")


def sha(*path):
    with open(os.path.join(ROOT, *path), "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def main():
    c = compile_bytes(TEXT.encode("utf-8"))
    assert c.ok, c.error
    it = interp.Interp(c.prog, c.an, c.law_seal, c.text_seal, trace=True).run()
    out = ["**A.4, %s.**" % NAME, "",
           "Produced by `research/rust-core/gen_worked_10.py` from the reference: `src/orlog/interp.py` sha256",
           sha("src", "orlog", "interp.py") + ",", "`src/orlog/sema.py` sha256", sha("src", "orlog", "sema.py") + ".", "",
           "The text:", "```", TEXT.rstrip("\n"), "```", "The law bytes:", "```", c.law.decode("ascii").rstrip("\n"), "```",
           "TEXTSEAL `%s`; the law seal `%s`; the seal words `%s`." % (c.text_seal, c.law_seal, seal_words(c.law_seal)), "",
           "The reference's receipt (the core's differs in its backend line only):", "```",
           it.receipt("reference").decode("ascii").rstrip("\n"), "```",
           "Its trace (%d events):" % len(it.trace), "```"] + it.trace + ["```"]
    text = "\n".join(out) + "\n"
    with open(os.path.join(HERE, "worked-examples-10.md"), "wb") as f:
        f.write(text.encode("utf-8"))
    print(text)


if __name__ == "__main__":
    main()

"""The cost of the four reserved words SPEC §16 adds: how many of the repository's .orl files and of COMPAT-0's frozen
texts use binary, exponent, scaled or power as a word (any case). Read-only.

    python -B research/logb-scaleb/reserved_words.py
"""
import glob
import gzip
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WORDS = ("binary", "exponent", "scaled", "power")


def hits(text):
    low = text.lower()
    return {w for w in WORDS if re.search(r"\b%s\b" % w, low)}


orl = sorted(glob.glob(os.path.join(ROOT, "**", "*.orl"), recursive=True))
orl = [p for p in orl if os.sep + ".git" + os.sep not in p and os.sep + "build" + os.sep not in p
       and os.sep + "work" + os.sep not in p]
by_word = {w: 0 for w in WORDS}
files_hit = []
for p in orl:
    with open(p, encoding="utf-8", errors="replace") as fh:
        h = hits(fh.read())
    for w in h:
        by_word[w] += 1
    if h:
        files_hit.append(os.path.relpath(p, ROOT).replace(os.sep, "/"))
texts_hit, n_texts = 0, 0
for p in sorted(glob.glob(os.path.join(ROOT, "tests", "compat", "texts-v*.json.gz"))):
    with gzip.open(p, "rt", encoding="utf-8") as fh:
        d = json.load(fh)
    for t in d["texts"]:
        n_texts += 1
        texts_hit += bool(hits(t if isinstance(t, str) else json.dumps(t)))
print("orl files: %d; using a new reserved word: %d %s" % (len(orl), len(files_hit), files_hit))
print("per word (files): %s" % ", ".join("%s %d" % (w, by_word[w]) for w in WORDS))
print("COMPAT-0 frozen texts: %d; using a new reserved word: %d" % (n_texts, texts_hit))

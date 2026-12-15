# Strict reader of the fifth gate form (gate5.py), for the no-axiom tier only (RL-2 (c), scratch, 2026-12-14). The
# fourth form's reader (strict_read.py) is kept byte for byte beside it and is not used by gate5.py. Written by the
# builder (the assistant, Opus 5.5) from strict_read.py's read_pa_only; pioneer1's two added lines (a test of
# text.strip()) were a first form: they also passed blank lines and spaces around the line, which this reader refuses.
#
# WHAT IT ACCEPTS. One Print Assumptions output that is exactly the line "Closed under the global context", alone,
# with or without one final newline, and only when the tier's expected list is empty. Nothing else: no "Axioms:"
# block, no second answer, no blank line, no warning, no space before or after the line.
# WHAT IT DOES NOT SHOW. That the output read is the identity's own (the gate reads the identity module's coqc output
# file and nothing else); that Coq printed what is true (Coq and the image are trusted); anything about coqchk, which
# the gate reads apart.
import re

CLOSED = 'Closed under the global context'
ENTRY = re.compile(r"^([A-Za-z_][\w.']*) :(\s|$)")

def norm(s): return ' '.join(s.split())

def expected_pa(path):
    """Expected Print Assumptions entries, one 'name : type' per line, whitespace-normalised (empty for this tier)."""
    return set(norm(l) for l in open(path, encoding='utf-8').read().splitlines() if l.strip())

def read_pa_only(text, expected):
    """For an output that is ONE Print Assumptions and nothing else. Returns (ok, entries, violations). entries are
    the assumptions the output lists (an axiom block's entries, whitespace-normalised), for the report only."""
    viol, entries, cur, in_block = [], [], None, False
    if expected:
        viol.append('a tier that expects axioms (%d listed): this reader serves only the no-axiom tier' % len(expected))
    lines = text.split('\n')
    if lines and lines[-1] == '': lines = lines[:-1]                   # one final newline is allowed, no more
    n_closed = sum(1 for l in lines if l == CLOSED)
    for ln in lines:
        if ln == CLOSED: in_block = False; continue
        if ln == 'Axioms:': in_block = True; viol.append('an axiom block'); continue
        if in_block and ENTRY.match(ln):
            if cur is not None: entries.append(norm(' '.join(cur)))
            cur = [ln]; continue
        if in_block and ln[:1].isspace() and cur is not None: cur.append(ln); continue
        viol.append('blank line' if not ln.strip() else 'unexpected line: ' + ln)
    if cur is not None: entries.append(norm(' '.join(cur)))
    viol += ['axiom listed: ' + e for e in entries]
    if n_closed == 0: viol.append('no closed line')
    if n_closed > 1: viol.append('two answers: the closed line %d times' % n_closed)
    if text not in (CLOSED, CLOSED + '\n') and not viol: viol.append('not exactly the closed line')
    return (not viol), entries, viol

"""The event chain recomputed from a trace's bytes, outside the harness (DH-3, a draft).

A process of its own, standard library only. The arbiter runs it by its path and reads what it prints; nothing in
src/orlog/ or orl.py imports it. For each backend it reads the trace that backend's run wrote (the line form of
RUNTIME-SPEC section 5), recomputes head0 from the law seal it is given and then every head from the events' bytes,
and compares the result with that run's receipt (its backend, law-seal, events and trace-head lines). Its known
answers are src/check_chain.py's four reference heads (RUNTIME-SPEC section 9).

  python -I -B src/verify_chain.py LAW_SEAL RUN BACKEND TRACE RECEIPT [BACKEND TRACE RECEIPT]...
  python -I -B src/verify_chain.py --known-answers

One line per backend, in the order given: VERIFIED <backend> <run> <events> <head>, or BROKEN <backend> <run> <why>.
Exit 0 when every backend is VERIFIED, 1 when one is not, 2 on a usage error.

A VERIFIED line shows that the receipt's head is the chain of that trace's bytes under that law seal, for the run and
backend named. It does not show that the backend computed correctly (agreement and the proofs), nor that the trace is
the one the backend wrote beyond its place in the run's folder.
"""
import hashlib
import io
import re
import struct
import sys

KNOWN = ["0cc0deef006a60381a23a0e869077ebae76e4ecca00696b16f2878b4b62f97ca",     # src/check_chain.py: head0 to head3
         "4accb3403d8415a2b4d8e81dda37d99ea98dbe20366a240cfd2b7faa1df268c4",
         "22d273a90da5710475ffdb2c745f19fabd69bd215390a0ec29593f5d28fd1992",
         "bd0494368f0ffb775791853f0d178c10470402a5b7e642b1ba75969e4dfb6ad9"]
# the payload is one class repeated: a repeated group (its two digits) kept some 280 bytes of memory for each turn
TRACE_LINE = re.compile(rb"(0|[1-9][0-9]*) ([AEPQSCMR]) (0|[1-9][0-9]*) (-|[0-9a-f]+) ([0-9a-f]{64})")
NAME = re.compile(r"[a-z0-9]+")
RUN = re.compile(r"[A-Za-z0-9_.-]+")
HEX64 = re.compile(r"[0-9a-f]{64}")


def chain(law, trace):
    """(events, head hex) of a trace under a law seal (32 raw bytes); ValueError at the first line that is not a trace
    line, counts the wrong event, or carries a head that is not the chain of the bytes before it. trace: its file, open
    in binary mode, read line by line, since a long run's trace is many times the memory of its program."""
    head = hashlib.sha256(b"orlog-trace-0" + law).digest()
    n = 0
    for i, line in enumerate(trace, 1):
        if not line.endswith(b"\n"):
            raise ValueError("the trace's last line has no final newline")
        m = TRACE_LINE.fullmatch(line[:-1])
        if m is None:
            raise ValueError("trace line %d is not '<events> <kind> <clause> <payload hex or -> <head hex>'" % i)
        ev, kind, clause, payload, written = m.groups()
        if payload != b"-" and len(payload) % 2:
            raise ValueError("trace line %d: its payload ends in half a byte" % i)
        if int(ev) != i:
            raise ValueError("trace line %d counts event %s" % (i, ev.decode("ascii")))
        c = int(clause)
        if c > 0xFFFFFFFF:
            raise ValueError("trace line %d: its clause does not fit in 32 bits" % i)
        p = b"" if payload == b"-" else bytes.fromhex(payload.decode("ascii"))
        head = hashlib.sha256(head + kind + struct.pack(">II", c, len(p)) + p).digest()
        if head.hex().encode("ascii") != written:
            raise ValueError("trace line %d: its head is not the chain of the bytes before it" % i)
        n = i
    return n, head.hex()


def receipt_fields(data):
    """The four fields this check compares, from a receipt's bytes: backend, law-seal, events, trace-head."""
    if not data.endswith(b"\n") or b"\r" in data:
        raise ValueError("the receipt is not whole LF lines")
    lines = data[:-1].decode("ascii").split("\n")
    if lines[:1] != ["orlog-receipt 0"] or len(lines) < 2 or not lines[1].startswith("backend "):
        raise ValueError("the receipt's frame is not 'orlog-receipt 0' then its backend line")
    got = {"backend": lines[1][len("backend "):]}
    for key in ("law-seal", "events", "trace-head"):
        found = [x[len(key) + 1:] for x in lines if x.startswith(key + " ")]
        if len(found) != 1:
            raise ValueError("the receipt has %d %s lines, not one" % (len(found), key))
        got[key] = found[0]
    if not (NAME.fullmatch(got["backend"]) and HEX64.fullmatch(got["law-seal"]) and HEX64.fullmatch(got["trace-head"])
            and re.fullmatch(r"0|[1-9][0-9]*", got["events"])):
        raise ValueError("a field of the receipt is not in its form")
    return got


def verify(law_hex, run, backend, trace_path, receipt_path):
    try:
        with open(trace_path, "rb") as fh:
            n, head = chain(bytes.fromhex(law_hex), fh)
        with open(receipt_path, "rb") as fh:
            r = receipt_fields(fh.read())
    except (OSError, ValueError, UnicodeDecodeError) as e:
        return "BROKEN %s %s %s" % (backend, run, " ".join(str(e).split()))
    if r["backend"] != backend:
        return "BROKEN %s %s the receipt names the backend %s" % (backend, run, r["backend"])
    if r["law-seal"] != law_hex:
        return "BROKEN %s %s the receipt names another law seal" % (backend, run)
    if (r["events"], r["trace-head"]) != (str(n), head):        # as text: int() raises over 4,300 digits
        return "BROKEN %s %s the receipt's head %s after %s events is not the trace's %s after %d" % (
            backend, run, r["trace-head"][:16], r["events"][:20], head[:16], n)
    return "VERIFIED %s %s %d %s" % (backend, run, n, head)


def known_answers():
    """RUNTIME-SPEC section 9's event-chain check, as a trace a runtime would write: law seal SHA-256("law"), events
    'S' clause 1 'hello\\n', 'A' clause 2 var 0 + Int 42, 'R' clause 3 'OVERFLOW'. Every head must be check_chain.py's."""
    law = hashlib.sha256(b"law").digest()
    events = [(b"S", 1, b"hello\n"), (b"A", 2, struct.pack(">I", 0) + b"I" + struct.pack(">q", 42)),
              (b"R", 3, b"OVERFLOW")]
    got = [chain(law, [])[1]]
    trace = b""
    for i, (kind, clause, payload) in enumerate(events, 1):
        trace += b"%d %s %d %s %s\n" % (i, kind, clause, payload.hex().encode("ascii"), KNOWN[i].encode("ascii"))
        try:
            got.append(chain(law, io.BytesIO(trace))[1])
        except ValueError as e:
            got.append("BROKEN " + str(e))
    for i, h in enumerate(got):
        print("head%d %s" % (i, h))
    same = sum(1 for a, b in zip(got, KNOWN) if a == b)
    print("KNOWN ANSWERS %d/%d" % (same, len(KNOWN)))
    return 0 if same == len(KNOWN) else 1


def main(argv):
    if argv == ["--known-answers"]:
        return known_answers()
    if len(argv) < 5 or (len(argv) - 2) % 3 or not HEX64.fullmatch(argv[0]) or not RUN.fullmatch(argv[1]):
        print(__doc__.split("\n\n")[2])
        return 2
    law_hex, run, rest = argv[0], argv[1], argv[2:]
    worst = 0
    for k in range(0, len(rest), 3):
        if not NAME.fullmatch(rest[k]):
            print("BROKEN - %s the backend name is not in its form" % run)
            worst = 1
            continue
        line = verify(law_hex, run, *rest[k:k + 3])
        print(line)
        worst = max(worst, 0 if line.startswith("VERIFIED ") else 1)
    return worst


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

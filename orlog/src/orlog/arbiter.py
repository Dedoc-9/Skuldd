"""The arbiter: one law, the reference and three compiled backends, compared byte for byte.

What it decides, and on what authority:
  - Agreement is integrity: every receipt (minus its backend line) and every output byte equal,
    and every backend exiting with status 0. It shows that four executions did the same thing;
    it does not show the law is right.
  - On disagreement the reference's output is kept, because the reference is the DECLARED
    authority (a small definition, the de Bruijn criterion), never because of a vote. Each
    dissent is localized to its first divergent event and written down. When the compiled
    backends agree with each other against the reference, that is REFERENCE-DISSENT: the
    reference is still kept, and the witness says loudly that its authority is a declaration.
Each backend in each run has its own folder, its own build cache and its own temp folder, all removed
after the run (DH-3, a draft): no cache outlives its run, so nothing another arbitration writes can
answer for this one. A cache entry is still keyed by the sha256 of the generated source, the flags
and the compiler's version line, with a record of the toolchain and the program's own sha256
checked before a cached program runs; runs never are cached, because a run is the observation.
Every backend run writes its trace, and src/verify_chain.py, run as a process of its own and never
imported, recomputes each event-chain head from the trace's bytes; the court binds each receipt to
what it prints (DH-2, DH-3).
A compiled backend that refuses the floating-point state it finds at its entry (status 4, one
FPENV-BROKEN line naming the failing bits, nothing written; DH-4) is reported for that backend as
FPENV-BROKEN: it computed nothing, so it is neither an agreement nor a dissent.
A C or a Python program that got no memory (status 6, one line that says so, no receipt) was stopped
by the host, as one that ran past the wall clock was, and so was a Python program that CPython had no
memory to read (status 1, its line MemoryError, no file opened). A Rust program ends without memory as
a crash does, and reads as a dissent.
"""
import errno
import hashlib
import json
import os
import platform
import re
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import time

from .front import compile_bytes
from .interp import HostStop, Interp
from .lower import Lowered
from . import gen_py, gen_c, gen_rs

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
C_RT = os.path.join(ROOT, "rt_c", "orlog_rt.h")
RS_RT = os.path.join(ROOT, "rt_rs", "orlog_rt.rs")
VERIFY_PY = os.path.join(ROOT, "src", "verify_chain.py")      # run as a process, never imported (DH-3)
BACKENDS = ("python", "c99", "rust")
C_FLAGS = ["-std=c99", "-O2", "-ffp-contract=off", "-fno-fast-math", "-Wall", "-Wno-unused-variable",
           "-Wno-unused-but-set-variable", "-Wno-unused-function"]
RS_FLAGS = ["--edition", "2021", "-O"]
# The C library's mathematics, named after the source in a POSIX link (POSIX's c99 utility: -l m makes the
# interfaces of <math.h> and <fenv.h> available). glibc keeps in libm both fegetround, which the runtime calls at
# every program's entry (DH-4), and sqrt, which clang keeps as a call under -fmath-errno (its default for a glibc
# target), so with glibc no generated C program linked without it (measured: Debian 13, clang 19.1.7). A C library
# that holds its mathematics itself (Windows'; argued for macOS and musl, where -lm names an empty or merged
# library) needs no name; on Windows C_LIBS is empty. Part of the build key where it is named.
C_LIBS = [] if os.name == "nt" else ["-lm"]
FPENV_EXIT = 4
FPENV_LINE = re.compile(r"orlog: FPENV-BROKEN((?: (?:ROUNDING|FTZ|DAZ|CONTRACT|TRAPS))+)\r?\n")


def fpenv_bits(r):
    """The bits a compiled backend named when it refused the floating-point state it found at its entry (DH-4): status
    4, no output, no receipt, and stderr exactly one FPENV-BROKEN line. [] for any other run. Such a run computed
    nothing: it is reported for that backend, never read as a result, an agreement or a dissent."""
    if r.get("exit") != FPENV_EXIT or r.get("out") is not None or r.get("receipt") is not None:
        return []
    m = FPENV_LINE.fullmatch(r.get("stderr") or "")
    return m.group(1).split() if m else []


NOMEM_EXIT = 6
NOMEM_LINE = re.compile(r"orlog: out of memory\r?\n")
UNREAD_LINE = re.compile(r"MemoryError\r?\n")       # CPython's own, where it has no memory to read and compile a program


def out_of_memory(backend, r):
    """Whether a program said that the host gave it no memory: status 6, no receipt, and its line alone on stderr. What
    it had written of its output says nothing. Or whether the interpreter said it of a Python program that it could not
    read whole: status 1, that one line, and none of the files that the program opens first."""
    if r.get("receipt") is not None:
        return False
    said = r.get("stderr") or ""
    if r.get("exit") == NOMEM_EXIT:
        return NOMEM_LINE.fullmatch(said) is not None
    return (backend == "python" and r.get("exit") == 1 and r.get("out") is None
            and UNREAD_LINE.fullmatch(said) is not None)


VERDICT_KEYS = {"verdict", "valid", "passed", "healthy", "anomaly", "correct", "legal", "safe", "approved",
                "score_is_good"}


def sha(b):
    return hashlib.sha256(b).hexdigest()


def file_sha(path):
    with open(path, "rb") as fh:
        return sha(fh.read())


def toolchains():
    def first(cmd):
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, cwd=tempfile.gettempdir())      # as toolchain()
            return (r.stdout or r.stderr).splitlines()[0].strip()
        except (OSError, IndexError):
            return "unavailable"
    return {"python": platform.python_version(), "clang": first(["clang", "--version"]),
            "rustc": first(["rustc", "--version"])}


_TOOLCHAIN = {}


def toolchain(backend):
    """The first line of `--version` from the compiler a build of this backend would call, read once per PATH; ""
    for the Python backend, which builds nothing. It is part of the build key, and it is recorded beside each binary:
    a warm cache had answered for a compiler that could not build (the reporting pass's finding 7)."""
    exe = {"c99": "clang", "rust": "rustc"}.get(backend)
    if exe is None:
        return ""
    k = (exe, os.environ.get("PATH", ""))
    if k not in _TOOLCHAIN:
        try:
            # asked where the builds are made: rustup's rustc answers for the folder it is called in, and a
            # rust-toolchain.toml beside a law had put a compiler into the record that built nothing
            r = subprocess.run([exe, "--version"], capture_output=True, text=True, cwd=tempfile.gettempdir())
            line = (r.stdout or r.stderr).splitlines()[0].strip() if r.returncode == 0 else ""
        except (OSError, IndexError):
            line = ""
        _TOOLCHAIN[k] = line or "unavailable"
    return _TOOLCHAIN[k]


def parse_receipt(b):
    """For display and for the court's reading only. Agreement is decided by receipt_core, never by this."""
    lines = b.decode("ascii", "replace").splitlines()
    return [l for l in lines if not l.startswith("backend ")]


BACKEND_LINE = re.compile(rb"^backend ([a-z0-9]+)\n")


def receipt_core(b, backend=None):
    """The receipt's exact bytes with its second line, and only that line, removed; None if the frame is wrong. With a
    backend, that line must hold its name: the arbiter asks each program's receipt for its own, as the court does.
    Agreement is byte equality of cores (red team E7: a CRLF receipt, a missing final LF, or an injected 'backend'
    line had all counted as agreeing, because the comparison went through splitlines and dropped every such line)."""
    head = b"orlog-receipt 0\n"
    if b is None or not b.startswith(head):
        return None
    rest = b[len(head):]
    m = BACKEND_LINE.match(rest)
    if m is None or backend is not None and m.group(1) != backend.encode("ascii"):
        return None
    core = head + rest[m.end():]
    if not core.endswith(b"\nend\n") or b"\r" in core:
        return None
    return core


def publish(path, data, mode=None):
    """Write a cache file whole or not at all: to a name of its own, then renamed into place. Two processes that
    build the same source write the same bytes, so whichever rename lands, the file is complete; a rename refused
    because the file is in use leaves the copy already there. With a mode, the file gets it before the rename, so a
    copy this call places is never in place without it; a copy kept because the rename was refused stays as it was
    (on Windows os.chmod sets only the read-only flag)."""
    tmp = "%s.tmp-%d-%s" % (path, os.getpid(), os.urandom(4).hex())
    with open(tmp, "wb") as fh:
        fh.write(data)
    if mode is not None:
        try:
            os.chmod(tmp, mode)
        except OSError:     # a file system that keeps no modes: the caller checks what it can run
            pass
    try:
        os.replace(tmp, path)
    except OSError:
        if not os.path.exists(path):
            raise
        os.remove(tmp)


def ascii_path(path):
    """A folder's path as a compiler can open it: on Windows a path that is not ASCII is given by its short (8.3) form,
    where the volume keeps one. The GNU linker, which rustc may use, opens no path outside the machine's code page."""
    if os.name != "nt" or path.isascii():
        return path
    import ctypes
    buf = ctypes.create_unicode_buffer(32768)
    n = ctypes.windll.kernel32.GetShortPathNameW(path, buf, len(buf))
    return buf.value if 0 < n < len(buf) else path


def clocked(cmd, timeout, **kw):
    """A compiler run under the wall clock, which ends it and all it started: clang compiles in a second process when it
    also links, and rustc starts a linker. subprocess.run ends the first process alone; on Windows it then waits until
    the others let go of its pipes, and on POSIX they work on after it has returned."""
    windows = os.name == "nt"               # what the compiler starts is held by a job there, else by a group of its own
    own = {} if windows else {"start_new_session": True}
    with subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, **own, **kw) as p:
        if windows:
            import ctypes
            kernel, handle = ctypes.WinDLL("kernel32"), ctypes.c_void_p
            kernel.CreateJobObjectW.restype = handle
            job = handle(kernel.CreateJobObjectW(None, None))
            kernel.AssignProcessToJobObject(job, handle(int(p._handle)))
        try:
            out, err = p.communicate(timeout=timeout)
        except BaseException:               # the clock; or Ctrl-C, which a group of its own does not hear
            if windows:
                kernel.TerminateJobObject(job, 1)
            else:
                try:
                    os.killpg(p.pid, signal.SIGKILL)
                except OSError:             # they ended by themselves meanwhile
                    pass
            p.kill()
            raise
        finally:
            if windows:
                kernel.CloseHandle(job)
    return subprocess.CompletedProcess(cmd, p.returncode, out, err)


def generate(backend, low):
    if backend == "python":
        return gen_py.generate(low)
    if backend == "c99":
        return gen_c.generate(low, C_RT)
    if backend == "rust":
        return gen_rs.generate(low, RS_RT)
    raise ValueError(backend)


OPS_BUDGET = 10 ** 8        # counted operations past which the host stops the reference before its next statement (SPEC
                            # section 12), never within one: a cost of one each, never a time (DOCTRINE.md section 8),
                            # since copying a long list is one operation
RUN_TIMEOUT = 600           # seconds a backend program may run: a wall-clock backstop, host-dependent
START_TRIES = 20            # starts of a program the system finds busy (ETXTBSY) before that error stands: see run
RUN_TAG = "run"             # a run's files are run-<backend>.out and so on: ASCII and short, never the law file's name

TRACE_FIELDS = ("event number", "kind", "clause", "payload", "chain head")


class Followed:
    """In place of the reference's trace lines when it runs again: each line, as it comes, is compared with the next
    line of every dissenting backend's trace file, so a late difference costs the memory of one line, not of the
    traces. at[b] is (event, the reference's line or None past its end, the backend's line or b"" past its end), and
    None while the two are equal. A trace that was never written reads as an empty one. Where the reference had no
    memory to run to its end again, at[b] is a number: so many events, at least, are equal; the rest is not known."""

    def __init__(self, files):
        self.n, self.at = 0, {b: None for b in files}
        self.open = {b: open(p if os.path.exists(p) else os.devnull, "rb") for b, p in files.items()}

    def append(self, line):
        self.n += 1
        for b, fh in self.open.items():
            if self.at[b] is None:
                got = fh.readline()
                if got != line.encode("ascii") + b"\n":
                    self.at[b] = (self.n, line, got)

    def end(self):
        """The reference has no more events: a line that a backend still has is one too many."""
        for b, fh in self.open.items():
            got = fh.readline() if self.at[b] is None else b""
            if got:
                self.at[b] = (self.n + 1, None, got)

    def broken_off(self):
        """No more events, though the law has more: the last one may not have been compared."""
        self.at = {b: max(self.n - 1, 0) if at is None else at for b, at in self.at.items()}

    def close(self):
        for fh in self.open.values():
            fh.close()


class Arbiter:
    def __init__(self, workdir, backends=BACKENDS, mutate=None, c_flags=None, reference_patch=None,
                 ops_budget=OPS_BUDGET, timeout=RUN_TIMEOUT):
        self.workdir = workdir
        self.backends = backends
        self.ops_budget, self.timeout = ops_budget, timeout
        self.mutate = mutate or (lambda backend, src: src)
        self.c_flags = c_flags or C_FLAGS
        self.reference_patch = reference_patch
        self.runs = 0               # this arbiter's run counter, part of each run's id (DHF-2)
        self.busy_starts = 0        # starts tried again because the program was busy (ETXTBSY): see run
        os.makedirs(workdir, exist_ok=True)

    def run_id(self, law_seal):
        """A run's name in its witness and its receipts' records: the sha256 of the law seal, the backend set and this
        arbiter's run counter, so one arbitration gives one witness's bytes (DHF-2). The run's files still live in a
        fresh folder of a random name, which no witness holds."""
        return sha(("orlog-run 0\n%s\n%s\n%d\n" % (law_seal, ",".join(sorted(self.backends)), self.runs)).encode(
            "ascii"))

    def dirs(self, rundir, tmproot, backend):
        """The folders one backend has in one run: home (its runs' files), cache (its build) and temp (its build's and
        its program's temporary files). None is shared with another backend or another run (DH-3)."""
        home = os.path.join(rundir, backend)
        cache = os.path.join(home, "cache")
        tmp = os.path.join(tmproot, backend)
        for d in (home, cache, tmp):
            os.makedirs(d, exist_ok=True)
        return home, cache, tmp

    @staticmethod
    def env(tmp):
        # NO_COLOR: with FORCE_COLOR set, CPython colours the line that UNREAD_LINE is held against
        env = dict(os.environ, PYTHONHASHSEED="0", PYTHONUTF8="1", NO_COLOR="1")
        if tmp:
            env.update({"TMP": tmp, "TEMP": tmp, "TMPDIR": tmp})
        return env

    # ------------------------------------------------ building and running
    # Every path a compiler or a compiled program sees is relative and ASCII, with the working directory set: with a
    # work folder named ØRLǪG, the C runtime's fopen on the narrow argv and the GNU linker both failed (red team E11).
    # The one exception is the program's own path, given to the system to start it: absolute, because POSIX resolves a
    # relative program path against the child's folder and Windows against ours.
    def build(self, backend, src, home=None, cache=None, tmp=None):
        """(command, how, key). A compiled program is keyed by its source, its flags and the compiler's
        version line, and kept with a record of the toolchain that built it and its own sha256; a cache entry whose
        record is missing or does not match is built again, never run (the reporting pass's finding 7). The command's
        paths are relative to home, the folder the program runs in; the build happens in a fresh folder inside tmp."""
        home = home or self.workdir
        cache = cache or os.path.join(home, "cache")
        os.makedirs(cache, exist_ok=True)
        ext = {"python": ".py", "c99": ".c", "rust": ".rs"}[backend]
        # the key holds the C library the link names (after the source: see C_LIBS); on Windows there is none
        flags = {"python": [], "c99": self.c_flags + C_LIBS, "rust": RS_FLAGS}[backend]
        tool = toolchain(backend)
        key = sha((src + "\0" + " ".join(flags) + ("\0" + tool if tool else "")).encode("utf-8"))[:24]
        name = "%s-%s" % (backend, key)
        srcpath = os.path.join(cache, name + ext)
        how = None
        if not os.path.exists(srcpath):
            publish(srcpath, src.encode("utf-8"))
        elif backend == "python":
            with open(srcpath, "rb") as fh:
                found = fh.read()
            if found != src.encode("utf-8"):            # the file runs as it is found: it must be this source
                # written again with the file closed (Windows refuses a rename onto an open file, and publish then
                # keeps the copy already there), and read back: a source that is not this law's never runs
                publish(srcpath, src.encode("utf-8"))
                with open(srcpath, "rb") as fh:
                    if fh.read() != src.encode("utf-8"):
                        raise RuntimeError("the cached source %s is not this law's source and could not be written "
                                           "again" % os.path.basename(srcpath))
                how = "rewritten (the cached source was not this source)"
        if backend == "python":
            return [sys.executable, "-I", "-B", os.path.relpath(srcpath, home)], how or "interpreted", key
        exe_abs, rec_abs = os.path.join(cache, name + ".exe"), os.path.join(cache, name + ".exe.record")
        exe_rel = os.path.relpath(exe_abs, home)
        if os.path.exists(exe_abs):
            try:
                with open(rec_abs, "rb") as fh:
                    rec = json.loads(fh.read().decode("utf-8"))
                if rec.get("toolchain") == tool and rec.get("exe_sha256") == file_sha(exe_abs):
                    if os.access(exe_abs, os.X_OK):
                        return [exe_rel], "cached", key
                    # POSIX: published by a build before its execute bit was kept (X_OK on Windows asks only that the
                    # file exist); built again, and published with its bit
                    how = "built again (the cached program had no execute bit)"
            except (OSError, ValueError, AttributeError):
                pass
            how = how or "built again (the cached program's record was missing or did not match)"
        if tool == "unavailable":
            raise OSError("%s: no compiler answers --version on PATH" % backend)
        if backend == "c99":
            cmd = ["clang"] + self.c_flags + [name + ext, "-o", name + ".exe"] + C_LIBS
        else:
            cmd = ["rustc"] + flags + [name + ext, "-o", name + ".exe"]
        # Build in a fresh directory inside this backend's temp folder for this run (under the system temp folder)
        # and copy the program back: rustc writes linker temporaries beside its output, and the GNU linker cannot open
        # a non-ASCII path (red team E11). The system temp path may be one, by the account's name: see ascii_path.
        btmp = tempfile.mkdtemp(prefix="orlog-build-", dir=tmp)
        try:
            # from the source in memory, never a cache file
            with open(os.path.join(btmp, name + ext), "wb") as fh:
                fh.write(src.encode("utf-8"))
            try:                            # the compiler has the wall clock that its program has
                r = clocked(cmd, self.timeout, cwd=btmp, env=self.env(tmp))
            except subprocess.TimeoutExpired:
                raise RuntimeError("%s build stopped after %d s (a wall clock: host-dependent)" % (
                    backend, self.timeout)) from None
            built = os.path.join(btmp, name + ".exe")
            if r.returncode != 0 or not os.path.exists(built):
                raise RuntimeError("%s build failed:\n%s%s" % (
                    backend, (r.stdout + r.stderr)[-4000:], "" if btmp.isascii() else
                    "\n(the temporary folder's path is not ASCII, and a linker may not open it: set TMP to one that is)"))
            with open(built, "rb") as fh:
                program = fh.read()
            mode = stat.S_IMODE(os.stat(built).st_mode)
            # the mode alone: the program runs from the cache, never from this temp folder, which may run nothing
            if not mode & stat.S_IXUSR:             # POSIX: a umask without the owner's execute bit
                raise RuntimeError("%s: the compiler made %s with no execute bit for its owner (mode %o: the umask)"
                                   % (backend, name + ".exe", mode))
            # with the mode the compiler gave it, which follows the umask
            publish(exe_abs, program, mode)
            if not os.access(exe_abs, os.X_OK):     # POSIX: a rename refused kept a copy without the bit
                raise RuntimeError("%s: the program in place, %s, cannot be executed (a rename refused kept a copy "
                                   "without its bit, or the cache folder runs nothing)"
                                   % (backend, os.path.basename(exe_abs)))
            record = {"toolchain": tool, "exe_sha256": sha(program)}
            publish(rec_abs, json.dumps(record, sort_keys=True).encode("ascii"))
        finally:
            shutil.rmtree(btmp, ignore_errors=True)
        return [exe_rel], how or "built", key

    def run(self, cmd, tag, trace=False, cwd=None, tmp=None, read_trace=True):
        """Run one backend program. Its files live in cwd, the backend's own folder in a run folder an arbitration
        makes fresh for itself: a verdict must depend on nothing but its own runs (in a shared folder, concurrent runs
        read each other's files). The command's paths are relative to cwd; tmp is its temp folder."""
        cwd = cwd or self.workdir
        names = (tag + ".out", tag + ".receipt", tag + ".trace")
        out, rec, trc = (os.path.join(cwd, n) for n in names)
        for p in (out, rec, trc):
            if os.path.exists(p):
                os.remove(p)
        env = self.env(tmp)
        if cmd[0] == sys.executable:        # the script path is relative to cwd
            args = cmd + list(names[:2]) + ([names[2]] if trace else [])
        else:
            # absolute: POSIX resolves a relative program path against the child's folder, Windows against ours
            prog = os.path.abspath(os.path.join(cwd, cmd[0]))
            args = [prog] + cmd[1:] + list(names[:2]) + ([names[2]] if trace else [])
        # POSIX: a start can be refused because the program is open for writing somewhere (ETXTBSY). One start in a
        # race of 48 on Linux was refused so. The likely cause, argued: a child that another thread forked while
        # publish held the file open for writing keeps that descriptor until it closes it or execs (Go's issue
        # 22315). The file in place is whole, since publish renames it there after closing it, so the start is tried
        # again, START_TRIES times at most (about 1.9 s of pauses in all). busy_starts counts the starts tried again.
        for attempt in range(1, START_TRIES + 1):
            try:
                r = subprocess.run(args, capture_output=True, env=env, cwd=cwd, timeout=self.timeout)
                break
            except subprocess.TimeoutExpired:   # a wall-clock backstop, reported as the host's stop, never a dissent
                return {"exit": None, "stopped": "timeout after %d s (a wall clock: host-dependent)" % self.timeout,
                        "stderr": "", "out": None, "receipt": None, "trace": None}
            except OSError as e:
                if e.errno == getattr(errno, "ETXTBSY", None) and attempt < START_TRIES:
                    self.busy_starts += 1
                    time.sleep(0.01 * attempt)
                    continue
                # built, and the host does not start it: it computed nothing
                return {"exit": None, "stopped": "the program was built and the host did not start it (%s: %s)" % (
                    type(e).__name__, e.strerror), "stderr": "", "out": None, "receipt": None, "trace": None}
        res = {"exit": r.returncode, "stderr": r.stderr.decode("utf-8", "replace")[-2000:]}
        res["out"] = open(out, "rb").read() if os.path.exists(out) else None
        # a program opens its receipt's file before it runs: one that dies in its run leaves it empty, and wrote none
        res["receipt"] = (open(rec, "rb").read() or None) if os.path.exists(rec) else None
        res["trace"] = (open(trc, "rb").read().decode().splitlines() if trace and read_trace and os.path.exists(trc)
                        else None)
        return res

    def verify_chains(self, comp, rundir, results, homes, run_id):
        """src/verify_chain.py, run as a process of its own over every backend run that left a receipt: it recomputes
        each event-chain head from the trace's bytes and compares it with the receipt. Its lines are kept as printed;
        the court binds each receipt to them (DH-2, DH-3). The arbiter decides nothing from them. A verifier that the
        host did not start, that ran past the wall clock, or that ended without a line for every receipt, found nothing
        broken and nothing whole: that is the host's stop, told in chain["stopped"]."""
        args, receipts = [], {}
        for b in self.backends:
            r = results.get(b) or {}
            if r.get("receipt") is None:
                continue
            receipts[b] = {"backend": b, "run": run_id, "receipt": r["receipt"].decode("latin-1")}
            home = homes[b][0]
            args += [b] + [os.path.relpath(os.path.join(home, "%s-%s%s" % (RUN_TAG, b, ext)), rundir)
                           for ext in (".trace", ".receipt")]
        chain = {"run": run_id, "receipts": receipts, "verifier": [], "verifier_exit": None}
        if receipts:
            try:
                p = subprocess.run([sys.executable, "-I", "-B", VERIFY_PY, comp.law_seal, run_id] + args,
                                   capture_output=True, cwd=rundir, env=self.env(None), timeout=self.timeout)
                chain["verifier"] = p.stdout.decode("ascii", "replace").splitlines()
                chain["verifier_exit"] = p.returncode
                if len(chain["verifier"]) != len(receipts):
                    chain["stopped"] = "the chain verifier ended (exit %s) with %d lines for %d receipts" % (
                        p.returncode, len(chain["verifier"]), len(receipts))
            except subprocess.TimeoutExpired:
                chain["stopped"] = "the chain verifier ran past %d s (a wall clock: host-dependent)" % self.timeout
            except OSError as e:                # no memory for one more process, say
                chain["stopped"] = "the chain verifier was not started by the host (%s: %s)" % (
                    type(e).__name__, e.strerror)
        return chain

    # ------------------------------------------------ the arbitration
    def arbitrate(self, raw, name="program"):
        comp = compile_bytes(raw)
        w = {"name": name, "compiled": comp.ok}
        if not comp.ok:
            w["seals"] = {"raw": comp.raw_seal}
            w["refusal"] = {"code": comp.error.code, "line": comp.error.line, "message": comp.error.msg}
            w["door"] = comp.canon.events
            return comp, w, None
        who = "reference"
        try:
            ref = self.reference(comp)
            who = "arbiter"                     # which holds every output beside the reference's
            return self.compared(comp, w, ref)
        except (HostStop, MemoryError) as e:    # the host's budget or its memory, not a verdict: nothing is held
            why = str(e) if isinstance(e, HostStop) else "STOPPED-BY-HOST: the %s ran out of memory" % who
            w.update({"stopped": [who], "build_failed": [], "agreeing": [], "dissenting": [],
                      "dissent_kind": "STOPPED-BY-HOST", "backends": {}, "mismatch_notes": [
                          {"backend": who, "kind": "STOPPED-BY-HOST", "detail": why}],
                      "seals": {"raw": comp.raw_seal, "text": comp.text_seal, "law": comp.law_seal,
                                "law_words": comp.seal_words}})
            return comp, w, None

    def compared(self, comp, w, ref):
        """The backends built, run and compared with the reference's run."""
        low = Lowered(comp)
        results = {}
        # Every run of this arbitration lives in a folder of its own, removed at the end: the verdict depends on its
        # own runs and nothing else in the work folder (concurrent arbitrations in one folder had read each other's
        # files, giving false dissents: the use-case review's race probe, 2026-10-25).
        # Inside it each backend has a folder, a cache and a temp folder of its own (DH-3), and every run writes its
        # trace, from which the stand-alone verifier recomputes the chain's head.
        rundir = tempfile.mkdtemp(prefix="arb-", dir=self.workdir)
        run_id = self.run_id(comp.law_seal)
        self.runs += 1
        tmproot = ascii_path(tempfile.mkdtemp(prefix="orlog-run-"))
        homes = {}
        try:
            for b in self.backends:
                src = self.mutate(b, generate(b, low))
                home, cache, tmp = homes[b] = self.dirs(rundir, tmproot, b)
                try:
                    cmd, how, key = self.build(b, src, home, cache, tmp)
                except (RuntimeError, OSError) as e:    # OSError: the compiler is not there at all
                    results[b] = {"build": "FAILED", "error": "%s: %s" % (type(e).__name__, e)}
                    continue
                # the files' names are the arbiter's own: a law file's name is its author's, and may be neither
                # ASCII nor short enough for a C program's argv (E11 again: ørlǫg.orl had read as a dissent)
                r = self.run(cmd, "%s-%s" % (RUN_TAG, b), trace=True, cwd=home, tmp=tmp, read_trace=False)
                r.update({"build": how, "source_sha256": sha(src.encode("utf-8")), "cmd": cmd,
                          "toolchain": toolchain(b)})
                if out_of_memory(b, r):
                    r["stopped"] = "the program got no memory from the host (exit %d)" % r["exit"]
                results[b] = r
            chain = self.verify_chains(comp, rundir, results, homes, run_id)
            ref_core = receipt_core(ref.receipt(), "reference")
            agree, dissent = [], []
            failed = [b for b in self.backends if results.get(b, {}).get("build") == "FAILED"]
            stopped = [b for b in self.backends if results.get(b, {}).get("stopped")]
            built = [b for b in self.backends if b not in failed and b not in stopped]
            fpenv = {b: fpenv_bits(results[b]) for b in built}
            fpenv = {b: bits for b, bits in fpenv.items() if bits}
            built = [b for b in built if b not in fpenv]
            for b in built:
                r = results[b]
                ok = (r.get("receipt") is not None and ref_core is not None and receipt_core(r["receipt"], b) == ref_core
                      and r.get("out") == bytes(ref.out) and r.get("exit") == 0)
                (agree if ok else dissent).append(b)
            notes = [{"backend": b, "kind": "BUILD-FAILED", "detail": results[b]["error"][-600:]} for b in failed]
            notes += [{"backend": b, "kind": "STOPPED-BY-HOST", "detail": results[b]["stopped"]} for b in stopped]
            notes += [{"backend": b, "kind": "FPENV-BROKEN", "bits": fpenv[b],
                       "detail": "the program refused the floating-point state at its entry (%s): it computed "
                                 "nothing and wrote no receipt" % " ".join(fpenv[b])}
                      for b in self.backends if b in fpenv]
            if chain.get("stopped"):        # no receipt is bound to its trace, so the run is not whole
                stopped.append("chain verifier")
                notes.append({"backend": "chain verifier", "kind": "STOPPED-BY-HOST", "detail": chain["stopped"]})
            if dissent:
                # on the run the verdict was read from: run again, a program may differ elsewhere, or not at all
                seen = Followed({b: os.path.join(homes[b][0], "%s-%s.trace" % (RUN_TAG, b)) for b in dissent})
                try:
                    self.reference(comp, trace=seen)
                    seen.end()
                except MemoryError:         # the dissent stands, wherever it is
                    seen.broken_off()
                finally:
                    seen.close()
                for b in dissent:
                    try:
                        notes.append(self.localize(comp, b, ref, results[b], seen.at[b]))
                    except MemoryError:     # here too
                        notes.append({"backend": b, "kind": "DIVERGENCE", "first_divergent_event": None, "detail":
                                      "the place is not known: the arbiter ran out of memory when it wrote it down"})
        finally:
            shutil.rmtree(rundir, ignore_errors=True)
            shutil.rmtree(tmproot, ignore_errors=True)
        # The kind is read over the backends that built. A failed build is reported in build_failed, never counted
        # as a dissent, and never as agreement either: the court holds no claim while one is missing (red team E8;
        # the documentation prosecution's F2, which found failed builds still listed as dissenting).
        # A backend the host stopped (its wall clock, its memory) is likewise neither a dissent nor an agreement, and so
        # is one that refused the floating-point state at its entry (FPENV-BROKEN, DH-4).
        if dissent:
            kind = ("REFERENCE-DISSENT" if len(dissent) == len(built) and len(built) >= 2 and self._agree_among(
                {b: results[b] for b in dissent}) else "BACKEND-DISSENT")
        elif stopped:
            kind = "STOPPED-BY-HOST"
        elif fpenv:
            kind = "FPENV-BROKEN"
        elif failed:
            kind = "BUILD-FAILED"
        else:
            kind = "NONE"
        w["build_failed"] = failed
        w["stopped"] = stopped
        w["fpenv_broken"] = [b for b in self.backends if b in fpenv]
        w.update({
            "seals": {"raw": comp.raw_seal, "text": comp.text_seal, "law": comp.law_seal, "law_words": comp.seal_words},
            "door": [e for e in comp.canon.events],
            "literal_notes": comp.an.notes,
            "reference": {"status": ref.status, "output_sha256": sha(bytes(ref.out)), "events": ref.events,
                          "trace_head": ref.head.hex(), "ops": ref.ops,
                          "receipt_core_sha256": sha(ref_core) if ref_core is not None else None},
            "backends": {b: self._summary(b, r) for b, r in results.items()},
            "agreeing": sorted(agree), "dissenting": sorted(dissent), "dissent_kind": kind,
            "mismatch_notes": notes,
            "chain": chain,
            "authority": "the reference interpreter, by declaration (not proven; not a vote)",
            "final_output_sha256": sha(bytes(ref.out)),
        })
        return comp, w, ref

    def reference(self, comp, trace=None):
        """trace: None, or what takes each trace line as it comes (its append)."""
        it = Interp(comp.prog, comp.an, comp.law_seal, comp.text_seal, budget=self.ops_budget)
        it.trace = trace
        if self.reference_patch:
            with self.reference_patch():
                return it.run()
        return it.run()

    def _agree_among(self, rs):
        """Backends (by name) agree with each other by the conditions they agree with the reference by, exit status 0
        included."""
        cores = [receipt_core(r.get("receipt"), b) for b, r in rs.items()]
        outs = [r.get("out") for r in rs.values()]
        return (cores[0] is not None and all(x == cores[0] for x in cores) and all(o == outs[0] for o in outs)
                and all(r.get("exit") == 0 for r in rs.values()))

    def _summary(self, backend, r):
        """For display. The receipt's hash is of its core, as the reference's is, so the two compare: None when the
        receipt is missing or its frame is wrong (the reporting pass's finding 16, where a CR LF dissent's summary had
        equalled an agreeing run's in every field)."""
        if r.get("build") == "FAILED":
            return {"build": "FAILED"}
        rec = parse_receipt(r["receipt"]) if r.get("receipt") else []
        get = lambda k: next((l.split(" ", 1)[1] for l in rec if l.startswith(k + " ")), None)
        core = receipt_core(r.get("receipt"), backend)
        return {"build": r["build"], "toolchain": r.get("toolchain", ""), "source_sha256": r["source_sha256"],
                "exit": r["exit"], "status": get("status"),
                "output_sha256": sha(r["out"]) if r.get("out") is not None else None,
                "events": get("events"), "trace_head": get("trace-head"), "ops": get("ops"),
                "receipt_core_sha256": sha(core) if core is not None else None}

    def localize(self, comp, backend, ref, run, at):
        """The first event where the backend's trace and the reference's part (at: see Followed), decoded, plus the
        first output byte."""
        labels = {str(c.id): "§" + c.label for c in comp.prog.clauses}
        note = {"backend": backend, "kind": "DIVERGENCE"}
        if run.get("exit") != 0:            # how the program ended, beside where its trace does
            said = [x for x in (run.get("stderr") or "").splitlines() if x.strip() and not x.startswith("note: ")]
            note["exit"], note["stderr"] = run.get("exit"), said[-1][:300] if said else ""
        if isinstance(at, int):
            note["first_divergent_event"] = None
            note["detail"] = ("the place is not known: the reference ran out of memory when it ran again to find it. "
                              "The first %d events are equal" % at)
        elif at is None:
            note["first_divergent_event"] = None
            core = receipt_core(run.get("receipt"), backend)
            if run.get("exit") != 0:
                where = "its exit status"
            elif run.get("out") is None:
                where = "its output file is missing"
            elif run["out"] != bytes(ref.out):
                where = "its output file"
            elif run.get("receipt") is None:
                where = "its receipt is missing"
            elif core is None:
                where = ("its receipt's frame (a CR, a missing final LF, or a backend line missing, added or of "
                         "another name)")
            else:
                where = "its receipt's core"
            note["detail"] = "traces equal; the difference is outside the event chain: %s (exit %s)" % (
                where, run.get("exit"))
        else:
            event, a, b = at
            a = a.split(" ") if a is not None else None
            # an event is a whole line of five fields: a program that died leaves its last line cut anywhere
            got = b[:-1].decode("ascii", "replace").split(" ") if b.endswith(b"\n") and b.count(b" ") == 4 else None
            note["first_divergent_event"] = event
            src = a or got
            note["clause"] = labels.get(src[2], "?") if src else "?"
            note["event_kind"] = src[1] if src else "?"
            note["reference_payload"] = a[3] if a else "(no event: the reference stopped)"
            note["backend_payload"] = got[3] if got else (
                "(no whole event: the backend's trace is cut here, or holds a line that is no event)" if b else
                "(no event: the backend stopped)")
            if a and got:                       # equal payloads, side by side, say nothing: name what differs
                note["differs"] = [f for f, x, y in zip(TRACE_FIELDS, a, got) if x != y]
                if a[1:3] != got[1:3]:
                    note["backend_event_kind"], note["backend_clause"] = got[1], labels.get(got[2], "?")
            elif not got and run.get("exit") != 0:
                note["detail"] = ("the program failed (exit %s) and its trace has no whole event here: what it had not "
                                  "yet written out is lost, so it may have failed later than this event"
                                  % run.get("exit"))
        ro, bo = bytes(ref.out), run.get("out") or b""
        off = next((i for i in range(min(len(ro), len(bo))) if ro[i] != bo[i]), None)
        if off is None and len(ro) != len(bo):
            off = min(len(ro), len(bo))
        note["first_output_byte_differing"] = off
        note["replacement"] = "the reference's bytes are kept (declared authority); this backend's run is quarantined"
        return note


def nothing_compared(w):
    """Why no program was compared with the reference in this witness's data; None where at least one was."""
    if not w["compiled"]:
        return "nothing was compared: the text was refused when compiling (%s), so nothing was run" % w["refusal"]["code"]
    if w["agreeing"] or w["dissenting"]:
        return None
    if w["stopped"][:1] == ["arbiter"]:
        return "no comparison is held: the host stopped the arbiter, and what it had found by then is not kept"
    if "reference" not in w:
        return "nothing was compared: the host stopped the %s before that" % w["stopped"][0]
    return "nothing was compared: no backend's run was there to compare: each failed to build, was stopped by the host " \
           "or refused its floating-point state"


def scope_for(w):
    why = nothing_compared(w)
    return {
        "certifies": [why] if why else [
            "the receipt and the output of each backend named under agreeing are the reference's, byte for byte, but for "
            "the receipt's line that names the backend, on this host, in this run; one named under dissenting differed "
            "there, left one of the two out, named another backend in its receipt, or ended with another status than 0"],
        "does_not_certify": ["that the law means what its author intended", "that any claim is true",
                             "that the reference interpreter is correct (its authority is declared)",
                             "agreement on any other host, compiler, or version",
                             "anything about programs or inputs not run"],
        "unmeasured": ["cross-host identity", "cross-compiler identity beyond the named toolchains"],
    }


FORBIDDEN = ["the program is correct", "the claims are true", "the backends are bug-free",
             "agreement implies correctness", "this result holds on another machine"]


def witness_artifact(w, extra_provenance=None):
    """Executable epistemics' five fields; a verdict-shaped key anywhere in data is refused."""
    def scan(node, path="data"):
        if isinstance(node, dict):
            for k, v in node.items():
                if str(k).lower() in VERDICT_KEYS:
                    raise ValueError("verdict-shaped field %s.%s refused" % (path, k))
                scan(v, "%s.%s" % (path, k))
        elif isinstance(node, list):
            for i, v in enumerate(node):
                scan(v, "%s[%d]" % (path, i))
    scan(w)
    # a program's last word on stderr may name its thread or its folder, another one in every run: it is printed, and
    # left out here, so that one arbitration gives one witness's bytes (DHF-2)
    if "mismatch_notes" in w:
        w = dict(w, mismatch_notes=[{k: v for k, v in n.items() if k != "stderr"} for n in w["mismatch_notes"]])
    src = {}
    for fn in sorted(os.listdir(HERE)):
        if fn.endswith(".py"):
            src[fn] = file_sha(os.path.join(HERE, fn))
    for p in (C_RT, RS_RT):
        if os.path.exists(p):
            src[os.path.relpath(p, ROOT).replace("\\", "/")] = file_sha(p)
    prov = {"orlog_sources_sha256": src, "toolchains": toolchains(), "host": platform.platform(),
            "pythonhashseed": os.environ.get("PYTHONHASHSEED")}
    if extra_provenance:
        prov.update(extra_provenance)
    art = {"data": w, "provenance": prov, "claim_class": "orlog_nothing_compared" if nothing_compared(w) else
           "orlog_cross_backend_agreement_only",
           "validity_scope": scope_for(w), "forbidden_interpretations": FORBIDDEN}
    art["chain_hash"] = sha(json.dumps(art, sort_keys=True, ensure_ascii=True).encode())
    return art

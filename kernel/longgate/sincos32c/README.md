# The long gate of sincos32c

The folder `kernel/coq/sincos32c` proves SINCOS32_CR_OF_CLEAR: the finite check CRQ_CLEAR implies SINCOS32_CR, the
statement that the kernel crq rounds the sine and cosine of 2 pi x correctly at every finite binary32 input. CI gates
that implication. CRQ_CLEAR itself comes down to a finite computation over about 1.7 x 10^8 numerators, by a theorem in
`CRQ_Narrow.v`. That is too long for a run on every push, so it is checked here, by a long gate outside `kernel/coq`
(ruling CR-L4 (a)): the slices that prove it are not stored, but generated, and the list of what the generator must
print lands with it. The assembly's last theorem puts the two together: `SINCOS32_CR_proved : SINCOS32_CR`, the
statement of `kernel/coq/sincos32c/SINCOS32_CR_Statement.v` with no condition.

## What is in this folder

| File | What it is |
|---|---|
| `mk_slices.py` | the generator, `mk_slices.py TREE OUT`: reads `sincos32c/CRQ_Consts.v` of TREE and writes, into OUT (`make_tree.py` gives the same folder for both), 160 slice files and the assembly `CRQ_Slices.v` (folder `sincos32c_clear/`, logical path `MKF.sincos32c_clear`) and three lists |
| `SLICES-SHA256.txt` | the sha256 of the generator's 161 outputs (sha256 of the list: e8ffbf7dd399895cd3a8e03b2be2ec230ae9a4b9bf590f9c0444fcc8bfff13e3) |
| `CRQ_NDefs.v`, `CRQ_Check.v`, `CRQ_Narrow.v` | the three files of `sincos32c_clear/` written by hand: the checks a slice runs and the theorem that the slices' five families give CRQ_CLEAR |
| `FILES.txt` | the 19 sources in compile order: 16 files of `kernel/coq/sincos32c` and the 3 above |
| `make_tree.py` | builds the long gate's tree from this repository and checks the generator's outputs against the list |
| `lg_in.sh` | the runner, inside the container: compiles the 19 files, the 160 slices (several at a time) and the assembly, then a probe and a canary (below), each step printed |
| `lg_part.sh` | the runner of one of the 20 parts of a split run, as `.github/workflows/longgate-sincos32c.yml` starts it |
| `check_split.py` | the verdict over the consoles of a split run |

## How it is run

1. `python3 -B kernel/longgate/sincos32c/make_tree.py . TREE` (any folder TREE that does not exist, outside this
   repository: `tools/check_manifests.py` fails on files left in it). Its last line is `LONG GATE TREE MADE: ...` only
   when the 161 outputs equal the list.
2. In an image with Coq 8.20.1 and Flocq 4.2.1 (`ci/mathkernel/Dockerfile` builds CI's; the authors' has no recipe in
   this tree), with TREE mounted at `/work`, writable, `--network none`: `sh /work/lg_in.sh /work 3`. The assembly's
   output ends with `Print Assumptions SINCOS32_CR_proved`, which must name the tier's four axioms
   (`kernel/coq/gate/expected-pa-flocq4.txt`) and nothing else. The probe checks that the type of `CRQ_CLEAR_proved` is,
   as a term, the constant `CRQ_CLEAR` of `sincos32c/CRQ_Clear.v`, that the type of `SINCOS32_CR_proved` is the constant
   `SINCOS32_CR` of `sincos32c/SINCOS32_CR_Statement.v`, and that a twin of the second against `True` fails. The canary
   checks that a slice's check closed by the virtual machine is accepted when it says `= true` and refused when it says
   `= false`.
3. `lg_in.sh` gives no verdict: it ends with exit 0 whatever failed (2 only when the folder is missing), and the
   checker its header names, `check_lg.py`, is not in this tree. Start it by its full path, as above (by a relative
   one it may find no slice), keep what it prints in a file, here `console.txt`, and ask:

       grep -c "^coqc .* exit 0 " console.txt      # must print 20: the 19 files and the assembly
       grep -c "^slice .* exit 0 " console.txt     # must print 160
       grep -E " exit [1-9]|^(coqc|slice) .* (timeout|absent|kept)|^lg-skip" console.txt

   The last must print two lines and no more, `probe LG2_ProbeNeg exit 1` and `canary false exit 1`: Coq has to
   refuse those two, and another number shows nothing about them (124: the time limit; 137: a kill). The axioms are
   read as step 2 says.

## Where and how often CRQ_CLEAR was checked

Three times, and it held each time: compiled on the authors' host; rechecked there by `coqchk`, run without Coq's
virtual machine (DECLARED, `BOUNDARIES.md` row B001); and compiled on GitHub's runners. No run on a push or a pull
request checks it. In these three runs the assembly still ended with `CRQ_CLEAR_proved`. The present one, which adds
`SINCOS32_CR_proved` and leaves the 160 slices as they were, was compiled on the authors' host on 2026-12-29.

<details>
<summary>The three checks, and the present assembly (MEASURED)</summary>

- lg2-long-1, on the authors' host, on 2026-11-29 from 14:28:56Z, in the authors' own image, three slices at a time:
  every one of the 19 files, the 160 slices and the assembly compiled once with exit 0; `Print Assumptions
  CRQ_CLEAR_proved` gave the tier's four axioms and nothing else; the canary as above, and the probe of that day, which
  read the type of `CRQ_CLEAR_proved` only. Wall time about 3.1 hours. Console sha256
  08075a9408e4616f2c8efdf2fb03b2a2f6b67a53bfbe8c84d253302ba6dd6f0e (kept outside this repository: it holds the host's
  record). The verdict of its checker, `check_lg.py` (not in this tree): 14 of 14 rows. 185 of the 186 files of that
  run's tree had the sha256 of those that `make_tree.py` built from this repository (compared on 2026-12-07, before the
  assembly's present form); the other is `recheck_in.sh`, the later recheck's script (not in this tree).
- a1-strict-1, on the same host, 2026-12-07 to 2026-12-09 (UTC): `coqchk` over all 180 modules compiled from that tree,
  each with exit 0 and no timeout (REPORTED: the verdict's file gives neither the number nor the exits). Verdict:
  "STRICT-SERIES PASS 5 of 5" (`kernel/records/sincos32c/a1-strict-1-VERDICT.txt`).
- hosted-1, on GitHub's runners in CI's image, on 2026-12-15: run 49503315928 of
  `.github/workflows/longgate-sincos32c.yml`, started by hand on main at dabd37fa, in 20 parts and an assembly. Verdict:
  "LONG GATE SPLIT HELD: 13 of 13 rows" (`kernel/records/sincos32c/hosted-1/verdict.txt`).
- the present assembly, on the authors' host, on 2026-12-29: the 19 files and `CRQ_Slices.v` compiled with exit 0 beside
  the 160 slices that lg2-long-1 had compiled, whose sources have this list's sha256; `Print Assumptions
  SINCOS32_CR_proved` gave the tier's four axioms and nothing else; probe and canary as above. Console sha256
  5bdf7c3fe69459ca27751da8eea1691eb3433a9b9659400d371a92a90cae54f9 (not in this tree). The whole gate has not run again
  since: that the slices compile is the older runs' result. The comment over the last theorem in `CRQ_Slices.v` says
  "with nothing left to assume": it means the condition CRQ_CLEAR, for the four axioms stay.

What this does not show: that the recheck by `coqchk` holds on a second host, or of the present assembly; that
`make_tree.py` catches a fault (no test plants one; for `check_split.py`, `tools/ci/tests/test_check_split.py` does);
anything on another host or image.

</details>

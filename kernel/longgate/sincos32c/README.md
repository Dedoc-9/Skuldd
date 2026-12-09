# The long gate of sincos32c

The folder `kernel/coq/sincos32c` proves SINCOS32_CR_OF_CLEAR: the finite check CRQ_CLEAR implies SINCOS32_CR, the
statement that the kernel crq rounds the sine and cosine of 2 pi x correctly at every binary32 input. CI gates that
implication. CRQ_CLEAR itself is a finite computation over about 1.7 x 10^8 numerators, too long for CI, so it is
checked here, by a long gate outside `kernel/coq` (ruling CR-L4 (a)): the slices that prove it are not stored, but
generated, and the list of what the generator must print lands with it.

## What is in this folder

| File | What it is |
|---|---|
| `mk_slices.py` | the generator: reads `sincos32c/CRQ_Consts.v` of a tree and writes, into that tree, 160 slice files and the assembly `CRQ_Slices.v` (folder `sincos32c_clear/`, logical path `MKF.sincos32c_clear`) and three lists |
| `SLICES-SHA256.txt` | the sha256 of the generator's 161 outputs (sha256 of the list: 951b6111807ef43d0fd6c3a3c0f19d31d619fd736c537ff930cfd70c2b0b9541) |
| `CRQ_NDefs.v`, `CRQ_Check.v`, `CRQ_Narrow.v` | the three files of `sincos32c_clear/` written by hand: the checks a slice runs and the theorem that the slices' five families give CRQ_CLEAR |
| `FILES.txt` | the 19 sources in compile order: 16 files of `kernel/coq/sincos32c` and the 3 above |
| `make_tree.py` | builds the long gate's tree from this repository and checks the generator's outputs against the list |
| `lg_in.sh` | the runner, inside the container: compiles the 19 files, the 160 slices (several at a time) and the assembly, then a probe and a canary (below), each step printed |

## How it is run

1. `python3 -B kernel/longgate/sincos32c/make_tree.py . TREE` (any folder TREE that does not exist). Its last line
   is `LONG GATE TREE MADE: ...` only when the 161 outputs equal the list.
2. In the pinned image (Coq 8.20.1, Flocq 4.2.1), with TREE mounted at `/work`, `--network none`:
   `sh /work/lg_in.sh /work 3`. The assembly's output ends with `Print Assumptions CRQ_CLEAR_proved`, which must
   name the tier's four axioms (`kernel/coq/gate/expected-pa-flocq4.txt`) and nothing else. The probe checks that the
   type of `CRQ_CLEAR_proved` is, as a term, the constant `CRQ_CLEAR` of `sincos32c/CRQ_Clear.v`, and that its twin
   against `True` fails. The canary checks that a slice's check closed by the virtual machine is accepted when it
   says `= true` and refused when it says `= false`.

## Where and how often CRQ_CLEAR was checked

<details>
<summary>The run of 2026-11-29 (MEASURED)</summary>

- One run, lg2-long-1, on 2026-11-29 from 14:28:56Z, in the pinned image, three slices at a time: every one of the
  19 files, the 160 slices and the assembly compiled once with exit 0; `Print Assumptions CRQ_CLEAR_proved` gave the
  tier's four axioms and nothing else; probe and canary as above. Wall time about 3.1 hours. Console sha256
  08075a9408e4616f2c8efdf2fb03b2a2f6b67a53bfbe8c84d253302ba6dd6f0e (kept outside this repository: it holds the
  host's record). Its checker's verdict: 14 of 14 rows.
- The tree of that run and the tree `make_tree.py` builds from this repository are the same, file for file: the 19
  sources, the three lists and the 161 outputs (185 files compared by sha256 on 2026-12-07).

What this does not show: that CRQ_CLEAR is what SINCOS32_CR needs (that is the proved implication, in CI); anything
on another host or image; that the virtual machine, which closes each slice's check, computes what Coq's kernel
would (the tier admits `vm_compute`; the slices' re-check by `coqchk` without the virtual machine is a separate run).
</details>

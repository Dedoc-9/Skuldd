<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Running the two emitters, `emit.py` and `emit2.py`

Both scripts are on freeze lists and keep their bytes, so what their own texts leave out stands here (2026-12-24). The
gates run only `emit.py coq -` and `emit2.py coq -`, which need nothing from this page.

Run the other modes in a copy outside this repository: `emit` makes a folder `gen/` beside the script, `corpus` a
folder `wd/`, and `tools/check_manifests.py` fails on files left in the tree. From the repository's top folder:

    S=../orl-run
    mkdir $S && cp kernel/coq/orl/emit.py kernel/coq/orl/emit2.py $S/ && cp -r orlog $S/O && cd $S
    python3 -B emit.py emit && python3 -B emit2.py emit
    clang -O2 -ffp-contract=off -fno-math-errno gen/sweep.c -o gen/sweep.exe
    clang -O2 -ffp-contract=off -fno-math-errno gen/sweep2.c -o gen/sweep2.exe
    python3 -B emit.py corpus && python3 -B emit2.py corpus
    python3 -B emit.py sweeps && python3 -B emit2.py sweep

On Linux add `-lm` at the end of both `clang` lines and keep the names with `.exe`.

- **`corpus` runs Ørlǫg's `orl.py` in the folder `O` beside the script.** Without that folder, or without the two
  programs, Python stops with a traceback. Ørlǫg's backends need clang and rustc on the path. The last line of a good
  run is `CORPUS AGREEMENT HELD`.
- **The hash in the last line of `sweeps` and `sweep` is that of the C text in `gen/`, not of the program that ran**,
  and a chunk that the log in `gen/` already holds is not run again. So a program built from an older text, or with
  other flags, is reported under the present text's name, and after a rebuild nothing runs at all. After every `emit`
  build again; after every build delete `gen/*.log`. `emit2.py sweep PROGRAM` names its log after the file name less
  four characters: give it with its `.exe`, or `plant_a1` and `plant_b2` share one log.
- **Compare the numbers of inputs that `sweeps` prints; it does not.** They must be 21390950393 for narrow, 2139095039
  for rsqrt32 and 2139095040 for sqrt32. `emit2.py sweep` checks its own, 3258020376.
- **One sweep at a time** (each starts twelve programs at once). Two together count chunks twice. After that, or when a
  program was stopped or the log was cut, delete the log: on every later run `sweeps` may say FAILED, end in a
  traceback or, when the cut fell in the digits after `n=`, say HELD with too few inputs.
- **`gen/sweep.exe sweep NAME LO HI` knows `narrow`, `sqrt32` and `rsqrt32` only.** Any other name, `hypot32` and
  `exp32` too, is swept as `rsqrt32` and printed under the name you gave. `hypot32` has no sweep; exp32's is
  `gen/sweep2.exe sweep LO HI`.

The same two scripts lie in `verdandi/mathkernel/F32/orl/`; `verdandi/mathkernel/F32/RUN.md` says how the stored
sweeps and corpus runs were made.

# Records of the ray line over F_7

Written by the assistant (Opus 5.5) on 2026-12-14 (UTC), under RL-6 (b). Version 2, for the tree with `Rayline7.v`
version 2 (sha256 fc1be35873cdaed4815590bdb28322dbdaae7e6280ff89131401a4a2f1d15f98): its gate and pilot consoles,
and the probe; an earlier version, for version 1 of `Rayline7.v`, is kept outside this tree. Every file here was
measured or copied, and none of
it is checked by Coq, except the probe and what the word theorem RL7_CODE proves (below); `wordcheck/WordCheck.v` holds
proofs of its own, and no record here shows a run of Coq on it. Each line gives the file, its sha256 and where it comes
from.

## What Coq checks and what it does not

RL7_CODE (`kernel/coq/rayline7w/`, PROVEN on no axiom) names the 120 words of `words/sweep-full-words-run1.txt` in
its statement's list CODE and proves that, of the numbers below 3^20, exactly those stand for tables on eight things
that pass the four-point test. So the word list is checked by Coq, as the statement defines a word's table. The rest
is measured only: the law's run, the sweep's run, the counts per number of things, the consoles. That the law and the
sweep compute the statement's definitions is ARGUED, not proved.

## Files

- `law/rayline7.orl`, sha256 edbcda4b80b5327275204e3093aa6237a30ce2fac8b7fd2c1854fc06badceabb: pioneer1 (the assistant,
  in a side session; its folder and the `runs/` paths below are not in this tree) `law/rayline7.orl`, the law-writer's
  output (row 1 below: written again byte for byte).
- `law/gen_law.py`, sha256 2b5e01592a61c8eb7d1cc12255877074ee724354a9ab29ef06e18c8824b43d87: pioneer1 `law/gen_law.py`,
  the law-writer.
- `law/model.py`, sha256 441d31f4ac29e36c12a420e8236b97786f5eea42719f5f5adcbedb7875a3c337: pioneer1 `law/model.py`, the
  model.
- `sweep/sweep.c`, sha256 17afa21ad0a552cb77b9fd76a6baca323c92ec7cd6d2f28c37afae1dadd6d355: pioneer1 `sweep/sweep.c`,
  the sweep of all 2^32 words.
- `words/sweep-full-words-run1.txt`, sha256 4af8dc095d8320396842a2f171d218f1c61b2eea4c15c13be96b4da0fc997dee: pioneer1
  `runs/sweep-full-words-run1.txt`, the sweep's 120 passing words.
- `wordcheck/WordCheck.v`, sha256 22ec56465450921b3fcbbd56ebb03fa1381cc0dd8e530d076414df3b1a971d05: pioneer1
  `wordcheck/WordCheck.v`.
- `consoles/s8-law-console-run3.txt`, sha256 36d253fbfe32f68212df8e66a8292427ef42556d346dbbb651bc91d883d8b701: from
  `runs/s8-law-console-run3.txt`.
- `consoles/s8-law-run3-law-run.txt`, sha256 1c79413c3876c5db81d356b30f192e1073951bead3430f3baf567c034dd83b0b: from
  `runs/s8-law-run3-law-run.txt`.
- `consoles/s8-law-run3-law-plant-z3-run.txt`, sha256 d97b0beff0829027048aa91103eb1bb2c640c4861b717eda5775e27f367bdb26:
  from `runs/s8-law-run3-law-plant-z3-run.txt`.
- `consoles/s8-law-run3-model-lines.txt`, sha256 0252d97aaf113099140b0a1e2b1bdf366151a96b23e5ae1dd01a694e440c2eaf: from
  `runs/s8-law-run3-model-lines.txt`.
- `consoles/s8-law-run3-law-plant-z3.orl`, sha256 aaf5f48bc58f24c9cac05e2cf7ad47b5bc060cff1014e68ceab7e8216aaba823: from
  `runs/s8-law-run3-law-plant-z3.orl`.
- `consoles/s12-g5-run1.txt`, sha256
  85a7f69d629058ed38e691347313b3ce68a80f55922f262eaeacabb8158ee34f: from `runs/s12-g5-run1.txt`,
  the three folder gates.
- `consoles/s12-pilot-run1.txt`, sha256
  a424da5b3d6e1e08b995a75c693bedf54ff457199bd08730932bfa11929d059e: from `runs/s12-pilot-run1.txt`,
  the pilot of RL-7 (a).
- `consoles/s12-features-run1.txt`, sha256
  94b178400550d073805a4574c0e3982b097bc399f6c466bda15782892c180106: from `runs/s12-features-run1.txt`,
  feature rows 3 and 4 and their plant.
- `probe/Probe7.v`, sha256
  d8f0383fe634605e25cacb5400ab9335e0a06000477d429b81d2786978a038f6: the probe: the five equalities.
- `probe/probe7b.sh`, sha256
  7f987047c2ef8556be3d18e8be54f0e88014bd06ac3e949c4868257ceaf6b857: its run script.
- `probe/Rayline7_ins_last.v`, sha256
  ff90d3798f965e1058248eaeeffb677a736ab3100314a45a45d2eff375a77df8: its plant (one step of `ins` changed).
- `probe/s12-probe-run3.txt`, sha256
  4be3cb5692cc11deb98c597bd2591aa1c626729701508a7ef5cce9f944a03acc: its console (PROBE7 HELD).
- `consoles/sweep-full-run1.txt`, sha256 a35c61190c9a4e7db85af039df7ea53a3e3a0401264472c6258764bbaa0527ef: from
  `../pioneer1/runs/sweep-full-run1.txt`.

## If you run these files again

Added on 2026-12-24. The files keep their bytes; these are the things that their own texts leave out or get wrong.

- `sweep/sweep.c`. From the repository's top folder, with nothing written into the tree:

      clang -std=c99 -O2 kernel/records/rayline7/sweep/sweep.c -o ../sweep.exe
      ../sweep.exe ../list.txt
      ../sweep.exe ../planted.txt 4294967296 plant

  The first says `passing 120`, its list is `words/sweep-full-words-run1.txt`, byte for byte; the second says 141.
  With `plant`, LIMIT must be given, and in plain digits. `sweep.exe OUT plant` reads the word as LIMIT 0: it plants
  nothing, tests nothing and ends with exit 0; `0x100000000` or `4,294,967,296` as LIMIT tests 0 or 4 words. A whole
  run says `SWEEP words 4294967296`.
  The program does not notice a write that failed (a full disk): look at the list, not at the exit code. When it
  cannot open OUT, it ends with exit 4 and prints nothing.
  Its check of the odometer reads the digits, not the table beside them that the test uses, so it does not see an
  error there: what tells a good run is that its list equals the recorded one.
- `law/model.py` with `PLANT=nof4`: the law's lines differ (the row of 5 points), but `audit` does not, though the
  file says that it must. It leaves its comparison with the F_4 coordinates out when the plant is on, and says HELD.
- `law/gen_law.py` plants only for `--plant z3`, two words, in lower case; that law has 129 clauses. For any other
  name it prints that name after PLANT and writes the law without a plant (128 clauses), and it drops options that
  it does not know, `--plant=z3` among them, without a word.

## Where the statement's two pioneer1 sources are found here

The header of `kernel/coq/rayline7w/RL7_CODE_Statement.v` names two files by their scratch paths in pioneer1's
folder and their sha256. In these records they are:

- pioneer1's `wordcheck/WordCheck.v` (sha256 22ec56465450921b3fcbbd56ebb03fa1381cc0dd8e530d076414df3b1a971d05) is
  `wordcheck/WordCheck.v` here, byte for byte. Its `trit`, `t2r` and `word_chi` were copied as text into the
  statement; it is not part of any gate.
- pioneer1's sweep list `runs/sweep-full-words-run1.txt` (sha256
  4af8dc095d8320396842a2f171d218f1c61b2eea4c15c13be96b4da0fc997dee) is `words/sweep-full-words-run1.txt` here, byte
  for byte. The statement's CODE was rendered from it.

## The law's run at Ørlǫg's commit d1cf4aa

The law ran again on a plain copy of this repository's `orlog/` as it then was (the language pinned at
d1cf4aa8ab5c81cb0fcf7679fa8b7268e2b861a6; the law first ran at 0748ada, and has not run again since the re-pins of
2026-12-25, 2026-12-28 and 2026-12-29, and the two of 2026-12-30; the first changed the arbiter's way of building and
starting programs, and tests; the next three change the compiler, the generators, the runtimes and the court too, and
the last one five documents only), by `tools/s8_law.py run3` in scratch,
one job on this host under a 5 GB memory cap (MEASURED, `consoles/s8-law-console-run3.txt`: `LAW8 HELD: 7 of 7`):

- the law-writer writes the recorded law again, byte for byte; the model prints its 128 lines;
- `python -B orl.py run rayline7.orl --backends python,c99,rust --workdir DIR --show`: law seal
  vabad-bumil-nakiz-nojup, reference COMPLETED, agree [c99,python,rust], dissent [] NONE;
- the law's 128 lines equal the model's, and its 120 words equal `words/sweep-full-words-run1.txt`;
- the planted law (one wrong table entry, six points) is REFUSED, its claim refuted (CLAIM-REFUTED).

Its cost at this commit, which the first run's commit did not have: each backend's run writes a trace, about 1.59 GB
here (REPORTED: no file here gives the size), and the arbiter verifies each; the run's job peaked at 3,891 MB of memory
and took about 217 s. An earlier run under a 3 GB cap was stopped at that cap (its console is kept in the builder's
scratch). It is one run, on one host. What it does not show: that the law's steps are the statement's definitions
(ARGUED).

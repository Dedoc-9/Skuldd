<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Records of the gated folders, added in Push A, Push B0, Push B2 and later

The gate and sweep records of the eight gated folders that Push A adds (`sincos32n`, `exp32a`, `floor32`, `ceil32`,
`rti32`, `order32`, `bits32` and `fclink`), kept under the owner's ruling S280-12 (a) of 2026-11-22 (adopted by their
representation). Every record is listed below by name and sha256, red runs included and named as red. A record that
holds no detail of the authors' host is in this tree, byte for byte as it ran, under `kernel/records/<folder>/`. A
record that holds one is not in this tree and is cited here by its sha256 only: every gate console and every monitor
of the guard holds the host's memory figures (and most of them a local path), so no gate console of those eight
folders is in this tree. Written by the assistant on 2026-11-22 with Push A's batch; the section on
`kernel/records/ib32/`, the integer-bit caller's sweep record of ruling IB-1 (a), was added with Push B0 on
2026-11-28. The section on `kernel/records/dxsqrt32/`, the records of the folder `dxsqrt32` that Push B2
adds, was added on 2026-12-01; its two consoles ran with the guard's host lines written to a separate file, so they
hold no detail of the authors' host and are in this tree (ruling NP-14 (a) of 2026-11-30). The section on
`kernel/records/sqrt32cr/`, the gate record of the folder `sqrt32cr`, was added on 2026-12-05; its console ran the
same way and is in this tree (ruling LS-5 (a) of 2026-12-05). The section on `kernel/records/sincos32c/`, the gate
record of the folder `sincos32c`, was added on 2026-12-07; its console ran the same way and is in this tree. The
verdict of its strict series, which holds no detail of the host, was added beside it on 2026-12-09. The section on
`kernel/records/sincos32c/hosted-1/`, the record of the hosted long gate's first run, was added on 2026-12-15
(ruling RH-1 (a), adopted by the owner's representation); that run is the one record below that did not run on the
authors' host. The ray line's records are not listed here: `kernel/records/rayline7/README.md` lists them. `THEOREMS.md`
says where the other folders' consoles are.

How to read an entry: the file (a path of this tree, or the record's name and "not in this tree"), its sha256, what it
shows and what it does not show. Every run below but the hosted long gate's (its section says where it ran) ran once, on
the authors' one x86-64 Windows host, by the authors and their agents (all of one model family): the gates in a
container, the sweeps natively. Every gate console below names the pinned image (sha256:e5d68b0139b5...) but the six of
`sincos32n` and `exp32a` made on 2026-11-18, which name no image, and the consoles of `dxsqrt32`, `sqrt32cr` and
`sincos32c` kept in this tree, whose image line went with the guard's host lines to the separate file. A gate verdict
shows what `THEOREMS.md` says a gate shows, about the Coq model its statement names; it shows nothing about a compiler,
a processor or another host. A sweep shows the outputs of the programs it built on that host, with that compiler and
those flags.

To check a file of this tree against its entry, compute its sha256. A record cited by sha256 alone cannot be checked
from this tree. Not listed: the proof development compiles, the plant refutation runs and the drafting sweeps kept in
the authors' workspace, which are not records of any claim this tree makes.

## floor32 and ceil32: the first exhaustive sweep (`kernel/records/floor32/`)

One program sweeps both functions, so `ceil32` has no sweep folder of its own.

- `kernel/records/floor32/sweep_fc.c` (in this tree)
  sha256 c0b4b71092f841621eefd9ae65677afb5ec198785772bce2a22de67efaafdc92
  Shows: the program of the first exhaustive sweep (2026-11-18): the shapes of `FLOOR32_Statement.v` and
  `CEIL32_Statement.v` transcribed by hand into C doubles, run on all 2^32 binary32 patterns, each result stored to
  binary32 and compared bit for bit with the C library's floorf and ceilf and with an integer reference, a NaN result
  as NaN-ness only; PLANT=1 removes the zero step. The sweep job's candidate `p1` in `tools/ci/SWEEP-SOURCE.txt`
  names this path and this sha256.
  Does not show: that this C is the Coq shape (a transcription by hand, ARGUED); anything about NaN payloads.
- `kernel/records/floor32/SWEEP-FROZEN.txt` (in this tree)
  sha256 177be428d03ebcd24b500f225fce9b1b74072e4757cd1d5f272ec0d5b5375824
  Shows: the sweep's freeze list, written before its first run: the sha256 of `sweep_fc.c` and of its runner, which
  each run checked first (its two "OK" lines).
  Does not show: who wrote it when, beyond the runner's own check at each run.
- `run_sweep.sh` (not in this tree: it holds a local path)
  sha256 df821f0bca65741ac9d9120a3b74b7bdd0890433290aa5bd9fd9da096b10cacb
  Shows: the runner of both runs: the freeze-list check, the builds with clang -O2 -ffp-contract=off (the program and
  its plant), the compiler's version and both binaries' sha256 in the console, then both programs.
  Does not show: anything a reader of this tree can check.
- `kernel/records/floor32/p1-sweep-run1-console.txt` (in this tree)
  sha256 a7eb1695ce042700ade2d0395c5e8d98085fb265c5d7ea08ebc321bba5a33a9a
  Shows: run1, 2026-11-18, clang 22.1.8: both files as frozen; floor32 and ceil32 each differ from the C library's
  floorf and ceilf on 0 of 4,294,967,296 inputs and from the integer reference on 0, NaN-ness disagreeing on 0, with
  1 and 1,065,353,216 results -0; the plant differs on exactly 1 and 1,065,353,216 inputs, as built into the program.
  SWEEPS HELD (MEASURED, one run on one host).
  Does not show: another compiler, flag, C library or processor; -O0; NaN payloads; exception flags.
- `kernel/records/floor32/p1-sweep-run2-console.txt` (in this tree)
  sha256 cbf77adde05a3a791ec11a3ccbe0f874feef662f642ec997faa7d80a20eea025
  Shows: run2, 2026-11-21, the same program, compiler and counts as run1, rebuilt: SWEEPS HELD (MEASURED, one run).
  Does not show: what run1 does not show; a second host.
- `kernel/records/floor32/local-p1-run1.txt` (in this tree)
  sha256 55a078802f5024ae568ec1ca593528ee4a2cc9734e02d477c0bced4852d648c7
  Shows: `tools/ci/check_sweep.py` on candidate `p1`, on a scratch root that held this program at this path,
  2026-11-22, clang 22.1.8 and llvm-objdump: "SWEEP CHECK HELD: 18 of 18 rows (p1; x86-64; clang)": built at -O0
  and -O2 with -std=c99 -ffp-contract=off, no x87 or FMA instruction listed in the sweep's objects, each sweep and
  each plant at its declared counts (MEASURED, one run on one host). Its input was `tools/ci/SWEEP-SOURCE.txt` as it
  then stood, whose p1 lines held no freeze-list line, so this record has no freeze list row; that line was added
  later that day.
  Does not show: GCC, Linux, arm64 or GitHub's runners (NOT_MEASURED); the C library's floorf and ceilf, which are
  linked, not scanned.
- `kernel/records/floor32/local-p1-run2.txt` (in this tree)
  sha256 7fb3982ca930f78768dcf96d37b2f8d036e7af9ed50d36826a7abb234bfa1f9d
  Shows: the same check on candidate `p1`, its input a copy of `tools/ci/SWEEP-SOURCE.txt` as shipped but for its
  use line, `use p1` for `use fclink` (so the p1 lines as shipped, freeze-list line included), on a scratch root whose
  other files it reads are copies equal by sha256 to this tree's, 2026-11-22, clang 22.1.8 and llvm-objdump:
  "SWEEP CHECK HELD: 19 of 19 rows (p1; x86-64; clang)", its freeze list row finding that
  `kernel/records/floor32/SWEEP-FROZEN.txt` records the program's sha256 (MEASURED, one run on one host).
  Does not show: what local-p1-run1 does not show; that its input was that copy (the authors' run script made it).

## floor32: gate runs (not in this tree: each holds the host's memory figures and a local path)

Each run's monitor, the guard's record of the host's memory during the run, is listed after it.

- `p1-floor32-gate4-r1-console.txt` (not in this tree), RED
  sha256 a24c672f6658fc00ed55ef5575a74c08e0701952d648e3d30f6781ba03e35582
  monitor 96e59fdc3de7001d9061ce88524879d064fbaff03b162930b43434688f56bcb0
  Shows: "FLOOR32 GATE4 FAILED: 256 of 266", 2026-11-18, without --recheck, on a staging copy whose freeze list is
  not this tree's (anchor 47b4681bc5841749); a generator row and nine plant rows failed.
  Does not show: anything about the `floor32` folder of this tree, whose freeze list differs.
- `p1-floor32-gate4-r2-console.txt` (not in this tree)
  sha256 27dc0af424274e6fa7f7727ee1d214597ea08e69e1d3a6fc5e496fc0fdd93169
  monitor bc7b634f8287c879c8fb55892a1c8ac91092dc0979f105b4fbc5b26537c6f8d3
  Shows: "FLOOR32 GATE4 HELD: 266 of 266", 2026-11-18, without --recheck, anchor 62db0a2ec778fb51 (the value
  `kernel/coq/ANCHORS.md` records for `floor32`).
  Does not show: a recheck of the outside libraries in that run (no --recheck).
- `floor32-gate4-run1-console.txt` (not in this tree)
  sha256 e249c4081199b82dc8bb0c822df03d0ec6c478d611e9433dbbfabae6debb81db
  monitor af3d6a7461c0ec3d139c04566330775666d810c0b23b1633cda3452f6a84ec4a
  Shows: "FLOOR32 GATE4 HELD: 266 of 266", 2026-11-18, with --recheck, the same anchor.
  Does not show: another host or Coq build.
- `floor32-gate4-v2run1-console.txt` (not in this tree), RED
  sha256 2ca9468b55e22947b4154e249157c3b4c4a1f3ab08121f2a3b16b05544a3c558
  monitor 1d5cfcb47fad1d233dc7686f405d735c431266e7fb1f3b476dc9605019955178
  Shows: a run of 2026-11-21 with --recheck, the same anchor, killed by the guard's monitor when the host's free
  memory stayed under its floor; docker exit 137 and no verdict line.
  Does not show: a failure of the gate or of the folder: the run was stopped before its verdict.
- `floor32-gate4-v2run2-console.txt` (not in this tree): the console `THEOREMS.md` names
  sha256 865df7114b46e709bf0d534cbfb05d23a146674115a73dd56597b50b886934a0
  monitor 5dbbeff4f57aeb1f0dd74e4359fe30820f38f091750acf729ce773ad096c88b0
  Shows: "FLOOR32 GATE4 HELD: 266 of 266", 2026-11-21, with --recheck, the same anchor.
  Does not show: another host or Coq build.

## ceil32: gate runs (not in this tree, for the same reason)

- `p1-ceil32-gate4-r1-console.txt` (not in this tree), RED
  sha256 765d433c53931f83cef9c265d39e7d2a8548c0c1b0418311341f6b599d4efed5
  monitor a9873ff30e887fd8459fa24c49f81b1b9f3693c5e5fa8c3c9ea638b49ea8d155
  Shows: "CEIL32 GATE4 FAILED: 257 of 266", 2026-11-18, without --recheck, on the same staging copy (anchor
  1d42f6b79828f91a); nine rows failed.
  Does not show: anything about the `ceil32` folder of this tree, whose freeze list differs.
- `p1-ceil32-gate4-r2-console.txt` (not in this tree)
  sha256 07e12a60d274c4c84e3951df454aa6e74f00c79e463e6b3ee76b603ea1d31635
  monitor 47cc325c9343765b71e24a3644204b3ac9f5335ccbc49609afe84224c977003f
  Shows: "CEIL32 GATE4 HELD: 266 of 266", 2026-11-18, without --recheck, anchor 468d29c862d8e143 (the value
  `kernel/coq/ANCHORS.md` records for `ceil32`).
  Does not show: a recheck of the outside libraries in that run.
- `ceil32-gate4-run1-console.txt` (not in this tree)
  sha256 18ef20d18868cd22a2d6557f2a340fb8ebe8006d3bb8added43dd3a41be2c252
  monitor 85874dcdf456900352dfaf2f7480bb040efc032fa05ec9a63780c32a5d5cd0ed
  Shows: "CEIL32 GATE4 HELD: 266 of 266", 2026-11-18, with --recheck, the same anchor.
  Does not show: another host or Coq build.
- `ceil32-gate4-v2run2-console.txt` (not in this tree): the console `THEOREMS.md` names
  sha256 bc58977215f134dd6d58cdee69346f25170888d3ff0a7a2a5bcec710ea213b30
  monitor 4678b8bbbcd075d0b90c9c323a3b0edd80c6b3b7867c88e17d25948b13db2364
  Shows: "CEIL32 GATE4 HELD: 266 of 266", 2026-11-21, with --recheck, the same anchor. The run named v2run1 before it
  was refused at its start and wrote no console.
  Does not show: another host or Coq build.

## sincos32n and exp32a: gate runs (not in this tree, for the same reason)

Neither folder has a sweep. The first two runs of each were on a staging copy, without --recheck.

- `r1b-sincos32n-console.txt` (not in this tree), RED
  sha256 afa156f2a2a635538b766d1cdc0e91cc95b140b02c48d5b2fa807399dda5366a
  monitor 83ce45c39c88e94a0fc98032102b32c3bf7dbc06207f5f1add55efcf2d937518
  Shows: "SINCOS32N GATE4 FAILED: 126 of 130", 2026-11-18, on a staging copy whose freeze list is not this tree's
  (no anchor given; its freeze list's sha256 starts 96be665f927155d3); four rows failed.
  Does not show: anything about the `sincos32n` folder of this tree, whose freeze list differs.
- `r2-sincos32n-console.txt` (not in this tree)
  sha256 db04eda22975e35e1597c6fea6bb45e80353c48597a7fcccc94b80054958d169
  monitor 9ea6e242529252c57dbd021935182aa739a7864ec11bc8aa65e6ade96c3035e3
  Shows: "SINCOS32N GATE4 HELD: 131 of 131", 2026-11-18, anchor 7cf75e2cc75e86c0 (the value `kernel/coq/ANCHORS.md`
  records for `sincos32n`).
- `r1-exp32a-console.txt` (not in this tree), RED; it has no monitor file
  sha256 204d7f076b449a6e9b4305e41ea30ea226b6c793ec4c33f489fbc1336f086a02
  Shows: "EXP32A GATE4 FAILED: 63 of 67", 2026-11-18, on a staging copy, no anchor given (its freeze list's sha256
  starts 30f24b934799d908, not this tree's); four rows failed.
  Does not show: anything about the `exp32a` folder of this tree, whose freeze list differs.
- `r2-exp32a-console.txt` (not in this tree)
  sha256 ede469b47daa4471bab09ea5424e611ef735b5fb1acb5881ea5c577d352e4e32
  monitor b4a79771e278bf94bf561ea5d721382e8384cbd6865adea7f18113d22c921b92
  Shows: "EXP32A GATE4 HELD: 68 of 68", 2026-11-18, anchor 08c9c09cd28ffcea (the value `kernel/coq/ANCHORS.md` records
  for `exp32a`).
- `sincos32n-gate4-run1-console.txt` (not in this tree)
  sha256 74c976682d5f5575ccb4bba5ac71db236b321adbcee42bbc097b3fc5e15d6b88
  monitor 7bdc76861dfc2e6b66de821e8d69f4d83f34870ab15e0ae122f087ebd21076b6
  Shows: "SINCOS32N GATE4 HELD: 131 of 131", 2026-11-18, with --recheck, anchor 7cf75e2cc75e86c0.
- `sincos32n-gate4-v3run1-console.txt` (not in this tree): the console `THEOREMS.md` names
  sha256 a8041676bed7fb4c2ab474be8b437d14a714a6bcfb9d0ee29d9cdca3b71dcf67
  monitor 7c3628433c23ecd9cd73ca56eeef805bed5a2d0be6544b0b1fafba8ead671d93
  Shows: "SINCOS32N GATE4 HELD: 131 of 131", 2026-11-21, with --recheck, the same anchor.
- `exp32a-gate4-run1-console.txt` (not in this tree)
  sha256 29e21145888a6f68158f3e23beef373334e95e464e8dafcf64d8fbd13e6f4a5f
  monitor 3dfbdd3610a1dc347efe74551ac8295ff5d640549b4ce68080d57e981544ec20
  Shows: "EXP32A GATE4 HELD: 68 of 68", 2026-11-18, with --recheck, anchor 08c9c09cd28ffcea.
- `exp32a-gate4-v3run1-console.txt` (not in this tree): the console `THEOREMS.md` names
  sha256 ac8d9c1e2370c4b96f583b6fbc40d9ec00efa82b92c32bcf79eaafd8b14bafe4
  monitor 3dcd79b5964681309500dc23fb134a14ddf40233783f8543e57f54e0c2212453
  Shows: "EXP32A GATE4 HELD: 68 of 68", started on 2026-11-21 at 23:59 UTC, with --recheck, the same anchor.

Of these eight runs none shows anything on another host or Coq build.

## rti32, order32, bits32 and fclink: gate runs (not in this tree, for the same reason)

Each folder's gate ran three times on 2026-11-22, all with --recheck: a rehearsal and a recheck by a second agent
from a fresh copy, both given the sha256 of the freeze list as the authors computed it, and the final run, given the
owner's own sha256 of it (the same value). The final run's console is the one `THEOREMS.md` names. No run of these
four folders was red.

- `rti32-gate4-r1-console.txt` (not in this tree), rehearsal
  sha256 ea218096cf03a20b65a6368922331a7a9d65f3ef4e0bf57e41ad41fdc16aba3a
  monitor e5582bbdef4c33aa181c30036f46fdb57f21817f4404ed369cc2198903da2ba0
- `rti32-recheck-rc1-console.txt` (not in this tree), recheck from a fresh copy
  sha256 634c3b80ff52709663afe1650d8dbf2e559c6e07dec8a5e23ea03785d75043c6
  monitor 6a348a80b72398f58d129373ec99260bb9d2de4ed54979f799cf17b732812b6d
- `p2final-rti32-gate4-run1-console.txt` (not in this tree), final, the owner's anchor
  sha256 162a298f2e3dcf13d38d95f8fae9ec2c1100ba0fc8a65b5a18697f8997cd130c
  monitor b240f4ca150fe6b5945777c9248656c704f098ecf12817faff8a2db7b944af26
  Shows (all three): "RTI32 GATE4 HELD: 296 of 296", anchor 1f0c20067174f98c.
- `o32-gate4-r1-console.txt` (not in this tree), rehearsal
  sha256 6b336d0b000661be33ea428d921629683b39cac431bb2d519c4829379396fd77
  monitor f944e8a81114176904ad3b6313812968b15fb7b8d331930fa10fcbf7b01eee7a
- `o32-recheck-r1-console.txt` (not in this tree), recheck from a fresh copy
  sha256 8339986d4c80d7a8a369ce17b04d46ea0c77183a8c779124d707bac5c8d35971
  monitor 60252e1286b457f0ec3acc402008f663c3de20b4230f32bd2d54bda5ef2bdc4b
- `p2final-order32-gate4-run1-console.txt` (not in this tree), final, the owner's anchor
  sha256 0188ae9d2ec58f187ec4e16c8f563fc55be338532b2a33d65fdc47caa436fc51
  monitor 1afb02df9bb66b32696308fa1995451efdb844ac819496dfd2413e4370965b58
  Shows (all three): "ORDER32 GATE4 HELD: 296 of 296", anchor 0ea74cf1267a35e0.
- `bits32-gate4-reh1-console.txt` (not in this tree), rehearsal
  sha256 bb6ce7d580446a4948623f69f6c48fc566fda5c753bece7745800db3594976cb
  monitor f24032bc8419e071f35eca29ed792971cf029cce468b7e665bf89aebeda129fa
- `bits32-recheck-rc1-console.txt` (not in this tree), recheck from a fresh copy
  sha256 b506eabd69962f44759f8fb095cb1bd83f4c60f92b8c47073d00ae1f8498d5c2
  monitor 7e8cf9b07c45c3d90cd2db4a1c366b6978b4e25225977f02a8509e864c05b72a
- `p2final-bits32-gate4-run1-console.txt` (not in this tree), final, the owner's anchor
  sha256 aaa537712ed9b44562fa0005dd8189cea8b520cd419f5eefcabd71e639bca71e
  monitor c7aed1cc30f5b43faf4090b3729dd785c5c4e6b7bb1cade1b80e94ef1959047e
  Shows (all three): "BITS32 GATE4 HELD: 296 of 296", anchor 820e15169d17c239.
- `p2-fclink-gate4-r1-console.txt` (not in this tree), rehearsal
  sha256 aed0e7dafab8698518c5fb2c821a8c49ded63e922627f5536fbbc802e7a2b50e
  monitor 625d43e5bbf71d8f2173ff5747c4e69a87b4e28f8a369939baed5d949bb872a3
- `p2-fclink-recheck-gate4-x1-console.txt` (not in this tree), recheck from a fresh copy; its first try was refused
  at its start because another container was running, and no gate ran in that try
  sha256 3766103d1bb9442ba64948e639604ee90a7f072907ebede8d5f5a18112e16bf4
  monitor e1d6573de51bcc604233eb124297eefbbd02f2af3a037ec1a947456c7f08f89d
- `p2final-fclink-gate4-run1-console.txt` (not in this tree), final, the owner's anchor
  sha256 3ef62dbc315449497dd8b6d54037b28645e6af1af815b665489ab1eef1b9371e
  monitor 7d43df8e151c506f8967dbe75fa456f2d3f5850422b73e95fa6f0adc89fc97df
  Shows (all three): "FCLINK GATE4 HELD: 294 of 294", anchor 96ac2c42d44ef185.

Of these twelve runs none shows anything on another host or Coq build, or that the rehearsal and recheck agents were
independent of the authors: all are of one model family.

## bits32: the NaN-bits record sweep of ruling A4 (a) (`kernel/records/bits32/`)

- `kernel/records/bits32/bits32_sweep.c` (in this tree)
  sha256 da83a668b935948cec672ec5480bc6770a844abeef9a5f3f5d577716d7b4ced0
  Shows: the record program: the two C lines that FCLINK states (the lines between the COQ TEXT markers of
  `kernel/coq/fclink/sweep_fc2.c`), copied byte for byte, called as (float)mk_floor32((double)f) and
  (float)mk_ceil32((double)f) with the bits of f and of the result copied by memcpy; each result's 32 bits are
  compared with spec32, BITS32's SPEC32 transcribed by hand into C integers, on all 2^32 patterns; PLANT 1 to 6 build
  its plants (5 from a copy that the runner changes). Its two copied C lines are longer than 120 characters, as in
  `sweep_fc2.c`.
  Does not show: that spec32 is SPEC32 (row B103 of `BOUNDARIES.md`).
- `kernel/records/bits32/run_bits32_sweep.sh` (in this tree)
  sha256 c7df2aa87bf9e0973886f30431396008214a575a8620a61c0ede8cfcab536311
  Shows: its runner: the freeze list, the copied blocks checked by text against their sources, seven builds (clang
  -O2 -ffp-contract=off -DPLANT=k), the assembly of the first build scanned for x87 and FMA instructions, then each
  build run in order.
  Does not show: a run with another compiler or on another host.
  To run it (added 2026-12-24): on Windows; it links without the `-lm` that Linux needs, and stops there at a
  build. Give CONSOLE_DIR as an absolute path: with a relative one the verdict is not shown at the end (the exit
  code and the console file are right). Delete `bin-RUN` beside the script afterwards: `tools/check_manifests.py`
  fails on files left in the tree.
- `kernel/records/bits32/BITS32-SWEEP-FROZEN.txt` (in this tree)
  sha256 11b2713b4a0ce6b7d7e0e48aa4c3f1b07ee4b32fd22525024396a5e05abca897
  Shows: the freeze list written before run1: the two files above and, under the tier root `kernel/coq`,
  `bits32/BITS32_Statement.v`, `fclink/sweep_fc2.c` and `fclink/KernelText.v`.
  Does not show: who wrote it when, beyond the console's check of the files at run1.
- `kernel/records/bits32/PREDICTIONS-bits32-sweep-run1.txt` (in this tree)
  sha256 7b443e3cd800a47469bd4430cacb6b9edf437eafa756cfec8cf89ae09274e006
  Shows: the counts of every build, fixed before run1.
  Does not show: when it was written, beyond its own text and the console's check of the other files.
- `kernel/records/bits32/TRANSCRIPTION.md` (in this tree)
  sha256 c21f9c8ae50aa9035f7ba59a598b4292427dedcc3aab747d921695e832b0c34f
  Shows: each line of SPEC32 beside its line of spec32, with the argument that they agree (ARGUED).
  Does not show: that spec32 is SPEC32 (an argument only; row B103 of `BOUNDARIES.md`).
- `kernel/records/bits32/bits32-sweep-run1-console.txt` (in this tree)
  sha256 eb7edf274117264bcebd07533287a657080143bd092fa7ccddc134c915dd81c1
  Shows: run1, 2026-11-22, clang 22.1.8 for x86_64-pc-windows-msvc, -O2 -ffp-contract=off, MXCSR 0x1f80: every
  freeze and copy line as required; in the build without a plant, the results of both functions equal spec32 in all
  32 bits on every pattern: 4,278,190,080 finite, 2 infinite, 8,388,608 quiet NaN and 8,388,606 signalling NaN, 0
  differing; spec32 equals a second integer text on every pattern and the integer reference on every pattern that is
  not a NaN; no x87 load or store and no FMA instruction in that build's assembly; plants 1 to 5 differ at their
  fixed counts; the build run with denormals-are-zero set (PLANT 6, MXCSR 0x1fc0) differs on 8,388,607 finite
  patterns of each function and its environment row fails, as fixed. "BITS32 SWEEP HELD" (MEASURED, one run on one
  host).
  Does not show: another compiler, flag, processor or system; a caller that converts binary32 on integer bits (the
  one in `kernel/records/ib32/` has its own record, below); exception flags; that spec32 is SPEC32.
- `kernel/records/bits32/k1-run1-console.txt` (in this tree)
  sha256 e06bfcead5239f964eb307fb85f8c6d031ec599198fe39aced03dee040e50b36
  Shows: check K1 of the landing: `kernel/coq/fclink/gen_kernel_text.py` (a byte copy) run on `bits32_sweep.c`
  prints `KernelText.v` but for its first line, which names the file read, so the copied lines are the quoted text;
  a planted digit is caught; with the comparison removed the plant is not caught (third run), and the record alone
  reads "K1 TIE FAILED" (fourth run), as that stage predicted before its run.
  Does not show: anything a reader can rerun from this tree alone: the check's script is kept in the workspace.
- `kernel/records/bits32/k2-run1-console.txt` (in this tree)
  sha256 29d389f70195eff8de9a2d6876829dc6ea9639eff163294d71712ea87cb00a6e
  Shows: check K2 of the landing: spec32, compiled and listed on 4,096 patterns in both directions (8,192 rows),
  agrees with a Python transcription of SPEC32's Coq text, 0 disagreements and equal checksums; its plants q21 (20
  disagreements) and zero (1,015) are caught; with the comparisons removed, q21 is missed (zero was not run so).
  Does not show: Coq's own evaluation of SPEC32 on those patterns (NOT_MEASURED); the scripts are kept in the
  workspace.

## floor32 and ceil32: the integer-bit caller's all-bits sweep of ruling IB-1 (a) (`kernel/records/ib32/`)

- `kernel/records/ib32/ib32_caller.c` (in this tree)
  sha256 d0e410477b60af098262fc55c1f4a15bca00c97fcb9aa175fd8b8dd13cf6ced1
  Shows: the caller: a binary32 pattern widened to binary64 and the result narrowed back with integer operations on
  the bits only, around the two C lines that FCLINK states (the runner copies them from
  `kernel/coq/fclink/sweep_fc2.c`; this file types none of them); its header states what it assumes of their result
  (A1, A2), the four narrowing cases that can occur and the four that cannot, each refused with a code; IB32_PLANT 1
  to 5 build its plants.
  Does not show: that A1 and A2 hold on another processor; anything about a copy compiled into other code; its narrowing
  tested alone (the sweep reaches it through floor32 and ceil32 only, so results strictly between 0 and 1 in magnitude
  are never narrowed).
  To use it (added 2026-12-24): never with `-ffast-math`, `-ffinite-math-only`, `-funsafe-math-optimizations`,
  `-fno-honor-nans`, or `-fassociative-math` beside `-fno-signed-zeros`. The file refuses excess precision only: with
  those flags it compiles without a word and returns wrong values with IB32_OK (clang 22.1.8). With
  `-include kernel/runtime/mk_fpenv.h` on its compile line the compiler refuses the first two; clang for x86-64 Linux
  does not announce the others, as that header says.
- `kernel/records/ib32/ib32_sweep.c` (in this tree)
  sha256 e374402ed982c53a4641b7a3a3db3ae3fc4d70fb9a928461373fe79db5c679a2
  Shows: the sweep: each result's 32 bits compared with spec32 (copied byte for byte from
  `kernel/records/bits32/bits32_sweep.c`, with its spec() and iref()) and with the A4 record's path, the caller's
  refusals counted per code, its widening compared with (double)f, on all 2^32 patterns; PLANT 6 sets
  denormals-are-zero and flush-to-zero.
  Does not show: that spec32 is SPEC32 (row B103 of `BOUNDARIES.md`).
- `kernel/records/ib32/run_ib32_sweep.sh` (in this tree)
  sha256 2e8de19c64df8ba8f9bd5cfb25c99ae7a406a1e23a827dd4d8d35b364eb605f6
  Shows: its runner: the freeze list; the copied blocks and the callee text checked by text against their sources;
  seven builds, each file compiled alone with clang -std=c99 -O2 -ffp-contract=off to assembly, then assembled and
  linked; the caller's assembly scanned (no conversion, single-precision, x87 or FMA instruction; no xmm register in
  the two conversion functions), with a canary the scan must catch; the builds run, at most six at once.
  Does not show: a run with another compiler or on another host; that its verdict's counts, written in
  `ib32_sweep.c`, are the predictions file's (the runner checks that file by its sha256 only; that they agree is
  READ).
  To run it (added 2026-12-24): on Windows. On Linux it stops at a build, for want of `-lm`, or ends with
  `IB32 SWEEP FAILED: the caller's assembly rows` on the unchanged caller, since it finds the end of a function by
  the `.def` lines of Windows assembly. Neither says anything about the caller.
- `kernel/records/ib32/IB32-SWEEP-FROZEN.txt` (in this tree)
  sha256 b66a14e6f928ce2d4911ddd05dacc41714e8be6a584596c93ef58cc5a0355add
  Shows: the freeze list written before run1: the three files above and the predictions, and, under the tree root,
  `kernel/coq/bits32/BITS32_Statement.v`, `kernel/coq/fclink/sweep_fc2.c` and `kernel/records/bits32/bits32_sweep.c`.
  Does not show: who wrote it when, beyond its own text and the console's check of the files at run1.
- `kernel/records/ib32/PREDICTIONS-ib32-sweep-run1.txt` (in this tree)
  sha256 74885de0e9192334cff56fe629b65309877fb910d8d24a7af50cc53b7058fc84
  Shows: the counts of every build, fixed before run1, with their derivations; it says that the build without a
  plant was run on a sample of 77,824 pattern-function pairs before it was frozen, so that row is not blind.
  Does not show: when it was written, beyond its own text and the freeze list's check at run1.
- `kernel/records/ib32/ib32-sweep-run1-console.txt` (in this tree)
  sha256 700f5d9999ff890b8441f5aaeba364e023a53a6794483b24c7c6c6e3f7fa5215
  Shows: run1, 2026-11-28, clang 22.1.8 for x86_64-pc-windows-msvc, MXCSR 0x1f80: every freeze, copy and text line
  as required; the caller's assembly without conversion, single-precision, x87 or FMA instructions, and the canary
  caught; in the build without a plant, the results of both functions through the integer-bit caller equal spec32
  in all 32 bits on every pattern (4,278,190,080 finite, 2 infinite, 8,388,608 quiet NaN, 8,388,606 signalling NaN,
  0 differing), no refusal, equal to the A4 record's path on every pattern, the widening equal to (double)f on every
  pattern; plants 1 to 5 at their fixed counts (refusal codes R1 to R4 each seen); with denormals-are-zero and
  flush-to-zero set (PLANT 6, MXCSR 0x9fc0), still 0 differing from spec32, while the A4 path differs on 8,388,607
  finite patterns of each function and (double)f on 16,777,214, as fixed. "IB32 SWEEP HELD" (MEASURED, one run on
  one host). The lines that the built programs wrote (504 of 583) end with carriage return and line feed, as the Windows
  C runtime wrote them, and the runner's own with line feed alone; all are kept byte for byte.
  Does not show: another compiler, flag, processor or system; another integer-bit caller; exception flags; the
  directed roundings; that spec32 is SPEC32; the sha256 it prints of the linked programs, which a second run does not
  reproduce (those of the assembly and object files it prints do).

## fclink: the sweep job's check on `kernel/coq/fclink/sweep_fc2.c` (`kernel/records/fclink/`)

The program itself is frozen in `kernel/coq/fclink` (its `FROZEN.txt` and `FROZEN4.txt` record it). The build line in
its header lacks the four counts, and without them the compiler stops. The whole line, with the counts that the check
below gives (added 2026-12-24):
`clang -O2 -ffp-contract=off -DWANT_F=0 -DWANT_C=0 -DNEGZ_F=1 -DNEGZ_C=1065353216 sweep_fc2.c`, and on Linux `-lm`
after it.

- `kernel/records/fclink/local-fclink-run1.txt` (in this tree)
  sha256 39a997d8a41b46799d14de820a5072e2307a3792ce534d21a222f7d32f8968fc
  Shows: `tools/ci/check_sweep.py` on candidate `fclink`, on a scratch root, 2026-11-22, clang 22.1.8 and
  llvm-objdump: "SWEEP CHECK HELD: 19 of 19 rows (fclink; x86-64; clang)" (MEASURED, one run on one host).
- `kernel/records/fclink/sweep-real-r1.txt` (in this tree)
  sha256 804868367781649c199df4e8c2e982b696dfe5e17c30c91ca920a77b9f74340a
  Shows: the same check on this tree once `kernel/coq/fclink` was in it, 2026-11-22: "SWEEP CHECK HELD: 19 of 19
  rows (fclink; x86-64; clang)" (MEASURED, one run on one host).

Neither shows GCC, Linux, arm64 or GitHub's runners (CI has run this sweep there since: `BOUNDARIES.md`, row B064), NaN
payloads (the program compares a NaN as NaN-ness only), or the C library's floorf and ceilf, which are linked, not
scanned.

## dxsqrt32: its gate run, its Print Assumptions run and its toolchain record (`kernel/records/dxsqrt32/`)

Two runs of `dxsqrt32` wrote the guard's host lines to a separate file, kept outside this tree, so that their
consoles hold no detail of the authors' host; both consoles are here, byte for byte (ruling NP-14 (a)). The earlier
runs' consoles hold the host's memory figures and a local path, and are cited by sha256 only.

- `kernel/records/dxsqrt32/f-gate1-console.txt` (in this tree), the final run, given the owner's anchor, with --recheck
  sha256 b99e4ba345e2f0828200a0da6317d5b05235e10125ac2dd5fcb46b0415544c21
  Shows: "DXSQRT32 GATE4 HELD: 55 of 55", anchor 197e668823d112c6.
  Does not show: anything on another host or Coq build; anything about the header compiled by a C compiler or DXC,
  a driver or a device.
- `kernel/records/dxsqrt32/dx8-pa1-console.txt` (in this tree), Print Assumptions of
  `dxsqrt32.DXSQRT32_Indep.dxi_independent` (the part `DX_INDEPENDENT`), outside the gate
  sha256 67a05fb8376a6be6d6d1931e2f738a9c7efc3a1185b24bec3d39a3300bdb893f
  Shows: "Closed under the global context".
  Does not show: the axioms of another theorem; no gate row checks it.
  The console holds the answer only; the command, `Print Assumptions dxi_independent.`, is the run's `Show.v`, sha256
  925ef89a4388881bead50484d5c3896faeeff8734b3e76e510bea96df1ebb51e, not in this tree.
- `kernel/records/dxsqrt32/TOOLCHAIN.txt` (in this tree), the toolchain record of the local runs (ruling NP-13 (b))
  sha256 2d9f56aaaf18d0f21c72771f0945ac04b0a3c3dba278f7e2271ebcbd7e3acc2c
  Shows: the pinned image by its id, the Coq version and 304 libraries, each by the sha256 of its .vo and of its .v file
  as the image holds them; its header names the check of 2026-11-29 that found it covers every outside library of the
  folder's modules (dx-tc1cover2-run1, console sha256 56763fb94239acf25cd1bdcbbc4ddf1643cc0b7b679dfc49d95491e706a80448,
  not in this tree).
  Does not show: that a gate run used that toolchain: no gate checks this record yet, which departs from ruling
  TC-1 (a)'s check on every run until one does. CI's runs are recorded by `ci/mathkernel/EXPECTED-TOOLCHAIN.txt` and
  `kernel/coq/EXPECTED-CI-LIBRARIES.txt`.

Earlier runs, not in this tree, on a scratch copy of the tree that held the folder before this push's changes to its
header comments; none was given the owner's anchor and none ran with --recheck. None of the runs listed here was red.
The list does not hold every run made while the folder was built: four more consoles are named only in
`docs/engineering/DXSQRT32.md` and in `BOUNDARIES.md`, row B107; red runs of earlier versions of its checks are recorded
outside this tree.

- `dx-gate1-console.txt`, sha256 e909a6a195106f613f55b7517c71562a2dde2aba1984bb725dd60774ca7d606a
  monitor 85bf85dfb3b57288294221df0493fc357a5b2dc74b32d070a5e998c0e97e80ae
  Shows: "DXSQRT32 GATE4 HELD: 51 of 51".
- `dx-gate2-console.txt`, sha256 ed8c7e869c7cc521caae9b6f6e4ee1ea9c2442d25b5e0c57e1d1749e7de97e46
  monitor cbe41fb171ed7b1356f5e677f49397020770944394696ce21c205b4b44feb640
  Shows: "DXSQRT32 GATE4 HELD: 51 of 51".
- `dx-gate3-console.txt`, sha256 8801fb85f4c743564b827fb803072227cce0f6905f40276674f014c6167099b6
  monitor 4a1502cda4324ff973433e9f4e60d3df0108fef6dab880d27bf1f82fa3708a5d
  Shows: "DXSQRT32 GATE4 HELD: 54 of 54".
- `dx-gate4-console.txt`, sha256 a9b704c18628b93b6038beacf80d0d1e1dbe561f0c0cc40d909d1812cfabf9b6
  monitor cbc71c998ca70455dafa513334833008c6933ab9030f93a2e56510da6c15b3ca
  Shows: "DXSQRT32 GATE4 HELD: 54 of 54", on the folder's files before this push's header changes.
- `dx-pfi1-console.txt`, sha256 1d3b059e170b794b032045e8bc0461499bf8aee1401f526399fe527cd6b44117
  Shows: Print Assumptions of `dxi_independent`, "Closed under the global context".
- `dx-pf3-console.txt`, sha256 f90af540889089c0ace21b4ce2915bc67e39133205c0c98b001614903906b2f0, and its Print
  Assumptions file `Show.v`, sha256 ccae360c83da0ab9fde9f89a5b49c4004b15bdcfceaa15a06d21961c28c87063
  Shows: 24 answers in the file's order: no axiom for the nine integer exports, `dxi_independent` and `dxi_policy`; the
  four axioms for the thirteen others; on the proofs before this push's header changes.
- `dx-mc5-console.txt`, sha256 9165970e6423f3fb71e57ba7165328b2dd33dd07282896f3c25e077633220c65
  Shows: `mc_ci.sh` version 1 in the pinned image: gcc 14.2.0 printed the stored `DXSQRT32_ModelCheck.v` byte for
  byte.

The earlier GPU study of 2026-11-18, whose runs `docs/engineering/DXSQRT32.md` and `docs/GUARANTEES-LEDGER.md`
section 4 cite, left these records. One is in this tree, the reference's chunk list, as
`demo/dxsqrt32/REFERENCE-sqrt32-chunks.txt`. The others are not: those that name the device's driver or the OS are cited
by sha256 only, and the demo ships no run record (ruling S280-18 (a)).

- `v3-v3a-K1B.txt` and `v3-v3a-K2B.txt`, the GPU runs of K1b and K2b
  sha256 2b5963b1468ea1e7582983c10b04ecfa62eb2d8c61cc9d496132e3d8404e0a66 and
  9e920fe62cce2d4212c3c28a9b788e06c60141e6bd934d76ddd4957463de6f94
  Shows: "reference chunks equal to the frozen list 512 of 512, mismatches 0" for each. Does not show: anything
  about another device, driver or DXC release.
- `v3-v3a-K1B-warp.txt` and `v3-v3a-K2B-warp.txt`, the same on WARP
  sha256 f48cb36da143fed07661abc89c759cbe6395354429e6e72962797ad2e7a5ee64 and
  383d082bfca485a70a82e450376be94f465b93d030dd4e3c53ae2875adbcb781
- `EXACT-REGISTRY.txt`, the blobs each run compiled
  sha256 0b489c9bfc8db326a93dac7d37ab51f94b2979811fc3b1c1c7147fa47fb46f4b
- `REFERENCE-sqrt32-chunks.txt`, the reference's 512 chunk hashes, frozen before any GPU run
  sha256 c74f45be6e0390a149c5eedff7485a32f47578b696d249cd9891618ce9282a83
  Does not show: that the reference is right (the next record).
- `check2-run1.txt`, the integer bracket check of the reference
  sha256 0e253d674788475680229acfe6d9a3f1901a02733429a694e2d4311f1601c854
  Shows: "chunks equal to the frozen list 512 of 512; core inputs 2139095039; corrected bracket failures 0".
- `verdict3-v3a.txt`, the study's verdict
  sha256 e3d4cccf5feed8626b298690ea93cbd1dac8a66f52b9fb83c3c6397321b00e73
- `dx-blob4-console.txt`, the blob check of the header's kernels against the registry's blobs, 2026-11-29
  sha256 3eb99fdaed36613bffc1bc83684d7a90643fa9957eb59102aa2c9a37c3b373b9; its host output
  30e824379a79eb646b821916535fbc2375625c2f8dae4f5a7ea1a144b49e635d
  Shows: "DX BLOB CHECK v3 HELD: 15 of 15 rows" (the script is version 4; the `blob_check4.py` in `demo/dxsqrt32/` is
  another text, with 11 rows). Does not show: what a driver compiles the blobs into.

## sqrt32cr: its gate run (`kernel/records/sqrt32cr/`)

The anchored gate run of `sqrt32cr` wrote the guard's host lines to a separate file, kept outside this tree, so that its
console holds no detail of the authors' host; the console is here, byte for byte (ruling LS-5 (a)). Its console names no
image; the run's host record, kept outside this tree, names sha256:e5d68b0139b5..., the image of
`kernel/records/dxsqrt32/TOOLCHAIN.txt`. The folder's earlier runs, listed below by sha256, hold the host's memory
figures and a local path and are not in this tree. Of the four unanchored rehearsals, the first three ran on earlier
freeze lists and the fourth on this one; the first two were red and the last two held.

- `kernel/records/sqrt32cr/gate1-console.txt` (in this tree), the run given the owner's anchor, with --recheck
  sha256 f784a13455422c8a53d71e03ba0ceb2a626c9f302a039f83b240a9d9553c85dd
  Shows: "SQRT32CR GATE4 HELD: 50 of 50", anchor a4065047ee4a5435; 305 outside libraries, each checked in this run by
  coqchk -norec, exit 0 and clean.
  Does not show: anything on another host or Coq build; the library hashes of CI's image; anything about
  IEEE binary64 arithmetic, a program or a machine (`BOUNDARIES.md`, rows B115 to B117).
- `gd2-gate-r1-console` (not in this tree: it holds host details)
  sha256 34e04381118ec94fdaaa4ee6505ce2482e075e3a791378a01e600c77ce65c5da
  Shows: the first rehearsal, without an anchor: red, 27 of 37 rows (its import line named Flocq's module
  `Prop.Double_rounding`, and `Prop` is a Coq keyword, so the proof did not parse).
- `gd2-gate-r2-console` (not in this tree: it holds host details)
  sha256 b101c3370cf500529957cf5e914a58195126d43001f1655d4f99241e5163dc33
  Shows: the second rehearsal, without an anchor: red, 35 of 37 rows (two plants refused for another reason than
  their entries named).
- `gd2-probe4-console` (not in this tree: it holds host details)
  sha256 2f8b9501705da16a6f6b9dcfd670d2e6a2ccc8d132a95792341d0cf3604b94e7
  Shows: a probe run of the gate with two probe plants: the statement without `0 <= x` and the same proof, with the
  premise's binder removed, compiled on the four axioms (its row "probe-no-sign-proved", not refused, as the probe
  meant); the lemma through 50 bits (2p + 2) refused for the type its use expects, not for the lemma. Red, 47 of 51
  rows, by design: its plants and `gate.json` were not those of the freeze list (three rows), and the no-sign plant
  compiled (one row, the probe's point).
  Does not show: anything the gate of this tree checks; it ran on an earlier freeze list.
- `gd2-gate-r3-console` (not in this tree: it holds host details)
  sha256 4fb0177ad17f1c55bccda492348ac0c096eb1d33b4b005f5c3633b69155a2da0
  Shows: the third rehearsal, without an anchor: 49 of 49.
- `gd2-gate-r4-console` (not in this tree: it holds host details)
  sha256 49eb3e3a2b5b9bc40dacef0c11a77a92325e4e929c23e62bb322f180c8e5a6ea
  Shows: the fourth rehearsal, without an anchor, on this freeze list: 49 of 49; it also prints Flocq's `Version.v`
  from the image (version 4.2.1).
- `one_bit_short_own-run1` (not in this tree)
  sha256 f45151086ee2e8a9691395765e9d215bc73fa26c33e815b7cbf03176505ecd68
  Shows: with exact rationals, at x = 4 - 2^-22, the square root rounded to 49 bits and then to 24 gives 2, and
  rounded to 50 or 53 bits and then to 24 gives 2 - 2^-23, the correctly rounded value: the one-bit-short lemma is
  false there.
- `exact_checks-run1` (not in this tree; a reviewing agent's run)
  sha256 ce9dfc8b8262376e9b8f7191a5d212b764724468f7833af550395c528330a97e
  Shows: with exact integers, the two binary32 neighbours of sqrt 5 and that sqrt 5 is nearer the upper one, so the
  round-down statement is false at x = 5; the counterexample to the statement without `format32 x` on 26 inputs that are
  not binary32 numbers (RN64 (sqrt x) is a binary32 midpoint, which `narrow` rounds to the even neighbour below while
  RN32 (sqrt x) is the one above); and g_sqrt32 x = RN32 (sqrt x) on a sample of 3008 binary32 x >= 0. EXACT CHECKS
  HELD: 0 failed.
  Does not show (these two): anything the gate checks; they are arithmetic outside Coq, for the plants and a sample.

## sincos32c: its gate run (`kernel/records/sincos32c/`)

The anchored gate run of `sincos32c` wrote the guard's host lines to a separate file, kept outside this tree, so that
its console holds no detail of the authors' host; the console is here, byte for byte. The folder's earlier runs,
listed below by sha256, hold the host's memory figures and a local path and are not in this tree: three unanchored
rehearsals of the gate, on earlier freeze lists for the first two and on this one for the third, and four probe runs
that placed the plants. All of them held, or printed what they were run to print.

- `kernel/records/sincos32c/gate1-console.txt` (in this tree), the run given the owner's anchor, with --recheck
  sha256 a054b84f04ae7905adaaa5429ddc7135c05aaf33cc196f804b03cf398f204c12
  Shows: "SINCOS32C GATE4 HELD: 88 of 88", anchor 8897cd9c061a729c; 304 outside libraries, each checked in this
  run by coqchk -norec, exit 0 and clean.
  Does not show: CRQ_CLEAR, which no row of the gate checks (the long gate's record: `BOUNDARIES.md` rows B119 and
  B120); anything on another host or Coq build; the library hashes of CI's image; anything about a C or HLSL
  program, a compiler or a device (rows B121 and B122).
- `kernel/records/sincos32c/a1-strict-1-VERDICT.txt` (in this tree), the verdict of the strict series a1-strict-1 of
  ruling LG-1 (c), 2026-12-07 to 2026-12-09 UTC: coqchk without the virtual machine over every compiled file of the
  long gate (`BOUNDARIES.md` row B120)
  sha256 9a1db93d3c2f1030fce06a9b61962fe25ff68fa2ca287febf6d7c033f9950717
  Shows: "STRICT-SERIES PASS 5 of 5": the checker's 11 plants held; the tie of the checked files to their tree held
  (1089 files); the fast and strict series agree (4 of 4 rows); every slice's strict processor time at least its fast
  time (160 slices). REPORTED, since the file does not say it: that 180 modules were rechecked, each with exit 0 and no
  timeout, and that the tree is that of the long gate run lg2-long-1.
  Does not show: the per-module consoles, or the manifest that lists them (sha256
  83eb545774d2b4cd7369ddced3d3e51c9b91b3257afc968a3fca5436b42f8458, not in this tree: it holds a local path);
  anything on another host or Coq build; that coqchk itself is sound (row B001).
- `kernel/records/sincos32c/blocks-512.txt` (in this tree), one sha256 for each of 512 blocks of 2^23 patterns, all 2^32
  inputs: of the answers of a clang build of crql.h's third version, the one in this tree
  sha256 18fc81aa4432fc59f218450eab0ff09866d91990c96153f4f5dc429e90e7b8b9
  Shows: with `demo/sincos32c/blocks.c`, whether another build gives the same bits (`BOUNDARIES.md` row B153).
  Does not show: that the bits are right (rows B119 to B122).
- `stage2-1-console` (not in this tree: it holds host details)
  sha256 039ab5a838e191e785af7df8d4024ae5c8a00fceb0797126a34290e5c36fa70d
  Shows: the first rehearsal, without the owner's anchor and without plants: 63 of 63.
- `stage2-2-console` (not in this tree: it holds host details)
  sha256 a42901db58dea661ae12868d9b6804730551d9ada907552971b6459fb763aa60
  Shows: the second rehearsal, without the owner's anchor, with nine plants of the first version of
  `make_plants.py`: 82 of 82.
- `stage2-3-console` (not in this tree: it holds host details)
  sha256 715adc327ccb2d29bc6a023fed9b8be8717b55ec2ce0e1feb48006ac8b5a54ac
  Shows: the third rehearsal, without the owner's anchor, on this freeze list, with the ten plants of this tree:
  87 of 87; every failing plant stopped at the module and line its prediction named.
- `probe-1-console` and `probe-2-console` (not in this tree: they hold host details)
  sha256 234109607b0ff8e0fba30416a2e98a41a107e6c3bc3386178698311631cbda22 and
  4b0f035d291b691cc42ac9dc707766455c49594f70380edf1eb0309f250d3334
  Shows: where each candidate plant is refused, module, line and characters, nine and four plants.
- `probe-3-console` (not in this tree: it holds host details)
  sha256 35a201f6b133307b8113bbfd64eb75cb3799ecfcd89fad7c739f6e4a311baaf0
  Shows: on 219 sample patterns, by Coq's evaluation, where planted statements disagree with the kernel: the plant
  that asks CRQ_NEAREST at every pattern is false at the infinities and NaNs; two candidate limb plants agreed with crq
  at every sample and were not taken.
- `probe-4-console` (not in this tree: it holds host details)
  sha256 780d863310364e34925ab6ed21ae66c197d92c084f1114abc1e5e00351ca5b88
  Shows: on 2,007 sample patterns, by Coq lemmas checked with Print Assumptions, that the plants `nowrap-domain`,
  `prem-nonfinite` and `sub-borrow` state something false (the last at 1,156 of the 2,007).
  Does not show (the four probes): anything the gate checks; they placed and judged the plants.

## sincos32c: the hosted long gate's first run (`kernel/records/sincos32c/hosted-1/`)

The long gate of `kernel/longgate/sincos32c/` ran on GitHub's hosted runners, in CI's image, by the workflow
`.github/workflows/longgate-sincos32c.yml`, started by hand on main (rulings HT-1 (a), HL-1 (a), HL-2 (a) and
HL-3 (a)): run 49503315928 of this repository's Actions, on main dabd37fa6f6d4bad3b041f02f2533eec070b9feb, attempt
1, from 09:01:52Z to 09:44:31Z on 2026-12-15, its 22 jobs (the inventory and judge, 20 parts, the assembly) each a
success. Between that commit and the one that adds this section, none of the long gate's inputs changed: no file
under `kernel/longgate/`, `kernel/coq/sincos32c/`, `kernel/coq/gate/` or `ci/mathkernel/`, nor the workflow
(compared by git on 2026-12-15). The three files below
are the assembly job's artifact, `longgate-assembly-attempt1`, downloaded once on 2026-12-15 and kept byte for byte
(ruling RH-1 (a)). They hold the image's id, the runner's processor count and the container's memory peak, figures of
GitHub's runner, and no detail of the authors' host. The run's other artifacts (the 20 parts' consoles and compiled
slices, the inventory and the judge) and its logs are not in this tree; GitHub keeps them until 2027-03-15.

- `kernel/records/sincos32c/hosted-1/verdict.txt` (in this tree), the verdict of
  `kernel/longgate/sincos32c/check_split.py` over the run's 21 consoles
  sha256 27252413885f4141e4854096e8f0f2f7a854688c096a0261f49bff9f768dafbe
  Shows: "LONG GATE SPLIT HELD: 13 of 13 rows": 20 parts for 20 families; 160 slices, each once, exit 0; the 160
  compiled slices uploaded and loaded; one CRQ_NDefs and one image over the 21 consoles; the assembly
  `CRQ_Slices.v` with exit 0, its Print Assumptions naming the four axioms of
  `kernel/coq/gate/expected-pa-flocq4.txt` and no other; the probe and the canary each accepted where true and
  refused where false.
  Does not show: the 20 parts' consoles, which it read (not in this tree); coqchk's strict check, which has run on
  one host only (`BOUNDARIES.md` row B120); that `check_split.py` reads the consoles right.
- `kernel/records/sincos32c/hosted-1/assembly.txt` (in this tree), the assembly job's console
  sha256 cca41010d992254082078bcaa12e74ffb1dd9013c7982306f7cf4f30e09014b9
  Shows: the image's id; the 19 sources compiled again in a fresh tree, each with exit 0; the 160 slices kept as
  the parts compiled them; the 345 files of that tree by sha256, of which the 185 that are not compiled slices
  equal, file for file, the tree `kernel/longgate/sincos32c/make_tree.py` builds from this tree (compared by
  sha256 on 2026-12-15, the comparison's console sha256
  23073c917f05f809393a28edaa8f1066c700499f0313131a1ead1f33689dc3f8, not in this tree); the assembly's Print
  Assumptions; the probe and the canary.
  Does not show: the slices' compiles, which ran in the parts (their consoles are not in this tree).
- `kernel/records/sincos32c/hosted-1/toolchain.json` (in this tree), the assembly job's toolchain check
  sha256 1e587d0c670d8998036b443cf7d2e3e22da8e2a584ed0539a3183a91aa9226de
  Shows: "TOOLCHAIN HELD: 9 of 9 rows" against `ci/mathkernel/EXPECTED-TOOLCHAIN.txt` (sha256
  fde0bdb465ace340f2033fe5f77242d3edff0569ed4a3dbcece695b0baefe8c8, the file as this tree holds it): Coq 8.20.1,
  Flocq 4.2.1, the sha256 of coqc, coqchk, the opam switch's export and the image's Python.
  Does not show: the 20 part jobs' own toolchain checks (in their job logs only, not in this tree); anything about
  another image.

## `kernel/records/examples/`

Added on 2026-12-25 with the plain examples of the statements; `EXAMPLES.md` there is the page for readers, and
`SHA256.txt` names each file there but itself and the console.

- `kernel/records/examples/console-1.txt` (in this tree)
  sha256 5d10fd9d4945605064bc25ac5832cd8658921cac19491b973fc54622fe366c45
  Shows: the folder's own check, one whole run on the authors' host: every row held, the planted faults refused.
  Does not show: that the page's words say what the facts say, or anything about a compiler or a processor.
- `kernel/records/examples/console-2.txt` (in this tree)
  sha256 eb941ecf766c95d0d960b209efd37d421ed5df74771dacdcccc6c7fa31ec17a3
  Shows: the same check after the example files of `rsqrt32cr` and `raise32` came in, one whole run.
  Does not show: the same.
- `kernel/records/examples/console-3.txt` (in this tree)
  sha256 0fedcfded38064529f6d44426be3af186ef64f1a0d4845872a4acb0284c63ff3
  Shows: the same check after the example files of `sf64c` and `mulhi128` came in, one whole run.
  Does not show: the same.

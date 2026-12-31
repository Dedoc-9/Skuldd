<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Theorems

Every proved claim of the kernel, in one place. Whatever else Skuldd's own documents call proved or refuted in Coq is
listed under the table, is a step of a listed proof or the work of others, or was checked on a planted file outside this
tree. The imported documents of `orlog/` and `verdandi/`, and comments inside frozen files, keep their own words.

- A **statement file** is the claim: read it, not a summary of it, together with the files of definitions that it
  imports. Its sha256 is in its folder's freeze list (`FROZEN4.txt`, or `FROZEN5.txt` in the `noaxiom` tier).
- The **closing theorem** is the proof's name. Each folder's `Identity.v` types it by the statement, so Coq itself
  checks that the proof proves exactly that statement.
- The folders are in three tiers. The closing theorems of a folder of the `flocq4` tier, taken together, rest on exactly
  four axioms of Coq's standard library: `ClassicalDedekindReals.sig_not_dec`,
  `ClassicalDedekindReals.sig_forall_dec`, `FunctionalExtensionality.functional_extensionality_dep` and
  `Classical_Prop.classic`; the tier's gate is `kernel/coq/gate/gate4.py`. Those of the `reals2` tier (`sightline` and
  `onewall`) rest on exactly two of these, `ClassicalDedekindReals.sig_forall_dec` and
  `FunctionalExtensionality.functional_extensionality_dep`; its gate is the same script. Those of the `noaxiom`
  tier (the folders `rayline7`, `rayline7s`, `rayline7w`, `cubicsign`, `cubesum7`, `cubicclass`, `cubicacf`, `mulhi128`,
  `walk64` and `xmul64`) rest on none: the tier's gate, `kernel/coq/gate/gate5.py`, accepts only the line "Closed under
  the global context".
- **Approved as stated** means proved, and read by the owner, who confirms that each statement says what they meant
  and is as designed. **Candidate** means proved, and not yet read by the owner as approved. `README.md` says, under
  Proved, which statement is which. Who outside the authors has read one: `docs/GUARANTEES-LEDGER.md`, Outside reading.
- **Where each proof stops** (an input class it does not cover, a model it abstracts, a layer it does not reach, or
  a trust it rests on), what covers the part beyond and where proof picks up again: the boundary map,
  `BOUNDARIES.md`, one row per stop. `tools/ci/check_boundaries.py` holds every statement of the proved table below
  to a well-formed row there; it does not show that a row is true.

## The law of the turns kernel: stated, NOT PROVEN IN THIS TREE

| Statement | Status | Its theorem, once proved |
|---|---|---|
| `SINCOS32_LAW`: sine and cosine of 2πx on 32-bit patterns, the two conversions, the NaN pattern, the sign of every zero, on a finite input every intermediate finite and moderate | **stated, not proven in this tree**; withheld from this tree until an independent reviewer has written a blind formalisation of the same convention and a gated proof shows that the law implies it (`BOUNDARIES.md` row B050) | `MKF.sincos32law.Closed.sincos32_law_holds`, in `kernel/coq/sincos32law/Closed.v`, typed by `kernel/coq/sincos32law/Identity.v`; it will be the first row below |

## Proved

Each folder has a gate, a script that compiles and checks its proofs. The last column of the table is the gate's verdict
on the authors' host, in a pinned container with no network, whose recipe is not in this tree. The Linux CI runs every
folder's gate on every push and pull request, unless GitHub skips the run, an earlier job fails or a newer push stops
it; `docs/engineering/MATHKERNEL-LINUX-CI.md` lists runs that held, and the folders for which none is cited. The table's
paths are under `kernel/coq/`.

`SINCOS32_CR_OF_CLEAR` and `SINCOS32_CR_JOINED_OF_CLEAR` say what holds if the finite check CRQ_CLEAR holds. No
folder's gate makes that check. The long gate does, and ends with `SINCOS32_CR` itself, without the condition:
`kernel/longgate/sincos32c/README.md` says where and how often (`BOUNDARIES.md` row B119). `CRQF_FAST` needs no such
condition: it says that a faster text gives the bits of the same kernel, not that these are the nearest numbers.

<details>
<summary>What the gate counts and the harness show, when each gate ran, and where its console is (MEASURED)</summary>

**What a gate counts.** Each gate compiles its folder and the folders it depends on, has Coq check the closing theorem
against the statement that the folder's `Identity.v` names (`tools/ci/inventory.py` holds that name to the table of
proved statements), reads Print Assumptions, rechecks the compiled files with coqchk and refuses every plant (a
deliberately changed file) of its folder. The table splits each count. A source file counts twice (it compiles, and it
passes the recheck), a generated file once (it is what its generator prints) and a plant once. The last column counts
the rows about the run as a whole; in the `noaxiom` tier seven of them test the gate's own reader. A row for another
folder's file that the closing theorem does not load says nothing about that theorem. The numbers are computed from the
`gate.json` files and from what each file imports.

| Folder | Counted rows | For other folders | Of those, generated files | Of those, files its closing theorem does not load | Own sources | Own generated files | Plants | The run as a whole |
|---|---|---|---|---|---|---|---|---|
|`f32`|20|0|0|0|6|0|4|10|
|`p32`|35|6|0|2|12|1|6|10|
|`p32r`|41|19|1|4|6|0|6|10|
|`exp32`|47|19|1|6|10|1|7|10|
|`exp32r`|54|30|2|8|8|1|5|10|
|`ieee64`|148|45|3|10|16|39|38|10|
|`sin32`|75|25|1|6|10|16|14|10|
|`cos32`|103|51|17|23|10|17|15|10|
|`log32`|73|25|1|6|10|15|13|10|
|`sincos32`|134|78|34|41|12|18|16|10|
|`compose`|145|100|42|55|6|15|14|10|
|`sincos32i`|290|183|93|124|10|44|43|10|
|`sincos32z`|288|237|137|172|8|17|16|10|
|`sincos32n`|131|108|52|60|6|0|7|10|
|`exp32a`|68|45|3|14|6|0|7|10|
|`floor32`|266|237|137|202|10|0|9|10|
|`ceil32`|266|237|137|202|10|0|9|10|
|`rti32`|296|257|137|214|12|0|17|10|
|`order32`|296|257|137|206|8|0|21|10|
|`bits32`|296|257|137|206|14|0|15|10|
|`fclink`|294|257|137|206|12|1|14|10|
|`dxsqrt32`|55|6|0|4|28|2|9|10|
|`sqrt32cr`|50|19|1|10|6|8|7|10|
|`sincos32c`|88|0|0|0|54|14|10|10|
|`sincos32j`|101|74|14|19|8|0|9|10|
|`hypot32c`|139|100|42|72|8|11|10|10|
|`rsqrt32cr`|78|19|1|10|28|11|10|10|
|`raise32`|241|144|68|96|54|17|16|10|
|`sf64`|105|0|0|0|66|15|14|10|
|`sf64f`|381|338|152|243|12|11|10|10|
|`sf64c`|153|81|15|17|32|16|14|10|
|`rayline7`|28|0|0|0|8|0|3|17|
|`rayline7s`|34|8|0|4|8|0|1|17|
|`rayline7w`|36|8|0|4|8|0|3|17|
|`cubicsign`|28|0|0|0|8|0|3|17|
|`cubesum7`|28|0|0|0|8|0|3|17|
|`cubicclass`|29|0|0|0|8|0|4|17|
|`cubicacf`|34|8|0|4|8|0|1|17|
|`mulhi128`|110|0|0|0|56|22|15|17|
|`walk64`|58|0|0|0|10|16|15|17|
|`sightline`|55|0|0|0|16|15|14|10|
|`onewall`|51|0|0|0|12|15|14|10|
|`every32`|611|529|225|292|40|17|15|10|
|`side32`|651|586|242|331|26|15|14|10|
|`sincos32c_fast`|138|68|14|21|34|15|11|10|
|`xmul64`|96|26|16|24|8|23|22|17|
|`basic32`|699|586|242|395|18|43|42|10|

**What this does not show.** It does not show that a statement is the right one, or anything on another Coq release. A
refusal shows that the gate rejects a planted file, not that the plant's claim is false. Coq has refuted 45 of the 59
plants of `sincos32i` and `sincos32z` (`kernel/hardening/plants/PLANT-LABELS.md`). For each of the 585 plants of all
folders `kernel/coq/PLANT-REASONS.tsv` says why its gate refuses it. Of the 359 of the first 33 folders, 246 change what
is claimed, and a program found that claim false for 226 of these, while it is still true for 20, of which 8 change only
a blank or a comment; 6 change a step of a proof; and 107 rest on something unproved, or on a smaller claim under the
old name. The statement of `dxsqrt32` is about a Coq model of the kernels: no row of its gate compiles the header or
runs DXC, a driver or a GPU. That its part `DX_INDEPENDENT` rests on no axiom was seen in one run outside the gate
(MEASURED, `kernel/records/dxsqrt32/dx8-pa1-console.txt`). The work of the proof of `sqrt32cr` is Flocq's theorem
`round_round_sqrt_FLT` (`docs/engineering/SQRT32CR.md`), and that of `narrow` in `p32`, from 2^-126 up, Flocq's
`Veltkamp_Even`.

**The minimal harness** (`kernel/hardening/harness/harness.py`) trusts less of the tree than a gate does: it runs none
of its scripts, only coqc and coqchk on its sources, and it reads the whole of one coqchk summary, axioms included. It
tries no plant. It has run on `sincos32i` and `sincos32z` only, and it held there, with the owner's own sha256 of their
freeze lists. The folder `ieee64` also has a gate of its own, `kernel/coq/ieee64/gate_ieee64.py`; its row below gives
that gate's count first. CI does not run it.

**When each gate ran on the authors' host, and where its console is.** Days from `sin32` on are UTC. A console that
is not in this tree is named by its sha256 where one is recorded.

| Ran on | Folder | Console |
|---|---|---|
| 2026-11-14 to 2026-11-16 | `f32`, `p32`, `p32r`, `exp32`, `exp32r`, `ieee64` | in Verðandi's copies of these folders, under `verdandi/mathkernel/F32/` |
| 2026-11-16 | `sin32` | not in this tree: `d05404137b853e92c909e70edbf7841343ecb93ace16d54fb0bb6fe40f4cebda` |
| 2026-11-16 | `cos32` | not in this tree: `00306a97cc9e5c8fcab0717dc1d20f24175845a69025c955b48ca3c27f6cd146` |
| 2026-11-16 | `log32` | not in this tree: `cb8b3d64cb50c33dc2d08d0d85d9e39d29de787140e115c41d8853674574f273` |
| 2026-11-16 | `sincos32` | not in this tree: `358948edf9d231bebc5aeefe9f5bdb06bf25b2dd546717d1f0fbd35f439a51e0` |
| 2026-11-16 | `compose` | not in this tree: `b826f40a0f52166e63def2aa055ba06aeb06951c6be4f601dd7ead938c64959a` |
| 2026-11-17 | `sincos32i` | not in this tree: `693194718a896567359a1aa0661370e36a934cc95ae6c6b9f90272a0441fc749` |
| 2026-11-17 | `sincos32z` | not in this tree: `ce096a1f75a7364ac2ac73597689043357efdc9234edae18e5508f7e44df3c25` |
| 2026-11-21 | `sincos32n` | not in this tree: `a8041676bed7fb4c2ab474be8b437d14a714a6bcfb9d0ee29d9cdca3b71dcf67` |
| 2026-11-21 to 2026-11-22 | `exp32a` | not in this tree: `ac8d9c1e2370c4b96f583b6fbc40d9ec00efa82b92c32bcf79eaafd8b14bafe4` |
| 2026-11-21 | `floor32` | not in this tree: `865df7114b46e709bf0d534cbfb05d23a146674115a73dd56597b50b886934a0` |
| 2026-11-21 | `ceil32` | not in this tree: `bc58977215f134dd6d58cdee69346f25170888d3ff0a7a2a5bcec710ea213b30` |
| 2026-11-22 | `rti32` | not in this tree: `162a298f2e3dcf13d38d95f8fae9ec2c1100ba0fc8a65b5a18697f8997cd130c` |
| 2026-11-22 | `order32` | not in this tree: `0188ae9d2ec58f187ec4e16c8f563fc55be338532b2a33d65fdc47caa436fc51` |
| 2026-11-22 | `bits32` | not in this tree: `aaa537712ed9b44562fa0005dd8189cea8b520cd419f5eefcabd71e639bca71e` |
| 2026-11-22 | `fclink` | not in this tree: `3ef62dbc315449497dd8b6d54037b28645e6af1af815b665489ab1eef1b9371e` |
| 2026-12-01 | `dxsqrt32` | `kernel/records/dxsqrt32/f-gate1-console.txt` |
| 2026-12-05 | `sqrt32cr` | `kernel/records/sqrt32cr/gate1-console.txt` |
| 2026-12-07 | `sincos32c` | `kernel/records/sincos32c/gate1-console.txt` |
| 2026-12-18 | `sincos32j` | not in this tree: `43f40b309ae792ad8611e790f3faa5e7a9b832a9895a7c8eab57ed3a10989b44` |
| 2026-12-24 | `hypot32c` | not in this tree: `2a128d6e16e24c5a77039e5f899c7a3a730957773c52c1043549ff9e6875235a` |
| 2026-12-25 | `rsqrt32cr` | not in this tree: `8ceb1157705a9acdea288d0e9e0864cfafe163910e5bd75e2a1ed0450ba0fe99` |
| 2026-12-24 | `raise32` | not in this tree: `74295097edb868d42900cde8837c40f897b380ce6c38cb1c36953ee3e1853d92` |
| 2026-12-28 | `sf64` | not in this tree: `302b283bc5dae79951b853f11a01bde73dcdbb5bc2fd4449b407612db75f8512` |
| 2026-12-28 | `sf64f` | not in this tree: `164f8feb6f052217cf0b66db7ea6ad9c693ecd8ef7ce245c3b5e30f23171e022` |
| 2026-12-28 | `sf64c` | not in this tree: `69f1fcc3b086a33a7b3f44ea95a3117450720fdafccfff839b1e7993d00def13` |
| 2026-12-14 | `rayline7`, `rayline7s`, `rayline7w` | `kernel/records/rayline7/consoles/s12-g5-run1.txt` |
| 2026-12-15 | `cubicsign` | not in this tree: `c9ab8db47969fab1fb838e706dbf34dec7da71561a6d4d6f09515faeb865fa66` |
| 2026-12-16 | `cubesum7` | not in this tree: `ebd5db4a1b715e986d15ff0a61b18cd46c6b459ba8d2d2ea451ef6606941bbd2` |
| 2026-12-16 to 2026-12-17 | `cubicclass`, `cubicacf` | not in this tree: `0001d18b5c5a310a56f08b38ed16acf04a0117ccea0df67418ccca8a975e046d` |
| 2026-12-28 | `mulhi128` | not in this tree: `6a85ce99321ac30fcad2f672d303853a1754e2e40900ccd0e3181d78109a7ca6` |
| 2026-12-30 | `walk64` | not in this tree: `5e9f1c00025ecc637445dca25e97da329b999c69921dbd7eeea7239a48a32050` |
| 2026-12-30 | `sightline` | not in this tree: `0f068cdac0257d221ddca0d7aaa816400ba1897a2738d31a81179d747bbc2630` |
| 2026-12-29 | `onewall` | not in this tree: `1eeaf6cd98e66f21b984af647c154dbb30d232c4453b1f0dfdd8416940aedac9` |
| 2026-12-30 | `every32` | not in this tree: `df1f9a1dd3de1ee576db14b6ff443812d1be105c0571c94d7fb699d9adfd2a25` |
| 2026-12-30 | `side32` | not in this tree: `c90228ec0f7130e4b7c58592a93767bf4c75bcf8eb02a05d3b3224465f2c9208` |
| 2026-12-30 | `sincos32c_fast` | not in this tree: `1b377f29f89ccb45713818cff63cf00b6145676ea754965f6b02460f4624a638` |
| 2026-12-31 | `xmul64` | not in this tree: `e5a67b10cfcfa3e15c841da7d913c0a08abf47b0265c0d9e93683bbff4d47493` |
| 2026-12-31 | `basic32` | not in this tree: `fa3aa82fc439640b8d2e7388003d78139380977fa9f2f9123ca29069283d0eb2` |

Each run was given the sha256 of its folder's freeze list as its anchor (`kernel/coq/ANCHORS.md`); for the first
thirteen folders the authors had computed it, not the owner, who computed those of `sincos32i` and `sincos32z` after
these runs and got the same values; so it was with `walk64`, `sightline`, `onewall`, `every32`, `side32`,
`sincos32c_fast`, `xmul64` and `basic32`. The runs of `sincos32n` and of every later folder were on copies of
`kernel/coq` that differed from this tree only in files those gates do not judge. `kernel/records/INDEX.md` lists the
consoles of `sincos32n` to `sincos32c` and other gate runs of these folders, the red ones named as red.

</details>

| Folder | Statement (`MKF.` …) | Statement file | Closing theorem (`MKF.` …) | Gate |
|---|---|---|---|---|
| `f32` | `f32.F32_Statement.F32_REL` | `f32/F32_Statement.v` | `f32.F32.F32_rel` | 20 of 20 |
| `p32` | `p32.P32_Statement.T32`, `SQRT32`, `RSQRT32`, `HYPOT32` | `p32/P32_Statement.v` | `p32.T32.T32_proof`, `p32.Funcs.sqrt32_faithful`, `p32.Funcs.rsqrt32_faithful`, `p32.Hypot.hypot32_faithful` | 35 of 35 |
| `p32r` | `p32r.P32R_Statement.P32R` | `p32r/P32R_Statement.v` | `p32r.Range.p32r` | 41 of 41 |
| `exp32` | `exp32.EXP32_Statement.EXP32` | `exp32/EXP32_Statement.v` | `exp32.Exp32.exp32_faithful` | 47 of 47 |
| `exp32r` | `exp32r.RANGE_Statement.EXP32_RANGE`, `EXP32_SHARP` | `exp32r/RANGE_Statement.v` | `exp32r.Range.exp32_range`, `exp32r.Range.exp32_sharp` | 54 of 54 |
| `ieee64` | `ieee64.IEEE64_Statement.IEEE64` | `ieee64/IEEE64_Statement.v` | `ieee64.Closed.ieee64_holds` | 13 of 13 of its own gate; 148 of 148 of gate4 on a copy |
| `sin32` | `sin32.SIN32_Statement.SIN32_ALL` | `sin32/SIN32_Statement.v` | `sin32.Sin32.sin32_all` | 75 of 75 |
| `cos32` | `cos32.COS32_Statement.COS32_ALL` | `cos32/COS32_Statement.v` | `cos32.Cos32.cos32_all` | 103 of 103 |
| `log32` | `log32.LOG32_Statement.LOG32_ALL` | `log32/LOG32_Statement.v` | `log32.Log32.log32_all` | 73 of 73 |
| `sincos32` | `sincos32.SINCOS32_Statement.SINCOS32_ALL` | `sincos32/SINCOS32_Statement.v` | `sincos32.Sincos32.sincos32_all` | 134 of 134 |
| `compose` | `compose.COMPOSE_Statement.COMPOSE` | `compose/COMPOSE_Statement.v` | `compose.Compose.compose_holds` | 145 of 145 |
| `sincos32i` | `sincos32i.SINCOS32_IEEE_Statement.SINCOS32_IEEE` | `sincos32i/SINCOS32_IEEE_Statement.v` | `sincos32i.Closed.sincos32_ieee_holds` | 290 of 290; harness 8 of 8 |
| `sincos32z` | `sincos32z.SINCOS32_IEEE_Zero_Statement.SINCOS32_IEEE_ZERO` | `sincos32z/SINCOS32_IEEE_Zero_Statement.v` | `sincos32z.Closed.sincos32_ieee_zero_holds` | 288 of 288; harness 8 of 8 |
| `sincos32n` | `sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO` | `sincos32n/SINCOS32_NONZERO_Statement.v` | `sincos32n.Nonzero.sincos32_nonzero` | 131 of 131 |
| `exp32a` | `exp32a.EXP32_ADJ_Statement.EXP32_ADJ` | `exp32a/EXP32_ADJ_Statement.v` | `exp32a.Exp32Adj.exp32_adj` | 68 of 68 |
| `floor32` | `floor32.FLOOR32_Statement.FLOOR32` | `floor32/FLOOR32_Statement.v` | `floor32.Closed.floor32_holds` | 266 of 266 |
| `ceil32` | `ceil32.CEIL32_Statement.CEIL32` | `ceil32/CEIL32_Statement.v` | `ceil32.Closed.ceil32_holds` | 266 of 266 |
| `rti32` | `rti32.RTI32_Statement.RTI32` | `rti32/RTI32_Statement.v` | `rti32.Closed.rti32_holds` | 296 of 296 |
| `order32` | `order32.ORDER32_Statement.ORDER32` | `order32/ORDER32_Statement.v` | `order32.Closed.order32_holds` | 296 of 296 |
| `bits32` | `bits32.BITS32_Statement.BITS32` | `bits32/BITS32_Statement.v` | `bits32.Closed.bits32_holds` | 296 of 296 |
| `fclink` | `fclink.FCLINK_Statement.FCLINK` | `fclink/FCLINK_Statement.v` | `fclink.Closed.fclink_holds` | 294 of 294 |
| `dxsqrt32` | `dxsqrt32.DXSQRT32_Statement.DXSQRT32` | `dxsqrt32/DXSQRT32_Statement.v` | `dxsqrt32.DXSQRT32_Closed.DXSQRT32_proved` | 55 of 55 |
| `sqrt32cr` | `sqrt32cr.SQRT32CR_Statement.SQRT32_CR` | `sqrt32cr/SQRT32CR_Statement.v` | `sqrt32cr.SQRT32CR.sqrt32_cr` | 50 of 50 |
| `sincos32c` | `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR`, `sincos32c.CRQ_NoWrap_Statement.CRQ_NOWRAP`, `sincos32c.CRQL_Limb_Statement.CRQL_LIMB`, `sincos32c.CRQ_Value_Statement.CRQ_VALUE_FLOCQ` | `sincos32c/SINCOS32_CR_Statement.v`, `sincos32c/CRQ_NoWrap_Statement.v`, `sincos32c/CRQL_Limb_Statement.v`, `sincos32c/CRQ_Value_Statement.v` | `sincos32c.Closed.sincos32_cr_of_clear_holds`, `sincos32c.Closed.crq_nowrap_holds`, `sincos32c.Closed.crql_limb_holds`, `sincos32c.Closed.crq_value_flocq_holds` | 88 of 88 |
| `sincos32j` | `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR` | `sincos32j/SINCOS32_CR_Joined_Statement.v` | `sincos32j.Closed.sincos32_cr_joined_of_clear_holds` | 101 of 101 |
| `hypot32c` | `hypot32c.HYPOT32C_Statement.HYPOT32C_CR` | `hypot32c/HYPOT32C_Statement.v` | `hypot32c.IEEE.HYPOT32C_CR_proved` | 139 of 139 |
| `rsqrt32cr` | `rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR` | `rsqrt32cr/RSQRT32CR_Statement.v` | `rsqrt32cr.Final.RSQRT32_CR_proved` | 78 of 78 |
| `raise32` | `raise32.RAISE32_Statement.RAISE32` | `raise32/RAISE32_Statement.v` | `raise32.Final.RAISE32_proved` | 241 of 241 |
| `sf64` | `sf64.SFW_Statement.SFW_CLZ`, `sf64.SFW_Statement.SFW_RANGE`, `sf64.SFW_Statement.SFW_ADD`, `sf64.SFW_Join_Statement.SFW_ADD_32`, `sf64.SFW_Join_Statement.SFW_ADD_64`, `sf64.SFS_Statement.SFS_SUB`, `sf64.SFS_Statement.SFS_NEG`, `sf64.SFS_Statement.SFS_ABS`, `sf64.SFS_Statement.SFS_CMP`, `sf64.SFS_Statement.SFS_ASK`, `sf64.SFS_Statement.SFS_WIDEN`, `sf64.SFS_Statement.SFS_NARROW`, `sf64.SFS_Statement.SFS_64`, `sf64.SFS_Statement.SFS_RANGE`, `sf64.SFM_Statement.SFM_MUL32`, `sf64.SFM_Statement.SFM_MUL64`, `sf64.SFM_Statement.SFM_MUL`, `sf64.SFM_Statement.SFM_MUL_64`, `sf64.SFM_Statement.SFM_RANGE`, `sf64.SFQ_Statement.SFQ_DIV`, `sf64.SFQ_Statement.SFQ_ROOT`, `sf64.SFQ_Statement.SFQ_64`, `sf64.SFQ_Statement.SFQ_RANGE` | `sf64/SFW_Statement.v`, `sf64/SFW_Join_Statement.v`, `sf64/SFS_Statement.v`, `sf64/SFM_Statement.v`, `sf64/SFQ_Statement.v` | `sf64.SFP_Proof.SFW_CLZ_proved`, `sf64.SFP_Proof.SFW_RANGE_proved`, `sf64.SFA_Main.SFW_ADD_proved`, `sf64.SFA_Main.SFW_ADD_32_proved`, `sf64.SFA_Main.SFW_ADD_64_proved`, `sf64.SFS_Main.SFS_SUB_proved`, `sf64.SFS_Main.SFS_NEG_proved`, `sf64.SFS_Main.SFS_ABS_proved`, `sf64.SFS_Main.SFS_CMP_proved`, `sf64.SFS_Main.SFS_ASK_proved`, `sf64.SFS_Main.SFS_WIDEN_proved`, `sf64.SFS_Main.SFS_NARROW_proved`, `sf64.SFS_Main.SFS_64_proved`, `sf64.SFS_Range.SFS_RANGE_proved`, `sf64.SFM_Proof.SFM_MUL32_proved`, `sf64.SFM_Proof.SFM_MUL64_proved`, `sf64.SFM_Proof.SFM_MUL_proved`, `sf64.SFM_Proof.SFM_MUL_64_proved`, `sf64.SFM_Proof.SFM_RANGE_proved`, `sf64.SFQ_Proof.SFQ_DIV_proved`, `sf64.SFQ_Proof.SFQ_ROOT_proved`, `sf64.SFQ_Proof.SFQ_64_proved`, `sf64.SFQ_Proof.SFQ_RANGE_proved` | 105 of 105 |
| `sf64f` | `sf64f.SFC_Statement.SFC_CARRY`, `sf64f.SFC_Statement.SFC_TEXT`, `sf64f.SFC_Statement.SFC_ROUND`, `sf64f.SFC_Statement.SFC_MATCH`, `sf64f.SFC_Statement.SFC_TMATCH`, `sf64f.SFC_Statement.SFC_NINE`, `sf64f.SFC_Statement.SFC_PATH` | `sf64f/SFC_Statement.v` | `sf64f.SFC_Carry.SFC_CARRY_proved`, `sf64f.SFC_Carry.SFC_TEXT_proved`, `sf64f.SFC_Proof.SFC_ROUND_proved`, `sf64f.SFC_Proof.SFC_MATCH_proved`, `sf64f.SFC_Proof.SFC_TMATCH_proved`, `sf64f.SFC_Proof.SFC_NINE_proved`, `sf64f.SFC_Proof.SFC_PATH_proved` | 381 of 381 |
| `sf64c` | `sf64c.SFX_Statement.SFX_ALL`, `sf64c.SFX_IEEE_Statement.SFX_PRINTED`, `sf64c.SFX_IEEE_Statement.SFX_IEEE` | `sf64c/SFX_Statement.v`, `sf64c/SFX_IEEE_Statement.v` | `sf64c.SFX_Proof.SFX_ALL_proved`, `sf64c.SFX_IEEE.SFX_PRINTED_proved`, `sf64c.SFX_IEEE.SFX_IEEE_proved` | 153 of 153 |
| `rayline7` | `rayline7.RAYLINE7_Statement.RAYLINE7` | `rayline7/RAYLINE7_Statement.v` | `rayline7.Closed.rayline7_holds` | 28 of 28 |
| `rayline7s` | `rayline7s.RAYLINE7S_Statement.RAYLINE7S` | `rayline7s/RAYLINE7S_Statement.v` | `rayline7s.ClosedS.rayline7s_holds` | 34 of 34 |
| `rayline7w` | `rayline7w.RL7_CODE_Statement.RL7_CODE` | `rayline7w/RL7_CODE_Statement.v` | `rayline7w.Closed.rayline7w_holds` | 36 of 36 |
| `cubicsign` | `cubicsign.CUBICSIGN_Statement.CUBICSIGN` | `cubicsign/CUBICSIGN_Statement.v` | `cubicsign.Closed.cubicsign_holds` | 28 of 28 |
| `cubesum7` | `cubesum7.CUBESUM7_Statement.CUBESUM7` | `cubesum7/CUBESUM7_Statement.v` | `cubesum7.Closed.cubesum7_holds` | 28 of 28 |
| `cubicclass` | `cubicclass.CUBICCLASS_Statement.CUBICCLASS` | `cubicclass/CUBICCLASS_Statement.v` | `cubicclass.Closed.cubicclass_holds` | 29 of 29 |
| `cubicacf` | `cubicacf.CUBICACF_Statement.CUBICACF` | `cubicacf/CUBICACF_Statement.v` | `cubicacf.Closed.cubicacf_holds` | 34 of 34 |
| `mulhi128` | `mulhi128.MULHI128_Statement.MULHI128` | `mulhi128/MULHI128_Statement.v` | `mulhi128.MULHI128_Proof.MULHI128_proved` | 110 of 110 |
| `walk64` | `walk64.WALK64_Statement.WALK64` | `walk64/WALK64_Statement.v` | `walk64.Closed.walk64_holds` | 58 of 58 |
| `sightline` | `sightline.SIGHTLINE_Statement.SIGHTLINE` | `sightline/SIGHTLINE_Statement.v` | `sightline.Closed.sightline_holds` | 55 of 55 |
| `onewall` | `onewall.ONEWALL_Statement.ONEWALL` | `onewall/ONEWALL_Statement.v` | `onewall.Closed.onewall_holds` | 51 of 51 |
| `every32` | `every32.EVERY32_Statement.EVERY32`, `every32.DOT32_Statement.DOT32` | `every32/EVERY32_Statement.v`, `every32/DOT32_Statement.v` | `every32.Closed.every32`, `every32.ClosedDot.dot32` | 611 of 611 |
| `side32` | `side32.SIDE32_Statement.SIDE32` | `side32/SIDE32_Statement.v` | `side32.Closed.side32` | 651 of 651 |
| `sincos32c_fast` | `sincos32c_fast.CRQF_Fast_Statement.CRQF_FAST` | `sincos32c_fast/CRQF_Fast_Statement.v` | `sincos32c_fast.Closed.sincos32c_fast_holds` | 138 of 138 |
| `xmul64` | `xmul64.XMUL64_Statement.XMUL64` | `xmul64/XMUL64_Statement.v` | `xmul64.Closed.xmul64_holds` | 96 of 96 |
| `basic32` | `basic32.BASIC32_Statement.BASIC32` | `basic32/BASIC32_Statement.v` | `basic32.Closed.basic32` | 699 of 699 |

Coq has also checked the following. None of it is a statement of the table above:

- Under `kernel/hardening/`, on the authors' host only, with their consoles: 57 examples about `sincos32i` and
  `sincos32z`, 32 of them at and near ±2^106 (`big106/Big106.v`) and 25 elsewhere (`examples/Examples.v`),
  45 refutations of planted claims (`plants/stage3/`, listed in `plants/PLANT-LABELS.md`), and
  that `ieee64` and `sincos32i` use the same `narrow` (`r7-probes/NarrowProbe.v`).
- `dx_mc_agree`, in `kernel/coq/dxsqrt32/DXSQRT32_ModelCheck.v`: on the 4,105 tuples stored in that file, the Coq model
  of the Direct3D square-root kernels gives the tuples' values. That the core header, compiled as C, printed those
  tuples is measured, not checked by Coq (`docs/GUARANTEES-LEDGER.md` section 2).
- `kernel/records/examples/`: from 42 of the 56 statement files that the table above names, plain facts, such as the
  computed square root of 2, derived from the statement and not from its proof (`EXAMPLES.md` there tells some of them
  in words, and `plants.json` says why the other fourteen, and `mulhi128/PC_Mulhi_Statement.v`, have none). 768
  facts; those of two statements hold only given CRQ_CLEAR, and four facts of RAISE32 only given RAISE32_CLEAR.
- `CRQ_CLEAR_proved`: the finite check CRQ_CLEAR holds; and from it `SINCOS32_CR_proved`: the statement `SINCOS32_CR`
  of `sincos32c`, with no condition; both on the same four axioms. Only a run of the long gate compiles these proofs
  (`kernel/longgate/sincos32c/README.md`).
- Five functions of `kernel/coq/rayline7/Rayline7.v` equal those of its first version, on no axiom
  (`kernel/records/rayline7/probe/Probe7.v`; on one host; the console kept here is that of the probe's third run).

## Successors

A statement is never edited. A statement that adds to, narrows or replaces a proved one is a new statement, with a
statement name no other statement file defines, and it lands with its row in this table. The old statement keeps its row
above. `tools/ci/inventory.py` refuses a row here whose names are not statements of the proved table. A statement about
a new function, such as `HYPOT32C_CR`, has no row here. Nor have `DOT32` and `CRQF_FAST`, which are about new texts, and
`XMUL64`, about a product that no older statement names. Of the statements that landed in the same change as the one
they build on, only `RTI32`, `ORDER32`, `BITS32` and `FCLINK` have rows. The date is the day of the commit that added
the successor, in the authors' time zone.

| Old statement | Successor | Relation | What the successor still does not say | Date |
|---|---|---|---|---|
| `floor32.FLOOR32_Statement.FLOOR32` | `rti32.RTI32_Statement.RTI32` | adds | exception flags; signalling NaNs, NaN payloads or a NaN's sign; floor32's results on finite inputs whose value is not in format32; the widening of a binary32 input or the store of the result; a compiler, a processor or a program in any language | 2026-11-22 |
| `ceil32.CEIL32_Statement.CEIL32` | `rti32.RTI32_Statement.RTI32` | adds | exception flags; signalling NaNs, NaN payloads or a NaN's sign; ceil32's results on finite inputs whose value is not in format32; the widening of a binary32 input or the store of the result; a compiler, a processor or a program in any language | 2026-11-22 |
| `floor32.FLOOR32_Statement.FLOOR32` | `order32.ORDER32_Statement.ORDER32` | adds | finite inputs outside format32; anything a NaN carries, so IEEE 754's totalOrder where a NaN is compared; exception flags; the widening of a binary32 input or the store of the result; a compiler, a processor or a program in any language | 2026-11-22 |
| `ceil32.CEIL32_Statement.CEIL32` | `order32.ORDER32_Statement.ORDER32` | adds | finite inputs outside format32; anything a NaN carries, so IEEE 754's totalOrder where a NaN is compared; exception flags; the widening of a binary32 input or the store of the result; a compiler, a processor or a program in any language | 2026-11-22 |
| `floor32.FLOOR32_Statement.FLOOR32` | `bits32.BITS32_Statement.BITS32` | adds | which NaN the program returns for a NaN pattern; that the hardware's widening of a binary32 is widen32 or that its store returns that binary32; exception flags; totalOrder; a compiler, a processor or a program in any language | 2026-11-22 |
| `ceil32.CEIL32_Statement.CEIL32` | `bits32.BITS32_Statement.BITS32` | adds | which NaN the program returns for a NaN pattern; that the hardware's widening of a binary32 is widen32 or that its store returns that binary32; exception flags; totalOrder; a compiler, a processor or a program in any language | 2026-11-22 |
| `floor32.FLOOR32_Statement.FLOOR32` | `fclink.FCLINK_Statement.FCLINK` | adds | that the two strings of KernelText.v are the lines of fclink/sweep_fc2.c (a gate row checks that the generator prints KernelText.v from that program; no Coq term refers to a file); what the printed C text means in C, which is declared, not proved; exception flags; NaN payloads or which NaN a program returns; floor32's results on finite inputs whose value is not in format32; the widening of a binary32 input or the store of the result; anything about a C compiler, a processor or the sweep program around the printed lines | 2026-11-22 |
| `ceil32.CEIL32_Statement.CEIL32` | `fclink.FCLINK_Statement.FCLINK` | adds | that the two strings of KernelText.v are the lines of fclink/sweep_fc2.c (a gate row checks that the generator prints KernelText.v from that program; no Coq term refers to a file); what the printed C text means in C, which is declared, not proved; exception flags; NaN payloads or which NaN a program returns; ceil32's results on finite inputs whose value is not in format32; the widening of a binary32 input or the store of the result; anything about a C compiler, a processor or the sweep program around the printed lines | 2026-11-22 |
| `sincos32.SINCOS32_Statement.SINCOS32_ALL` | `sincos32n.SINCOS32_NONZERO_Statement.SINCOS32_NONZERO` | adds | where sin (2 pi x) or cos (2 pi x) is 0; how far from 0 a result that is not 0 is; that SINCOS32_ALL already implies it (BOUNDARIES.md row B041); anything at the IEEE level, so the shapes of sincos32i and sincos32z, a binary64 datum or the sign of a zero; an input that is not a number of the binary32 format; a program, a compiler, a machine or the floating-point control state | 2026-11-22 |
| `exp32.EXP32_Statement.EXP32` | `exp32a.EXP32_ADJ_Statement.EXP32_ADJ` | adds | binary32 inputs above XNEXT (11629080 / 131072, the binary32 number after XMAX); the graph g_exp32 at XNEXT or above, or what an IEEE implementation returns there, such as an infinity or a flag; by how much exp XNEXT exceeds the finite range; a program, a compiler, a machine or the floating-point control state | 2026-11-22 |
| `exp32r.RANGE_Statement.EXP32_RANGE` | `exp32a.EXP32_ADJ_Statement.EXP32_ADJ` | adds | binary32 inputs above XNEXT (11629080 / 131072, the binary32 number after XMAX); the graph g_exp32 at XNEXT or above, or what an IEEE implementation returns there, such as an infinity or a flag; by how much exp XNEXT exceeds the finite range; a program, a compiler, a machine or the floating-point control state | 2026-11-22 |
| `p32.P32_Statement.SQRT32` | `sqrt32cr.SQRT32CR_Statement.SQRT32_CR` | adds | negative inputs, where Coq's square root is 0 and a machine's is NaN; infinite and NaN inputs; the sign of a zero result; the IEEE binary64 layer as a theorem (BOUNDARIES.md row B116); a program, a compiler, a machine or the floating-point control state | 2026-12-05 |
| `p32.P32_Statement.RSQRT32` | `rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR` | adds | inputs at or below 0, infinite and NaN inputs; the IEEE binary64 layer as a theorem (BOUNDARIES.md row B155); a program, a compiler, a machine or the floating-point control state | 2026-12-25 |
| `cubicsign.CUBICSIGN_Statement.CUBICSIGN` | `cubicclass.CUBICCLASS_Statement.CUBICCLASS` | adds | for which primes the classes are thin, which only CUBICSIGN states; that label 0 falls exactly on the cubes; the nine counts, when 2 is labelled 0, and that such L and M exist, for primes above 999; a program or a machine | 2026-12-16 |
| `sincos32c.SINCOS32_CR_Statement.SINCOS32_CR_OF_CLEAR` | `sincos32j.SINCOS32_CR_Joined_Statement.SINCOS32_CR_JOINED_OF_CLEAR` | adds | that CRQ_CLEAR holds; a rounding mode other than ties to even, and exception flags; the faithful kernel of `sincos32`, which is not raised; a program, a compiler, a machine or the floating-point control state | 2026-12-18 |
| `floor32.FLOOR32_Statement.FLOOR32` | `every32.EVERY32_Statement.EVERY32` | adds | a program text in C, HLSL or another language, a compiler or a machine; exception flags; the payload of a NaN | 2026-12-30 |
| `ceil32.CEIL32_Statement.CEIL32` | `every32.EVERY32_Statement.EVERY32` | adds | a program text in C, HLSL or another language, a compiler or a machine; exception flags; the payload of a NaN | 2026-12-30 |
| `sqrt32cr.SQRT32CR_Statement.SQRT32_CR` | `every32.EVERY32_Statement.EVERY32` | adds | another rounding mode; a program text in C, HLSL or another language, a compiler or a machine; exception flags; the payload of a NaN | 2026-12-30 |
| `rsqrt32cr.RSQRT32CR_Statement.RSQRT32_CR` | `every32.EVERY32_Statement.EVERY32` | adds | another rounding mode; a program text in C, HLSL or another language, a compiler or a machine; exception flags; the payload of a NaN | 2026-12-30 |
| `hypot32c.HYPOT32C_Statement.HYPOT32C_CR` | `every32.EVERY32_Statement.EVERY32` | adds | another rounding mode; a program text in C, HLSL or another language, a compiler or a machine; exception flags; the payload of a NaN | 2026-12-30 |
| `raise32.RAISE32_Statement.RAISE32` | `every32.EVERY32_Statement.EVERY32` | adds | that every input is clear of a halfway point, and so that exp, ln, sine and cosine are nearest everywhere; sine and cosine outside their ranges, which are answered with the NaN; another rounding mode; a program text in C, HLSL or another language, a compiler or a machine; exception flags; the payload of a NaN | 2026-12-30 |
| `sf64.SFW_Join_Statement.SFW_ADD_32` | `basic32.BASIC32_Statement.BASIC32` | adds | any format but that of 32 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFS_Statement.SFS_SUB` | `basic32.BASIC32_Statement.BASIC32` | adds | any format but that of 32 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFM_Statement.SFM_MUL` | `basic32.BASIC32_Statement.BASIC32` | adds | any format but that of 32 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFQ_Statement.SFQ_DIV` | `basic32.BASIC32_Statement.BASIC32` | adds | any format but that of 32 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFQ_Statement.SFQ_ROOT` | `basic32.BASIC32_Statement.BASIC32` | adds | any format but that of 32 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFS_Statement.SFS_CMP` | `basic32.BASIC32_Statement.BASIC32` | adds | any format but that of 32 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFS_Statement.SFS_NEG` | `basic32.BASIC32_Statement.BASIC32` | adds | any format but that of 32 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFS_Statement.SFS_ABS` | `basic32.BASIC32_Statement.BASIC32` | adds | any format but that of 32 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFS_Statement.SFS_WIDEN` | `basic32.BASIC32_Statement.BASIC32` | adds | any pair of formats but 32 and 64 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |
| `sf64.SFS_Statement.SFS_NARROW` | `basic32.BASIC32_Statement.BASIC32` | adds | any pair of formats but 32 and 64 bits; how the rest of an operation is computed; a program text, a compiler or a machine; exception flags; NaN payloads other than under sign and size; another rounding mode | 2026-12-31 |

## Checking a row yourself

In a copy of `kernel/coq` outside the repository (the compiled files are in no manifest, so `tools/check_manifests.py`
fails on a clone that holds them, and `git status` does not show them), in an image with Coq 8.20.1 and, for the
`flocq4` tier, Flocq 4.2.1 (`ci/mathkernel/Dockerfile` builds CI's): with `coqc -R . MKF`, compile the files of the
folders that the folder's `gate.json` names under `deps`, in that order, then the folder's own, each folder's in the
order of its `files`. The last one, `<folder>/Identity.v`, prints the axioms that the closing theorem rests on. Then
`coqchk -silent -o -R . MKF MKF.<folder>.Identity` rechecks it from the compiled files (coqchk shares Coq's kernel
code, so this is a second check, not an independent one). As one command, the folder's gate compiles the same sources,
reads the same assumptions and rechecks module by module (`coqchk -norec`): `README.md`, under Checking it yourself.
For a flocq4 folder that has a `Closed.v` the harness does so too, but with one recursive coqchk (`AGENTS.md`).

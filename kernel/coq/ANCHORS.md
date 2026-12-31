<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Anchors

An anchor is the sha256 of the folder's freeze list (`FROZEN4.txt`, or `FROZEN5.txt` for the noaxiom tier),
`kernel/coq/<folder>/FROZEN4.txt` or `kernel/coq/<folder>/FROZEN5.txt`; a gated folder is a folder of `kernel/coq/` that
holds a `gate.json`. A folder's gate is given its anchor and compares it with the freeze list it reads (the row
`freeze list is the anchored one` of `gate/gate4.py`, or of `gate/gate5.py` for the noaxiom tier), so a change that
rewrites both a folder's sources
and its freeze list fails against the anchor. That holds only when the anchor comes from outside the checkout being
judged: CI gives each gate the value of a repository Actions variable, `MK_ANCHOR_<FOLDER>` (the folder's name in
capitals). This file is not where that value comes from.

This file is the ledger of those values, kept in the tree so that a reader can compare them. The values of the first
thirteen folders below were set by the owner on 2026-11-17 local time (2026-11-18 UTC) as the repository's Actions
variables; those of the next four (`sincos32n`, `exp32a`, `floor32` and `ceil32`) were minted by the owner on
2026-11-18, and those of the four after them (`rti32`, `order32`, `bits32` and `fclink`) on 2026-11-22; the owner
sets these eight as Actions variables before the push that adds those folders. That of `dxsqrt32` was minted by the
owner on 2026-12-01; they set it as an Actions variable after the first CI run of the pull request that adds the folder
(ruling NP-22 (a)). That of `sqrt32cr` was minted by the owner on 2026-12-05; they set it as an Actions variable
before the first push of the pull request that adds the folder (ruling LS-4 (a)). That of `sincos32c` was minted
by the owner on 2026-12-07; they set it as an Actions variable on 2026-12-07 (UTC), before the first push of the
pull request that adds the folder (by their report). Those of `rayline7`, `rayline7s` and `rayline7w` were minted
by the owner on 2026-12-14 and set as Actions variables on 2026-12-14 (UTC), before the first push of the pull
request that adds the folders (by the owner's report). Each value
is the sha256 of the folder's freeze list (`FROZEN4.txt`, or `FROZEN5.txt` for the noaxiom tier) in this tree.
`tools/ci/inventory.py` checks that the table has
exactly one row per gated folder and none for another folder, that each row names its folder's variable and a
record, that no line outside the table reads as a table line and no line under it reads as one more row as GitHub
reads tables, that the file holds no block quote and no list item holding a bar, which its reader does not open (the
gate job's step reads this file with the inventory's own reader), that the whole file is written in the subset of
Markdown that script's header names (among its rules: no HTML after line 1, no second table, no backslash, no code
fence, no character outside printable ASCII, no left square bracket, no number sign before a blank or a line's end
but on a top-level heading's line, and no line of equals signs or hyphens only under a line that is not blank), and
that each value is the sha256 of that folder's
freeze list (`FROZEN4.txt`, or `FROZEN5.txt` for the noaxiom tier). A folder, its freeze list and its row here
changed together still pass that check: such a change fails only against the variable, which is why the variable, not
this file, is the anchor. This file is itself a CI judge file (`tools/ci/judge_digest.py`), so a change to its prose
or its Record column moves `MK_ANCHOR_CI` too.

`MK_ANCHOR_CI` is a further repository Actions variable: the CI judge digest of the reviewed tree
(`tools/ci/judge_digest.py`), which the owner sets after review. It anchors no folder, and this file holds no value for
it. So no gated folder may be named `ci`: the inventory refuses one, whose variable would be `MK_ANCHOR_CI`.

To check a row: `sha256sum kernel/coq/<folder>/FROZEN4.txt` (`FROZEN5.txt` for the noaxiom tier), then
compare with the row and with the variable in the
repository's settings (Secrets and variables, Actions, Variables).

| Folder | Variable | sha256 of the folder's freeze list (FROZEN4.txt, or FROZEN5.txt for the noaxiom tier) | Record |
|---|---|---|---|
| `f32` | `MK_ANCHOR_F32` | `53880a185dd4b23539f38a446d94f16dcb1f1cf1f69a061c78ec32c1f23ca002` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `p32` | `MK_ANCHOR_P32` | `9adba8eecba84425d258869e9a644622281644a1adcf4ebc40b147390ac7ee45` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `p32r` | `MK_ANCHOR_P32R` | `2fc8014ccb21d40bb0c9215cbeff931c45f4fc1831528eb6c52e9a07ee84cb5e` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `exp32` | `MK_ANCHOR_EXP32` | `68481fb907358ff7d76ab974246b42ed4a1eb1c7ebbe31abe309c97c03273fb8` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `exp32r` | `MK_ANCHOR_EXP32R` | `c7052646819b4e690ff7c85648f188643442e5701bedfd8fcbfd9151a1ad9b4a` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `ieee64` | `MK_ANCHOR_IEEE64` | `42e3891e153bafae200b7e3b48c2573fbc4406d58fa941bd0bf1f672f51ddb42` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `sin32` | `MK_ANCHOR_SIN32` | `f221512da6f70c5a96d608a7b9ba5d2aa901df7bfaeb7e01ea7a1c2bf29a6ff0` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `cos32` | `MK_ANCHOR_COS32` | `c4f9cec1eb5ac2d49b9a9a7514e66f330f09c89df517a5ee40cb760d3c35cf8d` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `sincos32` | `MK_ANCHOR_SINCOS32` | `02c8e687a910dfe56bcf4220f56959c7901cf1fd3e28137410aeb0255cb41a16` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `log32` | `MK_ANCHOR_LOG32` | `ff05c06d41e2f96a5651d40095b5c1d27d36d44ce72220c889dbd167f59a0749` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `sincos32i` | `MK_ANCHOR_SINCOS32I` | `1477b814c8295c55a11cbae2f332f9b9cde364853dcf5f7d132253fe4b95e2d4` | set by the owner on 2026-11-17 local time (2026-11-18 UTC); recorded by the owner before the import (`PROVENANCE.md`) |
| `sincos32z` | `MK_ANCHOR_SINCOS32Z` | `a55d1c08a6929a0e4ce46a05c83537be48901b0d5adadd0b05bdcf1da4531172` | set by the owner on 2026-11-17 local time (2026-11-18 UTC); recorded by the owner before the import (`PROVENANCE.md`) |
| `compose` | `MK_ANCHOR_COMPOSE` | `7c907088bdf36179ab7cc8a523ca2659781f1a5670ce4d153193da00d0b7aef8` | set by the owner on 2026-11-17 local time (2026-11-18 UTC) |
| `sincos32n` | `MK_ANCHOR_SINCOS32N` | `7cf75e2cc75e86c07110eee868c72e5db56e00f62001c91ad0193f57a15a3558` | minted by the owner on 2026-11-18 (local time and UTC); the owner sets the Actions variable before the push that adds this folder |
| `exp32a` | `MK_ANCHOR_EXP32A` | `08c9c09cd28ffcea6cac962e759c3d056fc87e3cbb7b14e64729c20cc95ed2b4` | minted by the owner on 2026-11-18 (local time and UTC); the owner sets the Actions variable before the push that adds this folder |
| `floor32` | `MK_ANCHOR_FLOOR32` | `62db0a2ec778fb51c5e274b6df8784ad18b67940c33b273174f6df59e69a4998` | minted by the owner on 2026-11-18 (local time and UTC); the owner sets the Actions variable before the push that adds this folder |
| `ceil32` | `MK_ANCHOR_CEIL32` | `468d29c862d8e14338fb1434f24cc839e1c8a003a9ebb09ca60c5b6c9ce5ad23` | minted by the owner on 2026-11-18 (local time and UTC); the owner sets the Actions variable before the push that adds this folder |
| `rti32` | `MK_ANCHOR_RTI32` | `1f0c20067174f98ce74c4c9d7e3377ee204b9c5618e3d790a1d891175a41885f` | minted by the owner on 2026-11-22 (local time and UTC); the owner sets the Actions variable before the push that adds this folder |
| `order32` | `MK_ANCHOR_ORDER32` | `0ea74cf1267a35e0d988c2c1efb8be5f5457c24d3f189de0ca1f75bc37133484` | minted by the owner on 2026-11-22 (local time and UTC); the owner sets the Actions variable before the push that adds this folder |
| `bits32` | `MK_ANCHOR_BITS32` | `820e15169d17c2395d9abce4ad687e4e4eb17208bbb0ce2abb77650771d0ca06` | minted by the owner on 2026-11-22 (local time and UTC); the owner sets the Actions variable before the push that adds this folder |
| `fclink` | `MK_ANCHOR_FCLINK` | `96ac2c42d44ef185ac8b70ab12da628268ab1471907ac4a5df5a97d3305b0dfa` | minted by the owner on 2026-11-22 (local time and UTC); the owner sets the Actions variable before the push that adds this folder |
| `dxsqrt32` | `MK_ANCHOR_DXSQRT32` | `197e668823d112c61acbf5fcf2bb6e9b6ce59bb86f76abc9b8a8b63ca73c3409` | minted by the owner on 2026-12-01; the owner sets the Actions variable after the first CI run of the pull request that adds this folder (ruling NP-22 (a)) |
| `sqrt32cr` | `MK_ANCHOR_SQRT32CR` | `a4065047ee4a5435c56ec79bd40e836000c7e6805619e481b46c89adec4079a8` | minted by the owner on 2026-12-05; the owner sets the Actions variable before the first push of the pull request that adds this folder (ruling LS-4 (a)) |
| `sincos32c` | `MK_ANCHOR_SINCOS32C` | `8897cd9c061a729cbfe9ef81841857efcb602e93407a1a98538c40fd11743193` | minted by the owner on 2026-12-07; set by the owner as the Actions variable on 2026-12-07 (UTC), before the first push of the pull request that adds this folder (by the owner's report) |
| `sincos32j` | `MK_ANCHOR_SINCOS32J` | `876ac6cf6e257f4ca1e7c311e29ea0c77791a69458f757e0a69b76150ce4ca9a` | minted by the owner on 2026-12-18; set by the owner as the Actions variable before the first push of the pull request that adds this folder (by the owner's report) |
| `hypot32c` | `MK_ANCHOR_HYPOT32C` | `059e8b7c835bce062e43dbf00c4ae220e241bc3c5dc88a3ff8423f3566282af4` | minted by the owner on 2026-12-24; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `rsqrt32cr` | `MK_ANCHOR_RSQRT32CR` | `58bab8d298b11cf7634698beee05dc7e3e550c939482f1c075dc47342183c83b` | minted by the owner on 2026-12-24; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `raise32` | `MK_ANCHOR_RAISE32` | `81757760b41ea0939de8c8cbc8faabab833bc137105e9d16905f7fca040d89ed` | minted by the owner on 2026-12-24; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `sf64` | `MK_ANCHOR_SF64` | `483dd4eca7df952667d31803ad9f46e6bb12b717e85ee8af982e508e7540d4ed` | minted by the owner on 2026-12-28; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `sf64f` | `MK_ANCHOR_SF64F` | `8ab95384d725590685ae5e5b2966c9ac6f319719da23925e40b95f248c0d117e` | minted by the owner on 2026-12-28; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `sf64c` | `MK_ANCHOR_SF64C` | `bb0c434ba4be0ec64c027881b0b3b5e11fb4ef6663fc1464269d44489d505ba0` | minted by the owner on 2026-12-28; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `rayline7` | `MK_ANCHOR_RAYLINE7` | `8c5b67c6214647daf78234bad875c5a48445a1005522fa8d3344f780050d715c` | minted by the owner on 2026-12-14; set by the owner as the Actions variable on 2026-12-14 (UTC), before the first push of the pull request that adds this folder (by the owner's report) |
| `rayline7s` | `MK_ANCHOR_RAYLINE7S` | `29b44ff3eea1f41d0f2683960be1e93416044edd8a49c871fa9be2714d4531bf` | minted by the owner on 2026-12-14; set by the owner as the Actions variable on 2026-12-14 (UTC), before the first push of the pull request that adds this folder (by the owner's report) |
| `rayline7w` | `MK_ANCHOR_RAYLINE7W` | `8b3c90d77cef2f148dc3b1593d7afdd58aeb32d19021ff8680dd72ff25416858` | minted by the owner on 2026-12-14; set by the owner as the Actions variable on 2026-12-14 (UTC), before the first push of the pull request that adds this folder (by the owner's report) |
| `cubicsign` | `MK_ANCHOR_CUBICSIGN` | `b4826c87caa6bc9706d586b437688e40d322b1f6ccdee87f8f2aad9ed2e2a3e3` | minted by the owner on 2026-12-15; set by the owner as the Actions variable before the first push of the pull request that adds this folder (by the owner's report) |
| `cubesum7` | `MK_ANCHOR_CUBESUM7` | `858c4f192f4a07d1416a021e6c0a9be6ebced8082aa32a66c0041e7e74be3f68` | minted by the owner on 2026-12-16; set by the owner as the Actions variable before the first push of the pull request that adds this folder (by the owner's report) |
| `cubicclass` | `MK_ANCHOR_CUBICCLASS` | `8c80ba0c5b04624add9955e9d9ef7e73c2aed735fd7e6063d27244cd66039816` | minted by the owner on 2026-12-17; set by the owner as the Actions variable before the first push of the pull request that adds this folder (by the owner's report) |
| `cubicacf` | `MK_ANCHOR_CUBICACF` | `c8c261d1d148d6e57f321fc4b707f337ee91fa27a22bbe124eb55bb8a76b0c22` | minted by the owner on 2026-12-17; set by the owner as the Actions variable before the first push of the pull request that adds this folder (by the owner's report) |
| `mulhi128` | `MK_ANCHOR_MULHI128` | `d6f0323427dd7f2c69bf4b6b8da9df17e4a42de9ae659ab17e5d431df8297de5` | minted by the owner on 2026-12-28; the owner sets the Actions variable before the third push of the pull request that adds this folder; the lists of the first and of the second push had the sha256 `8c4211fa59463acc12c47781f287e12785c37b731b97cfbd1a2113729e5ca82c` and `515312df9dd8ece8a1673c3295b4072fbb78df987ae984da03de17d8c61e2975` (rulings SV-9 (a) and SV-10 (a)) |
| `walk64` | `MK_ANCHOR_WALK64` | `b38367f6514954f3b0625112ccdfbbbdaf31a09de567c6822107dc11dd37fdbb` | minted by the owner on 2026-12-30; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `sightline` | `MK_ANCHOR_SIGHTLINE` | `90c3e19db015f1178ab21cac15bf4b8ee6f8ee4f6a452b6f4a62d8e2eb7e8330` | minted by the owner on 2026-12-30; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `onewall` | `MK_ANCHOR_ONEWALL` | `bb114a87b66aa7d76c6cfe235d864283dbab08aa20628fb2c9c69263168bf2f3` | minted by the owner on 2026-12-30; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `every32` | `MK_ANCHOR_EVERY32` | `b733ee0fb39d78dd334543cb49811b8ef468ce05cc774afa85f232d792c13bbc` | minted by the owner on 2026-12-30; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `side32` | `MK_ANCHOR_SIDE32` | `83ec026aec0f4733b29e3936d632208ad1de00338a7f621f264740fcee5dc116` | minted by the owner on 2026-12-30; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `sincos32c_fast` | `MK_ANCHOR_SINCOS32C_FAST` | `64759abcb85af45d6c9a5cfb220ad324e19e12845bae8c65d7b45176603a6465` | minted by the owner on 2026-12-30; the owner sets the Actions variable before the first push of the pull request that adds this folder |
| `xmul64` | `MK_ANCHOR_XMUL64` | `ffbd1298bb10eb863418bdaa8edac0790b280005bf7a308fafd038546377b7d4` | the owner computes it from the file and sets the Actions variable before the first push of the pull request that adds this folder |
| `basic32` | `MK_ANCHOR_BASIC32` | `c696606de58156a48ed1f80320643a2115109b51f5d211601c906a1412c92fbd` | the owner computes it from the file and sets the Actions variable before the first push of the pull request that adds this folder |

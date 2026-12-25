# Predictions for feature row 4, a list given without `--list` (addendum 5)

Written by the assistant on 2026-12-24, before any run of feature row 4 on these cases; no line changes after that run.
`tools/ci/tests/test_feature_row4.py` reads the P1 table below together with the tables of
`kernel/hardening/features/PREDICTIONS-row4-2026-11-18.md` and of `PREDICTIONS-row4-addendum1.md` to `-addendum4.md`
in this folder (all five stay as they were); a case is named in one of them only, and each of the six files must give
at least one P1 case.

Why. With `--list` forgotten, version 4 scanned the freeze list itself as if it were a source, printed "1 .v file(s) to
scan" for a `.txt` file and said `HELD: 2 of 2 rows`, exit 0; none of the sources the list names had been read. The
input row now also refuses, without `--list`, a file whose name does not end in `.v`, and does not scan it. Version 3 is
kept as it is and still says HELD there.

## P1. Cases, from `kernel/hardening/features`

| case | arguments | exit | verdict | failing rows | classes | reported |
|---|---|---|---|---|---|---|
| args_list_without_option | `plants4 input4_honest.txt` | 1 | FAILED 1 of 1 | input | - | * |
| args_not_a_source | `plants4 decoy4_comment.v input4_honest.txt` | 1 | FAILED 1 of 2 | input | - | * |

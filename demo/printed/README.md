<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Run the program texts that Coq printed

Two folders of this kernel hold program texts that no one typed: a printer written in Coq gives them, and a theorem
names their bytes. [`sf64c`](../../kernel/coq/sf64c/printed/sfx64.inc) has 64-bit floating-point arithmetic in C, in
32-bit whole numbers; [`mulhi128`](../../kernel/coq/mulhi128/printed/) has the high half of a product of two 128-bit
numbers in C, Rust, Python and Ørlǫg. `check_printed.py` compiles them, runs them, and compares what they give with
your own computer's arithmetic. It needs Python 3.8 or later and a C compiler, uses no network, and writes in a
temporary folder only. From the top of this repository:

```sh
python3 -B demo/printed/check_printed.py --cc cc
python3 -B demo/printed/check_printed.py --cc gcc --cc clang --rustc rustc
```

The last line is the verdict: `PRINTED CHECK HELD`, or `PRINTED CHECK FAILED` with exit code 1. Five of its rows (six
with `--rustc`) are copies of the texts with one change each, which the comparison must notice.

## What this shows, and what it does not

PROVEN, in Coq: the files hold the bytes that the printers give for the two proved programs, and those programs, by a
meaning of each language that is written down in the folders, give the right results on every input, for the product
on every two 128-bit numbers handed over in 16-bit parts ([SF64.md](../../docs/engineering/SF64.md),
[MULHI128.md](../../docs/engineering/MULHI128.md)). Not proved: that your compiler and your processor keep to that
meaning. This test looks at that, on some inputs (MEASURED, 2026-12-28, one computer: 16 of 16 rows on Windows with
clang and rustc, 20 of 20 in a Linux container with GCC, clang and rustc); it cannot show it for all.

The Ørlǫg text is not run here: Ørlǫg's own tool runs it (`orlog/`).

`sfx64.c`, `mulhi128.c` and `mulhi128.rs` are the small programs around the texts. They show what a text needs in
order to be used: five names for the first C text, four for the second, none for the others. Both C programs refuse to
build where `int` has another width than 32 bits: there C can read such a text in another way than the meaning in Coq,
and of the first text it does.

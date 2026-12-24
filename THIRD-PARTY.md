<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Third-party components

What this repository uses from other authors, and how. Nine fdlibm 5.3 source files are copied into the repository, in
`verdandi/mathkernel/ORACLE/src/` (Copyright Sun Microsystems, Inc.; their notice permits use, copying, modification and
distribution if it is preserved). Verðandi's graybox re-implements fdlibm 5.3's sine, cosine and atan2 algorithms, with
fdlibm's constants and FreeBSD's later correction to atan2, in `verdandi/graybox/web/sim.js` and
`verdandi/graybox/rules_ref.py`. Ørlǫg's C runtime scales by powers of two by the method of musl's `scalbn`
(`orlog/rt_c/orlog_rt.h`). Verðandi's characterization tooling (`verdandi/mathkernel/CHARACTERIZATION/tooling/`) imports
gmpy2, python-flint and mpmath (their licences are not recorded here). None of these is in the table below, and nothing
in the table is copied into the repository.

| Component | Licence | How it is used | In this tree |
|---|---|---|---|
| Coq 8.20.1 and its standard library | LGPL-2.1 (some parts BSD-3-Clause, Expat or LGPL-2+) | compiles and checks `kernel/coq` (coqc, coqchk), inside a pinned container image | no |
| Flocq 4.2.1 | LGPL-3 | the IEEE 754 formalisation the kernel's statements and proofs import | no |
| GNU MPFR 4.2.2 | LGPL-3.0-or-later (its manual GFDL-1.2-or-later) | the correctly rounded oracle of the exhaustive sweep of the turns kernel's law, linked at run time (the sweep's sources are withheld until the reviewer's blind formalisation exists) | no |
| CORE-MATH's `cr_sinpif` and `cr_cospif` | its own licence | the reference that crq's 128-bit C prototype was compared with, outside this tree (`docs/engineering/SINCOS32C.md`) | no |
| GCC, Clang (clang-cl too), MSVC 19.44, rustc, CPython | their own licences | compile and run generated and measurement programs | no |
| DXC 1.8.2502.11, the Windows SDK's Direct3D 12 headers and libraries, and Microsoft's WARP | their own licences | compile the shaders of `demo/dxsqrt32/` and `demo/dxsincos32c/`, and build and run the host runners of `demo/dxsqrt32/`, on a reader's Windows host; not distributed | no |
| Ubuntu 24.04 and its packages, opam, OCaml 4.14.2, and the GitHub Actions `actions/checkout`, `actions/cache`, `actions/upload-artifact` and `actions/download-artifact` | their own licences | build and run the Linux CI's image and jobs (`ci/mathkernel/Dockerfile`, `.github/workflows/`), where Coq 8.20.1 and Flocq 4.2.1 are built from opam; not distributed | no |
| CoqInterval 4.11.1 | CeCILL-C | its pattern (an operations record with integer constants, a program with sharing, one simulation theorem) was studied for the design; no code was copied | no |
| A Chromium-family browser (Edge, Chrome or Chromium) and Docker | their own licences | show the studio's pages and drive them in its tests; build and run the CI's containers | no |
| Claude Code's command-line program and the Anthropic Messages API | their own terms | optional providers of the studio's director (`verdandi/art/providers/`) | no |
| Engine content named by `verdandi/art` | that engine's EULA | named by path for an optional engine integration (36 entries in `verdandi/art/director/vectors.json`); no file of such content is in the tree | no |

From the Debian copyright files inside the container image of the kernel's runs, the licences of Coq, Flocq, MPFR and CoqInterval were read (DECLARED; no record of the reading is in this tree)
on 2026-11-17. What was checked in the tree (2026-11-17, by search over the assembled tree; no record of these searches is in this tree, and two of their results, the SPDX count and the copyright holders, were corrected after an audit of the same day): every SPDX tag in the tree reads
`AGPL-3.0-only` (245 files in the import); copyright lines name only the owner, apart from Sun Microsystems, Inc. in the nine fdlibm 5.3 files of `verdandi/mathkernel/ORACLE/src/` (and in three records of `verdandi/mathkernel/` that cite those lines) and the Free Software
Foundation's lines inside the licence text; no JavaScript or HTML file carries another licence; no mesh, texture or
engine asset file is in `verdandi/`. A search shows what it searched for, not that nothing else exists.

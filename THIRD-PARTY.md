<!-- SPDX-License-Identifier: AGPL-3.0-only -->
# Third-party components

What this repository uses from other authors, and how. Nine fdlibm 5.3 source files are copied into the repository, in
`verdandi/mathkernel/ORACLE/src/` (Copyright Sun Microsystems, Inc.; their notice permits use, copying, modification and
distribution if it is preserved). Verðandi's graybox holds fdlibm 5.3's sine, cosine and atan2 written again in
JavaScript (`verdandi/graybox/web/sim.js`) and in Python (`verdandi/graybox/rules_ref.py`), nearly statement by
statement, with fdlibm's constants and FreeBSD's later correction to atan2; Sun's notice for them stands at the end of
this file.
In Ørlǫg's C runtime, the function that scales by powers of two (`orl_f_scaleb` in `orlog/rt_c/orlog_rt.h`) holds the
two branches of musl's `scalbn` word for word, but for one variable's name. musl is under the MIT licence; its
copyright line stands at the end of this file.
Verðandi's characterization tooling (`verdandi/mathkernel/CHARACTERIZATION/tooling/`) imports
gmpy2, python-flint and mpmath (their licences are not recorded here). None of these is in the table below, and nothing
in the table is copied into the repository.

Some files of Verðandi contain short functions that others published, and do not name their authors:

- `hash12` (in `verdandi/art/web/scene_render.js`; `h12` in `verdandi/graybox/web/render.js`) is David Hoskins's, from
  the tab "Common" of the page "Hash without Sine", 2014 (<https://www.shadertoy.com/view/4djSRW>), under the MIT
  licence. The page's tab for sound has another licence (CC BY-NC-SA 3.0); nothing here comes from it;
- the noise in the same two files (`noise`, `vnoise`) is the function `noise` of Inigo Quilez's page "Noise - value -
  2D", 2013 (<https://www.shadertoy.com/view/lsf3WH>), in its cubic form and with another hash, under the MIT licence;
- the tone curve (`aces` and `tonemap` in the same two files, and one line of the page that `verdandi/art/preview.py`
  writes) is the fit that Krzysztof Narkowicz published on 2016-01-06
  (<https://knarkowicz.wordpress.com/2016/01/06/aces-filmic-tone-mapping-curve/>) and offers under CC0 or the MIT
  licence;
- the inverse of a 4 x 4 matrix (`invert` in `verdandi/art/web/scene_render.js`) is the function `__gluInvertMatrixd`
  of the file `project.c` in SGI's OpenGL Utility Library, where a comment names David Moore as its contributor, under
  the SGI Free Software License B, version 2.0;
- the test whether a point lies in a polygon (`insidePoly` in `verdandi/art/web/play.js`) is W. Randolph Franklin's
  `pnpoly` (<https://wrfranklin.org/Research/Short_Notes/pnpoly.html>), under a licence with MIT's permission and
  disclaimer and three conditions of its own.

The notices stand at the end of this file; CC0 asks for none. Each function was compared with its published text (READ,
2026-12-25): the curve at its author's page; the hash and the noise with public copies of their pages, the hash also
with the page itself, which the repository's owner opened, since it asks for a check that no automated reader may pass;
the inverse and the polygon test with public copies of the C code. The steps and the numbers are the same in every copy,
with three exceptions: `tonemap` also cuts negative values to 0 before the curve and applies a gamma of 2.2 after it,
the noise leaves out a sum with zero, and the inverse leaves out the test for a determinant of zero. A search of the
whole tree for known constants, names and texts on 2026-12-25 found these functions; no record of that search is in this
tree.

| Component | Licence | How it is used | In this tree |
|---|---|---|---|
| Coq 8.20.1 and its standard library | LGPL-2.1 (some parts LGPL-2+, LGPL-2.1+, BSD-3-Clause, Expat or HOL Light's own licence) | compiles and checks `kernel/coq` (coqc, coqchk), inside a pinned container image | no |
| Flocq 4.2.1 | LGPL-3.0-or-later | the IEEE 754 formalisation the kernel's statements and proofs import | no |
| GNU MPFR 4.2.2 | LGPL-3.0-or-later (its manual GFDL-1.2-or-later) | the correctly rounded oracle of the exhaustive sweep of the turns kernel's law, linked at run time (the sweep's sources are withheld until an independent reviewer has formalised the same convention without seeing them) | no |
| CORE-MATH's `cr_sinpif` and `cr_cospif` | its own licence | the reference that crq's 128-bit C prototype was compared with, outside this tree (`docs/engineering/SINCOS32C.md`) | no |
| GCC, Clang (clang-cl too), MSVC 19.44, rustc, CPython | their own licences | compile and run generated and measurement programs | no |
| DXC 1.8.2502.11, the Windows SDK's Direct3D 12 headers and libraries, and Microsoft's WARP | their own licences | compile the shaders of `demo/dxsqrt32/` and `demo/dxsincos32c/`, and build and run the host runners of `demo/dxsqrt32/`, on a reader's Windows host; not distributed | no |
| Ubuntu 24.04 and its packages, opam, OCaml 4.14.2, and the GitHub Actions `actions/checkout`, `actions/cache`, `actions/upload-artifact` and `actions/download-artifact` | their own licences | build and run the Linux CI's image and jobs (`ci/mathkernel/Dockerfile`, `.github/workflows/`), where Coq 8.20.1 and Flocq 4.2.1 are built from opam; not distributed | no |
| CoqInterval 4.11.1 | CeCILL-C | its pattern (an operations record with integer constants, a program with sharing, one simulation theorem) was studied for the design; no code was copied | no |
| A Chromium-family browser (Edge, Chrome or Chromium) and Docker | their own licences | show the studio's pages and drive them in its tests; build and run the CI's containers | no |
| Claude Code's command-line program and the Anthropic Messages API | their own terms | optional providers of the studio's director (`verdandi/art/providers/`) | no |
| Engine content named by `verdandi/art` | that engine's EULA | named by path for an optional engine integration (36 entries in `verdandi/art/director/vectors.json`); no file of such content is in the tree | no |

From the Debian copyright files inside the container image of the kernel's runs, the licences of Coq, Flocq, MPFR and
CoqInterval were read (DECLARED; no record of the reading is in this tree) on 2026-11-17. What was checked in the tree
(2026-11-17, by search over the assembled tree; no record of these searches is in this tree, and two of their results,
the SPDX count and the copyright holders, were corrected after an audit of the same day): every SPDX tag in the tree
reads `AGPL-3.0-only` (245 files in the import); copyright lines name only the owner, apart from Sun Microsystems, Inc.
in the nine fdlibm 5.3 files of `verdandi/mathkernel/ORACLE/src/` (and in three records of `verdandi/mathkernel/` that
cite those lines) and the Free Software Foundation's lines inside the licence text; no JavaScript or HTML file carries
another licence tag (some hold the published functions named above); no mesh, sound, font or engine asset file is in
`verdandi/`, and its only picture files are the two synthetic tile sets of `verdandi/oracle/tiles/` (the words on
pictures were corrected on 2026-12-25). A search shows what it searched for, not that nothing else exists.

## Notices

`hash12`, in `verdandi/graybox/web/render.js` and `verdandi/art/web/scene_render.js`:

Copyright (c)2014 David Hoskins.

The noise in the same two files:

Copyright © 2013 Inigo Quilez

musl's `scalbn`, in `orlog/rt_c/orlog_rt.h`:

Copyright © 2005-2020 Rich Felker, et al.

These three are under the MIT licence, with the same words:

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

`invert`, in `verdandi/art/web/scene_render.js`, from SGI's OpenGL Utility Library:

Copyright (C) 1991-2000 Silicon Graphics, Inc. All Rights Reserved.

Its licence, the SGI Free Software License B, version 2.0, of 2008-09-18, lets a reference stand for the permission
notice: <http://oss.sgi.com/projects/FreeB/>. That address no longer gives the text (2026-12-25); this one does:
<https://spdx.org/licenses/SGI-B-2.0.html>.

`insidePoly`, in `verdandi/art/web/play.js`, from `pnpoly`:

Copyright (c) 1970-2003, Wm. Randolph Franklin

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

1. Redistributions of source code must retain the above copyright notice, this
   list of conditions and the following disclaimers.
2. Redistributions in binary form must reproduce the above copyright notice in
   the documentation and/or other materials provided with the distribution.
3. The name of W. Randolph Franklin may not be used to endorse or promote
   products derived from this Software without specific prior written
   permission.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

fdlibm's sine, cosine and atan2, in `verdandi/graybox/web/sim.js` and `verdandi/graybox/rules_ref.py`:

Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved.

Developed at SunSoft, a Sun Microsystems, Inc. business.
Permission to use, copy, modify, and distribute this
software is freely granted, provided that this notice
is preserved.

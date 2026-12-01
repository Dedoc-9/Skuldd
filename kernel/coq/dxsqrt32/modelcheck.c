/* modelcheck.c, version 3: prints DXSQRT32_ModelCheck.v. It compiles dxsqrt32_core.h as C, runs its functions on a
   fixed sample (256 input patterns with 16 proposals each, and 9 cases built to put K2b's decision at its
   thresholds), prints one tuple per case, and ends with a lemma that the Coq model DXSQRT32_Kernel.v gives the same
   values on every tuple; Coq checks the lemma by computation.
   It is a sample, and it runs C's expansion of the header: SEL as ?:, U32 as ?: 1u : 0u, firstbithigh through
   __builtin_clz. HLSL's expansion is not run here. No floating-point operation: the proposals are computed from
   integers. It needs a C99-or-later compiler compatible with GCC or Clang (for __builtin_clz) whose unsigned int
   has 32 bits; then the output is the same on every host.
   Version 3 (version 2 is sha256 8711826815c1c8ee91db881275f54330f6e96ede3dec3a158f35caedf607543f; the cases are
   version 2's): the file it prints names the two domain files it checks by sha256 (ruling SR-1 (a)). It refuses to
   compile unless both are given, each as a string of 64 lowercase hexadecimal digits, and prints both into the
   comment of the file it writes. It does not hash the files itself: the CI step (mc_ci.sh) hashes the bytes it
   compiles, compares them with FROZEN4.txt, and stops on any difference before it compiles. It writes the file named
   by its one argument, opened "wb", so the output is ASCII with LF line ends on every host:
     cc -std=c99 -O2 -Wall -Wextra -Werror -DDX_HEADER_SHA256='"<64 digits>"' -DDX_KERNEL_SHA256='"<64 digits>"'
        -o modelcheck modelcheck.c && ./modelcheck DXSQRT32_ModelCheck.v */
#if defined(_WIN32) && !defined(_CRT_SECURE_NO_WARNINGS)
#define _CRT_SECURE_NO_WARNINGS   /* Windows' C library marks fopen deprecated; this silences that warning only */
#endif
#include <stdio.h>
#include <stdint.h>
#ifndef DX_HEADER_SHA256
#error "modelcheck.c needs -DDX_HEADER_SHA256: the sha256 of dxsqrt32_core.h as a string of 64 hexadecimal digits"
#endif
#ifndef DX_KERNEL_SHA256
#error "modelcheck.c needs -DDX_KERNEL_SHA256: the sha256 of DXSQRT32_Kernel.v as a string of 64 hexadecimal digits"
#endif
typedef char dx_header_sha256_is_64[sizeof(DX_HEADER_SHA256) == 65 ? 1 : -1];
typedef char dx_kernel_sha256_is_64[sizeof(DX_KERNEL_SHA256) == 65 ? 1 : -1];
static uint32_t g_h, g_p;
#define S1_HINT(p) (g_p = (p), g_h)   /* records the operand it is given, returns the proposal of the case */
#include "dxsqrt32_core.h"

#define NB 256
#define NH 16

static FILE *g_out;

static uint32_t lcg(uint32_t *x) { *x = *x * 1664525u + 1013904223u; return *x; }

static int hex64(const char *s) {   /* 1 when s is 64 lowercase hexadecimal digits */
    int n = 0;
    for (; *s; s++, n++)
        if (!((*s >= '0' && *s <= '9') || (*s >= 'a' && *s <= 'f'))) return 0;
    return n == 64;
}

/* one case: the header's functions on (b, h), printed as a tuple; hp is the operand S1_HINT was given inside
   s1_sqrt32_k2b (0 when it was not called, outside the core) */
static void one(uint32_t b, uint32_t h, int *first) {
    int core = s1_is_core(b);
    uint2 pe = core ? s1_norm3(b) : MK2(0u, 0u);
    g_h = h; g_p = 0u;
    uint32_t o1 = s1_sqrt32_k1b(b), o2 = s1_sqrt32_k2b(b), hp = g_p;
    uint32_t cn = core ? s1_canon(pe.x) : 0u;
    uint2 d = core ? s1_k2b_decide(pe.x, h) : MK2(0u, 0u);
    fprintf(g_out, "%s  (%u, %u, %u, %u, %u, %u, %u, %u, %u, %u)", *first ? "" : ";\n", (unsigned)b, (unsigned)h,
            (unsigned)o1, (unsigned)o2, (unsigned)pe.x, (unsigned)pe.y, (unsigned)cn, (unsigned)d.x, (unsigned)d.y,
            (unsigned)hp);
    *first = 0;
}

int main(int argc, char **argv) {
    if (argc != 2) { fprintf(stderr, "usage: modelcheck OUT.v\n"); return 2; }
    if (!hex64(DX_HEADER_SHA256) || !hex64(DX_KERNEL_SHA256)) {
        fprintf(stderr, "modelcheck: DX_HEADER_SHA256 and DX_KERNEL_SHA256 must be 64 lowercase hexadecimal digits\n");
        return 2;
    }
    g_out = fopen(argv[1], "wb");
    if (!g_out) { fprintf(stderr, "modelcheck: cannot open %s\n", argv[1]); return 2; }
    /* edge patterns: the smallest and largest of each class, the patterns next to them, powers of four, the cases
       the statement names (0x007FFFFF, 0x3F800000), significands at the clamp's two ends, zeros, infinities, NaNs */
    static const uint32_t edge[] = {
        0x00000001u, 0x00000002u, 0x00000003u, 0x00000400u, 0x00100000u, 0x00200000u, 0x00400000u, 0x007FFFFEu,
        0x007FFFFFu, 0x00800000u, 0x00800001u, 0x00FFFFFFu, 0x017FFFFFu, 0x01800000u, 0x3E800000u, 0x3F7FFFFFu,
        0x3F800000u, 0x3F800001u, 0x3FFFFFFFu, 0x40000000u, 0x40490FDBu, 0x407FFFFFu, 0x40800000u, 0x4B003059u,
        0x4B800000u, 0x4F800000u, 0x5F800000u, 0x7EFFFFFFu, 0x7F000000u, 0x7F7FFFFEu, 0x7F7FFFFFu,
        0x00000000u, 0x80000000u, 0x7F800000u, 0x7F800001u, 0x7FC00000u, 0x7FFFFFFFu, 0x80000001u, 0xBF800000u,
        0xFF800000u, 0xFF800001u, 0xFFFFFFFFu };
    /* constructed cases at the decision's thresholds: (b, h), the 9 pairs printed by find_boundary.py version 2
       (sha256 49d351936c52f1245dcbee5c53d062d2b4c60fc97837a4d3231c67206cd107d0) when its pin on DXSQRT32_Kernel.v
       held; its output: sha256 24472fdbd9561a3b290156b4d45d887264ebac1c469abdad31fbd74019de4631 (record fb2-run2).
       U = X - Q^2 + 3Q - 3 is always odd, so these are the odd values next to each threshold 0, 2Q - 2, 4Q - 2, 6Q */
    static const uint32_t bnd[][2] = {
        { 0x3F800001u, 0x4B000002u },   /* U = -1 (wraps, rejected) */
        { 0x3FFC114Au, 0x4B339FA7u },   /* U = 1 */
        { 0x3F800001u, 0x4B000001u },   /* U = 2Q - 3 */
        { 0x3FFC114Au, 0x4B339FA6u },   /* U = 2Q - 1 */
        { 0x3F800001u, 0x4B000000u },   /* U = 4Q - 3 */
        { 0x407FFFFFu, 0x4B7FFFFFu },   /* U = 4Q - 3 */
        { 0x3FFC114Au, 0x4B339FA5u },   /* U = 4Q - 1 */
        { 0x407FFFFFu, 0x4B7FFFFEu },   /* U = 6Q - 1 */
        { 0x3FFC114Au, 0x4B339FA4u } }; /* U = 6Q + 1 (rejected) */
    const int nbnd = (int)(sizeof bnd / sizeof bnd[0]);
    uint32_t bs[NB];
    int n = 0;
    for (unsigned i = 0; i < sizeof edge / sizeof edge[0]; i++) bs[n++] = edge[i];
    uint32_t x = 0x9E3779B9u;
    while (n < 96) bs[n++] = lcg(&x);                               /* any pattern */
    while (n < 160) bs[n++] = lcg(&x) & 0x007FFFFFu;                /* zero and the positive subnormals */
    while (n < NB) bs[n++] = lcg(&x) % 0x7F7FFFFFu + 1u;            /* the core */
    fprintf(g_out,
           "(* DXSQRT32_ModelCheck.v: printed by modelcheck.c (version 3) from dxsqrt32_core.h compiled as C; do not\n"
           "   edit. The header compiled: dxsqrt32_core.h, sha256 %s.\n"
           "   The Coq model: DXSQRT32_Kernel.v, sha256 %s.\n"
           "   Both are the values modelcheck.c was compiled with (-DDX_HEADER_SHA256, -DDX_KERNEL_SHA256); it does not\n"
           "   hash the files itself. The CI step hashes the bytes it compiles and stops before compiling when they\n"
           "   differ from FROZEN4.txt's. Coq does not read this comment.\n"
           "   Each tuple is (b, h, the output of s1_sqrt32_k1b, the output of s1_sqrt32_k2b with the proposal h, P and E\n"
           "   of s1_norm3, s1_canon P, the result and the ok bit of s1_k2b_decide P h, the operand S1_HINT was given\n"
           "   inside s1_sqrt32_k2b); outside the core the five values of the decision are 0 and are not read, and\n"
           "   the operand is 0 because S1_HINT is not called there. dx_mc_agree says that the Coq model\n"
           "   DXSQRT32_Kernel.v gives the same values on every tuple (the operand against the model's canon P);\n"
           "   Coq checks it by computation. The last %d tuples are built to put the decision at its thresholds.\n"
           "   WHAT IT SHOWS: on these %d cases the model and the header, compiled as C, agree. WHAT IT DOES NOT\n"
           "   SHOW: that they agree on every input; anything about HLSL, DXC, a driver or a device; how\n"
           "   s1_sqrt32_k2b wires the decision beyond its output (a decision inside it that never accepted would be\n"
           "   seen only where K1b's result is not the decision's); anything about whether the outputs are right\n"
           "   (that is DXSQRT32_Statement.v's matter). *)\n"
           "From Coq Require Import ZArith List Bool.\nImport ListNotations.\n"
           "From MKF.dxsqrt32 Require Import DXSQRT32_Kernel.\nOpen Scope Z_scope.\n\n"
           "Definition dx_mc_cases : list (Z * Z * Z * Z * Z * Z * Z * Z * Z * Z) := [\n",
           DX_HEADER_SHA256, DX_KERNEL_SHA256, nbnd, NB * NH + nbnd);
    int first = 1;
    for (int i = 0; i < n; i++) {
        uint32_t b = bs[i];
        int core = s1_is_core(b);
        uint32_t c = core ? s1_k1b_q(s1_norm3(b).x) + 0x4A800000u : 0u;   /* the proposal that is the answer */
        uint32_t hs[NH] = { c, c + 1u, c - 1u, c + 2u, c - 2u, c + 3u, c - 3u, 0u, 0x80000000u, 0x7F800000u,
                            0x7FC00000u, 0xFFFFFFFFu, 0x4AFFFFFFu, 0x4B7FFFFFu, 0x4B800000u, lcg(&x) };
        for (int j = 0; j < NH; j++) one(b, hs[j], &first);
    }
    for (int i = 0; i < nbnd; i++) one(bnd[i][0], bnd[i][1], &first);
    fprintf(g_out,
           "\n].\n\n"
           "Definition dx_mc_agrees (c : Z * Z * Z * Z * Z * Z * Z * Z * Z * Z) : bool :=\n"
           "  let '(b, h, o1, o2, p, e, cn, q, ok, hp) := c in\n"
           "  (sqrt32_k1b b =? o1) && (sqrt32_k2b b h =? o2) &&\n"
           "  (if is_core b =? 0 then hp =? 0\n"
           "   else (fst (norm3 b) =? p) && (snd (norm3 b) =? e) && (canon p =? cn) && (canon p =? hp) &&\n"
           "        (fst (k2b_decide p h) =? q) && (snd (k2b_decide p h) =? ok)).\n\n"
           "Lemma dx_mc_agree : forallb dx_mc_agrees dx_mc_cases = true.\n"
           "Proof. vm_compute. reflexivity. Qed.\n");
    if (ferror(g_out)) { fclose(g_out); fprintf(stderr, "modelcheck: write error\n"); return 1; }
    if (fclose(g_out) != 0) { fprintf(stderr, "modelcheck: write error\n"); return 1; }
    return 0;
}

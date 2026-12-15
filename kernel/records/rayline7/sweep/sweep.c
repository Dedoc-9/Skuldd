/* sweep.c: every 32-bit word against the four-point test on eight points (pioneer1, scratch).

   line8(w): a word below 3^20 is 20 trits, the normal form of a table of rays on the pairs of eight things
   (chi(0,j) = +, chi(1,2) = +; chi(a,j), 1 <= a < j, j >= 3, at trit (j-1)(j-2)/2 - 1 + a - 1). It passes when all
   70 fours pass the three-term test of H_7. A word at or above 3^20 is not a table.
   The table of the test is built here from sums in F_7, as the Coq statement defines zero3.
   Trits are kept by an odometer; every passing word and every 2^20-th word is decoded again by division and
   compared, so an odometer fault stops the run.

     sweep OUT [LIMIT] [plant]     words 0 .. LIMIT-1 (default 2^32); passing words to OUT, one per line, LF
   "plant" declares + + + a cancelling triple (a wrong table): the list must then differ.
   Author: the assistant (Fable 5.2), 2026-12-13. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int ray7(int x) { int s = (x * x) % 7; return s == 1 ? 0 : s == 2 ? 1 : s == 4 ? 2 : -1; }

int main(int argc, char **argv) {
    static int z3[27];
    static const int m3[5] = {0, 1, 2, 0, 1};
    int e[28], t[20], pos2idx[20], q[70][6], nq = 0, a, b, c, d, x, y, z, i;
    uint64_t limit = 1ULL << 32, w, pass = 0, nottable = 0, tables = 0;
    const uint64_t P20 = 3486784401ULL;
    FILE *f;
    if (argc < 2) { fprintf(stderr, "usage: sweep OUT [LIMIT] [plant]\n"); return 2; }
    if (argc > 2) limit = strtoull(argv[2], 0, 10);
    for (x = 1; x <= 6; x++) for (y = 1; y <= 6; y++) for (z = 1; z <= 6; z++)
        if ((x + y + z) % 7 == 0) z3[ray7(x) * 9 + ray7(y) * 3 + ray7(z)] = 1;
    if (argc > 3 && strcmp(argv[3], "plant") == 0) z3[0] = 1;
    for (b = 3; b < 8; b++) for (a = 1; a < b; a++) pos2idx[(b - 1) * (b - 2) / 2 - 1 + a - 1] = b * (b - 1) / 2 + a;
    for (d = 3; d < 8; d++) for (c = 2; c < d; c++) for (b = 1; b < c; b++) for (a = 0; a < b; a++) {
        q[nq][0] = b * (b - 1) / 2 + a; q[nq][1] = d * (d - 1) / 2 + c;
        q[nq][2] = c * (c - 1) / 2 + a; q[nq][3] = d * (d - 1) / 2 + b;
        q[nq][4] = d * (d - 1) / 2 + a; q[nq][5] = c * (c - 1) / 2 + b;
        nq++;
    }
    if (nq != 70) { fprintf(stderr, "quads %d\n", nq); return 3; }
    f = fopen(argv[1], "wb");
    if (!f) return 4;
    memset(e, 0, sizeof e); memset(t, 0, sizeof t);
    for (w = 0; w < limit; w++) {
        int ok = 1;
        if (w >= P20) { nottable++; continue; }
        tables++;
        if (w) {                                   /* odometer: add one */
            for (i = 0; i < 20; i++) {
                if (t[i] < 2) { t[i]++; e[pos2idx[i]] = t[i]; break; }
                t[i] = 0; e[pos2idx[i]] = 0;
            }
        }
        for (i = 0; i < 70 && ok; i++)
            ok = z3[m3[e[q[i][0]] + e[q[i][1]]] * 9 + m3[e[q[i][2]] + e[q[i][3]]] * 3 + m3[e[q[i][4]] + e[q[i][5]]]];
        if (ok || (w & 0xFFFFF) == 0) {            /* decode again by division */
            uint64_t v = w;
            for (i = 0; i < 20; i++) { if ((int)(v % 3) != t[i]) { fprintf(stderr, "odometer fault at %llu\n", (unsigned long long)w); return 5; } v /= 3; }
        }
        if (ok) { pass++; fprintf(f, "%llu\n", (unsigned long long)w); }
    }
    fclose(f);
    printf("SWEEP words %llu, not tables %llu, tables %llu, passing %llu\n", (unsigned long long)limit,
           (unsigned long long)nottable, (unsigned long long)tables, (unsigned long long)pass);
    return 0;
}

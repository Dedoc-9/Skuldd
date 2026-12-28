/* SPDX-License-Identifier: AGPL-3.0-only */
/* mulhi128.c: runs the printed C text kernel/coq/mulhi128/printed/pc_s1_1.c.txt. Reads lines of sixteen numbers, writes
   for each the eight results. check_printed.py builds it with -DPRINTED="<the text's path>". The text needs four
   names, defined here. */
#define _CRT_SECURE_NO_WARNINGS                    /* or Microsoft's headers warn about scanf */
#include <inttypes.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#if UINT_MAX != 4294967295u
#error "the text's meaning in Coq is that of C only where int has 32 bits"
#endif
#define PC_U32 uint32_t
#define PC_FN(name, n, m) static void name(const uint32_t pc_in[n], uint32_t pc_out[m])
#define PC_IN(i) pc_in[i]
#define PC_OUT(j, v) (pc_out[j] = (v))
#include PRINTED

int main(void)
{
  uint32_t x[16], y[8];
  int i;
  for (;;) {
    for (i = 0; i < 16; i++)
      if (scanf("%" SCNu32, &x[i]) != 1) return i == 0 ? 0 : 1;
    pc_s1_1(x, y);
    for (i = 0; i < 8; i++) printf("%" PRIu32 "%c", y[i], i < 7 ? ' ' : '\n');
  }
}

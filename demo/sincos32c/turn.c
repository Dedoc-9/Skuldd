#include <stdio.h>
#include <string.h>
#include "crql.h"                       /* it reads crql_consts.inc, which must lie beside it */

static uint32_t bits(float f)      { uint32_t u; memcpy(&u, &f, 4); return u; }
static float    number(uint32_t u) { float f;    memcpy(&f, &u, 4); return f; }

int main(void) {
  static const float turn[5] = { 0.1f, 0.125f, 0.25f, 0.5f, 0.75f };  /* 36, 45, 90, 180, 270 degrees */
  uint64_t sum = 0xCBF29CE484222325u;
  for (int i = 0; i < 5; i++) {
    crql_r r = crql_sincos(bits(turn[i]));
    printf("%.9g of a turn: sine %.9g, cosine %.9g\n", turn[i], number(r.s), number(r.c));
  }
  for (uint32_t i = 0; i < 0x800000u; i++) {               /* 8,388,608 of the 2^32 patterns, spread evenly */
    crql_r r = crql_sincos(i * 511u);
    sum = (sum ^ r.s) * 0x100000001B3u;
    sum = (sum ^ r.c) * 0x100000001B3u;
  }
  printf("check sum %08X%08X\n", (unsigned)(sum >> 32), (unsigned)sum);
  return 0;
}

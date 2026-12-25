/* SPDX-License-Identifier: AGPL-3.0-only */
/* blocks.c: does your build of crql.h give the bits of our list?

     blocks LIST [BLOCK ...]     BLOCK is 0 to 511; with none named, all 512

   All 2^32 inputs are cut into 512 blocks of 2^23 patterns: block k starts at the pattern k * 2^23. The list holds one
   sha256 for each: of its answers as 32-bit words, lowest byte first, the sine and then the cosine of each pattern in
   order. 296 blocks take some ten seconds each on one computer, the others (148 to 255, 404 to 511) almost none.
   Last line: BLOCKS HELD or BLOCKS FAILED. Equal blocks show equal bits, not right ones: that is the theorem's part. */
#define _CRT_SECURE_NO_WARNINGS                    /* or Microsoft's headers warn about fopen */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "crql.h"

static const uint32_t K[64] = {
  0x428a2f98u, 0x71374491u, 0xb5c0fbcfu, 0xe9b5dba5u, 0x3956c25bu, 0x59f111f1u, 0x923f82a4u, 0xab1c5ed5u,
  0xd807aa98u, 0x12835b01u, 0x243185beu, 0x550c7dc3u, 0x72be5d74u, 0x80deb1feu, 0x9bdc06a7u, 0xc19bf174u,
  0xe49b69c1u, 0xefbe4786u, 0x0fc19dc6u, 0x240ca1ccu, 0x2de92c6fu, 0x4a7484aau, 0x5cb0a9dcu, 0x76f988dau,
  0x983e5152u, 0xa831c66du, 0xb00327c8u, 0xbf597fc7u, 0xc6e00bf3u, 0xd5a79147u, 0x06ca6351u, 0x14292967u,
  0x27b70a85u, 0x2e1b2138u, 0x4d2c6dfcu, 0x53380d13u, 0x650a7354u, 0x766a0abbu, 0x81c2c92eu, 0x92722c85u,
  0xa2bfe8a1u, 0xa81a664bu, 0xc24b8b70u, 0xc76c51a3u, 0xd192e819u, 0xd6990624u, 0xf40e3585u, 0x106aa070u,
  0x19a4c116u, 0x1e376c08u, 0x2748774cu, 0x34b0bcb5u, 0x391c0cb3u, 0x4ed8aa4au, 0x5b9cca4fu, 0x682e6ff3u,
  0x748f82eeu, 0x78a5636fu, 0x84c87814u, 0x8cc70208u, 0x90befffau, 0xa4506cebu, 0xbef9a3f7u, 0xc67178f2u };
static uint32_t H[8], W[16];                       /* the state, and one block of 16 words */
static uint64_t words;                             /* words taken so far */

static uint32_t ror(uint32_t x, int n) { return (x >> n) | (x << (32 - n)); }
static void start(void) {
  static const uint32_t h[8] = { 0x6a09e667u, 0xbb67ae85u, 0x3c6ef372u, 0xa54ff53au, 0x510e527fu, 0x9b05688cu,
                                 0x1f83d9abu, 0x5be0cd19u };
  memcpy(H, h, sizeof H);
  words = 0u;
}
static void round64(void) {
  uint32_t w[64], a[8];
  memcpy(w, W, sizeof W);
  memcpy(a, H, sizeof H);
  for (int i = 16; i < 64; i++)
    w[i] = w[i - 16] + (ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3)) + w[i - 7]
         + (ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10));
  for (int i = 0; i < 64; i++) {
    uint32_t p = a[7] + (ror(a[4], 6) ^ ror(a[4], 11) ^ ror(a[4], 25)) + ((a[4] & a[5]) ^ (~a[4] & a[6])) + K[i] + w[i];
    uint32_t q = (ror(a[0], 2) ^ ror(a[0], 13) ^ ror(a[0], 22)) + ((a[0] & a[1]) ^ (a[0] & a[2]) ^ (a[1] & a[2]));
    memmove(a + 1, a, 7 * sizeof a[0]);
    a[4] += p;
    a[0] = p + q;
  }
  for (int i = 0; i < 8; i++) H[i] += a[i];
}
static void put(uint32_t x) {                      /* sha256 reads the highest byte of a word first */
  W[words++ & 15u] = x;
  if ((words & 15u) == 0u) round64();
}
static void put_low_first(uint32_t x) { put((x >> 24) | ((x >> 8) & 0xFF00u) | ((x << 8) & 0xFF0000u) | (x << 24)); }
static void finish(char out[65]) {
  uint64_t bits = words * 32u;
  put(0x80000000u);
  while ((words & 15u) != 14u) put(0u);
  put((uint32_t)(bits >> 32));
  put((uint32_t)bits);
  for (int i = 0; i < 8; i++) snprintf(out + 8 * i, 9, "%08x", (unsigned)H[i]);
}

int main(int argc, char **argv) {
  static char list[512][65];
  char line[128], got[65];
  int n = 0, same = 0, asked = argc > 2 ? argc - 2 : 512;
  start(); put(0x61626300u ^ 0x80u);                /* the test word "abc", padded by hand: 24 bits */
  while ((words & 15u) != 15u) put(0u);
  put(24u);
  if (H[0] != 0xba7816bfu || H[7] != 0xf20015adu) { puts("BLOCKS FAILED: this program's sha256 is wrong"); return 2; }
  FILE *f = argc > 1 ? fopen(argv[1], "r") : NULL;
  if (f == NULL) { puts("usage: blocks LIST [BLOCK ...]"); return 2; }
  while (fgets(line, sizeof line, f) != NULL) {
    unsigned k;
    char h[65];
    if (sscanf(line, "chunk %u %64s", &k, h) == 2 && k < 512u && list[k][0] == 0) { memcpy(list[k], h, 65); n++; }
  }
  fclose(f);
  if (n != 512) { printf("BLOCKS FAILED: the list has %d of 512 hashes\n", n); return 2; }
  for (int i = 2; i < argc; i++)                    /* all names first: "all", "0x1F" or "-0" is not block 0 */
    if (argv[i][0] == 0 || argv[i][strspn(argv[i], "0123456789")] != 0 || strtoul(argv[i], NULL, 10) > 511u) {
      printf("BLOCKS FAILED: \"%s\" is not a block, a whole number from 0 to 511\n", argv[i]);
      return 2;
    }
  for (int i = 0; i < asked; i++) {
    unsigned long k = argc > 2 ? strtoul(argv[i + 2], NULL, 10) : (unsigned long)i;
    uint32_t base = (uint32_t)k << 23;
    start();
    for (uint32_t j = 0; j < (1u << 23); j++) {
      crql_r r = crql_sincos(base + j);
      put_low_first(r.s);
      put_low_first(r.c);
    }
    finish(got);
    int ok = strcmp(got, list[k]) == 0;
    same += ok;
    printf("block %3lu, %08X to %08X: %s\n", k, (unsigned)base, (unsigned)(base + 0x7FFFFFu),
           ok ? "equal" : "DIFFERENT");
    fflush(stdout);
  }
  printf("BLOCKS %s: %d of %d equal\n", same == asked ? "HELD" : "FAILED", same, asked);
  return same == asked ? 0 : 1;
}

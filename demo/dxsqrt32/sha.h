// sha.h: SHA-256 through Windows' own bcrypt (in-box; nothing downloaded). Written by the assistant, 2026-11-18.
#ifndef S1_SHA_H
#define S1_SHA_H
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <bcrypt.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { BCRYPT_HASH_HANDLE h; } sha_t;
static BCRYPT_ALG_HANDLE g_sha_alg;

static void sha_die(const char *what, NTSTATUS s) {
    fprintf(stderr, "REFUSED: bcrypt %s failed 0x%08lx\n", what, (unsigned long)s); exit(3); }
static void sha_init(sha_t *c) {
    NTSTATUS s;
    if (!g_sha_alg && (s = BCryptOpenAlgorithmProvider(&g_sha_alg, BCRYPT_SHA256_ALGORITHM, NULL, 0)) != 0)
        sha_die("open", s);
    if ((s = BCryptCreateHash(g_sha_alg, &c->h, NULL, 0, NULL, 0, 0)) != 0) sha_die("create", s);
}
static void sha_update(sha_t *c, const void *p, size_t n) {
    const unsigned char *q = (const unsigned char *)p;
    while (n) { ULONG k = n > 0x40000000u ? 0x40000000u : (ULONG)n; NTSTATUS s = BCryptHashData(c->h, (PUCHAR)q, k, 0);
        if (s) sha_die("data", s); q += k; n -= k; }
}
static void sha_final_hex(sha_t *c, char out[65]) {
    unsigned char d[32]; NTSTATUS s = BCryptFinishHash(c->h, d, 32, 0); if (s) sha_die("finish", s);
    BCryptDestroyHash(c->h);
    for (int i = 0; i < 32; i++) sprintf(out + 2 * i, "%02x", d[i]);
    out[64] = 0;
}
static void sha_hex(const void *p, size_t n, char out[65]) { sha_t c; sha_init(&c); sha_update(&c, p, n);
    sha_final_hex(&c, out); }
#endif

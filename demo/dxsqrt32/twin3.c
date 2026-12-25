// twin3.c: the CPU twin of dxsqrt32_core.h (written by the assistant, 2026-11-18). The same text DXC compiles, here as
// C.
// Sweeps K1b, and K2b under ten proposal modes, over all 2^32 inputs against the frozen reference (ref.h), counting
// for K2b how many core inputs the decision accepted and how many went to K1b.
// Named by sha256: the header it compiles as C, and the reference it compares with.
//   3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8  ../../kernel/coq/dxsqrt32/dxsqrt32_core.h
//   6e0e6712839378ac79b0ece4808bfd93277ea3c821d5f0a7b6b7d455f39b8c94  ref.h
#include "sha.h"
#include "ref.h"
#include <process.h>
static __thread int g_mode;
static uint32_t hint_of(uint32_t p);
#define S1_HINT(p) hint_of(p)
#include "dxsqrt32_core.h"

enum { M_K1B, M_SQRTF, M_P1, M_M1, M_P2, M_M2, M_ZERO, M_INF, M_NAN, M_GARBAGE, M_FLUSHLIKE, NMODES };
static const char *NAMES[NMODES] = { "k1b", "k2b hint=cpu sqrtf", "k2b hint=+1", "k2b hint=-1",
    "k2b hint=+2",
    "k2b hint=-2", "k2b hint=0", "k2b hint=+inf", "k2b hint=NaN", "k2b hint=p*2654435761",
        "k2b hint=low 8 bits cleared" };

static uint32_t hint_of(uint32_t p) {
    float f, s; uint32_t u; memcpy(&f, &p, 4); s = sqrtf(f); memcpy(&u, &s, 4);
    switch (g_mode) {
    case M_P1: return u + 1u; case M_M1: return u - 1u; case M_P2: return u + 2u; case M_M2: return u - 2u;
    case M_ZERO: return 0u; case M_INF: return 0x7F800000u; case M_NAN: return 0x7FC00000u;
    case M_GARBAGE: return p * 2654435761u; case M_FLUSHLIKE: return u & 0xFFFFFF00u;
    default: return u;
    }
}

typedef struct { int mode; uint64_t lo, hi, mis, accepted, fallback; uint32_t first_mis; } job_t;
static unsigned __stdcall work(void *v) {
    job_t *j = (job_t *)v; g_mode = j->mode;
    for (uint64_t x = j->lo; x < j->hi; x++) {
        uint32_t b = (uint32_t)x, ref = ref_sqrt32(b), got;
        if (j->mode == M_K1B) got = s1_sqrt32_k1b(b);
        else {
            got = s1_sqrt32_k2b(b);
            if (s1_is_core(b)) { uint2 pe = s1_norm3(b); if (s1_k2b_decide(pe.x, hint_of(s1_canon(pe.x))).y)
                j->accepted++; else j->fallback++; }
        }
        if (got != ref) { if (!j->mis) j->first_mis = b; j->mis++; }
    }
    return 0;
}

int main(void) {
    if (!ref_env_ok()) { printf("REFUSED: MXCSR 0x%08x or the x87's precision\n", _mm_getcsr()); return 3; }
    SYSTEM_INFO si; GetSystemInfo(&si);
    int nt = (int)si.dwNumberOfProcessors - 2; if (nt < 1) nt = 1; if (nt > 64) nt = 64;
    int bad = 0;
    for (int mode = 0; mode < NMODES; mode++) {
        job_t jobs[64]; HANDLE th[64]; uint64_t step = ((1ull << 32) + nt - 1) / nt; DWORD t0 = GetTickCount();
        for (int i = 0; i < nt; i++) {
            memset(&jobs[i], 0, sizeof jobs[i]); jobs[i].mode = mode; jobs[i].lo = (uint64_t)i * step;
            jobs[i].hi = (uint64_t)(i + 1) * step; if (jobs[i].hi > (1ull << 32)) jobs[i].hi = 1ull << 32;
            th[i] = (HANDLE)_beginthreadex(NULL, 0, work, &jobs[i], 0, NULL);
            if (!th[i]) { printf("REFUSED: thread %d of %d did not start\n", i + 1, nt); return 3; }
        }
        if (WaitForMultipleObjects(nt, th, TRUE, INFINITE) == WAIT_FAILED) {
            printf("REFUSED: waiting for the threads failed\n"); return 3; }
        uint64_t mis = 0, acc = 0, fb = 0; uint32_t fm = 0; int seen = 0;
        for (int i = 0; i < nt; i++) { CloseHandle(th[i]); mis += jobs[i].mis; acc += jobs[i].accepted;
            fb += jobs[i].fallback;
            if (jobs[i].mis && !seen) { fm = jobs[i].first_mis; seen = 1; } }
        printf("TWIN3 %-40s inputs 4294967296 mismatches %llu", NAMES[mode], (unsigned long long)mis);
        if (mode != M_K1B)
            printf(" | core accepted by the decision %llu, by K1b %llu", (unsigned long long)acc,
            (unsigned long long)fb);
        if (mis) printf(" | first mismatch at 0x%08X", fm);
        printf(" | %.1f s\n", (GetTickCount() - t0) / 1000.0); fflush(stdout);
        if (mis) bad = 1;
    }
    printf("TWIN3 VERDICT: %s (%d threads)\n", bad ? "FAIL" : "PASS", nt);
    return bad;
}

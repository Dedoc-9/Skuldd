// s1gpu3.c: the S1 Direct3D 12 runner, third version (written by the assistant, DH-4). s1gpu2.c, the second version,
// stays as it is; the device runs on record are the earlier study's, of 2026-11-18. The changes: the result lines say
// S1GPU3, and main calls mk_fpenv_check() first (kernel/runtime/mk_fpenv.c, built and linked beside this
// file with the same flags). Any problem prints "s1gpu3: FPENV-BROKEN" and the name of each failing bit (ROUNDING,
// FTZ, DAZ, CONTRACT, TRAPS) on stderr and exits 4, before any file is read or any device opened, as Orlog's runtimes
// do; ref_env_ok's MXCSR check (exit 3) stays after it. The check reads the CPU's state on this thread only: the
// GPU's floating-point behaviour is a separate control. Build:
//   clang -O2 -ffp-contract=off -fno-fast-math -fno-math-errno s1gpu3.c ../../kernel/runtime/mk_fpenv.c
//       -o s1gpu3.exe -ld3d12 -ldxgi -ldxguid -lbcrypt
// From s1gpu2.c: it prints the identity of the machine it runs on (adapter, driver version, OS build): the reader's
// own machine; no line of the authors' runs ships with it. s1gpu2.c's changes from s1gpu.c, which is not in this tree:
//   - verify fills the output buffer with a sentinel before every dispatch (0xDEADBEEF and 0xCAFEBABE alternately,
//     negative normal numbers no sqrt kernel can return), so an output no thread wrote is counted, not compared with a
//     stale value (in the negative half every output but that of -0 is 0x7FC00000, where a stale value would pass);
//     --plant-skip N skips the dispatch of chunk N and must turn the run red;
//   - adapter, driver version and OS build are read before and after every run; a change refuses the run;
//   - paths: histogram of a kernel's outputs below 8 (for k2paths, which outputs K2's decision path; neither kernel
//     is in this tree);
//   - time: one command list per round, rounds interleaved in rotating order, the timestamp frequency read every
//     round, median / quartiles / min / max, per-round ratio to a named baseline, AC power recorded; --groups G for
//     small dispatches (latency regime), --nobarrier for back-to-back dispatches (throughput regime);
//   - info: highest shader model of the adapter (WARP too), and the sha256 of each pipeline's cached blob;
//   - --debug enables the debug layer and GPU-based validation, or refuses if the layer is not installed.
//   s1gpu3.exe verify <label> <cso> <sha> <REFERENCE> <registry> [--warp] [--debug] [--chunks a-b] [--plant-skip N]
//   s1gpu3.exe paths <label> <cso> <sha> [--warp] [--chunks a-b]
//   s1gpu3.exe time <class> <reps> <registry> <baseline-label> [--warp] [--groups G] [--nobarrier] <label> <cso> <sha>
//       ...
//   s1gpu3.exe info [--warp] [<label> <cso> <sha> ...]
// <registry> is a text file: verify (a new name will do) appends a line with the blob's sha256, the label and the
// adapter, driver and OS after a full run that held; time needs the file.
// Changed after s1gpu2.c, 2026-12-24: a word it does not know, or in the wrong place, refuses the run (exit 3; an
// unknown first word: exit 2), as does a --plant-skip outside the chunks run; before, such words were dropped, --warp
// among them. time runs a kernel only when the registry holds verify's line for its blob on this adapter, driver and
// OS; a label that begins with floor: is timed without one (for a shader that is no kernel, the floor of the table).
// Named by sha256: the header of the kernels it runs (it does not include it), the reference hash list it checks the
// reference against, and the blobs of K1b and K2b at the gate's options (DXC 1.8.2502.11; BLOB-AND-STREAM-SHA256.txt):
//   3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8  ../../kernel/coq/dxsqrt32/dxsqrt32_core.h
//   c74f45be6e0390a149c5eedff7485a32f47578b696d249cd9891618ce9282a83  REFERENCE-sqrt32-chunks.txt
//   d0395a872413fc5c379cd4d7ca86fa79325c668c6f52b54cf04bbded3bf033da  k1b-O0.cso
//   5d4bd61f2dce52e5ffd9fd6f78316780c3b3b1847a387e20568f4915f7eff5c3  k2b-O0.cso
#define COBJMACROS
#include "sha.h"
#include "ref.h"
#include "../../kernel/runtime/mk_fpenv.h"
#include <d3d12.h>
#include <dxgi1_4.h>
#include <stdint.h>

#define CH (1u << 23)
#define GROUPS (CH / 256u)
#define MAXK 16
#define S_A 0xDEADBEEFu
#define S_B 0xCAFEBABEu

static void die(const char *what, HRESULT hr) { printf("REFUSED: %s failed (hr 0x%08lx)\n", what, (unsigned long)hr);
    exit(3); }
#define CK(x, what) do { HRESULT hr_ = (x); if (FAILED(hr_)) die(what, hr_); } while (0)

static ID3D12Device *dev; static ID3D12CommandQueue *q; static ID3D12CommandAllocator *alloc;
static ID3D12GraphicsCommandList *cl; static ID3D12Fence *fence; static HANDLE fev; static UINT64 fval;
static ID3D12Resource *uav, *rb, *qrb, *sentA, *sentB; static ID3D12QueryHeap *qh; static char ident[512];

static void *read_file(const char *p, size_t *n) {
    FILE *f = fopen(p, "rb"); if (!f) { printf("REFUSED: cannot read %s\n", p); exit(3); }
    fseek(f, 0, SEEK_END); long z = ftell(f); fseek(f, 0, SEEK_SET);
    void *b = malloc((size_t)z); if (fread(b, 1, (size_t)z, f) != (size_t)z) { printf("REFUSED: short read %s\n", p);
        exit(3); }
    fclose(f); *n = (size_t)z; return b;
}
static ID3D12Resource *buffer(D3D12_HEAP_TYPE ht, UINT64 size, D3D12_RESOURCE_FLAGS fl, D3D12_RESOURCE_STATES st) {
    D3D12_HEAP_PROPERTIES hp = { ht, D3D12_CPU_PAGE_PROPERTY_UNKNOWN, D3D12_MEMORY_POOL_UNKNOWN, 0, 0 };
    D3D12_RESOURCE_DESC d = { D3D12_RESOURCE_DIMENSION_BUFFER, 0, size, 1, 1, 1, DXGI_FORMAT_UNKNOWN, { 1, 0 },
        D3D12_TEXTURE_LAYOUT_ROW_MAJOR, fl };
    ID3D12Resource *r;
    CK(ID3D12Device_CreateCommittedResource(dev, &hp, D3D12_HEAP_FLAG_NONE, &d, st, NULL, &IID_ID3D12Resource,
        (void **)&r), "buffer");
    return r;
}

// The identity a run is valid for: adapter, driver (user-mode version), OS build.
static void identity(int warp, char *out, size_t n, IDXGIAdapter1 **keep) {
    IDXGIFactory4 *fac; IDXGIAdapter1 *ad = NULL;
    CK(CreateDXGIFactory2(0, &IID_IDXGIFactory4, (void **)&fac), "factory");
    if (warp) CK(IDXGIFactory4_EnumWarpAdapter(fac, &IID_IDXGIAdapter1, (void **)&ad), "warp adapter");
    else {
        for (UINT i = 0; IDXGIFactory4_EnumAdapters1(fac, i, &ad) != DXGI_ERROR_NOT_FOUND; i++) {
            DXGI_ADAPTER_DESC1 d; IDXGIAdapter1_GetDesc1(ad, &d);
            if (!(d.Flags & DXGI_ADAPTER_FLAG_SOFTWARE)) break;
            IDXGIAdapter1_Release(ad); ad = NULL;
        }
        if (!ad) die("no hardware adapter", E_FAIL);
    }
    DXGI_ADAPTER_DESC1 d; IDXGIAdapter1_GetDesc1(ad, &d);
    LARGE_INTEGER umd = { 0 }; IDXGIAdapter1_CheckInterfaceSupport(ad, &IID_IDXGIDevice, &umd);
    char name[3 * 128 + 1]; WideCharToMultiByte(CP_UTF8, 0, d.Description, -1, name, sizeof name, NULL, NULL);
    typedef LONG(WINAPI * rgv_t)(OSVERSIONINFOW *); OSVERSIONINFOW ov; memset(&ov, 0, sizeof ov);
        ov.dwOSVersionInfoSize = sizeof ov;
    rgv_t rgv = (rgv_t)(void *)GetProcAddress(GetModuleHandleW(L"ntdll.dll"), "RtlGetVersion"); if (rgv) rgv(&ov);
    snprintf(out, n, "%s, driver %u.%u.%u.%u, OS %lu.%lu.%lu", name, HIWORD(umd.HighPart), LOWORD(umd.HighPart),
        HIWORD(umd.LowPart),
             LOWORD(umd.LowPart), ov.dwMajorVersion, ov.dwMinorVersion, ov.dwBuildNumber);
    if (keep) *keep = ad; else IDXGIAdapter1_Release(ad);
    IDXGIFactory4_Release(fac);
}
static void check_identity(int warp) {
    char now[512]; identity(warp, now, sizeof now, NULL);
    if (strcmp(now, ident)) { printf("REFUSED: the identity changed during the run: before %s, after %s\n", ident, now);
        exit(3); }
    printf("identity unchanged after the run\n");
}

static void setup(int warp, int debug) {
    if (debug) {
        ID3D12Debug *dbg; ID3D12Debug1 *dbg1;
        if (FAILED(D3D12GetDebugInterface(&IID_ID3D12Debug, (void **)&dbg))) {
            printf("REFUSED: the debug layer is not installed on this host\n"); exit(3); }
        ID3D12Debug_EnableDebugLayer(dbg);
        if (SUCCEEDED(ID3D12Debug_QueryInterface(dbg, &IID_ID3D12Debug1, (void **)&dbg1)))
            ID3D12Debug1_SetEnableGPUBasedValidation(dbg1, TRUE);
        printf("debug layer and GPU-based validation enabled\n");
    }
    IDXGIAdapter1 *ad; identity(warp, ident, sizeof ident, &ad);
    CK(D3D12CreateDevice((IUnknown *)ad, D3D_FEATURE_LEVEL_11_0, &IID_ID3D12Device, (void **)&dev), "device");
    D3D12_COMMAND_QUEUE_DESC qd = { D3D12_COMMAND_LIST_TYPE_COMPUTE, 0, D3D12_COMMAND_QUEUE_FLAG_NONE, 0 };
    CK(ID3D12Device_CreateCommandQueue(dev, &qd, &IID_ID3D12CommandQueue, (void **)&q), "queue");
    CK(ID3D12Device_CreateCommandAllocator(dev, D3D12_COMMAND_LIST_TYPE_COMPUTE, &IID_ID3D12CommandAllocator,
        (void **)&alloc), "allocator");
    CK(ID3D12Device_CreateCommandList(dev, 0, D3D12_COMMAND_LIST_TYPE_COMPUTE, alloc, NULL,
        &IID_ID3D12GraphicsCommandList, (void **)&cl), "list");
    CK(ID3D12GraphicsCommandList_Close(cl), "close");
    CK(ID3D12Device_CreateFence(dev, 0, D3D12_FENCE_FLAG_NONE, &IID_ID3D12Fence, (void **)&fence), "fence");
    fev = CreateEventW(NULL, FALSE, FALSE, NULL);
    uav = buffer(D3D12_HEAP_TYPE_DEFAULT, (UINT64)CH * 4u, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS,
        D3D12_RESOURCE_STATE_COMMON);
    rb = buffer(D3D12_HEAP_TYPE_READBACK, (UINT64)CH * 4u, D3D12_RESOURCE_FLAG_NONE, D3D12_RESOURCE_STATE_COPY_DEST);
    qrb = buffer(D3D12_HEAP_TYPE_READBACK, 8u * 4096u, D3D12_RESOURCE_FLAG_NONE, D3D12_RESOURCE_STATE_COPY_DEST);
    D3D12_QUERY_HEAP_DESC qhd = { D3D12_QUERY_HEAP_TYPE_TIMESTAMP, 4096, 0 };
    CK(ID3D12Device_CreateQueryHeap(dev, &qhd, &IID_ID3D12QueryHeap, (void **)&qh), "query heap");
}

static void submit_wait(void) {
    CK(ID3D12GraphicsCommandList_Close(cl), "close");
    ID3D12CommandList *lists[1] = { (ID3D12CommandList *)cl };
    ID3D12CommandQueue_ExecuteCommandLists(q, 1, lists);
    CK(ID3D12CommandQueue_Signal(q, fence, ++fval), "signal");
    if (ID3D12Fence_GetCompletedValue(fence) < fval) { CK(ID3D12Fence_SetEventOnCompletion(fence, fval, fev), "event");
        WaitForSingleObject(fev, INFINITE); }
}
static void *map(ID3D12Resource *r, size_t n) { void *p; D3D12_RANGE rg = { 0, n };
    CK(ID3D12Resource_Map(r, 0, &rg, &p), "map"); return p; }
static void unmap(ID3D12Resource *r) { D3D12_RANGE rg = { 0, 0 }; ID3D12Resource_Unmap(r, 0, &rg); }
static void transition(ID3D12Resource *r, D3D12_RESOURCE_STATES a, D3D12_RESOURCE_STATES b) {
    D3D12_RESOURCE_BARRIER br; memset(&br, 0, sizeof br);
    br.Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION; br.Transition.pResource = r;
    br.Transition.Subresource = D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES; br.Transition.StateBefore = a;
        br.Transition.StateAfter = b;
    ID3D12GraphicsCommandList_ResourceBarrier(cl, 1, &br);
}
static void uav_barrier(void) {
    D3D12_RESOURCE_BARRIER br; memset(&br, 0, sizeof br); br.Type = D3D12_RESOURCE_BARRIER_TYPE_UAV;
        br.UAV.pResource = uav;
    ID3D12GraphicsCommandList_ResourceBarrier(cl, 1, &br);
}

// Two default-heap buffers filled once with the sentinels, through an upload buffer.
static void make_sentinels(void) {
    ID3D12Resource *up = buffer(D3D12_HEAP_TYPE_UPLOAD, (UINT64)CH * 4u, D3D12_RESOURCE_FLAG_NONE,
        D3D12_RESOURCE_STATE_GENERIC_READ);
    sentA = buffer(D3D12_HEAP_TYPE_DEFAULT, (UINT64)CH * 4u, D3D12_RESOURCE_FLAG_NONE, D3D12_RESOURCE_STATE_COMMON);
    sentB = buffer(D3D12_HEAP_TYPE_DEFAULT, (UINT64)CH * 4u, D3D12_RESOURCE_FLAG_NONE, D3D12_RESOURCE_STATE_COMMON);
    for (int s = 0; s < 2; s++) {
        uint32_t *p; D3D12_RANGE none = { 0, 0 }; CK(ID3D12Resource_Map(up, 0, &none, (void **)&p), "map upload");
        for (uint32_t i = 0; i < CH; i++) p[i] = s ? S_B : S_A;
        ID3D12Resource_Unmap(up, 0, NULL);
        CK(ID3D12CommandAllocator_Reset(alloc), "reset");
            CK(ID3D12GraphicsCommandList_Reset(cl, alloc, NULL), "reset list");
        ID3D12GraphicsCommandList_CopyBufferRegion(cl, s ? sentB : sentA, 0, up, 0, (UINT64)CH * 4u);
        submit_wait();
    }
    ID3D12Resource_Release(up);
}

typedef struct { const char *label; ID3D12RootSignature *rs; ID3D12PipelineState *pso; } kern_t;
static void load_kernel(kern_t *k, const char *label, const char *path, const char *want) {
    size_t n; void *blob = read_file(path, &n); char h[65]; sha_hex(blob, n, h);
    if (strcmp(h, want)) { printf("REFUSED: %s has sha256 %s, not %s\n", path, h, want); exit(3); }
    k->label = label;
    CK(ID3D12Device_CreateRootSignature(dev, 0, blob, n, &IID_ID3D12RootSignature, (void **)&k->rs), "root signature");
    D3D12_COMPUTE_PIPELINE_STATE_DESC pd; memset(&pd, 0, sizeof pd);
    pd.pRootSignature = k->rs; pd.CS.pShaderBytecode = blob; pd.CS.BytecodeLength = n;
    CK(ID3D12Device_CreateComputePipelineState(dev, &pd, &IID_ID3D12PipelineState, (void **)&k->pso), "pipeline state");
}
static void begin(kern_t *k) {
    CK(ID3D12CommandAllocator_Reset(alloc), "allocator reset");
    CK(ID3D12GraphicsCommandList_Reset(cl, alloc, k->pso), "list reset");
    ID3D12GraphicsCommandList_SetComputeRootSignature(cl, k->rs);
    ID3D12GraphicsCommandList_SetComputeRootUnorderedAccessView(cl, 1, ID3D12Resource_GetGPUVirtualAddress(uav));
}
static void dispatch(uint32_t base, uint32_t groups) {
    ID3D12GraphicsCommandList_SetComputeRoot32BitConstant(cl, 0, base, 0);
    ID3D12GraphicsCommandList_Dispatch(cl, groups, 1, 1);
}

// A word that is misspelt or out of its place refuses the run: with a --warp dropped it would go to the hardware.
static void names(char **argv, int from, int to) {
    for (int i = from; i < to; i++)
        if (argv[i][0] == '-' || (strlen(argv[i]) > 6 && !strcmp(argv[i] + strlen(argv[i]) - 6, "--warp"))) {
            printf("REFUSED: %s stands where a name belongs\n", argv[i]); exit(3); }     // k1b--warp too
}
static void unknown(const char *o) { printf("REFUSED: %s is no option here, or lacks its value\n", o); exit(3); }
static int number(const char *s) {     // a whole number and nothing behind it
    char *e; long v = strtol(s, &e, 10); if (e == s || *e) unknown(s); return (int)v; }
static void parse_chunks(const char *s, uint32_t *c0, uint32_t *c1) {
    char junk;
    if (sscanf(s, "%u-%u%c", c0, c1, &junk) != 2 || *c1 > 511 || *c0 > *c1) {
        printf("REFUSED: chunks %s\n", s); exit(3); }
}
static uint32_t refbuf[CH];
static int cmp_dbl(const void *a, const void *b) { double x = *(const double *)a, y = *(const double *)b;
    return x < y ? -1 : x > y; }

// verify and paths share the loop; paths histograms instead of comparing.
static int run_chunks(int argc, char **argv, int paths) {
    const char *label = argv[2], *cso = argv[3], *sha = argv[4], *refp = paths ? NULL : argv[5],
        *reg = paths ? NULL : argv[6];
    int warp = 0, debug = 0, a0 = paths ? 5 : 7; uint32_t c0 = 0, c1 = 511; long skip = -1;
    const char *plant = NULL; char junk;
    names(argv, 2, a0);
    for (int i = a0; i < argc; i++) {
        if (!strcmp(argv[i], "--warp")) warp = 1; else if (!strcmp(argv[i], "--debug")) debug = 1;
        else if (!strcmp(argv[i], "--chunks") && i + 1 < argc) parse_chunks(argv[++i], &c0, &c1);
        else if (!strcmp(argv[i], "--plant-skip") && i + 1 < argc) plant = argv[++i];
        else unknown(argv[i]);
    }
    if (plant && (sscanf(plant, "%ld%c", &skip, &junk) != 1 || skip < (long)c0 || skip > (long)c1)) {
        printf("REFUSED: --plant-skip %s names no chunk of this run\n", plant); return 3; }
    char frozen[512][65]; memset(frozen, 0, sizeof frozen);
    if (!paths) {
        int nfz = 0; FILE *f = fopen(refp, "rb"); char line[256];
        if (!f) { printf("REFUSED: cannot read %s\n", refp); return 3; }
        while (fgets(line, sizeof line, f)) { unsigned k; char h[65];
            if (sscanf(line, "chunk %u %64s", &k, h) == 2 && k < 512) { strcpy(frozen[k], h); nfz++; } }
        fclose(f);
        if (nfz != 512) { printf("REFUSED: %d chunks listed\n", nfz); return 3; }
    }
    setup(warp, debug); make_sentinels();
    kern_t k; load_kernel(&k, label, cso, sha);
    printf("identity: %s%s\nkernel %s: blob sha256 %s\n", warp ? "WARP " : "", ident, label, sha);
    uint64_t mis = 0, mis_core = 0, mis_pol = 0, unwritten = 0, ref_ok = 0, hist[9] = { 0 }; int shown = 0;
    sha_t gs; sha_init(&gs);
    LARGE_INTEGER pf, t0, t1; QueryPerformanceFrequency(&pf); QueryPerformanceCounter(&t0);
    for (uint32_t c = c0; c <= c1; c++) {
        begin(&k);
        transition(uav, D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_COPY_DEST);
        ID3D12GraphicsCommandList_CopyBufferRegion(cl, uav, 0, (c & 1u) ? sentB : sentA, 0, (UINT64)CH * 4u);
        transition(uav, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        if ((long)c != skip) dispatch(c * CH, GROUPS);
        transition(uav, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COPY_SOURCE);
        ID3D12GraphicsCommandList_CopyBufferRegion(cl, rb, 0, uav, 0, (UINT64)CH * 4u);
        CK(ID3D12GraphicsCommandList_Close(cl), "close");
        ID3D12CommandList *lists[1] = { (ID3D12CommandList *)cl };
        ID3D12CommandQueue_ExecuteCommandLists(q, 1, lists);
        CK(ID3D12CommandQueue_Signal(q, fence, ++fval), "signal");
        uint32_t base = c * CH, sent = (c & 1u) ? S_B : S_A;
        if (!paths) {
            for (uint32_t i = 0; i < CH; i++) refbuf[i] = ref_sqrt32(base + i);
            char rh[65]; sha_hex(refbuf, sizeof refbuf, rh);
            if (strcmp(rh, frozen[c])) {
                printf("REFUSED: reference chunk %u is %s, not the frozen %s\n", c, rh, frozen[c]); return 3; }
            ref_ok++;
        }
        if (ID3D12Fence_GetCompletedValue(fence) < fval) {
            CK(ID3D12Fence_SetEventOnCompletion(fence, fval, fev), "event"); WaitForSingleObject(fev, INFINITE); }
        const uint32_t *g = map(rb, (size_t)CH * 4u);
        for (uint32_t i = 0; i < CH; i++) {
            if (g[i] == sent) unwritten++;
            if (paths) { hist[g[i] < 8u ? g[i] : 8u]++; continue; }
            if (g[i] != refbuf[i]) {
                uint32_t b = base + i; mis++; if (b - 1u < 0x7F7FFFFFu) mis_core++; else mis_pol++;
                if (shown < 8) {
                    printf("  mismatch at 0x%08X: reference 0x%08X, gpu 0x%08X%s\n", b, refbuf[i], g[i],
                    g[i] == sent ? " (sentinel: not written)" : ""); shown++; }
            }
        }
        sha_update(&gs, g, (size_t)CH * 4u);
        unmap(rb);
    }
    QueryPerformanceCounter(&t1);
    char gh[65]; sha_final_hex(&gs, gh);
    check_identity(warp);
    uint64_t inputs = (uint64_t)(c1 - c0 + 1) * CH;
    if (paths) {
        printf("S1GPU3 paths %s: chunks %u-%u, inputs %llu, unwritten %llu; output value counts:", label, c0, c1,
            (unsigned long long)inputs, (unsigned long long)unwritten);
        for (int v = 0; v < 9; v++) printf(" %s%d=%llu", v == 8 ? ">=" : "", v, (unsigned long long)hist[v]);
        printf("; wall %.1f s\n", (double)(t1.QuadPart - t0.QuadPart) / (double)pf.QuadPart);
        return unwritten ? 1 : 0;
    }
    printf("S1GPU3 verify %s: chunks %u-%u, inputs %llu, reference chunks equal to the frozen list %llu of %u, "
        "mismatches %llu "
           "(core %llu, policy %llu), outputs not written %llu, output stream sha256 %s, wall %.1f s\n", label, c0, c1,
           (unsigned long long)inputs, (unsigned long long)ref_ok, c1 - c0 + 1, (unsigned long long)mis,
               (unsigned long long)mis_core,
           (unsigned long long)mis_pol, (unsigned long long)unwritten, gh, (double)(t1.QuadPart - t0.QuadPart)
               / (double)pf.QuadPart);
    int exact = (mis == 0 && unwritten == 0 && ref_ok == (uint64_t)(c1 - c0 + 1));
    if (exact && c0 == 0 && c1 == 511 && skip < 0) {
        FILE *r = fopen(reg, "ab"); if (!r) { printf("REFUSED: cannot append to %s\n", reg); return 3; }
        fprintf(r, "%s %s %s%s%s\n", sha, label, warp ? "WARP " : "", debug ? "DEBUG " : "", ident); fclose(r);
    }
    printf("VERIFY %s: %s\n", label,
        exact ? (c0 == 0 && c1 == 511 ? "EXACT on all 2^32 inputs" : "EXACT on the chunks run") : "NOT EXACT");
    return exact ? 0 : 1;
}

// Whether the registry holds a line that verify wrote for this blob on this machine: sha256, label, identity.
static int verified(const char *reg, const char *sha) {
    size_t ns = strlen(sha), ni = strlen(ident);
    for (const char *l = reg, *e; *l; l = e + (*e != 0)) {
        e = l + strcspn(l, "\r\n");
        if ((size_t)(e - l) > ns + ni && !memcmp(l, sha, ns) && l[ns] == ' ' && !memcmp(e - ni, ident, ni)) return 1;
    }
    return 0;
}

static int do_time(int argc, char **argv) {
    const char *cls = argv[2]; int reps = number(argv[3]); const char *reg = argv[4], *basel = argv[5];
    uint32_t c0, c1, groups = GROUPS; int warp = 0, nobar = 0, a = 6;
    if (!strcmp(cls, "all")) { c0 = 0; c1 = 511; } else if (!strcmp(cls, "normal")) { c0 = 1; c1 = 254; }
    else if (!strcmp(cls, "subnormal")) { c0 = 0; c1 = 0; } else if (!strcmp(cls, "policy")) { c0 = 255; c1 = 511; }
    else parse_chunks(cls, &c0, &c1);
    for (; a < argc && argv[a][0] == '-' && argv[a][1] == '-'; a++) {
        if (!strcmp(argv[a], "--warp")) warp = 1; else if (!strcmp(argv[a], "--nobarrier")) nobar = 1;
        else if (!strcmp(argv[a], "--groups") && a + 1 < argc) groups = (uint32_t)number(argv[++a]);
        else unknown(argv[a]);
    }
    names(argv, 2, 6); names(argv, a, argc);
    int nk = (argc - a) / 3;
    if ((argc - a) % 3 || nk < 1 || nk > MAXK || reps < 1 || groups < 1 || groups > GROUPS) {
        printf("REFUSED: kernels, reps or groups\n"); return 3; }
    uint32_t nd = c1 - c0 + 1, last = nobar ? 1 : nd;     // the last query: only those that were ended are resolved
    if (nd + 1 > 4096) { printf("REFUSED: too many dispatches\n"); return 3; }
    size_t rn; char *regtxt = read_file(reg, &rn); regtxt = realloc(regtxt, rn + 1); regtxt[rn] = 0;
    setup(warp, 0);
    SYSTEM_POWER_STATUS ps; GetSystemPowerStatus(&ps);
    kern_t ks[MAXK]; int bi = -1;
    for (int i = 0; i < nk; i++) {
        const char *lab = argv[a + 3 * i], *sha = argv[a + 3 * i + 2];
        if (strncmp(lab, "floor:", 6) && !verified(regtxt, sha)) {
            printf("REFUSED: %s (%s) is not EXACT in the registry for this adapter, driver and OS; run verify first\n",
                lab, sha); return 3; }
        load_kernel(&ks[i], lab, argv[a + 3 * i + 1], sha);
        if (!strcmp(lab, basel)) bi = i;
    }
    if (bi < 0) { printf("REFUSED: no baseline %s among the kernels\n", basel); return 3; }
    uint64_t inputs = (uint64_t)nd * groups * 256u;
    printf("identity: %s%s; AC line %s; class %s (chunks %u-%u), %u groups of 256 per dispatch, %llu inputs per round, "
        "%s; %d rounds after 3 warm-up rounds\n",
           warp ? "WARP " : "", ident, ps.ACLineStatus == 1 ? "online" : ps.ACLineStatus == 0 ? "OFFLINE" : "unknown",
               cls, c0, c1, groups,
           (unsigned long long)inputs,
               nobar ? "no barrier between dispatches (throughput)" :
               "a UAV barrier between dispatches (per-dispatch latency)", reps);
    double *tot = calloc((size_t)reps * nk, sizeof(double)), *per = calloc((size_t)reps * nk * nd, sizeof(double)),
        *ratio = calloc((size_t)reps * nk, sizeof(double));
    int *nper = calloc((size_t)nk, sizeof(int));
    for (int r = -3; r < reps; r++) {
        for (int j = 0; j < nk; j++) {
            int i = (j + (r < 0 ? 0 : r)) % nk;
            UINT64 freq; CK(ID3D12CommandQueue_GetTimestampFrequency(q, &freq), "timestamp frequency");
            begin(&ks[i]);
            transition(uav, D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
            ID3D12GraphicsCommandList_EndQuery(cl, qh, D3D12_QUERY_TYPE_TIMESTAMP, 0);
            for (uint32_t c = c0; c <= c1; c++) {
                dispatch(c * CH, groups);
                if (!nobar) { uav_barrier();
                    ID3D12GraphicsCommandList_EndQuery(cl, qh, D3D12_QUERY_TYPE_TIMESTAMP, c - c0 + 1); }
            }
            if (nobar) ID3D12GraphicsCommandList_EndQuery(cl, qh, D3D12_QUERY_TYPE_TIMESTAMP, last);
            ID3D12GraphicsCommandList_ResolveQueryData(cl, qh, D3D12_QUERY_TYPE_TIMESTAMP, 0, last + 1, qrb, 0);
            submit_wait();
            if (r < 0) continue;
            const UINT64 *ts = map(qrb, (size_t)(last + 1) * 8u);
            tot[i * reps + r] = (double)(ts[last] - ts[0]) * 1e3 / (double)freq;
            if (!nobar) for (uint32_t d = 0; d < nd; d++)
                per[(size_t)i * reps * nd + nper[i]++] = (double)(ts[d + 1] - ts[d]) * 1e6 / (double)freq;
            unmap(qrb);
        }
        if (r >= 0) for (int i = 0; i < nk; i++) ratio[i * reps + r] = tot[i * reps + r] / tot[bi * reps + r];
    }
    check_identity(warp);
    GetSystemPowerStatus(&ps);
    printf("AC line at the end: %s\n", ps.ACLineStatus == 1 ? "online" : "NOT online");
    printf("%-26s %9s %9s %9s %9s %9s %10s %11s %10s\n", "kernel", "median ms", "p25 ms", "p75 ms", "min ms", "max ms",
        "ns/input", "disp med us", "x baseline");
    for (int i = 0; i < nk; i++) {
        double *t = tot + i * reps; qsort(t, (size_t)reps, sizeof *t, cmp_dbl);
        double *rt = ratio + i * reps; qsort(rt, (size_t)reps, sizeof *rt, cmp_dbl);
        double dm = 0; if (nper[i]) { double *p = per + (size_t)i * reps * nd;
            qsort(p, (size_t)nper[i], sizeof *p, cmp_dbl); dm = p[nper[i] / 2]; }
        printf("%-26s %9.3f %9.3f %9.3f %9.3f %9.3f %10.4f %11.2f %10.3f\n", ks[i].label, t[reps / 2], t[reps / 4],
            t[(3 * reps) / 4], t[0], t[reps - 1],
               t[reps / 2] * 1e6 / (double)inputs, dm, rt[reps / 2]);
    }
    return 0;
}

static int do_info(int argc, char **argv) {
    int warp = 0, a = 2; if (a < argc && !strcmp(argv[a], "--warp")) { warp = 1; a++; }
    names(argv, a, argc);
    if ((argc - a) % 3) { printf("REFUSED: each kernel needs a label, a cso and a sha\n"); return 3; }
    setup(warp, 0);
    printf("identity: %s%s\n", warp ? "WARP " : "", ident);
    D3D12_FEATURE_DATA_SHADER_MODEL sm = { (D3D_SHADER_MODEL)0x6F };     // asked downward from 6.15
    while (FAILED(ID3D12Device_CheckFeatureSupport(dev, D3D12_FEATURE_SHADER_MODEL, &sm, sizeof sm))
        && sm.HighestShaderModel > D3D_SHADER_MODEL_5_1)
        sm.HighestShaderModel = (D3D_SHADER_MODEL)(sm.HighestShaderModel - 1);
    printf("highest shader model: %d.%d\n", sm.HighestShaderModel >> 4, sm.HighestShaderModel & 15);
    for (; a + 2 < argc; a += 3) {
        kern_t k; load_kernel(&k, argv[a], argv[a + 1], argv[a + 2]);
        ID3DBlob *b; char h[65] = "unavailable";
        if (SUCCEEDED(ID3D12PipelineState_GetCachedBlob(k.pso, &b))) {
            sha_hex(ID3D10Blob_GetBufferPointer(b), ID3D10Blob_GetBufferSize(b), h); }
        printf("cached pipeline blob %s: sha256 %s\n", argv[a], h);
    }
    return 0;
}

// The floating-point state at entry (DH-4), refused as Orlog's runtimes refuse it: one line on stderr, status 4.
static void fpenv_enter(void) {
    static const char *const names[5] = {"ROUNDING", "FTZ", "DAZ", "CONTRACT", "TRAPS"};
    unsigned p = mk_fpenv_check(), i;
    if (p == 0) return;
    fputs("s1gpu3: FPENV-BROKEN", stderr);
    for (i = 0; i < 5; i++)
        if (p & (1u << i)) { fputc(' ', stderr); fputs(names[i], stderr); }
    fputc('\n', stderr);
    exit(4);
}

int main(int argc, char **argv) {
    fpenv_enter();
    if (!ref_env_ok()) { printf("REFUSED: MXCSR 0x%08x or the x87's precision\n", _mm_getcsr()); return 3; }
    if (argc >= 7 && !strcmp(argv[1], "verify")) return run_chunks(argc, argv, 0);
    if (argc >= 5 && !strcmp(argv[1], "paths")) return run_chunks(argc, argv, 1);
    if (argc >= 9 && !strcmp(argv[1], "time")) return do_time(argc, argv);
    if (argc >= 2 && !strcmp(argv[1], "info")) return do_info(argc, argv);
    fprintf(stderr, "usage: see the header of s1gpu3.c\n");
    return 2;
}

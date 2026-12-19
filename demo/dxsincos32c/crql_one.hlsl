// crql_one.hlsl: a PLANT of crql_k.hlsl: the sine of pattern 3E99999A has its last bit flipped. Otherwise the text of
// crql_k.hlsl. The gate accepts it against its own pinned list and refuses it against the kernel's.
#include "crql.h"
// crql.h sha256 dc805105590eb7103e87863161bbebbd1ce5b1a61853d7cfe40ae40c88971281
cbuffer P : register(b0) { uint g_base; };
RWStructuredBuffer<uint> outb : register(u0);
[RootSignature("RootConstants(num32BitConstants=1, b0), UAV(u0)")]
[numthreads(256, 1, 1)]
void main(uint3 t : SV_DispatchThreadID) {
    uint p = g_base + t.x;
    crql_r r = crql_sincos(p);
    if (p == 0x3E99999Au) { r.s = r.s ^ 1u; }
    uint at = (p & 0x7FFFFFu) << 1u;
    outb[at] = r.s;
    outb[at + 1u] = r.c;
}

// crql_c1.hlsl: a CONTROL the gate must refuse: a floating-point operation in the output. Otherwise the text of
// crql_k.hlsl.
#include "crql.h"
// crql.h sha256 dc805105590eb7103e87863161bbebbd1ce5b1a61853d7cfe40ae40c88971281
cbuffer P : register(b0) { uint g_base; };
RWStructuredBuffer<uint> outb : register(u0);
[RootSignature("RootConstants(num32BitConstants=1, b0), UAV(u0)")]
[numthreads(256, 1, 1)]
void main(uint3 t : SV_DispatchThreadID) {
    uint p = g_base + t.x;
    crql_r r = crql_sincos(p);
    uint at = (p & 0x7FFFFFu) << 1u;
    outb[at] = asuint(sqrt(asfloat(r.s)));
    outb[at + 1u] = r.c;
}

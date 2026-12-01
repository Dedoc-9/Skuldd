// k1b.hlsl: kernel K1b, one input pattern per thread (g_base plus the thread index); its result pattern is stored.
#define S1_HINT(p) asuint(sqrt(asfloat(p)))
#include "dxsqrt32_core.h"
// dxsqrt32_core.h sha256 3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8
cbuffer P : register(b0) { uint g_base; };
RWStructuredBuffer<uint> outb : register(u0);
[RootSignature("RootConstants(num32BitConstants=1, b0), UAV(u0)")]
[numthreads(256, 1, 1)]
void main(uint3 t : SV_DispatchThreadID) {
    outb[t.x] = s1_sqrt32_k1b(g_base + t.x);
}

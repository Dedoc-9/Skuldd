// p2b.hlsl (S1 v3, 2026-11-18): a plant of K2b (its integer decision removed), which the gate must refuse
#define S1_HINT(p) asuint(sqrt(asfloat(p)))
#include "dxsqrt32_core.h"
// dxsqrt32_core.h sha256 3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8
cbuffer P : register(b0) { uint g_base; };
RWStructuredBuffer<uint> outb : register(u0);
[RootSignature("RootConstants(num32BitConstants=1, b0), UAV(u0)")]
[numthreads(256, 1, 1)]
void main(uint3 t : SV_DispatchThreadID) {
    uint b = g_base + t.x;
    uint2 pe = s1_norm3(b);
    uint q = asuint(sqrt(asfloat(s1_canon(pe.x)))) - 0x4A800000u;
    outb[t.x] = s1_is_core(b) ? (pe.y << 23u) + q : s1_policy(b);
}

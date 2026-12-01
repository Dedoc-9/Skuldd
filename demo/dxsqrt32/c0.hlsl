// c0.hlsl (S1, written by the assistant, 2026-11-18): the control (the native-sqrt kernel), which the gate must refuse
#define S1_HINT(p) asuint(sqrt(asfloat(p)))
#include "dxsqrt32_core.h"
// dxsqrt32_core.h sha256 3496bbdec6488a5d75dc1883d13d38a5125636b70dab702db3061a4e707afad8
cbuffer P : register(b0) { uint g_base; };
RWStructuredBuffer<uint> outb : register(u0);
[RootSignature("RootConstants(num32BitConstants=1, b0), UAV(u0)")]
[numthreads(256, 1, 1)]
void main(uint3 t : SV_DispatchThreadID) { uint b = g_base + t.x; outb[t.x] = asuint(sqrt(asfloat(b))); }

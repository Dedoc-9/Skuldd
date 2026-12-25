# Bit-exact results on Direct3D GPUs

An engineering note, written by the assistant at the owner's request of 2026-11-18. No GPU result is part of the
guarantee of `docs/paper/SYSTEM-GUARANTEES.md`. What is proved is about a Coq model of two of the kernels below:
`docs/engineering/DXSQRT32.md`. The grades used: READ (a source was read), MEASURED (a run produced the number),
REPORTED (an agent of the assistant's model family read or ran it, not checked again), DECLARED (a vendor's promise not
measured here), ARGUED (reasoned, not run or proved), NOT_MEASURED.

## The statement it answers

> Microsoft's Direct3D documents confirm that 32-bit GPU shaders may truncate rather than round, flush denormals to
> zero, and allow 1-ULP error on sqrt and rcp, so a GPU result can be checked against the reference but never
> guaranteed bit-exact.

The first half is true of Direct3D's 32-bit floating-point instructions, with one doubt, about truncation. Their
rules flush denormals, allow sqrt and rcp to be 1 ULP off (the shader instruction `rcp` more: a relative error of
2^-21), leave fused operations loose and give no rounding control. For add, subtract and multiply both of
Microsoft's documents ask 0.5 ULP, but the page "Floating-point rules (Direct3D 11)" on learn.microsoft.com then lets
hardware truncate, while the Direct3D 11.3 functional specification equates 0.5 ULP with round to nearest even and
says that truncation would need 1 ULP (READ, 2026-12-24: that page; the specification's sections 3.1.2, 3.1.3 and
22.10.18). These are Direct3D 11's rules; the README of the specification's repository says that Direct3D 12's
specifications, under which the runs below were made, build on that text (READ). The second half does not follow for
every kernel. Those rules bind fp32 instructions only. A kernel in which **no fp32 instruction decides an output bit**
is outside them.

## How a kernel stays exact

Direct3D specifies its integer instructions exactly: 32-bit results wrap modulo 2^32, there is no ULP allowance, no
truncation option and no flush (DECLARED by Microsoft; READ, 2026-12-24: the D3D11.3 specification, sections 22.11 and
22.12, where only the overflow of `msad` is left open; DXC's DXIL.rst). In two kinds of kernel only such instructions
decide an output bit:

- **An integer kernel** computes the binary32 result that round-to-nearest-even gives for the exact value with
  32-bit integer operations alone.
- **A proposal and an exact decision.** The device's own fp32 result is a candidate only. An integer test compares
  the candidate with the exact value and accepts it, corrects it within a bounded number of steps, or falls back to
  the integer kernel. The device's fp32 accuracy then changes the speed, never the answer.

Either way the output bits rest on the integer semantics and on the kernel's own logic, not on the device's
floating-point accuracy. That is ARGUED, and for one function it is MEASURED below.

Three things a compiled shader must also be held to, each found in this work (MEASURED unless marked):

- **The exact operation list.** DXC's default compile folded the binary64 narrowing step
  `c = (2^29 + 1) * v; r = c - (c - v)` to the identity, which no "forbidden instruction" rule would catch. DXIL
  permits this: float operations may be refactored unless they are `precise` or compiled with `/Gis` (READ: DXC's
  DXIL.rst, "Precise qualifier"). So a gate
  compares the count of each kind of DXIL operation in every compiled shader with a pinned list, and refuses any
  difference in the counts. A count does not see a changed constant or another order. For these the gates in `demo/`
  compare the kernels' blobs with the recorded ones when DXC is the release that made those (since 2026-12-24).
- **LLVM's undefined behaviour.** DXIL's integer code is LLVM IR, in which division by zero is undefined and `nsw`
  overflow is poison (READ in the language reference of LLVM 3.7, whose IR DXIL uses). The gate refuses the `nsw`,
  `nuw` and `exact` flags and every integer division; the kernels use unsigned integers only. DXC releases before late
  2026 could emit wrong no-wrap flags. Fixes were merged from
  2026-10-26 to 2026-11-19 (pull requests 9030, 9110, 9078, 9121), and release 1.10.2611 holds only the first two
  (READ), so the gate refuses the flags instead of trusting them.
- **Intrinsics that replace user code.** HLSL's float intrinsic `normalize` silently replaced a user function of that
  name, with no warning under `-WX`. The gate's float rule caught it on the first disassembly; every kernel name is
  now prefixed and linted.

## What was measured: sqrt32 on Direct3D 12

- The reference: one output for each of the 2^32 binary32 input patterns, with 512 chunk hashes fixed before any GPU
  run. On every positive finite pattern that is not zero it comes from the operation sequence of the frozen sqrt32
  graph (`kernel/coq/p32/Graphs.v`), on every other pattern from the rule in `demo/dxsqrt32/ref.h`. MEASURED.
- Four kernels, two integer kernels and two proposal-and-decision kernels, returned output bits equal to the reference
  on all 4,294,967,296 input patterns on one hardware GPU (not named here). All four also did so on Microsoft's WARP
  software device, the first integer kernel and the first proposal kernel in their build at DXC's -O0. The output
  streams' sha256 equal the reference stream's. MEASURED: exhaustive, one host, one driver, one DXC release.
- The checks see a kernel that is not exact. A kernel with one planted bit error was reported at exactly that input.
  On the 2,139,095,039 positive finite inputs, the device's native fp32 sqrt differed from the reference on 330,391,011
  (denormal inputs flushed, results 1 ULP off), so that device does use the latitude the rules give. The first proposal
  kernel with its integer decision removed returns the proposal and differed on the same 330,391,011. The gate accepted
  the four kernels and refused the native-sqrt kernel and the kernel without its decision. MEASURED.
- The CPU twins of the proposal kernels, given proposals that are wrong on purpose, gave 0 mismatches over the 2^32
  inputs in every mode (`demo/dxsqrt32/twin3.c` lists those of K2b's twin). MEASURED. The first run, on an earlier
  form of K2's exact test, had found 127 wrong results in each of two modes, the first at 0x017FFFFF; the test was
  corrected before the runs that held (REPORTED: the consoles are not in this tree).

## Nearest work by others

READ in the code and the papers, 2026-12-24; none of it was run here. "All inputs" means all 2^32 binary32 patterns.
Letters with a number are rows of `docs/engineering/DXSQRT32.md`.

- **Both kinds of kernel, on four GPUs.** gpu-bitexact (github.com/gpu-bitexact/gpu-bitexact, since 30 November 2026)
  is a library of Slang shaders for Vulkan. It has an integer square root, and one that corrects the device's root by
  an exact integer test and falls back to the integer root. Both equal a CPU reference on all inputs on GPUs of NVIDIA,
  AMD and Intel. It also has an exact division, a list of allowed shader instructions, and broken shaders that test the
  list. In devices and in functions it goes further than this page. It has no proof.
- **An integer kernel with a proved model.** as-if (github.com/phongndo/as-if, 21 December 2026) has a binary32 square
  root and reciprocal for Vulkan, in integers only. The root's Lean 4 model is proved right on every input, and both
  shaders gave a CPU's results on all inputs on one AMD GPU (K3).
- **Integer shaders.** Dolphin, a console emulator, moved its pixel shaders from floats to integers in 2014 (pull
  request 68). E. Tournier's libSoftFloat (2016, 2017) has binary64 add, multiply and divide in GLSL, in integers only,
  after J. Hauser's SoftFloat; Mesa's `float64.glsl` (2019) has the square root too. The binary32 square root in
  integers only, tested on samples: prosper, for Vulkan, rounded in any of four directions (pull request 4232, October
  2026), and NVIDIA's `OmmSoftwareSqrt`, for HLSL and C++ (October 2026; K3).
- **A device's estimate, corrected exactly.** Ink (WGSL, November 2026; K6) needs nothing of the estimate: it keeps the
  device's root or a neighbour only after an exact integer check, and otherwise finds the root by integer bisection.
  The others need an estimate near enough: contract-ggml-rd-guest (pull request 18, October 2026; inputs from 2^-64
  up), Loom in ROCm/hrx-system (pull request 3863, December 2026) and, on Direct3D 12, wronggpu (November 2026; tested
  on a GPU on all positive normal inputs; K6) and Principia (pull request 374, December 2026; normal inputs). gpu2d
  (pull request 40, November 2026) takes the floor root of a 48-bit integer, for Direct3D 11 too. No proof was found in
  any of them.
- **The same design with a proof, on a CPU.** FloatLib (Lean 4, arXiv:2609.19352; in its code since October 2026): the
  processor's square root proposes a 64-bit integer root, exact squares check it and its neighbours, and integers
  compute it otherwise. The theorem holds for every input, and its proof uses nothing about the proposal (S3).
  FloatLib's binary32 square root stands on it.
- **All inputs on a device.** The OpenCL conformance suite, public since 2017, can run a one-argument function on all
  inputs; its entry `sqrt_cr`, for devices that claim a correctly rounded root, allows no error (E2). N. Juffa tested a
  CUDA sequence of their own on all inputs in 2021 (K6). B. Gladman and others (August 2026) found the `sqrt` of CUDA
  and of ROCm correctly rounded on all inputs, each on one GPU (E2). SFU-Sim (arXiv:2611.13879, November 2026) matches
  NVIDIA's special functions bit for bit on all inputs, and plants a single-bit fault to show that its comparison sees
  one.
- **Proofs and models of GPU programs.** A. Browne and others (arXiv:2610.24548, October 2026) prove in Lean that a
  sequential version of each of 30 CUDA kernels equals its specification over Float32, bit for bit; functions such as
  `expf` are left as symbols, and the translation from CUDA and an SMT solver are trusted. TxVerify proves statements in
  Lean about compiled PTX, with rounded arithmetic read as exact reals; as-if, that the PTX text of 38 functions gives
  the correctly rounded result unless the thread stops (READ on 2026-12-25); and lean-spv, what compiled integer shaders
  for Vulkan return (E1). TensorLean (W. Qiang and others, arXiv:2612.05654, December 2026; its abstract was read)
  checks compiled PTX against specifications over the reals, with Lean and SMT solvers, and then bounds the rounding
  error. ptxlean (Lean 4, since November 2026) models PTX's instructions, the rounded square root among them, and
  compares them with a GPU.

The kernels here are for Direct3D 12, and two of them have a Coq model with a proof. The other proof about a shader's
square root that was found is as-if's (N8 gives the searches).

## What it does not show

- No proof about a device. The kernels' correctness on all inputs is MEASURED on one device. That is a certificate of
  those runs on that device, driver and compiled shader: not a theorem, and not a guarantee for later runs. The Coq
  proof covers one kernel of each kind, K1b and K2b, and not the other two (`docs/engineering/DXSQRT32.md`).
- One GPU, one driver, one DXC release, and WARP. Other vendors and drivers: NOT_MEASURED. The exhaustive check must be
  run again for each device and driver.
- Not fault or tamper resistance. Every result here assumes hardware that executes its instructions as specified, in
  runs whose kernel, inputs and outputs no one alters. A hardware fault, transient or induced, can change any output,
  integer or float: GPU code has flipped bits in a GPU's GDDR6 memory (GPUHammer, USENIX Security 2025), and an
  unprivileged kernel has used such flips to read and write other processes' GPU memory (GPUBreach, IEEE S&P 2026)
  (READ, 2026-12-24: the abstracts, arXiv:2507.08166 and arXiv:2605.03812). A mismatch with the reference shows that a
  run was wrong, not whether a fault or a person made it wrong (ARGUED).
- One function. rsqrt32, hypot32, exp32 and the turns kernel of `sincos32` have not run on a GPU; an integer kernel for
  the sine and cosine of 2 pi x has (`docs/engineering/SINCOS32C.md`). hypot32's frozen graph is faithful,
  not correctly rounded, so it needs binary64 arithmetic emulated in integers, or native doubles. Direct3D's doubles
  are optional and specified as IEEE 754, but for the reciprocal (DECLARED). The D3D11.3 specification contradicts
  itself on double denormals (sections 3.1.4 and 22.14.6) and on the rounding of `dtof` (3.2.2 and 22.17.1), so
  neither is relied on here.
- Other routes were not run here. Vulkan's float controls (round to nearest even, denormals preserved, no
  contraction) are optional properties of a device; where they hold, fp32 add, sub and mul have a specified rounding,
  and a fused fma needs the extension `VK_KHR_shader_fma` (2025). CUDA's `_rn` intrinsics give one for fp32 add, sub,
  mul, fma and the square root. READ, 2026-12-24; NOT_MEASURED.
- The run records name the device and are kept outside this tree; `kernel/records/INDEX.md` gives the sha256 of K1b's
  and K2b's and of the study's verdict, which holds the output of K2b's twin; no file here gives those of the other two
  kernels, of the device's own square root or of the other proposal kernel's twin.
  `demo/dxsqrt32/` holds the reference's chunk hashes and sources of K1b and K2b that compile to the shaders that ran.

import AsmExtern

open Kraken.X64 AsmExtern

-- ANCHOR: double
def double_prototype (x : UInt64) : UInt64 := x + x

def prog : Program := ⸨prog|
double:
  leaq (%rdi,%rdi), %rax
  ret⸩

theorem double_spec : Implements prog "double" double_prototype := by
  asm_exec

@[asm_extern double_spec] def double := double_prototype
-- ANCHOR_END: double

def rsqrt_prog : Program := ⸨prog|
-- ANCHOR: rsqrt
rsqrt:
  movl $0x00800000, %eax
  movd %eax, %xmm1
  maxss %xmm1, %xmm0          -- x' = max(x, 2^-126)
  movd %xmm0, %eax
  shrl $1, %eax
  movl $0xdf0b3a00, %ecx
  subl %eax, %ecx
  movd %ecx, %xmm1            -- z = -y0, y0 = bits⁻¹(0x5f0b3a00 - bits(x')/2)
  mulss %xmm1, %xmm0
  mulss %xmm1, %xmm0
  movl $0x3ff20c00, %eax
  movd %eax, %xmm2
  subss %xmm2, %xmm0
  mulss %xmm1, %xmm0          -- y = y0 (A - x' y0²)
  ret
-- ANCHOR_END: rsqrt
⸩

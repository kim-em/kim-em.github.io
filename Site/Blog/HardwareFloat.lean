import VersoBlog
import Site.Categories
open Verso Genre Blog

#doc (Post) "Floating point, bit for bit" =>

%%%
authors := ["Kim Morrison"]
date := {year := 2026, month := 12, day := 14}
categories := [Site.lean]
%%%

Lean 4 already has `Float` and `Float32`. At run time they are the machine's
doubles and singles. For proofs, Lean core gives them a logical model,
`Float.Model`, which rounds to nearest-even and has one canonical NaN.

That is fine for ordinary programs. But it isn't what a chip does:
- there are four rounding modes;
- there are sticky exception flags;
- NaN payloads propagate;
- x86 and Arm disagree about the default NaN's sign, NaN-to-integer
  conversion, and when tininess is detected.

If you are verifying a compiler, or reasoning about real numerical code, you
need the bits the hardware actually produces.

[`lean-hardware-float`](https://github.com/kim-em/lean-hardware-float) is a
bit-exact Lean 4 specification of IEEE 754 binary arithmetic. It covers x86-64
(SSE, SSE2 and FMA3, under MXCSR) and AArch64 (A64 scalar, under FPCR and
FPSR), in binary16, binary32, binary64 and bfloat16. It specifies result bits,
NaN payloads, the signs of zeros, and every sticky flag.

There's also a [Verso manual](https://kim-em.github.io/lean-hardware-float/).

The architecture-neutral core is defined once over `Rat`. Each architecture
plugs in a policy: its NaN rules, tininess detection and flushing behaviour.
There are `@[csimp]` lemmas for fast implementations at run time: binary32
and binary64 arithmetic runs on the host FPU via core's `Float` and `Float32`,
falling back to integer code for NaNs.
The library is tested on AMD EPYC
and Graviton4 machines, and against Berkeley TestFloat and glibc. We also
build on core's new `Float` model types, and prove that at the default control
registers the library agrees with core's `Float` model, up to NaN
canonicalisation.

It also covers C's `long double` on both targets. On x86-64 that is the x87
80-bit extended format, specified under the full x87 control word: rounding
control, precision control (so the double rounding you get from x87 code
compiled for `double`), and unmasked exceptions. It is tested on the EPYC
under 156 control words. On AArch64, `long double` is binary128 implemented
in software by the C runtime. We wrote its policy from black-box observation
and test it on Graviton4 against the C library's own arithmetic, `strtold`
and `printf`.

The first release is
[`v4.38.0-rc2-patch1`](https://github.com/kim-em/lean-hardware-float/releases/tag/v4.38.0-rc2-patch1).

# Removing Flocq from CompCert4Lean

[CompCert4Lean](https://github.com/fanlong/compcert4lean), a Lean port of the
CompCert verified C compiler, needed float semantics too. Until now it got
them from a line-by-line Lean translation of
[Flocq](https://flocq.gitlabpages.inria.fr/), CompCert's floating-point
library: 51,000 lines under LGPL-3. Arithmetic ran on Lean core's
`Float.Model`, while comparisons and conversions ran on translated Flocq, but there wasn't actually a proof that these agreed.

[PR #29](https://github.com/fanlong/compcert4lean/pull/29) replaces all of
that with `lean-hardware-float`:
- every `Float` and `Float32` operation in the compiler is now the library's
  x86 operation;
- every float lemma the compiler's correctness proof uses is deduced from
  the library's theory;
- the Flocq translation and its supporting files are deleted, about 84,000
  lines.

The compiler's output is byte-identical on all the test files. Float operations are now about 15–2,900× faster.
(Although to be clear floats were never a bottleneck in CompCert4Lean.)


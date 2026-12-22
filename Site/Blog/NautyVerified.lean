import VersoBlog
import Site.Categories
open Verso Genre Blog

#doc (Post) "Optimizing C libraries using Lean" =>

%%%
authors := ["Kim Morrison"]
date := {year := 2026, month := 12, day := 22}
categories := [Site.lean, Site.performance]
%%%

Recently I demonstrated how to optimize Lean code using the "proved specifications, then aggressive AI optimization" route, showing how we could implement [a DEFLATE library in Lean that was faster than Rust](/blog/2026-7-24-why-lean-is-faster-than-rust/).

In a different direction, I took one of my favourite algorithms, Brendan McKay's graph isomorphism solver [`nauty`](https://users.cecs.anu.edu.au/~bdm/nauty/), and reimplemented it in Lean and [proved that it correctly decided the graph isomorphism problem](/blog/2026-9-5-certified-graph-isomorphism-in-lean/). This is published as part of [Hex](https://leanprover.github.io/hex/), my Lean computer algebra library. But Brendan reasonably asked me "but what does this tell us about the original C code?" --- my correctness proof was only about the Lean reimplementation, and there's no guarantee besides conformance testing that this was faithful.

We've now made some progress on this, in [`nauty-verified`](https://github.com/kim-em/nauty-verified), in several directions:

1. proved that `nauty`'s C code, according to the C semantics provided by [`compcert4lean`](https://github.com/fanlong/compcert4lean) (which is a port of the original [CompCert](https://compcert.org/)), implements exactly the same algorithm as the Lean implementation in [HexGraphIso](https://github.com/leanprover/hex-graph-iso), and hence because that correctly decides graph isomorphism, so does `nauty`'s C code.
2. proved that if you compile `nauty`, using _either_ the verified `compcert4lean` compiler _or_ `gcc -O4`, then that assembly code implements exactly the same algorithm as HexGraphIso, and hence is correct. For `compcert4lean` this goes via its proof that compilation preserves behaviour from CompCert's C semantics to CompCert's x86-64 ASM semantics (we run it with CompCert's optimizations turned off, since not all of their proofs have been ported yet; every pass we do use is fully proved). For `gcc` we prove the resulting assembly correct directly, against [Kraken](https://github.com/AeneasVerif/kraken)'s x86-64 semantics.
3. note that we have two independent proofs of correctness about the ASM: one a proof directly about the Kraken semantics of the `gcc` ASM, and one composed out of the proof from 1. about the CompCert semantics, and a proof that "`compcert4lean` compiles this C code to that ASM", checked by running the compiler inside Lean's kernel.

Nice!

(In fact, the proofs above aren't only about correctly deciding graph isomorphism, but all the functionality of `nauty`: canonical labelling, orbits, and automorphism group generators.)

Some caveats:

* We only prove results for graphs with at most 65536 vertices (and colours): `nauty` does its arithmetic in 32-bit `int`s, and this bound guarantees nothing overflows.
* Point 1 above is really about the Clight code that CompCert's frontend produces from the `nauty` source: CompCert's C parser and elaborator are being trusted here.
* We have some patches to Kraken semantics which haven't been upstreamed yet.

Now that we have correctness proofs, let's use them to optimize! I explored three approaches:

* We can modify the original `nauty` C code, preserving the C semantics proof that it implements the same algorithm as HexGraphIso.
* We can just write our own ASM (starting from `gcc`'s output; it would be fun to try a "clean room" ASM re-implementation), constrained by the corresponding proof about the Kraken semantics.
* We can mix the two: compile the C with `compcert4lean`, but swap out a handful of hot functions for hand-written ASM, each proved against Kraken semantics, and glued to the CompCert side by a small model of the calling convention. This way, the binary we benchmark has all of `nauty`'s C compiled by the verified `compcert4lean`.

All three work pretty well! (The [write-up](https://github.com/kim-em/nauty-verified/blob/opt/bench/experiments/verified-opt/WRITEUP.md) has all the details, with links to each approach's branch.) Here's the progressive speed ups we reached (I did all this in parallel for `nauty`'s sparse and dense graph modes), with `nauty` as compiled by `gcc` as the baseline. Note that for modifying the C code, we're using a proof about the CompCert C semantics, but measuring runtime using the unverified `gcc` compilation.

![Optimizing the C: best proved C so far, dense and sparse](/figures/nauty-verified-c.svg)

_Modifying the C. Each point is a new version of the C, proved against CompCert's C semantics, and timed compiled by `gcc` (with `gcc` trusted)._

![Optimizing the assembly: best proved assembly so far, dense and sparse](/figures/nauty-verified-asm.svg)

_Rewriting the assembly. Each point is a new ELF binary, proved directly against Kraken's x86-64 semantics, starting from `gcc`'s output (1×)._

![Hybrid: best proved CompCert C plus proved assembly routines so far, dense and sparse](/figures/nauty-verified-hybrid.svg)

_The hybrid. Each point is a new ELF binary: C compiled by `compcert4lean`, plus hand-written ASM routines proved against Kraken semantics. It starts low because `compcert4lean` runs without optimizations: unmodified `nauty` compiled by it is about half as fast as with `gcc`._

The headline result is pretty good: the proved assembly is 3.2× faster than `gcc`-compiled `nauty` on dense graphs (4.5× in total time over the 149-graph benchmark), and 1.34× faster on sparse graphs (1.6× in total time). The proved C reaches 2.0× on dense and 1.15× on sparse. Even against `nauty` compiled with `gcc -march=native`, the proved assembly is about 2.8× faster on dense graphs (our optimized builds do need a CPU with AVX2). The hybrid gets most of the way there too: 3.1× on dense and 1.25× on sparse. (These aren't the 100x and 1000x improvements you sometimes see from assembly optimization: but remember here that `nauty` is low-level C code that has been hand tuned over decades by an expert: I'm pretty pleased with these results.)

What's next? I think we need a verified _optimizing_ C compiler written in Lean, proved all the way down to machine code, under an Apache licence. Then the 2× from modifying the C wouldn't need us to trust `gcc` at all.
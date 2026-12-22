import VersoBlog
open Verso Genre Blog

#doc (Page) "Kim Morrison" =>

%%%
showInNav := false
htmlId := some "frontpage"
%%%

:::htmlDiv (class := "prompt-line")
{htmlSpan (class := "prompt")}[kim@lean:~\$ ]whoami
:::

kim morrison — programming mathematics & mathematics for programming.

I work at the [Lean Focused Research Organization](https://lean-lang.org/fro).
I am a maintainer of the [Mathlib formal mathematics library](https://leanprover-community.github.io/), which aims to curate and perfect mathematical knowledge as a coherent formal library.
Mathlib is a large open-source community project, which serves as the foundation for all mathematical formalization in the Lean ecosystem.
I helped found the [Mathlib Initiative](https://mathlib-initiative.org/), and am a member of the strategic advisor board there.
I'm the founder and maintainer of [Tau Ceti](https://github.com/TauCetiProject/TauCeti), a library of reusable formalized mathematics which uses AI implementors and reviewers to follow human curated roadmaps.

I build automation for the Lean language, making it easier for humans and AIs to write difficult proofs.
I also have time for experiments building Lean libraries and tactics using AI,
to demonstrate what is possible when we combine the power of generative AI,
the Lean language for automation, and the Lean kernel for reliable verification.

Posts:

* [Optimizing C libraries using Lean](/blog/2026-12-22-optimizing-c-libraries-using-lean/) — nauty's C is proved to compute exactly what HexGraphIso computes, and those proofs let AI agents speed it up: 3.2× on dense graphs, in proved assembly.
* [Programming languages are dead! Long live Lean & Assembly](/blog/2026-12-15-programming-languages-are-dead-long-live-lean--assembly/) — `@[asm_extern]` replaces a Lean function's compiled code with assembly proved to implement it, which makes a harness for asking an AI for fast, verified assembly.
* [Floating point, bit for bit](/blog/2026-12-14-floating-point-bit-for-bit/) — `lean-hardware-float` is a bit-exact specification of x86-64 and AArch64 floating point, and it lets CompCert4Lean drop its 51,000-line Flocq translation.
* [The smooth 4d Poincaré conjecture is apparently false!](/blog/2026-12-5-the-smooth-4d-poincar-conjecture-is-apparently-false/) — the proof uses lasagna modules; there is no Lean proof of the lasagna algebra approach yet, so here's a repository with a blueprint.
* [The Riemann hypothesis: what next for Lean?](/blog/2026-11-21-the-riemann-hypothesis-what-next-for-lean/) — understanding the proof, adopting the repository, and bringing its mathematics into Mathlib and Tau Ceti.
* [An error in the Isabelle/HOL formalization of sheaves](/blog/2026-11-16-an-error-in-the-isabellehol-formalization-of-sheaves/) — the AFP sheaf axioms accept a presheaf that fails gluing; the repair is small.
* [Computational permutation groups in Lean](/blog/2026-11-12-computational-permutation-groups-in-lean/) — Hex now has a `perm_group` tactic, which uses the Schreier–Sims algorithm to answer questions about permutation groups.
* [Axiom's formalization of the Stacks project](/blog/2026-11-5-axioms-formalization-of-the-stacks-project/) — Axiom’s release falls short in a few ways, many of which are readily fixable.
* [All 100 theorems in Lean](/blog/2026-10-30-all-100-theorems-in-lean/) — Green's theorem in Tau Ceti completes Lean's coverage of Freek Wiedijk's list.
* [Exact algebraic numbers and number fields in Lean](/blog/2026-9-8-exact-algebraic-numbers-and-number-fields-in-lean/) — exact arithmetic with algebraic numbers, and factoring, splitting and flattening in number field towers, with Mathlib proofs that the executable code is right.
* [Certified graph isomorphism in Lean](/blog/2026-9-5-certified-graph-isomorphism-in-lean/) — HexGraphIso brings verified graph canonization and a `graph_iso` tactic to Lean.
* [Announcing the Palomar Registry](/blog/2026-8-19-announcing-the-palomar-registry/) — an index of formalized mathematics repositories, with automatic checks on the formal statements and the metadata.
* [Tau Ceti: ten theorems from the first month](/blog/2026-8-19-tau-ceti-ten-theorems-from-the-first-month/) — ten highlights from a formal-mathematics library built by AIs following human-written roadmaps.
* [Certified integer polynomial factorization in Lean](/blog/2026-8-10-certified-integer-polynomial-factorization-in-lean/) — Berlekamp-Zassenhaus with van Hoeij reconstruction, formally verified for the first time.
* [Why Lean is faster than Rust](/blog/2026-7-24-why-lean-is-faster-than-rust/) — a verified DEFLATE implementation that outcompresses `miniz_oxide`, faster.
* [Lattice basis reduction using the Hex Lean library](/blog/2026-7-7-lattice-basis-reduction-using-the-hex-lean-library/) — a walkthrough of the Hex computational algebra library, culminating in a Coppersmith attack on RSA.
* [Verified linear programming](/blog/2026-6-14-verified-linear-programming/) — a proof-carrying LP solver and a `lp` tactic, with no dependency on Mathlib.
* [A sum of squares tactic](/blog/2026-5-13-a-sum-of-squares-tactic/) — discharging nonlinear real inequalities via Harrison's sum-of-squares algorithm.

The full archive lives at [/blog](/blog/).

# Papers about Lean

* [grind: An SMT-Inspired Tactic for Lean 4](/papers/grind/) — a Verso rendering of the `grind` system description, published at IJCAR 2026.
* [The Lean mathematical library](https://arxiv.org/abs/1910.09336) — the mathlib paper (CPP 2020).
* [Schemes in Lean](https://arxiv.org/abs/2101.02602) — formalizing schemes three ways (Experimental Mathematics, 2022).

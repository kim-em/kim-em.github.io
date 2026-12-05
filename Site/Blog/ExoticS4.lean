import VersoBlog
import Site.Categories
open Verso Genre Blog

set_option linter.verso.markup.emph false

#doc (Post) "The smooth 4d Poincaré conjecture is apparently false!" =>

%%%
authors := ["Kim Morrison"]
date := {year := 2026, month := 12, day := 5}
categories := [Site.lean]
%%%

The last great problem of geometric topology has apparently just succumbed to the AIs.

The smooth 4d Poincaré conjecture is [apparently false!](https://github.com/openai/math/tree/main/preprints/Exotic-four-spheres-detected-by-Khovanov-homology-December-4-2026)

I'm very excited about this, because the proof (actually they give *two* proofs, the other uses monopoles) follows a program that I had a hand in developing when I was a research mathematician: it uses the "lasagna modules" which I defined with Kevin Walker and Paul Wedrich, in papers [Invariants of 4-manifolds from Khovanov–Rozansky link homology](https://msp.org/gt/2022/26-8/p02.xhtml) and [Invariants of surfaces in smooth 4-manifolds from link homology](https://arxiv.org/abs/2401.06600v3), using Khovanov homology (a "functorial link invariant") as an input.

![Two equivalent lasagna fillings of a 4-manifold: surfaces (orange) meeting the boundaries of the input balls in links (red), with each input ball labelled by a link homology class](/figures/lasagna-filling.svg)

_Two equivalent lasagna fillings: a surface in a 4-manifold, with input balls labelled by link homology classes. Figure from Morrison–Walker–Wedrich, [Invariants of 4-manifolds from Khovanov–Rozansky link homology](https://msp.org/gt/2022/26-8/p02.xhtml), Geom. Topol. 26 (2022)._

Very sadly, there is no Lean proof of the lasagna algebra approach yet ... so maybe it is nonsense! That's how late 2026 mathematics works, isn't it?

(Note that there _is_ a [Lean proof](https://github.com/openai/math/blob/main/lean/OAI/Geometry/SmoothPoincare.lean) of the monopole route! Wow!)

So let's go write the Lean proof! Here's a [repository](https://github.com/kim-em/exotic-s4) with a blueprint, and the start of some Lean code (building on the tiny start we've made on formalizing Khovanov homology already in [#TauCeti](https://github.com/TauCetiProject/TauCeti)).

Please feel invited to point your AIs at this repository to help fill in any items from the blueprint! And even better, if you're a mathematician who knows about this stuff, help fix and improve the blueprints (I'll merge any PRs you make... 🤷).

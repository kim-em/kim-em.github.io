import VersoBlog
import Site.Categories
import Site.Examples
open Verso Genre Blog
open Verso.Code.External

set_option verso.exampleProject "examples/asm_extern"
set_option verso.exampleModule "AsmExternExamples"

-- Seed Verso's cache from pre-generated highlighting data. Does nothing unless
-- SITE_PREBUILT_EXAMPLES is set, in which case CI's artifacts must be in place.
load_examples "examples/asm_extern"

#doc (Post) "Programming languages are dead! Long live Lean & Assembly!" =>

%%%
authors := ["Kim Morrison"]
date := {year := 2026, month := 12, day := 15}
categories := [Site.lean]
%%%

Lean and assembly seem to be the flavour of the month right now, with the arrival of
[Kraken](https://github.com/AeneasVerif/kraken), and DeepMind's semantic model for ARM in their
[Signal verification project](https://github.com/google-deepmind/code-verification).

I've just released an experimental package,
[`asm_extern`](https://github.com/kim-em/asm_extern) which lets you
replace a Lean function at runtime with some assembly code, backed up by a proof that the assembly
code does what it is meant to do.
There's a [manual](https://kim-em.github.io/asm_extern/) with all the details.
It's worth saying this is very alpha and experimental! No promises this is on the path to a Lean language feature or anything. :-)

The simplest application is something like doubling a `UInt64`:

```anchor double
def double_prototype (x : UInt64) : UInt64 := x + x

def prog : Program := ⸨prog|
double:
  leaq (%rdi,%rdi), %rax
  ret⸩

theorem double_spec : Implements prog "double" double_prototype := by
  asm_exec

@[asm_extern double_spec] def double := double_prototype
```

The kernel sees `double = double_prototype`, and the compiled program runs `leaq` and `ret`.
If the proof fails, or uses `sorry`, Lean rejects the attribute.

But the real magic here is that because `@[asm_extern]` requires the proof, you can set up a Lean
file with `@[asm_extern]` and some sorries, and it turns into a perfect harness for asking your AI
to write correct, performant assembly code.

# The Quake trick, rediscovered

We wrote a [file](https://github.com/kim-em/asm_extern/blob/main/Challenge/RSqrt/Fast.lean) asking
for a reciprocal square root on `Float32`, accurate to a stated relative error on every positive
normal input, only using "basic" instructions, and asked Claude to fill in the sorries.
Here's what came back with the proofs:

```anchor rsqrt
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
```

That's the `// what the fuck?` trick from
[Quake III](https://github.com/id-Software/Quake-III-Arena/blob/master/code/game/q_math.c#L552-L572),
with a slightly different magic constant, and the factor of one half from the Newton step folded
into the initial guess.

# A cube root, faster than glibc

And here's the AI implementing an exact cube root, correctly rounded on every `Float32` input,
faster than the implementation in [CORE-MATH](https://core-math.gitlabpages.inria.fr/) (which
glibc ships as `cbrtf`), with basically no more effort than us asking nicely:
"Now try `Challenge/Cbrt/Exact.lean`."

The [assembly](https://github.com/kim-em/asm_extern/blob/main/manual/solutions/CbrtExact.lean) is
179 instructions, too long to fit in this margin.
We get about 3ns throughput, vs CORE-MATH at about 4.5ns.
And of course it's all proved correct as well.

The [manual](https://kim-em.github.io/asm_extern/agent/) explains how to get started, shows further examples including SipHash, and gives more details about the trust story.

(Oh, and isn't is just lovely that [Verso](https://verso.lean-lang.org/) gives us hovers in assembly code in this blog post? The Lean ecosystem is nice.)
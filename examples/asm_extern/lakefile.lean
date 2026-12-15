import Lake
open Lake DSL

require subverso from git "https://github.com/leanprover/subverso" @ "main"

require asm_extern from git "https://github.com/kim-em/asm_extern" @ "main"

package «asm-extern-examples» where

@[default_target]
lean_lib AsmExternExamples where

import Lake
open Lake DSL

-- `OAI/` holds the import cone of OAI.NumberTheory.BSD.WeakBSD (14,694 modules, unmodified, listed in
-- Verification/oai-modules.txt) from openai/math commit 25d68c071b4859f800ddbe07a3d51f37830104d2, directory `lean/`.
-- The cone imports only Mathlib, Lean and Std, so Mathlib is the only requirement.
package OAI where
  version := v!"0.1.0"
  fixedToolchain := true
  leanOptions := #[⟨`autoImplicit, false⟩]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "d13f23b723b8a846827a245b89c10fc7d3f11612"

lean_lib OAI

lean_lib OAI.NumberTheory where
  roots := #[`OAI.NumberTheory]
  globs := #[`OAI.NumberTheory.+]

-- The next three declarations are copied from openai/math's lakefile (lines 171-182). RADCOM (6,384 of the cone's
-- modules) does not elaborate as intended without these options.
private def radcomOptions : Array LeanOption := #[
  ⟨`backward.isDefEq.respectTransparency, false⟩,
  ⟨`backward.inferInstanceAs.wrap.reuseSubInstances, false⟩
]

lean_lib OAI.NumberTheory.BSD.RADCOM where
  leanOptions := radcomOptions

lean_lib OAI.NumberTheory.BSD.RADCOM.Chase where
  leanOptions := radcomOptions
  precompileModules := true

-- MathDB's frozen module (byte-identical copy) and its interface file.
lean_lib FormalConjecturesUtil
lean_lib FtpEvalBench where
  globs := #[.submodules `FtpEvalBench]

lean_lib BSDBridge where
  globs := #[.submodules `BSDBridge]

@[default_target] lean_lib Submission

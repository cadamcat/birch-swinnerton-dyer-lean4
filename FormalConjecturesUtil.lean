/-
Shim for `import FormalConjecturesUtil` in MathDB's frozen module `FtpEvalBench/ABirchSwinnertonDyer.lean`,
so that the module can be kept byte for byte on the Lean 4.34.1 toolchain of openai/math.
formal-conjectures' own `FormalConjecturesUtil` re-exports Mathlib, `FormalConjecturesForMathlib`, the `answer(…)`
elaborator and linters. The frozen module uses only Mathlib declarations.
-/
module

public import Mathlib

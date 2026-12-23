# Verification record, release v1.0.0

Environment: Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, OpenAI's files from openai/math `25d68c071b4859f800ddbe07a3d51f37830104d2`. Machine: Intel Core i7-12700K desktop, Linux (WSL 2), 18 threads, 54 GB of memory. The Lean files built are byte-identical to this release (one aggregate SHA-256 over all 14,701 `.lean` files outside `Verification/`, compared before publishing).

| Check | Result |
| --- | --- |
| `lake build Submission` (23 December 2026; 14,694 OpenAI modules, the bridge, MathDB's module) | exit 0; about 1 h 45 min wall in two parts (13 min, then 1 h 32 min); largest process about 13 GB (`Submission.lean`), largest OpenAI module 2.9 GB |
| `#print axioms Submission.solution` | `[propext, Classical.choice, Quot.sound]` |
| `#print axioms WeierstrassCurve.Affine.Rat.weakBSD` (OpenAI's theorem) | `[propext, Classical.choice, Quot.sound]` |
| MathDB's module and `Challenge.lean` against mathdb-lean `a112aa39`, `problems/315850` | byte-identical; module hash `2192dd78cbab14b0` = MathDB's `target_hash` |
| Negative control: `#print axioms Submission.solution` with MathDB's `Challenge.lean` (statement proved by `sorry`) | `[sorryAx]` |
| [scripts/verify.sh](../scripts/verify.sh) on the built tree (MathDB's three files fetched on another machine and served to it locally; `lake exe cache get` skipped because Mathlib was already built) | `verify: OK` |

Lean's kernel checked every declaration during the build; no separate replay checker was run. The script's network steps were also run against a copy with a line appended to MathDB's module, which it rejected ("differs from MathDB's module").

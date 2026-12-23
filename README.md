[English](README.md) | [简体中文](README_zh.md)

# birch-swinnerton-dyer-lean4

A Lean 4 proof of the weak Birch and Swinnerton-Dyer conjecture over ℚ, stated exactly as MathDB's frozen formal statement for problem [315850](https://mathdb.com/p/315850): for every elliptic curve E over ℚ whose Mordell–Weil group is finitely generated, every meromorphic continuation of the L-series of E has order of vanishing at s = 1 equal to the rank of E(ℚ).

- **Author:** Yao Xu ([@cadamcat](https://github.com/cadamcat)); see [authorship and attribution](AUTHORS.md).
- **Mathematics and formal proof:** OpenAI, *On the Birch and Swinnerton-Dyer Conjecture for elliptic curves over ℚ* (19 December 2026), and its Lean formalization in [openai/math](https://github.com/openai/math), theorem `WeierstrassCurve.Affine.Rat.weakBSD`. This repository carries that theorem's import closure unchanged and connects it to MathDB's statement.
- Developed with AI assistance; all proofs are verified by the Lean 4 kernel.

## Main result

`Submission.solution : Problem.Target`, in [Submission.lean](Submission.lean).

`Problem.Target` is `Problem.Weak ℚ`, declared in MathDB's frozen module `FtpEvalBench.ABirchSwinnertonDyer` ([mathdb-lean/problems](https://github.com/mathdb-lean/problems) at `a112aa3920fb2ca51721c59b0fb85732c340fe72`, `problems/315850`). Its definitions follow formal-conjectures. MathDB's problem page does not attach this statement for automatic checking, so the repository carries a byte copy of the module and of its `Challenge.lean` in [FtpEvalBench/](FtpEvalBench), and [scripts/verify.sh](scripts/verify.sh) compares them with MathDB's files.

OpenAI's theorem and MathDB's statement differ in two ways, both closed in [BSDBridge/Lemmas.lean](BSDBridge/Lemmas.lean) with Mathlib alone:

- OpenAI gives one meromorphic continuation of the L-series whose order at 1 is the rank; MathDB asks about every meromorphic continuation. Two meromorphic functions on ℂ that agree on a half-plane agree near every point, so all continuations have the same order.
- OpenAI states the rank as `Module.finrank ℤ E(ℚ)`; MathDB uses `AddCommGroup.freeRank E(ℚ)` under the hypothesis that E(ℚ) is finitely generated. The two agree for finitely generated abelian groups.

[BSDBridge/WeakBSD.lean](BSDBridge/WeakBSD.lean) applies OpenAI's theorem, and [Submission.lean](Submission.lean) unfolds MathDB's definitions onto it.

The final theorem uses only the axioms `propext`, `Classical.choice` and `Quot.sound`. No proof in the repository uses `sorry` or an added axiom.

## Build and verify

Requirements: Git, curl and [elan](https://github.com/leanprover/elan), with `lake` on `PATH`; about 16 GB of memory. Run from the repository root:

```sh
./scripts/verify.sh
```

The script fetches MathDB's module, its `Challenge.lean` and `problem.toml` at the pinned commit, compares the module and the challenge with the copies here byte for byte, and checks the module's hash against MathDB's `target_hash`. It then fetches the compiled Mathlib cache (`lake exe cache get`), builds `Submission` and MathDB's `Challenge.lean`, and prints the axioms ([Verification/Axioms.lean](Verification/Axioms.lean)). It fails on any difference, on `sorryAx` or on any axiom other than the three above, and when MathDB's `Challenge.lean` (the statement proved by `sorry`) does not show `sorryAx`.

The build compiles 14,694 OpenAI modules; our run took about 1 hour 45 minutes on 18 threads, with a peak of about 13 GB for one process. The checks of release v1.0.0 are recorded in [docs/verification.md](docs/verification.md).

## Layout

| Path | Content |
| --- | --- |
| [Submission.lean](Submission.lean) | `Submission.solution : Problem.Target` |
| [BSDBridge/](BSDBridge) | the bridge from OpenAI's theorem to MathDB's statement (119 lines) |
| [FtpEvalBench/](FtpEvalBench) | byte copies of MathDB's frozen module and its `Challenge.lean` |
| [FormalConjecturesUtil.lean](FormalConjecturesUtil.lean) | stands in for formal-conjectures' module of that name, which MathDB's module imports; it re-exports Mathlib |
| [OAI/](OAI) | the 14,694 modules of the import closure of `OAI.NumberTheory.BSD.WeakBSD`, unchanged ([list](Verification/oai-modules.txt)) |

**MathDB's own checker.** MathDB builds a submission from the repository's `lean-toolchain` and `lake-manifest.json` without running its lakefile. OpenAI's files, kept unchanged here, need the lakefile: 6,383 modules under `OAI/NumberTheory/BSD/RADCOM` are compiled with two `backward.*` options set there, as in openai/math. They also define custom syntax and tactics (61 files), use `opaque` (20 files) and have 11 lines that begin with the word `constant`. Since this problem is not checked automatically, the repository is left as OpenAI wrote it; the verification above uses Lake as usual.

See [THIRD_PARTY.md](THIRD_PARTY.md) for the sources and their licenses.

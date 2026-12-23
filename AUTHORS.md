# Authors and attribution

Yao Xu ([@cadamcat](https://github.com/cadamcat)) is the author and maintainer of this formalization project.

The mathematical theorem was proved by OpenAI in *On the Birch and Swinnerton-Dyer Conjecture for elliptic curves over ℚ* (19 December 2026), and OpenAI formalized it in Lean in [openai/math](https://github.com/openai/math) (`WeierstrassCurve.Affine.Rat.weakBSD`). This repository does not claim a new mathematical solution or a new formal proof of the theorem. Its contribution is the bridge [BSDBridge/](BSDBridge) and the proof [Submission.lean](Submission.lean) of MathDB's frozen formal statement from OpenAI's theorem, and the self-contained repository that builds it.

The author planned, directed and reviewed the work, using AI coding assistants; all proofs and their dependencies are checked by the Lean kernel.

The sources this repository uses, and their licenses, are listed in [THIRD_PARTY.md](THIRD_PARTY.md).

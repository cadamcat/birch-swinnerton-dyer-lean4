[English](README.md) | [简体中文](README_zh.md)

# birch-swinnerton-dyer-lean4

ℚ 上弱 Birch–Swinnerton-Dyer 猜想的 Lean 4 证明，陈述与 MathDB 第 [315850](https://mathdb.com/p/315850) 题冻结的形式化陈述完全一致：对 ℚ 上每条 Mordell–Weil 群有限生成的椭圆曲线 E，E 的 L 级数的每个亚纯延拓在 s = 1 处的零点阶都等于 E(ℚ) 的秩。

- **作者：** Yao Xu（[@cadamcat](https://github.com/cadamcat)）；见[署名说明](AUTHORS.md)。
- **数学证明与形式化证明：** OpenAI，*On the Birch and Swinnerton-Dyer Conjecture for elliptic curves over ℚ*（2026 年 12 月 19 日），及其在 [openai/math](https://github.com/openai/math) 中的 Lean 形式化，定理 `WeierstrassCurve.Affine.Rat.weakBSD`。本仓库原样收录该定理的导入闭包，并把它接到 MathDB 的陈述上。
- 开发过程中使用了 AI 辅助；所有证明都由 Lean 4 内核检查。

## 主要结果

[Submission.lean](Submission.lean) 中的 `Submission.solution : Problem.Target`。

`Problem.Target` 即 `Problem.Weak ℚ`，定义在 MathDB 冻结的模块 `FtpEvalBench.ABirchSwinnertonDyer` 中（[mathdb-lean/problems](https://github.com/mathdb-lean/problems)，提交 `a112aa3920fb2ca51721c59b0fb85732c340fe72`，`problems/315850`），其定义沿用 formal-conjectures。MathDB 的题目页面没有为自动检查挂上这份陈述，所以本仓库在 [FtpEvalBench/](FtpEvalBench) 中收录了该模块及其 `Challenge.lean` 的逐字节副本，[scripts/verify.sh](scripts/verify.sh) 会与 MathDB 的原文件比对。

OpenAI 的定理与 MathDB 的陈述有两处不同，都在 [BSDBridge/Lemmas.lean](BSDBridge/Lemmas.lean) 中只用 Mathlib 补上：

- OpenAI 给出 L 级数的某一个亚纯延拓，其在 1 处的阶等于秩；MathDB 问的是每一个亚纯延拓。ℂ 上两个亚纯函数若在一个半平面上相等，则在每一点附近都相等，所以所有延拓的阶相同。
- OpenAI 把秩写成 `Module.finrank ℤ E(ℚ)`；MathDB 在 E(ℚ) 有限生成的假设下用 `AddCommGroup.freeRank E(ℚ)`。对有限生成阿贝尔群两者相等。

[BSDBridge/WeakBSD.lean](BSDBridge/WeakBSD.lean) 调用 OpenAI 的定理，[Submission.lean](Submission.lean) 把 MathDB 的定义展开到它上面。

最终定理只用到公理 `propext`、`Classical.choice` 和 `Quot.sound`。仓库中没有任何证明使用 `sorry` 或新增公理。

## 构建与验证

需要 Git、curl 和 [elan](https://github.com/leanprover/elan)，且 `lake` 在 `PATH` 中；内存约 16 GB。在仓库根目录运行：

```sh
./scripts/verify.sh
```

脚本在固定提交处下载 MathDB 的模块、`Challenge.lean` 和 `problem.toml`，与本仓库中的副本逐字节比对，并检查模块哈希与 MathDB 的 `target_hash` 一致；然后下载 Mathlib 的编译缓存（`lake exe cache get`），构建 `Submission` 和 MathDB 的 `Challenge.lean`，打印公理（[Verification/Axioms.lean](Verification/Axioms.lean)）。任何不一致、出现 `sorryAx` 或上述三条之外的公理，或 MathDB 的 `Challenge.lean`（用 `sorry` 证明的陈述）没有显示 `sorryAx`，脚本都会失败。

构建需要编译 14,694 个 OpenAI 模块；我们用 18 个线程跑了约 1 小时 45 分钟，单个进程内存峰值约 13 GB。v1.0.0 的检查记录见 [docs/verification.md](docs/verification.md)。

## 目录

| 路径 | 内容 |
| --- | --- |
| [Submission.lean](Submission.lean) | `Submission.solution : Problem.Target` |
| [BSDBridge/](BSDBridge) | 从 OpenAI 的定理到 MathDB 陈述的桥接（119 行） |
| [FtpEvalBench/](FtpEvalBench) | MathDB 冻结模块及其 `Challenge.lean` 的逐字节副本 |
| [FormalConjecturesUtil.lean](FormalConjecturesUtil.lean) | 代替 MathDB 模块所导入的同名 formal-conjectures 模块，只重新导出 Mathlib |
| [OAI/](OAI) | `OAI.NumberTheory.BSD.WeakBSD` 导入闭包中的 14,694 个模块，未作改动（[清单](Verification/oai-modules.txt)） |

**关于 MathDB 自己的检查器。** MathDB 用仓库的 `lean-toolchain` 和 `lake-manifest.json` 构建提交，但不运行 lakefile。本仓库原样保留的 OpenAI 文件需要 lakefile：`OAI/NumberTheory/BSD/RADCOM` 下的 6,383 个模块要用 lakefile 中设置的两个 `backward.*` 选项编译，与 openai/math 相同。这些文件还定义了自定义语法和策略（61 个文件），使用了 `opaque`（20 个文件），并有 11 行以单词 `constant` 开头。由于这道题没有自动检查，仓库保持 OpenAI 的原样；上面的验证照常使用 Lake。

来源及许可证见 [THIRD_PARTY.md](THIRD_PARTY.md)。

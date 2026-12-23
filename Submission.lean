import FtpEvalBench.ABirchSwinnertonDyer
import BSDBridge.WeakBSD

/-!
MathDB #315850 (weak Birch and Swinnerton-Dyer conjecture over `ℚ`): `Problem.Target` from OpenAI's
`WeierstrassCurve.Affine.Rat.weakBSD` (openai/math, family 386).
-/

namespace Submission

theorem solution : Problem.Target := by
  unfold Problem.Target Problem.Weak
  intro E _ _ L hL
  exact BSDBridge.weakBSD_forall E L hL.1 hL.2

end Submission

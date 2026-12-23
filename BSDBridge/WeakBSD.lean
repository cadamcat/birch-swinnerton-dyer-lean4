module

public import Mathlib
import BSDBridge.Lemmas
import OAI.NumberTheory.BSD.WeakBSD

/-!
OpenAI's `WeierstrassCurve.Affine.Rat.weakBSD` in the shape of MathDB's target. This is the only file that imports
the OpenAI library. `check/quick.sh` puts OpenAI's challenge file (the same statement, unproved) at the path of the
imported module, so that this file can be checked without building the library.
-/

namespace BSDBridge

/-- Every meromorphic continuation of the L-series of an elliptic curve `E` over `ℚ` with finitely generated
Mordell–Weil group has order `rank E(ℚ)` at `s = 1`. -/
public theorem weakBSD_forall (E : WeierstrassCurve ℚ) [E.IsElliptic] [AddGroup.FG E.toAffine.Point]
    (L : ℂ → ℂ) (hL : Meromorphic L) (hLs : ∀ s : ℂ, 3 / 2 < s.re → L s = E.LSeries s) :
    meromorphicOrderAt L 1 = AddCommGroup.freeRank E.toAffine.Point :=
  order_eq_freeRank E (WeierstrassCurve.Affine.Rat.weakBSD E) hL hLs

end BSDBridge

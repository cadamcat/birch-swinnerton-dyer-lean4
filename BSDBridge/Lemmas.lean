module

public import Mathlib

/-!
# From "some continuation with order = finrank" to "every continuation has order = freeRank"

OpenAI's `WeierstrassCurve.Affine.Rat.weakBSD` gives one meromorphic continuation of the L-series whose order at
`1` is `Module.finrank ℤ E(ℚ)`. MathDB's target asks for every meromorphic continuation and states the rank as
`AddCommGroup.freeRank E(ℚ)`, under the hypothesis that `E(ℚ)` is finitely generated. This file closes both
differences using Mathlib only, so it can be checked without building OpenAI's library.
-/

public section

namespace BSDBridge

open Filter Topology

/-- Two functions meromorphic on `ℂ` that agree on the half-plane `σ < Re s` agree on a punctured neighbourhood of
every point. The proof follows `HasseWeil.HasMeromorphicContinuation.unique` in formal-conjectures (Apache-2.0). -/
theorem eventuallyEq_of_eqOn_halfPlane {f g : ℂ → ℂ} (hf : Meromorphic f) (hg : Meromorphic g) (σ : ℝ)
    (h : ∀ s : ℂ, σ < s.re → f s = g s) (x : ℂ) : f =ᶠ[𝓝[≠] x] g := by
  have hsub : Meromorphic (f - g) := hf.sub hg
  have hre : σ < (((σ + 1 : ℝ) : ℂ)).re := by
    rw [Complex.ofReal_re]
    exact lt_add_one σ
  have hev : ∀ᶠ s in 𝓝 (((σ + 1 : ℝ) : ℂ)), σ < s.re :=
    (Complex.continuous_re.tendsto _).eventually_const_lt hre
  have htop : meromorphicOrderAt (f - g) (((σ + 1 : ℝ) : ℂ)) = ⊤ := by
    rw [meromorphicOrderAt_eq_top_iff]
    exact (hev.filter_mono nhdsWithin_le_nhds).mono fun s hs => sub_eq_zero.mpr (h s hs)
  have key : meromorphicOrderAt (f - g) x = ⊤ := by
    by_contra hx
    exact hsub.exists_meromorphicOrderAt_ne_top_iff_forall.mp ⟨x, hx⟩ _ htop
  exact (meromorphicOrderAt_eq_top_iff.mp key).mono fun s hs => sub_eq_zero.mp hs

/-- For a finitely generated torsion-free abelian group the least number of generators is the `ℤ`-rank. -/
theorem addGroupRank_eq_finrank (Q : Type*) [AddCommGroup Q] [AddGroup.FG Q] [IsAddTorsionFree Q] :
    AddGroup.rank Q = Module.finrank ℤ Q := by
  classical
  haveI : Module.Finite ℤ Q := Module.Finite.iff_addGroup_fg.mpr inferInstance
  haveI : Module.Free ℤ Q := Module.free_of_finite_type_torsion_free'
  apply le_antisymm
  · let b := Module.Free.chooseBasis ℤ Q
    have hcl : AddSubgroup.closure
        ((Finset.univ.image (fun i => b i) : Finset Q) : Set Q) = (⊤ : AddSubgroup Q) := by
      apply AddSubgroup.toIntSubmodule.injective
      rw [AddSubgroup.toIntSubmodule_closure, Finset.coe_image, Finset.coe_univ, Set.image_univ]
      exact b.span_eq.trans (AddSubgroup.toIntSubmodule (M := Q)).map_top.symm
    calc AddGroup.rank Q ≤ (Finset.univ.image (fun i => b i)).card := AddGroup.rank_le hcl
      _ ≤ Finset.univ.card := Finset.card_image_le
      _ = Fintype.card (Module.Free.ChooseBasisIndex ℤ Q) := Finset.card_univ
      _ = Module.finrank ℤ Q := (Module.finrank_eq_card_chooseBasisIndex ℤ Q).symm
  · obtain ⟨S, hS, hcl⟩ := AddGroup.rank_spec Q
    have hspan : Submodule.span ℤ (S : Set Q) = ⊤ := by
      rw [← AddSubgroup.toIntSubmodule_closure, hcl]
      exact (AddSubgroup.toIntSubmodule (M := Q)).map_top
    calc Module.finrank ℤ Q = Module.finrank ℤ (⊤ : Submodule ℤ Q) := (finrank_top ℤ Q).symm
      _ = Set.finrank ℤ (S : Set Q) := by rw [Set.finrank, hspan]
      _ ≤ S.card := finrank_span_finset_le_card S
      _ = AddGroup.rank Q := hS

/-- Passing to the quotient by the torsion subgroup does not change the `ℤ`-rank. -/
theorem finrank_quotient_addTorsion (G : Type*) [AddCommGroup G] :
    Module.finrank ℤ (G ⧸ AddCommGroup.torsion G) = Module.finrank ℤ G := by
  let q : G →ₗ[ℤ] G ⧸ AddCommGroup.torsion G :=
    (QuotientAddGroup.mk' (AddCommGroup.torsion G)).toIntLinearMap
  have hq : Function.Surjective q := QuotientAddGroup.mk'_surjective (AddCommGroup.torsion G)
  have hker : LinearMap.ker q ≤ Submodule.torsion ℤ G := by
    intro x hx
    have hx0 : (QuotientAddGroup.mk' (AddCommGroup.torsion G)) x = 0 := LinearMap.mem_ker.mp hx
    have hxt : x ∈ AddCommGroup.torsion G := (QuotientAddGroup.eq_zero_iff x).mp hx0
    rw [← Submodule.torsion_int] at hxt
    exact hxt
  rw [← (q.quotKerEquivOfSurjective hq).finrank_eq]
  exact finrank_quotient_eq_of_le_torsion hker

/-- `AddCommGroup.freeRank` (MathDB's rank) is `Module.finrank ℤ` (OpenAI's rank). -/
theorem freeRank_eq_finrank (G : Type*) [AddCommGroup G] [AddGroup.FG G] :
    AddCommGroup.freeRank G = Module.finrank ℤ G :=
  (AddCommGroup.freeRank_def G).trans
    ((addGroupRank_eq_finrank (G ⧸ AddCommGroup.torsion G)).trans (finrank_quotient_addTorsion G))

/-- The bridge. The hypothesis is OpenAI's `weakBSD` for `E`, unfolded; the conclusion is the body of MathDB's
`Problem.Weak ℚ`, unfolded. -/
theorem order_eq_freeRank (E : WeierstrassCurve ℚ) [AddGroup.FG E.toAffine.Point]
    (hE : ∃ L₀ : ℂ → ℂ, (Meromorphic L₀ ∧ ∀ s : ℂ, 3 / 2 < s.re → L₀ s = E.LSeries s) ∧
      meromorphicOrderAt L₀ 1 = Module.finrank ℤ E.toAffine.Point)
    {L : ℂ → ℂ} (hL : Meromorphic L) (hLs : ∀ s : ℂ, 3 / 2 < s.re → L s = E.LSeries s) :
    meromorphicOrderAt L 1 = AddCommGroup.freeRank E.toAffine.Point := by
  obtain ⟨L₀, ⟨h₀, h₀s⟩, hord⟩ := hE
  have hcongr : L =ᶠ[𝓝[≠] (1 : ℂ)] L₀ :=
    eventuallyEq_of_eqOn_halfPlane hL h₀ (3 / 2) (fun s hs => (hLs s hs).trans (h₀s s hs).symm) 1
  rw [meromorphicOrderAt_congr hcongr, hord, freeRank_eq_finrank]

end BSDBridge

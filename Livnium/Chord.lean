import Std

/-!
# Bounded-strength chord descent

`Livnium-Project/models/premise-generator/premise_from_hyp.py:114–119` gives the
update. `Livnium-Project/docs/VECTOR_COLLAPSE_MATH_AUDIT.md:13–41` gives its
single-target distance reduction. We formalize the scalar algebra of that
argument in a linearly ordered field. For a fixed unit anchor, `r` is the
input norm, `c` its directional cosine, and `d` the old distance. Euclidean
geometry gives the assumed identity for `d²`; the raw update travels
`s * (1-c)` along the chord, so its new squared distance is the left side
of `bounded_chord_descent`. The theorem concerns exact raw updates.
-/
namespace Livnium.Chord

open Std Lean.Grind

variable {F : Type} [Field F] [LE F] [LT F] [LawfulOrderLT F] [IsLinearOrder F]
  [OrderedRing F]

private theorem le_of_squared (x y : F) (hy : 0 ≤ y) (h : x^2 ≤ y^2) : x ≤ y := by
  apply Classical.byContradiction
  intro hx
  have h₁ : 0 < x - y := by grind
  have h₂ : 0 < x + y := by grind
  have := OrderedRing.mul_pos h₁ h₂
  grind

/-- Every raw bounded-strength step is distance non-increasing. -/
theorem bounded_chord_descent (r c d s : F) (hr : 0 < r)
    (hc₁ : -1 ≤ c) (hc₂ : c ≤ 1) (hd : 0 ≤ d)
    (hgeom : d^2 = r^2 + 1 - 2*r*c) (hs₁ : 0 ≤ s) (hs₂ : s ≤ 1) :
    (d - s*(1-c))^2 ≤ d^2 := by
  have hcost : 0 ≤ 1-c := by grind
  have htravel := OrderedRing.mul_nonneg hs₁ hcost
  have hstrength := OrderedRing.mul_nonneg (show 0 ≤ 1-s by grind) hcost
  have hspan : 1-c ≤ 2*d := by
    by_cases hc : c ≤ 0
    · have hr₂ := OrderedRing.sq_nonneg (a := r)
      have hrc := OrderedRing.mul_nonneg (show 0 ≤ r by grind) (show 0 ≤ -c by grind)
      have h_one : (1:F)^2 ≤ d^2 := by grind
      have := le_of_squared 1 d hd h_one
      grind
    · have hdiff := OrderedRing.sq_nonneg (a := r-c)
      have hcross := OrderedRing.mul_nonneg (show 0 ≤ c by grind) hcost
      have hsmall : (1-c)^2 ≤ d^2 := by grind
      have := le_of_squared (1-c) d hd hsmall
      grind
  have hremain : 0 ≤ 2*d - s*(1-c) := by grind
  have := OrderedRing.mul_nonneg htravel hremain
  grind

/-- Increasing the allowed strength can break descent even in one dimension.
    Anchor +1, input −1/10, direction cosine −1, strength 6/5. -/
theorem larger_strength_can_increase_distance :
    let r : Rat := 1/10
    let d : Rat := 1+r
    let c : Rat := -1
    let s : Rat := 6/5
    d^2 = r^2 + 1 - 2*r*c ∧ d^2 < (d - s*(1-c))^2 := by decide +kernel

end Livnium.Chord

import Std

/-!
# Two one-step collapse claims

Source paths are relative to ALL LIVNIUM. The two rules below occur in different
branches of the code. Rational arithmetic models the written formulas exactly.
-/

namespace Livnium.Dynamics

/-! ## Chord collapse along the anchor axis

The formulas come from Livnium-Project/models/premise-generator/premise_from_hyp.py
lines 114–119, with fixed unit target +1. The point-attractor description of
the same force appears in Livnium-Project/packages/vector-collapse/src/vector_collapse/engine.py
lines 25–34. Livnium-Project/docs/VECTOR_COLLAPSE_MATH_AUDIT.md lines 43–53
identifies a ray of fixed states. In one dimension torch's normalization
divides by the larger of the absolute value and its default epsilon.
-/

private def normalizeEps : Rat := 1 / 1000000000000
private def updateEps : Rat := 1 / 100000000

def normalizeAxis (x : Rat) : Rat :=
  if normalizeEps ≤ x then 1
  else if x ≤ -normalizeEps then -1
  else x / normalizeEps

def cappedAxis (x : Rat) : Rat :=
  let magnitude := if x < 0 then -x else x
  if 10 < magnitude then x * (10 / (magnitude + updateEps)) else x

def chordStep (x strength : Rat) : Rat :=
  cappedAxis (x - strength * (1 - normalizeAxis x) * normalizeAxis (x - 1))

/-- Every aligned rational coordinate in this interval is a fixed point. -/
theorem aligned_axis_fixed (x strength : Rat)
    (hx : 1 / 1000000000000 ≤ x) (hcap : x ≤ 10) :
    chordStep x strength = x := by
  have hpos : (0 : Rat) ≤ 1 / 1000000000000 := by decide +kernel
  have hn : ¬ x < 0 := by grind
  have hc : ¬ (10 : Rat) < x := by grind
  have halign : normalizeAxis x = 1 := by
    simp [normalizeAxis, normalizeEps, hx]
  have hraw : x - strength * (1 - normalizeAxis x) * normalizeAxis (x - 1) = x := by
    rw [halign]
    grind
  simp [chordStep, hraw, cappedAxis, hn, hc]

/-- The starting coordinate 2 stays put for every strength; the anchor is 1. -/
theorem distinct_fixed_state (strength : Rat) :
    chordStep 2 strength = 2 ∧ (2 : Rat) ≠ 1 :=
  ⟨aligned_axis_fixed 2 strength (by decide +kernel) (by decide +kernel), by decide +kernel⟩

/-! ## A finite gradient step can raise the static energy

Livnium-Project/packages/vector-collapse/src/vector_collapse/engine.py lines
78–91 and 145–162 define the clamp, energy and gradient step.
Livnium-Project/packages/vector-collapse/src/vector_collapse/config.py lines
35–44 give step size 0.2 and norm cap 10.
Livnium-Project/docs/VECTOR_COLLAPSE_MATH_AUDIT.md lines 93–109 documents
the same failure with another initial state.

For a single unit anchor (1,0) the softmax weight is exactly one and the
logged energy is minus the cosine. A 3–4–5 triangle provides an exact
rational input radius. At positive first coordinates, comparing squared
cosines is equivalent to comparing cosines, so no square root or logarithm
implementation is needed to certify this example.
-/

abbrev State := Rat × Rat

def normSq (p : State) : Rat := p.1 * p.1 + p.2 * p.2

def cosineSq (p : State) : Rat := p.1 * p.1 / normSq p

/-- Raw Euler step, with the input Euclidean norm supplied separately. -/
def gradientStep (p : State) (radius : Rat) : State :=
  let denominator := radius + updateEps
  let ux := p.1 / denominator
  let uy := p.2 / denominator
  let alpha : Rat := 1 / 5
  (p.1 + alpha * (1 - ux * ux) / denominator,
   p.2 - alpha * (uy * ux) / denominator)

def initialState : State := (4 / 250, 3 / 250)
def initialRadius : Rat := 1 / 50
def nextState : State := gradientStep initialState initialRadius

/-- The supplied radius is positive and has exactly the required square.
    Both x coordinates are positive and the outgoing norm is below the cap.
    The squared cosine strictly decreases, so the logged energy increases. -/
theorem gradient_step_counterexample :
    0 < initialRadius ∧
    normSq initialState = initialRadius * initialRadius ∧
    0 < initialState.1 ∧ 0 < nextState.1 ∧
    normSq nextState < 10 * 10 ∧
    cosineSq initialState = 16 / 25 ∧
    cosineSq nextState < cosineSq initialState := by decide +kernel

end Livnium.Dynamics

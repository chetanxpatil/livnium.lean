import Std

/-!
# Pointwise tests for the illustrative matter and cosmology models

All locations refer to
`Livnium-Project/research/sponge-physical-maths-2026-11-22/`.
The constants and endpoint branch choices below follow `eos_check.py:35–69,88–98,128–144`.
The cosmology formulas follow `REPORT.md:56–72,92–106` and
`gr_check.py:38–58,79–100`. Their units have c = 1 and 8πG/3 = 1.
-/
namespace Livnium.Physics

def nMinus : Rat := 16/25
def lowPressure (n : Rat) : Rat := (3 / (4/25 : Rat)^3) * n^3
def lowEnergy (n : Rat) : Rat := 939*n + lowPressure n / 2
def pTransition := lowPressure nMinus
def eMinus := lowEnergy nMinus
def ePlus := eMinus + 300
def chemicalPotential := (eMinus + pTransition) / nMinus
def nPlus := (ePlus + pTransition) / chemicalPotential

def lowSlope (n : Rat) := 3 * lowPressure n / (lowEnergy n + lowPressure n)

/-- The zero denominator at n = 0 yields the same zero as the source's mask.
    Inputs here are nonnegative. Both endpoints belong to the plateau. -/
def soundSlope (n : Rat) : Rat :=
  if n < nMinus then lowSlope n else if n ≤ nPlus then 0 else 1/3

theorem eos_transition_matching :
    pTransition = 192 ∧ eMinus = 17424/25 ∧ ePlus = 24924/25 ∧
    chemicalPotential = 1389 ∧ (ePlus+pTransition)/nPlus = chemicalPotential ∧
    chemicalPotential*nMinus-pTransition = eMinus ∧
    chemicalPotential*nPlus-pTransition = ePlus := by decide +kernel

/-- The tabulated 300/463 is a one-sided low-phase value. The actual branch
    returns zero at nMinus. See REPORT.md:39–52 and eos_check.py:128–144. -/
theorem low_side_and_endpoint :
    lowSlope nMinus = 300/463 ∧ soundSlope nMinus = 0 ∧
    (eMinus+pTransition)*lowSlope nMinus = 576 ∧
    (eMinus+pTransition)*soundSlope nMinus = 0 := by decide +kernel

theorem plateau_and_high_slope (n : Rat) :
    (nMinus ≤ n → n ≤ nPlus → soundSlope n = 0) ∧
    (nPlus < n → soundSlope n = 1/3) := by
  have ord : nMinus ≤ nPlus := by decide +kernel
  constructor
  · intro lo hi
    simp [soundSlope, show ¬ n < nMinus by grind, hi]
  · intro hi
    simp [soundSlope, show ¬ n < nMinus by grind, show ¬ n ≤ nPlus by grind]

open Std Lean.Grind

variable {F : Type} [Field F] [LE F] [LT F] [LawfulOrderLT F] [IsLinearOrder F]
  [OrderedRing F]

/-- With u=n/(0.16 fm⁻³), the low phase has p=3u³ and
    ε=939(4/25)u+p/2. Clearing positive denominators in s=3p/(ε+p)
    gives the equation below. The pre-transition slope is strictly subluminal. -/
theorem default_low_phase_causal (u s : F) (hu : 0 < u) (htransition : u ≤ 4)
    (hs : s * (7512 + 225*u^2) = 450*u^2) :
    0 ≤ s ∧ s < 1 := by
  have hu₂ := OrderedRing.sq_nonneg (a := u)
  have hbound := OrderedRing.mul_nonneg (show 0 ≤ 4-u by grind) (show 0 ≤ 4+u by grind)
  have hden : 0 < 7512 + 225*u^2 := by grind
  constructor
  · apply Classical.byContradiction
    intro h
    have := OrderedRing.mul_pos (show 0 < -s by grind) hden
    grind
  · apply Classical.byContradiction
    intro h
    have := OrderedRing.mul_nonneg (show 0 ≤ s-1 by grind) (show 0 ≤ 7512+225*u^2 by grind)
    grind

/-- Classical homogeneous FLRW, with positive scale factor and density and
    no separate cosmological constant. `acc` is ä/a. The two local field
    equations are supplied in denominator-free form. -/
theorem classical_bounce_requires (a rho p k H acc : F) (ha : 0 < a) (hr : 0 < rho)
    (friedmann : k = (rho-H^2)*a^2) (acceleration : 2*acc = -(rho+3*p))
    (rest : H=0) (up : 0 < acc) : 0 < k ∧ rho+3*p < 0 := by
  have hsq := OrderedRing.sq_pos (show a ≠ 0 by grind)
  have := OrderedRing.mul_pos hr hsq
  grind

/-- A flat classical patch with positive density cannot have H=0,
    regardless of the pressure slope. -/
theorem classical_flat_no_rest (rho H : F) (hr : 0 < rho) (constraint : H^2 = rho) :
    H ≠ 0 := by grind

/-- Effective flat LQC with assumed critical density 1 and p=wρ.
    At critical density the two model equations give H=0 and a positive
    time derivative for w > -1. This is a local criterion for a bounce. -/
theorem effective_critical_bounce (rho w H dH : F) (hw : -1 < w)
    (friedmann : H^2 = rho * (1-rho)) (evolution : 2*dH = -3*(1+w)*rho*(1-2*rho))
    (critical : rho=1) : H=0 ∧ 0 < dH := by
  subst rho
  constructor
  · apply Classical.byContradiction
    intro h
    have := OrderedRing.sq_pos h
    grind
  · grind

end Livnium.Physics

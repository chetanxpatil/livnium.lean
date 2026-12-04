import Livnium.RawLedger

/-!
Recovered recursive weight assignment:
Livnium-Project/recovered/quantum/python-lab/core/recursive/inheritance.py:29–39,79–107.
The executable uses floating point. The lists below use exact rationals. We model
nonempty children and distinguish the nonpositive branch from normalized positive weights.
Dart policy: core/lib/src/conservation.dart:19–36 and core/lib/src/basin.dart:78–81.
-/
namespace Livnium.Conservation

def sum : List Rat → Rat
  | [] => 0
  | x :: xs => x + sum xs

theorem scale_sum (k : Rat) (xs : List Rat) :
    sum (xs.map (fun x => k*x)) = k*sum xs := by
  induction xs with
  | nil => simp [sum]
  | cons x xs ih => simp only [List.map_cons, sum, ih]; grind

theorem uniform_sum (n : Nat) (x : Rat) : sum (List.replicate n x) = (n : Rat)*x := by
  induction n with
  | zero => simp [sum]
  | succ n ih => simp only [List.replicate_succ, sum, ih]; grind

def inherited (budget : Rat) (weights : List Rat) : List Rat :=
  if weights.isEmpty then [] else
  if budget ≤ 0 then List.replicate weights.length (1 / (weights.length : Rat))
  else weights.map (fun w => (budget / sum weights) * w)

/-- Algebraically identical to multiplying the parent budget by normalized shares. -/
theorem positive_conserves (budget : Rat) (weights : List Rat)
    (hp : 0 < budget) (hne : weights ≠ []) (hs : sum weights ≠ 0) :
    sum (inherited budget weights) = budget := by
  simp [inherited, hne, Rat.not_le.mpr hp, scale_sum, Rat.div_mul_cancel hs]

theorem zero_budget_witness :
    inherited 0 (List.replicate 27 1) = List.replicate 27 (1/27) ∧
    sum (inherited 0 (List.replicate 27 1)) = 1 := by decide +kernel

/-- The default minimum fraction gives total floor (N+2)^3/10 under the Dart raw rule.
    For all odd N from 85 onwards, paying all floors already exceeds the target.
    N=83 still passes this necessary feasibility test. -/
theorem default_floor_infeasible (k : Nat) :
    let n := 85 + 2*k
    90*n^2 < (n+2)^3 := by
  dsimp
  have diff : (85+2*k+2)^3 = 90*(85+2*k)^2 +
      (8*k^3+684*k^2+14814*k+8253) := by grind
  omega

theorem all_smaller_odd_sides_feasible : ∀ r : Fin 42,
    let n := 2*r.val + 1
    (n+2)^3 ≤ 90*n^2 := by decide +kernel

theorem raw_floors_exceed_ledger (k : Nat) :
    90*(2*(42+k)+1)^2 < RawLedger.rawTotal (2*(42+k)+1) (42+k) := by
  rw [RawLedger.odd_cube_total]
  have h : 2*(42+k)+1 = 85+2*k := by omega
  rw [h]
  exact default_floor_infeasible k

/-- Concrete default-fraction violation after a floor then a common rescale.
    In the 3-cube choose one raw-weight-1 cell at its floor 1/10 and set
    a different raw-weight-1 cell to 1000. Leave the other 25 at base:
    their raw sum is 125−2 = 123. All floors already hold before normalization. -/
theorem rescale_breaks_floor :
    let floor : Rat := 1/10
    let total : Rat := floor+1000+123
    floor*(81/total) < floor := by decide +kernel

/-- Source core/lib/src/tunneling.dart:29–47. x and y are the two swapped
    weights; z aggregates all other cells. Start with the initialized corner
    and its adjacent edge on the 3-cube. Both the cost and subsequent global
    rescaling are included. -/
def tunnel (p : Rat × Rat × Rat) : Rat × Rat × Rat :=
  let x := p.2.1 * (19/20)
  let y := p.1 * (19/20)
  let z := p.2.2
  let k := 81 / (x+y+z)
  (k*x,k*y,k*z)

theorem costed_swap_twice :
    let p : Rat × Rat × Rat := (81/125, 243/125, 81 - 324/125)
    let after := tunnel (tunnel p)
    after.1 ≠ p.1 ∧ after.1 + after.2.1 + after.2.2 = 81 := by decide +kernel

end Livnium.Conservation

import Std

/-!
The raw symbolic-weight sum in the Dart cube.

`core/lib/src/coordinates.dart:9–25` accepts a positive odd side, uses coordinates
0 through N-1, and counts how many equal (N-1)/2. `core/lib/src/axioms.dart:6–17`
assigns 3 raised to that count. `core/lib/src/lattice.dart:43–55` constructs
one cell for every coordinate triple. `core/lib/src/derived.dart:16–20` gives
9*N² as the ledger target. Every quantity in the proof below is an exact
natural number. Scaling the mutable effective weights is a separate operation.
-/
namespace Livnium.RawLedger

def centerHit (center i : Nat) : Nat := if i = center then 1 else 0

def cellWeight (center x y z : Nat) : Nat :=
  3 ^ (centerHit center x + centerHit center y + centerHit center z)

def axisWeight (center i : Nat) : Nat := if i = center then 3 else 1

theorem singleAxisFactor (center i : Nat) :
    3 ^ centerHit center i = axisWeight center i := by
  by_cases h : i = center <;> simp [h, centerHit, axisWeight]

theorem cellWeight_factorizes (center x y z : Nat) :
    cellWeight center x y z = axisWeight center x * axisWeight center y * axisWeight center z := by
  simp only [cellWeight, Nat.pow_add, singleAxisFactor]

/-- Sum an axis function at exactly the indices 0 through n-1. -/
def axisSum (n : Nat) (f : Nat → Nat) : Nat := ((List.range n).map f).sum

private theorem axisSum_zero (f : Nat → Nat) : axisSum 0 f = 0 := rfl

private theorem axisSum_succ (n : Nat) (f : Nat → Nat) :
    axisSum (n+1) f = axisSum n f + f n := by
  simp [axisSum, List.range_succ]

private theorem axisSum_mul_left (n k : Nat) (f : Nat → Nat) :
    axisSum n (fun i => k * f i) = k * axisSum n f := by
  induction n with
  | zero => simp [axisSum_zero]
  | succ n ih => simp only [axisSum_succ, ih, Nat.mul_add]

private theorem axisSum_mul_right (n k : Nat) (f : Nat → Nat) :
    axisSum n (fun i => f i * k) = axisSum n f * k := by
  induction n with
  | zero => simp [axisSum_zero]
  | succ n ih => simp only [axisSum_succ, ih, Nat.add_mul]

/-- Each index contributes one, and the center contributes two more when it lies in range. -/
theorem axisWeight_total (n center : Nat) :
    axisSum n (axisWeight center) = n + (if center < n then 2 else 0) := by
  induction n with
  | zero => simp [axisSum_zero]
  | succ n ih =>
    rw [axisSum_succ, ih]
    unfold axisWeight
    split <;> split <;> split <;> omega

def rawTotal (n center : Nat) : Nat :=
  axisSum n fun x => axisSum n fun y => axisSum n fun z => cellWeight center x y z

/-- The complete triple sum factors into three copies of the one-axis sum. -/
theorem rawTotal_eq_cube (n center : Nat) (inRange : center < n) :
    rawTotal n center = (n + 2)^3 := by
  unfold rawTotal
  simp only [cellWeight_factorizes, axisSum_mul_left, axisSum_mul_right]
  rw [axisWeight_total, ite_eq_left inRange]
  simp [Nat.pow_succ]

/-- Every allowed side N=2r+1 has raw total (N+2)³. -/
theorem odd_cube_total (r : Nat) :
    rawTotal (2*r+1) r = (2*r+1+2)^3 := rawTotal_eq_cube _ _ (by omega)

private theorem cubic_exceeds_target (n : Nat) : 9 * n^2 < (n+2)^3 := by
  cases n with
  | zero => decide
  | succ n =>
    cases n with
    | zero => decide
    | succ k =>
      change 9*(k+2)^2 < (k+2+2)^3
      have expand : (k+2+2)^3 = 9*(k+2)^2 + (k^3 + 3*k^2 + 12*k + 28) := by grind
      omega

/-- The raw weight exceeds the 9*N² ledger at every valid side, including N=1. -/
theorem raw_exceeds_ledger (r : Nat) :
    9 * (2*r+1)^2 < rawTotal (2*r+1) r := by
  rw [odd_cube_total]
  exact cubic_exceeds_target _

end Livnium.RawLedger

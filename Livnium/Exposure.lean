import Std

/-!
Source: Livnium-Project/packages/livnium-core/src/livnium_core/lattice.py,
functions exposure, SW, _iter_cells, and brute_force_total.
The Python cube of odd side N = 2h+1 uses coordinates from -h to h.
We enumerate the same coordinates by indices 0 ≤ i < N, with coordinate i-h.
Each boundary coordinate contributes one to exposure, including at edges and
corners. The proof sums the definition over the entire Cartesian cube.
The value 2646 and the earlier 3024 are documented in
Livnium-Project/docs/core/FORMULAS.md, lines 94–95.
-/
namespace Livnium.Exposure

/-- Sum f(0), ..., f(n-1). -/
def sumBelow : Nat → (Nat → Nat) → Nat
  | 0, _ => 0
  | n + 1, f => sumBelow n f + f n

/-- One axis of the cube touches its boundary at either endpoint. -/
def boundary (side i : Nat) : Nat :=
  if i = 0 ∨ i + 1 = side then 1 else 0

/-- The indexed endpoint test agrees with testing the two signed endpoints. -/
theorem boundary_centered (half i : Nat) :
    boundary (2 * half + 1) i =
      (if (i : Int) - half = -(half : Int) ∨ (i : Int) - half = half
       then 1 else 0) := by
  unfold boundary
  split <;> split <;> omega

def symbolicWeight (side x y z : Nat) : Nat :=
  9 * (boundary side x + boundary side y + boundary side z)

def total (side : Nat) : Nat :=
  sumBelow side fun x => sumBelow side fun y => sumBelow side fun z =>
    symbolicWeight side x y z

private theorem sum_add (n : Nat) (f g : Nat → Nat) :
    sumBelow n (fun i => f i + g i) = sumBelow n f + sumBelow n g := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [sumBelow, ih]; omega

private theorem sum_const (n c : Nat) :
    sumBelow n (fun _ => c) = n * c := by
  induction n <;> simp [sumBelow, *, Nat.succ_mul]

private theorem sum_scale (n c : Nat) (f : Nat → Nat) :
    sumBelow n (fun i => c * f i) = c * sumBelow n f := by
  induction n <;> simp [sumBelow, *, Nat.mul_add]

private theorem sum_singleton (n k : Nat) :
    sumBelow n (fun i => if i = k then 1 else 0) =
      (if k < n then 1 else 0) := by
  induction n with
  | zero => simp [sumBelow]
  | succ n ih =>
    simp only [sumBelow, ih]
    split <;> split <;> split <;> omega

private theorem sum_boundary (n : Nat) (hn : 2 ≤ n) :
    sumBelow n (boundary n) = 2 := by
  have parts : boundary n = fun i =>
      (if i = 0 then 1 else 0) + (if i = n-1 then 1 else 0) := by
    funext i
    unfold boundary
    split <;> split <;> split <;> omega
  rw [parts, sum_add, sum_singleton, sum_singleton]
  have h0 : 0 < n := by omega
  have hLast : n - 1 < n := by omega
  simp [h0, hLast]

/-- Every axis contributes two faces with side² cells each, at weight 9. -/
theorem total_eq (side : Nat) (hside : 2 ≤ side) :
    total side = 54 * side ^ 2 := by
  simp only [total, symbolicWeight, sum_scale, sum_add, sum_const,
    sum_boundary side hside]
  grind

/-- Every odd side at least three is 2*k+3 for some natural number k. -/
theorem total_odd (k : Nat) : total (2 * k + 3) = 54 * (2 * k + 3) ^ 2 :=
  total_eq _ (by omega)

theorem total_seven : total 7 = 2646 := by decide
theorem rejects_earlier_seven : total 7 ≠ 3024 := by decide

end Livnium.Exposure

import Std

/-!
Livnium's two cube-weight conventions, indexed relative to ALL LIVNIUM.

* The Dart implementation counts coordinates equal to the center, then uses
  three raised to that count. See `core/lib/src/coordinates.dart:18–26` and
  `core/lib/src/axioms.dart:6–17`. Its three coordinate permutations are in
  `core/lib/src/rotation.dart:15–32`.
* The Python implementation counts coordinates on the outer boundary, then
  multiplies the count by nine. See
  `lets_clean_it/livnium/packages/livnium-core/src/livnium_core/lattice.py:4–19,37–75`.

Coordinates below are integers translated so the center is zero. For side
length 2r+1 this translation takes the Dart index i to i-r, and its index
reflection 2r-i becomes negation. Dart accepts r ≥ 0. Python's documented
domain requires r ≥ 1. The weights are exact symbolic natural numbers.
-/
namespace Livnium.Geometry

abbrev Point := Int × Int × Int

inductive Axis where
  | x | y | z

def quarter : Axis → Point → Point
  | .x, (x, y, z) => (x, z, -y)
  | .y, (x, y, z) => (-z, y, x)
  | .z, (x, y, z) => (y, -x, z)

def exposure (hit : Int → Nat) (p : Point) : Nat :=
  hit p.1 + hit p.2.1 + hit p.2.2

def centerHit (v : Int) : Nat := if v = 0 then 1 else 0
def boundaryHit (r : Nat) (v : Int) : Nat := if v.natAbs = r then 1 else 0

def dartWeight (p : Point) : Nat := 3 ^ exposure centerHit p
def pythonWeight (r : Nat) (p : Point) : Nat := 9 * exposure (boundaryHit r) p

/-- Every coordinate test invariant under negation has quarter-turn invariant exposure. -/
theorem quarter_exposure (hit : Int → Nat) (evenHit : ∀ v, hit (-v) = hit v)
    (axis : Axis) (p : Point) : exposure hit (quarter axis p) = exposure hit p := by
  obtain ⟨x, y, z⟩ := p
  cases axis <;> simp [quarter, exposure, evenHit, Nat.add_comm, Nat.add_left_comm]

def turnSequence : List Axis → Point → Point
  | [], p => p
  | axis :: more, p => turnSequence more (quarter axis p)

/-- Works for an arbitrary finite sequence of turns, including the empty sequence. -/
theorem turns_exposure (hit : Int → Nat) (evenHit : ∀ v, hit (-v) = hit v)
    (moves : List Axis) (p : Point) : exposure hit (turnSequence moves p) = exposure hit p := by
  induction moves generalizing p with
  | nil => rfl
  | cons axis more ih => exact (ih (quarter axis p)).trans (quarter_exposure hit evenHit axis p)

theorem dart_weight_invariant (moves : List Axis) (p : Point) :
    dartWeight (turnSequence moves p) = dartWeight p := by
  unfold dartWeight
  rw [turns_exposure centerHit (by intro v; simp [centerHit])]

theorem python_weight_invariant (r : Nat) (moves : List Axis) (p : Point) :
    pythonWeight r (turnSequence moves p) = pythonWeight r p := by
  unfold pythonWeight
  rw [turns_exposure (boundaryHit r) (by intro v; simp [boundaryHit])]

/-- Enumerate the centered coordinates -r through +r once per axis. -/
def positions (r : Nat) : List Int :=
  (List.range (2 * r + 1)).map fun (i : Nat) => (i : Int) - (r : Int)

def cubeTotal (r : Nat) (weight : Point → Nat) : Nat := Id.run do
  let mut total := 0
  for x in positions r do
    for y in positions r do
      for z in positions r do
        total := total + weight (x, y, z)
  return total

/-- The Python implementation gives 486 for the 3×3×3 cube by direct enumeration. -/
theorem python_side_three : cubeTotal 1 (pythonWeight 1) = 486 := by decide

set_option maxRecDepth 4096 in
/-- The same enumeration on its next supported size gives 1350. -/
theorem python_side_five : cubeTotal 2 (pythonWeight 2) = 1350 := by decide

/-- The Dart raw weights of the 27 cells sum to 125. -/
theorem dart_side_three : cubeTotal 1 dartWeight = 125 := by decide

/--
Counterexample to the base-weight sum claimed in `core/lib/src/derived.dart:16–20`.
The constructor in `core/lib/src/lattice.dart:49–63` rescales *effective* weights
to the target, and `reset` at lines 66–72 copies the raw base weights back.
-/
theorem dart_raw_weight_misses_ledger : cubeTotal 1 dartWeight ≠ 9 * 3^2 := by decide

end Livnium.Geometry

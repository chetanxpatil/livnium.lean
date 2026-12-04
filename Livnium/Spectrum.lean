import Std

/-!
Exact integer coefficients for the separable 7³ grid Laplacian.
Source: `test/livnium_symmetry_spectrum.py:30–44` and
`LIVNIUM_MEMORY/SYMMETRY_SPECTRUM_LINEAGE_AUDIT.md:100–175`.

A triple (a,b,c) denotes a+b*t+c*t² at any root of t³=t²+2t−1.
At the real root t=2 cos(π/7), the Chebyshev recurrence below gives the usual
path eigenvalues. The eigenvector equations are checked directly as well.
-/
namespace Livnium.Spectrum

structure Cubic where
  a : Int
  b : Int
  c : Int
  deriving DecidableEq

def scalar (i : Int) : Cubic := ⟨i,0,0⟩
def t : Cubic := ⟨0,1,0⟩
def plus (x y : Cubic) : Cubic := ⟨x.a+y.a,x.b+y.b,x.c+y.c⟩
def minus (x y : Cubic) : Cubic := ⟨x.a-y.a,x.b-y.b,x.c-y.c⟩

/-- Reduce a degree-four product using t³=t²+2t−1 and t⁴=3t²+t−1. -/
def times (x y : Cubic) : Cubic :=
  let u := x.b*y.c+x.c*y.b
  let v := x.c*y.c
  ⟨x.a*y.a-u-v, x.a*y.b+x.b*y.a+2*u+v, x.a*y.c+x.b*y.b+x.c*y.a+u+3*v⟩

private theorem times_assoc (x y z : Cubic) : times (times x y) z = times x (times y z) := by
  cases x; cases y; cases z; simp [times]; grind

private theorem times_comm (x y : Cubic) : times x y = times y x := by
  cases x; cases y; simp [times]; grind

private theorem right_distrib (x y z : Cubic) :
    times (plus x y) z = plus (times x z) (times y z) := by
  cases x; cases y; cases z; simp [times, plus]; grind

/-- Axis indices 0..6 correspond to the source coordinates −3..3. -/
def pathDegree (i : Nat) : Int := if i = 0 ∨ i = 6 then 1 else 2
def distance (i j : Nat) := (i-j)+(j-i)
def pathEntry (i j : Nat) : Int :=
  if i = j then pathDegree i else if distance i j = 1 then -1 else 0

def delta (i j : Nat) : Int := if i = j then 1 else 0
abbrev Vertex := Nat × Nat × Nat

/-- Diagonal degree, −1 for nearest neighbors, zero otherwise, on valid vertices. -/
def gridEntry (v w : Vertex) : Int :=
  if v = w then pathDegree v.1 + pathDegree v.2.1 + pathDegree v.2.2
  else if distance v.1 w.1 + distance v.2.1 w.2.1 + distance v.2.2 w.2.2 = 1 then -1 else 0

theorem grid_is_kronecker_sum (v w : Vertex) :
    gridEntry v w =
      pathEntry v.1 w.1 * delta v.2.1 w.2.1 * delta v.2.2 w.2.2 +
      delta v.1 w.1 * pathEntry v.2.1 w.2.1 * delta v.2.2 w.2.2 +
      delta v.1 w.1 * delta v.2.1 w.2.1 * pathEntry v.2.2 w.2.2 := by
  obtain ⟨i,j,k⟩ := v
  obtain ⟨a,b,c⟩ := w
  by_cases x : i = a <;> by_cases y : j = b <;> by_cases z : k = c <;>
    simp [gridEntry, pathEntry, delta, distance, x, y, z] <;>
    repeat' first | split | omega

def twiceCos : Nat → Cubic
  | 0 => scalar 2
  | 1 => t
  | n+2 => minus (times t (twiceCos (n+1))) (twiceCos n)

def pathValue : Nat → Cubic
  | 0 => ⟨0,0,0⟩
  | 1 => ⟨2,-1,0⟩
  | 2 => ⟨4,0,-1⟩
  | 3 => ⟨3,1,-1⟩
  | 4 => ⟨1,-1,1⟩
  | 5 => ⟨0,0,1⟩
  | 6 => ⟨2,1,0⟩
  | _ => scalar 0
def indices := List.range 7

theorem path_values_from_recurrence : ∀ k ∈ indices, pathValue k = minus (scalar 2) (twiceCos k) := by decide

/-- Starting from v(0)=1, use the left endpoint and interior eigen-equations. -/
def mode (value : Cubic) : Nat → Cubic
  | 0 => scalar 1
  | 1 => minus (scalar 1) value
  | n+2 => minus (times (minus (scalar 2) value) (mode value (n+1))) (mode value n)

/-- One-dimensional combinatorial Laplacian, including both degree-one endpoints. -/
def pathL (v : Nat → Cubic) (i : Nat) : Cubic :=
  if i = 0 then minus (v 0) (v 1)
  else if i = 6 then minus (v 6) (v 5)
  else minus (minus (plus (v i) (v i)) (v (i-1))) (v (i+1))

theorem seven_eigenmodes : ∀ k ∈ indices,
    mode (pathValue k) 0 = scalar 1 ∧
    ∀ i ∈ indices, pathL (mode (pathValue k)) i = times (pathValue k) (mode (pathValue k) i) := by decide

def inner (u v : Nat → Cubic) :=
  (indices.map fun i => times (u i) (v i)).foldl plus (scalar 0)

theorem orthogonal_modes : ∀ k ∈ indices, ∀ j ∈ indices, k ≠ j →
    inner (mode (pathValue k)) (mode (pathValue j)) = scalar 0 := by decide

/-- The sum of the three single-axis operator terms on a product eigenvector
factors into the product vector multiplied by the sum of eigenvalues. -/
theorem product_eigenvalue (l m n u v w : Cubic) :
    plus (plus (times (times (times l u) v) w) (times (times u (times m v)) w))
      (times (times u v) (times n w)) = times (plus (plus l m) n) (times (times u v) w) := by
  simp only [right_distrib]
  letI : Std.Associative times := ⟨times_assoc⟩
  letI : Std.Commutative times := ⟨times_comm⟩
  ac_rfl

def sumValue (i j k : Nat) := plus (plus (pathValue i) (pathValue j)) (pathValue k)
def sums := indices.flatMap fun i => indices.flatMap fun j => indices.map fun k => sumValue i j k
def levels := sums.eraseDups

set_option maxRecDepth 8192 in
theorem level_counts : sums.length = 343 ∧ levels.length = 70 := by decide

def multiplicities := levels.map fun value => sums.count value

set_option maxRecDepth 8192 in
theorem multiplicity_histogram :
    [1,3,6,15,18].map (fun n => multiplicities.count n) = [7,36,20,6,1] := by decide

/-- A Bezout certificate distinguishes two different level triples at a real
root. Multiplication of the difference by this cofactor yields a constant. -/
def cofactor (x : Cubic) : Cubic :=
  let u := times x t
  let v := times x ⟨0,0,1⟩
  ⟨u.b*v.c-v.b*u.c, v.b*x.c-x.b*v.c, x.b*u.c-u.b*x.c⟩

def normConstant (x : Cubic) : Int := (times x (cofactor x)).a

theorem cofactor_identity (x : Cubic) : times x (cofactor x) = scalar (normConstant x) := by
  cases x; simp [times, cofactor, scalar, normConstant, t]; grind

set_option maxRecDepth 8192 in
set_option maxHeartbeats 8000000 in
theorem all_levels_separate : levels.Pairwise (fun x y => normConstant (minus x y) ≠ 0) := by decide

theorem complementary_pairs :
    plus (pathValue 1) (pathValue 6) = scalar 4 ∧
    plus (pathValue 2) (pathValue 5) = scalar 4 ∧
    plus (pathValue 3) (pathValue 4) = scalar 4 := by decide

/-- Index triples with i ≤ j ≤ k are representatives of the axis-permutation orbits. -/
def families (value : Cubic) :=
  (indices.flatMap fun i => indices.flatMap fun j => indices.map fun k => (i,j,k)).filter fun (i,j,k) =>
    i ≤ j && j ≤ k && sumValue i j k == value

set_option maxRecDepth 8192 in
theorem eighteen_is_three_families :
    families (scalar 4) = [(0,1,6),(0,2,5),(0,3,4)] ∧ sums.count (scalar 4) = 18 := by decide

set_option maxRecDepth 8192 in
theorem fifteen_example :
    families (plus (scalar 4) (pathValue 1)) = [(1,1,6),(1,2,5),(1,3,4)] ∧
    sums.count (plus (scalar 4) (pathValue 1)) = 15 := by decide

end Livnium.Spectrum

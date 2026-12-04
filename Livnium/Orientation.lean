import Livnium.CubeMoves

/-!
Exact cube spin lifts and the limits of an orientation-only readout.
`Livnium-Project/recovered/simulation/cortex-v1/mps/rotation_to_pauli.py:22–32,153–189`
specifies a lift with quaternion parameters (cos θ/2, n sin θ/2). The vectors
below are primitive integer multiples of those parameters; the omitted scale is
positive. Dividing by the norm gives the unit quaternion. For cube rotations the
only squared norms needed in this representation are 1, 2 and 4.
-/
namespace Livnium.Orientation
open Livnium.CubeMoves

structure Spin where
  w : Int
  x : Int
  y : Int
  z : Int
  deriving DecidableEq

def Spin.neg (a : Spin) : Spin := ⟨-a.w,-a.x,-a.y,-a.z⟩

/-- Hamilton product with the sign convention U = cos(θ/2) I − i sin(θ/2) n·σ. -/
def Spin.mul (a b : Spin) : Spin :=
  ⟨a.w*b.w-a.x*b.x-a.y*b.y-a.z*b.z, a.w*b.x+a.x*b.w+a.y*b.z-a.z*b.y,
   a.w*b.y-a.x*b.z+a.y*b.w+a.z*b.x, a.w*b.z+a.x*b.y-a.y*b.x+a.z*b.w⟩

def Spin.normSq (a : Spin) := a.w^2+a.x^2+a.y^2+a.z^2

def Spin.primitive (a : Spin) : Spin :=
  let d : Int := a.w.gcd (a.x.gcd (a.y.gcd a.z))
  ⟨a.w/d,a.x/d,a.y/d,a.z/d⟩

/-- q(0,p)q* / ‖q‖² gives the rotated point. For the listed directions,
the transformed basis has integer entries. -/
def Spin.numerator (a : Spin) (p : Point) : Spin :=
  (a.mul ⟨0,p.1,p.2.1,p.2.2⟩).mul ⟨a.w,-a.x,-a.y,-a.z⟩

def Spin.rotate (a : Spin) (p : Point) : Point :=
  let t := a.numerator p
  (t.x / a.normSq, t.y / a.normSq, t.z / a.normSq)

abbrev MatrixColumns := Point × Point × Point

def columns (action : Point → Point) : MatrixColumns :=
  (action (1,0,0), action (0,1,0), action (0,0,1))

def Spin.upperSign (a : Spin) : Bool :=
  (a.w > 0) || (a.w == 0 && (a.x > 0 || (a.x == 0 &&
    (a.y > 0 || (a.y == 0 && a.z > 0)))))

def representatives : List Spin :=
  let entries : List Int := [-1,0,1]
  let candidates := entries.flatMap fun w => entries.flatMap fun x =>
    entries.flatMap fun y => entries.map fun z => Spin.mk w x y z
  candidates.filter fun a => a.upperSign && [1,2,4].contains a.normSq

def signedRepresentatives := representatives ++ representatives.map Spin.neg

theorem spin_counts : representatives.length = 24 ∧ signedRepresentatives.length = 48 ∧
    signedRepresentatives.Nodup := by decide

def spinMatrices := representatives.map fun q => columns q.rotate
def cubeMatrices := rotations.map fun f => columns (applyFrame f)

/-- The projective quaternions cover exactly the already certified 24 coordinate matrices. -/
theorem spin_covers_cube : spinMatrices.Nodup ∧ (cubeMatrices.all spinMatrices.contains) = true := by
  constructor <;> decide

/-- Every column divides exactly; the integer matrix computations lose no fractions. -/
theorem integral_matrix_entries : ∀ q ∈ signedRepresentatives, ∀ p ∈ [(1,0,0),(0,1,0),(0,0,1)],
    (q.numerator p).x % q.normSq = 0 ∧ (q.numerator p).y % q.normSq = 0 ∧
    (q.numerator p).z % q.normSq = 0 := by decide

theorem opposite_lifts : ∀ q ∈ representatives, columns q.rotate = columns q.neg.rotate := by decide

/-- Identity and the x half-turn. The two possible signs for the latter have
the same square, namely minus the identity quaternion. -/
def one : Spin := ⟨1,0,0,0⟩
def halfX : Spin := ⟨0,1,0,0⟩

theorem half_turn_obstruction :
    columns halfX.rotate = ((1,0,0),(0,-1,0),(0,0,-1)) ∧
    (∀ q ∈ [halfX,halfX.neg], q.mul q = one.neg ∧ q.mul q ≠ one) ∧
    columns (fun p => halfX.rotate (halfX.rotate p)) = columns one.rotate := by decide

theorem half_turn_has_only_two_lifts : ∀ q ∈ signedRepresentatives,
    columns q.rotate = columns halfX.rotate → q = halfX ∨ q = halfX.neg := by decide

/-- No choice between the two signs restores the strict order-two relation. -/
theorem no_sign_repair (q : Spin) (hq : q ∈ signedRepresentatives)
    (lift : columns q.rotate = columns halfX.rotate) : q.mul q ≠ one := by
  rcases half_turn_has_only_two_lifts q hq lift with rfl | rfl <;> decide

def positiveProduct (a b : Spin) : Spin :=
  let q := (a.mul b).primitive
  if q.upperSign then q else q.neg

/- Both matrix sides are determined by the images of the three basis vectors. -/
set_option maxHeartbeats 8000000 in
theorem products_up_to_sign : ∀ a ∈ representatives, ∀ b ∈ representatives,
    positiveProduct a b ∈ representatives ∧
    columns (positiveProduct a b).rotate = columns (fun p => a.rotate (b.rotate p)) := by decide

def negativePairCount : Nat :=
  (representatives.map fun a => representatives.countP fun b => !((a.mul b).primitive.upperSign)).sum

theorem branch_sign_count : negativePairCount = 208 := by decide

/-- A position-only observable can skip fixed positions and emit arbitrary
values on the others. Relabelling all positions preserves the sample multiset. -/
theorem uniform_observations {α : Type} {original relabelled : List Point}
    (perm : relabelled.Perm original) (sample : Point → Option α) :
    (relabelled.filterMap sample).Perm (original.filterMap sample) := perm.filterMap sample

/-- Any one of the actual 24 rigid starting states permutes the 27 original positions. -/
theorem starting_states : ∀ f ∈ rotations, (cells.map (applyFrame f)).Perm cells := by decide

theorem rigid_uniform_readout {α : Type} (frame : Frame) (h : frame ∈ rotations)
    (sample : Point → Option α) :
    ((cells.map (applyFrame frame)).filterMap sample).Perm (cells.filterMap sample) :=
  uniform_observations (starting_states frame h) sample

/-- A specific labelled token at +x moves under a z-turn, but a y-oriented
start places that token on the z-axis where the same z-turn fixes it. -/
theorem label_sensitive_witness :
    rotate .z (1,0,0) ≠ (1,0,0) ∧
    rotate .z (rotate .y (1,0,0)) = rotate .y (1,0,0) := by decide

end Livnium.Orientation

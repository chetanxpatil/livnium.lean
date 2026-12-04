import Std

/-!
# Collapse rules and their observations

The atlas entries CUR-06, CUR-07, CUR-12 and CUR-35 lead to separate source
versions. Paths for each section start at ALL LIVNIUM.
-/
namespace Livnium.Ledger

/-! ## Batch observations (CUR-07)

`lets_clean_it/livnium/packages/vector-collapse/src/vector_collapse/ledger.py:82–108,131–140`.
The comparator below receives the already-filtered exact energies. The empty
case corresponds to the source error. A single recorded value has no adjacent
pair to compare. -/

def comparesFrom (tol previous : Rat) : List Rat → Bool
  | [] => true
  | next :: tail => decide (next ≤ previous + tol) && comparesFrom tol next tail

def recordedMonotone (tol : Rat) : List Rat → Option Bool
  | [] => none
  | first :: tail => some (comparesFrom tol first tail)

theorem singleton_always_passes (tol e : Rat) :
    recordedMonotone tol [e] = some true := rfl

private def meanTwo (x y : Rat) := (x+y)/2

/-- The first sample's energy increases even as the batch mean strictly falls. -/
theorem batch_mean_masks_increase :
    let tol : Rat := 1/1000000
    recordedMonotone tol [meanTwo 0 0, meanTwo (1/2) (-1)] = some true ∧
    recordedMonotone tol [0,1/2] = some false ∧ meanTwo (1/2) (-1) < meanTwo 0 0 := by
  decide +kernel

/-! ## Zero residual at initialization (CUR-06)

`lets_clean_it/livnium/packages/vector-collapse/src/vector_collapse/engine.py:52–62,175–182`.
Every row of the final linear transformation has zero weights and zero bias.
No property of the preceding nonlinearity is required.
-/

private def zeroWeightSum : List Rat → Rat
  | [] => 0
  | activation :: tail => 0 * activation + zeroWeightSum tail

theorem zero_final_residual (activations : List Rat) (state force : Rat) :
    state + (zeroWeightSum activations + 0) - force = state - force := by
  have hz : zeroWeightSum activations = 0 := by
    induction activations with
    | nil => rfl
    | cons a xs ih => unfold zeroWeightSum; rw [ih]; grind
  grind

/-! ## Ideal tangent step and the writer's epsilon (CUR-12)

`lets_clean_it/livnium/research/exact-gradient/pure_reply.py:343–352,418–434`.
Each element of the list below is a (state, gradient) coordinate pair.
-/

def dotSum (f : Rat → Rat → Rat) (coords : List (Rat × Rat)) : Rat :=
  (coords.map (fun (x,g) => f x g)).sum

private theorem euler_expansion (coords : List (Rat × Rat)) (alpha : Rat) :
    dotSum (fun x g => (x-alpha*g)^2) coords =
      dotSum (fun x _ => x^2) coords -
      2*alpha * dotSum (fun x g => x*g) coords +
      alpha^2 * dotSum (fun _ g => g^2) coords := by
  induction coords with
  | nil => simp [dotSum]; grind
  | cons pair xs ih =>
    obtain ⟨x,g⟩ := pair
    simp [dotSum] at *
    grind

theorem tangent_step_norm (coords : List (Rat × Rat)) (alpha : Rat)
    (orthogonal : dotSum (fun x g => x*g) coords = 0) :
    dotSum (fun x g => (x-alpha*g)^2) coords =
      dotSum (fun x _ => x^2) coords + alpha^2 * dotSum (fun _ g => g^2) coords := by
  rw [euler_expansion, orthogonal]
  grind

/-- On the positive axis, true negative cosine is constant. The actual
    writer's additive epsilon produces nonzero outward motion at h=target=1. -/
theorem writer_epsilon_moves_aligned :
    let den : Rat := 1 + 1/100000000
    let unit := 1/den
    let step := 1 + (1/5)*(1-unit*unit)/den
    1 < step ∧ step < 10 := by decide +kernel

/-! ## Historical neutral boundary force (CUR-35)

`livnium-sacred/archive/runs/livnium_collapse_equation.md:7–24,63–103`.
The routed implementation is in
`DOCUMENTS SAVES/livnium-sacred/system/snli/nova_v3/core/vector_collapse_engine.py:169–200`.
-/

def boundary (a b : Rat) : Rat :=
  1 - (if a < b then b-a else a-b)

theorem boundary_range (a b : Rat) (ha : -1 ≤ a ∧ a ≤ 1) (hb : -1 ≤ b ∧ b ≤ 1) :
    -1 ≤ boundary a b ∧ boundary a b ≤ 1 := by
  unfold boundary
  split <;> grind

theorem boundary_can_be_negative : boundary 1 (-1) = -1 := by decide +kernel

structure Vec4 where
  x : Rat
  y : Rat
  z : Rat
  w : Rat
  deriving DecidableEq

def dot (p q : Vec4) : Rat := p.x*q.x + p.y*q.y + p.z*q.z + p.w*q.w
def sub (p q : Vec4) : Vec4 := ⟨p.x-q.x, p.y-q.y, p.z-q.z, p.w-q.w⟩
def scale (s : Rat) (p : Vec4) : Vec4 := ⟨s*p.x, s*p.y, s*p.z, s*p.w⟩

def start : Vec4 := ⟨1,0,0,0⟩
def entail : Vec4 := ⟨19/50,43/50,17/50,1/50⟩
def contra : Vec4 := ⟨19/50,-43/50,17/50,1/50⟩
def neutral : Vec4 := ⟨7/25,24/25,0,0⟩
def neutralAway : Vec4 := ⟨3/5,-4/5,0,0⟩
def barrier : Rat := 19/50

/-- At the chosen input the residual and the routed anchor force are zero. -/
def afterBoundary : Vec4 :=
  sub start (scale ((1/20)*boundary (dot start entail) (dot start contra)) neutralAway)

/-- All anchors are unit vectors and the supplied normalized neutral direction
    is certified. Initial cosine is 0.38; the final squared cosine strictly
    exceeds 0.38². Thus the ring is not invariant and (0.38-cos)² rises from
    zero under the documented full routed step, even with zero residual. -/
theorem sacred_ring_counterexample :
    dot start start = 1 ∧ dot entail entail = 1 ∧ dot contra contra = 1 ∧ dot neutral neutral = 1 ∧
    dot neutralAway neutralAway = 1 ∧ sub start neutral = scale (6/5) neutralAway ∧
    dot start entail = barrier ∧ boundary (dot start entail) (dot start contra) = 1 ∧
    afterBoundary = ⟨97/100,1/25,0,0⟩ ∧ 0 < dot afterBoundary afterBoundary ∧
    dot afterBoundary afterBoundary < 100 ∧ 0 < dot afterBoundary entail ∧
    barrier^2 * dot afterBoundary afterBoundary < (dot afterBoundary entail)^2 := by
  decide +kernel

end Livnium.Ledger

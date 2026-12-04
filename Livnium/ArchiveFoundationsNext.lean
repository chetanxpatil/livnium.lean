import Std

/-!
Historical Attractor-Dynamics, Cube-and-Geometry, Livnium-O/T and dual-cube
checks. Individual source paths, native fixture comparisons and test domains
are in the historical follow-up report. Numeric variables are rational unless
a function operates on integer bin indices or pixel coordinates.
-/
namespace Livnium.ArchiveFoundationsNext

/- HIST-AD-01: on the 3³ cube the graph includes face-adjacent cells of
positive exposure. The origin has no incident edges. The phase energy only
reads phases at the endpoints of these edges. -/
private def adj3 (i j : Nat) : Bool :=
  let gap := fun a b : Nat => a-b + (b-a)
  gap (i/9) (j/9) + gap ((i/3)%3) ((j/3)%3) + gap (i%3) (j%3) == 1

def coupledEdges : List (Nat × Nat) :=
  (List.range 27).flatMap fun i =>
    ((List.range 27).filter fun j => i < j && adj3 i j && i != 13 && j != 13).map (i, ·)

theorem core_absent : coupledEdges.length = 48 ∧
    coupledEdges.all (fun (i,j) => i != 13 && j != 13) = true := by decide +kernel

theorem isolated_phase_irrelevant (phase phase' : Nat → α)
    (offCore : ∀ i, i ≠ 13 → phase i = phase' i) (term : Nat → Nat → α → α → β) :
    coupledEdges.map (fun (i,j) => term i j (phase i) (phase j)) =
    coupledEdges.map (fun (i,j) => term i j (phase' i) (phase' j)) := by
  apply List.map_congr_left
  rintro ⟨i,j⟩ hij
  have h := List.all_eq_true.mp core_absent.2 _ hij
  simp at h
  simp [offCore i h.1, offCore j h.2]

/- A ±1 phasor gives real mean (positive − negative)/count. Flipping just
the center changes the all-cell mean but leaves the coupled-only mean at one. -/
theorem core_coherence_counts : (26-1:Rat)/27 = 25/27 ∧ (26:Rat)/26 = 1 ∧
    (25:Rat)/27 < 1 := by decide +kernel

/- HIST-AD-02,05: directional restriction pools each cell by its sign block.
Use a sparse signal as a list of (cell index, signed amplitude) contributions.
Flattening is 49*x+7*y+z, with each input index translated by +3. -/
def axisClass (i : Nat) := if i < 3 then 0 else if i = 3 then 1 else 2
def block (i : Nat) := axisClass (i/49)*9 + axisClass ((i/7)%7)*3 + axisClass (i%7)
def blockSum (s : List (Nat × Int)) (b : Nat) :=
  (s.map fun (i,z) => if block i = b then z else 0).sum

theorem block_collision (b : Nat) :
    blockSum [(0,1)] b = blockSum [(1,1)] b ∧
    blockSum [(0,1),(1,-1)] b = blockSum [] b := by
  by_cases h : b = 0 <;> simp [blockSum, block, axisClass, h, eq_comm]

/-- Applying block restriction to a broadcast yields the original rational
coarse value on every nonempty block. -/
theorem restriction_broadcast (n : Nat) (hn : n ≠ 0) (v : Rat) :
    ((n:Rat)*v)/(n:Rat) = v := by
  have h : (n:Rat) ≠ 0 := by exact_mod_cast hn
  rw [Rat.mul_comm, Rat.mul_div_cancel h]

/- HIST-AD-03. Nine sign regions have [9,3,9;3,1,3;9,3,9] pixels. The tenth
measurement is their area-weighted mean. Also the first 10 radial-prefix
features count a global mean, four ring means and five raw pixels. -/
def average9 (a b c d e f g h i : Rat) :=
  (9*a+3*b+9*c+3*d+e+3*f+9*g+3*h+9*i)/49

theorem global_from_grid_sums (a b c d e f g h i : Rat) :
    average9 (a/9) (b/3) (c/9) (d/3) e (f/3) (g/9) (h/3) (i/9) =
      (a+b+c+d+e+f+g+h+i)/49 := by
  unfold average9
  grind

theorem ten_coordinate_budget : (10-1-9:Nat) = 0 ∧ (10-1-4:Nat) = 5 := by decide +kernel

/- HIST-AD-04. On seven equally spaced values o,...,o+6 NumPy's linear
k/7-quantile (k=1,...,6) is o+6k/7. digitize counts the crossed thresholds. -/
def bin7 (origin x : Int) : Nat :=
  ((List.range 6).filter fun (k : Nat) => 7*(x-origin) ≥ 6*((k:Int)+1)).length

def quantileSign (b : Nat) := if b < 3 then 0 else if b = 3 then 1 else 2
def regionCode (x y z : Nat) := 9*quantileSign x + 3*quantileSign y + quantileSign z

theorem same_target_distinct_cohort :
    bin7 0 3 = 3 ∧ bin7 3 3 = 0 ∧
    regionCode (bin7 0 3) (bin7 0 3) (bin7 0 3) = 13 ∧
    regionCode (bin7 3 3) (bin7 3 3) (bin7 3 3) = 0 := by decide +kernel

/- HIST-CG-03. For one unit per disjoint block, two input pixels with
weights a,b have invisible contrast (b,-a) for *any* trained coefficients.
Any activation applied after the common affine preactivation preserves equality. -/
theorem local_filter_kernel (a b x y bias : Rat) (f : Rat → α) :
    f (a*(x+b)+b*(y-a)+bias) = f (a*x+b*y+bias) := by
  congr 1
  grind

theorem local_filter_example :
    (2:Rat)*(1+3) + 3*((1:Rat)-2) = 2*1 + 3*1 ∧ ((4,-1) : Int × Int) ≠ (1,1) := by decide +kernel

/- HIST-CG-04. rot90 on seven rows and columns. Zeroing the full dense
decoder leaves an arbitrary output bias, independent of any encoder tying. -/
def quarterLookup (i : Nat) := (i%7)*7 + (6-i/7)
def cornerBias (i : Nat) : Int := if i = 0 then 1 else 0

theorem decoder_bias_fails_equivariance :
    quarterLookup 42 = 0 ∧ cornerBias 42 = 0 ∧ cornerBias (quarterLookup 42) = 1 := by decide +kernel

theorem constant_decoder_commutes_iff (bias : Nat → Int) :
    (∀ input : Nat → Int, ∀ i, (fun _ : Nat → Int => bias) (input ∘ quarterLookup) i =
      (fun _ : Nat → Int => bias) input (quarterLookup i)) ↔
    (∀ i, bias i = bias (quarterLookup i)) := by
  constructor
  · intro h; exact h (fun _ => 0)
  · intro h _; exact h

/- HIST-CG-05. Each IRLS solve has (W + 5L)x = W reports. If x coincides
with every report, each graph Laplacian residual must vanish regardless of W. -/
theorem exact_fit_needs_harmonic (weight center neighbors degree : Rat) :
    weight*center + 5*(degree*center-neighbors) = weight*center ↔
      degree*center = neighbors := by grind

theorem corner_checker_cannot_fit (w : Rat) :
    w * 1 + 5*(3*1 - (-3)) ≠ w * 1 := by grind

/- HIST-CG-06. Om features (two norms and dot product) determine squared
displacement and local-observer numerator. The stored source cosine returns 0
when a norm is at or below 10⁻⁹. -/
abbrev Triple := Rat × Rat × Rat
def dot (p h : Triple) := p.1*h.1 + p.2.1*h.2.1 + p.2.2*h.2.2
def shift (h p : Triple) : Triple := (h.1-p.1,h.2.1-p.2.1,h.2.2-p.2.2)
def neg (p : Triple) : Triple := (-p.1,-p.2.1,-p.2.2)

theorem observer_gram (p h : Triple) :
    dot (shift h p) (shift h p) = dot h h + dot p p - 2*dot p h ∧
    dot (shift h p) (neg p) = dot p p - dot p h ∧ dot h (neg p) = -(dot p h) := by
  simp [dot, shift, neg]
  grind

def guardedCos (ab an bn : Rat) : Rat :=
  if 1/1000000000 < an ∧ 1/1000000000 < bn then ab/(an*bn) else 0

theorem guarded_sign (ab an bn : Rat) : guardedCos (-ab) an bn = -guardedCos ab an bn := by
  unfold guardedCos
  split <;> grind

theorem zero_observer (n : Rat) : guardedCos 0 0 n = 0 ∧ guardedCos 0 n 0 = 0 := by
  have h : ¬ ((1:Rat)/1000000000 < 0) := by decide +kernel
  simp [guardedCos, h]

/- HIST-OT-02. With the default unit radius, cutoff 6, diameter 2, the
kernel value in an overlap is one. The reported derivative uses the
unclamped distance formula even there. -/
def kernel (r : Rat) : Rat := if r ≥ 6 then 0 else (1-(max r 2-2)/4)^3
def reportedDerivative (r : Rat) : Rat := if r ≥ 6 then 0 else -3*(1-(max r 2-2)/4)^2/4

theorem overlap_kernel (r : Rat) (hr : r < 2) : kernel r = 1 ∧ reportedDerivative r = -3/4 := by
  simp [kernel, reportedDerivative, Rat.max_def, Rat.le_of_lt hr, show ¬ r ≥ 6 by grind]
  decide +kernel

theorem overlap_secant (a b : Rat) (ha : a < 2) (hb : b < 2) :
    kernel b - kernel a = 0 ∧ reportedDerivative a ≠ 0 := by
  rw [(overlap_kernel _ ha).1, (overlap_kernel _ hb).1, (overlap_kernel _ ha).2]
  decide +kernel

def overlapEnergy (r : Rat) := 250*(2-r)^2 + 2*121
def overlapSourceForce (r : Rat) := 500*(2-r) - 2*((1-12)+(1-12))*(-3/4)

theorem overlap_force_discrepancy (r h : Rat) (hn : h ≠ 0) :
    -(overlapEnergy (r+h)-overlapEnergy (r-h))/(2*h) = overlapSourceForce r + 33 := by
  have he : -(overlapEnergy (r+h)-overlapEnergy (r-h)) = (overlapSourceForce r + 33)*(2*h) := by
    unfold overlapEnergy overlapSourceForce
    grind
  rw [he, Rat.mul_div_cancel (show 2*h ≠ 0 by grind)]

theorem overlap_force_at_three_halves :
    overlapSourceForce (3/2) = 217 ∧ overlapSourceForce (3/2) + 33 = 250 := by decide +kernel

/- HIST-OT-04/ RL-02. Exact default reinforcement at zero curvature and
the default dual-cube copy's effect on a signed amplitude readout. -/
def reinforce (w step : Rat) := min (w+step) 50

theorem reinforcement_breaks_ledger :
    4*(27:Rat) = 108 ∧ 2*reinforce 27 (1/10) + 2*27 = 541/5 ∧ (541/5:Rat) ≠ 108 := by decide +kernel

theorem twin_copy_readout (positive score : Rat) :
    positive - positive*score = positive*(1-score) := by grind

theorem magnitude_balance_without_cancellation :
    (1:Rat).abs = (-1:Rat).abs ∧ (1:Rat)-(-1) = 2 := by decide +kernel

/- HIST-SYM-04. Relabeling a diagonal linear mode operator swaps its
coordinate eigenvectors and preserves the two eigenvalues. Testing a fixed
coordinate task can nevertheless separate the operators. -/
def diag (a b : Rat) (v : Rat × Rat) : Rat × Rat := (a*v.1,b*v.2)
def swap (v : Rat × Rat) : Rat × Rat := (v.2,v.1)

theorem conjugate_same_speeds (a b : Rat) (v : Rat × Rat) :
    swap (diag a b (swap v)) = diag b a v := rfl

theorem same_speeds_different_task :
    diag 1 2 (1,0) = (1,0) ∧ diag 2 1 (1,0) = (2,0) ∧ (1:Rat) ≠ 2 := by decide +kernel

/-- Relabel vertices 0 and 171 (a corner and the center) of the actual 7³ grid.
The adjacency degrees follow from the number of in-range neighbors on each axis. -/
def relabel (i : Nat) := if i = 0 then 171 else if i = 171 then 0 else i
def axisDegree (i : Nat) : Nat := if i = 0 ∨ i = 6 then 1 else 2
def gridDegree (i : Nat) := axisDegree (i/49) + axisDegree ((i/7)%7) + axisDegree (i%7)

theorem relabel_involution (i : Nat) : relabel (relabel i) = i := by
  by_cases a : i = 0 <;> by_cases b : i = 171 <;> simp_all [relabel]

/-- Any eigenmode transforms by the same permutation as the operator.
`f` is both a field and an eigenvector, and scaling here is pointwise. -/
theorem relabel_transports_eigenmode (op : (Nat → α) → Nat → α)
    (f : Nat → α) (scale : α → α) (h : ∀ i, op f i = scale (f i)) (i : Nat) :
    op ((f ∘ relabel) ∘ relabel) (relabel i) = scale ((f ∘ relabel) i) := by
  have cancel : (f ∘ relabel) ∘ relabel = f := by funext j; simp [Function.comp_def, relabel_involution]
  rw [cancel]; exact h _

theorem corner_label_separates : gridDegree 0 = 3 ∧ gridDegree (relabel 0) = 6 := by decide +kernel

end Livnium.ArchiveFoundationsNext

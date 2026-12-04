import Std

/-! Historical encoder mechanisms. Paths in the comments are relative to ALL LIVNIUM. -/
namespace Livnium.HistoricalLanguage

/-! HIST-IA-02. `test/lab/infected/archive/nova_v3/text/geom_encoder.py:94–147`.
Character digit zero means apostrophe and digits 1 through 26 denote a–z. -/
abbrev Digit := Fin 27

def tokenSig : List Digit → Nat
  | [] => 0
  | c :: cs => c.val + 27 * tokenSig cs

/-- Cube coordinate digits before the source's final subtraction of (1,1,1). -/
def cube (sig : Nat) := (sig / 9 % 3, sig / 3 % 3, sig % 3)

theorem only_initial_survives (c : Digit) (suffix : List Digit) :
    cube (tokenSig (c :: suffix)) = cube c.val := by
  simp only [cube, tokenSig, Prod.mk.injEq]
  omega

theorem same_cube_iff_same_initial (a b : Digit) (xs ys : List Digit) :
    cube (tokenSig (a::xs)) = cube (tokenSig (b::ys)) ↔ a = b := by
  rw [only_initial_survives, only_initial_survives]
  constructor
  · intro h
    simp only [cube, Prod.mk.injEq] at h
    have := a.isLt
    have := b.isLt
    apply Fin.ext
    omega
  · intro h; rw [h]

/-! HIST-IA-03. `test/lab/infected/archive/nova_v3/text/sanskrit_encoder.py:121–150`.
Consider a single output coordinate of the learned, fixed character projection. -/
def charMean (feature : Char → Rat) (chars : List Char) :=
  (chars.map feature).sum / (chars.length : Rat)

private theorem permSum {α : Type} {xs ys : List α} (p : xs.Perm ys) (f : α → Rat) :
    (xs.map f).sum = (ys.map f).sum := by
  induction p with
  | nil => rfl
  | cons _ _ ih => simp [ih]
  | swap _ _ _ => simp; grind
  | trans _ _ ih₁ ih₂ => exact ih₁.trans ih₂

theorem same_mean_for_anagrams {xs ys : List Char} (p : xs.Perm ys) (f : Char → Rat) :
    charMean f xs = charMean f ys := by
  simp only [charMean, permSum p f, p.length_eq]

/-- The code pools all non-padding characters across the complete sentence. -/
theorem resegmentation_collision (f : Char → Rat) :
    charMean f (["a".toList,"bc".toList].flatten) =
    charMean f (["ab".toList,"c".toList].flatten) := by rfl

/-! HIST-CEM-01. `test/cube_embed/angle_ops.py:100–121,165–193`. Expressing the
injection in the orthonormal probe basis scales coefficient p by (1+α) and
leaves the other coefficients unchanged. This gives a sign invariance of
every injected dot product, including both squared norms used in a cosine. -/
open Lean.Grind
variable {K : Type} [CommRing K]

def injected (gain : K) (probe coord : Nat) (b : Nat → K) :=
  if probe = coord then (1+gain)*b coord else b coord

def rawDot (coords : List Nat) (gain : K) (p q : Nat) (b : Nat → K) :=
  (coords.map (fun i => injected gain p i b * injected gain q i b)).sum

theorem sign_invariant_dots (coords : List Nat) (gain : K) (p q : Nat)
    (b : Nat → K) (flip : Nat → Bool) :
    rawDot coords gain p q (fun i => if flip i then -b i else b i) =
    rawDot coords gain p q b := by
  have same (i : Nat) :
      injected gain p i (fun j => if flip j then -b j else b j) *
      injected gain q i (fun j => if flip j then -b j else b j) =
      injected gain p i b * injected gain q i b := by
    unfold injected
    split <;> split <;> cases flip i <;> grind
  simp only [rawDot, same]

/-! HIST-CEM-02 / HIST-CEM-03. `test/cube_embed/field.py:104–170` and
`test/cube_embed/loops.py:24–89`. Each normalized undirected edge angle
is treated as an input weight. The loop output averages its edges. -/
abbrev Edge := Nat × Nat

def loopMean (weight : Nat → Nat → Rat) (edges : List Edge) :=
  (edges.map (fun e => weight e.1 e.2)).sum / (edges.length : Rat)

theorem reversal_preserves_loop_mean (weight : Nat → Nat → Rat)
    (symm : ∀ i j, weight i j = weight j i) (edges : List Edge) :
    loopMean weight (edges.reverse.map Prod.swap) = loopMean weight edges := by
  have eqFns : ((fun (e : Edge) => weight e.1 e.2) ∘ Prod.swap) =
      (fun e : Edge => weight e.1 e.2) := by
    funext ⟨i,j⟩
    exact symm j i
  simp [loopMean, List.map_map, eqFns]

def loops : List (List Nat) :=
  [[0,3,6,7,8,5,2,1], [18,21,24,25,26,23,20,19],
   [0,9,18,19,20,11,2,1], [6,15,24,25,26,17,8,7],
   [0,9,18,21,24,15,6,3], [2,11,20,23,26,17,8,5],
   [9,12,15,16,17,14,11,10], [3,12,21,22,23,14,5,4],
   [1,10,19,22,25,16,7,4], [4,13,10,1], [10,13,12,9],
   [12,13,4,3], [22,13,16,25]]

private def distance (a b : Nat) := a-b + (b-a)
def adjacent (a b : Nat) : Bool :=
  distance (a/9) (b/9) + distance (a/3%3) (b/3%3) + distance (a%3) (b%3) == 1

def allEdges : List Edge :=
  (List.range 27).flatMap fun p =>
    ((List.range 27).filter (fun q => p < q && adjacent p q)).map fun q => (p,q)

def cycleEdges (vs : List Nat) : List Edge := vs.zip (vs.drop 1 ++ vs.take 1)

theorem every_loop_uses_only_measured_edges :
    allEdges.length = 54 ∧ loops.length = 13 ∧
    loops.all (fun vs => (cycleEdges vs).all fun (p,q) =>
      allEdges.contains (min p q, max p q)) = true := by decide +kernel

/-! HIST-NM-05. `test/observer_vision_test.py:10–17`. Centered statistics
are computed coordinatewise over nonempty token rows. We use the variance
numerator, so the identity precedes division by length and square root. -/
private theorem shiftedSum (rows : List Rat) (m : Rat) :
    (rows.map (fun x => x-m)).sum = rows.sum - (rows.length : Rat)*m := by
  induction rows with
  | nil => simp; grind
  | cons a xs ih =>
    simp [ih]
    grind

theorem centered_sum_zero (rows : List Rat) (mean : Rat)
    (hmean : (rows.length : Rat)*mean = rows.sum) :
    (rows.map (fun x => x-mean)).sum = 0 := by
  rw [shiftedSum, hmean]
  grind

theorem centered_variance_numerator (rows : List Rat) (m : Rat) :
    ((rows.map (fun x => x-m)).map (fun x => (x-0)^2)).sum =
    (rows.map (fun x => (x-m)^2)).sum := by
  have hz (a : Rat) : a-0 = a := by grind
  simp [List.map_map, Function.comp_def, hz]

theorem centered_max_reconstructs (peak m : Rat) (rows : List Rat)
    (attains : peak ∈ rows) (upper : ∀ x ∈ rows, x ≤ peak) :
    peak-m ∈ rows.map (fun x => x-m) ∧
    (∀ y ∈ rows.map (fun x => x-m), y ≤ peak-m) ∧ (peak-m)+m=peak := by
  constructor
  · exact List.mem_map.mpr ⟨peak,attains,rfl⟩
  constructor
  · intro y hy
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hy
    have := upper x hx
    grind
  · grind

end Livnium.HistoricalLanguage

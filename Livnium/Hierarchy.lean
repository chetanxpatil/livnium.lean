import Livnium.Exposure

/-! From Livnium-Project/docs/core/FORMULAS.md:13–18,46–95,164–180;
packages/livnium-core/src/livnium_core/hierarchy.py:20–34; docs/core/REARRANGEMENT.md:50–59;
research/inward-space-check-2026-11-22/test_inward_space.py:143–186 and REPORT.md:7–31.
The axis below lists the two boundary coordinates with all interior coordinates between
them. The triple sum enumerates coordinate multiplicities, including repeated exposure values.
-/
namespace Livnium.Hierarchy

def axis (interior : Nat) : List Nat := 1 :: List.replicate interior 0 ++ [1]

def sweep (inside : Nat) (f : Nat → Nat) (start : Nat) : Nat :=
  ((axis inside).map (fun h => f (start+h))).sum

theorem sweep_formula (k : Nat) (f : Nat → Nat) (s : Nat) :
    sweep k f s = 2 * f (s+1) + k * f s := by
  simp [sweep, axis, List.sum_replicate_nat]
  omega

def shell (k j : Nat) : Nat := sweep k (sweep k (sweep k (fun i => if i=j then 1 else 0))) 0

/-- k = side minus 2. Includes every source-supported odd side at least three. -/
theorem four_shell_counts (k : Nat) :
    shell k 0 = k^3 ∧ shell k 1 = 6*k^2 ∧ shell k 2 = 12*k ∧ shell k 3 = 8 := by
  simp [shell, sweep_formula]
  grind

/-- A 27-symbol alphabet can cover at most 27 positions with one symbol per position. -/
theorem alphabet_capacity (positions : Nat) (f : Fin 27 → Fin positions)
    (covers : ∀ y, ∃ x, f x = y) : positions ≤ 27 := by
  have h : (List.finRange positions) ⊆ (List.finRange 27).map f := by
    intro y _
    obtain ⟨x, hx⟩ := covers y
    exact List.mem_map.mpr ⟨x, List.mem_finRange x, hx⟩
  simpa using (List.nodup_finRange positions).length_le_of_subset h

/-- Side 5 in the unqualified alphabet-to-lattice statement is a counterexample. -/
theorem no_single_symbol_cover_side_five (f : Fin 27 → Fin 125) :
    ¬ (∀ y, ∃ x, f x = y) := by
  intro h
  have := alphabet_capacity 125 f h
  omega

def additiveLedger (parent : Nat) (children : List Nat) := parent + children.sum

theorem uniform_children (p c n : Nat) :
    additiveLedger p (List.replicate n c) = p+n*c := by
  simp [additiveLedger, List.sum_replicate_nat]

theorem nested_exposure_ledger (n m : Nat) (hn : 2 ≤ n) (hm : 2 ≤ m) :
    additiveLedger (Exposure.total n) (List.replicate (n^3) (Exposure.total m)) =
    54*n^2+n^3*(54*m^2) := by rw [uniform_children, Exposure.total_eq _ hn, Exposure.total_eq _ hm]

theorem branching_conventions :
    additiveLedger 486 (List.replicate 27 486) = 13608 ∧
    additiveLedger 486 (List.replicate 26 486) = 13122 := by decide

/-- A complete b-way tree has one root; each of its b subtrees has depth one lower. -/
def nodes (b : Nat) : Nat → Nat
  | 0 => 1
  | d+1 => 1+b*nodes b d

theorem full_tree_nodes (d : Nat) : 26 * nodes 27 d + 1 = 27 ^ (d+1) := by
  induction d with
  | zero => decide
  | succ d ih =>
    rw [Nat.pow_succ, ← ih, nodes]
    omega

/-- The outer-doorway convention retains a center at each internal branching node. -/
def centers : Nat → Nat
  | 0 => 0
  | d+1 => 1 + 26 * centers d

theorem retained_centers (d : Nat) : 25 * centers d + 1 = 26^d := by
  induction d with
  | zero => decide
  | succ d ih => rw [Nat.pow_succ, ← ih, centers]; omega

/-- One block in the experimental sum/details codec stores its first 26 values and total. -/
def restore (details : List Int) (total : Int) := details ++ [total-details.sum]

theorem block_roundtrip (details : List Int) (last : Int) :
    restore details (details ++ [last]).sum = details ++ [last] := by simp [restore]; omega

theorem sum_only_collision :
    let a : List Int := 1 :: 0 :: List.replicate 25 0
    let b : List Int := 0 :: 1 :: List.replicate 25 0
    a ≠ b ∧ a.sum = b.sum ∧ a.length = 27 ∧ b.length = 27 := by decide

def internal : Nat → Nat
  | 0 => 0
  | d+1 => 1 + 27 * internal d

/-- One root scalar plus 26 details per internal node equals the number of leaves. -/
theorem full_codec_slots (d : Nat) : 1 + 26 * internal d = 27^d := by
  induction d with
  | zero => decide
  | succ d ih =>
    rw [Nat.pow_succ, ← ih, internal]
    omega

end Livnium.Hierarchy

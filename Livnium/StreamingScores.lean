import Std

/-! lets_clean_it/livnium/benchmarks/trained-streaming/model.py:89–96,108–116.
For fixed logits, taking a block's top five before the next merge preserves
the global top-five score multiset. Integer scores represent ranks in the finite
set of distinct observed logits. Tied row IDs have no tie-breaking rule here. -/
namespace Livnium.StreamingScores

def above (t : Int) (xs : List Int) := xs.countP (fun x => decide (t ≤ x))
def descending (a b : Int) := decide (b ≤ a)
def best (k : Nat) (xs : List Int) := (xs.mergeSort descending).take k

private theorem count_take (t : Int) (xs : List Int) (k : Nat)
    (hs : xs.Pairwise (fun a b => b ≤ a)) :
    above t (xs.take k) = min k (above t xs) := by
  induction xs generalizing k with
  | nil => simp [above]
  | cons x xs ih =>
    obtain ⟨front,tail⟩ := List.pairwise_cons.mp hs
    cases k with
    | zero => simp [above]
    | succ k =>
      by_cases hit : t ≤ x
      · simp [above, hit] at ih ⊢
        have := ih k tail
        omega
      · have none : ∀ y ∈ xs, ¬ t ≤ y := by intro y hy; have := front y hy; omega
        have noneTaken : ∀ y ∈ xs.take k, ¬ t ≤ y :=
          fun y hy => none y (List.mem_of_mem_take hy)
        have z : above t xs = 0 := List.countP_eq_zero.mpr (by simpa using none)
        have zt : above t (xs.take k) = 0 := List.countP_eq_zero.mpr (by simpa using noneTaken)
        unfold above at z zt
        simp [above, hit, z, zt]

theorem best_above (t : Int) (xs : List Int) (k : Nat) :
    above t (best k xs) = min k (above t xs) := by
  have sorted : (xs.mergeSort descending).Pairwise (fun a b => b ≤ a) := by
    have h := List.pairwise_mergeSort (le := descending)
      (by intro a b c; simp [descending]; omega)
      (by intro a b; simp [descending]; omega) xs
    simpa [descending] using h
  rw [best, count_take t _ k sorted]
  have perm := List.mergeSort_perm xs descending
  exact congrArg (min k) (perm.countP_eq _)

def stream (k : Nat) (blocks : List (List Int)) : List Int :=
  blocks.foldl (fun retained chunk => best k (retained ++ best k chunk)) []

private theorem fold_above (k : Nat) (t : Int) (blocks : List (List Int)) (acc : List Int) :
    min k (above t (blocks.foldl (fun kept part => best k (kept ++ best k part)) acc)) =
    min k (above t acc + above t blocks.flatten) := by
  induction blocks generalizing acc with
  | nil => simp [above]
  | cons b bs ih =>
    simp only [List.foldl_cons, ih, best_above, List.flatten_cons]
    simp only [above, List.countP_append] at *
    have hb := best_above t b k
    unfold above at hb
    omega

/-- For every possible threshold, chunked top-k retains exactly as many
    scores at or above threshold as a single global top-k operation. -/
theorem streaming_top_scores (k : Nat) (t : Int) (blocks : List (List Int)) :
    above t (stream k blocks) = above t (best k blocks.flatten) := by
  rw [best_above]
  cases h : blocks.reverse with
  | nil =>
    have : blocks = [] := by simpa using congrArg List.reverse h
    simp [this, stream, above]
  | cons last rev =>
    have shape : blocks = rev.reverse ++ [last] := by simpa using congrArg List.reverse h
    have cap : above t (stream k blocks) ≤ k := by
      simp only [shape, stream, List.foldl_append, List.foldl_cons, List.foldl_nil, best_above]
      exact Nat.min_le_left ..
    have htotal := fold_above k t blocks []
    change min k (above t (stream k blocks)) = min k (0 + above t blocks.flatten) at htotal
    simpa only [Nat.min_eq_right cap, Nat.zero_add] using htotal

/-- Score-equivalent results can disagree about noun identities if six rows tie at rank five. -/
theorem tied_ids_underdetermined :
    let first : List Nat := [0,1,2,3,4]
    let second : List Nat := [0,1,2,3,5]
    first ≠ second ∧ first.map (fun _ => (0 : Int)) = second.map (fun _ => (0 : Int)) := by decide

end Livnium.StreamingScores

import Livnium.HistoricalGameRules

/-!
HIST-GAM-06. A lower bound for sorting the saved ten-symbol permutation under
the same arbitrary in-bounds swap operation as the original demo.
The proof works backwards from the sorted array, merging at most two label
classes per swap. Every label class must agree along the input permutation.
-/
namespace Livnium.SwapDistance

open Livnium.Games (valueAt)
open Livnium.HistoricalGameRules (savedSort swapValues)

abbrev Move := Fin 10 × Fin 10

def applyMoves (board : List Nat) : List Move → List Nat
  | [] => board
  | (i,j) :: rest => applyMoves (swapValues board i j) rest

private theorem lookup_swap (board : List Nat) (len : board.length = 10) (i j : Fin 10)
    (x : Nat) : valueAt (swapValues board i j) x =
      (if j.val = x then valueAt board i else if i.val = x then valueAt board j else valueAt board x) := by
  simp only [swapValues, valueAt, List.getElem?_set, List.length_set, len, i.isLt, j.isLt, ↓reduceIte]
  by_cases hj : j.val = x <;> by_cases hi : i.val = x <;> simp_all

private def merge (tag : Nat → Nat) (i j x : Nat) :=
  if tag x = tag j then tag i else tag x

private theorem certificates (moves : List Move) (board : List Nat) (len : board.length = 10)
    (solved : applyMoves board moves = List.range 10) :
    ∃ tags : Nat → Nat, ∃ survivors : List Nat, survivors.Nodup ∧ survivors ⊆ List.range 10 ∧
      (∀ x ∈ survivors, tags x = x) ∧ 10 ≤ survivors.length + moves.length ∧
      ∀ x < 10, tags (valueAt board x) = tags x := by
  induction moves generalizing board with
  | nil =>
    change board = List.range 10 at solved
    subst board
    refine ⟨id, List.range 10, List.nodup_range, fun _ hx => hx, by simp, by simp, ?_⟩
    intro x hx
    have bound : x < (List.range 10).length := by simpa using hx
    simp [valueAt, List.getElem?_eq_getElem bound]
  | cons pair moves ih =>
    obtain ⟨i,j⟩ := pair
    obtain ⟨tags,S,distinct,bounded,oldfixed,size,oldagreement⟩ :=
      ih (swapValues board i j) (by simp [swapValues,len]) solved
    let merged := merge tags i j
    refine ⟨merged, S.erase (tags j), List.Nodup.erase _ distinct,
      fun _ hx => bounded (List.mem_of_mem_erase hx), ?_, ?_, ?_⟩
    · intro x hx
      have notdiscarded : x ≠ tags j := by
        rintro rfl
        exact (distinct.not_mem_erase) hx
      simp [merged, merge, oldfixed _ (List.mem_of_mem_erase hx), notdiscarded]
    · have hl := List.le_length_erase (l := S) (a := tags j)
      simp only [List.length_cons]
      omega
    · have sameTag (x y : Nat) (h : tags x = tags y) : merged x = merged y := by
        simp [merged, merge, h]
      have ij : merged i = merged j := by simp [merged, merge]
      intro x hx
      have was (z : Fin 10) := oldagreement z z.isLt
      by_cases xj : j.val = x
      · subst x
        have hi := was i
        rw [lookup_swap board len] at hi
        by_cases eq : j.val = i.val
        · exact (sameTag _ _ (by simpa [eq] using hi)).trans (by simp [merged,merge,eq])
        · simp [eq] at hi
          exact (sameTag _ _ hi).trans ij
      · by_cases xi : i.val = x
        · subst x
          have hj := was j
          rw [lookup_swap board len] at hj
          simp at hj
          exact (sameTag _ _ hj).trans ij.symm
        · have h := oldagreement x hx
          rw [lookup_swap board len] at h
          simp [xi,xj] at h
          exact sameTag _ _ h

private theorem tag_constant (tag : Nat → Nat)
    (h : ∀ x < 10, tag (valueAt savedSort x) = tag x) :
    ∀ x ∈ List.range 10, tag x = tag 0 := by
  have h0 := h 0 (by decide); change tag 8 = tag 0 at h0
  have h8 := h 8 (by decide); change tag 2 = tag 8 at h8
  have h2 := h 2 (by decide); change tag 1 = tag 2 at h2
  have h1 := h 1 (by decide); change tag 3 = tag 1 at h1
  have h3 := h 3 (by decide); change tag 4 = tag 3 at h3
  have h4 := h 4 (by decide); change tag 7 = tag 4 at h4
  have h7 := h 7 (by decide); change tag 6 = tag 7 at h7
  have h6 := h 6 (by decide); change tag 9 = tag 6 at h6
  have h9 := h 9 (by decide); change tag 5 = tag 9 at h9
  intro x hx
  have hx := List.mem_range.mp hx
  have cases : x=0 ∨ x=1 ∨ x=2 ∨ x=3 ∨ x=4 ∨ x=5 ∨ x=6 ∨ x=7 ∨ x=8 ∨ x=9 := by omega
  grind

theorem at_least_nine (moves : List Move) (h : applyMoves savedSort moves = List.range 10) :
    9 ≤ moves.length := by
  obtain ⟨tag,S,distinct,limits,fixed,budget,agree⟩ := certificates moves savedSort rfl h
  have single : S ⊆ [tag 0] := by
    intro x hx
    have same := tag_constant tag agree x (limits hx)
    simpa [fixed _ hx] using same
  have bound := distinct.length_le_of_subset single
  simp at bound
  omega

def certificate : List Move := [(0,5),(1,2),(2,8),(3,8),(4,8),(5,9),(6,7),(7,8),(8,9)]

theorem nine_is_optimal :
    certificate.length = 9 ∧ applyMoves savedSort certificate = List.range 10 ∧
    ∀ moves : List Move, applyMoves savedSort moves = List.range 10 → 9 ≤ moves.length :=
  ⟨rfl, by decide +kernel, at_least_nine⟩

end Livnium.SwapDistance

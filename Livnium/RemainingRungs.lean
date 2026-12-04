import Std

namespace Livnium.RemainingRungs

/-- Recount of SNLI predictions on the same 9824 test rows for each fit.
The phased and standalone runners have different training sizes and solvers. -/
theorem ranking_depends_on_runner :
    5824 < 5955 ∧ 5955 < 6045 ∧ 5989 < 6102 ∧ 6102 < 6201 := by decide

/-- A mean pooling encoder maps every pair of empty in-vocabulary lists
to the same representation, for any choice of embedding coordinates. -/
def pooled (coordinate : Nat → Rat) (tokens : List Nat) : Rat :=
  if tokens.isEmpty then 0 else (tokens.map coordinate).sum / tokens.length

theorem empty_pool (coordinate : Nat → Rat) : pooled coordinate [] = 0 := by rfl

/-- The two nonempty inputs have the same count at every symbol index.
All character readouts in Rung 2 are functions of these normalized counts. -/
theorem ab_ba_counts (symbol : Nat) :
    [1, 2].count symbol = [2, 1].count symbol := by
  simp [List.count_cons]
  split <;> split <;> simp_all

theorem word_cell_collision :
    27^3 = 19683 ∧ 12550115273298876662 % 19683 = 12317 ∧
    3857533484082050561 % 19683 = 12317 := by decide

private def trainAlphabet : List Nat :=
  [10,32,33,34,37,38,39,40,41,44,45,46,47,48,49,50,51,52,53,54,55,56,57,59,
   65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,
   90,92,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,
   115,116,117,118,119,120,121,122]

private def testAlphabet : List Nat :=
  [10,32,33,34,39,44,45,46,47,48,49,50,51,52,53,54,56,57,58,65,66,67,68,69,
   70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,96,97,98,99,100,
   101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,
   120,121,122]

/-- The single byte contributed to the neural alphabet solely by the test split. -/
theorem test_only_colon :
    testAlphabet.filter (fun c => !trainAlphabet.contains c) = [58] := by decide

end Livnium.RemainingRungs

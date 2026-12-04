import Lean.Data.Json
import Livnium.ClassifierHistory

/-! Verify the 1,500-row comparison against the three kernel-checked label
columns and the example identities in the original SNLI development file.

  lake env lean --run checks/CheckClassifierRows.lean comparison.jsonl snli_1.0_dev.jsonl

Comparison rows are zero-based. Source line numbers are one-based.
-/
open Lean
open Livnium.ClassifierHistory

private structure ComparisonRow where
  row : Nat
  source_line : Nat
  pair_id : String
  gold : String
  historical : String
  current : String
  premise : String
  hypothesis : String
  deriving FromJson

private structure SourceExample where
  pairID : String
  gold_label : String
  sentence1 : String
  sentence2 : String
  deriving FromJson

private def parseLine {α : Type} [FromJson α] (line context : String) : IO α := do
  match Json.parse line >>= fromJson? with
  | .ok r => return r
  | .error e => throw (IO.userError s!"{context}: {e}")

private def labelName : Nat → Option String
  | 0 => some "entailment"
  | 1 => some "neutral"
  | 2 => some "contradiction"
  | _ => none

def main (args : List String) : IO Unit := do
  let [comparison, original] := args
    | throw (IO.userError "expected the comparison JSONL and original snli_1.0_dev.jsonl paths")
  let rows ← IO.FS.lines comparison
  let source ← IO.FS.lines original
  unless rows.size == 1500 do
    throw (IO.userError s!"expected 1500 comparison rows, found {rows.size}")
  let mut seen : Std.HashSet String := {}
  for i in [:rows.size] do
    let r : ComparisonRow ← parseLine rows[i]! s!"comparison row {i}"
    unless r.row == i do
      throw (IO.userError s!"comparison row {i} has row index {r.row}")
    if r.pair_id.isEmpty || seen.contains r.pair_id then
      throw (IO.userError s!"comparison row {i} has an empty or repeated pair ID: {r.pair_id}")
    seen := seen.insert r.pair_id
    unless 0 < r.source_line && r.source_line ≤ source.size do
      throw (IO.userError s!"comparison row {i} has invalid source line {r.source_line}")
    let ex : SourceExample ← parseLine source[r.source_line - 1]! s!"source line {r.source_line}"
    unless (r.pair_id, r.premise, r.hypothesis, r.gold) ==
           (ex.pairID, ex.sentence1, ex.sentence2, ex.gold_label) do
      throw (IO.userError s!"comparison row {i} differs from source line {r.source_line}")
    let expected := (labelName (labelAt gold i), labelName (labelAt oldFinal i),
                     labelName (labelAt newFinal i))
    unless (some r.gold, some r.historical, some r.current) == expected do
      throw (IO.userError s!"comparison row {i} ({r.pair_id}) disagrees with the label planes")
  IO.println s!"Verified {seen.size} distinct SNLI pairs, both sentences, source gold labels and all three proof columns."

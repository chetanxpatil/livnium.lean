import Livnium.HistoricalSearchData
import Std

/-! Finite SAT, CSP, signed Max-Cut and Ramsey checks for historical search records.
Fixture extraction and checked SHA-256s are in HistoricalSearchData. Edge order in
Ramsey is lexicographic on increasing pairs, as in the native validator. -/
namespace Livnium.HistoricalSearch
open Livnium.HistoricalSearchData
set_option maxRecDepth 10000
set_option maxHeartbeats 8000000

/-- The two masks store the positive and the negated variables occurring in a clause. -/
def clauseHolds (assigned : Nat) (literalMasks : Nat × Nat) : Bool :=
  (assigned &&& literalMasks.1) != 0 || (assigned &&& literalMasks.2) != literalMasks.2

def satScore (row : Nat × List (Nat × Nat)) : Nat × Nat :=
  ((row.2.filter (clauseHolds row.1)).length, row.2.length)

theorem saved_sat_scores :
    sat.map satScore = [(3,3),(26,30),(34,40),(47,50),(91,100),(51,60),(67,80),
      (107,120),(128,150),(82,90)] := by decide +kernel

/-- Q1 and Q2 may not occupy the same row or diagonally attacking squares.
The stored row offsets are separate from each assignment's column values. -/
def cspScore (row : Csp) : Nat × Nat :=
  let value := fun (i : Nat) => row.assignment[i]?.getD 0
  let groups := row.distinctGroups.countP fun group => (group.map value).Nodup
  let diags := row.diagonals.countP fun (a,b,k) =>
    (value a - value b) + (value b - value a) != k
  (groups + diags, row.distinctGroups.length + row.diagonals.length)

theorem saved_csp_scores :
    csp.map cspScore = [(2,3),(6,7),(5,11),(14,16),(27,29),(1,12)] := by decide +kernel

/-- A two-color triangle would require three pairwise distinct Booleans. -/
theorem two_color_triangle_impossible (a b c : Bool) : ¬(a ≠ b ∧ b ≠ c ∧ c ≠ a) := by
  cases a <;> cases b <;> cases c <;> decide

/-- Initial weights have the form 10i, read as an index modulo domain size. -/
def decodeIndex (domainSize candidate : Nat) := (10*candidate)%domainSize

theorem domain_five_erases_choice (i : Nat) : decodeIndex 5 i = 0 := by
  simp [decodeIndex, Nat.mul_mod]

theorem domain_four_erases_two_values :
    (List.range 4).map (decodeIndex 4) = [0,2,0,2] := by decide

/-- The original candidate argument does not enter the source's decoding loop. -/
def readShared (keys : List Nat) (cells : Nat → Nat) (_basin : List Nat) := keys.map cells

theorem basin_identity_disappears (keys a b : List Nat) (cells : Nat → Nat) :
    readShared keys cells a = readShared keys cells b := rfl

/-- Two candidate IDs both read the last value stored at key zero. -/
theorem overwritten_candidate :
    readShared [0] (fun _ => 1) [0] = [1] ∧
    readShared [0] (fun _ => 1) [1] = [1] ∧ [0] ≠ ([1] : List Nat) := by decide

/-- Read each 21-bit edge exactly once; a crossing negative edge adds -1. -/
def cutBlock (partition : Nat) : Nat → Nat → Nat × Int
  | 0, _ => (0,0)
  | k+1, bits =>
    let tail := cutBlock partition k (bits >>> 21)
    let i := bits &&& 1023
    let j := (bits >>> 10) &&& 1023
    if partition.testBit i == partition.testBit j then tail
    else (tail.1+1, tail.2 + if bits.testBit 20 then -1 else 1)

def cutScore (g : Graph) (side : Nat) : Nat × Int :=
  g.blocks.foldl (fun (a,b) (k,bits) =>
    let ⟨num,weight⟩ := cutBlock side k bits
    (a+num,b+weight)) (0,0)

theorem signed_cut_recounts :
    signedGraphs.map (fun g => (cutScore g g.solverSide, cutScore g g.greedySide)) =
    [((282,18),(1294,28)), ((238,6),(1374,8)), ((256,12),(1332,18))] := by decide +kernel

def cycleCut (mask : Nat) :=
  (List.range 4).countP fun i => mask.testBit i != mask.testBit ((i+1)%4)

theorem all_four_cycle_cuts :
    (List.range 16).map cycleCut = [0,2,2,2,2,4,2,2,2,2,4,2,2,2,2,0] := by decide

def subsets {α : Type} : Nat → List α → List (List α)
  | 0, _ => [[]]
  | _+1, [] => []
  | k+1, x::xs => (subsets k xs).map (x::·) ++ subsets (k+1) xs

def edgeIndices (n : Nat) (vs : List Nat) : List Nat :=
  (subsets 2 vs).map fun xs =>
    let a := xs[0]?.getD 0
    let b := xs[1]?.getD 0
    a*(2*n-a-1)/2 + b-a-1

def mono (n mask : Nat) (color : Bool) (vs : List Nat) : Bool :=
  (edgeIndices n vs).all fun i => mask.testBit i == color

def cliqueCount (n k mask : Nat) (color : Bool) :=
  ((subsets k (List.range n)).filter (mono n mask color)).length

theorem archived_k17_has_violations :
    cliqueCount 17 4 checkpointBits false = 7 ∧ cliqueCount 17 4 checkpointBits true = 14 ∧
    mono 17 checkpointBits false [0,7,12,13] ∧ mono 17 checkpointBits true [0,6,9,16] := by
  decide +kernel

/-- Multiplying complete binary colors by their integer weights gives zero
fractional part in every summand in RamseyGraph.to_coordinates. -/
def coordNumerator (axis : Nat) (colors : List Bool) :=
  (colors.zipIdx.map fun (c,i) => (c.toNat * ((i+1)*(axis+1))) % 1).sum

theorem every_coordinate_collapses (axis : Nat) (colors : List Bool) :
    coordNumerator axis colors = 0 := by
  unfold coordNumerator
  generalize colors.zipIdx = xs
  induction xs with
  | nil => rfl
  | cons hd tl ih =>
    obtain ⟨c,i⟩ := hd
    simp only [List.map_cons, List.sum_cons, Nat.mod_one, Nat.zero_add]
    simpa only [Nat.mod_one] using ih

def validTriangleColoring (n mask : Nat) : Bool :=
  (subsets 3 (List.range n)).all fun vs => !(mono n mask false vs || mono n mask true vs)

def cycleMask : Nat := 1+8+16+128+512

theorem same_coordinates_opposite_validity :
    validTriangleColoring 5 0 = false ∧ validTriangleColoring 5 cycleMask = true ∧
    ∀ axis, coordNumerator axis ((List.range 10).map (fun _ => false)) =
      coordNumerator axis ((List.range 10).map (cycleMask.testBit ·)) := by
  refine ⟨by decide, by decide, ?_⟩
  intro axis
  simp [every_coordinate_collapses]

theorem exhaustive_five_vertex_oracle :
    ((List.range 1024).filter (validTriangleColoring 5)).length = 12 := by decide +kernel

end Livnium.HistoricalSearch

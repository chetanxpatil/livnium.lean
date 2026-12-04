import Livnium.Games
import Livnium.Rule30

/-! Replays of historical game, local-prediction, and toy round-trip claims.
See HISTORICAL.md for the input paths, native comparisons and exact witnesses. -/
namespace Livnium.HistoricalGameRules
set_option maxRecDepth 10000
set_option maxHeartbeats 8000000

open Livnium.Games

def standardSudoku := (List.range 81).map fun i => ((i/9)*3+(i/9)/3+i%9)%9+1
def swapDigits (d : Nat) := if d=1 then 2 else if d=2 then 1 else d
def puzzle := ((standardSudoku.set 0 0).set 1 0).set 27 0
def otherPuzzle := puzzle.map swapDigits

/-- Row, column and box digit-presence tests at (0,0), in source order. -/
def localInput (g : List Nat) : List Bool :=
  ([axis, axis.map (·*9), axis.map (fun i => (i/3)*9 + i%3)] : List (List Nat)).flatMap
    fun cells => digits.map fun d => cells.any fun i => valueAt g i == d

def fillHoles (p : List Nat) (a b c : Nat) :=
  ((p.set 0 a).set 1 b).set 27 c

def completions (p : List Nat) : List (Nat × Nat × Nat) :=
  digits.flatMap fun a => digits.flatMap fun b => digits.filterMap fun c =>
    if validSolution (fillHoles p a b c) then some (a,b,c) else none

theorem same_input_unique_sudoku_targets :
    ((List.range 81).filter fun i => valueAt puzzle i == 0) = [0,1,27] ∧
    ((List.range 81).filter fun i => valueAt otherPuzzle i == 0) = [0,1,27] ∧
    localInput puzzle = localInput otherPuzzle ∧
    completions puzzle = [(1,2,2)] ∧ completions otherPuzzle = [(2,1,1)] := by decide +kernel

theorem local_predictor_misses_one (predict : List Bool → Nat) :
    ¬ (predict (localInput puzzle) = 1 ∧ predict (localInput otherPuzzle) = 2) := by
  have h := same_input_unique_sudoku_targets.2.2.1
  rw [h]
  omega

/-- Different legal moves from one board have opposite signs of progress, as
scored by the archived Manhattan-distance history. -/
def beforeSlide : Tiles := [1,2,3,4,5,6,7,0,8]
def awaySlide : Tiles := [1,2,3,4,0,6,7,5,8]
def manhattanTotal (s : Tiles) := (tileFeature s).sum

theorem state_key_ambiguous_credit :
    goal ∈ nextBoards beforeSlide ∧ awaySlide ∈ nextBoards beforeSlide ∧
    manhattanTotal goal = 0 ∧ manhattanTotal beforeSlide = 1 ∧ manhattanTotal awaySlide = 2 := by
  decide

theorem move_credit_needs_more_than_start (prefer : Tiles → Bool)
    (claim : ∀ s t, t ∈ nextBoards s → (prefer s = true ↔ manhattanTotal t < manhattanTotal s)) :
    False := by
  obtain ⟨yes,no,hg,hs,ha⟩ := state_key_ambiguous_credit
  have h := (claim beforeSlide goal yes).2 (by omega)
  have h' := (claim beforeSlide awaySlide no).1 h
  omega

def savedSlide : Tiles := [2,5,0,1,6,3,4,7,8]
theorem saved_shortest_path_eight :
    reachesWithin goal 7 savedSlide = false ∧ reachesWithin goal 8 savedSlide = true := by
  decide +kernel

def savedSort : List Nat := [8,3,1,4,7,0,9,6,2,5]
def swapValues (v : List Nat) (i j : Nat) := (v.set i (valueAt v j)).set j (valueAt v i)
def place (v : List Nat) (i : Nat) := swapValues v i (v.idxOf i)

/-- Nine direct swaps sort the archived ten-element permutation. -/
theorem nine_direct_swaps :
    ((List.range 9).foldl place savedSort) = List.range 10 ∧
    (List.range 10).map (fun n => Nat.rec 0 (fun _ pos => valueAt savedSort pos) n)
      = [0,8,2,1,3,4,7,6,9,5] := by decide +kernel

/-- Entries are the per-game outcomes of the paired seed-42 policy comparison.
X=2, draw=1, O=0. Read native_games.py for the trajectory and seed protocol. -/
def winsDrawLoss (scores : List Nat) := (scores.count 2,scores.count 1,scores.count 0)


def outcomeSeries (packed : Nat) := (List.range 64).map fun i => (packed >>> (2*i)) &&& 3

theorem paired_random_opponent_recount :
    winsDrawLoss (outcomeSeries 0x88aaa8aaa8aa2aaa2aaaaa8a9a844a0a) = (49,3,12) ∧
    winsDrawLoss (outcomeSeries 0x6a80a85a2992a84928a6800a58a2060a) = (32,11,21) ∧
    (outcomeSeries 0x88aaa8aaa8aa2aaa2aaaaa8a9a844a0a)[5]? = some 2 ∧ (outcomeSeries 0x6a80a85a2992a84928a6800a58a2060a)[5]? = some 1 := by
  decide +kernel

open Livnium.Rule30 in
def gramHistogram (k : Nat) (row : Row) : List Nat :=
  let codes := (List.range row.length).map fun i => (List.range k).foldl (fun code j =>
    2*code + (row[(i+j)%row.length]?.getD false).toNat) 0
  (List.range (2^k)).map fun code => codes.count code

def bits (s : String) := s.toList.map fun c => c == '1'

open Livnium.Rule30 in
theorem fourgram_collision :
    gramHistogram 4 (bits "00010011") = gramHistogram 4 (bits "00011001") ∧
    step table (bits "00010011") = bits "10111110" ∧
    step table (bits "00011001") = bits "10110111" ∧
    (gramHistogram 4 (bits "10111110"))[15]? = some 2 ∧
    (gramHistogram 4 (bits "10110111"))[15]? = some 1 := by decide +kernel

open Livnium.Rule30 in
theorem sixgram_collision :
    gramHistogram 6 (bits "00001000101") = gramHistogram 6 (bits "00001010001") ∧
    (gramHistogram 6 (step table (bits "00001000101")))[39]? = some 1 ∧
    (gramHistogram 6 (step table (bits "00001010001")))[39]? = some 0 := by decide +kernel

open Livnium.Rule30 in
theorem no_projected_fourgram_rollout {α : Type} (project : List Nat → α) (readout : α → Nat) :
    ¬ ∀ r, readout (project (gramHistogram 4 r)) =
      ((gramHistogram 4 (step table r))[15]?).getD 0 := by
  intro h
  have a := h (bits "00010011")
  have b := h (bits "00011001")
  obtain ⟨same,sa,sb,ha,hb⟩ := fourgram_collision
  rw [same,sa,ha] at a
  rw [sb,hb] at b
  simp only [Option.getD_some] at a b
  omega

/-- mix_columns_inv in the historical toy calls mix_columns a second time.
These are its four in-place xor assignments, including the updated first byte. -/
def mix (s : UInt8 × UInt8 × UInt8 × UInt8) :=
  let (a,b,c,d) := s
  (a ^^^ b, b ^^^ c, c ^^^ d, d ^^^ (a ^^^ b))

theorem toy_mixing_fails_inverse :
    mix (1,0,0,0) = (1,0,0,1) ∧ mix (mix (1,0,0,0)) = (1,0,1,0) ∧
    mix (mix (1,0,0,0)) ≠ (1,0,0,0) := by decide

end Livnium.HistoricalGameRules

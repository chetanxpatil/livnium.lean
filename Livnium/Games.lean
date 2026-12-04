import Std

/-!
Archived Sudoku and game rules. Source references and the native comparison
are in the accompanying findings. Sudoku witnesses use row-major cell order.
-/
namespace Livnium.Games

/- HIST-SUD-05: the saved policy-RL example with 40 givens. -/
def clues : List Nat := [
  0,9,3,6,0,0,4,0,0, 0,4,0,0,0,9,0,0,0, 0,1,8,3,4,2,7,0,0,
  9,3,7,0,0,6,0,2,4, 1,8,4,0,0,7,0,3,0, 6,5,2,0,3,8,0,7,0,
  3,0,0,8,0,0,5,6,0, 8,0,0,0,0,3,2,0,0, 4,0,0,2,0,0,1,0,3]

def generatorSolution : List Nat := [
  7,9,3,6,8,1,4,5,2, 2,4,6,7,5,9,3,1,8, 5,1,8,3,4,2,7,9,6,
  9,3,7,5,1,6,8,2,4, 1,8,4,9,2,7,6,3,5, 6,5,2,4,3,8,9,7,1,
  3,2,1,8,9,4,5,6,7, 8,7,5,1,6,3,2,4,9, 4,6,9,2,7,5,1,8,3]

def otherSolution : List Nat := [
  2,9,3,6,7,1,4,5,8, 7,4,6,5,8,9,3,1,2, 5,1,8,3,4,2,7,9,6,
  9,3,7,1,5,6,8,2,4, 1,8,4,9,2,7,6,3,5, 6,5,2,4,3,8,9,7,1,
  3,2,1,8,9,4,5,6,7, 8,6,5,7,1,3,2,4,9, 4,7,9,2,6,5,1,8,3]

def valueAt (g : List Nat) (i : Nat) := g[i]?.getD 0
def axis := List.range 9
def digits := axis.map (·+1)
def unitValid (v : List Nat) : Bool := decide (v.Perm digits)

def validSolution (g : List Nat) : Bool :=
  g.length == 81 && axis.all fun a =>
    unitValid (axis.map fun j => valueAt g (a*9+j)) &&
    unitValid (axis.map fun i => valueAt g (i*9+a)) &&
    unitValid (axis.map fun j => valueAt g ((3*(a/3)+j/3)*9+3*(a%3)+j%3))

def retainsClues (g : List Nat) : Bool :=
  (List.range 81).all fun i => valueAt clues i == 0 || valueAt clues i == valueAt g i

theorem same_puzzle_two_solutions :
    clues.length = 81 ∧ clues.count 0 = 41 ∧
    validSolution generatorSolution = true ∧ retainsClues generatorSolution = true ∧
    validSolution otherSolution = true ∧ retainsClues otherSolution = true ∧
    generatorSolution ≠ otherSolution := by decide

/-- HIST-SUD-03. A complete search may try the legal candidate list in any
permutation. Its existential success condition is invariant under that reorder. -/
theorem ordering_preserves_feasible_branch {naive learned : List Nat} (order : naive.Perm learned)
    (canComplete : Nat → Prop) :
    (∃ digit ∈ naive, canComplete digit) ↔ (∃ digit ∈ learned, canComplete digit) := by
  constructor
  · rintro ⟨d,m,h⟩; exact ⟨d, order.mem_iff.mp m,h⟩
  · rintro ⟨d,m,h⟩; exact ⟨d, order.mem_iff.mpr m,h⟩

abbrev Board := Nat → Nat
abbrev Action := Nat × Nat

/-- HIST-SUD-02. The pure rollout commits its chosen digit only to an empty cell. -/
def commit (g : Board) (move : Action) : Board :=
  fun i => if i = move.1 ∧ g i = 0 then move.2 else g i

theorem filled_cell_persists (g : Board) (moves : List Action) (i : Nat) (h : g i ≠ 0) :
    moves.foldl commit g i = g i := by
  induction moves generalizing g with
  | nil => rfl
  | cons step rest ih =>
    have retained : commit g step i = g i := by simp [commit,h]
    exact (ih _ (by rwa [retained])).trans retained

theorem first_wrong_survives (g solution : Board) (i : Nat) (moves : List Action)
    (filled : g i ≠ 0) (wrong : g i ≠ solution i) : moves.foldl commit g ≠ solution := by
  intro eq
  exact wrong ((filled_cell_persists g moves i filled).symm.trans (congrFun eq i))

/-- HIST-SUD-04. The RL environment checks a proposed digit against its stored
solution. The elapsed step counter is separate from the board seen by the policy. -/
def envStep (givens target g : Board) (move : Action) : Board :=
  if givens move.1 ≠ 0 ∨ g move.1 ≠ 0 ∨ move.2 ≠ target move.1 then g else commit g move

def greedyBoards (policy : Board → Action) (givens target : Board) : Nat → Board → Board
  | 0, g => g
  | n+1, g => greedyBoards policy givens target n (envStep givens target g (policy g))

theorem rejected_repeats (policy : Board → Action) (givens target g : Board)
    (rejected : envStep givens target g (policy g) = g) (budget : Nat) :
    greedyBoards policy givens target budget g = g := by
  induction budget <;> simp [greedyBoards, *]

/-- The digit 2 at the very first cell belongs to the valid alternate solution
but is rejected by the source environment, which expects 7. -/
theorem valid_alternative_rejected :
    valueAt clues 0 = 0 ∧ valueAt otherSolution 0 = 2 ∧ valueAt generatorSolution 0 = 7 ∧
    envStep (valueAt clues) (valueAt generatorSolution) (valueAt clues) (0,2) = valueAt clues := by
  refine ⟨rfl,rfl,rfl,?_⟩
  rfl

/- HIST-GAM-05: 3×3 tile representation. Zero is the blank. Integer features
are four times the source's normalized Manhattan distance in each board slot. -/
abbrev Tiles := List Nat
def goal : Tiles := [1,2,3,4,5,6,7,8,0]
def absDiff (a b : Nat) := (a-b)+(b-a)
def manhattan (i j : Nat) := absDiff (i/3) (j/3) + absDiff (i%3) (j%3)
def tileFeature (g : Tiles) :=
  axis.map fun i =>
    let tile := valueAt g i
    if tile = 0 then 0 else manhattan i (tile-1)

def nextBoards (g : Tiles) :=
  let blank := g.idxOf 0
  (axis.filter fun i => manhattan i blank == 1).map fun i =>
    (g.set blank (valueAt g i)).set i 0

def reachesWithin (target : Tiles) : Nat → Tiles → Bool
  | 0, board => board == target
  | fuel+1, board => board == target || (nextBoards board).any (reachesWithin target fuel)

def fiveAway : Tiles := [1,5,2,4,3,0,7,8,6]
def sevenAway : Tiles := [1,5,2,4,3,6,7,0,8]

theorem feature_loses_optimal_distance :
    fiveAway ≠ sevenAway ∧ tileFeature fiveAway = [0,1,1,0,2,0,0,0,1] ∧
    tileFeature sevenAway = tileFeature fiveAway ∧
    reachesWithin goal 4 fiveAway = false ∧ reachesWithin goal 5 fiveAway = true ∧
    reachesWithin goal 6 sevenAway = false ∧ reachesWithin goal 7 sevenAway = true := by decide

/- HIST-GAM-01: the archive's SwapSymbol coordinate map exchanges two slots. -/
def swapAt {α : Type} [DecidableEq α] (a b p : α) : α :=
  if p = a then b else if p = b then a else p

theorem swap_involution {α : Type} [DecidableEq α] (a b p : α) :
    swapAt a b (swapAt a b p) = p := by
  by_cases ha : p = a <;> by_cases hb : p = b <;> by_cases same : a = b <;> simp_all [swapAt]

def transportedSlot {α : Type} [DecidableEq α] : List (α × α) → α → α
  | [], p => p
  | (a,b)::rest, p => transportedSlot rest (swapAt a b p)

def reverseTransport {α : Type} [DecidableEq α] : List (α × α) → α → α
  | [], p => p
  | (a,b)::rest, p => swapAt a b (reverseTransport rest p)

theorem undo_symbol_transport {α : Type} [DecidableEq α] (moves : List (α × α)) (p : α) :
    reverseTransport moves (transportedSlot moves p) = p ∧
    transportedSlot moves (reverseTransport moves p) = p := by
  induction moves generalizing p with
  | nil => exact ⟨rfl,rfl⟩
  | cons m rest ih =>
    rcases m with ⟨a,b⟩
    constructor
    · simp only [reverseTransport, transportedSlot, (ih _).1, swap_involution]
    · simp only [reverseTransport, transportedSlot, swap_involution, (ih _).2]

/- HIST-GAM-02: rank legal moves by check first, then fewer legal replies. -/
structure ReplyInfo where
  check : Bool
  replies : Nat

def mate (a : ReplyInfo) := a.check = true ∧ a.replies = 0
def noWorse (a b : ReplyInfo) :=
  (b.check = true → a.check = true) ∧ (a.check = b.check → a.replies ≤ b.replies)

/-- This baseline necessarily selects a mate whenever one is available.
The legal-move and check flags come from the chess rules engine. -/
theorem best_reply_rank_finds_mate (options : List ReplyInfo) (winner : ReplyInfo)
    (top : ∀ candidate ∈ options, noWorse winner candidate)
    (existsMate : ∃ m ∈ options, mate m) : mate winner := by
  obtain ⟨m,inList,checks,noReply⟩ := existsMate
  obtain ⟨priority,fewest⟩ := top m inList
  have inCheck := priority checks
  exact ⟨inCheck, Nat.eq_zero_of_le_zero (by simpa [noReply] using fewest (inCheck.trans checks.symm))⟩

end Livnium.Games

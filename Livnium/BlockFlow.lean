import Std

/-!
Source: `core/learn/rule30/PHASE1/docs/DEBRUIJN_STATUS.md` and
`core/learn/rule30/PHASE1/code/verify_invariants_are_flow.py` in ALL LIVNIUM.
In the de Bruijn graph a triple (a,b,c) goes from (a,b) to (b,c).
Counting windows from the first bit includes the same cyclic windows as centering
them at successive cells, with a shift of the starting index.
-/
namespace Livnium.BlockFlow

abbrev Pair := Bool × Bool
abbrev Triple := Bool × Bool × Bool

def walk (a b : Bool) : List Bool → List Triple
  | [] => []
  | c :: cs => (a,b,c) :: walk b c cs

def finish (a b : Bool) : List Bool → Pair
  | [] => (a,b)
  | c :: cs => finish b c cs

def cyclicWindows : List Bool → List Triple
  | [] => []
  | [a] => [(a,a,a)]
  | a :: b :: cs => walk a b (cs ++ [a,b])

def incoming (v : Pair) (ws : List Triple) :=
  (ws.map fun w => (w.2.1, w.2.2)).count v

def outgoing (v : Pair) (ws : List Triple) :=
  (ws.map fun w => (w.1, w.2.1)).count v

private def mark (v p : Pair) : Nat := if p == v then 1 else 0

private theorem walk_balance (v : Pair) (a b : Bool) (s : List Bool) :
    incoming v (walk a b s) + mark v (a,b) =
      outgoing v (walk a b s) + mark v (finish a b s) := by
  induction s generalizing a b with
  | nil => simp [walk, incoming, outgoing, finish]
  | cons c cs ih =>
    simpa [walk, finish, incoming, outgoing, mark, List.count_cons, Nat.add_assoc,
      Nat.add_left_comm, Nat.add_comm] using congrArg (· + mark v (a,b)) (ih b c)

private theorem finish_closed (x y a b : Bool) (s : List Bool) :
    finish x y (s ++ [a,b]) = (a,b) := by
  induction s generalizing x y with
  | nil => rfl
  | cons c cs ih => exact ih y c

/-- In every cyclic bit row, including widths zero and one, every two-bit vertex
has equal incoming and outgoing triple counts. -/
theorem every_row_balances (v : Pair) (row : List Bool) :
    incoming v (cyclicWindows row) = outgoing v (cyclicWindows row) := by
  rcases row with _ | ⟨a, _ | ⟨b, cs⟩⟩
  · rfl
  · rfl
  · have h := walk_balance v a b (cs ++ [a,b])
    rw [finish_closed] at h
    exact Nat.add_right_cancel h

/-- The two loops 000 and 111 balance at every vertex, but no width-two binary
ring gives those windows, in either starting order. -/
theorem balanced_disconnected_pair :
    (∀ v, incoming v [(false,false,false),(true,true,true)] =
      outgoing v [(false,false,false),(true,true,true)]) ∧
    (∀ a b : Bool, ¬ (cyclicWindows [a,b]).Perm [(false,false,false),(true,true,true)]) := by
  constructor
  · intro v
    rfl
  · intro a b h
    have h₀ := h.count_eq (a,b,a)
    cases a <;> cases b <;> simp [cyclicWindows, walk] at h₀

end Livnium.BlockFlow

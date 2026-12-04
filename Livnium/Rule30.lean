import Std

/-!
# Rule 30 on cyclic rows

The table and periodic boundary rule come from
`test/lab/livnium/packages/livnium_core/src/livnium_core/emergence/rule30.py:25–35,48–68`.
The algebraic normal form and the two witness rows are recorded in
`Livnium-Project/docs/RULE30_RESEARCH_CHECK.md:45–78,90–104`.
The next population calculation is checked numerically in
`Livnium-Project/benchmarks/rule30/check_research.py:104–125`.
Paths are relative to ALL LIVNIUM.
-/
namespace Livnium.Rule30

abbrev Window := Bool × Bool × Bool
abbrev Row := List Bool

def table : Window → Bool
  | (false, false, true) | (false, true, false) |
    (false, true, true) | (true, false, false) => true
  | _ => false

def extracted (w : Window) : Bool :=
  let (l, c, r) := w
  r ^^ c ^^ (c && r) ^^ l

theorem extracted_eq_table : extracted = table := by
  funext ⟨l, c, r⟩
  cases l <;> cases c <;> cases r <;> rfl

theorem table_as_xor_or (l c r : Bool) : table (l,c,r) = (l ^^ (c || r)) := by
  cases l <;> cases c <;> cases r <;> rfl

/-- Center one three-bit window at each cell, with indices wrapping around. -/
def windows (row : Row) : List Window :=
  let n := row.length
  let bit := fun (i : Nat) => row[i % n]?.getD false
  (List.range n).map fun i => (bit (i + n - 1), bit i, bit (i + 1))

def step (rule : Window → Bool) (row : Row) : Row := (windows row).map rule

def evolve (rule : Window → Bool) : Nat → Row → Row
  | 0, row => row
  | n + 1, row => evolve rule n (step rule row)

/-- Any number of synchronous steps, any finite width and any starting row. -/
theorem rollouts_agree (n : Nat) (row : Row) :
    evolve extracted n row = evolve table n row := by rw [extracted_eq_table]

/-- Lexicographic order 000, 001, ..., 111, as in the project's count routine. -/
def histogram (row : Row) : List Nat :=
  let ws := windows row
  [ws.count (false,false,false), ws.count (false,false,true),
   ws.count (false,true,false),  ws.count (false,true,true),
   ws.count (true,false,false),  ws.count (true,false,true),
   ws.count (true,true,false),   ws.count (true,true,true)]

private theorem output_count (ws : List Window) :
    (ws.map table).count true =
      ws.count (false,false,true) + ws.count (false,true,false) +
      ws.count (false,true,true) + ws.count (true,false,false) := by
  induction ws with
  | nil => rfl
  | cons w tail ih =>
    obtain ⟨l,c,r⟩ := w
    cases l <;> cases c <;> cases r <;>
      simp [table] at * <;> omega

/-- Next-step population is exactly determined by four current counts. -/
theorem next_population (row : Row) :
    (step table row).count true =
      (histogram row)[1]! + (histogram row)[2]! +
      (histogram row)[3]! + (histogram row)[4]! := by
  exact output_count (windows row)

def rowA : Row := [false,false,true,false,true,true]
def rowB : Row := [false,false,true,true,false,true]

theorem collision :
    histogram rowA = [0,1,1,1,1,1,1,0] ∧ histogram rowB = histogram rowA ∧
    histogram (step table rowA) = [0,0,1,1,0,2,1,1] ∧
    histogram (step table rowB) = [0,1,0,1,1,0,1,2] := by decide +kernel

/-- No deterministic function of just the eight counts predicts all eight next counts. -/
theorem no_histogram_forecaster :
    ¬ ∃ f : List Nat → List Nat, ∀ row, f (histogram row) = histogram (step table row) := by
  intro ⟨f, hf⟩
  have equalNext : histogram (step table rowB) = histogram (step table rowA) := by
    rw [← hf rowB, collision.2.1, hf rowA]
  rw [collision.2.2.2, collision.2.2.1] at equalNext
  contradiction

end Livnium.Rule30

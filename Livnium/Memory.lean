import Std

/-!
Hard observer operations in research/native-pile/livnium_native/geometry.py:28–69,
the flattened two-level address and distinct-address swap in pile.py:70–74,128–145,
and the alphabet assignment and conservation-only test in
research/nova-memory/core/lattice.py:17,88–114 and conservation.py:24–30.
The coordinate codes 0,1,2 stand for -1,0,+1 in the native-pile implementation.
-/
namespace Livnium.Memory

abbrev Axis := Fin 3
abbrev Cell := Axis × Axis × Axis
abbrev Action := Fin 8

def step (a : Action) (c : Cell) : Cell :=
  let (x, y, z) := c
  match a with
  | 0 => (x+1,y,z) | 1 => (x+2,y,z)
  | 2 => (x,y+1,z) | 3 => (x,y+2,z)
  | 4 => (x,y,z+1) | 5 => (x,y,z+2)
  | 6 => (x,2-z,y) | 7 => (x,z,2-y)

def undo : Action → Action
  | 0 => 1 | 1 => 0 | 2 => 3 | 3 => 2
  | 4 => 5 | 5 => 4 | 6 => 7 | 7 => 6

theorem step_inverse (a : Action) (c : Cell) : step (undo a) (step a c) = c := by
  obtain ⟨x,y,z⟩ := c
  revert a x y z
  decide

def run (c : Cell) : List Action → Cell
  | [] => c
  | a :: more => run (step a c) more

private theorem run_append (c : Cell) (xs ys : List Action) :
    run c (xs ++ ys) = run (run c xs) ys := by
  induction xs generalizing c with
  | nil => rfl
  | cons a xs ih => simp only [List.cons_append, run, ih]

theorem undo_path (c : Cell) (path : List Action) :
    run (run c path) (path.reverse.map undo) = c := by
  induction path generalizing c with
  | nil => rfl
  | cons a xs ih =>
    simp only [List.reverse_cons, List.map_append, List.map_cons, List.map_nil,
      run_append, run, ih, step_inverse]

def align (start finish : Axis) (forward backward : Action) : List Action :=
  if start = finish then [] else if start+1 = finish then [forward] else [backward]

def route (c d : Cell) : List Action :=
  align c.1 d.1 0 1 ++ align c.2.1 d.2.1 2 3 ++ align c.2.2 d.2.2 4 5

set_option maxRecDepth 4096 in
theorem any_cell_reachable (c d : Cell) : run c (route c d) = d := by
  obtain ⟨x,y,z⟩ := c
  obtain ⟨u,v,w⟩ := d
  revert x y z u v w
  decide

theorem path_order_matters :
    run (1,1,1) [2,6] = (1,1,2) ∧ run (1,1,1) [6,2] = (1,2,1) := by decide

def flatten (macroId microId : Fin 27) : Fin 729 :=
  ⟨macroId.val * 27 + microId.val, by have := macroId.isLt; have := microId.isLt; omega⟩

theorem recover_address (macroId microId : Fin 27) :
    (flatten macroId microId).val / 27 = macroId.val ∧
    (flatten macroId microId).val % 27 = microId.val := by
  have := microId.isLt
  simp only [flatten]
  omega

/-- An accepted single swap has two distinct addresses. Each lookup reads the
corresponding old cell. The same reindexing applies to payload and rank buffers. -/
def swapAt (left right : Fin 729) (pile : Fin 729 → α) (i : Fin 729) : α :=
  if i = left then pile right else if i = right then pile left else pile i

theorem swap_twice (left right : Fin 729) (pile : Fin 729 → α) :
    swapAt left right (swapAt left right pile) = pile := by
  funext i
  by_cases h : left = right <;> by_cases hl : i = left <;> by_cases hr : i = right <;>
    simp_all [swapAt]

theorem swap_preserves_values (left right : Fin 729) (pile : Fin 729 → α) (v : α) :
    (∃ i, swapAt left right pile i = v) ↔ (∃ i, pile i = v) := by
  have forward (p : Fin 729 → α) :
      (∃ i, swapAt left right p i = v) → (∃ i, p i = v) := by
    rintro ⟨i, hi⟩
    unfold swapAt at hi
    split at hi
    · exact ⟨_, hi⟩
    · split at hi <;> exact ⟨_, hi⟩
  exact ⟨forward pile, fun h => forward _ (by simpa only [swap_twice] using h)⟩

/-- Nova's constructor walks x fastest, then y, then z. -/
def novaGlyph (x y z : Axis) : Char :=
  "abcdefghijklmnopqrstuvwxyz0".toList[9*z.val + 3*y.val + x.val]!

theorem nova_center_and_corner :
    novaGlyph 1 1 1 = 'n' ∧ novaGlyph 2 2 2 = '0' := by decide

/-- On an alphabet-labelled cube, a total-weight-only audit cannot detect a
change to a label. Here the write duplicates 'a' in the original 'b' cell. -/
def duplicateFirst (x y z : Axis) : Char :=
  if (x,y,z) = (1,0,0) then novaGlyph 0 0 0 else novaGlyph x y z

theorem label_loss_with_fixed_weights (weights : List Rat) :
    ((novaGlyph, weights) : (Axis → Axis → Axis → Char) × List Rat) ≠
      (duplicateFirst, weights) ∧
    (novaGlyph, weights).2.sum = (duplicateFirst, weights).2.sum ∧
    duplicateFirst 0 0 0 = duplicateFirst 1 0 0 := by
  refine ⟨?_, rfl, by decide⟩
  intro e
  have hc := congrArg (fun p : (Axis → Axis → Axis → Char) × List Rat => p.1 1 0 0) e
  exact (by decide : novaGlyph 1 0 0 ≠ duplicateFirst 1 0 0) hc

end Livnium.Memory

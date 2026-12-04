import Std

/-!
A full-tree model of the 27-way integer sum/details transform in
Livnium-Project/research/inward-space-check-2026-11-22/test_inward_space.py:143–170.
At each parent, the experiment retains the first 26 child totals and recovers
the last by subtraction. Index order in a node is the NumPy reshape order.
-/
namespace Livnium.SumTree

/-- Values live only at depth-zero leaves. -/
def Field : Nat → Type
  | 0 => Int
  | d+1 => Fin 27 → Field d

/-- At each internal node store 26 totals and the detail records of every child. -/
def Details : Nat → Type
  | 0 => Unit
  | d+1 => (Fin 26 → Int) × (Fin 27 → Details d)

def prefixSum (first : Fin 26 → Int) : Int := ((List.finRange 26).map first).sum

def pack : (d : Nat) → Field d → Int × Details d
  | 0, value => (value, ())
  | d+1, children =>
    let packed := fun i => pack d (children i)
    let first := fun i : Fin 26 => (packed i.castSucc).1
    (prefixSum first + (packed (Fin.last 26)).1, first, fun i => (packed i).2)

def unpack : (d : Nat) → Int × Details d → Field d
  | 0, (total, _) => total
  | d+1, (total, first, rest) => fun i =>
    let childTotal := if h : i.val < 26 then first ⟨i.val,h⟩ else total - prefixSum first
    unpack d (childTotal, rest i)

theorem full_tree_roundtrip (d : Nat) (leaves : Field d) :
    unpack d (pack d leaves) = leaves := by
  induction d with
  | zero => rfl
  | succ d ih =>
    funext i
    simp only [pack, unpack]
    split
    · exact ih (leaves i)
    · have hi : i = Fin.last 26 := Fin.ext (by have := i.isLt; simp [Fin.last]; omega)
      subst i
      have cancel (a b : Int) : a+b-a=b := by omega
      simp only [cancel]
      exact ih _

end Livnium.SumTree

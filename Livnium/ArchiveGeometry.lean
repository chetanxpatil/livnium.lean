import Livnium.CubeMoves

/-!
Historical records CG-01, CG-02, AE-02, OT-01 and OT-03. For CG-01, a
fixed-width binary world has a natural number key in its lexicographic order.
The tetrahedron table records the nearest signed-coordinate actions of the
source's floating matrices. See EVIDENCE.md for the source and rounding error.
-/
namespace Livnium.ArchiveGeometry
open Livnium.CubeMoves

/-- The indices of a center cell are fixed by index reflection in each axis. -/
theorem center_exists (side : Nat) :
    (∃ i, i < side ∧ 2 * i + 1 = side) ↔ side % 2 = 1 := by
  constructor
  · rintro ⟨i, hi, he⟩
    omega
  · intro odd
    exact ⟨side/2, by omega, by omega⟩

theorem center_unique (side i j : Nat) (hi : 2*i+1 = side) (hj : 2*j+1 = side) :
    i = j := by omega

theorem directional_partition (m : Nat) :
    (2*m+1)^3 = 1 + 6*m + 12*m^2 + 8*m^3 := by grind

private theorem orbit_reorders :
    ∀ r ∈ rotations, (rotations.map (fun g => composeFrame g r)).Perm rotations := by decide

/-- Taking the least fixed-width world key over the cube orbit is invariant to
a prior rotation. The initial value can be any common upper bound for the keys. -/
theorem canonical_orbit (key : Frame → Nat) (r : Frame) (hr : r ∈ rotations) (upper : Nat) :
    ((rotations.map fun g => key (composeFrame g r)).foldl min upper) =
      (rotations.map key).foldl min upper := by
  have h := (orbit_reorders r hr).map key
  have f := h.foldl_eq' (f := min) (by intros; omega) upper
  simpa [List.map_map, Function.comp_def] using f

def tetraTable : List Frame :=
  [(.x,.y,.z), (.y,.negZ,.negX), (.z,.negX,.negY), (.negY,.x,.z),
   (.z,.x,.y), (.negZ,.x,.negY), (.negY,.negZ,.x), (.y,.negX,.z),
   (.y,.z,.x), (.x,.negY,.negZ), (.negX,.y,.negZ), (.negX,.negY,.z)]

def vertices : List Point := [(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]

theorem bad_tetra_actions :
    (tetraTable.zipIdx.filter fun (f,_) =>
      !(vertices.all fun p => vertices.contains (applyFrame f p))).map Prod.snd = [3,7] ∧
    applyFrame (.negY,.x,.z) (1,1,1) = (-1,1,1) ∧ (-1,1,1) ∉ vertices := by decide

theorem missing_products :
    ((tetraTable.flatMap fun a => tetraTable.map fun b => composeFrame a b).filter
      fun product => !tetraTable.contains product).length = 50 := by decide

/-- For n ≥ 2, n·(1−√3/2) ≤ 2 is equivalent to 4(n−2)² ≤ 3n²
by moving the nonnegative terms and squaring. -/
theorem cap_budget_fourteen_fifteen :
    4 * (14-2)^2 ≤ 3*(14:Nat)^2 ∧ ¬ 4*(15-2)^2 ≤ 3*(15:Nat)^2 := by decide

/-- Unit satellites at (2,0,0) and (8/5,6/5,0) are both tangent to the
unit core. Their squared separation is below the disjointness bound of 4. -/
theorem cap_overlap_witness :
    (2:Rat)^2 = 4 ∧ (8/5:Rat)^2 + (6/5:Rat)^2 = 4 ∧
    (2-8/5:Rat)^2 + (0-6/5:Rat)^2 = 8/5 ∧ (8/5:Rat) < 4 ∧
    4*(2-2)^2 ≤ 3*(2:Nat)^2 := by decide +kernel

end Livnium.ArchiveGeometry

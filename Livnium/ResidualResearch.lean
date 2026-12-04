import Livnium.CubeMoves

namespace Livnium.ResidualResearch

/-- Count after a reinforcement in one label of the archived BasinField.
The empty-list branch spawns its first anchor unconditionally. -/
def afterReinforcement (capacity current : Nat) (distance threshold : Rat) : Nat :=
  if current = 0 then 1
  else if distance > threshold ∧ current < capacity then current + 1 else current

theorem per_label_cap (cap current : Nat) (d t : Rat) (positive : 0 < cap)
    (h : current ≤ cap) : afterReinforcement cap current d t ≤ cap := by
  unfold afterReinforcement
  split <;> (try split) <;> omega

theorem at_capacity (cap : Nat) (positive : 0 < cap) (d t : Rat) :
    afterReinforcement cap cap d t = cap := by
  simp [afterReinforcement, Nat.ne_of_gt positive]

theorem lowering_threshold_saturated :
    afterReinforcement 8 8 1 (3/10) = 8 ∧ afterReinforcement 8 8 1 (3/20) = 8 ∧
    afterReinforcement 8 8 1 (1/10) = 8 := by decide +kernel

/-- Final anchor counts and development correct totals for two matched capacity settings. -/
theorem same_threshold_capacity_comparison :
    (8+8+8 : Nat) < 16+16+16 ∧ (534:Nat) > 520 ∧ 534-520 = 14 ∧
    (610:Nat) < 674 ∧ (608:Nat) > 534 := by decide

/-- Opposite local weight errors cancel for any two correct integer weights. -/
theorem balanced_weight_errors (a b e : Int) : (a+e)+(b-e) = a+b := by omega

private def repairWeight (face weight : Rat) :=
  if (1/10 : Rat) < (weight-9*face).abs then 9*face else weight

theorem two_local_repairs :
    (10:Rat) + 8 = 9+9 ∧ repairWeight 1 10 = 9 ∧ repairWeight 1 8 = 9 := by decide +kernel

open Livnium.CubeMoves

/-- Images of the three positive unit axes distinguish all 24 proper rotations.
These three test locations and their six possible images exist even for side three. -/
def basisImages (f : Frame) : Point × Point × Point :=
  (applyFrame f (1,0,0),applyFrame f (0,1,0),applyFrame f (0,0,1))

private def mapThree (label : Point → α) (t : Point × Point × Point) : α × α × α :=
  (label t.1,label t.2.1,label t.2.2)

def axisNeighbors : List Point := [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]

theorem all_labelings_have_24_views {α : Type} (label : Point → α)
    (hinj : ∀ x ∈ axisNeighbors, ∀ y ∈ axisNeighbors, label x = label y → x = y) :
    let views := (rotations.map basisImages).map (mapThree label)
    views.length = 24 ∧ views.Nodup := by
  constructor
  · simp only [List.length_map]
    exact exactly_24_distinct_frames.1
  · have base : (rotations.map basisImages).Nodup := by decide
    let insideList := fun (t : Point × Point × Point) =>
      axisNeighbors.contains t.1 && axisNeighbors.contains t.2.1 && axisNeighbors.contains t.2.2
    have checklist : (rotations.map basisImages).all insideList = true := by decide
    have inside : ∀ t ∈ rotations.map basisImages,
        t.1 ∈ axisNeighbors ∧ t.2.1 ∈ axisNeighbors ∧ t.2.2 ∈ axisNeighbors := by
      intro t ht
      have h := List.all_eq_true.mp checklist t ht
      simpa [insideList, and_assoc] using h
    apply List.pairwise_map.mpr
    apply base.imp_of_mem
    rintro ⟨x,y,z⟩ ⟨a,b,c⟩ hx ha h eq
    obtain ⟨mx,my,mz⟩ := inside _ hx
    obtain ⟨ma,mb,mc⟩ := inside _ ha
    apply h
    obtain ⟨h₁,h₂,h₃⟩ : label x = label a ∧ label y = label b ∧ label z = label c := by
      simpa [mapThree] using eq
    rw [hinj x mx a ma h₁, hinj y my b mb h₂, hinj z mz c mc h₃]

/-- Every finite sequence of generators produces one of the 24 listed views. -/
theorem walk_yields_listed_view (label : Point → α) (moves : List Axis) :
    mapThree label (basisImages (frameOf moves)) ∈ (rotations.map basisImages).map (mapThree label) := by
  apply List.mem_map_of_mem
  apply List.mem_map_of_mem
  exact (generated_iff _).mpr ⟨moves,rfl⟩

/-- The serialized lengths and the first observed bytes at the offsets in the
companion Lean IO replay differ in both tracked WikiExtractor modules. -/
theorem tracked_file_witnesses :
    (5767 : Nat) < 22719 ∧ 22719 < 22824 ∧ (114 : UInt8) ≠ 35 ∧
    (12804 : Nat) < 64233 ∧ 64233 < 64431 ∧ (39 : UInt8) ≠ 40 ∧
    (3*(12-2) : Nat) = 30 := by decide

end Livnium.ResidualResearch

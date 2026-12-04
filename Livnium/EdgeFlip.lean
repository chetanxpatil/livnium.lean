import Std

/-! uantum/ramsey/livnium_ramsey_v2_stochastic.py:61–117.
For a five-vertex subset let others count its red edges excluding
the selected edge when present. The original index lists precisely
the subsets containing both endpoints; every other subset contributes zero
to the update. This verifies the incremental objective independently of
the stochastic search or its discovery rate. -/
namespace Livnium.EdgeFlip

structure SubsetCounts where
  touched : Bool
  others : Nat

def redCount (oldRed : Bool) (v : SubsetCounts) : Nat :=
  v.others + if v.touched && oldRed then 1 else 0

def mono (count : Nat) : Int := (if count=10 then 1 else 0) + (if count=0 then 1 else 0)

def localDelta (oldRed : Bool) (v : SubsetCounts) : Int :=
  if v.touched then
    let before := (redCount oldRed v : Int)
    let after := before + (if oldRed then -1 else 1)
    (if after=10 then 1 else 0) + (if after=0 then 1 else 0) - mono (redCount oldRed v)
  else 0

theorem single_subset_delta (b : Bool) (v : SubsetCounts) :
    localDelta b v = mono (redCount (!b) v) - mono (redCount b v) := by
  obtain ⟨t,n⟩ := v
  cases t <;> cases b <;> simp [localDelta, redCount, mono] <;> omega

theorem delta_matches_full_counts (b : Bool) (subsets : List SubsetCounts) :
    (subsets.map (localDelta b)).sum =
      (subsets.map (fun v => mono (redCount (!b) v))).sum -
      (subsets.map (fun v => mono (redCount b v))).sum := by
  induction subsets with
  | nil => simp
  | cons v vs ih => simp only [List.map_cons, List.sum_cons, single_subset_delta, ih]; omega

end Livnium.EdgeFlip

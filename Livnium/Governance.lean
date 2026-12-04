import Std

/-!
Risk-neutral expected payoffs in the finite, exogenous detection model from
test/livnium_lie_deterrence.py:36–56, shared-loss payoffs from
test/livnium_shared_fate.py:58–65, and the static participation mask from
test/livnium_purge_and_rest.py:87–104. Exact probabilities are rational.
-/
namespace Livnium.Governance

private theorem ratio_le (x q p : Rat) (hq : 0 < q) :
    x/q ≤ p ↔ x ≤ p*q := by
  have cancel : x/q*q = x := Rat.div_mul_cancel (Rat.ne_of_gt hq)
  constructor
  · intro h
    have := Rat.mul_le_mul_of_nonneg_right h (Rat.le_of_lt hq)
    rwa [cancel] at this
  · intro h
    apply Rat.le_of_mul_le_mul_right (c := q) _ hq
    rwa [cancel]

def oneShot (gain q penalty stake : Rat) := gain - q * min (penalty*gain) stake

/-- Deterrence means the expected net gain relative to honesty is at most zero.
Implementing the entire nominal fine requires more collateral in general. -/
theorem one_shot_boundary (gain q penalty stake : Rat) (hg : 0 < gain) (hq : 0 < q) :
    oneShot gain q penalty stake ≤ 0 ↔ 1/q ≤ penalty ∧ gain/q ≤ stake := by
  rw [ratio_le _ _ _ hq, ratio_le _ _ _ hq]
  have scaled : 1 ≤ penalty*q ↔ gain ≤ q*(penalty*gain) := by
    constructor
    · intro h
      have h' := Rat.mul_le_mul_of_nonneg_right h (Rat.le_of_lt hg)
      grind
    · intro h
      apply Rat.le_of_mul_le_mul_right (c := gain) _ hg
      grind
  rw [scaled]
  simp only [oneShot]
  by_cases h : penalty*gain ≤ stake
  · rw [Rat.min_def, ite_eq_left h]
    have := Rat.mul_le_mul_of_nonneg_left h (Rat.le_of_lt hq)
    grind
  · have h' : stake ≤ penalty*gain := by grind
    rw [Rat.min_def, ite_eq_right h]
    have := Rat.mul_le_mul_of_nonneg_left h' (Rat.le_of_lt hq)
    grind

theorem stake_example :
    oneShot 20 (1/10) 100 80 = 12 ∧ oneShot 20 (1/10) 100 200 = 0 ∧
    (200 : Rat) < 100*20 := by decide +kernel

/-- Unit gain per survived round and total accumulated unit gain on detection. -/
def gainMass (q : Rat) : Nat → Rat
  | 0 => 0
  | n+1 => gainMass q n + (1-q)^n

def caughtMass (q : Rat) : Nat → Rat
  | 0 => 0
  | n+1 => caughtMass q n + (1-q)^n*q*(n+1 : Nat)

theorem gain_decomposition (q : Rat) (n : Nat) :
    gainMass q n = caughtMass q n + (1-q)^n*(n : Rat) := by
  induction n with
  | zero => simp [gainMass, caughtMass]; grind
  | succ n ih =>
    simp only [gainMass, caughtMass, Rat.pow_succ, ih]
    grind

/-- Expected terminal net, summing the detected and escaped outcomes. -/
def uncappedNet (q penalty : Rat) (n : Nat) :=
  (1-penalty)*caughtMass q n + (1-q)^n*(n : Rat)

theorem finite_horizon_boundary (q penalty : Rat) (n : Nat)
    (pos : 0 < caughtMass q n) :
    uncappedNet q penalty n ≤ 0 ↔ gainMass q n/caughtMass q n ≤ penalty := by
  rw [ratio_le _ _ _ pos, gain_decomposition]
  unfold uncappedNet
  grind

theorem saved_forty_round_boundary :
    1009109/1000000 < gainMass (3/20) 40 / caughtMass (3/20) 40 ∧
    gainMass (3/20) 40 / caughtMass (3/20) 40 < 1009110/1000000 ∧
    0 < uncappedNet (3/20) 1 40 := by decide +kernel

def sharedNet (gain coupling error retained : Rat) := gain - coupling*error*retained

theorem shared_exposure_threshold (gain k err share : Rat) (pos : 0 < err*share) :
    sharedNet gain k err share ≤ 0 ↔ gain/(err*share) ≤ k := by
  rw [ratio_le _ _ _ pos]
  unfold sharedNet
  grind

theorem full_divestment (gain k err : Rat) : sharedNet gain k err 0 = gain := by
  unfold sharedNet
  grind

/-- The experiment records a fixed value below quorum irrespective of votes. -/
def scoredError (total resting quorum : Nat) (measured : Rat) : Rat :=
  if quorum ≤ total-resting then measured else 999/100

theorem sufficient_participation (total resting quorum : Nat) (h : quorum ≤ total) :
    quorum ≤ total - resting ↔ quorum = 0 ∨ resting ≤ total-quorum := by omega

theorem static_quorum (m : Rat) :
    scoredError 41 39 3 m = 999/100 ∧ scoredError 41 38 3 m = m := by
  simp [scoredError]

/-- The archived purge assigns reformation probability from deletion count.
This is a transition rule; it does not estimate a learned response. -/
def reformProbability (visibility : Rat) (deleted : Nat) := 1 - (1-visibility)^deleted

theorem prescribed_reformation :
    reformProbability (3/10) 2 = 51/100 ∧
    reformProbability (3/10) 3 = 657/1000 := by decide +kernel

/-- Two point masses, at 0 and 5, with an honest anchor added to zero.
The implementation's searchsorted(..., side='left') chooses the lower
observation when cumulative weight is exactly half of the full weight. -/
def lowerWeightedMedian (honest cartel anchor : Rat) : Nat :=
  if (honest+cartel+anchor)/2 ≤ honest+anchor then 0 else 5

theorem oracle_weight_boundary (h c w : Rat) :
    lowerWeightedMedian h c w = 0 ↔ c-h ≤ w := by
  unfold lowerWeightedMedian
  split <;> grind

theorem oracle_exact_tie :
    lowerWeightedMedian 12 28 16 = 0 ∧ lowerWeightedMedian 12 28 (15999/1000) = 5 := by
  decide +kernel

/-- A projection is unable to distinguish membership in its own image from
truth. For any two vectors it fixes, their different values are preserved. -/
theorem same_prior_distinct_outputs (project : α → α) (x y : α)
    (px : project x = x) (py : project y = y) (different : x ≠ y) :
    project x ≠ project y := by simpa only [px, py] using different

end Livnium.Governance

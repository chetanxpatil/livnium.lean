import Std

/-!
The fixed-axis thread counting experiment uses events +1 and -1. At a fixed
sample, each such event adds minus the event times the local profile in turns.
This is the unwrapped angle from benchmarks/geometry/benchmark_thread_computation.py,
lines 48–62 and 69–88. Rational phase weights model exact sampled profiles.
The prefix and eight-event tests follow lines 114–120 and 154–167.
The orientation aggregate follows recovered/simulation/cortex/lattice.py:108–120.
-/
namespace Livnium.Thread

def advance (w phase : Rat) : List Int → Rat
  | [] => phase
  | e :: tail => advance w (phase - w * (e : Rat)) tail

theorem final_phase (w phase : Rat) (events : List Int) :
    advance w phase events = phase - w * (events.sum : Rat) := by
  induction events generalizing phase with
  | nil => simp [advance]; grind
  | cons e tail ih => simp only [advance, ih, List.sum_cons]; grind

theorem same_net_same_phase (xs ys : List Int) (h : xs.sum = ys.sum)
    (w phase : Rat) : advance w phase xs = advance w phase ys := by
  simp only [final_phase, h]

def balancedFrom (balance : Int) : List Int → Bool
  | [] => balance == 0
  | e :: tail => decide (0 ≤ balance + e) && balancedFrom (balance + e) tail

theorem identical_phase_distinct_validity (w phase : Rat) :
    advance w phase [1,-1] = advance w phase [-1,1] ∧
      balancedFrom 0 [1,-1] = true ∧ balancedFrom 0 [-1,1] = false :=
  ⟨same_net_same_phase _ _ (by decide) _ _, by decide, by decide⟩

def streams : Nat → List (List Int)
  | 0 => [[]]
  | n+1 => (streams n).map ((-1) :: ·) ++ (streams n).map (1 :: ·)

set_option maxRecDepth 8192 in
theorem eight_event_counts :
    (streams 8).length = 256 ∧
    ((streams 8).filter (fun s => s.sum == 0)).length = 70 ∧
    ((streams 8).filter (balancedFrom 0)).length = 14 ∧
    ((streams 8).filter (fun s => s.sum == 0 && !balancedFrom 0 s)).length = 56 := by
  decide

/-- Each section of an ideal twist rotates its two transverse coordinates by
coefficients c and s. These exact rational matrix identities apply whenever the
coefficients are rational and obey c²+s²=1. -/
def transverse (c s : Rat) (point : Rat × Rat) : Rat × Rat :=
  (c * point.1 - s * point.2, s * point.1 + c * point.2)

theorem reverse_twist (c s : Rat) (unit : c*c + s*s = 1) (p : Rat × Rat) :
    transverse c (-s) (transverse c s p) = p := by
  obtain ⟨y,z⟩ := p
  have hy := congrArg (fun t : Rat => t * y) unit
  have hz := congrArg (fun t : Rat => t * z) unit
  apply Prod.ext <;> simp only [transverse] <;> grind

/-- Mean of included cell responses. In particular a zero-length list has
mean zero, matching the implementation's special case for a stationary cube. -/
def mean (rs : List Rat) : Rat := rs.sum / (rs.length : Rat)

private theorem perm_sum {xs ys : List Rat} (hp : xs.Perm ys) : xs.sum = ys.sum := by
  induction hp with
  | nil => rfl
  | cons _ _ ih => simp [ih]
  | swap => simp only [List.sum_cons]; grind
  | trans _ _ h₁ h₂ => exact h₁.trans h₂

/-- Reordering the full position set preserves any unweighted mean whose
per-position response and moved/stationary test depend only on position. -/
theorem uniform_readout {positions oriented : List α} (perm : positions.Perm oriented)
    (response : α → Option Rat) :
    mean (positions.filterMap response) = mean (oriented.filterMap response) := by
  have hp := perm.filterMap response
  simp only [mean, perm_sum hp, hp.length_eq]

/-- Squared |cos(motion, toward Om)| for a right-handed Z quarter turn,
on points where the motion and the direction to Om are both nonzero. -/
def zScoreSquared (x y z : Rat) : Rat :=
  let dx := -y - x
  let dy := x - y
  (dx * (-x) + dy * (-y)) ^ 2 / ((dx^2 + dy^2) * (x^2 + y^2 + z^2))

theorem label_readout_changes :
    zScoreSquared 1 0 1 = 1/4 ∧ zScoreSquared 1 (-1) 0 = 1/2 := by decide +kernel

end Livnium.Thread

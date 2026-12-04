import Std

/-!
Controls for numbered claims 008–012 under test/lab/claims/.
Reward and probability formulas below use exact rationals; byte counts describe
array elements only. The source experiment's recorded accuracy and statistical
tests have different evidentiary scope from these mathematical statements.
-/
namespace Livnium.ClaimControls

def reward (weight rate alignment correct ms : Rat) :=
  weight*(alignment*correct) + ms*rate

theorem reward_differences (w r a b correct t u : Rat) :
    reward w r b correct t - reward w r a correct t = w*correct*(b-a) ∧
    reward w r a correct u - reward w r a correct t = r*(u-t) := by
  unfold reward
  grind

theorem default_correct_alignment (a b time : Rat) (h : a < b) :
    reward 2 (-1/200) a 1 time < reward 2 (-1/200) b 1 time := by
  unfold reward
  grind

theorem wrong_reward_independent (w r a b t : Rat) :
    reward w r a 0 t = reward w r b 0 t := by unfold reward; grind

theorem default_time_penalized (a correct t u : Rat) (h : t < u) :
    reward 2 (-1/200) a correct u < reward 2 (-1/200) a correct t := by
  unfold reward
  grind

/-- The 009 runner reports a scalar, then independently resets all phases.
Its final-accuracy acceptance margin permits a deterioration of two points. -/
theorem saved_final_outcome :
    (0.328125 : Rat) < 0.337890625 ∧
    (0.337890625 : Rat) - 0.328125 = 0.009765625 ∧
    (0.328125 : Rat) ≥ 0.337890625 - 0.02 := by decide +kernel

abbrev LocalState := Bool × Bool × Bool × Bool
def sign (b : Bool) : Rat := if b then 1 else -1
def chsh (s : LocalState) : Rat :=
  let (a₀,a₁,b₀,b₁) := s
  sign a₀ * sign b₀ + sign a₀ * sign b₁ + sign a₁ * sign b₀ - sign a₁ * sign b₁

theorem deterministic_local (s : LocalState) : chsh s = -2 ∨ chsh s = 2 := by
  obtain ⟨a,b,c,d⟩ := s
  revert a b c d
  decide +kernel

def mass (rows : List (Rat × LocalState)) := (rows.map Prod.fst).sum
def signedCHSH (rows : List (Rat × LocalState)) :=
  (rows.map (fun r => r.1 * chsh r.2)).sum

private theorem mixture_bound (rows : List (Rat × LocalState))
    (pos : ∀ r ∈ rows, 0 ≤ r.1) :
    -2*mass rows ≤ signedCHSH rows ∧ signedCHSH rows ≤ 2*mass rows := by
  induction rows with
  | nil => simp [mass, signedCHSH]
  | cons r rows ih =>
    have hr := pos r (by simp)
    have tail := ih (fun x hx => pos x (by simp [hx]))
    change -2*(r.1 + mass rows) ≤ r.1*chsh r.2 + signedCHSH rows ∧
        r.1*chsh r.2 + signedCHSH rows ≤ 2*(r.1 + mass rows)
    cases deterministic_local r.2 with
    | inl h => rw [h]; grind
    | inr h => rw [h]; grind

theorem finite_local_bound (rows : List (Rat × LocalState))
    (pos : ∀ r ∈ rows, 0 ≤ r.1) (norm : mass rows = 1) :
    -2 ≤ signedCHSH rows ∧ signedCHSH rows ≤ 2 := by
  have := mixture_bound rows pos
  grind

def amplitudeBytes (n b : Nat) := (2^n)*b
def gibibytes (g : Nat) := g*2^30

theorem statevector_budget :
    amplitudeBytes 29 16 = gibibytes 8 ∧ amplitudeBytes 30 16 = gibibytes 16 ∧
    amplitudeBytes 30 8 = gibibytes 8 ∧ amplitudeBytes 31 8 = gibibytes 16 ∧
    amplitudeBytes 32 16 = gibibytes 64 ∧ amplitudeBytes 32 8 = gibibytes 32 := by decide

/-- For N=k+2 sites, each end has four float64 elements and each internal
site has eight. This counts the tensors allocated by set_ghz_state. -/
theorem ghz_tensor_bytes (k : Nat) :
    8*(1*2*2 + k*(2*2*2) + 2*2*1) = 64*((k+2)-1) := by omega

theorem hundred_layers_payload :
    4*26*100 = 10400 ∧ 64*(10400-1) = 665536 := by decide

/-- The two GHZ bond paths are fixed at 0 and 1. Interior copy tensors require
every measured physical bit along a surviving path to equal that bond. -/
def branchSurvives (bond : Bool) : List Bool → Bool
  | [] => true
  | bit :: tail => (bit == bond) && branchSurvives bond tail

theorem ghz_support (bond : Bool) (bits : List Bool) :
    branchSurvives bond bits = true ↔ ∀ b ∈ bits, b = bond := by
  induction bits with
  | nil => simp [branchSurvives]
  | cons b bits ih => simp [branchSurvives, ih]

end Livnium.ClaimControls

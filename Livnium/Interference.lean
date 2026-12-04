import Std

/-!
Exact algebra behind CLAIM-001 through CLAIM-006 in `test/lab/claims/`.
The implementation's `test/lab/idea/interference_test_v2.py:40–56,142–145,171–187,205–218`
changes phases, normalizes each superposition, and averages nonlinear
readouts. The formulas here use ideal arithmetic. The original numerical
thresholds and Qiskit reference are checked separately by the native runners.
-/
namespace Livnium.Interference
open Std Lean.Grind
variable {F : Type} [Field F]

/-- Real and imaginary parts of a scalar amplitude, in any field. -/
abbrev Amplitude (F : Type) := F × F
def mass (x : Amplitude F) := x.1*x.1 + x.2*x.2
def add (a b : Amplitude F) : Amplitude F := (a.1+b.1,a.2+b.2)
def neg (a : Amplitude F) : Amplitude F := (-a.1,-a.2)
def mul (a b : Amplitude F) : Amplitude F :=
  (a.1*b.1-a.2*b.2, a.1*b.2+a.2*b.1)

theorem phase_preserves_mass (a u : Amplitude F) (unit : mass u = 1) :
    mass (mul a u) = mass a := by
  have h : mass (mul a u) = mass a * mass u := by unfold mass mul; grind
  rw [h,unit]
  grind

theorem interference_cross_term (a b : Amplitude F) :
    mass (add a b) = mass a + mass b + 2*(a.1*b.1 + a.2*b.2) := by
  unfold mass add
  grind

/-- Opposite relative phases cancel cross terms before normalization. -/
theorem antipodal_phase_cancellation (a b : Amplitude F) :
    mass (add a b) + mass (add a (neg b)) = 2*(mass a + mass b) := by
  unfold mass add neg
  grind

/-- A=(1,1), B=(1,-1) as real amplitudes on two modes. Both clouds put
    half the mass on the first mode; the coherent sum puts all of it there. -/
theorem coherent_witness :
    let one : Amplitude Rat := (1,0)
    let a := mass one
    let b := mass (neg one)
    let c₁ := mass (add one one)
    let c₂ := mass (add one (neg one))
    a = b ∧ a/(a+b) = 1/2 ∧ c₁/(c₁+c₂) = 1 := by decide +kernel

/-- Unnormalized weights of two modes a,b. The independent scrambling gains
    x,y and y,x are equally likely. Clear denominators in twice the original
    first-mode fraction minus the sum of its two normalized fractions.
    The difference has this sign-definite factorization when a>b>0. -/
theorem normalized_pair_bias_identity (a b x y : F) :
    2*a*(a*x+b*y)*(a*y+b*x) -
        (a+b)*(a*x*(a*y+b*x) + a*y*(a*x+b*y)) =
    a*b*(a-b)*(x-y)^2 := by grind

/-- Independent phases with real and imaginary parts ±3/5 and ±4/5. Each
    phase has norm one and the four phases sum to zero. If A,B have identical
    positive starting amplitudes, the two possible gains in each mode are
    16/5 and 4/5. Their common factor cancels from each normalized readout. -/
theorem normalization_bias_witness :
    let plus : Amplitude Rat := (3/5,4/5)
    let minus : Amplitude Rat := (-3/5,4/5)
    let one : Amplitude Rat := (1,0)
    let frac := fun (x y : Rat) => 4*x/(4*x+y)
    let avg := (frac 4 4 + frac 4 1 + frac 1 4 + frac 1 1)/4
    mass plus = 1 ∧ mass minus = 1 ∧
    mass (add one plus) = 16/5 ∧ mass (add one minus) = 4/5 ∧
    avg = 517/680 ∧ avg < 4/5 := by decide +kernel

/-! Finite fair-sign control for the Monte Carlo claim: this is a second
moment theorem for raw cross terms, separate from the nonlinear readout. -/

def fairSquare : Nat → Rat → Rat
  | 0,x => x^2
  | n+1,x => (fairSquare n (x+1) + fairSquare n (x-1)) / 2

/-- The exact mean squared total after n independent fair signs is n at x=0.
    Thus for n>0 the sample mean has mean square 1/n. -/
theorem independent_sign_second_moment (n : Nat) (x : Rat) :
    fairSquare n x = x^2 + (n : Rat) := by
  induction n generalizing x with
  | zero => simp [fairSquare]; grind
  | succ n ih => simp only [fairSquare,ih]; grind

theorem finite_sample_can_worsen :
    let mean2 : Rat := (1-1)/2
    let mean3 : Rat := (1-1+1)/3
    mean2^2 < mean3^2 := by decide +kernel

/-- CLAIM-006: after zeroing all phases, every direction used by phase_R
    is (1,0). A nonempty sample therefore has squared resultant length one.
    Source: test/lab/idea/phase_ablation_sweep.py:50–53,74–90. -/
theorem zero_phase_resultant (k : Nat) :
    let phases := List.replicate (k+1) (1 : Rat)
    (phases.sum / ((k : Rat)+1))^2 = 1 := by
  have hsum (n : Nat) : (List.replicate n (1 : Rat)).sum = (n : Rat) := by
    induction n with
    | zero => rfl
    | succ n ih => simp [List.replicate_succ, ih]; grind
  dsimp only
  rw [hsum]
  have hn : ((k : Rat)+1) ≠ 0 := by grind
  grind

end Livnium.Interference

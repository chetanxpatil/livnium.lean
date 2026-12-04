import Std

/-!
GHZ and TFIM checks for `test/lab/claims/claim_013_*` through `claim_017_*`.
Real common normalization factors are suppressed in basis-state equations;
normalized squared weights are calculated as exact rationals below.
-/
namespace Livnium.QuantumBench

def zSign : Bool → Int | false => 1 | true => -1

/- CLAIM-013/014. This exact open-chain comparison concerns the diagonal part
of the TFIM Hamiltonian. The nonzero transverse-field runs are numerical. -/
def zzEnergy (bits : List Bool) : Int :=
  match bits with
  | a :: b :: more => -(zSign a * zSign b) + zzEnergy (b :: more)
  | _ => 0

def wallCount (bits : List Bool) : Nat :=
  match bits with
  | a :: b :: more => (if a = b then 0 else 1) + wallCount (b :: more)
  | _ => 0

theorem diagonal_ising_energy (first : Bool) (more : List Bool) :
    zzEnergy (first :: more) = -(more.length : Int) + 2 * (wallCount (first :: more) : Int) := by
  induction more generalizing first with
  | nil => rfl
  | cons b tail ih => cases first <;> cases b <;> simp [zzEnergy,wallCount,zSign,ih] <;> omega

/-- Each differing adjacent pair costs 2 energy units at J=1 and h=0. -/
theorem diagonal_lower_bound (first : Bool) (more : List Bool) :
    -(more.length : Int) ≤ zzEnergy (first :: more) := by rw [diagonal_ising_energy]; omega

/- CLAIM-015: the unnormalized GHZ state has weight 1 on the two constant strings. -/
def branch (n : Nat) (b : Bool) := List.replicate n b
def branches (n : Nat) := [branch n false, branch n true]

theorem all_X_swaps_branches (n : Nat) :
    (branches n).map (List.map Bool.not) = (branches n).reverse := by simp [branches,branch]

/-- The vector is unchanged as a formal sum of basis terms. -/
theorem all_X_stabilizer (n : Nat) : ((branches n).map (List.map Bool.not)).Perm (branches n) := by
  rw [all_X_swaps_branches]; exact List.reverse_perm _

theorem any_ZZ_stabilizes_each_branch (n : Nat) (b : Bool) (i j : Fin n) :
    zSign ((branch n b)[i.val]'(by simp [branch])) * zSign ((branch n b)[j.val]'(by simp [branch])) = 1 := by
  cases b <;> simp [branch,zSign]

/- CLAIM-016. Delta functions for the two product branches on either side of a cut. -/
def constantAmplitude (bit : Bool) (bits : List Bool) : Int :=
  if bits.all (· == bit) then 1 else 0

def ghzAmplitude (bits : List Bool) := constantAmplitude false bits + constantAmplitude true bits

theorem branch_factorizes (bit : Bool) (left right : List Bool) :
    constantAmplitude bit (left ++ right) = constantAmplitude bit left * constantAmplitude bit right := by
  unfold constantAmplitude
  cases l : left.all (· == bit) <;> cases r : right.all (· == bit) <;> simp [List.all_append,l,r]

/-- Two products suffice to represent the entire coefficient matrix across any cut. -/
theorem two_product_terms (left right : List Bool) :
    ghzAmplitude (left ++ right) =
      constantAmplitude false left * constantAmplitude false right +
      constantAmplitude true left * constantAmplitude true right := by simp [ghzAmplitude, branch_factorizes]

/-- The two nonempty constant substrings on each side yield a 2×2 identity minor. -/
theorem identity_minor (l r : Nat) (a b : Bool) :
    ghzAmplitude (branch (l+1) a ++ branch (r+1) b) = if a = b then 1 else 0 := by
  cases a <;> cases b <;> simp [ghzAmplitude,constantAmplitude,branch,List.all_append]

theorem no_single_product (a b c d : Rat) :
    ¬ (a*c=1 ∧ a*d=0 ∧ b*c=0 ∧ b*d=1) := by
  rintro ⟨ac,ad,bc,bd⟩
  have h : (a*c)*(b*d) = (a*d)*(b*c) := by grind
  rw [ac,ad,bc,bd] at h
  exact (by decide +kernel : ¬ ((1:Rat)*1 = 0*0)) h

def squaredProbabilities (a b : Rat) : Rat × Rat := (a^2/(a^2+b^2), b^2/(a^2+b^2))

/-- Each of the two nonzero orthogonal Schmidt branches has probability 1/2. -/
theorem ghz_schmidt_weights : squaredProbabilities 1 1 = (1/2,1/2) := by decide +kernel

/- CLAIM-017. A three-site diagonal MPS writes a basis coefficient as an
environment weight times a two-site block weight. The support is 000 and 111. -/
def diagonalMPS (env block : Bool → Rat) (a b c : Bool) : Rat :=
  if a = b ∧ b = c then env a * block b else 0

def gaugeAEnv (_ : Bool) : Rat := 2
def gaugeABlock (_ : Bool) : Rat := 1
def gaugeBEnv : Bool → Rat | false => 2 | true => 1
def gaugeBBlock : Bool → Rat | false => 1 | true => 2

/-- The gauge change leaves all eight physical amplitudes identical. -/
theorem gauge_preserves_state (a b c : Bool) :
    diagonalMPS gaugeAEnv gaugeABlock a b c = diagonalMPS gaugeBEnv gaugeBBlock a b c := by
  cases a <;> cases b <;> cases c <;> decide +kernel

/-- The raw block diagonal has different normalized squared singular values in the two gauges. -/
theorem local_block_gauge_counterexample :
    squaredProbabilities (gaugeABlock false) (gaugeABlock true) = (1/2,1/2) ∧
    squaredProbabilities (gaugeBBlock false) (gaugeBBlock true) = (1/5,4/5) ∧
    squaredProbabilities (gaugeBEnv false * gaugeBBlock false) (gaugeBEnv true * gaugeBBlock true)
      = (1/2,1/2) := by decide +kernel

end Livnium.QuantumBench

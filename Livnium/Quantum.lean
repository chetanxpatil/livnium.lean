import Std

/-!
# Quantum simulation and capacity

Project paths below are relative to `ALL LIVNIUM/Livnium-Project`.
Counts model the default subdivision and complex128 data layout. Circuit
proofs use computational basis strings or two-qubit coefficient tables.
The numerical SVD and sampling routines are checked separately in Python.
-/
namespace Livnium.Quantum

/-! `recovered/quantum/python-lab/core/recursive/recursive_geometry_engine.py:115–142,161–173`
and `recovered/quantum/python-lab/quantum_core/test_true_quantum_recursive_accurate.py:21–76`. -/

def layerCells (depth : Nat) := 125 * 27 ^ depth

def totalCells : Nat → Nat
  | 0 => layerCells 0
  | n + 1 => totalCells n + layerCells (n + 1)

/-- The original loop skips a final singleton and chunks by ten cells. -/
def localRegisters (cells : Nat) : Nat :=
  cells / 10 + (if 2 ≤ cells % 10 then 1 else 0)

theorem hierarchy_counts :
    totalCells 2 = 94625 ∧ totalCells 3 = 2555000 ∧
    localRegisters 125 + (layerCells 0 + layerCells 1) * localRegisters 27 = 10513 := by
  decide

/-! `recovered/quantum/python-lab/core/quantum/true_quantum_layer.py:35–43,69–85`
allocates a full square operator for a single-qubit gate. -/

def denseOperatorBytes (n : Nat) := 16 * (2 ^ n * 2 ^ n)

theorem dense_operator_scaling (n : Nat) : denseOperatorBytes n = 16 * 4 ^ n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [denseOperatorBytes, Nat.pow_succ] at *
    grind

theorem dense_operator_examples :
    denseOperatorBytes 12 = 256 * 1024 ^ 2 ∧
    denseOperatorBytes 15 = 16 * 1024 ^ 3 := by decide

/-! `recovered/simulation/cortex/mps.py:26–28,146–153,193–199` uses H on
qubit zero and a chain of adjacent CNOTs. These are exact basis-state
properties of that circuit. Each of the two Hadamard branches initially has
an all-zero target suffix. -/

def forwardChain (control : Bool) : List Bool → List Bool
  | [] => []
  | target :: tail =>
    let next := control ^^ target
    next :: forwardChain next tail

/-- Reverse the CNOT cascade. Each inverse uses its predecessor's output bit. -/
def reverseChain (control : Bool) : List Bool → List Bool
  | [] => []
  | bit :: tail => (control ^^ bit) :: reverseChain bit tail

theorem chain_roundtrip (control : Bool) (tail : List Bool) :
    reverseChain control (forwardChain control tail) = tail := by
  induction tail generalizing control with
  | nil => rfl
  | cons bit tail ih =>
    cases control <;> cases bit <;> simp [forwardChain, reverseChain, ih]

/-- The two branches become the all-zero and all-one strings, at any length. -/
theorem ghz_branch (b : Bool) (n : Nat) :
    forwardChain b (List.replicate n false) = List.replicate n b := by
  induction n with
  | zero => rfl
  | succ n ih => cases b <;> simp [List.replicate_succ, forwardChain, ih]

/-! The historical hierarchical MPS gate copies the input tensors at
`recovered/quantum/python-lab/quantum_computer/geometry/level1/mps_geometry_in_geometry.py:70–92`.
The direct Bell probe in `benchmarks/quantum/check_capacity.py:131–152`
checks the intervening normalization for the input used below. -/

structure FourCoefficients where
  c00 : Rat
  c01 : Rat
  c10 : Rat
  c11 : Rat
  deriving DecidableEq

/-- Permutation induced by CNOT with qubit zero as the control, big endian. -/
def permuteCnot (s : FourCoefficients) : FourCoefficients :=
  ⟨s.c00, s.c01, s.c11, s.c10⟩

def afterHadamardProbabilities : FourCoefficients := ⟨1/2, 0, 1/2, 0⟩

theorem copying_fails_bell :
    permuteCnot afterHadamardProbabilities = ⟨1/2, 0, 0, 1/2⟩ ∧
    afterHadamardProbabilities ≠ permuteCnot afterHadamardProbabilities := by
  decide +kernel

/-! The dense register explicitly drops every input amplitude below 1e-12
in magnitude during CNOT at `recovered/quantum/python-lab/core/quantum/true_quantum_layer.py:108–131`.
Here both qubit IDs are valid and distinct. Real rational amplitudes form a
subset of possible complex amplitudes. The witness starts exactly normalized.
-/

def keepAmplitude (x : Rat) : Rat :=
  let cutoff : Rat := 1 / 1000000000000
  if -cutoff < x ∧ x < cutoff then 0 else x

def denseCnot (s : FourCoefficients) : FourCoefficients :=
  permuteCnot ⟨keepAmplitude s.c00, keepAmplitude s.c01,
    keepAmplitude s.c10, keepAmplitude s.c11⟩

def normSq (s : FourCoefficients) :=
  s.c00*s.c00 + s.c01*s.c01 + s.c10*s.c10 + s.c11*s.c11

def smallComponentState : FourCoefficients :=
  let t : Rat := 1 / 100000000000000
  ⟨(1 - t*t) / (1 + t*t), 0, 2*t / (1 + t*t), 0⟩

theorem dense_cutoff_counterexample :
    normSq smallComponentState = 1 ∧
    0 < smallComponentState.c10 ∧
    (denseCnot smallComponentState).c11 = 0 ∧
    normSq (denseCnot smallComponentState) < 1 ∧
    denseCnot (denseCnot smallComponentState) ≠ smallComponentState := by
  decide +kernel

end Livnium.Quantum

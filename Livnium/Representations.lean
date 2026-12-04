import Std

/-!
The deterministic 10-to-5-bit codec comes from core/lib/src/quantum_compression.dart
(lines 16–41, 77–91, 94–109, 129–144) and the big-endian register convention
in core/lib/src/true_quantum_register.dart (lines 35–39, 127–140).
The foveal coordinate and binding models come from
lets_clean_it/livnium/research/vision/img_fovea.py:47–61,176–206 and the
repaired Livnium-Project/research/vision/fovea_ops.py:21–32.
-/
namespace Livnium.Representations

abbrev Block := Fin 1024
abbrev Code := Fin 32

/-- Read big-endian qubits 0,1,2,3,4 left to right. -/
def measureHigh (x : Block) : Nat :=
  let bit (weight : Nat) := x.val / weight % 2
  ((((bit 512 * 2 + bit 256) * 2 + bit 128) * 2 + bit 64) * 2 + bit 32)

def encodeBlock (x : Block) : Code := ⟨x.val / 32, by have := x.isLt; omega⟩
def restoreBlock (code : Code) : Block := ⟨code.val * 32, by have := code.isLt; omega⟩
def joinDigits (high low : Code) : Block :=
  ⟨high.val * 32 + low.val, by have := high.isLt; have := low.isLt; omega⟩

theorem register_readout (x : Block) : measureHigh x = (encodeBlock x).val := by
  simp only [measureHigh, encodeBlock]
  have := x.isLt
  omega

theorem fiber_parameterization (c : Code) (x : Block) :
    encodeBlock x = c ↔ ∃ lo : Code, joinDigits c lo = x ∧
      ∀ other : Code, joinDigits c other = x → other = lo := by
  constructor
  · intro h
    have he := congrArg Fin.val h
    refine ⟨⟨x.val % 32, by omega⟩, ?_, ?_⟩
    · apply Fin.ext
      simp only [joinDigits, encodeBlock] at *
      omega
    · intro other hs
      apply Fin.ext
      have hs' := congrArg Fin.val hs
      have := other.isLt
      simp only [joinDigits, encodeBlock] at *
      omega
  · rintro ⟨lo, hx, _⟩
    apply Fin.ext
    have hs := congrArg Fin.val hx
    have := lo.isLt
    simp only [joinDigits, encodeBlock] at *
    omega

theorem lost_low_bits (x : Block) :
    x.val - (restoreBlock (encodeBlock x)).val = x.val % 32 := by
  simp only [restoreBlock, encodeBlock]
  omega

theorem each_low_digit_is_a_preimage (high low : Code) :
    encodeBlock (joinDigits high low) = high ∧ (joinDigits high low).val % 32 = low.val := by
  have := low.isLt
  constructor
  · apply Fin.ext
    simp only [encodeBlock, joinDigits]
    omega
  · simp only [joinDigits]
    omega

theorem collision_and_max_error :
    encodeBlock 992 = encodeBlock 1023 ∧
    (1023 : Nat) - (restoreBlock (encodeBlock 1023)).val = 31 := by decide

/-- Every high digit has these same 32 low residues. For uniform blocks the
mean absolute error is 496/32 = 15.5, and MSE is 10416/32 = 325.5. -/
theorem residue_distortion :
    (List.range 32).sum = 496 ∧ ((List.range 32).map (fun r => r*r)).sum = 10416 := by decide

def inputBlocks (nbytes : Nat) : Nat := (8*nbytes + 9)/10
def wireBytes (nbytes : Nat) : Nat :=
  if nbytes = 0 then 0 else 1 + (5*inputBlocks nbytes + 7)/8
def decodedBytes (nbytes : Nat) : Nat := (10 * min 255 (inputBlocks nbytes) + 7)/8

theorem framing_examples :
    inputBlocks 1 = 1 ∧ wireBytes 1 = 2 ∧ decodedBytes 1 = 2 ∧
    inputBlocks 320 = 256 ∧ wireBytes 320 = 161 ∧ decodedBytes 320 = 319 := by decide

/-- The Hadamard matrix has entry sign negative only for input=output=1.
On a tensor product of basis states, independently applying H to each of k
qubits multiplies the matrix entry signs and contributes squared scale 1/2^k.
The remaining qubits keep their input bits. -/
def hadSignProduct (x y : Nat) : Nat → Int
  | 0 => 1
  | k+1 =>
    let s : Int := if x.testBit k && y.testBit k then -1 else 1
    s * hadSignProduct x y k

theorem hadamard_magnitudes (x y k : Nat) :
    hadSignProduct x y k * hadSignProduct x y k = 1 := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [hadSignProduct]
    split <;> grind

def mixedCodeProbability (x : Block) (c : Code) : Rat :=
  ((hadSignProduct (x.val / 32) c.val 5 * hadSignProduct (x.val / 32) c.val 5 : Int) : Rat) / 32

theorem mixed_readout_uniform (x : Block) (c : Code) :
    mixedCodeProbability x c = 1/32 := by simp only [mixedCodeProbability, hadamard_magnitudes]; rfl

/-- The ×sqrt(D) factor is carried as scale. A zero learned ray projection
eliminates all ray information from that address coordinate. -/
def addressComponent (r a scale rayContribution : Rat) := r*a*scale + rayContribution

theorem bin_collision_when_ray_projection_zero (r a scale : Rat) (u v : Rat) :
    addressComponent r a scale (0*u) = addressComponent r a scale (0*v) := by
  simp [addressComponent]

/-- Two view rays with identical focal distance f and the same direction can
only come from the same pixel displacement. These equations express that their
three coordinates are proportional by one common scalar. -/
theorem ray_unique (x y u v f k : Rat) (hf : f ≠ 0)
    (hx : x = k*u) (hy : y = k*v) (hz : f = k*f) : x = u ∧ y = v := by
  have hk : k = 1 := by grind
  grind

/-- With a common normalizing multiplier k, additive composites aggregated
with equal weights are independent of how the two colors are assigned. -/
theorem additive_swap_collision (p q a b k : Rat) :
    k*(p+a) + k*(q+b) = k*(p+b) + k*(q+a) := by grind

/-- Under the same common-scale condition, the multiplicative composite can
distinguish the two assignments. This identity holds separately per dimension. -/
theorem multiplicative_swap_difference (p q a b k : Rat) :
    (k*(p*a) + k*(q*b)) - (k*(p*b) + k*(q*a)) = k*(p-q)*(a-b) := by grind

end Livnium.Representations

import Std

/-!
Exact addresses for Livnium's inward-space experiment.

Source relative to ALL LIVNIUM:
`Livnium-Project/research/inward-space-check-2026-11-22/test_inward_space.py:30–76`.
For each base-27 digit, the source extracts ternary x, y, z digits from most
to least significant. Its low-to-high place-value loop is expressed here by
recursion on the depth, peeling off the lowest digit. Arithmetic is over Nat.
NumPy's signed 64-bit arithmetic additionally needs all intermediates to fit.
This is the full 27-cell address space. The 26-doorway variant excludes local
digit 13; its addresses are a subset of the domain of the same inverse.
-/

namespace Livnium.InwardAddress

structure Grid where
  x : Nat
  y : Nat
  z : Nat
  deriving DecidableEq, Repr

def fromAddress : Nat → Nat → Grid
  | 0, _ => ⟨0, 0, 0⟩
  | d + 1, n =>
    let upper := fromAddress d (n / 27)
    let digit := n % 27
    ⟨3 * upper.x + digit / 9,
     3 * upper.y + digit / 3 % 3,
     3 * upper.z + digit % 3⟩

def toAddress : Nat → Grid → Nat
  | 0, _ => 0
  | d + 1, p =>
    let digit := 9 * (p.x % 3) + 3 * (p.y % 3) + p.z % 3
    digit + 27 * toAddress d ⟨p.x / 3, p.y / 3, p.z / 3⟩

def Inside (depth : Nat) (p : Grid) : Prop :=
  p.x < 3 ^ depth ∧ p.y < 3 ^ depth ∧ p.z < 3 ^ depth

private theorem join_div (hi lo : Nat) (h : lo < 3) : (3 * hi + lo) / 3 = hi := by omega
private theorem join_mod (hi lo : Nat) (h : lo < 3) : (3 * hi + lo) % 3 = lo := by omega

/-- Every valid address recovers its original integer identifier. -/
theorem address_roundtrip (d n : Nat) (hn : n < 27 ^ d) :
    toAddress d (fromAddress d n) = n := by
  induction d generalizing n with
  | zero => simp_all [toAddress]
  | succ d ih =>
    rw [Nat.pow_succ] at hn
    have upper := ih (n / 27) (by omega)
    have hx : n % 27 / 9 < 3 := by omega
    have hy : n % 27 / 3 % 3 < 3 := Nat.mod_lt _ (by decide)
    have hz : n % 27 % 3 < 3 := Nat.mod_lt _ (by decide)
    simp only [fromAddress, toAddress, join_div _ _ hx, join_div _ _ hy, join_div _ _ hz,
      join_mod _ _ hx, join_mod _ _ hy, join_mod _ _ hz]
    rw [upper]
    omega

/-- Coordinates produced at depth d are inside the cube of side 3^d. -/
theorem fromAddress_inside (d n : Nat) : Inside d (fromAddress d n) := by
  induction d generalizing n with
  | zero => simp [Inside, fromAddress]
  | succ d ih =>
    obtain ⟨hx, hy, hz⟩ := ih (n / 27)
    simp only [Inside, fromAddress, Nat.pow_succ]
    omega

/-- In-bounds grid points encode into the same finite range used by the decoder. -/
theorem toAddress_bounded (d : Nat) (p : Grid) (hp : Inside d p) :
    toAddress d p < 27 ^ d := by
  induction d generalizing p with
  | zero => simp [toAddress]
  | succ d ih =>
    obtain ⟨x, y, z⟩ := p
    simp only [Inside, Nat.pow_succ] at hp
    have hParent : Inside d ⟨x / 3, y / 3, z / 3⟩ := by
      simp only [Inside]
      omega
    have bound := ih _ hParent
    simp only [toAddress, Nat.pow_succ]
    omega

/-- Every in-bounds grid coordinate recovers all three original coordinates. -/
theorem grid_roundtrip (d : Nat) (p : Grid) (hp : Inside d p) :
    fromAddress d (toAddress d p) = p := by
  induction d generalizing p with
  | zero =>
    obtain ⟨x, y, z⟩ := p
    simp_all [Inside, fromAddress]
  | succ d ih =>
    obtain ⟨x, y, z⟩ := p
    simp only [Inside, Nat.pow_succ] at hp
    let parent : Grid := ⟨x / 3, y / 3, z / 3⟩
    have hParent : Inside d parent := by
      simp only [Inside, parent]
      omega
    let digit := 9 * (x % 3) + 3 * (y % 3) + z % 3
    have hd : digit < 27 := by dsimp [digit]; omega
    let a := toAddress d parent
    have hdiv : (digit + 27 * a) / 27 = a := by omega
    have hmod : (digit + 27 * a) % 27 = digit := by omega
    change fromAddress (d + 1) (digit + 27 * a) = ⟨x, y, z⟩
    simp only [fromAddress, hdiv, hmod, a, ih parent hParent, parent, digit, Grid.mk.injEq]
    omega

/-- Distinct valid paths never collide at any finite depth in exact arithmetic. -/
theorem no_address_collision (d a b : Nat) (ha : a < 27 ^ d) (hb : b < 27 ^ d)
    (same : fromAddress d a = fromAddress d b) : a = b := by
  simpa only [address_roundtrip d a ha, address_roundtrip d b hb]
    using congrArg (toAddress d) same

-- Axis order, the center, carry at the next level, and the upper corner.
#guard fromAddress 1 1 == ⟨0, 0, 1⟩
#guard fromAddress 1 13 == ⟨1, 1, 1⟩
#guard fromAddress 2 27 == ⟨0, 0, 3⟩
#guard fromAddress 4 531440 == ⟨80, 80, 80⟩

/-- All full-cube IDs fit in a signed 64-bit integer at depth 13.
    At depth 14, at least one valid ID already exceeds that limit. -/
theorem int64_address_limit :
    27 ^ 13 - 1 ≤ 2 ^ 63 - 1 ∧ 2 ^ 63 - 1 < 27 ^ 14 - 1 := by decide

/-- The depth bound matters: a one-level decoder discards a second digit. -/
theorem out_of_range_alias : fromAddress 1 27 = fromAddress 1 0 := by decide

end Livnium.InwardAddress

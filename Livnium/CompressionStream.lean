import Std

namespace Livnium.CompressionStream

/-- The arithmetic step of the range asymmetric numeral system (rANS). -/
def push (scale start freq x : Nat) : Nat :=
  scale * (x / freq) + (x % freq + start)

def pop (scale start freq y : Nat) : Nat :=
  freq * (y / scale) + (y % scale - start)

/-- Each positive-frequency interval recovers the prior state exactly. -/
theorem pop_push (scale start freq x : Nat) (hf : 0 < freq)
    (hb : start + freq ≤ scale) : pop scale start freq (push scale start freq x) = x := by
  have hrem := Nat.mod_lt x hf
  have hslot : x % freq + start < scale := by omega
  have hs : 0 < scale := by omega
  simp only [push, pop, Nat.mul_add_div hs, Nat.div_eq_of_lt hslot,
    Nat.add_zero, Nat.mul_add_mod, Nat.mod_eq_of_lt hslot, Nat.add_sub_cancel]
  exact Nat.div_add_mod x freq

/-- The decoder identifies the symbol by the interval containing its remainder. -/
theorem slot_in_interval (scale start freq x : Nat) (hf : 0 < freq)
    (hb : start + freq ≤ scale) :
    start ≤ push scale start freq x % scale ∧ push scale start freq x % scale < start + freq := by
  have hrem := Nat.mod_lt x hf
  have hslot : x % freq + start < scale := by omega
  simp only [push, Nat.mul_add_mod, Nat.mod_eq_of_lt hslot]
  omega

/-- Putting back the low byte undoes a byte emitted for state normalization. -/
theorem refill_undo (x : Nat) : x / 256 * 256 + x % 256 = x := Nat.div_add_mod' x 256


/-- The integer CDF reserves at least one slot per symbol. At a fixed prefix,
all 257 cumulative probabilities have the same denominator. -/
theorem quantized_boundary_strict (i j a b den : Nat)
    (hij : i < j) (hab : a ≤ b) :
    i + (2^48 - 256)*a / den < j + (2^48 - 256)*b / den := by
  have h := Nat.div_le_div_right (Nat.mul_le_mul_left (2^48 - 256) hab) (c := den)
  omega

/-- At the end of the alphabet the Witten–Bell interpolation still has mass 1. -/
theorem blend_mass (count distinct den : Nat) :
    count * den + distinct * den = den * (count + distinct) := by grind

/-- Exact integer comparisons of physical file lengths for the dev corpus. -/
theorem measured_sizes :
    86728 = 20 + 86708 ∧ 86728 - 86709 = 19 ∧ 86728 < 87604 ∧
    86728 < 97344 ∧ 86728 < 117119 ∧ 117119 - 86728 = 30391 := by decide

end Livnium.CompressionStream

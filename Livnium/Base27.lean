import Std

/-!
Source: Livnium-Project/packages/livnium-core/src/livnium_core/base27.py,
ALPHABET and the functions base27_to_int, int_to_base27, and add.
Input numerals may contain leading zeros. Encoding selects the shortest
spelling and writes zero as "0". This model represents invalid or empty
input by none, corresponding to the Python decoder raising ValueError.
-/
namespace Livnium.Base27

abbrev Digit := Fin 27
def alphabet := "0abcdefghijklmnopqrstuvwxyz".toList

def glyph (d : Digit) : Char :=
  alphabet[d.val]'(by change d.val < 27; exact d.isLt)

def readDigit (c : Char) : Option Digit :=
  let k := alphabet.idxOf c
  if h : k < 27 then some ⟨k, h⟩ else none

private theorem read_glyph : ∀ d : Digit, readDigit (glyph d) = some d := by decide

/-- Accumulate digits from most significant to least significant. -/
def value (ds : List Digit) : Nat :=
  ds.foldl (fun n d => n * 27 + d.val) 0

private theorem value_append_digit (ds : List Digit) (d : Digit) :
    value (ds ++ [d]) = value ds * 27 + d.val := by
  simp [value, List.foldl_append]

/-- Divide by 27 until the most significant digit is reached. -/
def digits (n : Nat) : List Digit :=
  if h : n < 27 then [⟨n, h⟩]
  else digits (n / 27) ++ [⟨n % 27, Nat.mod_lt _ (by decide)⟩]
termination_by n
decreasing_by exact Nat.div_lt_self (by omega) (by decide)

private theorem digits_nonempty (n : Nat) : digits n ≠ [] := by
  rw [digits]
  split <;> simp

theorem value_digits (n : Nat) : value (digits n) = n := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    rw [digits]
    split
    · simp [value]
    · rw [value_append_digit, ih (n / 27) (Nat.div_lt_self (by omega) (by decide))]
      dsimp
      omega

def encode (n : Nat) : String := String.ofList ((digits n).map glyph)

def decode (s : String) : Option Nat := do
  let ds ← s.toList.mapM readDigit
  if ds.isEmpty then none else some (value ds)

private theorem read_spelling (ds : List Digit) :
    (ds.map glyph).mapM readDigit = some ds := by
  induction ds with
  | nil => rfl
  | cons d ds ih => simp [List.mapM_cons, read_glyph, ih]

/-- Numeric round trip, for every natural number and its actual text spelling. -/
theorem decode_encode (n : Nat) : decode (encode n) = some n := by
  simp only [encode, decode, String.toList_ofList, read_spelling]
  simp [digits_nonempty, value_digits]

def add (x y : String) : Option String := do
  let a ← decode x
  let b ← decode y
  return encode (a + b)

theorem add_correct (x y : String) (a b : Nat)
    (hx : decode x = some a) (hy : decode y = some b) :
    (add x y).bind decode = some (a + b) := by
  simp [add, hx, hy, decode_encode]

theorem zero_spelling : encode 0 = "0" := by cbv
theorem z_plus_a : add "z" "a" = some "a0" := by cbv
theorem zz_plus_a : add "zz" "a" = some "a00" := by cbv
theorem leading_zero_collision :
    "0a" ≠ "a" ∧ decode "0a" = some 1 ∧ decode "a" = some 1 := by decide
theorem invalid_inputs : decode "" = none ∧ decode "1" = none := by decide

end Livnium.Base27

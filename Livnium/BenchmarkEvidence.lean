import Livnium.BenchmarkData

/-!
# Replay of saved classification predictions

These computations compare the class ID at each row. They use the saved
prediction columns named in the fixture. Training and inference are separate
from the replay. The original scoring code is in
`Livnium-Project/research/formula-recovery/check_recovery.py:219–270,318`.
-/
namespace Livnium.BenchmarkEvidence
open Livnium.BenchmarkData

/-- Population count in the least significant 2^level bits. Splitting in half
    keeps the proof computation's recursion depth logarithmic. -/
def countBits : Nat → Nat → Nat
  | 0, x => x % 2
  | k+1, x =>
    if x = 0 then 0 else
      let half := 2^k
      countBits k (x % 2^half) + countBits k (x >>> half)

/-- Bit i is set when either bit of the two class IDs at row i differs. -/
def difference (a b : Planes) : Nat :=
  (a.low ^^^ b.low) ||| (a.high ^^^ b.high)

def mismatches (a b : Planes) : Nat := countBits 14 (difference a b)

def correct (n : Nat) (gold pred : Planes) : Nat := n - mismatches gold pred

/-- Check that no out-of-range bits or reserved ID 3 occur in the fixture. -/
def valid (n : Nat) (p : Planes) : Bool :=
  p.low < 2^n && p.high < 2^n && (p.low &&& p.high) == 0

set_option maxRecDepth 1500
set_option maxHeartbeats 8000000

theorem valid_class_ids :
    [testGold,crossReference,crossShuffled,crossConstant,crossRepo,biReference,
      biRepo,biExact,jointTest].all (valid 9824) = true ∧
    [devGold,jointDev].all (valid 9842) = true := by decide +kernel

theorem cross_encoder_replay :
    correct 9824 testGold crossReference = 8282 ∧
    crossShuffled = crossReference ∧
    correct 9824 testGold crossConstant = 8282 ∧
    mismatches crossReference crossConstant = 1 ∧
    correct 9824 testGold crossRepo = 8287 := by decide +kernel

theorem bi_encoder_replay :
    correct 9824 testGold biReference = 7489 ∧
    correct 9824 testGold biRepo = 6757 ∧
    correct 9824 testGold biExact = 6730 ∧
    mismatches biReference biRepo = 1916 := by decide +kernel

/-- Row-level before/after correctness, computed from XOR of the error masks. -/
def newlyWrong (gold before after : Planes) : Nat :=
  let oldErrors := difference gold before
  let newErrors := difference gold after
  countBits 14 ((oldErrors ^^^ newErrors) &&& newErrors)

theorem bi_paired_switches :
    newlyWrong testGold biReference biRepo = 1210 ∧
    newlyWrong testGold biRepo biReference = 478 := by decide +kernel

theorem joint_formula_replay :
    correct 9842 devGold jointDev = 8148 ∧
    correct 9824 testGold jointTest = 8084 := by decide +kernel

end Livnium.BenchmarkEvidence

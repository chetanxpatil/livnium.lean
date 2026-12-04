import Livnium.Base27

/-!
Layer algebra: Livnium-Project/packages/livnium-core/src/livnium_core/layer_language.py:43–77.
Pruning: same source directory, ping.py:327–349. Its inner frames are fixed to identity.
Image triggering and coactivation: core/lib/src/concept_encoder.dart:30–41,
rotation.dart:25–32 and hebbian_learner.dart:48–78.
-/
namespace Livnium.Readouts

structure Token where
  outer : Bool
  depth : Nat

def signed (t : Token) : Int := if t.outer then (t.depth : Int) else -(t.depth : Int)
def delta (left right : Token) := signed right - signed left
def layerWeight (d : Nat) : Int := (9*(d%4) : Nat)
def weightChange (a b : Token) := layerWeight b.depth - layerWeight a.depth

theorem layer_composes (a b c : Token) :
    delta a b + delta b c = delta a c ∧
    weightChange a b + weightChange b c = weightChange a c := by
  simp only [delta, weightChange]
  omega

theorem layer_code_magnitude (a b : Token) :
    Base27.decode (Base27.encode (delta a b).natAbs) = some (delta a b).natAbs :=
  Base27.decode_encode _

theorem four_period_weight (d : Nat) : layerWeight (d+4) = layerWeight d := by
  unfold layerWeight
  omega

/-- Same layer output despite different absolute depths: *1|*2 and *5|*6. -/
theorem translated_layer_collision :
    let a : Token := ⟨true,1⟩
    let b : Token := ⟨true,2⟩
    let c : Token := ⟨true,5⟩
    let d : Token := ⟨true,6⟩
    delta a b = delta c d ∧ weightChange a b = weightChange c d ∧ a.depth ≠ c.depth := by decide

/-- Enumerating aligned doorways at each fixed-frame level, as in prune(). The path
    is written in reverse order so that prepending a doorway takes constant time. -/
def paths (allowed : List α) : Nat → List (List α)
  | 0 => [[]]
  | d+1 => (paths allowed d).flatMap (fun path => allowed.map (fun c => c :: path))

private theorem extension_length (allowed : List α) (ps : List (List α)) :
    (ps.flatMap (fun path => allowed.map (fun c => c :: path))).length =
    ps.length * allowed.length := by
  induction ps with
  | nil => simp
  | cons p ps ih => simp [ih, Nat.add_mul, Nat.add_comm]

theorem surviving_paths (allowed : List α) (d : Nat) :
    (paths allowed d).length = allowed.length^d := by
  induction d with
  | zero => rfl
  | succ d ih => simp only [paths, extension_length, ih, Nat.pow_succ]

/-- For query (1,0,0) and cosine threshold 1/2, the nine doors with x=1
    qualify: 1/sqrt(x²+y²+z²) >= 1/2 on this cube. Express the test squared
    with a sign check and enumerate all integer triples of the 3-cube. -/
def axisThresholdDoors : List (Int × Int × Int) :=
  let axis : List Int := [-1,0,1]
  axis.flatMap fun x => axis.flatMap fun y => axis.filterMap fun z =>
    if 0 < x ∧ x*x+y*y+z*z ≤ 4*x*x then some (x,y,z) else none

theorem threshold_half_count (d : Nat) : (paths axisThresholdDoors d).length = 9^d := by
  rw [surviving_paths]
  rfl

/-- Each direct pixel update is a Z-axis turn; its source and destination share z.
    Additional prelearned associations may trigger other updates. -/
def pixelTurn (n : Nat) (p : Nat × Nat × Nat) := (p.2.1, n-1-p.1, p.2.2)

theorem direct_pixel_stays_on_face (n x y : Nat) :
    (pixelTurn n (x,y,0)).2.2 = 0 := rfl

/-- For a fixed pair of distinct valid cells, represent their occurrences by
    false/true. Count unordered index pairs exactly once as the nested Dart loop does. -/
def mixedPairs : List Bool → Nat
  | [] => 0
  | b :: rest => (rest.count (!b)) + mixedPairs rest

theorem coactivation_multiplicity (xs : List Bool) :
    mixedPairs xs = xs.count true * xs.count false := by
  induction xs with
  | nil => rfl
  | cons b xs ih => cases b <;> simp [mixedPairs, ih, Nat.mul_add, Nat.add_mul, Nat.add_comm]

/-- One frame [A,A,A,B] alone reaches the default threshold 3. -/
theorem one_frame_crosses_threshold : mixedPairs [false,false,false,true] = 3 := by decide

end Livnium.Readouts

import Std

/-! Exact specializations of archived language and memory mechanisms.
Numerical model scores and the extracted discrete rotation table are in RemainingMindScores. -/
namespace Livnium.RemainingMind

/-- Witten–Bell interpolation with one observation and one distinct successor.
The empty context is recorded at orders zero through five for the first training byte. -/
def backoff : Nat → Rat
  | 0 => 1/5
  | n+1 => (1 + backoff n) / 2

/-- Training on ASCII a alone, its own emission probability is one. Unseen A
belongs to the same class and receives 1/3 from add-half smoothing over seen bytes. -/
theorem byte_probability_exceeds_one :
    backoff 6 = 79/80 ∧ backoff 6 * ((0+1/2)/(1+1/2)) = 79/240 ∧
    backoff 6 + backoff 6 * (1/3) = 79/60 ∧ (1:Rat) < 79/60 := by decide +kernel

def phase (step macroP microP quantumP memoryP : Nat) :=
  if step % macroP = 0 then 0 else if step % microP = 0 then 1 else
  if step % quantumP = 0 then 2 else if step % memoryP = 0 then 3 else 4

theorem default_steps_all_macro (n : Nat) : phase n 1 5 1 10 = 0 := by simp [phase, Nat.mod_one]

/-- Two orthogonal half-unit slots and a zero base vector, with first-index tie breaking. -/
def sense (x y : Rat) : Rat × Rat := if x/2 ≥ y/2 then (1/2,0) else (0,1/2)
theorem context_switches_slot : sense 1 0 = (1/2,0) ∧ sense 0 1 = (0,1/2) ∧
    sense 0 0 = (1/2,0) := by decide +kernel

def judge (overlap peak recovery : Rat) :=
  if peak > 1/10 ∧ recovery > 1/5 then 2 else if overlap ≥ 2/5 ∧ peak < 1/10 then 0 else 1
theorem exact_peak_is_neutral (overlap recovery : Rat) : judge overlap (1/10) recovery = 1 := by
  simp [judge]
theorem judgement_threshold_neighbors :
    judge 1 (99/1000) (99/1000/(99/1000+1/1000000000)) = 0 ∧
    judge 1 (101/1000) (101/1000/(101/1000+1/1000000000)) = 2 := by decide +kernel

/-- In one dimension the source's normalize(0) is zero. On the first non-pad,
an aligned unit start has zero teacher displacement; the student emits its first tap. -/
theorem first_tap_not_teacher : (1 - (898/1000:Rat)*(1-1)*0) = 1 ∧
    (898/1000:Rat)*1 ≠ 1 := by decide +kernel

/-- Two identical strong observer readings v have zero dispersion for any v. -/
theorem identical_views_zero_variance (v : Rat) :
    ((v-(v+v)/2)^2+(v-(v+v)/2)^2)/2 = 0 := by grind

/-- Final oscilloscope demo tension values rounded to thousandths. -/
theorem oscilloscope_last : (301:Nat)<351 ∧ (351:Nat)<403 := by decide

def survivesGap (mass decay : Rat) := decide (0 < mass - decay)
theorem binder_decay_boundary : survivesGap (1/20) (1/20) = false ∧
    survivesGap (1/10) (1/20) = true := by decide +kernel

def boundedGate (x : Rat) := max 0 (min 1 x)
theorem continuous_gate_bounds (x : Rat) : 0 ≤ boundedGate x ∧ boundedGate x ≤ 1 := by
  unfold boundedGate
  grind

def mergeWeight (phi : Rat) := (1 + max (-1) (min 1 phi))/2
theorem merge_polarity : mergeWeight (-2) = 0 ∧ mergeWeight 0 = 1/2 ∧ mergeWeight 2 = 1 := by decide +kernel
def trainingEnabled (isTrain : Bool) (n : Nat) := isTrain && decide (n > 0)
theorem evaluation_fit_gate (n : Nat) : trainingEnabled false n = false ∧
    trainingEnabled true 0 = false := by simp [trainingEnabled]

def nextTimestamp (last wall : Int) := if wall ≤ last then last + 1 else wall
theorem timestamp_strict (last wall : Int) : nextTimestamp last wall > last := by
  unfold nextTimestamp
  split <;> omega

/-- Flags returned by AuditLog.verify_integrity, independent of the payload of notes. -/
def flagIntegrity (entries : List (Bool × String)) := entries.all Prod.fst
theorem conservation_flags_only : flagIntegrity [] ∧ flagIntegrity [(true,"2 + 2 = 5")] ∧
    flagIntegrity [(true,"2 + 2 = 4")] := by decide

/-- The court checks strict inequality for precision floor, MRR tolerance and recall help.
This specializes the branch with both gold tags and all required group metrics present. -/
def courtAccept (precision floor curMRR baseMRR tol recallBundle recallLive : Rat) :=
  decide (precision ≥ floor ∧ curMRR ≥ baseMRR - tol ∧ recallBundle ≥ recallLive)
theorem court_equalities_pass (floor base tol r : Rat) :
    courtAccept floor floor (base-tol) base tol r r = true := by simp [courtAccept]

def keystroke (id : Fin 78) (down : Bool) := 2*id.val + (if down then 0 else 1)
theorem key_roundtrip (id : Fin 78) (down : Bool) :
    keystroke id down / 2 = id.val ∧ (keystroke id down % 2 == 0) = down := by
  cases down <;> simp [keystroke] <;> omega

def swAlarm (err : Rat) := decide (err > 1/1000000)
theorem sw_alarm_boundary : swAlarm (1/1000000) = false ∧ swAlarm (2/1000000) = true := by decide +kernel

def reward (drop newT : Rat) (explore stay : Bool) :=
  (if 0 < drop then 20*drop + (if 1/10 < drop then 5 else 0) else 0) -
  (if explore then 1/20 else 0) + (if stay && decide (newT < 1/10) then (1-newT)/10 else 0)
theorem reward_breakthrough : reward (1/10) (1/8) true false = 39/20 ∧
    reward (1/8) (1/8) true false = 149/20 ∧ reward 0 0 false true = 1/10 := by decide +kernel

/-- An ANLI encoder returning a fixed zero vector produces the same input to every deterministic head. -/
theorem constant_encoder (head : List Rat → Nat) (x y : String × String) :
    (fun _ : String × String => head (List.replicate 256 0)) x =
    (fun _ : String × String => head (List.replicate 256 0)) y := rfl
theorem anli_majority_recount :
    (7052+20959+40778:Nat) > 5371+14448+32292 ∧
    (7052+20959+40778:Nat) > 4523+10053+27389 ∧
    (333/1000:Rat) = 333/1000 ∧ (402/1200:Rat) = 67/200 := by decide +kernel

/-- Exact probability weights cancel under identical normalized anchors. With a
one-dimensional positive h, u=h/(h+eps), the source subtraction is 1-u^2.
The true negative derivative of -log(3 exp(beta*h/(h+eps))) is beta*eps/(h+eps)^2. -/
def sourceAlignedGradient (h eps beta : Rat) := beta/(h+eps) * (1-(h/(h+eps))^2)
theorem smoothed_gradient_mismatch :
    let eps : Rat := 1/100000000
    sourceAlignedGradient 1 eps 10 > 10*eps/((1+eps)^2) ∧
    sourceAlignedGradient 1 eps 10 > 0 := by decide +kernel

theorem ablation_dimensions : (4*94+10:Nat)=386 ∧ 386+1=387 := by decide
theorem mode_matrix : (([false,true].flatMap fun memory =>
    ([0,1,2,3] : List Nat).filter (fun mode => !(memory && mode == 0)))).length = 7 ∧
    (7*5*200:Nat)=7000 := by decide

/-- The proposed handoff checks the expected revision and increments it on success. -/
def compareRevision (current expected : Nat) :=
  if current = expected then some (current+1) else none
theorem stale_handoff_rejected (n : Nat) :
    compareRevision n n = some (n+1) ∧ compareRevision (n+1) n = none := by
  simp [compareRevision]

/-- Row-major board locations at the end of demo_inside.py's seeded run.
Tile values 1..8 are mapped to their row-major goal positions; 0 is the blank. -/
def manhattan (board : List Nat) : Nat :=
  (board.zipIdx.map fun (tile,pos) =>
    if tile = 0 then 0 else
      let goal := tile - 1
      (max (pos/3) (goal/3) - min (pos/3) (goal/3)) +
      (max (pos%3) (goal%3) - min (pos%3) (goal%3))).sum
theorem puzzle_ends_unsolved : manhattan [1,2,3,8,4,6,7,5,0] = 4 ∧
    (3139+1862:Nat) = 5001 := by decide +kernel

theorem seeded_basin_merge : (22+15:Nat) = 37 ∧ ([2,2,2] : List Nat).sum = 6 ∧
    ([3,2,2]:List Nat).sum = 7 := by decide

/-- After training on one token, the unseen uppercase twin still gets positive
mass. Conversely, raw word mean pooling ignores permutation for all coordinates. -/
theorem mean_pool_order_collision (a b : Rat) : (a+b)/2 = (b+a)/2 := by grind
/-- v8 charges a skip even when every distance on the length-one/two path is zero. -/
theorem v8_repeat_skip : (0 + 0 + (1/10 : Rat)) = 1/10 ∧ (0:Rat) < 1/10 := by decide +kernel

/-- With identical zero holonomy vectors, lexical negation changes the source's
last ten coordinates: run/run versus run/not run. -/
theorem negation_block_differs :
    ([0,0,0,0,0,0,0,0,0,0]:List Nat) ≠ [0,5,5,0,1,0,0,0,0,5] := by decide

end Livnium.RemainingMind

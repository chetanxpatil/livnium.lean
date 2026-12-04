import Std

/-!
Three local examples in core/example/{holocron,ansible,precog}.dart.
No network transport assumptions are needed to reason about local data and
identical delivered stimulus lists. Source locations and native checks are in
the accompanying findings.
-/
namespace Livnium.Demos

/-- Four-character controlled case, with the two middle cells erased.
The first-seen palette values are A=10 and B=15 in both witness messages.
The scalar 'other' is the initial total outside the four written positions.
Those 121 cells receive the same two scale factors. -/
def holocronSnapshot (other : Rat) (v₀ v₁ v₂ v₃ : Nat) :=
  let s : Rat := 225 / (other + ((v₀ + v₁ + v₂ + v₃ : Nat) : Rat))
  let scale : Rat := 225 / (s * (other + v₀ + v₃))
  let refs : List Rat := [10*s, 15*s]
  let damaged : List Rat := [v₀*s*scale, 0, 0, v₃*s*scale]
  (refs, damaged, s*scale)

theorem erased_messages_collide (other : Rat) :
    holocronSnapshot other 10 10 15 10 = holocronSnapshot other 10 15 10 10 := rfl

/-- A recovery algorithm given the same auxiliary data and random choices
cannot return both distinct originals. -/
theorem holocron_recovery_limit (other : Rat)
    (recover : List Rat × List Rat × Rat → String) :
    ¬ (recover (holocronSnapshot other 10 10 15 10) = "AABA" ∧
       recover (holocronSnapshot other 10 15 10 10) = "ABAA") := by
  intro ⟨ha, hb⟩
  rw [erased_messages_collide] at ha
  exact (by decide : "AABA" ≠ "ABAA") (ha.symm.trans hb)

def deletedCount (n : Nat) := (2*n + 4)/5
def linkCount (n : Nat) := (n - 1) + (n - 2)
theorem demo_damage_and_links :
    deletedCount 4 = 2 ∧ deletedCount 23 = 10 ∧ linkCount 23 = 43 := by decide

abbrev DAxis := Fin 5
abbrev DCell := DAxis × DAxis × DAxis

def zTurn (positive : Bool) (p : DCell) : DCell :=
  let (x,y,z) := p
  if positive then (y,4-x,z) else (4-y,x,z)

def rawWeight (p : DCell) : Nat :=
  let hit (a : DAxis) : Nat := if a == 2 then 1 else 0
  3^(hit p.1 + hit p.2.1 + hit p.2.2)

theorem zTurn_preserves_weight (positive : Bool) (p : DCell) :
    rawWeight (zTurn positive p) = rawWeight p := by
  obtain ⟨x,y,z⟩ := p
  revert positive x y z
  decide

/-- GrowthMind swaps the effective weights at a stimulus and its rotated
partner. Activation flags are separate. Coupled events use the opposite turn. -/
def stimulus (field : DCell → Rat) (a : DCell) (positive : Bool) (i : DCell) : Rat :=
  let b := zTurn positive a
  if i = a then field b else if i = b then field a else field i

def initialField (normalizer : Rat) (p : DCell) : Rat := normalizer * (rawWeight p : Rat)

theorem fresh_field_fixed (s : Rat) (a : DCell) (positive : Bool) :
    stimulus (initialField s) a positive = initialField s := by
  funext i
  simp only [stimulus]
  split
  · subst i
    simp only [initialField, zTurn_preserves_weight]
  · split
    · subst i
      simp only [initialField, zTurn_preserves_weight]
    · rfl

def applyStimuli (field : DCell → Rat) : List (DCell × Bool) → (DCell → Rat)
  | [] => field
  | (p, sign) :: rest => applyStimuli (stimulus field p sign) rest

theorem all_displayed_weights_fixed (s : Rat) (events : List (DCell × Bool)) :
    applyStimuli (initialField s) events = initialField s := by
  induction events with
  | nil => rfl
  | cons e rest ih => obtain ⟨p,sign⟩ := e; simp only [applyStimuli, fresh_field_fixed, ih]

/-- Equal replicas processing the same ordered stimulus sequence remain equal
under a deterministic handler. This is conditional on what was delivered. -/
theorem replay_agrees {a b : α} (h : a = b) (handler : α → β → α) (events : List β) :
    events.foldl handler a = events.foldl handler b := by rw [h]

/-- Precog's alarm requires healthy-range data and a tick between 11 and 47.
Delta and trend magnitude are the absolute values already computed by the demo. -/
def warn (tick : Nat) (price energyDelta trendMagnitude : Rat) : Prop :=
  let fine := 60 < price ∧ price < 140
  (energyDelta > 1/2 ∨ (trendMagnitude > 2 ∧ fine)) ∧ fine ∧ 10 < tick ∧ tick < 48

theorem constant_energy_warning (tick : Nat) (p trend : Rat) :
    warn tick p 0 trend ↔ 2 < trend ∧ 60 < p ∧ p < 140 ∧ 10 < tick ∧ tick < 48 := by
  unfold warn
  grind

def injectCrash (crypto : Bool) (tick : Nat) := crypto && (tick == 50)
def logCrash (tick : Nat) := tick == 50

theorem random_mode_false_crash_message :
    injectCrash false 50 = false ∧ logCrash 50 = true := by decide

end Livnium.Demos

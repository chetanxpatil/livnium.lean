import Std

/-! Exact controls from the atlas entries. Integer or rational arithmetic models the named
source operation. Results involving native floating-point code are compared separately. -/
namespace Livnium.RemainingScience

abbrev Cell := Nat × Nat × Nat

private def cube : List Cell := (List.range 3).flatMap fun x =>
  (List.range 3).flatMap fun y => (List.range 3).map fun z => (x,y,z)
private def halfTurn (p : Cell) : Cell := (2-p.1, 2-p.2.1, p.2.2)
private def diff (x y : Nat) := (x-y)+(y-x)
private def distance (p q : Cell) := diff p.1 q.1 + diff p.2.1 q.2.1 + diff p.2.2 q.2.2
private def homeCost (p q : Cell) :=
  (diff p.1 q.1)^2 + (diff p.2.1 q.2.1)^2 + (diff p.2.2 q.2.2)^2

/-- The transcript's two task energies distinguish a rigid rotation differently. -/
theorem half_turn_energies :
    (cube.all fun p => cube.all fun q =>
       distance p q != 1 || distance (halfTurn p) (halfTurn q) == 1) = true ∧
    (cube.map fun p => homeCost p (halfTurn p)).sum = 144 := by decide +kernel

private def ledgerAccepts (v n : Option Int) := v.isSome && n.isSome

/-- The archived base ledger checks presence, including across unequal norms. -/
theorem kernel_ledger_accepts_changed_norm :
    (ledgerAccepts (some 1) (some 1) && ledgerAccepts (some 2) (some 2)) = true ∧
    (1:Int) ≠ 2 := by decide +kernel

/-- Work in units of a single active phase. Its magnitude is 1/√2. Squaring
the two positive thresholds gives these exact integer comparisons. -/
def adder (a b : Bool) : Bool × Bool :=
  let x : Int := if a then 1 else 0
  let y : Int := if b then 1 else 0
  (decide (100*(x-y)^2 > 2), decide ((x+y)^2 > 2))

theorem one_bit_adder (a b : Bool) :
    adder a b = (xor a b, a && b) := by cases a <;> cases b <;> decide

private def ringStep (n k i : Nat) := (i+k)%n

theorem ring_roundtrip (n i k : Nat) (hi : i < n) (hk : k < n) :
    ringStep n (n-k) (ringStep n k i) = i := by
  unfold ringStep
  rw [Nat.mod_add_mod]
  have balance : i + k + (n - k) = i + n := by omega
  simp [balance, Nat.mod_eq_of_lt hi]

theorem ring_ledger (n : Nat) : (0 :: List.replicate n 9).sum = 9*n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [List.sum_cons, Nat.zero_add] at *
    simp [List.replicate_succ, ih, Nat.mul_succ, Nat.add_comm]

/-- A tracker first seen at frame 1 survives through frame 10 even after eight
absences (window 10). On its second sighting the archived age gate emits it. -/
theorem gapped_tracker :
    (9-1:Nat) ≤ 2*10 ∧ (10-1+1:Nat) ≥ 10 ∧ (2:Nat) < 10 := by decide +kernel

def collapseStep (q b w rate : Rat) := q + rate*w*(b-q)

theorem collapse_residual (q b w rate : Rat) :
    collapseStep q b w rate - b = (1-rate*w)*(q-b) := by
  unfold collapseStep
  grind

theorem collapse_can_overshoot :
    collapseStep 1 0 30 (1/10) = -2 ∧ collapseStep (-2) 0 30 (1/10) = 4 := by decide +kernel

private def policyAdd (entry : Option Int) (delta : Int) := some (entry.getD 0 + delta)

theorem policy_undo_existing (count delta : Int) :
    policyAdd (policyAdd (some count) delta) (-delta) = some count := by simp [policyAdd] <;> omega

theorem policy_absent_key (delta : Int) :
    policyAdd (policyAdd none delta) (-delta) = some 0 ∧
    policyAdd (policyAdd none delta) (-delta) ≠ none := by simp [policyAdd] <;> omega

def ceiling (base alpha polarity : Rat) := base*(1+alpha*polarity)

theorem governor_does_not_force_prune :
    ceiling 1 (7/10) 0 = 1 ∧ ceiling 1 (7/10) 1 = 17/10 ∧
    (1/2 : Rat) ≤ ceiling 1 (7/10) 0 ∧ (1/2 : Rat) ≤ ceiling 1 (7/10) 1 := by decide +kernel

def cnot (p : Bool × Bool) := (p.1, xor p.1 p.2)

theorem cnot_is_involution (p : Bool × Bool) : cnot (cnot p) = p := by
  obtain ⟨a,b⟩ := p
  cases a <;> cases b <;> rfl

theorem cnot_not_idempotent :
    cnot (true,false) = (true,true) ∧ cnot (cnot (true,false)) = (true,false) ∧
    cnot (cnot (true,false)) ≠ cnot (true,false) := by decide +kernel

theorem shared_seed_replay (step : α → β → α) (state : α) (inputs : List β) (receiver : α)
    (same : receiver = state) : inputs.foldl step receiver = inputs.foldl step state := by rw [same]

/-- Fix the shared classical seed. Four possible messages cannot reproduce
all five possible independently chosen inputs. -/
theorem two_bits_miss_fifth (decode : Fin 4 → Fin 5) :
    ∃ missing : Fin 5, ∀ message, decode message ≠ missing := by
  have four : ∀ a b c d : Fin 5, ∃ x : Fin 5, a ≠ x ∧ b ≠ x ∧ c ≠ x ∧ d ≠ x := by decide +kernel
  obtain ⟨x,ha,hb,hc,hd⟩ := four (decode 0) (decode 1) (decode 2) (decode 3)
  refine ⟨x, fun m => ?_⟩
  have cases : m = 0 ∨ m = 1 ∨ m = 2 ∨ m = 3 := by omega
  rcases cases with rfl | rfl | rfl | rfl <;> assumption

/-- The archive subtracts 3 in unsigned 8-bit arrays, before conversion to float. -/
def rawCoordinate (v : Nat) := (v + 256 - 3) % 256
def byteGrid (b : Nat) : Nat × Nat × Nat :=
  let v := b % 49
  (rawCoordinate (v%7), rawCoordinate (v/7), rawCoordinate (v/49))

theorem byte_grid_collision :
    byteGrid 0 = (253,253,253) ∧ byteGrid 49 = byteGrid 0 ∧ (0:Nat) ≠ 49 := by decide +kernel

theorem byte_grid_period (b : Nat) : byteGrid (b+49) = byteGrid b := by simp [byteGrid]

/-- Reported table cells are rounded to four decimals, in units of 1/10000. -/
theorem saved_noun_comparison :
    (3002:Int) < 3151 ∧ (4373:Int) < 4460 ∧ (4460:Int) < 8203 ∧
    (-196:Int) < 0 ∧ (0:Int) < 364 := by decide +kernel

/-- The first round has unit affinities. At positive total power each candidate
receives its own initial power, independently of the reported observation. -/
theorem first_election (a b : Rat) (total : a+b ≠ 0) :
    a*(a/(a+b)) + b*(a/(a+b)) = a ∧
    a*(b/(a+b)) + b*(b/(a+b)) = b := by constructor <;> grind

def eligible (judges : List Bool) := if judges.all id then judges.map (fun _ => true)
  else judges.map Bool.not

theorem judges_only_fallback :
    eligible [true] = [true] ∧ eligible [true,true] = [true,true] ∧
    eligible [true,false] = [false,true] := by decide +kernel

def median3 (a b c : Int) := max (min a b) (min (max a b) c)

theorem majority_reports :
    median3 0 5 5 = 5 ∧ ([0,5,5] : List Int).filter (fun v => decide (2*v.natAbs < 5)) = [0] := by
  decide +kernel

theorem indistinguishable_truths (estimate : List Int → Int) :
    estimate [0,5,5] ≠ 0 ∨ estimate [0,5,5] ≠ 5 := by omega

/-- The legacy board encoder reads piece symbols and squares only. The two
records differ in the side to move yet supply exactly the same placement. -/
theorem chess_turn_omitted (encodePieces : α → β) (placement : α) :
    let encode := fun record : α × Bool => encodePieces record.1
    (placement,true) ≠ (placement,false) ∧
      encode (placement,true) = encode (placement,false) := by simp

end Livnium.RemainingScience

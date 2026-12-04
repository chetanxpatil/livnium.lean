import Std

/-!
Exact rules and concrete historical counterexamples. Source paths, fixture hashes
and the distinction between source replays and universal statements are in the
historical verification report.
-/
namespace Livnium.ArchiveMemoryNext

/-- The squared-distance difference from the two antipodal anchors (a,a) and (−a,−a). -/
theorem antipodal_boundary (a x y : Rat) :
    (x+a)^2+(y+a)^2 - ((x-a)^2+(y-a)^2) = 4*a*(x+y) := by grind

/-- W/L/D at beta 0.25 and 0.5 from seed 42, 500 online games at each setting. -/
theorem beta_tradeoff :
    (135+142+223 = 500) ∧ (1+26+473 = 500) ∧ (1 < 135) ∧ (26 < 142) ∧ (223 < 473) := by decide +kernel

/-- The controller reads O's bad reputation. The learning path only decays X.
The O reinforce step subtracts a nonnegative redemption, flooring at zero. -/
def oKarma (old redeem : Rat) := max 0 (old - redeem)
theorem o_stays_zero (redemptions : List Nat) :
    redemptions.foldl (fun x (n : Nat) => oKarma x (n:Rat)) 0 = 0 := by
  induction redemptions with
  | nil => rfl
  | cons a as ih =>
    have hz : oKarma 0 (a:Rat) = 0 := by unfold oKarma; grind
    simpa [List.foldl_cons,hz] using ih

theorem warm_online_regression :
    ([97,102,96,113,66] : List Nat).sum = 474 ∧
    ([54,58,0,74,93] : List Nat).sum = 279 ∧ 66 < 93 := by decide +kernel

/-- Frozen replay with identical per-game seeds, five separately trained starts. -/
theorem frozen_paired_wins :
    ([97,103,101,112,79] : List Nat).sum = 492 ∧
    ([4,2,4,5,2] : List Nat).sum = 17 := by decide +kernel

structure Anchor where
  center : List Int
  harm : Nat
  deriving DecidableEq
def receipt (digest : List (List Int) → α) (xs : List Anchor) := digest (xs.map Anchor.center)

theorem receipt_omits_harm (digest : List (List Int) → α) (c : List Int) (h : Nat) :
    let before := [Anchor.mk c h]
    let after := [Anchor.mk c (h+1)]
    before ≠ after ∧ receipt digest before = receipt digest after := by
  simp [receipt]

inductive Status where | provisional | promoted | quarantined deriving DecidableEq
def court (s : Status) (bad qualified : Bool) : Status :=
  if s = .promoted then s else if bad then .quarantined else if qualified then .promoted else s

theorem promoted_absorbing (events : List (Bool × Bool)) :
    events.foldl (fun s ev => court s ev.1 ev.2) .promoted = .promoted := by
  induction events with
  | nil => rfl
  | cons ev more ih => simpa [List.foldl_cons,court] using ih

def wrapperDecay (xs : List Nat) := xs.map (· + 1)
theorem two_anchor_harm : wrapperDecay [0,0] = [1,1] ∧ wrapperDecay [0,0] ≠ [1,0] := by decide +kernel

/-- The three archived gold queries name exactly one ID, encoded here as index zero. -/
theorem constant_gold_matches :
    ([0,0,0] : List Nat).all (· == 0) = true ∧
    ([true,false,true] : List Bool).map (fun _ => (0:Nat)) = [0,0,0] := by decide +kernel

/-- The first key in the original tuple is alpha, ahead of ages and identity. -/
theorem pruning_key_first (low high age₁ age₂ t₁ t₂ id₁ id₂ : Nat) (h : low < high) :
    Prod.Lex (· < ·) (Prod.Lex (· < ·) (Prod.Lex (· < ·) (· < ·)))
      (low,age₁,t₁,id₁) (high,age₂,t₂,id₂) := by exact Prod.Lex.left _ _ h

theorem pruning_counts :
    (374-199)+(342-0)=517 ∧ (199/374:Rat) > 5320/10000 ∧ (199/374:Rat) < 5322/10000 := by decide +kernel

/-- Absolute difference from the pivot, on retained edges above 0.40. -/
def tension (a : Rat) := if a < 38/100 then 38/100-a else a-38/100
def stability (a : Rat) := a*(1-tension a)

theorem tension_increases (a b : Rat) (h : 2/5 < a) (h' : a < b) : tension a < tension b := by
  simp [tension]; grind

theorem stability_square (a : Rat) (h : 2/5 < a) :
    stability a = (69/100:Rat)^2 - (a-69/100)^2 := by
  simp [stability,tension]; grind

theorem stronger_less_stable : (69/100:Rat) < 1 ∧ stability (69/100) > stability 1 := by decide +kernel

/-- Metadata-only hashing the cell sequence cannot capture changed weights. -/
theorem cache_collision (hash : List Char → α) :
    let cells := ['a']
    let val := fun w : Int => w * (0-13)
    hash cells = hash cells ∧ val 1 = -13 ∧ val 2 = -26 ∧ val 1 ≠ val 2 := by exact ⟨rfl, by decide, by decide, by decide⟩

/-- The store calls the newly archived prefix part of its total_count. -/
theorem spill_count (live cap archived : Nat) :
    archived + (live-cap) + min live cap = archived + live := by omega
theorem reported_total_example :
    50-10 = 40 ∧ (40:Nat) ≠ 50 ∧ (40+10:Nat) = 50 := by decide +kernel

/-- For a loss reading only logits and labels, the observer state is irrelevant. -/
theorem observed_loss_eq (criterion : α → β → γ) (logits : α) (labels : β) (m n : δ) :
    (fun _ : δ => criterion logits labels) m = (fun _ : δ => criterion logits labels) n := rfl

/-- Source uses the two measurement bits to correct the unnormalized Bob branch.
Common scalars and the positive branch normalization are suppressed. The pair can
contain a real OR imaginary coordinate. Applying to both covers complex inputs. -/
def bob (a b : Rat) (m0 m1 : Bool) : Rat × Rat :=
  match m0,m1 with
  | false,false => (a,b)
  | false,true => (b,a)
  | true,false => (a,-b)
  | true,true => (-b,a)
def correction (m0 m1 : Bool) (p : Rat × Rat) : Rat × Rat :=
  let q := if m1 then (p.2,p.1) else p
  if m0 then (q.1,-q.2) else q
theorem all_bob_branches (a b : Rat) (m0 m1 : Bool) :
    correction m0 m1 (bob a b m0 m1) = (a,b) := by
  cases m0 <;> cases m1 <;> simp [bob,correction]

theorem governor_reversal :
    (994-628:Nat)=366 ∧ (526-332:Nat)=194 ∧ (366/994:Rat) < 194/526 := by decide +kernel

theorem vocab_row_alias :
    (["<pad>","<unk>","amber"] : List String)[2]? = some "amber" ∧
    (["<pad>","<unk>","blue"] : List String)[2]? = some "blue" ∧
    (["<pad>","<unk>","amber"] : List String)[2]? ≠ some "blue" := by decide +kernel

/-- Product-state amplitudes (1/2,1/2,1/2,1/2). The source fallback caps
2(|b|+|c|) at one; the exact real pure-state concurrence is 2|ad−bc|. -/
theorem separable_concurrence_counterexample :
    let v : Rat := 1/2
    (min 1 (2*(v+v)) : Rat) = 1 ∧ 2*(v*v-v*v)=0 := by decide +kernel

abbrev ghz3 (v : Bool × Bool × Bool) := v.1 = v.2.1 ∧ v.2.1 = v.2.2
theorem geometric_illegal : ¬ghz3 (true,true,false) ∧ (508+492:Nat)=1000 := by decide +kernel

/-- A product of local pairs gives a rank-one coefficient table (zero minor).
A Bell state has nonzero diagonal and zero off-diagonal, even ignoring normalization. -/
theorem local_states_miss_bell (a b c d : Rat) :
    ¬(a*c = 1 ∧ a*d = 0 ∧ b*c = 0 ∧ b*d = 1) := by
  rintro ⟨h₁,h₂,_,h₄⟩
  have h : (a*c)*(b*d) = (a*d)*(b*c) := by grind
  rw [h₁,h₂,h₄] at h
  grind

/-- Two Bell pairs crossing a single cut induce the 4×4 identity coefficient
pattern (common scalar suppressed), with four linearly independent rows. -/
def twoBellCoefficients (x : Fin 4 → Rat) (j : Fin 4) :=
  x 0 * (if j=0 then 1 else 0) + x 1 * (if j=1 then 1 else 0) +
  x 2 * (if j=2 then 1 else 0) + x 3 * (if j=3 then 1 else 0)
theorem two_bells_independent (x : Fin 4 → Rat) (h : ∀ j, twoBellCoefficients x j = 0) :
    ∀ j, x j = 0 := by
  intro j
  have fj : j=0 ∨ j=1 ∨ j=2 ∨ j=3 := by omega
  rcases fj with h'|h'|h'|h' <;> subst j
  · simpa [twoBellCoefficients,Rat.add_zero,Rat.zero_add] using h 0
  · simpa [twoBellCoefficients,Rat.add_zero,Rat.zero_add] using h 1
  · simpa [twoBellCoefficients,Rat.add_zero,Rat.zero_add] using h 2
  · simpa [twoBellCoefficients,Rat.add_zero,Rat.zero_add] using h 3

theorem sat_mark_scan (n : Nat) (oracle : Nat → Bool) :
    ((List.range (2^n)).map oracle).length = 2^n := by simp

def reverseControlled (x : Bool × Bool × Bool) : Bool × Bool × Bool :=
  (x.1 ^^ x.2.2, x.2.1, x.2.2)
theorem reverse_cnot : reverseControlled (false,false,true) = (true,false,true) ∧
    (false,false,true) ≠ (true,false,true) := by decide +kernel

theorem dense_27_payload : (2^27*16:Nat) = 2147483648 ∧ (2^27*8:Nat)=1073741824 := by decide +kernel

def accept (old proposed : Rat) := if proposed ≤ old then proposed else old
theorem accepted_cost_never_increases (old proposed : Rat) : accept old proposed ≤ old := by
  unfold accept; split <;> grind

/-- Two equally scoring distinct states form an accepted cycle under ≤. -/
theorem equal_cost_cycle (cost : Bool → Rat) (h : cost false = cost true) :
    cost true ≤ cost false ∧ cost false ≤ cost true ∧ false ≠ true := by grind

/-- The exposure of a corner is indifferent to an independent binary payload. -/
theorem same_exposure_distinct_payload :
    ¬ ∃ decode : Nat → Bool, ∀ b : Bool, decode (1+1+1) = b := by
  rintro ⟨d, h⟩
  have := (h false).symm.trans (h true)
  contradiction

theorem euphoria_unreachable (a : Rat) (upper : a ≤ 1) (pos : 2/5 ≤ a) :
    tension a < 4/5 := by simp [tension]; grind

/-- The numbers drawn on this chart are literal constants. -/
theorem plotted_ratios :
    (7384/380:Rat) > 19 ∧ (7384/380:Rat) < 20 ∧ (499/(523/10):Rat) > 9 := by decide +kernel

/-- The Potts update only replaces the best-so-far at a strictly greater score. -/
def bestFrom (best : Nat × Int) (candidates : List (Nat × Int)) : Nat × Int :=
  candidates.foldl (fun old next => if next.2 > old.2 then next else old) best
theorem tied_field_keeps_first (ks : List Nat) (v : Int) :
    bestFrom (0,v) (ks.map (fun i => (i,v))) = (0,v) := by
  induction ks with
  | nil => rfl
  | cons k ks ih => simpa [bestFrom] using ih

theorem sdk_gap (minor : Nat) : 3 ≤ minor ∧ minor < 6 ↔ minor = 3 ∨ minor = 4 ∨ minor = 5 := by omega

theorem orphan_arithmetic :
    ([503,490,487,412,207,144] : List Nat).sum = 2243 ∧ 9824-2243=7581 ∧
    (7581/9824:Rat) > 7716/10000 ∧ (7581/9824:Rat) < 7718/10000 := by decide +kernel

theorem zip_reconciliation :
    (1691+10+20:Nat)=1721 ∧ (1691+10+12:Nat)=1713 ∧ (1691+10:Nat)=1701 := by decide +kernel


/-- The ideal source circuit, before its last Hadamard, has support when
the entangled pair bits agree, after undoing CNOT from the input to its neighbor. -/
def beforeLastH (a b : Rat) (x y z : Bool) : Rat :=
  if (y ^^ x) = z then (if x then b else a) else 0

/-- Omit the common 1/2 from the two Hadamards. Classical outcomes select two entries. -/
def circuitBranch (a b : Rat) (m0 m1 z : Bool) :=
  beforeLastH a b false m1 z +
    (if m0 then -(beforeLastH a b true m1 z) else beforeLastH a b true m1 z)

theorem circuit_to_bob (a b : Rat) (m0 m1 : Bool) :
    (circuitBranch a b m0 m1 false,circuitBranch a b m0 m1 true) = bob a b m0 m1 := by
  cases m0 <;> cases m1 <;> simp [circuitBranch,beforeLastH,bob,Rat.add_zero,Rat.zero_add]

def narrativeLead : List Char := ['T','h','i','s',' ','s','e','n','t','e','n','c','e',' ','i','n','t','r','o','d','u','c','e','s',' ','t','h','e',' ','e','x','p','e','r','i','m','e','n','t']
theorem narrator_same_lead :
    let x := narrativeLead ++ ['.',' ','I','t',' ','s','u','c','c','e','e','d','e','d','.']
    let y := narrativeLead ++ ['.',' ','I','t',' ','f','a','i','l','e','d','.']
    x ≠ y ∧ x.takeWhile (· != '.') = y.takeWhile (· != '.') := by decide +kernel

/-- Order of the date labels preserved in the transcript and archived verification report.
YYYYMMDD integers compare dates within the same calendar year. -/
theorem archived_date_labels :
    (20250214:Nat) < 20250303 ∧ (20250303:Nat) < 20251123 ∧ (20251123:Nat) < 20251212 := by decide

theorem depth_spelling_witness : ('1'.isDigit = true) ∧ ('0'.isDigit = true) ∧
    ('¹'.isDigit = false) ∧ (1:Nat) ≠ (10*1 + 0) := by decide +kernel

end Livnium.ArchiveMemoryNext

import Std

/-!
Exact mechanisms and counterexamples for the historical language cards.
The companion archive record links each result to its original source, numeric
control or stored data. These exact models do not silently equate real arithmetic
and arbitrary floating-point reductions.
-/
namespace Livnium.HistoricalLanguageNext

/-- A signed threshold splits the saved SimLex labels into fitting constraints.
    A disclosed test pair's own human score can set its training relation. -/
def relation (rating : Nat) : Int := if rating ≥ 8 then 1 else if rating ≤ 2 then -1 else 0

theorem rating_changes_constraint : relation 9 = 1 ∧ relation 1 = -1 ∧ relation 5 = 0 := by decide

/-- The smallest of 20 randomly permuted layouts beat the source, in the
original experiment's Spearman correlations rounded to four decimal places. -/
theorem layout_rank_boundary (value : Int) (h : -1024 ≤ value) : -1133 < value := by omega

/-- Original ECW context coefficient times displacement toward the context. -/
def contextStep (target ctx mass rate cos : Rat) : Rat :=
  target + rate * mass * (38/100 - cos) * (ctx-target)

theorem context_pivot (target ctx mass rate : Rat) :
    contextStep target ctx mass rate (38/100) = target := by unfold contextStep; grind

theorem zero_context_mass (target ctx rate cos : Rat) :
    contextStep target ctx 0 rate cos = target := by unfold contextStep; grind

/-- Orthogonal i=(1,0), j=(0,1), simultaneous source positive updates;
k is learning rate times positive force. -/
theorem paired_positive_dot (k : Rat) :
    (1+k)*(-k)+(-k)*(1+k) = -(2*k*(1+k)) := by grind

theorem positive_pushes_apart :
    (1+(1/10:Rat))*(-1/10)+(-1/10)*(1+1/10) = -11/50 ∧ (-11/50:Rat)<0 := by decide +kernel

/-- Pre-normalization coordinate of the shard-end student/seed blend. -/
theorem seed_mix_difference (student seed : Rat) :
    (1/20)*student+(19/20)*seed-seed = (student-seed)/20 := by grind

/-- Letter sums used before vector normalization, for any choice of letter vectors. -/
theorem anagram_coordinates (lookup : Char → Int) (s t : List Char) (h : s.Perm t) :
    (s.map lookup).sum = (t.map lookup).sum := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [ih]
  | swap => simp [Int.add_left_comm]
  | trans _ _ ih jh => exact ih.trans jh

/-- Alignment path for [A] and [A,A] visits both positions at zero cost. -/
theorem repeated_token_dtw :
    ([0,0] : List Nat).sum = 0 ∧ (['a'] : List Char) ≠ ['a','a'] := by decide

/-- Re-creating the classifier for each input makes the subsequent local update
irrelevant to every emitted prediction. The encoder/shared state is fixed. -/
def reinitTrace (predict : α → σ → β) (after : α → σ → σ) (init : σ) :
    List α → List β
  | [] => []
  | a :: rest =>
    let label := predict a init
    let _local := after a init
    label :: reinitTrace predict after init rest

theorem discarded_updates (predict : α → σ → β) (after : α → σ → σ)
    (init : σ) (rows : List α) : reinitTrace predict after init rows =
      rows.map (fun a => predict a init) := by
  induction rows with
  | nil => rfl
  | cons _ _ ih => simp [reinitTrace, ih]

/-- Agreement tallies stored for the historical self-generated geometry targets. -/
theorem generated_labels_recount :
    3336+3329+3323=9988 ∧ 3154+81+178=3413 ∧ 100*3413 < 35*9988 ∧
      100*81 < 3*3329 := by decide

def answerBits (answer : Fin 3) : List Nat :=
  (List.finRange 3).map fun k => if answer = k then 1 else 0

theorem answer_recovered : ∀ k : Fin 3, (answerBits k).idxOf 1 = k.val := by decide

/-- For every unmodified text feature list a planted class can be recovered. -/
theorem appended_answer (base : List Nat) (k : Fin 3) :
    ((base ++ answerBits k).drop base.length).idxOf 1 = k.val := by simp [answer_recovered]

/-- Eight-byte little-endian MD5 prefixes transcribed from the original bucket function.
    The native sparse rows for these two distinct words compare exactly equal. -/
def bucket (digestPrefix : Nat) := digestPrefix % 19683

theorem young_to_bucket_collision : bucket 12550115273298876662 = 12317 ∧ bucket 3857533484082050561 = 12317 ∧ "young" ≠ "to" := by decide +kernel

/-- With no history the archived base model assigns each byte probability 1/256.
A scalar ideal length for a one-byte message cannot identify its byte. -/
theorem first_byte_length_collision :
    (65 : Fin 256) ≠ 66 ∧ (fun _ : Fin 256 => (8:Nat)) 65 = (fun _ : Fin 256 => (8:Nat)) 66 := by decide

/-- Combined ideal code length, parameter precision and container bytes are
independent additions to the payload. -/
theorem float16_overhead : 88655*16 = 1418480 ∧
    4*(300059:Nat) < 88655*16 ∧ 88655*16 < 5*300059 := by decide

/-- Every aligned cosine c contributes 1−c to the associated energy feature. -/
theorem aligned_complement_sum (xs : List Rat) :
    (xs.map fun x => 1-x).sum = (xs.length:Rat)-xs.sum := by
  induction xs with
  | nil => decide +kernel
  | cons x xs ih => simp [ih]; grind

/-- The source folds each digit into its own slot using XOR. The digit
for 'a' is zero. Any number of these symbols keeps the entire slot array zero. -/
def foldZero : Nat → List Nat → List Nat
  | 0, slots => slots
  | n+1, slots => foldZero n (slots.map fun x => x ^^^ 0)

theorem zero_slot_unchanged (n : Nat) (slots : List Nat) : foldZero n slots = slots := by
  induction n generalizing slots with
  | zero => rfl
  | succ n ih => simp [foldZero, ih]

theorem long_a_collision (shuffle : List Nat → α) :
    shuffle (foldZero 27 (List.replicate 27 0)) = shuffle (foldZero 54 (List.replicate 27 0)) ∧
      List.replicate 27 'a' ≠ List.replicate 54 'a' := by
  constructor
  · simp [zero_slot_unchanged]
  · decide

/-- The actual angular-gradient writer divides the unit state by 1+epsilon.
For a unit state equal to its sole anchor, there is a spurious parallel
component even with beta=eta=1. -/
theorem aligned_epsilon_bias :
    let denom : Rat := 1 + 1/100000000
    let u := 1/denom
    (1/denom)*(1-u*u) > 0 := by decide +kernel

/-- Two squared-distances computed to six decimal places can certify the
failure of non-expansiveness if their error margins do not overlap. -/
theorem expansion_with_error (d D lo hi err : Rat) (h : d ≤ lo + err)
    (h' : hi - err ≤ D) (gap : lo + err < hi - err) : d < D := by grind

def clippedOrdinal (n : Nat) : Nat := min n 128

theorem ordinal_collision : clippedOrdinal 'é'.toNat = clippedOrdinal 'ê'.toNat ∧ 'é' ≠ 'ê' := by decide

theorem clipped_above (x : Nat) (h : 128 ≤ x) : clippedOrdinal x = 128 := by
  simp [clippedOrdinal, Nat.min_eq_right h]

theorem nongraduate_of_mass_bound (m r : Rat) (h : m ≤ 13/10) :
    ¬(2 < m ∧ r < 1/5) := by grind

/-- A one-dimensional centered feature family can have any stored width. -/
theorem rank_one_gram_minors (a b c d : Rat) : (a*c)*(b*d) - (a*d)*(b*c) = 0 := by grind

theorem incompatible_head_widths : (6:Nat) ≠ 18 ∧ (6:Nat) ≠ 256 := by decide
-- Native CPython/Numpy output bits for the same input under two explicitly chosen seeds.
theorem running_changes_with_seed :
    (53770 : Nat) ≠ 55477 ∧ (0xbfdcd0c024831d76 : Nat) ≠ 0x3f8d2fdd748bcd97 := by decide

theorem easy_byte_fraction :
    44*389335 < 100*172564 ∧ 100*172564 < 45*389335 := by decide

theorem actual_container_overhead : 2842696*8=22741568 ∧
    75*(300059:Nat) < 22741568 ∧ 22741568 < 76*300059 := by decide

/-- Comparison at the precision printed in the CSV and in this rerun. -/
theorem partition_ranking_reversal :
    41418 > (39429:Nat) ∧ 37522 < (39429:Nat) := by decide

theorem frozen_table_shape : 50000*256=12800000 := by decide

/-- One-step native finite-difference witness at the nonzero unit state e₁
and e₁+0.0001 e₀. The output norm exceeded 0.00072. -/
theorem one_step_gap : (1/10000:Rat) < 72/100000 := by decide +kernel

end Livnium.HistoricalLanguageNext

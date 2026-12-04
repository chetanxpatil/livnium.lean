import Std

/-!
CUR-33. The lowercased words below are the output of the pilot's document
tokenizer; punctuation stripping changes "high-fidelity" into "highfidelity".
Mock scores are whole hundredths. See
uantum/livnium_extension/benchmark/benchmark_retrieval_triage.py:48–78,163–189,197–243
and uantum/livnium_extension/semantic_bridge.py:133–149,196–225,277–293.
-/
namespace Livnium.Sensing

def high : List String :=
  ["shor", "algorithm", "rsa", "encryption", "qubits", "decoherence", "peter", "1994",
   "factor", "integers", "exponentially", "breakthrough", "theoretical", "fidelity", "quantum", "classical",
   "building"]
def low : List String :=
  ["in", "a", "that", "can", "than", "the", "this", "as",
   "could", "such", "and", "an", "of", "to", "is", "it",
   "for", "are", "be", "was", "has", "however", "known", "demonstrated",
   "overcoming", "significant", "maintaining", "high", "large", "faster", "best", "requires",
   "would", "break"]
def gold : List String :=
  ["1994", "peter", "shor", "algorithm", "factor", "integers", "rsa", "encryption",
   "decoherence", "qubits"]
def document : List String :=
  ["in", "1994", "peter", "shor", "discovered", "a", "quantum", "algorithm",
   "that", "can", "factor", "large", "integers", "exponentially", "faster", "than",
   "the", "best", "known", "classical", "algorithm", "this", "breakthrough", "known",
   "as", "shor", "algorithm", "demonstrated", "that", "a", "theoretical", "quantum",
   "computer", "could", "break", "rsa", "encryption", "however", "building", "such",
   "a", "device", "requires", "overcoming", "significant", "decoherence", "and", "maintaining",
   "highfidelity", "qubits"]

def score (w : String) : Nat := if high.contains w then 95 else if low.contains w then 25 else 50

/-- Insert in descending score order. Equal-scoring new words come before older
ones, matching eviction of the oldest item tied for lowest alpha. -/
def insertWord (w : String) : List String → List String
  | [] => [w]
  | a :: as => if score a ≤ score w then w :: a :: as else a :: insertWord w as

def retained (k : Nat) (ws : List String) : List String :=
  ws.foldl (fun memory w => (insertWord w memory).take k) []

def fifo (k : Nat) (ws : List String) : List String := ws.drop (ws.length - k)
def factHits (goals memory : List String) : Nat := (goals.filter (fun w => memory.contains w)).length

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem mock_pilot :
    document.length = 50 ∧ gold.length = 10 ∧ gold.all (fun w => score w == 95) = true ∧
    (document.filter (fun w => score w == 95)).length = 20 ∧
    factHits gold (retained 20 document) = 10 ∧ factHits gold (fifo 20 document) = 4 := by
  decide +kernel

theorem task_dependent_counterexample :
    retained 1 ["quantum","isotope"] = ["quantum"] ∧
    fifo 1 ["quantum","isotope"] = ["isotope"] ∧
    factHits ["isotope"] (retained 1 ["quantum","isotope"]) = 0 ∧
    factHits ["isotope"] (fifo 1 ["quantum","isotope"]) = 1 := by decide

/-- The X-ray's 'SENSOR OK' decision compares group means with a 0.10 gap.
It can pass even when a filler outranks a fact. Entries are hundredths. -/
theorem mean_pass_with_inversion :
    ((95+25 : Rat) / 2) > ((50+25 : Rat) / 2) + 10 ∧ (50 : Rat) > 25 := by decide +kernel

/-- Projecting one centered input feature into one PCA output coordinate
multiplies that feature by its component coefficient. -/
theorem centered_feature_sum (xs : List Rat) (m w : Rat) :
    (xs.map (fun x => w*(x-m))).sum = w*(xs.sum - (xs.length : Rat)*m) := by
  induction xs with
  | nil => simp; grind
  | cons x xs ih => simp only [List.map_cons, List.sum_cons, List.length_cons, ih]; grind

theorem centered_projection_vanishes (xs : List Rat) (m w : Rat)
    (mean_eq : xs.sum = (xs.length : Rat)*m) :
    (xs.map (fun x => w*(x-m))).sum = 0 := by rw [centered_feature_sum, mean_eq]; grind

/-- Summing a zero centered contribution from every input feature gives zero
in the projected component, for any number of features and coefficients. -/
theorem all_features_vanish (features : List (List Rat × Rat × Rat))
    (centered : ∀ f ∈ features, f.1.sum = (f.1.length : Rat)*f.2.1) :
    (features.map (fun f => (f.1.map (fun x => f.2.2*(x-f.2.1))).sum)).sum = 0 := by
  induction features with
  | nil => rfl
  | cons f fs ih =>
    simp only [List.map_cons, List.sum_cons]
    rw [centered_projection_vanishes _ _ _ (centered f (by simp)),
        ih (fun g hg => centered g (by simp [hg]))]
    decide +kernel

/-- The exact cosine-mode half-angle identity alpha²=(1-cos(theta))/2 yields
the same value for every axis when the projected mean vector is zero. -/
theorem zero_centroid_score (x y z : Rat) :
    (1 - (x*0 + y*0 + z*0)) / 2 = 1/2 := by grind

end Livnium.Sensing

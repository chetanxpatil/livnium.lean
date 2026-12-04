import Std
import Livnium.Dynamics

/-! Source paths below start at ALL LIVNIUM/Livnium-Project.
Each result concerns the indicated input transformation or aggregation.
-/
namespace Livnium.ModelInputs

/-- research/chat-brain/char_fingerprint.py:29–30,41–59, nonempty-letter branch.
    Restricted here to ASCII inputs. The empty-letter CRC fallback is separate. -/
def spelling (w : String) := ((w.toLower.toList).filter (fun c => 'a' ≤ c && c ≤ 'z')).take 18

theorem distinct_spellings_same_input :
    spelling "cat" = spelling "c-a-t" ∧ spelling "cat" ≠ [] ∧
    spelling "abcdefghijklmnopqrs" = spelling "abcdefghijklmnopqrt" ∧
    "abcdefghijklmnopqrs" ≠ "abcdefghijklmnopqrt" := by decide +kernel

/-- Any deterministic roll/sum/normalization of this nonempty ID sequence
    must give the same well for the two spellings, for every choice of anchors. -/
theorem spelling_well_collision (embedLetters : List Char → α) :
    embedLetters (spelling "cat") = embedLetters (spelling "c-a-t") :=
  congrArg embedLetters distinct_spellings_same_input.1

/-- research/language-probes/relational_sentence_embed.py:56–74.
    Each pair count below considers every earlier/later pair of positions. -/
def pairCount (a b : Bool) : List Bool → Nat
  | [] => 0
  | w :: ws => (if w = a then ws.count b else 0) + pairCount a b ws

theorem directed_pair_collision (a b : Bool) :
    pairCount a b [false,true,true,false] = pairCount a b [true,false,false,true] := by
  cases a <;> cases b <;> decide

theorem directed_pairs_detect_some_order :
    pairCount false true [false,true] = 1 ∧ pairCount false true [true,false] = 0 := by decide +kernel

/-- research/qwen-hook/qwen_probe.py:45,71–80. This matches the exact-label
    substring loop, which runs before the short-form regexes. -/
private def containsLabel (label : List Char) : List Char → Bool
  | [] => label.isEmpty
  | x :: xs => label.isPrefixOf (x :: xs) || containsLabel label xs

def firstFullLabel (s : String) : Option String :=
  ["entailment", "neutral", "contradiction"].find? (fun label => containsLabel label.toList s.toLower.toList)

theorem parser_priority_example :
    firstFullLabel "not entailment; the answer is contradiction" = some "entailment" := by decide +kernel

/-- research/vision/pixel_color_group.py:100–102,131–133,145–150.
    Algebra for one component of a color well and its group's shared shift. -/
theorem same_materialized_color (group offset shift : Rat) :
    (group+shift) + (offset-shift) = group + offset := by grind

theorem warm_start_exact_iff (group oldOffset : Rat) :
    group + oldOffset = oldOffset ↔ group = 0 := by grind

/-- research/vision/img_collapse_pure.py:206–224. Two unit-intensity pixels
    have the same positive scalar well; sigmoid strength is 1/2. The norm
    cap is inactive at every state here. A fused two-pixel span evaluates
    both forces at the starting state. -/
def samePixelPair (x : Rat) :=
  let afterOne := Dynamics.chordStep x (1/2)
  let sequential := Dynamics.chordStep afterOne (1/2)
  let fused := x + 2*(afterOne-x)
  (sequential, fused)

theorem raster_chunk_changes_state : samePixelPair (-1/4) = (3/4, 7/4) := by decide +kernel

/-- models/collapse-nli/train_collapse_embeddings.py:275–279. After padding
    is masked out, each component is a sum divided by the same token count.
    Swapping subject and object within one sentence preserves every exact
    component. A downstream reader of this pooled vector inherits the collision. -/
theorem swapped_roles_same_mean (subject verb object : Rat) :
    (subject+verb+object)/3 = (object+verb+subject)/3 := by grind

end Livnium.ModelInputs

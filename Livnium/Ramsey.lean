import Std

/-!
The archived COMPASS graph in Livnium-Project/research/ramsey/witness_n24.json.
Rows below encode all 276 unordered edges, with red = 1 as in
independent_check.py:5–16 and R45_RACE_FINDINGS.md:20–36. Bit j of row i is
the color of edge {i,j}. The integer row masks are a lossless translation of
the JSON, whose SHA-256 is 042412a6a8fa32c4244dba3a209363f964196c0aacd4e80a115cab4d9e3fa12f. The solver's search procedure and its
success rate are independent of the certificate.
-/
namespace Livnium.Ramsey

set_option maxRecDepth 20000
set_option maxHeartbeats 12000000

abbrev Vertex := Fin 24

def row (v : Nat) : Nat :=
  if v = 0 then 0xb0eae0 else
  if v = 1 then 0xd35898 else
  if v = 2 then 0x3b0e70 else
  if v = 3 then 0x2991b2 else
  if v = 4 then 0xac630e else
  if v = 5 then 0xa6190d else
  if v = 6 then 0x413b85 else
  if v = 7 then 0x3e054b else
  if v = 8 then 0x1482f8 else
  if v = 9 then 0xc24555 else
  if v = 10 then 0xf89284 else
  if v = 11 then 0x1c5067 else
  if v = 12 then 0xc82c6a else
  if v = 13 then 0x8f9051 else
  if v = 14 then 0x4e8a13 else
  if v = 15 then 0x596509 else
  if v = 16 then 0x72a04e else
  if v = 17 then 0x8d62a6 else
  if v = 18 then 0x6269b0 else
  if v = 19 then 0x02fc9c else
  if v = 20 then 0x818d87 else
  if v = 21 then 0x4504bd else
  if v = 22 then 0x25d642 else
  if v = 23 then 0x123633 else
  0

def red (a b : Nat) : Bool := (row a).testBit b

theorem undirected : ∀ a b : Vertex, red a b = red b a := by decide +kernel

/-- Dependent finite indices check precisely the increasing tuples, without repetition. -/
theorem no_red_four : ∀ d : Vertex, ∀ c : Fin d.val, ∀ b : Fin c.val, ∀ a : Fin b.val,
    ¬(red a b ∧ red a c ∧ red a d ∧ red b c ∧ red b d ∧ red c d) := by decide +kernel

theorem no_blue_five : ∀ e : Vertex, ∀ d : Fin e.val, ∀ c : Fin d.val, ∀ b : Fin c.val, ∀ a : Fin b.val,
    red a b ∨ red a c ∨ red a d ∨ red a e ∨ red b c ∨ red b d ∨
    red b e ∨ red c d ∨ red c e ∨ red d e := by decide +kernel

/- In the proposed Paley(43) construction, residue differences depend on
the order of the endpoints. See docs/history/FINDINGS.md:47–51.
Orienting every edge from its smaller endpoint to its larger endpoint also
fails: all ten positive differences within the five vertices below are squares. -/
def residue (p n : Nat) : Bool :=
  (List.range p).any fun x => x * x % p == n % p && x % p != 0

theorem paley43_difference_asymmetric : residue 43 1 = true ∧ residue 43 42 = false := by decide

theorem paley43_sorted_clique :
    [0, 1, 10, 11, 24].Pairwise (fun i j : Nat => i < j ∧ residue 43 (j-i) = true) := by decide

/- The independent Cayley construction in cayley_cube_ramsey.py:38–93.
The seed-zero run returns these rows, in the original permutation/sign order,
with the ten connection indices 3,6,7,12,14,16,19,20,22,23. This is a
different graph from the saved COMPASS coloring above. -/
namespace Cayley

def row (v : Nat) : Nat :=
  if v = 0 then 0xd950c8 else
  if v = 1 then 0xb6a0c4 else
  if v = 2 then 0x79a032 else
  if v = 3 then 0xe65031 else
  if v = 4 then 0xa0768c else
  if v = 5 then 0x50e94c else
  if v = 6 then 0x50d623 else
  if v = 7 then 0xa0b913 else
  if v = 8 then 0x67c8a0 else
  if v = 9 then 0x9ec450 else
  if v = 10 then 0x6d3250 else
  if v = 11 then 0x9b31a0 else
  if v = 12 then 0x058cd9 else
  if v = 13 then 0x0a4cb6 else
  if v = 14 then 0x0a2379 else
  if v = 15 then 0x0513e6 else
  if v = 16 then 0xc89d05 else
  if v = 17 then 0xc46b0a else
  if v = 18 then 0x32970a else
  if v = 19 then 0x316e05 else
  if v = 20 then 0x8c0a67 else
  if v = 21 then 0x4c059e else
  if v = 22 then 0x23056d else
  if v = 23 then 0x130a9b else
  0

def red (a b : Nat) : Bool := (row a).testBit b

theorem undirected : ∀ a b : Vertex, red a b = red b a := by decide +kernel

/-- Dependent finite indices check precisely the increasing tuples, without repetition. -/
theorem no_red_four : ∀ d : Vertex, ∀ c : Fin d.val, ∀ b : Fin c.val, ∀ a : Fin b.val,
    ¬(red a b ∧ red a c ∧ red a d ∧ red b c ∧ red b d ∧ red c d) := by decide +kernel

theorem no_blue_five : ∀ e : Vertex, ∀ d : Fin e.val, ∀ c : Fin d.val, ∀ b : Fin c.val, ∀ a : Fin b.val,
    red a b ∨ red a c ∨ red a d ∨ red a e ∨ red b c ∨ red b d ∨
    red b e ∨ red c d ∨ red c e ∨ red d e := by decide +kernel

/-- Every vertex in the source graph has exactly ten red neighbors. -/
theorem ten_regular : ∀ i : Fin 24,
    ((List.finRange 24).filter fun j : Fin 24 => red i.val j.val).length = 10 := by
  decide +kernel

end Cayley

/- First two rungs of cayley_cube_ramsey.py:23–35. Work on canonical increasing
tuples; the positive difference is sufficient since the connection sets are symmetric. -/
def pentagonEdge (a b : Fin 5) : Bool := b.val - a.val == 1 || b.val - a.val == 4

theorem pentagon_no_mono_triangle : ∀ a b c : Fin 5, a < b → b < c →
    ¬(pentagonEdge a b = pentagonEdge a c ∧ pentagonEdge a b = pentagonEdge b c) := by decide

def paley17Edge (a b : Fin 17) : Bool := residue 17 (b.val-a.val)

set_option maxRecDepth 10000 in
set_option maxHeartbeats 8000000 in
theorem paley17_no_mono_four : ∀ a b c d : Fin 17, a < b → b < c → c < d →
    ¬([paley17Edge a c, paley17Edge a d, paley17Edge b c, paley17Edge b d, paley17Edge c d].all
      (fun edge => edge == paley17Edge a b) = true) := by decide +kernel

end Livnium.Ramsey

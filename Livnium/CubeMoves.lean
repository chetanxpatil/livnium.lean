import Std

/-!
Rigid rotations and layer turns from the Python package
`lets_clean_it/livnium/packages/livnium-core/src/livnium_core/`.
See `rotations.py:19–55`, `moves.py:28–69` and `lattice.py:90–98,112–145`.
An integer charge at a position represents one summand in the moment formulas.
-/
namespace Livnium.CubeMoves

inductive Axis where | x | y | z deriving DecidableEq
abbrev Point := Int × Int × Int

def rotate : Axis → Point → Point
  | .x, (x,y,z) => (x,-z,y)
  | .y, (x,y,z) => (z,y,-x)
  | .z, (x,y,z) => (-y,x,z)

/-- Each signed coordinate selector represents one row of a signed permutation matrix. -/
inductive Row where | x | y | z | negX | negY | negZ deriving DecidableEq
abbrev Frame := Row × Row × Row

def Row.negate : Row → Row
  | .x => .negX | .y => .negY | .z => .negZ
  | .negX => .x | .negY => .y | .negZ => .z

def Row.eval : Row → Point → Int
  | .x, p => p.1 | .y, p => p.2.1 | .z, p => p.2.2
  | .negX, p => -p.1 | .negY, p => -p.2.1 | .negZ, p => -p.2.2

def applyFrame (f : Frame) (p : Point) : Point :=
  (f.1.eval p, f.2.1.eval p, f.2.2.eval p)

def composeGenerator : Axis → Frame → Frame
  | .x, (a,b,c) => (a,c.negate,b)
  | .y, (a,b,c) => (c,b,a.negate)
  | .z, (a,b,c) => (b.negate,a,c)

theorem eval_negated_row (r : Row) (p : Point) : r.negate.eval p = -r.eval p := by
  cases r <;> simp [Row.negate, Row.eval]

theorem compose_correct (a : Axis) (f : Frame) (p : Point) :
    applyFrame (composeGenerator a f) p = rotate a (applyFrame f p) := by
  obtain ⟨r₁, r₂, r₃⟩ := f
  cases a <;> simp [applyFrame, composeGenerator, rotate, eval_negated_row]

def frameOf : List Axis → Frame
  | [] => (.x,.y,.z)
  | a :: rest => composeGenerator a (frameOf rest)

/-- Words compose right to left. These are witnesses for the finite closure. -/
def generatingWords : List (List Axis) :=
  [[], [.x], [.y], [.z], [.x,.x], [.y,.x], [.z,.x], [.y,.y], [.z,.y],
   [.x,.z], [.z,.z], [.x,.x,.x], [.y,.x,.x], [.z,.x,.x], [.y,.y,.x],
   [.x,.z,.x], [.z,.z,.x], [.y,.y,.y], [.z,.y,.y], [.z,.z,.z],
   [.z,.x,.x,.x], [.x,.z,.x,.x], [.z,.y,.y,.x], [.z,.z,.z,.x]]

def rotations : List Frame := generatingWords.map frameOf

theorem exactly_24_distinct_frames : rotations.length = 24 ∧ rotations.Nodup := by decide

/-- Distinct frames really are distinct transformations of integer coordinates. -/
theorem distinct_actions_on_witness : (rotations.map (fun f => applyFrame f (1,2,3))).Nodup := by
  decide

theorem generator_closure (a : Axis) {f : Frame} (member : f ∈ rotations) :
    composeGenerator a f ∈ rotations := by
  have table : ∀ f ∈ rotations, composeGenerator .x f ∈ rotations ∧
      composeGenerator .y f ∈ rotations ∧ composeGenerator .z f ∈ rotations := by decide
  have h := table f member
  cases a <;> simp_all

/-- Completeness for words of arbitrary length in the three source generators. -/
theorem generated_iff (f : Frame) : f ∈ rotations ↔ ∃ word, frameOf word = f := by
  constructor
  · intro h
    obtain ⟨w, _, rfl⟩ := List.mem_map.mp h
    exact ⟨w, rfl⟩
  · rintro ⟨w, rfl⟩
    induction w with
    | nil => decide
    | cons a w ih => exact generator_closure a ih

/-- Select a signed row from a frame, the row operation in matrix multiplication. -/
def composeRow : Row → Frame → Row
  | .x, f => f.1 | .y, f => f.2.1 | .z, f => f.2.2
  | .negX, f => f.1.negate | .negY, f => f.2.1.negate | .negZ, f => f.2.2.negate

def composeFrame (left right : Frame) : Frame :=
  (composeRow left.1 right, composeRow left.2.1 right, composeRow left.2.2 right)

theorem selected_row_correct (r : Row) (f : Frame) (p : Point) :
    r.eval (applyFrame f p) = (composeRow r f).eval p := by
  cases r
  all_goals first | rfl | exact (eval_negated_row _ _).symm

theorem frame_product_correct (a b : Frame) (p : Point) :
    applyFrame (composeFrame a b) p = applyFrame a (applyFrame b p) := by
  change _ = (a.1.eval (applyFrame b p), a.2.1.eval (applyFrame b p), a.2.2.eval (applyFrame b p))
  simp only [selected_row_correct]
  rfl

theorem products_and_inverses : ∀ a ∈ rotations,
    (∀ b ∈ rotations, composeFrame a b ∈ rotations) ∧
    (∃ b ∈ rotations, composeFrame a b = frameOf [] ∧ composeFrame b a = frameOf []) := by decide

def diagonals : List Point := [(1,1,1),(1,1,-1),(1,-1,1),(1,-1,-1)]

/-- Each undirected body diagonal is represented by its endpoint with positive x. -/
def canonicalEnd (p : Point) : Point := if p.1 < 0 then (-p.1,-p.2.1,-p.2.2) else p

def diagonalActions : List (List Point) :=
  rotations.map fun f => diagonals.map fun p => canonicalEnd (applyFrame f p)

/-- The rotations realize every permutation of the four unoriented body diagonals exactly once. -/
theorem full_diagonal_action : diagonalActions.Nodup ∧
    (∀ a ∈ diagonals, ∀ b ∈ diagonals, ∀ c ∈ diagonals, ∀ d ∈ diagonals,
      [a,b,c,d].Nodup → [a,b,c,d] ∈ diagonalActions) := by decide

theorem four_quarter_turns (a : Axis) (p : Point) :
    rotate a (rotate a (rotate a (rotate a p))) = p := by
  obtain ⟨x,y,z⟩ := p
  cases a <;> simp [rotate]

inductive Face where | up | down | right | left | front | back deriving DecidableEq

def faceTurn (f : Face) (p : Point) : Point :=
  match f with
  | .up    => if p.2.1 =  1 then rotate .y p else p
  | .down  => if p.2.1 = -1 then rotate .y p else p
  | .right => if p.1   =  1 then rotate .x p else p
  | .left  => if p.1   = -1 then rotate .x p else p
  | .front => if p.2.2 =  1 then rotate .z p else p
  | .back  => if p.2.2 = -1 then rotate .z p else p

theorem four_face_turns (f : Face) (p : Point) :
    faceTurn f (faceTurn f (faceTurn f (faceTurn f p))) = p := by
  obtain ⟨x,y,z⟩ := p
  cases f <;> simp only [faceTurn, rotate] <;> split <;> simp_all

def undoFace (f : Face) (p : Point) : Point := faceTurn f (faceTurn f (faceTurn f p))

/-- A single turn acts bijectively; applying its cube undoes it in either order. -/
theorem face_inverse (f : Face) (p : Point) :
    undoFace f (faceTurn f p) = p ∧ faceTurn f (undoFace f p) = p :=
  ⟨four_face_turns f p, four_face_turns f p⟩

def scramble : List Face → Point → Point
  | [], p => p
  | f :: rest, p => scramble rest (faceTurn f p)

def unscramble : List Face → Point → Point
  | [], p => p
  | f :: rest, p => undoFace f (unscramble rest p)

theorem undo_scramble (moves : List Face) (p : Point) : unscramble moves (scramble moves p) = p := by
  induction moves generalizing p with
  | nil => rfl
  | cons f rest ih => simp only [scramble, unscramble, ih, (face_inverse ..).1]

def cells : List Point :=
  let axis : List Int := [-1,0,1]
  axis.flatMap fun x => axis.flatMap fun y => axis.map fun z => (x,y,z)

def faces : List Face := [.up,.down,.right,.left,.front,.back]

def exposure (p : Point) : Nat :=
  [p.1,p.2.1,p.2.2].countP (fun i => i.natAbs == 1)

/-- Every face permutes the 27 positions and has exact order four. All seven
fixed core/center positions remain individually fixed under every face. -/
theorem all_face_checks : ∀ f ∈ faces,
    ((cells.map (faceTurn f)).Nodup ∧ (∀ p ∈ cells, faceTurn f p ∈ cells)) ∧
    (∃ p ∈ cells, faceTurn f (faceTurn f p) ≠ p) ∧
    (∀ p ∈ cells, exposure (faceTurn f p) = exposure p ∧ (exposure p ≤ 1 → faceTurn f p = p)) := by
  decide

def radiusSquared (p : Point) : Int := p.1^2 + p.2.1^2 + p.2.2^2

theorem rotate_radius (a : Axis) (p : Point) : radiusSquared (rotate a p) = radiusSquared p := by
  obtain ⟨x,y,z⟩ := p
  cases a <;> simp [rotate, radiusSquared] <;> grind

theorem face_radius (f : Face) (p : Point) : radiusSquared (faceTurn f p) = radiusSquared p := by
  cases f <;> simp only [faceTurn] <;> split <;> simp [rotate_radius]

abbrev Charge := Int × Point

def transport (f : Point → Point) (charges : List Charge) : List Charge :=
  charges.map fun (q,p) => (q, f p)

def monopole (charges : List Charge) : Int := (charges.map Prod.fst).sum

/-- tr(Q) = Σ q(x²+y²+z²), the sum of the three diagonal spatial moments. -/
def traceQ (charges : List Charge) : Int :=
  (charges.map fun (q,p) => q * radiusSquared p).sum

theorem move_preserves_mass (f : Point → Point) (charges : List Charge) :
    monopole (transport f charges) = monopole charges := by
  simp [monopole, transport, List.map_map, Function.comp_def]

theorem turns_preserve_trace (moves : List Face) (charges : List Charge) :
    traceQ (transport (scramble moves) charges) = traceQ charges := by
  have fixedRadius : ∀ p, radiusSquared (scramble moves p) = radiusSquared p := by
    induction moves with
    | nil => intro p; rfl
    | cons f more ih => intro p; exact (ih (faceTurn f p)).trans (face_radius f p)
  simp [traceQ, transport, List.map_map, Function.comp_def, fixedRadius]

def dipole (charges : List Charge) : Point :=
  ((charges.map fun (q,p) => q*p.1).sum,
   (charges.map fun (q,p) => q*p.2.1).sum,
   (charges.map fun (q,p) => q*p.2.2).sum)

def dipoleComponent (r : Row) (charges : List Charge) : Int :=
  (charges.map fun (q,p) => q * r.eval p).sum

def quadrupoleComponent (r s : Row) (charges : List Charge) : Int :=
  (charges.map fun (q,p) => q * r.eval p * s.eval p).sum

/-- The vector covariance law in signed components, for every charge list. -/
theorem dipole_covariance (frame : Frame) (row : Row) (charges : List Charge) :
    dipoleComponent row (transport (applyFrame frame) charges) =
      dipoleComponent (composeRow row frame) charges := by
  simp [dipoleComponent, transport, List.map_map, Function.comp_def, selected_row_correct]

/-- For signed permutation matrices, each entry of R Q Rᵀ is the indicated
entry of Q multiplied by the two row signs; signed selectors include those signs. -/
theorem quadrupole_covariance (frame : Frame) (row col : Row) (charges : List Charge) :
    quadrupoleComponent row col (transport (applyFrame frame) charges) =
      quadrupoleComponent (composeRow row frame) (composeRow col frame) charges := by
  simp [quadrupoleComponent, transport, List.map_map, Function.comp_def, selected_row_correct]

def momentYY (charges : List Charge) : Int :=
  (charges.map fun (q,p) => q*p.2.1^2).sum

def witnessCharges : List Charge := [(1,(1,1,0)), (1,(0,1,0))]
def rightTurnedWitness := transport (faceTurn .right) witnessCharges

/-- A face turn can change dipole magnitude and a quadrupole component while preserving trace. -/
theorem moment_witness :
    radiusSquared (dipole witnessCharges) = 5 ∧ radiusSquared (dipole rightTurnedWitness) = 3 ∧
    momentYY witnessCharges = 2 ∧ momentYY rightTurnedWitness = 1 ∧
    traceQ witnessCharges = 3 ∧ traceQ rightTurnedWitness = 3 := by decide

end Livnium.CubeMoves

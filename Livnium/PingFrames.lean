import Livnium.CubeMoves

/-!
Relative frames, transported doorways and the streaming pose in
`lets_clean_it/livnium/packages/livnium-core/src/livnium_core/ping.py:24–45,135–154`
and `lets_clean_it/livnium/benchmarks/core-streaming/streaming.py:19–59`.
All positions and rotation matrices here are exact.
-/
namespace Livnium.PingFrames
open Livnium.CubeMoves

structure Step where
  cell : Point
  rotation : Frame
  deriving DecidableEq

structure Pose where
  frame : Frame
  position : Point
  deriving DecidableEq

def origin : Pose := ⟨frameOf [], (0,0,0)⟩

def add (p q : Point) : Point := (p.1+q.1,p.2.1+q.2.1,p.2.2+q.2.2)
def sub (p q : Point) : Point := (p.1-q.1,p.2.1-q.2.1,p.2.2-q.2.2)

def enterFrame (frame : Frame) (s : Step) := composeFrame frame s.rotation
def advance (pose : Pose) (s : Step) : Pose :=
  ⟨enterFrame pose.frame s, add pose.position (applyFrame pose.frame s.cell)⟩

def summarize (initial : Pose) (steps : List Step) := steps.foldl advance initial

/-- Reference algorithm stores depth+1 frames, zips the first depth with local doors,
and stores the successive positions starting with the supplied world position. -/
def storedFrames (initial : Frame) (steps : List Step) := steps.scanl enterFrame initial
def storedDoors (initial : Frame) (steps : List Step) :=
  (storedFrames initial steps).zipWith (fun f s => applyFrame f s.cell) steps
def storedPath (initial : Pose) (steps : List Step) :=
  (storedDoors initial.frame steps).scanl add initial.position

def iterDoors : Frame → List Step → List Point
  | _, [] => []
  | f, s :: rest => applyFrame f s.cell :: iterDoors (enterFrame f s) rest

theorem same_doorway_order (initial : Frame) (steps : List Step) :
    iterDoors initial steps = storedDoors initial steps := by
  induction steps generalizing initial with
  | nil => simp [iterDoors, storedDoors, storedFrames]
  | cons s rest ih =>
    simp only [iterDoors, storedDoors, storedFrames, List.scanl_cons, List.zipWith_cons_cons, List.cons.injEq, true_and]
    exact ih (enterFrame initial s)

theorem streamed_frame (initial : Pose) (steps : List Step) :
    (summarize initial steps).frame = steps.foldl enterFrame initial.frame := by
  induction steps generalizing initial with
  | nil => rfl
  | cons s rest ih => exact ih (advance initial s)

theorem streamed_position (initial : Pose) (steps : List Step) :
    (summarize initial steps).position = (storedDoors initial.frame steps).foldl add initial.position := by
  induction steps generalizing initial with
  | nil => rfl
  | cons s rest ih =>
    simpa [summarize, storedDoors, storedFrames, advance] using ih (advance initial s)

theorem agrees_with_stored_histories (initial : Pose) (steps : List Step) :
    (storedFrames initial.frame steps).getLast? = some (summarize initial steps).frame ∧
    (storedPath initial steps).getLast? = some (summarize initial steps).position := by
  simp [storedFrames, storedPath, List.getLast?_scanl, streamed_frame, streamed_position]

theorem pause_and_resume (initial : Pose) (first more : List Step) :
    summarize initial (first ++ more) = summarize (summarize initial first) more := by
  simp [summarize]

theorem frame_preserves_length {frame : Frame} (member : frame ∈ rotations) (p : Point) :
    radiusSquared (applyFrame frame p) = radiusSquared p := by
  obtain ⟨w, rfl⟩ := (generated_iff frame).mp member
  clear member
  induction w with
  | nil => rfl
  | cons a w ih => rw [frameOf, compose_correct, rotate_radius, ih]

def validFrames (steps : List Step) := ∀ s ∈ steps, s.rotation ∈ rotations

theorem stays_in_group (initial : Pose) (steps : List Step) (h : initial.frame ∈ rotations)
    (valid : validFrames steps) : (summarize initial steps).frame ∈ rotations := by
  induction steps generalizing initial with
  | nil => exact h
  | cons s rest ih =>
    exact ih (advance initial s) ((products_and_inverses _ h).1 _ (valid s (by simp)))
      (fun t ht => valid t (by simp [ht]))

theorem final_direction_length (initial : Pose) (steps : List Step) (localDirection : Point)
    (h : initial.frame ∈ rotations) (valid : validFrames steps) :
    radiusSquared (applyFrame (summarize initial steps).frame localDirection) = radiusSquared localDirection :=
  frame_preserves_length (stays_in_group _ _ h valid) _

def inverse (frame : Frame) : Frame :=
  (rotations.find? (fun r => composeFrame frame r == frameOf [])).getD (frameOf [])

theorem cancel_last_frame : ∀ f ∈ rotations, ∀ r ∈ rotations,
    composeFrame (composeFrame f r) (inverse r) = f := by decide

def retreat (s : Step) (pose : Pose) : Pose :=
  let parent := composeFrame pose.frame (inverse s.rotation)
  ⟨parent, sub pose.position (applyFrame parent s.cell)⟩

theorem undo_step (initial : Pose) (s : Step) (h : initial.frame ∈ rotations)
    (k : s.rotation ∈ rotations) : retreat s (advance initial s) = initial := by
  cases initial with
  | mk f p =>
    simp [retreat, advance, enterFrame, cancel_last_frame _ h _ k, sub, add]

/-- Known steps allow reverse traversal. The final pose is the only state retained in the fold. -/
theorem undo_known_steps (initial : Pose) (steps : List Step) (h : initial.frame ∈ rotations)
    (valid : validFrames steps) : steps.foldr retreat (summarize initial steps) = initial := by
  induction steps generalizing initial with
  | nil => rfl
  | cons s rest ih =>
    have hs := valid s (by simp)
    have hrest : validFrames rest := fun t ht => valid t (by simp [ht])
    change retreat s (rest.foldr retreat (summarize (advance initial s) rest)) = initial
    rw [ih _ ((products_and_inverses _ h).1 _ hs) hrest, undo_step _ _ h hs]

def step (p : Point) : Step := ⟨p,frameOf []⟩

def horizontal := [step (1,0,0), step (-1,0,0), step (0,0,1)]
def vertical := [step (0,1,0), step (0,-1,0), step (0,0,1)]

/-- The two source test paths end at the same point in the same frame. -/
theorem history_collision :
    summarize origin horizontal = summarize origin vertical ∧
    storedPath origin horizontal ≠ storedPath origin vertical := by decide

theorem no_path_decoder (recover : Pose → List Point) :
    ¬ (recover (summarize origin horizontal) = storedPath origin horizontal ∧
       recover (summarize origin vertical) = storedPath origin vertical) := by
  rintro ⟨h, v⟩
  rw [history_collision.1, v] at h
  exact history_collision.2 h.symm

/-- For depth one the score in ping.py:295–312 compares only the world doorway.
These distinct steps give the same positive unit doorway (cosine 1) while the
child frame rotates the final direction to a different unit axis. -/
theorem identical_doorway_different_facing :
    let s := step (1,0,0)
    let t : Step := ⟨(1,0,0), frameOf [.y]⟩
    s ≠ t ∧ storedDoors origin.frame [s] = [(1,0,0)] ∧
    storedDoors origin.frame [t] = [(1,0,0)] ∧
    applyFrame (summarize origin [s]).frame (1,0,0) = (1,0,0) ∧
    applyFrame (summarize origin [t]).frame (1,0,0) = (0,0,-1) := by decide

end Livnium.PingFrames

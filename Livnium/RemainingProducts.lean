import Std
import Livnium.RemainingProductsPng
import Livnium.RemainingProductsArchive
namespace Livnium.RemainingProducts

-- For an impulse at sample 0 with a rectangular window, every DFT bin is that
-- same real coefficient. The archived routine takes magnitude before normalizing.
def impulseMagnitude (a : Int) := List.replicate 3 a.natAbs
theorem oppositeImpulseCollision : impulseMagnitude 1 = impulseMagnitude (-1) ∧ (1 : Int) ≠ -1 := by decide

def crystalCoord (seed : Nat) := (seed % 15, (seed / 15) % 15, (seed / 225) % 15)
def signature (h : Nat) := [0,1,2].map (fun i => crystalCoord (h + i * 1039))
theorem crystalCollision : signature 789043201 = signature 38203576 ∧
    signature 789043201 = [(1,10,8),(5,4,13),(9,13,2)] := by decide

-- HomeBrain passes the literal 3 to its learner, independent of the public field.
def iotLearnerThreshold (_requested : Nat) := 3
theorem ignoredIotThreshold : ¬ 1 ≥ iotLearnerThreshold 1 ∧ 3 ≥ iotLearnerThreshold 1 := by decide

inductive WireLabel where | entailment | contradiction
def pairAfter (label : WireLabel) (observations : Nat) :=
  match label with
  | .entailment => observations + 1
  | .contradiction => observations + 1
theorem legalPairUndistinguished (n : Nat) : pairAfter .entailment n = pairAfter .contradiction n := rfl

inductive NliLabel where | entailment | neutral | contradiction deriving DecidableEq
-- The comparison argument stands for the archived floating-point score >= 0.15.
def predictBranch (emptyInputOrPath aboveThreshold : Bool) : NliLabel :=
  if emptyInputOrPath then .neutral else if aboveThreshold then .entailment else .neutral
theorem contradictionUnreachable (e h : Bool) : predictBranch e h ≠ .contradiction := by cases e <;> cases h <;> decide

def reconstructionPalette : List (List Nat) := [[0,0,0],[255,255,255],[127,127,127],[255,0,0],[0,204,0],[0,0,255],
  [255,255,0],[0,255,255],[255,0,255],[255,127,0],[127,0,204],[255,153,178],[102,63,25]]
theorem rgbMissingFromPalette : reconstructionPalette.length = 13 ∧ [1,2,3] ∉ reconstructionPalette := by decide

def pickupDayOffsets : List Nat := [1,2,3,4]
theorem pickupWindow (today : Nat) : pickupDayOffsets.map (today + ·) = [today+1,today+2,today+3,today+4] := rfl

-- Diameter data is recorded in hundredths of a mm. The chosen fixture uses an
-- exactly representable displayed diameter, 100 / 4 = 25 mm.
def ringChart : List (String × Nat) := [("5",1570),("5.5",1610),("6",1651),("6.5",1692),("7",1735),("7.5",1775),
  ("8",1819),("8.5",1853),("9",1889),("9.5",1941),("10",1976)]
def ringDistance (a b : Nat) := (a-b)+(b-a)
def nearestRing (diameter : Nat) := ringChart.foldl (fun best r =>
  if ringDistance r.2 diameter < ringDistance best.2 diameter then r else best) ("5",1570)
theorem ringFixture : 100 * 100 / 4 = 2500 ∧ nearestRing 2500 = ("10",1976) := by decide

def supportedLocales := ["en","hi","mr"]
theorem awtLocales : supportedLocales.length = 3 ∧ supportedLocales.Nodup := by decide

def lineAt (code : List Char) (offset : Nat) := 1 + ((code.take offset).filter (· == '\n')).length
theorem symbolLines : [0,1,2,3,4,20].map (lineAt "a\nb\n".toList) = [1,1,2,2,3,3] := by decide
def visitWidget (depth count : Nat) : Bool := depth ≤ 6 && count < 80
theorem widgetCaptureBoundary : visitWidget 6 79 = true ∧ visitWidget 7 0 = false ∧ visitWidget 0 80 = false := by decide

def binPath (path : String) (paths : List String) := if path ∈ paths then paths else path :: paths
def restorePath (path : String) (paths : List String) := paths.filter (· != path)
theorem binRoundTrip : restorePath "/demo" (binPath "/demo" (binPath "/demo" ["/other"])) = ["/other"] := by decide

def widgetDispatch (s : String) :=
  if ["Text","AppBar","Scaffold","Column","Row","Image","Container"].contains s then s else "Container"
theorem missingButton : widgetDispatch "Text" = "Text" ∧ widgetDispatch "Button" = "Container" ∧
    widgetDispatch "TextButton" = "Container" := by decide

def xpRank (xp : Nat) := if xp ≥ 1000 then "archivist" else if xp ≥ 600 then "operator"
  else if xp ≥ 300 then "builder" else if xp ≥ 100 then "initiate" else "observer"
def xpLevel (xp : Nat) := 1 + xp / 100
theorem xpThresholds : [0,99,100,299,300,599,600,999,1000].map (fun xp => (xpLevel xp,xpRank xp)) =
    [(1,"observer"),(1,"observer"),(2,"initiate"),(3,"initiate"),(4,"builder"),(6,"builder"),(7,"operator"),(10,"operator"),(11,"archivist")] := by decide

def completeMission (reward : Nat) (state : Bool × Nat) := if state.1 then state else (true, state.2 + reward)
theorem missionRewardOnce (r x : Nat) : completeMission r (completeMission r (false,x)) = (true,x+r) := rfl
-- Each row has one role per composite primary key. Below, one fixed key is projected.
def replaceRole (_prior : Option String) (role : String) : Option String := some role
theorem memberRoleReplaced : replaceRole (replaceRole none "member") "coordinator" = some "coordinator" := rfl
def insertRsvp (_exists : Bool) := true
theorem repeatedRsvp (existsAlready : Bool) : insertRsvp (insertRsvp existsAlready) = insertRsvp existsAlready := rfl

def ticketPatchKeys (keys : List String) := keys.filter (fun k =>
  ["status","priority","assigned_to","cell_id","due_at","title","description"].contains k)
theorem ticketStatusPatch : ticketPatchKeys ["status","tag"] = ["status"] := by decide

def postTypeValid (name : String) := ["update","news","insight"].contains name.toLower
theorem postNormalization : postTypeValid "NEWS" = true ∧ postTypeValid "other" = false ∧
    " hi ".trimAscii.toString = "hi" := by cbv
def addGroupMember (prior : Bool) := if prior then (true,false) else (true,true)
theorem groupDuplicate : addGroupMember false = (true,true) ∧ addGroupMember (addGroupMember false).1 = (true,false) := by decide
def saveDevice (_prior : Option String) (platform : String) := some platform
theorem deviceTokenUpsert : saveDevice (saveDevice none "ios") "android" = some "android" := rfl

-- Tenths of a trust point, for integer raw scores in the historical comments.
def trustTenths (raw : Nat) := 300 + 7 * min raw 100
theorem boundedTrust (raw : Nat) : 300 ≤ trustTenths raw ∧ trustTenths raw ≤ 1000 := by unfold trustTenths; omega

inductive QueueState where | fresh | processing | done deriving DecidableEq
def claim (s : QueueState) := if s = .fresh then (.processing,true) else (s,false)
theorem novaClaimOnce : claim .fresh = (.processing,true) ∧ claim (claim .fresh).1 = (.processing,false) := by decide

def fligoTokenName (param : String) := (param.splitOn " ")[1]?
def arrowParts (body : String) := (body.splitOn ";").map (fun s => "return " ++ s.trimAscii.toString)
theorem fligoGrammarBoundary : fligoTokenName "int x" = some "x" ∧ fligoTokenName "" = none ∧
    (arrowParts "\"a;b\";").dropLast = ["return \"a","return b\""] := by cbv

def advertRoutes := ["index","services","work","company","products","labs","contact","gonest/privacy","404"]
theorem staticPageCount : advertRoutes.length = 9 ∧ (advertRoutes.filter (· != "404")).length = 8 := by decide
def blogDest (s : String) : Option String := if s = "/blog" || s = "/blog.html" || s.startsWith "/blog/" then some "/labs" else none
theorem blogRoutes : ["/blog","/blog/write","/blog/sample","/blog.html","/blogger"].map blogDest =
    [some "/labs",some "/labs",some "/labs",some "/labs",none] := by cbv
def cubeNodes := ([-1,0,1] : List Int).flatMap (fun x => [-1,0,1].flatMap (fun y : Int => [-1,0,1].map (fun z : Int => (x,y,z))))
theorem observerCells : cubeNodes.length = 27 ∧ (cubeNodes.filter (· != (0,0,0))).length = 26 := by decide

def orderedByTime (rows : List (String × Nat)) := rows.mergeSort (fun a b => a.2 ≤ b.2)
theorem meterOrder : (orderedByTime [("parent",2),("child",1)]).map Prod.fst = ["child","parent"] := by cbv
theorem terminalTranscriptMB : (20886134 + 50000) / 100000 = 209 := by decide
end Livnium.RemainingProducts

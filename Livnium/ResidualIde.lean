import Std

namespace Livnium.ResidualIde

/-- Strings used by the archived legacy writer and reader, including whitespace. -/
def legacyWrite (encoded : String) : String :=
  "Map<String, dynamic> get flutrix => " ++ encoded ++ ";"

def afterMarker (marker : List Char) : List Char → Option (List Char)
  | [] => none
  | c :: rest =>
    if marker.isPrefixOf (c :: rest) then some ((c :: rest).drop marker.length)
    else afterMarker marker rest

/-- The archived reader returns an empty string when its exact marker is absent. -/
theorem legacy_write_read_mismatch :
    afterMarker "Map<String,dynamic> get flutrix =>".toList
      (legacyWrite "{\"foo\":\"bar\"}").toList = none ∧ "{\"foo\":\"bar\"}" ≠ "" := by decide

/-- For existing files isRuntimeReady looks for the dependency text in two files. -/
def runtimeReady (specExists : Bool) (pubspec main : String) : Bool :=
  let marker := "json_dynamic_widget".toList
  specExists && (afterMarker marker pubspec.toList).isSome && (afterMarker marker main.toList).isSome

theorem comment_only_runtime_ready :
    runtimeReady true "name: sample\n# json_dynamic_widget\n" "// json_dynamic_widget\n" = true := by decide

/-- Each Boolean describes whether a returned text parses and passes validateSpec.
Transport failures have their own error path. -/
def checkedAttempts (initial repair : Bool) : Nat × Bool :=
  if initial then (1,true) else (2,repair)

theorem exactly_one_repair (initial repair : Bool) :
    (checkedAttempts initial repair).1 ≤ 2 ∧
    (checkedAttempts initial repair).2 = (initial || repair) := by
  cases initial <;> cases repair <;> decide

/-- Successful writes request hot reload only for a running session, before the
new UI document is recorded on disk. A failed write returns early. -/
def previewEvents (written running : Bool) : List String :=
  if !written then [] else (if running then ["reload"] else []) ++ ["persist"]

theorem preview_dispatch :
    previewEvents true true = ["reload","persist"] ∧
    previewEvents true false = ["persist"] ∧ previewEvents false true = [] := by decide

inductive Target | android | ios | web | windows | macos | linux deriving DecidableEq

def cliName : Target → String
  | .android => "android" | .ios => "ios" | .web => "web"
  | .windows => "windows" | .macos => "macos" | .linux => "linux"

theorem platform_names_distinct (a b : Target) (h : cliName a = cliName b) : a = b := by
  cases a <;> cases b <;> simp_all [cliName]

/-- For one key, the project recipe overwrites an equal key in the base map. -/
def mergedRecipe (base extension : Option String) := extension.orElse (fun _ => base)

theorem recipe_precedence (base : Option String) (recipe : String) :
    mergedRecipe base (some recipe) = some recipe ∧ mergedRecipe base none = base := by simp [mergedRecipe]

/-- ProjectArtifacts.writeSpec replaces the complete stored object.
Two readers change distinct fields using the same starting snapshot. -/
def saveSpec (_old new : String × Nat) := new

theorem stale_edit_witness :
    saveSpec (saveSpec ("old",0) ("new",0)) ("old",1) = ("old",1) ∧
    saveSpec (saveSpec ("old",0) ("new",0)) ("old",1) ≠ ("new",1) := by decide

/-- Screen ID, display label, navigation kind and target in starterDocument. -/
def starterNavigation (_displayName : String) := ("home","Home","stack","home")

theorem starter_same_navigation (a b : String) : starterNavigation a = starterNavigation b := rfl

/-- In Chats._countWidgets a map with a string-valued "type" contributes one,
regardless of its location. These fixture maps omit untyped argument wrappers,
which do not contribute to the count. -/
def countedMaps (maps : List (Option String)) : Nat := (maps.filter Option.isSome).length

theorem navigation_counted_as_widget :
    countedMaps [some "scaffold", some "text", some "stack"] = 3 ∧
    countedMaps [some "scaffold", some "text"] = 2 := by decide

end Livnium.ResidualIde

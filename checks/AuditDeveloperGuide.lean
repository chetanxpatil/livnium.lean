import Livnium.ResidualDocumentation
open Livnium.ResidualDocumentation

def main (args : List String) : IO Unit := do
  let [root] := args | throw (IO.userError "usage: AuditDeveloperGuide.lean ALL_LIVNIUM")
  let project := System.FilePath.mk root / "livgpt"
  let text ← IO.FS.readFile (project / "tasks.md")
  let readme ← IO.FS.readFile (project / "README.md")
  let deliverable := "Deliverable: `" ++ guide ++ "`"
  unless text.contains deliverable do throw (IO.userError "expected deliverable line missing")
  unless readme.contains "## Development Setup" && readme.contains "`flutter pub get`" do
    throw (IO.userError "setup check changed")
  let entries ← (project / "docs").readDir
  let found := (entries.toList.map (fun e => "docs/" ++ e.fileName)).mergeSort
  unless found == observed && missingDocs [guide] found == [guide] do
    throw (IO.userError s!"documentation inventory changed: {found}")
  if ← (project / guide).pathExists then throw (IO.userError "guide now exists")
  IO.println s!"Setup instructions found. Required: {guide}. Directory: {found}. Missing: {missingDocs [guide] found}."

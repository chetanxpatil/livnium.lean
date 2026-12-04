import LeanChecker
#eval do
  Lean.initSearchPath (← Lean.findSysroot)
  replayFromImports `Livnium
  IO.println "replaying Livnium"

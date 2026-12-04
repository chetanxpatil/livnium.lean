import Std

/-- Compare two actual byte arrays and return their first differing offset.
A length-only difference is reported at the first byte past the common prefix. -/
def firstDifference (a b : ByteArray) : Option Nat := Id.run do
  for i in [:min a.size b.size] do
    if a[i]! != b[i]! then return some i
  return if a.size == b.size then none else some (min a.size b.size)

def main (args : List String) : IO Unit := do
  let mut rest := args
  while !rest.isEmpty do
    match rest with
    | saved :: current :: tail =>
      let a ← IO.FS.readBinFile saved
      let b ← IO.FS.readBinFile current
      match firstDifference a b with
      | none => IO.println s!"same {a.size}"
      | some off =>
        IO.println s!"different {off} {a.size} {b.size} {a[off]?.map UInt8.toNat} {b[off]?.map UInt8.toNat}"
      rest := tail
    | _ => throw (IO.userError "expected pairs of committed and working file paths")

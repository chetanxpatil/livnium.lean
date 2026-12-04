import Livnium.CompressionStream
import Std.Data.HashMap

/- Independent LWB1 decoder. All probabilities use natural-number numerators
and denominators. Only the encoded stream is needed for reconstruction. -/

private abbrev scale : Nat := 281474976710656
private abbrev lower : Nat := 72057594037927936

private structure Histogram where
  total : Nat := 0
  distinct : Nat := 0
  counts : List (Nat × Nat) := []
  deriving Inhabited

private def increment (sym : Nat) : List (Nat × Nat) → List (Nat × Nat) × Bool
  | [] => ([(sym, 1)], true)
  | (k, v) :: xs =>
    if sym = k then ((k, v + 1) :: xs, false)
    else
      let (ys, fresh) := increment sym xs
      ((k, v) :: ys, fresh)

private def learn (hist : Histogram) (sym : Nat) : Histogram :=
  let (counts, fresh) := increment sym hist.counts
  ⟨hist.total + 1, hist.distinct + (if fresh then 1 else 0), counts⟩

private def readBE (bytes : ByteArray) (start count : Nat) : Nat := Id.run do
  let mut n := 0
  for i in [start:start+count] do
    n := 256 * n + bytes[i]!.toNat
  return n

private def contextKeys (data : ByteArray) : Array Nat := Id.run do
  let n := min 4 data.size
  let mut keys := #[]
  for order in [0:5] do
    -- Python's original prefix[len(prefix)-order:] uses a negative index
    -- during startup. Keeping the order and length distinct also preserves NULs.
    let take := if order ≤ n then order else min n (order - n)
    let key := (order * 256^5) + 256^take + readBE data (data.size - take) take
    keys := keys.push key
  return keys

private def boundary (rows : Array Histogram) (sym : Nat) : Nat := Id.run do
  let mut num := sym
  let mut den := 256
  for row in rows do
    if row.total > 0 then
      let below := row.counts.foldl (fun acc (k, v) => if k < sym then acc + v else acc) 0
      num := below * den + row.distinct * num
      den := den * (row.total + row.distinct)
  return sym + (scale - 256) * num / den

private def decode (stream : ByteArray) : Except String ByteArray := do
  if stream.size < 20 || stream.extract 0 4 != "LWB1".toUTF8 then throw "invalid header"
  let count := readBE stream 4 8
  let mut state := readBE stream 12 8
  if state < lower || state ≥ lower * 256 then throw "invalid decoding state"
  let mut pos := 20
  let mut out := ByteArray.empty
  let mut histograms : Std.HashMap Nat Histogram := {}
  for _ in [:count] do
    let keys := contextKeys out
    let rows := keys.map (fun k => histograms.getD k {})
    let target := state % scale
    let mut first := 0
    let mut last := 256
    let mut lo := 0
    let mut hi := scale
    -- Exactly eight bisections locate one of 256 adjacent intervals.
    for _ in [:8] do
      let mid := (first + last) / 2
      let cut := boundary rows mid
      if cut ≤ target then
        first := mid
        lo := cut
      else
        last := mid
        hi := cut
    state := Livnium.CompressionStream.pop scale lo (hi - lo) state
    while state < lower do
      if pos ≥ stream.size then throw "truncated refill"
      state := state * 256 + stream[pos]!.toNat
      pos := pos + 1
    out := out.push first.toUInt8
    for i in [:5] do
      histograms := histograms.insert keys[i]! (learn rows[i]! first)
  if pos != stream.size || state != lower then throw "inconsistent stream ending"
  return out

def main (args : List String) : IO UInt32 := do
  let [inputPath, outputPath] := args | throw (IO.userError "usage: decodeLwb INPUT OUTPUT")
  let stream ← IO.FS.readBinFile inputPath
  match decode stream with
  | .error msg => throw (IO.userError msg)
  | .ok out =>
    IO.FS.writeBinFile outputPath out
    IO.println s!"Decoded {stream.size} bytes into {out.size} bytes"
    return 0

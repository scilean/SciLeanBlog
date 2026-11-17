/-- Runs `BlogMain.lean` in the interpreter. The posts import NumLean, so a compiled generator
would have to compile and link the native code of all of Mathlib. -/
def main (args : List String) : IO UInt32 := do
  let child ← IO.Process.spawn {
    cmd := "lake"
    args := #["lean", "BlogMain.lean", "--", "--run", "BlogMain.lean"] ++ args.toArray
  }
  child.wait

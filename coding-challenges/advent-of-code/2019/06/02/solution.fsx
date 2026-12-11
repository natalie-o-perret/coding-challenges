#load "../Puzzle.fsx"
assert (Puzzle.check ())
printfn "F#: %O" (Puzzle.solve (System.IO.File.ReadAllText "../input.txt") 2)

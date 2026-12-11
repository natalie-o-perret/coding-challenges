#load "../Solver.fsx"
let solve input = Day14.solve input 2
assert (solve "498,4 -> 498,6 -> 496,6\n503,4 -> 502,4 -> 502,9 -> 494,9" = 93)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

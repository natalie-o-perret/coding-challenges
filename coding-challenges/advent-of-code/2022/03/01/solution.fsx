#load "../Solver.fsx"
let solve input = Day03.solve input 1
assert (solve "abac\nZZ" = 53)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

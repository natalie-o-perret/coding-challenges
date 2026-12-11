#load "../Solver.fsx"
let solve input = Day02.solve input 2
assert (solve "A Y\nB X\nC Z" = 12)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

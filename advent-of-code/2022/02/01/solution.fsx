#load "../Solver.fsx"
let solve input = Day02.solve input 1
assert (solve "A Y\nB X\nC Z" = 15)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

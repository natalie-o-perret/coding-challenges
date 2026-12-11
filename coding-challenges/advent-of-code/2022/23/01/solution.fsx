#load "../Solver.fsx"
let solve input = Day23.solve input 1
assert (solve "#" = 0)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

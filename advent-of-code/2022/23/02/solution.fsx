#load "../Solver.fsx"
let solve input = Day23.solve input 2
assert (solve "#" = 1)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

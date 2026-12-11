#load "../Solver.fsx"
let solve input = Day13.solve input 2
assert (solve "[[2]]\n[[6]]" = 8)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

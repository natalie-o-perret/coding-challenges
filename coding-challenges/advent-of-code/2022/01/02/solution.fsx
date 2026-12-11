#load "../Solver.fsx"
let solve input = Day01.solve input 2
assert (solve "1\n2\n\n4\n\n5" = 12L)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

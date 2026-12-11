#load "../Solver.fsx"
let solve input = Day01.solve input 1
assert (solve "1\n2\n\n4\n\n5" = 5L)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

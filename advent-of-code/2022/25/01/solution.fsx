#load "../Solver.fsx"
let solve input = Day25.solve input 1
assert (solve "2\n2" = "1-")
assert (solve "=\n=" = "-1")
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

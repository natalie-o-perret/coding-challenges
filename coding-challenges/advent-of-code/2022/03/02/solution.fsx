#load "../Solver.fsx"
let solve input = Day03.solve input 2
assert (solve "ab\nac\nad" = 1)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

#load "../Solver.fsx"
let solve input = Day18.solve input 1
assert (solve "0,0,0\n1,0,0" = 10)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

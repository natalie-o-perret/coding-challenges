#load "../Solver.fsx"
let solve input = Day13.solve input 1
assert (solve "[]\n[1]\n\n[3]\n[2]" = 1)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

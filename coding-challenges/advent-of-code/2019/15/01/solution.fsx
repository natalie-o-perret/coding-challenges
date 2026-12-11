#load "../solver.fsx"
Solver.selfTest ()
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

#load "../Solver.fsx"
Solver.selfTest ()
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") false)

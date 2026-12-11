#load "../solver.fsx"
Solver.check ()
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

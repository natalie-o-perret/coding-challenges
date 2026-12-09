#load "../Solver.fsx"
printfn "F#: %O" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 3 6)

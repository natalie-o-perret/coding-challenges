#load "../Solver.fsx"
printfn "F#: %O" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2 25)

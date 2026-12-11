#load "../solver.fsx"
assert (Solver.solve "ta-a\na-b\nb-ta" 1 = "1")
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

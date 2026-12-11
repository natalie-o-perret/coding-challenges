#load "../solver.fsx"
assert (Solver.solve "S#E.\n....\n...." 20 2 = 1L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 20 100)

#load "../solver.fsx"
assert (Solver.solve "flqrgnkx" 1 = 8108)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

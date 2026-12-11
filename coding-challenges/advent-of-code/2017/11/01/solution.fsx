#load "../solver.fsx"
assert (Solver.solve "ne,ne,sw,sw" 1 = 0)
assert (Solver.solve "se,sw,se,sw,sw" 1 = 3)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

#load "../solver.fsx"
assert (Solver.solve "ne,ne,sw,sw" 2 = 2)
assert (Solver.solve "ne,ne,ne" 2 = 3)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

#load "../solver.fsx"
assert (Solver.solve "1,0\n1,1\n1,2" 2 3 0 = "1,2")
assert (Solver.solve "0,0" 2 3 0 = "0,0")
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2 71 1024)

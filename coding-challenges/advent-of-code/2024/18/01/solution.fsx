#load "../solver.fsx"
assert (Solver.solve "1,0\n1,1\n1,2" 1 3 2 = "4")
assert (Solver.solve "0,0" 1 3 1 = "-1")
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1 71 1024)

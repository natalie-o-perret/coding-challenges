#load "../solver.fsx"
assert (Solver.solve "0 <-> 2\n1 <-> 1\n2 <-> 0" 2 = 2)
assert (Solver.solve "0 <-> 0" 2 = 1)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

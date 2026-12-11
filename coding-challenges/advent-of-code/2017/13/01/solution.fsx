#load "../solver.fsx"
assert (Solver.solve "0: 3\n1: 2\n4: 4\n6: 4" 1 = 24L)
assert (Solver.solve "1: 1" 1 = 1L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

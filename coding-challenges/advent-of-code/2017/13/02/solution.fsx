#load "../solver.fsx"
assert (Solver.solve "0: 3\n1: 2\n4: 4\n6: 4" 2 = 10L)
assert (Solver.solve "1: 1" 2 = -1L)
assert (Solver.solve "0: 2\n1: 2" 2 = -1L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

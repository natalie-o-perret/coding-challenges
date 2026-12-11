#load "../solver.fsx"
assert (Solver.solve "1\n2\n3\n2024" 2 = 23L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

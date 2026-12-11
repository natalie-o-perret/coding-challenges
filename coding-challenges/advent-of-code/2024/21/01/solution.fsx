#load "../solver.fsx"
assert (Solver.solve "029A" 2 = 1972L)
assert (Solver.solve "029A\n980A\n179A\n456A\n379A" 2 = 126384L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

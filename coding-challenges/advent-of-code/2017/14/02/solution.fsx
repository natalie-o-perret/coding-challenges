#load "../solver.fsx"
assert (Solver.regionCount [ 0; 1; 129; 258 ] = 2)
assert (Solver.regionCount [ 127; 128 ] = 2)
assert (Solver.solve "flqrgnkx" 2 = 1242)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

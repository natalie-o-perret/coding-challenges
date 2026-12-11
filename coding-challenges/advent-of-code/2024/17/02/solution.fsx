#load "../solver.fsx"
assert (Solver.loopShift [| 0; 3; 5; 4; 3; 0 |] = 3)
assert (Solver.loopShift [| 1; 0; 0; 3; 5; 4; 3; 0 |] = 0)
assert (Solver.quine [| 0; 3; 5; 4; 3; 0 |] 0UL 0UL = 117440UL)
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

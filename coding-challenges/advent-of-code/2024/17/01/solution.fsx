#load "../solver.fsx"
assert (Solver.run [| 0; 1; 5; 4; 3; 0 |] 729UL 0UL 0UL 20 = Some [| 4; 6; 3; 5; 6; 3; 5; 2; 1; 0 |])
assert (Solver.run [| 6; 1; 7; 2; 4; 0; 1; 3; 2; 5; 5; 5 |] 20UL 0UL 0UL 20 = Some [| 4 |])
assert (Solver.run [| 3; 0 |] 1UL 0UL 0UL 20 = None)
assert (Solver.run [| 3; 3; 0; 5; 4; 3; 6; 0 |] 1UL 0UL 0UL 20 = Some [| 1 |])
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

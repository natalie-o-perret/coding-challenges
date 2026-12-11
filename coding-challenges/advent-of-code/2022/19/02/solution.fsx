#load "../Solver.fsx"
let solve input = Day19.solve input 2
assert (Day19.geodes [| [| 4; 0; 0 |]; [| 2; 0; 0 |]; [| 3; 14; 0 |]; [| 2; 0; 7 |] |] 32 = 56)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

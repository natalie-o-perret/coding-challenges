#load "../Solver.fsx"
let solve input = Day19.solve input 1
assert (Day19.geodes [| [| 4; 0; 0 |]; [| 2; 0; 0 |]; [| 3; 14; 0 |]; [| 2; 0; 7 |] |] 24 = 9)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

#load "../Solver.fsx"
let solve input = Day22.solve input 1
assert (solve "...\n\n4" = 1008)
assert (solve "   ..\n   ..\n ......\n ......\n   ..\n   ..\n   ..\n   ..\n\n8R8L" = 1016)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

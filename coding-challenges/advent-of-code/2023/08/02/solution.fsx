#load "../../fsharp/solver.fsx"
open System.IO

let solve source = Solver.solve 8 2 source
Solver.check 8 2
printfn "F#: %A" (solve (File.ReadAllText "../input.txt"))

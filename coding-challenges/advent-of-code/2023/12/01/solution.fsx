#load "../../fsharp/solver.fsx"
open System.IO

let solve source = Solver.solve 12 1 source
Solver.check 12 1
printfn "F#: %A" (solve (File.ReadAllText "../input.txt"))

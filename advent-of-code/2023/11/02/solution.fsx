#load "../../fsharp/solver.fsx"
open System.IO

let solve source = Solver.solve 11 2 source
Solver.check 11 2
printfn "F#: %A" (solve (File.ReadAllText "../input.txt"))

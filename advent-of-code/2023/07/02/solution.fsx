#load "../../fsharp/solver.fsx"
open System.IO

let solve source = Solver.solve 7 2 source
Solver.check 7 2
printfn "F#: %A" (solve (File.ReadAllText "../input.txt"))

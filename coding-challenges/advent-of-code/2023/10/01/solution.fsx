#load "../../fsharp/solver.fsx"
open System.IO

let solve source = Solver.solve 10 1 source
Solver.check 10 1
printfn "F#: %A" (solve (File.ReadAllText "../input.txt"))

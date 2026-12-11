#load "../../fsharp/solver.fsx"
open System.IO

let solve source = Solver.solve 10 2 source
Solver.check 10 2
printfn "F#: %A" (solve (File.ReadAllText "../input.txt"))

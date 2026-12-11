#load "../../fsharp/solver.fsx"
open System.IO

let solve source = Solver.solve 25 1 source
Solver.check 25 1
printfn "F#: %A" (solve (File.ReadAllText "../input.txt"))

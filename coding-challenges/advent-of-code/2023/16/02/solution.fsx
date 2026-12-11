#load "../../fsharp/solver.fsx"
open System.IO

let solve source = Solver.solve 16 2 source
Solver.check 16 2
printfn "F#: %A" (solve (File.ReadAllText "../input.txt"))

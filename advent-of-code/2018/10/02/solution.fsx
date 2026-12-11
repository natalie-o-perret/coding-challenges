#load "../solver.fsx"

Solver.checks ()
let points = Solver.parse (System.IO.File.ReadAllText "../input.txt")
printfn "F#: %A" (Solver.alignment points)

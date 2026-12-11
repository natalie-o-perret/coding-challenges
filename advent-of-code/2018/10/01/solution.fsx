#load "../solver.fsx"

Solver.checks ()
let points = Solver.parse (System.IO.File.ReadAllText "../input.txt")
printfn "F#: %s" (Solver.render points (Solver.alignment points))

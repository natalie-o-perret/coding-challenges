#load "../solver.fsx"

Solver.checks ()
let state, rules = Solver.parse (System.IO.File.ReadAllText "../input.txt")
printfn "F#: %A" (Solver.grow state rules 50000000000I)

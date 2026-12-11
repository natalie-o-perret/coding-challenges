#load "../solver.fsx"
Solver.check ()
let solve source = Solver.solve 1000000000 source
System.IO.File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"

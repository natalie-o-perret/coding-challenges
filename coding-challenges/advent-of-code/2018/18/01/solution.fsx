#load "../solver.fsx"
Solver.check ()
let solve source = Solver.solve 10 source
System.IO.File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"

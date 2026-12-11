#load "../solver.fsx"
Solver.check ()
let solve source = Solver.solve 1000 source |> fst
System.IO.File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"

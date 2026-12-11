#load "../solver.fsx"
Solver.check ()
let solve source = Solver.risk source
System.IO.File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"

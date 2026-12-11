#load "../solver.fsx"
Solver.check ()
let solve source = Solver.solve source |> snd
System.IO.File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"

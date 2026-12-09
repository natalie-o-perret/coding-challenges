#load "../solver.fsx"
assert (Solver.solve "12023" false = 12L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source false |> printfn "F#: %d"

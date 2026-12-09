#load "../solver.fsx"
assert (Solver.solve "12023" true = 12L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source true |> printfn "F#: %d"

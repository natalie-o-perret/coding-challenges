#load "../solver.fsx"
assert (Solver.solve "0123456789" true = 1L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source true |> printfn "F#: %d"

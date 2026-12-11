#load "../solver.fsx"
assert (Solver.solve "0123456789" false = 1L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source false |> printfn "F#: %d"

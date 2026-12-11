#load "../solver.fsx"
assert (Solver.cost (2I, 2I, 4I, 4I, 3I, 3I) None = 0I)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source false |> printfn "F#: %A"

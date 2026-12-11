#load "../solver.fsx"
assert (Solver.solve "0" 1 = 1I)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source 75 |> printfn "F#: %A"

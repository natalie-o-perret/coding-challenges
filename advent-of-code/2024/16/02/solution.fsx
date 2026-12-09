#load "../solver.fsx"
assert (Solver.solve "#####\n#S.E#\n#####" true = 3L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source true |> printfn "F#: %d"

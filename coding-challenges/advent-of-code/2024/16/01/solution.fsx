#load "../solver.fsx"
assert (Solver.solve "#####\n#S.E#\n#####" false = 2L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source false |> printfn "F#: %d"

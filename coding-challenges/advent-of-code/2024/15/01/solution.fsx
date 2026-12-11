#load "../solver.fsx"
assert (Solver.solve "#####\n#@O.#\n#####\n\n>" false = 103L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source false |> printfn "F#: %d"

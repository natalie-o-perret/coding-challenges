#load "../solver.fsx"
assert (Solver.solve "#####\n#@O.#\n#####\n\n>>" true = 105L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source true |> printfn "F#: %d"

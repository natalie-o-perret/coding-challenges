#load "../solver.fsx"
assert (Solver.solve "p=0,0 v=0,0" false 101L 103L = 0L)

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Solver.solve source false 101L 103L |> printfn "F#: %d"

#load "../steps.fsx"
Steps.checks ()

System.IO.File.ReadAllText("../input.txt")
|> fun input -> Steps.solve input 1 0I |> fst |> printfn "F#: %s"

#load "../steps.fsx"
Steps.checks ()

System.IO.File.ReadAllText("../input.txt")
|> fun input -> Steps.solve input 5 60I |> snd |> printfn "F#: %O"

#load "../combat.fsx"
Combat.check ()

System.IO.File.ReadAllText("../input.txt")
|> fun source -> Combat.solve source true |> printfn "F#: %d"

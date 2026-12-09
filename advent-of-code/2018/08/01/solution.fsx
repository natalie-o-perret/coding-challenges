#load "../tree.fsx"
Tree.checks ()

System.IO.File.ReadAllText("../input.txt")
|> Tree.solve
|> fst
|> printfn "F#: %O"

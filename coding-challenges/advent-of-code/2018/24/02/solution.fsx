#load "../battle.fsx"
open System.IO

let solve source =
    Battle.minimumWinningBoost (Battle.parse source)

Battle.check ()
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))

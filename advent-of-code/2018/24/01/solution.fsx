#load "../battle.fsx"
open System.IO

let solve source =
    let winner, units = Battle.fight (Battle.parse source) 0I

    if winner < 0 then
        failwith "Stalemate has no winning army"

    units

Battle.check ()
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))

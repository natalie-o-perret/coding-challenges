#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day16 input 2
assert (solve "C200B40A82" = "3")
assert (solve "9C0141080250320F1802104A08" = "1")
assert (Common.rejects (fun () -> solve "D2FE29"))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

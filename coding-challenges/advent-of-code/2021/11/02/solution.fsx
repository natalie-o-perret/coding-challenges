#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day11 input 2
assert (solve "0" = "10")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

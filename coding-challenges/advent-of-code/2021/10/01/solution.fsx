#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day10 input 1
assert (solve ")\n[)\n(]" = "63")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

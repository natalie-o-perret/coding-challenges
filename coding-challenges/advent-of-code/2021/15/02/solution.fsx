#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day15 input 2
assert (solve "1" = "44")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

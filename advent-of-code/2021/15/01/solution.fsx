#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day15 input 1
assert (solve "1" = "0")
assert (solve "12\n21" = "3")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

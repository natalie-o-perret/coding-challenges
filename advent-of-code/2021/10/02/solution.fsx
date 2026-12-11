#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day10 input 2
assert (solve "([])\n([\n(]" = "11")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

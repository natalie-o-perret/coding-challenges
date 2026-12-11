#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day13 input 1
assert (solve "0,0\n2,0\n\nfold along x=1" = "1")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

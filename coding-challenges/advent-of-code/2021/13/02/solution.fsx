#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day13 input 2
assert (solve "0,0\n2,0\n0,2\n\nfold along x=1" = "#\n.\n#")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

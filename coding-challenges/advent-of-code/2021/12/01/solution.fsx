#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day12 input 1
assert (solve "start-A\nA-end\nstart-B\nB-C" = "1")
assert (Common.rejects (fun () -> solve "start-A\nA-B\nB-end"))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

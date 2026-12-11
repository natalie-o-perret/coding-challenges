#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day12 input 2
assert (solve "start-a\na-b\na-end\nb-end" = "3")
assert (Common.rejects (fun () -> solve "start-A\nA-B\nB-end"))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

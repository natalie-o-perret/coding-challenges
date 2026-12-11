#load "../../fsharp/Days23To25.fsx"

open System.IO
open Days23To25

let solve input = day25 input 1
assert (solve "." = "1")
assert (Common.rejects (fun () -> solve ">."))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day16 input 1
assert (solve "8A004A801A8002F478" = "16")
assert (Common.rejects (fun () -> solve "D2FE2"))
assert (Common.rejects (fun () -> solve "D2FE29"))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

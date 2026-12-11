#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day17 input 2
assert (solve "target area: x=20..30, y=-10..-5" = "112")
assert (solve "target area: x=2..2, y=0..0" = "1")
assert (Common.rejects (fun () -> solve "target area: x=0..0, y=0..0"))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

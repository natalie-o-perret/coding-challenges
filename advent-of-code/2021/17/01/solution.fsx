#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day17 input 1
assert (solve "target area: x=-30..-20, y=-10..-5" = "45")
assert (solve "target area: x=1..1, y=2..2" = "3")
assert (Common.rejects (fun () -> solve "target area: x=1..1, y=0..0"))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

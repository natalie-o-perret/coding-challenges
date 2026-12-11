#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day02 input 2
assert (solve "down 3\nforward 2\nup 1\nforward 1" = "24")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

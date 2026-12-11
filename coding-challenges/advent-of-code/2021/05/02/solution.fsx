#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day05 input 2
assert (solve "0,0 -> 2,0\n1,0 -> 1,2\n0,0 -> 2,2" = "3")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

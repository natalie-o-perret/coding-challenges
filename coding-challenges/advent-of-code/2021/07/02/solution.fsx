#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day07 input 2
assert (solve "16,1,2,0,4,2,7,1,2,14" = "168")
assert (solve "-2,-1" = "1")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

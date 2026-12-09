#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day07 input 1
assert (solve "16,1,2,0,4,2,7,1,2,14" = "37")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day06 input 1
assert (fish "3,4,3,1,2" 18 = 26I)
assert (solve "3,4,3,1,2" = "5934")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

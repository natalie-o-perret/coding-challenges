#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day06 input 2
assert (fish "0" 1 = 2I)
assert (solve "3,4,3,1,2" = "26984457539")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

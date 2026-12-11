#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day14 input 1
assert (polymer "AAA\n\nAA -> A" 2 = 0I)
assert (solve "AB\n\nAB -> C" = "0")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day14 input 2
assert (polymer "A" 40 = 0I)
assert (solve "AB\n\nAB -> A" = "40")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

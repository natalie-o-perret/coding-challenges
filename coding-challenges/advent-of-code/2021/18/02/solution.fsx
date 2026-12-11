#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day18 input 2
assert (solve "[1,2]\n[[3,4],5]" = "197")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

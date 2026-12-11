#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day18 input 1
assert (solve "[1,2]\n[[3,4],5]" = "143")
assert (magnitude (parseSnail "[[1,2],[[3,4],5]]") = 143I)
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

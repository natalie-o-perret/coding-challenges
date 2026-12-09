#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day21 input 1
assert (solve "Player 1 starting position: 4\nPlayer 2 starting position: 8" = "739785")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

#load "../../common/assembunny.fsx"
open System.IO

let solve text = Assembunny.run text 12L 0L
Assembunny.selfTest ()
assert (solve "inc a" = 13L)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))

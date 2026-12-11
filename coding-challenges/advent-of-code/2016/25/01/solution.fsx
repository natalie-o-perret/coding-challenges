#load "../../common/assembunny.fsx"
open System.IO

let solve text = Assembunny.clockSeed text
Assembunny.selfTest ()
assert (solve "dec a\nout a\ninc a\nout a\njnz 1 -4" = 1L)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))

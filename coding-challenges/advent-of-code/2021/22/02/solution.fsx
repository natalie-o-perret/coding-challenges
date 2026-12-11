#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day22 input 2
assert (solve "on x=-51..-49,y=0..0,z=0..0\noff x=-50..-50,y=0..0,z=0..0" = "2")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

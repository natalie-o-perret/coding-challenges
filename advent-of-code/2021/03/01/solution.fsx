#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day03 input 1
assert (solve "001\n111\n101" = "10")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

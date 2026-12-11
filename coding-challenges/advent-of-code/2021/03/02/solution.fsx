#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day03 input 2
assert (solve "001\n111\n101" = "7")
assert (solve "11\n11" = "9")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

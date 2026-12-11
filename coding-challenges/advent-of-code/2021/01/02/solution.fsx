#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day01 input 2
assert (solve "1\n2\n3\n4\n5" = "2")
assert (solve "1\n2" = "0")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day01 input 1
assert (solve "1\n2\n2\n3" = "2")
assert (solve "" = "0")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

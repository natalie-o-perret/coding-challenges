#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day08 input 1
assert (solve "acedgfb cdfbe gcdfa fbcad dab cefabd cdfgeb eafb cagedb ab | cdfeb fcadb cdfeb cdbaf" = "0")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

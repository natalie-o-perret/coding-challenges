#load "../../fsharp/Days01To08.fsx"

open System.IO
open Days01To08

let solve input = day04 input 2
assert (solve "1,2,3,4,5\n\n1 2 3 4 5\n6 7 8 9 10\n11 12 13 14 15\n16 17 18 19 20\n21 22 23 24 25" = "1550")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

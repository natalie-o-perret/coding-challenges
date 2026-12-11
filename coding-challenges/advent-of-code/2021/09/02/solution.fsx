#load "../../fsharp/Days09To16.fsx"

open System.IO
open Days09To16

let solve input = day09 input 2
assert (solve "2199943210\n3987894921\n9856789892\n8767896789\n9899965678" = "1134")
assert (solve "0122109012" = "27")
assert (solve "01221012210" = "45")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

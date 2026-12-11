#load "../../fsharp/Days23To25.fsx"

open System.IO
open Days23To25

let solve input = day23 input 2
assert (solve "#############\n#...........#\n###A#B#C#D###\n  #A#B#C#D#\n  #A#B#C#D#\n  #A#B#C#D#\n  #########" = "0")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

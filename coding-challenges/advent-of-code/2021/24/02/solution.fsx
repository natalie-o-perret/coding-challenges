#load "../../fsharp/Days23To25.fsx"

open System.IO
open Days23To25

let solve input = day24 input 2
assert (solve "inp z\nmod z 2" = "2")
assert (solve "add z 5\ninp x\nadd z x\nmod z 3" = "1")
assert (solve "inp z\ninp x\nmul z 3\neql z x" = "11")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

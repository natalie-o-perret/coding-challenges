#load "../Solver.fsx"
open System.IO
assert (Solver.bridges "0/1\n0/1\n1/1" = (4, 4))
assert (Solver.bridges "0/9\n0/1\n1/1" = (9, 3))
assert (Solver.bridges "1/2147483647" = (0, 0))

let overflowVisible =
    try
        Solver.bridges "0/2147483647\n2147483647/1" |> ignore
        false
    with :? System.OverflowException ->
        true

assert overflowVisible
File.ReadAllText "../input.txt" |> Solver.bridges |> fst |> printfn "F#: %d"

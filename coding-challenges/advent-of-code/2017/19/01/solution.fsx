#load "../Solver.fsx"
open System.IO
assert (Solver.trace " |\n A\n" = ("A", 2))
File.ReadAllText "../input.txt" |> Solver.trace |> fst |> printfn "F#: %s"

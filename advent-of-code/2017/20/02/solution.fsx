#load "../Solver.fsx"
open System.IO
assert (Solver.closest "p=<0,0,0>, v=<2,0,0>, a=<0,0,0>\np=<99999,0,0>, v=<1,0,0>, a=<0,0,0>" = 1)
assert (Solver.survivors "p=<0,0,0>, v=<1,0,0>, a=<0,0,0>\np=<4000,0,0>, v=<-1,0,0>, a=<0,0,0>" = 0)
File.ReadAllText "../input.txt" |> Solver.survivors |> printfn "F#: %d"

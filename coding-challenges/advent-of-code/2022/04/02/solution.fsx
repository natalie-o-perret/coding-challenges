#load "../Solver.fsx"
let solve input = Day04.solve input 2
assert (solve "2-8,3-7\n2-4,4-6\n1-1,2-2" = 2)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

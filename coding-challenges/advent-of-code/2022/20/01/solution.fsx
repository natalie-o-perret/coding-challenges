#load "../Solver.fsx"
let solve input = Day20.solve input 1
assert (solve "1\n2\n-3\n3\n-2\n0\n4" = 3I)
assert (solve "1\n1\n-2\n0\n3\n-2\n4" = 3I)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

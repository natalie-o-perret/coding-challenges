#load "../Solver.fsx"
let solve input = Day07.solve input 2
assert (solve "$ cd /\n50000000 a\n$ cd b\n20000000 c" = 70000000L)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

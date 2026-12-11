#load "../Solver.fsx"
let solve input = Day07.solve input 1
assert (solve "$ cd /\n10 a\n$ cd b\n20 c\n$ ls\n20 c" = 50L)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

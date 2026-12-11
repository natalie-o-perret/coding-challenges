#load "../Solver.fsx"
let solve input = Day09.solve input 1
assert (solve "R 4\nU 4\nL 3\nD 1\nR 4\nD 1\nL 5\nR 2" = 13)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

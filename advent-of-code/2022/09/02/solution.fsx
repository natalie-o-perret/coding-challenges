#load "../Solver.fsx"
let solve input = Day09.solve input 2
assert (solve "R 5\nU 8\nL 8\nD 3\nR 17\nD 10\nL 25\nU 20" = 36)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

#load "../Solver.fsx"
let solve input = Day05.solve input 2
assert (solve "[A]    \n[B] [C]\n 1   2 \n\nmove 2 from 1 to 2\nmove 1 from 2 to 1" = "AB")
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

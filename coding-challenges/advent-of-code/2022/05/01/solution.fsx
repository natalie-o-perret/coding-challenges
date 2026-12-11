#load "../Solver.fsx"
let solve input = Day05.solve input 1
assert (solve "[A]    \n[B] [C]\n 1   2 \n\nmove 2 from 1 to 2\nmove 1 from 2 to 1" = "BA")
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

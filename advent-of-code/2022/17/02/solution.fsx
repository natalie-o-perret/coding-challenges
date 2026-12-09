#load "../Solver.fsx"
let solve input = Day17.solve input 2
assert (solve "<" = 2200000000000L)
assert (solve ">" = 2600000000000L)
assert (solve ">>><<><>><<<>><>>><<<>>><<<><<<>><>><<>>" = 1514285714288L)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

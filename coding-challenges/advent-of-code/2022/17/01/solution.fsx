#load "../Solver.fsx"
let solve input = Day17.solve input 1

for jets in [ "<"; ">"; "<>"; "><<>"; "<<>><>" ] do
    assert (Day17.heightWith true 1 jets 500L = Day17.heightWith false 1 jets 500L)

assert (Day17.heightWith false 1 "<" 1000L = 2200L)
assert (Day17.heightWith false 1 ">" 1000L = 2600L)
assert (solve ">>><<><>><<<>><>>><<<>>><<<><<<>><>><<>>" = 3068L)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

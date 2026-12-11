#load "../Solver.fsx"
let solve input = Day12.solve input 2
assert (solve "Sabqponm\nabcryxxl\naccszExk\nacctuvwj\nabdefghi" = 29)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

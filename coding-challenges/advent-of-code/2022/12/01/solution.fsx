#load "../Solver.fsx"
let solve input = Day12.solve input 1
assert (solve "Sabqponm\nabcryxxl\naccszExk\nacctuvwj\nabdefghi" = 31)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

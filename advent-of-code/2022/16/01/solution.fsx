#load "../Solver.fsx"
let solve input = Day16.solve input 1

assert
    (solve "Valve AA has flow rate=0; tunnel leads to valve BB\nValve BB has flow rate=3; tunnel leads to valve AA" = 84)

printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

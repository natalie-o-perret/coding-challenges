#load "../Solver.fsx"
let solve input = Day15.solve input 1
assert (Day15.solveWith "Sensor at x=0, y=0: closest beacon is at x=3, y=0" 1 0L 2L = 6L)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

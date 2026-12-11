#load "../Solver.fsx"
let solve input = Day06.solve input 1
assert (solve "mjqjpqmgbljsphdztnvjfqwrcgsmlb" = 7)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

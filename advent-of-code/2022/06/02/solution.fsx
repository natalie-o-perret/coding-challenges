#load "../Solver.fsx"
let solve input = Day06.solve input 2
assert (solve "mjqjpqmgbljsphdztnvjfqwrcgsmlb" = 19)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

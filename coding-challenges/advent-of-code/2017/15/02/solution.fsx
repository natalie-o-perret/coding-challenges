#load "../solver.fsx"
assert (Solver.judge 65L 8921L 5 1L 1L = 1)
assert (Solver.judge 65L 8921L 1056 4L 8L = 1)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

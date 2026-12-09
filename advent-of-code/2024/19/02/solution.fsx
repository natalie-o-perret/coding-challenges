#load "../solver.fsx"
assert (Solver.solve "a, aa\n\naaa\nb" 2 = 3L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

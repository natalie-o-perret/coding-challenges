#load "../solver.fsx"
assert (Solver.solve "a, aa\n\naaa\nb" 1 = 1L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

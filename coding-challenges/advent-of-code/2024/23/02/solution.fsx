#load "../solver.fsx"
assert (Solver.solve "a-b\nb-c\nc-a\nc-d" 2 = "a,b,c")
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

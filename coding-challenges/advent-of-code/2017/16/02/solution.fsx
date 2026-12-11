#load "../solver.fsx"
assert (Solver.dance "s1,x3/4,pe/b" 5 1 = "baedc")
assert (Solver.dance "s1,x3/4,pe/b" 5 2 = "ceadb")
assert (Solver.dance "s1,x3/4,pe/b" 5 1000000000 = "abcde")
printfn "F#: %s" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

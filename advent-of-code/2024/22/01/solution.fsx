#load "../solver.fsx"
assert (Solver.step 123L = 15887950L)
assert (Solver.solve "1\n10\n100\n2024" 1 = 37327623L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

#load "../solver.fsx"
assert (Solver.solve "029A" 25 = 2379451789590L)
assert (Solver.solve "029A\n980A\n179A\n456A\n379A" 25 = 154115708116294L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 25)

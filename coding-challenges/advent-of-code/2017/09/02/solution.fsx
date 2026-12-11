#load "../solver.fsx"
assert (Solver.solve "{{<ab>},{<ab>},{<ab>},{<ab>}}" 2 = 8L)
assert (Solver.solve "<{o\"i!a,<{i<a>" 2 = 10L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 2)

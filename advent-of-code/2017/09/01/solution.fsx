#load "../solver.fsx"
assert (Solver.solve "{{<ab>},{<ab>},{<ab>},{<ab>}}" 1 = 9L)
assert (Solver.solve "{{<!!>},{<!!>}}" 2 = 0L)
assert (Solver.solve (System.String('{', 70000) + System.String('}', 70000)) 1 = 2450035000L)
printfn "F#: %d" (Solver.solve (System.IO.File.ReadAllText "../input.txt") 1)

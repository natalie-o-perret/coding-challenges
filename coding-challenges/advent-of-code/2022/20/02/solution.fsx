#load "../Solver.fsx"
let solve input = Day20.solve input 2
assert (solve "1\n2\n-3\n3\n-2\n0\n4" = 1623178306I)
assert (solve "1\n1\n-2\n0\n3\n-2\n4" = -811589153I)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

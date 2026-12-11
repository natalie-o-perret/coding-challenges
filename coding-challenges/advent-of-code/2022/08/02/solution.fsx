#load "../Solver.fsx"
let solve input = Day08.solve input 2
assert (solve "30373\n25512\n65332\n33549\n35390" = 8)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

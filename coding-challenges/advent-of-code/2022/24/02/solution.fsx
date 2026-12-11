#load "../Solver.fsx"
let solve input = Day24.solve input 2
assert (solve "#.######\n#>>.<^<#\n#.<..<<#\n#>v.><>#\n#<^v^^>#\n######.#" = 54)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

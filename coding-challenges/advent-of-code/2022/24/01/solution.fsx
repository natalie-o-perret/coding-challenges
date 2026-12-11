#load "../Solver.fsx"
let solve input = Day24.solve input 1
assert (solve "#.######\n#>>.<^<#\n#.<..<<#\n#>v.><>#\n#<^v^^>#\n######.#" = 18)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

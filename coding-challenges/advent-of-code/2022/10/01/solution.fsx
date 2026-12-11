#load "../Solver.fsx"
let solve input = Day10.solve input 1
assert (solve (String.concat "\n" (List.replicate 20 "noop")) = "20")
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

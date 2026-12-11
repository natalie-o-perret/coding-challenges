#load "../Solver.fsx"
let solve input = Day10.solve input 2
assert (solve (String.concat "\n" (List.replicate 41 "noop")) = "###.....................................\n#")
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

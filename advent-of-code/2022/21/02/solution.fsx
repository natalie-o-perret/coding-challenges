#load "../Solver.fsx"
let solve input = Day21.solve input 2
assert (solve "root: a + b\na: c / humn\nb: 3\nc: 12\nhumn: 1" = 4I)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

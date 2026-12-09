#load "../Solver.fsx"
let solve input = Day21.solve input 1
assert (solve "root: a / b\na: 9007199254740994\nb: 2" = 4503599627370497I)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))

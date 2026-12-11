#load "../Solver.fsx"

Day.checks ()
printfn "F#: %d" (Day.answer (System.IO.File.ReadAllText "../input.txt") false)

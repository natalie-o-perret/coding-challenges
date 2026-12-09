#load "../Solver.fsx"
Day.checks ()
printfn "F#: %O" (Day.answer (System.IO.File.ReadAllText "../input.txt") false)

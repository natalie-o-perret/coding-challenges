#load "../Solver.fsx"
open System.IO
assert (Solver.infect "..#\n#..\n..." 7 false = 5)
assert (Solver.infect "..#\n#..\n..." 100 true = 26)
printfn "F#: %d" (Solver.infect (File.ReadAllText "../input.txt") 10000000 true)

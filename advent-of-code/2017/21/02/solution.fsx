#load "../Solver.fsx"
open System.IO
assert (Solver.countPixels "../.# => ##./#../...\n.#./..#/### => #..#/..../..../#..#" 2 = 12L)
printfn "F#: %d" (Solver.countPixels (File.ReadAllText "../input.txt") 18)

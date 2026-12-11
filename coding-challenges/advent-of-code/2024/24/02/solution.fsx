#load "../solver.fsx"

open System.IO
open CrossedWires

let solve source =
    let values, gates = parse source in repair values gates 4

selfTest ()
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

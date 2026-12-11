#load "../solver.fsx"

open System.IO
open CrossedWires

let solve source =
    let values, gates = parse source in evaluate values gates

selfTest ()
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))

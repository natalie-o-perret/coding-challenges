#load "../Jigsaw.fsx"

let waterRoughness source = Jigsaw.solve source 2

Jigsaw.check ()
printfn "F#: %s" (waterRoughness (System.IO.File.ReadAllText "../input.txt"))

#load "../Jigsaw.fsx"

let cornerProduct source = Jigsaw.solve source 1

Jigsaw.check ()
printfn "F#: %s" (cornerProduct (System.IO.File.ReadAllText "../input.txt"))

#load "../../device.fsx"
let solve source = Device.solve source 16 2
Device.selfTest ()
printfn "F#: %d" (solve (System.IO.File.ReadAllText "../input.txt"))

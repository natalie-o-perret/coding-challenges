#load "../../device.fsx"
let solve source = Device.solve source 19 1
Device.selfTest ()
printfn "F#: %d" (solve (System.IO.File.ReadAllText "../input.txt"))

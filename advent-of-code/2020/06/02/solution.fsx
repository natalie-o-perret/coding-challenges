#load "../common.fsx"
assert (Common.solve "ab\nac\n\nb" 2 = 2I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 2))

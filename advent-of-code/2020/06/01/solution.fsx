#load "../common.fsx"
assert (Common.solve "ab\nac\n\nb" 1 = 4I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 1))

#load "../common.fsx"
assert (Common.solve "#..\n###\n###\n###\n###" 1 = 4I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 1))

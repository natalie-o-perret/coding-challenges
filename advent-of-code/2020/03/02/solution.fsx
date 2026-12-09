#load "../common.fsx"
assert (Common.solve "#..\n###\n###\n###\n###" 2 = 512I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 2))

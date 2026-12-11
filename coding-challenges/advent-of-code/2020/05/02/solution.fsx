#load "../common.fsx"
assert (Common.solve "FFFFFFBLRL\nFFFFFFBLRR\nFFFFFFBRLR" 2 = 12I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 2))

#load "../common.fsx"
assert (Common.solve "1010\n1010\n1000\n500\n520" 1 = 1020100I)
assert (Common.solve "1010\n1010\n1000\n500\n520" 2 = 260000000I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 2))

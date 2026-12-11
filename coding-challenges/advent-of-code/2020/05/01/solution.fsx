#load "../common.fsx"
assert (Common.solve "BFFFBBFRRR\nFFFBBBFRRR\nBBFFBBFRLL" 1 = 820I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 1))

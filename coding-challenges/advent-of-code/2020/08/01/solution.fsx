#load "../common.fsx"
assert (Common.solve "jmp +0\nacc +4" 1 = 0I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 1))

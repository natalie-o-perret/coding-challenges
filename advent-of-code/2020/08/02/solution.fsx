#load "../common.fsx"
assert (Common.solve "jmp +0\nacc +4" 2 = 4I)
assert (Common.solve "nop +0\nacc +3\njmp -1\nacc +7" 2 = 10I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 2))

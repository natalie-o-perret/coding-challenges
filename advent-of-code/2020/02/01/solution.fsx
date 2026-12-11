#load "../common.fsx"
assert (Common.solve "1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc" 1 = 2I)
printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 1))

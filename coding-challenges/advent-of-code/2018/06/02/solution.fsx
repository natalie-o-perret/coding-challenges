#load "../core.fsx"
assert (Core.solve "1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9" 2 32L = 16L)
assert (Core.solve "0,0" 2 3L = 13L)
assert (Core.solve "0,0\n100,100" 2 10L = 0L)

Core.solve (System.IO.File.ReadAllText "../input.txt") 2 10000L
|> printfn "F#: %d"

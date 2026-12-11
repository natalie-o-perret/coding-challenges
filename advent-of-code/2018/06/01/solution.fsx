#load "../core.fsx"
assert (Core.solve "1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9" 1 10000L = 17L)
assert (Core.solve "0,0" 1 10000L = 0L)

Core.solve (System.IO.File.ReadAllText "../input.txt") 1 10000L
|> printfn "F#: %d"

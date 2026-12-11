#load "../core.fsx"
assert (Core.solve Core.sample 1 = 50L)
assert (Core.solve "[1518-01-01 00:00] Guard #1 begins shift" 1 = 0L)
Core.solve (System.IO.File.ReadAllText "../input.txt") 1 |> printfn "F#: %d"

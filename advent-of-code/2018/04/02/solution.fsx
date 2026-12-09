#load "../core.fsx"
assert (Core.solve Core.sample 2 = 792L)
assert (Core.solve "[1518-01-01 00:00] Guard #1 begins shift" 2 = 0L)
Core.solve (System.IO.File.ReadAllText "../input.txt") 2 |> printfn "F#: %d"

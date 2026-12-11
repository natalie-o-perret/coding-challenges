open System.IO

let spinlock step count =
    if step < 0 || count < 0 then
        invalidArg "step" "Negative step or count"

    let buffer = ResizeArray<int>()
    buffer.Add 0
    let mutable position = 0

    for value in 1..count do
        position <- (position + step % buffer.Count) % buffer.Count + 1
        buffer.Insert(position, value)

    buffer[(position + 1) % buffer.Count]

assert (spinlock 3 2017 = 638)
assert (spinlock 0 3 = 0)

File.ReadAllText "../input.txt"
|> int
|> fun step -> spinlock step 2017 |> printfn "F#: %d"

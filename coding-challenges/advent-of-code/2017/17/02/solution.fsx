open System.IO

let afterZero step count =
    if step < 0L || count < 0L then
        invalidArg "step" "Negative step or count"

    let mutable position = 0L
    let mutable answer = 0L

    for value in 1L .. count do
        position <- (position + step % value) % value + 1L

        if position = 1L then
            answer <- value

    answer

assert (afterZero 3L 9L = 9L)
assert (afterZero 0L 9L = 1L)

File.ReadAllText "../input.txt"
|> int64
|> fun step -> afterZero step 50000000L |> printfn "F#: %d"

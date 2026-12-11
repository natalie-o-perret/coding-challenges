module Knot

open System.Text

let sparse (lengths: int array) size rounds =
    if size < 1 || rounds < 0 || Array.exists (fun n -> n < 0 || n > size) lengths then
        invalidArg "lengths" "Invalid knot lengths, size or rounds"

    let values = Array.init size id
    let mutable position = 0
    let mutable skip = 0

    for _ in 1..rounds do
        for length in lengths do
            for i in 0 .. length / 2 - 1 do
                let a = (position + i) % size
                let b = (position + length - 1 - i) % size
                let tmp = values[a]
                values[a] <- values[b]
                values[b] <- tmp

            position <- (position + length + skip) % size
            skip <- (skip + 1) % size

    values

let hash (text: string) =
    let lengths =
        Array.append (Encoding.UTF8.GetBytes text |> Array.map int) [| 17; 31; 73; 47; 23 |]

    sparse lengths 256 64
    |> Array.chunkBySize 16
    |> Array.map (Array.reduce (^^^) >> byte)

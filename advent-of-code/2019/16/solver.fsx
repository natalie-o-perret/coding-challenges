module Solver

open System

let parse (text: string) =
    let text = text.Trim()

    if text = "" || text |> Seq.exists (fun c -> c < '0' || c > '9') then
        failwith "Invalid signal"

    text |> Seq.map (fun c -> int c - int '0') |> Seq.toArray

let transform (digits: int array) repeats phases offset width =
    let size = Checked.(*) digits.Length repeats

    if repeats < 1 || phases < 0 || offset < 0 || offset + width > size then
        invalidArg "bounds" "Invalid signal bounds"

    let mutable values =
        Array.init (size - offset) (fun i -> digits.[(i + offset) % digits.Length])

    for _ in 1..phases do
        if offset >= size / 2 then
            let mutable total = 0

            for i in values.Length - 1 .. -1 .. 0 do
                total <- (total + values.[i]) % 10
                values.[i] <- total
        else
            let prefix = Array.scan (fun n v -> n + int64 v) 0L values

            values <-
                Array.init values.Length (fun index ->
                    let i = index + offset
                    let step = i + 1
                    let mutable total = 0L
                    let mutable start = i

                    while start < size do
                        total <- total + prefix.[min size (start + step) - offset] - prefix.[start - offset]
                        let negative = start + 2 * step

                        if negative < size then
                            total <-
                                total - prefix.[min size (negative + step) - offset]
                                + prefix.[negative - offset]

                        start <- start + 4 * step

                    int (abs total % 10L))

    values |> Array.take width |> Array.map string |> String.concat ""

let solve text part =
    let digits = parse text

    if part = 1 then
        transform digits 1 100 0 8
    else
        if digits.Length < 7 then
            failwith "Missing message offset"

        let offset = digits |> Array.take 7 |> Array.fold (fun n d -> n * 10 + d) 0
        transform digits 10000 100 offset 8

let selfTest () =
    let p = parse "12345678"
    assert (transform p 1 4 0 8 = "01029498")
    assert (transform p 1 1 4 4 = "6158")
    assert (transform p 1 4 1 7 = "1029498")

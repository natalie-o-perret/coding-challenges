open System.IO

let maxJoltage (bank: string) width =
    if
        width < 1
        || width > 12
        || bank.Length < width
        || bank |> Seq.exists (fun c -> c < '1' || c > '9')
    then
        failwith "Expected enough batteries, each rated 1 through 9"

    let mutable start = 0
    let mutable value = 0L

    for remaining in width .. -1 .. 1 do
        let mutable best = start

        for index in start + 1 .. bank.Length - remaining do
            if bank[index] > bank[best] then
                best <- index

        value <- value * 10L + int64 (int bank[best] - int '0')
        start <- best + 1

    value

let totalJoltage (source: string) width =
    source.TrimEnd('\r', '\n').Split('\n')
    |> Array.map (fun row -> maxJoltage (row.TrimEnd('\r')) width)
    |> Array.fold Checked.(+) 0L

assert (maxJoltage "123456789123" 2 = 93L)
assert (maxJoltage "9123456789123" 12 = 923456789123L)
assert (maxJoltage "111111111119" 12 = 111111111119L)
assert (maxJoltage "999999999999" 12 = 999999999999L)
let example = "123456789123\n9123456789123\n111111111119"
assert (totalJoltage example 2 = 211L)
assert (totalJoltage example 12 = 1158024689365L)
printfn "F#: %d" (totalJoltage (File.ReadAllText "../input.txt") 12)

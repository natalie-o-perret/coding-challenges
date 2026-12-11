open System
open System.IO

let solve (source: string) =
    let mutable twos = 0L
    let mutable threes = 0L

    for identifier in source.Split((null: char array), StringSplitOptions.RemoveEmptyEntries) do
        if identifier |> Seq.exists (fun c -> c < 'a' || c > 'z') then
            failwith "invalid ID"

        let counts = identifier |> Seq.countBy id |> Seq.map snd |> Set.ofSeq

        if counts.Contains 2 then
            twos <- twos + 1L

        if counts.Contains 3 then
            threes <- threes + 1L

    bigint twos * bigint threes

assert (solve "abcdef bababc abbcde abcccd aabcdd abcdee ababab" = 12I)
assert (solve "aaaa" = 0I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))

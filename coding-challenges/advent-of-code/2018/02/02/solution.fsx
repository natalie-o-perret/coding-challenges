open System
open System.IO
open System.Collections.Generic

let solve (source: string) =
    let seen = Dictionary<int * string, char>()
    let mutable answer = None

    for identifier in source.Split((null: char array), StringSplitOptions.RemoveEmptyEntries) do
        if identifier |> Seq.exists (fun c -> c < 'a' || c > 'z') then
            failwith "invalid ID"

        for position in 0 .. identifier.Length - 1 do
            let common = identifier.Remove(position, 1)
            let key = position, common

            match seen.TryGetValue key with
            | true, character when character <> identifier[position] && answer.IsNone -> answer <- Some common
            | _ -> ()

            seen[key] <- identifier[position]

    answer
    |> Option.defaultWith (fun () -> failwith "no pair differs at exactly one position")

assert (solve "abcde fghij klmno pqrst fguij axcye wvxyz" = "fgij")
assert (solve "abc abc axc" = "ac")
assert (solve "ab ba abc fghij fguij" = "fgij")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))

module Day13

open System.Text.Json

let rec comparePacket (a: JsonElement) (b: JsonElement) =
    if a.ValueKind = JsonValueKind.Number && b.ValueKind = JsonValueKind.Number then
        compare (a.GetInt64()) (b.GetInt64())
    else
        let items (p: JsonElement) =
            if p.ValueKind = JsonValueKind.Array then
                p.EnumerateArray() |> Seq.toList
            else
                [ p ]

        let rec loop aa bb =
            match aa, bb with
            | [], [] -> 0
            | [], _ -> -1
            | _, [] -> 1
            | x :: xs, y :: ys -> let c = comparePacket x y in if c = 0 then loop xs ys else c

        loop (items a) (items b)

let solve (input: string) part =
    let parse (s: string) =
        use d = JsonDocument.Parse s in d.RootElement.Clone()

    let packets =
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        )
        |> Array.map parse

    if part = 1 then
        packets
        |> Array.chunkBySize 2
        |> Array.mapi (fun i p -> if comparePacket p[0] p[1] < 0 then i + 1 else 0)
        |> Array.sum
    else
        Array.append
            (packets |> Array.mapi (fun i p -> p, i))
            [| parse "[[2]]", packets.Length; parse "[[6]]", packets.Length + 1 |]
        |> Array.sortWith (fun (a, i) (b, j) -> let c = comparePacket a b in if c = 0 then compare i j else c)
        |> Array.mapi (fun i (_, id) -> if id >= packets.Length then i + 1 else 1)
        |> Array.reduce (*)

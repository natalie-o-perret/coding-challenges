module Day03

let solve (input: string) part =
    let lines =
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        )

    let groups =
        if part = 1 then
            lines |> Array.map (fun s -> [| s[.. s.Length / 2 - 1]; s[s.Length / 2 ..] |])
        else
            Array.chunkBySize 3 lines

    groups
    |> Array.sumBy (fun g ->
        let c = g |> Array.map Set.ofSeq |> Set.intersectMany |> Seq.exactlyOne

        if c >= 'a' && c <= 'z' then int c - int 'a' + 1
        elif c >= 'A' && c <= 'Z' then int c - int 'A' + 27
        else failwith "Invalid item")

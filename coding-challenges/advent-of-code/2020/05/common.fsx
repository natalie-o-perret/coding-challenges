let solve (text: string) part =
    let seats =
        text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')
        |> Array.map (fun line ->
            if line.Length <> 10 then
                failwith "invalid boarding pass"

            line
            |> Seq.mapi (fun i c ->
                if (i < 7 && c <> 'F' && c <> 'B') || (i >= 7 && c <> 'L' && c <> 'R') then
                    failwith "invalid boarding character"

                if c = 'B' || c = 'R' then 1 else 0)
            |> Seq.fold (fun n bit -> n * 2 + bit) 0)

    let occupied = Set.ofArray seats

    if occupied.Count <> seats.Length then
        failwith "duplicate seat"

    if part = 1 then
        bigint (Array.max seats)
    else
        let candidates =
            [ Array.min seats + 1 .. Array.max seats - 1 ]
            |> List.filter (fun n ->
                not (occupied.Contains n)
                && occupied.Contains(n - 1)
                && occupied.Contains(n + 1))

        match candidates with
        | [ n ] -> bigint n
        | _ -> failwith "expected one missing seat"

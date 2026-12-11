open System.IO

let solve (source: string) =
    let rows = source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')
    let width = rows[0].Length

    if
        width = 0
        || rows
           |> Array.exists (fun r -> r.Length <> width || r |> Seq.exists (fun c -> c <> '.' && c <> '^' && c <> 'S'))
    then
        failwith "invalid manifold"

    let starts =
        [| for y in 0 .. rows.Length - 1 do
               for x in 0 .. width - 1 do
                   if rows[y][x] = 'S' then
                       yield y, x |]

    if starts.Length <> 1 then
        failwith "expected one start"

    let y, x = starts[0]
    let mutable beams = Array.zeroCreate<bigint> width
    beams[x] <- 1I
    let mutable escaped = 0I

    for row in rows[y + 1 ..] do
        let following = Array.zeroCreate<bigint> width

        for col in 0 .. width - 1 do
            let destinations = if row[col] = '^' then [ col - 1; col + 1 ] else [ col ]

            for dest in destinations do
                if dest >= 0 && dest < width then
                    following[dest] <- following[dest] + beams[col]
                else
                    escaped <- escaped + beams[col]

        beams <- following

    escaped + Array.sum beams

assert (solve "..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n" = 6I)
assert (solve "S\n^\n^\n" = 2I)
assert (solve "S.\n^.\n" = 2I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))

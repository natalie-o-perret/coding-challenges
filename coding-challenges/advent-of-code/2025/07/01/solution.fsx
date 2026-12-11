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
    let mutable beams = Set.singleton x
    let mutable total = 0

    for row in rows[y + 1 ..] do
        let mutable following = Set.empty

        for col in beams do
            if row[col] = '^' then
                total <- total + 1

                for dest in [ col - 1; col + 1 ] do
                    if dest >= 0 && dest < width then
                        following <- Set.add dest following
            else
                following <- Set.add col following

        beams <- following

    total

assert (solve "..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n" = 4)
assert (solve "S\n^\n^\n" = 1)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))

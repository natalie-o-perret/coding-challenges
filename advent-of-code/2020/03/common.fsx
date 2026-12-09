let solve (text: string) part =
    let rows = text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')
    let width = rows[0].Length

    if
        width = 0
        || Array.exists (fun (r: string) -> r.Length <> width || Seq.exists (fun c -> c <> '.' && c <> '#') r) rows
    then
        failwith "invalid tree map"

    let trees dx dy =
        [ dy..dy .. rows.Length - 1 ]
        |> List.sumBy (fun y -> if rows[y][(y / dy * dx) % width] = '#' then 1I else 0I)

    if part = 1 then
        trees 3 1
    else
        [ (1, 1); (3, 1); (5, 1); (7, 1); (1, 2) ]
        |> List.map (fun (x, y) -> trees x y)
        |> List.fold (*) 1I

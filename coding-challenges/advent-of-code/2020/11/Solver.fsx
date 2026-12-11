let solve (source: string) part =
    let rows = source.Trim().Replace("\r\n", "\n").Split('\n')
    let h, w = rows.Length, rows[0].Length

    if
        w = 0
        || (rows
            |> Array.exists (fun r -> r.Length <> w || r |> Seq.exists (fun c -> not (".L#".Contains c))))
    then
        invalidArg "source" "Invalid seating grid"

    let seats =
        set
            [ for y in 0 .. h - 1 do
                  for x in 0 .. w - 1 do
                      if rows[y][x] <> '.' then
                          yield y, x ]

    let initial = seats |> Set.filter (fun (y, x) -> rows[y][x] = '#')

    let directions =
        [ for dy in -1 .. 1 do
              for dx in -1 .. 1 do
                  if dy <> 0 || dx <> 0 then
                      yield dy, dx ]

    let neighbours =
        seats
        |> Seq.map (fun (y, x) ->
            let ns =
                directions
                |> List.choose (fun (dy, dx) ->
                    let rec ray ny nx =
                        if ny < 0 || ny >= h || nx < 0 || nx >= w then None
                        elif Set.contains (ny, nx) seats then Some(ny, nx)
                        elif part = 1 then None
                        else ray (ny + dy) (nx + dx)

                    ray (y + dy) (x + dx))

            (y, x), ns)
        |> Map.ofSeq

    let rec settle occupied =
        let next =
            seats
            |> Set.filter (fun s ->
                let count =
                    neighbours[s] |> List.filter (fun n -> Set.contains n occupied) |> List.length

                if Set.contains s occupied then
                    count < (if part = 1 then 4 else 5)
                else
                    count = 0)

        if next = occupied then Set.count next else settle next

    settle initial

let sample =
    "L.LL.LL.LL\nLLLLLLL.LL\nL.L.L..L..\nLLLL.LL.LL\nL.LL.LL.LL\nL.LLLLL.LL\n..L.L.....\nLLLLLLLLLL\nL.LLLLLL.L\nL.LLLLL.LL"

assert (solve sample 1 = 37)
assert (solve sample 2 = 26)
assert (solve "..." 2 = 0)

let solve (source: string) dimensions cycles =
    if (dimensions <> 3 && dimensions <> 4) || cycles < 0 then
        invalidArg "dimensions" "Invalid dimensions/cycles"

    let rows = source.Trim().Replace("\r\n", "\n").Split('\n')

    if
        rows[0].Length = 0
        || rows
           |> Array.exists (fun r -> r.Length <> rows[0].Length || r |> Seq.exists (fun c -> c <> '.' && c <> '#'))
    then
        invalidArg "source" "Invalid Conway grid"

    let mutable active =
        set
            [ for y in 0 .. rows.Length - 1 do
                  for x in 0 .. rows[0].Length - 1 do
                      if rows[y][x] = '#' then
                          yield x, y, 0, 0 ]

    let offsets =
        [ for a in -1 .. 1 do
              for b in -1 .. 1 do
                  for c in -1 .. 1 do
                      for d in (if dimensions = 3 then [ 0 ] else [ -1; 0; 1 ]) do
                          if (a, b, c, d) <> (0, 0, 0, 0) then
                              yield a, b, c, d ]

    for _ in 1..cycles do
        let counts = System.Collections.Generic.Dictionary<int * int * int * int, int>()

        for x, y, z, w in active do
            for a, b, c, d in offsets do
                let p = x + a, y + b, z + c, w + d

                let n =
                    match counts.TryGetValue p with
                    | true, v -> v
                    | _ -> 0

                counts[p] <- n + 1

        active <-
            counts
            |> Seq.choose (fun pair ->
                if pair.Value = 3 || (pair.Value = 2 && Set.contains pair.Key active) then
                    Some pair.Key
                else
                    None)
            |> Set.ofSeq

    active.Count

assert (solve ".#.\n..#\n###" 3 6 = 112)
assert (solve ".#.\n..#\n###" 4 6 = 848)
assert (solve "#" 4 6 = 0)

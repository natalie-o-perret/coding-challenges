let solve (source: string) sides =
    let rows =
        source.TrimEnd('\r', '\n').Split('\n')
        |> Array.map (fun row -> row.TrimEnd('\r'))

    if
        rows.Length = 0
        || rows[0].Length = 0
        || rows |> Array.exists (fun row -> row.Length <> rows[0].Length)
    then
        invalidArg "source" "Invalid garden"

    let grid =
        rows
        |> Array.mapi (fun y row -> row |> Seq.mapi (fun x c -> (x, y), c) |> Seq.toArray)
        |> Array.concat
        |> Map.ofArray

    let mutable unseen = grid |> Map.keys |> Set.ofSeq
    let mutable total = 0L

    while not unseen.IsEmpty do
        let seed = Set.minElement unseen
        unseen <- Set.remove seed unseen
        let mutable region = Set.singleton seed
        let mutable todo = [ seed ]

        while not todo.IsEmpty do
            let x, y = todo.Head
            todo <- todo.Tail

            for q in [ (x + 1, y); (x - 1, y); (x, y + 1); (x, y - 1) ] do
                if Set.contains q unseen && grid[q] = grid[seed] then
                    unseen <- Set.remove q unseen
                    region <- Set.add q region
                    todo <- q :: todo

        let mutable edges = 0L
        let mutable corners = 0L

        for x, y in region do
            for q in [ (x + 1, y); (x - 1, y); (x, y + 1); (x, y - 1) ] do
                if not (Set.contains q region) then
                    edges <- edges + 1L

            for dx in [ -1; 1 ] do
                for dy in [ -1; 1 ] do
                    let a = Set.contains (x + dx, y) region
                    let b = Set.contains (x, y + dy) region

                    if (not a && not b) || (a && b && not (Set.contains (x + dx, y + dy) region)) then
                        corners <- corners + 1L

        total <- total + int64 region.Count * (if sides then corners else edges)

    total

assert (solve "AAAA\nBBCD\nBBCC\nEEEC" false = 140L)
assert (solve "AAAA\nBBCD\nBBCC\nEEEC" true = 80L)
assert (solve "AAA\nABA\nAAA" true = 68L)

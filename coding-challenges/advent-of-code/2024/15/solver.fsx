open System

let solve (source: string) wide =
    let parts =
        source.Replace("\r\n", "\n").Trim().Split([| "\n\n" |], 2, StringSplitOptions.None)

    if parts.Length <> 2 then
        invalidArg "source" "Expected warehouse and moves"

    let rows = parts[0].Split('\n')

    if
        rows[0].Length = 0
        || rows
           |> Array.exists (fun row ->
               row.Length <> rows[0].Length
               || row |> Seq.exists (fun c -> not ("#.@O".Contains c)))
    then
        invalidArg "source" "Invalid warehouse"

    let scale = if wide then 2 else 1
    let mutable walls = Set.empty
    let mutable boxes = Set.empty
    let mutable players = []

    for y in 0 .. rows.Length - 1 do
        for x in 0 .. rows[y].Length - 1 do
            let c = rows[y][x]

            if (x = 0 || y = 0 || x = rows[y].Length - 1 || y = rows.Length - 1) && c <> '#' then
                invalidArg "source" "Warehouse must be enclosed"

            match c with
            | '#' ->
                for i in 0 .. scale - 1 do
                    walls <- Set.add (x * scale + i, y) walls
            | 'O' -> boxes <- Set.add (x * scale, y) boxes
            | '@' -> players <- (x * scale, y) :: players
            | _ -> ()

    if players.Length <> 1 then
        invalidArg "source" "Expected one robot"

    let mutable player = players.Head

    for c in parts[1] |> Seq.filter (Char.IsWhiteSpace >> not) do
        let dx, dy =
            match c with
            | '<' -> -1, 0
            | '>' -> 1, 0
            | '^' -> 0, -1
            | 'v' -> 0, 1
            | _ -> invalidArg "source" "Invalid move"

        let px, py = player
        let target = px + dx, py + dy
        let mutable todo = [ target ]
        let mutable moving = Set.empty
        let mutable blocked = false

        while not todo.IsEmpty && not blocked do
            let x, y = todo.Head
            todo <- todo.Tail

            if Set.contains (x, y) walls then
                blocked <- true
            else
                let box =
                    if Set.contains (x, y) boxes then
                        Some(x, y)
                    elif wide && Set.contains (x - 1, y) boxes then
                        Some(x - 1, y)
                    else
                        None

                match box with
                | Some(bx, by) when not (Set.contains (bx, by) moving) ->
                    moving <- Set.add (bx, by) moving

                    for i in 0 .. scale - 1 do
                        let nx, ny = bx + i + dx, by + dy

                        if not (ny = by && nx >= bx && nx < bx + scale) then
                            todo <- (nx, ny) :: todo
                | _ -> ()

        if not blocked then
            boxes <- Set.union (Set.difference boxes moving) (moving |> Set.map (fun (x, y) -> x + dx, y + dy))
            player <- target

    boxes |> Seq.sumBy (fun (x, y) -> int64 (100 * y + x))

assert (solve "#####\n#@O.#\n#####\n\n>" false = 103L)
assert (solve "#####\n#@O.#\n#####\n\n>>" true = 105L)
assert (solve "#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^" true = 204L)

open System
open System.Collections.Generic

let solve (source: string) tiles =
    let rows =
        source.TrimEnd('\r', '\n').Split('\n')
        |> Array.map (fun row -> row.TrimEnd('\r'))

    if
        rows[0].Length = 0
        || rows
           |> Array.exists (fun row ->
               row.Length <> rows[0].Length
               || row |> Seq.exists (fun c -> not ("#.SE".Contains c)))
    then
        invalidArg "source" "Invalid maze"

    let grid =
        rows
        |> Array.mapi (fun y row -> row |> Seq.mapi (fun x c -> (x, y), c) |> Seq.toArray)
        |> Array.concat
        |> Map.ofArray

    let find c =
        let positions = grid |> Map.toSeq |> Seq.filter (fun (_, v) -> v = c) |> Seq.toArray

        if positions.Length <> 1 then
            invalidArg "source" "Expected one start and end"

        fst positions[0]

    let sx, sy = find 'S'
    let ex, ey = find 'E'
    let directions = [| (1, 0); (0, 1); (-1, 0); (0, -1) |]

    let distances seeds reverse =
        let dist = Dictionary<int * int * int, int64>()
        let queue = PriorityQueue<int * int * int, int64>()

        for state in seeds do
            dist[state] <- 0L
            queue.Enqueue(state, 0L)

        while queue.Count > 0 do
            let mutable state = Unchecked.defaultof<int * int * int>
            let mutable score = 0L
            queue.TryDequeue(&state, &score) |> ignore

            if dist[state] = score then
                let x, y, d = state
                let dx, dy = directions[d]
                let sign = if reverse then -1 else 1

                for next, cost in
                    [ ((x, y, (d + 1) % 4), 1000L)
                      ((x, y, (d + 3) % 4), 1000L)
                      ((x + sign * dx, y + sign * dy, d), 1L) ] do
                    let nx, ny, _ = next

                    if Map.tryFind (nx, ny) grid |> Option.exists ((<>) '#') then
                        match dist.TryGetValue next with
                        | true, n when n <= score + cost -> ()
                        | _ ->
                            dist[next] <- score + cost
                            queue.Enqueue(next, score + cost)

        dist

    let forward = distances [ (sx, sy, 0) ] false

    let reachable =
        [ 0..3 ]
        |> List.choose (fun d ->
            match forward.TryGetValue((ex, ey, d)) with
            | true, n -> Some n
            | _ -> None)

    if reachable.IsEmpty then
        invalidArg "source" "No route"

    let best = List.min reachable

    if not tiles then
        best
    else
        let backward = distances [ for d in 0..3 -> ex, ey, d ] true

        forward
        |> Seq.choose (fun pair ->
            let x, y, _ = pair.Key in

            match backward.TryGetValue pair.Key with
            | true, n when n + pair.Value = best -> Some(x, y)
            | _ -> None)
        |> Set.ofSeq
        |> Set.count
        |> int64

assert (solve "#####\n#S.E#\n#####" false = 2L)
assert (solve "#####\n#E.S#\n#####" false = 2002L)
assert (solve "#######\n#.....#\n#S#.#E#\n#.....#\n#######" true = 12L)

module Day

open System
open System.Collections.Generic

let answer (text: string) part2 =
    let rows = text.Trim().Replace("\r", "").Split('\n')

    if
        rows.Length = 0
        || rows[0].Length = 0
        || rows
           |> Array.exists (fun r ->
               r.Length <> rows[0].Length
               || r
                  |> Seq.exists (fun c ->
                      not (c = '#' || c = '.' || c = '@' || c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z')))
    then
        failwith "Invalid key maze"

    let w, h = rows[0].Length, rows.Length
    let grid = String.Concat(rows).ToCharArray()

    let mutable starts =
        grid
        |> Array.indexed
        |> Array.choose (fun (i, c) -> if c = '@' then Some i else None)
        |> Array.toList

    if part2 && starts.Length = 1 then
        let p = starts.Head
        let x, y = p % w, p / w

        if
            x = 0
            || x = w - 1
            || y = 0
            || y = h - 1
            || [ for dy in -1 .. 1 do
                     for dx in -1 .. 1 -> grid[p + dy * w + dx] ]
               |> List.exists (fun c -> c <> '.' && c <> '@')
        then
            failwith "Cannot split entrance"

        for d in [ 0; 1; -1; w; -w ] do
            grid[p + d] <- '#'

        starts <-
            [ for dy in [ -1; 1 ] do
                  for dx in [ -1; 1 ] -> p + dy * w + dx ]

    if starts.Length <> (if part2 then 4 else 1) then
        failwith "Wrong number of entrances"

    let keys = grid |> Array.filter (fun c -> c >= 'a' && c <= 'z')

    if (Array.distinct keys).Length <> keys.Length then
        failwith "Duplicate key"

    let goal = keys |> Array.sumBy (fun c -> 1 <<< (int c - int 'a'))
    let cache = Dictionary<int * int, (int * int * int) list>()

    let reachable start held =
        match cache.TryGetValue((start, held)) with
        | true, moves -> moves
        | _ ->
            let q = Queue<int * int>()
            let seen = HashSet<int>()
            let found = ResizeArray<int * int * int>()
            q.Enqueue(start, 0)
            seen.Add(start) |> ignore

            while q.Count > 0 do
                let p, d = q.Dequeue()
                let x, y = p % w, p / w

                for nx, ny in [ x - 1, y; x + 1, y; x, y - 1; x, y + 1 ] do
                    if nx >= 0 && nx < w && ny >= 0 && ny < h then
                        let p = ny * w + nx
                        let c = grid[p]

                        if
                            c <> '#'
                            && not (c >= 'A' && c <= 'Z' && held &&& (1 <<< (int c - int 'A')) = 0)
                            && seen.Add p
                        then
                            let key = if c >= 'a' && c <= 'z' then 1 <<< (int c - int 'a') else 0

                            if key <> 0 && held &&& key = 0 then
                                found.Add(p, key, d + 1)
                            else
                                q.Enqueue(p, d + 1)

            let moves = List.ofSeq found
            cache[(start, held)] <- moves
            moves

    let start = starts, 0
    let best = Dictionary<int list * int, int>()
    let queue = PriorityQueue<int list * int, int>()
    best[start] <- 0
    queue.Enqueue(start, 0)
    let mutable result = None

    while queue.Count > 0 && result.IsNone do
        let mutable state = Unchecked.defaultof<int list * int>
        let mutable distance = 0
        queue.TryDequeue(&state, &distance) |> ignore
        let positions, held = state

        if best[state] = distance then
            if held = goal then
                result <- Some distance
            else
                positions
                |> List.iteri (fun robot p ->
                    for target, key, steps in reachable p held do
                        let updated =
                            positions |> List.mapi (fun i old -> if i = robot then target else old)

                        let next = updated, held ||| key
                        let cost = distance + steps

                        match best.TryGetValue next with
                        | true, previous when previous <= cost -> ()
                        | _ ->
                            best[next] <- cost
                            queue.Enqueue(next, cost))

    result |> Option.defaultWith (fun () -> failwith "Unreachable keys")

let checks () =
    assert (answer "#########\n#b.A.@.a#\n#########" false = 8)
    assert (answer "#######\n#@.a.b#\n#######" false = 4)
    assert (answer "#######\n#a.#Cd#\n##...##\n##.@.##\n##...##\n#cB#Ab#\n#######" true = 8)

    assert
        (answer
            "###############\n#d.ABC.#.....a#\n######@#@######\n###############\n######@#@######\n#b.....#.....c#\n###############"
            true = 24)

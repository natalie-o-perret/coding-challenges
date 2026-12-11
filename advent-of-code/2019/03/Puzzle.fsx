open System
open System.Collections.Generic

let trace (line: string) =
    let visited = Dictionary<int64 * int64, int64>()
    let mutable x = 0L
    let mutable y = 0L
    let mutable steps = 0L

    for token in line.Split(',') do
        if token.Length < 2 then
            failwith "invalid wire segment"

        let count = int64 token[1..]

        if count < 0L then
            failwith "negative distance"

        let dx, dy =
            match token[0] with
            | 'U' -> 0L, 1L
            | 'D' -> 0L, -1L
            | 'L' -> -1L, 0L
            | 'R' -> 1L, 0L
            | _ -> failwith "invalid direction"

        for _ in 1L .. count do
            x <- x + dx
            y <- y + dy
            steps <- steps + 1L

            if (x, y) <> (0L, 0L) then
                visited.TryAdd((x, y), steps) |> ignore

    visited

let solve (text: string) part =
    let lines = text.Trim().Split('\n', StringSplitOptions.TrimEntries)

    if lines.Length <> 2 then
        failwith "expected two wires"

    let a, b = trace lines[0], trace lines[1]

    a.Keys
    |> Seq.filter b.ContainsKey
    |> Seq.map (fun (x, y) -> if part = 1 then abs x + abs y else a[x, y] + b[x, y])
    |> Seq.min

let check () =
    solve "R8,U5,L5,D3\nU7,R6,D4,L4" 1 = 6L
    && solve "R8,U5,L5,D3\nU7,R6,D4,L4" 2 = 30L
    && (trace "R2,L2,R2")[1L, 0L] = 1L

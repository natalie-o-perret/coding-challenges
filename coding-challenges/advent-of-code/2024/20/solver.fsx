module Solver

open System
open System.Collections.Generic

let solve (text: string) radius saving =
    let rows = text.Trim().Replace("\r", "").Split('\n')
    let h, w = rows.Length, rows.[0].Length

    if
        rows
        |> Array.exists (fun r -> r.Length <> w || (r |> Seq.exists (fun c -> not ("#.SE".Contains c))))
    then
        failwith "Invalid grid"

    let endpoint c =
        let points =
            [ for y in 0 .. h - 1 do
                  for x in 0 .. w - 1 do
                      if rows.[y].[x] = c then
                          yield x, y ]

        if points.Length <> 1 then
            failwith "Invalid endpoint"

        points.Head

    let distances start =
        let d = Dictionary<int * int, int>()
        let q = Queue<int * int>()
        d.[start] <- 0
        q.Enqueue start

        while q.Count > 0 do
            let x, y = q.Dequeue()

            for u, v in [ x + 1, y; x - 1, y; x, y + 1; x, y - 1 ] do
                if
                    u >= 0
                    && v >= 0
                    && u < w
                    && v < h
                    && rows.[v].[u] <> '#'
                    && not (d.ContainsKey(u, v))
                then
                    d.[(u, v)] <- d.[(x, y)] + 1
                    q.Enqueue(u, v)

        d

    let start, finish = endpoint 'S', endpoint 'E'
    let ds, de = distances start, distances finish

    if not (ds.ContainsKey finish) then
        failwith "No route"

    let mutable count = 0L

    for KeyValue((x, y), d) in ds do
        for dx in -radius .. radius do
            for dy in -(radius - abs dx) .. radius - abs dx do
                match de.TryGetValue((x + dx, y + dy)) with
                | true, e when (dx <> 0 || dy <> 0) && ds.[finish] - d - abs dx - abs dy - e >= saving ->
                    count <- count + 1L
                | _ -> ()

    count

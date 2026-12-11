module Solver

open System
open System.Collections.Generic

let distance (points: (int * int) array) size prefix =
    let blocked = HashSet<int * int>(points |> Array.take prefix)
    let seen = HashSet<int * int>()
    let q = Queue<int * int * int>()

    if not (blocked.Contains(0, 0) || blocked.Contains(size - 1, size - 1)) then
        q.Enqueue(0, 0, 0)
        seen.Add(0, 0) |> ignore

    let mutable answer = -1

    while q.Count > 0 && answer < 0 do
        let x, y, d = q.Dequeue()

        if x = size - 1 && y = size - 1 then
            answer <- d
        else
            for u, v in [ x + 1, y; x - 1, y; x, y + 1; x, y - 1 ] do
                if
                    u >= 0
                    && v >= 0
                    && u < size
                    && v < size
                    && not (blocked.Contains(u, v))
                    && seen.Add(u, v)
                then
                    q.Enqueue(u, v, d + 1)

    answer

let solve (text: string) part size prefix =
    let points =
        text.Trim().Split('\n')
        |> Array.map (fun line ->
            let p = line.Trim().Split(',') |> Array.map Int32.Parse

            if p.Length <> 2 || Array.exists (fun x -> x < 0 || x >= size) p then
                failwith "Invalid coordinate"

            p.[0], p.[1])

    if part = 1 then
        distance points size (min prefix points.Length) |> string
    else
        if distance points size points.Length >= 0 then
            failwith "No blocking byte"

        let mutable lo = 0
        let mutable hi = points.Length

        while hi - lo > 1 do
            let mid = (lo + hi) / 2

            if distance points size mid < 0 then
                hi <- mid
            else
                lo <- mid

        let x, y = points.[hi - 1]
        sprintf "%d,%d" x y

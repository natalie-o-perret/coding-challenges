module Solver

open System
open System.Collections.Generic
open System.Text.RegularExpressions

let solveWith riskOnly (source: string) =
    let m = Regex.Match(source.Trim(), @"^depth: (\d+)\s+target: (\d+),(\d+)$")

    if not m.Success then
        failwith "Invalid cave"

    let depth, tx, ty =
        int m.Groups.[1].Value, int m.Groups.[2].Value, int m.Groups.[3].Value

    let erosion = Dictionary<int * int, int>()

    let rec erode x y =
        match erosion.TryGetValue((x, y)) with
        | true, v -> v
        | _ ->
            let geo =
                if (x = 0 && y = 0) || (x = tx && y = ty) then 0L
                elif y = 0 then int64 x * 16807L
                elif x = 0 then int64 y * 48271L
                else int64 (erode (x - 1) y) * int64 (erode x (y - 1))

            let v = int ((geo + int64 depth) % 20183L)
            erosion.[(x, y)] <- v
            v

    let region x y = erode x y % 3

    let risk =
        seq {
            for y in 0..ty do
                for x in 0..tx do
                    yield region x y
        }
        |> Seq.sum

    if not riskOnly && region 0 0 = 1 then
        failwith "Torch forbidden at endpoint"

    let distances = Dictionary<int * int * int, int>()
    let queue = PriorityQueue<int * int * int, int>()
    distances.[(0, 0, 1)] <- 0
    queue.Enqueue((0, 0, 1), 0)
    let mutable answer = if riskOnly then Some 0 else None

    while answer.IsNone do
        let mutable p = (0, 0, 0)
        let mutable time = 0

        if not (queue.TryDequeue(&p, &time)) then
            failwith "Unreachable target"

        if distances.[p] = time then
            let x, y, tool = p

            if p = (tx, ty, 1) then
                answer <- Some time
            else
                let neighbours =
                    seq {
                        yield (x, y, 3 - region x y - tool), 7

                        for nx, ny in [ x - 1, y; x + 1, y; x, y - 1; x, y + 1 ] do
                            if nx >= 0 && ny >= 0 && region nx ny <> tool then
                                yield (nx, ny, tool), 1
                    }

                for q, cost in neighbours do
                    let value = time + cost

                    if not (distances.ContainsKey q) || value < distances.[q] then
                        distances.[q] <- value
                        queue.Enqueue(q, value)

    risk, answer.Value

let solve source = solveWith false source
let risk source = solveWith true source |> fst

let check () =
    assert (risk "depth: 1\ntarget: 0,0" = 1)
    assert (solve "depth: 27\ntarget: 2,5" = (11, 9))
    assert (solve "depth: 510\ntarget: 10,10" = (114, 45))
    assert (solve "depth: 0\ntarget: 0,0" = (0, 0))
    assert (solve "depth: 2\ntarget: 1,1" = (6, 2))

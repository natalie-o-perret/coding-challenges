module Solver

open System
open System.Collections.Generic

let infect (source: string) bursts evolved =
    let rows = source.Replace("\r", "").TrimEnd('\n').Split('\n')

    if
        rows.Length % 2 = 0
        || (rows
            |> Array.exists (fun row ->
                row.Length <> rows.Length || (row |> Seq.exists (fun c -> c <> '.' && c <> '#'))))
    then
        failwith "Expected odd square grid"

    let nodes = Dictionary<struct (int * int), int>()
    let center = rows.Length / 2

    for y in 0 .. rows.Length - 1 do
        for x in 0 .. rows.Length - 1 do
            if rows[y][x] = '#' then
                nodes[struct (x - center, y - center)] <- 2

    let moves = [| 0, -1; 1, 0; 0, 1; -1, 0 |]
    let mutable x = 0
    let mutable y = 0
    let mutable direction = 0
    let mutable answer = 0

    for _ in 1..bursts do
        let key = struct (x, y)

        let state =
            match nodes.TryGetValue key with
            | true, v -> v
            | _ -> 0

        direction <-
            (direction
             + (if evolved then state - 1
                elif state = 2 then 1
                else -1)
             + 4) % 4

        let next = (state + (if evolved then 1 else 2)) % 4

        if next = 0 then
            nodes.Remove key |> ignore
        else
            nodes[key] <- next

        if next = 2 then
            answer <- answer + 1

        let dx, dy = moves[direction]
        x <- x + dx
        y <- y + dy

    answer

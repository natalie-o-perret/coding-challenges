module Solver

open System
open System.Collections.Generic

let pattern (text: string) =
    let rows = text.Split('/')

    if
        rows.Length < 2
        || rows.Length > 4
        || (rows
            |> Array.exists (fun row ->
                row.Length <> rows.Length || (row |> Seq.exists (fun c -> c <> '.' && c <> '#'))))
    then
        failwith "Invalid pattern"

    rows

let countPixels (source: string) iterations =
    if iterations < 0 then
        invalidArg "iterations" "Negative iterations"

    let rules = Dictionary<string, string array>()

    for line in source.Split('\n', StringSplitOptions.RemoveEmptyEntries) do
        let pair = line.Trim().Split(" => ")

        if pair.Length <> 2 then
            failwith "Invalid rule"

        let mutable rows = pattern pair[0]
        let output = pattern pair[1]

        if rows.Length > 3 || output.Length <> rows.Length + 1 then
            failwith "Invalid rule size"

        for _ in 1..4 do
            for variant in [ rows; rows |> Array.map (fun row -> String(Array.rev (row.ToCharArray()))) ] do
                let key = String.Join("/", variant)

                match rules.TryGetValue key with
                | true, previous when previous <> output -> failwith "Conflicting symmetric rules"
                | _ -> rules[key] <- output

            let n = rows.Length
            rows <- Array.init n (fun y -> String(Array.init n (fun x -> rows[n - 1 - x][y])))

    let enhance (rows: string array) =
        let n = rows.Length
        let block = if n % 2 = 0 then 2 else 3
        let output = Array.init (n / block * (block + 1)) (fun _ -> Text.StringBuilder())

        for y in 0..block .. n - 1 do
            for x in 0..block .. n - 1 do
                let key =
                    String.Join("/", rows[y .. y + block - 1] |> Array.map (fun row -> row.Substring(x, block)))

                let replacement =
                    match rules.TryGetValue key with
                    | true, v -> v
                    | _ -> failwith "Missing rule"

                for dy in 0..block do
                    output[y / block * (block + 1) + dy].Append(replacement[dy]) |> ignore

        output |> Array.map string

    let cache = Dictionary<string * int, int64>()

    let rec visit (rows: string array) remaining =
        let key = String.Join("/", rows), remaining

        match cache.TryGetValue key with
        | true, v -> v
        | _ ->
            let mutable image = rows

            for _ in 1 .. min remaining 3 do
                image <- enhance image

            let answer =
                if remaining <= 3 then
                    image
                    |> Array.sumBy (fun row -> row |> Seq.filter ((=) '#') |> Seq.length |> int64)
                else
                    [ for y in 0..3..6 do
                          for x in 0..3..6 ->
                              visit (image[y .. y + 2] |> Array.map (fun row -> row.Substring(x, 3))) (remaining - 3) ]
                    |> List.sum

            cache[key] <- answer
            answer

    visit [| ".#."; "..#"; "###" |] iterations

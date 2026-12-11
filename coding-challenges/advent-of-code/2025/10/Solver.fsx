module Solver

open System
open System.Collections.Generic
open System.Text.RegularExpressions

let sample =
    "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}"

let parse (line: string) =
    let tokens =
        line.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)

    if tokens.Length < 3 || not (Regex.IsMatch(tokens[0], "^\\[[.#]+\\]$")) then
        failwith "invalid diagram"

    let lights =
        tokens[0][1 .. tokens[0].Length - 2]
        |> Seq.map (fun c -> if c = '#' then 1L else 0L)
        |> Seq.toList

    let n = lights.Length

    if n > 60 || tokens.Length - 2 > 20 then
        failwith "expected 1..60 lights and 1..20 buttons"

    let numbers (token: string) =
        token[1 .. token.Length - 2].Split(',') |> Array.map Int64.Parse |> Array.toList

    let buttons =
        tokens[1 .. tokens.Length - 2]
        |> Array.map (fun token ->
            if not (Regex.IsMatch(token, "^\\([0-9]+(,[0-9]+)*\\)$")) then
                failwith "invalid button"

            let indexes = numbers token

            if
                List.exists (fun i -> i >= int64 n) indexes
                || (List.distinct indexes).Length <> indexes.Length
            then
                failwith "invalid indexes"

            [ for i in 0 .. n - 1 -> if List.contains (int64 i) indexes then 1L else 0L ])

    if not (Regex.IsMatch(tokens[tokens.Length - 1], "^\\{[0-9]+(,[0-9]+)*\\}$")) then
        failwith "invalid joltage"

    let target = numbers tokens[tokens.Length - 1]

    if target.Length <> n || List.exists (fun v -> v > 1000000000L) target then
        failwith "joltage dimensions or bounds"

    lights, buttons, target

let minimum (lights: int64 list, buttons: int64 list array, target: int64 list) joltage =
    // shortcut: subsets are exponential in buttons, use another exact search above 20.
    let mutable states = Map.ofList [ (List.replicate lights.Length 0L, 0L) ]

    for button in buttons do
        let old = states

        for KeyValue(state, cost) in old do
            let next = List.map2 (+) state button
            states <- Map.add next (min (cost + 1L) (Map.tryFind next states |> Option.defaultValue (cost + 1L))) states

    let parity = List.map (fun v -> v % 2L)
    let groups = states |> Map.toList |> List.groupBy (fst >> parity) |> Map.ofList

    let choices p =
        Map.tryFind p groups |> Option.defaultValue []

    if not joltage then
        choices lights
        |> List.map snd
        |> function
            | [] -> -1L
            | values -> List.min values
    else
        let memo = Dictionary<int64 list, int64>()

        let rec search goal =
            if List.forall ((=) 0L) goal then
                0L
            else
                match memo.TryGetValue goal with
                | true, value -> value
                | _ ->
                    let mutable best = -1L

                    for state, cost in choices (parity goal) do
                        if List.forall2 (<=) state goal then
                            let rest = search (List.map2 (fun t s -> (t - s) / 2L) goal state)

                            if rest >= 0L then
                                let candidate = cost + 2L * rest

                                if best < 0L || candidate < best then
                                    best <- candidate

                    memo[goal] <- best
                    best

        search target

let solve (source: string) joltage =
    let lines = source.Trim().Split('\n')

    if lines.Length > 10000 then
        failwith "machine count bound"

    lines
    |> Array.sumBy (fun line ->
        let result = minimum (parse line) joltage

        if result < 0L then
            failwith "infeasible machine"

        result)

let selfTest () =
    assert (solve sample false = 7L && solve sample true = 33L)
    assert (solve "[##] (0) (1) (0,1) {1000000000,1000000000}" true = 1000000000L)
    assert (solve "[.] (0) (0) {0}" true = 0L)
    assert (minimum (parse "[##] (0,1) {1,2}") true = -1L)
    assert (minimum (parse "[.#] (0) {0,0}") false = -1L)
    assert (solve "[#] (0) (0) (0) {7}" true = 7L)

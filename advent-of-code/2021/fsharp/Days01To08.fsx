#load "Common.fsx"

open System
open System.Numerics
open System.Collections.Generic
open System.Text.RegularExpressions
open Microsoft.FSharp.Core.Operators.Checked
open Common

let day01 input part =
    let values = lines input |> Array.map int64
    let gap = if part = 1 then 1 else 3

    [ gap .. values.Length - 1 ]
    |> List.filter (fun i -> values[i] > values[i - gap])
    |> List.length
    |> string

let day02 input part =
    let mutable x = 0I
    let mutable depth = 0I
    let mutable aim = 0I

    for line in lines input do
        let words = line.Split(' ', StringSplitOptions.RemoveEmptyEntries)
        require (words.Length = 2) "Invalid command"
        let n = BigInteger.Parse words[1]
        require (n >= 0I) "Negative movement"

        match words[0] with
        | "forward" ->
            x <- x + n

            if part = 2 then
                depth <- depth + aim * n
        | "down" -> if part = 1 then depth <- depth + n else aim <- aim + n
        | "up" -> if part = 1 then depth <- depth - n else aim <- aim - n
        | _ -> invalidArg "input" "Unknown command"

    string (x * depth)

let binary (bits: string) =
    bits |> Seq.fold (fun n c -> n * 2I + bigint (int c - int '0')) 0I

let day03 input part =
    let rows = lines input
    require (rows.Length > 0 && rows[0].Length > 0) "Empty report"

    require
        (rows
         |> Array.forall (fun r -> r.Length = rows[0].Length && r |> Seq.forall (fun c -> c = '0' || c = '1')))
        "Invalid binary report"

    let width = rows[0].Length

    if part = 1 then
        let gamma =
            String(
                Array.init width (fun i ->
                    if 2 * (rows |> Array.filter (fun r -> r[i] = '1') |> Array.length) >= rows.Length then
                        '1'
                    else
                        '0')
            )
            |> binary

        string (gamma * (BigInteger.Pow(2I, width) - 1I - gamma))
    else
        let rating oxygen =
            let mutable candidates = rows
            let mutable i = 0

            while candidates.Length > 1 && i < width do
                let ones = candidates |> Array.filter (fun r -> r[i] = '1') |> Array.length
                let zeros = candidates.Length - ones

                let bit =
                    if ones = 0 then
                        '0'
                    elif zeros = 0 then
                        '1'
                    elif (if oxygen then ones >= zeros else ones < zeros) then
                        '1'
                    else
                        '0'

                candidates <- candidates |> Array.filter (fun r -> r[i] = bit)
                i <- i + 1

            require (candidates.Length > 0 && (Array.distinct candidates).Length = 1) "No unique rating"
            binary candidates[0]

        string (rating true * rating false)

let day04 input part =
    let chunks = blocks input
    require (chunks.Length >= 2) "Missing bingo boards"
    let draws = chunks[0].Split(',') |> Array.map int64

    let boards =
        chunks[1..]
        |> Array.map (fun b ->
            lines b
            |> Array.map (fun r ->
                r.Split([| ' '; '\t' |], StringSplitOptions.RemoveEmptyEntries)
                |> Array.map int64))

    require
        (boards
         |> Array.forall (fun b -> b.Length = 5 && b |> Array.forall (fun r -> r.Length = 5)))
        "Invalid bingo board"

    let marked, won = HashSet<int64>(), HashSet<int>()
    let mutable answer = None

    for draw in draws do
        if answer.IsNone then
            marked.Add draw |> ignore

            for i = 0 to boards.Length - 1 do
                if answer.IsNone && not (won.Contains i) then
                    let board = boards[i]

                    let win =
                        board |> Array.exists (Array.forall marked.Contains)
                        || [| 0..4 |]
                           |> Array.exists (fun x -> board |> Array.forall (fun r -> marked.Contains r[x]))

                    if win then
                        won.Add i |> ignore

                        let score =
                            (board
                             |> Array.collect id
                             |> Array.filter (marked.Contains >> not)
                             |> Array.sumBy bigint)
                            * bigint draw

                        if part = 1 || won.Count = boards.Length then
                            answer <- Some score

    require answer.IsSome "Not every required board wins"
    string answer.Value

let day05 input part =
    let counts = Dictionary<int64 * int64, int>()

    for line in lines input do
        let m = Regex.Match(line, @"^(-?\d+),(-?\d+)\s*->\s*(-?\d+),(-?\d+)$")
        require m.Success "Invalid vent"
        let n = m.Groups |> Seq.skip 1 |> Seq.map (fun g -> int64 g.Value) |> Seq.toArray
        let dx, dy = n[2] - n[0], n[3] - n[1]

        if part = 2 || dx = 0L || dy = 0L then
            require
                (dx = 0L || dy = 0L || abs dx = abs dy)
                "Only horizontal, vertical and 45 degree vents are supported"

            for i in 0L .. max (abs dx) (abs dy) do
                let p = n[0] + i * int64 (sign dx), n[1] + i * int64 (sign dy)

                let previous =
                    match counts.TryGetValue p with
                    | true, n -> n
                    | _ -> 0

                counts[p] <- previous + 1

    counts.Values |> Seq.filter (fun n -> n >= 2) |> Seq.length |> string

let fish input days =
    let counts = Array.zeroCreate<bigint> 9

    for token in (input: string).Trim().Split(',') do
        let n = int token
        require (n >= 0 && n <= 8) "Invalid fish timer"
        counts[n] <- counts[n] + 1I

    for _ = 1 to days do
        let born = counts[0]
        Array.Copy(counts, 1, counts, 0, 8)
        counts[8] <- born
        counts[6] <- counts[6] + born

    Array.sum counts

let day06 input part =
    fish input (if part = 1 then 80 else 256) |> string

let day07 (input: string) part =
    let positions = input.Trim().Split(',') |> Array.map BigInteger.Parse |> Array.sort
    require (positions.Length > 0) "Empty crab positions"

    let cost target =
        positions
        |> Array.sumBy (fun p -> let d = abs (p - target) in if part = 1 then d else d * (d + 1I) / 2I)

    if part = 1 then
        cost positions[positions.Length / 2] |> string
    else
        let mean = Array.sum positions / bigint positions.Length
        [ cost (mean - 1I); cost mean; cost (mean + 1I) ] |> List.min |> string

let day08 input part =
    let mask (text: string) =
        require
            (text.Length > 0
             && text |> Seq.forall (fun c -> c >= 'a' && c <= 'g')
             && (text |> Seq.distinct |> Seq.length) = text.Length)
            "Invalid segments"

        text |> Seq.fold (fun m c -> m ||| (1 <<< (int c - int 'a'))) 0

    let size m = int (BitOperations.PopCount(uint32 m))
    let mutable answer = 0L

    for line in lines input do
        let halves = line.Split('|')
        require (halves.Length = 2) "Invalid display"

        let tokens (s: string) =
            s.Split(' ', StringSplitOptions.RemoveEmptyEntries) |> Array.map mask

        let signals, output = tokens halves[0], tokens halves[1]

        require
            (signals.Length = 10 && (Array.distinct signals).Length = 10 && output.Length = 4)
            "Invalid display patterns"

        if part = 1 then
            answer <-
                answer
                + int64 (
                    output
                    |> Array.filter (fun m -> List.contains (size m) [ 2; 3; 4; 7 ])
                    |> Array.length
                )
        else
            let digits = Array.zeroCreate 10

            let unique predicate =
                let found = Array.filter predicate signals
                require (found.Length = 1) "Ambiguous display patterns"
                found[0]

            digits[1] <- unique (fun m -> size m = 2)
            digits[4] <- unique (fun m -> size m = 4)
            digits[7] <- unique (fun m -> size m = 3)
            digits[8] <- unique (fun m -> size m = 7)
            digits[9] <- unique (fun m -> size m = 6 && (m &&& digits[4]) = digits[4])
            digits[0] <- unique (fun m -> size m = 6 && m <> digits[9] && (m &&& digits[1]) = digits[1])
            digits[6] <- unique (fun m -> size m = 6 && m <> digits[9] && m <> digits[0])
            digits[3] <- unique (fun m -> size m = 5 && (m &&& digits[1]) = digits[1])
            digits[5] <- unique (fun m -> size m = 5 && (m &&& digits[6]) = m)
            digits[2] <- unique (fun m -> size m = 5 && m <> digits[3] && m <> digits[5])

            let value =
                output
                |> Array.fold
                    (fun n m ->
                        require (Array.contains m digits) "Unknown output pattern"
                        n * 10 + Array.findIndex ((=) m) digits)
                    0

            answer <- answer + int64 value

    string answer

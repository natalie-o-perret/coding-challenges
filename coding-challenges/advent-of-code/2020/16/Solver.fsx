open System
open System.Text.RegularExpressions

let solve (source: string) part =
    let sections = source.Trim().Replace("\r\n", "\n").Split("\n\n")

    if sections.Length <> 3 then
        invalidArg "source" "Invalid ticket sections"

    let rules =
        sections[0].Split('\n')
        |> Array.map (fun line ->
            let m = Regex.Match(line, @"^([a-z ]+): ([0-9]+)-([0-9]+) or ([0-9]+)-([0-9]+)$")

            if not m.Success then
                invalidArg "source" "Invalid field rule"

            let a, b, c, d =
                bigint.Parse m.Groups[2].Value,
                bigint.Parse m.Groups[3].Value,
                bigint.Parse m.Groups[4].Value,
                bigint.Parse m.Groups[5].Value

            if a > b || c > d then
                invalidArg "source" "Invalid field bounds"

            m.Groups[1].Value, (a, b, c, d))

    if (rules |> Array.map fst |> Set.ofArray |> Set.count) <> rules.Length then
        invalidArg "source" "Duplicate field"

    let ticket (line: string) =
        if not (Regex.IsMatch(line, @"^[0-9]+(,[0-9]+)*$")) then
            invalidArg "source" "Invalid ticket"

        let values = line.Split(',') |> Array.map bigint.Parse

        if values.Length <> rules.Length then
            invalidArg "source" "Ticket width mismatch"

        values

    let own, nearby = sections[1].Split('\n'), sections[2].Split('\n')

    if own.Length <> 2 || own[0] <> "your ticket:" || nearby[0] <> "nearby tickets:" then
        invalidArg "source" "Invalid headers"

    let mine = ticket own[1]
    let tickets = nearby[1..] |> Array.map ticket

    let accepts (_, (a, b, c, d)) n =
        (a <= n && n <= b) || (c <= n && n <= d)

    let validNumber n =
        rules |> Array.exists (fun r -> accepts r n)

    if part = 1 then
        tickets |> Array.sumBy (Array.filter (validNumber >> not) >> Array.sum)
    else
        let valid =
            Array.append [| mine |] (tickets |> Array.filter (Array.forall validNumber))

        let candidates =
            Array.init rules.Length (fun col ->
                set
                    [ for r in 0 .. rules.Length - 1 do
                          if valid |> Array.forall (fun t -> accepts rules[r] t[col]) then
                              yield r ])

        let solutions = ResizeArray<Map<int, int>>()

        let rec search (mapping: Map<int, int>) used =
            if solutions.Count <= 1 then
                if mapping.Count = rules.Length then
                    solutions.Add mapping
                else
                    let col =
                        [ 0 .. rules.Length - 1 ]
                        |> List.filter (fun c -> not (mapping.ContainsKey c))
                        |> List.minBy (fun c -> Set.difference candidates[c] used |> Set.count)

                    for r in Set.difference candidates[col] used do
                        search (Map.add col r mapping) (Set.add r used)

        search Map.empty Set.empty

        if solutions.Count <> 1 then
            invalidArg "source" "Impossible or ambiguous field assignment"

        solutions[0]
        |> Map.fold
            (fun product col r ->
                if (fst rules[r]).StartsWith "departure" then
                    product * mine[col]
                else
                    product)
            1I

let sample =
    "departure class: 0-1 or 4-19\nrow: 0-5 or 8-19\nseat: 0-13 or 16-19\n\nyour ticket:\n11,12,13\n\nnearby tickets:\n3,9,18\n15,1,5\n5,14,9"

assert (solve sample 1 = 0I)
assert (solve sample 2 = 12I)

assert
    (solve
        "class: 1-3 or 5-7\nrow: 6-11 or 33-44\nseat: 13-40 or 45-50\n\nyour ticket:\n7,1,14\n\nnearby tickets:\n7,3,47\n40,4,50\n55,2,20\n38,6,12"
        1 = 71I)

let ambiguousRejected =
    try
        solve "a: 0-9 or 20-30\nb: 0-9 or 20-30\n\nyour ticket:\n1,2\n\nnearby tickets:\n3,4" 2
        |> ignore

        false
    with :? System.ArgumentException ->
        true

assert ambiguousRejected

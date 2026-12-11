module Day15

open System.Text.RegularExpressions

let solveWith (input: string) part row bound =
    let sensors =
        input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun l ->
            match Regex.Matches(l, @"-?\d+") |> Seq.map (fun m -> int64 m.Value) |> Seq.toArray with
            | [| x; y; a; b |] -> x, y, a, b, abs (x - a) + abs (y - b)
            | _ -> failwith "Invalid sensor")

    let coverage y clip =
        let merged = ResizeArray<int64 * int64>()

        sensors
        |> Array.choose (fun (x, sy, _, _, r) ->
            let w = r - abs (sy - y)

            let a, b =
                if clip then
                    max 0L (x - w), min bound (x + w)
                else
                    x - w, x + w

            if w < 0L || a > b then None else Some(a, b))
        |> Array.sortBy fst
        |> Array.iter (fun (a, b) ->
            if merged.Count = 0 || a > snd merged[merged.Count - 1] + 1L then
                merged.Add(a, b)
            else
                let c, d = merged[merged.Count - 1] in merged[merged.Count - 1] <- c, max b d)

        merged

    if part = 1 then
        (coverage row false |> Seq.sumBy (fun (a, b) -> b - a + 1L))
        - (sensors
           |> Array.choose (fun (_, _, a, b, _) -> if b = row then Some a else None)
           |> Array.distinct
           |> Array.length
           |> int64)
    else
        let mutable answer = None

        let gap a b y =
            if a <= b then
                if a <> b || answer.IsSome then
                    failwith "Uncovered point is not unique"

                answer <- Some(a, y)

        for y in 0L .. bound do
            let mutable x = 0L

            for a, b in coverage y true do
                gap x (a - 1L) y
                x <- b + 1L

            gap x bound y

        match answer with
        | Some(x, y) -> x * 4000000L + y
        | None -> failwith "No uncovered point"

let solve input part = solveWith input part 2000000L 4000000L

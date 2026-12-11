module Day19

open System.Collections.Generic
open System.Text.RegularExpressions

let geodes (costs: int array array) minutes =
    let caps = Array.init 3 (fun r -> costs |> Array.map (fun c -> c[r]) |> Array.max)
    let memo = Dictionary<int * int * int * int * int * int * int * int, int>()

    let rec search t (stock: int array) (robots: int array) =
        if t = 0 then
            0
        else
            let stock =
                Array.init 3 (fun r -> min stock[r] (max 0 (caps[r] * t - robots[r] * (t - 1))))

            let key =
                t, stock[0], stock[1], stock[2], robots[0], robots[1], robots[2], robots[3]

            match memo.TryGetValue key with
            | true, v -> v
            | _ ->
                let mutable best = robots[3] * t

                for kind in 3..-1..0 do
                    if kind = 3 || robots[kind] < caps[kind] then
                        let mutable wait = 0
                        let mutable possible = true

                        for r in 0..2 do
                            if costs[kind][r] > stock[r] then
                                if robots[r] = 0 then
                                    possible <- false
                                else
                                    wait <- max wait ((costs[kind][r] - stock[r] + robots[r] - 1) / robots[r])

                        let elapsed = wait + 1
                        let left = t - elapsed

                        if possible && left > 0 then
                            let next = Array.copy robots
                            next[kind] <- next[kind] + 1

                            if robots[3] * elapsed + next[3] * left + left * (left - 1) / 2 > best then
                                let resources =
                                    Array.init 3 (fun r -> stock[r] + robots[r] * elapsed - costs[kind][r])

                                best <- max best (robots[3] * elapsed + search left resources next)

                memo[key] <- best
                best

    search minutes [| 0; 0; 0 |] [| 1; 0; 0; 0 |]

let solve (input: string) part =
    let plans =
        input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun l -> Regex.Matches(l, @"\d+") |> Seq.map (fun m -> int m.Value) |> Seq.toArray)

    plans
    |> Array.truncate (if part = 1 then plans.Length else 3)
    |> Array.map (fun n ->
        if n.Length <> 7 then
            failwith "Invalid blueprint"

        let g =
            geodes
                [| [| n[1]; 0; 0 |]
                   [| n[2]; 0; 0 |]
                   [| n[3]; n[4]; 0 |]
                   [| n[5]; 0; n[6] |] |]
                (if part = 1 then 24 else 32)

        if part = 1 then int64 n[0] * int64 g else int64 g)
    |> (if part = 1 then Array.sum else Array.fold (*) 1L)

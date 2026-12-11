module Day16

open System.Text.RegularExpressions
open System.Collections.Generic
open System.Numerics

let solve (input: string) part =
    let nodes =
        input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun l ->
            let m =
                Regex.Match(l.Trim(), @"^Valve ([A-Z]+) has flow rate=(\d+); tunnels? leads? to valves? (.+)$")

            if not m.Success then
                failwith "Invalid valve"

            m.Groups[1].Value, (int m.Groups[2].Value, m.Groups[3].Value.Split(", ")))
        |> dict

    let valves =
        nodes
        |> Seq.filter (fun p -> fst p.Value > 0)
        |> Seq.map (fun p -> p.Key, fst p.Value)
        |> Seq.sortBy fst
        |> Seq.toArray

    let n = valves.Length
    let dist = Array2D.create (n + 1) n 1000000

    for i in 0..n do
        let start = if i = n then "AA" else fst valves[i]
        let q = Queue<string * int>()
        let seen = HashSet<string>()
        let dd = Dictionary<string, int>()
        q.Enqueue(start, 0)
        seen.Add start |> ignore

        while q.Count > 0 do
            let name, d = q.Dequeue()
            dd[name] <- d

            for e in snd nodes[name] do
                if seen.Add e then
                    q.Enqueue(e, d + 1)

        for j in 0 .. n - 1 do
            match dd.TryGetValue(fst valves[j]) with
            | true, d -> dist[i, j] <- d
            | _ -> ()

    let best = Dictionary<bigint, int>()
    let cache = Dictionary<int * int * bigint, int>()

    let rec visit pos time mask score =
        let key = pos, time, mask

        match cache.TryGetValue key with
        | true, old when old >= score -> ()
        | _ ->
            cache[key] <- score

            let old =
                match best.TryGetValue mask with
                | true, v -> v
                | _ -> 0

            best[mask] <- max old score

            for j in 0 .. n - 1 do
                let left = time - dist[pos, j] - 1

                if mask &&& (1I <<< j) = 0I && left > 0 then
                    visit j left (mask ||| (1I <<< j)) (score + left * snd valves[j])

    visit n (if part = 1 then 30 else 26) 0I 0

    if part = 1 then
        Seq.max best.Values
    elif n <= 22 then
        let subset = Array.zeroCreate (1 <<< n)

        for p in best do
            subset[int p.Key] <- p.Value

        for bit in 0 .. n - 1 do
            for mask in 0 .. subset.Length - 1 do
                if mask &&& (1 <<< bit) <> 0 then
                    subset[mask] <- max subset[mask] subset[mask ^^^ (1 <<< bit)]

        best
        |> Seq.map (fun p -> p.Value + subset[(subset.Length - 1) ^^^ int p.Key])
        |> Seq.max
    else
        let ordered = best |> Seq.sortByDescending (fun p -> p.Value) |> Seq.toArray
        let mutable answer = 0
        let mutable i = 0

        while i < ordered.Length && ordered[i].Value * 2 > answer do
            let mutable j = i
            let mutable found = false

            while j < ordered.Length && ordered[i].Value + ordered[j].Value > answer && not found do
                if ordered[i].Key &&& ordered[j].Key = 0I then
                    answer <- ordered[i].Value + ordered[j].Value
                    found <- true

                j <- j + 1

            i <- i + 1

        answer

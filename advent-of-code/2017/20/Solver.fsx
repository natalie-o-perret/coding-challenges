module Solver

open System
open System.Text.RegularExpressions
open System.Collections.Generic

let parse (source: string) =
    let pattern =
        @"^p=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*v=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*a=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>$"

    let particles =
        source.Split('\n', StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun line ->
            let m = Regex.Match(line.Trim(), pattern)

            if not m.Success then
                failwith "Invalid particle"

            [| for i in 1..9 -> bigint.Parse m.Groups[i].Value |])

    if particles.Length = 0 then
        failwith "No particles"

    particles

let closest source =
    parse source
    |> Array.mapi (fun i p ->
        let key = Array.create 3 0I

        for axis in 0..2 do
            let x, v, a = p[axis], p[axis + 3], p[axis + 6]

            let s =
                bigint (
                    sign (
                        if a <> 0I then a
                        elif v <> 0I then v
                        else x
                    )
                )

            key[0] <- key[0] + s * a
            key[1] <- key[1] + s * (a + 2I * v)
            key[2] <- key[2] + s * 2I * x

        key, i)
    |> Array.min
    |> snd

let isqrt n =
    let mutable low = 0I
    let mutable high = n + 1I

    while high - low > 1I do
        let mid = (low + high) / 2I
        if mid * mid <= n then low <- mid else high <- mid

    low

let roots a b c =
    if a = 0I then
        if b = 0I then
            if c = 0I then None else Some Set.empty
        else
            Some(
                if -c % b = 0I && -c / b >= 0I then
                    Set.singleton (-c / b)
                else
                    Set.empty
            )
    else
        let d = b * b - 4I * a * c

        if d < 0I then
            Some Set.empty
        else
            let r = isqrt d

            Some(
                if r * r <> d then
                    Set.empty
                else
                    [ -b - r; -b + r ]
                    |> List.filter (fun n -> n % (2I * a) = 0I && n / (2I * a) >= 0I)
                    |> List.map (fun n -> n / (2I * a))
                    |> Set.ofList
            )

let survivors source =
    let particles = parse source
    let events = SortedDictionary<bigint, ResizeArray<int * int>>()

    for i in 0 .. particles.Length - 1 do
        for j in 0 .. i - 1 do
            let mutable times = None

            for axis in 0..2 do
                let p = particles[i][axis] - particles[j][axis]
                let v = particles[i][axis + 3] - particles[j][axis + 3]
                let a = particles[i][axis + 6] - particles[j][axis + 6]

                match roots a (a + 2I * v) (2I * p) with
                | None -> ()
                | Some t ->
                    times <-
                        Some(
                            match times with
                            | None -> t
                            | Some previous -> Set.intersect previous t
                        )

            for t in Option.defaultValue (Set.singleton 0I) times do
                if not (events.ContainsKey t) then
                    events[t] <- ResizeArray()

                events[t].Add(i, j)

    let alive = Array.create particles.Length true

    for pairs in events.Values do
        let removed = HashSet<int>()

        for i, j in pairs do
            if alive[i] && alive[j] then
                removed.Add i |> ignore
                removed.Add j |> ignore

        for i in removed do
            alive[i] <- false

    alive |> Array.filter id |> Array.length

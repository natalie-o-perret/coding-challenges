open System
open System.IO
open System.Collections.Generic
open System.Text.RegularExpressions

let solve (text: string) extra =
    let elements = Dictionary<string, int array>()
    let lines = text.Trim().Split('\n')

    if lines.Length <> 4 then
        invalidArg "text" "Expected four floors"

    for floor in 0..3 do
        let name = [| "first"; "second"; "third"; "fourth" |][floor]

        if not (lines[floor].StartsWith($"The {name} floor contains ")) then
            invalidArg "text" "Invalid floor"

        for m in Regex.Matches(lines[floor], @"([a-z]+)(?:-compatible)? (generator|microchip)") do
            let name = m.Groups[1].Value
            let k = if m.Groups[2].Value = "generator" then 0 else 1

            if not (elements.ContainsKey name) then
                elements[name] <- [| -1; -1 |]

            if elements[name][k] <> -1 then
                invalidArg "text" "Duplicate item"

            elements[name][k] <- floor

    if elements.Count = 0 || (elements.Values |> Seq.exists (Array.contains -1)) then
        invalidArg "text" "Incomplete pairs"

    let pairs = elements.Values |> Seq.map (fun p -> 4 * p[0] + p[1]) |> Seq.toArray
    let pairs = if extra then Array.append pairs [| 0; 0 |] else pairs
    let n = pairs.Length

    if n > 15 then
        invalidArg "text" "State exceeds 64-bit encoding"

    let safe ps =
        let generators = ps |> Array.fold (fun mask p -> mask ||| (1 <<< (p / 4))) 0

        ps
        |> Array.forall (fun p -> p / 4 = p % 4 || generators &&& (1 <<< (p % 4)) = 0)

    let key e (ps: int array) =
        Array.sortInPlace ps

        ps
        |> Array.indexed
        |> Array.fold (fun k (i, p) -> k ||| (uint64 p <<< (2 + 4 * i))) (uint64 e)

    if not (safe pairs) then
        invalidArg "text" "Unsafe initial state"

    let start = key 0 pairs
    let seen = HashSet<uint64>([ start ])
    let queue = Queue<uint64 * int>()
    queue.Enqueue(start, 0)
    let mutable answer = -1

    while queue.Count > 0 && answer < 0 do
        let state, d = queue.Dequeue()
        let e = int (state &&& 3UL)
        let ps = Array.init n (fun i -> int ((state >>> (2 + 4 * i)) &&& 15UL))

        if Array.forall ((=) 15) ps then
            answer <- d
        else
            let items =
                [| for i in 0 .. n - 1 do
                       if ps[i] / 4 = e then
                           yield 2 * i

                       if ps[i] % 4 = e then
                           yield 2 * i + 1 |]

            for dest in [ e - 1; e + 1 ] do
                if
                    dest >= 0
                    && dest < 4
                    && (dest > e || (ps |> Array.exists (fun p -> p / 4 < e || p % 4 < e)))
                then
                    for a in 0 .. items.Length - 1 do
                        for b in a .. items.Length - 1 do
                            let moved = Array.copy ps

                            let move item =
                                moved[item / 2] <- moved[item / 2] + (dest - e) * (if item % 2 = 0 then 4 else 1)

                            move items[a]

                            if b <> a then
                                move items[b]

                            if safe moved then
                                let k = key dest moved

                                if seen.Add k then
                                    queue.Enqueue(k, d + 1)

    if answer < 0 then
        invalidArg "text" "No solution"

    answer

let sample =
    "The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.\nThe second floor contains a hydrogen generator.\nThe third floor contains a lithium generator.\nThe fourth floor contains nothing relevant."

assert (solve sample false = 11)

solve (File.ReadAllText "../input.txt") (Path.GetFileName(Environment.CurrentDirectory) = "02")
|> printfn "F#: %d"

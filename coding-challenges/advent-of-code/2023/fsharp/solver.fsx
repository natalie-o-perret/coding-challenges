module Solver

open System
open System.IO
open System.Numerics
open System.Collections.Generic
open System.Text.RegularExpressions
open System.Text.Json

let require condition message =
    if not condition then
        failwith message

let nums (s: string) =
    Regex.Matches(s, "-?\\d+")
    |> Seq.map (fun m -> bigint.Parse m.Value)
    |> Seq.toArray

let nums64 s = nums s |> Array.map int64
let lines (s: string) = s.Trim('\n').Split('\n')

let grid s =
    let g = lines s

    require
        (g.Length > 0
         && g.[0].Length > 0
         && Array.forall (fun (r: string) -> r.Length = g.[0].Length) g)
        "Ragged grid"

    g

let dirs = [| 1, 0; 0, 1; -1, 0; 0, -1 |]
let add (x, y) (dx, dy) = x + dx, y + dy
let modulo a b = (a % b + b) % b

let day01 s part =
    let words =
        [| "zero"
           "one"
           "two"
           "three"
           "four"
           "five"
           "six"
           "seven"
           "eight"
           "nine" |]

    lines s
    |> Array.sumBy (fun line ->
        let digits =
            [| for i in 0 .. line.Length - 1 do
                   if Char.IsAsciiDigit line.[i] then
                       yield int line.[i] - int '0'
                   elif part = 2 then
                       for n in 1..9 do
                           if line.Substring(i).StartsWith(words.[n], StringComparison.Ordinal) then
                               yield n |]

        require (digits.Length > 0) "No calibration digit"
        bigint (10 * digits.[0] + digits.[digits.Length - 1]))

let day02 s part =
    lines s
    |> Array.sumBy (fun line ->
        let halves = line.Split(':')
        let maxima = Array.zeroCreate<int64> 3

        for draw in halves.[1].Split(';') do
            let counts = Array.zeroCreate<int64> 3

            for raw in draw.Split(',') do
                let f = raw.Split(' ', StringSplitOptions.RemoveEmptyEntries)
                let c = Array.findIndex ((=) f.[1]) [| "red"; "green"; "blue" |]
                let n = int64 f.[0]
                require (n >= 0L) "Negative cube count"
                counts.[c] <- counts.[c] + n

            for c in 0..2 do
                maxima.[c] <- max maxima.[c] counts.[c]

        if part = 1 then
            if Array.forall2 (<=) maxima [| 12L; 13L; 14L |] then
                (nums halves.[0]).[0]
            else
                0I
        else
            maxima |> Array.fold (fun v n -> v * bigint n) 1I)

let day03 s part =
    let g = grid s
    let adjacent = Dictionary<int * int, ResizeArray<bigint>>()
    let mutable total = 0I

    for y in 0 .. g.Length - 1 do
        for m in Regex.Matches(g.[y], "\\d+") do
            let n = bigint.Parse m.Value
            let symbols = HashSet<int * int>()

            for yy in max 0 (y - 1) .. min (g.Length - 1) (y + 1) do
                for x in max 0 (m.Index - 1) .. min (g.[0].Length - 1) (m.Index + m.Length) do
                    if g.[yy].[x] <> '.' && not (Char.IsAsciiDigit g.[yy].[x]) then
                        symbols.Add(x, yy) |> ignore

            if symbols.Count > 0 then
                total <- total + n

            for p in symbols do
                if not (adjacent.ContainsKey p) then
                    adjacent.[p] <- ResizeArray()

                adjacent.[p].Add n

    if part = 1 then
        total
    else
        adjacent
        |> Seq.sumBy (fun kv ->
            let x, y = kv.Key in

            if g.[y].[x] = '*' && kv.Value.Count = 2 then
                kv.Value.[0] * kv.Value.[1]
            else
                0I)

let day04 s part =
    let ls = lines s
    let copies = Array.create ls.Length 1I
    let mutable total = 0I

    for i in 0 .. ls.Length - 1 do
        let body = ls.[i].Split(':')
        let halves = body.[1].Split('|')

        let count =
            Set.intersect (nums halves.[0] |> Set.ofArray) (nums halves.[1] |> Set.ofArray)
            |> Set.count

        if count > 0 then
            total <- total + pown 2I (count - 1)

        for j in i + 1 .. min (ls.Length - 1) (i + count) do
            copies.[j] <- copies.[j] + copies.[i]

    if part = 1 then total else Array.sum copies

let day05 (s: string) part =
    let blocks = s.Split("\n\n")
    let seeds = nums blocks.[0]
    require (part = 1 || seeds.Length % 2 = 0) "Odd seed range list"

    let mutable ranges =
        if part = 1 then
            seeds |> Array.map (fun n -> n, n + 1I) |> Array.toList
        else
            [ for i in 0..2 .. seeds.Length - 2 do
                  if seeds.[i + 1] > 0I then
                      yield seeds.[i], seeds.[i] + seeds.[i + 1] ]

    for block in blocks |> Array.skip 1 do
        let result = ResizeArray<bigint * bigint>()
        let rules = lines block |> Array.skip 1 |> Array.map nums

        for interval in ranges do
            let mutable pending = [ interval ]

            for rule in rules do
                require (rule.Length = 3 && rule.[2] >= 0I) "Invalid map rule"
                let rest = ResizeArray<bigint * bigint>()

                for a, b in pending do
                    let x, y = max a rule.[1], min b (rule.[1] + rule.[2])

                    if x >= y then
                        rest.Add(a, b)
                    else
                        result.Add(x + rule.[0] - rule.[1], y + rule.[0] - rule.[1])

                        if a < x then
                            rest.Add(a, x)

                        if y < b then
                            rest.Add(y, b)

                pending <- List.ofSeq rest

            result.AddRange pending

        ranges <- List.ofSeq result

    ranges |> List.map fst |> List.min

let race (time: bigint) distance =
    let mutable lo, hi = 0I, time / 2I + 1I

    while lo < hi do
        let mid = (lo + hi) / 2I

        if mid * (time - mid) > distance then
            hi <- mid
        else
            lo <- mid + 1I

    max 0I (time - 2I * lo + 1I)

let day06 s part =
    let values =
        lines s
        |> Array.map (fun l ->
            if part = 1 then
                nums l
            else
                [| Regex.Matches(l, "\\d+")
                   |> Seq.map (fun m -> m.Value)
                   |> String.concat ""
                   |> bigint.Parse |])

    require (values.Length = 2 && values.[0].Length = values.[1].Length) "Mismatched races"
    Array.map2 race values.[0] values.[1] |> Array.fold (*) 1I

let day07 s part =
    let order = if part = 1 then "23456789TJQKA" else "J23456789TQKA"

    lines s
    |> Array.map (fun l ->
        let f = l.Split(' ', StringSplitOptions.RemoveEmptyEntries)
        let hand = f.[0]
        require (hand.Length = 5 && Seq.forall (fun c -> order.Contains(c: char)) hand) "Invalid hand"

        let jokers =
            if part = 2 then
                hand |> Seq.filter ((=) 'J') |> Seq.length
            else
                0

        let groups =
            hand
            |> Seq.filter (fun c -> part = 1 || c <> 'J')
            |> Seq.countBy id
            |> Seq.map snd
            |> Seq.sortDescending
            |> Seq.toList

        let groups =
            match groups with
            | [] -> [ jokers ]
            | n :: rest -> n + jokers :: rest

        (groups, hand |> Seq.map order.IndexOf |> Seq.toList), bigint.Parse f.[1])
    |> Array.sortBy fst
    |> Array.mapi (fun i (_, bid) -> bigint (i + 1) * bid)
    |> Array.sum

let rec egcd (a: bigint) b =
    if b = 0I then
        a, 1I, 0I
    else
        let g, x, y = egcd b (a % b) in g, y, x - a / b * y

let crt (a: bigint, m: bigint) (b: bigint, n: bigint) =
    let g = BigInteger.GreatestCommonDivisor(m, n)

    if (b - a) % g <> 0I then
        None
    else
        let q = n / g
        let _, inv, _ = egcd (m / g) q
        let modulus = m * q
        let value = a + m * (((b - a) / g * inv % q + q) % q)
        Some((value % modulus + modulus) % modulus, modulus)

let atLeast (a: bigint, m: bigint) minimum =
    a + max 0I ((minimum - a + m - 1I) / m) * m

let combine candidates period residues =
    seq {
        for c in candidates do
            for r in residues do
                match crt c (r, period) with
                | Some x -> yield x
                | None -> ()
    }
    |> Set.ofSeq

let day08 s part =
    let ls = lines s
    let steps = ls.[0]
    require (steps.Length > 0 && Seq.forall (fun c -> c = 'L' || c = 'R') steps) "Invalid directions"

    let graph =
        ls
        |> Array.skip 1
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun l ->
            let ns =
                Regex.Matches(l, "[A-Za-z0-9]+") |> Seq.map (fun m -> m.Value) |> Seq.toArray

            require (ns.Length = 3) "Invalid node"
            ns.[0], [| ns.[1]; ns.[2] |])
        |> Map.ofArray

    let starts =
        if part = 1 then
            [ "AAA" ]
        else
            graph.Keys |> Seq.filter (fun n -> n.EndsWith('A')) |> Seq.toList

    let cycles =
        starts
        |> List.map (fun start ->
            let seen = Dictionary<string * int, int>()
            let hits = HashSet<int>()
            let mutable node, t = start, 0

            while not (seen.ContainsKey(node, t % steps.Length)) do
                seen.[(node, t % steps.Length)] <- t

                if (if part = 1 then node = "ZZZ" else node.EndsWith('Z')) then
                    hits.Add t |> ignore

                node <- graph.[node].[if steps.[t % steps.Length] = 'R' then 1 else 0]
                t <- t + 1

            let mu = seen.[(node, t % steps.Length)]
            mu, t - mu, hits |> Set.ofSeq)

    let threshold = cycles |> List.map (fun (mu, _, _) -> mu) |> List.max

    match
        [ 0 .. threshold - 1 ]
        |> List.tryFind (fun t ->
            cycles
            |> List.forall (fun (mu, p, hits) ->
                if t < mu then
                    hits.Contains t
                else
                    hits |> Set.exists (fun h -> h >= mu && (t - h) % p = 0)))
    with
    | Some t -> bigint t
    | None ->
        let candidates =
            cycles
            |> List.fold
                (fun cs (mu, period, hits) ->
                    combine cs (bigint period) (hits |> Seq.filter ((<=) mu) |> Seq.map (fun h -> bigint (h % period))))
                (Set.singleton (0I, 1I))

        require (not candidates.IsEmpty) "Destination unreachable"
        candidates |> Seq.map (fun c -> atLeast c (bigint threshold)) |> Seq.min

let day09 s part =
    lines s
    |> Array.sumBy (fun l ->
        let mutable row = nums l

        if part = 2 then
            Array.Reverse row

        let mutable total = 0I

        while row.Length > 0 do
            total <- total + row.[row.Length - 1]
            row <- Array.init (row.Length - 1) (fun i -> row.[i + 1] - row.[i])

        total)

let day10 s part =
    let g = grid s

    let pipes =
        Map
            [ '|', [ 1; 3 ]
              '-', [ 0; 2 ]
              'L', [ 0; 3 ]
              'J', [ 2; 3 ]
              '7', [ 1; 2 ]
              'F', [ 0; 1 ] ]

    let starts =
        [ for y in 0 .. g.Length - 1 do
              for x in 0 .. g.[0].Length - 1 do
                  if g.[y].[x] = 'S' then
                      yield x, y ]

    require (starts.Length = 1) "Invalid start"
    let start = starts.Head

    let connections =
        [ for d in 0..3 do
              let x, y = add start dirs.[d]

              if
                  x >= 0
                  && y >= 0
                  && x < g.[0].Length
                  && y < g.Length
                  && (pipes
                      |> Map.tryFind g.[y].[x]
                      |> Option.defaultValue []
                      |> List.contains ((d + 2) % 4))
              then
                  yield d ]

    require (connections.Length = 2) "Invalid start pipe"
    let path = ResizeArray<int * int>()
    let seen = HashSet<int * int>()
    let mutable current, previous, doneLoop = start, (-1, -1), false
    path.Add start
    seen.Add start |> ignore

    while not doneLoop do
        let x, y = current
        let exits = if current = start then connections else pipes.[g.[y].[x]]

        let next =
            exits |> List.map (fun d -> add current dirs.[d]) |> List.find ((<>) previous)

        if next = start then
            doneLoop <- true
        else
            require (seen.Add next) "Pipe does not close"
            previous <- current
            current <- next
            path.Add current

    let area =
        [ 0 .. path.Count - 1 ]
        |> List.sumBy (fun i ->
            let x, y = path.[i] in
            let xx, yy = path.[(i + 1) % path.Count] in
            bigint x * bigint yy - bigint xx * bigint y)
        |> abs

    if part = 1 then
        bigint (path.Count / 2)
    else
        (area - bigint path.Count + 2I) / 2I

let day11 s part =
    let g = grid s

    let ey =
        [ for y in 0 .. g.Length - 1 do
              if not (g.[y].Contains '#') then
                  yield y ]

    let ex =
        [ for x in 0 .. g.[0].Length - 1 do
              if Array.forall (fun (r: string) -> r.[x] <> '#') g then
                  yield x ]

    let scale = if part = 1 then 1I else 999999I

    let ps =
        [| for y in 0 .. g.Length - 1 do
               for x in 0 .. g.[0].Length - 1 do
                   if g.[y].[x] = '#' then
                       yield
                           bigint x + scale * bigint (ex |> List.filter ((>) x) |> List.length),
                           bigint y + scale * bigint (ey |> List.filter ((>) y) |> List.length) |]

    seq {
        for i in 0 .. ps.Length - 1 do
            for j in i + 1 .. ps.Length - 1 do
                let x, y = ps.[i] in
                let xx, yy = ps.[j] in
                yield abs (x - xx) + abs (y - yy)
    }
    |> Seq.sum

let day12 s part =
    lines s
    |> Array.sumBy (fun l ->
        let f = l.Split(' ', StringSplitOptions.RemoveEmptyEntries)
        let n = if part = 1 then 1 else 5
        let pattern = String.concat "?" (List.replicate n f.[0])
        let groups = Array.replicate n (nums f.[1] |> Array.map int) |> Array.concat
        let memo = Dictionary<int * int * int, bigint>()

        let rec visit i j run =
            if i = pattern.Length then
                if (j = groups.Length && run = 0) || (j = groups.Length - 1 && run = groups.[j]) then
                    1I
                else
                    0I
            else
                let key = i, j, run

                match memo.TryGetValue key with
                | true, v -> v
                | _ ->
                    let mutable answer = 0I

                    if pattern.[i] = '.' || pattern.[i] = '?' then
                        if run = 0 then
                            answer <- answer + visit (i + 1) j 0
                        elif j < groups.Length && run = groups.[j] then
                            answer <- answer + visit (i + 1) (j + 1) 0

                    if
                        (pattern.[i] = '#' || pattern.[i] = '?')
                        && j < groups.Length
                        && run < groups.[j]
                    then
                        answer <- answer + visit (i + 1) j (run + 1)

                    memo.[key] <- answer
                    answer

        visit 0 0 0)

let day13 (s: string) part =
    s.Split("\n\n")
    |> Array.sumBy (fun block ->
        let rows = grid block

        let cols =
            Array.init rows.[0].Length (fun x -> String(Array.map (fun (r: string) -> r.[x]) rows))

        let found =
            [ for data, factor in [ rows, 100; cols, 1 ] do
                  for split in 1 .. data.Length - 1 do
                      let wrong =
                          [ 0 .. min split (data.Length - split) - 1 ]
                          |> List.sumBy (fun i ->
                              Array.map2
                                  (fun a b -> if a = b then 0 else 1)
                                  (data.[split - i - 1].ToCharArray())
                                  (data.[split + i].ToCharArray())
                              |> Array.sum)

                      if wrong = part - 1 then
                          yield split * factor ]

        require (found.Length = 1) "Ambiguous reflection"
        bigint found.Head)

let day14 s part =
    let g = grid s |> Array.map (fun r -> r.ToCharArray())
    let h, w = g.Length, g.[0].Length

    let tilt d =
        let dx, dy = dirs.[d]

        for iy in 0 .. h - 1 do
            for ix in 0 .. w - 1 do
                let x, y = (if dx > 0 then w - 1 - ix else ix), (if dy > 0 then h - 1 - iy else iy)

                if g.[y].[x] = 'O' then
                    let mutable xx, yy = x, y

                    while xx + dx >= 0
                          && yy + dy >= 0
                          && xx + dx < w
                          && yy + dy < h
                          && g.[yy + dy].[xx + dx] = '.' do
                        xx <- xx + dx
                        yy <- yy + dy

                    g.[y].[x] <- '.'
                    g.[yy].[xx] <- 'O'

    if part = 1 then
        tilt 3
    else
        let seen = Dictionary<string, int>()
        let mutable t = 0

        while t < 1000000000 do
            let state = g |> Array.map String |> String.concat ""

            let skip =
                match seen.TryGetValue state with
                | true, old -> (1000000000 - t) / (t - old)
                | _ -> 0

            if skip > 0 then
                t <- t + skip * (t - seen.[state])
            else
                seen.[state] <- t

                for d in [ 3; 2; 1; 0 ] do
                    tilt d

                t <- t + 1

    g
    |> Array.mapi (fun y r -> bigint (h - y) * bigint (Array.filter ((=) 'O') r |> Array.length))
    |> Array.sum

let holidayHash (s: string) =
    s |> Seq.fold (fun v c -> (v + int c) * 17 % 256) 0

let day15 (s: string) part =
    let instructions = s.Trim().Split(',')

    if part = 1 then
        instructions |> Array.sumBy (holidayHash >> bigint)
    else
        let boxes = Array.init 256 (fun _ -> ResizeArray<string * bigint>())

        for raw in instructions do
            let m = Regex.Match(raw, "^([a-z]+)(-|=\\d+)$")
            require m.Success "Invalid lens"
            let label, op = m.Groups.[1].Value, m.Groups.[2].Value
            let box = boxes.[holidayHash label]
            let index = box |> Seq.tryFindIndex (fst >> (=) label)

            if op = "-" then
                index |> Option.iter box.RemoveAt
            else
                let lens = label, bigint.Parse(op.Substring 1)

                match index with
                | Some i -> box.[i] <- lens
                | None -> box.Add lens

        boxes
        |> Array.mapi (fun i box -> box |> Seq.mapi (fun j (_, n) -> bigint (i + 1) * bigint (j + 1) * n) |> Seq.sum)
        |> Array.sum

let day16 s part =
    let g = grid s
    let h, w = g.Length, g.[0].Length

    let beam start =
        let stack, seen, lit =
            Stack<int * int * int>(), HashSet<int * int * int>(), HashSet<int * int>()

        stack.Push start

        while stack.Count > 0 do
            let x, y, d = stack.Pop()

            if x >= 0 && y >= 0 && x < w && y < h && seen.Add(x, y, d) then
                lit.Add(x, y) |> ignore

                let exits =
                    match g.[y].[x] with
                    | '/' -> [ 3 - d ]
                    | '\\' -> [ d ^^^ 1 ]
                    | '|' when d % 2 = 0 -> [ 1; 3 ]
                    | '-' when d % 2 = 1 -> [ 0; 2 ]
                    | '.'
                    | '|'
                    | '-' -> [ d ]
                    | _ -> failwith "Invalid mirror"

                for nd in exits do
                    let dx, dy = dirs.[nd] in stack.Push(x + dx, y + dy, nd)

        bigint lit.Count

    if part = 1 then
        beam (0, 0, 0)
    else
        [ for x in 0 .. w - 1 do
              yield x, 0, 1
              yield x, h - 1, 3
          for y in 0 .. h - 1 do
              yield 0, y, 0
              yield w - 1, y, 2 ]
        |> List.map beam
        |> List.max

let day17 s part =
    let g = grid s
    let h, w = g.Length, g.[0].Length
    let minimum, maximum = if part = 1 then 1, 3 else 4, 10

    let queue, best =
        PriorityQueue<int * int * int * int, int64>(), Dictionary<int * int * int * int, int64>()

    best.[(0, 0, -1, 0)] <- 0L
    queue.Enqueue((0, 0, -1, 0), 0L)
    let mutable answer = None

    while queue.Count > 0 && answer.IsNone do
        let key = queue.Dequeue()
        let x, y, d, run = key
        let cost = best.[key]

        if x = w - 1 && y = h - 1 && (d = -1 || run >= minimum) then
            answer <- Some cost
        else
            for nd in 0..3 do
                if d = -1 || (nd <> (d + 2) % 4 && (nd = d || run >= minimum)) then
                    let nr = if nd = d then run + 1 else 1
                    let xx, yy = add (x, y) dirs.[nd]

                    if nr <= maximum && xx >= 0 && yy >= 0 && xx < w && yy < h then
                        require (Char.IsAsciiDigit g.[yy].[xx]) "Invalid heat loss"
                        let nc, next = cost + int64 (int g.[yy].[xx] - int '0'), (xx, yy, nd, nr)

                        if not (best.ContainsKey next) || nc < best.[next] then
                            best.[next] <- nc
                            queue.Enqueue(next, nc)

    answer
    |> Option.defaultWith (fun () -> failwith "No legal crucible path")
    |> bigint

let day18 s part =
    let mutable x, y, area, boundary = 0I, 0I, 0I, 0I

    for l in lines s do
        let f = l.Split(' ', StringSplitOptions.RemoveEmptyEntries)

        let d =
            if part = 1 then
                "RDLU".IndexOf f.[0]
            else
                int (string f.[2].[7])

        let n =
            if part = 1 then
                bigint.Parse f.[1]
            else
                bigint (Convert.ToInt64(f.[2].Substring(2, 5), 16))

        require (d >= 0 && d < 4 && n >= 0I) "Invalid trench instruction"
        let dx, dy = dirs.[d]
        let xx, yy = x + bigint dx * n, y + bigint dy * n
        area <- area + x * yy - y * xx
        boundary <- boundary + n
        x <- xx
        y <- yy

    require (x = 0I && y = 0I) "Trench not closed"
    (abs area + boundary) / 2I + 1I

type Rule =
    { Index: int
      Op: char
      N: int
      Dest: string }

let day19 (s: string) part =
    let blocks = s.Split("\n\n")

    let rules =
        lines blocks.[0]
        |> Array.map (fun l ->
            let brace = l.IndexOf '{'

            l.Substring(0, brace),
            l.Substring(brace + 1, l.Length - brace - 2).Split(',')
            |> Array.map (fun raw ->
                let f = raw.Split ':'

                if f.Length = 1 then
                    { Index = -1
                      Op = ' '
                      N = 0
                      Dest = raw }
                else
                    { Index = "xmas".IndexOf f.[0].[0]
                      Op = f.[0].[1]
                      N = int (f.[0].Substring 2)
                      Dest = f.[1] }))
        |> Map.ofArray

    if part = 1 then
        lines blocks.[1]
        |> Array.sumBy (fun l ->
            let values =
                Regex.Matches(l, "([xmas])=(\\d+)")
                |> Seq.map (fun m -> m.Groups.[1].Value.[0], int m.Groups.[2].Value)
                |> Map.ofSeq

            require (values.Count = 4) "Invalid machine part"
            let mutable node = "in"
            let seen = HashSet<string>()

            while node <> "A" && node <> "R" && seen.Add node do
                node <-
                    (rules.[node]
                     |> Array.find (fun r ->
                         r.Index < 0
                         || (if r.Op = '<' then
                                 values.["xmas".[r.Index]] < r.N
                             else
                                 values.["xmas".[r.Index]] > r.N)))
                        .Dest

            if node = "A" then
                values.Values |> Seq.sum |> bigint
            else
                0I)
    else
        let active = HashSet<string * (int * int) list>()
        let memo = Dictionary<string * (int * int) list, bigint>()

        let rec count (node: string) (bounds: (int * int) list) =
            if node = "R" then
                0I
            elif node = "A" then
                bounds |> List.fold (fun v (lo, hi) -> v * bigint (hi - lo)) 1I
            else
                let key = node, bounds

                match memo.TryGetValue key with
                | true, v -> v
                | _ when not (active.Add key) -> 0I
                | _ ->
                    let mutable total, remaining, running = 0I, Array.ofList bounds, true

                    for r in rules.[node] do
                        if running then
                            if r.Index < 0 then
                                total <- total + count r.Dest (Array.toList remaining)
                                running <- false
                            else
                                let lo, hi = remaining.[r.Index]

                                let yes, no =
                                    if r.Op = '<' then
                                        (lo, min hi r.N), (max lo r.N, hi)
                                    else
                                        (max lo (r.N + 1), hi), (lo, min hi (r.N + 1))

                                if fst yes < snd yes then
                                    let branch = Array.copy remaining
                                    branch.[r.Index] <- yes
                                    total <- total + count r.Dest (Array.toList branch)

                                if fst no >= snd no then
                                    running <- false
                                else
                                    remaining.[r.Index] <- no

                    active.Remove key |> ignore
                    memo.[key] <- total
                    total

        count "in" (List.replicate 4 (1, 4001))

type PulseModule = { Kind: char; Dest: string array }
type PulseEvent = { Path: int list; High: bool }
type PulseRow = { Last: bool; Events: PulseEvent list }

type PulseCycle =
    { Mu: int
      Period: int
      Rows: PulseRow array }

type Circuit(network: Map<string, PulseModule>) =
    let flips = Dictionary<string, bool>()
    let memory = Dictionary<string, Dictionary<string, bool>>()

    do
        for KeyValue(name, m) in network do
            if m.Kind = '%' then
                flips.[name] <- false
            elif m.Kind = '&' then
                memory.[name] <- Dictionary()

                for KeyValue(source, sm) in network do
                    if Array.contains name sm.Dest then
                        memory.[name].[source] <- false

    member _.Key() =
        (flips
         |> Seq.sortBy (fun kv -> kv.Key)
         |> Seq.map (fun kv -> kv.Value)
         |> Seq.toList),
        (memory
         |> Seq.sortBy (fun kv -> kv.Key)
         |> Seq.collect (fun kv -> kv.Value |> Seq.sortBy (fun p -> p.Key) |> Seq.map (fun p -> p.Value))
         |> Seq.toList)

    member _.Press(allowed: Set<string> option, gate: string option) =
        let queue = Queue<string * string * bool * int list>()
        queue.Enqueue("button", "broadcaster", false, [])
        let counts = [| 0I; 0I |]
        let events = ResizeArray<PulseEvent>()
        let mutable rx = false

        while queue.Count > 0 do
            let source, name, inputHigh, path = queue.Dequeue()
            let mutable high = inputHigh
            let index = if high then 1 else 0
            counts.[index] <- counts.[index] + 1I
            rx <- rx || (name = "rx" && not high)

            if gate = Some name then
                events.Add { Path = path; High = high }
            elif
                network.ContainsKey name
                && (allowed.IsNone || name = "broadcaster" || allowed.Value.Contains name)
            then
                let m = network.[name]

                if m.Kind <> '%' || not high then
                    if m.Kind = '%' then
                        flips.[name] <- not flips.[name]
                        high <- flips.[name]
                    elif m.Kind = '&' then
                        memory.[name].[source] <- high
                        high <- not (memory.[name].Values |> Seq.forall id)

                    for i in 0 .. m.Dest.Length - 1 do
                        let dest = m.Dest.[i]

                        if allowed.IsNone || allowed.Value.Contains dest || gate = Some dest then
                            queue.Enqueue(name, dest, high, path @ [ i ])

        counts, List.ofSeq events, rx

let pathCompare a b =
    match compare (List.length a) (List.length b) with
    | 0 -> compare a b
    | n -> n

let branchCycles (network: Map<string, PulseModule>) =
    let parents =
        network
        |> Map.toList
        |> List.filter (fun (_, m) -> Array.contains "rx" m.Dest)
        |> List.map fst

    match parents with
    | [ gate ] when network.[gate].Kind = '&' ->
        let sources =
            network
            |> Map.toList
            |> List.filter (fun (_, m) -> Array.contains gate m.Dest)
            |> List.map fst

        let mutable valid =
            not sources.IsEmpty
            && not (List.contains "broadcaster" sources)
            && not (network |> Map.exists (fun _ m -> Array.contains "broadcaster" m.Dest))

        let mutable used = Set.empty

        let branches =
            sources
            |> List.map (fun source ->
                let rec ancestors pending branch =
                    match pending with
                    | [] -> branch
                    | node :: rest when node = "broadcaster" || Set.contains node branch -> ancestors rest branch
                    | node :: rest ->
                        let ps =
                            network
                            |> Map.toList
                            |> List.filter (fun (_, m) -> Array.contains node m.Dest)
                            |> List.map fst

                        ancestors (ps @ rest) (Set.add node branch)

                let branch = ancestors [ source ] Set.empty

                valid <-
                    valid
                    && not (Set.contains gate branch)
                    && Set.isEmpty (Set.intersect branch used)

                used <- Set.union used branch
                branch)

        if not valid then
            None
        else
            branches
            |> List.map (fun branch ->
                let circuit, seen, rows =
                    Circuit(network), Dictionary<(bool list * bool list) * bool, int>(), ResizeArray<PulseRow>()

                let mutable last = false

                while not (seen.ContainsKey(circuit.Key(), last)) do
                    seen.[(circuit.Key(), last)] <- rows.Count
                    let _, events, _ = circuit.Press(Some branch, Some gate)
                    rows.Add { Last = last; Events = events }

                    if not events.IsEmpty then
                        last <- (List.last events).High

                let mu = seen.[(circuit.Key(), last)]

                { Mu = mu
                  Period = rows.Count - mu
                  Rows = Array.ofSeq rows })
            |> Some
    | _ -> None

let day20 s part =
    let network =
        lines s
        |> Array.map (fun l ->
            let f = l.Split(" -> ")
            let special = f.[0].[0] = '%' || f.[0].[0] = '&'

            (if special then f.[0].Substring 1 else f.[0]),
            { Kind = (if special then f.[0].[0] else 'b')
              Dest = f.[1].Split(", ") })
        |> Map.ofArray

    require (network.ContainsKey "broadcaster") "Missing broadcaster"
    let circuit = Circuit network

    if part = 1 then
        let total = [| 0I; 0I |]

        for _ in 1..1000 do
            let ns, _, _ = circuit.Press(None, None)

            for i in 0..1 do
                total.[i] <- total.[i] + ns.[i]

        total.[0] * total.[1]
    else
        match branchCycles network with
        | Some cycles ->
            let threshold = cycles |> List.map (fun c -> c.Mu + 1) |> List.max
            let mutable early = None

            for t in 1 .. threshold - 1 do
                let _, _, rx = circuit.Press(None, None)

                if rx && early.IsNone then
                    early <- Some(bigint t)

            match early with
            | Some t -> t
            | None ->
                let keys =
                    cycles
                    |> Seq.collect (fun c ->
                        c.Rows
                        |> Seq.skip c.Mu
                        |> Seq.collect (fun row ->
                            row.Events |> Seq.filter (fun e -> e.High) |> Seq.map (fun e -> e.Path)))
                    |> Set.ofSeq

                let answers =
                    [ for key in keys do
                          let allowed =
                              cycles
                              |> List.map (fun c ->
                                  let mutable residues, triggers = Set.empty, Set.empty

                                  for i in c.Mu .. c.Mu + c.Period - 1 do
                                      let mutable last = c.Rows.[i].Last

                                      for e in c.Rows.[i].Events do
                                          let comparison = pathCompare e.Path key

                                          if comparison <= 0 then
                                              last <- e.High

                                          if comparison = 0 && e.High then
                                              triggers <- Set.add (bigint ((i + 1) % c.Period)) triggers

                                      if last then
                                          residues <- Set.add (bigint ((i + 1) % c.Period)) residues

                                  bigint c.Period, residues, triggers)

                          for pivot in 0 .. cycles.Length - 1 do
                              let candidates =
                                  allowed
                                  |> List.indexed
                                  |> List.fold
                                      (fun cs (i, (period, residues, triggers)) ->
                                          combine
                                              cs
                                              period
                                              (if i = pivot then
                                                   Set.intersect residues triggers
                                               else
                                                   residues))
                                      (Set.singleton (0I, 1I))

                              for candidate in candidates do
                                  yield atLeast candidate (bigint threshold) ]

                require (not answers.IsEmpty) "rx never receives low"
                List.min answers
        | None ->
            let seen = HashSet<bool list * bool list>()
            let mutable t, answer = 0I, None

            while answer.IsNone do
                require (seen.Add(circuit.Key())) "rx never receives low"
                t <- t + 1I
                let _, _, rx = circuit.Press(None, None)

                if rx then
                    answer <- Some t

            answer.Value

let gardenWalk (g: string array) start steps infinite =
    let neighbours p =
        dirs
        |> Array.map (add p)
        |> Array.filter (fun (x, y) ->
            (infinite || (x >= 0 && y >= 0 && x < g.[0].Length && y < g.Length))
            && g.[modulo y g.Length].[modulo x g.[0].Length] <> '#')

    if steps > 0 && (neighbours start).Length = 0 then
        0I
    else
        let distances, queue = Dictionary<int * int, int>(), Queue<int * int>()
        distances.[start] <- 0
        queue.Enqueue start
        let mutable total = 0I

        while queue.Count > 0 do
            let p = queue.Dequeue()
            let d = distances.[p]

            if d % 2 = steps % 2 then
                total <- total + 1I

            if d < steps then
                for q in neighbours p do
                    if not (distances.ContainsKey q) then
                        distances.[q] <- d + 1
                        queue.Enqueue q

        total

let garden s steps infinite =
    let g = grid s
    let n, w = g.Length, g.[0].Length

    let starts =
        [ for y in 0 .. n - 1 do
              for x in 0 .. w - 1 do
                  if g.[y].[x] = 'S' then
                      yield x, y ]

    require (starts.Length = 1) "Invalid garden start"
    let start = starts.Head

    let isolated =
        dirs
        |> Array.map (add start)
        |> Array.forall (fun (x, y) -> g.[modulo y n].[modulo x w] = '#')

    if infinite && steps > 0 && isolated then
        0I
    elif not infinite || steps <= 200 || n <> w then
        gardenWalk g start steps infinite
    else
        require (n = w) "Large garden needs square tile"
        let mutable answer = None

        for k in 1..4 do
            if answer.IsNone then
                let distances, queue = Dictionary<int * int, int>(), Queue<int * int>()
                distances.[start] <- 0
                queue.Enqueue start

                while queue.Count > 0 do
                    let p = queue.Dequeue()

                    for dir in dirs do
                        let x, y = add p dir

                        if
                            x >= -(k + 2) * n
                            && y >= -(k + 2) * n
                            && x < (k + 3) * n
                            && y < (k + 3) * n
                            && g.[modulo y n].[modulo x n] <> '#'
                            && not (distances.ContainsKey(x, y))
                        then
                            distances.[(x, y)] <- distances.[p] + 1
                            queue.Enqueue(x, y)

                let label (x, y) =
                    let xx, yy = modulo x n, modulo y n
                    let tx, ty = (x - xx) / n, (y - yy) / n
                    let cx, cy = max -k (min k tx), max -k (min k ty)

                    match distances.TryGetValue((cx * n + xx, cy * n + yy)) with
                    | true, d -> Some(d + n * (abs (tx - cx) + abs (ty - cy)))
                    | _ -> None

                let mutable valid = true

                for ty, tx in
                    [ for ty in -k - 1 .. k + 1 do
                          for tx in -k - 1 .. k + 1 do
                              yield ty, tx ] do
                    for yy, xx in
                        [ for yy in 0 .. n - 1 do
                              for xx in 0 .. n - 1 do
                                  yield yy, xx ] do
                        if g.[yy].[xx] <> '#' then
                            let p = tx * n + xx, ty * n + yy

                            let neighbours =
                                dirs
                                |> Array.map (add p)
                                |> Array.filter (fun (x, y) -> g.[modulo y n].[modulo x n] <> '#')
                                |> Array.map label

                            match label p with
                            | None -> valid <- valid && Array.forall Option.isNone neighbours
                            | Some d ->
                                valid <-
                                    valid
                                    && Array.forall
                                        (function
                                        | Some v -> abs (v - d) <= 1
                                        | None -> false)
                                        neighbours
                                    && ((p = start && d = 0) || (d > 0 && Array.contains (Some(d - 1)) neighbours))

                if valid then
                    let mutable total = 0I

                    for ty, tx in
                        [ for ty in -k .. k do
                              for tx in -k .. k do
                                  yield ty, tx ] do
                        let dimensions = (if abs tx = k then 1 else 0) + (if abs ty = k then 1 else 0)

                        for y, x in
                            [ for y in 0 .. n - 1 do
                                  for x in 0 .. n - 1 do
                                      yield y, x ] do
                            match distances.TryGetValue((tx * n + x, ty * n + y)) with
                            | true, d when d <= steps ->
                                if dimensions = 0 then
                                    if (steps - d) % 2 = 0 then
                                        total <- total + 1I
                                elif n % 2 = 1 || (steps - d) % 2 = 0 then
                                    let limit = (steps - d) / n
                                    let first, stride = if n % 2 = 0 then 0, 1 else (steps - d) % 2, 2

                                    let count =
                                        if limit < first then
                                            0I
                                        else
                                            bigint ((limit - first) / stride + 1)

                                    total <-
                                        total
                                        + (if dimensions = 1 then
                                               count
                                           else
                                               count * bigint (first + 1) + bigint stride * count * (count - 1I) / 2I)
                            | _ -> ()

                    answer <- Some total

        answer |> Option.defaultWith (fun () -> gardenWalk g start steps infinite)

let day21 s part =
    garden s (if part = 1 then 64 else 26501365) (part = 2)

let day22 s part =
    let bricks = lines s |> Array.map nums64 |> Array.sortBy (fun b -> b.[2])
    let top = Dictionary<int64 * int64, int64 * int>()
    let parents = Array.init bricks.Length (fun _ -> Set.empty<int>)
    let children = Array.init bricks.Length (fun _ -> ResizeArray<int>())

    for i in 0 .. bricks.Length - 1 do
        let b = bricks.[i]

        require
            (b.Length = 6
             && b.[0] <= b.[3]
             && b.[1] <= b.[4]
             && b.[2] >= 1L
             && b.[2] <= b.[5])
            "Invalid brick"

        let cells =
            [ for x in b.[0] .. b.[3] do
                  for y in b.[1] .. b.[4] do
                      yield x, y ]

        let height =
            cells
            |> List.map (fun p ->
                match top.TryGetValue p with
                | true, (h, _) -> h
                | _ -> 0L)
            |> List.max

        parents.[i] <-
            cells
            |> Seq.choose (fun p ->
                match top.TryGetValue p with
                | true, (h, b) when h = height -> Some b
                | _ -> None)
            |> Set.ofSeq

        for p in parents.[i] do
            children.[p].Add i

        for p in cells do
            top.[p] <- height + b.[5] - b.[2] + 1L, i

    if part = 1 then
        [ 0 .. bricks.Length - 1 ]
        |> List.filter (fun i -> children.[i] |> Seq.forall (fun c -> parents.[c].Count > 1))
        |> List.length
        |> bigint
    else
        [ 0 .. bricks.Length - 1 ]
        |> List.sumBy (fun i ->
            let fallen, queue = HashSet<int>(), Queue<int>(children.[i])
            fallen.Add i |> ignore

            while queue.Count > 0 do
                let b = queue.Dequeue()

                if not (fallen.Contains b) && (parents.[b] |> Set.forall fallen.Contains) then
                    fallen.Add b |> ignore

                    for c in children.[b] do
                        queue.Enqueue c

            bigint (fallen.Count - 1))

let day23 s part =
    let g = grid s

    let start, finish =
        (g.[0].IndexOf '.', 0), (g.[g.Length - 1].IndexOf '.', g.Length - 1)

    let cells =
        [ for y in 0 .. g.Length - 1 do
              for x in 0 .. g.[0].Length - 1 do
                  if g.[y].[x] <> '#' then
                      yield x, y ]
        |> Set.ofList

    let neighbours (x, y) slopes =
        let forced = ">v<^".IndexOf g.[y].[x]

        (if slopes && forced >= 0 then [ forced ] else [ 0..3 ])
        |> List.map (fun d -> add (x, y) dirs.[d])
        |> List.filter cells.Contains

    let nodes =
        cells
        |> Set.filter (fun p -> p = start || p = finish || (neighbours p false).Length <> 2)

    let graph = Dictionary<int * int, ResizeArray<(int * int) * int>>()

    for node in nodes do
        graph.[node] <- ResizeArray()

        for next in neighbours node (part = 1) do
            let seen = HashSet<int * int>()
            seen.Add node |> ignore
            let mutable previous, current, distance, running = node, next, 1, true

            while running && not (nodes.Contains current) do
                if not (seen.Add current) then
                    running <- false
                else
                    match neighbours current (part = 1) |> List.filter ((<>) previous) with
                    | [ p ] ->
                        previous <- current
                        current <- p
                        distance <- distance + 1
                    | _ -> running <- false

            if running && nodes.Contains current && current <> node then
                graph.[node].Add(current, distance)

    let visited = HashSet<int * int>()
    visited.Add start |> ignore

    let rec longest node =
        if node = finish then
            0
        else
            let mutable best = -1

            for next, d in graph.[node] do
                if visited.Add next then
                    let tail = longest next

                    if tail >= 0 then
                        best <- max best (d + tail)

                    visited.Remove next |> ignore

            best

    let answer = longest start
    require (answer >= 0) "No hiking route"
    bigint answer

type Rat = { N: bigint; D: bigint }

let rat n d =
    require (d <> 0I) "Zero denominator"
    let n, d = if d < 0I then -n, -d else n, d
    let g = BigInteger.GreatestCommonDivisor(n, d)
    { N = n / g; D = d / g }

let ri n = rat n 1I
let radd a b = rat (a.N * b.D + b.N * a.D) (a.D * b.D)
let rsub a b = rat (a.N * b.D - b.N * a.D) (a.D * b.D)
let rmul a b = rat (a.N * b.N) (a.D * b.D)
let rdiv a b = rat (a.N * b.D) (a.D * b.N)

let cross (a: bigint array) (b: bigint array) =
    Array.init 3 (fun i -> a.[(i + 1) % 3] * b.[(i + 2) % 3] - a.[(i + 2) % 3] * b.[(i + 1) % 3])

let hail s =
    lines s
    |> Array.map (fun l ->
        let v = nums l in
        require (v.Length = 6) "Invalid hailstone"
        v)

let intersections s (lo: bigint) (hi: bigint) =
    let stones = hail s
    let mutable total = 0I

    for i, j in
        [ for i in 0 .. stones.Length - 1 do
              for j in i + 1 .. stones.Length - 1 do
                  yield i, j ] do
        let p, q = stones.[i], stones.[j]
        let det = p.[3] * q.[4] - p.[4] * q.[3]

        if det <> 0I then
            let dx, dy = q.[0] - p.[0], q.[1] - p.[1]
            let t, u = rat (dx * q.[4] - dy * q.[3]) det, rat (dx * p.[4] - dy * p.[3]) det

            if
                t.N >= 0I
                && u.N >= 0I
                && ([ 0; 1 ]
                    |> List.forall (fun k ->
                        let v = radd (ri p.[k]) (rmul t (ri p.[k + 3])) in lo * v.D <= v.N && v.N <= hi * v.D))
            then
                total <- total + 1I

    total

let rock s =
    let stones = hail s
    let p, v = stones.[0].[0..2], stones.[0].[3..5]
    let basis = SortedDictionary<int, Rat array>()

    for stone in stones |> Array.skip 1 do
        let q, w = stone.[0..2], stone.[3..5]
        let dv, dp = Array.map2 (-) v w, Array.map2 (-) p q
        let rhs = Array.map2 (-) (cross p v) (cross q w)
        let units = Array.init 3 (fun j -> Array.init 3 (fun i -> if i = j then 1I else 0I))

        let columns =
            Array.append (units |> Array.map (fun e -> cross e dv)) (units |> Array.map (cross dp))

        for c in 0..2 do
            let mutable row =
                Array.append (columns |> Array.map (fun col -> ri col.[c])) [| ri rhs.[c] |]

            for KeyValue(pivot, known) in basis do
                let factor = row.[pivot]
                row <- Array.map2 (fun a b -> rsub a (rmul factor b)) row known

            match [ 0..5 ] |> List.tryFind (fun i -> row.[i].N <> 0I) with
            | None -> require (row.[6].N = 0I) "Inconsistent hailstones"
            | Some pivot ->
                let factor = row.[pivot]
                basis.Add(pivot, row |> Array.map (fun r -> rdiv r factor))

    require (basis.Count = 6) "Rock not uniquely determined"
    let answer = Array.create 6 (ri 0I)

    for i in 5..-1..0 do
        answer.[i] <- basis.[i].[6]

        for j in i + 1 .. 5 do
            answer.[i] <- rsub answer.[i] (rmul basis.[i].[j] answer.[j])

    for stone in stones do
        let t =
            [ 0..2 ]
            |> List.tryFind (fun i -> answer.[i + 3] <> ri stone.[i + 3])
            |> Option.map (fun i -> rdiv (rsub answer.[i] (ri stone.[i])) (rsub (ri stone.[i + 3]) answer.[i + 3]))
            |> Option.defaultValue (ri 0I)

        require (t.N >= 0I) "Negative rock intersection time"

        for i in 0..2 do
            require
                (radd answer.[i] (rmul t answer.[i + 3]) = radd (ri stone.[i]) (rmul t (ri stone.[i + 3])))
                "Rock misses hailstone"

    let total = radd (radd answer.[0] answer.[1]) answer.[2]
    require (total.D = 1I) "Non-integral position sum"
    total.N

let day24 s part =
    if part = 1 then
        intersections s 200000000000000I 400000000000000I
    else
        rock s

let day25 s part =
    require (part = 1) "Ceremonial part"

    let edges =
        lines s
        |> Seq.collect (fun l ->
            let f = l.Split ':' in

            f.[1].Split(' ', StringSplitOptions.RemoveEmptyEntries)
            |> Seq.filter ((<>) f.[0])
            |> Seq.map (fun b -> if f.[0] < b then f.[0], b else b, f.[0]))
        |> Set.ofSeq

    let names =
        edges |> Seq.collect (fun (a, b) -> [ a; b ]) |> Set.ofSeq |> Set.toArray

    let n = names.Length
    require (n > 1) "Insufficient graph"
    let weights = Array2D.zeroCreate<int> n n

    for a, b in edges do
        let i, j = Array.findIndex ((=) a) names, Array.findIndex ((=) b) names
        weights.[i, j] <- weights.[i, j] + 1
        weights.[j, i] <- weights.[j, i] + 1

    let sizes = Array.create n 1
    let mutable vertices, best, answer = [ 0 .. n - 1 ], Int32.MaxValue, 0I

    while vertices.Length > 1 do
        let used, connection = HashSet<int>(), Array.zeroCreate<int> n
        let mutable previous = -1

        for phase in 0 .. vertices.Length - 1 do
            let selected =
                vertices
                |> List.filter (used.Contains >> not)
                |> List.maxBy (fun v -> connection.[v])

            used.Add selected |> ignore

            if phase = vertices.Length - 1 then
                if connection.[selected] < best then
                    best <- connection.[selected]
                    answer <- bigint sizes.[selected] * bigint (n - sizes.[selected])

                for vertex in vertices do
                    if vertex <> previous && vertex <> selected then
                        weights.[previous, vertex] <- weights.[previous, vertex] + weights.[selected, vertex]
                        weights.[vertex, previous] <- weights.[previous, vertex]

                sizes.[previous] <- sizes.[previous] + sizes.[selected]
                vertices <- List.filter ((<>) selected) vertices
            else
                previous <- selected

                for vertex in vertices do
                    if not (used.Contains vertex) then
                        connection.[vertex] <- connection.[vertex] + weights.[selected, vertex]

    answer

let solvers =
    [| day01
       day02
       day03
       day04
       day05
       day06
       day07
       day08
       day09
       day10
       day11
       day12
       day13
       day14
       day15
       day16
       day17
       day18
       day19
       day20
       day21
       day22
       day23
       day24
       day25 |]

let solve day part (source: string) =
    solvers.[day - 1] (source.Replace("\r\n", "\n").Trim('\n')) part

let check day part =
    use data = JsonDocument.Parse(File.ReadAllText "../../examples.json")

    let fixture =
        data.RootElement.EnumerateArray()
        |> Seq.find (fun f -> f.GetProperty("day").GetInt32() = day)

    let actual = solve day part (fixture.GetProperty("input").GetString())
    let answers = fixture.GetProperty("answers")
    assert (string actual = answers.[part - 1].ToString())

    if day = 21 then
        assert (garden "S.#\n#..\n.#." 201 true = 202I)
        assert (garden "###\n#S#\n###" 202 true = 0I)

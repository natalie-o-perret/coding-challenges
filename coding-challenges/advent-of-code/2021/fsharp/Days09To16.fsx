#load "Common.fsx"

open System
open System.Numerics
open System.Collections.Generic
open System.Text.RegularExpressions
open Microsoft.FSharp.Core.Operators.Checked
open Common

let day09 input part =
    let g = grid 0 input
    let h, w = g.Length, g[0].Length
    let lows = HashSet<int * int>()
    let mutable risk = 0

    for y = 0 to h - 1 do
        for x = 0 to w - 1 do
            if neighbours x y w h |> Array.forall (fun (nx, ny) -> g[ny][nx] > g[y][x]) then
                lows.Add(x, y) |> ignore
                risk <- risk + g[y][x] + 1

    if part = 1 then
        string risk
    else
        let owners = Dictionary<int * int, int * int>()

        for height = 0 to 8 do
            for y = 0 to h - 1 do
                for x = 0 to w - 1 do
                    if g[y][x] = height then
                        if lows.Contains(x, y) then
                            owners[(x, y)] <- x, y
                        else
                            let drains =
                                neighbours x y w h
                                |> Array.filter (fun (nx, ny) -> g[ny][nx] < height)
                                |> Array.map (fun p -> owners[p])
                                |> Array.distinct

                            require (drains.Length = 1) "Each non-nine location must drain to one low point"
                            owners[(x, y)] <- drains[0]

        let basins = owners.Values |> Seq.countBy id |> Seq.map snd |> Seq.toArray
        require (basins.Length >= 3) "Fewer than three basins"

        basins
        |> Seq.sortDescending
        |> Seq.take 3
        |> Seq.fold (fun n size -> n * bigint size) 1I
        |> string

let day10 input part =
    let opens, closes = "([{<", ")]}>"
    let penalties = [| 3I; 57I; 1197I; 25137I |]
    let completions = ResizeArray<bigint>()
    let mutable total = 0I

    for line in lines input do
        let stack = Stack<int>()
        let mutable corrupt = false

        for c in line do
            require (opens.IndexOf(c) >= 0 || closes.IndexOf(c) >= 0) "Invalid bracket"

            if not corrupt then
                let i = opens.IndexOf c

                if i >= 0 then
                    stack.Push i
                else
                    let j = closes.IndexOf c

                    if stack.Count = 0 || stack.Pop() <> j then
                        total <- total + penalties[j]
                        corrupt <- true

        if not corrupt && stack.Count > 0 then
            completions.Add(stack |> Seq.fold (fun score i -> score * 5I + bigint (i + 1)) 0I)

    if part = 1 then
        string total
    else
        require (completions.Count > 0 && completions.Count % 2 = 1) "Expected an odd number of incomplete lines"
        (completions |> Seq.sort |> Seq.item (completions.Count / 2)) |> string

let day11 input part =
    let g = grid 0 input
    let h, w = g.Length, g[0].Length
    let states = HashSet<string>()
    let mutable step = 0
    let mutable total = 0L
    let mutable answer = None

    while answer.IsNone do
        step <- step + 1

        if part = 2 then
            require
                (states.Add(String(g |> Array.collect id |> Array.map (fun n -> char (int '0' + n)))))
                "Octopuses never synchronise"

        let queue = Queue<int * int>()
        let flashed = HashSet<int * int>()

        for y = 0 to h - 1 do
            for x = 0 to w - 1 do
                g[y][x] <- g[y][x] + 1

                if g[y][x] > 9 then
                    queue.Enqueue(x, y)

        while queue.Count > 0 do
            let px, py = queue.Dequeue()

            if flashed.Add(px, py) then
                for y = max 0 (py - 1) to min (h - 1) (py + 1) do
                    for x = max 0 (px - 1) to min (w - 1) (px + 1) do
                        if x <> px || y <> py then
                            g[y][x] <- g[y][x] + 1

                            if g[y][x] > 9 && not (flashed.Contains(x, y)) then
                                queue.Enqueue(x, y)

        for x, y in flashed do
            g[y][x] <- 0

        total <- total + int64 flashed.Count

        if part = 1 && step = 100 then
            answer <- Some total
        elif part = 2 && flashed.Count = w * h then
            answer <- Some(int64 step)

    string answer.Value

[<Struct>]
type CaveState =
    { Cave: int; Seen: bigint; Twice: bool }

let day12 input part =
    let edges = lines input |> Array.map (fun l -> l.Split('-'))

    require
        (edges
         |> Array.forall (fun e ->
             e.Length = 2
             && e |> Array.forall (fun s -> Regex.IsMatch(s, @"^(?:[a-z]+|[A-Z]+)$"))))
        "Invalid cave edge"

    let names = edges |> Array.collect id |> Array.distinct
    let ids = names |> Array.mapi (fun i n -> n, i) |> dict
    require (ids.ContainsKey "start" && ids.ContainsKey "end") "Missing start or end"
    let start, finish = ids["start"], ids["end"]
    let adj = Array.init names.Length (fun _ -> HashSet<int>())

    for e in edges do
        adj[ids[e[0]]].Add ids[e[1]] |> ignore
        adj[ids[e[1]]].Add ids[e[0]] |> ignore

    let bits =
        names |> Array.mapi (fun i n -> if Char.IsLower n[0] then 1I <<< i else 0I)

    let states = ResizeArray<CaveState>()
    let index = Dictionary<CaveState, int>()

    let forward, reverse =
        ResizeArray<ResizeArray<int>>(), ResizeArray<ResizeArray<int>>()

    let initial =
        { Cave = start
          Seen = bits[start]
          Twice = part = 1 }

    states.Add initial
    index[initial] <- 0
    reverse.Add(ResizeArray())
    let mutable i = 0

    while i < states.Count do
        forward.Add(ResizeArray())
        let s = states[i]

        if s.Cave <> finish then
            for cave in adj[s.Cave] do
                if cave <> start then
                    let visited = (s.Seen &&& bits[cave]) <> 0I

                    if not visited || not s.Twice then
                        let next =
                            { Cave = cave
                              Seen = s.Seen ||| bits[cave]
                              Twice = s.Twice || visited }

                        let j =
                            match index.TryGetValue next with
                            | true, j -> j
                            | _ ->
                                let j = states.Count
                                states.Add next
                                index[next] <- j
                                reverse.Add(ResizeArray())
                                j

                        forward[i].Add j
                        reverse[j].Add i

        i <- i + 1

    let useful = HashSet<int>()

    let queue =
        Queue<int>(
            seq {
                for i = 0 to states.Count - 1 do
                    if states[i].Cave = finish then
                        i
            }
        )

    while queue.Count > 0 do
        let i = queue.Dequeue()

        if useful.Add i then
            for parent in reverse[i] do
                queue.Enqueue parent

    let indegree = Array.zeroCreate states.Count

    for i in useful do
        for j in forward[i] do
            if useful.Contains j then
                indegree[j] <- indegree[j] + 1

    for i in useful do
        if indegree[i] = 0 then
            queue.Enqueue i

    let order = ResizeArray<int>()

    while queue.Count > 0 do
        let i = queue.Dequeue()
        order.Add i

        for j in forward[i] do
            if useful.Contains j then
                indegree[j] <- indegree[j] - 1

                if indegree[j] = 0 then
                    queue.Enqueue j

    require (order.Count = useful.Count) "Unbounded paths through a big-cave cycle"
    let counts = Array.zeroCreate<bigint> states.Count

    if useful.Contains 0 then
        counts[0] <- 1I

    for i in order do
        for j in forward[i] do
            if useful.Contains j then
                counts[j] <- counts[j] + counts[i]

    seq {
        for i = 0 to states.Count - 1 do
            if states[i].Cave = finish then
                counts[i]
    }
    |> Seq.sum
    |> string

let day13 input part =
    let chunks = blocks input
    require (chunks.Length = 2) "Expected dots and folds"

    let mutable dots =
        lines chunks[0]
        |> Array.map (fun l ->
            require (Regex.IsMatch(l, @"^-?\d+,-?\d+$")) "Invalid dot"
            let n = numbers l
            n[0], n[1])
        |> Set.ofArray

    let folds = lines chunks[1]

    for line in (if part = 1 then folds |> Array.truncate 1 else folds) do
        let m = Regex.Match(line, @"^fold along ([xy])=(-?\d+)$")
        require m.Success "Invalid fold"
        let xAxis, crease = m.Groups[1].Value = "x", int64 m.Groups[2].Value
        require (dots |> Set.forall (fun (x, y) -> (if xAxis then x else y) <> crease)) "A dot lies on the fold"

        dots <-
            dots
            |> Set.map (fun (x, y) ->
                if xAxis && x > crease then 2L * crease - x, y
                elif not xAxis && y > crease then x, 2L * crease - y
                else x, y)

    if part = 1 then
        string dots.Count
    else
        require (not dots.IsEmpty) "No dots"
        let xmin, xmax = dots |> Seq.map fst |> Seq.min, dots |> Seq.map fst |> Seq.max
        let ymin, ymax = dots |> Seq.map snd |> Seq.min, dots |> Seq.map snd |> Seq.max

        [ for y in ymin..ymax -> String([| for x in xmin..xmax -> if dots.Contains(x, y) then '#' else '.' |]) ]
        |> String.concat "\n"

let polymer input steps =
    let chunks = blocks input
    require (chunks.Length = 1 || chunks.Length = 2) "Invalid polymer input"
    let template = chunks[0]
    require (template.Length > 0 && template |> Seq.forall Char.IsLetter) "Invalid template"
    let rules = Dictionary<string, char>()

    if chunks.Length = 2 then
        for line in lines chunks[1] do
            let m = Regex.Match(line, @"^([A-Za-z]{2}) -> ([A-Za-z])$")

            require
                (m.Success && rules.TryAdd(m.Groups[1].Value, m.Groups[2].Value[0]))
                "Invalid or repeated insertion rule"

    let add (dict: Dictionary<'a, bigint>) key count =
        let previous =
            match dict.TryGetValue key with
            | true, n -> n
            | _ -> 0I

        dict[key] <- previous + count

    let mutable pairs = Dictionary<string, bigint>()

    for i = 1 to template.Length - 1 do
        add pairs (template.Substring(i - 1, 2)) 1I

    for _ = 1 to steps do
        let next = Dictionary<string, bigint>()

        for KeyValue(pair, count) in pairs do
            match rules.TryGetValue pair with
            | true, c ->
                add next (String [| pair[0]; c |]) count
                add next (String [| c; pair[1] |]) count
            | _ -> add next pair count

        pairs <- next

    let counts = Dictionary<char, bigint>()
    add counts template[0] 1I

    for KeyValue(pair, count) in pairs do
        add counts pair[1] count

    Seq.max counts.Values - Seq.min counts.Values

let day14 input part =
    polymer input (if part = 1 then 10 else 40) |> string

let day15 input part =
    let g = grid 1 input
    let factor = if part = 1 then 1 else 5
    let h, w = g.Length * factor, g[0].Length * factor
    let distance = Array2D.create h w Int64.MaxValue
    distance[0, 0] <- 0L
    let queue = PriorityQueue<int * int, int64>()
    queue.Enqueue((0, 0), 0L)
    let mutable answer = None

    while queue.Count > 0 && answer.IsNone do
        let mutable p = (0, 0)
        let mutable cost = 0L
        queue.TryDequeue(&p, &cost) |> ignore
        let x, y = p

        if cost = distance[y, x] then
            if x = w - 1 && y = h - 1 then
                answer <- Some cost
            else
                for nx, ny in neighbours x y w h do
                    let risk =
                        (g[ny % g.Length][nx % g[0].Length] + ny / g.Length + nx / g[0].Length - 1) % 9
                        + 1

                    let next = cost + int64 risk

                    if next < distance[ny, nx] then
                        distance[ny, nx] <- next
                        queue.Enqueue((nx, ny), next)

    require answer.IsSome "No path"
    string answer.Value

let day16 (input: string) part =
    let hex = input.Trim()
    require (hex.Length > 0 && hex |> Seq.forall Uri.IsHexDigit) "Invalid hexadecimal packet"

    let bits =
        hex
        |> Seq.map (fun c -> Convert.ToString(Convert.ToInt32(string c, 16), 2).PadLeft(4, '0'))
        |> String.concat ""

    let mutable position = 0

    let read n limit =
        require (n <= limit - position) "Truncated packet"
        let result = Convert.ToInt32(bits.Substring(position, n), 2)
        position <- position + n
        result

    let rec packet limit =
        let mutable version = bigint (read 3 limit)
        let kind = read 3 limit

        if kind = 4 then
            let mutable value = 0I
            let mutable more = true

            while more do
                let group = read 5 limit
                value <- value * 16I + bigint (group &&& 15)
                more <- (group &&& 16) <> 0

            version, value
        else
            let values = ResizeArray<bigint>()

            let add childLimit =
                let v, value = packet childLimit
                version <- version + v
                values.Add value

            if read 1 limit = 0 then
                let length = read 15 limit
                let finish = position + length
                require (finish <= limit) "Subpacket length exceeds packet"

                while position < finish do
                    add finish

                require (position = finish) "Incorrect subpacket length"
            else
                let count = read 11 limit

                for _ = 1 to count do
                    add limit

            require ((if kind >= 5 then values.Count = 2 else values.Count > 0)) "Invalid operator arity"

            let value =
                match kind with
                | 0 -> Seq.sum values
                | 1 -> Seq.fold (*) 1I values
                | 2 -> Seq.min values
                | 3 -> Seq.max values
                | 5 -> if values[0] > values[1] then 1I else 0I
                | 6 -> if values[0] < values[1] then 1I else 0I
                | 7 -> if values[0] = values[1] then 1I else 0I
                | _ -> invalidArg "input" "Unknown packet type"

            version, value

    let version, value = packet bits.Length
    require (bits[position..] |> Seq.forall ((=) '0')) "Nonzero trailing packet data"
    string (if part = 1 then version else value)

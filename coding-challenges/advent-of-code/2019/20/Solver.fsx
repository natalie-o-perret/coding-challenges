module Day

open System
open System.Collections.Generic
open Microsoft.FSharp.Core.Operators.Checked

let neighbours p w length =
    seq {
        let x, y = p % w, p / w

        for nx, ny in [ x - 1, y; x + 1, y; x, y - 1; x, y + 1 ] do
            if nx >= 0 && nx < w && ny >= 0 && ny < length / w then
                yield ny * w + nx
    }

let upper c = c >= 'A' && c <= 'Z'

let parse (text: string) =
    let rows = text.TrimEnd('\r', '\n').Replace("\r", "").Split('\n')

    if
        rows.Length = 0
        || rows
           |> Array.exists (Seq.exists (fun c -> c <> ' ' && c <> '#' && c <> '.' && not (upper c)))
    then
        failwith "Invalid portal maze"

    let w = (rows |> Array.map String.length |> Array.max) + 2

    let grid =
        (String(' ', w)
         + String.concat "" (rows |> Array.map (fun r -> " " + r.PadRight(w - 2) + " "))
         + String(' ', w))
            .ToCharArray()

    let exterior = HashSet<int>([ 0 ])
    let q = Queue<int>()
    q.Enqueue 0

    while q.Count > 0 do
        for p in neighbours (q.Dequeue()) w grid.Length do
            if grid[p] = ' ' && exterior.Add p then
                q.Enqueue p

    let groups = Dictionary<string, ResizeArray<int * bool>>()
    let used = HashSet<int>()

    for p in 0 .. grid.Length - 1 do
        if grid[p] = '.' then
            let x, y = p % w, p / w

            for dx, dy in [ 1, 0; -1, 0; 0, 1; 0, -1 ] do
                let ax, ay, bx, by = x + dx, y + dy, x + 2 * dx, y + 2 * dy

                if
                    ax >= 0
                    && ax < w
                    && bx >= 0
                    && bx < w
                    && ay >= 0
                    && ay < grid.Length / w
                    && by >= 0
                    && by < grid.Length / w
                then
                    let a, b = ay * w + ax, by * w + bx

                    if upper (grid[a]) && upper (grid[b]) then
                        let label =
                            if dx + dy > 0 then
                                String([| grid[a]; grid[b] |])
                            else
                                String([| grid[b]; grid[a] |])

                        let nx, ny = x + 3 * dx, y + 3 * dy

                        let outer =
                            nx < 0
                            || nx >= w
                            || ny < 0
                            || ny >= grid.Length / w
                            || exterior.Contains(ny * w + nx)

                        if not (groups.ContainsKey label) then
                            groups[label] <- ResizeArray()

                        groups[label].Add(p, outer)
                        used.Add a |> ignore
                        used.Add b |> ignore

    if
        grid
        |> Array.indexed
        |> Array.exists (fun (i, c) -> upper c && not (used.Contains i))
    then
        failwith "Unattached portal label"

    for label in [ "AA"; "ZZ" ] do
        if
            not (groups.ContainsKey label)
            || groups[label].Count <> 1
            || not (snd (groups[label][0]))
        then
            failwith "Invalid terminal portal"

    let positions = ResizeArray<int>([ fst (groups["AA"][0]); fst (groups["ZZ"][0]) ])
    let mates = ResizeArray<int>([ 0; 1 ])
    let inner = ResizeArray<bool>([ false; false ])

    for KeyValue(label, entries) in groups do
        if label <> "AA" && label <> "ZZ" then
            if entries.Count <> 2 || snd (entries[0]) = snd (entries[1]) then
                failwith "Portal needs inner and outer entrances"

            let i = positions.Count

            for p, outer in entries do
                positions.Add p
                inner.Add(not outer)

            mates.Add(i + 1)
            mates.Add i

    if (positions |> Seq.distinct |> Seq.length) <> positions.Count then
        failwith "Overlapping entrances"

    grid, w, positions.ToArray(), mates.ToArray(), inner.ToArray()

let corridors (grid: char array) w (positions: int array) positive =
    let n = positions.Length
    let result = Array2D.create n n -1
    let indexes = positions |> Array.mapi (fun i p -> p, i) |> dict

    for i in 0 .. n - 1 do
        result[i, i] <- 0

        if not positive || i >= 2 then
            let queue = Queue<int * int>()
            let seen = HashSet<int>([ positions[i] ])
            queue.Enqueue(positions[i], 0)

            while queue.Count > 0 do
                let p, d = queue.Dequeue()

                if indexes.ContainsKey p then
                    result[i, indexes[p]] <- d

                if p = positions[i] || not (indexes.ContainsKey p) then
                    for q in neighbours p w grid.Length do
                        if
                            grid[q] = '.'
                            && not (positive && (q = positions[0] || q = positions[1]))
                            && seen.Add q
                        then
                            queue.Enqueue(q, d + 1)

    result

let improve (d: int[,]) i j value =
    if value >= 0 && (d[i, j] < 0 || value < d[i, j]) then
        d[i, j] <- value
        true
    else
        false

let close (d: int[,]) =
    let n = d.GetLength 0

    for k in 0 .. n - 1 do
        for i in 0 .. n - 1 do
            for j in 0 .. n - 1 do
                if d[i, k] >= 0 && d[k, j] >= 0 then
                    improve d i j (Checked.(+) (d[i, k]) (d[k, j])) |> ignore

let recursive (root: int[,]) (positive: int[,]) (mates: int array) (inner: bool array) =
    let n = mates.Length

    for i in 2 .. n - 1 do
        if not (inner[i]) then
            for j in 0 .. n - 1 do
                if i <> j then
                    root[i, j] <- -1
                    root[j, i] <- -1

    let mutable changed = true

    while changed do
        close positive
        changed <- false

        for i in 2 .. n - 1 do
            if inner[i] then
                for j in 2 .. n - 1 do
                    let d = positive[mates[i], j]

                    if not (inner[j]) && d >= 0 then
                        changed <- improve positive i (mates[j]) (d + 2) || changed

    for i in 2 .. n - 1 do
        if inner[i] then
            for j in 2 .. n - 1 do
                if not (inner[j]) && positive[mates[i], j] >= 0 then
                    improve root i (mates[j]) (positive[mates[i], j] + 2) |> ignore

    close root
    root[0, 1]

let answer text part2 =
    let grid, w, positions, mates, inner = parse text
    let root = corridors grid w positions false

    if part2 then
        recursive root (corridors grid w positions true) mates inner
    else
        for i in 2 .. mates.Length - 1 do
            improve root i (mates[i]) 1 |> ignore

        close root
        root[0, 1]

let sample =
    "         A\n         A\n  #######.#########\n  #######.........#\n  #######.#######.#\n  #######.#######.#\n  #######.#######.#\n  #####  B    ###.#\nBC...##  C    ###.#\n  ##.##       ###.#\n  ##...DE  F  ###.#\n  #####    G  ###.#\n  #########.#####.#\nDE..#######...###.#\n  #.#########.###.#\nFG..#########.....#\n  ###########.#####\n             Z\n             Z"

let checks () =
    assert (answer sample false = 23)
    assert (answer sample true = 26)
    let root = Array2D.init 10 10 (fun i j -> if i = j then 0 else -1)

    for i, j in [ 0, 2; 3, 4; 5, 7; 6, 9; 8, 1 ] do
        root[i, j] <- 1
        root[j, i] <- 1

    let positive =
        Array2D.init 10 10 (fun i j -> if i = j || i >= 2 && j >= 2 then root[i, j] else -1)

    assert
        (recursive
            root
            positive
            [| 0; 1; 3; 2; 5; 4; 7; 6; 9; 8 |]
            [| false; false; true; false; true; false; true; false; true; false |] = 9)

    let blocked = Array2D.init 4 4 (fun i j -> if i = j then 0 else -1)
    blocked[0, 2] <- 1
    blocked[2, 1] <- 1
    let isolated = Array2D.init 4 4 (fun i j -> if i = j then 0 else -1)
    assert (recursive blocked isolated [| 0; 1; 3; 2 |] [| false; false; false; true |] = -1)

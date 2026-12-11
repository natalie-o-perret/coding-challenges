module Day22

open System.Collections.Generic
open System.Text.RegularExpressions

type V = int * int * int
type Face = { R: V; D: V; N: V }
let neg (x, y, z) = -x, -y, -z

let solve (input: string) part =
    let halves = input.Replace("\r", "").TrimEnd().Split("\n\n")
    let originalRows = halves[0].Split('\n')

    let offsetX =
        originalRows
        |> Array.filter (Seq.exists ((<>) ' '))
        |> Array.map (Seq.takeWhile ((=) ' ') >> Seq.length)
        |> Array.min

    let rows =
        originalRows
        |> Array.map (fun r -> if r.Length <= offsetX then "" else r[offsetX..])

    let h, w = rows.Length, rows |> Array.map String.length |> Array.max

    let cell x y =
        if y >= 0 && y < h && x >= 0 && x < rows[y].Length then
            rows[y][x]
        else
            ' '

    if rows |> Array.exists (Seq.exists (fun c -> c <> ' ' && c <> '.' && c <> '#')) then
        failwith "Invalid map"

    let area = rows |> Array.sumBy (Seq.filter ((<>) ' ') >> Seq.length)
    let size = int (sqrt (float area / 6.0))
    let faces = Dictionary<int * int, Face>()
    let directions = [| 1, 0; 0, 1; -1, 0; 0, -1 |]
    let mutable x = rows[0].IndexOf('.')
    let mutable y = 0
    let mutable dir = 0

    if x < 0 then
        failwith "Missing start"

    if part = 2 then
        if size = 0 || area <> 6 * size * size then
            failwith "Invalid cube area"

        let q = Queue<int * int>()

        faces[(x / size, 0)] <-
            { R = 1, 0, 0
              D = 0, 1, 0
              N = 0, 0, 1 }

        q.Enqueue(x / size, 0)

        while q.Count > 0 do
            let (a, b) as p = q.Dequeue()
            let f = faces[p]

            for d in 0..3 do
                let dx, dy = directions[d]
                let next = a + dx, b + dy

                if cell ((a + dx) * size) ((b + dy) * size) <> ' ' then
                    let folded =
                        match d with
                        | 0 -> { R = neg f.N; D = f.D; N = f.R }
                        | 1 -> { R = f.R; D = neg f.N; N = f.D }
                        | 2 -> { R = f.N; D = f.D; N = neg f.R }
                        | _ -> { R = f.R; D = f.N; N = neg f.D }

                    match faces.TryGetValue next with
                    | true, g ->
                        if g <> folded then
                            failwith "Inconsistent net"
                    | _ ->
                        faces[next] <- folded
                        q.Enqueue next

        if
            faces.Count <> 6
            || (faces.Values |> Seq.map (fun f -> f.N) |> Seq.distinct |> Seq.length) <> 6
        then
            failwith "Invalid net"

        for p in faces.Keys do
            for b in 0 .. size - 1 do
                for a in 0 .. size - 1 do
                    if cell (fst p * size + a) (snd p * size + b) = ' ' then
                        failwith "Incomplete face"

    let path = halves[1].Trim()

    let tokens =
        Regex.Matches(path, @"\d+|[LR]") |> Seq.map (fun m -> m.Value) |> Seq.toArray

    if String.concat "" tokens <> path then
        failwith "Invalid path"

    for token in tokens do
        if token = "L" then
            dir <- (dir + 3) % 4
        elif token = "R" then
            dir <- (dir + 1) % 4
        else
            let mutable blocked = false

            for _ in 1 .. int token do
                if not blocked then
                    let dx, dy = directions[dir]
                    let mutable nx = x + dx
                    let mutable ny = y + dy
                    let mutable nd = dir

                    if cell nx ny = ' ' then
                        if part = 1 then
                            nx <- (nx + w) % w
                            ny <- (ny + h) % h

                            while cell nx ny = ' ' do
                                nx <- (nx + dx + w) % w
                                ny <- (ny + dy + h) % h
                        else
                            let f = faces[(x / size, y / size)]

                            let normal =
                                match dir with
                                | 0 -> f.R
                                | 1 -> f.D
                                | 2 -> neg f.R
                                | _ -> neg f.D

                            let destination = faces |> Seq.find (fun p -> p.Value.N = normal)
                            let g = destination.Value
                            let travel = neg f.N

                            nd <-
                                if travel = g.R then 0
                                elif travel = g.D then 1
                                elif travel = neg g.R then 2
                                elif travel = neg g.D then 3
                                else failwith "Invalid fold"

                            let mutable offset = if dir % 2 = 0 then y % size else x % size

                            let edge, targetEdge =
                                (if dir % 2 = 0 then f.D else f.R), (if nd % 2 = 0 then g.D else g.R)

                            if edge = neg targetEdge then
                                offset <- size - 1 - offset
                            elif edge <> targetEdge then
                                failwith "Invalid edge"

                            nx <-
                                fst destination.Key * size
                                + (if nd = 0 then 0
                                   elif nd = 2 then size - 1
                                   else offset)

                            ny <-
                                snd destination.Key * size
                                + (if nd = 1 then 0
                                   elif nd = 3 then size - 1
                                   else offset)

                    if cell nx ny = '#' then
                        blocked <- true
                    elif cell nx ny <> '.' then
                        failwith "Invalid destination"
                    else
                        x <- nx
                        y <- ny
                        dir <- nd

    1000 * (y + 1) + 4 * (x + offsetX + 1) + dir

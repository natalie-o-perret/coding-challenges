module Solver

open System
open System.Collections.Generic

let solve minutes (source: string) =
    if minutes < 0 then
        failwith "Negative minute count"

    let rows = source.Trim().Split('\n') |> Array.map _.TrimEnd('\r')
    let w, h = rows.[0].Length, rows.Length

    if
        w = 0
        || Array.exists
            (fun (r: string) -> r.Length <> w || Seq.exists (fun (c: char) -> not (".|#".Contains c)) r)
            rows
    then
        failwith "Invalid grid"

    let mutable state = String.concat "" rows
    let seen = Dictionary<string, int>()
    let mutable t = 0

    while t < minutes do
        let mutable skip = 0

        if seen.ContainsKey state then
            skip <- (minutes - t) / (t - seen.[state])

        if skip > 0 then
            t <- t + skip * (t - seen.[state])
        else
            seen.[state] <- t

            let next = state.ToCharArray()

            for i in 0 .. state.Length - 1 do
                let x, y = i % w, i / w
                let mutable trees, yards = 0, 0

                for ny in max 0 (y - 1) .. min (h - 1) (y + 1) do
                    for nx in max 0 (x - 1) .. min (w - 1) (x + 1) do
                        if nx <> x || ny <> y then
                            if state.[ny * w + nx] = '|' then
                                trees <- trees + 1

                            if state.[ny * w + nx] = '#' then
                                yards <- yards + 1

                next.[i] <-
                    match state.[i] with
                    | '.' when trees >= 3 -> '|'
                    | '|' when yards >= 3 -> '#'
                    | '#' when trees = 0 || yards = 0 -> '.'
                    | c -> c

            state <- String(next)

            t <- t + 1

    (state |> Seq.filter ((=) '|') |> Seq.length |> int64)
    * (state |> Seq.filter ((=) '#') |> Seq.length |> int64)

let check () =
    let cycle =
        "#....|..|.|.\n..|.#.#||...\n..#|.|..|#|#\n#..##|||.#|.\n...|#|||#...\n|||#||##|#..\n#....|.||###\n|||||||##.#|\n.#|.|.#.|###\n.|.|.#.|#...\n....|.||..||\n.|##.#||.|||"

    assert (solve 10 cycle = 160L)
    assert (solve 1000000000 cycle = 360L)

    assert
        (solve
            10
            ".#.#...|#.\n.....#|##|\n.|..|...#.\n..|#.....#\n#.#|||#|#|\n...#.||...\n.|....|...\n||...#|.#|\n|.||||..|.\n...#.|..|." = 1147L)

    assert (solve 1000000000 ".|\n#." = 0L)
    assert (solve 0 (String.replicate 50000 "|" + String.replicate 50000 "#") = 2500000000L)

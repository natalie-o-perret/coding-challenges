open System
open System.IO

let solve (source: string) part2 =
    let grid = source.Replace("\r", "").TrimEnd('\n').Split('\n')
    let h, w = grid.Length, grid[0].Length

    if w = 0 || (grid |> Array.exists (fun r -> r.Length <> w)) then
        failwith "Ragged grid"

    let at x y =
        if x >= 0 && x < w && y >= 0 && y < h then
            grid[y][x]
        else
            '.'

    let pair a b =
        (a = 'M' && b = 'S') || (a = 'S' && b = 'M')

    let mutable total = 0I

    for y in 0 .. h - 1 do
        for x in 0 .. w - 1 do
            if part2 then
                if
                    at x y = 'A'
                    && pair (at (x - 1) (y - 1)) (at (x + 1) (y + 1))
                    && pair (at (x + 1) (y - 1)) (at (x - 1) (y + 1))
                then
                    total <- total + 1I
            else
                for dy in -1 .. 1 do
                    for dx in -1 .. 1 do
                        if
                            (dx <> 0 || dy <> 0)
                            && ([ 0..3 ] |> List.forall (fun i -> at (x + i * dx) (y + i * dy) = "XMAS"[i]))
                        then
                            total <- total + 1I

    total

assert (solve "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n" false = 3I)
assert (solve "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n" true = 1I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt") false)

module Solver

open System
open System.Collections.Generic

let trace (source: string) =
    let grid = source.Replace("\r", "").TrimEnd('\n').Split('\n')

    if grid.Length = 0 || (grid[0] |> Seq.filter ((=) '|') |> Seq.length) <> 1 then
        failwith "Expected one entrance"

    let at x y =
        if y >= 0 && y < grid.Length && x >= 0 && x < grid[y].Length then
            grid[y][x]
        else
            ' '

    let mutable x = grid[0].IndexOf '|'
    let mutable y = 0
    let mutable dx = 0
    let mutable dy = 1
    let mutable steps = 0
    let letters = Text.StringBuilder()
    let seen = HashSet<int * int * int * int>()

    while at x y <> ' ' do
        if not (seen.Add(x, y, dx, dy)) then
            failwith "Cyclic path"

        let cell = at x y

        if Char.IsAsciiLetter cell then
            letters.Append(cell) |> ignore
        elif cell = '+' then
            match [ dy, dx; -dy, -dx ] |> List.filter (fun (a, b) -> at (x + a) (y + b) <> ' ') with
            | [ a, b ] ->
                dx <- a
                dy <- b
            | _ -> failwith "Ambiguous junction"
        elif cell <> '|' && cell <> '-' then
            failwith "Invalid path cell"

        x <- x + dx
        y <- y + dy
        steps <- steps + 1

    letters.ToString(), steps

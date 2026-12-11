module Solver

let solve (source: string) part =
    let mutable x, y, peak = 0, 0, 0

    for step in source.Trim().Split(',') do
        let dx, dy =
            match step with
            | "n" -> 0, 1
            | "ne" -> 1, 0
            | "se" -> 1, -1
            | "s" -> 0, -1
            | "sw" -> -1, 0
            | "nw" -> -1, 1
            | _ -> failwith "invalid direction"

        x <- x + dx
        y <- y + dy
        peak <- max peak (max (abs x) (max (abs y) (abs (x + y))))

    if part = 1 then
        max (abs x) (max (abs y) (abs (x + y)))
    else
        peak

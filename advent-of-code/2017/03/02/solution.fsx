open System
open System.IO
open System.Collections.Generic
open Checked

let require condition =
    if not condition then
        failwith "invalid input or failed assertion"

let words (s: string) =
    s.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)

let solve (source: string) part =
    let n = int64 (source.Trim())
    require (n > 0L)

    if part = 1 then
        let mutable r = 0L

        while (2L * r + 1L) * (2L * r + 1L) < n do
            r <- r + 1L

        (if r = 0L then
             0L
         else
             r + abs (((2L * r + 1L) * (2L * r + 1L) - n) % (2L * r) - r))
        |> string
    else
        let cells = Dictionary<int * int, int64>()
        cells[(0, 0)] <- 1L
        let mutable x = 0
        let mutable y = 0
        let mutable length = 1
        let mutable answer = 0L
        let directions = [| 1, 0; 0, 1; -1, 0; 0, -1 |]

        while answer = 0L do
            for d in 0..3 do
                let dx, dy = directions[d]

                for _ in 1..length do
                    if answer = 0L then
                        x <- x + dx
                        y <- y + dy
                        let mutable sum = 0L

                        for ox in -1 .. 1 do
                            for oy in -1 .. 1 do
                                match cells.TryGetValue((x + ox, y + oy)) with
                                | true, v -> sum <- sum + v
                                | _ -> ()

                        if sum > n then
                            answer <- sum

                        cells[(x, y)] <- sum

                if d % 2 = 1 then
                    length <- length + 1

        string answer

assert (solve "1" 2 = "2")
assert (solve "12" 2 = "23")
assert (solve "23" 2 = "25")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)

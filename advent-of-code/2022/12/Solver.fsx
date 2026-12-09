module Day12

open System.Collections.Generic

let solve (input: string) part =
    let rows =
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        )

    let h, w = rows.Length, rows[0].Length

    if rows |> Array.exists (fun r -> r.Length <> w) then
        failwith "Invalid grid"

    let find c =
        seq {
            for y in 0 .. h - 1 do
                for x in 0 .. w - 1 do
                    if rows[y][x] = c then
                        yield x, y
        }
        |> Seq.exactlyOne

    let start, finish = find 'S', find 'E'

    let height (x, y) =
        match rows[y][x] with
        | 'S' -> 0
        | 'E' -> 25
        | c when c >= 'a' && c <= 'z' -> int c - int 'a'
        | _ -> failwith "Invalid height"

    let q = Queue<(int * int) * int>()
    let seen = HashSet<int * int>()
    q.Enqueue(finish, 0)
    seen.Add finish |> ignore
    let mutable answer = None

    while q.Count > 0 && answer.IsNone do
        let ((x, y) as p), d = q.Dequeue()

        if (if part = 1 then p = start else height p = 0) then
            answer <- Some d
        else
            for dx, dy in [ 1, 0; -1, 0; 0, 1; 0, -1 ] do
                let a, b = x + dx, y + dy

                if
                    a >= 0
                    && a < w
                    && b >= 0
                    && b < h
                    && height (a, b) >= height p - 1
                    && seen.Add(a, b)
                then
                    q.Enqueue((a, b), d + 1)

    answer |> Option.defaultWith (fun () -> failwith "No route")

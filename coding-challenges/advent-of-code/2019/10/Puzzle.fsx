open System
open System.Collections.Generic

let direction (ax, ay) (bx, by) =
    let dx, dy = bx - ax, by - ay
    let rec gcd x y = if y = 0L then x else gcd y (x % y)
    let g = gcd (abs dx) (abs dy)
    dx / g, dy / g

let visible points a =
    points
    |> Array.filter ((<>) a)
    |> Array.map (direction a)
    |> Set.ofArray
    |> Set.count

let vaporize points station target =
    let sx, sy = station

    let rays =
        points
        |> Array.filter ((<>) station)
        |> Array.groupBy (direction station)
        |> Array.map (fun (d, ps) ->
            d, Queue<_>(ps |> Array.sortBy (fun (x, y) -> (x - sx) * (x - sx) + (y - sy) * (y - sy))))

    let half (x, y) =
        if x > 0L || x = 0L && y < 0L then 0 else 1

    Array.sortInPlaceWith
        (fun (a, _) (b, _) ->
            let ax, ay = a
            let bx, by = b

            if half a <> half b then
                compare (half a) (half b)
            else
                compare 0L (ax * by - ay * bx))
        rays

    let mutable count = 0
    let mutable result = None

    while result.IsNone && (rays |> Array.exists (fun (_, q) -> q.Count > 0)) do
        for _, q in rays do
            if q.Count > 0 && result.IsNone then
                let x, y = q.Dequeue()
                count <- count + 1

                if count = target then
                    result <- Some(100L * x + y)

    result |> Option.defaultWith (fun () -> failwith "not enough asteroids")

let solve (text: string) part =
    let rows = text.Trim().Split('\n', StringSplitOptions.TrimEntries)

    if
        rows.Length = 0
        || rows[0].Length = 0
        || Array.exists
            (fun (r: string) -> r.Length <> rows[0].Length || Seq.exists (fun c -> c <> '.' && c <> '#') r)
            rows
    then
        failwith "invalid map"

    let points =
        [| for y in 0 .. rows.Length - 1 do
               for x in 0 .. rows[y].Length - 1 do
                   if rows[y][x] = '#' then
                       yield int64 x, int64 y |]

    let station = points |> Array.maxBy (visible points)

    if part = 1 then
        int64 (visible points station)
    else
        vaporize points station 200

let check () =
    solve ".#..#\n.....\n#####\n....#\n...##" 1 = 8L
    && vaporize [| (1L, 1L); (1L, 0L); (2L, 1L); (1L, 2L); (0L, 1L); (1L, 3L) |] (1L, 1L) 5 = 103L
    && vaporize [| (0L, 0L); (2000000000L, -1999999999L); (1999999999L, -1999999998L) |] (0L, 0L) 1 = 198000000001L

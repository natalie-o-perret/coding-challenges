module Day24

open System.Collections.Generic

let solve (input: string) part =
    let rows =
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        )

    let h, w = rows.Length - 2, rows[0].Length - 2

    if h <= 0 || w <= 0 || (rows |> Array.exists (fun r -> r.Length <> w + 2)) then
        failwith "Invalid valley"

    let start, finish =
        (rows[0].IndexOf('.') - 1, -1), (rows[rows.Length - 1].IndexOf('.') - 1, h)

    let storms =
        [| for y in 0 .. h - 1 do
               for x in 0 .. w - 1 do
                   match rows[y + 1][x + 1] with
                   | '>' -> yield x, y, 1, 0
                   | '<' -> yield x, y, -1, 0
                   | '^' -> yield x, y, 0, -1
                   | 'v' -> yield x, y, 0, 1
                   | '.' -> ()
                   | _ -> failwith "Invalid storm" |]

    let rec gcd a b = if b = 0 then a else gcd b (a % b)
    let period = w / gcd w h * h

    let blocked =
        Array.init period (fun t ->
            storms
            |> Array.map (fun (x, y, dx, dy) -> ((x + dx * t) % w + w) % w, ((y + dy * t) % h + h) % h)
            |> HashSet)

    let travel from target time =
        let q = Queue<(int * int) * int>()
        let seen = HashSet<(int * int) * int>()
        q.Enqueue(from, time)
        seen.Add(from, time % period) |> ignore
        let mutable answer = None

        while q.Count > 0 && answer.IsNone do
            let ((x, y) as p), t = q.Dequeue()

            if p = target then
                answer <- Some t
            else
                for dx, dy in [ 0, 0; 1, 0; -1, 0; 0, 1; 0, -1 ] do
                    let a, b = x + dx, y + dy
                    let next = a, b

                    if
                        (next = start || next = finish || a >= 0 && a < w && b >= 0 && b < h)
                        && not (blocked[(t + 1) % period].Contains next)
                        && seen.Add(next, (t + 1) % period)
                    then
                        q.Enqueue(next, t + 1)

        answer |> Option.defaultWith (fun () -> failwith "No route")

    let first = travel start finish 0

    if part = 1 then
        first
    else
        travel start finish (travel finish start first)

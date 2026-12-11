open System
open System.IO
open System.Text.RegularExpressions

let solve (s: string) part =

    let mutable x, y, d = 0, 0, 0
    let mutable first = None
    let seen = Collections.Generic.HashSet<int * int>()
    seen.Add(0, 0) |> ignore

    for raw in s.Trim().Split(',') do
        let t = raw.Trim()

        if not (Regex.IsMatch(t, "^[LR][0-9]+$")) then
            failwith "invalid turn"

        d <- (d + if t[0] = 'R' then 1 else 3) % 4
        let dx, dy = [| (0, 1); (1, 0); (0, -1); (-1, 0) |][d]

        for _ in 1 .. int t[1..] do
            x <- x + dx
            y <- y + dy

            if not (seen.Add(x, y)) && first.IsNone then
                first <- Some(abs x + abs y)

    string (
        if part = 1 then
            abs x + abs y
        else
            first |> Option.defaultWith (fun () -> failwith "no repeated location")
    )

assert (solve "R8, R4, R4, R8" 1 = [| "8"; "4" |][1 - 1])
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 1)

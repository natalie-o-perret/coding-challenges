module Day08

let solve (input: string) part =
    let rows =
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        )

    let h, w = rows.Length, rows[0].Length

    if
        rows
        |> Array.exists (fun r -> r.Length <> w || (r |> Seq.exists (System.Char.IsAsciiDigit >> not)))
    then
        failwith "Invalid grid"

    let mutable visible = 0
    let mutable best = 0

    for y in 0 .. h - 1 do
        for x in 0 .. w - 1 do
            let mutable seen = false
            let mutable score = 1

            for dx, dy in [ 1, 0; -1, 0; 0, 1; 0, -1 ] do
                let mutable a = x + dx
                let mutable b = y + dy
                let mutable distance = 0
                let mutable blocked = false

                while a >= 0 && a < w && b >= 0 && b < h && not blocked do
                    distance <- distance + 1

                    if rows[b][a] >= rows[y][x] then
                        blocked <- true
                    else
                        a <- a + dx
                        b <- b + dy

                seen <- seen || not blocked
                score <- score * distance

            if seen then
                visible <- visible + 1

            best <- max best score

    if part = 1 then visible else best

open System

let solve (source: string) part =
    let mutable x = 0I
    let mutable y = 0I
    let mutable dx = if part = 1 then 1I else 10I
    let mutable dy = if part = 1 then 0I else 1I

    for raw in source.Trim().Split('\n') do
        let line = raw.TrimEnd('\r')

        if line.Length < 2 || not (Seq.forall Char.IsAsciiDigit line[1..]) then
            invalidArg "source" "Invalid instruction"

        let n = bigint.Parse line[1..]

        match line[0] with
        | 'L'
        | 'R' as op ->
            if n % 90I <> 0I then
                invalidArg "source" "Invalid rotation"

            let turns = int (((if op = 'L' then n / 90I else -n / 90I) % 4I + 4I) % 4I)

            for _ in 1..turns do
                let a, b = -dy, dx
                dx <- a
                dy <- b
        | 'F' ->
            x <- x + n * dx
            y <- y + n * dy
        | op ->
            let a, b =
                match op with
                | 'N' -> 0I, n
                | 'S' -> 0I, -n
                | 'E' -> n, 0I
                | 'W' -> -n, 0I
                | _ -> invalidArg "source" "Invalid operation"

            if part = 1 then
                x <- x + a
                y <- y + b
            else
                dx <- dx + a
                dy <- dy + b

    abs x + abs y

assert (solve "F10\nN3\nF7\nR90\nF11" 1 = 25I)
assert (solve "F10\nN3\nF7\nR90\nF11" 2 = 286I)
assert (solve "L450\nF2" 1 = 2I)

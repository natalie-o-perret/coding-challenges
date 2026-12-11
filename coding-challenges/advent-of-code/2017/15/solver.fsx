module Solver

let judge a b pairs multipleA multipleB =
    let mutable a, b, matches = a, b, 0

    for _ in 1..pairs do
        a <- a * 16807L % 2147483647L

        while a % multipleA <> 0L do
            a <- a * 16807L % 2147483647L

        b <- b * 48271L % 2147483647L

        while b % multipleB <> 0L do
            b <- b * 48271L % 2147483647L

        if (a &&& 65535L) = (b &&& 65535L) then
            matches <- matches + 1

    matches

let solve (source: string) part =
    let lines = source.Trim().Split('\n')

    if lines.Length <> 2 then
        failwith "expected two seeds"

    let seeds =
        lines
        |> Array.mapi (fun i line ->
            let prefix = sprintf "Generator %c starts with " (char (int 'A' + i))

            if not (line.StartsWith prefix) then
                failwith "invalid generator"

            let seed = int64 (line.Substring(prefix.Length).Trim())

            if seed <= 0L || seed >= 2147483647L then
                failwith "invalid seed"

            seed)

    if part = 1 then
        judge seeds[0] seeds[1] 40000000 1L 1L
    else
        judge seeds[0] seeds[1] 5000000 4L 8L

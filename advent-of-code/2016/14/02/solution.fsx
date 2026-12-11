#load "../../common/md5.fsx"

open System
open System.IO

let solve (source: string) rounds needed =
    let salt = source.Trim()

    if salt.Length = 0 || rounds < 1 || needed < 1 then
        invalidArg "source" "Invalid parameters"

    let digest index =
        let mutable value = salt + string index

        for _ in 1..rounds do
            value <- Md5.hex value

        let mutable triple = -1
        let mutable mask = 0

        for i in 0 .. value.Length - 3 do
            if value[i] = value[i + 1] && value[i] = value[i + 2] then
                let c = "0123456789abcdef".IndexOf(value[i])

                if triple = -1 then
                    triple <- c

                if i + 4 < value.Length && value[i] = value[i + 3] && value[i] = value[i + 4] then
                    mask <- mask ||| (1 <<< c)

        triple, mask

    let counts = Array.zeroCreate 16

    let add mask delta =
        for c in 0..15 do
            if mask &&& (1 <<< c) <> 0 then
                counts[c] <- counts[c] + delta

    let window = Array.init 1001 digest

    for i in 1..1000 do
        add (snd window[i]) 1

    let mutable i = 0
    let mutable found = 0
    let mutable answer = -1

    while answer < 0 do
        let triple, _ = window[i % 1001]

        if triple >= 0 && counts[triple] > 0 then
            found <- found + 1

            if found = needed then
                answer <- i

        if answer < 0 then
            add (snd window[(i + 1) % 1001]) -1
            window[i % 1001] <- digest (i + 1001)
            add (snd window[i % 1001]) 1
            i <- i + 1

    answer

assert (solve "abc" 1 1 = 39)
assert (solve "abc" 2017 1 = 10)

solve
    (File.ReadAllText "../input.txt")
    (if Path.GetFileName(Environment.CurrentDirectory) = "02" then
         2017
     else
         1)
    64
|> printfn "F#: %d"

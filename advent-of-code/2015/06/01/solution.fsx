open System
open System.IO
open System.Text.RegularExpressions

let solve (source: string) =
    let lights = Array.zeroCreate<int> 1000000

    for line in source.Split('\n') |> Array.map _.Trim() |> Array.filter ((<>) "") do
        let m =
            Regex.Match(line, @"^(turn on|turn off|toggle) ([0-9]+),([0-9]+) through ([0-9]+),([0-9]+)$")

        if not m.Success then
            failwithf "Invalid instruction: %s" line

        let op = m.Groups.[1].Value

        let x1, y1, x2, y2 =
            int m.Groups.[2].Value, int m.Groups.[3].Value, int m.Groups.[4].Value, int m.Groups.[5].Value

        if not (0 <= x1 && x1 <= x2 && x2 < 1000 && 0 <= y1 && y1 <= y2 && y2 < 1000) then
            failwithf "Invalid rectangle: %s" line

        for y in y1..y2 do
            for x in x1..x2 do
                let i = y * 1000 + x

                lights.[i] <-
                    if op = "toggle" then 1 - lights.[i]
                    elif op = "turn on" then 1
                    else 0

    lights |> Array.sumBy int64

assert (solve "turn on 0,0 through 999,999" = 1000000L)
assert (solve "toggle 0,0 through 999,0" = 1000L)
assert (solve "turn on 0,0 through 999,999\nturn off 499,499 through 500,500" = 999996L)
assert (solve "turn on 999,999 through 999,999\ntoggle 999,999 through 999,999" = 0L)
assert (solve "" = 0L)

File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"

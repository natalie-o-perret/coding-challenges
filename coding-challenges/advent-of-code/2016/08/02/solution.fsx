open System
open System.IO
open System.Text.RegularExpressions

let display (s: string) w h =
    let p = Array2D.create h w false

    for raw in s.Trim().Split('\n') do
        let line = raw.TrimEnd('\r')
        let rect = Regex.Match(line, @"^rect ([0-9]+)x([0-9]+)$")
        let rotate = Regex.Match(line, @"^rotate (row y|column x)=([0-9]+) by ([0-9]+)$")

        if rect.Success then
            let a, b = int rect.Groups[1].Value, int rect.Groups[2].Value

            if a > w || b > h then
                failwith "rectangle bounds"

            for y in 0 .. b - 1 do
                for x in 0 .. a - 1 do
                    p[y, x] <- true
        elif rotate.Success then
            let a, b = int rotate.Groups[2].Value, int rotate.Groups[3].Value
            let old = Array2D.copy p

            if rotate.Groups[1].Value = "row y" then
                if a >= h then
                    failwith "row bounds"

                for x in 0 .. w - 1 do
                    p[a, (x + b % w) % w] <- old[a, x]
            else
                if a >= w then
                    failwith "column bounds"

                for y in 0 .. h - 1 do
                    p[(y + b % h) % h, a] <- old[y, a]
        else
            failwith "invalid instruction"

    p

let solve (s: string) part =

    let p = display s 50 6

    if part = 1 then
        p |> Seq.cast<bool> |> Seq.filter id |> Seq.length |> string
    else
        [ for y in 0..5 -> String [| for x in 0..49 -> if p[y, x] then '#' else '.' |] ]
        |> String.concat "\n"

assert
    (solve "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1" 2 = [| "6"
                                                                                                  "....#.#...........................................\n#.#...............................................\n.#................................................\n.#................................................\n..................................................\n.................................................." |][2
                                                                                                                                                                                                                                                                                                                                                                                                                              - 1])

let small =
    display "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1" 7 3

let expectedSmall = [| ".#..#.#"; "#.#...."; ".#....." |]

for y in 0..2 do
    for x in 0..6 do
        assert (small[y, x] = (expectedSmall[y][x] = '#'))

printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)

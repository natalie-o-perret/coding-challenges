module Solver

open System.Collections.Generic
open System.Text.RegularExpressions

let solve (source: string) =
    let clay = HashSet<int * int>()

    for line in source.Trim().Split('\n') do
        let m = Regex.Match(line.TrimEnd('\r'), @"^([xy])=(\d+), ([xy])=(\d+)\.\.(\d+)$")

        if not m.Success || m.Groups.[1].Value = m.Groups.[3].Value then
            failwith "Invalid vein"

        let fixedValue, lo, hi =
            int m.Groups.[2].Value, int m.Groups.[4].Value, int m.Groups.[5].Value

        if lo > hi then
            failwith "Reversed vein"

        for n in lo..hi do
            clay.Add(
                if m.Groups.[1].Value = "x" then
                    fixedValue, n
                else
                    n, fixedValue
            )
            |> ignore

    let ymin, ymax = clay |> Seq.map snd |> Seq.min, clay |> Seq.map snd |> Seq.max
    let flowing, settled = HashSet<int * int>(), HashSet<int * int>()

    let blocked x y =
        clay.Contains((x, y)) || settled.Contains((x, y))

    let rec fill x y =
        if y > ymax then
            false
        elif blocked x y then
            true
        else
            flowing.Add((x, y)) |> ignore

            if not (fill x (y + 1)) then
                false
            else
                let scan direction =
                    let mutable n = x
                    let mutable closed, doneScan = false, false

                    while not doneScan do
                        if clay.Contains((n + direction, y)) then
                            closed <- true
                            doneScan <- true
                        else
                            n <- n + direction
                            flowing.Add((n, y)) |> ignore

                            if not (fill n (y + 1)) then
                                doneScan <- true

                    n, closed

                let left, lc = scan -1
                let right, rc = scan 1

                if lc && rc then
                    for n in left..right do
                        settled.Add((n, y)) |> ignore

                lc && rc

    fill 500 0 |> ignore

    let count (cells: HashSet<int * int>) =
        cells |> Seq.filter (fun (_, y) -> y >= ymin && y <= ymax) |> Seq.length

    count flowing, count settled

let sample =
    "x=495, y=2..7\ny=7, x=495..501\nx=501, y=3..7\nx=498, y=2..4\nx=506, y=1..2\nx=498, y=10..13\nx=504, y=10..13\ny=13, x=498..504"

let check () =
    assert (solve "x=498, y=1..2\nx=501, y=1..3\ny=3, x=500..501" = (4, 0))
    assert (solve sample = (57, 29))
    assert (solve "y=2, x=499..501" = (2, 0))
    assert (solve "x=499, y=1..3\nx=501, y=1..3\ny=3, x=499..501" = (8, 2))

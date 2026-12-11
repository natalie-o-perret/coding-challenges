module Solver

open System
open System.Text.RegularExpressions

let parse (text: string) =
    let points =
        text.Trim().Split('\n')
        |> Array.map (fun line ->
            let m =
                Regex.Match(line.Trim(), @"^position=<\s*(-?\d+),\s*(-?\d+)>\s+velocity=<\s*(-?\d+),\s*(-?\d+)>$")

            if not m.Success then
                failwith "Invalid point"

            [| for i in 1..4 -> bigint.Parse m.Groups[i].Value |])

    if points.Length = 0 then
        failwith "No points"

    points

let bounds (points: bigint array array) t =
    let xs = points |> Array.map (fun p -> p[0] + p[2] * t)
    let ys = points |> Array.map (fun p -> p[1] + p[3] * t)
    Array.min xs, Array.max xs, Array.min ys, Array.max ys

let area points t =
    let x0, x1, y0, y1 = bounds points t
    (x1 - x0 + 1I) * (y1 - y0 + 1I)

let floorDiv a b =
    let q, r = a / b, a % b
    if r <> 0I && (r < 0I) <> (b < 0I) then q - 1I else q

let alignment (points: bigint array array) =
    let mutable cuts = Set.singleton 0I

    for p in points do
        for q in points do
            for axis in 0..1 do
                let dv = p[axis + 2] - q[axis + 2]

                if dv <> 0I then
                    let t = floorDiv (q[axis] - p[axis]) dv

                    if t >= 0I then
                        cuts <- cuts |> Set.add t |> Set.add (t + 1I)

    let mutable candidates = cuts

    for lo, hi in cuts |> Set.toArray |> Array.pairwise do
        if hi - lo > 2I then
            let a0, a1, a2 = area points lo, area points (lo + 1I), area points (lo + 2I)
            let a = (a2 - 2I * a1 + a0) / 2I
            let b = a1 - a0 - a

            if a > 0I then
                let v = floorDiv -b (2I * a)

                for d in [ v; v + 1I ] do
                    candidates <- Set.add (max lo (min hi (lo + d))) candidates

    candidates |> Seq.minBy (fun t -> area points t, t)

let render points t =
    let x0, x1, y0, y1 = bounds points t

    let occupied =
        points |> Array.map (fun p -> p[0] + p[2] * t, p[1] + p[3] * t) |> Set.ofArray

    [ for y in y0..y1 ->
          [ for x in x0..x1 -> if Set.contains (x, y) occupied then "#" else "." ]
          |> String.concat "" ]
    |> String.concat "\n"

let checks () =
    assert (alignment [| [| 0I; 0I; 0I; 0I |]; [| 4I; 40I; -1I; -2I |] |] = 20I)
    assert (alignment [| [| 0I; 0I; 1I; 0I |]; [| 2000000000I; 0I; -1I; 0I |] |] = 1000000000I)
    assert (alignment [| [| 0I; 0I; 0I; 0I |]; [| 2I; 2I; 0I; 0I |] |] = 0I)
    assert (render [| [| 0I; 0I; 1I; 0I |]; [| 4I; 0I; -1I; 0I |] |] 2I = "#")

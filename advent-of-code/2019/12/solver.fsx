module Solver

open System
open System.Text.RegularExpressions
open Microsoft.FSharp.Core.Operators.Checked

let parse (text: string) =
    let moons =
        text.Split('\n')
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            let m = Regex.Match(line.Trim(), @"^<x=(-?\d+), y=(-?\d+), z=(-?\d+)>$")

            if not m.Success then
                failwith "Invalid moon"

            [| for i in 1..3 -> int64 m.Groups.[i].Value |])

    if moons.Length = 0 then
        failwith "No moons"

    moons

let energy (moons: int64 array array) steps =
    if steps < 0 then
        invalidArg "steps" "Negative steps"

    let p = Array.map Array.copy moons
    let v = Array.init p.Length (fun _ -> Array.zeroCreate<int64> 3)

    for _ in 1..steps do
        for a in 0 .. p.Length - 1 do
            for b in 0 .. a - 1 do
                for axis in 0..2 do
                    let delta = int64 (compare p.[b].[axis] p.[a].[axis])
                    v.[a].[axis] <- v.[a].[axis] + delta
                    v.[b].[axis] <- v.[b].[axis] - delta

        for a in 0 .. p.Length - 1 do
            for axis in 0..2 do
                p.[a].[axis] <- p.[a].[axis] + v.[a].[axis]

    Array.map2 (fun p v -> (Array.sumBy abs p) * (Array.sumBy abs v)) p v
    |> Array.sum

let rec gcd a b = if b = 0I then a else gcd b (a % b)

let period (moons: int64 array array) =
    [| 0..2 |]
    |> Array.fold
        (fun result axis ->
            let initial = Array.map (fun (p: int64 array) -> p.[axis]) moons
            let p = Array.copy initial
            let v = Array.zeroCreate<int64> p.Length
            let mutable count = 0I
            let mutable done' = false

            while not done' do
                for a in 0 .. p.Length - 1 do
                    for b in 0 .. a - 1 do
                        let delta = int64 (compare p.[b] p.[a])
                        v.[a] <- v.[a] + delta
                        v.[b] <- v.[b] - delta

                for a in 0 .. p.Length - 1 do
                    p.[a] <- p.[a] + v.[a]

                count <- count + 1I
                done' <- p = initial && Array.forall ((=) 0L) v

            result / gcd result count * count)
        1I

let solve text part =
    let moons = parse text

    if part = 1 then
        string (energy moons 1000)
    else
        string (period moons)

let selfTest () =
    let moons =
        parse "<x=-1, y=0, z=2>\n<x=2, y=-10, z=-7>\n<x=4, y=-8, z=8>\n<x=3, y=5, z=-1>"

    assert (energy moons 10 = 179L)
    assert (period moons = 2772I)
    assert (period [| [| 0L; 0L; 0L |] |] = 1I)

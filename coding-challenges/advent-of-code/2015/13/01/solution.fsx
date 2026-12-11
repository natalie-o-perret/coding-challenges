open System.IO
open System.Text.RegularExpressions

let maximum (weights: int64[,]) =
    let edge a b = weights.[a, b] + weights.[b, a]

    let rec search previous remaining =
        match remaining with
        | [] -> edge previous 0
        | _ ->
            remaining
            |> List.map (fun guest -> edge previous guest + search guest (List.filter ((<>) guest) remaining))
            |> List.max

    search 0 [ 1 .. Array2D.length1 weights - 1 ]

let solve (source: string) includeSelf =
    let pattern =
        Regex(@"^([A-Za-z]+) would (gain|lose) ([0-9]+) happiness units by sitting next to ([A-Za-z]+)\.$")

    let edges =
        source.Split('\n')
        |> Array.map (fun line -> line.Trim())
        |> Array.filter ((<>) "")
        |> Array.map (fun line ->
            let m = pattern.Match(line)

            if not m.Success then
                failwithf "Invalid happiness statement: %s" line

            let a, b = m.Groups.[1].Value, m.Groups.[4].Value

            if a = b then
                failwith "Self happiness statement"

            let amount = int64 m.Groups.[3].Value
            (a, b), (if m.Groups.[2].Value = "gain" then amount else -amount))

    let graph = Map.ofArray edges

    if graph.Count <> edges.Length then
        failwith "Duplicate happiness statement"

    let guests =
        edges
        |> Array.collect (fun ((a, b), _) -> [| a; b |])
        |> Array.distinct
        |> Array.sort

    if guests.Length < 2 then
        failwith "Expected at least two guests"

    let count = guests.Length + (if includeSelf then 1 else 0)

    let weights =
        Array2D.init count count (fun a b ->
            if a = b || a = guests.Length || b = guests.Length then
                0L
            else
                graph.[guests.[a], guests.[b]])

    maximum weights

let sample =
    """Alice would gain 54 happiness units by sitting next to Bob.
Alice would lose 79 happiness units by sitting next to Carol.
Alice would lose 2 happiness units by sitting next to David.
Bob would gain 83 happiness units by sitting next to Alice.
Bob would lose 7 happiness units by sitting next to Carol.
Bob would lose 63 happiness units by sitting next to David.
Carol would lose 62 happiness units by sitting next to Alice.
Carol would gain 60 happiness units by sitting next to Bob.
Carol would gain 55 happiness units by sitting next to David.
David would gain 46 happiness units by sitting next to Alice.
David would lose 7 happiness units by sitting next to Bob.
David would gain 41 happiness units by sitting next to Carol.
"""

assert (solve sample false = 330L)
assert (solve sample true = 286L)
assert (maximum (array2D [ [ 0L; -1L; -1L ]; [ -1L; 0L; -1L ]; [ -1L; -1L; 0L ] ]) = -6L)

solve (File.ReadAllText("../input.txt")) false |> printfn "F#: %d"

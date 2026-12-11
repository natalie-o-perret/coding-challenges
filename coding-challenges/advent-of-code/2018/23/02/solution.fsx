open System
open System.IO
open System.Text.RegularExpressions
open System.Collections.Generic

let distance (p: bigint array) (c: bigint array) size =
    [ 0..2 ]
    |> List.sumBy (fun k -> max 0I (max (c.[k] - p.[k]) (p.[k] - (c.[k] + size - 1I))))

let solve (source: string) =
    let bots =
        source.Split('\n')
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            let m = Regex.Match(line.Trim(), @"^pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)$")

            if not m.Success then
                failwith "Invalid bot"

            [| for k in 1..4 -> bigint.Parse m.Groups.[k].Value |])

    if bots.Length = 0 then
        failwith "No bots"

    let low =
        Array.init 3 (fun k -> bots |> Array.map (fun b -> b.[k] - b.[3]) |> Array.min)

    let span =
        [ 0..2 ]
        |> List.map (fun k -> (bots |> Array.map (fun b -> b.[k] + b.[3]) |> Array.max) - low.[k])
        |> List.max

    let mutable size = 1I

    while size <= span do
        size <- size * 2I

    let queue = PriorityQueue<bigint array * bigint, int * bigint * bigint>()

    let add c s =
        let count = bots |> Array.filter (fun b -> distance b c s <= b.[3]) |> Array.length
        queue.Enqueue((c, s), (-count, distance [| 0I; 0I; 0I |] c s, s))

    add low size
    let mutable answer = None

    while answer.IsNone do
        let c, s = queue.Dequeue()

        if s = 1I then
            answer <- Some(distance [| 0I; 0I; 0I |] c s)
        else
            let half = s / 2I

            for x in [ 0I; half ] do
                for y in [ 0I; half ] do
                    for z in [ 0I; half ] do
                        add [| c.[0] + x; c.[1] + y; c.[2] + z |] half

    answer.Value

assert (solve "pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0" = 10I)
assert (solve "pos=<5,0,0>, r=0\npos=<2,0,0>, r=0" = 2I)
assert (solve "pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0" = 14I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))

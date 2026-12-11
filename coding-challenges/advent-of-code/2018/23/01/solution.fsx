open System
open System.IO
open System.Text.RegularExpressions

let solve (source: string) =
    let bots =
        source.Split('\n')
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            let m = Regex.Match(line.Trim(), @"^pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)$")

            if not m.Success then
                failwith "Invalid bot"

            [| for k in 1..4 -> bigint.Parse m.Groups.[k].Value |])

    let best = bots |> Array.reduce (fun a b -> if b.[3] > a.[3] then b else a)

    bots
    |> Array.filter (fun b -> ([ 0..2 ] |> List.sumBy (fun k -> abs (b.[k] - best.[k]))) <= best.[3])
    |> Array.length

assert (solve "pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0" = 2)
assert (solve "pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0" = 2)
assert (solve "pos=<5,0,0>, r=0\npos=<2,0,0>, r=0" = 1)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))

module Day18

open System.Collections.Generic

let solve (input: string) part =
    let cubes =
        input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun l ->
            match l.Split(',') |> Array.map int with
            | [| x; y; z |] -> x, y, z
            | _ -> failwith "Invalid cube")
        |> HashSet

    let neighbors (x, y, z) =
        [ x + 1, y, z; x - 1, y, z; x, y + 1, z; x, y - 1, z; x, y, z + 1; x, y, z - 1 ]

    if part = 1 then
        cubes
        |> Seq.sumBy (fun p -> neighbors p |> List.filter (cubes.Contains >> not) |> List.length)
    else
        let bounds f =
            (cubes |> Seq.map f |> Seq.min) - 1, (cubes |> Seq.map f |> Seq.max) + 1

        let ax, bx = bounds (fun (x, _, _) -> x)
        let ay, by = bounds (fun (_, y, _) -> y)
        let az, bz = bounds (fun (_, _, z) -> z)
        let air = HashSet<int * int * int>()
        let q = Queue<int * int * int>()
        air.Add(ax, ay, az) |> ignore
        q.Enqueue(ax, ay, az)
        let mutable area = 0

        while q.Count > 0 do
            for (x, y, z) as n in neighbors (q.Dequeue()) do
                if cubes.Contains n then
                    area <- area + 1
                elif x >= ax && x <= bx && y >= ay && y <= by && z >= az && z <= bz && air.Add n then
                    q.Enqueue n

        area

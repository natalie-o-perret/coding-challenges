open System

let solve (source: string) ratings =
    let rows =
        source.TrimEnd('\r', '\n').Split('\n')
        |> Array.map (fun row -> row.TrimEnd('\r'))

    if
        rows.Length = 0
        || rows[0].Length = 0
        || rows
           |> Array.exists (fun row -> row.Length <> rows[0].Length || row |> Seq.exists (fun c -> c < '0' || c > '9'))
    then
        invalidArg "source" "Invalid height map"

    let grid =
        rows
        |> Array.mapi (fun y row -> row |> Seq.mapi (fun x c -> (x, y), int c - int '0') |> Seq.toArray)
        |> Array.concat
        |> Map.ofArray

    let mutable ends = Map.empty
    let mutable paths = Map.empty

    for height in 9..-1..0 do
        for KeyValue((x, y), h) in grid do
            if h = height then
                let next =
                    [ (x + 1, y); (x - 1, y); (x, y + 1); (x, y - 1) ]
                    |> List.filter (fun p -> Map.tryFind p grid = Some(h + 1))

                ends <-
                    Map.add
                        (x, y)
                        (if h = 9 then
                             Set.singleton (x, y)
                         else
                             next |> List.map (fun p -> ends[p]) |> Set.unionMany)
                        ends

                paths <- Map.add (x, y) (if h = 9 then 1L else next |> List.sumBy (fun p -> paths[p])) paths

    grid
    |> Map.toSeq
    |> Seq.filter (fun (_, h) -> h = 0)
    |> Seq.sumBy (fun (p, _) -> if ratings then paths[p] else int64 ends[p].Count)

assert (solve "0123456789" false = 1L)
assert (solve "0123456789" true = 1L)
assert (solve "000" false = 0L)

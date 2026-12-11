module Day14

let solve (input: string) part =
    let filled = System.Collections.Generic.HashSet<int * int>()

    for line in input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries) do
        let points =
            line.Split(" -> ")
            |> Array.map (fun s -> let p = s.Split(',') |> Array.map int in p[0], p[1])

        for p in points do
            filled.Add p |> ignore

        for (a, b), (c, d) in Array.pairwise points do
            if a <> c && b <> d then
                failwith "Diagonal rock"

            for x in min a c .. max a c do
                for y in min b d .. max b d do
                    filled.Add(x, y) |> ignore

    let floor = (filled |> Seq.map snd |> Seq.max) + 2
    let mutable count = 0
    let mutable doneAll = false

    while not doneAll && not (filled.Contains(500, 0)) do
        let mutable x = 500
        let mutable y = 0
        let mutable rest = false

        while not rest && not doneAll do
            if part = 1 && y >= floor - 1 then
                doneAll <- true
            else
                match
                    [ x, y + 1; x - 1, y + 1; x + 1, y + 1 ]
                    |> List.tryFind (fun (a, b) -> b < floor && not (filled.Contains(a, b)))
                with
                | Some(a, b) ->
                    x <- a
                    y <- b
                | None ->
                    filled.Add(x, y) |> ignore
                    count <- count + 1
                    rest <- true

    count

open System
open System.Collections.Generic

let directions =
    Map.ofList
        [ "e", (1, 0)
          "w", (-1, 0)
          "ne", (1, -1)
          "nw", (0, -1)
          "se", (0, 1)
          "sw", (-1, 1) ]

let tiles (source: string) days =
    let source = source.Replace("\r\n", "\n").TrimEnd('\n')

    if source = "" || days < 0 then
        failwith "Expected paths"

    let mutable black = Set.empty

    for line in source.Split('\n') do
        if line = "" then
            failwith "Empty path"

        let mutable x = 0
        let mutable y = 0
        let mutable i = 0

        while i < line.Length do
            let width = if line[i] = 'e' || line[i] = 'w' then 1 else 2

            if i + width > line.Length then
                failwith "Incomplete direction"

            let dx, dy = Map.find (line.Substring(i, width)) directions
            x <- Checked.(+) x dx
            y <- Checked.(+) y dy
            i <- i + width

        black <-
            if Set.contains (x, y) black then
                Set.remove (x, y) black
            else
                Set.add (x, y) black

    for _ in 1..days do
        let counts = Dictionary<int * int, int>()

        for x, y in black do
            for dx, dy in Map.values directions do
                let tile = Checked.(+) x dx, Checked.(+) y dy
                counts[tile] <- (if counts.ContainsKey tile then counts[tile] else 0) + 1

        black <-
            counts
            |> Seq.choose (fun (KeyValue(tile, n)) ->
                if n = 2 || (n = 1 && Set.contains tile black) then
                    Some tile
                else
                    None)
            |> Set.ofSeq

    Set.count black

let solve source part =
    tiles source (if part = 2 then 100 else 0) |> string

let check () =
    assert (tiles "esew\nnwwswee" 0 = 2)
    assert (tiles "e\ne" 0 = 0)
    assert (tiles "e\nw" 1 = 1)
    assert (tiles "e" 1 = 0)

module Day17

open System.Collections.Generic

let heightWith accelerate initialWindow (input: string) target =
    let jets = input.Trim()

    if jets.Length = 0 || (jets |> Seq.exists (fun c -> c <> '<' && c <> '>')) then
        failwith "Invalid jets"

    if target < 0L || initialWindow <= 0 then
        invalidArg "target/window" "Invalid simulation bounds"

    let shapes =
        [| [| 0, 0; 1, 0; 2, 0; 3, 0 |]
           [| 1, 0; 0, 1; 1, 1; 2, 1; 1, 2 |]
           [| 0, 0; 1, 0; 2, 0; 2, 1; 2, 2 |]
           [| 0, 0; 0, 1; 0, 2; 0, 3 |]
           [| 0, 0; 1, 0; 0, 1; 1, 1 |] |]

    let rows = ResizeArray<int>()
    let queries = ResizeArray<int>()
    let seen = Dictionary<int * int * string, int64 * int * int>()
    let mutable skipped = 0L
    let mutable count = 0L
    let mutable jet = 0
    let mutable jumped = false
    let mutable window = initialWindow
    let mutable minimumQuery = System.Int32.MaxValue

    let free x y =
        minimumQuery <- min minimumQuery y
        x >= 0 && x < 7 && y >= 0 && (y >= rows.Count || rows[y] &&& (1 <<< x) = 0)

    while count < target do
        let shape = shapes[int (count % 5L)]
        let mutable x = 2
        let mutable y = rows.Count + 3
        let mutable rest = false
        minimumQuery <- System.Int32.MaxValue

        while not rest do
            let dx = if jets[jet] = '<' then -1 else 1
            jet <- (jet + 1) % jets.Length

            if shape |> Array.forall (fun (a, b) -> free (x + a + dx) (y + b)) then
                x <- x + dx

            if shape |> Array.forall (fun (a, b) -> free (x + a) (y + b - 1)) then
                y <- y - 1
            else
                for a, b in shape do
                    while rows.Count <= y + b do
                        rows.Add 0

                    rows[y + b] <- rows[y + b] ||| (1 <<< (x + a))

                rest <- true

        count <- count + 1L
        queries.Add minimumQuery
        // Wait until the physical floor is below the candidate window.
        if accelerate && not jumped && rows.Count >= window then
            let key =
                int (count % 5L),
                jet,
                (rows
                 |> Seq.skip (rows.Count - window)
                 |> Seq.map char
                 |> Seq.toArray
                 |> System.String)

            match seen.TryGetValue key with
            | true, (oldCount, oldHeight, queryIndex) ->
                let mutable minimum = System.Int32.MaxValue

                for i in queryIndex .. queries.Count - 1 do
                    minimum <- min minimum queries[i]
                // Every collision query stays above the old cutoff, proving translated repetition.
                if minimum > oldHeight - window then
                    let cycles = (target - count) / (count - oldCount)
                    count <- count + cycles * (count - oldCount)
                    skipped <- skipped + cycles * int64 (rows.Count - oldHeight)
                    jumped <- true
                else
                    window <- Checked.(*) window 2
                    seen.Clear()
            | _ -> seen[key] <- count, rows.Count, queries.Count

    int64 rows.Count + skipped

let height input target = heightWith true 32 input target

let solve input part =
    height input (if part = 1 then 2022L else 1000000000000L)

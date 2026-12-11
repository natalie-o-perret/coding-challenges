module Combat

open System
open System.Collections.Generic

let parse (source: string) =
    let rows = source.Trim().Split('\n') |> Array.map (fun s -> s.TrimEnd('\r'))

    if rows.Length < 3 || rows.[0].Length < 3 then
        failwith "Invalid map"

    let width = rows.[0].Length

    if
        rows
        |> Array.exists (fun r -> r.Length <> width || r |> Seq.exists (fun c -> not ("#.EG".Contains c)))
    then
        failwith "Invalid map"

    if
        rows.[0] |> Seq.exists ((<>) '#')
        || rows.[rows.Length - 1] |> Seq.exists ((<>) '#')
        || rows |> Array.exists (fun r -> r.[0] <> '#' || r.[width - 1] <> '#')
    then
        failwith "Map must be enclosed"

    let grid = String.concat "" rows

    let units =
        [| for p in 0 .. grid.Length - 1 do
               if grid.[p] = 'E' || grid.[p] = 'G' then
                   yield (p, grid.[p]) |]

    if units.Length = 0 then
        failwith "No units"

    width, grid, units

let battle source power protect =
    let width, grid, original = parse source
    let positions = original |> Array.map fst
    let kinds = original |> Array.map snd
    let hp = Array.create original.Length 200

    let neighbours p =
        [| p - width; p - 1; p + 1; p + width |]

    let seen = HashSet<int list>()
    let mutable rounds = 0L
    let mutable finished = false
    let mutable result = None

    while not finished do
        let state =
            [ for i in 0 .. hp.Length - 1 do
                  yield positions.[i]
                  yield hp.[i] ]

        if not (seen.Add state) then
            finished <- true
        else
            let order = [| 0 .. hp.Length - 1 |] |> Array.sortBy (fun i -> positions.[i])

            for i in order do
                if not finished && hp.[i] > 0 then
                    let enemies =
                        [| for j in 0 .. hp.Length - 1 do
                               if hp.[j] > 0 && kinds.[j] <> kinds.[i] then
                                   yield j |]

                    if enemies.Length = 0 then
                        let total = hp |> Array.fold (fun n h -> Checked.(+) n (int64 (max 0 h))) 0L
                        result <- Some(Checked.(*) rounds total)
                        finished <- true
                    else
                        let adjacent () =
                            enemies
                            |> Array.filter (fun j -> Array.contains positions.[j] (neighbours positions.[i]))

                        if (adjacent ()).Length = 0 then
                            let occupied =
                                HashSet<int>(
                                    [ for j in 0 .. hp.Length - 1 do
                                          if j <> i && hp.[j] > 0 then
                                              yield positions.[j] ]
                                )

                            let targets =
                                HashSet<int>(
                                    enemies
                                    |> Array.collect (fun j -> neighbours positions.[j])
                                    |> Array.filter (fun p -> grid.[p] <> '#' && not (occupied.Contains p))
                                )

                            let distance = Array.create grid.Length -1
                            let first = Array.zeroCreate grid.Length
                            let queue = Queue<int>()
                            queue.Enqueue positions.[i]
                            distance.[positions.[i]] <- 0

                            while queue.Count > 0 do
                                let p = queue.Dequeue()

                                for n in neighbours p do
                                    if grid.[n] <> '#' && not (occupied.Contains n) && distance.[n] < 0 then
                                        distance.[n] <- distance.[p] + 1
                                        first.[n] <- if distance.[p] = 0 then n else first.[p]
                                        queue.Enqueue n

                            let reachable =
                                targets
                                |> Seq.filter (fun p -> distance.[p] >= 0)
                                |> Seq.sortBy (fun p -> distance.[p], p)
                                |> Seq.tryHead

                            match reachable with
                            | Some p -> positions.[i] <- first.[p]
                            | None -> ()

                        let victims = adjacent () |> Array.sortBy (fun j -> hp.[j], positions.[j])

                        if victims.Length > 0 then
                            let j = victims.[0]
                            hp.[j] <- hp.[j] - (if kinds.[i] = 'E' then power else 3)

                            if protect && kinds.[j] = 'E' && hp.[j] <= 0 then
                                finished <- true

            rounds <- Checked.(+) rounds 1L

    result

let solve source part2 =
    if not part2 then
        match battle source 3 false with
        | Some n -> n
        | None -> failwith "Stalemate"
    else
        let _, _, units = parse source

        if not (units |> Array.exists (fun (_, c) -> c = 'E')) then
            failwith "No elves"
        // Above 200 every elf attack already kills in one hit.
        match [ 3..200 ] |> Seq.tryPick (fun power -> battle source power true) with
        | Some n -> n
        | None -> failwith "No casualty-free elf victory (stalemate or unavoidable death)"

let check () =
    let sample = "#######\n#.G...#\n#...EG#\n#.#.#G#\n#..G#E#\n#.....#\n#######"
    assert (solve sample false = 27730L)
    assert (solve sample true = 4988L)
    assert (solve "#####\n#EG.#\n#####" false = 134L)
    assert (solve "#####\n#EG.#\n#####" true = 134L)
    assert (battle "#####\n#E#G#\n#####" 3 false = None)

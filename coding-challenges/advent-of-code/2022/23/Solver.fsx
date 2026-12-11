module Day23

open System.Collections.Generic

let solve (input: string) part =
    let rows =
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        )

    let elves = HashSet<int * int>()

    for y in 0 .. rows.Length - 1 do
        for x in 0 .. rows[y].Length - 1 do
            if rows[y][x] = '#' then
                elves.Add(x, y) |> ignore
            elif rows[y][x] <> '.' then
                failwith "Invalid map"

    let dirs = [| 0, -1; 0, 1; -1, 0; 1, 0 |]
    let mutable round = 0
    let mutable answer = None

    while answer.IsNone do
        let proposed = Dictionary<int * int, ResizeArray<int * int>>()

        for (x, y) as p in elves do
            let neighbor =
                seq {
                    for dy in -1 .. 1 do
                        for dx in -1 .. 1 do
                            if dx <> 0 || dy <> 0 then
                                yield x + dx, y + dy
                }
                |> Seq.exists elves.Contains

            if neighbor then
                let direction =
                    [ 0..3 ]
                    |> List.tryPick (fun k ->
                        let dx, dy = dirs[(round + k) % 4]

                        if
                            [ -1 .. 1 ]
                            |> List.forall (fun o ->
                                not (
                                    elves.Contains(
                                        x + dx + (if dx = 0 then o else 0),
                                        y + dy + (if dy = 0 then o else 0)
                                    )
                                ))
                        then
                            Some(dx, dy)
                        else
                            None)

                match direction with
                | Some(dx, dy) ->
                    let target = x + dx, y + dy

                    if not (proposed.ContainsKey target) then
                        proposed[target] <- ResizeArray()

                    proposed[target].Add p
                | None -> ()

        let mutable moved = 0

        for entry in proposed do
            if entry.Value.Count = 1 then
                elves.Remove entry.Value[0] |> ignore
                elves.Add entry.Key |> ignore
                moved <- moved + 1

        round <- round + 1

        if part = 2 && moved = 0 then
            answer <- Some round
        elif part = 1 && round = 10 then
            let xs, ys = elves |> Seq.map fst, elves |> Seq.map snd
            answer <- Some((Seq.max xs - Seq.min xs + 1) * (Seq.max ys - Seq.min ys + 1) - elves.Count)

    Option.get answer

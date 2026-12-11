module Solver

open System

let parse (text: string) =
    let lines = text.Trim().Split('\n') |> Array.map (fun s -> s.Trim())

    if lines.Length = 0 || not (lines[0].StartsWith "initial state: ") then
        failwith "Missing initial state"

    let initial = lines[0].Substring 15

    let valid s =
        s |> Seq.forall (fun c -> c = '.' || c = '#')

    if initial = "" || not (valid initial) then
        failwith "Invalid initial state"

    let mutable seen = Set.empty
    let mutable rules = Set.empty

    for line in lines |> Array.skip 1 |> Array.filter ((<>) "") do
        if
            line.Length <> 10
            || line.Substring(5, 4) <> " => "
            || not (valid (line.Substring(0, 5) + line.Substring(9)))
        then
            failwith "Invalid rule"

        let mask =
            line.Substring(0, 5) |> Seq.fold (fun n c -> 2 * n + if c = '#' then 1 else 0) 0

        if Set.contains mask seen then
            failwith "Duplicate rule"

        seen <- Set.add mask seen

        if line[9] = '#' then
            rules <- Set.add mask rules

    if Set.contains 0 rules then
        failwith "Infinite plant background"

    initial
    |> Seq.indexed
    |> Seq.choose (fun (i, c) -> if c = '#' then Some(bigint i) else None)
    |> Set.ofSeq,
    rules

let grow initial rules target =
    let mutable state = initial
    let mutable seen = Map.empty
    let mutable generation = 0I

    while generation < target && not (Set.isEmpty state) do
        let origin = Set.minElement state
        let shape = state |> Set.map (fun x -> x - origin)
        let mutable jumped = false

        match Map.tryFind shape seen with
        | Some(oldGeneration, oldOrigin) ->
            let count = (target - generation) / (generation - oldGeneration)

            if count > 0I then
                state <- state |> Set.map (fun x -> x + count * (origin - oldOrigin))
                generation <- generation + count * (generation - oldGeneration)
                seen <- Map.empty
                jumped <- true
        | None -> ()

        if not jumped then
            seen <- Map.add shape (generation, origin) seen

            state <-
                [ for i in Set.minElement state - 2I .. Set.maxElement state + 2I do
                      let mask =
                          [ -2I .. 2I ]
                          |> List.fold (fun n d -> 2 * n + if Set.contains (i + d) state then 1 else 0) 0

                      if Set.contains mask rules then
                          yield i ]
                |> Set.ofList

            generation <- generation + 1I

    Seq.sum state

let checks () =
    assert (grow (Set.singleton 0I) (Set.ofList [ 2; 4; 6 ]) 20I = -10I)
    assert (grow (Set.singleton 0I) (Set.ofList [ 2; 4; 6 ]) 50000000000I = -25000000000I)
    assert (grow (Set.singleton 0I) (Set.singleton 8) 50000000000I = 50000000000I)
    assert (grow (Set.singleton 0I) (Set.singleton 2) 50000000000I = -50000000000I)
    assert (grow (Set.singleton 0I) Set.empty 20I = 0I)
